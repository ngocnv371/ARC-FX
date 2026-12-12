class_name FxIres
extends RefCounted
## Divine Ire: golden light swells in the caster's hands, then a huge beam (fx_ire) races out
## along the aim and lingers a moment, thinning as it fades.

## How high the beam runs.
const HEIGHT := 1.1
const IRE_COLOR := Color(1.0, 0.66, 0.22)


class Ire extends FxItem:
	var ray: MeshInstance3D
	var material: ShaderMaterial
	var gather: Node3D
	var core: MeshInstance3D
	var halo: MeshInstance3D
	var light: OmniLight3D
	var caster: Vector3
	var direction: Vector3
	var length: float
	var fired: bool


var kit: FxKit
var _pool: Array[Ire] = []
var _mesh := QuadMesh.new()
var _core_material := FxKit.glow(Color(1.0, 0.96, 0.8))
var _halo_material := FxKit.glow(Color(1.0, 0.6, 0.15, 0.16))


func _init(kit: FxKit) -> void:
	self.kit = kit
	_mesh.size = Vector2.ONE


func spawn(caster: Vector3, direction: Vector3, length: float, width: float) -> FxIreCast:
	var ire: Ire = null
	for i in _pool:
		if not i.active:
			ire = i
			break
	if ire == null:
		ire = _make()
	ire.begin(FxTiming.IRE_WINDUP + FxTiming.IRE_LINGER)
	ire.fired = false
	ire.caster = caster
	ire.direction = FxKit.flat(direction).normalized()
	ire.length = length
	ire.material.set_shader_parameter("uLength", length)
	ire.material.set_shader_parameter("uWidth", width)
	ire.ray.custom_aabb = AABB(Vector3(-length, -2.0, -length), Vector3(length * 2.0, 4.0, length * 2.0))
	ire.gather.visible = true
	ire.ray.visible = true
	_tick_ire(ire, 0.0)
	return FxIreCast.new(FxHandle.new(ire))


func tick(dt: float) -> void:
	for ire in _pool:
		if ire.active:
			_tick_ire(ire, dt)


static func _tick_ire(ire: Ire, dt: float) -> void:
	ire.age += dt
	if ire.age >= ire.life:
		ire.active = false
		ire.gather.visible = false
		ire.ray.visible = false
		return
	ire.material.set_shader_parameter("uAge", ire.age)
	if ire.fired:
		# The light rides down the beam and dies with it.
		var left := 1.0 - (ire.age - FxTiming.IRE_WINDUP) / FxTiming.IRE_LINGER
		ire.light.light_energy = 6.0 * left * left
		FxKit.pool(ire.light, 0.25)
		var flare := maxf(0.0, 1.0 - (ire.age - FxTiming.IRE_WINDUP) / 0.15)
		ire.core.scale = Vector3.ONE * 0.35 * flare
		ire.halo.scale = Vector3.ONE * 1.2 * flare
		return

	var from := FxKit.flat(ire.caster) + ire.direction * FxTiming.IRE_LEAD + Vector3.UP * HEIGHT
	ire.ray.position = from
	ire.gather.position = from
	ire.material.set_shader_parameter("uDir", ire.direction)

	var charge := ire.age / FxTiming.IRE_WINDUP
	var size := lerpf(0.1, 0.35, charge * charge)
	ire.core.scale = Vector3.ONE * size * randf_range(0.85, 1.1)
	ire.halo.scale = Vector3.ONE * size * randf_range(1.9, 2.5)
	ire.light.position = Vector3.ZERO
	ire.light.omni_range = 4.0
	ire.light.light_energy = lerpf(0.5, 3.0, charge) * randf_range(0.8, 1.2)
	FxKit.pool(ire.light, 0.25)
	if ire.age < FxTiming.IRE_WINDUP:
		return
	ire.fired = true
	ire.light.position = ire.direction * ire.length * 0.4
	ire.light.omni_range = ire.length * 0.6


func _make() -> Ire:
	var material := FxKit.shader("ire")
	material.set_shader_parameter("uColor", FxKit.rgb(IRE_COLOR))
	material.set_shader_parameter("uWindup", FxTiming.IRE_WINDUP)
	material.set_shader_parameter("uLife", FxTiming.IRE_LINGER)
	var ray := FxKit.mesh(_mesh, material)
	var gather := Node3D.new()
	var core := FxKit.mesh(kit.orb, _core_material)
	var halo := FxKit.mesh(kit.orb, _halo_material)
	var light := OmniLight3D.new()
	light.light_color = IRE_COLOR
	light.shadow_enabled = false
	gather.add_child(halo)
	gather.add_child(core)
	gather.add_child(light)
	kit.parent.add_child(ray)
	kit.parent.add_child(gather)
	var ire := Ire.new()
	ire.ray = ray
	ire.material = material
	ire.gather = gather
	ire.core = core
	ire.halo = halo
	ire.light = light
	_pool.append(ire)
	return ire
