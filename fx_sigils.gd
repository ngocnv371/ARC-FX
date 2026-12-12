class_name FxSigils
extends RefCounted
## Pooled aura sigils (fx_sigil). A disc is a disc of light at someone's feet, its rings and runes
## slowly turning round the emblem of what the aura does. Ring sigils are drawn as one shared
## ring per character (a halo) and a badge per aura round it, all turning together. Each rides
## on a node and is renewed by calling again, as an aura is; it swells in, and fades out once
## nothing renews it, and a halo goes with the last of its badges.

## How long a sigil takes to swell in and to fade out.
const IN := 0.3
const OUT := 0.35
## Just above patches of ground, so a sigil shows over burning ground or frost.
const LIFT := FxKit.GROUND_LIFT + 0.01

## fx_sigil.gdshader's modes.
const DISC_MODE := 0
const RING_MODE := 1
const BADGE_MODE := 2
## A badge's radius as a share of the ring's, and how far out from the ring's edge its centre sits, in badge radii.
const BADGE_SHARE := 0.27
const BADGE_OUT := 1.1
## The widest a badge gets (metres): an emblem, not a share of the reach, so a wide ring's
## badges stay as small as a narrow one's instead of growing past the one who wears them.
const BADGE_MAX := 0.45
## Rings wider than this (metres) dim as they widen, down to [constant WIDE_FLOOR] of their
## light, and its runes fade faster still: a wide ring marks how far something reaches, and at
## full light its runes, which widen with it, take the eye from everything inside.
const WIDE_FROM := 2.5
const WIDE_FLOOR := 0.35
## Where the ring's outer line is, as a share of its radius (fx_sigil's ring()).
const RING_EDGE := 0.965
## Radians a second a ring and its badges turn.
const RING_SPIN := 0.15
## The shared ring's colour: pale, so the badges carry the colour.
const RING_COLOR := Color(0.9, 0.88, 0.8)


class Mark extends FxItem:
	var disc: MeshInstance3D
	var follow: Node3D = null
	var sigil: int
	var look: int
	var radius: float
	var alpha: float
	var color: Color


## The ring shared by every ring sigil on one node.
class Halo extends RefCounted:
	var disc: MeshInstance3D
	var follow: Node3D = null
	var turn: float
	var radius: float
	var active: bool


var kit: FxKit
var _marks: Array[Mark] = []
var _halos: Array[Halo] = []
## Keyed by [sigil, color, mode].
var _materials: Dictionary = {}
## Node3D -> [alpha, radius].
var _ringed: Dictionary = {}


func _init(kit: FxKit) -> void:
	self.kit = kit


## Where round its ring a sigil's badge sits, in radians from the front (toward the camera).
## Ten slots a tenth of a turn apart, stepped three at a time so that sigils next to each other
## in the list (fire and frost, say) land well apart.
static func slot_of(sigil: int) -> float:
	return sigil * 3 % 10 * TAU / 10.0


## The sigil of this kind and look riding on [param follow], kept [param keep] more seconds; made if there is none.
func spawn(follow: Node3D, sigil: int, radius: float, keep: float, color: Color, look: int) -> FxHandle:
	var mark: Mark = null
	for m in _marks:
		if m.active and m.follow == follow and m.sigil == sigil and m.look == look:
			mark = m
			break
	if mark == null:
		for m in _marks:
			if not m.active:
				mark = m
				break
		if mark == null:
			mark = _make()
		mark.begin(keep)
		mark.follow = follow
		mark.sigil = sigil
		mark.look = look
		mark.color = Color.TRANSPARENT
		mark.disc.set_instance_shader_parameter("uPhase", randf())
		mark.disc.visible = true
	elif mark.age > mark.life:
		# Renewed while fading out: come back from where the fade had got to.
		var left := 1.0 - (mark.age - mark.life) / OUT
		mark.age = IN * left
	mark.life = mark.age + keep
	mark.radius = radius
	if mark.color != color:
		mark.color = color
		mark.disc.material_override = _material(sigil, color, BADGE_MODE if look == FxSigilLook.RING else DISC_MODE)
	tick(0.0)
	return FxHandle.new(mark)


func tick(dt: float) -> void:
	# Age every sigil, and note each node wearing ring sigils: how strongly, and how wide.
	_ringed.clear()
	for mark in _marks:
		if not mark.active or not _age(mark, dt):
			continue
		if mark.look == FxSigilLook.DISC:
			_place_disc(mark)
		else:
			var had: Array = _ringed.get(mark.follow, [0.0, 0.0])
			_ringed[mark.follow] = [maxf(had[0], mark.alpha), maxf(had[1], mark.radius)]

	# One ring under each of them, turning; a ring nobody wears any more goes.
	for halo in _halos:
		if halo.active and (halo.follow == null or not _ringed.has(halo.follow)):
			halo.active = false
			halo.disc.visible = false
			halo.follow = null
	for follow: Node3D in _ringed:
		var alpha: float = _ringed[follow][0]
		var radius: float = _ringed[follow][1]
		var halo: Halo = null
		for h in _halos:
			if h.active and h.follow == follow:
				halo = h
				break
		if halo == null:
			for h in _halos:
				if not h.active:
					halo = h
					break
			if halo == null:
				halo = _make_halo()
			halo.active = true
			halo.follow = follow
			halo.turn = randf() * TAU
			halo.disc.visible = true
		halo.turn += dt * RING_SPIN
		halo.radius = radius
		halo.disc.position = Vector3(follow.position.x, 0.0, follow.position.z) + Vector3.UP * LIFT
		var size := radius * (0.85 + 0.15 * alpha)
		halo.disc.scale = Vector3(size, 1.0, size)
		var narrow := minf(WIDE_FROM / radius, 1.0)
		halo.disc.set_instance_shader_parameter("uAlpha", alpha * maxf(narrow, WIDE_FLOOR))
		# Its runes widen with it, so a wide ring keeps little more than its two lines.
		halo.disc.set_instance_shader_parameter("uRunes", narrow * narrow)
		halo.disc.set_instance_shader_parameter("uTurn", halo.turn)

	# Each badge round its ring, at its own angle, turning with it.
	for mark in _marks:
		if mark.active and mark.look == FxSigilLook.RING:
			var worn: Halo = null
			for h in _halos:
				if h.active and h.follow == mark.follow:
					worn = h
					break
			_place_badge(mark, worn)


## Ages a sigil and sets how strongly it shows; false once it has gone.
static func _age(mark: Mark, dt: float) -> bool:
	mark.age += dt
	var gone := mark.follow == null or not is_instance_valid(mark.follow)
	var fade := 1.0 - (mark.age - mark.life) / OUT if mark.age > mark.life else 1.0
	if fade <= 0.0 or gone:
		mark.active = false
		mark.disc.visible = false
		mark.follow = null
		return false
	var swell := clampf(mark.age / IN, 0.0, 1.0)
	mark.alpha = (1.0 - (1.0 - swell) * (1.0 - swell)) * fade
	mark.disc.set_instance_shader_parameter("uAlpha", mark.alpha)
	return true


static func _place_disc(mark: Mark) -> void:
	mark.disc.position = Vector3(mark.follow.position.x, 0.0, mark.follow.position.z) + Vector3.UP * LIFT
	var size := mark.radius * (0.8 + 0.2 * mark.alpha)
	mark.disc.scale = Vector3(size, 1.0, size)
	Fx.light(mark.disc.position + Vector3.UP * 0.3, mark.radius * 1.4, mark.color, 0.35 * mark.alpha)


static func _place_badge(mark: Mark, halo: Halo) -> void:
	var badge := minf(halo.radius * BADGE_SHARE, BADGE_MAX)
	var reach := halo.radius * RING_EDGE + badge * BADGE_OUT
	# From the front, turning the same way as the ring's runes (fx_sigil turns them by uTurn).
	var angle := slot_of(mark.sigil) - halo.turn
	var way := Vector3(sin(angle), 0.0, cos(angle))
	mark.disc.position = Vector3(mark.follow.position.x, 0.0, mark.follow.position.z) + way * reach + Vector3.UP * (LIFT + 0.002)
	var size := badge * (0.6 + 0.4 * mark.alpha)
	mark.disc.scale = Vector3(size, 1.0, size)
	Fx.light(mark.disc.position + Vector3.UP * 0.3, badge * 3.0, mark.color, 0.25 * mark.alpha)


func _material(sigil: int, color: Color, mode: int) -> ShaderMaterial:
	var key := [sigil, color, mode]
	if _materials.has(key):
		return _materials[key]
	var made := FxKit.shader("sigil")
	made.set_shader_parameter("uStyle", sigil)
	made.set_shader_parameter("uMode", mode)
	made.set_shader_parameter("uColor", FxKit.rgb(color))
	_materials[key] = made
	return made


func _make() -> Mark:
	var disc := MeshInstance3D.new()
	disc.mesh = kit.ground
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.visible = false
	kit.parent.add_child(disc)
	var mark := Mark.new()
	mark.disc = disc
	mark.color = Color.TRANSPARENT
	_marks.append(mark)
	return mark


func _make_halo() -> Halo:
	var disc := MeshInstance3D.new()
	disc.mesh = kit.ground
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.material_override = _material(FxSigil.LIGHTNING, RING_COLOR, RING_MODE)
	disc.visible = false
	kit.parent.add_child(disc)
	var halo := Halo.new()
	halo.disc = disc
	_halos.append(halo)
	return halo
