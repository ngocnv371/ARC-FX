class_name FxPatches
extends RefCounted
## Pooled patches of ground (fx_ground): burning ground, poison pools, hoarfrost, glows and warnings,
## which may ride on a node (an aura). An Inferno patch also raises a bubble of fire (fx_inferno),
## a Miasma patch a low dome of poison vapour (fx_miasma) over a poison pool.
## Each lights what is around it while it shows.

const GROUND_LIFT := 0.05
## An Inferno bubble's height as a share of its radius, and how long it takes to swell in or die away.
const BUBBLE_HEIGHT := 0.6
const BUBBLE_FADE := 0.35
## A Miasma dome sits lower and rolls in and thins away more slowly.
const MIASMA_HEIGHT := 0.45
const MIASMA_FADE := 0.6


class Patch extends FxItem:
	var ground: MeshInstance3D
	var ground_material: ShaderMaterial
	var bubble: MeshInstance3D = null
	var bubble_material: ShaderMaterial = null
	var position: Vector3
	var follow: Node3D = null
	var radius: float
	var strength := 1.0
	var color: Color
	var look: int


var parent: Node3D
var _pool: Array[Patch] = []
var _ground_mesh := PlaneMesh.new()
var _globe_mesh := SphereMesh.new()


func _init(parent: Node3D) -> void:
	self.parent = parent
	_ground_mesh.size = Vector2(2.0, 2.0)
	_globe_mesh.radius = 1.0
	_globe_mesh.height = 2.0
	_globe_mesh.radial_segments = 32
	_globe_mesh.rings = 16


static func ground_of(element: int) -> int:
	match element:
		FxElement.FIRE:
			return FxGround.FIRE
		FxElement.FROST:
			return FxGround.FROST
		FxElement.POISON:
			return FxGround.POISON
		_:
			return FxGround.GLOW


func spawn(at: Vector3, radius: float, life: float, color: Color, look: int) -> FxPatch:
	return FxPatch.new(_take(at, radius, life, color, look))


## The patch riding on [param follow] with this look, kept [param keep] more seconds; made if there is none.
func aura(follow: Node3D, radius: float, keep: float, color: Color, look: int) -> FxPatch:
	var patch: Patch = null
	for p in _pool:
		if p.active and p.follow == follow and p.look == look:
			patch = p
			break
	if patch == null:
		patch = _take(follow.position, radius, keep, color, look)
	if _has_bubble(look):
		_show_bubble(patch, color)
	patch.follow = follow
	patch.position = Vector3(follow.position.x, 0.0, follow.position.z)
	patch.radius = radius
	patch.life = patch.age + keep
	_draw(patch)
	return FxPatch.new(patch)


func _take(at: Vector3, radius: float, life: float, color: Color, look: int) -> Patch:
	var patch: Patch = null
	for p in _pool:
		if not p.active:
			patch = p
			break
	if patch == null:
		patch = _make()
	patch.active = true
	patch.generation += 1
	patch.age = 0.0
	patch.follow = null
	patch.position = Vector3(at.x, 0.0, at.z)
	patch.radius = radius
	patch.life = life
	patch.look = look
	patch.color = color
	patch.strength = 1.0
	patch.ground_material.set_shader_parameter("uStrength", 1.0)
	# A Miasma's ground is the poison pool; the vapour is its dome.
	patch.ground_material.set_shader_parameter("uStyle", FxGround.POISON if look == FxGround.MIASMA else look)
	patch.ground_material.set_shader_parameter("uColor", FxKit.rgb(color))
	patch.ground.visible = true
	if _has_bubble(look):
		_show_bubble(patch, color)
	elif patch.bubble != null:
		patch.bubble.visible = false
	_draw(patch)
	return patch


func tick(dt: float) -> void:
	for patch in _pool:
		if not patch.active:
			continue
		patch.age += dt
		if patch.age >= patch.life:
			patch.active = false
			patch.follow = null
			patch.ground.visible = false
			if patch.bubble != null:
				patch.bubble.visible = false
			continue
		if patch.follow != null:
			if is_instance_valid(patch.follow):
				patch.position = Vector3(patch.follow.position.x, 0.0, patch.follow.position.z)
			else:
				patch.follow = null
		_draw(patch)
		_light(patch)


func _make() -> Patch:
	# Drawn before every other effect: its soot darkens whatever is already there, and a
	# flame sorted behind it would show its quad's edges as dark steps.
	var material := ShaderMaterial.new()
	material.shader = FxShaders.shader("ground")
	material.render_priority = -1
	var ground := MeshInstance3D.new()
	ground.mesh = _ground_mesh
	ground.material_override = material
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.visible = false
	parent.add_child(ground)
	var patch := Patch.new()
	patch.ground = ground
	patch.ground_material = material
	_pool.append(patch)
	return patch


static func _has_bubble(look: int) -> bool:
	return look == FxGround.INFERNO or look == FxGround.MIASMA


func _show_bubble(patch: Patch, color: Color) -> void:
	if patch.bubble == null:
		patch.bubble_material = ShaderMaterial.new()
		patch.bubble = MeshInstance3D.new()
		patch.bubble.mesh = _globe_mesh
		patch.bubble.material_override = patch.bubble_material
		patch.bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(patch.bubble)
	# A pooled patch can be fire one time and poison the next.
	patch.bubble_material.shader = FxShaders.shader("miasma" if patch.look == FxGround.MIASMA else "inferno")
	patch.bubble_material.set_shader_parameter("uColor", FxKit.rgb(color))
	patch.bubble.visible = true


static func _draw(patch: Patch) -> void:
	# The shader fades the ground in and out and animates it; this places it.
	# An Inferno ring is padded, so its outer edge lands on the radius, under the bubble's base.
	var extent: float = patch.radius * FxExplosions.BURST_PAD if patch.look == FxGround.INFERNO else patch.radius
	patch.ground.position = patch.position + Vector3.UP * GROUND_LIFT
	patch.ground.scale = Vector3(extent, 1.0, extent)
	patch.ground_material.set_shader_parameter("uExtent", Vector2(extent, extent))
	patch.ground_material.set_shader_parameter("uAge", patch.age)
	patch.ground_material.set_shader_parameter("uLife", patch.life)
	if patch.bubble != null and patch.bubble.visible:
		var bubble := patch.bubble
		# Centred on the ground, so only its upper half shows: a dome over the hero.
		var height := MIASMA_HEIGHT if patch.look == FxGround.MIASMA else BUBBLE_HEIGHT
		var fade := MIASMA_FADE if patch.look == FxGround.MIASMA else BUBBLE_FADE
		bubble.position = patch.position
		bubble.scale = Vector3(patch.radius, patch.radius * height, patch.radius)
		patch.bubble_material.set_shader_parameter("uBurn", clampf(minf(patch.age, patch.life - patch.age) / fade, 0.0, 1.0))


## Burning ground flickers; the rest glow softly.
static func _light(patch: Patch) -> void:
	var fade := clampf(minf(patch.age / 0.15, (patch.life - patch.age) / 0.5), 0.0, 1.0)
	var reach: float
	var strength: float
	match patch.look:
		FxGround.FIRE:
			reach = 1.7
			strength = 0.8
		FxGround.INFERNO:
			reach = 1.9
			strength = 0.9
		FxGround.WARNING:
			reach = 1.2
			strength = 0.3
		# Pale light on pale ground (snow) clips to white, so cold and poison stay faint.
		FxGround.POISON, FxGround.FROST:
			reach = 1.3
			strength = 0.15
		FxGround.MIASMA:
			reach = 1.4
			strength = 0.2
		_:
			reach = 1.4
			strength = 0.35
	if patch.look == FxGround.FIRE or patch.look == FxGround.INFERNO:
		strength *= 0.85 + 0.15 * sin(patch.age * 13.0 + patch.position.x * 3.0) * sin(patch.age * 7.3)
	Fx.light(patch.position + Vector3.UP * 0.8, patch.radius * reach + 0.5, patch.color, strength * fade * patch.strength)
