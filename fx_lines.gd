class_name FxLines
extends RefCounted
## Lightning along segments: jittering strands of a white core in a blue sheath, with optional
## tendrils, reshaped every 0.06 s. Drawn [constant LIFT] metres above each end, so a line along the ground stands at chest height and one from the sky down to a
## spot on the ground is a strike.

## How far above each end a line is drawn.
const LIFT := 0.9
## A bolt bends about once every this many metres, at least BOLT_KINKS and at most MAX_KINKS times, so a long one (a strike from the sky) is as jagged as a short one rather than a few long rods.
const BOLT_KINKS := 4
const MAX_KINKS := 12
const KINK_SPACING := 1.5
## Each decorative tendril off a bolt is a twig of this many pieces.
const TENDRIL_PIECES := 2
const RESHAPE := 0.06


class Line extends FxItem:
	var strands: Array[MeshInstance3D] = []
	var tendrils: int = 0
	var thickness := 1.0
	## Each segment is [a, b].
	var segments: Array = []
	var first_strand: Array[int] = []
	var next_shape := 0.0


var kit: FxKit

var _pool: Array[Line] = []


func _init(kit: FxKit) -> void:
	self.kit = kit


## [param segments] is an Array of [a, b] pairs.
func spawn(segments: Array, life: float, tendrils: int, thickness := 1.0) -> FxHandle:
	var first: Array[int] = []
	first.resize(segments.size())
	var count := 0
	for i in segments.size():
		first[i] = count
		count += kinks_of(segments[i][0], segments[i][1]) + tendrils * TENDRIL_PIECES
	var line: Line = null
	for l in _pool:
		if not l.active and l.strands.size() == count:
			line = l
			break
	if line == null:
		line = make(count)
	line.begin(life)
	line.segments = segments
	line.first_strand = first
	line.tendrils = tendrils
	line.thickness = maxf(0.05, thickness)
	line.next_shape = 0.0
	for strand in line.strands:
		strand.visible = true
	_tick_line(line, 0.0)
	return FxHandle.new(line)


func tick(dt: float) -> void:
	for line in _pool:
		if line.active:
			_tick_line(line, dt)


static func _tick_line(line: Line, dt: float) -> void:
	line.age += dt
	if line.age >= line.life:
		line.active = false
		for strand in line.strands:
			strand.visible = false
		return
	light(line)
	if line.age < line.next_shape:
		return
	line.next_shape += RESHAPE
	for i in line.segments.size():
		var a: Vector3 = line.segments[i][0]
		var b: Vector3 = line.segments[i][1]
		shape_bolt(line.strands, line.first_strand[i], a, b, line.tendrils, line.thickness)


## Lightning flickers bright and dies fast.
static func light(line: Line) -> void:
	if line.segments.size() == 0:
		return
	var lo: Vector3 = line.segments[0][0]
	var hi: Vector3 = line.segments[0][0]
	for seg in line.segments:
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		lo = lo.min(a).min(b)
		hi = hi.max(a).max(b)
	var centre := FxKit.flat((lo + hi) * 0.5) + Vector3.UP * 0.9
	var reach := FxKit.flat(hi - lo).length() * 0.5 + 1.8
	var fade := clampf(minf(line.age / 0.1, (line.life - line.age) / 0.3), 0.0, 1.0)
	Fx.light(centre, reach, Color(0.55, 0.7, 1.0), randf_range(0.7, 1.2) * fade)


## A jagged bolt from a to b: kinks pushed sideways and up at random, one thin box per piece,
## each wrapped in a blue sheath a fixed rim wider (a child, so it follows the box). Then
## [param tendrils] tiny forked twigs sprouting off it at random; they grow anew
## with every reshape, so they flicker. Their core and sheath are about half the bolt's, so they read as finer
## offshoots of it. [param thickness] scales the bolt and twigs, sheaths and all.
static func kinks_of(a: Vector3, b: Vector3) -> int:
	return clampi(ceili(a.distance_to(b) / KINK_SPACING), BOLT_KINKS, MAX_KINKS)


static func shape_bolt(strands: Array[MeshInstance3D], first: int, a: Vector3, b: Vector3, tendrils: int, thickness: float) -> void:
	var along := b - a
	var side := Vector3.RIGHT if absf(along.normalized().y) > 0.95 else along.cross(Vector3.UP).normalized()
	var lift := Vector3.UP * LIFT
	var kinks := kinks_of(a, b)
	var points: Array[Vector3] = []
	points.resize(MAX_KINKS + 1)
	points[0] = a + lift
	for k in range(1, kinks + 1):
		var point := a.lerp(b, float(k) / kinks) + lift
		if k < kinks:
			point += side * randf_range(-0.35, 0.35) + Vector3.UP * randf_range(-0.2, 0.25)
		FxKit.lay(strands[first + k - 1], points[k - 1], point, randf_range(0.02, 0.035) * thickness, FxKit.SHEATH_RIM * thickness)
		points[k] = point

	var forward := along.normalized()
	for t in tendrils:
		var piece := randi_range(0, kinks - 1)
		var root := points[piece].lerp(points[piece + 1], randf())
		# Off to either side, leaning along the bolt a little and mostly drooping.
		var dir := (side * (-1.0 if randf() < 0.5 else 1.0) + forward * randf_range(-0.7, 0.7)
				+ Vector3.UP * randf_range(-0.7, 0.3)).normalized()
		# Mostly short, now and then one reaching further: squaring skews the spread short.
		# A long bolt's pieces are long, and its twigs grow with them, up to 2.5 times.
		var grow := clampf(points[piece].distance_to(points[piece + 1]) / 1.5, 1.0, 2.5)
		var reach := (0.08 + 0.45 * pow(randf(), 2.0)) * grow
		var kink := root + dir * reach * 0.5 + FxKit.jitter(reach * 0.25)
		var tip := root + dir * reach + FxKit.jitter(reach * 0.3)
		var width := randf_range(0.006, 0.012) * thickness
		var rim := FxKit.SHEATH_RIM * 0.6 * thickness
		var strand := first + kinks + t * TENDRIL_PIECES
		FxKit.lay(strands[strand], root, kink, width, rim)
		FxKit.lay(strands[strand + 1], kink, tip, width * 0.7, rim * 0.7)


func make(count: int) -> Line:
	var strands: Array[MeshInstance3D] = []
	strands.resize(count)
	for i in strands.size():
		strands[i] = kit.bolt_piece()
		kit.parent.add_child(strands[i])
	var line := Line.new()
	line.strands = strands
	_pool.append(line)
	return line
