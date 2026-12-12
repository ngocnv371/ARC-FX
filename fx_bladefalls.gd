class_name FxBladefalls
extends RefCounted
## Bladefall: a volley of spectral swords (fx_spectral, so drawn only as light) raining point
## first onto a circle of ground. Each falls out of the sky along a shared slant, spread over
## [code]FxTiming.BLADEFALL_SPREAD[/code], buries its tip with a flash, a shiver and a small glow
## on the ground, then disintegrates where it stands: it crumbles away in grains from the hilt
## down along glowing edges (fx_spectral's uDissolve), shedding specks of light that drift off.

## The most blades one fall shows.
const MAX_BLADES := 48
## How far along its slant a blade falls, and the way the whole volley slants (from where it comes).
const DROP_HEIGHT := 8.0
static var SLANT := Vector3(0.22, 1.0, 0.12).normalized()
## A blade's length in metres, and how much of it buries into the ground.
const BLADE_LENGTH := 1.35
const BURY := 0.18
## How long a blade stands whole once it lands, then how long it takes to crumble away.
const STAND := 0.12
const CRUMBLE := 0.5
## How many specks of light each blade sheds as it crumbles, and how long each drifts.
const SPECKS := 6
const SPECK_LIFE := 0.4
## How long after landing a blade's last speck is gone.
const LINGER := STAND + CRUMBLE * 0.7 + SPECK_LIFE
const BLADE_COLOR := Color(0.62, 0.85, 1.0)


class Blade extends RefCounted:
	var node: Node3D
	var parts: Array[GeometryInstance3D]
	var specks: Array[MeshInstance3D]
	var drift: Array[Vector3] = []
	var land: Vector3
	var from: Vector3
	var basis: Basis
	var delay: float
	var size: float
	var shiver: float
	var landed: bool

	func _init() -> void:
		drift.resize(SPECKS)
		drift.fill(Vector3.ZERO)


class Fall extends FxItem:
	var blades: Array[Blade]
	var material: ShaderMaterial
	var count: int
	var color: Color


var kit: FxKit
var world: FxWorld
var _falls: Array[Fall] = []
var _sword_mesh: ArrayMesh = FxProps.sword()
var _speck_mesh: BoxMesh


func _init(kit: FxKit, world: FxWorld) -> void:
	self.kit = kit
	self.world = world
	_speck_mesh = BoxMesh.new()
	_speck_mesh.size = Vector3.ONE * 0.06


func spawn(centre: Vector3, radius: float, color: Color) -> FxHandle:
	var fall: Fall = null
	for f in _falls:
		if not f.active:
			fall = f
			break
	if fall == null:
		fall = _make()
	fall.begin(FxTiming.BLADEFALL_SPREAD + FxTiming.BLADEFALL_DROP + LINGER)
	if fall.color != color:
		fall.color = color
		fall.material.set_shader_parameter("uColor", FxKit.rgb(color))
	centre = FxKit.flat(centre)
	fall.count = clampi(roundi(radius * radius * 2.2), 6, MAX_BLADES)
	# Spread over the circle as a sunflower (even however many), jittered so it reads as a
	# volley rather than a pattern; the order they land in is shuffled across it.
	var turn := randf() * TAU
	var size := clampf(radius * 0.32, 0.8, 1.3)
	for i in fall.count:
		var blade := fall.blades[i]
		var r := radius * sqrt((i + 0.5) / fall.count) * randf_range(0.85, 1.05)
		var way := Vector3.FORWARD.rotated(Vector3.UP, turn + i * 2.39996 + randf_range(-0.25, 0.25))
		blade.land = centre + way * r
		var slant := (SLANT + FxKit.jitter(0.08)).normalized()
		blade.from = blade.land + slant * DROP_HEIGHT
		blade.size = size * BLADE_LENGTH * randf_range(0.85, 1.1)
		blade.delay = randf() * FxTiming.BLADEFALL_SPREAD
		blade.shiver = randf() * TAU
		blade.landed = false
		# Hilt up the slant, tip leading; each turned its own way about its length.
		var x := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		x = (x - slant * x.dot(slant)).normalized()
		blade.basis = Basis(x, slant, x.cross(slant))
		for j in SPECKS:
			blade.drift[j] = Vector3.UP * randf_range(0.3, 0.7) + FxKit.jitter(0.25)
		_hide(blade)
	for i in range(fall.count, MAX_BLADES):
		_hide(fall.blades[i])
	_tick_fall(fall, 0.0)
	return FxHandle.new(fall)


func tick(dt: float) -> void:
	for fall in _falls:
		if fall.active:
			_tick_fall(fall, dt)


func _tick_fall(fall: Fall, dt: float) -> void:
	fall.age += dt
	if fall.age >= fall.life:
		fall.active = false
		for blade in fall.blades:
			_hide(blade)
		return
	var lit := 0.0
	var lit_at := Vector3.ZERO
	var landed := 0
	for i in fall.count:
		var blade := fall.blades[i]
		var t := fall.age - blade.delay
		if t < 0.0 or t >= FxTiming.BLADEFALL_DROP + LINGER:
			_hide(blade)
			continue
		var alpha: float
		var impact := 0.0
		var crumble := 0.0
		var basis := blade.basis
		var at: Vector3
		var scale: Vector3
		if t < FxTiming.BLADEFALL_DROP:
			# Gathering speed all the way down, drawn out a little by its speed.
			var k := t / FxTiming.BLADEFALL_DROP
			at = blade.from.lerp(blade.land, k * k) + Vector3.DOWN * BURY * blade.size * k * k
			alpha = minf(1.0, t / 0.06)
			scale = Vector3(0.9, 1.0 + 0.35 * k, 0.9)
		else:
			var after := t - FxTiming.BLADEFALL_DROP
			if not blade.landed:
				blade.landed = true
				world.patch(blade.land, 0.28 * blade.size, STAND + CRUMBLE, fall.color)
			# A flash and a shiver as it bites, settled before it crumbles: the crumbling's
			# pattern is fixed in the world, so the blade holds still from then on.
			impact = maxf(0.0, 1.0 - after / 0.15)
			var shiver := sin(after * 70.0 + blade.shiver) * 0.1 * exp(-after * 14.0) * maxf(0.0, 1.0 - after / STAND)
			basis = Basis(basis.x, shiver) * basis
			crumble = clampf((after - STAND) / CRUMBLE, 0.0, 1.0)
			at = blade.land + Vector3.DOWN * BURY * blade.size
			alpha = 1.0
			scale = Vector3.ONE
			_shed(blade, after - STAND)
			lit += impact + (1.0 - crumble) * 0.3
			lit_at += blade.land
			landed += 1
		blade.node.visible = crumble < 1.0
		blade.node.transform = Transform3D(basis * Basis.from_scale(scale * blade.size), at)
		for part in blade.parts:
			part.set_instance_shader_parameter("uAlpha", alpha)
			part.set_instance_shader_parameter("uImpact", impact)
			part.set_instance_shader_parameter("uDissolve", crumble)
	if landed > 0:
		Fx.light(lit_at / landed + Vector3.UP * 0.5, 3.0, fall.color, 0.05 * lit)


## The specks a blade sheds [param since] seconds into crumbling: each leaves a
## point along it as the crumbling reaches there (the hilt's first), drifting up and off
## as it shrinks and fades.
static func _shed(blade: Blade, since: float) -> void:
	for j in SPECKS:
		var speck := blade.specks[j]
		var start := CRUMBLE * 0.7 * j / SPECKS
		var k := (since - start) / SPECK_LIFE
		if k < 0.0 or k >= 1.0:
			speck.visible = false
			continue
		var along := 1.0 - 0.85 * (j + 0.5) / SPECKS
		var from := blade.land + blade.basis.y * blade.size * along + Vector3.DOWN * BURY * blade.size
		speck.visible = true
		speck.position = from + blade.drift[j] * (1.0 - (1.0 - k) * (1.0 - k))
		speck.scale = Vector3.ONE * (1.0 - k * 0.7)
		speck.set_instance_shader_parameter("uAlpha", 1.0 - k)


static func _hide(blade: Blade) -> void:
	blade.node.visible = false
	for speck in blade.specks:
		speck.visible = false


func _make() -> Fall:
	var material := FxKit.spectral(BLADE_COLOR)
	material.set_shader_parameter("uGain", 1.3)
	material.set_shader_parameter("uRunes", 1.8)
	var blades: Array[Blade] = []
	blades.resize(MAX_BLADES)
	for i in MAX_BLADES:
		var node := Node3D.new()
		node.visible = false
		var sword := MeshInstance3D.new()
		sword.mesh = _sword_mesh
		node.add_child(sword)
		var parts := FxKit.paint(node, material)
		kit.parent.add_child(node)
		var specks: Array[MeshInstance3D] = []
		specks.resize(SPECKS)
		for j in SPECKS:
			specks[j] = FxKit.mesh(_speck_mesh, material)
			specks[j].visible = false
			specks[j].set_instance_shader_parameter("uImpact", 1.0)
			kit.parent.add_child(specks[j])
		var blade := Blade.new()
		blade.node = node
		blade.parts = parts
		blade.specks = specks
		blade.basis = Basis.IDENTITY
		blades[i] = blade
	var fall := Fall.new()
	fall.blades = blades
	fall.material = material
	fall.color = BLADE_COLOR
	_falls.append(fall)
	return fall
