class_name FxProps
extends RefCounted
## The props the library builds itself, each one mesh (one draw, and one set of instance
## uniforms, apiece): Bladefall's sword, and the shield and hammer the spectral effects fall
## back to when the game lends none ([FxModels]). Made of plain facets, as
## fx_spectral draws them: their cuts and edges are what glow.

## Over what height (in the fist's own metre) its forearm fades out above the cuff.
const FIST_FADE := Vector2(1.3, 2.5)

## How many looks [method rock_spike] has.
const ROCK_SPIKE_LOOKS := 4

## Where a shrine's stone ([method shrine]) cradles its gem: the gem's centre, in metres above the foot.
const SHRINE_CRADLE := 1.72


## A sword a metre long, its point on the origin and its pommel at +Y: a blade with a fuller
## grooved down both faces (where fx_spectral etches its runes), a guard whose quillons sweep
## down toward the point and end in knobs round a block set with a stone, a grip bound in
## raised wraps, and a faceted pommel with a cap.
static func sword() -> ArrayMesh:
	var st := _begin()
	_sword_blade(st)

	# The guard: a block with a stone on each face, and two quillons swept toward the point.
	const GUARD_Y := 0.725
	const SWEEP := 0.35
	const ARM := 0.17
	_append(st, _box(Vector3(0.08, 0.06, 0.07)), Vector3.UP * GUARD_Y)
	var stone := _sphere(0.02, 0.04, 4, 2)
	_append(st, stone, Vector3(0.0, GUARD_Y, 0.036))
	_append(st, stone, Vector3(0.0, GUARD_Y, -0.036))
	var quillon := _cylinder(0.014, 0.024, ARM, 6, 1)
	var knob := _sphere(0.024, 0.048, 6, 3)
	for side in [1.0, -1.0]:
		var way := Vector3(side * cos(SWEEP), -sin(SWEEP), 0.0)
		var root := Vector3(side * 0.035, GUARD_Y, 0.0)
		_append_xf(st, quillon, Transform3D(_toward(way), root + way * ARM * 0.5))
		_append(st, knob, root + way * (ARM + 0.01))

	# The grip, bound in raised wraps, and the pommel.
	_append(st, _cylinder(0.024, 0.027, 0.2, 6, 1), Vector3.UP * 0.855)
	var wrap := _cylinder(0.03, 0.03, 0.016, 6, 1)
	for i in 5:
		_append(st, wrap, Vector3.UP * (0.785 + 0.035 * i))
	_append(st, _cylinder(0.034, 0.028, 0.025, 6, 1), Vector3.UP * 0.765)
	_append(st, _sphere(0.048, 0.08, 8, 4), Vector3.UP * 0.985)
	_append(st, _cylinder(0.0, 0.022, 0.04, 6, 1), Vector3.UP * 1.035)
	return _end(st)


## A heater shield a metre wide and 1.3 tall, its face toward -Z (the way a spectral shield
## is turned to face, as [code]look_at[/code] does): curved back across its width, with a raised rim
## and a groove inside it studded with rivets, a face swelling toward a domed boss, and a
## cross standing proud across it.
static func shield() -> ArrayMesh:
	const FRONT := -1.0
	var st := _begin()
	var centre := Vector2(0.0, 0.02)
	# The outline, anticlockwise seen from the front: flat across the top, straight down the
	# sides, then curving in to the point.
	var outline: Array[Vector2] = []
	const STEPS := 14
	var side_x := func(y: float) -> float:
		return 0.5 if y > 0.1 else 0.5 * sqrt(maxf(0.0, 1.0 - pow((0.1 - y) / 0.78, 2.0)))
	for k in STEPS + 1:
		var y := lerpf(0.62, -0.68, float(k) / STEPS)
		outline.append(Vector2(side_x.call(y), y))
	for k in range(STEPS - 1, -1, -1):
		outline.append(Vector2(-outline[k].x, outline[k].y))
	# The top edge rises a little to its middle rather than running dead flat.
	for x in [-0.34, -0.17, 0.0, 0.17, 0.34]:
		outline.append(Vector2(x, 0.62 + 0.07 * (1.0 - x * x / 0.25)))
	# Its face bends back toward the edges.
	var at := func(p: Vector2, scale: float, depth: float) -> Vector3:
		var q := centre + (p - centre) * scale
		return Vector3(q.x, q.y, FRONT * (depth - 0.1 * q.x * q.x))
	# Rings across the face (how far out, how proud) from the edge in: the rim's crest, the
	# groove inside it, then the face swelling to the boss.
	var rings := [[1.0, 0.035], [0.94, 0.055], [0.89, 0.035], [0.86, 0.02], [0.55, 0.045]]
	var n := outline.size()
	for r in rings.size() - 1:
		for i in n:
			var j := (i + 1) % n
			var a: Vector3 = at.call(outline[i], rings[r][0], rings[r][1])
			var b: Vector3 = at.call(outline[j], rings[r][0], rings[r][1])
			var c: Vector3 = at.call(outline[i], rings[r + 1][0], rings[r + 1][1])
			var d: Vector3 = at.call(outline[j], rings[r + 1][0], rings[r + 1][1])
			_tri(st, a, b, d, Vector3.BACK * FRONT)
			_tri(st, a, d, c, Vector3.BACK * FRONT)
	var face := Vector3(centre.x, centre.y, FRONT * 0.06)
	var back := Vector3(centre.x, centre.y, -FRONT * 0.035)
	for i in n:
		var j := (i + 1) % n
		var last: float = rings[-1][0]
		var last_depth: float = rings[-1][1]
		_tri(st, face, at.call(outline[i], last, last_depth), at.call(outline[j], last, last_depth), Vector3.BACK * FRONT)
		# The flat back, and the edge between it and the face.
		var bi: Vector3 = at.call(outline[i], 1.0, -0.035)
		var bj: Vector3 = at.call(outline[j], 1.0, -0.035)
		_tri(st, back, bi, bj, Vector3.FORWARD * FRONT)
		var fi: Vector3 = at.call(outline[i], 1.0, 0.035)
		var fj: Vector3 = at.call(outline[j], 1.0, 0.035)
		var side := (outline[i] + outline[j]) * 0.5 - centre
		var outward := Vector3(side.x, side.y, 0.0)
		_tri(st, fi, fj, bj, outward)
		_tri(st, fi, bj, bi, outward)
	# Rivets round the groove inside the rim.
	var rivet := _sphere(0.022, 0.03, 6, 2)
	for i in range(0, n, 2):
		_append(st, rivet, at.call(outline[i], 0.875, 0.04))
	# The cross, standing proud of the face, and the boss where its arms meet.
	_append(st, _box(Vector3(0.08, 0.98, 0.035)), Vector3(0.0, -0.04, FRONT * 0.055))
	_append(st, _box(Vector3(0.7, 0.08, 0.035)), Vector3(0.0, 0.2, FRONT * 0.05))
	_append_xf(st, _sphere(0.13, 0.26, 10, 5),
		Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.45)), Vector3(0.0, 0.2, FRONT * 0.07)))
	_append(st, _sphere(0.04, 0.08, 6, 3), Vector3(0.0, 0.2, FRONT * 0.13))
	return _end(st)


## A war maul about a metre long, the end of its haft on the origin and its head at +Y, the
## head lying along Z with a face at either end (a smite swings it down about X, so the one
## at -Z lands): a capped butt, a grip in raised wraps up to a collar, a haft
## strapped with langets under the head, and a studded block with a flared, banded face
## either side and a spike on top.
static func hammer() -> ArrayMesh:
	var st := _begin()
	# The butt, the haft and its grip.
	_append(st, _sphere(0.042, 0.07, 8, 4), Vector3.UP * 0.025)
	_append(st, _cylinder(0.034, 0.04, 0.03, 8, 1), Vector3.UP * 0.06)
	_append(st, _cylinder(0.026, 0.03, 0.84, 8, 1), Vector3.UP * 0.48)
	var wrap := _cylinder(0.035, 0.035, 0.016, 8, 1)
	for i in 6:
		_append(st, wrap, Vector3.UP * (0.1 + 0.04 * i))
	_append(st, _cylinder(0.036, 0.042, 0.03, 8, 1), Vector3.UP * 0.33)

	# Langets strapping the haft under the head, and a ring where it enters.
	var langet := _box(Vector3(0.012, 0.16, 0.05))
	_append(st, langet, Vector3(0.03, 0.72, 0.0))
	_append(st, langet, Vector3(-0.03, 0.72, 0.0))
	_append(st, _cylinder(0.05, 0.04, 0.03, 8, 1), Vector3.UP * 0.775)

	# The head: a block studded on its sides, a spike on top, and a face at either end.
	const HEAD_Y := 0.88
	const BLOCK := 0.08
	_append(st, _box(Vector3(0.17, 0.2, BLOCK * 2.0)), Vector3.UP * HEAD_Y)
	var stud := _sphere(0.02, 0.03, 6, 2)
	for x in [0.085, -0.085]:
		for z in [-0.045, 0.045]:
			for y in [-0.05, 0.05]:
				_append(st, stud, Vector3(x, HEAD_Y + y, z))
	_append(st, _cylinder(0.0, 0.045, 0.11, 6, 1), Vector3.UP * (HEAD_Y + 0.155))
	var flare := _cylinder(0.105, 0.08, 0.12, 8, 1)
	var band := _cylinder(0.1, 0.1, 0.022, 8, 1)
	var plate := _cylinder(0.112, 0.118, 0.026, 8, 1)
	for side in [1.0, -1.0]:
		var turn := _toward(Vector3.BACK * side)
		var out := func(z: float) -> Vector3: return Vector3(0.0, HEAD_Y, side * z)
		_append_xf(st, flare, Transform3D(turn, out.call(BLOCK + 0.06)))
		_append_xf(st, band, Transform3D(turn, out.call(BLOCK + 0.035)))
		_append_xf(st, plate, Transform3D(turn, out.call(BLOCK + 0.133)))
	return _end(st)


## A clenched fist in an armoured gauntlet, about a metre across, knuckles down on the origin
## and the forearm rising from it along +Y, the fingers curled toward -Z (the way it faces),
## the thumb on the -X side. All of it is bevelled plates, packed close so it reads as one
## mass: each finger a plate along the bottom and one up the front, hinged between; a guard
## across the knuckles studded with short spikes; the back of the hand in overlapping lames;
## the thumb folded across the fingers; and a flared, riveted cuff. Above the cuff the forearm
## is plain, for fx_spectral to fade out (its uFadeFrom and uFadeTo, [constant FIST_FADE]).
static func fist() -> ArrayMesh:
	var st := _begin()
	# Index to little finger: how much lower each reaches, and how big.
	var drop := [0.04, 0.0, 0.0, 0.035]
	var size := [1.0, 1.0, 0.96, 0.88]
	var spike := _cylinder(0.0, 0.04, 0.085, 4, 1)
	for i in 4:
		var x := -0.345 + 0.23 * i
		var d: float = drop[i]
		var k: float = size[i]
		# Along the bottom from the knuckle to the bend, then up the front to the curled tip,
		# with a hinge across the bend.
		_bar(st, Vector3(x, 0.12 + d, 0.26), Vector3(x, 0.12 + d, -0.2), 0.215 * k, 0.22 * k, Vector3.RIGHT)
		_bar(st, Vector3(x, 0.08 + d, -0.22), Vector3(x, 0.42 + d, -0.25), 0.205 * k, 0.17 * k, Vector3.RIGHT)
		_bar(st, Vector3(x - 0.1 * k, 0.1 + d, -0.21), Vector3(x + 0.1 * k, 0.1 + d, -0.21), 0.15 * k, 0.15 * k, Vector3.UP)
		# A short spike on each knuckle, leaning out of the fist's leading edge.
		_append_xf(st, spike, Transform3D(_toward(Vector3(0.0, -0.7, 1.0)), Vector3(x, 0.04 + d, 0.31)))
	# The guard across the knuckles.
	_bar(st, Vector3(-0.48, 0.16, 0.29), Vector3(0.48, 0.16, 0.29), 0.17, 0.1, Vector3.UP)

	# The hand, the lames over its back, and the thumb folded across the fingers.
	_bar(st, Vector3(0.0, 0.3, 0.04), Vector3(0.0, 0.9, 0.04), 0.9, 0.46, Vector3.RIGHT)
	_bar(st, Vector3(0.0, 0.3, 0.26), Vector3(0.0, 0.56, 0.28), 0.86, 0.07, Vector3.RIGHT)
	_bar(st, Vector3(0.0, 0.52, 0.27), Vector3(0.0, 0.8, 0.26), 0.8, 0.07, Vector3.RIGHT)
	var joint := Vector3(-0.5, 0.5, -0.27)
	_bar(st, Vector3(-0.52, 0.84, 0.02), joint, 0.22, 0.2, Vector3.BACK)
	_bar(st, joint, Vector3(-0.03, 0.45, -0.38), 0.19, 0.17, Vector3.UP)
	_bar(st, joint + Vector3(0.0, 0.0, -0.1), joint + Vector3(0.0, 0.0, 0.1), 0.2, 0.2, Vector3.UP)

	# The cuff, flaring from the wrist, riveted round its rim; then the bare forearm.
	_append(st, _cylinder(0.5, 0.33, 0.45, 10, 1, false, false), Vector3.UP * 1.06)
	_append(st, _cylinder(0.52, 0.52, 0.06, 10, 1), Vector3.UP * 1.27)
	var rivet := _sphere(0.032, 0.05, 6, 2)
	for r in 10:
		_append(st, rivet, Vector3(0.0, 1.22, 0.49).rotated(Vector3.UP, TAU * (r + 0.5) / 10.0))
	_append(st, _cylinder(0.42, 0.37, 1.5, 10, 1, true, false), Vector3.UP * 1.95)
	return _end(st)


## A horned mask about 1.9 tall, facing -Z: a domed face narrowing to the chin, slanted brows
## over sunken eyes, a nose, a grin with fangs, and two horns sweeping up and out. A thin
## shell with a back, so it is a mask from behind too.
static func mask() -> ArrayMesh:
	const FRONT := -1.0
	const RINGS := 10
	const SEGS := 28
	var bump := func(v: float, over: float) -> float: return exp(-(v / over) * (v / over))
	var at := func(ring: int, seg: int, back: float) -> Vector3:
		var rr := float(ring) / RINGS
		var a := seg * TAU / SEGS
		var sx := cos(a)
		var sy := sin(a)
		var x := 0.55 * rr * sx
		var y := 0.72 * rr * sy
		if sy < 0.0:
			x *= 1.0 - 0.45 * rr * rr * -sy
		var ax := absf(x)
		var z := 0.3 * (1.0 - rr * rr)
		# Brows slanting down to the middle, the sockets under them, the nose, cheeks and grin.
		z += 0.07 * bump.call(y - (0.24 + 0.5 * (ax - 0.12)), 0.055) * bump.call(ax - 0.24, 0.2)
		var ex := (ax - 0.23) / 0.15
		var ey := (y - 0.1 - 0.5 * (ax - 0.23)) / 0.07
		z -= 0.13 * exp(-(ex * ex + ey * ey))
		z += 0.12 * exp(-(x * x / 0.006 + (y + 0.08) * (y + 0.08) / 0.03))
		z += 0.05 * bump.call(ax - 0.3, 0.14) * bump.call(y + 0.15, 0.14)
		z -= 0.09 * bump.call(y + 0.4 - 0.5 * x * x, 0.045) * (1.0 if ax < 0.34 else bump.call(ax - 0.34, 0.05))
		return Vector3(x, y, FRONT * (z - back))
	var st := _begin()
	for ring in RINGS:
		for seg in SEGS:
			for pair in [[0.0, Vector3.BACK * FRONT], [0.04, Vector3.FORWARD * FRONT]]:
				var back: float = pair[0]
				var outward: Vector3 = pair[1]
				var a: Vector3 = at.call(ring, seg, back)
				var b: Vector3 = at.call(ring, seg + 1, back)
				var c: Vector3 = at.call(ring + 1, seg + 1, back)
				var d: Vector3 = at.call(ring + 1, seg, back)
				if ring > 0:
					_tri(st, a, b, c, outward)
				_tri(st, a, c, d, outward)
	for side in [1.0, -1.0]:
		# A horn: three tapering lengths, each bent a little further up.
		var spine: Array[Vector3] = [Vector3(side * 0.33, 0.5, FRONT * 0.16), Vector3(side * 0.5, 0.78, FRONT * 0.14), Vector3(side * 0.6, 1.02, FRONT * 0.1), Vector3(side * 0.56, 1.24, FRONT * 0.04)]
		var girth: Array[float] = [0.1, 0.075, 0.045, 0.0]
		for i in spine.size() - 1:
			var way := spine[i + 1] - spine[i]
			_append_xf(st, _cylinder(girth[i + 1], girth[i], way.length(), 7, 1), Transform3D(_toward(way), (spine[i] + spine[i + 1]) * 0.5))
		# Fangs: one down from the upper lip, one up from the lower.
		var fang := _cylinder(0.0, 0.035, 0.15, 6, 1)
		_append_xf(st, fang, Transform3D(_toward(Vector3.DOWN), Vector3(side * 0.13, -0.44, FRONT * 0.24)))
		_append_xf(st, fang, Transform3D(_toward(Vector3.UP), Vector3(side * 0.23, -0.4, FRONT * 0.2)))
	return _end(st)


## A standing stone a unit tall on a foot sunk a little below 0: a rough slab, broad along X
## (about 0.6 across) and thinner through, narrowing to a blunt crown, each
## [param look] a different one.
static func menhir(look: int) -> ArrayMesh:
	return _stone(look * 31 + 3, 7, 0.52, 0.62, 0.3, null)


## A rough-hewn block for a dry-stone wall, a unit tall on a foot sunk a little below 0: about
## 0.7 along X and 0.32 through, barely narrowing, each [param look] a different one.
static func block(look: int) -> ArrayMesh:
	return _stone(look * 53 + 11, 4, 0.9, 0.45, 0.5, PI * 0.25)


static func _stone(seed_value: int, sides: int, crown: float, depth: float, half: float, spin) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var r := func() -> float: return rng.randf()
	# Heights and how wide each ring is, as a share of the foot: nearly straight sides, then a
	# bevel in to the crown.
	var profile := [[-0.12, 1.05], [0.2, 1.0], [0.5, lerpf(1.0, crown, 0.4)], [0.78, lerpf(1.0, crown, 0.8)], [0.94, crown], [1.0, crown * 0.6]]
	var turn: float = spin if spin != null else r.call() * TAU
	var angles: Array[float] = []
	angles.resize(sides)
	for i in sides:
		angles[i] = turn + TAU * (i + (0.4 if spin == null else 0.08) * (r.call() - 0.5)) / sides
	var rings: Array[PackedVector3Array] = []
	rings.resize(profile.size())
	var centres: Array[Vector3] = []
	centres.resize(profile.size())
	var drift := Vector3.ZERO
	for j in profile.size():
		# The stone leans and wanders a little as it rises.
		drift += Vector3(r.call() - 0.5, 0.0, r.call() - 0.5) * 0.05
		centres[j] = drift + Vector3.UP * profile[j][0]
		var ring := PackedVector3Array()
		ring.resize(sides)
		for i in sides:
			var reach: float = half * profile[j][1] * (0.9 + 0.2 * r.call())
			ring[i] = centres[j] + Vector3(cos(angles[i]) * reach, (r.call() - 0.5) * 0.04, sin(angles[i]) * reach * depth)
		rings[j] = ring
	var st := _begin()
	for j in profile.size() - 1:
		for i in sides:
			var n := (i + 1) % sides
			var a := rings[j][i]
			var b := rings[j][n]
			var c := rings[j + 1][n]
			var d := rings[j + 1][i]
			var outward := (a + b + c + d) * 0.25 - (centres[j] + centres[j + 1]) * 0.5
			# Split the other way on every second face, so the facets do not all slant alike.
			if (i + j) % 2 == 0:
				_tri(st, a, b, c, outward)
				_tri(st, a, c, d, outward)
			else:
				_tri(st, a, b, d, outward)
				_tri(st, b, c, d, outward)
	var last := profile.size() - 1
	var top := centres[last] + Vector3.UP * 0.03
	for i in sides:
		_tri(st, rings[last][i], rings[last][(i + 1) % sides], top, Vector3.UP)
	return _end(st)


## A boulder about a metre in radius: a lumpy, faceted lump of rock, a little squat, each
## [param look] a different one. [param half] cuts it down the middle and
## keeps the +X side, its cut face flat at x = 0 (two of them, one turned round, make the whole).
static func boulder(look: int, half := false) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = look * 6151 + 5
	var r := func() -> float: return rng.randf()
	# Three waves of random bearing and phase push the surface in and out; every vertex is
	# moved by where it points alone, so neighbouring faces still meet.
	# Each wave is [way, rate, phase, depth].
	var waves := []
	var way0 := _random_axis(r)
	waves.append([way0, 2.1, r.call() * TAU, 0.2])
	var way1 := _random_axis(r)
	waves.append([way1, 3.7, r.call() * TAU, 0.13])
	var way2 := _random_axis(r)
	waves.append([way2, 6.3, r.call() * TAU, 0.07])
	var shape := func(dir: Vector3) -> Vector3:
		dir = dir.normalized()
		var reach := 1.0
		for wave in waves:
			reach += wave[3] * sin(dir.dot(wave[0]) * wave[1] + wave[2])
		var v := dir * reach
		v.y *= 0.82
		if half:
			v.x = maxf(v.x, 0.0)
		return v
	# An icosahedron, each face split in four.
	const T := 1.618034
	var corners: Array[Vector3] = [
		Vector3(-1.0, T, 0.0), Vector3(1.0, T, 0.0), Vector3(-1.0, -T, 0.0), Vector3(1.0, -T, 0.0), Vector3(0.0, -1.0, T), Vector3(0.0, 1.0, T),
		Vector3(0.0, -1.0, -T), Vector3(0.0, 1.0, -T), Vector3(T, 0.0, -1.0), Vector3(T, 0.0, 1.0), Vector3(-T, 0.0, -1.0), Vector3(-T, 0.0, 1.0),
	]
	var faces: Array[int] = [
		0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
		3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1,
	]
	var st := _begin()
	var face := func(a: Vector3, b: Vector3, c: Vector3) -> void:
		_tri(st, shape.call(a), shape.call(b), shape.call(c), a + b + c)
	for f in range(0, faces.size(), 3):
		var a := corners[faces[f]].normalized()
		var b := corners[faces[f + 1]].normalized()
		var c := corners[faces[f + 2]].normalized()
		var ab := (a + b).normalized()
		var bc := (b + c).normalized()
		var ca := (c + a).normalized()
		face.call(a, ab, ca)
		face.call(b, bc, ab)
		face.call(c, ca, bc)
		face.call(ab, bc, ca)
	return _end(st)


## A jagged spike of rock a metre tall, its foot on the origin and its point up, in one of
## [constant ROCK_SPIKE_LOOKS] looks ([param look]): a crooked, faceted column whose
## sides bulge and pinch unevenly and break into a ledge or two on the way up, smaller shards
## bursting out of its foot, and rubble round it.
static func rock_spike(look: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = look * 7919 + 17
	var r := func() -> float: return rng.randf()
	var st := _begin()
	_crag(st, Transform3D.IDENTITY, 6 + look % 2, r)
	# Shards breaking out of the foot, leaning away from the main spike.
	var shards := 2 + look % 2
	var turn: float = r.call() * TAU
	for i in shards:
		var angle: float = turn + TAU * (i + 0.3 * (r.call() - 0.5)) / shards
		var outward := Vector3(cos(angle), 0.0, sin(angle))
		var lean := Basis(Vector3.UP.cross(outward).normalized(), 0.45 + 0.35 * r.call())
		var basis: Basis = lean * Basis(Vector3.UP, r.call() * TAU) * Basis.from_scale(Vector3.ONE * (0.32 + 0.18 * r.call()))
		_crag(st, Transform3D(basis, outward * 0.17 + Vector3.DOWN * 0.06), 5, r)
	# Rubble round the foot.
	var chunk := _sphere(1.0, 2.0, 5, 3)
	for i in 4:
		var angle: float = turn + TAU * (i + 0.5 + 0.4 * (r.call() - 0.5)) / 4.0
		var at: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * (0.28 + 0.12 * r.call())
		var size := Vector3(0.05 + 0.04 * r.call(), 0.03 + 0.03 * r.call(), 0.05 + 0.04 * r.call())
		var axis := _random_axis(r)
		_append_xf(st, chunk, Transform3D(Basis(axis, r.call() * TAU) * Basis.from_scale(size), at))
	return _end(st)


## One crooked spike of rock a metre tall on [param xf]: rings of
## [param sides] uneven corners narrowing up to an off-centre point, each ring's
## centre drifting from the last, and a ledge stepping in partway up.
static func _crag(st: SurfaceTool, xf: Transform3D, sides: int, r: Callable) -> void:
	# Heights, how wide (a share of the foot) and whether the side steps in there.
	var profile := [
		[-0.05, 1.0, false], [0.14, 0.86, false], [0.3, 0.74, true], [0.48, 0.52, false], [0.64, 0.4, r.call() > 0.4], [0.82, 0.22, false],
	]
	const FOOT := 0.3
	var spin: float = r.call() * TAU
	var angles: Array[float] = []
	angles.resize(sides)
	for i in sides:
		angles[i] = spin + TAU * (i + 0.45 * (r.call() - 0.5)) / sides
	# Each ring is [centre, corners].
	var rings := []
	var drift := Vector3.ZERO
	for level in profile:
		var y: float = level[0]
		var width: float = level[1]
		var ledge: bool = level[2]
		drift += Vector3(r.call() - 0.5, 0.0, r.call() - 0.5) * 0.07
		var centre := drift + Vector3.UP * y
		var corners := PackedVector3Array()
		corners.resize(sides)
		for i in sides:
			corners[i] = centre + Vector3(cos(angles[i]), (r.call() - 0.5) * 0.06, sin(angles[i])) * FOOT * width * (0.72 + 0.5 * r.call())
		rings.append([centre, corners])
		if ledge:
			# The ledge: the side steps in at the same height, leaving a shelf.
			var inner := PackedVector3Array()
			inner.resize(sides)
			for i in sides:
				inner[i] = centre + (corners[i] - centre) * (0.72 + 0.1 * r.call()) + Vector3.UP * 0.015
			rings.append([centre + Vector3.UP * 0.015, inner])
	var tip: Vector3 = drift + Vector3(r.call() - 0.5, 0.0, r.call() - 0.5) * 0.06 + Vector3.UP

	# Faces wound outward from the column's axis (and upward on a ledge's shelf).
	var face := func(a: Vector3, b: Vector3, c: Vector3, axis: Vector3) -> void:
		var mid := (a + b + c) / 3.0
		var radial := mid - axis
		radial.y = 0.0
		_tri(st, xf * a, xf * b, xf * c, xf.basis * (radial + Vector3.UP * 0.3))
	for k in rings.size() - 1:
		var lo: Array = rings[k]
		var hi: Array = rings[k + 1]
		var axis: Vector3 = (lo[0] + hi[0]) * 0.5
		var lo_corners: PackedVector3Array = lo[1]
		var hi_corners: PackedVector3Array = hi[1]
		for i in sides:
			var j := (i + 1) % sides
			face.call(lo_corners[i], hi_corners[i], hi_corners[j], axis)
			face.call(lo_corners[i], hi_corners[j], lo_corners[j], axis)
	var top_centre: Vector3 = rings[-1][0]
	var top: PackedVector3Array = rings[-1][1]
	var foot_centre: Vector3 = rings[0][0]
	var foot: PackedVector3Array = rings[0][1]
	for i in sides:
		var j := (i + 1) % sides
		face.call(top[i], top[j], tip, top_centre)
		_tri(st, xf * foot[i], xf * foot[j], xf * foot_centre, xf.basis * Vector3.DOWN)


## A shrine's stone, its foot on the origin, about 1.9 metres tall: a broad eight-sided dais
## of two steps, a tapering pillar banded twice, a flared capital, and three prongs curling up
## out of its rim and in again to cradle a gem at [constant SHRINE_CRADLE]; a little rubble
## lies round the foot.
static func shrine() -> ArrayMesh:
	var st := _begin()
	# The dais: two steps.
	_append(st, _cylinder(0.74, 0.78, 0.12, 8, 1), Vector3.UP * 0.06)
	_append(st, _cylinder(0.54, 0.58, 0.12, 8, 1), Vector3.UP * 0.18)
	# The pillar, a plinth at its foot and two bands up it.
	_append(st, _cylinder(0.36, 0.4, 0.1, 8, 1), Vector3.UP * 0.29)
	_append(st, _cylinder(0.21, 0.29, 0.86, 8, 1), Vector3.UP * 0.77)
	var band := _cylinder(1.0, 1.0, 0.05, 8, 1)
	_append_xf(st, band, Transform3D(Basis.from_scale(Vector3(0.3, 1.0, 0.3)), Vector3.UP * 0.5))
	_append_xf(st, band, Transform3D(Basis.from_scale(Vector3(0.25, 1.0, 0.25)), Vector3.UP * 1.0))
	# The capital, flaring out to a rim.
	_append(st, _cylinder(0.38, 0.22, 0.16, 8, 1), Vector3.UP * 1.28)
	_append(st, _cylinder(0.34, 0.38, 0.05, 8, 1), Vector3.UP * 1.385)
	# Three prongs curling up and in round the gem, each tipped with a point.
	for i in 3:
		var angle := i * TAU / 3.0 + PI / 6.0
		var outward := Vector3(cos(angle), 0.0, sin(angle))
		var across := Vector3.UP.cross(outward)
		var root := outward * 0.3 + Vector3.UP * 1.4
		var elbow := outward * 0.44 + Vector3.UP * 1.68
		var hook := outward * 0.34 + Vector3.UP * 1.98
		var tip := outward * 0.2 + Vector3.UP * 2.1
		_bar(st, root, elbow, 0.11, 0.08, across)
		_bar(st, elbow, hook, 0.09, 0.07, across)
		_append_xf(st, _cylinder(0.0, 0.045, (tip - hook).length(), 5, 1),
			Transform3D(_toward(tip - hook), (hook + tip) * 0.5))
	# Rubble round the foot.
	var chunk := _sphere(1.0, 2.0, 5, 3)
	# Each is [angle, reach, size].
	var rubble := [
		[0.6, 0.92, Vector3(0.09, 0.06, 0.07)], [2.5, 0.88, Vector3(0.06, 0.04, 0.08)], [4.3, 0.95, Vector3(0.08, 0.05, 0.06)],
	]
	for piece in rubble:
		var angle: float = piece[0]
		var reach: float = piece[1]
		var size: Vector3 = piece[2]
		_append_xf(st, chunk, Transform3D(Basis(Vector3.UP, angle * 2.0) * Basis.from_scale(size), Vector3(cos(angle), 0.02, sin(angle)) * reach))
	return _end(st)


static func _random_axis(r: Callable) -> Vector3:
	var v := Vector3(r.call() - 0.5, r.call() - 0.5, r.call() - 0.5).normalized()
	return v if v.length_squared() > 0.5 else Vector3.UP


## A bevelled plate (an eight-sided bar) from [param a] to [param b],
## [param width] across along [param across] and [param thick]
## through the third way.
static func _bar(st: SurfaceTool, a: Vector3, b: Vector3, width: float, thick: float, across: Vector3) -> void:
	var along := b - a
	var y := along.normalized()
	var x := (across - y * across.dot(y)).normalized()
	var z := x.cross(y)
	var basis := Basis(x * width, y * along.length(), z * thick) * Basis(Vector3.UP, PI / 8.0)
	_append_xf(st, _cylinder(0.5 / cos(PI / 8.0), 0.5 / cos(PI / 8.0), 1.0, 8, 1),
		Transform3D(basis, (a + b) * 0.5))


## The blade, its point on the origin and its base at [code]y = 0.7[/code]: an eight-sided section,
## a flat diamond near the point and the base and a groove (the fuller) sunk into both faces
## between, keeping its width to the shoulders, then tapering to the point.
static func _sword_blade(st: SurfaceTool) -> void:
	const HALF := 0.055
	const RIDGE := 0.016
	# Heights up the blade, how deep the fuller is there (a share of the ridge) and how wide.
	var levels := [
		[0.2, 0.0, 1.0], [0.28, 0.0, 1.0], [0.33, 0.7, 1.0], [0.62, 0.7, 1.0], [0.67, 0.0, 1.0], [0.7, 0.0, 1.08],
	]
	# Each ring runs anticlockwise seen from above (+Y), as (x, z) pairs.
	var ring := func(y: float, groove: float, width: float) -> PackedVector3Array:
		var h := HALF * width
		var side := RIDGE * 0.65
		var mid := RIDGE * (1.0 - groove)
		return PackedVector3Array([
			Vector3(h, y, 0.0), Vector3(0.35 * h, y, -side), Vector3(0.0, y, -mid), Vector3(-0.35 * h, y, -side),
			Vector3(-h, y, 0.0), Vector3(-0.35 * h, y, side), Vector3(0.0, y, mid), Vector3(0.35 * h, y, side),
		])
	# Outward from a side face: away from the blade's axis across the section, which holds
	# in the fuller too (its faces lean in, but still face out of the blade's face).
	var out := func(a: Vector3, b: Vector3) -> Vector3:
		var edge := b - a
		var normal := Vector3(edge.z, 0.0, -edge.x)
		var mid := (a + b) * 0.5
		return normal if normal.dot(Vector3(mid.x, 0.0, mid.z)) >= 0.0 else -normal
	var rings: Array[PackedVector3Array] = []
	for l in levels:
		rings.append(ring.call(l[0], l[1], l[2]))
	var tip := Vector3.ZERO
	for i in 8:
		var j := (i + 1) % 8
		var first := rings[0]
		_tri(st, tip, first[i], first[j], out.call(first[i], first[j]) + Vector3.DOWN * 0.1)
		for r in rings.size() - 1:
			var lo := rings[r]
			var hi := rings[r + 1]
			var outward: Vector3 = out.call(lo[i], lo[j]) + out.call(hi[i], hi[j])
			_tri(st, lo[i], hi[i], hi[j], outward)
			_tri(st, lo[i], hi[j], lo[j], outward)
	var top := rings[-1]
	var centre := Vector3(0.0, top[0].y, 0.0)
	for i in 8:
		_tri(st, centre, top[i], top[(i + 1) % 8], Vector3.UP)


## A small ward totem a metre tall on the origin: a tapering post, a crossbar with a knob at each end, an orb on top.
static func totem() -> ArrayMesh:
	var st := _begin()
	_append(st, _cylinder(0.08, 0.13, 0.8, 6, 1), Vector3.UP * 0.4)
	_append(st, _box(Vector3(0.5, 0.07, 0.07)), Vector3.UP * 0.66)
	for side in [-1.0, 1.0]:
		_append(st, _sphere(0.06, 0.12, 6, 3), Vector3(side * 0.26, 0.66, 0.0))
	_append(st, _cylinder(0.18, 0.18, 0.04, 8, 1), Vector3.UP * 0.02)
	_append(st, _sphere(0.12, 0.24, 8, 4), Vector3.UP * 0.9)
	return _end(st)


## A jaw trap lying open on the origin, 0.6 across: a flat disc ringed by eight teeth leaning out.
static func trap() -> ArrayMesh:
	var st := _begin()
	_append(st, _cylinder(0.3, 0.32, 0.06, 10, 1), Vector3.UP * 0.03)
	_append(st, _cylinder(0.08, 0.08, 0.08, 6, 1), Vector3.UP * 0.08)
	for i in 8:
		var angle := i * TAU / 8.0
		var way := Vector3(sin(angle), 0.0, cos(angle))
		var lean := Basis(Vector3.UP.cross(way).normalized(), -0.5)
		_append_xf(st, _cylinder(0.0, 0.04, 0.18, 4, 1),
			Transform3D(lean, way * 0.27 + Vector3.UP * 0.12))
	return _end(st)


## A rocket a metre and a half long along +Y, its tail on the origin: a body, a pointed nose, three fins.
static func rocket() -> ArrayMesh:
	var st := _begin()
	_append(st, _cylinder(0.16, 0.16, 1.0, 10, 1), Vector3.UP * 0.5)
	_append(st, _cylinder(0.0, 0.16, 0.45, 10, 1), Vector3.UP * 1.225)
	_append(st, _cylinder(0.12, 0.09, 0.12, 8, 1), Vector3.UP * -0.06)
	for i in 3:
		var turn := Basis(Vector3.UP, i * TAU / 3.0)
		_append_xf(st, _box(Vector3(0.03, 0.35, 0.26)), Transform3D(turn, turn * Vector3(0.0, 0.15, 0.2)))
	return _end(st)


## A lantern half a metre tall on the origin: a foot, a cage of four bars round its glass, a cap and a ring to hold it by.
static func lantern() -> ArrayMesh:
	var st := _begin()
	_append(st, _cylinder(0.14, 0.17, 0.06, 8, 1), Vector3.UP * 0.03)
	for i in 4:
		var angle := i * TAU / 4.0 + PI / 4.0
		_append(st, _box(Vector3(0.03, 0.3, 0.03)), Vector3(sin(angle) * 0.13, 0.21, cos(angle) * 0.13))
	_append(st, _cylinder(0.04, 0.17, 0.1, 8, 1), Vector3.UP * 0.41)
	var torus := TorusMesh.new()
	torus.inner_radius = 0.04
	torus.outer_radius = 0.07
	torus.rings = 8
	torus.ring_segments = 4
	_append_xf(st, torus, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.UP * 0.52))
	return _end(st)


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0xFFFFFFFF)
	return st


static func _end(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()


## A basis turning +Y (a cylinder's axis, its top end) to point along [param way].
static func _toward(way: Vector3) -> Basis:
	way = way.normalized()
	var axis := Vector3.UP.cross(way)
	if axis.length_squared() < 1e-6:
		return Basis.IDENTITY if way.y > 0.0 else Basis(Vector3.RIGHT, PI)
	return Basis(axis.normalized(), acos(clampf(Vector3.UP.dot(way), -1.0, 1.0)))


## A triangle wound so its front faces [param outward]; Godot's front faces wind
## clockwise as seen from outside.
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	if (b - a).cross(c - a).dot(outward) < 0.0:
		var swap := b
		b = c
		c = swap
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)


## Adds a primitive mesh's triangles at [param at].
static func _append(st: SurfaceTool, mesh: PrimitiveMesh, at: Vector3) -> void:
	_append_xf(st, mesh, Transform3D(Basis.IDENTITY, at))


static func _append_xf(st: SurfaceTool, mesh: PrimitiveMesh, transform: Transform3D) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for index in indices:
		st.add_vertex(transform * vertices[index])


# Helpers standing in for C#'s object initialisers (new CylinderMesh { ... } and so on).

static func _cylinder(top_radius: float, bottom_radius: float, height: float, radial_segments: int, rings: int, cap_top := true, cap_bottom := true) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	mesh.rings = rings
	mesh.cap_top = cap_top
	mesh.cap_bottom = cap_bottom
	return mesh


static func _sphere(radius: float, height: float, radial_segments: int, rings: int) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	mesh.rings = rings
	return mesh


static func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh
