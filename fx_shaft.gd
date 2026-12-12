class_name FxShaft
extends RefCounted
## A standing column of light from the sky down onto something that must read from across the
## screen (a red one onto an elite, a gold one round a chest): fx_beam.gdshader's look held at
## full strength, past its fade in and never fading out. The game owns and places the node.

const HEIGHT := 30.0

static var MESH := _make_mesh()
const GOLD := Color(1.0, 0.82, 0.4)
const RED := Color(1.0, 0.28, 0.22)
static var MATERIALS := {}


static func _make_mesh() -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 1.0
	mesh.radial_segments = 16
	mesh.rings = 1
	mesh.cap_top = false
	mesh.cap_bottom = false
	return mesh


static func create(color: Color) -> MeshInstance3D:
	var shaft := MeshInstance3D.new()
	shaft.mesh = MESH
	shaft.material_override = material(color)
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return shaft


## Stands [param shaft] on [param foot], [param radius] metres round, reaching up out of view.
static func place(shaft: Node3D, foot: Vector3, radius: float) -> void:
	shaft.position = foot + Vector3.UP * (HEIGHT / 2.0)
	shaft.scale = Vector3(radius, HEIGHT, radius)


static func material(color: Color) -> ShaderMaterial:
	if MATERIALS.has(color):
		return MATERIALS[color]
	var made := ShaderMaterial.new()
	made.shader = FxShaders.shader("beam")
	made.set_shader_parameter("uColor", Vector3(color.r, color.g, color.b))
	made.set_shader_parameter("uAge", 1.0)
	made.set_shader_parameter("uLife", 1e9)
	MATERIALS[color] = made
	return made
