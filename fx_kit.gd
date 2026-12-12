class_name FxKit
extends RefCounted
## Meshes, materials and helpers the effects share. One per [FxWorld], not static:
## static Godot objects outlive the tree and show as leaks on exit.

## How far a bolt's blue sheath reaches past its white core on each side: about a pixel at
## 1080p from the default camera distance.
const SHEATH_RIM := 0.012
const GROUND_LIFT := 0.05

var parent: Node3D
var strand := BoxMesh.new()
var quad := QuadMesh.new()
var ground := PlaneMesh.new()
var orb := SphereMesh.new()
var globe := SphereMesh.new()
var bolt := glow(Color(0.95, 0.97, 1.0))
var sheath := glow(Color(0.1, 0.4, 1.0))


func _init(parent_node: Node3D) -> void:
	parent = parent_node
	strand.size = Vector3.ONE
	quad.size = Vector2.ONE
	ground.size = Vector2(2.0, 2.0)
	orb.radius = 1.0
	orb.height = 2.0
	orb.radial_segments = 16
	orb.rings = 8
	globe.radius = 1.0
	globe.height = 2.0
	globe.radial_segments = 32
	globe.rings = 16


static func rgb(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


static func flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## An unlit additive glow in one colour (alpha dims it).
static func glow(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.albedo_color = color
	return material


static func shader(name: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = FxShaders.shader(name)
	return material


## A ground material (fx_ground) in a style. Drawn before every other effect: its soot darkens what is already there.
static func ground_material(style: int, color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = FxShaders.shader("ground")
	material.render_priority = -1
	material.set_shader_parameter("uStyle", style)
	material.set_shader_parameter("uColor", rgb(color))
	return material


## A hidden ground plane under the parent.
func plane(material: ShaderMaterial) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = ground
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visible = false
	parent.add_child(node)
	return node


static func mesh(shape: Mesh, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## A bolt piece: a white core box wrapped in a blue sheath (its child). Lay it with [method lay].
func bolt_piece() -> MeshInstance3D:
	var core := mesh(strand, bolt)
	core.add_child(mesh(strand, sheath))
	return core


## Stretches one bolt piece (a thin box and its sheath) from a to b in its parent's space.
static func lay(piece: MeshInstance3D, a: Vector3, b: Vector3, width: float, rim: float = SHEATH_RIM) -> void:
	var along := b - a
	var length := along.length()
	var basis := Basis.IDENTITY
	if length > 1e-3:
		basis = Basis.looking_at(along, Vector3.RIGHT if absf(along.y / length) > 0.99 else Vector3.UP)
	piece.transform = Transform3D(basis * Basis.from_scale(Vector3(width, width, length)), (a + b) * 0.5)
	var around := 1.0 + 2.0 * rim / width
	(piece.get_child(0) as MeshInstance3D).scale = Vector3(around, around, 1.0)


static func jitter(size: float) -> Vector3:
	return Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * size


static func random_direction() -> Vector3:
	return Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()


## A steady pseudo-random 0..1 for a number, so a flame keeps its looks between reshapes.
static func hash01(n: float) -> float:
	return fposmod(sin(n) * 43758.547, 1.0)


## The fx_crystal material: cut facets in [param color] with an [param accent] rim and glints.
static func crystal(color: Color, accent: Color, rim: float = 0.6, glow_: float = 0.1) -> ShaderMaterial:
	var material := shader("crystal")
	material.set_shader_parameter("uBase", rgb(color))
	material.set_shader_parameter("uAccent", rgb(accent))
	material.set_shader_parameter("uRim", rim)
	material.set_shader_parameter("uGlow", glow_)
	return material


## The fx_spectral material: a thing drawn only as light, faded with the instance uniform uAlpha.
static func spectral(color: Color) -> ShaderMaterial:
	var material := shader("spectral")
	material.set_shader_parameter("uColor", rgb(color))
	return material


## Every mesh under [param root].
static func _meshes(root: Node3D) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		found.append(node as MeshInstance3D)
	return found


## Draws every mesh under [param root] with [param material]; returns them.
static func paint(root: Node3D, material: ShaderMaterial) -> Array[GeometryInstance3D]:
	var parts: Array[GeometryInstance3D] = []
	for part in _meshes(root):
		part.material_override = material
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parts.append(part)
	return parts


## The box round every mesh under [param root], in its space.
static func bounds(root: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for part in _meshes(root):
		if part.mesh == null:
			continue
		var b := _to_root(part, root) * part.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


static func _to_root(node: Node, root: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n := node
	while n != null and n != root:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


## A mesh under a plain node, as the model helpers expect (they measure what is under the root).
static func wrap(part: MeshInstance3D) -> Node3D:
	var node := Node3D.new()
	node.add_child(part)
	return node


## The axes 0, 1, 2 ordered by [param size] along them, longest first (ties keep axis order).
static func _longest_first(size: Vector3) -> Array[int]:
	var order: Array[int] = [0, 1, 2]
	# A stable sort, as LINQ's OrderByDescending is: insertion sort on three items.
	for i in range(1, 3):
		var j := i
		while j > 0 and size[order[j]] > size[order[j - 1]]:
			var swap := order[j]
			order[j] = order[j - 1]
			order[j - 1] = swap
			j -= 1
	return order


## [param model] stood on its base at the origin and scaled to a metre tall (its
## tallest side up); [param width] above 0 also squeezes it to that width.
static func upright(model: Node3D, width: float) -> Node3D:
	var holder := Node3D.new()
	var box := bounds(model)
	var size := box.size
	var tall: int = _longest_first(size)[0]
	var basis := Basis.IDENTITY
	if tall == 0:
		basis = Basis(Vector3.BACK, PI / 2.0)
	elif tall == 2:
		basis = Basis(Vector3.RIGHT, -PI / 2.0)
	var scale := 1.0 / maxf(size[tall], 1e-4)
	var squeeze := 1.0
	if width > 0.0:
		squeeze = width / maxf(maxf(size[(tall + 1) % 3], size[(tall + 2) % 3]) * scale, 1e-4)
	var orient := Node3D.new()
	orient.basis = Basis.from_scale(Vector3(squeeze, 1.0, squeeze)) * basis.scaled(Vector3.ONE * scale)
	model.position = -box.get_center()
	orient.position = Vector3.UP * 0.5
	orient.add_child(model)
	holder.add_child(orient)
	return holder


## [param model] centred, its tallest side up and its thinnest along Z, [param height] metres tall.
static func facing(model: Node3D, height: float) -> Node3D:
	var box := bounds(model)
	var size := box.size
	var order := _longest_first(size)
	var columns: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	columns[order[0]] = Vector3.UP
	columns[order[1]] = Vector3.RIGHT
	columns[order[2]] = Vector3.BACK
	var basis := Basis(columns[0], columns[1], columns[2])
	if basis.determinant() < 0.0:
		columns[order[2]] = Vector3.FORWARD
		basis = Basis(columns[0], columns[1], columns[2])
	var orient := Node3D.new()
	orient.basis = basis.scaled(Vector3.ONE * (height / maxf(size[order[0]], 1e-4)))
	model.position = -box.get_center()
	orient.add_child(model)
	return orient


## Whether a stood-up model's widest part is in its lower half (a hammer upside down).
static func head_low(root: Node3D) -> bool:
	var low := 0.0
	var high := 0.0
	for part in _meshes(root):
		var t := _to_root(part, root)
		for v in part.mesh.get_faces():
			var p := t * v
			var spread := Vector2(p.x, p.z).length()
			if p.y < 0.5:
				low = maxf(low, spread)
			else:
				high = maxf(high, spread)
	return low > high


## Whether a stood-up model's top (its last quarter, a hammer's head) reaches further along X
## than along Z: a head lying across, rather than along Z.
static func head_across(root: Node3D) -> bool:
	var across := 0.0
	var along := 0.0
	for part in _meshes(root):
		var t := _to_root(part, root)
		for v in part.mesh.get_faces():
			var p := t * v
			if p.y < 0.75:
				continue
			across = maxf(across, absf(p.x))
			along = maxf(along, absf(p.z))
	return across > along


## A light pool from an OmniLight3D's settings: the unlit shaders cannot be lit by the light itself.
static func pool(light: OmniLight3D, scale: float) -> void:
	Fx.light(light.global_position, light.omni_range * 1.3, light.light_color, light.light_energy * scale)
