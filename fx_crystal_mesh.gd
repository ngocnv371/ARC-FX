class_name FxCrystalMesh
extends RefCounted
## Experience crystals built in code: cut shards with a pointed crown, a band of zig-zag
## facets round the girdle and a longer pavilion, flat-shaded so every facet catches the
## light on its own as the crystal spins. Local space, in metres, centred on the origin.

const CROWN := 0.21 # tip height above the centre
const PAVILION := 0.2 # tip depth below it
const RADIUS := 0.11


## A single shard with [param sides] facets round the crown.
static func shard(sides: int) -> ArrayMesh:
	return _build(func(st: SurfaceTool) -> void: _add_shard(st, Transform3D.IDENTITY, sides))


## A tall shard with three small ones leaning out from its waist.
static func cluster() -> ArrayMesh:
	return _build(func(st: SurfaceTool) -> void:
		_add_shard(st, Transform3D(Basis.from_scale(Vector3(1.0, 1.15, 1.0)), Vector3.ZERO), 6)
		for i in 3:
			var angle := i * TAU / 3.0 + 0.4
			var outward := Vector3(cos(angle), 0.0, sin(angle))
			# Rotating up about up × outward leans the shard's tip toward outward.
			var basis := Basis(Vector3.UP.cross(outward), 0.65) * Basis(Vector3.UP, angle) * Basis.from_scale(Vector3.ONE * 0.55)
			_add_shard(st, Transform3D(basis, outward * 0.1 + Vector3.DOWN * 0.07), 5)
	)


static func _build(add: Callable) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0xFFFFFFFF) # flat facets
	add.call(st)
	st.generate_normals()
	return st.commit()


static func _add_shard(st: SurfaceTool, xf: Transform3D, sides: int) -> void:
	var top := xf * Vector3(0.0, CROWN, 0.0)
	var bottom := xf * Vector3(0.0, -PAVILION, 0.0)
	# The lower girdle ring sits half a facet round from the upper one, so the band
	# between them is a ring of triangles rather than flat prism sides.
	var upper := PackedVector3Array()
	var lower := PackedVector3Array()
	upper.resize(sides)
	lower.resize(sides)
	for i in sides:
		var a := i * TAU / sides
		var b := (i + 0.5) * TAU / sides
		upper[i] = xf * Vector3(cos(a) * RADIUS, 0.06, sin(a) * RADIUS)
		lower[i] = xf * Vector3(cos(b) * RADIUS * 0.92, -0.03, sin(b) * RADIUS * 0.92)

	for i in sides:
		var next := (i + 1) % sides
		var prev := (i + sides - 1) % sides
		_tri(st, xf.origin, top, upper[i], upper[next])
		_tri(st, xf.origin, upper[i], upper[next], lower[i])
		_tri(st, xf.origin, lower[prev], upper[i], lower[i])
		_tri(st, xf.origin, bottom, lower[i], lower[next])


## One triangle, wound to face away from [param centre] (shards are convex).
static func _tri(st: SurfaceTool, centre: Vector3, a: Vector3, b: Vector3, c: Vector3) -> void:
	if (b - a).cross(c - a).dot((a + b + c) / 3.0 - centre) < 0.0:
		var swap := b
		b = c
		c = swap
	# Godot's front faces wind clockwise as seen from outside.
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)
