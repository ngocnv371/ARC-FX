class_name FxBeams
extends RefCounted
## Columns of light from the sky down to a spot (fx_beam), each lighting the ground round its foot.

const HEIGHT := 30.0


class Beam extends FxItem:
	var node: MeshInstance3D
	var material: ShaderMaterial
	var color: Color


var kit: FxKit

var _beams: Array[Beam] = []
var _mesh := CylinderMesh.new()


func _init(kit: FxKit) -> void:
	self.kit = kit
	_mesh.top_radius = 1.0
	_mesh.bottom_radius = 1.0
	_mesh.height = 1.0
	_mesh.radial_segments = 24
	_mesh.rings = 1
	_mesh.cap_top = false
	_mesh.cap_bottom = false


func spawn(at: Vector3, radius: float, life: float, color: Color) -> FxHandle:
	var material: ShaderMaterial = FxKit.shader("beam")
	material.set_shader_parameter("uColor", FxKit.rgb(color))
	material.set_shader_parameter("uLife", life)
	var node := MeshInstance3D.new()
	node.mesh = _mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = Vector3(at.x, HEIGHT / 2.0, at.z)
	node.scale = Vector3(radius, HEIGHT, radius)
	kit.parent.add_child(node)
	var beam := Beam.new()
	beam.node = node
	beam.material = material
	beam.color = color
	beam.begin(life)
	_beams.append(beam)
	return FxHandle.new(beam)


func tick(dt: float) -> void:
	for i in range(_beams.size() - 1, -1, -1):
		var beam := _beams[i]
		beam.age += dt
		if beam.age >= beam.life:
			beam.active = false
			beam.node.queue_free()
			_beams.remove_at(i)
			continue
		beam.material.set_shader_parameter("uAge", beam.age)
		var shine := minf(beam.age / 0.1, 1.0) * (1.0 - beam.age / beam.life)
		var foot := beam.node.position
		Fx.light(Vector3(foot.x, 1.2, foot.z), beam.node.scale.x * 3.0 + 2.0, beam.color, 1.3 * shine)
