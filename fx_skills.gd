class_name FxSkills
extends RefCounted
## Skills: each a short script of pieces (crescents, ground marks, columns, spheres and sparks
## drawn by fx_crescent, fx_disc, fx_column, fx_energy, fx_void, fx_streak, fx_mark and fx_glyph) under one root
## node standing where it is cast and facing the way it goes, with cues that call the library's
## other effects (blasts, patches, spikes, lightning) as it unfolds. Each piece shows over its
## own window of the skill's life and is posed every frame from how far through that it is.

var kit: FxKit
var world: FxWorld
# C#'s [code]Stage => world[/code].
var stage: FxWorld:
	get:
		return world


func _init(kit: FxKit, world: FxWorld) -> void:
	self.kit = kit
	self.world = world
	_tube.top_radius = 1.0
	_tube.bottom_radius = 1.0
	_tube.height = 1.0
	_tube.radial_segments = 32
	_tube.rings = 4
	_tube.cap_top = false
	_tube.cap_bottom = false
	_ghost.radius = 0.32
	_ghost.height = 1.7
	_ghost.radial_segments = 16
	_ghost.rings = 6


const GRAVITY := 14.0
const LIFT := FxKit.GROUND_LIFT


## A skill's colours: its body, its white-hot core and its deep shade.
class Tone:
	var main: Color
	var hot: Color
	var deep: Color

	func _init(main_: Color, hot_: Color, deep_: Color) -> void:
		main = main_
		hot = hot_
		deep = deep_

	func with_main(c: Color) -> Tone:
		return Tone.new(c, hot, deep)

	func with_hot(c: Color) -> Tone:
		return Tone.new(main, c, deep)

	func with_deep(c: Color) -> Tone:
		return Tone.new(main, hot, c)


static var CRIMSON := Tone.new(Color(0.92, 0.04, 0.07), Color(1.0, 0.5, 0.42), Color(0.38, 0.0, 0.03))
static var BLOOD := Tone.new(Color(0.75, 0.02, 0.04), Color(1.0, 0.35, 0.3), Color(0.25, 0.0, 0.01))
static var AZURE := Tone.new(Color(0.25, 0.65, 1.0), Color(0.9, 0.97, 1.0), Color(0.04, 0.15, 0.5))
static var SUN := Tone.new(Color(1.0, 0.6, 0.12), Color(1.0, 0.95, 0.72), Color(0.5, 0.14, 0.0))
static var STEEL := Tone.new(Color(0.68, 0.8, 1.0), Color(1.0, 1.0, 1.0), Color(0.18, 0.26, 0.5))
static var PHANTOM := Tone.new(Color(0.62, 0.35, 1.0), Color(0.95, 0.86, 1.0), Color(0.2, 0.05, 0.45))
static var DUST := Tone.new(Color(0.85, 0.64, 0.38), Color(1.0, 0.92, 0.75), Color(0.32, 0.2, 0.09))
static var RUBBLE := Tone.new(Color(0.5, 0.36, 0.22), Color(0.85, 0.7, 0.5), Color(0.2, 0.12, 0.05))
static var ARCANE := Tone.new(Color(0.8, 0.3, 1.0), Color(1.0, 0.86, 1.0), Color(0.3, 0.04, 0.5))
static var VOID := Tone.new(Color(0.62, 0.3, 1.0), Color(0.92, 0.78, 1.0), Color(0.03, 0.0, 0.07))
static var CHRONO := Tone.new(Color(0.55, 0.62, 1.0), Color(1.0, 0.9, 0.55), Color(0.1, 0.12, 0.42))
static var ICE := Tone.new(Color(0.55, 0.85, 1.0), Color(0.92, 0.98, 1.0), Color(0.08, 0.28, 0.6))
static var FLAME := Tone.new(Color(1.0, 0.42, 0.08), Color(1.0, 0.9, 0.55), Color(0.45, 0.05, 0.0))
static var GOLD := Tone.new(Color(1.0, 0.78, 0.3), Color(1.0, 0.97, 0.82), Color(0.5, 0.28, 0.04))
static var STORM := Tone.new(Color(0.45, 0.65, 1.0), Color(0.92, 0.96, 1.0), Color(0.08, 0.14, 0.5))
static var TOXIC := Tone.new(Color(0.42, 0.95, 0.2), Color(0.86, 1.0, 0.6), Color(0.07, 0.3, 0.02))
static var VERDANT := Tone.new(Color(0.45, 1.0, 0.55), Color(0.95, 1.0, 0.82), Color(0.04, 0.35, 0.14))
static var TIDE := Tone.new(Color(0.3, 0.65, 1.0), Color(0.86, 0.95, 1.0), Color(0.04, 0.14, 0.45))
static var RAGE := Tone.new(Color(1.0, 0.16, 0.08), Color(1.0, 0.55, 0.35), Color(0.4, 0.0, 0.0))
static var CRIT := Tone.new(Color(1.0, 0.5, 0.12), Color(1.0, 0.97, 0.82), Color(0.5, 0.07, 0.0))

# fx_disc, fx_column, fx_energy and fx_streak styles.
const SHOCK := 0
const RUNES := 1
const CRACKS := 2
const GLOW := 3
const SWIRL := 4
const TELEGRAPH := 5
const CONE := 6
const BAND := 7
const LIGHT := 0
const FIRE := 1
const SPIRAL := 2
const BEAM := 3
const ORB := 0
const HEXES := 1
const SHELL := 2
const STREAK := 0
const MOTE := 1
const STAR := 2
const SHOCK_FRONT := 0.8


class Piece:
	var node: GeometryInstance3D
	## C#'s [code]Pose[/code] delegate, a Callable [code](node, k, t)[/code]: poses a piece [param k]
	## (0..1) through its window, [param t] seconds in.
	var pose: Callable
	var start: float
	var life: float


class Cast extends FxItem:
	var root: Node3D
	var pieces: Array[Piece] = []
	# Each an Array [at, callable].
	var cues: Array = []
	var each: Array[Callable] = []
	var on_end: Array[Callable] = []
	var next_cue: int = 0
	var follow: Node3D = null


var _casts: Array[Cast] = []
var _materials: Dictionary = {}
var _fans: Dictionary = {}
var _tube := CylinderMesh.new()
var _ghost := CapsuleMesh.new()
# A lump of rock for whatever is thrown, dropped or sent rolling: one of the boulder models.
var _rock: ArrayMesh:
	get:
		return boulders[1]
# Rock and earth (fx_rock): blotched, flecked and banded, and never the same twice.
var _stone: ShaderMaterial = FxKit.shader("rock")


func spawn(skill: int, where: Vector3, facing: Vector3, radius: float, follow: Node3D) -> FxHandle:
	var flat := FxKit.flat(facing)
	var reach := flat.length()
	var forward := flat / reach if reach > 1e-4 else Vector3.BACK
	var root := Node3D.new()
	root.transform = Transform3D(Basis(Vector3.UP, atan2(forward.x, forward.z)), FxKit.flat(where))
	kit.parent.add_child(root)
	var cast := Cast.new()
	cast.root = root
	cast.follow = follow
	radius = maxf(radius, 0.2)
	# How far the skills that go somewhere go: facing's length, or 3 radii for a bare direction.
	var span := reach if reach > 1.0 else radius * 3.0
	match skill:
		FxSkill.CRIMSON_SLASH: crimson_slash(cast, radius)
		FxSkill.CROSS_SLASH: cross_slash(cast, radius)
		FxSkill.RISING_CLEAVE: rising_cleave(cast, radius)
		FxSkill.WHIRLWIND: whirlwind(cast, radius)
		FxSkill.PHANTOM_DASH: phantom_dash(cast, radius, reach)
		FxSkill.SHOCKWAVE: shockwave(cast, radius)
		FxSkill.ARCANE_BURST: arcane_burst(cast, radius)
		FxSkill.SINGULARITY: singularity(cast, radius)
		FxSkill.STASIS_DOME: stasis_dome(cast, radius)
		FxSkill.GLACIAL_BURST: glacial_burst(cast, radius)
		FxSkill.FLAME_PILLAR: flame_pillar(cast, radius)
		FxSkill.JUDGMENT: judgment(cast, radius)
		FxSkill.THUNDER_CALL: thunder_call(cast, radius)
		FxSkill.TOXIC_NOVA: toxic_nova(cast, radius)
		FxSkill.SHADOW_BLINK: shadow_blink(cast, reach)
		FxSkill.SANCTUARY: sanctuary(cast, radius)
		FxSkill.LEVEL_UP: level_up(cast, radius)
		FxSkill.RECALL: recall(cast, radius)
		FxSkill.BLOODRAGE: bloodrage(cast, radius)
		FxSkill.CRITICAL_STRIKE: critical_strike(cast, radius)
		_: more(skill, cast, radius, span)
	cast.cues.sort_custom(func(a, b): return a[0] < b[0])
	var life := 0.0
	for piece in cast.pieces:
		life = maxf(life, piece.start + piece.life)
	for cue_ in cast.cues:
		life = maxf(life, cue_[0] + 0.01)
	cast.begin(life)
	_casts.append(cast)
	_tick_cast(cast, 0.0)
	return FxHandle.new(cast)


func tick(dt: float) -> void:
	for i in range(_casts.size() - 1, -1, -1):
		var cast := _casts[i]
		if not _tick_cast(cast, dt):
			cast.active = false
			for done in cast.on_end:
				done.call()
			cast.root.queue_free()
			_casts.remove_at(i)


static func _tick_cast(cast: Cast, dt: float) -> bool:
	cast.age += dt
	if not cast.active or cast.age >= cast.life:
		return false
	if cast.follow != null:
		if is_instance_valid(cast.follow):
			cast.root.position = FxKit.flat(cast.follow.position)
		else:
			cast.follow = null
	while cast.next_cue < cast.cues.size() and cast.cues[cast.next_cue][0] <= cast.age:
		var cue_: Array = cast.cues[cast.next_cue]
		cast.next_cue += 1
		cue_[1].call()
	for piece in cast.pieces:
		var t := cast.age - piece.start
		var on := t >= 0.0 and t < piece.life
		piece.node.visible = on
		if on:
			piece.pose.call(piece.node, t / piece.life, t)
	for each in cast.each:
		each.call(cast.age)
	return true


# ---- The skills. Each is built in its root's space: +Z the way it faces, Y up, the ground at 0.

func crimson_slash(c: Cast, r: float) -> void:
	var swing := Transform3D(Basis(Vector3.FORWARD, deg_to_rad(-14.0)), Vector3(0.0, 0.95, -r * 0.15))
	var inner := Transform3D(Basis(Vector3.UP, deg_to_rad(8.0)) * swing.basis, swing.origin + Vector3.UP * 0.12)
	crescent(c, 0.0, 0.5, swing, r * 1.12, 170.0, BLOOD, 0.16, 0.2, 0.7)
	crescent(c, 0.0, 0.42, swing, r, 160.0, CRIMSON, 0.5, 0.22, 1.3)
	crescent(c, 0.03, 0.36, inner, r * 0.78, 140.0, CRIMSON.with_main(Color(1.0, 0.28, 0.16)), 0.28, 0.26)
	const DROPS := 18
	for i in DROPS:
		var k := (i + rand(0.0, 1.0)) / DROPS
		var angle := deg_to_rad(80.0 - 160.0 * k)
		var way := Vector3(sin(angle), 0.0, cos(angle))
		var from := swing * (way * r * rand(0.75, 1.0))
		var velocity := way * rand(3.0, 7.0) + Vector3(-way.z, 0.0, way.x) * rand(1.0, 3.0) + Vector3.UP * rand(1.0, 4.0)
		spark(c, 0.42 * 0.22 * k, rand(0.35, 0.6), BLOOD, from, velocity, GRAVITY, rand(0.06, 0.11), 0.05, 1.4)
	flare(c, 0.05, 0.2, STAR, CRIMSON, Vector3(0.0, 0.95, r * 0.8), 2.4)
	disc(c, 0.04, 0.6, GLOW, CRIMSON, Vector3(0.0, 0.0, r * 0.45), func(k): return r * 0.75, func(k): return fade(k, 0.1, 0.7) * 0.5)
	shine(c, Vector3(0.0, 1.0, r * 0.6), r * 1.5, CRIMSON.main, func(age): return 1.2 * maxf(0.0, 1.0 - age / 0.4))


func cross_slash(c: Cast, r: float) -> void:
	# Two diagonal swings round the same centre at the chest, one tilted each way about the
	# facing: arcs of two circles sharing that centre, so they cross straight in front. Each
	# starts high on its side and cuts down across the other.
	var chest := Vector3.UP * 1.3
	var reach := r * 0.85
	var cross := chest + Vector3.BACK * reach
	for i in 2:
		var basis := Basis(Vector3.BACK, deg_to_rad(45.0)) if i == 0 \
			else Basis(Vector3.BACK, deg_to_rad(-45.0)) * Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
		crescent(c, i * 0.12, 0.4, Transform3D(basis, chest), reach, 130.0, AZURE, 0.3, 0.28, 1.3)
	flare(c, 0.17, 0.26, STAR, AZURE, cross, 3.0)
	flare(c, 0.03, 0.14, MOTE, AZURE, cross, 1.2)
	disc(c, 0.17, 0.3, SHOCK, AZURE, cross, func(k): return 0.5 + r * 0.35 * out(k), func(k): return (1.0 - k) * 0.6, {basis = Basis(Vector3.RIGHT, PI / 2.0), band = 0.18})
	for i in 16:
		var way := Vector3(rand(-1.0, 1.0), rand(-0.6, 1.0), rand(-0.2, 0.6)).normalized()
		spark(c, 0.17, rand(0.2, 0.35), AZURE, cross, way * rand(8.0, 14.0), GRAVITY * 0.4, 0.07, 0.03)
	shine(c, cross, r * 1.5, AZURE.main, func(age): return 1.2 * bump(age, 0.18, 0.3))


func rising_cleave(c: Cast, r: float) -> void:
	# Upright along the facing: it starts low in front and sweeps up and over.
	var swing := Transform3D(Basis(Vector3.BACK, -PI / 2.0), Vector3(0.0, 0.3, r * 0.15))
	crescent(c, 0.0, 0.45, swing, r * 0.9, 150.0, SUN, 0.45, 0.25, 1.3)
	crescent(c, 0.02, 0.38, swing, r * 0.7, 130.0, SUN.with_main(Color(1.0, 0.85, 0.35)), 0.25, 0.28)
	var front := Vector3(0.0, 0.0, r * 0.6)
	disc(c, 0.03, 1.2, CRACKS, SUN, front, func(k): return r * 0.55, func(k): return fade(k, 0.05, 0.5), {progress = func(k): return k})
	column(c, 0.04, 0.35, LIGHT, SUN, front, func(k): return Vector2(0.4 * (1.0 + k), 3.5), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.5})
	for i in 16:
		var from := front + Vector3(rand(-0.5, 0.5), 0.1, rand(-r * 0.4, r * 0.3))
		spark(c, rand(0.03, 0.12), rand(0.4, 0.65), SUN, from, Vector3(rand(-1.5, 1.5), rand(6.0, 10.0), rand(0.5, 3.0)), GRAVITY, 0.07, 0.04)
	flare(c, 0.05, 0.22, STAR, SUN, Vector3(0.0, 1.6, r * 0.55), 2.4)
	shine(c, front + Vector3.UP, r * 1.4, SUN.main, func(age): return 1.3 * bump(age, 0.06, 0.4))


func whirlwind(c: Cast, r: float) -> void:
	const SPINS := 8.0
	const EVERY := 0.2
	for i in int(SPINS):
		var tilt := Basis(Vector3.RIGHT, deg_to_rad(7.0 if i % 2 == 0 else -7.0)) * Basis(Vector3.UP, i * 2.4)
		crescent(c, i * EVERY, 0.32, Transform3D(tilt, Vector3.UP * (0.8 + 0.12 * (i % 3))), r, 360.0, STEEL, 0.32, 0.5, 1.1)
	var life := SPINS * EVERY + 0.15
	disc(c, 0.0, life, SWIRL, DUST, Vector3.ZERO, func(k): return r * 1.05, func(k): return fade(k, 0.08, 0.15) * 0.75, {spin = -6.0})
	disc(c, 0.0, life, GLOW, STEEL, Vector3.ZERO, func(k): return r * 0.9, func(k): return fade(k, 0.08, 0.15) * 0.3)
	for i in 26:
		var angle := rand(0.0, TAU)
		var way := Vector3(sin(angle), 0.0, cos(angle))
		var spin := Vector3(way.z, 0.0, -way.x)
		spark(c, rand(0.0, life - 0.4), 0.4, DUST, way * r * 0.9 + Vector3.UP * 0.15, spin * 5.0 + way * 2.0 + Vector3.UP * 1.5, GRAVITY * 0.3, 0.12, 0.06, 0.8)
	shine(c, Vector3.UP, r * 1.4, STEEL.main, func(age): return 0.6 * fade(age / life, 0.05, 0.2))


func phantom_dash(c: Cast, width: float, length: float) -> void:
	const ARRIVE := 0.18
	length = maxf(length, 1.0)
	var w := maxf(width, 0.6)
	var end := Vector3(0.0, 0.0, length)
	disc(c, 0.0, 0.35, SHOCK, PHANTOM, Vector3.ZERO, func(k): return w * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.2})
	disc(c, 0.0, 0.7, GLOW, PHANTOM, Vector3(0.0, 0.0, length / 2.0), func(k): return 1.0, func(k): return fade(k, 0.15, 0.6) * 0.8, {stretch = Vector3(w * 0.45, 1.0, length / 2.0)})
	for i in 16:
		var where := Vector3(rand(-w / 2.0, w / 2.0), rand(0.3, 1.8), rand(0.5, length))
		var long := rand(1.5, 3.5)
		var start := where.z / length * ARRIVE
		line(c, start, 0.3, PHANTOM, func(k): return where + Vector3.BACK * k * 0.6, func(k): return Vector3.BACK * long * (1.0 - k * 0.5), 0.05, func(k): return 1.0 - k)
	const GHOSTS := 4
	for i in GHOSTS:
		var where := Vector3(0.0, 0.85, length * (i + 1) / (GHOSTS + 1))
		globe(c, "energy", SHELL, where.z / length * ARRIVE, 0.45, PHANTOM, func(k): return where, func(k): return 1.0, func(k): return (1.0 - k) * 0.9, {mesh = _ghost})
	crescent(c, ARRIVE, 0.36, Transform3D(Basis(Vector3.FORWARD, deg_to_rad(10.0)), end + Vector3.UP * 0.9), w * 1.5 + 0.8, 230.0, PHANTOM, 0.35, 0.28, 1.2)
	disc(c, ARRIVE, 0.35, SHOCK, PHANTOM, end, func(k): return (w * 1.5 + 0.8) * out(k), func(k): return 1.0 - k, {band = 0.15})
	flare(c, ARRIVE, 0.22, STAR, PHANTOM, end + Vector3.UP * 0.9, 2.2)
	shine(c, end + Vector3.UP, 4.0, PHANTOM.main, func(age): return bump(age, ARRIVE, 0.35))


func shockwave(c: Cast, r: float) -> void:
	disc(c, 0.0, 0.55, SHOCK, DUST, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k * k, {band = 0.16, gain = 1.4})
	disc(c, 0.08, 0.5, SHOCK, DUST, Vector3.ZERO, func(k): return r * 0.75 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.2})
	disc(c, 0.0, 1.6, CRACKS, SUN, Vector3.ZERO, func(k): return r * 0.7, func(k): return fade(k, 0.03, 0.4), {progress = func(k): return k})
	flare(c, 0.0, 0.2, STAR, DUST, Vector3.UP * 0.3, 2.6)
	for i in 22:
		var way := around(rand(0.0, TAU))
		spark(c, rand(0.0, 0.08), rand(0.5, 0.8), RUBBLE, way * rand(0.2, 0.8), way * rand(3.0, 7.0) + Vector3.UP * rand(4.0, 8.0), GRAVITY * 1.2, rand(0.1, 0.16), 0.02)
	for i in 10:
		var way := around(rand(0.0, TAU))
		var far := rand(0.5, 0.9) * r
		var size := rand(0.9, 1.5)
		flare(c, rand(0.02, 0.1), rand(0.6, 0.9), MOTE, DUST, func(k): return way * far * out(k) + Vector3.UP * (0.3 + k * 0.5), func(k): return size * (0.6 + k), func(k): return (1.0 - k) * 0.45)
	shine(c, Vector3.UP * 0.5, r * 1.5, DUST.main, func(age): return maxf(0.0, 1.0 - age / 0.4))


func arcane_burst(c: Cast, r: float) -> void:
	const GATHER := 0.45
	var heart := Vector3.UP * 1.2
	disc(c, 0.0, 1.2, RUNES, ARCANE, Vector3.ZERO, func(k): return r * 0.8, func(k): return fade(k, 0.05, 0.3), {progress = func(k): return k * 2.5})
	globe(c, "energy", ORB, 0.0, GATHER + 0.03, ARCANE, func(k): return heart, func(k): return 0.15 + 0.45 * k * k, func(k): return 0.6 + 0.6 * k)
	for i in 18:
		var from := heart + FxKit.random_direction() * r * rand(0.8, 1.2)
		var start := rand(0.0, 0.2)
		flare(c, start, GATHER - start, MOTE, ARCANE, func(k): return from.lerp(heart, k * k), func(k): return 0.3 * (1.0 - k * 0.5), func(k): return fade(k, 0.2, 0.0))
	globe(c, "energy", SHELL, GATHER, 0.35, ARCANE, func(k): return heart, func(k): return 0.5 + r * 0.85 * out(k), func(k): return (1.0 - k) * (1.0 - k) * 1.4)
	disc(c, GATHER, 0.45, SHOCK, ARCANE, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.15, gain = 1.3})
	flare(c, GATHER, 0.28, STAR, ARCANE, heart, 3.6)
	for i in 22:
		spark(c, GATHER, rand(0.3, 0.5), ARCANE, heart, FxKit.random_direction() * rand(8.0, 14.0), 3.0, 0.07, 0.03)
	shine(c, heart, r * 1.6, ARCANE.main, func(age): return 0.4 * age / GATHER if age < GATHER else 1.6 * maxf(0.0, 1.0 - (age - GATHER) / 0.4))


func singularity(c: Cast, r: float) -> void:
	const COLLAPSE := 2.1
	const GONE := 2.3
	var heart := Vector3.UP * 1.2
	var size := func(k: float) -> float:
		var t := k * GONE
		var grow := out(minf(t / 0.25, 1.0))
		var shrink := 1.0 - (t - COLLAPSE) / (GONE - COLLAPSE) if t > COLLAPSE else 1.0
		return 0.6 * grow * shrink * (1.0 + 0.06 * sin(t * 14.0))
	globe(c, "energy", ORB, 0.0, GONE, VOID, func(k): return heart, func(k): return size.call(k) * 1.35, func(k): return 0.5)
	globe(c, "void", 0, 0.0, GONE, VOID, func(k): return heart, size, func(k): return 1.0)
	disc(c, 0.0, GONE, SWIRL, VOID, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.08, 0.06), {spin = 4.0, gain = 1.2})
	const STREAKS := 44
	for i in STREAKS:
		var angle := rand(0.0, TAU)
		var start := i * (COLLAPSE - 0.5) / STREAKS
		var from := r * rand(0.8, 1.05)
		var path := func(k: float) -> Vector3:
			var a := angle + k * 2.2
			var reach := from * (1.0 - k * k)
			return around(a) * reach + Vector3.UP * lerpf(0.2, heart.y, k * k)
		line(c, start, 0.55, VOID, path, func(k): return (path.call(minf(k + 0.06, 1.0)) - path.call(k)).normalized() * (0.4 + k * 0.8), 0.06, func(k): return fade(k, 0.2, 0.15))
	cue(c, GONE, func(): world.explosion(at(c, heart), r * 0.6, VOID.main, FxBurst.DOME))
	flare(c, GONE - 0.05, 0.3, STAR, VOID, heart, 3.6)
	disc(c, GONE, 0.4, SHOCK, VOID, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.15})
	shine(c, heart, r * 1.4, VOID.main, func(age): return 0.35 if age < GONE else 1.5 * maxf(0.0, 1.0 - (age - GONE) / 0.3))


func stasis_dome(c: Cast, r: float) -> void:
	const LIFE := 3.0
	globe(c, "energy", HEXES, 0.0, LIFE, CHRONO, func(k): return Vector3.ZERO, func(k): return r * overshoot(minf(k * LIFE / 0.22, 1.0)), func(k): return fade(k, 0.02, 0.1), {gain = 1.1})
	disc(c, 0.0, LIFE, RUNES, CHRONO, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.02, 0.1), {progress = func(k): return k * LIFE / 0.35})
	disc(c, 0.0, LIFE, GLOW, CHRONO, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.02, 0.1) * 0.4)
	disc(c, 0.0, 0.3, SHOCK, CHRONO, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.4})
	for i in 26:
		var where := around(rand(0.0, TAU)) * r * 0.85 * sqrt(rand(0.0, 1.0))
		where.y = rand(0.3, r * 0.6)
		var wander := FxKit.random_direction() * 0.08
		var phase := rand(0.0, TAU)
		var star := i % 3 == 0
		flare(c, rand(0.1, 0.4), LIFE - 0.45, STAR if star else MOTE, CHRONO, func(k): return where + wander * k, func(k): return 0.7 if star else 0.22,
			func(k): return fade(k, 0.1, 0.1) * (0.6 + 0.4 * sin(k * 20.0 + phase)))
	shine(c, Vector3.UP, r * 1.3, CHRONO.main, func(age): return 0.5 * fade(age / LIFE, 0.05, 0.1))


func glacial_burst(c: Cast, r: float) -> void:
	disc(c, 0.0, 0.5, SHOCK, ICE, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.4})
	disc(c, 0.06, 0.5, SHOCK, ICE, Vector3.ZERO, func(k): return r * 0.7 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.2})
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), r * 1.05, 2.5, FxTheme.of(FxElement.FROST), FxGround.FROST))
	for ring in 2:
		var count := 11 if ring == 0 else 5
		var far := r * (0.8 if ring == 0 else 0.38)
		var turn := rand(0.0, TAU)
		for i in count:
			var way := around(turn + i * TAU / count + rand(-0.15, 0.15))
			var delay := far / r * 0.25
			var height := rand(0.9, 1.5) * (1.0 if ring == 0 else 1.2)
			cue(c, 0.0, func(): world.spike(at(c, way * far), c.root.basis * way, height, FxSpike.ICE, delay))
	for i in 24:
		var way := around(rand(0.0, TAU))
		spark(c, rand(0.0, 0.1), rand(0.4, 0.7), ICE, way * 0.3 + Vector3.UP * 0.4, way * rand(5.0, 10.0) + Vector3.UP * rand(3.0, 7.0), GRAVITY, 0.07, 0.035)
	for i in 16:
		var where := around(rand(0.0, TAU)) * r * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(0.5, 2.0)
		flare(c, rand(0.1, 0.5), 1.0, MOTE, ICE, func(k): return where + Vector3.DOWN * k * 0.6, func(k): return 0.18, func(k): return fade(k, 0.2, 0.4))
	flare(c, 0.0, 0.25, STAR, ICE, Vector3.UP * 0.6, 3.0)
	shine(c, Vector3.UP, r * 1.5, ICE.main, func(age): return 1.2 * maxf(0.0, 1.0 - age / 0.6))


func flame_pillar(c: Cast, r: float) -> void:
	const ERUPT := 0.5
	disc(c, 0.0, ERUPT + 0.05, TELEGRAPH, FLAME, Vector3.ZERO, func(k): return r, func(k): return 0.9, {progress = func(k): return k * 1.05})
	column(c, ERUPT, 1.0, FIRE, FLAME, Vector3.ZERO, func(k): return Vector2(r * (0.42 + 0.12 * k), 7.0 * out(minf(k / 0.12, 1.0))),
		func(k): return fade(k, 0.02, 0.45), {erode = func(k): return maxf(0.0, (k - 0.55) * 1.6), gain = 1.6, speed = 1.8})
	column(c, ERUPT, 0.45, LIGHT, FLAME, Vector3.ZERO, func(k): return Vector2(r * 0.25, 9.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.4})
	cue(c, ERUPT, func():
		world.explosion(at(c, Vector3.ZERO), r, FxTheme.of(FxElement.FIRE), FxBurst.FIRE)
		world.patch(at(c, Vector3.ZERO), r * 0.8, 2.5, FxTheme.of(FxElement.FIRE), FxGround.FIRE)
	)
	for i in 26:
		var from := around(rand(0.0, TAU)) * r * 0.5 * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(0.2, 2.0)
		var way := FxKit.flat(from).normalized()
		spark(c, ERUPT + rand(0.0, 0.4), rand(0.6, 1.0), FLAME, from, way * rand(1.0, 3.0) + Vector3.UP * rand(5.0, 10.0), GRAVITY * 0.4, 0.07, 0.035)
	shine(c, Vector3.UP * 2.0, r * 2.0, FLAME.main, func(age): return 0.15 if age < ERUPT else 1.8 * maxf(0.0, 1.0 - (age - ERUPT) / 1.0))


func judgment(c: Cast, r: float) -> void:
	const STRIKE := 0.6
	disc(c, 0.0, 1.6, RUNES, GOLD, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.03, 0.3), {progress = func(k): return k * 1.6 / 0.5, gain = 1.2})
	disc(c, 0.0, STRIKE + 0.1, GLOW, GOLD, Vector3.ZERO, func(k): return r * 0.9, func(k): return k * 0.6)
	for i in 18:
		var land := around(rand(0.0, TAU)) * r * 0.8 * sqrt(rand(0.0, 1.0))
		var high := rand(5.0, 8.0)
		var start := rand(0.0, 0.25)
		line(c, start, STRIKE - start, GOLD, func(k): return land + Vector3.UP * high * (1.0 - k * k), func(k): return Vector3.DOWN * 1.2, 0.07, func(k): return fade(k, 0.2, 0.05))
	column(c, STRIKE, 0.7, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(r * lerpf(0.6, 0.3, k), 16.0), func(k): return fade(k, 0.02, 0.6), {gain = 1.8, speed = -1.5})
	cue(c, STRIKE, func(): world.explosion(at(c, Vector3.UP * 0.3), r * 0.8, FxTheme.of(FxElement.HOLY), FxBurst.DOME))
	disc(c, STRIKE, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	flare(c, STRIKE, 0.3, STAR, GOLD, Vector3.UP * 1.0, 4.0)
	for i in 18:
		var way := around(rand(0.0, TAU))
		spark(c, STRIKE, rand(0.4, 0.7), GOLD, way * rand(0.0, r * 0.4) + Vector3.UP * 0.2, way * rand(2.0, 5.0) + Vector3.UP * rand(6.0, 10.0), GRAVITY, 0.07, 0.035)
	shine(c, Vector3.UP * 1.5, r * 2.0, GOLD.main, func(age): return 0.4 * age / STRIKE if age < STRIKE else 2.0 * maxf(0.0, 1.0 - (age - STRIKE) / 0.6))


func thunder_call(c: Cast, r: float) -> void:
	const BOLTS := 7
	disc(c, 0.0, 1.7, RUNES, STORM, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.03, 0.2), {progress = func(k): return k * 1.7 / 0.25})
	disc(c, 0.0, 1.7, GLOW, STORM, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.1, 0.2) * 0.35)
	var times: Array[float] = []
	times.resize(BOLTS)
	var spots: Array[Vector3] = []
	spots.resize(BOLTS)
	for i in BOLTS:
		var moment := 0.25 + i * 0.17 + rand(-0.03, 0.03)
		var spot := around(rand(0.0, TAU)) * r * 0.85 * sqrt((i + rand(0.2, 0.8)) / BOLTS)
		times[i] = moment
		spots[i] = spot
		cue(c, moment, func(): world.lightning([[at(c, spot) + Vector3.UP * 12.0, at(c, spot)]], 0.18, 10, 0.8))
		disc(c, moment, 0.3, SHOCK, STORM, spot, func(k): return 1.4 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
		disc(c, moment, 1.0, CRACKS, STORM, spot, func(k): return 0.9, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
		flare(c, moment, 0.18, STAR, STORM, spot + Vector3.UP * 0.3, 1.8)
		for j in 6:
			var way := around(rand(0.0, TAU))
			spark(c, moment, rand(0.2, 0.35), STORM, spot + Vector3.UP * 0.1, way * rand(3.0, 6.0) + Vector3.UP * rand(3.0, 6.0), GRAVITY, 0.05, 0.03)
	shine(c, Vector3.UP, r * 1.4, STORM.main, func(age):
		var lit := 0.2
		for moment in times:
			lit += 1.6 * bump(age, moment, 0.2)
		return lit
	)


func toxic_nova(c: Cast, r: float) -> void:
	disc(c, 0.0, 0.7, SHOCK, TOXIC, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.3, gain = 1.5})
	disc(c, 0.1, 0.6, SHOCK, TOXIC, Vector3.ZERO, func(k): return r * 0.7 * out(k), func(k): return (1.0 - k) * 0.6, {band = 0.3})
	cue(c, 0.05, func(): world.patch(at(c, Vector3.ZERO), r * 0.9, 3.0, FxTheme.of(FxElement.POISON), FxGround.POISON))
	for i in 20:
		var way := around(rand(0.0, TAU))
		var far := r * rand(0.55, 1.0)
		var size := rand(0.8, 1.4)
		flare(c, rand(0.0, 0.1), rand(0.8, 1.2), MOTE, TOXIC, func(k): return way * far * out(k) + Vector3.UP * (0.4 + 0.5 * k), func(k): return size * (0.7 + 0.6 * k), func(k): return (1.0 - k) * 0.55, 0.8)
	for i in 18:
		var way := around(rand(0.0, TAU))
		spark(c, rand(0.0, 0.1), rand(0.4, 0.65), TOXIC, way * 0.3 + Vector3.UP * 0.3, way * rand(4.0, 8.0) + Vector3.UP * rand(3.0, 6.0), GRAVITY, 0.09, 0.03)
	flare(c, 0.0, 0.22, STAR, TOXIC, Vector3.UP * 0.5, 2.6)
	shine(c, Vector3.UP, r * 1.5, TOXIC.main, func(age): return 1.2 * maxf(0.0, 1.0 - age / 0.7))


func shadow_blink(c: Cast, length: float) -> void:
	const APPEAR := 0.12
	length = maxf(length, 1.0)
	var from := Vector3.UP * 0.9
	var to := Vector3(0.0, 0.9, length)
	globe(c, "void", 0, 0.0, 0.16, VOID, func(k): return from, func(k): return 0.75 * (1.0 - k * k), func(k): return 1.0)
	globe(c, "energy", SHELL, 0.0, 0.3, PHANTOM, func(k): return from, func(k): return 0.9 * (1.0 - k * 0.6), func(k): return 1.0 - k)
	globe(c, "void", 0, APPEAR, 0.3, VOID, func(k): return to, func(k): return 0.85 * out(minf(k * 2.5, 1.0)) * (1.0 - k * 0.3), func(k): return 1.0 - maxf(0.0, k - 0.4) / 0.6)
	globe(c, "energy", SHELL, APPEAR, 0.35, PHANTOM, func(k): return to, func(k): return 0.6 + 0.8 * out(k), func(k): return 1.0 - k)
	for pair in [[Vector3.ZERO, 0.0], [FxKit.flat(to), APPEAR]]:
		var where: Vector3 = pair[0]
		var start: float = pair[1]
		disc(c, start, 0.4, SHOCK, PHANTOM, where, func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.3})
		for i in 14:
			var dir := FxKit.random_direction()
			var way := Vector3(dir.x, rand(0.1, 1.0), dir.z)
			var spot := where + Vector3.UP * 0.9
			var push := way.normalized() * rand(1.0, 2.0)
			var size := rand(0.25, 0.5)
			flare(c, start, rand(0.4, 0.6), MOTE, PHANTOM, func(k): return spot + push * out(k), func(k): return size * (1.0 - k * 0.5), func(k): return 1.0 - k)
	for i in 8:
		var side := Vector3(rand(-0.3, 0.3), rand(-0.4, 0.4), 0.0)
		line(c, 0.04, 0.16, PHANTOM, func(k): return from + side + Vector3.BACK * length * (0.2 + 0.6 * k), func(k): return Vector3.BACK * length * 0.35, 0.03, func(k): return 1.0 - k)
	flare(c, APPEAR, 0.2, STAR, PHANTOM, to, 1.8)
	shine(c, to, 3.0, PHANTOM.main, func(age): return bump(age, APPEAR, 0.3))


func sanctuary(c: Cast, r: float) -> void:
	const LIFE := 3.2
	disc(c, 0.0, LIFE, RUNES, VERDANT, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.02, 0.1), {progress = func(k): return k * LIFE / 0.45})
	disc(c, 0.0, LIFE, GLOW, VERDANT, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.05, 0.1) * (0.45 + 0.1 * sin(k * 25.0)))
	disc(c, 0.0, 0.45, SHOCK, VERDANT, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.2})
	column(c, 0.05, LIFE - 0.05, LIGHT, VERDANT, Vector3.ZERO, func(k): return Vector2(r, 2.2), func(k): return fade(k, 0.08, 0.12) * 0.55, {speed = 0.6})
	for i in 40:
		var where := around(rand(0.0, TAU)) * r * 0.95 * sqrt(rand(0.0, 1.0))
		var rise := rand(1.8, 3.0)
		var sway := rand(0.0, TAU)
		var star := i % 4 == 0
		flare(c, rand(0.0, LIFE - 1.3), rand(0.9, 1.3), STAR if star else MOTE, VERDANT,
			func(k): return where + Vector3.UP * (0.1 + rise * k) + Vector3(sin(sway + k * 6.0), 0.0, cos(sway + k * 6.0)) * 0.15,
			func(k): return 0.55 if star else 0.22, func(k): return fade(k, 0.2, 0.4))
	shine(c, Vector3.UP, r * 1.3, VERDANT.main, func(age): return 0.6 * fade(age / LIFE, 0.05, 0.1))


func level_up(c: Cast, r: float) -> void:
	var head := Vector3.UP * 2.2
	column(c, 0.0, 1.4, SPIRAL, GOLD, Vector3.ZERO, func(k): return Vector2(0.85 + 0.2 * k, 3.4 * out(minf(k / 0.35, 1.0))), func(k): return fade(k, 0.05, 0.45), {twist = 1.6, speed = 1.4, gain = 1.5})
	column(c, 0.0, 0.8, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(0.6, 4.5), func(k): return fade(k, 0.05, 0.7) * 0.9, {gain = 1.3})
	disc(c, 0.0, 1.2, GLOW, GOLD, Vector3.ZERO, func(k): return 1.5, func(k): return fade(k, 0.05, 0.6) * 0.8)
	disc(c, 0.05, 0.6, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	disc(c, 0.2, 0.6, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 0.7 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.12})
	flare(c, 0.1, 0.5, STAR, GOLD, func(k): return head, func(k): return 3.8 * (1.0 - k * 0.4), func(k): return fade(k, 0.1, 0.6))
	for i in 26:
		var angle := rand(0.0, TAU)
		var rise := rand(2.2, 3.4)
		flare(c, rand(0.0, 0.5), rand(0.7, 1.0), MOTE, GOLD, func(k): return around(angle + k * 4.0) * (0.9 - 0.3 * k) + Vector3.UP * rise * out(k), func(k): return 0.24, func(k): return fade(k, 0.1, 0.4))
	for i in 10:
		var flat_way := around(i * TAU / 10.0)
		var way := Vector3(flat_way.x, rand(-0.2, 0.4), flat_way.z)
		flare(c, 0.15, 0.6, STAR, GOLD, func(k): return head + way * 1.8 * out(k), func(k): return 0.8, func(k): return 1.0 - k)
	shine(c, head, 5.0, GOLD.main, func(age): return 1.4 * maxf(0.0, 1.0 - age / 1.2))


func recall(c: Cast, r: float) -> void:
	const FLASH := 2.4
	disc(c, 0.0, FLASH + 0.1, RUNES, TIDE, Vector3.ZERO, func(k): return 1.5, func(k): return fade(k, 0.02, 0.03), {progress = func(k): return k * (FLASH + 0.1) / 0.6, gain = 1.2})
	disc(c, 0.0, FLASH + 0.1, SWIRL, TIDE, Vector3.ZERO, func(k): return 1.6, func(k): return 0.2 + 0.8 * k, {spin = 3.0})
	column(c, 0.0, FLASH + 0.05, SPIRAL, TIDE, Vector3.ZERO, func(k): return Vector2(0.9 - 0.15 * k, 2.6), func(k): return 0.25 + 0.85 * k * k, {twist = 1.3, speed = 1.2})
	const MOTES := 32
	for i in MOTES:
		var angle := rand(0.0, TAU)
		flare(c, i * (FLASH - 0.6) / MOTES, 0.7, MOTE, TIDE, func(k): return around(angle + k * 3.0) * 1.3 * (1.0 - 0.6 * k) + Vector3.UP * 2.4 * k * k, func(k): return 0.22, func(k): return fade(k, 0.2, 0.3))
	column(c, FLASH, 0.4, LIGHT, TIDE, Vector3.ZERO, func(k): return Vector2(0.9 * (1.0 - k * 0.5), 14.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 2.0, speed = -2.0})
	flare(c, FLASH, 0.3, STAR, TIDE, Vector3.UP * 1.2, 4.0)
	disc(c, FLASH, 0.45, SHOCK, TIDE, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	shine(c, Vector3.UP, 4.0, TIDE.main, func(age): return 0.2 + 0.5 * age / FLASH if age < FLASH else 2.0 * maxf(0.0, 1.0 - (age - FLASH) / 0.4))


func bloodrage(c: Cast, r: float) -> void:
	const LIFE := 2.6
	disc(c, 0.0, 0.45, SHOCK, RAGE, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.5})
	disc(c, 0.0, 1.2, CRACKS, RAGE, Vector3.ZERO, func(k): return 1.7, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	flare(c, 0.0, 0.25, STAR, RAGE, Vector3.UP * 1.0, 3.0)
	column(c, 0.05, LIFE - 0.05, FIRE, RAGE, Vector3.ZERO, func(k): return Vector2(0.75, 2.4 * out(minf(k * 8.0, 1.0))), func(k): return fade(k, 0.03, 0.15), {gain = 0.9, speed = 1.6})
	disc(c, 0.0, LIFE, GLOW, RAGE, Vector3.ZERO, func(k): return 1.5, func(k): return fade(k, 0.03, 0.15) * (0.55 + 0.2 * sin(k * 30.0)))
	for i in 34:
		var from := around(rand(0.0, TAU)) * rand(0.3, 0.9) + Vector3.UP * rand(0.1, 0.6)
		spark(c, rand(0.0, LIFE - 0.6), rand(0.5, 0.8), RAGE, from, FxKit.flat(from) * 0.6 + Vector3.UP * rand(2.5, 5.0), -1.0, 0.06, 0.06)
	shine(c, Vector3.UP, 3.5, RAGE.main, func(age): return 1.5 if age < 0.3 else 0.6 * fade(age / LIFE, 0.0, 0.15))


func critical_strike(c: Cast, r: float) -> void:
	var hit_at := Vector3(0.0, 1.0, r * 0.3)
	flare(c, 0.0, 0.26, STAR, CRIT, func(k): return hit_at, func(k): return 3.4 * (0.7 + 0.3 * out(k)), func(k): return 1.0 - k * k)
	flare(c, 0.0, 0.12, MOTE, CRIT, hit_at, 1.6)
	for i in 14:
		var way := Vector3(rand(-1.0, 1.0), rand(-0.7, 1.0), rand(0.0, 0.5)).normalized()
		var long := rand(1.2, 2.2)
		line(c, 0.0, rand(0.16, 0.24), CRIT, func(k): return hit_at + way * (0.3 + 2.2 * out(k)), func(k): return way * long * (1.0 - k * 0.8), 0.14, func(k): return 1.0 - k)
	var slash := Basis(Vector3.BACK, deg_to_rad(-30.0)) * Basis(Vector3.RIGHT, PI / 2.0)
	crescent(c, 0.0, 0.26, Transform3D(slash, hit_at - slash * Vector3.BACK * 1.8), 1.8, 90.0, CRIT, 0.18, 0.25, 1.3)
	disc(c, 0.0, 0.3, SHOCK, CRIT, hit_at, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {basis = Basis(Vector3.RIGHT, PI / 2.0), band = 0.16, gain = 1.2})
	disc(c, 0.02, 0.4, SHOCK, CRIT, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14})
	for i in 16:
		spark(c, 0.0, rand(0.3, 0.5), CRIT, hit_at, Vector3(rand(-1.0, 1.0), rand(0.0, 1.0), rand(-0.3, 0.8)).normalized() * rand(6.0, 11.0), GRAVITY, 0.06, 0.03)
	shine(c, hit_at, 4.0, CRIT.main, func(age): return 1.8 * maxf(0.0, 1.0 - age / 0.3))


# ---- Pieces.

## A crescent sweeping over its window: a fan of [param arc] degrees and [param radius], its hub and plane placed by [param place].
## (C# had two overloads, merged here: [param place] is a Transform3D, or a Callable
## [code]k -> Transform3D[/code] for a crescent whose hub and plane move over its window.)
func crescent(c: Cast, start: float, life: float, place: Variant, radius: float, arc: float, tone: Tone, thick: float, sweep: float, gain := 1.0) -> void:
	var placed: Callable
	if place is Callable:
		placed = place
	else:
		var fixed: Transform3D = place
		placed = func(_k): return fixed
	var mat := material("crescent", 0, tone, gain, ["uThick", thick], ["uSweep", sweep])
	var scale := Basis.from_scale(Vector3.ONE * radius)
	add(c, fan(roundi(minf(arc, 360.0))), mat, start, life, func(n, k, _t):
		var p: Transform3D = placed.call(k)
		n.transform = Transform3D(p.basis * scale, p.origin)
		look(n, 1.0, k)
	)


## A column (fx_column) laid from one end to the other: a beam, a chain, a tether.
## [param ends] is a Callable [code]k -> [from, to][/code].
func tube(c: Cast, start: float, life: float, style: int, tone: Tone, ends: Callable, radius: Callable, alpha: Callable, o: Dictionary = {}) -> void:
	var twist: float = o.get("twist", 1.0)
	var speed: float = o.get("speed", 1.0)
	var gain: float = o.get("gain", 1.0)
	var mat := material("column", style, tone, gain, ["uTwist", twist], ["uSpeed", speed])
	add(c, _tube, mat, start, life, func(n, k, _t):
		var e: Array = ends.call(k)
		var a: Vector3 = e[0]
		var b: Vector3 = e[1]
		n.transform = Transform3D(along(b - a, maxf(radius.call(k), 1e-3), 1e-3), (a + b) * 0.5)
		look(n, alpha.call(k), 0.0)
	)


## A solid thing (a boulder) placed every frame.
func prop(c: Cast, start: float, life: float, mesh: Mesh, mat: Material, place: Callable) -> void:
	add(c, mesh, mat, start, life, func(n, k, _t): n.transform = place.call(k))


## One of the library's projectiles ([FxShotLook]) flown along [param path] (C#'s [code]at[/code])
## over its window, facing the way it goes, and released at the end (or when the skill ends).
func fly(c: Cast, start: float, life: float, shot_look: int, path: Callable, size := 1.0, grow: Variant = null) -> void:
	const E := 0.02
	# The shot and whether it is out, boxed so the lambdas below share them.
	var state := {"shot": null, "live": false}
	var place := func(k: float) -> void:
		var from := minf(k, 1.0 - E)
		var velocity: Vector3 = c.root.basis * ((path.call(from + E) - path.call(from)) / (E * life))
		state.shot.place(at(c, path.call(k)), velocity, size, grow.call(k) if grow != null else 1.0)
	cue(c, start, func():
		state.shot = world.shot(shot_look)
		state.live = true
		place.call(0.0)
	)
	cue(c, start + life, func():
		if state.live:
			state.shot.release()
		state.live = false
	)
	c.each.append(func(age):
		if state.live:
			place.call(clampf((age - start) / life, 0.0, 1.0))
	)
	c.on_end.append(func():
		if state.live:
			state.shot.release()
		state.live = false
	)


## A disc (fx_disc) at [param where], lying flat unless [code]basis[/code] stands it up, [code]size[/code] metres round.
## Called [code]disc(c, start, life, style, tone, where: Vector3, size, alpha, o)[/code], with optional keys
## progress (Callable or null), basis (Basis or null), stretch (Vector3 or null), band (0.12), spin (3.0), gain (1.0).
##
## C#'s other overload, merged here: when the sixth argument is a Callable [code]place[/code]
## ([code]k -> Transform3D[/code]), it is [code]disc(c, start, life, style, tone, place, alpha, o)[/code]: a disc
## (fx_disc) placed every frame: place's basis turns and sizes it (a unit of scale is a metre of radius).
## Optional keys then: progress (null), band (0.12), spin (3.0), cone (0.5), gain (1.0).
func disc(c: Cast, start: float, life: float, style: int, tone: Tone, where: Variant, f1: Callable, f2: Variant = null, o: Dictionary = {}) -> void:
	if where is Callable:
		var place: Callable = where
		var alpha_placed := f1
		var opts: Dictionary = f2 if f2 is Dictionary else o
		var progress_placed: Variant = opts.get("progress", null)
		var band_placed: float = opts.get("band", 0.12)
		var spin_placed: float = opts.get("spin", 3.0)
		var cone: float = opts.get("cone", 0.5)
		var gain_placed: float = opts.get("gain", 1.0)
		var mat_placed := material("disc", style, tone, gain_placed, ["uBand", band_placed], ["uSpin", spin_placed], ["uCone", cone])
		add(c, kit.ground, mat_placed, start, life, func(n, k, _t):
			n.transform = place.call(k)
			look(n, alpha_placed.call(k), progress_placed.call(k) if progress_placed != null else k)
		)
		return
	var point: Vector3 = where
	var size := f1
	var alpha: Callable = f2
	var progress: Variant = o.get("progress", null)
	var basis: Variant = o.get("basis", null)
	var stretch: Variant = o.get("stretch", null)
	var band: float = o.get("band", 0.12)
	var spin: float = o.get("spin", 3.0)
	var gain: float = o.get("gain", 1.0)
	var mat := material("disc", style, tone, gain, ["uBand", band], ["uSpin", spin])
	var turn: Basis = basis if basis != null else Basis.IDENTITY
	var scale: Vector3 = stretch if stretch != null else Vector3.ONE
	var lift := Vector3.UP * LIFT if basis == null else Vector3.ZERO
	add(c, kit.ground, mat, start, life, func(n, k, _t):
		# A shockwave's ring is drawn at SHOCK_FRONT of its plane, so the plane reaches past the ring's soft front.
		var s := maxf(size.call(k), 0.05) / (SHOCK_FRONT if style == SHOCK else 1.0)
		n.transform = Transform3D(turn * Basis.from_scale(scale * s), point + lift)
		look(n, alpha.call(k), SHOCK_FRONT if style == SHOCK else (progress.call(k) if progress != null else k))
	)


## A wall (fx_wall) standing on the ground from [param a] to [param b],
## [param height] tall; [code]crumble[/code] above 0 breaks it away.
## Called [code]wall(c, start, life, style, tone, a: Vector3, b: Vector3, height, alpha, o)[/code], with optional
## keys crumble (Callable or null), speed (1.0), gain (1.0).
##
## C#'s other overload (in FxSkillsExtra.cs), merged here: when [param a] is a Callable [code]ends[/code]
## ([code]k -> [a, b][/code]), it is [code]wall(c, start, life, style, tone, ends, height, alpha, o)[/code]: a wall
## whose ends move over its window, a wave rolling on. Same optional keys.
func wall(c: Cast, start: float, life: float, style: int, tone: Tone, a: Variant, b: Variant, height: Variant = null, alpha: Variant = null, o: Dictionary = {}) -> void:
	if a is Callable:
		_wall_moving(c, start, life, style, tone, a, b, height, alpha if alpha is Dictionary else o)
		return
	var height_of: Callable = height
	var alpha_of: Callable = alpha
	var crumble: Variant = o.get("crumble", null)
	var speed: float = o.get("speed", 1.0)
	var gain: float = o.get("gain", 1.0)
	var mat := material("wall", style, tone, gain, ["uSpeed", speed])
	var from: Vector3 = a
	var to: Vector3 = b
	var run := FxKit.flat(to - from)
	var length := maxf(run.length(), 0.05)
	var x := run / length
	var foot := FxKit.flat((from + to) * 0.5)
	add(c, kit.quad, mat, start, life, func(n, k, _t):
		var h := maxf(height_of.call(k), 1e-3)
		n.transform = Transform3D(Basis(x * length, Vector3.UP * h, x.cross(Vector3.UP)), foot + Vector3.UP * h * 0.5)
		look(n, alpha_of.call(k), crumble.call(k) if crumble != null else 0.0)
		n.set_instance_shader_parameter("uAspect", length / h)
	)


# The moving-ends form of [method wall] (C#'s Wall overload from FxSkillsExtra.cs, which says:
# "A wall (fx_wall) whose ends move over its window: a wave rolling on.").
func _wall_moving(c: Cast, start: float, life: float, style: int, tone: Tone, ends: Callable, height: Callable, alpha: Callable, o: Dictionary) -> void:
	var crumble: Variant = o.get("crumble", null)
	var speed: float = o.get("speed", 1.0)
	var gain: float = o.get("gain", 1.0)
	var mat := material("wall", style, tone, gain, ["uSpeed", speed])
	add(c, kit.quad, mat, start, life, func(n, k, _t):
		var e: Array = ends.call(k)
		var a: Vector3 = e[0]
		var b: Vector3 = e[1]
		var run := FxKit.flat(b - a)
		var length := maxf(run.length(), 0.05)
		var x := run / length
		var h := maxf(height.call(k), 1e-3)
		n.transform = Transform3D(Basis(x * length, Vector3.UP * h, x.cross(Vector3.UP)), FxKit.flat((a + b) * 0.5) + Vector3.UP * h * 0.5)
		look(n, alpha.call(k), crumble.call(k) if crumble != null else 0.0)
		n.set_instance_shader_parameter("uAspect", length / h)
	)


## A ribbon (fx_ribbon) drawn along [param path] from [param span]'s
## tail to its head (in the path's own units), [param width] wide at the head and
## narrowing to its tail, lying across the way it goes. [param span] is a Callable [code]k -> [tail, head][/code].
func ribbon(c: Cast, start: float, life: float, style: int, tone: Tone, path: Callable, span: Callable,
		width: float, alpha: Callable, gain := 1.0, head := 0.0) -> void:
	var mat := material("ribbon", style, tone, gain, ["uHead", head])
	var mesh := ImmediateMesh.new()
	const STEPS := 28
	add(c, mesh, mat, start, life, func(n, k, _t):
		mesh.clear_surfaces()
		var ends: Array = span.call(k)
		var tail: float = ends[0]
		var tip: float = ends[1]
		if tip - tail < 1e-4:
			return
		var e := (tip - tail) / STEPS * 0.5
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in STEPS + 1:
			var u := float(i) / STEPS
			var s := tail + (tip - tail) * u
			var spot: Vector3 = path.call(s)
			var side: Vector3 = (path.call(s + e) - path.call(s - e)).cross(Vector3.UP)
			side = Vector3.RIGHT if side.length_squared() < 1e-8 else side.normalized()
			side *= width * 0.5 * (0.25 + 0.75 * u)
			mesh.surface_set_uv(Vector2(u, 0.0))
			mesh.surface_add_vertex(spot - side)
			mesh.surface_set_uv(Vector2(u, 1.0))
			mesh.surface_add_vertex(spot + side)
		mesh.surface_end()
		look(n, alpha.call(k), k)
	)


## A jagged bolt from [param a] to [param b] drawn with streaks in any
## colour (Fx.lightning is always blue-white): three shapes, flicking from one to the next.
func bolt(c: Cast, start: float, life: float, tone: Tone, a: Vector3, b: Vector3, width: float, kinks := 8, jag := 0.3) -> void:
	const SHAPES := 3
	var side := (b - a).cross(Vector3.UP)
	side = Vector3.RIGHT if side.length_squared() < 1e-4 else side.normalized()
	for v in SHAPES:
		var points: Array[Vector3] = []
		points.resize(kinks + 1)
		for m in kinks + 1:
			points[m] = a.lerp(b, float(m) / kinks)
			if m > 0 and m < kinks:
				points[m] += side * rand(-jag, jag) + Vector3.UP * rand(-jag, jag) * 0.6
		var shape := v
		for j in kinks:
			var p := points[j]
			var q := points[j + 1]
			line(c, start, life, tone, func(k): return (p + q) * 0.5, func(k): return (q - p) * 1.15, width,
				func(k): return fade(k, 0.0, 0.35) if int(k * life * 30.0) % SHAPES == shape else 0.0)


## A column (fx_column) standing on [param foot], [param size] giving its radius and height.
## Optional keys: erode (Callable or null), twist (1.0), speed (1.0), gain (1.0).
func column(c: Cast, start: float, life: float, style: int, tone: Tone, foot: Vector3, size: Callable, alpha: Callable, o: Dictionary = {}) -> void:
	var erode: Variant = o.get("erode", null)
	var twist: float = o.get("twist", 1.0)
	var speed: float = o.get("speed", 1.0)
	var gain: float = o.get("gain", 1.0)
	var mat := material("column", style, tone, gain, ["uTwist", twist], ["uSpeed", speed])
	add(c, _tube, mat, start, life, func(n, k, _t):
		var s: Vector2 = size.call(k)
		n.transform = Transform3D(Basis.from_scale(Vector3(maxf(s.x, 1e-3), maxf(s.y, 1e-3), maxf(s.x, 1e-3))), foot + Vector3.UP * s.y * 0.5)
		look(n, alpha.call(k), erode.call(k) if erode != null else 0.0)
	)


## A sphere (fx_energy or fx_void, or [code]mesh[/code]) at [param centre], [param radius] round.
## Optional keys: erode (Callable or null), gain (1.0), mesh (Mesh or null).
func globe(c: Cast, shader: String, style: int, start: float, life: float, tone: Tone, centre: Callable, radius: Callable,
		alpha: Callable, o: Dictionary = {}) -> void:
	var erode: Variant = o.get("erode", null)
	var gain: float = o.get("gain", 1.0)
	var mesh: Mesh = o.get("mesh", null)
	var mat := material(shader, style, tone, gain)
	add(c, mesh if mesh != null else kit.globe, mat, start, life, func(n, k, _t):
		n.transform = Transform3D(Basis.from_scale(Vector3.ONE * maxf(radius.call(k), 1e-3)), centre.call(k))
		look(n, alpha.call(k), erode.call(k) if erode != null else 0.0)
	)


## A spark thrown from [param from] at [param velocity], falling, drawn out along its flight by [param stretch] seconds of it.
func spark(c: Cast, start: float, life: float, tone: Tone, from: Vector3, velocity: Vector3, gravity: float, width: float, stretch: float, gain := 1.2) -> void:
	var mat := material("streak", STREAK, tone, gain)
	add(c, kit.quad, mat, start, life, func(n, k: float, t: float):
		var v := velocity + Vector3.DOWN * gravity * t
		n.transform = Transform3D(along(v * stretch, width, width * 2.0), from + velocity * t + Vector3.DOWN * 0.5 * gravity * t * t)
		look(n, 1.0 - k * k, k)
	)


## A streak posed every frame: where its middle is and the way and length it lies.
func line(c: Cast, start: float, life: float, tone: Tone, middle: Callable, axis: Callable, width: float, alpha: Callable) -> void:
	var mat := material("streak", STREAK, tone, 1.2)
	add(c, kit.quad, mat, start, life, func(n, k, _t):
		n.transform = Transform3D(along(axis.call(k), width, width), middle.call(k))
		look(n, alpha.call(k), k)
	)


## A mote or star (fx_streak style 1 or 2) square on to the camera:
## [code]flare(c, start, life, style, tone, where: Callable, size: Callable, alpha: Callable, gain := 1.3)[/code].
##
## C#'s other overload, merged here: when [param where] is a Vector3 and [param size] a float,
## [code]flare(c, start, life, style, tone, where, size)[/code] is a flash that swells a little and fades.
func flare(c: Cast, start: float, life: float, style: int, tone: Tone, where: Variant, size: Variant, alpha: Variant = null, gain := 1.3) -> void:
	if where is Vector3:
		var spot: Vector3 = where
		var big: float = size
		flare(c, start, life, style, tone, func(_k): return spot, func(k): return big * (0.6 + 0.6 * out(minf(k * 3.0, 1.0))), func(k): return (1.0 - k) * (1.0 - k))
		return
	var place: Callable = where
	var size_of: Callable = size
	var alpha_of: Callable = alpha
	var mat := material("streak", style, tone, gain)
	add(c, kit.quad, mat, start, life, func(n, k, _t):
		n.transform = Transform3D(Basis.from_scale(Vector3.ONE * maxf(size_of.call(k), 1e-3)), place.call(k))
		look(n, alpha_of.call(k), k)
	)


## Lights the ground round [param where] every frame by [param strength] of the skill's age.
static func shine(c: Cast, where: Vector3, reach: float, color: Color, strength: Callable) -> void:
	c.each.append(func(age): Fx.light(c.root.transform * where, reach, color, strength.call(age)))


static func cue(c: Cast, moment: float, action: Callable) -> void:
	c.cues.append([moment, action])


## A point in the skill's root space, in the space every effect's parent shares.
static func at(c: Cast, local: Vector3) -> Vector3:
	return c.root.transform * local


static func add(c: Cast, mesh: Mesh, mat: Material, start: float, life: float, pose: Callable) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visible = false
	node.extra_cull_margin = 4.0
	# Its own number, for the shaders that make each thing a little different (a rock's blotches).
	node.set_instance_shader_parameter("uSeed", rand(0.0, 1.0))
	c.root.add_child(node)
	var piece := Piece.new()
	piece.node = node
	piece.pose = pose
	piece.start = start
	piece.life = maxf(life, 0.01)
	c.pieces.append(piece)


static func look(node: GeometryInstance3D, alpha: float, progress: float) -> void:
	node.set_instance_shader_parameter("uAlpha", maxf(alpha, 0.0))
	node.set_instance_shader_parameter("uProgress", progress)


## One material per shader, style, colours and settings, shared by every skill that asks for it.
## [param extra] (C#'s [code]params (string Name, float Value)[][/code]) is any number of
## [code][name, value][/code] pairs; an Array of such pairs or a Dictionary name -> value is read too.
func material(shader: String, style: int, tone: Tone, gain: float, ...extra: Array) -> ShaderMaterial:
	var pairs: Array = []
	for e in extra:
		if e is Dictionary:
			for name_ in e:
				pairs.append([name_, e[name_]])
		elif e is Array and e.size() > 0 and e[0] is Array:
			pairs.append_array(e)
		else:
			pairs.append(e)
	var key := "%s/%s/%s/%s/%s/%s" % [shader, style, tone.main, tone.hot, tone.deep, gain]
	for pair in pairs:
		key += "/%s=%s" % [pair[0], pair[1]]
	if _materials.has(key):
		return _materials[key]
	var mat := FxKit.shader(shader)
	mat.set_shader_parameter("uStyle", style)
	mat.set_shader_parameter("uColor", FxKit.rgb(tone.main))
	mat.set_shader_parameter("uHot", FxKit.rgb(tone.hot))
	mat.set_shader_parameter("uDeep", FxKit.rgb(tone.deep))
	mat.set_shader_parameter("uGain", gain)
	for pair in pairs:
		mat.set_shader_parameter(pair[0], pair[1])
	_materials[key] = mat
	return mat


## A flat fan of [param degrees] centred on +Z with radius 1, from a small hub out:
## UV.x runs along the arc in the swing's direction (right to left), UV.y from the hub to the rim.
func fan(degrees: int) -> ArrayMesh:
	if _fans.has(degrees):
		return _fans[degrees]
	const HUB := 0.12
	var steps := maxi(12, degrees / 4)
	var vertices := PackedVector3Array()
	vertices.resize((steps + 1) * 2)
	var uvs := PackedVector2Array()
	uvs.resize(vertices.size())
	var indices := PackedInt32Array()
	indices.resize(steps * 6)
	var half := deg_to_rad(degrees) * 0.5
	for k in steps + 1:
		var t := float(k) / steps
		var angle := half - t * half * 2.0
		var dir := Vector3(sin(angle), 0.0, cos(angle))
		vertices[k * 2] = dir * HUB
		vertices[k * 2 + 1] = dir
		uvs[k * 2] = Vector2(t, 0.0)
		uvs[k * 2 + 1] = Vector2(t, 1.0)
		if k == steps:
			continue
		var o := k * 6
		var v := k * 2
		indices[o] = v
		indices[o + 1] = v + 1
		indices[o + 2] = v + 2
		indices[o + 3] = v + 1
		indices[o + 4] = v + 3
		indices[o + 5] = v + 2
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_fans[degrees] = mesh
	return mesh


## A basis whose Y is [param axis] (at least [param least] long) and whose X and Z are [param width] long: what fx_streak reads.
static func along(axis: Vector3, width: float, least: float) -> Basis:
	var length := axis.length()
	var y := axis / length if length > 1e-4 else Vector3.UP
	var x := (Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).cross(y).normalized()
	return Basis(x * width, y * maxf(length, least), x.cross(y) * width)


static func around(angle: float) -> Vector3:
	return Vector3(sin(angle), 0.0, cos(angle))


static func rand(lo: float, hi: float) -> float:
	return randf_range(lo, hi)


static func out(k: float) -> float:
	return 1.0 - (1.0 - k) * (1.0 - k)


## Eases out past 1 and settles back.
static func overshoot(k: float) -> float:
	const S := 1.8
	var x := k - 1.0
	return 1.0 + x * x * ((S + 1.0) * x + S)


## 1 in the middle of a window, fading in over its first [param fade_in] and out over its last [param fade_out].
static func fade(k: float, fade_in: float, fade_out: float) -> float:
	return clampf(minf(k / fade_in if fade_in > 0.0 else 1.0, (1.0 - k) / fade_out if fade_out > 0.0 else 1.0), 0.0, 1.0)


## A flash at [param moment] seconds, dying away over [param over].
static func bump(age: float, moment: float, over: float) -> float:
	return 0.0 if age < moment else maxf(0.0, 1.0 - (age - moment) / over)


# ======== The More set (was FxSkillsMore.cs) ========
# The second set of skills, built from the same pieces as the first (see FxSkills.cs), grouped
# by look: blades, earth, fire, frost, storm, nature, arcane, holy and shadow.

static var JADE := Tone.new(Color(0.2, 0.95, 0.7), Color(0.88, 1.0, 0.95), Color(0.0, 0.3, 0.25))
static var GILDED := Tone.new(Color(1.0, 0.28, 0.1), Color(1.0, 0.9, 0.6), Color(0.4, 0.02, 0.0))
static var IRON := Tone.new(Color(0.72, 0.76, 0.82), Color(1.0, 1.0, 1.0), Color(0.2, 0.22, 0.28))
static var MAGMA := Tone.new(Color(1.0, 0.35, 0.05), Color(1.0, 0.85, 0.4), Color(0.35, 0.03, 0.0))
static var LEAF := Tone.new(Color(0.45, 0.85, 0.2), Color(0.85, 1.0, 0.6), Color(0.08, 0.25, 0.03))
static var HIVE := Tone.new(Color(0.4, 0.55, 0.12), Color(0.85, 1.0, 0.45), Color(0.05, 0.1, 0.0))
static var SHADOW := Tone.new(Color(0.5, 0.18, 0.8), Color(0.85, 0.7, 1.0), Color(0.08, 0.01, 0.15))
static var HEX := Tone.new(Color(0.8, 0.12, 0.45), Color(1.0, 0.6, 0.85), Color(0.15, 0.0, 0.1))
static var PRISM: Array[Tone] = _prism_tones()


# Builds PRISM: six tones round the colour wheel.
static func _prism_tones() -> Array[Tone]:
	var tones: Array[Tone] = []
	for i in 6:
		tones.append(Tone.new(Color.from_hsv(i / 6.0, 0.8, 1.0), Color.from_hsv(i / 6.0, 0.25, 1.0), Color.from_hsv(i / 6.0, 1.0, 0.35)))
	return tones


static func fire_color() -> Color:
	return FxTheme.of(FxElement.FIRE)


static func frost_color() -> Color:
	return FxTheme.of(FxElement.FROST)


func more(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.THOUSAND_CUTS: thousand_cuts(c, r)
		FxSkill.EXECUTION: execution(c, r)
		FxSkill.BLADE_DANCE: blade_dance(c, r)
		FxSkill.LUNGE: lunge(c, span)
		FxSkill.GROUND_WAVE: ground_wave(c, span)
		FxSkill.RIPOSTE: riposte(c, r)
		FxSkill.LEAP_SLAM: leap_slam(c, r, span)
		FxSkill.GRAPPLE: grapple(c, span)
		FxSkill.EARTHEN_WALL: earthen_wall(c, r)
		FxSkill.MAGMA_FISSURE: magma_fissure(c, span)
		FxSkill.QUAKE: quake(c, r)
		FxSkill.BOULDER_TOSS: boulder_toss(c, r, span)
		FxSkill.STONE_ARMOR: stone_armor(c)
		FxSkill.INFERNO_RING: inferno_ring(c, r)
		FxSkill.DRAGON_BREATH: dragon_breath(c, span)
		FxSkill.FIRE_RAIN: fire_rain(c, r)
		FxSkill.BLAZING_DASH: blazing_dash(c, span)
		FxSkill.COMBUSTION: combustion(c, r)
		FxSkill.EMBER_MARK: ember_mark(c, r)
		FxSkill.BLIZZARD: blizzard(c, r)
		FxSkill.ICE_PRISON: ice_prison(c, r)
		FxSkill.FROST_LANCE: frost_lance(c, r, span)
		FxSkill.GLACIER_PATH: glacier_path(c, span)
		FxSkill.FROZEN_ORB: frozen_orb(c, r, span)
		FxSkill.CHAIN_LIGHTNING: chain_lightning(c, span)
		FxSkill.STATIC_FIELD: static_field(c, r)
		FxSkill.BALL_LIGHTNING: ball_lightning(c, span)
		FxSkill.THUNDERCLAP: thunderclap(c, r)
		FxSkill.TEMPEST: tempest(c, r)
		FxSkill.THORNBIND: thornbind(c)
		FxSkill.VENOM_SPIT: venom_spit(c, r, span)
		FxSkill.PLAGUE_CLOUD: plague_cloud(c, r)
		FxSkill.REGROWTH: regrowth(c, r)
		FxSkill.SWARM: swarm(c, span)
		FxSkill.ARCANE_MISSILES: arcane_missiles(c, span)
		FxSkill.MANA_SHIELD: mana_shield(c)
		FxSkill.RIFT_BEAM: rift_beam(c, span)
		FxSkill.GRAVITY_WELL: gravity_well(c, r)
		FxSkill.PORTAL: portal(c, span)
		FxSkill.PRISMATIC_SPRAY: prismatic_spray(c, span)
		FxSkill.DIVINE_SHIELD: divine_shield(c)
		FxSkill.CONSECRATION: consecration(c, r)
		FxSkill.HOLY_NOVA: holy_nova(c, r)
		FxSkill.SERAPH_WINGS: seraph_wings(c)
		FxSkill.SACRED_LANCES: sacred_lances(c, r)
		FxSkill.SHADOW_CLAWS: shadow_claws(c, r)
		FxSkill.SOUL_DRAIN: soul_drain(c, span)
		FxSkill.DEATH_COIL: death_coil(c, span)
		FxSkill.SHADE_CLONES: shade_clones(c)
		FxSkill.CURSE: curse(c)
		_: study(skill, c, r, span)


# ---- Blades.

func thousand_cuts(c: Cast, r: float) -> void:
	const CUTS := 16
	const EVERY := 0.04
	var spot := Vector3(0.0, 1.0, r * 0.4)
	for i in CUTS:
		var moment := i * EVERY
		var basis := Basis(Vector3.UP, rand(0.0, TAU)) * Basis(Vector3.BACK, rand(-1.1, 1.1))
		if i % 2 == 1:
			basis *= Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
		var size := rand(1.2, 1.8) * r / 3.0
		var through := spot + FxKit.jitter(0.35)
		crescent(c, moment, 0.32, Transform3D(basis, through - basis * Vector3.BACK * size), size, 120.0, STEEL, 0.3, 0.3, 1.4)
		for j in 3:
			spark(c, moment + 0.03, rand(0.15, 0.25), STEEL, through, FxKit.random_direction() * rand(5.0, 9.0), GRAVITY * 0.5, 0.05, 0.025)
	var end := CUTS * EVERY
	flare(c, end, 0.25, STAR, STEEL, spot, 3.0)
	disc(c, end, 0.35, SHOCK, STEEL, FxKit.flat(spot), func(k): return r * 0.8 * out(k), func(k): return 1.0 - k, {band = 0.15})
	shine(c, spot, r * 1.3, STEEL.main, func(age): return 0.5 if age < end else 1.4 * maxf(0.0, 1.0 - (age - end) / 0.3))


func execution(c: Cast, r: float) -> void:
	const CHOP := 0.1
	# Upright along the facing, starting overhead and chopping down in front.
	var swing := Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(0.0, 1.3, 0.2))
	crescent(c, 0.0, 0.42, swing, r * 0.95, 160.0, GILDED, 0.45, 0.25, 1.4)
	crescent(c, 0.02, 0.36, swing, r * 0.75, 140.0, GILDED.with_main(Color(1.0, 0.6, 0.2)), 0.22, 0.28)
	var struck := Vector3(0.0, 0.0, r * 0.75)
	cue(c, CHOP, func(): world.explosion(at(c, struck + Vector3.UP * 0.2), r * 0.45, GILDED.main, FxBurst.DOME))
	disc(c, CHOP, 1.4, CRACKS, GILDED, struck, func(k): return r * 0.6, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k, stretch = Vector3(0.45, 1.0, 1.0)})
	disc(c, CHOP, 0.4, SHOCK, GILDED, struck, func(k): return r * 0.8 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	flare(c, CHOP, 0.25, STAR, GILDED, struck + Vector3.UP * 0.4, 3.0)
	for i in 18:
		var way := around(rand(0.0, TAU))
		spark(c, CHOP, rand(0.4, 0.7), RUBBLE, struck + way * 0.3, way * rand(2.0, 5.0) + Vector3.UP * rand(4.0, 8.0), GRAVITY * 1.2, 0.13, 0.02)
	shine(c, struck + Vector3.UP, r * 1.5, GILDED.main, func(age): return 1.6 * bump(age, CHOP, 0.4))


func blade_dance(c: Cast, r: float) -> void:
	const STEPS := 3
	const EVERY := 0.16
	for i in STEPS:
		var side := 1.0 if i % 2 == 0 else -1.0
		var basis := Basis(Vector3.UP, side * 0.4) * Basis(Vector3.BACK, deg_to_rad(-20.0 * side))
		if side < 0.0:
			basis *= Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
		var hub := Vector3(0.0, 1.0, r * (0.1 + 0.3 * i))
		crescent(c, i * EVERY, 0.36, Transform3D(basis, hub), r * 0.7, 150.0, JADE, 0.4, 0.3, 1.3)
		var tip := hub + basis * Vector3.BACK * r * 0.7
		for j in 8:
			spark(c, i * EVERY + 0.05, rand(0.2, 0.35), JADE, tip, FxKit.random_direction() * rand(4.0, 8.0), GRAVITY * 0.5, 0.06, 0.03)
	var end := STEPS * EVERY
	disc(c, end - 0.05, 0.4, SHOCK, JADE, Vector3(0.0, 0.0, r * 0.7), func(k): return r * 0.8 * out(k), func(k): return 1.0 - k, {band = 0.15})
	shine(c, Vector3(0.0, 1.0, r * 0.5), r * 1.5, JADE.main, func(age): return 0.9 * fade(age / (end + 0.3), 0.05, 0.3))


func lunge(c: Cast, span: float) -> void:
	const THRUST := 0.07
	var from := Vector3(0.0, 1.05, 0.3)
	var length := maxf(span - 0.3, 1.0)
	var tip := from + Vector3.BACK * length
	var reach := func(k: float) -> float: return out(minf(k * 0.26 / THRUST, 1.0))
	line(c, 0.0, 0.26, SUN, func(k): return from + Vector3.BACK * length * reach.call(k) * 0.5, func(k): return Vector3.BACK * length * reach.call(k), 0.22, func(k): return 1.0 - k * k)
	line(c, 0.0, 0.2, SUN.with_main(SUN.hot), func(k): return from + Vector3.BACK * length * reach.call(k) * 0.5, func(k): return Vector3.BACK * length * reach.call(k), 0.08, func(k): return 1.0 - k)
	for i in 8:
		var off := Vector3(rand(-0.5, 0.5), rand(-0.4, 0.5), 0.0)
		var long := rand(1.0, 2.2)
		var start := rand(0.0, 0.05)
		var z := rand(0.3, 0.9) * length
		line(c, start, 0.22, SUN, func(k): return from + off + Vector3.BACK * (z + k * 0.8), func(k): return Vector3.BACK * long * (1.0 - k), 0.04, func(k): return 1.0 - k)
	flare(c, THRUST, 0.22, STAR, SUN, tip, 2.4)
	disc(c, THRUST, 0.3, SHOCK, SUN, tip, func(k): return 1.4 * out(k), func(k): return 1.0 - k, {basis = Basis(Vector3.RIGHT, PI / 2.0), band = 0.18, gain = 1.3})
	for i in 12:
		var way := (Vector3.BACK + Vector3(rand(-0.6, 0.6), rand(-0.4, 0.6), 0.0)).normalized()
		spark(c, THRUST, rand(0.2, 0.35), SUN, tip, way * rand(6.0, 11.0), GRAVITY * 0.5, 0.06, 0.03)
	shine(c, tip, 3.0, SUN.main, func(age): return 1.2 * bump(age, THRUST, 0.3))


func ground_wave(c: Cast, span: float) -> void:
	const LIFE := 0.6
	var length := maxf(span, 2.0)
	# Lying just off the ground and bowed the way it goes, skimming along: it reads from above.
	crescent(c, 0.0, LIFE, func(k): return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.35, -1.2 + (length - 0.5) * k)), 1.9, 120.0, AZURE, 0.45, 0.12, 1.5)
	crescent(c, 0.03, LIFE - 0.03, func(k): return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.5, -1.2 + (length - 0.5) * k)), 1.6, 100.0, AZURE.with_main(AZURE.hot), 0.2, 0.12)
	const MARKS := 6
	for i in MARKS:
		var s := (i + 0.5) / MARKS
		var where := Vector3(0.0, 0.0, 0.5 + (length - 0.5) * s)
		disc(c, s * LIFE, 0.9, CRACKS, AZURE, where, func(k): return 0.75, func(k): return fade(k, 0.05, 0.6), {progress = func(k): return k, stretch = Vector3(0.6, 1.0, 1.0)})
		for j in 3:
			spark(c, s * LIFE, rand(0.3, 0.5), DUST, where, Vector3(rand(-2.0, 2.0), rand(2.0, 5.0), rand(-1.0, 1.0)), GRAVITY, 0.1, 0.03)
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, AZURE.main, func(age): return 0.8 * maxf(0.0, 1.0 - age / LIFE))


func riposte(c: Cast, r: float) -> void:
	var guard := Vector3(0.0, 1.2, 0.9)
	var upright := Basis(Vector3.BACK, PI) * Basis(Vector3.RIGHT, PI / 2.0)
	crescent(c, 0.0, 0.38, Transform3D(upright, Vector3(0.0, 0.1, 0.7)), 1.5, 130.0, GOLD, 0.25, 0.15, 1.4)
	flare(c, 0.0, 0.3, STAR, GOLD, guard, 3.2)
	flare(c, 0.0, 0.12, MOTE, GOLD, guard, 1.4)
	disc(c, 0.0, 0.3, SHOCK, GOLD, guard, func(k): return 1.6 * out(k), func(k): return 1.0 - k, {basis = Basis(Vector3.RIGHT, PI / 2.0), band = 0.16, gain = 1.2})
	for i in 22:
		var way := (Vector3.BACK * 0.6 + FxKit.random_direction()).normalized()
		spark(c, 0.0, rand(0.3, 0.55), GOLD, guard, way * rand(5.0, 10.0), GRAVITY, 0.06, 0.03)
	shine(c, guard, r * 1.2, GOLD.main, func(age): return 1.4 * maxf(0.0, 1.0 - age / 0.3))


func leap_slam(c: Cast, r: float, span: float) -> void:
	const LAND := 0.35
	var length := maxf(span, 1.0)
	var arc := func(s: float) -> Vector3: return Vector3(0.0, 0.9 + 10.0 * s * (1.0 - s), length * s)
	for i in 12:
		var s := (i + 0.5) / 12.0
		var where: Vector3 = arc.call(s)
		flare(c, s * LAND, 0.4, MOTE, DUST, func(k): return where + Vector3.DOWN * k * 0.3, func(k): return 0.5 + 0.4 * k, func(k): return (1.0 - k) * 0.6, 0.8)
	line(c, 0.0, LAND, DUST, func(k): return arc.call(k), func(k): return (arc.call(minf(k + 0.05, 1.0)) - arc.call(maxf(k - 0.1, 0.0))) * 1.2, 0.18, func(k): return 0.8)
	var land := Vector3(0.0, 0.0, length)
	disc(c, LAND, 0.55, SHOCK, DUST, land, func(k): return r * out(k), func(k): return 1.0 - k * k, {band = 0.16, gain = 1.4})
	disc(c, LAND, 1.5, CRACKS, SUN, land, func(k): return r * 0.6, func(k): return fade(k, 0.03, 0.4), {progress = func(k): return k})
	flare(c, LAND, 0.2, STAR, DUST, land + Vector3.UP * 0.4, 2.8)
	for i in 6:
		var way := around(i * TAU / 6.0 + rand(-0.2, 0.2))
		cue(c, LAND, func(): world.spike(at(c, land + way * r * 0.55), c.root.basis * way, rand(0.7, 1.1), FxSpike.STONE, 0.02))
	for i in 18:
		var way := around(rand(0.0, TAU))
		spark(c, LAND, rand(0.5, 0.8), RUBBLE, land + way * 0.4, way * rand(3.0, 6.0) + Vector3.UP * rand(4.0, 8.0), GRAVITY * 1.2, 0.13, 0.02)
	shine(c, land + Vector3.UP * 0.5, r * 1.5, DUST.main, func(age): return 1.3 * bump(age, LAND, 0.4))


func grapple(c: Cast, span: float) -> void:
	const OUT1 := 0.22
	const HOLD := 0.06
	const BACK1 := 0.22
	const LIFE := OUT1 + HOLD + BACK1
	var hand := Vector3(0.0, 1.1, 0.3)
	var length := maxf(span - 0.3, 1.0)
	var reach := func(k: float) -> float:
		var t := k * LIFE
		return out(t / OUT1) if t < OUT1 else (1.0 if t < OUT1 + HOLD else 1.0 - smoothstep(0.0, 1.0, (t - OUT1 - HOLD) / BACK1))
	var tip := func(k: float) -> Vector3: return hand + Vector3.BACK * length * reach.call(k)
	tube(c, 0.0, LIFE, SPIRAL, IRON, func(k): return [hand, tip.call(k) + Vector3.BACK * 0.01], func(k): return 0.09, func(k): return 1.0, {twist = 14.0, speed = 0.4, gain = 1.4})
	flare(c, 0.0, LIFE, STAR, IRON, tip, func(k): return 0.7, func(k): return 1.0)
	flare(c, OUT1, 0.25, STAR, SUN, hand + Vector3.BACK * length, 2.4)
	for i in 10:
		spark(c, OUT1, rand(0.2, 0.35), SUN, hand + Vector3.BACK * length, FxKit.random_direction() * rand(4.0, 8.0), GRAVITY * 0.5, 0.05, 0.03)
	shine(c, hand + Vector3.BACK * length, 3.0, SUN.main, func(age): return bump(age, OUT1, 0.3))


# ---- Earth.

func earthen_wall(c: Cast, r: float) -> void:
	var row := Vector3(0.0, 0.0, r * 0.7)
	for i in range(-4, 5):
		var where := row + Vector3.RIGHT * i * r / 4.5 + Vector3.BACK * rand(-0.15, 0.15)
		var delay := absi(i) * 0.03
		cue(c, 0.0, func(): world.spike(at(c, where), c.root.basis * Vector3.BACK, rand(1.3, 1.9), FxSpike.STONE, delay))
	disc(c, 0.0, 1.4, CRACKS, DUST, row, func(k): return 1.0, func(k): return fade(k, 0.03, 0.4), {progress = func(k): return k, stretch = Vector3(r * 1.1, 1.0, 0.6)})
	disc(c, 0.0, 0.8, GLOW, DUST, row, func(k): return 1.0, func(k): return fade(k, 0.05, 0.6) * 0.6, {stretch = Vector3(r * 1.2, 1.0, 0.9)})
	for i in 20:
		var where := row + Vector3.RIGHT * rand(-r, r)
		spark(c, rand(0.0, 0.15), rand(0.4, 0.7), RUBBLE, where, Vector3(rand(-1.0, 1.0), rand(4.0, 7.0), rand(-2.0, 2.0)), GRAVITY * 1.2, 0.12, 0.02)
	for i in 8:
		var where := row + Vector3.RIGHT * rand(-r, r)
		var size := rand(0.8, 1.3)
		flare(c, rand(0.0, 0.15), 0.8, MOTE, DUST, func(k): return where + Vector3.UP * (0.3 + k * 0.6), func(k): return size * (0.6 + k), func(k): return (1.0 - k) * 0.4, 0.7)


func magma_fissure(c: Cast, span: float) -> void:
	var length := maxf(span, 2.0)
	const SEGMENTS := 7
	for i in SEGMENTS:
		var z := 0.8 + (length - 0.8) * i / (SEGMENTS - 1)
		var where := Vector3(rand(-0.15, 0.15), 0.0, z)
		var start := i * 0.06
		disc(c, start, 2.0, CRACKS, MAGMA, where, func(k): return 1.0, func(k): return fade(k, 0.03, 0.4), {progress = func(k): return k * 0.8, stretch = Vector3(0.6, 1.0, 1.0), gain = 1.4})
		var tall := rand(1.2, 2.0)
		column(c, start, 0.75, FIRE, MAGMA, where, func(k): return Vector2(0.32, tall * out(minf(k * 5.0, 1.0))), func(k): return fade(k, 0.03, 0.5), {gain = 1.4, speed = 1.6})
		if i % 2 == 0:
			cue(c, start, func(): world.patch(at(c, where), 0.9, 2.0, fire_color(), FxGround.FIRE))
		for j in 4:
			spark(c, start + rand(0.0, 0.3), rand(0.5, 0.8), MAGMA, where + Vector3.UP * 0.2, Vector3(rand(-1.5, 1.5), rand(4.0, 8.0), rand(-1.0, 1.0)), GRAVITY * 0.6, 0.06, 0.035)
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, MAGMA.main, func(age): return 1.2 * fade(age / 2.2, 0.05, 0.5))


func quake(c: Cast, r: float) -> void:
	for p in 3:
		var moment := p * 0.4
		var reach := r * (0.5 + 0.25 * p)
		var cracks := r * (0.35 + 0.25 * p)
		disc(c, moment, 0.5, SHOCK, DUST, Vector3.ZERO, func(k): return reach * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
		disc(c, moment, 1.6 - p * 0.4, CRACKS, SUN, Vector3.ZERO, func(k): return cracks, func(k): return fade(k, 0.03, 0.4), {progress = func(k): return k})
		for i in 9:
			var way := around(rand(0.0, TAU))
			spark(c, moment, rand(0.4, 0.65), RUBBLE, way * rand(0.3, reach * 0.8), way * rand(1.0, 3.0) + Vector3.UP * rand(3.0, 6.0), GRAVITY * 1.2, 0.12, 0.02)
		flare(c, moment, 0.2, STAR, DUST, Vector3.UP * 0.3, 2.0)
	shine(c, Vector3.UP * 0.5, r * 1.5, DUST.main, func(age): return bump(age, 0.0, 0.3) + bump(age, 0.4, 0.3) + bump(age, 0.8, 0.3))


func boulder_toss(c: Cast, r: float, span: float) -> void:
	const FLIGHT := 0.5
	var length := maxf(span, 1.5)
	var size := r / 3.0
	var arc := func(s: float) -> Vector3: return Vector3(0.0, lerpf(1.6, 0.5 * size, s) + 10.0 * s * (1.0 - s), 0.5 + (length - 0.5) * s)
	var spin := FxKit.random_direction()
	prop(c, 0.0, FLIGHT, _rock, _stone, func(k): return Transform3D(Basis(spin, k * 7.0) * Basis.from_scale(Vector3(0.75, 0.6, 0.7) * size), arc.call(k)))
	for i in 8:
		var s := (i + 0.5) / 8.0
		var where: Vector3 = arc.call(s)
		flare(c, s * FLIGHT, 0.45, MOTE, DUST, func(k): return where, func(k): return 0.4 + 0.5 * k, func(k): return (1.0 - k) * 0.45, 0.7)
	var land := Vector3(0.0, 0.0, length)
	cue(c, FLIGHT, func(): world.explosion(at(c, land + Vector3.UP * 0.3), r * 0.55, DUST.main, FxBurst.DOME))
	disc(c, FLIGHT, 0.5, SHOCK, DUST, land, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
	disc(c, FLIGHT, 1.4, CRACKS, RUBBLE, land, func(k): return r * 0.5, func(k): return fade(k, 0.03, 0.4), {progress = func(k): return k})
	for i in 22:
		var way := around(rand(0.0, TAU))
		spark(c, FLIGHT, rand(0.5, 0.8), RUBBLE, land + way * 0.3 + Vector3.UP * 0.3, way * rand(3.0, 7.0) + Vector3.UP * rand(4.0, 8.0), GRAVITY * 1.2, 0.16, 0.015)
	shine(c, land + Vector3.UP, r * 1.4, DUST.main, func(age): return 1.3 * bump(age, FLIGHT, 0.4))


func stone_armor(c: Cast) -> void:
	const LIFE := 2.6
	const FLING := 2.3
	const ROCKS := 6
	for i in ROCKS:
		var angle := i * TAU / ROCKS
		var high := 0.5 + 0.45 * (i % 3)
		var spin := FxKit.random_direction()
		var size := rand(0.3, 0.42)
		prop(c, 0.0, LIFE, _rock, _stone, func(k):
			var t: float = k * LIFE
			var rise := out(minf(t / 0.35, 1.0))
			var flung := (t - FLING) / (LIFE - FLING) if t > FLING else 0.0
			var where := around(angle + t * 2.2) * (1.05 + flung * 3.0) + Vector3.UP * high * rise
			return Transform3D(Basis(spin, t * 3.0) * Basis.from_scale(Vector3.ONE * size * maxf(rise, 0.05) * (1.0 - flung * 0.8)), where)
		)
	disc(c, 0.0, LIFE, SWIRL, DUST, Vector3.ZERO, func(k): return 1.7, func(k): return fade(k, 0.08, 0.15) * 0.7, {spin = 4.0})
	disc(c, 0.0, 0.45, SHOCK, DUST, Vector3.ZERO, func(k): return 2.2 * out(k), func(k): return 1.0 - k, {band = 0.16})
	for i in 16:
		var way := around(rand(0.0, TAU))
		spark(c, rand(0.0, LIFE - 0.5), 0.4, DUST, way * 1.1 + Vector3.UP * 0.1, Vector3(way.z, 0.0, -way.x) * 3.0 + Vector3.UP * 1.5, GRAVITY * 0.3, 0.1, 0.05, 0.8)


# ---- Fire.

func inferno_ring(c: Cast, r: float) -> void:
	const LIFE := 2.2
	const FLAMES := 12
	for i in FLAMES:
		var where := around(i * TAU / FLAMES) * r
		var tall := rand(1.8, 2.6)
		column(c, i * 0.02, LIFE - i * 0.02, FIRE, FLAME, where, func(k): return Vector2(0.45, tall * out(minf(k * 6.0, 1.0))), func(k): return fade(k, 0.02, 0.2), {gain = 1.4, speed = 1.8})
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), r * 1.05, LIFE, fire_color(), FxGround.FIRE))
	disc(c, 0.0, 0.45, SHOCK, FLAME, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	for i in 30:
		var where := around(rand(0.0, TAU)) * r + Vector3.UP * rand(0.3, 1.5)
		spark(c, rand(0.0, LIFE - 0.6), rand(0.5, 0.8), FLAME, where, Vector3.UP * rand(3.0, 6.0) + FxKit.jitter(1.0), -1.0, 0.06, 0.05)
	shine(c, Vector3.UP, r * 1.6, FLAME.main, func(age): return 1.2 * fade(age / LIFE, 0.05, 0.15))


func dragon_breath(c: Cast, span: float) -> void:
	var length := maxf(span, 2.0)
	var mouth := Vector3(0.0, 1.3, 0.4)
	const PUFFS := 70
	for i in PUFFS:
		var way := Vector3(sin(rand(-0.42, 0.42)), rand(-0.12, 0.05), 1.0).normalized()
		var tone := MAGMA if i % 3 == 0 else FLAME
		flare(c, i * 0.011, 0.5, MOTE, tone, func(k): return mouth + way * length * out(k) + Vector3.UP * k * 0.4, func(k): return 0.6 + 2.4 * k,
			func(k): return fade(k, 0.1, 0.6) * 0.75, 1.1)
	for i in 20:
		var way := Vector3(sin(rand(-0.5, 0.5)), rand(-0.1, 0.2), 1.0).normalized()
		spark(c, rand(0.0, 0.7), rand(0.35, 0.5), FLAME, mouth, way * length * rand(1.8, 2.6), GRAVITY * 0.3, 0.06, 0.03)
	cue(c, 0.3, func(): world.patch(at(c, Vector3(0.0, 0.0, length * 0.6)), length * 0.35, 2.0, fire_color(), FxGround.FIRE))
	disc(c, 0.0, 1.1, GLOW, FLAME, Vector3(0.0, 0.0, length * 0.55), func(k): return 1.0, func(k): return fade(k, 0.1, 0.4) * 0.7, {stretch = Vector3(length * 0.3, 1.0, length * 0.5)})
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, FLAME.main, func(age): return 1.4 * fade(age / 1.2, 0.05, 0.4))


func fire_rain(c: Cast, r: float) -> void:
	const BALLS := 10
	const FALL := 0.4
	const EVERY := 0.12
	disc(c, 0.0, BALLS * EVERY + FALL + 0.2, GLOW, FLAME, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.1, 0.2) * 0.45)
	var slant := Vector3(1.5, 9.0, -2.5)
	for i in BALLS:
		var spot := around(rand(0.0, TAU)) * r * 0.9 * sqrt(rand(0.05, 1.0))
		var start := i * EVERY
		fly(c, start, FALL, FxShotLook.FIREBALL, func(k): return (spot + slant).lerp(spot + Vector3.UP * 0.3, k))
		cue(c, start + FALL, func(): world.explosion(at(c, spot), 1.2, fire_color(), FxBurst.FIRE))


func blazing_dash(c: Cast, span: float) -> void:
	const ARRIVE := 0.2
	var length := maxf(span, 1.0)
	for i in 5:
		var z := length * (i + 0.5) / 5.0
		var where := Vector3(0.0, 0.0, z)
		var moment := z / length * ARRIVE
		cue(c, moment, func(): world.patch(at(c, where), 0.8, 1.6, fire_color(), FxGround.FIRE))
		column(c, moment, 0.6, FIRE, FLAME, where, func(k): return Vector2(0.4, 1.6 * (1.0 - k * 0.5)), func(k): return (1.0 - k), {gain = 1.3, speed = 2.0})
	for i in 12:
		var where := Vector3(rand(-0.5, 0.5), rand(0.3, 1.6), rand(0.5, length))
		var long := rand(1.4, 3.0)
		line(c, where.z / length * ARRIVE, 0.3, FLAME, func(k): return where + Vector3.BACK * k * 0.5, func(k): return Vector3.BACK * long * (1.0 - k * 0.5), 0.06, func(k): return 1.0 - k)
	cue(c, ARRIVE, func(): world.explosion(at(c, Vector3(0.0, 0.2, length)), 1.6, fire_color(), FxBurst.FIRE))


func combustion(c: Cast, r: float) -> void:
	const BLOW := 0.55
	var heart := Vector3.UP * 1.1
	disc(c, 0.0, BLOW + 0.1, RUNES, FLAME, Vector3.ZERO, func(k): return r * 0.6, func(k): return 0.9, {progress = func(k): return k * 1.8, gain = 1.2})
	globe(c, "energy", ORB, 0.0, BLOW, FLAME, func(k): return heart, func(k): return (0.15 + 0.45 * k) * (1.0 + 0.08 * sin(k * k * 60.0)), func(k): return 0.7 + 0.5 * k)
	for i in 14:
		var from := heart + FxKit.random_direction() * r * 0.7
		var start := rand(0.0, 0.25)
		flare(c, start, BLOW - start, MOTE, FLAME, func(k): return from.lerp(heart, k * k), func(k): return 0.25, func(k): return fade(k, 0.2, 0.0))
	cue(c, BLOW, func(): world.explosion(at(c, heart), r, fire_color(), FxBurst.FIRE))
	for i in 6:
		var where := around(i * TAU / 6.0) * r * 0.55
		column(c, BLOW, 0.6, FIRE, FLAME, where, func(k): return Vector2(0.4, 2.6 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k, {erode = func(k): return k * 0.8, gain = 1.4, speed = 2.0})
	shine(c, heart, r * 1.6, FLAME.main, func(age): return age / BLOW * 0.6 if age < BLOW else 1.8 * maxf(0.0, 1.0 - (age - BLOW) / 0.5))


func ember_mark(c: Cast, r: float) -> void:
	const BLOW := 1.5
	var brand := Vector3.UP * 2.4
	flare(c, 0.0, BLOW, STAR, FLAME, func(k): return brand, func(k): return 1.2 + 0.35 * sin(k * BLOW * 14.0), func(k): return fade(k, 0.05, 0.0))
	globe(c, "energy", ORB, 0.0, BLOW, FLAME, func(k): return brand, func(k): return 0.22 + 0.04 * sin(k * BLOW * 14.0), func(k): return 1.0)
	disc(c, 0.0, BLOW, RUNES, FLAME, Vector3.ZERO, func(k): return 1.2, func(k): return fade(k, 0.03, 0.03), {progress = func(k): return k * BLOW / 0.4})
	for moment: float in [0.3, 0.7, 1.1]:
		disc(c, moment, 0.35, SHOCK, FLAME, Vector3.ZERO, func(k): return 1.5 * out(k), func(k): return 1.0 - k, {band = 0.15, gain = 1.2})
		flare(c, moment, 0.2, STAR, FLAME, brand, 2.0)
	for i in 18:
		var where := around(rand(0.0, TAU)) * rand(0.2, 0.8) + Vector3.UP * rand(0.2, 1.5)
		spark(c, rand(0.0, BLOW - 0.5), 0.6, FLAME, where, Vector3.UP * rand(2.0, 4.0), -1.0, 0.05, 0.06)
	cue(c, BLOW, func(): world.explosion(at(c, Vector3.UP), r, fire_color(), FxBurst.FIRE))
	flare(c, BLOW, 0.3, STAR, FLAME, brand, 3.5)


# ---- Frost.

func blizzard(c: Cast, r: float) -> void:
	const LIFE := 3.0
	disc(c, 0.0, LIFE, SWIRL, ICE, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.08, 0.15) * 0.6, {spin = -2.0})
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), r, LIFE, frost_color(), FxGround.FROST))
	var gust := Vector3(0.8, 6.0, 0.5)
	for i in 60:
		var spot := around(rand(0.0, TAU)) * r * sqrt(rand(0.0, 1.0))
		var start := rand(0.0, LIFE - 0.6)
		line(c, start, 0.35, ICE, func(k): return (spot + gust).lerp(spot, k), func(k): return -gust.normalized() * 0.9, 0.06, func(k): return 1.0)
		flare(c, start + 0.35, 0.2, MOTE, ICE, spot + Vector3.UP * 0.1, 0.5)
	for i in 40:
		var where := around(rand(0.0, TAU)) * r * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(0.5, 3.0)
		var fall := Vector3(rand(0.3, 0.8), -rand(0.5, 1.0), rand(-0.3, 0.3))
		flare(c, rand(0.0, LIFE - 1.0), 1.0, MOTE, ICE, func(k): return where + fall * k, func(k): return 0.16, func(k): return fade(k, 0.2, 0.3))
	shine(c, Vector3.UP, r * 1.4, ICE.main, func(age): return 0.6 * fade(age / LIFE, 0.05, 0.15))


func ice_prison(c: Cast, r: float) -> void:
	var cage := clampf(r * 0.45, 0.9, 1.6)
	const BARS := 9
	for i in BARS:
		var way := around(i * TAU / BARS)
		var delay := i * 0.015
		cue(c, 0.0, func(): world.spike(at(c, way * cage), c.root.basis * -way, 2.2, FxSpike.ICE, delay))
	globe(c, "energy", HEXES, 0.05, 2.1, ICE, func(k): return Vector3.ZERO, func(k): return cage * 0.95 * overshoot(minf(k * 2.1 / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.15) * 0.8)
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), cage * 1.6, 2.2, frost_color(), FxGround.FROST))
	disc(c, 0.0, 0.35, SHOCK, ICE, Vector3.ZERO, func(k): return cage * 1.8 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	flare(c, 0.0, 0.25, STAR, ICE, Vector3.UP * 1.1, 2.6)


func frost_lance(c: Cast, r: float, span: float) -> void:
	const FLIGHT := 0.32
	var length := maxf(span, 2.0)
	var from := Vector3(0.0, 1.1, 0.5)
	var to := Vector3(0.0, 1.0, length)
	fly(c, 0.0, FLIGHT, FxShotLook.ICE_SPEAR, func(k): return from.lerp(to, k))
	for i in 12:
		var s := (i + 0.5) / 12.0
		var where := from.lerp(to, s) + FxKit.jitter(0.15)
		flare(c, s * FLIGHT, 0.6, MOTE, ICE, func(k): return where + Vector3.DOWN * k * 0.4, func(k): return 0.18, func(k): return 1.0 - k)
	cue(c, FLIGHT, func(): world.explosion(at(c, to), r * 0.5, frost_color(), FxBurst.FROST))


func glacier_path(c: Cast, span: float) -> void:
	var length := maxf(span, 2.0)
	const STEPS := 6
	for i in STEPS:
		var z := 0.8 + (length - 0.8) * i / (STEPS - 1)
		var where := Vector3(0.0, 0.0, z)
		var moment := i * 0.07
		cue(c, moment, func(): world.patch(at(c, where), 1.1, 2.5, frost_color(), FxGround.FROST))
		for side: float in [-1.0, 1.0]:
			var spot := where + Vector3.RIGHT * side * rand(0.6, 0.9)
			cue(c, moment, func(): world.spike(at(c, spot), c.root.basis * (Vector3.RIGHT * side), rand(0.6, 1.0), FxSpike.ICE, 0.0))
		disc(c, moment, 0.3, SHOCK, ICE, where, func(k): return 1.2 * out(k), func(k): return 1.0 - k, {band = 0.2})
		for j in 3:
			var mist := where + Vector3(rand(-0.6, 0.6), 0.3, rand(-0.4, 0.4))
			flare(c, moment, 1.0, MOTE, ICE, func(k): return mist + Vector3.UP * k * 0.5, func(k): return 0.6 + k * 0.6, func(k): return (1.0 - k) * 0.35, 0.7)


func frozen_orb(c: Cast, r: float, span: float) -> void:
	const LIFE := 1.6
	var length := maxf(span, 2.0)
	var path := func(k: float) -> Vector3: return Vector3(0.0, 1.2, 0.5 + (length - 0.5) * k)
	globe(c, "energy", ORB, 0.0, LIFE, ICE, path, func(k): return 0.45 * out(minf(k * 8.0, 1.0)), func(k): return 1.0)
	globe(c, "energy", SHELL, 0.0, LIFE, ICE, path, func(k): return 0.7, func(k): return 0.6)
	for i in 30:
		var moment := i * 0.05
		var way := around(i * 0.9) + Vector3.DOWN * 0.1
		spark(c, moment, 0.45, ICE, path.call(moment / LIFE), way * 9.0, 2.0, 0.1, 0.05, 1.6)
	var end: Vector3 = path.call(1.0)
	for i in 16:
		spark(c, LIFE, rand(0.3, 0.5), ICE, end, FxKit.random_direction() * rand(6.0, 10.0), GRAVITY * 0.5, 0.07, 0.03)
	cue(c, LIFE, func(): world.explosion(at(c, end), r * 0.4, frost_color(), FxBurst.FROST))
	flare(c, LIFE, 0.25, STAR, ICE, end, 2.6)


# ---- Storm.

func chain_lightning(c: Cast, span: float) -> void:
	var length := maxf(span, 3.0)
	var hops: Array[Vector3] = [Vector3(0.0, 0.0, 0.5), Vector3(1.2, 0.0, length * 0.35), Vector3(-1.0, 0.0, length * 0.6), Vector3(0.8, 0.0, length * 0.85), Vector3(-0.3, 0.0, length)]
	for i in hops.size() - 1:
		var a := hops[i]
		var b := hops[i + 1]
		var moment := i * FxTiming.ARC_LEAP
		cue(c, moment, func():
			world.lightning([[at(c, a), at(c, b)]], FxTiming.ARC_LIFE + 0.1, 8, 0.75)
			world.explosion(at(c, b + Vector3.UP * 0.6), 0.8, FxTheme.of(FxElement.LIGHTNING), FxBurst.LIGHTNING)
		)
		flare(c, moment, 0.2, STAR, STORM, b + Vector3.UP * Fx.LINE_LIFT, 1.6)


func static_field(c: Cast, r: float) -> void:
	const LIFE := 2.4
	globe(c, "energy", HEXES, 0.0, LIFE, STORM, func(k): return Vector3.ZERO, func(k): return r * overshoot(minf(k * LIFE / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.1) * 0.75)
	disc(c, 0.0, LIFE, GLOW, STORM, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.05, 0.1) * 0.4)
	var t := 0.1
	while t < LIFE - 0.15:
		var dir := FxKit.random_direction()
		var a := Vector3(dir.x, rand(0.15, 1.0), dir.z)
		a = a.normalized() * r
		var toward := a + FxKit.random_direction() * r * 0.6
		var b := Vector3(toward.x, absf(a.y + rand(-0.5, 0.5)) + 0.1, toward.z)
		b = b.normalized() * r
		cue(c, t, func(): world.lightning([[at(c, a) - Vector3.UP * Fx.LINE_LIFT, at(c, b) - Vector3.UP * Fx.LINE_LIFT]], 0.12, 3, 0.4))
		flare(c, t, 0.15, STAR, STORM, a, 1.0)
		t += 0.1
	shine(c, Vector3.UP, r * 1.3, STORM.main, func(age): return 0.7 * fade(age / LIFE, 0.05, 0.1) * (0.7 + 0.3 * sin(age * 50.0)))


func ball_lightning(c: Cast, span: float) -> void:
	const LIFE := 1.3
	var length := maxf(span, 2.0)
	var path := func(k: float) -> Vector3: return Vector3(0.0, 1.3, 0.5 + (length - 0.5) * k)
	fly(c, 0.0, LIFE, FxShotLook.SPARK, path, 1.6)
	var t := 0.12
	while t < LIFE:
		var ball: Vector3 = path.call(t / LIFE)
		var spot := FxKit.flat(ball) + around(rand(0.0, TAU)) * rand(0.6, 1.5)
		cue(c, t, func(): world.lightning([[at(c, ball) - Vector3.UP * Fx.LINE_LIFT, at(c, spot)]], 0.14))
		disc(c, t, 0.3, SHOCK, STORM, spot, func(k): return 0.9 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.2})
		disc(c, t, 0.8, CRACKS, STORM, spot, func(k): return 0.6, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
		t += 0.15


func thunderclap(c: Cast, r: float) -> void:
	const STRIKE := 0.3
	disc(c, 0.0, STRIKE, GLOW, STORM, Vector3.ZERO, func(k): return r * 0.8, func(k): return k * 0.8)
	for i in 14:
		var from := around(rand(0.0, TAU)) * rand(0.5, r) + Vector3.UP * rand(4.0, 7.0)
		var start := rand(0.0, 0.1)
		line(c, start, STRIKE - start, STORM, func(k): return from.lerp(Vector3.UP * 0.5, k * k), func(k): return (Vector3.UP * 0.5 - from).normalized() * 1.0, 0.06, func(k): return fade(k, 0.2, 0.0))
	cue(c, STRIKE, func():
		world.lightning([[at(c, Vector3.UP * 14.0), at(c, Vector3.ZERO)]], 0.3, 16, 1.6)
		world.nova(at(c, Vector3.ZERO), r)
	)
	disc(c, STRIKE, 1.3, CRACKS, STORM, Vector3.ZERO, func(k): return r * 0.6, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	flare(c, STRIKE, 0.3, STAR, STORM, Vector3.UP * 0.8, 4.0)
	shine(c, Vector3.UP, r * 2.0, STORM.main, func(age): return age / STRIKE * 0.5 if age < STRIKE else 2.2 * maxf(0.0, 1.0 - (age - STRIKE) / 0.4))


func tempest(c: Cast, r: float) -> void:
	const LIFE := 2.6
	fly(c, 0.0, LIFE, FxShotLook.TORNADO, func(k): return Vector3(0.0, Fx.SHOT_HEIGHT, k * 0.6), r / 2.5,
		func(k): return smoothstep(0.0, 1.0, clampf(minf(k * LIFE / 0.3, (1.0 - k) * LIFE / 0.4), 0.0, 1.0)))
	disc(c, 0.0, LIFE, SWIRL, DUST, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.1, 0.15) * 0.6, {spin = 6.0})
	for i in 30:
		var angle := rand(0.0, TAU)
		var reach := rand(0.6, r * 0.9)
		var high := rand(0.2, 2.5)
		var tone := LEAF if i % 3 == 0 else DUST
		var path := func(k: float) -> Vector3: return around(angle + k * 7.0) * reach + Vector3.UP * (high + k * 0.8)
		line(c, rand(0.0, LIFE - 0.6), 0.6, tone, path, func(k): return (path.call(minf(k + 0.04, 1.0)) - path.call(k)).normalized() * 0.6, 0.07, func(k): return fade(k, 0.2, 0.3))


# ---- Nature.

func thornbind(c: Cast) -> void:
	const LIFE := 1.9
	const VINES := 5
	const SEGMENTS := 12
	for v in VINES:
		var angle := v * TAU / VINES + rand(-0.2, 0.2)
		var vine := func(s: float) -> Vector3: return around(angle + s * 4.5) * (0.8 - 0.3 * s) + Vector3.UP * s * 2.2
		for j in SEGMENTS:
			var a: Vector3 = vine.call(float(j) / SEGMENTS)
			var b: Vector3 = vine.call((j + 1.0) / SEGMENTS)
			var start := j * 0.025
			line(c, start, LIFE - start, LEAF, func(k): return (a + b) * 0.5, func(k): return b - a, 0.12 - 0.006 * j, func(k): return fade(k, 0.05, 0.25))
			if j % 3 == 1:
				flare(c, start + 0.05, LIFE - start - 0.05, STAR, LEAF, func(k): return b, func(k): return 0.35, func(k): return fade(k, 0.1, 0.25))
	disc(c, 0.0, LIFE, CRACKS, LEAF, Vector3.ZERO, func(k): return 1.5, func(k): return fade(k, 0.03, 0.3), {progress = func(k): return k * 0.6})
	disc(c, 0.0, 0.4, SHOCK, LEAF, Vector3.ZERO, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.2})
	for i in 14:
		var where := around(rand(0.0, TAU)) * rand(0.4, 1.2) + Vector3.UP * rand(0.3, 2.0)
		flare(c, rand(0.1, 1.0), 0.8, MOTE, LEAF, func(k): return where + Vector3(sin(k * 9.0) * 0.2, -k * 0.6, 0.0), func(k): return 0.2, func(k): return fade(k, 0.2, 0.4))


func venom_spit(c: Cast, r: float, span: float) -> void:
	const FLIGHT := 0.5
	var length := maxf(span, 1.5)
	var arc := func(s: float) -> Vector3: return Vector3(0.0, 1.3 - 1.1 * s + 8.0 * s * (1.0 - s), 0.4 + (length - 0.4) * s)
	globe(c, "energy", ORB, 0.0, FLIGHT, TOXIC, arc, func(k): return 0.3, func(k): return 1.0)
	for i in 10:
		var s := (i + 0.5) / 10.0
		spark(c, s * FLIGHT, 0.4, TOXIC, arc.call(s), Vector3(rand(-0.5, 0.5), -1.0, 1.0), GRAVITY, 0.07, 0.03)
	var land := Vector3(0.0, 0.0, length)
	cue(c, FLIGHT, func(): world.patch(at(c, land), r * 0.55, 3.0, FxTheme.of(FxElement.POISON), FxGround.POISON))
	disc(c, FLIGHT, 0.4, SHOCK, TOXIC, land, func(k): return r * 0.7 * out(k), func(k): return 1.0 - k, {band = 0.25, gain = 1.3})
	flare(c, FLIGHT, 0.22, STAR, TOXIC, land + Vector3.UP * 0.3, 2.2)
	for i in 16:
		var way := around(rand(0.0, TAU))
		spark(c, FLIGHT, rand(0.35, 0.6), TOXIC, land + Vector3.UP * 0.2, way * rand(2.0, 5.0) + Vector3.UP * rand(3.0, 6.0), GRAVITY, 0.09, 0.03)


func plague_cloud(c: Cast, r: float) -> void:
	const LIFE := 3.2
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), r, LIFE, FxTheme.of(FxElement.POISON), FxGround.MIASMA))
	for i in 28:
		var where := around(rand(0.0, TAU)) * r * 0.9 * sqrt(rand(0.0, 1.0))
		flare(c, rand(0.0, LIFE - 1.2), 1.2, MOTE, TOXIC, func(k): return where + Vector3.UP * (0.2 + k * 2.0), func(k): return 0.25, func(k): return fade(k, 0.2, 0.4))
	for i in 20:
		var home := around(rand(0.0, TAU)) * r * 0.7 * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(0.6, 1.6)
		var phase := rand(0.0, TAU)
		flare(c, rand(0.0, 0.5), LIFE - 0.6, MOTE, HIVE,
			func(k): return home + Vector3(sin(k * 37.0 + phase), sin(k * 53.0 + phase) * 0.5, cos(k * 29.0 + phase)) * 0.35,
			func(k): return 0.1, func(k): return fade(k, 0.05, 0.1), 1.6)


func regrowth(c: Cast, r: float) -> void:
	column(c, 0.0, 1.6, SPIRAL, LEAF, Vector3.ZERO, func(k): return Vector2(0.8, 2.6 * out(minf(k / 0.3, 1.0))), func(k): return fade(k, 0.05, 0.4) * 0.8, {twist = 1.4, speed = 1.2, gain = 1.2})
	disc(c, 0.0, 1.4, GLOW, VERDANT, Vector3.ZERO, func(k): return 1.5, func(k): return fade(k, 0.05, 0.5) * 0.8)
	disc(c, 0.05, 0.6, SHOCK, VERDANT, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	for i in 30:
		var angle := rand(0.0, TAU)
		var rise := rand(1.8, 2.8)
		var tone := LEAF if i % 2 == 0 else VERDANT
		flare(c, rand(0.0, 0.6), rand(0.8, 1.1), MOTE, tone, func(k): return around(angle + k * 3.5) * (0.95 - 0.4 * k) + Vector3.UP * rise * out(k), func(k): return 0.24, func(k): return fade(k, 0.1, 0.4))
	for i in 8:
		var where := around(rand(0.0, TAU)) * rand(0.4, 1.0) + Vector3.UP * rand(0.8, 2.2)
		flare(c, rand(0.1, 0.8), 0.5, STAR, VERDANT, func(k): return where, func(k): return 0.6, func(k): return sin(k * PI))


func swarm(c: Cast, span: float) -> void:
	const LIFE := 1.6
	var length := maxf(span, 2.0)
	var centre := func(k: float) -> Vector3: return Vector3(0.0, 1.1, 0.5 + (length - 0.5) * smoothstep(0.0, 1.0, k))
	for i in 46:
		var offset := FxKit.random_direction() * rand(0.2, 0.9)
		var phase := rand(0.0, TAU)
		flare(c, rand(0.0, 0.15), LIFE - 0.15, MOTE, HIVE,
			func(k): return centre.call(k) + offset * (1.0 + k * 0.8) + Vector3(sin(k * 45.0 + phase), sin(k * 61.0 + phase), cos(k * 38.0 + phase)) * 0.18,
			func(k): return 0.18, func(k): return fade(k, 0.05, 0.25), 2.2)
	disc(c, 0.0, LIFE, GLOW, HIVE, Vector3.ZERO, func(k): return 1.0, func(k): return fade(k, 0.1, 0.25) * 0.5, {stretch = Vector3(1.1, 1.0, 1.1)})


# ---- Arcane.

func arcane_missiles(c: Cast, span: float) -> void:
	const MISSILES := 5
	const FLIGHT := 0.4
	const EVERY := 0.09
	var length := maxf(span, 2.0)
	var from := Vector3(0.0, 1.3, 0.3)
	var to := Vector3(0.0, 1.1, length)
	for i in MISSILES:
		var bend := Vector3((i - (MISSILES - 1) / 2.0) * 1.2, 2.4 + (i % 2) * 0.6, length * 0.4)
		var path := func(s: float) -> Vector3: return from * (1.0 - s) * (1.0 - s) + bend * 2.0 * s * (1.0 - s) + to * s * s
		var start := i * EVERY
		flare(c, start, FLIGHT, MOTE, ARCANE, path, func(k): return 0.45, func(k): return 1.0)
		line(c, start, FLIGHT, ARCANE, func(k): return path.call(maxf(k - 0.06, 0.0)), func(k): return path.call(k) - path.call(maxf(k - 0.2, 0.0)), 0.12, func(k): return 0.9)
		flare(c, start + FLIGHT, 0.2, STAR, ARCANE, to, 1.6)
		disc(c, start + FLIGHT, 0.3, SHOCK, ARCANE, FxKit.flat(to), func(k): return 1.2 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.18})
		for j in 6:
			spark(c, start + FLIGHT, rand(0.2, 0.35), ARCANE, to, FxKit.random_direction() * rand(4.0, 7.0), 3.0, 0.05, 0.03)


func mana_shield(c: Cast) -> void:
	const LIFE := 3.0
	globe(c, "energy", HEXES, 0.0, LIFE, ARCANE, func(k): return Vector3.ZERO, func(k): return 1.35 * overshoot(minf(k * LIFE / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.1), {gain = 1.1})
	disc(c, 0.0, LIFE, RUNES, ARCANE, Vector3.ZERO, func(k): return 1.45, func(k): return fade(k, 0.02, 0.1), {progress = func(k): return k * LIFE / 0.3})
	for i in 10:
		var angle := i * TAU / 10.0
		var high := 0.5 + 0.15 * (i % 4)
		flare(c, 0.1, LIFE - 0.2, MOTE, ARCANE, func(k): return around(angle + k * LIFE * 1.8) * 1.15 + Vector3.UP * high, func(k): return 0.2, func(k): return fade(k, 0.1, 0.1))


func rift_beam(c: Cast, span: float) -> void:
	const LIFE := 1.2
	var length := maxf(span, 2.0)
	var muzzle := Vector3(0.0, 1.2, 0.7)
	var end := Vector3(0.0, 1.2, length)
	var open := func(k: float) -> float: return out(minf(k * LIFE / 0.08, 1.0)) * (1.0 - smoothstep(0.0, 1.0, (k - 0.8) / 0.2)) * (1.0 + 0.08 * sin(k * 90.0))
	tube(c, 0.0, LIFE, 3, ARCANE, func(k): return [muzzle, end], func(k): return 0.42 * open.call(k), func(k): return 1.0, {speed = 1.5, gain = 1.3})
	tube(c, 0.0, LIFE, 3, ARCANE.with_main(ARCANE.hot), func(k): return [muzzle, end], func(k): return 0.14 * open.call(k), func(k): return 1.0, {speed = 2.0, gain = 1.5})
	var upright := Basis(Vector3.RIGHT, PI / 2.0)
	disc(c, 0.0, LIFE, RUNES, ARCANE, muzzle, func(k): return 1.0, func(k): return fade(k, 0.02, 0.2), {progress = func(k): return k * LIFE / 0.15, basis = upright, gain = 1.3})
	flare(c, 0.05, LIFE - 0.1, STAR, ARCANE, func(k): return end, func(k): return 2.0 + 0.5 * sin(k * 50.0), func(k): return fade(k, 0.05, 0.2))
	for i in 24:
		spark(c, rand(0.05, LIFE - 0.3), 0.3, ARCANE, end, FxKit.random_direction() * rand(4.0, 8.0), 3.0, 0.05, 0.03)
	disc(c, 0.0, LIFE, GLOW, ARCANE, Vector3(0.0, 0.0, (muzzle.z + length) / 2.0), func(k): return 1.0, func(k): return open.call(k) * 0.5, {stretch = Vector3(0.8, 1.0, (length - muzzle.z) / 2.0)})
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, ARCANE.main, func(age): return 1.2 * open.call(minf(age / LIFE, 1.0)))


func gravity_well(c: Cast, r: float) -> void:
	const LIFE := 2.2
	disc(c, 0.0, LIFE, SWIRL, VOID, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.08, 0.1), {spin = -5.0, gain = 1.2})
	for i in 5:
		disc(c, i * 0.4, 0.5, SHOCK, VOID, Vector3.ZERO, func(k): return r * (1.0 - k * 0.9), func(k): return sin(k * PI), {band = 0.12, gain = 1.3})
	globe(c, "void", 0, 0.0, LIFE, VOID, func(k): return Vector3.UP * 0.15, func(k): return 0.4 * fade(k, 0.05, 0.1), func(k): return 1.0)
	for i in 30:
		var angle := rand(0.0, TAU)
		var from := r * rand(0.6, 1.0)
		var high := rand(1.0, 2.5)
		flare(c, rand(0.0, LIFE - 0.6), 0.6, MOTE, VOID, func(k): return around(angle - k * 2.0) * from * (1.0 - k * k) + Vector3.UP * high * (1.0 - k), func(k): return 0.22, func(k): return fade(k, 0.2, 0.1))


func portal(c: Cast, span: float) -> void:
	const LIFE := 2.2
	var length := maxf(span, 2.0)
	var upright := Basis(Vector3.RIGHT, PI / 2.0)
	var gates: Array[Vector3] = [Vector3(0.0, 1.2, 0.8), Vector3(0.0, 1.2, length)]
	for gate in gates:
		disc(c, 0.0, LIFE, RUNES, TIDE, gate, func(k): return 1.1, func(k): return fade(k, 0.02, 0.1), {progress = func(k): return k * LIFE / 0.3, basis = upright, gain = 1.3})
		disc(c, 0.0, LIFE, SWIRL, PHANTOM, gate, func(k): return 1.0, func(k): return fade(k, 0.05, 0.1), {basis = upright, spin = 5.0, gain = 1.2})
		flare(c, 0.0, 0.3, STAR, TIDE, gate, 2.6)
	for i in 26:
		var off := Vector3(rand(-0.5, 0.5), rand(-0.5, 0.5), 0.0)
		flare(c, 0.2 + i * 0.06, 0.5, MOTE, TIDE, func(k): return gates[0].lerp(gates[1], k) + off + Vector3.UP * sin(k * PI) * 0.8, func(k): return 0.22, func(k): return fade(k, 0.15, 0.15))


func prismatic_spray(c: Cast, span: float) -> void:
	var length := maxf(span, 2.0)
	var mouth := Vector3(0.0, 1.1, 0.4)
	for i in 36:
		var way := Vector3(sin(rand(-0.5, 0.5)), rand(-0.15, 0.15), 1.0).normalized()
		var tone := PRISM[i % PRISM.size()]
		var reach := length * rand(0.7, 1.0)
		var start := rand(0.0, 0.12)
		line(c, start, rand(0.3, 0.45), tone, func(k): return mouth + way * reach * out(k), func(k): return way * 1.4 * (1.0 - k * 0.5), 0.1, func(k): return 1.0 - k * k)
		if i % 3 == 0:
			flare(c, start + 0.25, 0.2, STAR, tone, mouth + way * reach, 0.9)
	flare(c, 0.0, 0.2, STAR, PRISM[2].with_main(Color(1.0, 1.0, 1.0)), mouth, 2.0)


# ---- Holy.

func divine_shield(c: Cast) -> void:
	const LIFE := 3.0
	globe(c, "energy", HEXES, 0.0, LIFE, GOLD, func(k): return Vector3.ZERO, func(k): return 1.35 * overshoot(minf(k * LIFE / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.1), {gain = 1.2})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(1.25, 2.6), func(k): return fade(k, 0.05, 0.1) * 0.35, {speed = 0.8})
	disc(c, 0.0, LIFE, GLOW, GOLD, Vector3.ZERO, func(k): return 1.5, func(k): return fade(k, 0.05, 0.1) * 0.6)
	disc(c, 0.0, 0.4, SHOCK, GOLD, Vector3.ZERO, func(k): return 2.4 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	for i in 10:
		var angle := i * TAU / 10.0
		var high := 0.4 + 0.2 * (i % 5)
		flare(c, 0.1, LIFE - 0.2, STAR, GOLD, func(k): return around(angle - k * LIFE * 1.2) * 1.1 + Vector3.UP * high, func(k): return 0.5, func(k): return fade(k, 0.1, 0.1) * (0.6 + 0.4 * sin(k * 30.0 + angle)))


func consecration(c: Cast, r: float) -> void:
	const LIFE := 3.2
	disc(c, 0.0, LIFE, GLOW, GOLD, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.05, 0.1) * (0.5 + 0.15 * sin(k * 30.0)))
	disc(c, 0.0, LIFE, RUNES, GOLD, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.02, 0.1), {progress = func(k): return k * LIFE / 0.4, gain = 1.2})
	disc(c, 0.0, 0.45, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	for i in 28:
		var where := around(rand(0.0, TAU)) * r * 0.9 * sqrt(rand(0.0, 1.0))
		line(c, rand(0.0, LIFE - 0.9), 0.8, GOLD, func(k): return where + Vector3.UP * (0.5 + k * 2.0), func(k): return Vector3.UP * 1.4, 0.08, func(k): return sin(k * PI))
	shine(c, Vector3.UP, r * 1.3, GOLD.main, func(age): return 0.6 * fade(age / LIFE, 0.05, 0.1))


func holy_nova(c: Cast, r: float) -> void:
	disc(c, 0.0, 0.55, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	disc(c, 0.08, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 0.7 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.14})
	column(c, 0.0, 0.5, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(1.0, 4.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.5})
	flare(c, 0.0, 0.3, STAR, GOLD, Vector3.UP, 3.5)
	for i in 22:
		var way := around(rand(0.0, TAU))
		var tone := GOLD if i % 2 == 0 else VERDANT
		var far := r * rand(0.6, 1.0)
		flare(c, rand(0.0, 0.1), rand(0.6, 0.9), MOTE, tone, func(k): return way * far * out(k) + Vector3.UP * (0.6 + k * 1.2), func(k): return 0.25, func(k): return 1.0 - k)
	shine(c, Vector3.UP, r * 1.5, GOLD.main, func(age): return 1.5 * maxf(0.0, 1.0 - age / 0.6))


func seraph_wings(c: Cast) -> void:
	const LIFE := 2.0
	for side: float in [-1.0, 1.0]:
		for f in 3:
			# Each wing reaches out to its side and a little up; its feathers fan down below it.
			var splay: float = deg_to_rad(-110.0 if side < 0.0 else 110.0) - side * f * deg_to_rad(22.0)
			var hub := Vector3(side * 0.15, 1.5, -0.3)
			var size := 2.4 - f * 0.35
			var start := f * 0.04
			var place := func(k: float) -> Transform3D:
				var beat := sin(k * LIFE * 7.0) * 0.12 * side
				var basis := Basis(Vector3.BACK, splay + beat) * Basis(Vector3.RIGHT, PI / 2.0)
				if side > 0.0:
					basis *= Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
				return Transform3D(basis, hub)
			crescent(c, start, LIFE - start, place, size, 40.0, GOLD, 0.85, 0.1, 0.9)
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(0.7, 3.0), func(k): return fade(k, 0.1, 0.3) * 0.5)
	for i in 16:
		var where := Vector3(rand(-1.6, 1.6), rand(1.2, 2.6), rand(-0.6, 0.0))
		flare(c, rand(0.1, LIFE - 0.8), 0.8, MOTE, GOLD, func(k): return where + Vector3(sin(k * 8.0) * 0.15, -k * 1.0, 0.0), func(k): return 0.18, func(k): return fade(k, 0.2, 0.4))


func sacred_lances(c: Cast, r: float) -> void:
	const LANCES := 8
	const FALL := 0.2
	const EVERY := 0.08
	var drop := Vector3(0.6, 10.0, -0.4)
	var down := -drop.normalized()
	for i in LANCES:
		var spot := around(rand(0.0, TAU)) * r * 0.85 * sqrt(rand(0.05, 1.0))
		var start := i * EVERY
		line(c, start, FALL, GOLD, func(k): return (spot + drop).lerp(spot + Vector3.UP * 1.2, k * k), func(k): return down * 2.8, 0.24, func(k): return 1.0)
		line(c, start + FALL, 0.6, GOLD, func(k): return spot + Vector3.UP * 1.1, func(k): return down * 2.4, 0.2, func(k): return (1.0 - k) * (1.0 - k))
		flare(c, start + FALL, 0.22, STAR, GOLD, spot + Vector3.UP * 0.2, 2.2)
		disc(c, start + FALL, 0.35, SHOCK, GOLD, spot, func(k): return 1.3 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
		column(c, start + FALL, 0.3, LIGHT, GOLD, spot, func(k): return Vector2(0.3, 3.0), func(k): return 1.0 - k, {gain = 1.4})
	shine(c, Vector3.UP, r * 1.5, GOLD.main, func(age): return 0.0 if age < FALL else 1.2 * fade((age - FALL) / (LANCES * EVERY + 0.4), 0.0, 0.4))


# ---- Shadow.

func shadow_claws(c: Cast, r: float) -> void:
	# Three arcs of one swing round one centre, at three reaches: parallel claw marks.
	var chest := Vector3.UP * 1.3
	var basis := Basis(Vector3.BACK, deg_to_rad(50.0))
	for i in 3:
		crescent(c, i * 0.02, 0.4, Transform3D(basis, chest), r * (0.68 + 0.11 * i), 120.0, SHADOW, 0.08, 0.25, 1.6)
	var cut := chest + Vector3.BACK * r * 0.8
	flare(c, 0.05, 0.22, STAR, SHADOW, cut, 2.4)
	for i in 14:
		spark(c, 0.05, rand(0.25, 0.4), SHADOW, cut, FxKit.random_direction() * rand(4.0, 8.0), GRAVITY * 0.4, 0.06, 0.03)
	shine(c, cut, 3.0, SHADOW.main, func(age): return bump(age, 0.05, 0.35))


func soul_drain(c: Cast, span: float) -> void:
	const LIFE := 1.6
	var length := maxf(span, 2.0)
	var hand := Vector3(0.0, 1.2, 0.4)
	var foe := Vector3(0.0, 1.1, length)
	tube(c, 0.0, LIFE, SPIRAL, SHADOW, func(k): return [foe, hand], func(k): return 0.2 * (1.0 + 0.15 * sin(k * 70.0)), func(k): return fade(k, 0.05, 0.15), {twist = 8.0, speed = 1.5, gain = 1.4})
	tube(c, 0.0, LIFE, 3, SHADOW, func(k): return [foe, hand], func(k): return 0.08, func(k): return fade(k, 0.05, 0.15), {speed = 1.5, gain = 1.2})
	for i in 30:
		var phase := rand(0.0, TAU)
		flare(c, i * 0.042, 0.35, MOTE, HEX, func(k): return foe.lerp(hand, k) + Vector3(sin(k * 12.0 + phase), cos(k * 9.0 + phase), 0.0) * 0.25, func(k): return 0.22, func(k): return fade(k, 0.2, 0.2))
	globe(c, "void", 0, 0.0, LIFE, VOID, func(k): return foe, func(k): return 0.35 * fade(k, 0.05, 0.15) * (1.0 + 0.1 * sin(k * 40.0)), func(k): return 1.0)
	globe(c, "energy", ORB, 0.0, LIFE, SHADOW, func(k): return hand, func(k): return 0.25 * fade(k, 0.1, 0.15), func(k): return 1.0)


func death_coil(c: Cast, span: float) -> void:
	const FLIGHT := 0.4
	var length := maxf(span, 2.0)
	var from := Vector3(0.0, 1.2, 0.5)
	var to := Vector3(0.0, 1.1, length)
	var path := func(k: float) -> Vector3: return from.lerp(to, k)
	globe(c, "void", 0, 0.0, FLIGHT, VOID, path, func(k): return 0.32, func(k): return 1.0)
	globe(c, "energy", SHELL, 0.0, FLIGHT, SHADOW, path, func(k): return 0.5, func(k): return 0.9)
	for i in 16:
		var s := (i + 0.5) / 16.0
		var spot: Vector3 = path.call(s) + Vector3(sin(s * 25.0), cos(s * 25.0), 0.0) * 0.3
		flare(c, s * FLIGHT, 0.45, MOTE, SHADOW, func(k): return spot + Vector3.UP * k * 0.3, func(k): return 0.25 * (1.0 - k), func(k): return 1.0 - k)
	globe(c, "void", 0, FLIGHT, 0.35, VOID, func(k): return to, func(k): return 0.3 + 0.9 * out(k), func(k): return 1.0 - k)
	globe(c, "energy", SHELL, FLIGHT, 0.35, SHADOW, func(k): return to, func(k): return 0.5 + 1.2 * out(k), func(k): return 1.0 - k)
	disc(c, FLIGHT, 0.4, SHOCK, SHADOW, FxKit.flat(to), func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
	flare(c, FLIGHT, 0.22, STAR, SHADOW, to, 2.4)
	for i in 12:
		var push := FxKit.random_direction() * rand(1.0, 2.0)
		flare(c, FLIGHT, 0.5, MOTE, SHADOW, func(k): return to + push * out(k), func(k): return 0.3, func(k): return 1.0 - k)


func shade_clones(c: Cast) -> void:
	const DASH := 0.3
	globe(c, "void", 0, 0.0, 0.18, VOID, func(k): return Vector3.UP * 0.9, func(k): return 0.7 * (1.0 - k), func(k): return 1.0)
	disc(c, 0.0, 0.35, SHOCK, SHADOW, Vector3.ZERO, func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.2})
	for turn: float in [-0.9, 0.0, 0.9]:
		var way := around(turn)
		var end := way * 3.5 + Vector3.UP * 0.85
		globe(c, "energy", SHELL, 0.0, DASH, SHADOW, func(k): return Vector3.UP * 0.85 + way * 3.5 * out(k), func(k): return 1.0, func(k): return 0.9, {mesh = _ghost})
		globe(c, "energy", SHELL, DASH, 0.35, SHADOW, func(k): return end, func(k): return 1.0, func(k): return 0.9 * (1.0 - k), {mesh = _ghost})
		for j in 4:
			var off := Vector3(rand(-0.3, 0.3), rand(-0.5, 0.6), rand(-0.3, 0.3))
			line(c, rand(0.0, 0.1), 0.3, SHADOW, func(k): return Vector3.UP * 0.85 + off + way * 3.5 * out(k) * 0.7, func(k): return way * 1.5 * (1.0 - k), 0.04, func(k): return 1.0 - k)
		var slash := Basis(Vector3.UP, turn) * Basis(Vector3.BACK, deg_to_rad(-15.0))
		crescent(c, DASH, 0.3, Transform3D(slash, end - slash * Vector3.BACK * 0.2), 1.3, 200.0, SHADOW, 0.35, 0.3, 1.3)


func curse(c: Cast) -> void:
	const LIFE := 2.2
	var sigil := Vector3.UP * 2.5
	disc(c, 0.0, LIFE, RUNES, HEX, Vector3.ZERO, func(k): return 1.6, func(k): return fade(k, 0.02, 0.1), {progress = func(k): return k * LIFE / 0.35, gain = 1.3})
	disc(c, 0.0, LIFE, GLOW, HEX, Vector3.ZERO, func(k): return 1.6, func(k): return fade(k, 0.05, 0.1) * 0.5)
	disc(c, 0.0, 0.4, SHOCK, HEX, Vector3.ZERO, func(k): return 2.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	globe(c, "void", 0, 0.0, LIFE, VOID.with_main(HEX.main), func(k): return sigil, func(k): return 0.28 * fade(k, 0.05, 0.1) * (1.0 + 0.1 * sin(k * 30.0)), func(k): return 1.0)
	flare(c, 0.0, LIFE, STAR, HEX, func(k): return sigil, func(k): return 1.3 + 0.3 * sin(k * 30.0), func(k): return fade(k, 0.05, 0.1))
	for i in 26:
		var where := around(rand(0.0, TAU)) * rand(0.2, 0.8) + Vector3.UP * rand(2.0, 2.4)
		line(c, rand(0.0, LIFE - 0.6), 0.55, HEX, func(k): return where + Vector3.DOWN * where.y * k * k, func(k): return Vector3.DOWN * 0.6, 0.05, func(k): return fade(k, 0.1, 0.2))


# ======== The Study set (was FxSkillsStudy.cs) ========
# The case-study skills (docs/hero-case-study.md): our own versions of the mechanics of classic
# hero kits, built from the same pieces as the rest, plus walls, ribbons, cone marks and props.

static var WIND := Tone.new(Color(0.55, 0.95, 0.92), Color(0.95, 1.0, 1.0), Color(0.08, 0.32, 0.35))
static var FEY := Tone.new(Color(0.72, 0.55, 1.0), Color(1.0, 0.92, 1.0), Color(0.25, 0.15, 0.5))
static var ROSE := Tone.new(Color(1.0, 0.4, 0.7), Color(1.0, 0.88, 0.95), Color(0.4, 0.05, 0.2))
static var DOOM := Tone.new(Color(0.3, 0.9, 0.35), Color(0.85, 1.0, 0.8), Color(0.02, 0.12, 0.04))
static var SOUL := Tone.new(Color(0.35, 1.0, 0.65), Color(0.9, 1.0, 0.95), Color(0.02, 0.25, 0.12))
static var CYAN := Tone.new(Color(0.25, 0.95, 1.0), Color(0.9, 1.0, 1.0), Color(0.02, 0.25, 0.4))
static var SMOKE := Tone.new(Color(0.45, 0.42, 0.4), Color(0.85, 0.8, 0.75), Color(0.12, 0.1, 0.08))
static var EMBER := Tone.new(Color(1.0, 0.25, 0.05), Color(1.0, 0.8, 0.5), Color(0.3, 0.0, 0.0))
static var VERDICT := Tone.new(Color(0.9, 0.05, 0.05), Color(1.0, 0.85, 0.8), Color(0.12, 0.0, 0.0))

var _totem: ArrayMesh
var _trap: ArrayMesh
var _rocket: ArrayMesh
var _lantern: ArrayMesh
var _shard: ArrayMesh
var _sword: ArrayMesh
var _crags: Array[ArrayMesh] = []
var _ice_block: ShaderMaterial
var _metal: ShaderMaterial
var _rocket_paint: ShaderMaterial
var _lantern_body: ShaderMaterial
var _totem_light: ShaderMaterial
var _verdict_blade: ShaderMaterial
var _block: BoxMesh = _new_block()


static func _new_block() -> BoxMesh:
	var block := BoxMesh.new()
	block.size = Vector3.ONE
	return block


var totem_mesh: ArrayMesh:
	get:
		if _totem == null:
			_totem = FxProps.totem()
		return _totem

var trap_mesh: ArrayMesh:
	get:
		if _trap == null:
			_trap = FxProps.trap()
		return _trap

var rocket_mesh: ArrayMesh:
	get:
		if _rocket == null:
			_rocket = FxProps.rocket()
		return _rocket

var lantern_mesh: ArrayMesh:
	get:
		if _lantern == null:
			_lantern = FxProps.lantern()
		return _lantern

var shard_mesh: ArrayMesh:
	get:
		if _shard == null:
			_shard = FxCrystalMesh.shard(6)
		return _shard

var sword_mesh: ArrayMesh:
	get:
		if _sword == null:
			_sword = FxProps.sword()
		return _sword

var crags: Array[ArrayMesh]:
	get:
		if _crags.is_empty():
			for i in FxProps.ROCK_SPIKE_LOOKS:
				_crags.append(FxProps.rock_spike(i))
		return _crags

var ice_block: ShaderMaterial:
	get:
		if _ice_block == null:
			_ice_block = FxKit.crystal(Color(0.55, 0.82, 1.0), Color(0.92, 0.98, 1.0), 0.8, 0.15)
		return _ice_block

var metal: ShaderMaterial:
	get:
		if _metal == null:
			_metal = FxKit.crystal(Color(0.3, 0.3, 0.34), Color(1.0, 0.6, 0.25), 0.5, 0.05)
		return _metal

var rocket_paint: ShaderMaterial:
	get:
		if _rocket_paint == null:
			_rocket_paint = FxKit.crystal(Color(0.75, 0.18, 0.15), Color(1.0, 0.85, 0.4), 0.5, 0.1)
		return _rocket_paint

var lantern_body: ShaderMaterial:
	get:
		if _lantern_body == null:
			_lantern_body = FxKit.crystal(Color(0.15, 0.25, 0.2), Color(0.5, 1.0, 0.7), 0.6, 0.1)
		return _lantern_body

var totem_light: ShaderMaterial:
	get:
		if _totem_light != null:
			return _totem_light
		_totem_light = FxKit.spectral(VERDANT.main)
		_totem_light.set_shader_parameter("uGain", 1.8)
		return _totem_light

var verdict_blade: ShaderMaterial:
	get:
		if _verdict_blade != null:
			return _verdict_blade
		_verdict_blade = FxKit.spectral(GOLD.main)
		_verdict_blade.set_shader_parameter("uGain", 1.3)
		_verdict_blade.set_shader_parameter("uRunes", 1.8)
		return _verdict_blade


func study(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.CINDER_WAVE: cinder_wave(c, span)
		FxSkill.PYRE_STRIKE: pyre_strike(c, r)
		FxSkill.CRIMSON_VERDICT: crimson_verdict(c, span)
		FxSkill.RIME_BLOOM: rime_bloom(c, r)
		FxSkill.RIME_SHACKLE: rime_shackle(c)
		FxSkill.FROZEN_EXPANSE: frozen_expanse(c, r)
		FxSkill.SKYBOLT: skybolt(c)
		FxSkill.HEAVENS_WRATH: heavens_wrath(c, r)
		FxSkill.SOLAR_BRAND: solar_brand(c, r)
		FxSkill.ROLLING_CINDERSTONE: rolling_cinderstone(c, r, span)
		FxSkill.CONCUSSIVE_WAVE: concussive_wave(c, span)
		FxSkill.RIME_RAMPART: rime_rampart(c, r)
		FxSkill.STEEL_CYCLONE: steel_cyclone(c)
		FxSkill.MENDING_TOTEM: mending_totem(c, r)
		FxSkill.THOUSAND_STEPS: thousand_steps(c, r)
		FxSkill.REWIND_STEP: rewind_step(c, span)
		FxSkill.STILLED_MOMENT: stilled_moment(c)
		FxSkill.STOPPED_HOUR: stopped_hour(c, r)
		FxSkill.RIVEN_RIDGE: riven_ridge(c, span)
		FxSkill.TREMOR_RING: tremor_ring(c)
		FxSkill.RESOUNDING_SLAM: resounding_slam(c, r)
		FxSkill.DRIFTING_MOTE: drifting_mote(c, span)
		FxSkill.FEY_RIFT: fey_rift(c, span)
		FxSkill.DREAMTETHER: dreamtether(c, r)
		FxSkill.THORNLINE: thornline(c, span)
		FxSkill.POLYMORPH_PUFF: polymorph_puff(c)
		FxSkill.SUNDERING_FINGER: sundering_finger(c, span)
		FxSkill.FIREWING_DIVE: firewing_dive(c, span)
		FxSkill.EMBER_WISPS: ember_wisps(c, span)
		FxSkill.SOLAR_LANCE: solar_lance(c, span)
		FxSkill.REBORN_STAR: reborn_star(c, r)
		FxSkill.GALE_THRUST: gale_thrust(c, span)
		FxSkill.GALE_BARRIER: gale_barrier(c, r)
		FxSkill.GALE_STEP: gale_step(c, span)
		FxSkill.SKYWARD_CUT: skyward_cut(c)
		FxSkill.RETURNING_ORB: returning_orb(c, span)
		FxSkill.SPIRIT_WISPS: spirit_wisps(c, r)
		FxSkill.BEGUILING_MOTE: beguiling_mote(c, span)
		FxSkill.SPIRIT_STEPS: spirit_steps(c, span)
		FxSkill.BIND_OF_DAWN: bind_of_dawn(c, span)
		FxSkill.PRISM_WARD: prism_ward(c, span)
		FxSkill.LINGERING_STAR: lingering_star(c, r, span)
		FxSkill.RADIANT_LANCE: radiant_lance(c, span)
		FxSkill.SHOCK_LINE: shock_line(c, span)
		FxSkill.SNAP_TRAPS: snap_traps(c, span)
		FxSkill.GRAND_ROCKET: grand_rocket(c, r, span)
		FxSkill.REAPING_HOOK: reaping_hook(c, span)
		FxSkill.LANTERN_TOSS: lantern_toss(c, span)
		FxSkill.CHAIN_SWEEP: chain_sweep(c, r)
		FxSkill.SPECTRAL_CAGE: spectral_cage(c, r)
		FxSkill.ARCANE_BOLT: arcane_bolt(c, span)
		FxSkill.SHIFT_SHOT: shift_shot(c, span)
		FxSkill.LONGSHOT_BARRAGE: longshot_barrage(c, span)
		FxSkill.LANDSLIDE_CHARGE: landslide_charge(c, r, span)
		FxSkill.FLARE_FAN: flare_fan(c, r)
		FxSkill.EMBER_SHROUD: ember_shroud(c)
		FxSkill.GUARDIANS_FALL: guardians_fall(c, r)
		FxSkill.SWORD_OF_VERDICT: sword_of_verdict(c, r)
		FxSkill.UMBRAL_BIND: umbral_bind(c, span)
		FxSkill.BLIGHT_POOL: blight_pool(c, r)
		FxSkill.UMBRAL_WARD: umbral_ward(c)
		FxSkill.SOUL_FETTERS: soul_fetters(c, r)
		_: extra(skill, c, r, span)


## [param count] points spread round the spot, between half and all of [param r] out, evenly round with a little jitter.
static func spread(count: int, r: float) -> Array[Vector3]:
	var turn := rand(0.0, TAU)
	var points: Array[Vector3] = []
	for i in count:
		points.append(around(turn + i * TAU / count + rand(-0.3, 0.3)) * r * rand(0.55, 1.0))
	return points


## A flat transform for a disc at [param pos], [param radius] metres round, turned by [param turn].
static func lay(pos: Vector3, radius: float, turn = null) -> Transform3D:
	return Transform3D((turn if turn != null else Basis.IDENTITY) * Basis.from_scale(Vector3.ONE * maxf(radius, 1e-3)), pos + Vector3.UP * LIFT)


# ---- Fire.

func cinder_wave(c: Cast, span: float) -> void:
	const SPREAD1 := 0.38
	const TRAVEL := 0.55
	var length := maxf(span, 2.0)
	disc(c, 0.0, 1.6, CONE, FLAME, func(_k): return lay(Vector3.ZERO, length), func(k): return fade(k, 0.02, 0.5),
		{progress = func(k): return out(minf(k * 1.6 / TRAVEL, 1.0)), cone = SPREAD1, gain = 1.3})
	# The front: a fan's rim at the cone's reach, scaled out as it goes.
	crescent(c, 0.0, TRAVEL + 0.15, func(k): return Transform3D(Basis.from_scale(Vector3.ONE * maxf(0.05, out(minf(k * (TRAVEL + 0.15) / TRAVEL, 1.0)))), Vector3.UP * 0.35),
		length, rad_to_deg(SPREAD1 * 2.0), FLAME, 0.28, 0.06, 1.6)
	for i in 14:
		var s := rand(0.25, 1.0)
		var pos := around(rand(-SPREAD1, SPREAD1) * 0.9) * length * s
		var tall := rand(0.8, 1.6)
		column(c, s * TRAVEL, 0.5, FIRE, FLAME, pos, func(k): return Vector2(0.3, tall * out(minf(k * 6.0, 1.0))), func(k): return 1.0 - k, {gain = 1.4, speed = 2.0})
		spark(c, s * TRAVEL, rand(0.4, 0.7), FLAME, pos + Vector3.UP * 0.3, Vector3.UP * rand(3.0, 6.0) + FxKit.jitter(1.0), GRAVITY * 0.4, 0.06, 0.04)
	cue(c, TRAVEL * 0.6, func(): world.patch(at(c, Vector3(0.0, 0.0, length * 0.6)), length * 0.3, 2.0, fire_color(), FxGround.FIRE))
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, FLAME.main, func(age): return 1.5 * fade(age / 1.2, 0.05, 0.5))


func pyre_strike(c: Cast, r: float) -> void:
	const ERUPT := 0.35
	var reach := r * 0.7
	disc(c, 0.0, ERUPT + 0.04, TELEGRAPH, FLAME, Vector3.ZERO, func(_k): return reach, func(_k): return 0.8, {progress = func(k): return k * 1.1})
	cue(c, ERUPT, func(): world.explosion(at(c, Vector3.UP * 0.3), reach * 1.1, fire_color(), FxBurst.FIRE))
	column(c, ERUPT, 0.55, FIRE, FLAME, Vector3.ZERO, func(k): return Vector2(reach * (0.75 + 0.2 * k), 2.4 * out(minf(k * 6.0, 1.0))), func(k): return 1.0 - k * k,
		{erode = func(k): return k * 0.9, gain = 1.6, speed = 2.4})
	disc(c, ERUPT, 0.4, SHOCK, FLAME, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	flare(c, ERUPT, 0.25, STAR, FLAME, Vector3.UP * 0.8, 3.2)
	for i in 20:
		var way := around(rand(0.0, TAU))
		spark(c, ERUPT, rand(0.5, 0.9), FLAME, way * rand(0.0, reach), way * rand(1.0, 3.0) + Vector3.UP * rand(6.0, 11.0), GRAVITY * 0.7, 0.07, 0.035)
	shine(c, Vector3.UP, r * 1.6, FLAME.main, func(age): return 0.2 if age < ERUPT else 2.0 * maxf(0.0, 1.0 - (age - ERUPT) / 0.6))


func crimson_verdict(c: Cast, span: float) -> void:
	const CHARGE := 0.15
	const LIFE := 0.4
	var length := maxf(span, 2.0)
	var hand := Vector3(0.0, 1.3, 0.5)
	var foe := Vector3(0.0, 1.1, length)
	flare(c, 0.0, CHARGE + 0.05, STAR, VERDICT, func(_k): return hand, func(k): return 0.6 + 2.0 * k, func(_k): return 1.0)
	for i in 10:
		var from := hand + FxKit.random_direction() * 1.2
		flare(c, 0.0, CHARGE, MOTE, VERDICT, func(k): return from.lerp(hand, k * k), func(_k): return 0.2, func(_k): return 1.0)
	bolt(c, CHARGE, LIFE, VERDICT, hand, foe, 0.32, 10, 0.45)
	bolt(c, CHARGE, LIFE * 0.8, VERDICT.with_main(VERDICT.hot), hand, foe, 0.1, 10, 0.3)
	tube(c, CHARGE, LIFE * 0.6, BEAM, VERDICT, func(_k): return [hand, foe], func(k): return 0.12 * (1.0 - k), func(_k): return 1.0, {speed = 3.0, gain = 1.4})
	cue(c, CHARGE, func(): world.explosion(at(c, foe), 1.3, VERDICT.main, FxBurst.DOME))
	flare(c, CHARGE, 0.3, STAR, VERDICT, foe, 3.6)
	disc(c, CHARGE, 0.35, SHOCK, VERDICT, FxKit.flat(foe), func(k): return 2.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	for i in 18:
		spark(c, CHARGE, rand(0.3, 0.6), EMBER, foe, FxKit.random_direction() * rand(5.0, 10.0), GRAVITY * 0.6, 0.06, 0.035)
	shine(c, foe, 4.0, VERDICT.main, func(age): return 2.0 * bump(age, CHARGE, 0.4))


func rolling_cinderstone(c: Cast, r: float, span: float) -> void:
	const FALL := 0.5
	const ROLL := 1.4
	var length := maxf(span, 2.0)
	var size := 0.55 * r / 3.0
	var land := Vector3(0.0, size, 0.8)
	var sky := land + Vector3(-1.5, 9.0, -3.0)
	var track := func(t: float) -> Vector3: return sky.lerp(land, t / FALL * (t / FALL)) if t < FALL else land + Vector3.BACK * (length - 0.8) * smoothstep(0.0, 1.0, (t - FALL) / ROLL)
	var life := FALL + ROLL
	var spin := Vector3.RIGHT
	prop(c, 0.0, life, _rock, _stone, func(k): return Transform3D(Basis(spin, k * life * 6.0) * Basis.from_scale(Vector3.ONE * size), track.call(k * life)))
	globe(c, "energy", SHELL, 0.0, life, MAGMA, func(k): return track.call(k * life), func(_k): return size * 1.35, func(_k): return 1.0, {gain = 1.3})
	line(c, 0.0, FALL, MAGMA, func(k): return track.call(k * FALL), func(_k): return (sky - land).normalized() * 2.2, 0.5, func(_k): return 1.0)
	cue(c, FALL, func(): world.explosion(at(c, land), r * 0.5, fire_color(), FxBurst.FIRE))
	var patches := maxi(2, int((length - 0.8) / 1.2))
	for i in range(1, patches + 1):
		var s := float(i) / patches
		var spot := FxKit.flat(land) + Vector3.BACK * (length - 0.8) * s
		cue(c, FALL + ROLL * lerpf(0.15, 0.9, s), func(): world.patch(at(c, spot), 0.8, 2.0, fire_color(), FxGround.FIRE))
	for i in 30:
		var t := rand(FALL, life)
		spark(c, t, rand(0.3, 0.6), FLAME, track.call(t), Vector3(rand(-2.0, 2.0), rand(2.0, 5.0), rand(-3.0, 0.0)), GRAVITY, 0.07, 0.035)
	shine(c, Vector3.UP, length, FLAME.main, func(age): return 0.4 if age < FALL else 1.2 * fade((age - FALL) / ROLL, 0.0, 0.2))


func firewing_dive(c: Cast, span: float) -> void:
	const LIFE := 1.0
	const TRAIL := 0.32
	var length := maxf(span, 2.0)
	var path := func(s: float) -> Vector3: return Vector3(1.8 * sin(s * TAU), 0.9 + 0.7 * sin(s * PI), length * sin(s * PI))
	var window := func(k: float) -> Array:
		var head := minf(k * (LIFE + TRAIL) / LIFE, 1.0)
		return [maxf(0.0, head - TRAIL), head]
	ribbon(c, 0.0, LIFE + TRAIL, 1, FLAME, path, window, 1.3, func(_k): return 1.0, 1.6)
	globe(c, "energy", ORB, 0.0, LIFE, FLAME, func(k): return path.call(k), func(_k): return 0.4, func(_k): return 1.0, {gain = 1.4})
	flare(c, 0.0, LIFE, STAR, FLAME, func(k): return path.call(k), func(_k): return 1.4, func(_k): return 1.0)
	for i in 6:
		var s := (i + 0.5) / 6.0
		var spot := FxKit.flat(path.call(s))
		cue(c, s * LIFE, func(): world.patch(at(c, spot), 0.7, 1.6, fire_color(), FxGround.FIRE))
	for i in 24:
		var s := rand(0.0, 1.0)
		spark(c, s * LIFE, rand(0.4, 0.7), FLAME, path.call(s), FxKit.jitter(2.0) + Vector3.UP * 2.0, GRAVITY * 0.5, 0.06, 0.04)
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, FLAME.main, func(age): return fade(age / (LIFE + TRAIL), 0.05, 0.3) * 1.2)


func ember_wisps(c: Cast, span: float) -> void:
	const WISPS := 4
	const ORBIT := 1.2
	const FLIGHT := 0.35
	const EVERY := 0.15
	var length := maxf(span, 2.0)
	for i in WISPS:
		var phase := i * TAU / WISPS
		var launch := ORBIT + i * EVERY
		var target := Vector3((i - 1.5) * 0.9, 0.2, length)
		var orbit := func(t: float) -> Vector3: return around(phase + t * 4.0) * 1.1 + Vector3.UP * 1.3
		var from: Vector3 = orbit.call(launch)
		var arc := func(s: float) -> Vector3: return from.lerp(target, s) + Vector3.UP * 2.5 * s * (1.0 - s) * 2.0
		var track := func(k: float) -> Vector3:
			var t := k * (launch + FLIGHT)
			return orbit.call(t) if t < launch else arc.call((t - launch) / FLIGHT)
		var life := launch + FLIGHT
		globe(c, "energy", ORB, 0.0, life, FLAME, track, func(k): return 0.2 * out(minf(k * life / 0.2, 1.0)), func(_k): return 1.0, {gain = 1.4})
		flare(c, 0.0, life, MOTE, FLAME, track, func(_k): return 0.8, func(_k): return 0.8)
		line(c, launch, FLIGHT, FLAME, func(k): return arc.call(maxf(k - 0.08, 0.0)), func(k): return arc.call(k) - arc.call(maxf(k - 0.25, 0.0)), 0.2, func(_k): return 1.0)
		cue(c, life, func(): world.explosion(at(c, target), 1.1, fire_color(), FxBurst.FIRE))
	shine(c, Vector3.UP * 1.3, 3.0, FLAME.main, func(_age): return 0.6)


func solar_lance(c: Cast, span: float) -> void:
	const LIFE := 2.4
	var length := maxf(span, 3.0)
	var hand := Vector3(0.0, 1.3, 0.5)
	var end := func(k: float) -> Vector3: return hand + Vector3(sin(sin(k * 3.0) * 0.18), -0.2, cos(sin(k * 3.0) * 0.18)) * (length - 0.5)
	var open := func(k: float) -> float: return out(minf(k * LIFE / 0.15, 1.0)) * (1.0 - smoothstep(0.0, 1.0, (k - 0.88) / 0.12)) * (1.0 + 0.07 * sin(k * 120.0))
	tube(c, 0.0, LIFE, BEAM, FLAME, func(k): return [hand, end.call(k)], func(k): return 0.55 * open.call(k), func(_k): return 1.0, {speed = 2.0, gain = 1.4})
	tube(c, 0.0, LIFE, BEAM, FLAME.with_main(FLAME.hot), func(k): return [hand, end.call(k)], func(k): return 0.2 * open.call(k), func(_k): return 1.0, {speed = 3.0, gain = 1.6})
	flare(c, 0.0, LIFE, STAR, FLAME, func(_k): return hand, func(k): return 2.6 * open.call(k) + 0.3, func(_k): return 1.0)
	flare(c, 0.0, LIFE, STAR, FLAME, end, func(k): return 2.0 * open.call(k), func(_k): return 1.0)
	for i in 40:
		var t := rand(0.1, LIFE - 0.3)
		spark(c, t, 0.35, FLAME, end.call(t / LIFE), FxKit.random_direction() * rand(3.0, 7.0) + Vector3.UP * 2.0, GRAVITY * 0.5, 0.06, 0.035)
	for i in 4:
		var moment := 0.2 + i * 0.5
		cue(c, moment, func(): world.patch(at(c, FxKit.flat(end.call(moment / LIFE))), 0.9, 1.5, fire_color(), FxGround.FIRE))
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, FLAME.main, func(age): return 1.6 * open.call(minf(age / LIFE, 1.0)))


func reborn_star(c: Cast, r: float) -> void:
	const BLOW := 2.2
	var heart := Vector3.UP * 1.5
	globe(c, "energy", ORB, 0.0, BLOW, FLAME, func(_k): return heart, func(k): return (0.5 + 0.6 * k) * (1.0 + 0.05 * sin(k * k * 80.0)), func(_k): return 1.0, {gain = 1.5})
	globe(c, "energy", SHELL, 0.0, BLOW, EMBER, func(_k): return heart, func(k): return (0.7 + 0.8 * k), func(_k): return 0.7, {gain = 1.2})
	for i in 3:
		var tilt := Basis(Vector3.BACK, i * 1.05 + 0.4) * Basis(Vector3.RIGHT, PI / 2.0)
		var speed := 2.0 + i * 0.7
		disc(c, 0.05, BLOW - 0.05, RUNES, FLAME, func(k): return Transform3D(Basis(Vector3.UP, k * BLOW * speed) * tilt * Basis.from_scale(Vector3.ONE * (1.2 + 0.6 * k)), heart),
			func(k): return fade(k, 0.05, 0.0), {progress = func(k): return k * BLOW / 0.4, gain = 1.2})
	disc(c, 0.0, BLOW, GLOW, FLAME, Vector3.ZERO, func(_k): return r * 0.8, func(k): return 0.3 + 0.5 * k)
	cue(c, BLOW, func(): world.explosion(at(c, heart), r, fire_color(), FxBurst.FIRE))
	flare(c, BLOW, 0.4, STAR, FLAME, heart, 5.0)
	disc(c, BLOW, 0.6, SHOCK, FLAME, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	for i in 30:
		spark(c, BLOW, rand(0.5, 0.9), FLAME, heart, FxKit.random_direction() * rand(6.0, 12.0), GRAVITY * 0.4, 0.08, 0.04)
	shine(c, heart, r * 2.0, FLAME.main, func(age): return 0.5 + 0.7 * age / BLOW if age < BLOW else 2.4 * maxf(0.0, 1.0 - (age - BLOW) / 0.6))


func snap_traps(c: Cast, span: float) -> void:
	const TOSS := 0.35
	const ARMED := 1.2
	const EVERY := 0.15
	var length := maxf(span, 2.0)
	var hand := Vector3(0.0, 1.1, 0.4)
	for i in 3:
		var spot := Vector3((i - 1) * 1.3, 0.0, length * (0.65 + 0.15 * (i % 2)))
		var snap := ARMED + i * EVERY
		var arc := func(s: float) -> Vector3: return hand.lerp(spot, s) + Vector3.UP * 2.0 * s * (1.0 - s) * 2.0
		var spin := rand(0.0, TAU)
		var place := func(k: float) -> Transform3D:
			var t := k * snap
			var pos: Vector3 = arc.call(t / TOSS) if t < TOSS else spot
			var turn := Basis(Vector3.RIGHT, t * 14.0) if t < TOSS else Basis.IDENTITY
			return Transform3D(Basis(Vector3.UP, spin) * turn * Basis.from_scale(Vector3.ONE * 1.4), pos)
		prop(c, 0.0, snap, trap_mesh, metal, place)
		disc(c, TOSS, snap - TOSS, GLOW, EMBER, spot, func(_k): return 0.8, func(k): return 0.4 + 0.3 * sin(k * 40.0))
		cue(c, snap, func(): world.explosion(at(c, spot + Vector3.UP * 0.2), 1.0, fire_color(), FxBurst.FIRE))
		flare(c, snap, 0.2, STAR, EMBER, spot + Vector3.UP * 0.3, 2.0)


func grand_rocket(c: Cast, r: float, span: float) -> void:
	const FLIGHT := 0.9
	var length := maxf(span, 3.0)
	var from := Vector3(0.0, 1.4, 0.5)
	var to := Vector3(0.0, 0.6, length)
	var pace := func(k: float) -> float: return k * k * 0.6 + k * 0.4
	var track := func(k: float) -> Vector3: return from.lerp(to, pace.call(k)) + Vector3.UP * 1.2 * sin(pace.call(k) * PI)
	var place := func(k: float) -> Transform3D:
		var way: Vector3 = (track.call(minf(k + 0.02, 1.0)) - track.call(maxf(k - 0.02, 0.0))).normalized()
		return Transform3D(along(way, 1.0, 1.0) * Basis.from_scale(Vector3.ONE * 1.1), track.call(k))
	prop(c, 0.0, FLIGHT, rocket_mesh, rocket_paint, place)
	line(c, 0.0, FLIGHT, EMBER, func(k): return track.call(k) - (track.call(minf(k + 0.02, 1.0)) - track.call(k)).normalized() * 0.9, func(k): return (track.call(minf(k + 0.02, 1.0)) - track.call(k)).normalized() * 1.4, 0.35, func(_k): return 1.0)
	for i in 26:
		var s := (i + 0.5) / 26.0
		var puff: Vector3 = track.call(s)
		flare(c, s * FLIGHT, 1.0, MOTE, SMOKE, func(k): return puff + Vector3.UP * k * 0.6, func(k): return 0.5 + 0.9 * k, func(k): return (1.0 - k) * 0.5, 0.8)
	cue(c, FLIGHT, func(): world.explosion(at(c, to), r, fire_color(), FxBurst.FIRE))
	disc(c, FLIGHT, 0.6, SHOCK, EMBER, FxKit.flat(to), func(k): return r * 1.4 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	disc(c, FLIGHT, 1.6, CRACKS, EMBER, FxKit.flat(to), func(_k): return r * 0.7, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
	for i in 24:
		var way := around(rand(0.0, TAU))
		spark(c, FLIGHT, rand(0.5, 0.9), RUBBLE, FxKit.flat(to) + Vector3.UP * 0.4, way * rand(3.0, 7.0) + Vector3.UP * rand(5.0, 9.0), GRAVITY * 1.2, 0.12, 0.02)
	shine(c, to + Vector3.UP, r * 2.0, EMBER.main, func(age): return 0.4 if age < FLIGHT else 2.4 * maxf(0.0, 1.0 - (age - FLIGHT) / 0.6))


func flare_fan(c: Cast, r: float) -> void:
	const SPREAD1 := 0.6
	var reach := r * 1.3
	disc(c, 0.0, 1.4, CONE, FLAME, func(_k): return lay(Vector3.ZERO, reach), func(k): return fade(k, 0.02, 0.6),
		{progress = func(k): return out(minf(k * 1.4 / 0.2, 1.0)), cone = SPREAD1, gain = 1.4})
	var mouth := Vector3(0.0, 1.0, 0.4)
	for i in 40:
		var way := Vector3(sin(rand(-SPREAD1, SPREAD1)), rand(-0.25, 0.05), 1.0).normalized()
		var far := reach * rand(0.6, 1.0)
		var tone := MAGMA if i % 3 == 0 else FLAME
		flare(c, rand(0.0, 0.08), rand(0.3, 0.45), MOTE, tone, func(k): return mouth + way * far * out(k), func(k): return 0.5 + 1.6 * k, func(k): return (1.0 - k) * 0.8, 1.2)
	flare(c, 0.0, 0.2, STAR, FLAME, mouth, 2.8)
	cue(c, 0.15, func(): world.patch(at(c, Vector3(0.0, 0.0, reach * 0.55)), reach * 0.4, 2.0, fire_color(), FxGround.FIRE))
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach * 1.5, FLAME.main, func(age): return 1.8 * maxf(0.0, 1.0 - age / 0.5))


func ember_shroud(c: Cast) -> void:
	const LIFE := 2.6
	for i in 3:
		var phase := i * TAU / 3.0
		var path := func(s: float) -> Vector3: return around(phase + s * 4.5) * 0.95 + Vector3.UP * (1.0 + 0.55 * sin(s * 2.3 + phase))
		var window := func(k: float) -> Array:
			var head := k * LIFE * 2.4
			return [maxf(0.0, head - 1.3), head]
		ribbon(c, 0.0, LIFE, 1, FLAME, path, window, 0.55, func(k): return fade(k, 0.05, 0.12), 1.5)
	disc(c, 0.0, LIFE, GLOW, FLAME, Vector3.ZERO, func(_k): return 1.4, func(k): return fade(k, 0.05, 0.12) * 0.6)
	for i in 24:
		var from := around(rand(0.0, TAU)) * rand(0.5, 1.0) + Vector3.UP * rand(0.3, 1.4)
		spark(c, rand(0.0, LIFE - 0.6), 0.6, FLAME, from, Vector3.UP * rand(2.0, 4.0), -1.0, 0.05, 0.06)
	shine(c, Vector3.UP, 3.0, FLAME.main, func(age): return 0.8 * fade(age / LIFE, 0.05, 0.12))


func guardians_fall(c: Cast, r: float) -> void:
	const LAND := 0.5
	disc(c, 0.0, LAND + 0.6, RUNES, FLAME, Vector3.ZERO, func(_k): return r * 0.7, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k * (LAND + 0.6) / 0.3, gain = 1.3})
	var sky := Vector3(0.6, 14.0, -0.6)
	line(c, 0.1, LAND - 0.1, FLAME, func(k): return sky.lerp(Vector3.UP * 0.8, k * k), func(_k): return -sky.normalized() * 3.5, 0.8, func(_k): return 1.0)
	globe(c, "energy", ORB, 0.1, LAND - 0.1, FLAME, func(k): return sky.lerp(Vector3.UP * 0.8, k * k), func(_k): return 0.55, func(_k): return 1.0, {gain = 1.4})
	cue(c, LAND, func():
		world.explosion(at(c, Vector3.UP * 0.3), r, fire_color(), FxBurst.FIRE)
		world.patch(at(c, Vector3.ZERO), r * 0.8, 2.5, fire_color(), FxGround.FIRE)
	)
	disc(c, LAND, 0.5, SHOCK, FLAME, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	disc(c, LAND, 1.6, CRACKS, FLAME, Vector3.ZERO, func(_k): return r * 0.65, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
	flare(c, LAND, 0.3, STAR, FLAME, Vector3.UP, 4.0)
	shine(c, Vector3.UP, r * 1.8, FLAME.main, func(age): return 0.3 if age < LAND else 2.2 * maxf(0.0, 1.0 - (age - LAND) / 0.6))


# ---- Frost.

func rime_bloom(c: Cast, r: float) -> void:
	disc(c, 0.0, 0.5, SHOCK, ICE, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.5})
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), r, 2.5, frost_color(), FxGround.FROST))
	disc(c, 0.0, 2.4, RUNES, ICE, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k * 2.4 / 0.25, gain = 1.3})
	flare(c, 0.0, 0.3, STAR, ICE, Vector3.UP * 0.6, 3.4)
	for i in 26:
		var way := around(rand(0.0, TAU))
		spark(c, rand(0.0, 0.08), rand(0.4, 0.7), ICE, way * 0.4 + Vector3.UP * 0.3, way * rand(4.0, 9.0) + Vector3.UP * rand(3.0, 6.0), GRAVITY, 0.07, 0.035)
	for i in 18:
		var pos := around(rand(0.0, TAU)) * r * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(0.4, 1.8)
		flare(c, rand(0.05, 0.4), 1.2, MOTE, ICE, func(k): return pos + Vector3.DOWN * k * 0.5, func(_k): return 0.18, func(k): return fade(k, 0.2, 0.4))
	shine(c, Vector3.UP, r * 1.5, ICE.main, func(age): return 1.3 * maxf(0.0, 1.0 - age / 0.6))


func rime_shackle(c: Cast) -> void:
	const GROW := 0.18
	const SHATTER := 1.6
	for i in 9:
		var way := around(i * TAU / 9.0 + rand(-0.2, 0.2))
		var foot := way * rand(0.35, 0.6)
		var tall := rand(2.6, 4.0)
		var lean := Basis(Vector3.UP.cross(-way).normalized(), rand(0.15, 0.4))
		var delay := i * 0.012
		var place := func(k: float) -> Transform3D:
			var t := k * (SHATTER - delay)
			var grow := out(minf(t / GROW, 1.0))
			return Transform3D(lean * Basis.from_scale(Vector3(1.4, tall, 1.4) * maxf(grow, 0.02)), foot + Vector3.UP * 0.2 * tall * grow)
		prop(c, delay, SHATTER - delay, shard_mesh, ice_block, place)
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), 1.5, SHATTER + 0.8, frost_color(), FxGround.FROST))
	flare(c, 0.0, 0.25, STAR, ICE, Vector3.UP, 2.6)
	cue(c, SHATTER, func(): world.explosion(at(c, Vector3.UP * 0.8), 1.4, frost_color(), FxBurst.FROST))
	for i in 24:
		spark(c, SHATTER, rand(0.4, 0.7), ICE, Vector3.UP * rand(0.3, 1.5), FxKit.random_direction() * rand(4.0, 8.0) + Vector3.UP * 3.0, GRAVITY, 0.08, 0.03)


func frozen_expanse(c: Cast, r: float) -> void:
	const LIFE := 3.0
	globe(c, "energy", SHELL, 0.0, LIFE, ICE, func(_k): return Vector3.ZERO, func(k): return r * out(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.02, 0.1) * 0.45)
	disc(c, 0.0, LIFE, SWIRL, ICE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.1) * 0.5, {spin = -2.0})
	if c.follow != null:
		var follow: Node3D = c.follow
		cue(c, 0.0, func(): world.aura(follow, r, LIFE, frost_color(), FxGround.FROST))
	else:
		cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), r, LIFE, frost_color(), FxGround.FROST))
	var n := 0
	var t := 0.15
	while t < LIFE - 0.3:
		var spot := around(rand(0.0, TAU)) * r * rand(0.35, 0.95)
		disc(c, t, 0.35, SHOCK, ICE, spot, func(k): return 1.1 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.4})
		flare(c, t, 0.22, STAR, ICE, spot + Vector3.UP * 0.4, 1.6)
		for j in 4:
			spark(c, t, rand(0.3, 0.5), ICE, spot + Vector3.UP * 0.2, FxKit.jitter(2.0) + Vector3.UP * rand(3.0, 5.0), GRAVITY, 0.06, 0.03)
		if n % 5 == 0:
			cue(c, t, func(): world.explosion(at(c, spot), 1.0, frost_color(), FxBurst.FROST))
		t += 0.11
		n += 1
	for i in 40:
		var pos := around(rand(0.0, TAU)) * r * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(0.5, 3.0)
		var fall := Vector3(rand(0.3, 0.8), -rand(0.6, 1.2), rand(-0.3, 0.3))
		flare(c, rand(0.0, LIFE - 1.0), 1.0, MOTE, ICE, func(k): return pos + fall * k, func(_k): return 0.16, func(k): return fade(k, 0.2, 0.3))
	shine(c, Vector3.UP, r * 1.3, ICE.main, func(age): return 0.8 * fade(age / LIFE, 0.05, 0.1) * (0.8 + 0.2 * sin(age * 35.0)))


func rime_rampart(c: Cast, r: float) -> void:
	const STAND := 3.0
	var across := Vector3(0.0, 0.0, r * 0.7)
	const BLOCKS := 7
	for i in BLOCKS:
		var x := (i - (BLOCKS - 1) / 2.0) * r * 0.32
		var pos := across + Vector3.RIGHT * x + Vector3.BACK * rand(-0.15, 0.15)
		var size := Vector3(rand(0.75, 0.95), rand(1.4, 1.9), rand(0.6, 0.8)) * r / 3.0
		var delay := absf(i - (BLOCKS - 1) / 2.0) * 0.05
		var turn := Basis(Vector3.UP, rand(-0.2, 0.2)) * Basis(Vector3.BACK, rand(-0.08, 0.08))
		var place := func(k: float) -> Transform3D:
			var t := k * (STAND - delay)
			var rise := out(minf(t / 0.18, 1.0))
			var sink := maxf(0.0, (t - (STAND - delay - 0.4)) / 0.4)
			return Transform3D(turn * Basis.from_scale(size * (1.0 - sink * 0.9)), pos + Vector3.UP * size.y * (rise - 0.5))
		prop(c, delay, STAND - delay, _block, ice_block, place)
		spark(c, delay, 0.4, ICE, pos + Vector3.UP * 0.2, Vector3(rand(-2.0, 2.0), rand(3.0, 6.0), rand(-2.0, 2.0)), GRAVITY, 0.08, 0.03)
	disc(c, 0.0, STAND, GLOW, ICE, across, func(_k): return 1.0, func(k): return fade(k, 0.05, 0.15) * 0.6, {stretch = Vector3(r * 1.25, 1.0, 0.9)})
	cue(c, 0.0, func(): world.patch(at(c, across), r * 0.6, STAND, frost_color(), FxGround.FROST))
	cue(c, STAND - 0.4, func(): world.explosion(at(c, across + Vector3.UP * 0.5), r * 0.4, frost_color(), FxBurst.FROST))


# ---- Storm.

func skybolt(c: Cast) -> void:
	const STRIKE := 0.35
	var cloud := Vector3.UP * 7.0
	disc(c, 0.0, STRIKE + 0.3, SWIRL, STORM, func(k): return Transform3D(Basis.from_scale(Vector3.ONE * 1.8 * out(minf(k * 3.0, 1.0))), cloud), func(k): return fade(k, 0.1, 0.4), {spin = 6.0, gain = 1.2})
	disc(c, 0.0, STRIKE, GLOW, STORM, Vector3.ZERO, func(_k): return 1.2, func(k): return k * 0.6)
	cue(c, STRIKE, func(): world.lightning([[at(c, cloud), at(c, Vector3.ZERO)]], 0.2, 10, 0.8))
	flare(c, STRIKE, 0.22, STAR, STORM, Vector3.UP * 0.3, 2.6)
	disc(c, STRIKE, 0.35, SHOCK, STORM, Vector3.ZERO, func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
	disc(c, STRIKE, 1.0, CRACKS, STORM, Vector3.ZERO, func(_k): return 0.9, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	shine(c, Vector3.UP, 4.0, STORM.main, func(age): return 1.8 * bump(age, STRIKE, 0.3))


func heavens_wrath(c: Cast, r: float) -> void:
	const CHARGE := 0.6
	column(c, 0.0, CHARGE + 0.1, LIGHT, STORM, Vector3.ZERO, func(_k): return Vector2(0.7, 3.2), func(k): return k * 0.9, {gain = 1.3, speed = 2.0})
	for i in 18:
		var from := around(rand(0.0, TAU)) * rand(0.4, 0.9) + Vector3.UP * rand(0.1, 0.5)
		spark(c, rand(0.0, CHARGE - 0.2), 0.4, STORM, from, Vector3.UP * rand(4.0, 7.0), 0.0, 0.05, 0.05)
	flare(c, CHARGE, 0.25, STAR, STORM, Vector3.UP * 1.4, 3.0)
	for spot: Vector3 in spread(5, r * 1.6):
		cue(c, CHARGE, func(): world.lightning([[at(c, spot) + Vector3.UP * 14.0, at(c, spot)]], 0.25, 12, 1.0))
		disc(c, CHARGE, 0.35, SHOCK, STORM, spot, func(k): return 1.6 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
		disc(c, CHARGE, 1.0, CRACKS, STORM, spot, func(_k): return 0.9, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
		flare(c, CHARGE, 0.22, STAR, STORM, spot + Vector3.UP * 0.3, 2.2)
	shine(c, Vector3.UP, r * 2.5, STORM.main, func(age): return age / CHARGE * 0.8 if age < CHARGE else 2.4 * maxf(0.0, 1.0 - (age - CHARGE) / 0.4))


func shock_line(c: Cast, span: float) -> void:
	const CHARGE := 0.35
	var length := maxf(span, 2.0)
	var hand := Vector3(0.0, 1.2, 0.5)
	var end := Vector3(0.0, 1.1, length)
	flare(c, 0.0, CHARGE + 0.05, STAR, CYAN, func(_k): return hand, func(k): return 0.4 + 1.8 * k * k, func(_k): return 1.0)
	for i in 12:
		var from := hand + FxKit.random_direction() * 1.0
		var start := rand(0.0, 0.15)
		line(c, start, CHARGE - start, CYAN, func(k): return from.lerp(hand, k * k), func(_k): return (hand - from).normalized() * 0.4, 0.04, func(_k): return 1.0)
	tube(c, CHARGE, 0.3, BEAM, CYAN, func(_k): return [hand, end], func(k): return 0.18 * (1.0 - k), func(_k): return 1.0, {speed = 4.0, gain = 1.6})
	bolt(c, CHARGE, 0.3, CYAN, hand, end, 0.12, 9, 0.35)
	cue(c, CHARGE + 0.08, func(): world.explosion(at(c, end), 1.2, FxTheme.of(FxElement.LIGHTNING), FxBurst.LIGHTNING))
	flare(c, CHARGE, 0.25, STAR, CYAN, end, 2.4)
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, CYAN.main, func(age): return 1.6 * bump(age, CHARGE, 0.35))


func gale_barrier(c: Cast, r: float) -> void:
	const STAND := 3.0
	const PANELS := 6
	var bend := r * 0.8
	var arc := func(a: float) -> Vector3: return Vector3(sin(a) * bend, 0.0, cos(a) * bend - bend * 0.4)
	for i in PANELS:
		var a: Vector3 = arc.call(-0.75 + 1.5 * i / PANELS)
		var b: Vector3 = arc.call(-0.75 + 1.5 * (i + 1) / PANELS)
		wall(c, 0.0, STAND, 1, WIND, a, b, func(k): return 2.4 * out(minf(k * STAND / 0.25, 1.0)), func(k): return fade(k, 0.02, 0.06),
			{crumble = func(k): return maxf(0.0, (k * STAND - (STAND - 0.4)) / 0.4), speed = 1.5, gain = 1.5})
		wall(c, 0.0, STAND, 0, WIND, a, b, func(k): return 2.4 * out(minf(k * STAND / 0.25, 1.0)), func(k): return fade(k, 0.02, 0.06) * 0.35,
			{crumble = func(k): return maxf(0.0, (k * STAND - (STAND - 0.4)) / 0.4)})
	for i in 24:
		var pos: Vector3 = arc.call(rand(-0.75, 0.75))
		spark(c, rand(0.0, STAND - 0.5), 0.5, DUST, pos + Vector3.UP * 0.1, Vector3(rand(-3.0, 3.0), rand(1.0, 3.0), rand(-1.0, 1.0)), GRAVITY * 0.4, 0.08, 0.05)


# ---- Blades.

func steel_cyclone(c: Cast) -> void:
	const LIFE := 2.6
	column(c, 0.0, LIFE, SPIRAL, STEEL, Vector3.ZERO, func(_k): return Vector2(1.15, 2.3), func(k): return fade(k, 0.05, 0.1), {twist = 2.5, speed = 3.5, gain = 1.4})
	column(c, 0.0, LIFE, LIGHT, STEEL, Vector3.ZERO, func(_k): return Vector2(1.05, 2.2), func(k): return fade(k, 0.05, 0.1) * 0.35, {speed = 2.0})
	disc(c, 0.0, LIFE, SWIRL, DUST, Vector3.ZERO, func(_k): return 1.8, func(k): return fade(k, 0.05, 0.1) * 0.7, {spin = -8.0})
	for i in 48:
		var angle := rand(0.0, TAU)
		var reach := rand(0.6, 1.35)
		var high := rand(0.2, 2.1)
		var track := func(k: float) -> Vector3: return around(angle - k * 6.0) * reach + Vector3.UP * high
		line(c, rand(0.0, LIFE - 0.3), 0.3, STEEL, track, func(k): return (track.call(minf(k + 0.05, 1.0)) - track.call(k)).normalized() * 0.7, 0.06, func(k): return fade(k, 0.2, 0.3))
	for i in 24:
		var way := around(rand(0.0, TAU))
		spark(c, rand(0.0, LIFE - 0.3), 0.3, STEEL, way * 1.15 + Vector3.UP * rand(0.3, 1.8), Vector3(-way.z, 0.0, way.x) * 8.0 + way * 3.0, GRAVITY * 0.5, 0.05, 0.03)
	shine(c, Vector3.UP, 3.0, STEEL.main, func(age): return 0.7 * fade(age / LIFE, 0.05, 0.1))


func thousand_steps(c: Cast, r: float) -> void:
	const EVERY := 0.12
	var stops := spread(6, r)
	var previous := Vector3.ZERO
	for i in stops.size():
		var pos := stops[i]
		var moment := EVERY * (i + 1)
		var from := previous + Vector3.UP * 0.9
		var to := pos + Vector3.UP * 0.9
		line(c, moment - 0.06, 0.18, STEEL, func(_k): return from.lerp(to, 0.5), func(k): return (to - from) * (1.0 - k * 0.5), 0.08, func(k): return 1.0 - k)
		globe(c, "energy", SHELL, moment, 0.4, STEEL, func(_k): return to, func(_k): return 1.0, func(k): return (1.0 - k) * 0.8, {mesh = _ghost})
		var turn := Basis(Vector3.UP, rand(0.0, TAU)) * Basis(Vector3.BACK, rand(-0.8, 0.8))
		crescent(c, moment, 0.28, Transform3D(turn, to - turn * Vector3.BACK * 1.2), 1.3, 120.0, STEEL, 0.3, 0.3, 1.4)
		flare(c, moment, 0.2, STAR, STEEL, to, 1.6)
		previous = pos
	var end := EVERY * (stops.size() + 1)
	var chest := Vector3.UP * 1.3
	for roll: float in [45.0, -45.0]:
		var b := Basis(Vector3.BACK, deg_to_rad(roll)) if roll > 0.0 else Basis(Vector3.BACK, deg_to_rad(roll)) * Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
		crescent(c, end + (0.0 if roll > 0.0 else 0.06), 0.35, Transform3D(b, chest), r * 0.6, 130.0, STEEL, 0.3, 0.25, 1.5)
	disc(c, end, 0.4, SHOCK, STEEL, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14})
	shine(c, Vector3.UP, r * 1.5, STEEL.main, func(age): return 0.6 + bump(age, end, 0.4))


func gale_thrust(c: Cast, span: float) -> void:
	const THRUST := 0.07
	var length := maxf(span, 2.0)
	var from := Vector3(0.0, 1.05, 0.3)
	var reach_to := minf(length * 0.4, 3.0)
	var reach := func(k: float) -> float: return out(minf(k * 0.26 / THRUST, 1.0))
	line(c, 0.0, 0.26, WIND, func(k): return from + Vector3.BACK * reach_to * reach.call(k) * 0.5, func(k): return Vector3.BACK * reach_to * reach.call(k), 0.22, func(k): return 1.0 - k * k)
	flare(c, THRUST, 0.2, STAR, WIND, from + Vector3.BACK * reach_to, 2.0)
	disc(c, THRUST, 0.3, SHOCK, WIND, from + Vector3.BACK * reach_to, func(k): return 1.2 * out(k), func(k): return 1.0 - k, {basis = Basis(Vector3.RIGHT, PI / 2.0), band = 0.18, gain = 1.3})
	fly(c, 0.12, 0.9, FxShotLook.TORNADO, func(k): return Vector3(0.0, Fx.SHOT_HEIGHT, 0.8 + (length - 0.8) * k), 0.75,
		func(k): return smoothstep(0.0, 1.0, clampf(minf(k * 0.9 / 0.15, (1.0 - k) * 0.9 / 0.25), 0.0, 1.0)))


func gale_step(c: Cast, span: float) -> void:
	const ARRIVE := 0.18
	var length := maxf(span, 1.0)
	var path := func(s: float) -> Vector3: return Vector3(0.0, 0.9, length * s)
	var window := func(k: float) -> Array:
		var head := minf(k * (ARRIVE + 0.3) / ARRIVE, 1.0)
		return [maxf(0.0, head - 0.6) + maxf(0.0, k - 0.6) * 1.0, head]
	ribbon(c, 0.0, ARRIVE + 0.3, 0, WIND, path, window, 1.4, func(k): return 1.0 - k * k, 1.5)
	for i in 12:
		var pos := Vector3(rand(-0.6, 0.6), rand(0.3, 1.7), rand(0.3, length))
		var streak := rand(1.2, 2.6)
		line(c, pos.z / length * ARRIVE, 0.25, WIND, func(k): return pos + Vector3.BACK * k * 0.5, func(k): return Vector3.BACK * streak * (1.0 - k * 0.5), 0.05, func(k): return 1.0 - k)
	for pair in [[Vector3.ZERO, 0.0], [Vector3(0.0, 0.0, length), ARRIVE]]:
		var pos: Vector3 = pair[0]
		var moment: float = pair[1]
		disc(c, moment, 0.3, SHOCK, WIND, pos, func(k): return 1.5 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.2})
		for j in 6:
			flare(c, moment, 0.5, MOTE, DUST, func(k): return pos + Vector3.UP * (0.2 + k * 0.4), func(k): return 0.6 + k, func(k): return (1.0 - k) * 0.35, 0.7)


func skyward_cut(c: Cast) -> void:
	var high := Vector3.UP * 2.3
	column(c, 0.0, 0.5, SPIRAL, WIND, Vector3.ZERO, func(k): return Vector2(0.9, 3.0 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k, {twist = 1.6, speed = 3.0, gain = 1.4})
	disc(c, 0.0, 0.4, SHOCK, WIND, Vector3.ZERO, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.18})
	for i in 6:
		var moment := 0.22 + i * 0.07
		var turn := Basis(Vector3.UP, rand(0.0, TAU)) * Basis(Vector3.BACK, rand(-1.0, 1.0))
		if i % 2 == 1:
			turn *= Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
		crescent(c, moment, 0.25, Transform3D(turn, high + FxKit.jitter(0.25) - turn * Vector3.BACK * 1.1), 1.2, 130.0, WIND, 0.3, 0.3, 1.4)
		flare(c, moment + 0.03, 0.15, STAR, WIND, high + FxKit.jitter(0.4), 1.3)
	const FINISH := 0.7
	var chop := Transform3D(Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.BACK, PI / 2.0), Vector3.UP * 1.8 + Vector3.FORWARD * 0.2)
	crescent(c, FINISH, 0.35, chop, 2.2, 160.0, WIND, 0.4, 0.25, 1.5)
	disc(c, FINISH + 0.06, 0.4, SHOCK, WIND, Vector3.ZERO, func(k): return 2.4 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	disc(c, FINISH + 0.06, 1.0, CRACKS, WIND, Vector3.ZERO, func(_k): return 1.2, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	shine(c, high, 4.0, WIND.main, func(age): return 0.5 + bump(age, FINISH, 0.4))


func chain_sweep(c: Cast, r: float) -> void:
	var swing := Transform3D(Basis(Vector3.FORWARD, deg_to_rad(-8.0)), Vector3(0.0, 1.0, -r * 0.1))
	crescent(c, 0.0, 0.4, swing, r * 0.95, 150.0, SOUL, 0.14, 0.25, 1.6)
	crescent(c, 0.02, 0.35, swing, r * 0.88, 140.0, SOUL.with_main(SOUL.hot), 0.05, 0.27, 1.4)
	for i in 12:
		var angle := deg_to_rad(70.0 - 140.0 * i / 11.0)
		var pos := swing * (around(angle) * r * 0.95)
		flare(c, 0.4 * 0.25 * i / 11.0, 0.25, STAR, SOUL, pos, 0.7)
	shine(c, Vector3(0.0, 1.0, r * 0.6), r * 1.5, SOUL.main, func(age): return 1.2 * maxf(0.0, 1.0 - age / 0.4))


# ---- Earth.

func riven_ridge(c: Cast, span: float) -> void:
	const STAND := 3.0
	var length := maxf(span, 2.0)
	var rocks := maxi(4, int(length / 0.55))
	for i in rocks:
		var z := 0.8 + (length - 0.8) * i / (rocks - 1)
		var pos := Vector3(rand(-0.2, 0.2), 0.0, z)
		var size := Vector3(rand(1.3, 1.7), rand(1.3, 2.0), rand(1.3, 1.7))
		var delay := z / length * 0.3
		var tilt := Basis(Vector3.UP, rand(0.0, TAU)) * Basis(Vector3.RIGHT, rand(-0.15, 0.15))
		var crag: ArrayMesh = crags[i % crags.size()]
		# Thrusting up out of the ground, then sinking back into it.
		var place := func(k: float) -> Transform3D:
			var t := k * (STAND - delay)
			var rise := out(minf(t / 0.15, 1.0))
			var sink := maxf(0.0, (t - (STAND - delay - 0.5)) / 0.5)
			return Transform3D(tilt * Basis.from_scale(size), pos + Vector3.UP * size.y * (rise - 1.0 - sink * 0.9))
		prop(c, delay, STAND - delay, crag, _stone, place)
		spark(c, delay, rand(0.4, 0.7), RUBBLE, pos + Vector3.UP * 0.2, Vector3(rand(-2.0, 2.0), rand(4.0, 7.0), rand(-1.0, 1.0)), GRAVITY * 1.2, 0.12, 0.02)
		flare(c, delay, 0.8, MOTE, DUST, func(k): return pos + Vector3.UP * (0.3 + k * 0.6), func(k): return 0.8 + k, func(k): return (1.0 - k) * 0.4, 0.7)
	disc(c, 0.0, STAND, CRACKS, DUST, Vector3(0.0, 0.0, (0.8 + length) / 2.0), func(_k): return 1.0, func(k): return fade(k, 0.03, 0.2),
		{progress = func(k): return k * 0.6, stretch = Vector3(0.9, 1.0, (length - 0.8) / 2.0 + 0.5)})


func tremor_ring(c: Cast) -> void:
	disc(c, 0.0, 0.4, SHOCK, DUST, Vector3.ZERO, func(k): return 1.9 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.3})
	disc(c, 0.0, 0.9, CRACKS, DUST, Vector3.ZERO, func(_k): return 1.1, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	for i in 8:
		var way := around(rand(0.0, TAU))
		flare(c, 0.0, 0.6, MOTE, DUST, func(k): return way * 1.3 * out(k) + Vector3.UP * 0.25, func(k): return 0.6 + 0.6 * k, func(k): return (1.0 - k) * 0.4, 0.7)


func resounding_slam(c: Cast, r: float) -> void:
	disc(c, 0.0, 0.5, SHOCK, DUST, Vector3.ZERO, func(k): return r * 0.7 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.4})
	disc(c, 0.0, 1.6, CRACKS, SUN, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
	flare(c, 0.0, 0.2, STAR, DUST, Vector3.UP * 0.4, 2.6)
	for i in 14:
		var way := around(rand(0.0, TAU))
		spark(c, 0.0, rand(0.4, 0.7), RUBBLE, way * 0.4, way * rand(2.0, 5.0) + Vector3.UP * rand(4.0, 7.0), GRAVITY * 1.2, 0.13, 0.02)
	var stops := spread(5, r * 1.4)
	for i in stops.size():
		var spot := stops[i]
		var arrive := 0.15 + spot.length() / (r * 1.4) * 0.2
		line(c, 0.05, arrive - 0.05, SUN, func(k): return spot * k + Vector3.UP * 0.3, func(_k): return spot.normalized() * 1.2, 0.14, func(_k): return 1.0)
		disc(c, arrive, 0.35, SHOCK, SUN, spot, func(k): return 1.4 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.3})
		disc(c, arrive + 0.15, 0.35, SHOCK, DUST, spot, func(k): return 2.0 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.2})
		flare(c, arrive, 0.2, STAR, SUN, spot + Vector3.UP * 0.4, 1.8)
	shine(c, Vector3.UP * 0.5, r * 1.8, DUST.main, func(age): return 1.3 * maxf(0.0, 1.0 - age / 0.6))


func thornline(c: Cast, span: float) -> void:
	var length := maxf(span, 2.0)
	var spikes := maxi(4, int(length / 0.7))
	for i in spikes:
		var s := float(i) / (spikes - 1)
		var pos := Vector3(rand(-0.35, 0.35), 0.0, 0.8 + (length - 0.8) * s)
		var delay := pos.z / FxTiming.RUPTURE_SPEED
		var height := lerpf(0.6, 1.7, s) * rand(0.85, 1.1)
		cue(c, 0.0, func(): world.spike(at(c, pos), c.root.basis * Vector3.BACK, height, FxSpike.STONE, delay))
		flare(c, delay, 0.7, MOTE, DUST, func(k): return pos + Vector3.UP * (0.3 + k * 0.5), func(k): return 0.6 + k * 0.8, func(k): return (1.0 - k) * 0.4, 0.7)
		spark(c, delay, 0.5, RUBBLE, pos + Vector3.UP * 0.2, Vector3(rand(-2.0, 2.0), rand(3.0, 6.0), rand(0.0, 2.0)), GRAVITY * 1.2, 0.11, 0.02)
	disc(c, 0.0, 1.4, CRACKS, DUST, Vector3(0.0, 0.0, (0.8 + length) / 2.0), func(_k): return 1.0, func(k): return fade(k, 0.03, 0.4),
		{progress = func(k): return k, stretch = Vector3(0.8, 1.0, (length - 0.8) / 2.0 + 0.4)})


func landslide_charge(c: Cast, r: float, span: float) -> void:
	const ARRIVE := 0.6
	var length := maxf(span, 1.5)
	var size := 0.75
	var track := func(k: float) -> Vector3: return Vector3(0.0, size, length * k)
	prop(c, 0.0, ARRIVE, _rock, _stone, func(k): return Transform3D(Basis(Vector3.RIGHT, k * ARRIVE * 14.0) * Basis.from_scale(Vector3.ONE * size), track.call(k)))
	globe(c, "energy", SHELL, 0.0, ARRIVE, DUST, track, func(_k): return size * 1.3, func(_k): return 0.8)
	for i in 14:
		var s := (i + 0.5) / 14.0
		var spot: Vector3 = FxKit.flat(track.call(s)) + Vector3.RIGHT * rand(-0.5, 0.5)
		flare(c, s * ARRIVE, 0.8, MOTE, DUST, func(k): return spot + Vector3.UP * (0.3 + k * 0.6), func(k): return 0.7 + k, func(k): return (1.0 - k) * 0.45, 0.7)
	var end := Vector3(0.0, 0.0, length)
	cue(c, ARRIVE, func(): world.explosion(at(c, end + Vector3.UP * 0.4), r * 0.6, DUST.main, FxBurst.DOME))
	for i in 7:
		var way := around(i * TAU / 7.0 + rand(-0.2, 0.2))
		cue(c, ARRIVE, func(): world.spike(at(c, end + way * r * 0.5), c.root.basis * way, rand(0.9, 1.4), FxSpike.STONE, 0.02))
	disc(c, ARRIVE, 0.5, SHOCK, DUST, end, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.4})
	for i in 20:
		var way := around(rand(0.0, TAU))
		spark(c, ARRIVE, rand(0.5, 0.8), RUBBLE, end + way * 0.4, way * rand(2.0, 5.0) + Vector3.UP * rand(5.0, 9.0), GRAVITY * 1.2, 0.14, 0.02)


# ---- Arcane, time and the fey.

func concussive_wave(c: Cast, span: float) -> void:
	const LIFE := 0.75
	var length := maxf(span, 2.0)
	var force := Tone.new(Color(0.6, 0.78, 1.0), Color(0.95, 0.98, 1.0), Color(0.1, 0.18, 0.45))
	crescent(c, 0.0, LIFE, func(k): return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.35, -2.2 + (length - 0.5) * out(k))), 3.0, 110.0, force, 0.35, 0.08, 1.5)
	crescent(c, 0.04, LIFE - 0.04, func(k): return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.9, -2.5 + (length - 0.5) * out(k))), 3.0, 100.0, force, 0.18, 0.08, 1.2)
	for i in 24:
		var s := rand(0.1, 1.0)
		var pos := Vector3(rand(-1.6, 1.6), 0.2, 0.8 + (length - 0.8) * out(s))
		spark(c, s * LIFE * 0.6, 0.45, DUST, pos, Vector3(rand(-1.0, 1.0), rand(2.0, 4.0), rand(3.0, 6.0)), GRAVITY * 0.6, 0.1, 0.04)


func mending_totem(c: Cast, r: float) -> void:
	const LIFE := 3.6
	var place := func(k: float) -> Transform3D:
		var t := k * LIFE
		var rise := out(minf(t / 0.3, 1.0))
		var sink := maxf(0.0, (t - (LIFE - 0.3)) / 0.3)
		return Transform3D(Basis.from_scale(Vector3.ONE * 1.8), Vector3.UP * (-1.8 + 1.8 * rise - 1.8 * sink))
	prop(c, 0.0, LIFE, totem_mesh, totem_light, place)
	disc(c, 0.0, LIFE, GLOW, VERDANT, Vector3.ZERO, func(_k): return 1.2, func(k): return fade(k, 0.05, 0.1) * 0.7)
	var p := 0.4
	while p < LIFE - 0.3:
		disc(c, p, 0.7, SHOCK, VERDANT, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
		flare(c, p, 0.25, STAR, VERDANT, Vector3.UP * 1.62, 1.8)
		p += 0.8
	for i in 24:
		var pos := around(rand(0.0, TAU)) * rand(0.2, r * 0.8)
		flare(c, rand(0.3, LIFE - 1.0), 0.9, MOTE, VERDANT, func(k): return pos + Vector3.UP * (0.2 + k * 1.6), func(_k): return 0.2, func(k): return fade(k, 0.2, 0.4))


func rewind_step(c: Cast, span: float) -> void:
	const ARRIVE := 0.2
	var length := maxf(span, 1.0)
	for i in 5:
		var pos := Vector3(0.0, 0.85, length * (i + 1) / 6.0)
		globe(c, "energy", SHELL, pos.z / length * ARRIVE, 0.55, CHRONO, func(_k): return pos, func(_k): return 1.0, func(k): return (1.0 - k) * 0.85, {mesh = _ghost})
	var window := func(k: float) -> Array:
		var head := minf(k * (ARRIVE + 0.35) / ARRIVE, 1.0)
		return [maxf(0.0, k - 0.5) * 2.0, head]
	ribbon(c, 0.0, ARRIVE + 0.35, 0, CHRONO, func(s): return Vector3(0.0, 0.9, length * s), window, 1.0, func(k): return 1.0 - k, 1.3)
	for pair in [[Vector3.ZERO, 0.0], [Vector3(0.0, 0.0, length), ARRIVE]]:
		var pos: Vector3 = pair[0]
		var moment: float = pair[1]
		disc(c, moment, 0.6, RUNES, CHRONO, pos, func(_k): return 1.2, func(k): return 1.0 - k, {progress = func(k): return k * 3.0, gain = 1.3})
		for h in 2:
			var hand := h
			var tip := func(k: float) -> Vector3:
				var a := (-k * 9.0 if hand == 0 else -k * 2.0)
				return pos + Vector3.UP * 0.1 + around(a) * (0.45 if hand == 0 else 0.3)
			line(c, moment, 0.6, CHRONO, tip, func(k): return around(-k * 9.0 if hand == 0 else -k * 2.0) * (0.9 if hand == 0 else 0.6), 0.07, func(k): return 1.0 - k)


func stilled_moment(c: Cast) -> void:
	var chest := Vector3.UP
	flare(c, 0.0, 0.25, STAR, CHRONO, chest, 3.0)
	disc(c, 0.05, 1.4, RUNES, CHRONO, func(_k): return Transform3D(Basis.from_scale(Vector3.ONE * 1.0), chest), func(k): return fade(k, 0.05, 0.2), {progress = func(k): return k * 1.4 / 0.2, gain = 1.4})
	disc(c, 0.05, 1.4, BAND, CHRONO, func(_k): return Transform3D(Basis.from_scale(Vector3.ONE * 1.15), chest + Vector3.UP * 0.5), func(k): return fade(k, 0.05, 0.2), {gain = 1.2})
	disc(c, 0.05, 1.4, BAND, CHRONO, func(_k): return Transform3D(Basis.from_scale(Vector3.ONE * 1.15), chest - Vector3.UP * 0.5), func(k): return fade(k, 0.05, 0.2), {gain = 1.2})
	globe(c, "energy", SHELL, 0.05, 1.4, CHRONO, func(_k): return Vector3.UP * 0.85, func(_k): return 1.05, func(k): return fade(k, 0.05, 0.2) * 0.6, {mesh = _ghost})
	for i in 14:
		var pos := chest + FxKit.random_direction() * rand(0.5, 1.1)
		flare(c, 0.05, 1.4, MOTE, CHRONO, func(_k): return pos, func(_k): return 0.16, func(k): return fade(k, 0.1, 0.2))


func stopped_hour(c: Cast, r: float) -> void:
	const LIFE := 3.5
	var wide := r * 1.3
	globe(c, "energy", HEXES, 0.0, LIFE, CHRONO, func(_k): return Vector3.ZERO, func(k): return wide * overshoot(minf(k * LIFE / 0.22, 1.0)), func(k): return fade(k, 0.02, 0.08), {gain = 1.1})
	disc(c, 0.0, LIFE, RUNES, CHRONO, Vector3.ZERO, func(_k): return wide, func(k): return fade(k, 0.02, 0.08), {progress = func(k): return k * LIFE / 0.35, gain = 1.2})
	disc(c, 0.0, 0.3, SHOCK, CHRONO, Vector3.ZERO, func(k): return wide * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.4})
	for h in 2:
		var hand := h
		var reach := wide * (0.5 if hand == 0 else 0.35)
		var way := func(k: float) -> Vector3: return around(-k * LIFE * (0.9 if hand == 0 else 0.15))
		line(c, 0.1, LIFE - 0.2, CHRONO, func(k): return Vector3.UP * 0.12 + way.call(k) * reach * 0.5, func(k): return way.call(k) * reach, 0.1 if hand == 0 else 0.16, func(k): return fade(k, 0.05, 0.08))
	for i in 30:
		var pos := around(rand(0.0, TAU)) * wide * 0.85 * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(0.4, wide * 0.6)
		var star := i % 4 == 0
		flare(c, rand(0.1, 0.4), LIFE - 0.5, STAR if star else MOTE, CHRONO, func(_k): return pos, func(_k): return 0.6 if star else 0.2, func(k): return fade(k, 0.05, 0.1))
	shine(c, Vector3.UP, wide * 1.3, CHRONO.main, func(age): return 0.6 * fade(age / LIFE, 0.05, 0.08))


func drifting_mote(c: Cast, span: float) -> void:
	const LIFE := 1.8
	var length := maxf(span, 2.0)
	var path := func(s: float) -> Vector3: return Vector3(sin(s * 9.0) * 0.15, 1.2 + sin(s * 6.0) * 0.1, 0.5 + (length - 0.5) * s)
	globe(c, "energy", ORB, 0.0, LIFE, FEY, path, func(k): return 0.32 * out(minf(k * 10.0, 1.0)), func(_k): return 1.0, {gain = 1.3})
	flare(c, 0.0, LIFE, STAR, FEY, path, func(k): return 1.2 + 0.2 * sin(k * 40.0), func(_k): return 1.0)
	ribbon(c, 0.0, LIFE, 0, FEY, path, func(k): return [maxf(0.0, k - 0.45), k], 0.5, func(_k): return 1.0, 1.3)
	for i in 26:
		var s := (i + 0.5) / 26.0
		var pos: Vector3 = path.call(s) + FxKit.jitter(0.2)
		flare(c, s * LIFE, 0.7, STAR if i % 3 == 0 else MOTE, FEY, func(k): return pos + Vector3.DOWN * k * 0.3, func(_k): return 0.25, func(k): return 1.0 - k)
	flare(c, LIFE, 0.3, STAR, FEY, path.call(1.0), 2.4)


func fey_rift(c: Cast, span: float) -> void:
	const APPEAR := 0.1
	var length := maxf(span, 1.0)
	for pair in [[Vector3.ZERO, 0.0], [Vector3(0.0, 0.0, length), APPEAR]]:
		var pos: Vector3 = pair[0]
		var moment: float = pair[1]
		disc(c, moment, 0.45, RUNES, FEY, pos, func(_k): return 2.0, func(k): return 1.0 - k, {progress = func(k): return k * 4.0, gain = 1.3})
		disc(c, moment, 0.35, SHOCK, FEY, pos, func(k): return 2.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.2})
		for i in 18:
			var d := FxKit.random_direction()
			var push := Vector3(d.x, rand(0.2, 1.0), d.z)
			var tone: Tone = PRISM[i % PRISM.size()].with_main(PRISM[i % PRISM.size()].main.lerp(Color(1.0, 1.0, 1.0), 0.4))
			flare(c, moment, rand(0.4, 0.6), STAR if i % 2 == 0 else MOTE, tone, func(k): return pos + Vector3.UP * 0.9 + push.normalized() * 1.6 * out(k), func(_k): return 0.35, func(k): return 1.0 - k)


func dreamtether(c: Cast, r: float) -> void:
	const HOLD := 2.2
	var heart := Vector3.UP * 1.0
	globe(c, "energy", ORB, 0.0, HOLD, FEY, func(_k): return heart, func(k): return 0.35 * out(minf(k * 8.0, 1.0)), func(_k): return 1.0, {gain = 1.3})
	column(c, 0.0, HOLD, SPIRAL, FEY, Vector3.ZERO, func(_k): return Vector2(0.5, 1.6), func(k): return fade(k, 0.05, 0.1), {twist = 2.0, speed = 2.0, gain = 1.3})
	disc(c, 0.0, HOLD, GLOW, FEY, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.1) * 0.35)
	for spot: Vector3 in spread(4, r):
		var end := spot + Vector3.UP * 1.0
		tube(c, 0.05, HOLD - 0.05, SPIRAL, FEY, func(_k): return [heart, end], func(k): return 0.1 * (1.0 + 0.25 * sin(k * 60.0)), func(k): return fade(k, 0.05, 0.0), {twist = 6.0, speed = 2.0, gain = 1.4})
		flare(c, 0.05, HOLD - 0.05, MOTE, FEY, func(_k): return end, func(_k): return 0.5, func(_k): return 1.0)
		flare(c, HOLD, 0.25, STAR, FEY, end, 2.0)
		for j in 6:
			spark(c, HOLD, 0.35, FEY, end, FxKit.random_direction() * rand(3.0, 6.0), 2.0, 0.05, 0.03)
	disc(c, HOLD, 0.35, SHOCK, FEY, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})


func polymorph_puff(c: Cast) -> void:
	for i in 16:
		var d := FxKit.random_direction()
		var push := Vector3(d.x, rand(0.0, 1.0), d.z)
		var tone: Tone = PRISM[i % PRISM.size()].with_main(PRISM[i % PRISM.size()].main.lerp(Color(1.0, 1.0, 1.0), 0.5))
		var size := rand(0.8, 1.3)
		flare(c, rand(0.0, 0.05), rand(0.5, 0.8), MOTE, tone, func(k): return Vector3.UP * 0.9 + push.normalized() * 0.8 * out(k), func(k): return size * (0.6 + 0.7 * k), func(k): return (1.0 - k) * 0.7, 1.0)
	for i in 12:
		var push := FxKit.random_direction()
		flare(c, rand(0.05, 0.25), 0.4, STAR, FEY, func(k): return Vector3.UP * 0.9 + push * 1.3 * out(k), func(_k): return 0.5, func(k): return sin(k * PI))
	disc(c, 0.0, 0.35, SHOCK, FEY, Vector3.ZERO, func(k): return 1.6 * out(k), func(k): return 1.0 - k, {band = 0.2})


func returning_orb(c: Cast, span: float) -> void:
	const LIFE := 1.2
	var length := maxf(span, 2.0)
	var path := func(s: float) -> Vector3: return Vector3(0.8 * sin(s * TAU), 1.2, 0.5 + (length - 0.5) * sin(s * PI))
	var back: Tone = AZURE.with_main(Color(0.85, 0.95, 1.0))
	globe(c, "energy", ORB, 0.0, LIFE * 0.5, AZURE, func(k): return path.call(k * 0.5), func(_k): return 0.4, func(_k): return 1.0, {gain = 1.4})
	globe(c, "energy", ORB, LIFE * 0.5, LIFE * 0.5, back, func(k): return path.call(0.5 + k * 0.5), func(_k): return 0.4, func(_k): return 1.0, {gain = 1.5})
	flare(c, 0.0, LIFE, STAR, AZURE, func(k): return path.call(k), func(_k): return 1.4, func(_k): return 1.0)
	ribbon(c, 0.0, LIFE, 0, AZURE, path, func(k): return [maxf(0.0, k - 0.3), k], 0.6, func(_k): return 1.0, 1.4)
	flare(c, LIFE * 0.5, 0.25, STAR, back, path.call(0.5), 2.4)


func spirit_wisps(c: Cast, r: float) -> void:
	const ORBIT := 0.8
	const DART := 0.3
	var fox := Tone.new(Color(0.55, 0.75, 1.0), Color(1.0, 1.0, 1.0), Color(0.12, 0.15, 0.5))
	var targets := spread(3, r)
	for i in 3:
		var phase := i * TAU / 3.0
		var target := targets[i] + Vector3.UP * 1.0
		var orbit := func(t: float) -> Vector3: return around(phase + t * 6.0) * 0.9 + Vector3.UP * 1.3
		var from: Vector3 = orbit.call(ORBIT)
		var track := func(k: float) -> Vector3:
			var t := k * (ORBIT + DART)
			if t < ORBIT:
				return orbit.call(t)
			var s := (t - ORBIT) / DART
			return from.lerp(target, s * s) + Vector3.UP * sin(s * PI) * 0.8
		globe(c, "energy", ORB, 0.0, ORBIT + DART, fox, track, func(_k): return 0.18, func(_k): return 1.0, {gain = 1.4})
		flare(c, 0.0, ORBIT + DART, MOTE, fox, track, func(_k): return 0.7, func(_k): return 1.0)
		ribbon(c, 0.0, ORBIT + DART, 0, fox, func(s): return track.call(clampf(s, 0.0, 1.0)), func(k): return [maxf(0.0, k - 0.18), k], 0.3, func(_k): return 1.0, 1.2)
		flare(c, ORBIT + DART, 0.22, STAR, fox, target, 1.8)


func beguiling_mote(c: Cast, span: float) -> void:
	const FLIGHT := 0.6
	var length := maxf(span, 2.0)
	var track := func(k: float) -> Vector3: return Vector3(0.0, 1.2, 0.5 + (length - 0.5) * k)
	globe(c, "energy", ORB, 0.0, FLIGHT, ROSE, track, func(_k): return 0.3, func(_k): return 1.0, {gain = 1.4})
	disc(c, 0.0, FLIGHT, RUNES, ROSE, func(k): return Transform3D(Basis(Vector3.UP, k * 8.0) * Basis.from_scale(Vector3.ONE * 0.6), track.call(k)), func(_k): return 1.0, {progress = func(_k): return 1.0, gain = 1.3})
	for i in 14:
		var s := (i + 0.5) / 14.0
		var spot: Vector3 = track.call(s)
		flare(c, s * FLIGHT, 0.5, MOTE, ROSE, func(k): return spot + Vector3.DOWN * k * 0.3, func(_k): return 0.22, func(k): return 1.0 - k)
	var end: Vector3 = track.call(1.0)
	flare(c, FLIGHT, 0.3, STAR, ROSE, end, 2.6)
	disc(c, FLIGHT, 0.4, SHOCK, ROSE, FxKit.flat(end), func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
	for i in 12:
		var push := FxKit.random_direction()
		flare(c, FLIGHT, 0.5, MOTE, ROSE, func(k): return end + push * 1.2 * out(k), func(_k): return 0.3, func(k): return 1.0 - k)


func spirit_steps(c: Cast, span: float) -> void:
	const DASH := 0.12
	const EVERY := 0.35
	var length := maxf(span, 1.5)
	var fox := Tone.new(Color(0.55, 0.75, 1.0), Color(1.0, 1.0, 1.0), Color(0.12, 0.15, 0.5))
	for i in 3:
		var z0 := length * i / 3.0
		var z1 := length * (i + 1) / 3.0
		var start := i * EVERY
		var swerve := (i - 1) * 0.6
		var path := func(s: float) -> Vector3: return Vector3(swerve * sin(s * PI), 0.9, lerpf(z0, z1, s))
		var window := func(k: float) -> Array:
			var head := minf(k * (DASH + 0.25) / DASH, 1.0)
			return [maxf(0.0, k - 0.45) * 1.8, head]
		ribbon(c, start, DASH + 0.25, 0, fox, path, window, 1.0, func(k): return 1.0 - k, 1.4)
		var stop: Vector3 = path.call(1.0)
		for target: Vector3 in spread(3, 3.0):
			var to: Vector3 = stop + Vector3.BACK * 2.5 + target * 0.8
			flare(c, start + DASH, 0.3, MOTE, fox, func(k): return stop.lerp(to, k), func(_k): return 0.6, func(_k): return 1.0, 1.6)
			line(c, start + DASH, 0.3, fox, func(k): return stop.lerp(to, maxf(k - 0.1, 0.0)), func(_k): return (to - stop).normalized() * 1.1, 0.14, func(_k): return 1.0)
			flare(c, start + DASH + 0.3, 0.2, STAR, fox, to, 1.8)
		disc(c, start + DASH, 0.3, SHOCK, fox, FxKit.flat(stop), func(k): return 1.3 * out(k), func(k): return 1.0 - k, {band = 0.2})


func arcane_bolt(c: Cast, span: float) -> void:
	const FLIGHT := 0.25
	var length := maxf(span, 2.0)
	var from := Vector3(0.0, 1.2, 0.5)
	var to := Vector3(0.0, 1.1, length)
	flare(c, 0.0, FLIGHT, MOTE, GOLD, func(k): return from.lerp(to, k), func(_k): return 0.9, func(_k): return 1.0, 1.8)
	flare(c, 0.0, FLIGHT, STAR, GOLD, func(k): return from.lerp(to, k), func(_k): return 1.2, func(_k): return 1.0)
	line(c, 0.0, FLIGHT, GOLD, func(k): return from.lerp(to, maxf(k - 0.06, 0.0)), func(_k): return (to - from).normalized() * 2.0, 0.24, func(_k): return 1.0)
	flare(c, 0.0, 0.12, STAR, GOLD, from, 1.4)
	flare(c, FLIGHT, 0.22, STAR, GOLD, to, 2.0)
	for i in 10:
		spark(c, FLIGHT, rand(0.2, 0.35), GOLD, to, FxKit.random_direction() * rand(4.0, 7.0), 3.0, 0.05, 0.03)


func shift_shot(c: Cast, span: float) -> void:
	const APPEAR := 0.08
	const FLIGHT := 0.3
	var length := maxf(span, 1.0)
	var land := Vector3(0.0, 0.0, length)
	for pair in [[Vector3.ZERO, 0.0], [land, APPEAR]]:
		var pos: Vector3 = pair[0]
		var moment: float = pair[1]
		flare(c, moment, 0.25, STAR, GOLD, pos + Vector3.UP * 0.9, 2.2)
		disc(c, moment, 0.3, SHOCK, GOLD, pos, func(k): return 1.4 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.2})
		for i in 10:
			var push := FxKit.random_direction()
			flare(c, moment, 0.4, MOTE, GOLD, func(k): return pos + Vector3.UP * 0.9 + push * 0.9 * out(k), func(_k): return 0.25, func(k): return 1.0 - k)
	var from := land + Vector3.UP * 1.2
	var to := land + Vector3(1.5, 1.0, 3.0)
	var bend := from + Vector3(-1.5, 1.2, 1.5)
	var arc := func(s: float) -> Vector3: return from * (1.0 - s) * (1.0 - s) + bend * 2.0 * s * (1.0 - s) + to * s * s
	flare(c, APPEAR + 0.05, FLIGHT, MOTE, GOLD, arc, func(_k): return 0.5, func(_k): return 1.0, 1.6)
	var window := func(k: float) -> Array:
		var head := minf(k * (FLIGHT + 0.15) / FLIGHT, 1.0)
		return [maxf(0.0, head - 0.35), head]
	ribbon(c, APPEAR + 0.05, FLIGHT + 0.15, 0, GOLD, arc, window, 0.35, func(_k): return 1.0, 1.4)
	flare(c, APPEAR + 0.05 + FLIGHT, 0.22, STAR, GOLD, to, 1.8)


# ---- Holy.

func solar_brand(c: Cast, r: float) -> void:
	const NARROW := 1.4
	disc(c, 0.0, NARROW, BAND, GOLD, func(k): return lay(Vector3.ZERO, lerpf(r * 0.7, r * 0.3, k * k) / 0.85), func(k): return 0.35 + 0.4 * k, {gain = 1.1})
	disc(c, 0.0, NARROW, GLOW, GOLD, Vector3.ZERO, func(_k): return r * 0.4, func(k): return k * 0.4)
	column(c, NARROW, 0.55, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(r * 0.12 * (1.0 + k), 18.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 2.4, speed = -3.0})
	column(c, NARROW, 0.4, LIGHT, GOLD.with_main(GOLD.hot), Vector3.ZERO, func(_k): return Vector2(r * 0.05, 18.0), func(k): return 1.0 - k, {gain = 2.4, speed = -4.0})
	flare(c, NARROW, 0.35, STAR, GOLD, Vector3.UP * 0.5, 4.0)
	disc(c, NARROW, 0.45, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	disc(c, NARROW, 1.4, CRACKS, GOLD, Vector3.ZERO, func(_k): return r * 0.45, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
	for i in 18:
		var way := around(rand(0.0, TAU))
		spark(c, NARROW, rand(0.4, 0.7), GOLD, way * 0.2, way * rand(1.0, 3.0) + Vector3.UP * rand(7.0, 12.0), GRAVITY, 0.06, 0.035)
	shine(c, Vector3.UP, r * 1.6, GOLD.main, func(age): return 0.15 if age < NARROW else 2.4 * maxf(0.0, 1.0 - (age - NARROW) / 0.5))


func bind_of_dawn(c: Cast, span: float) -> void:
	const FLIGHT := 0.4
	const HOLD := 1.4
	var length := maxf(span, 2.0)
	var dawn: Tone = GOLD.with_main(Color(1.0, 0.92, 0.6))
	var from := Vector3(0.0, 1.2, 0.5)
	var to := Vector3(0.0, 1.0, length)
	globe(c, "energy", ORB, 0.0, FLIGHT, dawn, func(k): return from.lerp(to, k), func(_k): return 0.32, func(_k): return 1.0, {gain = 1.4})
	flare(c, 0.0, FLIGHT, STAR, dawn, func(k): return from.lerp(to, k), func(_k): return 1.2, func(_k): return 1.0)
	line(c, 0.0, FLIGHT, dawn, func(k): return from.lerp(to, maxf(k - 0.08, 0.0)), func(_k): return Vector3.BACK * 1.6, 0.2, func(_k): return 1.0)
	flare(c, FLIGHT, 0.25, STAR, dawn, to, 2.6)
	for high: float in [-0.55, 0.0, 0.55]:
		var ring_at: Vector3 = to + Vector3.UP * high
		disc(c, FLIGHT, HOLD, BAND, dawn, func(k): return Transform3D(Basis.from_scale(Vector3.ONE * lerpf(1.4, 0.6, out(minf(k * HOLD / 0.2, 1.0)))), ring_at),
			func(k): return fade(k, 0.02, 0.2), {gain = 1.5})
	column(c, FLIGHT, HOLD, LIGHT, dawn, FxKit.flat(to), func(_k): return Vector2(0.6, 2.2), func(k): return fade(k, 0.05, 0.2) * 0.5)


func prism_ward(c: Cast, span: float) -> void:
	const LIFE := 1.0
	var length := maxf(span, 2.0)
	var path := func(s: float) -> Vector3: return Vector3(0.0, 1.2, 0.5 + (length - 0.5) * sin(s * PI))
	flare(c, 0.0, LIFE, STAR, PRISM[0].with_main(Color(1.0, 1.0, 1.0)), path, func(_k): return 1.3, func(_k): return 1.0)
	for i in 30:
		var s := (i + 0.5) / 30.0
		var spot: Vector3 = path.call(s) + FxKit.jitter(0.15)
		flare(c, s * LIFE, 0.45, MOTE, PRISM[i % PRISM.size()], func(_k): return spot, func(_k): return 0.3, func(k): return 1.0 - k, 1.4)
	var turn: Vector3 = path.call(0.5)
	globe(c, "energy", HEXES, LIFE * 0.5, 0.6, GOLD, func(_k): return FxKit.flat(turn), func(k): return 1.2 * out(minf(k * 5.0, 1.0)), func(k): return 1.0 - k)
	globe(c, "energy", HEXES, LIFE, 0.8, GOLD, func(_k): return Vector3.ZERO, func(k): return 1.3 * out(minf(k * 5.0, 1.0)), func(k): return 1.0 - k)
	flare(c, LIFE * 0.5, 0.25, STAR, GOLD, turn, 2.2)


func lingering_star(c: Cast, r: float, span: float) -> void:
	const TOSS := 0.4
	const BURST := 2.0
	var length := maxf(span, 2.0)
	var land := Vector3(0.0, 0.0, length * 0.8)
	var from := Vector3(0.0, 1.3, 0.5)
	var arc := func(s: float) -> Vector3: return from.lerp(land + Vector3.UP * 0.3, s) + Vector3.UP * 2.0 * s * (1.0 - s) * 2.0
	flare(c, 0.0, TOSS, STAR, GOLD, arc, func(_k): return 1.4, func(_k): return 1.0)
	globe(c, "energy", ORB, 0.0, BURST, GOLD, func(k): return arc.call(k * BURST / TOSS) if k * BURST < TOSS else land + Vector3.UP * 0.3, func(_k): return 0.25, func(_k): return 1.0, {gain = 1.4})
	var zone := 1.9
	disc(c, TOSS, BURST - TOSS, GLOW, GOLD, land, func(_k): return zone, func(k): return 0.5 + 0.2 * sin(k * 30.0))
	disc(c, TOSS, BURST - TOSS, BAND, GOLD, func(_k): return lay(land, zone / 0.85), func(k): return 0.8 + 0.2 * sin(k * 30.0), {gain = 1.3})
	for i in 16:
		var angle := rand(0.0, TAU)
		var reach := rand(0.4, zone)
		flare(c, TOSS + rand(0.0, 0.6), BURST - TOSS - 0.6, MOTE, GOLD, func(k): return land + around(angle + k * 3.0) * reach + Vector3.UP * 0.3, func(_k): return 0.2, func(k): return fade(k, 0.1, 0.1))
	cue(c, BURST, func(): world.explosion(at(c, land + Vector3.UP * 0.3), zone, FxTheme.of(FxElement.HOLY), FxBurst.DOME))
	flare(c, BURST, 0.3, STAR, GOLD, land + Vector3.UP * 0.5, 3.4)
	disc(c, BURST, 0.45, SHOCK, GOLD, land, func(k): return zone * 1.4 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	for i in 16:
		spark(c, BURST, rand(0.4, 0.6), GOLD, land + Vector3.UP * 0.3, FxKit.random_direction() * rand(5.0, 9.0) + Vector3.UP * 2.0, GRAVITY * 0.6, 0.06, 0.035)
	shine(c, land + Vector3.UP, zone * 2.0, GOLD.main, func(age): return 0.5 if age < BURST else 2.0 * maxf(0.0, 1.0 - (age - BURST) / 0.4))


func radiant_lance(c: Cast, span: float) -> void:
	const AIM := 1.0
	const FIRE1 := 0.65
	var length := maxf(span, 3.0)
	var hand := Vector3(0.0, 1.2, 0.5)
	var end := Vector3(0.0, 1.2, length)
	var radiant: Tone = GOLD.with_main(Color(1.0, 0.93, 0.7))
	line(c, 0.0, AIM, radiant, func(_k): return (hand + end) * 0.5, func(_k): return end - hand, 0.05, func(k): return 0.25 + 0.5 * k)
	flare(c, 0.0, AIM, STAR, radiant, func(_k): return hand, func(k): return 0.4 + 1.6 * k * k, func(_k): return 1.0)
	var open := func(k: float) -> float: return out(minf(k * FIRE1 / 0.06, 1.0)) * (1.0 - smoothstep(0.0, 1.0, (k - 0.6) / 0.4))
	tube(c, AIM, FIRE1, BEAM, radiant.with_main(Color(1.0, 0.8, 0.4)), func(_k): return [hand, end], func(k): return 0.7 * open.call(k), func(_k): return 1.0, {speed = 3.0, gain = 0.55})
	tube(c, AIM, FIRE1, BEAM, radiant.with_main(Color(1.0, 1.0, 1.0)), func(_k): return [hand, end], func(k): return 0.22 * open.call(k), func(_k): return 1.0, {speed = 4.0, gain = 1.2})
	flare(c, AIM, FIRE1, STAR, radiant, func(_k): return hand, func(k): return 3.4 * open.call(k), func(_k): return 1.0)
	for i in 40:
		var pos := hand.lerp(end, rand(0.0, 1.0)) + FxKit.jitter(0.8)
		var tone: Tone = PRISM[i % PRISM.size()]
		flare(c, AIM + rand(0.0, FIRE1 * 0.6), 0.35, STAR, tone, func(_k): return pos, func(_k): return 0.5, func(k): return sin(k * PI))
	disc(c, AIM, FIRE1 + 1.0, GLOW, radiant, Vector3(0.0, 0.0, (hand.z + length) / 2.0), func(_k): return 1.0, func(k): return fade(k, 0.02, 0.5) * 0.7,
		{stretch = Vector3(1.4, 1.0, (length - hand.z) / 2.0)})
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, radiant.main, func(age): return 0.2 if age < AIM else 2.4 * open.call(minf((age - AIM) / FIRE1, 1.0)))


func longshot_barrage(c: Cast, span: float) -> void:
	const CHARGE := 0.8
	const TRAVEL := 0.7
	var length := maxf(span, 3.0)
	var hand := Vector3(0.0, 1.2, 0.5)
	flare(c, 0.0, CHARGE, STAR, GOLD, func(_k): return hand, func(k): return 0.5 + 2.0 * k * k, func(_k): return 1.0)
	column(c, 0.0, CHARGE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(0.8, 2.6), func(k): return k * 0.7, {gain = 1.3})
	for i in 16:
		var from := hand + FxKit.random_direction() * 1.6
		var start := rand(0.0, 0.4)
		flare(c, start, CHARGE - start, MOTE, GOLD, func(k): return from.lerp(hand, k * k), func(_k): return 0.22, func(_k): return 1.0)
	var z := func(k: float) -> float: return 0.5 + (length + 2.0) * k
	disc(c, CHARGE, TRAVEL, GLOW, GOLD, func(k): return Transform3D(Basis.from_scale(Vector3(2.4, 1.0, 1.2)), Vector3(0.0, 0.6, z.call(k))), func(k): return fade(k, 0.05, 0.3), {gain = 1.6})
	crescent(c, CHARGE, TRAVEL, func(k): return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.9, z.call(k) - 2.8)), 3.2, 70.0, GOLD, 0.25, 0.05, 1.6)
	for i in 30:
		var off := Vector3(rand(-2.0, 2.0), rand(0.3, 1.8), rand(-1.0, 0.5))
		var streak := rand(1.5, 3.0)
		line(c, CHARGE, TRAVEL, GOLD, func(k): return off + Vector3.BACK * z.call(k), func(_k): return Vector3.BACK * streak, 0.07, func(k): return fade(k, 0.05, 0.3))
	disc(c, CHARGE, TRAVEL + 0.6, GLOW, GOLD, Vector3(0.0, 0.0, (0.5 + length) / 2.0), func(_k): return 1.0, func(k): return fade(k, 0.02, 0.6) * 0.4,
		{stretch = Vector3(2.2, 1.0, length / 2.0)})
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, GOLD.main, func(age): return age / CHARGE if age < CHARGE else 2.0 * maxf(0.0, 1.0 - (age - CHARGE) / TRAVEL))


func sword_of_verdict(c: Cast, r: float) -> void:
	const FALL := 0.45
	const STAND := 0.25
	const DISSOLVE := 0.6
	const SIZE := 4.8
	var high := Vector3.UP * 16.0
	var buried := Vector3.DOWN * SIZE * 0.15
	add(c, sword_mesh, verdict_blade, 0.0, FALL + STAND + DISSOLVE, func(n: GeometryInstance3D, _k: float, t: float) -> void:
		var fall := minf(t / FALL, 1.0)
		n.transform = Transform3D(Basis(Vector3.UP, 0.6) * Basis.from_scale(Vector3.ONE * SIZE), high.lerp(buried, fall * fall))
		n.set_instance_shader_parameter("uAlpha", minf(1.0, t / 0.08))
		n.set_instance_shader_parameter("uImpact", 0.0 if t < FALL else maxf(0.0, 1.0 - (t - FALL) / 0.2))
		n.set_instance_shader_parameter("uDissolve", clampf((t - FALL - STAND) / DISSOLVE, 0.0, 1.0))
	)
	disc(c, 0.0, FALL, TELEGRAPH, GOLD, Vector3.ZERO, func(_k): return r * 0.6, func(_k): return 0.7, {progress = func(k): return k})
	column(c, FALL, 0.6, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(r * 0.4, 12.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -2.0})
	cue(c, FALL, func(): world.explosion(at(c, Vector3.UP * 0.3), r * 0.8, FxTheme.of(FxElement.HOLY), FxBurst.DOME))
	disc(c, FALL, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	disc(c, FALL, 1.6, CRACKS, GOLD, Vector3.ZERO, func(_k): return r * 0.6, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
	flare(c, FALL, 0.3, STAR, GOLD, Vector3.UP * 0.6, 4.2)
	for i in 20:
		var way := around(rand(0.0, TAU))
		spark(c, FALL, rand(0.5, 0.8), RUBBLE, way * 0.4, way * rand(3.0, 6.0) + Vector3.UP * rand(4.0, 8.0), GRAVITY * 1.2, 0.12, 0.02)
	shine(c, Vector3.UP, r * 1.8, GOLD.main, func(age): return 0.3 if age < FALL else 2.2 * maxf(0.0, 1.0 - (age - FALL) / 0.6))


# ---- Shadow and soul.

func sundering_finger(c: Cast, span: float) -> void:
	const CHARGE := 0.2
	const LIFE := 0.4
	var length := maxf(span, 2.0)
	var hand := Vector3(0.0, 1.3, 0.5)
	var foe := Vector3(0.0, 1.1, length)
	flare(c, 0.0, CHARGE + 0.05, STAR, DOOM, func(_k): return hand, func(k): return 0.5 + 1.8 * k, func(_k): return 1.0)
	bolt(c, CHARGE, LIFE, DOOM, hand, foe, 0.28, 10, 0.5)
	bolt(c, CHARGE, LIFE * 0.8, DOOM.with_main(DOOM.hot), hand, foe, 0.09, 10, 0.3)
	for side: float in [-1.0, 1.0]:
		var fork := hand.lerp(foe, 0.45) + Vector3.RIGHT * side * 0.6 + Vector3.UP * 0.3
		bolt(c, CHARGE + 0.03, LIFE * 0.7, DOOM, hand.lerp(foe, 0.3), fork, 0.12, 4, 0.25)
		bolt(c, CHARGE + 0.03, LIFE * 0.7, DOOM, fork, foe, 0.12, 5, 0.25)
	for i in 4:
		var angle := i * TAU / 4.0 + 0.4
		var turn := Basis(Vector3.UP, angle) * Basis(Vector3.BACK, PI / 2.0)
		crescent(c, CHARGE + 0.05, 0.35, Transform3D(turn, foe + around(angle) * 0.9 + Vector3.UP * 0.6), 1.2, 70.0, DOOM, 0.3, 0.3, 1.4)
	cue(c, CHARGE + 0.1, func(): world.explosion(at(c, foe), 1.6, DOOM.main, FxBurst.DOME))
	flare(c, CHARGE, 0.3, STAR, DOOM, foe, 3.4)
	disc(c, CHARGE + 0.1, 0.4, SHOCK, DOOM, FxKit.flat(foe), func(k): return 2.4 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.4})
	shine(c, foe, 4.0, DOOM.main, func(age): return 2.0 * bump(age, CHARGE, 0.45))


func reaping_hook(c: Cast, span: float) -> void:
	const OUT1 := 0.22
	const HOLD := 0.06
	const BACK1 := 0.25
	const LIFE := OUT1 + HOLD + BACK1
	var hand := Vector3(0.0, 1.1, 0.3)
	var length := maxf(span - 0.3, 1.0)
	var reach := func(k: float) -> float:
		var t := k * LIFE
		return out(t / OUT1) if t < OUT1 else (1.0 if t < OUT1 + HOLD else 1.0 - smoothstep(0.0, 1.0, (t - OUT1 - HOLD) / BACK1))
	var tip := func(k: float) -> Vector3: return hand + Vector3.BACK * length * reach.call(k)
	tube(c, 0.0, LIFE, SPIRAL, SOUL, func(k): return [hand, tip.call(k) + Vector3.BACK * 0.01], func(_k): return 0.1, func(_k): return 1.0, {twist = 14.0, speed = 0.6, gain = 1.5})
	tube(c, 0.0, LIFE, BEAM, SOUL, func(k): return [hand, tip.call(k) + Vector3.BACK * 0.01], func(_k): return 0.2, func(_k): return 0.5, {speed = 2.0, gain = 1.0})
	var hook := Basis(Vector3.BACK, PI) * Basis(Vector3.RIGHT, PI / 2.0)
	crescent(c, OUT1 - 0.05, 0.3, func(k): return Transform3D(hook, tip.call(minf((OUT1 - 0.05 + k * 0.3) / LIFE, 1.0)) + Vector3.DOWN * 0.4), 0.8, 160.0, SOUL, 0.35, 0.2, 1.5)
	flare(c, OUT1, 0.25, STAR, SOUL, hand + Vector3.BACK * length, 2.4)
	for i in 10:
		spark(c, OUT1, rand(0.2, 0.35), SOUL, hand + Vector3.BACK * length, FxKit.random_direction() * rand(4.0, 8.0), GRAVITY * 0.5, 0.05, 0.03)


func lantern_toss(c: Cast, span: float) -> void:
	const TOSS := 0.5
	const LIFE := 3.2
	var length := maxf(span, 2.0)
	var land := Vector3(0.0, 0.0, length * 0.8)
	var from := Vector3(0.0, 1.3, 0.5)
	var arc := func(s: float) -> Vector3: return from.lerp(land, s) + Vector3.UP * 2.4 * s * (1.0 - s) * 2.0
	var track := func(k: float) -> Vector3: return arc.call(k * LIFE / TOSS) if k * LIFE < TOSS else land
	prop(c, 0.0, LIFE, lantern_mesh, lantern_body, func(k): return Transform3D(Basis(Vector3.UP, k * LIFE * 10.0 if k * LIFE < TOSS else 0.0) * Basis.from_scale(Vector3.ONE * 1.5), track.call(k)))
	globe(c, "energy", ORB, 0.0, LIFE, SOUL, func(k): return track.call(k) + Vector3.UP * 0.32, func(k): return 0.16 * (1.0 + 0.1 * sin(k * 60.0)), func(k): return fade(k, 0.0, 0.08), {gain = 1.6})
	flare(c, 0.0, LIFE, MOTE, SOUL, func(k): return track.call(k) + Vector3.UP * 0.32, func(_k): return 1.0, func(k): return fade(k, 0.0, 0.08))
	column(c, TOSS, LIFE - TOSS, LIGHT, SOUL, land, func(_k): return Vector2(0.6, 2.0), func(k): return fade(k, 0.05, 0.1) * 0.5)
	disc(c, TOSS, LIFE - TOSS, GLOW, SOUL, land, func(_k): return 1.4, func(k): return fade(k, 0.05, 0.1) * 0.7)
	disc(c, TOSS, 0.4, SHOCK, SOUL, land, func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
	for i in 18:
		var spot := land + around(rand(0.0, TAU)) * rand(0.2, 1.0)
		flare(c, rand(TOSS, LIFE - 1.0), 0.9, MOTE, SOUL, func(k): return spot + Vector3.UP * (0.2 + k * 1.5), func(_k): return 0.18, func(k): return fade(k, 0.2, 0.4))
	shine(c, land + Vector3.UP * 0.6, 3.0, SOUL.main, func(age): return 0.7 * fade(age / LIFE, 0.05, 0.08))


func spectral_cage(c: Cast, r: float) -> void:
	const STAND := 3.0
	var corners: Array[Vector3] = []
	for i in 5:
		corners.append(around(i * TAU / 5.0 + PI / 5.0) * r * 0.65)
	for i in 5:
		var a := corners[i]
		var b := corners[(i + 1) % 5]
		var delay := i * 0.03
		wall(c, delay, STAND - delay, 0, SOUL, a, b, func(k): return 1.8 * out(minf(k * (STAND - delay) / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.05),
			{crumble = func(k): return maxf(0.0, (k * (STAND - delay) - (STAND - delay - 0.45)) / 0.45), speed = 1.2, gain = 1.5})
		flare(c, delay, STAND - delay, STAR, SOUL, func(k): return a + Vector3.UP * 1.8 * out(minf(k * (STAND - delay) / 0.2, 1.0)), func(_k): return 0.9, func(k): return fade(k, 0.02, 0.1))
	disc(c, 0.0, STAND, GLOW, SOUL, Vector3.ZERO, func(_k): return r * 0.65, func(k): return fade(k, 0.05, 0.1) * 0.4)
	disc(c, 0.0, 0.35, SHOCK, SOUL, Vector3.ZERO, func(k): return r * 0.8 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})


func umbral_bind(c: Cast, span: float) -> void:
	const FLIGHT := 0.45
	const HOLD := 1.5
	var length := maxf(span, 2.0)
	var from := Vector3(0.0, 1.2, 0.5)
	var foe := Vector3(0.0, 1.0, length)
	globe(c, "void", 0, 0.0, FLIGHT, VOID, func(k): return from.lerp(foe, k), func(_k): return 0.3, func(_k): return 1.0)
	globe(c, "energy", SHELL, 0.0, FLIGHT, SHADOW, func(k): return from.lerp(foe, k), func(_k): return 0.45, func(_k): return 1.0)
	line(c, 0.0, FLIGHT, SHADOW, func(k): return from.lerp(foe, maxf(k - 0.08, 0.0)), func(_k): return Vector3.BACK * 1.4, 0.22, func(_k): return 1.0)
	flare(c, FLIGHT, 0.25, STAR, SHADOW, foe, 2.4)
	for angle: float in [0.3, 2.4, 4.5]:
		var foot: Vector3 = FxKit.flat(foe) + around(angle) * 1.1
		tube(c, FLIGHT, HOLD, SPIRAL, SHADOW, func(_k): return [foot, foe + Vector3.UP * 0.2], func(k): return 0.09 * out(minf(k * HOLD / 0.15, 1.0)), func(k): return fade(k, 0.0, 0.15), {twist = 10.0, speed = 0.6, gain = 1.5})
	for high: float in [-0.4, 0.3]:
		disc(c, FLIGHT, HOLD, BAND, SHADOW, func(k): return Transform3D(Basis.from_scale(Vector3.ONE * lerpf(1.2, 0.6, out(minf(k * HOLD / 0.15, 1.0)))), foe + Vector3.UP * high),
			func(k): return fade(k, 0.02, 0.15), {gain = 1.5})
	disc(c, FLIGHT, HOLD, RUNES, HEX, FxKit.flat(foe), func(_k): return 1.2, func(k): return fade(k, 0.02, 0.15), {progress = func(k): return k * HOLD / 0.25, gain = 1.2})


func blight_pool(c: Cast, r: float) -> void:
	const LIFE := 3.2
	var pool := r * 0.8
	disc(c, 0.0, LIFE, SWIRL, SHADOW, Vector3.ZERO, func(_k): return pool, func(k): return fade(k, 0.05, 0.1), {spin = 1.5, gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, SHADOW, Vector3.ZERO, func(_k): return pool, func(k): return fade(k, 0.05, 0.1) * 0.7)
	disc(c, 0.0, LIFE, CRACKS, HEX, Vector3.ZERO, func(_k): return pool * 0.9, func(k): return fade(k, 0.05, 0.1) * 0.7, {progress = func(_k): return 0.3})
	for i in 5:
		var home := around(rand(0.0, TAU)) * rand(0.2, pool * 0.7)
		var phase := rand(0.0, TAU)
		globe(c, "energy", SHELL, rand(0.0, 0.6), LIFE - 0.6, SHADOW,
			func(k): return home + Vector3(sin(k * 7.0 + phase), 0.0, cos(k * 5.0 + phase)) * 0.4 + Vector3.UP * (0.5 + 0.2 * sin(k * 11.0 + phase)),
			func(_k): return 0.6, func(k): return fade(k, 0.15, 0.15) * 0.7, {mesh = _ghost})
	for i in 30:
		var pos := around(rand(0.0, TAU)) * pool * sqrt(rand(0.0, 1.0))
		flare(c, rand(0.0, LIFE - 1.0), 1.0, MOTE, SHADOW, func(k): return pos + Vector3.UP * (0.1 + k * 1.4), func(_k): return 0.2, func(k): return fade(k, 0.2, 0.4))


func umbral_ward(c: Cast) -> void:
	const LIFE := 2.6
	globe(c, "energy", HEXES, 0.0, LIFE, SHADOW, func(_k): return Vector3.ZERO, func(k): return 1.25 * overshoot(minf(k * LIFE / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.1), {gain = 2.0})
	disc(c, 0.0, LIFE, RUNES, SHADOW, Vector3.ZERO, func(_k): return 1.35, func(k): return fade(k, 0.02, 0.1), {progress = func(k): return k * LIFE / 0.3, gain = 1.2})
	disc(c, 0.0, 0.35, SHOCK, SHADOW, Vector3.ZERO, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	for i in 8:
		var angle := i * TAU / 8.0
		var high := 0.4 + 0.2 * (i % 4)
		flare(c, 0.1, LIFE - 0.2, MOTE, SHADOW, func(k): return around(angle - k * LIFE * 1.5) * 1.05 + Vector3.UP * high, func(_k): return 0.22, func(k): return fade(k, 0.1, 0.1))


func soul_fetters(c: Cast, r: float) -> void:
	const SNAP := 2.4
	var chest := Vector3.UP * 1.2
	globe(c, "energy", ORB, 0.0, SNAP, SHADOW, func(_k): return chest, func(_k): return 0.25, func(_k): return 1.0, {gain = 1.3})
	disc(c, 0.0, SNAP, RUNES, SHADOW, Vector3.ZERO, func(_k): return 1.2, func(k): return fade(k, 0.02, 0.05), {progress = func(k): return k * SNAP / 0.3, gain = 1.2})
	for spot: Vector3 in spread(4, r):
		var end := spot + Vector3.UP * 1.0
		tube(c, 0.05, SNAP - 0.05, SPIRAL, SHADOW, func(_k): return [chest, end], func(k): return 0.08 + 0.06 * k, func(k): return 0.35 + 0.65 * k, {twist = 8.0, speed = 1.5, gain = 1.5})
		globe(c, "void", 0, 0.05, SNAP - 0.05, VOID, func(_k): return end, func(k): return 0.2 + 0.1 * k, func(_k): return 1.0)
		globe(c, "void", 0, SNAP, 0.3, VOID, func(_k): return end, func(k): return 0.3 + 0.8 * out(k), func(k): return 1.0 - k)
		flare(c, SNAP, 0.25, STAR, SHADOW, end, 2.2)
		disc(c, SNAP, 0.35, SHOCK, SHADOW, spot, func(k): return 1.4 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
	shine(c, chest, r * 1.4, SHADOW.main, func(age): return 0.3 + 0.4 * age / SNAP if age < SNAP else 1.6 * maxf(0.0, 1.0 - (age - SNAP) / 0.35))


# ======== The Extra set (was FxSkillsExtra.cs) ========
# The fourth set of skills: shapes the first 132 left out. A falling moon cut, a rain of
# swords, a meteor, a snaking flame, an ice comet, a tesla coil, a set of water skills (a wave,
# a geyser, a whirlpool and a bubble), petals, roots, mirror images, a hexagram seal, tendrils
# and a soul harvest.

static var MOON := Tone.new(Color(0.72, 0.76, 1.0), Color(1.0, 1.0, 1.0), Color(0.16, 0.16, 0.45))
static var SEA := Tone.new(Color(0.12, 0.55, 0.95), Color(0.8, 0.95, 1.0), Color(0.01, 0.1, 0.3))
static var FOAM := Tone.new(Color(0.7, 0.92, 1.0), Color(1.0, 1.0, 1.0), Color(0.15, 0.4, 0.6))
static var PETAL := Tone.new(Color(1.0, 0.55, 0.75), Color(1.0, 0.95, 0.97), Color(0.45, 0.1, 0.3))
static var BARK := Tone.new(Color(0.35, 0.7, 0.15), Color(0.8, 1.0, 0.5), Color(0.12, 0.08, 0.02))

static func water_color() -> Color:
	return SEA.main

var _ghost_blade: ShaderMaterial = null

var ghost_blade: ShaderMaterial:
	get:
		if _ghost_blade != null:
			return _ghost_blade
		_ghost_blade = FxKit.spectral(MOON.main)
		_ghost_blade.set_shader_parameter("uGain", 1.4)
		return _ghost_blade

func extra(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.MOONFALL_CUT: moonfall_cut(c, r)
		FxSkill.BLADE_RAIN: blade_rain(c, r)
		FxSkill.HALO_CUT: halo_cut(c, r)
		FxSkill.SAND_VORTEX: sand_vortex(c, r)
		FxSkill.MONOLITH: monolith(c, r)
		FxSkill.STONESHOT_FAN: stoneshot_fan(c, r)
		FxSkill.SKYFIRE_METEOR: skyfire_meteor(c, r)
		FxSkill.FLAME_SERPENT: flame_serpent(c, span)
		FxSkill.EMBER_VOLLEY: ember_volley(c, span)
		FxSkill.NAPALM_FLASK: napalm_flask(c, span)
		FxSkill.ICICLE_BARRAGE: icicle_barrage(c, span)
		FxSkill.GLACIAL_COMET: glacial_comet(c, r)
		FxSkill.PERMAFROST_SPIRAL: permafrost_spiral(c, r)
		FxSkill.STORM_LANCE: storm_lance(c, span)
		FxSkill.TESLA_COIL: tesla_coil(c, r)
		FxSkill.EYE_OF_THE_STORM: eye_of_the_storm(c, r)
		FxSkill.TIDAL_WAVE: tidal_wave(c, r, span)
		FxSkill.GEYSER: geyser(c, r)
		FxSkill.WHIRLPOOL: whirlpool(c, r)
		FxSkill.BUBBLE_PRISON: bubble_prison(c)
		FxSkill.PETAL_STORM: petal_storm(c, r)
		FxSkill.CREEPING_ROOTS: creeping_roots(c, r)
		FxSkill.THORN_VOLLEY: thorn_volley(c, r)
		FxSkill.MIRROR_IMAGES: mirror_images(c)
		FxSkill.ASTRAL_SIGILS: astral_sigils(c, r)
		FxSkill.RIFT_TEAR: rift_tear(c, r)
		FxSkill.BENEDICTION: benediction(c, r)
		FxSkill.SEAL_OF_LIGHT: seal_of_light(c, r)
		FxSkill.SHADOW_TENDRILS: shadow_tendrils(c, r)
		FxSkill.SOUL_HARVEST: soul_harvest(c, r)
		_: grand(skill, c, r, span)

# C#'s Wall overload from here (a wall whose ends move over its window: a wave rolling on)
# is merged into the base part's wall(): pass a Callable k -> [a, b] as its sixth argument.

## The way a point on [param at_fn] is heading at [param k], [param length] long.
static func heading(at_fn: Callable, k: float, length: float) -> Vector3:
	var a: Vector3 = at_fn.call(maxf(k - 0.02, 0.0))
	var b: Vector3 = at_fn.call(minf(k + 0.02, 1.0))
	var way: Vector3 = b - a
	return Vector3.UP * length if way.length_squared() < 1e-8 else way.normalized() * length

# ---- Blades.

func moonfall_cut(c: Cast, r: float) -> void:
	const SWING = 0.22
	const LAND = 0.18
	var reach := r
	# Upright along facing but leaning 40 degrees, so it reads from above too, sweeping from
	# overhead down into the ground in front.
	var plane := Basis(Vector3.BACK, deg_to_rad(40.0)) * Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK)
	var hub := Vector3(0.0, 2.0, 0.2)
	crescent(c, 0.0, SWING + 0.12, Transform3D(plane, hub), reach, 150.0, MOON, 0.36, 0.3, 1.6)
	crescent(c, 0.04, SWING + 0.12, Transform3D(plane, hub + Vector3.UP * 0.2), reach * 0.88, 150.0, PHANTOM, 0.2, 0.35, 1.1)
	var strike := Vector3(0.0, 0.0, reach * 0.9)
	# The cut left in the ground along the swing.
	line(c, LAND, 1.3, MOON, func(k): return Vector3(0.0, 0.05, reach * 0.65), func(k): return Vector3.BACK * reach * 1.3 * out(minf(k * 8.0, 1.0)), 0.28, func(k): return fade(k, 0.0, 0.6))
	disc(c, LAND, 1.4, CRACKS, MOON, strike, func(k): return r * 0.55, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k, stretch = Vector3(0.6, 1.0, 1.4)})
	disc(c, LAND, 0.4, SHOCK, MOON, strike, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	flare(c, LAND, 0.25, STAR, MOON, strike + Vector3.UP * 0.4, 3.4)
	cue(c, LAND, func(): world.explosion(at(c, strike + Vector3.UP * 0.2), r * 0.4, MOON.main, FxBurst.DOME))
	for i in range(24):
		var way: Vector3 = around(rand(-1.3, 1.3))
		spark(c, LAND, rand(0.4, 0.7), MOON if i % 2 == 0 else RUBBLE, strike + Vector3.UP * 0.2, way * rand(2.0, 5.0) + Vector3.UP * rand(4.0, 8.0), GRAVITY, 0.08, 0.03)
	shine(c, strike + Vector3.UP, r * 1.6, MOON.main, func(age): return 0.6 if age < LAND else 2.0 * maxf(0.0, 1.0 - (age - LAND) / 0.5))

func blade_rain(c: Cast, r: float) -> void:
	const BLADES = 9
	const FALL = 0.25
	const STAND = 0.45
	const GONE = 0.4
	const EVERY = 0.07
	const SIZE = 1.6
	var spots = spread(BLADES, r * 0.85)
	disc(c, 0.0, BLADES * EVERY + FALL + 0.4, RUNES, MOON, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.05, 0.2), {progress = func(k): return minf(k * 3.0, 1.0), gain = 1.2})
	for i in range(BLADES):
		var spot: Vector3 = spots[i]
		var start: float = i * EVERY
		var turn: Basis = Basis(Vector3.UP, rand(0.0, TAU)) * Basis(Vector3.RIGHT, rand(-0.15, 0.15))
		var high: Vector3 = spot + Vector3.UP * 9.0
		var buried: Vector3 = spot + Vector3.DOWN * 0.3
		var pose := func(n: GeometryInstance3D, _k: float, t: float) -> void:
			var fall: float = minf(t / FALL, 1.0)
			n.transform = Transform3D(turn * Basis.from_scale(Vector3.ONE * SIZE), high.lerp(buried, fall * fall))
			n.set_instance_shader_parameter("uAlpha", minf(1.0, t / 0.06))
			n.set_instance_shader_parameter("uImpact", 0.0 if t < FALL else maxf(0.0, 1.0 - (t - FALL) / 0.2))
			n.set_instance_shader_parameter("uDissolve", clampf((t - FALL - STAND) / GONE, 0.0, 1.0))
		add(c, sword_mesh, ghost_blade, start, FALL + STAND + GONE, pose)
		line(c, start, FALL, MOON, func(k): return high.lerp(buried, k * k) + Vector3.UP * 1.6, func(k): return Vector3.UP * 2.4, 0.12, func(k): return 0.7)
		disc(c, start + FALL, 0.3, SHOCK, MOON, spot, func(k): return 1.2 * out(k), func(k): return 1.0 - k, {band = 0.18, gain = 1.3})
		disc(c, start + FALL, STAND + GONE, CRACKS, MOON, spot, func(k): return 0.6, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
		flare(c, start + FALL, 0.2, STAR, MOON, spot + Vector3.UP * 0.3, 1.8)
		for j in range(6):
			var way: Vector3 = around(rand(0.0, TAU))
			spark(c, start + FALL, rand(0.3, 0.5), MOON, spot + Vector3.UP * 0.1, way * rand(2.0, 4.0) + Vector3.UP * rand(3.0, 6.0), GRAVITY, 0.06, 0.03)
	shine(c, Vector3.UP, r * 1.6, MOON.main, func(age): return 1.2 * fade(age / (BLADES * EVERY + FALL + 0.5), 0.1, 0.3))

func halo_cut(c: Cast, r: float) -> void:
	const LIFE = 0.32
	for i in range(2):
		var start: float = i * 0.12
		var twist: float = i * 1.5
		var high: float = 0.9 + i * 0.35
		var tilt := Basis(Vector3.RIGHT, deg_to_rad(4.0 if i == 0 else -4.0))
		crescent(c, start, LIFE, func(k): return Transform3D(tilt * Basis(Vector3.UP, k * 2.5 + twist) * Basis.from_scale(Vector3.ONE * (0.35 + 0.65 * out(k))), Vector3.UP * high),
			r, 360.0, STEEL if i == 0 else GOLD, 0.2, 0.55, 1.5)
	disc(c, 0.0, 0.45, SHOCK, STEEL, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	disc(c, 0.0, 0.6, SWIRL, DUST, Vector3.ZERO, func(k): return r * 0.9, func(k): return (1.0 - k) * 0.6, {spin = 10.0})
	for i in range(30):
		var angle: float = rand(0.0, TAU)
		var way: Vector3 = around(angle)
		var spin := Vector3(way.z, 0.0, -way.x)
		spark(c, rand(0.0, 0.2), 0.4, STEEL, way * r * 0.8 + Vector3.UP * rand(0.8, 1.3), spin * 9.0 + way * 3.0, GRAVITY * 0.3, 0.06, 0.04)

# ---- Earth.

func sand_vortex(c: Cast, r: float) -> void:
	const LIFE = 2.8
	disc(c, 0.0, LIFE, SWIRL, DUST, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.08, 0.15) * 0.9, {spin = 5.0, gain = 1.2})
	disc(c, 0.0, LIFE, SWIRL, RUBBLE, Vector3.ZERO, func(k): return r * 0.5, func(k): return fade(k, 0.08, 0.15), {spin = 9.0, gain = 1.1})
	disc(c, 0.0, LIFE, CRACKS, RUBBLE, Vector3.ZERO, func(k): return r * 0.6, func(k): return fade(k, 0.05, 0.2) * 0.8, {progress = func(k): return minf(k * 4.0, 1.0)})
	column(c, 0.0, LIFE, SPIRAL, DUST, Vector3.ZERO, func(k): return Vector2(0.55, 1.4 * out(minf(k * LIFE / 0.3, 1.0))), func(k): return fade(k, 0.05, 0.15) * 0.7, {twist = 3.0, speed = -3.0, gain = 1.2})
	for i in range(64):
		var angle: float = rand(0.0, TAU)
		var high: float = rand(0.1, 0.6)
		var turn: float = rand(5.0, 7.0)
		var tone: Tone = RUBBLE if i % 3 == 0 else DUST
		var at_fn := func(k: float) -> Vector3: return around(angle + k * turn) * r * (1.0 - k * 0.88) + Vector3.UP * (0.1 + high * (1.0 - k))
		line(c, rand(0.0, LIFE - 0.8), 0.8, tone, at_fn, func(k): return heading(at_fn, k, 0.6), 0.08, func(k): return fade(k, 0.2, 0.2))
	for i in range(10):
		var angle: float = rand(0.0, TAU)
		var at_fn := func(k: float) -> Vector3: return around(angle + k * 4.0) * r * (1.0 - k * 0.8) + Vector3.UP * 0.3
		flare(c, rand(0.0, LIFE - 1.0), 1.0, MOTE, SMOKE, at_fn, func(k): return 0.8 + 0.6 * k, func(k): return fade(k, 0.2, 0.3) * 0.5, 0.8)

func monolith(c: Cast, r: float) -> void:
	const RISE = 0.4
	const STAND = 2.4
	disc(c, 0.0, RISE + 0.02, TELEGRAPH, DUST, Vector3.ZERO, func(k): return r * 0.45, func(k): return 0.8, {progress = func(k): return k})
	var size: Vector3 = Vector3(1.5, 3.4, 1.5) * r / 3.0
	var turn := Basis(Vector3.UP, rand(0.0, TAU))
	var place := func(k: float) -> Transform3D:
		var t: float = k * STAND
		var rise: float = out(minf(t / 0.12, 1.0))
		var sink: float = maxf(0.0, (t - (STAND - 0.5)) / 0.5)
		return Transform3D(turn * Basis.from_scale(size), Vector3.UP * size.y * (rise - 1.0 - sink * 0.95))
	prop(c, RISE, STAND, crags[0], _stone, place)
	disc(c, RISE, 0.5, SHOCK, DUST, Vector3.ZERO, func(k): return r * 1.6 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.3})
	disc(c, RISE, STAND, CRACKS, RUBBLE, Vector3.ZERO, func(k): return r * 0.8, func(k): return fade(k, 0.02, 0.2), {progress = func(k): return minf(k * 5.0, 1.0)})
	for i in range(6):
		var way: Vector3 = around(i * TAU / 6.0 + rand(-0.2, 0.2))
		cue(c, RISE, func(): world.spike(at(c, way * r * 0.5), c.root.basis * way, rand(0.8, 1.2), FxSpike.STONE, 0.05))
	for i in range(30):
		var way: Vector3 = around(rand(0.0, TAU))
		spark(c, RISE, rand(0.5, 0.9), RUBBLE, way * 0.6 + Vector3.UP * 0.3, way * rand(2.0, 6.0) + Vector3.UP * rand(5.0, 10.0), GRAVITY * 1.2, 0.13, 0.02)
	for i in range(14):
		var way: Vector3 = around(rand(0.0, TAU))
		var far: float = rand(0.8, r)
		flare(c, RISE, 1.1, MOTE, SMOKE, func(k): return way * far * out(k) + Vector3.UP * (0.3 + 0.5 * k), func(k): return 0.8 + 1.2 * k, func(k): return (1.0 - k) * 0.55, 0.8)

func stoneshot_fan(c: Cast, r: float) -> void:
	const FLIGHT = 0.4
	const SPREAD1 = 0.5
	var reach: float = r * 1.3
	disc(c, 0.0, 1.2, CONE, DUST, func(k): return lay(Vector3.ZERO, reach), func(k): return fade(k, 0.02, 0.5) * 0.8, {progress = func(k): return out(minf(k * 1.2 / FLIGHT, 1.0)), cone = SPREAD1, gain = 1.1})
	var mouth := Vector3(0.0, 1.0, 0.5)
	flare(c, 0.0, 0.2, STAR, DUST, mouth, 2.2)
	for i in range(16):
		var land: Vector3 = around(rand(-SPREAD1, SPREAD1) * 0.9) * reach * rand(0.5, 1.0)
		var start: float = rand(0.0, 0.06)
		var v: Vector3 = (land - mouth) / FLIGHT + Vector3.UP * 0.5 * GRAVITY * FLIGHT
		var size: float = rand(0.14, 0.28)
		var axis: Vector3 = FxKit.random_direction()
		var at_fn := func(k: float) -> Vector3: return mouth + v * k * FLIGHT + Vector3.DOWN * 0.5 * GRAVITY * k * k * FLIGHT * FLIGHT
		prop(c, start, FLIGHT, boulders[i % boulders.size()], _stone, func(k): return Transform3D(Basis(axis, k * 5.0) * Basis.from_scale(Vector3.ONE * size), at_fn.call(k)))
		line(c, start, FLIGHT, DUST, func(k): return at_fn.call(maxf(k - 0.08, 0.0)), func(k): return heading(at_fn, k, 0.7), 0.1, func(k): return 0.6)
		disc(c, start + FLIGHT, 0.3, SHOCK, DUST, land, func(k): return 0.7 * out(k), func(k): return 1.0 - k, {band = 0.2})
		flare(c, start + FLIGHT, 0.6, MOTE, SMOKE, func(k): return land + Vector3.UP * (0.2 + 0.3 * k), func(k): return 0.4 + 0.5 * k, func(k): return (1.0 - k) * 0.5, 0.8)
		for j in range(3):
			spark(c, start + FLIGHT, 0.4, RUBBLE, land + Vector3.UP * 0.1, FxKit.jitter(2.0) + Vector3.UP * 3.0, GRAVITY, 0.08, 0.02)

# ---- Fire.

func skyfire_meteor(c: Cast, r: float) -> void:
	const FALL = 1.0
	var land: Vector3 = Vector3.UP * 0.4
	var sky := Vector3(-5.0, 16.0, -7.0)
	var back: Vector3 = (sky - land).normalized()
	var at_fn := func(k: float) -> Vector3: return sky.lerp(land, k * k)
	disc(c, 0.0, FALL + 0.02, TELEGRAPH, FLAME, Vector3.ZERO, func(k): return r * 0.7, func(k): return 0.8, {progress = func(k): return k})
	disc(c, 0.0, FALL, GLOW, FLAME, Vector3.ZERO, func(k): return r * 0.7, func(k): return k * 0.5)
	var axis: Vector3 = Vector3(1.0, 0.3, 0.2).normalized()
	prop(c, 0.0, FALL, _rock, _stone, func(k): return Transform3D(Basis(axis, k * 8.0) * Basis.from_scale(Vector3.ONE * 0.9), at_fn.call(k)))
	globe(c, "energy", SHELL, 0.0, FALL, MAGMA, at_fn, func(k): return 1.25, func(k): return 1.0, {gain = 1.5})
	line(c, 0.0, FALL, FLAME, func(k): return at_fn.call(k) + back * 2.4, func(k): return back * 4.8, 1.0, func(k): return 1.0)
	line(c, 0.0, FALL, FLAME.with_main(FLAME.hot), func(k): return at_fn.call(k) + back * 1.6, func(k): return back * 3.0, 0.35, func(k): return 1.0)
	for i in range(20):
		var s: float = (i + 0.5) / 20.0
		var puff: Vector3 = at_fn.call(s * 0.95)
		flare(c, s * FALL, 0.9, MOTE, SMOKE, func(k): return puff + Vector3.UP * k * 0.5, func(k): return 0.8 + 1.2 * k, func(k): return (1.0 - k) * 0.45, 0.8)
	for i in range(24):
		var t: float = rand(0.2, FALL)
		spark(c, t, rand(0.3, 0.5), FLAME, at_fn.call(t), FxKit.jitter(2.0) + back * 3.0, GRAVITY * 0.4, 0.07, 0.04)
	cue(c, FALL, func(): world.explosion(at(c, land), r, fire_color(), FxBurst.FIRE))
	cue(c, FALL, func(): world.patch(at(c, Vector3.ZERO), r * 0.7, 3.0, fire_color(), FxGround.INFERNO))
	disc(c, FALL, 0.6, SHOCK, FLAME, Vector3.ZERO, func(k): return r * 1.8 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.5})
	disc(c, FALL, 2.0, CRACKS, MAGMA, Vector3.ZERO, func(k): return r * 0.8, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
	flare(c, FALL, 0.35, STAR, FLAME, Vector3.UP * 0.8, 5.0)
	for i in range(8):
		var foot: Vector3 = around(i * TAU / 8.0 + rand(-0.2, 0.2)) * r * 0.6
		var tall: float = rand(1.2, 2.0)
		column(c, FALL + rand(0.0, 0.1), 0.8, FIRE, FLAME, foot, func(k): return Vector2(0.35, tall * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k, {gain = 1.4, speed = 2.0})
	for i in range(30):
		var way: Vector3 = around(rand(0.0, TAU))
		spark(c, FALL, rand(0.5, 0.9), RUBBLE if i % 2 == 0 else FLAME, way * 0.5 + Vector3.UP * 0.3, way * rand(3.0, 7.0) + Vector3.UP * rand(5.0, 10.0), GRAVITY * 1.2, 0.12, 0.02)
	shine(c, Vector3.UP, r * 2.0, FLAME.main, func(age): return 0.3 + 0.5 * age / FALL if age < FALL else 2.6 * maxf(0.0, 1.0 - (age - FALL) / 0.8))

func flame_serpent(c: Cast, span: float) -> void:
	const SLITHER = 0.9
	const TRAIL = 0.4
	var length: float = maxf(span, 2.0)
	var path := func(s: float) -> Vector3: return Vector3(0.9 * sin(s * PI * 3.0) * (1.0 - 0.4 * s), 0.25 + 0.15 * sin(s * PI * 6.0), 0.6 + (length - 0.6) * s)
	var window := func(k: float) -> Array:
		var head: float = minf(k * (SLITHER + TRAIL) / SLITHER, 1.0)
		return [maxf(0.0, head - TRAIL), head]
	ribbon(c, 0.0, SLITHER + TRAIL, 1, FLAME, path, window, 1.0, func(k): return 1.0, 1.6)
	ribbon(c, 0.0, SLITHER + TRAIL, 0, EMBER, path, window, 0.4, func(k): return 1.0, 1.4)
	globe(c, "energy", ORB, 0.0, SLITHER, FLAME, path, func(k): return 0.38, func(k): return 1.0, {gain = 1.5})
	flare(c, 0.0, SLITHER, STAR, FLAME, path, func(k): return 1.3, func(k): return 1.0)
	for i in range(5):
		var s: float = (i + 0.5) / 5.0
		var spot: Vector3 = FxKit.flat(path.call(s))
		cue(c, s * SLITHER, func(): world.patch(at(c, spot), 0.7, 1.6, fire_color(), FxGround.FIRE))
	for i in range(24):
		var s: float = rand(0.0, 1.0)
		spark(c, s * SLITHER, rand(0.4, 0.6), FLAME, path.call(s), FxKit.jitter(1.5) + Vector3.UP * 2.5, GRAVITY * 0.5, 0.06, 0.04)
	# At the end it rears up in a burst of flame.
	var end: Vector3 = FxKit.flat(path.call(1.0))
	column(c, SLITHER, 0.7, FIRE, FLAME, end, func(k): return Vector2(0.6, 3.2 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.6, speed = 2.5})
	cue(c, SLITHER, func(): world.explosion(at(c, end + Vector3.UP * 0.4), 1.3, fire_color(), FxBurst.FIRE))
	disc(c, SLITHER, 0.4, SHOCK, FLAME, end, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, FLAME.main, func(age): return 1.3 * fade(age / (SLITHER + 0.6), 0.05, 0.3))

func ember_volley(c: Cast, span: float) -> void:
	const FLIGHT = 0.45
	const EVERY = 0.08
	var length: float = maxf(span, 2.0)
	var from := Vector3(0.0, Fx.SHOT_HEIGHT, 0.5)
	var fans := [-0.26, 0.0, 0.26]
	flare(c, 0.0, 0.25, STAR, FLAME, from, 2.4)
	disc(c, 0.0, 0.35, SHOCK, FLAME, Vector3.ZERO, func(k): return 1.4 * out(k), func(k): return 1.0 - k, {band = 0.16})
	for i in range(fans.size()):
		var to: Vector3 = Vector3(0.0, Fx.SHOT_HEIGHT, 0.0) + around(fans[i]) * length
		var start: float = i * EVERY
		fly(c, start, FLIGHT, FxShotLook.FIREBALL, func(k): return from.lerp(to, k), 1.0)
		var ground: Vector3 = FxKit.flat(to)
		cue(c, start + FLIGHT, func(): world.explosion(at(c, ground + Vector3.UP * 0.3), 1.1, fire_color(), FxBurst.FIRE))
		cue(c, start + FLIGHT, func(): world.patch(at(c, ground), 0.8, 1.6, fire_color(), FxGround.FIRE))
		disc(c, start + FLIGHT, 0.4, SHOCK, FLAME, ground, func(k): return 1.6 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})

func napalm_flask(c: Cast, span: float) -> void:
	const FLIGHT = 0.5
	const BURN = 2.6
	var length: float = maxf(span * 0.7, 2.0)
	var from := Vector3(0.0, 1.4, 0.4)
	var spot := Vector3(0.0, 0.15, length)
	var ground: Vector3 = FxKit.flat(spot)
	var at_fn := func(k: float) -> Vector3: return from.lerp(spot, k) + Vector3.UP * 2.2 * sin(k * PI)
	globe(c, "energy", ORB, 0.0, FLIGHT, EMBER, at_fn, func(k): return 0.22, func(k): return 1.0, {gain = 1.6})
	flare(c, 0.0, FLIGHT, STAR, FLAME, at_fn, func(k): return 0.9, func(k): return 1.0)
	line(c, 0.0, FLIGHT, FLAME, func(k): return at_fn.call(maxf(k - 0.06, 0.0)), func(k): return heading(at_fn, k, 0.9), 0.14, func(k): return 1.0)
	cue(c, FLIGHT, func(): world.explosion(at(c, spot + Vector3.UP * 0.2), 1.2, fire_color(), FxBurst.FIRE))
	cue(c, FLIGHT, func(): world.patch(at(c, ground), 1.8, BURN, fire_color(), FxGround.INFERNO))
	disc(c, FLIGHT, BURN, GLOW, MAGMA, ground, func(k): return 1.8 * out(minf(k * BURN / 0.4, 1.0)), func(k): return fade(k, 0.02, 0.3), {gain = 1.3})
	disc(c, FLIGHT, 0.4, SHOCK, FLAME, ground, func(k): return 2.4 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	for i in range(14):
		var foot: Vector3 = ground + around(rand(0.0, TAU)) * 1.6 * sqrt(rand(0.0, 1.0))
		var tall: float = rand(0.8, 1.5)
		column(c, FLIGHT + rand(0.0, BURN - 0.8), 0.7, FIRE, FLAME, foot, func(k): return Vector2(0.25, tall * out(minf(k * 5.0, 1.0))), func(k): return fade(k, 0.1, 0.5), {gain = 1.4, speed = 2.2})
	for i in range(20):
		var way: Vector3 = around(rand(0.0, TAU))
		spark(c, FLIGHT, rand(0.4, 0.7), FLAME, ground + Vector3.UP * 0.2, way * rand(2.0, 5.0) + Vector3.UP * rand(3.0, 6.0), GRAVITY, 0.07, 0.04)
	shine(c, ground + Vector3.UP, 3.5, FLAME.main, func(age): return 0.3 if age < FLIGHT else 1.6 * fade((age - FLIGHT) / BURN, 0.05, 0.3))

# ---- Frost.

func icicle_barrage(c: Cast, span: float) -> void:
	const SHARDS = 12
	const FLIGHT = 0.3
	const EVERY = 0.05
	var length: float = maxf(span, 2.0)
	var from := Vector3(0.0, 1.3, 0.5)
	flare(c, 0.0, SHARDS * EVERY, STAR, ICE, func(k): return from, func(k): return 1.4, func(k): return fade(k, 0.05, 0.3))
	for i in range(SHARDS):
		var start: float = i * EVERY
		var to := Vector3(rand(-0.9, 0.9), rand(0.6, 1.4), length + rand(-0.4, 0.3))
		var o: Vector3 = from + Vector3(rand(-0.4, 0.4), rand(-0.3, 0.3), 0.0)
		var way: Vector3 = (to - o).normalized()
		prop(c, start, FLIGHT, shard_mesh, ice_block, func(k): return Transform3D(along(way, 1.0, 1.0) * Basis.from_scale(Vector3(0.16, 0.75, 0.16)), o.lerp(to, k)))
		line(c, start, FLIGHT, ICE, func(k): return o.lerp(to, maxf(k - 0.1, 0.0)), func(k): return way * 1.1, 0.08, func(k): return 0.8)
		flare(c, start + FLIGHT, 0.2, STAR, ICE, to, 1.2)
		for j in range(4):
			spark(c, start + FLIGHT, 0.35, ICE, to, FxKit.jitter(3.0) - way * 2.0, GRAVITY, 0.06, 0.03)
	var end := Vector3(0.0, 0.0, length)
	cue(c, FLIGHT, func(): world.patch(at(c, end), 1.2, 2.0, frost_color(), FxGround.FROST))
	cue(c, (SHARDS - 1) * EVERY + FLIGHT, func(): world.explosion(at(c, end + Vector3.UP), 0.9, frost_color(), FxBurst.FROST))

func glacial_comet(c: Cast, r: float) -> void:
	const FALL = 0.8
	const LONG = 2.6
	var land: Vector3 = Vector3.UP * 0.2
	var sky := Vector3(4.0, 14.0, -6.0)
	var way: Vector3 = (land - sky).normalized()
	var at_fn := func(k: float) -> Vector3: return sky.lerp(land, k * k)
	disc(c, 0.0, FALL + 0.02, TELEGRAPH, ICE, Vector3.ZERO, func(k): return r * 0.6, func(k): return 0.8, {progress = func(k): return k})
	prop(c, 0.0, FALL, shard_mesh, ice_block, func(k): return Transform3D(along(way, 1.0, 1.0) * Basis.from_scale(Vector3(0.9, LONG, 0.9)), at_fn.call(k) - way * LONG))
	globe(c, "energy", SHELL, 0.0, FALL, ICE, func(k): return at_fn.call(k) - way * LONG * 0.5, func(k): return 1.3, func(k): return 0.6, {gain = 1.3})
	line(c, 0.0, FALL, ICE, func(k): return at_fn.call(k) - way * 4.0, func(k): return way * 5.0, 0.9, func(k): return 1.0)
	for i in range(24):
		var s: float = (i + 0.5) / 24.0
		var p: Vector3 = at_fn.call(s * 0.95) - way * LONG * 0.5
		flare(c, s * FALL, 0.6, MOTE, ICE, func(k): return p + Vector3.DOWN * k * 0.6, func(k): return 0.25, func(k): return 1.0 - k, 1.2)
	cue(c, FALL, func(): world.explosion(at(c, land + Vector3.UP * 0.3), r, frost_color(), FxBurst.FROST))
	cue(c, FALL, func(): world.patch(at(c, Vector3.ZERO), r, 3.0, frost_color(), FxGround.FROST))
	for i in range(8):
		var out1: Vector3 = around(i * TAU / 8.0 + rand(-0.2, 0.2))
		cue(c, FALL, func(): world.spike(at(c, out1 * r * 0.45), c.root.basis * out1, rand(1.1, 1.6), FxSpike.ICE, rand(0.0, 0.08)))
	disc(c, FALL, 0.5, SHOCK, ICE, Vector3.ZERO, func(k): return r * 1.6 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.5})
	flare(c, FALL, 0.35, STAR, ICE, Vector3.UP * 0.8, 5.0)
	for i in range(14):
		var v: Vector3 = around(rand(0.0, TAU)) * rand(3.0, 6.0) + Vector3.UP * rand(5.0, 9.0)
		var spin: Vector3 = FxKit.random_direction()
		var place := func(k: float) -> Transform3D:
			var t: float = k * 0.8
			return Transform3D(Basis(spin, t * 8.0) * Basis.from_scale(Vector3(0.12, 0.35, 0.12) * (1.0 - k * 0.5)), land + v * t + Vector3.DOWN * 0.5 * GRAVITY * t * t)
		prop(c, FALL, 0.8, shard_mesh, ice_block, place)
	shine(c, Vector3.UP, r * 2.0, ICE.main, func(age): return 0.3 if age < FALL else 2.2 * maxf(0.0, 1.0 - (age - FALL) / 0.6))

func permafrost_spiral(c: Cast, r: float) -> void:
	const ARMS = 3
	const PER = 7
	disc(c, 0.0, 1.8, SWIRL, ICE, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.05, 0.3) * 0.8, {spin = 4.0})
	flare(c, 0.0, 0.3, STAR, ICE, Vector3.UP * 0.4, 2.6)
	cue(c, 0.0, func(): world.patch(at(c, Vector3.ZERO), r, 2.5, frost_color(), FxGround.FROST))
	for a in range(ARMS):
		for j in range(PER):
			var s: float = (j + 1.0) / PER
			var angle: float = a * TAU / ARMS + s * 2.2
			var spot: Vector3 = around(angle) * r * s * 0.95
			var lean: Vector3 = around(angle + 0.6)
			var delay: float = s * 0.45
			cue(c, 0.0, func(): world.spike(at(c, spot), c.root.basis * lean, 0.5 + s * 1.1, FxSpike.ICE, delay))
			disc(c, delay, 0.3, SHOCK, ICE, spot, func(k): return 0.8 * out(k), func(k): return 1.0 - k, {band = 0.2})
			for p in range(3):
				spark(c, delay, 0.4, ICE, spot + Vector3.UP * 0.2, FxKit.jitter(1.5) + Vector3.UP * 3.0, GRAVITY, 0.06, 0.03)

# ---- Storm.

func storm_lance(c: Cast, span: float) -> void:
	const CHARGE = 0.15
	const FLIGHT = 0.3
	var length: float = maxf(span, 2.0)
	var hand := Vector3(0.0, Fx.SHOT_HEIGHT, 0.5)
	var foe := Vector3(0.0, Fx.SHOT_HEIGHT, length)
	var hit_time: float = CHARGE + FLIGHT
	flare(c, 0.0, CHARGE + 0.05, STAR, STORM, func(k): return hand, func(k): return 0.5 + 1.8 * k, func(k): return 1.0)
	for i in range(4):
		bolt(c, rand(0.0, CHARGE * 0.5), CHARGE * 0.6, STORM, hand + FxKit.random_direction() * 0.7, hand, 0.06, 3, 0.15)
	fly(c, CHARGE, FLIGHT, FxShotLook.LIGHTNING_ARROW, func(k): return hand.lerp(foe, k), 1.3)
	line(c, CHARGE, FLIGHT, STORM, func(k): return hand.lerp(foe, maxf(k - 0.15, 0.0)), func(k): return Vector3.BACK * 2.0, 0.12, func(k): return 1.0)
	cue(c, hit_time, func(): world.explosion(at(c, foe), 1.2, FxTheme.of(FxElement.LIGHTNING), FxBurst.LIGHTNING))
	disc(c, hit_time, 0.35, SHOCK, STORM, FxKit.flat(foe), func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	# The bolt jumps on to three more.
	var prev: Vector3 = foe
	for i in range(3):
		var next: Vector3 = FxKit.flat(prev) + around(rand(0.0, TAU)) * rand(1.8, 2.6) + Vector3.UP
		var a: Vector3 = prev
		var b: Vector3 = next
		var when_t: float = hit_time + 0.08 * (i + 1)
		cue(c, when_t, func(): world.lightning([[at(c, a) - Vector3.UP * Fx.LINE_LIFT, at(c, b) - Vector3.UP * Fx.LINE_LIFT]], 0.18, 8, 0.6))
		flare(c, when_t, 0.2, STAR, STORM, b, 1.8)
		disc(c, when_t, 0.3, SHOCK, STORM, FxKit.flat(b), func(k): return 1.1 * out(k), func(k): return 1.0 - k, {band = 0.18})
		prev = next
	shine(c, foe, 4.0, STORM.main, func(age): return 1.8 * bump(age, hit_time, 0.4))

func tesla_coil(c: Cast, r: float) -> void:
	const LIFE = 3.0
	const FIRST = 0.4
	const EVERY = 0.32
	var orb: Vector3 = Vector3.UP * 2.4
	column(c, 0.0, LIFE, BEAM, CYAN, Vector3.ZERO, func(k): return Vector2(0.1, 2.4 * out(minf(k * LIFE / 0.25, 1.0))), func(k): return fade(k, 0.03, 0.1), {speed = 3.0, gain = 1.4})
	globe(c, "energy", ORB, 0.0, LIFE, CYAN, func(k): return orb, func(k): return 0.45 * overshoot(minf(k * LIFE / 0.3, 1.0)) * (1.0 + 0.08 * sin(k * LIFE * 20.0)), func(k): return fade(k, 0.03, 0.08), {gain = 1.6})
	globe(c, "energy", HEXES, 0.0, LIFE, CYAN, func(k): return orb, func(k): return 0.75 * out(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.08) * 0.6)
	flare(c, 0.0, LIFE, STAR, CYAN, func(k): return orb, func(k): return 1.6 + 0.3 * sin(k * LIFE * 31.0), func(k): return fade(k, 0.03, 0.08))
	disc(c, 0.0, LIFE, RUNES, CYAN, Vector3.ZERO, func(k): return r * 0.9, func(k): return fade(k, 0.03, 0.1), {progress = func(k): return minf(k * LIFE / 0.4, 1.0), gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, CYAN, Vector3.ZERO, func(k): return r * 0.9, func(k): return fade(k, 0.05, 0.1) * 0.3)
	var zaps: int = int((LIFE - FIRST - 0.2) / EVERY)
	for i in range(zaps):
		var t: float = FIRST + i * EVERY
		var spot: Vector3 = around(rand(0.0, TAU)) * rand(r * 0.4, r * 0.9)
		cue(c, t, func(): world.lightning([[at(c, orb) - Vector3.UP * Fx.LINE_LIFT, at(c, spot) - Vector3.UP * Fx.LINE_LIFT]], 0.14, 8, 0.6))
		flare(c, t, 0.2, STAR, CYAN, spot + Vector3.UP * 0.2, 1.6)
		disc(c, t, 0.3, SHOCK, CYAN, spot, func(k): return 1.0 * out(k), func(k): return 1.0 - k, {band = 0.2, gain = 1.3})
		disc(c, t, 0.8, CRACKS, CYAN, spot, func(k): return 0.6, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
		for j in range(4):
			spark(c, t, 0.35, CYAN, spot + Vector3.UP * 0.1, FxKit.jitter(2.0) + Vector3.UP * 3.0, GRAVITY, 0.05, 0.03)
	shine(c, orb, r * 1.5, CYAN.main, func(age): return 1.2 * fade(age / LIFE, 0.05, 0.1))

func eye_of_the_storm(c: Cast, r: float) -> void:
	const LIFE = 3.2
	const TURN = 1.6
	const FUNNELS = 4
	var ring: float = r * 0.8
	disc(c, 0.0, LIFE, SWIRL, STORM, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.08, 0.15) * 0.8, {spin = 5.0})
	disc(c, 0.0, LIFE, GLOW, STORM, Vector3.ZERO, func(k): return r * 0.4, func(k): return fade(k, 0.08, 0.15) * 0.5)
	for i in range(FUNNELS):
		var phase: float = i * TAU / FUNNELS
		fly(c, 0.0, LIFE, FxShotLook.STORM_TORNADO, func(k): return around(phase + k * LIFE * TURN) * ring + Vector3.UP * Fx.SHOT_HEIGHT, 0.7,
			func(k): return smoothstep(0.0, 1.0, clampf(minf(k * LIFE / 0.3, (1.0 - k) * LIFE / 0.4), 0.0, 1.0)))
	# Lightning leaps between neighbouring funnels.
	var t := 0.4
	while t < LIFE - 0.4:
		var i: int = int(t / 0.35) % FUNNELS
		var when_t: float = t
		var place := func(j: int) -> Vector3: return around(j * TAU / FUNNELS + when_t * TURN) * ring + Vector3.UP * 1.2
		var a: Vector3 = place.call(i)
		var b: Vector3 = place.call((i + 1) % FUNNELS)
		cue(c, when_t, func(): world.lightning([[at(c, a) - Vector3.UP * Fx.LINE_LIFT, at(c, b) - Vector3.UP * Fx.LINE_LIFT]], 0.14, 8, 0.5))
		t += 0.35
	for i in range(30):
		var angle: float = rand(0.0, TAU)
		var far: float = rand(0.5, r)
		var high: float = rand(0.2, 2.0)
		var at_fn := func(k: float) -> Vector3: return around(angle + k * 5.0) * far + Vector3.UP * (high + k * 0.6)
		line(c, rand(0.0, LIFE - 0.6), 0.6, STORM if i % 2 == 0 else DUST, at_fn, func(k): return heading(at_fn, k, 0.6), 0.06, func(k): return fade(k, 0.2, 0.3))

# ---- Water.

func tidal_wave(c: Cast, r: float, span: float) -> void:
	const RISE = 0.25
	const ROLL = 0.9
	const CRASH = 0.3
	# A wave rolls no further than 2.5 radii, so a bare direction doesn't send it off the screen.
	var length: float = clampf(span, 3.0, r * 2.5)
	var half: float = r * 0.75
	const LIFE = RISE + ROLL
	var front := func(t: float) -> float: return 0.6 + (length - 0.6) * smoothstep(0.0, 1.0, clampf((t - RISE * 0.5) / ROLL, 0.0, 1.0))
	var tall := func(t: float) -> float: return 2.4 * out(minf(t / RISE, 1.0)) * (1.0 - 0.6 * maxf(0.0, (t - (LIFE - CRASH)) / CRASH))
	var crash := func(t: float) -> float: return maxf(0.0, (t - (LIFE - CRASH)) / CRASH)
	wall(c, 0.0, LIFE, 1, SEA, func(k): return [Vector3(-half, 0.0, front.call(k * LIFE)), Vector3(half, 0.0, front.call(k * LIFE))], func(k): return tall.call(k * LIFE), func(k): return fade(k, 0.03, 0.05),
		{crumble = func(k): return crash.call(k * LIFE), speed = 2.5, gain = 1.6})
	wall(c, 0.0, LIFE, 0, FOAM, func(k): return [Vector3(-half, 0.0, front.call(k * LIFE) + 0.05), Vector3(half, 0.0, front.call(k * LIFE) + 0.05)], func(k): return tall.call(k * LIFE) * 0.95, func(k): return fade(k, 0.03, 0.05) * 0.45,
		{crumble = func(k): return crash.call(k * LIFE), gain = 1.2})
	wall(c, 0.0, LIFE, 1, SEA, func(k): return [Vector3(-half * 0.9, 0.0, front.call(k * LIFE) - 0.5), Vector3(half * 0.9, 0.0, front.call(k * LIFE) - 0.5)], func(k): return tall.call(k * LIFE) * 0.6, func(k): return fade(k, 0.03, 0.05) * 0.7,
		{crumble = func(k): return crash.call(k * LIFE), speed = 2.0, gain = 1.2})
	for i in range(44):
		var x: float = rand(-half, half)
		var t0: float = rand(0.1, LIFE - 0.2)
		spark(c, t0, rand(0.4, 0.6), FOAM, Vector3(x, tall.call(t0), front.call(t0)), Vector3(rand(-1.0, 1.0), rand(1.0, 3.0), rand(2.0, 4.0)), GRAVITY * 0.8, 0.08, 0.04)
	disc(c, RISE, ROLL + 1.0, GLOW, SEA, Vector3(0.0, 0.0, length * 0.5), func(k): return 1.0, func(k): return fade(k, 0.1, 0.6) * 0.5, {stretch = Vector3(half, 1.0, length * 0.5)})
	var end := Vector3(0.0, 0.0, length)
	cue(c, LIFE - CRASH, func(): world.explosion(at(c, end + Vector3.UP * 0.5), r * 0.6, water_color(), FxBurst.DOME))
	disc(c, LIFE - CRASH, 0.5, SHOCK, FOAM, end, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	for i in range(30):
		var pos: Vector3 = end + Vector3.RIGHT * rand(-half, half)
		spark(c, LIFE - CRASH, rand(0.5, 0.8), FOAM, pos + Vector3.UP * 0.5, Vector3(rand(-2.0, 2.0), rand(4.0, 8.0), rand(0.0, 3.0)), GRAVITY, 0.08, 0.04)
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, SEA.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.2))

func geyser(c: Cast, r: float) -> void:
	const BUBBLING = 0.6
	const SPOUT = 1.4
	var reach: float = r * 0.45
	disc(c, 0.0, BUBBLING + SPOUT, GLOW, SEA, Vector3.ZERO, func(k): return reach * 1.3, func(k): return fade(k, 0.1, 0.3) * 0.8)
	disc(c, 0.0, BUBBLING, TELEGRAPH, SEA, Vector3.ZERO, func(k): return reach, func(k): return 0.8, {progress = func(k): return k})
	for i in range(18):
		var pos: Vector3 = around(rand(0.0, TAU)) * reach * sqrt(rand(0.0, 1.0))
		var size: float = rand(0.2, 0.35)
		flare(c, rand(0.0, BUBBLING - 0.2), 0.3, MOTE, FOAM, func(k): return pos + Vector3.UP * (0.1 + 0.4 * k), func(k): return size * (1.0 + k), func(k): return 1.0 - k, 1.2)
	column(c, BUBBLING, SPOUT, SPIRAL, SEA, Vector3.ZERO, func(k): return Vector2(reach * (0.8 + 0.2 * k), 5.5 * out(minf(k * SPOUT / 0.15, 1.0)) * (1.0 - 0.7 * maxf(0.0, (k - 0.7) / 0.3))),
		func(k): return fade(k, 0.0, 0.3), {twist = 1.5, speed = 4.0, gain = 1.5})
	column(c, BUBBLING, SPOUT, LIGHT, FOAM, Vector3.ZERO, func(k): return Vector2(reach * 0.55, 6.2 * out(minf(k * SPOUT / 0.15, 1.0)) * (1.0 - 0.7 * maxf(0.0, (k - 0.7) / 0.3))),
		func(k): return fade(k, 0.0, 0.3) * 0.7, {speed = 3.0, gain = 1.6})
	cue(c, BUBBLING, func(): world.explosion(at(c, Vector3.UP * 0.4), reach * 1.2, water_color(), FxBurst.DOME))
	disc(c, BUBBLING, 0.45, SHOCK, FOAM, Vector3.ZERO, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	for i in range(3):
		disc(c, BUBBLING + 0.3 + i * 0.35, 0.5, SHOCK, SEA, Vector3.ZERO, func(k): return reach * 2.2 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.12})
	for i in range(56):
		var t: float = rand(BUBBLING, BUBBLING + SPOUT - 0.4)
		var from: Vector3 = Vector3.UP * rand(2.5, 5.5)
		var v: Vector3 = around(rand(0.0, TAU)) * rand(1.5, 4.0) + Vector3.UP * rand(1.0, 4.0)
		spark(c, t, rand(0.6, 0.9), FOAM if i % 2 == 0 else SEA, from, v, GRAVITY, 0.08, 0.04)
	shine(c, Vector3.UP * 2.0, r * 1.4, SEA.main, func(age): return 0.4 if age < BUBBLING else 1.4 * fade((age - BUBBLING) / SPOUT, 0.0, 0.3))

func whirlpool(c: Cast, r: float) -> void:
	const LIFE = 3.0
	disc(c, 0.0, LIFE, SWIRL, SEA, Vector3.ZERO, func(k): return r, func(k): return fade(k, 0.08, 0.15) * 0.95, {spin = 5.0, gain = 1.3})
	disc(c, 0.0, LIFE, SWIRL, FOAM, Vector3.ZERO, func(k): return r * 0.45, func(k): return fade(k, 0.08, 0.15) * 0.8, {spin = 9.0, gain = 1.3})
	disc(c, 0.0, LIFE, GLOW, SEA, Vector3.ZERO, func(k): return r * 0.3, func(k): return fade(k, 0.08, 0.15) * 0.7)
	for i in range(6):
		disc(c, i * 0.42, 0.9, SHOCK, FOAM, Vector3.ZERO, func(k): return r * (1.0 - out(k) * 0.85), func(k): return fade(k, 0.2, 0.3) * 0.8, {band = 0.1})
	for i in range(56):
		var angle: float = rand(0.0, TAU)
		var turn: float = rand(5.0, 7.0)
		var at_fn := func(k: float) -> Vector3: return around(angle + k * turn) * r * (1.0 - k * 0.9) + Vector3.UP * (0.15 - 0.1 * k)
		line(c, rand(0.0, LIFE - 0.9), 0.9, SEA if i % 3 == 0 else FOAM, at_fn, func(k): return heading(at_fn, k, 0.5), 0.06, func(k): return fade(k, 0.2, 0.2))
	for i in range(12):
		var angle: float = rand(0.0, TAU)
		var at_fn := func(k: float) -> Vector3: return around(angle + k * 5.0) * r * (0.9 - 0.8 * k) + Vector3.UP * (0.2 - 0.15 * k)
		flare(c, rand(0.0, LIFE - 1.0), 1.0, MOTE, FOAM, at_fn, func(k): return 0.25, func(k): return fade(k, 0.2, 0.2), 1.2)

func bubble_prison(c: Cast) -> void:
	const FORM = 0.15
	const POP = 2.2
	var centre: Vector3 = Vector3.UP * 1.1
	var wobble := func(k: float) -> Vector3: return centre + Vector3.UP * 0.08 * sin(k * POP * 5.0)
	globe(c, "energy", SHELL, 0.0, POP, FOAM, wobble, func(k): return 1.3 * overshoot(minf(k * POP / FORM, 1.0)) * (1.0 + 0.04 * sin(k * POP * 9.0)), func(k): return 1.0, {gain = 1.4})
	globe(c, "energy", ORB, 0.0, POP, SEA, wobble, func(k): return 1.22 * out(minf(k * POP / FORM, 1.0)), func(k): return 0.35, {gain = 0.8})
	flare(c, 0.0, POP, MOTE, FOAM, func(k): return wobble.call(k) + Vector3(-0.45, 0.5, 0.6), func(k): return 0.45, func(k): return fade(k, 0.1, 0.02) * 0.8, 1.5)
	disc(c, 0.0, POP, GLOW, SEA, Vector3.ZERO, func(k): return 1.5, func(k): return fade(k, 0.05, 0.05) * 0.6)
	disc(c, 0.0, 0.35, SHOCK, FOAM, Vector3.ZERO, func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.16})
	for i in range(26):
		var pos: Vector3 = centre + Vector3(rand(-0.7, 0.7), rand(-0.9, 0.2), rand(-0.7, 0.7))
		flare(c, rand(0.0, POP - 0.6), 0.6, MOTE, FOAM, func(k): return pos + Vector3.UP * k * 0.8, func(k): return 0.14, func(k): return fade(k, 0.2, 0.3), 1.3)
	flare(c, POP, 0.3, STAR, FOAM, centre, 3.6)
	disc(c, POP, 0.4, SHOCK, FOAM, Vector3.ZERO, func(k): return 2.4 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	cue(c, POP, func(): world.explosion(at(c, centre), 1.2, water_color(), FxBurst.DOME))
	for i in range(40):
		var way: Vector3 = FxKit.random_direction()
		spark(c, POP, rand(0.4, 0.7), FOAM if i % 2 == 0 else SEA, centre + way * 1.3, way * rand(3.0, 6.0) + Vector3.UP * 2.0, GRAVITY, 0.07, 0.04)

# ---- Nature.

func petal_storm(c: Cast, r: float) -> void:
	const SWIRL1 = 1.6
	const BURST = 0.5
	const LIFE = SWIRL1 + BURST
	disc(c, 0.0, LIFE, RUNES, PETAL, Vector3.ZERO, func(k): return r * 0.8, func(k): return fade(k, 0.05, 0.2), {progress = func(k): return minf(k * 3.0, 1.0), gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, PETAL, Vector3.ZERO, func(k): return r * 0.8, func(k): return fade(k, 0.1, 0.2) * 0.4)
	for i in range(80):
		var a0: float = rand(0.0, TAU)
		var rad: float = rand(0.4, r * 0.8)
		var h0: float = rand(0.1, 0.6)
		var rise: float = rand(1.2, 2.8)
		var spin: float = rand(2.5, 4.0)
		var tone: Tone = ROSE if i % 4 == 0 else (FEY if i % 4 == 1 else PETAL)
		var swirl := func(t: float) -> Vector3: return around(a0 + t * spin) * rad * (1.0 - 0.3 * t / SWIRL1) + Vector3.UP * (h0 + rise * t / SWIRL1)
		var last: Vector3 = swirl.call(SWIRL1)
		var outward: Vector3 = (FxKit.flat(last).normalized() * rand(2.5, 4.0) + Vector3.UP * rand(0.0, 1.2))
		var at_fn := func(k: float) -> Vector3:
			var t: float = k * LIFE
			return swirl.call(t) if t < SWIRL1 else last + outward * out((t - SWIRL1) / BURST)
		flare(c, 0.0, LIFE, MOTE, tone, at_fn, func(k): return 0.2, func(k): return fade(k, 0.1, 0.2), 1.4)
		if i % 3 == 0:
			line(c, 0.0, LIFE, tone, at_fn, func(k): return heading(at_fn, k, 0.35), 0.07, func(k): return fade(k, 0.1, 0.2))
	flare(c, SWIRL1, 0.35, STAR, ROSE, Vector3.UP * 1.5, 3.6)
	disc(c, SWIRL1, 0.45, SHOCK, PETAL, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	cue(c, SWIRL1, func(): world.explosion(at(c, Vector3.UP * 1.0), r * 0.5, PETAL.main, FxBurst.DOME))
	shine(c, Vector3.UP, r * 1.4, PETAL.main, func(age): return 0.3 + 0.5 * age / SWIRL1 if age < SWIRL1 else 1.8 * maxf(0.0, 1.0 - (age - SWIRL1) / 0.5))

func creeping_roots(c: Cast, r: float) -> void:
	const CREEP = 0.6
	const HOLD = 1.6
	disc(c, 0.0, 0.4, SHOCK, BARK, Vector3.ZERO, func(k): return r * 0.4 * out(k), func(k): return 1.0 - k, {band = 0.2})
	for tip in spread(5, r):
		var side: Vector3 = tip.cross(Vector3.UP).normalized()
		var wiggle: float = rand(0.3, 0.6) * (-1.0 if rand(0.0, 1.0) < 0.5 else 1.0)
		var path := func(s: float) -> Vector3: return tip * s + side * wiggle * sin(s * TAU) + Vector3.UP * 0.06
		ribbon(c, 0.0, CREEP + HOLD, 0, BARK, path, func(k): return [0.0, minf(k * (CREEP + HOLD) / CREEP, 1.0)], 0.45, func(k): return fade(k, 0.0, 0.2), 1.3)
		flare(c, 0.0, CREEP, MOTE, LEAF, path, func(k): return 0.5, func(k): return 1.0, 1.4)
		# Where it reaches, the root coils up round the spot.
		column(c, CREEP, HOLD, SPIRAL, BARK, tip, func(k): return Vector2(0.45, 1.4 * out(minf(k * HOLD / 0.2, 1.0))), func(k): return fade(k, 0.0, 0.2), {twist = 3.0, speed = 1.5, gain = 1.4})
		disc(c, CREEP, HOLD, CRACKS, BARK, tip, func(k): return 0.8, func(k): return fade(k, 0.02, 0.3), {progress = func(k): return minf(k * 5.0, 1.0)})
		flare(c, CREEP, 0.25, STAR, LEAF, tip + Vector3.UP * 0.4, 1.8)
		for j in range(6):
			spark(c, CREEP, rand(0.5, 0.8), LEAF, tip + Vector3.UP * 0.3, FxKit.jitter(2.0) + Vector3.UP * 3.0, GRAVITY * 0.5, 0.08, 0.04)

func thorn_volley(c: Cast, r: float) -> void:
	const THORNS = 26
	const FLIGHT = 0.7
	const STUCK = 0.8
	var from := Vector3(0.0, 1.6, 0.3)
	var centre := Vector3(0.0, 0.0, r * 0.9)
	disc(c, 0.0, FLIGHT + 0.1, TELEGRAPH, LEAF, centre, func(k): return r * 0.6, func(k): return 0.6, {progress = func(k): return k})
	flare(c, 0.0, 0.25, STAR, LEAF, from, 2.0)
	for i in range(THORNS):
		var start: float = rand(0.0, 0.25)
		var spot: Vector3 = centre + around(rand(0.0, TAU)) * r * 0.6 * sqrt(rand(0.0, 1.0))
		var v: Vector3 = (spot - from) / FLIGHT + Vector3.UP * 0.5 * GRAVITY * FLIGHT
		var at_fn := func(k: float) -> Vector3: return from + v * k * FLIGHT + Vector3.DOWN * 0.5 * GRAVITY * k * k * FLIGHT * FLIGHT
		var tone: Tone = HIVE if i % 3 == 0 else BARK
		line(c, start, FLIGHT, tone, at_fn, func(k): return heading(at_fn, k, 1.1), 0.16, func(k): return 1.0)
		var dive: Vector3 = heading(at_fn, 1.0, 0.7)
		line(c, start + FLIGHT, STUCK, tone, func(k): return spot - dive * 0.3, func(k): return dive, 0.1, func(k): return 1.0 - k * k)
		disc(c, start + FLIGHT, 0.3, SHOCK, LEAF, spot, func(k): return 0.6 * out(k), func(k): return 1.0 - k, {band = 0.2})
		for j in range(3):
			spark(c, start + FLIGHT, 0.35, LEAF, spot + Vector3.UP * 0.1, FxKit.jitter(2.0) + Vector3.UP * 2.5, GRAVITY, 0.06, 0.03)
	cue(c, FLIGHT, func(): world.patch(at(c, centre), r * 0.6, 1.5, LEAF.main, FxGround.GLOW))

# ---- Arcane.

func mirror_images(c: Cast) -> void:
	const SPLIT = 0.25
	const STAND = 1.6
	const LIFE = SPLIT + STAND
	var body: Vector3 = Vector3.UP * 0.85
	flare(c, 0.0, 0.3, STAR, FEY, body, 3.0)
	disc(c, 0.0, 0.4, SHOCK, FEY, Vector3.ZERO, func(k): return 2.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	for angle in [-2.3, -0.8, 0.8, 2.3]:
		var spot: Vector3 = around(angle) * 1.7 + body
		var at_fn := func(k: float) -> Vector3: return body.lerp(spot, out(minf(k * LIFE / SPLIT, 1.0)))
		var alpha_fn := func(k: float) -> float:
			var t: float = k * LIFE
			return (0.9 if t < SPLIT else 0.75 + 0.15 * sin(t * 14.0 + angle)) * fade(k, 0.0, 0.08)
		globe(c, "energy", SHELL, 0.0, LIFE, FEY, at_fn, func(k): return 1.0, alpha_fn, {mesh = _ghost, gain = 1.2})
		for j in range(4):
			var off := Vector3(rand(-0.25, 0.25), rand(-0.6, 0.6), rand(-0.25, 0.25))
			line(c, 0.0, SPLIT + 0.1, FEY, func(k): return at_fn.call(k * (SPLIT + 0.1) / LIFE) + off, func(k): return (body - spot).normalized() * 1.2 * (1.0 - k), 0.04, func(k): return 1.0 - k)
		disc(c, SPLIT, STAND, GLOW, FEY, FxKit.flat(spot), func(k): return 0.7, func(k): return fade(k, 0.1, 0.1) * 0.6)
		flare(c, LIFE, 0.25, STAR, FEY, spot, 1.8)
		for j in range(10):
			spark(c, LIFE, rand(0.3, 0.5), FEY, spot + Vector3(rand(-0.3, 0.3), rand(-0.7, 0.7), rand(-0.3, 0.3)), FxKit.jitter(3.0) + Vector3.UP, GRAVITY * 0.5, 0.05, 0.03)

func astral_sigils(c: Cast, r: float) -> void:
	const FIRE1 = 0.55
	const BEAM1 = 0.35
	var target := Vector3(0.0, 0.3, r * 1.2)
	var upright := Basis(Vector3.RIGHT, PI / 2.0)
	var sigils := [Vector3(-1.7, 2.0, -0.4), Vector3(0.0, 2.9, -0.7), Vector3(1.7, 2.0, -0.4)]
	for i in range(sigils.size()):
		var s: Vector3 = sigils[i]
		var delay: float = i * 0.06
		var life: float = FIRE1 + BEAM1 + 0.2 - delay
		disc(c, delay, life, RUNES, ARCANE, s, func(k): return 0.75 * overshoot(minf(k * life / 0.25, 1.0)), func(k): return fade(k, 0.05, 0.2), {progress = func(k): return minf(k * 3.0, 1.0), basis = upright, gain = 1.4})
		disc(c, delay, life, GLOW, ARCANE, s, func(k): return 0.75, func(k): return fade(k, 0.1, 0.2) * 0.5, {basis = upright})
		flare(c, FIRE1 - 0.15, 0.15 + BEAM1, STAR, ARCANE, func(k): return s, func(k): return 1.2 + 0.6 * k, func(k): return fade(k, 0.2, 0.3))
		for j in range(6):
			var from: Vector3 = s + FxKit.random_direction() * 1.2
			flare(c, delay + rand(0.0, 0.2), 0.3, MOTE, ARCANE, func(k): return from.lerp(s, k * k), func(k): return 0.2, func(k): return 1.0)
		tube(c, FIRE1, BEAM1, BEAM, ARCANE, func(k): return [s, target], func(k): return 0.16 * (1.0 - k * 0.5), func(k): return fade(k, 0.0, 0.4), {speed = 4.0, gain = 1.6})
	cue(c, FIRE1, func(): world.explosion(at(c, target), r * 0.5, ARCANE.main, FxBurst.DOME))
	disc(c, FIRE1, 0.45, SHOCK, ARCANE, FxKit.flat(target), func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	disc(c, FIRE1, 1.0, RUNES, ARCANE, FxKit.flat(target), func(k): return r * 0.5, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return 1.0, gain = 1.2})
	flare(c, FIRE1, 0.3, STAR, ARCANE, target + Vector3.UP * 0.3, 3.6)
	shine(c, target + Vector3.UP, r * 1.4, ARCANE.main, func(age): return 0.5 if age < FIRE1 else 2.0 * maxf(0.0, 1.0 - (age - FIRE1) / 0.5))

func rift_tear(c: Cast, r: float) -> void:
	const OPEN = 0.25
	const SNAP = 1.6
	var pos := Vector3(0.0, 1.6, r * 0.6)
	var upright := Basis(Vector3.RIGHT, PI / 2.0)
	disc(c, 0.0, SNAP, SWIRL, VOID, func(k): return Transform3D(upright * Basis.from_scale(Vector3(1.0 * out(minf(k * SNAP / OPEN, 1.0)) * (1.0 - maxf(0.0, (k * SNAP - SNAP + 0.1) / 0.1)), 1.0, 2.4)), pos),
		func(k): return fade(k, 0.05, 0.02), {spin = 5.0, gain = 1.4})
	disc(c, 0.0, SNAP, GLOW, ARCANE, func(k): return Transform3D(upright * Basis.from_scale(Vector3(1.5 * out(minf(k * SNAP / OPEN, 1.0)), 1.0, 2.9)), pos),
		func(k): return fade(k, 0.05, 0.02) * 0.7)
	bolt(c, 0.0, SNAP, ARCANE, pos + Vector3.DOWN * 1.5, pos + Vector3.UP * 1.5, 0.12, 8, 0.25)
	disc(c, 0.0, SNAP, GLOW, VOID, FxKit.flat(pos), func(k): return r * 0.6, func(k): return fade(k, 0.1, 0.05) * 0.7)
	for i in range(44):
		var from: Vector3 = pos + FxKit.random_direction() * rand(2.0, 3.2)
		flare(c, rand(0.0, SNAP - 0.5), 0.5, MOTE, VOID if i % 2 == 0 else ARCANE, func(k): return from.lerp(pos, k * k), func(k): return 0.25 * (1.0 - k * 0.5), func(k): return fade(k, 0.2, 0.1), 1.3)
	cue(c, SNAP, func(): world.explosion(at(c, pos), r * 0.5, ARCANE.main, FxBurst.DOME))
	flare(c, SNAP, 0.3, STAR, ARCANE, pos, 4.0)
	disc(c, SNAP, 0.45, SHOCK, ARCANE, FxKit.flat(pos), func(k): return r * 1.4 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.4})
	for i in range(24):
		spark(c, SNAP, rand(0.3, 0.6), ARCANE, pos, FxKit.random_direction() * rand(4.0, 8.0), GRAVITY * 0.5, 0.06, 0.04)
	shine(c, pos, r * 1.4, ARCANE.main, func(age): return 0.6 if age < SNAP else 2.0 * maxf(0.0, 1.0 - (age - SNAP) / 0.5))

# ---- Holy.

func benediction(c: Cast, r: float) -> void:
	const LIFE = 2.4
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(0.95, 12.0), func(k): return fade(k, 0.08, 0.25) * 0.9, {gain = 1.5, speed = -1.5})
	disc(c, 0.1, LIFE - 0.1, BAND, GOLD, func(k): return lay(Vector3.UP * 2.2, 0.42 * overshoot(minf(k * LIFE / 0.3, 1.0))), func(k): return fade(k, 0.05, 0.15), {band = 0.18, gain = 1.8})
	disc(c, 0.0, LIFE, RUNES, GOLD, Vector3.ZERO, func(k): return r * 0.6, func(k): return fade(k, 0.05, 0.2), {progress = func(k): return minf(k * 3.0, 1.0), gain = 1.2})
	for when_t in [0.2, 0.8, 1.4]:
		disc(c, when_t, 0.6, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	for i in range(30):
		var spot: Vector3 = around(rand(0.0, TAU)) * rand(0.3, 1.6) + Vector3.UP * rand(3.0, 5.0)
		var side: Vector3 = around(rand(0.0, TAU))
		var phase: float = rand(0.0, TAU)
		# A feather rocking from side to side as it drifts down.
		line(c, rand(0.0, LIFE - 1.2), 1.2, GOLD, func(k): return spot + Vector3.DOWN * k * 2.4 + side * sin(k * 9.0 + phase) * 0.35,
			func(k): return side * 0.3 * cos(k * 9.0 + phase) + Vector3.UP * 0.12, 0.09, func(k): return fade(k, 0.2, 0.3))
	for i in range(20):
		var spot: Vector3 = around(rand(0.0, TAU)) * rand(0.2, 0.9)
		flare(c, rand(0.0, LIFE - 0.8), 0.8, MOTE, GOLD, func(k): return spot + Vector3.UP * (0.2 + 2.2 * k), func(k): return 0.2, func(k): return fade(k, 0.2, 0.4))
	shine(c, Vector3.UP * 2.0, r * 1.4, GOLD.main, func(age): return 1.4 * fade(age / LIFE, 0.08, 0.25))

func seal_of_light(c: Cast, r: float) -> void:
	const RISE = 0.5
	const DRAW = 0.6
	const FLASH = 1.2
	const AFTER = 0.6
	const LIFE = FLASH + AFTER
	var corners: Array[Vector3] = []
	for i in range(6):
		corners.append(around(i * TAU / 6.0) * r * 0.8)
	disc(c, 0.0, LIFE, RUNES, GOLD, Vector3.ZERO, func(k): return r * 0.85, func(k): return fade(k, 0.05, 0.3), {progress = func(k): return minf(k * LIFE / FLASH, 1.0), gain = 1.2})
	for i in range(6):
		var p: Vector3 = corners[i]
		var delay: float = i * 0.06
		var life: float = LIFE - delay
		column(c, delay, life, LIGHT, GOLD, p, func(k): return Vector2(0.28, 3.2 * out(minf(k * life / 0.25, 1.0))), func(k): return fade(k, 0.0, 0.3), {gain = 1.5, speed = -2.0})
		flare(c, delay, 0.25, STAR, GOLD, p + Vector3.UP * 0.2, 1.6)
	# A hexagram: two triangles, drawn edge by edge.
	var triangles := [[0, 2, 4], [1, 3, 5]]
	const EDGE = DRAW / 6.0
	var n := 0
	for tri in triangles:
		for e in range(3):
			var a: Vector3 = corners[tri[e]] + Vector3.UP * 0.08
			var b: Vector3 = corners[tri[(e + 1) % 3]] + Vector3.UP * 0.08
			var start: float = RISE + n * EDGE
			n += 1
			var life: float = LIFE - start
			tube(c, start, life, BEAM, GOLD, func(k): return [a, a.lerp(b, minf(k * life / EDGE, 1.0))], func(k): return 0.07, func(k): return fade(k, 0.0, 0.25), {speed = 3.0, gain = 1.8})
	column(c, FLASH, AFTER, LIGHT, GOLD, Vector3.ZERO, func(k): return Vector2(r * 0.8, 10.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -2.0})
	disc(c, FLASH, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 1.5 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	cue(c, FLASH, func(): world.explosion(at(c, Vector3.UP * 0.4), r * 0.6, FxTheme.of(FxElement.HOLY), FxBurst.DOME))
	flare(c, FLASH, 0.3, STAR, GOLD, Vector3.UP, 4.4)
	shine(c, Vector3.UP, r * 1.8, GOLD.main, func(age): return 0.3 + 0.6 * age / FLASH if age < FLASH else 2.2 * maxf(0.0, 1.0 - (age - FLASH) / AFTER))

# ---- Shadow.

func shadow_tendrils(c: Cast, r: float) -> void:
	const LIFE = 2.0
	const TENDRILS = 7
	const SEGMENTS = 10
	var pool := Vector3(0.0, 0.0, r * 0.5)
	disc(c, 0.0, LIFE, SWIRL, VOID, pool, func(k): return r * 0.55, func(k): return fade(k, 0.08, 0.15), {spin = 3.0, gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, SHADOW, pool, func(k): return r * 0.65, func(k): return fade(k, 0.08, 0.15) * 0.6)
	for v in range(TENDRILS):
		var angle: float = v * TAU / TENDRILS + rand(-0.2, 0.2)
		var foot: Vector3 = pool + around(angle) * rand(0.2, r * 0.45)
		var lean: Vector3 = around(angle + rand(-0.5, 0.5))
		var tall: float = rand(1.8, 2.8)
		var phase: float = rand(0.0, TAU)
		var delay: float = rand(0.0, 0.3)
		var life: float = LIFE - delay
		var along1 := func(s: float, t: float) -> Vector3:
			return (foot + lean * s * 0.9 + Vector3.UP * s * tall
				+ Vector3(sin(t * 5.0 + s * 3.0 + phase), 0.0, cos(t * 4.0 + s * 2.5 + phase)) * 0.4 * s)
		var grow := func(t: float) -> float: return out(minf(t / 0.35, 1.0)) * (1.0 - maxf(0.0, (t - (life - 0.35)) / 0.35))
		for j in range(SEGMENTS):
			var s0: float = float(j) / SEGMENTS
			var s1: float = (j + 1.0) / SEGMENTS
			var width: float = 0.24 * (1.0 - s0 * 0.75)
			var mid_fn := func(k: float) -> Vector3:
				var t: float = k * life
				return (along1.call(s0 * grow.call(t), t) + along1.call(s1 * grow.call(t), t)) * 0.5
			var axis_fn := func(k: float) -> Vector3:
				var t: float = k * life
				return (along1.call(s1 * grow.call(t), t) - along1.call(s0 * grow.call(t), t)) * 1.25
			line(c, delay, life, VOID if j % 3 == 0 else SHADOW, mid_fn, axis_fn, width, func(k): return fade(k, 0.0, 0.15))
		flare(c, delay, life, MOTE, SHADOW, func(k): return along1.call(grow.call(k * life), k * life), func(k): return 0.35, func(k): return fade(k, 0.1, 0.15))
	for i in range(18):
		var spot: Vector3 = pool + around(rand(0.0, TAU)) * rand(0.0, r * 0.5)
		flare(c, rand(0.0, LIFE - 0.8), 0.8, MOTE, VOID, func(k): return spot + Vector3.UP * (0.1 + 1.5 * k), func(k): return 0.25, func(k): return fade(k, 0.2, 0.4))
	cue(c, 0.3, func(): world.patch(at(c, pool), r * 0.55, LIFE - 0.3, SHADOW.main, FxGround.MIASMA))

func soul_harvest(c: Cast, r: float) -> void:
	const SWEEP = 0.3
	const PULL = 0.9
	var chest: Vector3 = Vector3.UP * 1.2
	crescent(c, 0.0, SWEEP + 0.1, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-8.0)), Vector3.UP * 1.0), r, 300.0, DOOM, 0.3, 0.4, 1.5)
	disc(c, 0.05, 0.45, SHOCK, DOOM, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	var latest := 0.0
	for soul in spread(8, r * 0.9):
		var from: Vector3 = soul + Vector3.UP
		var delay: float = 0.15 + rand(0.0, 0.2)
		latest = maxf(latest, delay + PULL)
		var curl: float = rand(-1.5, 1.5)
		var side: Vector3 = soul.cross(Vector3.UP).normalized()
		var at_fn := func(k: float) -> Vector3: return from.lerp(chest, k * k) + side * curl * sin(k * PI) * 0.6 + Vector3.UP * sin(k * PI) * 0.5
		flare(c, delay - 0.1, 0.25, STAR, SOUL, from, 1.3)
		flare(c, delay, PULL, MOTE, SOUL, at_fn, func(k): return 0.9, func(k): return 1.0, 1.6)
		globe(c, "energy", ORB, delay, PULL, SOUL, at_fn, func(k): return 0.22, func(k): return 1.0, {gain = 1.5})
		line(c, delay, PULL, SOUL, func(k): return at_fn.call(maxf(k - 0.08, 0.0)), func(k): return heading(at_fn, k, 1.4), 0.22, func(k): return 1.0)
	flare(c, latest, 0.35, STAR, SOUL, chest, 3.0)
	column(c, latest - 0.1, 0.7, SPIRAL, SOUL, Vector3.ZERO, func(k): return Vector2(0.9, 2.4 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k, {twist = 2.0, speed = 3.0, gain = 1.4})
	disc(c, latest, 0.45, SHOCK, SOUL, Vector3.ZERO, func(k): return 2.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	shine(c, chest, r * 1.4, SOUL.main, func(age): return 0.6 if age < latest else 1.8 * maxf(0.0, 1.0 - (age - latest) / 0.5))


# ======== The Fable set (was FxSkillsFable.cs) ========
# The sixth set's last third: the small lives of the woods, the arcane at play (cards, chess,
# masks, music, mazes, stained glass) and the light of heaven in crosses, crowns and windows.

## Stained glass: rose through gold to blue, for a window that should not be one colour.
static var GLASS: Tone = Tone.new(Color(1.0, 0.35, 0.55), Color(1.0, 0.9, 0.4), Color(0.15, 0.35, 1.0))


func fable(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.DAISY_CHAIN:
			daisy_chain(c, r)
		FxSkill.PAW_PRINTS:
			paw_prints(c, r)
		FxSkill.OWL_WATCH:
			owl_watch(c, r)
		FxSkill.THORN_MAZE:
			thorn_maze(c, r)
		FxSkill.MAPLE_GUST:
			maple_gust(c, r)
		FxSkill.SPORE_CLOUD:
			spore_cloud(c, r)
		FxSkill.WIDOWS_WEB:
			widows_web(c, r)
		FxSkill.BEE_SWARM:
			bee_swarm(c, r)
		FxSkill.FERN_UNFURL:
			fern_unfurl(c, r)
		FxSkill.CARD_TRICK:
			card_trick(c, r)
		FxSkill.ROYAL_FLUSH:
			royal_flush(c, r)
		FxSkill.HOURGLASS_TURN:
			hourglass_turn(c, r)
		FxSkill.CRESCENDO:
			crescendo(c, r)
		FxSkill.LULLABY:
			lullaby(c, r)
		FxSkill.POWER_CHORD:
			power_chord(c, r)
		FxSkill.CHESS_GAMBIT:
			chess_gambit(c, r)
		FxSkill.MASKED_REVEL:
			masked_revel(c, r)
		FxSkill.COMPASS_ROSE:
			compass_rose(c, r)
		FxSkill.LABYRINTH:
			labyrinth(c, r)
		FxSkill.STAINED_GLASS:
			stained_glass(c, r)
		FxSkill.TRIQUETRA:
			triquetra(c, r)
		FxSkill.ARCANE_WHORL:
			arcane_whorl(c, r)
		FxSkill.STAR_CROWN:
			star_crown(c, r)
		FxSkill.FORTUNE_WHEEL:
			fortune_wheel(c, r)
		FxSkill.HOLY_CROSS:
			holy_cross(c, r)
		FxSkill.CROWN_OF_LIGHT:
			crown_of_light(c, r)
		FxSkill.ROSE_WINDOW:
			rose_window(c, r)
		FxSkill.ANGEL_CHOIR:
			angel_choir(c, r)
		FxSkill.SACRED_SHIELD:
			sacred_shield(c, r)
		FxSkill.PILGRIM_STAR:
			pilgrim_star(c, r)
		FxSkill.BLESSED_RAIN:
			blessed_rain(c, r)
		FxSkill.AUREOLE:
			aureole(c, r)
		_:
			hallowed_cross(c, r)


# ---- The woods.

func daisy_chain(c: Cast, r: float) -> void:
	const FLOWERS := 12
	const DRAW := 1.0
	const LIFE := 3.0
	var ring := r * 0.75
	mark(c, 0.0, LIFE, LOTUS, LEAF, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.2), {count = 6.0, spin = 2.0, gain = 1.2})
	var petals: Array[Tone] = [PEARL, HONEY, PETAL, PEARL]
	for i in FLOWERS:
		var a0 := i * TAU / FLOWERS
		var a1 := (i + 1) * TAU / FLOWERS
		var start := i * DRAW / FLOWERS
		var life := LIFE - start
		var bob := float(i)
		var at_fn := func(k): return around(a0 + k * life * 0.35) * ring + Vector3.UP * (0.7 + 0.12 * sin(k * life * 3.0 + bob))
		var next := func(k): return around(a1 + k * life * 0.35) * ring + Vector3.UP * (0.7 + 0.12 * sin(k * life * 3.0 + bob + 1.0))
		glyph(c, start, life, DAISY, petals[i % petals.size()], at_fn, func(k): return 0.95 * overshoot(minf(k * life / 0.25, 1.0)), func(k): return fade(k, 0.02, 0.12), {gain = 1.8})
		tube(c, start + 0.1, life - 0.1, BEAM, LEAF, func(k): return [at_fn.call(k), at_fn.call(k).lerp(next.call(k), minf(k * (life - 0.1) / (DRAW / FLOWERS), 1.0))], func(_k): return 0.03, func(k): return fade(k, 0.0, 0.15), {speed = 1.5, gain = 1.5})
		glyph_pop(c, start, 0.3, GLINT, HONEY, at_fn.call(0.0), 1.0, 1.6)
	drift(c, 26, DRAW, LIFE - 1.2, 1.2, LEAFLET, [PEARL, PETAL, HONEY], func(): return around(rand(0.0, TAU)) * ring + Vector3.UP * rand(0.5, 1.0), func(): return Vector3(rand(-0.4, 0.4), rand(0.3, 1.0), rand(-0.4, 0.4)), 0.28, {sway = 0.4, slim = 0.5})
	disc(c, DRAW, 0.5, SHOCK, LEAF, Vector3.ZERO, func(k): return r * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1})
	twinkle(c, 24, 0.2, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.3, 1.6), 0.45)
	shine(c, Vector3.UP, r * 1.2, LEAF.main, func(age): return 0.8 * fade(age / LIFE, 0.1, 0.2))


func paw_prints(c: Cast, r: float) -> void:
	const STEPS := 9
	const RUN := 0.9
	var reach := r * 1.7
	var path := func(s): return Vector3(0.5 * sin(s * 6.0), 0.0, 0.5 + (reach - 0.5) * s)
	# Something unseen runs ahead: only its prints and a glow show.
	for i in STEPS:
		var s := (i + 0.5) / STEPS
		var side := 0.3 if i % 2 == 0 else -0.3
		var pad: Vector3 = path.call(s) + Vector3.RIGHT * side
		var when_t := s * RUN
		disc(c, when_t, 1.2, GLOW, HONEY, pad, func(_k): return 0.26, func(k): return fade(k, 0.03, 0.5), {gain = 1.7})
		for toe in 4:
			var off: Vector3 = around((toe - 1.5) * 0.42) * 0.36
			disc(c, when_t, 1.2, GLOW, GOLD, pad + off, func(_k): return 0.11, func(k): return fade(k, 0.03, 0.5), {gain = 1.8})
		mark(c, when_t, 0.5, RIPPLES, HONEY, pad, func(k): return 0.3 + 0.7 * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0})
		for _j in 3:
			spark(c, when_t, 0.35, LEAF, pad + Vector3.UP * 0.1, FxKit.jitter(1.5) + Vector3.UP * 2.5, GRAVITY, 0.05, 0.03)
	var beast := func(k): return path.call(k) + Vector3.UP * (0.7 + 0.25 * absf(sin(k * STEPS * PI)))
	flare(c, 0.0, RUN, MOTE, HONEY, beast, func(_k): return 1.8, func(k): return fade(k, 0.1, 0.1) * 0.7)
	trail(c, 0.0, RUN, HONEY, beast, 0.8, {tail = 0.3, gain = 1.3})
	glyph(c, 0.0, RUN, EYE, GOLD, func(k): return beast.call(k) + Vector3(0.0, 0.25, 0.3), func(_k): return 0.6, func(k): return fade(k, 0.1, 0.1), {up = func(_k): return Vector3.UP, gain = 1.8})
	var end: Vector3 = path.call(1.0) + Vector3.UP * 0.9
	glyph_pop(c, RUN - 0.05, 0.45, CLAW, HONEY, end, 2.6, 2.0)
	glyph(c, RUN + 0.03, 0.4, CLAW, GOLD, func(_k): return end, func(k): return 2.0 + 0.6 * k, func(k): return 1.0 - k, {up = func(_k): return Vector3(0.6, 1.0, 0.0), gain = 1.6})
	hit(c, RUN, HONEY, end, r * 0.6)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, HONEY.main, func(age): return 0.9 + 1.4 * bump(age, RUN, 0.5))


func owl_watch(c: Cast, r: float) -> void:
	const OPEN := 0.4
	const LIFE := 3.0
	var perch := Vector3(0.0, 3.2, -0.4)
	mark(c, 0.0, LIFE, RETICLE, HONEY, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.2), {count = 12.0, spin = 0.8, gain = 1.2})
	# Two great eyes open in the dark above, and turn together.
	var peer := func(k): return 0.5 * sin(k * LIFE * 1.6)
	for side in [-1.0, 1.0]:
		glyph(c, 0.0, LIFE, EYE, HONEY, func(k): return perch + Vector3(side * 0.75 + 0.2 * peer.call(k), 0.0, 0.0), func(k): return 1.5 * overshoot(minf(k * LIFE / OPEN, 1.0)), func(k): return fade(k, 0.03, 0.1) * (0.1 if absf(fmod(k * LIFE, 1.4) - 1.3) < 0.06 else 1.0),
			{up = func(_k): return Vector3(-side * 0.25, 1.0, 0.0), gain = 1.9})
		flare(c, 0.0, LIFE, MOTE, HONEY, func(_k): return perch + Vector3.RIGHT * side * 0.75, func(_k): return 1.8, func(k): return fade(k, 0.05, 0.1) * 0.5, 1.0)
	# Its gaze: a patch of pale light that sweeps the ground.
	var gaze := func(k): return Vector3(r * 0.7 * peer.call(k) * 2.0, 0.0, r * (0.25 + 0.35 * sin(k * LIFE * 2.3)))
	tube(c, OPEN, LIFE - OPEN, LIGHT, HONEY, func(k): return [perch + Vector3.DOWN * 0.3, gaze.call(k)], func(_k): return 0.55, func(k): return fade(k, 0.05, 0.12) * 0.35, {speed = 1.0})
	disc_placed(c, OPEN, LIFE - OPEN, GLOW, HONEY, func(k): return lay(gaze.call(k), 1.2), func(k): return fade(k, 0.05, 0.12) * 0.9, {gain = 1.4})
	mark_placed(c, OPEN, LIFE - OPEN, RETICLE, GOLD, func(k): return lay(gaze.call(k), 0.9, Basis(Vector3.UP, k * 8.0)), func(k): return fade(k, 0.05, 0.12), {progress = func(_k): return 1.0, count = 6.0, gain = 1.3})
	drift(c, 14, 0.2, LIFE - 1.4, 1.4, PLUME, [BARK, HONEY, PEARL], func(): return perch + Vector3(rand(-1.5, 1.5), rand(-0.3, 0.6), 0.0), func(): return Vector3(0.0, rand(-1.6, -1.0), 0.3), 0.45, {sway = 0.4, slim = 0.42})
	shine(c, Vector3.UP, r * 1.2, HONEY.main, func(age): return 0.7 * fade(age / LIFE, 0.06, 0.12))


func thorn_maze(c: Cast, r: float) -> void:
	const GROW := 0.6
	const LIFE := 3.0
	mark(c, 0.0, LIFE, MAZE, LEAF, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.2), {progress = func(k): return minf(k * LIFE / GROW, 1.0), spin = 0.0, gain = 1.5})
	# Briars stand up along the rings.
	for ring in range(1, 5):
		var far := r * ring / 5.2 * 1.2
		var count := 6 + ring * 5
		for i in count:
			if rand(0.0, 1.0) < 0.25:
				continue
			var angle: float = i * TAU / count + rand(-0.05, 0.05)
			var foot: Vector3 = around(angle) * far
			var lean: Vector3 = (Vector3.UP + around(angle + rand(-1.5, 1.5)) * 0.5).normalized()
			var tall: float = rand(0.5, 1.1)
			var start: float = GROW * ring / 4.0 + rand(0.0, 0.15)
			var life := LIFE - start
			var up := func(k): return out(minf(k * life / 0.15, 1.0)) * (1.0 - clampf((k * life - life + 0.3) / 0.3, 0.0, 1.0))
			line(c, start, life, BARK, func(k): return foot + lean * tall * 0.5 * up.call(k), func(k): return lean * tall * up.call(k), 0.2, func(k): return fade(k, 0.0, 0.08))
			if i % 4 == 0:
				glyph(c, start + 0.2, life - 0.5, DAISY, CRIMSON if i % 8 == 0 else ROSE, func(_k): return foot + lean * tall, func(k): return 0.45 * overshoot(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.03, 0.15), {gain = 1.7})
		disc(c, GROW * ring / 4.0, 0.4, SHOCK, LEAF, Vector3.ZERO, func(k): return far * 1.15 * out(k), func(k): return (1.0 - k) * 0.6, {band = 0.06})
	drift(c, 20, GROW, LIFE - 1.2, 1.2, LEAFLET, [ROSE, CRIMSON], func(): return within(Vector3.ZERO, r * 0.9, 0.6, 1.2), func(): return Vector3(rand(-0.4, 0.4), rand(-0.6, 0.4), rand(-0.4, 0.4)), 0.26, {sway = 0.4, slim = 0.55})
	cue(c, GROW, func(): world.patch(at(c, Vector3.ZERO), r * 0.9, LIFE - GROW, LEAF.main, FxGround.GLOW))
	shine(c, Vector3.UP, r * 1.3, LEAF.main, func(age): return 0.8 * fade(age / LIFE, 0.1, 0.15))


func maple_gust(c: Cast, r: float) -> void:
	const LIFE := 1.6
	var reach := r * 1.8
	var half := r * 0.7
	var autumn: Array[Tone] = [EMBER, GOLD, CRIMSON, HONEY, SUN]
	for i in 70:
		var x: float = rand(-half, half)
		var high: float = rand(0.3, 2.4)
		var start: float = rand(0.0, 0.7)
		var life: float = rand(0.6, 0.9)
		var swirl: float = rand(0.0, TAU)
		var size: float = rand(0.35, 0.6)
		var spin: float = rand(4.0, 10.0) * (1.0 if i % 2 == 0 else -1.0)
		var at_fn := func(k): return Vector3(x * (0.3 + 0.7 * k) + 0.4 * sin(k * 8.0 + swirl), high + 0.4 * cos(k * 7.0 + swirl), 0.4 + (reach - 0.4) * k)
		glyph(c, start, life, LEAFLET, autumn[i % autumn.size()], at_fn, func(_k): return size, func(k): return fade(k, 0.1, 0.25), {up = func(k): return Vector3(sin(swirl + k * spin), cos(swirl + k * spin), 0.3), gain = 1.7, slim = 0.75})
	for i in 40:
		var x: float = rand(-half, half)
		var high: float = rand(0.2, 2.4)
		line(c, rand(0.0, LIFE - 0.4), 0.4, PEARL if i % 3 == 0 else WIND, func(k): return Vector3(x * (0.4 + 0.6 * k), high, 0.4 + (reach - 0.4) * k), func(_k): return Vector3.BACK * 1.6, 0.05, func(k): return fade(k, 0.2, 0.4) * 0.8)
	flare_flash(c, 0.0, 0.3, STAR, HONEY, Vector3(0.0, 1.1, 0.4), 2.0)
	disc(c, 0.0, 0.4, SHOCK, WIND, Vector3.ZERO, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.12})
	disc(c, 0.7, 0.5, SHOCK, HONEY, Vector3(0.0, 0.0, reach), func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.2})
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, HONEY.main, func(age): return 0.9 * fade(age / LIFE, 0.1, 0.3))


func spore_cloud(c: Cast, r: float) -> void:
	const PUFF1 := 0.3
	const LIFE := 3.2
	disc(c, 0.0, PUFF1, TELEGRAPH, TOXIC, Vector3.ZERO, func(_k): return r * 0.9, func(_k): return 0.6, {progress = func(k): return k})
	cue(c, PUFF1, func(): world.patch(at(c, Vector3.ZERO), r * 0.9, LIFE - PUFF1, FxTheme.of(FxElement.POISON), FxGround.POISON))
	mark(c, PUFF1, LIFE - PUFF1, COMB, HIVE, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.25) * 0.7, {count = 12.0, spin = 0.6})
	# Puffballs go off round the ring, each throwing up a cloud.
	for i in 7:
		var foot: Vector3 = Vector3.ZERO if i == 0 else around(i * TAU / 6.0) * r * 0.6
		var when_t := PUFF1 + i * 0.12
		globe(c, "energy", ORB, 0.0, when_t, HIVE, func(_k): return foot + Vector3.UP * 0.3, func(k): return 0.3 * overshoot(minf(k * 4.0, 1.0)) * (1.0 + 0.3 * k * k), func(_k): return 1.0, {gain = 1.4})
		disc(c, when_t, 0.4, SHOCK, TOXIC, foot, func(k): return 1.5 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.2})
		for j in 5:
			var way: Vector3 = around(rand(0.0, TAU)) * rand(0.2, 1.2)
			var high: float = rand(0.6, 2.0)
			var size: float = rand(1.4, 2.2)
			var life: float = rand(1.6, 2.4)
			glyph(c, when_t, life, PUFF, TOXIC if j % 2 == 0 else HIVE, func(k): return foot + way * out(k) + Vector3.UP * (0.3 + high * out(k)), func(k): return size * (0.5 + 0.6 * out(k)), func(k): return fade(k, 0.1, 0.5) * 0.6, {gain = 0.85})
	drift(c, 70, PUFF1, LIFE - 1.3, 1.3, GLINT, [TOXIC, HONEY, VERDANT], func(): return within(Vector3.ZERO, r * 0.9, 0.2, 2.0), func(): return Vector3(rand(-0.3, 0.3), rand(0.1, 0.6), rand(-0.3, 0.3)), 0.3, {sway = 0.4, tumble = false, gain = 1.5})
	shine(c, Vector3.UP, r * 1.3, TOXIC.main, func(age): return 0.8 * fade(age / LIFE, 0.1, 0.2))


func widows_web(c: Cast, r: float) -> void:
	const SPIN1 := 0.7
	const HANG := 1.6
	const BITE := SPIN1 + HANG
	mark(c, 0.0, BITE + 0.8, COBWEB, PEARL, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.03, 0.25), {progress = func(k): return minf(k * (BITE + 0.8) / SPIN1, 1.0), count = 10.0, gain = 1.6})
	disc(c, 0.0, BITE + 0.8, GLOW, SHADOW, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.3)
	# Dew on the threads.
	twinkle(c, 50, SPIN1 * 0.5, BITE, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.05, 0.15), 0.4, 0.6)
	# Anchor threads run up and away from the rim.
	for i in 5:
		var foot: Vector3 = around(i * TAU / 5.0 + 0.3) * r * 0.95
		var top := foot * 1.5 + Vector3.UP * 5.0
		line(c, i * 0.08, BITE + 0.5, PEARL, func(_k): return (foot + top) * 0.5, func(k): return (top - foot) * out(minf(k * 5.0, 1.0)), 0.02, func(k): return fade(k, 0.0, 0.2) * 0.7)
	# The spider lets herself down on a line, waits, and strikes.
	var high := Vector3.UP * 5.0
	var body := func(k: float) -> Vector3:
		var t := k * BITE
		if t < SPIN1 + 0.6:
			return high.lerp(Vector3.UP * 1.6, smoothstep(0.0, 1.0, clampf((t - SPIN1 * 0.5) / 0.9, 0.0, 1.0))) + Vector3.UP * 0.08 * sin(t * 5.0)
		if t < BITE - 0.12:
			return Vector3.UP * (1.6 + 0.08 * sin(t * 5.0))
		return Vector3.UP * lerpf(1.6, 0.3, (t - BITE + 0.12) / 0.12)
	line(c, SPIN1 * 0.5, BITE - SPIN1 * 0.5, PEARL, func(k): return (body.call((SPIN1 * 0.5 + k * (BITE - SPIN1 * 0.5)) / BITE) + Vector3.UP * 6.0) * 0.5, func(k): return Vector3.UP * (6.0 - body.call((SPIN1 * 0.5 + k * (BITE - SPIN1 * 0.5)) / BITE).y), 0.02, func(_k): return 0.8)
	globe(c, "void", 0, SPIN1 * 0.5, BITE - SPIN1 * 0.5, VOID, func(k): return body.call((SPIN1 * 0.5 + k * (BITE - SPIN1 * 0.5)) / BITE), func(_k): return 0.34, func(_k): return 1.0)
	glyph(c, SPIN1 * 0.5, BITE - SPIN1 * 0.5, SANDGLASS, CRIMSON, func(k): return body.call((SPIN1 * 0.5 + k * (BITE - SPIN1 * 0.5)) / BITE) + Vector3.BACK * 0.36, func(_k): return 0.3, func(_k): return 1.0, {gain = 1.9})
	for leg in 8:
		var side := 1.0 if leg < 4 else -1.0
		var lift := (leg % 4 - 1.5) * 0.22
		line(c, SPIN1 * 0.5, BITE - SPIN1 * 0.5, SHADOW, func(k): return body.call((SPIN1 * 0.5 + k * (BITE - SPIN1 * 0.5)) / BITE) + Vector3(side * 0.4, lift, 0.0), func(_k): return Vector3(side * 0.6, lift * 1.2 - 0.15, 0.0), 0.05, func(_k): return 1.0)
	hit(c, BITE, TOXIC, Vector3.UP * 0.3, r * 0.7)
	cue(c, BITE, func(): world.patch(at(c, Vector3.ZERO), r * 0.6, 2.0, FxTheme.of(FxElement.POISON), FxGround.POISON))
	glyph_pop(c, BITE, 0.4, CLAW, TOXIC, Vector3.UP * 0.8, 2.2, 1.9)
	mark(c, BITE, 0.6, COBWEB, TOXIC, Vector3.ZERO, func(k): return r * (1.0 + 0.15 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, count = 10.0, gain = 1.6})
	shine(c, Vector3.UP, r * 1.3, PEARL.main, func(age): return 0.5 + 1.6 * bump(age, BITE, 0.5))


func bee_swarm(c: Cast, r: float) -> void:
	const LIFE := 1.8
	var reach := r * 1.5
	var hive := Vector3(0.0, 1.2, 0.4)
	var foe := Vector3(0.0, 1.0, reach)
	mark_placed(c, 0.0, LIFE, COMB, HONEY, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 0.9 * overshoot(minf(k * LIFE / 0.25, 1.0))), hive + Vector3.FORWARD * 0.1), func(k): return fade(k, 0.03, 0.2), {count = 7.0, gain = 1.7})
	mark(c, 0.4, LIFE - 0.4, COMB, HONEY, FxKit.flat(foe), func(_k): return r * 0.55, func(k): return fade(k, 0.1, 0.3), {count = 7.0, gain = 1.2})
	for i in 40:
		var start: float = rand(0.0, 0.5)
		var life: float = LIFE - start - rand(0.0, 0.2)
		var wob := Vector3(rand(0.0, TAU), rand(0.0, TAU), rand(0.0, TAU))
		var rate := Vector3(rand(14.0, 26.0), rand(14.0, 26.0), rand(10.0, 18.0))
		var cloud: float = rand(0.5, 1.3)
		# Out along the line in the first third, then round and round what they have found.
		var at_fn := func(k): return hive.lerp(foe, smoothstep(0.0, 1.0, minf(k * 3.0, 1.0))) + Vector3(sin(k * rate.x + wob.x), sin(k * rate.y + wob.y) * 0.7, sin(k * rate.z + wob.z)) * cloud * minf(1.0, 0.3 + k * 2.0)
		flare(c, start, life, MOTE, BARK if i % 4 == 0 else HONEY, at_fn, func(_k): return 0.2, func(k): return fade(k, 0.05, 0.1), 1.9)
		line(c, start, life, HONEY, at_fn, func(k): return heading(at_fn, k, 0.35), 0.05, func(k): return fade(k, 0.05, 0.1) * 0.8)
	var t := 0.7
	while t < LIFE - 0.2:
		var sting: Vector3 = foe + FxKit.jitter(0.6)
		glyph_pop(c, t, 0.2, GLINT, HONEY, sting, 0.9, 1.7)
		t += 0.09
	drift(c, 12, 0.7, LIFE - 0.8, 0.8, GLINT, [HONEY], func(): return foe + FxKit.jitter(0.6), func(): return Vector3.DOWN * 1.2, 0.25, {tumble = false, gain = 1.5})
	shine(c, hive.lerp(foe, 0.6), reach, HONEY.main, func(age): return 0.9 * fade(age / LIFE, 0.1, 0.2))


func fern_unfurl(c: Cast, r: float) -> void:
	const LIFE := 3.2
	const UNFURL := 0.9
	mark(c, 0.0, LIFE, FILIGREE, LEAF, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.2) * 0.8, {count = 10.0, spin = 0.8})
	disc(c, 0.0, LIFE, GLOW, VERDANT, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.2) * 0.3)
	var spots = spread(5, r * 0.7)
	spots.append(Vector3.ZERO)
	for i in spots.size():
		var foot: Vector3 = spots[i]
		var start := i * 0.18
		var life := LIFE - start
		var size: float = r * 0.38 if i == spots.size() - 1 else r * rand(0.2, 0.28)
		var way := 1.0 if i % 2 == 0 else -1.0
		# A fiddlehead: a tight coil that loosens as it grows.
		mark_placed(c, start, life, WHORL, LEAF if i % 2 == 0 else VERDANT, func(k): return lay(foot, size * out(minf(k * life / UNFURL, 1.0)), Basis(Vector3.UP, way * (2.0 - 2.0 * out(minf(k * life / UNFURL, 1.0))))), func(k): return fade(k, 0.03, 0.2),
			{progress = func(k): return minf(k * life / UNFURL, 1.0), count = 5.0, spin = 0.0, gain = 1.7})
		column(c, start, life, SPIRAL, LEAF, foot, func(k): return Vector2(size * 0.35, 1.8 * out(minf(k * life / UNFURL, 1.0))), func(k): return fade(k, 0.05, 0.25) * 0.7, {twist = 2.0, speed = 1.2, gain = 1.3})
		glyph_pop(c, start + UNFURL * 0.8, 0.35, GLINT, VERDANT, foot + Vector3.UP * 1.6, 1.2, 1.6)
		drift(c, 6, start + UNFURL * 0.5, life - 1.1, 1.0, LEAFLET, [LEAF, VERDANT, MINT], func(): return within(foot, size, 0.2, 1.2), func(): return Vector3(rand(-0.3, 0.3), rand(0.5, 1.2), rand(-0.3, 0.3)), 0.3, {sway = 0.3, slim = 0.45})
	for when_at in [0.5, 1.4, 2.3]:
		disc(c, when_at, 0.7, SHOCK, VERDANT, Vector3.ZERO, func(k): return r * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.08})
	twinkle(c, 26, 0.3, LIFE - 0.5, MINT, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 2.0), 0.45)
	shine(c, Vector3.UP, r * 1.3, VERDANT.main, func(age): return 0.8 * fade(age / LIFE, 0.1, 0.2))


# ---- The arcane at play.

func card_trick(c: Cast, r: float) -> void:
	const CARDS := 7
	const FLIGHT := 0.4
	const STUCK := 0.6
	var reach := r * 1.6
	var hand := Vector3(0.0, 1.3, 0.4)
	flare_flash(c, 0.0, 0.25, STAR, PEARL, hand, 2.0)
	for i in CARDS:
		var angle := (i - (CARDS - 1) * 0.5) * 0.17
		var to: Vector3 = around(angle) * reach + Vector3.UP * 0.9
		var start := i * 0.035
		var spin: float = rand(0.0, TAU)
		var tone: Tone = PEARL if i % 2 == 0 else CRIMSON
		var at_fn := func(k): return hand.lerp(to, k) + Vector3.UP * 0.3 * sin(k * PI)
		# The turn: thrown flat and spinning about its own middle, tipped a little toward the way it flies.
		glyph(c, start, FLIGHT, CARD, tone, at_fn, func(_k): return 1.1, func(k): return fade(k, 0.05, 0.0), {gain = 1.9, slim = 0.7,
			turn = func(k): return Basis(Vector3.UP, spin + k * 16.0) * Basis(Vector3.RIGHT, -1.25)})
		trail(c, start, FLIGHT, tone, at_fn, 0.25, {tail = 0.35, gain = 1.3})
		var way := (to - hand).normalized()
		# The turn: stuck in edge first, a corner buried, its faces to either side of the way it came.
		glyph(c, start + FLIGHT, STUCK, CARD, tone, func(_k): return to + Vector3.DOWN * 0.4, func(_k): return 1.1, func(k): return 1.0 - k * k, {gain = 1.7, slim = 0.7, sink = 0.25,
			turn = func(_k): return face(-way * 0.6 + Vector3.UP, way.cross(Vector3.UP))})
		glyph_pop(c, start + FLIGHT, 0.3, GLINT, PEARL, to, 1.4, 1.7)
		disc(c, start + FLIGHT, 0.3, SHOCK, tone, FxKit.flat(to), func(k): return 0.8 * out(k), func(k): return 1.0 - k, {band = 0.1})
		spray(c, start + FLIGHT, tone, to, 4, 2.5, {up = 2.0, life = 0.35})
	shine(c, Vector3(0.0, 1.0, reach * 0.6), reach, PEARL.main, func(age): return 1.4 * bump(age, 0.0, 0.9))


func royal_flush(c: Cast, r: float) -> void:
	const CARDS := 5
	const DEAL := 0.14
	const SHOW := CARDS * DEAL + 0.45
	const FALL := 0.16
	const AFTER := 0.8
	var spot := Vector3(0.0, 0.0, r * 0.15)
	mark(c, 0.0, SHOW + CARDS * 0.08 + AFTER, CHECKER, GOLD, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 8.0, spin = 1.5, gain = 1.2})
	for i in CARDS:
		var fan_angle := (i - (CARDS - 1) * 0.5) * 0.28
		var high := spot + Vector3(sin(fan_angle) * 3.0, 2.4 + cos(fan_angle) * 1.2, 0.0)
		var land := spot + Vector3((i - (CARDS - 1) * 0.5) * r * 0.36, 0.6, 0.3 * cos(fan_angle * 2.0))
		var start := i * DEAL
		var drop := SHOW + i * 0.08
		var tilt := Vector3(sin(fan_angle), cos(fan_angle), 0.0)
		# Dealt face up in a fan, each with a flash; then they come down one after another.
		var dealt := func(k: float) -> Vector3:
			var t := k * (drop - start + FALL)
			if t < drop - start:
				return high + Vector3.UP * 0.06 * sin(t * 7.0 + fan_angle * 9.0)
			return high.lerp(land, pow((t - (drop - start)) / FALL, 2.0))
		glyph(c, start, drop - start + FALL, CARD, GOLD if i % 2 == 0 else PEARL, dealt, func(k): return 1.6 * overshoot(minf(k * (drop - start + FALL) / 0.18, 1.0)), func(_k): return 1.0, {up = func(_k): return tilt, gain = 2.0, slim = 0.7})
		glyph_pop(c, start, 0.3, GLINT, PEARL, high, 1.5, 1.8)
		glyph(c, start + 0.1, drop - start - 0.1, TIARA if i == CARDS / 2 else STARLET, GOLD, func(_k): return high + Vector3.BACK * 0.05, func(_k): return 0.6, func(k): return fade(k, 0.1, 0.05), {gain = 2.0, turn = func(_k): return face(tilt, Vector3.BACK)})
		line(c, drop, FALL, GOLD, func(k): return high.lerp(land, k * k) + Vector3.UP * 0.8, func(_k): return Vector3.UP * 1.6, 0.2, func(_k): return 0.7)
		hit(c, drop + FALL, GOLD, land, 0.9)
		disc(c, drop + FALL, AFTER, CRACKS, GOLD, FxKit.flat(land), func(_k): return 0.7, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	var final := SHOW + CARDS * 0.08 + FALL
	cue(c, final, func(): world.explosion(at(c, spot + Vector3.UP * 0.5), r * 0.6, GOLD.main, FxBurst.DOME))
	column(c, final, AFTER, LIGHT, GOLD, spot, func(_k): return Vector2(r * 0.4, 9.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.7, speed = -2.0})
	for i in 16:
		var to: Vector3 = within(spot, r * 0.9) + Vector3.UP * 0.1
		var size: float = rand(0.25, 0.38)
		var coin := func(k): return lob(spot + Vector3.UP * 0.6, to, 0.7, k)
		glyph(c, final, 0.7, COIN, HONEY if i % 3 == 0 else GOLD, coin, func(_k): return size, func(k): return 1.0 - k * k * k, {gain = 2.0})
	shine(c, spot + Vector3.UP, r * 1.6, GOLD.main, func(age): return 0.8 if age < final else 2.6 * maxf(0.0, 1.0 - (age - final) / AFTER))


func hourglass_turn(c: Cast, r: float) -> void:
	const LIFE := 3.4
	var heart := Vector3(0.0, 1.1, r * 0.1)
	var ground: Vector3 = FxKit.flat(heart)
	mark(c, 0.0, LIFE, DIAL, CHRONO, ground, func(_k): return r, func(k): return fade(k, 0.04, 0.15), {spin = 0.4, gain = 1.4})
	globe(c, "energy", HEXES, 0.0, LIFE, CHRONO, func(_k): return heart, func(k): return r * 0.75 * overshoot(minf(k * LIFE / 0.35, 1.0)), func(k): return fade(k, 0.03, 0.1) * 0.55, {gain = 1.1})
	glyph(c, 0.0, LIFE, SANDGLASS, GOLD, func(k): return heart + Vector3.UP * (2.4 + 0.06 * sin(k * LIFE * 2.0)), func(k): return 1.6 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.1), {gain = 2.0})
	# Inside, time has all but stopped: grains of sand hang where they were, barely drifting.
	for i in 60:
		var at_pos: Vector3 = heart + FxKit.random_direction() * r * 0.7 * pow(rand(0.0, 1.0), 0.4)
		at_pos = Vector3(at_pos.x, maxf(at_pos.y, 0.15), at_pos.z)
		var size: float = rand(0.25, 0.5)
		var start: float = rand(0.0, 0.6)
		glyph(c, start, LIFE - start, GLINT, CHRONO if i % 3 == 0 else GOLD, func(k): return at_pos + Vector3.DOWN * 0.15 * k, func(_k): return size, func(k): return fade(k, 0.1, 0.1) * 0.9, {gain = 1.5})
	# Outside it the rings still come and go at speed, and slow as they cross the edge.
	var t := 0.2
	while t < LIFE - 0.8:
		disc(c, t, 0.9, SHOCK, CHRONO, ground, func(k): return r * (1.3 - 1.25 * (1.0 - pow(1.0 - k, 3.0))), func(k): return fade(k, 0.15, 0.2) * 0.8, {band = 0.06})
		mark(c, t, 0.9, RIPPLES, GOLD, ground, func(k): return r * (1.2 - 0.9 * (1.0 - pow(1.0 - k, 3.0))), func(k): return fade(k, 0.15, 0.3) * 0.6, {count = 2.0, spin = 0.0})
		t += 0.45
	flare_flash(c, LIFE - 0.15, 0.3, STAR, GOLD, heart, 3.6)
	disc(c, LIFE - 0.15, 0.5, SHOCK, GOLD, ground, func(k): return r * 1.4 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	shine(c, heart, r * 1.3, CHRONO.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.1))


func crescendo(c: Cast, r: float) -> void:
	const BUILD := 2.0
	const AFTER := 0.7
	var reach := r * 0.5
	mark(c, 0.0, BUILD + AFTER, RIPPLES, FEY, Vector3.ZERO, func(k): return r * (0.5 + 0.5 * minf(k * (BUILD + AFTER) / BUILD, 1.0)), func(k): return fade(k, 0.05, 0.3), {count = 4.0, spin = 1.5, gain = 1.3})
	var voices: Array[Tone] = [FEY, ROSE, GOLD, AZURE]
	# Notes climb round the caster, each larger and higher than the last.
	for i in 22:
		var s := i / 21.0
		var start := s * (BUILD - 0.5)
		var angle := i * 1.1
		var size := 0.4 + 0.9 * s
		var far := reach * (0.8 + 0.5 * s)
		var at_fn := func(k): return around(angle + k * 2.0) * far + Vector3.UP * (0.4 + 2.6 * s + 0.8 * k)
		glyph(c, start, 0.7, NOTE, voices[i % voices.size()], at_fn, func(k): return size * overshoot(minf(k * 4.0, 1.0)), func(k): return fade(k, 0.05, 0.4), {gain = 1.9})
		disc(c, start, 0.45, SHOCK, voices[i % voices.size()], Vector3.ZERO, func(k): return r * (0.3 + 0.6 * s) * out(k), func(k): return (1.0 - k) * (0.4 + 0.5 * s), {band = 0.08})
	for i in 5:
		var start := i * BUILD / 5.0
		# Ported as it runs: a C# for loop shares its one variable with every lambda made in it,
		# so these lambdas read i as the loop left it (5), not as it was when they were made.
		var shared_i := 5
		disc_placed(c, start, BUILD - start, BAND, voices[i % voices.size()], func(k): return lay(Vector3.UP * (0.3 + 0.6 * shared_i), reach * (0.7 + 0.15 * shared_i) * (1.0 + 0.04 * sin(k * 60.0))), func(k): return fade(k, 0.1, 0.05) * 0.8, {band = 0.1, gain = 1.5})
	# The last chord.
	hit(c, BUILD, GOLD, Vector3.UP * 1.2, r)
	for i in 4:
		# Ported as it runs: the lambda reads i as the loop left it (4), as in C#.
		var shared_i := 4
		disc(c, BUILD + i * 0.07, 0.6, SHOCK, voices[i], Vector3.ZERO, func(k): return r * (1.3 + 0.15 * shared_i) * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.5})
	glyph_pop(c, BUILD, 0.6, NOTE, GOLD, Vector3.UP * 3.2, 3.0, 2.0)
	column(c, BUILD, AFTER, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(reach, 9.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.7, speed = -2.0})
	twinkle(c, 24, BUILD, BUILD + 0.4, PEARL, func(): return within(Vector3.ZERO, r, 0.4, 3.4), 0.6)
	shine(c, Vector3.UP, r * 1.5, FEY.main, func(age): return 0.4 + 0.9 * age / BUILD if age < BUILD else 2.6 * maxf(0.0, 1.0 - (age - BUILD) / AFTER))


func lullaby(c: Cast, r: float) -> void:
	const LIFE := 3.6
	mark(c, 0.0, LIFE, RIPPLES, FEY, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.7, {count = 3.0, spin = 0.3, gain = 1.2})
	mark(c, 0.0, LIFE, GALAXY, MOON, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25), {count = 9.0, spin = 0.6, gain = 1.2})
	glyph(c, 0.0, LIFE, SICKLE, MOON, func(k): return Vector3(0.0, 3.2, 0.0) + Vector3.RIGHT * 0.3 * sin(k * LIFE * 1.2), func(k): return 1.6 * overshoot(minf(k * LIFE / 0.4, 1.0)), func(k): return fade(k, 0.05, 0.15),
		{up = func(k): return Vector3(0.25 * sin(k * LIFE * 1.2), 1.0, 0.0), gain = 1.9})
	# Notes rock down like falling feathers; where they settle, sleep.
	for i in 20:
		var from: Vector3 = within(Vector3.UP * 3.0, r * 0.8)
		var side: Vector3 = around(rand(0.0, TAU))
		var phase: float = rand(0.0, TAU)
		var start: float = rand(0.0, LIFE - 1.9)
		var size: float = rand(0.5, 0.75)
		var at_fn := func(k): return from + Vector3.DOWN * 2.8 * k + side * 0.5 * sin(k * 7.0 + phase)
		glyph(c, start, 1.9, NOTE, MOON if i % 3 == 0 else FEY, at_fn, func(_k): return size, func(k): return fade(k, 0.15, 0.2), {up = func(k): return side * 0.4 * cos(k * 7.0 + phase) + Vector3.UP, gain = 1.7})
		var land: Vector3 = FxKit.flat(at_fn.call(1.0))
		mark(c, start + 1.8, 0.8, RIPPLES, FEY, land, func(k): return 0.2 + 0.7 * k, func(k): return (1.0 - k) * 0.8, {count = 2.0, spin = 0.0})
	for i in 16:
		var at_pos: Vector3 = within(Vector3.ZERO, r * 0.85, 0.3, 1.2)
		var size: float = rand(1.4, 2.2)
		glyph(c, rand(0.0, LIFE - 2.0), 2.0, PUFF, FEY if i % 2 == 0 else MOON, func(k): return at_pos + Vector3.UP * 0.3 * k, func(_k): return size, func(k): return fade(k, 0.3, 0.4) * 0.4, {gain = 0.8})
	twinkle(c, 30, 0.3, LIFE - 0.6, MOON, func(): return within(Vector3.ZERO, r * 0.9, 0.3, 3.0), 0.45, 0.7)
	shine(c, Vector3.UP, r * 1.2, MOON.main, func(age): return 0.6 * fade(age / LIFE, 0.1, 0.2))


func power_chord(c: Cast, r: float) -> void:
	const STRUM := 0.25
	var reach := r * 1.7
	var mouth := Vector3(0.0, 1.2, 0.6)
	flare(c, 0.0, STRUM, STAR, RAGE, func(_k): return mouth, func(k): return 0.6 + 2.4 * k, func(k): return k)
	# Three walls of sound, one behind another, with jagged edges.
	var strings: Array[Tone] = [RAGE, GOLD, PEARL]
	for i in 3:
		var start := STRUM + i * 0.12
		var at_fn := func(k): return mouth + Vector3.BACK * reach * 0.95 * out(k)
		mark_placed(c, start, 0.6, RIPPLES, strings[i], func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.7 + 2.0 * k)), at_fn.call(k)), func(k): return fade(k, 0.05, 0.5), {count = 2.0, spin = 0.0, gain = 1.7})
		mark_placed(c, start, 0.6, SUNBURST, strings[i], func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.6 + 1.8 * k)), at_fn.call(k) + Vector3.BACK * 0.05), func(k): return fade(k, 0.05, 0.5) * 0.8, {progress = func(_k): return 1.0, count = 16.0, spin = 6.0, gain = 1.4})
		disc(c, start, 0.5, SHOCK, strings[i], Vector3.ZERO, func(k): return reach * 0.8 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.08})
	for i in 16:
		var to: Vector3 = around(rand(-0.45, 0.45)) * reach * rand(0.7, 1.0) + Vector3.UP * rand(0.5, 2.2)
		var start: float = STRUM + rand(0.0, 0.3)
		var size: float = rand(0.6, 1.0)
		var spin: float = rand(-3.0, 3.0)
		var at_fn := func(k): return mouth.lerp(to, out(k))
		glyph(c, start, 0.6, NOTE, strings[i % 3], at_fn, func(_k): return size, func(k): return fade(k, 0.05, 0.4), {up = func(k): return Vector3(sin(k * spin), cos(k * spin), 0.0), gain = 1.9})
	for i in 6:
		bolt(c, STRUM + i * 0.05, 0.2, RAGE if i % 2 == 0 else GOLD, mouth, around(rand(-0.45, 0.45)) * reach * 0.9 + Vector3.UP * rand(0.3, 1.8), 0.06, 7, 0.35)
	hit(c, STRUM, RAGE, mouth, 1.2)
	shine(c, Vector3(0.0, 1.0, reach * 0.4), reach, RAGE.main, func(age): return 2.0 * bump(age, STRUM, 0.8))


func chess_gambit(c: Cast, r: float) -> void:
	const SET := 0.7
	const MOVE := 1.5
	const AFTER := 0.8
	var stride := r / 4.0
	var diag := Basis(Vector3.UP, -PI * 0.25)
	var square := func(x, z): return diag * (Vector3(x + 0.5, 0.0, z + 0.5) * stride)
	mark(c, 0.0, MOVE + AFTER, CHECKER, PEARL, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.25), {count = 8.0, spin = 0.4, gain = 1.4})
	# White's pieces stand on their squares; the dark king waits across the board.
	var white := [[TIARA, -2, -2, 1.5], [BUCKLER, -3, -1, 1.2], [ROOD, -1, -3, 1.3], [STARLET, -2, 0, 1.0], [STARLET, 0, -2, 1.0]]
	for i in white.size():
		var style: int = white[i][0]
		var x: int = white[i][1]
		var z: int = white[i][2]
		var tall: float = white[i][3]
		var foot: Vector3 = square.call(x, z)
		var start := i * 0.1
		var life := MOVE + AFTER - start
		column(c, start, 0.5, LIGHT, PEARL, foot, func(k): return Vector2(stride * 0.4, 3.0 * out(k)), func(k): return 1.0 - k, {gain = 1.5, speed = 2.0})
		# Ported as it runs: a C# for loop shares its one variable with every lambda made in it,
		# so this bob reads i as the loop left it (the number of pieces), not as it was.
		var shared_i := white.size()
		glyph(c, start, life, style, PEARL, func(k): return foot + Vector3.UP * (tall * 0.6 + 0.05 * sin(k * life * 3.0 + shared_i)), func(k): return tall * overshoot(minf(k * life / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.15), {gain = 1.9})
		disc(c, start, life, GLOW, PEARL, foot, func(_k): return stride * 0.55, func(k): return fade(k, 0.05, 0.15) * 0.9, {gain = 1.3})
	var king: Vector3 = square.call(1, 1)
	glyph(c, 0.3, MOVE - 0.3, TIARA, SHADOW, func(k): return king + Vector3.UP * (0.9 + 0.05 * sin(k * 9.0)), func(k): return 1.5 * overshoot(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.05, 0.02), {gain = 1.9})
	disc(c, 0.3, MOVE - 0.3, GLOW, SHADOW, king, func(_k): return stride * 0.55, func(_k): return 0.9, {gain = 1.3})
	# A knight's move: a white piece leaps the corner and takes it.
	var from: Vector3 = square.call(-2, 0)
	var corner: Vector3 = square.call(0, 0)
	var leap := func(k): return (from.lerp(corner, k / 0.6) if k < 0.6 else corner.lerp(king, (k - 0.6) / 0.4)) + Vector3.UP * (0.6 + 1.6 * sin(k * PI))
	sword3(c, SET, MOVE - SET, GOLD, leap, func(_k): return 1.6, func(k): return fade(k, 0.1, 0.0), func(k): return heading(leap, k, 1.0) + Vector3.UP * 0.5)
	trail(c, SET, MOVE - SET, GOLD, leap, 0.4, {tail = 0.3, gain = 1.5})
	line(c, SET, MOVE - SET, GOLD, func(_k): return (from + corner) * 0.5 + Vector3.UP * 0.1, func(k): return (corner - from) * minf(k / 0.6, 1.0), 0.12, func(k): return fade(k, 0.0, 0.2))
	line(c, SET + (MOVE - SET) * 0.6, (MOVE - SET) * 0.4, GOLD, func(_k): return (corner + king) * 0.5 + Vector3.UP * 0.1, func(k): return (king - corner) * k, 0.12, func(_k): return 1.0)
	hit(c, MOVE, GOLD, king + Vector3.UP * 0.6, r * 0.6)
	cue(c, MOVE, func(): world.explosion(at(c, king + Vector3.UP * 0.6), r * 0.4, GOLD.main, FxBurst.DOME))
	glyph(c, MOVE, 0.6, TIARA, SHADOW, func(k): return king + Vector3.UP * (0.9 - 0.5 * k) + Vector3.RIGHT * 0.8 * k, func(_k): return 1.5, func(k): return 1.0 - k, {up = func(k): return Vector3(sin(k * 2.0), cos(k * 2.0), 0.0), gain = 1.8})
	shine(c, Vector3.UP, r * 1.4, PEARL.main, func(age): return 0.8 + 1.6 * bump(age, MOVE, 0.5))


func masked_revel(c: Cast, r: float) -> void:
	const LIFE := 3.2
	var ring := r * 0.55
	var guests: Array[Tone] = [FEY, ROSE, GOLD, MINT, AZURE]
	mark(c, 0.0, LIFE, CHECKER, FEY, Vector3.ZERO, func(_k): return ring * 1.5, func(k): return fade(k, 0.05, 0.15), {count = 8.0, spin = 2.0, gain = 1.2})
	for i in guests.size():
		var phase := i * TAU / guests.size()
		var tone: Tone = guests[i]
		var bob := float(i)
		var at_fn := func(k): return around(phase + k * LIFE * 1.5) * ring * out(minf(k * LIFE / 0.3, 1.0)) + Vector3.UP * (1.5 + 0.3 * sin(k * LIFE * 4.0 + bob * 2.0))
		# The turn: each looks outward from the ring, rocking from side to side.
		glyph(c, 0.0, LIFE, MASK, tone, at_fn, func(_k): return 1.1, func(k): return fade(k, 0.04, 0.1), {gain = 1.9,
			turn = func(k): return face(Vector3(0.0, 1.0, 0.0) + FxKit.flat(at_fn.call(k)).normalized().cross(Vector3.UP) * 0.3 * sin(k * LIFE * 4.0 + bob), FxKit.flat(at_fn.call(k)))})
		# A streamer trails from each.
		trail(c, 0.0, LIFE, tone, func(k): return at_fn.call(k) + Vector3.DOWN * 0.5, 0.3, {tail = 0.12, gain = 1.4})
	# Confetti.
	var paper: Array[Tone] = [FEY, ROSE, GOLD, MINT, AZURE, PEARL]
	drift(c, 90, 0.0, LIFE - 1.3, 1.3, GEM, paper, func(): return within(Vector3.UP * 2.8, ring * 1.4), func(): return Vector3(rand(-0.6, 0.6), rand(-2.2, -1.2), rand(-0.6, 0.6)), 0.22, {sway = 0.4, slim = 0.7, gain = 1.7})
	# C# stepped t (0.3, then 0.6 at a time, while under LIFE - 0.5) in 32-bit floats, which
	# makes five bursts, the last at 2.7; in 64-bit floats that loop makes four. Counted here.
	for n in 5:
		var t := 0.3 + n * 0.6
		var at_pos: Vector3 = within(Vector3.UP * 2.4, ring)
		glyph_pop(c, t, 0.35, GLINT, PEARL, at_pos, 1.8, 1.8)
		for j in 8:
			spark(c, t, 0.5, paper[j % paper.size()], at_pos, FxKit.random_direction() * rand(2.0, 4.0), GRAVITY * 0.5, 0.06, 0.04)
	shine(c, Vector3.UP, r, FEY.main, func(age): return 0.9 * fade(age / LIFE, 0.05, 0.12))


func compass_rose(c: Cast, r: float) -> void:
	const DRAW := 0.5
	const AFTER := 1.0
	mark(c, 0.0, DRAW + AFTER + 0.3, COMPASS, ARCANE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.03, 0.3), {spin = 0.0, gain = 1.6})
	globe(c, "energy", ORB, 0.0, DRAW + AFTER, ARCANE, func(_k): return Vector3.UP * 0.5, func(k): return 0.25 + 0.1 * sin(k * 40.0), func(k): return fade(k, 0.05, 0.1), {gain = 1.6})
	# A lance of light down each long point, then each short.
	for i in 8:
		var way: Vector3 = around(i * TAU / 8.0)
		var long1 := i % 2 == 0
		var when_t := DRAW + (0.0 if long1 else 0.22)
		var far := r * (1.5 if long1 else 0.95)
		var from := way * 0.3 + Vector3.UP * 0.5
		var to := way * far + Vector3.UP * 0.5
		tube(c, when_t, 0.6, BEAM, ARCANE if long1 else FEY, func(k): return [from, from.lerp(to, out(minf(k * 4.0, 1.0)))], func(k): return (0.2 if long1 else 0.12) * (1.0 - k * 0.7), func(k): return fade(k, 0.0, 0.5), {speed = 6.0, gain = 1.8})
		line(c, when_t, 0.9, ARCANE, func(_k): return (from + to) * 0.5 + Vector3.DOWN * 0.4, func(_k): return to - from, 0.3, func(k): return (1.0 - k) * 0.7)
		glyph_pop(c, when_t + 0.12, 0.35, GLINT, PEARL, to, 2.0 if long1 else 1.3, 1.8)
		mark(c, when_t + 0.12, 0.4, RAYS, ARCANE, FxKit.flat(to), func(_k): return 1.5 if long1 else 1.0, func(k): return (1.0 - k) * (1.0 - k), {progress = func(k): return out(minf(k * 2.5, 1.0)), count = 12.0, gain = 1.3})
		spray(c, when_t + 0.12, ARCANE if long1 else FEY, to, 5, 3.0, {up = 2.0, life = 0.4})
	flare_flash(c, DRAW, 0.35, STAR, ARCANE, Vector3.UP * 0.6, 4.0)
	disc(c, DRAW, 0.5, SHOCK, ARCANE, Vector3.ZERO, func(k): return r * 1.5 * out(k), func(k): return (1.0 - k) * 0.6, {band = 0.06, gain = 1.2})
	shine(c, Vector3.UP, r * 1.8, ARCANE.main, func(age): return 0.6 if age < DRAW else 2.4 * maxf(0.0, 1.0 - (age - DRAW) / AFTER))


func labyrinth(c: Cast, r: float) -> void:
	const DRAW := 0.6
	const WALK := 2.0
	const AFTER := 0.7
	mark(c, 0.0, DRAW + WALK + AFTER, MAZE, ARCANE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.03, 0.25), {progress = func(k): return minf(k * (DRAW + WALK + AFTER) / DRAW, 1.0), spin = 0.0, gain = 1.6})
	disc(c, 0.0, DRAW + WALK + AFTER, GLOW, ARCANE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.25)
	# A thread of light finds its way in: round a ring, a step inward, round the next.
	var path := func(s: float) -> Vector3:
		const RINGS := 4
		var f := s * RINGS
		var ring := mini(int(f), RINGS - 1)
		var u := f - ring
		var outer := r * (0.86 - 0.19 * ring)
		var inner := r * (0.86 - 0.19 * (ring + 1))
		var dir := 1.0 if ring % 2 == 0 else -1.0
		var sweep := minf(u / 0.8, 1.0) * 4.6 * dir + ring * 1.9
		var far := outer if u < 0.8 else lerpf(outer, inner, (u - 0.8) / 0.2)
		return around(sweep) * far + Vector3.UP * 0.25
	ribbon(c, DRAW, WALK + AFTER, 0, GOLD, path, func(k): return [0.0, minf(k * (WALK + AFTER) / WALK, 1.0)], 0.16, func(k): return fade(k, 0.0, 0.25), 1.8)
	flare(c, DRAW, WALK, STAR, GOLD, func(k): return path.call(k), func(_k): return 1.1, func(_k): return 1.0)
	glyph(c, DRAW, WALK, GLINT, PEARL, func(k): return path.call(k) + Vector3.UP * 0.3, func(k): return 1.0 + 0.2 * sin(k * 60.0), func(_k): return 1.0, {gain = 1.7})
	for _i in 12:
		var s: float = rand(0.05, 0.95)
		spark(c, DRAW + s * WALK, 0.4, GOLD, path.call(s), FxKit.jitter(1.0) + Vector3.UP * 2.0, GRAVITY * 0.6, 0.04, 0.03)
	# It reaches the middle.
	var found := DRAW + WALK
	column(c, found, AFTER, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(r * 0.2, 9.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -2.0})
	hit(c, found, GOLD, Vector3.UP * 0.3, r * 0.7)
	mark(c, found, AFTER, MAZE, GOLD, Vector3.ZERO, func(k): return r * (1.0 + 0.12 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, spin = 0.0, gain = 1.7})
	twinkle(c, 20, 0.3, found, ARCANE, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 1.5), 0.45)
	shine(c, Vector3.UP, r * 1.5, ARCANE.main, func(age): return 0.7 if age < found else 2.2 * maxf(0.0, 1.0 - (age - found) / AFTER))


func stained_glass(c: Cast, r: float) -> void:
	const FORM := 0.6
	const LIFE := 3.2
	const SIZE := 2.3
	var at_pos := Vector3(0.0, SIZE + 0.2, -r * 0.1)
	var upright: Basis = stand(Vector3.BACK)
	mark_placed(c, 0.0, LIFE, WINDOW, GLASS, func(_k): return Transform3D(upright * Basis.from_scale(Vector3.ONE * SIZE), at_pos), func(k): return fade(k, 0.02, 0.12), {progress = func(k): return minf(k * LIFE / FORM, 1.0), count = 10.0, spin = 0.3, gain = 2.0})
	mark_placed(c, 0.0, LIFE, RAYS, GOLD, func(_k): return Transform3D(upright * Basis.from_scale(Vector3.ONE * SIZE * 1.5), at_pos + Vector3.FORWARD * 0.1), func(k): return fade(k, 0.1, 0.15) * 0.4, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 20.0, spin = 0.6})
	# Light falls through each pane and lies on the ground in its colour.
	var panes: Array[Tone] = [ROSE, GOLD, AZURE, MINT, FEY, SUN, CYAN, PETAL, HONEY, AMETHYST]
	for i in panes.size():
		var angle := i * TAU / panes.size() + 0.3
		var pane := at_pos + Vector3(sin(angle), cos(angle), 0.0) * SIZE * 0.7
		var pool := Vector3(pane.x * 1.3, 0.0, r * 0.25 + (pane.y - 0.2) * 0.55)
		var start := FORM + i * 0.05
		var life := LIFE - start
		tube(c, start, life, LIGHT, panes[i], func(_k): return [pane, pool], func(_k): return 0.34, func(k): return fade(k, 0.1, 0.2) * 0.4, {speed = 0.5})
		disc(c, start, life, GLOW, panes[i], pool, func(_k): return 0.85, func(k): return fade(k, 0.1, 0.2) * 0.9, {gain = 1.4, stretch = Vector3(1.0, 1.0, 1.5)})
	mark(c, FORM, LIFE - FORM, WINDOW, GLASS, Vector3(0.0, 0.0, r * 0.25 + SIZE * 0.55), func(_k): return SIZE * 1.25, func(k): return fade(k, 0.1, 0.2) * 0.6, {progress = func(_k): return 1.0, count = 10.0, spin = 0.3})
	twinkle(c, 40, 0.2, LIFE - 0.4, PEARL, func(): return at_pos + Vector3(rand(-SIZE, SIZE) * 0.7, rand(-SIZE, SIZE) * 0.7, 0.1), 0.5)
	drift(c, 30, FORM, LIFE - 1.4, 1.4, GLINT, panes, func(): return at_pos + Vector3(rand(-SIZE, SIZE) * 0.6, rand(-SIZE, SIZE) * 0.5, 0.2), func(): return Vector3(0.0, -1.2, 1.0), 0.35, {tumble = false, gain = 1.5})
	shine(c, Vector3(0.0, 1.0, r * 0.4), r * 1.5, GOLD.main, func(age): return 0.9 * fade(age / LIFE, 0.1, 0.15))


func triquetra(c: Cast, r: float) -> void:
	const TURN := 1.5
	const AFTER := 0.8
	var spot := Vector3(0.0, 0.0, r * 0.1)
	mark(c, 0.0, TURN + AFTER, TRIAD, ARCANE, spot, func(_k): return r * 0.95, func(k): return fade(k, 0.03, 0.3), {spin = 4.0, gain = 1.6})
	var three: Array[Tone] = [ARCANE, AZURE, GOLD]
	# Three orbs start at the corners and wind in to the middle, rising.
	for i in 3:
		var phase := i * TAU / 3.0
		var tone: Tone = three[i]
		var at_fn := func(k): return spot + around(phase + k * k * 9.0) * r * 0.82 * (1.0 - k * k) + Vector3.UP * (0.5 + 1.3 * k)
		globe(c, "energy", ORB, 0.0, TURN, tone, at_fn, func(k): return 0.22 + 0.1 * k, func(_k): return 1.0, {gain = 1.7})
		flare(c, 0.0, TURN, STAR, tone, at_fn, func(_k): return 1.2, func(_k): return 1.0)
		trail(c, 0.0, TURN, tone, at_fn, 0.4, {tail = 0.25, gain = 1.5})
		column(c, 0.0, 0.5, LIGHT, tone, spot + around(phase) * r * 0.82, func(k): return Vector2(0.3, 2.4 * out(k)), func(k): return 1.0 - k, {gain = 1.5, speed = 2.0})
		# Each leaves its own arc of the knot drawn on the ground.
		var arc := func(s): return spot + around(phase + s * s * 9.0) * r * 0.82 * (1.0 - s * s) + Vector3.UP * 0.08
		ribbon(c, 0.0, TURN + AFTER, 0, tone, arc, func(k): return [0.0, minf(k * (TURN + AFTER) / TURN, 1.0)], 0.22, func(k): return fade(k, 0.0, 0.3), 1.5)
	var heart := spot + Vector3.UP * 1.8
	hit(c, TURN, PEARL, heart, r * 0.9)
	cue(c, TURN, func(): world.explosion(at(c, heart), r * 0.6, ARCANE.main, FxBurst.DOME))
	tube(c, TURN, AFTER, BEAM, PEARL, func(_k): return [spot, spot + Vector3.UP * 10.0], func(k): return 0.4 * (1.0 - 0.7 * k), func(k): return fade(k, 0.0, 0.5), {speed = 6.0, gain = 1.8})
	for i in 3:
		var foot: Vector3 = spot + around(i * 2.1) * 0.3
		tube(c, TURN, AFTER, BEAM, three[i], func(_k): return [foot, foot + Vector3.UP * 10.0], func(k): return 0.14 * (1.0 - 0.7 * k), func(k): return fade(k, 0.0, 0.5), {speed = 6.0, gain = 1.6})
	mark(c, TURN, AFTER, TRIAD, PEARL, spot, func(k): return r * 0.95 * (1.0 + 0.2 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, spin = 4.0, gain = 1.6})
	shine(c, heart, r * 1.7, ARCANE.main, func(age): return 0.6 + 0.6 * age / TURN if age < TURN else 2.6 * maxf(0.0, 1.0 - (age - TURN) / AFTER))


func arcane_whorl(c: Cast, r: float) -> void:
	const LIFE := 2.4
	mark(c, 0.0, LIFE, WHORL, ARCANE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.2), {count = 8.0, spin = 12.0, gain = 1.6})
	mark(c, 0.0, LIFE, PENTACLE, FEY, Vector3.ZERO, func(_k): return r * 0.3, func(k): return fade(k, 0.04, 0.2), {count = 5.0, spin = -6.0, gain = 1.3})
	globe(c, "energy", ORB, 0.0, LIFE, ARCANE, func(_k): return Vector3.UP * 0.8, func(k): return 0.3 + 0.05 * sin(k * 60.0), func(k): return fade(k, 0.05, 0.1), {gain = 1.6})
	# Bolts thrown off the heart ride the spiral out, lift off its end and come down on the rim.
	for i in 12:
		var phase := i * TAU / 12.0 * 5.0
		var start := i * 0.13
		const RIDE := 0.8
		var at_fn := func(k): return around(phase + k * 6.0) * r * (0.1 + 0.85 * k) + Vector3.UP * (0.8 - 0.5 * sin(k * PI) + 1.4 * pow(maxf(0.0, k - 0.5) * 2.0, 2.0) * (1.0 - k) * 4.0 * 0.4)
		flare(c, start, RIDE, STAR, ARCANE if i % 2 == 0 else FEY, at_fn, func(_k): return 0.9, func(_k): return 1.0, 1.6)
		trail(c, start, RIDE, ARCANE if i % 2 == 0 else FEY, at_fn, 0.3, {tail = 0.35, gain = 1.5})
		var end: Vector3 = at_fn.call(1.0)
		hit(c, start + RIDE, ARCANE, end, 0.7)
		mark(c, start + RIDE, 0.5, PENTACLE, FEY, FxKit.flat(end), func(_k): return 0.6, func(k): return 1.0 - k, {progress = func(_k): return 1.0, count = 5.0, gain = 1.4})
	twinkle(c, 24, 0.2, LIFE - 0.3, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 1.6), 0.45)
	shine(c, Vector3.UP, r * 1.5, ARCANE.main, func(age): return 1.2 * fade(age / LIFE, 0.06, 0.2))


func star_crown(c: Cast, r: float) -> void:
	const LIFE := 3.2
	const STARS := 7
	var head := Vector3.UP * 2.5
	var tilt := Basis(Vector3.RIGHT, 0.3)
	mark(c, 0.0, LIFE, GALAXY, STELLAR, Vector3.ZERO, func(_k): return r * 0.6, func(k): return fade(k, 0.08, 0.2), {count = 8.0, spin = 2.0, gain = 1.3})
	disc_placed(c, 0.2, LIFE - 0.2, BAND, STELLAR, func(k): return Transform3D(tilt * Basis.from_scale(Vector3.ONE * 0.62 * out(minf(k * LIFE / 0.3, 1.0))), head), func(k): return fade(k, 0.05, 0.12) * 0.8, {band = 0.1, gain = 1.6})
	for i in STARS:
		var phase := i * TAU / STARS
		# Each flies up from the ground to its place in the ring.
		var from: Vector3 = around(phase * 2.3) * r * 0.5 + Vector3.UP * 0.2
		var start := i * 0.08
		var life := LIFE - start
		var at_fn := func(k: float) -> Vector3:
			var seat: Vector3 = head + tilt * (around(phase + k * life * 1.3) * 0.62)
			return from.lerp(seat, out(minf(k * life / 0.5, 1.0)))
		glyph(c, start, life, STARLET, PEARL if i % 3 == 0 else STELLAR, at_fn, func(k): return 0.55 + 0.08 * sin(k * life * 6.0 + phase), func(k): return fade(k, 0.03, 0.1), {up = func(k): return Vector3(sin(k * life * 2.0 + phase), cos(k * life * 2.0 + phase), 0.0), gain = 2.0})
		trail(c, start, 0.5, STELLAR, func(k): return at_fn.call(k * 0.5 / life), 0.2, {tail = 0.4, gain = 1.4})
		glyph_pop(c, start + 0.5, 0.3, GLINT, PEARL, head + tilt * (around(phase + 0.5 * 1.3) * 0.62), 1.2, 1.7)
	column(c, 0.0, LIFE, LIGHT, STELLAR, Vector3.ZERO, func(_k): return Vector2(0.6, 5.0), func(k): return fade(k, 0.08, 0.2) * 0.35, {speed = -1.2})
	drift(c, 24, 0.6, LIFE - 1.2, 1.2, GLINT, [STELLAR, PEARL], func(): return head + Vector3(rand(-0.7, 0.7), rand(-0.1, 0.3), rand(-0.7, 0.7)), func(): return Vector3.DOWN * rand(0.8, 1.6), 0.4, {sway = 0.1, tumble = false, gain = 1.7})
	shine(c, Vector3.UP * 1.5, r, STELLAR.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.12))


func fortune_wheel(c: Cast, r: float) -> void:
	const SPIN1 := 1.7
	const AFTER := 1.1
	const SIZE := 2.0
	var hub := Vector3(0.0, SIZE + 0.3, -r * 0.1)
	var upright: Basis = stand(Vector3.BACK)
	# The wheel turns fast, slows, and stops.
	var turned := func(t): return 14.0 * (1.0 - pow(1.0 - minf(t / SPIN1, 1.0), 3.0))
	var life := SPIN1 + AFTER
	mark_placed(c, 0.0, life, COMPASS, GOLD, func(k): return Transform3D(upright * Basis(Vector3.UP, turned.call(k * life)) * Basis.from_scale(Vector3.ONE * SIZE * overshoot(minf(k * life / 0.25, 1.0))), hub), func(k): return fade(k, 0.02, 0.15), {progress = func(_k): return 1.0, spin = 0.0, gain = 1.9})
	mark_placed(c, 0.0, life, GEAR, HONEY, func(k): return Transform3D(upright * Basis(Vector3.UP, turned.call(k * life)) * Basis.from_scale(Vector3.ONE * SIZE * 1.12), hub + Vector3.FORWARD * 0.04), func(k): return fade(k, 0.02, 0.15) * 0.8, {progress = func(_k): return 1.0, count = 16.0, spin = 0.0, gain = 1.5})
	mark(c, 0.0, life, CHECKER, GOLD, Vector3.ZERO, func(_k): return r * 0.8, func(k): return fade(k, 0.05, 0.2), {count = 8.0, spin = 1.0, gain = 1.1})
	# The pointer at the top, flicked by every peg as it passes.
	glyph(c, 0.0, life, LEAFLET, CRIMSON, func(_k): return hub + Vector3.UP * (SIZE + 0.25), func(_k): return 0.7, func(k): return fade(k, 0.03, 0.15), {up = func(k): return Vector3(0.5 * sin(turned.call(k * life) * 8.0) * (1.0 - minf(k * life / SPIN1, 1.0)), -1.0, 0.0), gain = 2.0, slim = 0.6})
	var t := 0.1
	while t < SPIN1:
		glyph_pop(c, t, 0.15, GLINT, PEARL, hub + Vector3.UP * SIZE, 0.8, 1.6)
		t += 0.06 + 0.12 * t / SPIN1
	# It lands on the prize.
	flare_flash(c, SPIN1, 0.4, STAR, GOLD, hub + Vector3.UP * SIZE, 4.0)
	mark_placed(c, SPIN1, AFTER, RAYS, GOLD, func(_k): return Transform3D(upright * Basis.from_scale(Vector3.ONE * SIZE * 2.0), hub + Vector3.FORWARD * 0.08), func(k): return 1.0 - k, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 20.0, spin = 1.0, gain = 1.6})
	disc(c, SPIN1, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	for i in 40:
		var to: Vector3 = within(Vector3.ZERO, r) + Vector3.UP * 0.1
		var size: float = rand(0.25, 0.4)
		var start: float = SPIN1 + rand(0.0, 0.4)
		var coin := func(k): return lob(hub, to, 0.7, k)
		glyph(c, start, 0.7, COIN, HONEY if i % 3 == 0 else GOLD, coin, func(_k): return size, func(k): return fade(k, 0.05, 0.0), {gain = 2.0})
		glyph_pop(c, start + 0.7, 0.25, GLINT, PEARL, to + Vector3.UP * 0.1, 0.8, 1.6)
	twinkle(c, 24, 0.0, life - 0.3, GOLD, func(): return hub + Vector3(rand(-SIZE, SIZE), rand(-SIZE, SIZE), 0.1), 0.5)
	shine(c, Vector3(0.0, 1.0, 0.5), r * 1.5, GOLD.main, func(age): return 0.8 if age < SPIN1 else 0.8 + 1.8 * bump(age, SPIN1, 0.7))


# ---- Heaven.

func holy_cross(c: Cast, r: float) -> void:
	const FALL := 0.7
	const AFTER := 1.1
	var spot := Vector3(0.0, 0.0, r * 0.15)
	var high := func(k): return 2.2 + 8.0 * (1.0 - k) * (1.0 - k)
	mark(c, 0.0, FALL + AFTER, SUNBURST, GOLD, spot, func(_k): return r * 0.8, func(k): return fade(k, 0.04, 0.4), {progress = func(k): return minf(k * (FALL + AFTER) / FALL, 1.0), count = 16.0, gain = 1.2})
	glyph(c, 0.0, FALL + AFTER, ROOD, GOLD, func(k): return spot + Vector3.UP * high.call(minf(k * (FALL + AFTER) / FALL, 1.0)), func(_k): return 4.2, func(k): return fade(k, 0.08, 0.35), {gain = 2.0})
	glyph(c, 0.0, FALL + AFTER, ROOD, PEARL, func(k): return spot + Vector3.UP * high.call(minf(k * (FALL + AFTER) / FALL, 1.0)) + Vector3.BACK * 0.05, func(_k): return 3.4, func(k): return fade(k, 0.08, 0.35) * 0.7, {gain = 1.6})
	column(c, 0.0, FALL, LIGHT, GOLD, spot, func(k): return Vector2(0.6, high.call(k) + 1.0), func(k): return 0.2 + 0.4 * k, {gain = 1.3, speed = -2.0})
	# It lands, and its shape is thrown across the ground in light.
	hit(c, FALL, GOLD, spot + Vector3.UP * 0.3, r * 0.9)
	cue(c, FALL, func(): world.explosion(at(c, spot + Vector3.UP * 0.4), r * 0.6, FxTheme.of(FxElement.HOLY), FxBurst.DOME))
	disc(c, FALL, AFTER, GLOW, GOLD, spot + Vector3.BACK * r * 0.15, func(_k): return 1.0, func(k): return (1.0 - k) * (1.0 - k), {gain = 2.0, stretch = Vector3(0.4, 1.0, r * 1.1)})
	disc(c, FALL, AFTER, GLOW, GOLD, spot + Vector3.BACK * r * 0.35, func(_k): return 1.0, func(k): return (1.0 - k) * (1.0 - k), {gain = 2.0, stretch = Vector3(r * 0.75, 1.0, 0.4)})
	column(c, FALL, AFTER, LIGHT, GOLD, spot, func(_k): return Vector2(r * 0.3, 11.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -2.5})
	mark_placed(c, FALL, 0.6, RAYS, PEARL, func(_k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 4.4), spot + Vector3.UP * 2.6 + Vector3.FORWARD * 0.1), func(k): return 1.0 - k, {progress = func(k): return out(k), count = 20.0, gain = 1.6})
	twinkle(c, 24, 0.0, FALL + 0.5, PEARL, func(): return within(spot, r * 0.7, 0.5, 5.0), 0.55)
	shine(c, spot + Vector3.UP, r * 1.8, GOLD.main, func(age): return 0.4 + 0.7 * age / FALL if age < FALL else 2.8 * maxf(0.0, 1.0 - (age - FALL) / AFTER))


func crown_of_light(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var head := Vector3.UP * 2.2
	mark(c, 0.0, LIFE, FILIGREE, GOLD, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.15), {count = 9.0, spin = 2.0, gain = 1.2})
	crown(c, 0.0, LIFE, GOLD, func(_k): return head, 0.5, 2.0)
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(0.55, 6.0), func(k): return fade(k, 0.08, 0.2) * 0.45, {gain = 1.3, speed = -1.5})
	drift(c, 26, 0.2, LIFE - 1.2, 1.2, GLINT, [GOLD, PEARL], func(): return head + Vector3(rand(-0.7, 0.7), rand(0.0, 0.8), rand(-0.7, 0.7)), func(): return Vector3.DOWN * rand(0.8, 1.5), 0.4, {sway = 0.1, tumble = false, gain = 1.7})
	disc(c, 0.2, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	shine(c, Vector3.UP * 1.5, r, GOLD.main, func(age): return 1.1 * fade(age / LIFE, 0.05, 0.12))


func rose_window(c: Cast, r: float) -> void:
	const DRAW := 0.6
	const LIFE := 3.2
	mark(c, 0.0, LIFE, WINDOW, GOLD, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.03, 0.2), {progress = func(k): return minf(k * LIFE / DRAW, 1.0), count = 12.0, spin = 0.5, gain = 1.8})
	mark_placed(c, DRAW, LIFE - DRAW, WINDOW, GLASS, func(k): return lay(Vector3.UP * 0.05, r * 0.98, Basis(Vector3.UP, -k * 0.8)), func(k): return fade(k, 0.1, 0.25) * 0.7, {progress = func(_k): return 1.0, count = 12.0, spin = 0.0, gain = 1.3})
	column(c, DRAW, LIFE - DRAW, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(r * 0.9, 9.0), func(k): return fade(k, 0.1, 0.25) * 0.3, {gain = 1.2, speed = -1.0})
	# Light stands up out of each pane in turn round the rose.
	var panes: Array[Tone] = [GOLD, ROSE, DAWN, PEARL]
	for i in 12:
		var foot: Vector3 = around((i + 0.5) * TAU / 12.0) * r * 0.7
		var start := DRAW + i * 0.07
		column(c, start, LIFE - start, LIGHT, panes[i % panes.size()], foot, func(k): return Vector2(r * 0.14, 3.4 * out(minf(k * 6.0, 1.0))), func(k): return fade(k, 0.03, 0.3) * 0.8, {gain = 1.5, speed = -2.0})
		glyph_pop(c, start, 0.35, GLINT, PEARL, foot + Vector3.UP * 0.4, 1.3, 1.7)
	disc(c, DRAW, 0.6, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.4})
	drift(c, 36, DRAW, LIFE - 1.3, 1.3, LEAFLET, [GOLD, ROSE, PEARL], func(): return within(Vector3.ZERO, r * 0.85, 0.1, 0.3), func(): return Vector3(rand(-0.2, 0.2), rand(0.9, 1.9), rand(-0.2, 0.2)), 0.3, {sway = 0.3, slim = 0.5})
	twinkle(c, 30, DRAW, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 3.0), 0.5)
	shine(c, Vector3.UP, r * 1.5, GOLD.main, func(age): return 1.2 * fade(age / LIFE, 0.1, 0.2))


func angel_choir(c: Cast, r: float) -> void:
	const LIFE := 3.4
	const ANGELS := 4
	var ring := r * 0.6
	mark(c, 0.0, LIFE, FILIGREE, GOLD, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.05, 0.2), {count = 12.0, spin = 1.0, gain = 1.2})
	mark(c, 0.0, LIFE, RIPPLES, GOLD, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.08, 0.2) * 0.6, {count = 3.0, spin = 0.8})
	for i in ANGELS:
		var phase := i * TAU / ANGELS
		var start := i * 0.12
		var life := LIFE - start
		var bob := float(i)
		var at_fn := func(k): return around(phase + k * life * 0.6) * ring + Vector3.UP * (2.4 + 0.15 * sin(k * life * 2.5 + bob))
		# Each a small robed figure of light, winged and haloed, singing.
		glyph(c, start, life, WRAITH, GOLD, at_fn, func(k): return 1.5 * out(minf(k * life / 0.3, 1.0)), func(k): return fade(k, 0.04, 0.12), {gain = 1.8, slim = 0.7})
		# Turned to the camera with the figure, so the wings sit on its back from any side.
		facing_mark(c, start, life, WINGS, PEARL, func(k): return at_fn.call(k) + Vector3.UP * 0.3, func(_k): return 1.15, func(k): return fade(k, 0.04, 0.12),
			{progress = func(k): return out(minf(k * life / 0.4, 1.0)) * (0.95 + 0.05 * sin(k * life * 6.0 + bob)), count = 6.0, gain = 1.7})
		disc_placed(c, start + 0.2, life - 0.2, BAND, GOLD, func(k): return lay(at_fn.call(k) + Vector3.UP * 0.75, 0.2), func(k): return fade(k, 0.05, 0.12), {band = 0.2, gain = 1.9})
		tube(c, start, life, LIGHT, GOLD, func(k): return [at_fn.call(k), FxKit.flat(at_fn.call(k))], func(_k): return 0.3, func(k): return fade(k, 0.1, 0.2) * 0.3, {speed = -1.0})
		for n in 6:
			var when_t := start + 0.5 + n * 0.4
			if when_t > LIFE - 0.9:
				break
			var from: Vector3 = at_fn.call((when_t - start) / life) + Vector3.UP * 0.3
			var drift_v := Vector3(rand(-0.4, 0.4), rand(0.7, 1.2), rand(-0.2, 0.4))
			glyph(c, when_t, 0.9, NOTE, GOLD if n % 2 == 0 else PEARL, func(k): return from + drift_v * k, func(k): return 0.5 + 0.2 * k, func(k): return fade(k, 0.1, 0.4), {gain = 1.8})
	for when_at in [0.4, 1.3, 2.2]:
		disc(c, when_at, 0.8, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.08, gain = 1.2})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(ring * 0.5, 8.0), func(k): return fade(k, 0.1, 0.2) * 0.35, {speed = -1.0})
	twinkle(c, 26, 0.2, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.8, 0.4, 3.4), 0.45)
	shine(c, Vector3.UP * 1.5, r * 1.4, GOLD.main, func(age): return 1.0 * fade(age / LIFE, 0.08, 0.15))


func sacred_shield(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var ward := Vector3(0.0, 1.7, r * 0.35)
	var half := r * 0.8
	mark(c, 0.0, LIFE, SCALES, GOLD, Vector3(0.0, 0.0, r * 0.35), func(_k): return half, func(k): return fade(k, 0.05, 0.15), {count = 9.0, spin = 1.0, gain = 1.2})
	wall_between(c, 0.1, LIFE - 0.1, 0, GOLD, Vector3(-half, 0.0, ward.z), Vector3(half, 0.0, ward.z), func(k): return 3.2 * out(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.03, 0.12) * 0.7, {crumble = func(k): return maxf(0.0, (k - 0.9) / 0.1), gain = 1.3})
	shield3(c, 0.0, LIFE, func(k): return ward + Vector3.BACK * 0.1 + Vector3.UP * 0.04 * sin(k * LIFE * 3.0), func(k): return 3.2 * overshoot(minf(k * LIFE / 0.25, 1.0)), func(k): return fade(k, 0.03, 0.1))
	mark_placed(c, 0.2, LIFE - 0.2, RAYS, GOLD, func(_k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 2.6), ward), func(k): return fade(k, 0.1, 0.15) * 0.5, {progress = func(k): return out(minf(k * 4.0, 1.0)), count = 18.0, spin = 1.0})
	flare_flash(c, 0.0, 0.35, STAR, GOLD, ward, 4.0)
	disc(c, 0.0, 0.5, SHOCK, GOLD, FxKit.flat(ward), func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3, stretch = Vector3(1.0, 1.0, 0.5)})
	# What strikes it breaks on it.
	# C# stepped t (0.6, then 0.4 at a time, while under LIFE - 0.4) in 32-bit floats, which
	# makes five blows, the last at 2.2; in 64-bit floats that loop makes six. Counted here.
	for n in 5:
		var t := 0.6 + n * 0.4
		var at_pos := ward + Vector3(rand(-half, half) * 0.8, rand(-1.2, 1.2), 0.15)
		line(c, t - 0.12, 0.12, CRIMSON, func(k): return at_pos + Vector3.BACK * 2.5 * (1.0 - k), func(_k): return Vector3.FORWARD * 1.2, 0.08, func(_k): return 0.9)
		glyph_pop(c, t, 0.3, GLINT, PEARL, at_pos, 1.6, 1.8)
		mark_placed(c, t, 0.4, RIPPLES, GOLD, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.3 + 1.1 * k)), at_pos), func(k): return 1.0 - k, {count = 1.5, spin = 0.0, gain = 1.5})
		for _j in 4:
			spark(c, t, 0.3, GOLD, at_pos, FxKit.jitter(3.0) + Vector3.BACK * 3.0, GRAVITY * 0.5, 0.05, 0.04)
	line(c, 0.1, LIFE - 0.1, GOLD, func(_k): return Vector3(0.0, 0.08, ward.z), func(_k): return Vector3.RIGHT * half * 2.0, 0.4, func(k): return fade(k, 0.05, 0.12) * 0.8)
	shine(c, ward, r * 1.4, GOLD.main, func(age): return 1.0 * fade(age / LIFE, 0.05, 0.1))


func pilgrim_star(c: Cast, r: float) -> void:
	const RISE := 0.6
	const LIFE := 3.2
	var spot := Vector3(0.0, 0.0, r * 0.45)
	var star := spot + Vector3.UP * 4.4
	mark(c, 0.0, LIFE, COMPASS, GOLD, spot, func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.2), {spin = 1.0, gain = 1.3})
	# A star climbs and hangs over the place.
	var at_fn := func(k): return spot.lerp(star, out(minf(k * LIFE / RISE, 1.0))) + Vector3.UP * 0.3
	glyph(c, 0.0, LIFE, STARLET, STELLAR, at_fn, func(k): return 1.3 + 0.12 * sin(k * LIFE * 6.0), func(k): return fade(k, 0.03, 0.15), {up = func(k): return Vector3(sin(k * LIFE * 0.8), cos(k * LIFE * 0.8), 0.0), gain = 2.1})
	glyph(c, 0.0, LIFE, GLINT, PEARL, at_fn, func(k): return 2.6 + 0.5 * sin(k * LIFE * 9.0), func(k): return fade(k, 0.03, 0.15), {gain = 1.7})
	flare(c, 0.0, LIFE, MOTE, STELLAR, at_fn, func(_k): return 3.0, func(k): return fade(k, 0.05, 0.15) * 0.45, 1.0)
	trail(c, 0.0, RISE, STELLAR, func(k): return at_fn.call(k * RISE / LIFE), 0.3, {tail = 0.5, gain = 1.4})
	tube(c, RISE, LIFE - RISE, LIGHT, STELLAR, func(_k): return [star, spot], func(_k): return 0.45, func(k): return fade(k, 0.1, 0.2) * 0.5, {speed = 1.0, gain = 1.3})
	disc(c, RISE, LIFE - RISE, GLOW, STELLAR, spot, func(_k): return 1.4, func(k): return fade(k, 0.1, 0.2) * 0.9, {gain = 1.4})
	# Lights along the way to it, lit one after another from the pilgrim's feet.
	for i in 7:
		var s := i / 7.0
		var stride := Vector3(0.25 * sin(i * 1.7), 0.0, -r * 0.5 + (spot.z + r * 0.5) * s)
		var start := RISE + i * 0.14
		var life := LIFE - start
		disc(c, start, life, GLOW, GOLD, stride, func(_k): return 0.3, func(k): return fade(k, 0.05, 0.25), {gain = 1.6})
		glyph(c, start, life, WISP, GOLD, func(_k): return stride + Vector3.UP * 0.35, func(k): return 0.5 * overshoot(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.03, 0.25), {gain = 1.7})
		mark(c, start, 0.5, RIPPLES, GOLD, stride, func(k): return 0.2 + 0.5 * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0})
	twinkle(c, 24, RISE, LIFE - 0.5, PEARL, func(): return spot.lerp(star, rand(0.0, 1.0)) + FxKit.jitter(0.5), 0.45)
	shine(c, spot + Vector3.UP, r * 1.4, STELLAR.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.15))


func blessed_rain(c: Cast, r: float) -> void:
	const LIFE := 3.2
	mark(c, 0.0, LIFE, SUNBURST, GOLD, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.2), {count = 16.0, spin = 0.8, gain = 1.1})
	disc(c, 0.0, LIFE, GLOW, GOLD, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.3)
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(r * 0.9, 6.0), func(k): return fade(k, 0.1, 0.2) * 0.2, {speed = -1.0})
	# Drops of light fall straight and slow; every so often one is a small cross.
	for i in 80:
		var spot: Vector3 = within(Vector3.ZERO, r * 0.95)
		var when_t: float = rand(0.0, LIFE - 0.9)
		const FALL := 0.5
		var holy := i % 6 == 0
		var at_fn := func(k): return spot + Vector3.UP * (0.2 + 4.0 * (1.0 - k))
		if holy:
			glyph(c, when_t, FALL, ROOD, PEARL, at_fn, func(_k): return 0.6, func(k): return fade(k, 0.15, 0.05), {gain = 1.9})
		else:
			line(c, when_t, FALL, GOLD if i % 2 == 0 else PEARL, at_fn, func(_k): return Vector3.UP * 0.5, 0.05, func(k): return fade(k, 0.15, 0.05) * 0.9)
		mark(c, when_t + FALL, 0.5, RIPPLES, GOLD, spot, func(k): return (0.3 if holy else 0.15) + (0.9 if holy else 0.5) * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0, gain = 1.5 if holy else 1.1})
		if holy:
			glyph_pop(c, when_t + FALL, 0.3, GLINT, PEARL, spot + Vector3.UP * 0.2, 1.2, 1.7)
			column(c, when_t + FALL, 0.5, LIGHT, GOLD, spot, func(k): return Vector2(0.2, 1.8 * out(k)), func(k): return 1.0 - k, {gain = 1.4, speed = 2.0})
	shine(c, Vector3.UP, r * 1.4, GOLD.main, func(age): return 0.9 * fade(age / LIFE, 0.1, 0.2))


func aureole(c: Cast, r: float) -> void:
	const LIFE := 3.2
	var back := Vector3(0.0, 1.9, -0.35)
	var upright: Basis = stand(Vector3.BACK)
	mark(c, 0.0, LIFE, FILIGREE, GOLD, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.15), {count = 9.0, spin = 2.0, gain = 1.2})
	# A sun of light standing behind the head, its rays turning slowly.
	var open := func(k): return overshoot(minf(k * LIFE / 0.35, 1.0))
	mark_placed(c, 0.0, LIFE, SUNBURST, GOLD, func(k): return Transform3D(upright * Basis.from_scale(Vector3.ONE * 1.5 * open.call(k)), back), func(k): return fade(k, 0.03, 0.12), {progress = func(_k): return 1.0, count = 16.0, spin = 2.0, gain = 1.9})
	mark_placed(c, 0.0, LIFE, RAYS, PEARL, func(k): return Transform3D(upright * Basis.from_scale(Vector3.ONE * 2.6 * open.call(k)), back + Vector3.FORWARD * 0.05), func(k): return fade(k, 0.05, 0.15) * 0.6, {progress = func(k): return minf(k * LIFE / 0.5, 1.0), count = 24.0, spin = 0.8, gain = 1.3})
	mark_placed(c, 0.15, LIFE - 0.15, FILIGREE, GOLD, func(k): return Transform3D(upright * Basis(Vector3.UP, -k * 2.0) * Basis.from_scale(Vector3.ONE * 0.95), back + Vector3.BACK * 0.04), func(k): return fade(k, 0.05, 0.12), {progress = func(_k): return 1.0, count = 8.0, spin = 0.0, gain = 1.7})
	disc_placed(c, 0.0, LIFE, GLOW, GOLD, func(_k): return Transform3D(upright * Basis.from_scale(Vector3.ONE * 1.3), back + Vector3.FORWARD * 0.08), func(k): return fade(k, 0.05, 0.12) * 0.5)
	flare_flash(c, 0.0, 0.4, STAR, GOLD, back, 4.0)
	disc(c, 0.0, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(0.6, 5.0), func(k): return fade(k, 0.08, 0.2) * 0.3, {speed = -1.2})
	twinkle(c, 30, 0.1, LIFE - 0.4, PEARL, func(): return back + Vector3(rand(-1.6, 1.6), rand(-1.3, 1.6), 0.15), 0.5)
	shine(c, Vector3.UP * 1.5, r, GOLD.main, func(age): return 1.1 * fade(age / LIFE, 0.05, 0.12))


func hallowed_cross(c: Cast, r: float) -> void:
	const DRAW := 0.5
	const LIFE := 3.2
	var arm := r * 0.85
	mark(c, 0.0, LIFE, FILIGREE, GOLD, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.04, 0.2), {count = 8.0, spin = 1.5, gain = 1.3})
	# Two bars of holy ground, drawn out from the middle, low walls of light along them.
	for bar in [Vector3.RIGHT, Vector3.BACK]:
		var across: Vector3 = bar.cross(Vector3.UP)
		var reach := func(k): return arm * out(minf(k * LIFE / DRAW, 1.0))
		disc_placed(c, 0.0, LIFE, GLOW, GOLD, func(k): return Transform3D(Basis(across * 0.55, Vector3.UP, bar * maxf(reach.call(k), 0.05)), Vector3.UP * LIFT), func(k): return fade(k, 0.03, 0.2), {gain = 1.9})
		for side in [-1.0, 1.0]:
			var edge: Vector3 = across * 0.5 * side
			wall(c, 0.0, LIFE, 0, GOLD, func(k): return [edge - bar * reach.call(k), edge + bar * reach.call(k)], func(_k): return 0.9, func(k): return fade(k, 0.03, 0.2) * 0.8, {gain = 1.3})
			line(c, 0.0, LIFE, PEARL, func(_k): return edge + Vector3.UP * 0.08, func(k): return bar * reach.call(k) * 2.0, 0.1, func(k): return fade(k, 0.03, 0.2))
		# A cross stands up at the end of each arm.
		for end in [-1.0, 1.0]:
			var tip: Vector3 = bar * arm * end
			glyph(c, DRAW, LIFE - DRAW, ROOD, GOLD, func(k): return tip + Vector3.UP * (0.9 + 0.05 * sin(k * 9.0 + end)), func(k): return 1.4 * overshoot(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.03, 0.2), {gain = 1.9})
			disc(c, DRAW, 0.4, SHOCK, GOLD, tip, func(k): return 1.3 * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.3})
			column(c, DRAW, LIFE - DRAW, LIGHT, GOLD, tip, func(_k): return Vector2(0.3, 5.0), func(k): return fade(k, 0.05, 0.3) * 0.5, {gain = 1.3, speed = -1.5})
	column(c, DRAW, LIFE - DRAW, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(0.6, 10.0), func(k): return fade(k, 0.05, 0.3) * 0.8, {gain = 1.6, speed = -2.0})
	flare_flash(c, DRAW, 0.35, STAR, GOLD, Vector3.UP * 0.6, 4.0)
	disc(c, DRAW, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	drift(c, 40, DRAW, LIFE - 1.2, 1.2, GLINT, [GOLD, PEARL], func(): return (Vector3.RIGHT if rand(0.0, 1.0) < 0.5 else Vector3.BACK) * rand(-arm, arm) + Vector3.UP * 0.2, func(): return Vector3.UP * rand(0.8, 1.8), 0.4, {tumble = false, gain = 1.7})
	shine(c, Vector3.UP, r * 1.6, GOLD.main, func(age): return 1.2 * fade(age / LIFE, 0.08, 0.2))


# ======== The Glory set (was FxSkillsGlory.cs) ========
# The fifth set's elements: fire with wings and fireworks, frost in snowflakes and
# chandeliers, storms of stars, quiet water, crystal and gold out of the earth, and the
# arcane (star maps, dials, prisms, an eclipse).

var _amethyst_block: ShaderMaterial = null
var _jade_block: ShaderMaterial = null
var _amber_block: ShaderMaterial = null
var _boulders = null
var _geode_half: ArrayMesh = null

## Lumps of rock: the first is the one a geode splits from.
var boulders: Array:
	get:
		if _boulders == null:
			_boulders = [FxProps.boulder(0), FxProps.boulder(1), FxProps.boulder(2)]
		return _boulders

var geode_half: ArrayMesh:
	get:
		if _geode_half == null:
			_geode_half = FxProps.boulder(0, true)
		return _geode_half

var amethyst_block: ShaderMaterial:
	get:
		if _amethyst_block == null:
			_amethyst_block = FxKit.crystal(Color(0.55, 0.3, 0.9), Color(0.95, 0.8, 1.0), 0.8, 0.2)
		return _amethyst_block

var jade_block: ShaderMaterial:
	get:
		if _jade_block == null:
			_jade_block = FxKit.crystal(Color(0.15, 0.7, 0.5), Color(0.8, 1.0, 0.9), 0.7, 0.15)
		return _jade_block

var amber_block: ShaderMaterial:
	get:
		if _amber_block == null:
			_amber_block = FxKit.crystal(Color(0.95, 0.6, 0.1), Color(1.0, 0.95, 0.6), 0.8, 0.25)
		return _amber_block


func glory(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.PHOENIX_RISE: phoenix_rise(c, r)
		FxSkill.SUN_FLARE: sun_flare(c, r)
		FxSkill.CANDLE_VIGIL: candle_vigil(c, r)
		FxSkill.EMBER_BUTTERFLIES: ember_butterflies(c, r)
		FxSkill.FIREWORK_BLOOM: firework_bloom(c, r)
		FxSkill.LAVA_LOTUS: lava_lotus(c, r)
		FxSkill.COMET_DANCE: comet_dance(c, r)
		FxSkill.DRAGON_SPIRAL: dragon_spiral(c, r)
		FxSkill.CINDER_FALL: cinder_fall(c, r)
		FxSkill.SNOWFALL_SANCTUM: snowfall_sanctum(c, r)
		FxSkill.FROST_LOTUS: frost_lotus(c, r)
		FxSkill.CHANDELIER_DROP: chandelier_drop(c, r)
		FxSkill.AURORA_VEIL: aurora_veil(c, r)
		FxSkill.DIAMOND_DUST: diamond_dust(c, r)
		FxSkill.MIRROR_SHARDS: mirror_shards(c, r)
		FxSkill.WINTER_WALTZ: winter_waltz(c, r)
		FxSkill.FROZEN_STAR: frozen_star(c, r)
		FxSkill.FROST_HEART: frost_heart(c, r)
		FxSkill.STAR_CALL: star_call(c, r)
		FxSkill.THUNDER_HALO: thunder_halo(c, r)
		FxSkill.VOLT_LATTICE: volt_lattice(c, r)
		FxSkill.STORM_WINGS: storm_wings(c, r)
		FxSkill.PLASMA_BLOOM: plasma_bloom(c, r)
		FxSkill.BALL_LIGHTNING_TRIO: ball_lightning_trio(c, r)
		FxSkill.ZEPHYR_RIBBONS: zephyr_ribbons(c, r)
		FxSkill.TEMPEST_CROWN: tempest_crown(c, r)
		FxSkill.LOTUS_POND: lotus_pond(c, r)
		FxSkill.RAIN_DANCE: rain_dance(c, r)
		FxSkill.KOI_STREAM: koi_stream(c, r)
		FxSkill.PEARL_BARRAGE: pearl_barrage(c, r)
		FxSkill.MIST_VEIL: mist_veil(c, r)
		FxSkill.MOON_TIDE: moon_tide(c, r)
		FxSkill.BUBBLE_STREAM: bubble_stream(c, r)
		FxSkill.FOUNTAIN_OF_LIFE: fountain_of_life(c, r)
		FxSkill.CRYSTAL_GARDEN: crystal_garden(c, r)
		FxSkill.GEODE_BURST: geode_burst(c, r)
		FxSkill.JADE_PILLARS: jade_pillars(c, r)
		FxSkill.GOLDEN_FISSURE: golden_fissure(c, r)
		FxSkill.DUNE_ROLLER: dune_roller(c, r)
		FxSkill.PEBBLE_ORBIT: pebble_orbit(c, r)
		FxSkill.AMBER_TOMB: amber_tomb(c, r)
		FxSkill.STAR_MAP: star_map(c, r)
		FxSkill.CLOCKWORK_REWIND: clockwork_rewind(c, r)
		FxSkill.PRISM_RAY: prism_ray(c, span)
		FxSkill.GRAVITY_LENS: gravity_lens(c, r)
		FxSkill.EYE_OF_INSIGHT: eye_of_insight(c, r)
		FxSkill.CHARM_HEART: charm_heart(c, span)
		FxSkill.RUNE_CASCADE: rune_cascade(c, r)
		FxSkill.NEBULA_BURST: nebula_burst(c, r)
		FxSkill.UMBRAL_ECLIPSE: umbral_eclipse(c, r)
		FxSkill.TIME_SHATTER: time_shatter(c, r)
		FxSkill.WISHING_STARS: wishing_stars(c, r)
		_: legend(skill, c, r, span)

# ---- Fire.

func phoenix_rise(c: Cast, r: float) -> void:
	const BURST := 0.3
	const LIFE := 2.4
	var spot := Vector3(0.0, 0.0, r * 0.15)
	mark(c, 0.0, LIFE, SUNBURST, FLAME, spot, func(_k): return r * 0.8, func(k): return fade(k, 0.04, 0.3), {count = 16.0, spin = 2.0, gain = 1.3})
	column(c, 0.0, BURST + 0.5, FIRE, FLAME, spot, func(k): return Vector2(r * 0.3, 5.0 * out(minf(k * 3.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.6, speed = 2.5})
	cue(c, BURST, func(): world.explosion(at(c, spot + Vector3.UP * 0.5), r * 0.7, fire_color(), FxBurst.FIRE))
	# The bird: wings of flame opening as it climbs, a bright body and a streaming tail.
	var body := func(k): return spot + Vector3.UP * (1.0 + 2.6 * out(k))
	var stood: Basis = stand(Vector3.BACK)
	var life := LIFE - BURST
	mark_placed(c, BURST, life, WINGS, FLAME, func(k): return Transform3D(stood * Basis.from_scale(Vector3.ONE * 3.3), body.call(k) + Vector3.UP * 0.5), func(k): return fade(k, 0.02, 0.25),
		{progress = func(k): return overshoot(minf(k * life / 0.4, 1.0)) * (0.93 + 0.07 * sin(k * life * 7.0)), count = 9.0, gain = 1.8})
	mark_placed(c, BURST, life, WINGS, GOLD, func(k): return Transform3D(stood * Basis.from_scale(Vector3.ONE * 2.3), body.call(k) + Vector3(0.0, 0.4, 0.05)), func(k): return fade(k, 0.02, 0.25) * 0.8,
		{progress = func(k): return out(minf(k * life / 0.5, 1.0)), count = 6.0, gain = 1.5})
	globe(c, "energy", ORB, BURST, life, SUN, body, func(_k): return 0.4, func(k): return fade(k, 0.02, 0.25), {gain = 1.7})
	flare(c, BURST, life, STAR, SUN, func(k): return body.call(k) + Vector3.UP * 0.5, func(_k): return 2.2, func(k): return fade(k, 0.02, 0.3))
	tube(c, BURST, life, FIRE, FLAME, func(k): return [body.call(k) + Vector3.DOWN * 2.2, body.call(k)], func(_k): return 0.3, func(k): return fade(k, 0.05, 0.3), {speed = -2.0, gain = 1.5})
	drift(c, 34, BURST, LIFE - 1.2, 1.2, PLUME, [FLAME, GOLD, EMBER], func(): return spot + Vector3(rand(-2.6, 2.6), rand(2.0, 4.2), rand(-0.4, 0.4)), func(): return Vector3(0.0, rand(-1.8, -1.0), 0.0), 0.5, {sway = 0.4, slim = 0.42, gain = 1.7})
	spray(c, BURST, FLAME, spot + Vector3.UP * 0.5, 30, 6.0, {up = 8.0, life = 0.7})
	disc(c, BURST, 0.5, SHOCK, FLAME, spot, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	shine(c, spot + Vector3.UP * 2.0, r * 1.8, FLAME.main, func(age): return 1.8 * fade(age / LIFE, 0.1, 0.3))


func sun_flare(c: Cast, r: float) -> void:
	const SWELL := 0.9
	const AFTER := 0.8
	var sun := Vector3(0.0, 1.6, r * 0.2)
	var ground := FxKit.flat(sun)
	mark(c, 0.0, SWELL + AFTER, CORONA, SUN, ground, func(k): return r * (0.8 + 0.5 * k), func(k): return fade(k, 0.08, 0.3), {spin = 3.0, count = 12.0, gain = 1.4})
	mark(c, 0.0, SWELL, SUNBURST, SUN, ground, func(_k): return r * 0.5, func(k): return fade(k, 0.08, 0.1), {count = 12.0, spin = 4.0, gain = 1.2})
	globe(c, "energy", ORB, 0.0, SWELL, SUN, func(_k): return sun, func(k): return 0.25 + 0.55 * k * k, func(_k): return 1.0, {gain = 1.7})
	mark_placed(c, 0.0, SWELL, CORONA, FLAME, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.6 + 1.2 * k * k) * 1.9), sun), func(k): return fade(k, 0.1, 0.05), {spin = 4.0, count = 10.0, gain = 1.6})
	for i in 24:
		var from: Vector3 = sun + FxKit.random_direction() * rand(2.0, 3.4)
		flare(c, rand(0.0, SWELL - 0.35), 0.35, MOTE, SUN, func(k): return from.lerp(sun, k * k), func(k): return 0.3 * (1.0 - 0.5 * k), func(_k): return 1.0)
	cue(c, SWELL, func(): world.explosion(at(c, sun), r * 0.9, SUN.main, FxBurst.FIRE))
	hit(c, SWELL, SUN, sun, r)
	mark(c, SWELL, AFTER, RAYS, SUN, ground, func(_k): return r * 1.7, func(k): return 1.0 - k, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 20.0, spin = 1.0, gain = 1.6})
	mark_placed(c, SWELL, 0.5, RAYS, GOLD, func(_k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 4.0), sun), func(k): return 1.0 - k, {progress = func(k): return out(k), count = 16.0, gain = 1.6})
	twinkle(c, 20, SWELL, SWELL + 0.4, GOLD, func(): return sun + FxKit.random_direction() * rand(0.6, 2.6), 0.7)
	shine(c, sun, r * 2.0, SUN.main, func(age): return 0.5 + 1.0 * age / SWELL if age < SWELL else 3.0 * maxf(0.0, 1.0 - (age - SWELL) / AFTER))


func candle_vigil(c: Cast, r: float) -> void:
	const CANDLES := 9
	const LIGHT1 := 0.11
	const FLARE1 := CANDLES * LIGHT1 + 0.3
	const AFTER := 0.9
	var ring := r * 0.7
	mark(c, 0.0, FLARE1 + AFTER, FILIGREE, FLAME, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 9.0, spin = 1.0, gain = 1.2})
	mark(c, 0.0, FLARE1 + AFTER, PENTACLE, EMBER, Vector3.ZERO, func(_k): return ring, func(k): return fade(k, 0.04, 0.3) * 0.8, {progress = func(k): return minf(k * (FLARE1 + AFTER) / FLARE1, 1.0), count = 9.0, spin = 0.5})
	for i in CANDLES:
		var spot: Vector3 = around(i * TAU / CANDLES) * ring
		var start := i * LIGHT1
		var life := FLARE1 - start
		glyph(c, start, life, WISP, FLAME, func(_k): return spot + Vector3.UP * 0.55, func(k): return 0.9 * overshoot(minf(k * life / 0.15, 1.0)), func(_k): return 1.0, {gain = 1.8})
		flare(c, start, life, MOTE, FLAME, func(_k): return spot + Vector3.UP * 0.4, func(_k): return 1.0, func(_k): return 0.6, 1.1)
		glyph_at(c, start, 0.25, GLINT, GOLD, spot + Vector3.UP * 0.6, 1.1, 1.6)
		disc(c, start, life + AFTER, GLOW, FLAME, spot, func(_k): return 0.55, func(k): return fade(k, 0.05, 0.3) * 0.8)
		column(c, FLARE1, AFTER, FIRE, FLAME, spot, func(k): return Vector2(0.34, 3.2 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.6, speed = 2.4})
	cue(c, FLARE1, func(): world.patch(at(c, Vector3.ZERO), ring * 1.1, 2.0, fire_color(), FxGround.FIRE))
	disc(c, FLARE1, 0.5, SHOCK, FLAME, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	flare_at(c, FLARE1, 0.3, STAR, FLAME, Vector3.UP * 0.8, 4.0)
	spray(c, FLARE1, FLAME, Vector3.UP * 0.3, 30, 5.0, {up = 7.0, life = 0.6})
	shine(c, Vector3.UP, r * 1.6, FLAME.main, func(age): return 0.3 + 0.9 * age / FLARE1 if age < FLARE1 else 2.4 * maxf(0.0, 1.0 - (age - FLARE1) / AFTER))


func ember_butterflies(c: Cast, r: float) -> void:
	const LIFE := 1.5
	var reach := r * 1.6
	var from := Vector3(0.0, 1.1, 0.3)
	var wings := [FLAME, EMBER, GOLD]
	flare_at(c, 0.0, 0.3, STAR, FLAME, from, 2.4)
	for i in 30:
		var to := Vector3(rand(-1.0, 1.0) * r * 0.55, rand(0.4, 1.8), reach * rand(0.7, 1.1))
		var bend := Vector3(rand(-1.4, 1.4), rand(-0.2, 1.2), 0.0)
		var start: float = rand(0.0, 0.55)
		var size: float = rand(0.45, 0.75)
		var flutter: float = rand(0.0, TAU)
		var tone: Tone = wings[i % wings.size()]
		var at_fn := func(k): return from.lerp(to, k) + bend * sin(k * PI) + Vector3.UP * 0.18 * sin(k * 22.0 + flutter)
		glyph(c, start, 0.85, FLUTTER, tone, at_fn, func(_k): return size, func(k): return fade(k, 0.12, 0.1), {up = func(k): return Vector3.UP + heading(at_fn, k, 0.5), gain = 1.9})
		trail(c, start, 0.85, tone, at_fn, 0.2, {tail = 0.25, style = 1, gain = 1.3})
		# Each burns out in a small pop where it lands.
		var pop := start + 0.85
		glyph_at(c, pop, 0.3, GLINT, GOLD, to, 1.3, 1.7)
		disc(c, pop, 0.3, SHOCK, FLAME, FxKit.flat(to), func(k): return 0.7 * out(k), func(k): return 1.0 - k, {band = 0.1})
		for j in 3:
			spark(c, pop, 0.35, FLAME, to, FxKit.jitter(2.5) + Vector3.UP * 2.0, GRAVITY * 0.6, 0.05, 0.04)
	cue(c, 0.8, func(): world.patch(at(c, Vector3(0.0, 0.0, reach * 0.9)), r * 0.55, 1.6, fire_color(), FxGround.FIRE))
	shine(c, Vector3(0.0, 1.0, reach * 0.6), reach, FLAME.main, func(age): return 1.3 * fade(age / LIFE, 0.1, 0.3))


func firework_bloom(c: Cast, r: float) -> void:
	const ROCKETS := 5
	const CLIMB := 0.45
	var spots = spread(ROCKETS, r * 0.75)
	for i in ROCKETS:
		var tone: Tone = PRISM[(i * 2 + 1) % PRISM.size()]
		var foot: Vector3 = spots[i]
		var top: Vector3 = foot + Vector3(rand(-0.4, 0.4), rand(2.6, 4.2), rand(-0.4, 0.4))
		var start := i * 0.28
		var at_fn := func(k): return foot.lerp(top, out(k))
		flare(c, start, CLIMB, STAR, GOLD, at_fn, func(_k): return 0.7, func(_k): return 1.0)
		trail(c, start, CLIMB, GOLD, at_fn, 0.16, {tail = 0.5})
		disc(c, start, 0.3, SHOCK, GOLD, foot, func(k): return 0.6 * out(k), func(k): return 1.0 - k, {band = 0.1})
		var pop := start + CLIMB
		flare_at(c, pop, 0.3, STAR, tone, top, 3.4)
		# A ball of stars thrown out evenly, sagging as they fade.
		for j in 30:
			var way := FxKit.random_direction()
			var speed: float = rand(3.2, 4.0)
			var life: float = rand(0.8, 1.1)
			var star := func(k): return top + way * speed * life * out(k) * 0.6 + Vector3.DOWN * 1.2 * k * k
			line(c, pop, life, tone, star, func(k): return heading(star, k, 0.5 * (1.0 - k) + 0.1), 0.06, func(k): return 1.0 - k * k)
			if j % 3 == 0:
				glyph_at(c, pop + life * 0.55, 0.4, GLINT, PEARL if j % 2 == 0 else tone, star.call(0.8), 0.9, 1.8)
		mark(c, pop, 0.6, RAYS, tone, FxKit.flat(top), func(_k): return 2.2, func(k): return (1.0 - k) * 0.7, {progress = func(k): return out(k), count = 14.0})
		shine(c, top, r, tone.main, func(age): return 2.0 * bump(age, pop, 0.7))


func lava_lotus(c: Cast, r: float) -> void:
	const OPEN := 0.6
	const ERUPT := 1.1
	const AFTER := 1.0
	const PETALS := 8
	mark(c, 0.0, ERUPT + AFTER, LOTUS, MAGMA, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.3), {progress = func(k): return minf(k * (ERUPT + AFTER) / OPEN, 1.0), count = 8.0, spin = 0.6, gain = 1.5})
	disc(c, 0.0, ERUPT + AFTER, CRACKS, MAGMA, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.4), {progress = func(k): return k * 0.7})
	disc(c, 0.0, ERUPT, GLOW, MAGMA, Vector3.ZERO, func(_k): return r * 0.8, func(k): return 0.2 + 0.6 * k)
	for i in PETALS:
		var way: Vector3 = around(i * TAU / PETALS)
		var life := ERUPT + AFTER - i * 0.03
		var open := func(k): return overshoot(minf(k * life / OPEN, 1.0))
		glyph(c, i * 0.03, life, LEAFLET, MAGMA if i % 2 == 0 else FLAME, func(k): return way * r * 0.42 * open.call(k) + Vector3.UP * 0.35, func(k): return r * 0.72 * open.call(k), func(k): return fade(k, 0.03, 0.25), {gain = 1.6, slim = 0.55, turn = func(_k): return face(way + Vector3.UP * 0.15, Vector3.UP)})
		var tip := way * r * 0.82
		column(c, ERUPT + i * 0.03, AFTER, FIRE, FLAME, tip, func(k): return Vector2(0.36, 3.0 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.6, speed = 2.4})
		disc(c, ERUPT + i * 0.03, 0.35, SHOCK, FLAME, tip, func(k): return 1.0 * out(k), func(k): return 1.0 - k, {band = 0.1})
	column(c, ERUPT, AFTER, FIRE, MAGMA, Vector3.ZERO, func(k): return Vector2(r * 0.3, 5.0 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.7, speed = 2.6})
	cue(c, ERUPT, func(): world.explosion(at(c, Vector3.UP * 0.4), r * 0.7, fire_color(), FxBurst.FIRE))
	cue(c, ERUPT, func(): world.patch(at(c, Vector3.ZERO), r * 0.85, 2.5, fire_color(), FxGround.INFERNO))
	spray(c, ERUPT, MAGMA, Vector3.UP * 0.3, 40, 6.0, {up = 9.0, life = 0.8, width = 0.1})
	shine(c, Vector3.UP, r * 1.8, FLAME.main, func(age): return 0.4 + 0.8 * age / ERUPT if age < ERUPT else 2.6 * maxf(0.0, 1.0 - (age - ERUPT) / AFTER))


func comet_dance(c: Cast, r: float) -> void:
	const LIFE := 2.8
	const COMETS := 3
	var ring := r * 0.55
	mark(c, 0.0, LIFE, FILIGREE, FLAME, Vector3.ZERO, func(_k): return ring * 1.25, func(k): return fade(k, 0.05, 0.15), {count = 9.0, spin = 4.0, gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, EMBER, Vector3.ZERO, func(_k): return ring * 1.2, func(k): return fade(k, 0.08, 0.15) * 0.4)
	for i in COMETS:
		var phase := i * TAU / COMETS
		var at_fn := func(k): return around(phase + k * LIFE * 3.6) * ring * (0.9 + 0.15 * sin(k * LIFE * 2.2 + phase)) + Vector3.UP * (1.0 + 0.45 * sin(k * LIFE * 3.3 + phase))
		globe(c, "energy", ORB, 0.0, LIFE, FLAME, at_fn, func(k): return 0.22 * overshoot(minf(k * LIFE / 0.25, 1.0)), func(k): return fade(k, 0.03, 0.1), {gain = 1.7})
		flare(c, 0.0, LIFE, STAR, FLAME, at_fn, func(_k): return 1.2, func(k): return fade(k, 0.03, 0.1))
		trail(c, 0.0, LIFE, FLAME, at_fn, 0.75, {tail = 0.12, style = 1, gain = 1.6})
		trail(c, 0.0, LIFE, GOLD, at_fn, 0.2, {tail = 0.09, gain = 1.3})
		for j in 14:
			var t: float = rand(0.2, LIFE - 0.3)
			spark(c, t, rand(0.3, 0.5), EMBER, at_fn.call(t / LIFE), FxKit.jitter(1.2) + Vector3.UP, GRAVITY * 0.4, 0.05, 0.04)
	shine(c, Vector3.UP, r * 1.2, FLAME.main, func(age): return 1.1 * fade(age / LIFE, 0.05, 0.1))


func dragon_spiral(c: Cast, r: float) -> void:
	const FLIGHT := 0.9
	const TAIL := 0.3
	var reach := r * 1.7
	var spine := func(s): return Vector3(0.0, 1.1, 0.4 + (reach - 0.4) * s)
	for i in 2:
		var phase := i * PI
		var path := func(s): return spine.call(s) + Vector3(cos(s * 14.0 + phase), sin(s * 14.0 + phase) * 0.7, 0.0) * (0.75 - 0.3 * s)
		var span := func(k):
			var head := minf(k * (FLIGHT + TAIL) / FLIGHT, 1.0)
			return [maxf(0.0, head - 0.4), head]
		ribbon(c, 0.0, FLIGHT + TAIL, 1, FLAME if i == 0 else EMBER, path, span, 0.9, func(_k): return 1.0, 1.7)
		ribbon(c, 0.0, FLIGHT + TAIL, 0, GOLD, path, span, 0.25, func(_k): return 1.0, 1.4)
		flare(c, 0.0, FLIGHT, STAR, FLAME, path, func(_k): return 1.2, func(_k): return 1.0)
	globe(c, "energy", ORB, 0.0, FLIGHT, SUN, spine, func(_k): return 0.3, func(_k): return 1.0, {gain = 1.7})
	for i in 7:
		var s := (i + 0.5) / 7.0
		mark_placed(c, s * FLIGHT, 0.4, RIPPLES, FLAME, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.6 + 1.2 * k)), spine.call(s)), func(k): return 1.0 - k, {count = 1.5, spin = 0.0, gain = 1.4})
		var spot := FxKit.flat(spine.call(s))
		cue(c, s * FLIGHT, func(): world.patch(at(c, spot), 0.8, 1.5, fire_color(), FxGround.FIRE))
	var end: Vector3 = spine.call(1.0)
	cue(c, FLIGHT, func(): world.explosion(at(c, end), r * 0.6, fire_color(), FxBurst.FIRE))
	hit(c, FLIGHT, FLAME, end, r * 0.7)
	spray(c, FLIGHT, FLAME, end, 30, 6.0, {up = 6.0, life = 0.6})
	shine(c, spine.call(0.5), reach, FLAME.main, func(age): return 1.3 + 1.4 * bump(age, FLIGHT, 0.5))


func cinder_fall(c: Cast, r: float) -> void:
	const LIFE := 3.0
	mark(c, 0.0, LIFE, CORONA, EMBER, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.2) * 0.8, {spin = 1.0, gain = 1.1})
	disc(c, 0.0, LIFE, GLOW, EMBER, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.35)
	cue(c, 0.4, func(): world.patch(at(c, Vector3.ZERO), r * 0.9, LIFE - 0.4, fire_color(), FxGround.FIRE))
	drift(c, 90, 0.0, LIFE - 1.3, 1.3, GLINT, [EMBER, FLAME, GOLD], func(): return within(Vector3.ZERO, r * 0.95, 2.6, 4.0), func(): return Vector3(rand(-0.3, 0.3), rand(-2.6, -1.6), rand(-0.3, 0.3)), 0.4, {sway = 0.3, tumble = false, gain = 1.7})
	drift(c, 26, 0.0, LIFE - 1.4, 1.4, PUFF, [SMOKE], func(): return within(Vector3.ZERO, r * 0.9, 0.2, 0.8), func(): return Vector3(0.2, rand(0.5, 1.1), 0.0), 1.3, {tumble = false, gain = 0.55})
	for i in 20:
		var spot := within(Vector3.ZERO, r * 0.9)
		var moment: float = rand(0.5, LIFE - 0.6)
		# Where a cinder lands a small column of fire catches and burns out.
		var tall: float = rand(0.7, 1.2)
		column(c, moment, 0.7, FIRE, EMBER if i % 3 == 0 else FLAME, spot, func(k): return Vector2(0.2, tall * out(minf(k * 5.0, 1.0))), func(k): return fade(k, 0.1, 0.5), {gain = 1.4, speed = 2.2})
		disc(c, moment, 0.9, GLOW, EMBER, spot, func(_k): return 0.45, func(k): return fade(k, 0.1, 0.5) * 0.8)
		disc(c, moment, 0.35, SHOCK, EMBER, spot, func(k): return 0.5 * out(k), func(k): return 1.0 - k, {band = 0.1})
	shine(c, Vector3.UP, r * 1.4, EMBER.main, func(age): return 0.9 * fade(age / LIFE, 0.1, 0.2))

# ---- Frost.

func snowfall_sanctum(c: Cast, r: float) -> void:
	const LIFE := 3.2
	mark(c, 0.0, LIFE, FROSTFLAKE, ICE, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.2), {spin = 2.0, gain = 1.4})
	mark(c, 0.0, LIFE, FILIGREE, ICE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.2) * 0.6, {count = 12.0, spin = -1.0})
	cue(c, 0.2, func(): world.patch(at(c, Vector3.ZERO), r * 0.95, LIFE - 0.2, frost_color(), FxGround.FROST))
	drift(c, 80, 0.0, LIFE - 1.5, 1.5, SNOW, [ICE, PEARL], func(): return within(Vector3.ZERO, r * 0.95, 2.6, 4.0), func(): return Vector3(rand(-0.3, 0.3), rand(-2.2, -1.4), rand(-0.3, 0.3)), 0.4, {sway = 0.35, tumble = false, gain = 1.6})
	twinkle(c, 40, 0.2, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.95, 0.05, 0.3), 0.5)
	column(c, 0.0, LIFE, LIGHT, ICE, Vector3.ZERO, func(_k): return Vector2(r * 0.9, 4.0), func(k): return fade(k, 0.1, 0.2) * 0.2, {speed = 1.0})
	shine(c, Vector3.UP, r * 1.4, ICE.main, func(age): return 0.8 * fade(age / LIFE, 0.1, 0.2))


func frost_lotus(c: Cast, r: float) -> void:
	const OPEN := 0.5
	const AFTER := 1.6
	const PETALS := 8
	mark(c, 0.0, OPEN + AFTER, LOTUS, ICE, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.3), {progress = func(k): return minf(k * (OPEN + AFTER) / OPEN, 1.0), count = 8.0, spin = 0.6, gain = 1.5})
	disc(c, 0.0, OPEN, GLOW, ICE, Vector3.ZERO, func(_k): return r * 0.8, func(k): return 0.2 + 0.5 * k)
	for i in PETALS:
		var way: Vector3 = around(i * TAU / PETALS)
		var tip := way * r * 0.8
		var mid := way * r * 0.45
		cue(c, OPEN, func(): world.spike(at(c, tip), c.root.basis * way, 1.5, FxSpike.ICE, 0.0))
		cue(c, OPEN - 0.12, func(): world.spike(at(c, mid), c.root.basis * way, 0.9, FxSpike.ICE, 0.0))
		glyph_at(c, OPEN, 0.4, GLINT, ICE, tip + Vector3.UP * 1.2, 1.3, 1.7)
	cue(c, OPEN, func(): world.explosion(at(c, Vector3.UP * 0.5), r * 0.55, frost_color(), FxBurst.FROST))
	cue(c, OPEN, func(): world.patch(at(c, Vector3.ZERO), r, 2.5, frost_color(), FxGround.FROST))
	disc(c, OPEN, 0.5, SHOCK, ICE, Vector3.ZERO, func(k): return r * 1.4 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	flare_at(c, OPEN, 0.35, STAR, ICE, Vector3.UP * 0.8, 4.4)
	drift(c, 30, OPEN, OPEN + 0.3, 1.2, SNOW, [ICE, PEARL], func(): return within(Vector3.ZERO, r * 0.8, 0.6, 2.0), func(): return around(rand(0.0, TAU)) * rand(0.3, 1.2) + Vector3.UP * rand(0.2, 1.0), 0.4, {gravity = 1.2, tumble = false, gain = 1.6})
	twinkle(c, 26, OPEN, OPEN + AFTER - 0.4, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 2.0), 0.55)
	shine(c, Vector3.UP, r * 1.6, ICE.main, func(age): return 0.4 if age < OPEN else 2.2 * maxf(0.0, 1.0 - (age - OPEN) / 0.9))


func chandelier_drop(c: Cast, r: float) -> void:
	const SHARDS := 7
	const HANG := 0.8
	const FALL := 0.22
	var spot := Vector3(0.0, 0.0, r * 0.2)
	var top := spot + Vector3.UP * 4.6
	mark(c, 0.0, HANG + FALL + 0.8, FROSTFLAKE, ICE, spot, func(_k): return r * 0.8, func(k): return fade(k, 0.04, 0.35), {gain = 1.3})
	mark_placed(c, 0.0, HANG + 0.1, FILIGREE, ICE, func(k): return lay(top, r * 0.55, Basis(Vector3.UP, k * 1.5)), func(k): return fade(k, 0.1, 0.1), {count = 7.0, gain = 1.6})
	flare(c, 0.0, HANG, STAR, ICE, func(_k): return top, func(k): return 1.4 + 0.8 * k, func(k): return fade(k, 0.1, 0.1))
	for i in SHARDS:
		var off: Vector3 = Vector3.ZERO if i == 0 else around(i * TAU / (SHARDS - 1)) * r * 0.5
		var long1 := 1.7 if i == 0 else 1.1
		var high := top + off + Vector3.DOWN * (0.3 if i == 0 else 0.9)
		var land := spot + off
		var drop := HANG + (0.12 if i == 0 else i * 0.02)
		# C# read the loop's i inside this pose after the loop had ended, so it is SHARDS there.
		prop(c, i * 0.05, drop - i * 0.05 + FALL, shard_mesh, ice_block, func(k):
			var t: float = k * (drop - SHARDS * 0.05 + FALL) + SHARDS * 0.05
			var fall := clampf((t - drop) / FALL, 0.0, 1.0)
			var grow: float = out(minf((t - SHARDS * 0.05) / 0.3, 1.0))
			return Transform3D(Basis(Vector3.RIGHT, PI) * Basis.from_scale(Vector3(1.1, long1 * grow / 0.41, 1.1)), high.lerp(land + Vector3.UP * long1 * 0.5, fall * fall) + Vector3.UP * 0.04 * sin(t * 5.0 + SHARDS))
		)
		line(c, 0.0, drop, ICE, func(_k): return (top + off * 0.3 + high) * 0.5 + Vector3.UP * 0.3, func(_k): return high + Vector3.UP * 0.6 - (top + off * 0.3), 0.03, func(k): return fade(k, 0.2, 0.05) * 0.7)
		glyph_at(c, rand(0.1, HANG - 0.3), 0.4, GLINT, PEARL, high + Vector3.DOWN * long1 * 0.4, 1.0, 1.7)
		var hit_at := drop + FALL
		hit(c, hit_at, ICE, land + Vector3.UP * 0.2, 1.1 if i == 0 else 0.6)
		disc(c, hit_at, 0.9, CRACKS, ICE, land, func(_k): return 0.7, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
		for j in 5:
			var v: Vector3 = around(rand(0.0, TAU)) * rand(1.5, 4.0) + Vector3.UP * rand(3.0, 6.0)
			var spin := FxKit.random_direction()
			prop(c, hit_at, 0.6, shard_mesh, ice_block, func(k): return Transform3D(Basis(spin, k * 6.0) * Basis.from_scale(Vector3(0.4, 0.7, 0.4) * (1.0 - k * 0.6)), land + v * k * 0.6 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.36))
	cue(c, HANG + FALL + 0.12, func(): world.patch(at(c, spot), r * 0.7, 2.0, frost_color(), FxGround.FROST))
	shine(c, spot + Vector3.UP, r * 1.5, ICE.main, func(age): return 0.5 if age < HANG else 0.5 + 1.8 * bump(age, HANG + FALL, 0.6))


func aurora_veil(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var half := r * 1.1
	var veils := [AURORA, FEY, MINT]
	for i in veils.size():
		var z := r * (0.25 + 0.4 * i)
		var phase := i * 2.1
		var tall := 3.6 - 0.5 * i
		wall(c, i * 0.2, LIFE - i * 0.2, 0, veils[i], func(k): return [Vector3(-half, 0.0, z + 0.35 * sin(k * 5.0 + phase)), Vector3(half, 0.0, z - 0.35 * sin(k * 4.0 + phase))],
			func(k): return tall * out(minf(k * LIFE / 0.5, 1.0)) * (1.0 + 0.08 * sin(k * 9.0 + phase)), func(k): return fade(k, 0.1, 0.3) * 0.9, {speed = 0.6, gain = 1.3})
		disc(c, i * 0.2, LIFE - i * 0.2, GLOW, veils[i], Vector3(0.0, 0.0, z), func(_k): return 1.0, func(k): return fade(k, 0.1, 0.3) * 0.45, {stretch = Vector3(half, 1.0, 0.6)})
	twinkle(c, 50, 0.2, LIFE - 0.5, PEARL, func(): return Vector3(rand(-half, half), rand(0.3, 3.4), r * rand(0.2, 1.1)), 0.5)
	drift(c, 26, 0.2, LIFE - 1.4, 1.4, SNOW, [AURORA, PEARL], func(): return Vector3(rand(-half, half), rand(2.4, 3.6), r * rand(0.2, 1.1)), func(): return Vector3.DOWN * rand(0.8, 1.4), 0.36, {tumble = false, gain = 1.5})
	shine(c, Vector3(0.0, 1.0, r * 0.6), r * 1.8, AURORA.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.25))


func diamond_dust(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var reach := r * 0.6
	disc(c, 0.0, LIFE, SWIRL, ICE, Vector3.ZERO, func(_k): return reach * 1.5, func(k): return fade(k, 0.08, 0.15) * 0.5, {spin = 3.0})
	mark(c, 0.0, LIFE, FROSTFLAKE, ICE, Vector3.ZERO, func(_k): return reach * 1.1, func(k): return fade(k, 0.05, 0.15), {spin = 4.0, gain = 1.2})
	for i in 90:
		var phase: float = rand(0.0, TAU)
		var far: float = reach * rand(0.5, 1.4)
		var high: float = rand(0.2, 2.6)
		var turn: float = rand(1.5, 3.0)
		var size: float = rand(0.3, 0.7)
		var at_fn := func(k): return around(phase + k * turn) * far + Vector3.UP * (high + 0.2 * sin(k * 6.0 + phase))
		glyph(c, rand(0.0, LIFE - 0.6), rand(0.4, 0.8), GEM if i % 5 == 0 else (SNOW if i % 5 == 1 else GLINT), PEARL if i % 3 == 0 else ICE, at_fn, func(k): return size * sin(k * PI), func(_k): return 1.0, {gain = 1.7})
	globe(c, "energy", SHELL, 0.0, LIFE, ICE, func(_k): return Vector3.UP * 1.2, func(_k): return reach * 1.3, func(k): return fade(k, 0.1, 0.15) * 0.3)
	shine(c, Vector3.UP, r, ICE.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.15))


func mirror_shards(c: Cast, r: float) -> void:
	const MIRRORS := 6
	const FORM := 0.5
	const FIRE1 := 0.9
	const AFTER := 0.6
	var spot := Vector3(0.0, 0.0, r * 0.15)
	var heart := spot + Vector3.UP * 1.1
	mark(c, 0.0, FIRE1 + AFTER, PENTACLE, ICE, spot, func(_k): return r * 0.8, func(k): return fade(k, 0.04, 0.3), {progress = func(k): return minf(k * (FIRE1 + AFTER) / FORM, 1.0), count = 6.0, spin = 1.0, gain = 1.3})
	var places: Array[Vector3] = []
	for i in MIRRORS:
		places.append(heart + around(i * TAU / MIRRORS) * r * 0.72)
	for i in MIRRORS:
		var here := places[i]
		var start := i * 0.06
		var life := FIRE1 + AFTER - start
		glyph(c, start, life, GEM, ICE if i % 2 == 0 else PEARL, func(k): return here + Vector3.UP * 0.1 * sin(k * life * 4.0 + start * 30.0), func(k): return 1.5 * overshoot(minf(k * life / 0.25, 1.0)), func(k): return fade(k, 0.02, 0.15), {gain = 1.8, turn = func(_k): return face(Vector3.UP, heart - here)})
		glyph_at(c, start, 0.3, GLINT, PEARL, here, 1.4, 1.7)
		# Light thrown from each mirror to the one opposite, through the middle.
		var other := places[(i + MIRRORS / 2) % MIRRORS]
		if i < MIRRORS / 2:
			tube(c, FIRE1 + i * 0.05, AFTER, BEAM, ICE, func(_k): return [here, other], func(k): return 0.09 * (1.0 - k * 0.6), func(k): return fade(k, 0.0, 0.6), {speed = 5.0, gain = 1.8})
		# And round the ring to the next.
		var next := places[(i + 1) % MIRRORS]
		tube(c, FORM + i * 0.06, FIRE1 + AFTER - FORM - i * 0.06, BEAM, AZURE, func(k): return [here, here.lerp(next, minf(k * 6.0, 1.0))], func(_k): return 0.035, func(k): return fade(k, 0.0, 0.3), {speed = 3.0, gain = 1.5})
	hit(c, FIRE1, ICE, heart, r * 0.8)
	cue(c, FIRE1, func(): world.explosion(at(c, heart), r * 0.5, frost_color(), FxBurst.FROST))
	glyph_at(c, FIRE1, 0.45, GEM, PEARL, heart, 2.6, 1.9)
	twinkle(c, 24, FORM, FIRE1 + AFTER - 0.3, PEARL, func(): return within(spot, r * 0.8, 0.4, 2.0), 0.55)
	shine(c, heart, r * 1.5, ICE.main, func(age): return 0.6 if age < FIRE1 else 2.2 * maxf(0.0, 1.0 - (age - FIRE1) / AFTER))


func winter_waltz(c: Cast, r: float) -> void:
	const LIFE := 2.8
	var reach := r * 0.5
	mark(c, 0.0, LIFE, FROSTFLAKE, ICE, Vector3.ZERO, func(_k): return reach * 1.3, func(k): return fade(k, 0.05, 0.15), {spin = 5.0, gain = 1.3})
	for i in 2:
		var phase := i * PI
		var path := func(s): return around(phase + s * 14.0) * reach * (0.75 + 0.35 * sin(s * 5.0)) + Vector3.UP * (0.3 + 2.4 * (0.5 - 0.5 * cos(s * 9.0)))
		ribbon(c, 0.0, LIFE, 0, ICE if i == 0 else PEARL, path, func(k): return [maxf(0.0, k - 0.14), k], 0.5, func(k): return fade(k, 0.02, 0.1), 1.6)
		glyph(c, 0.0, LIFE, SNOW, PEARL, path, func(_k): return 0.9, func(k): return fade(k, 0.03, 0.1), {gain = 1.8})
		flare(c, 0.0, LIFE, MOTE, ICE, path, func(_k): return 1.0, func(k): return fade(k, 0.03, 0.1) * 0.6)
	drift(c, 44, 0.0, LIFE - 1.2, 1.2, SNOW, [ICE, PEARL], func(): return within(Vector3.ZERO, reach * 1.3, 1.4, 3.0), func(): return Vector3(rand(-0.4, 0.4), rand(-1.6, -0.8), rand(-0.4, 0.4)), 0.34, {sway = 0.35, tumble = false, gain = 1.6})
	twinkle(c, 24, 0.0, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, reach * 1.2, 0.2, 2.6), 0.45)
	cue(c, 0.2, func(): world.patch(at(c, Vector3.ZERO), reach * 1.3, LIFE - 0.2, frost_color(), FxGround.FROST))
	shine(c, Vector3.UP, r, ICE.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.15))


func frozen_star(c: Cast, r: float) -> void:
	const FORM := 0.7
	const FALL := 0.2
	const AFTER := 1.0
	var spot := Vector3(0.0, 0.0, r * 0.2)
	var high := spot + Vector3.UP * 3.4
	var land := FORM + FALL
	mark(c, 0.0, land + AFTER, FROSTFLAKE, ICE, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.35), {progress = func(k): return minf(k * (land + AFTER) / FORM, 1.0), gain = 1.4})
	var at_fn := func(k):
		var t: float = k * land
		return high + Vector3.UP * 0.1 * sin(t * 8.0) if t < FORM else high.lerp(spot + Vector3.UP * 0.6, pow((t - FORM) / FALL, 2.0))
	glyph(c, 0.0, land, SNOW, ICE, at_fn, func(k): return 3.2 * overshoot(minf(k * land / FORM, 1.0)), func(_k): return 1.0, {gain = 1.9})
	glyph(c, 0.0, land, SNOW, PEARL, at_fn, func(k): return 1.8 * out(minf(k * land / FORM, 1.0)), func(_k): return 0.9, {gain = 1.6})
	flare(c, 0.0, land, STAR, ICE, at_fn, func(k): return 1.6 + k, func(_k): return 0.9)
	for i in 24:
		var from: Vector3 = high + FxKit.random_direction() * rand(2.0, 3.2)
		glyph(c, rand(0.0, FORM - 0.35), 0.35, GLINT, ICE, func(k): return from.lerp(high, k * k), func(k): return 0.5 * (1.0 - 0.4 * k), func(_k): return 1.0, {gain = 1.6})
	hit(c, land, ICE, spot + Vector3.UP * 0.3, r * 0.9)
	cue(c, land, func(): world.explosion(at(c, spot + Vector3.UP * 0.4), r * 0.7, frost_color(), FxBurst.FROST))
	cue(c, land, func(): world.patch(at(c, spot), r * 0.9, 2.5, frost_color(), FxGround.FROST))
	for i in 6:
		var way: Vector3 = around(i * TAU / 6.0)
		cue(c, land, func(): world.spike(at(c, spot + way * r * 0.55), c.root.basis * way, 1.4, FxSpike.ICE, 0.03))
		line(c, land, 0.5, ICE, func(k): return spot + way * r * 0.45 * out(k) + Vector3.UP * 0.1, func(k): return way * r * 0.9 * out(k), 0.3, func(k): return (1.0 - k) * (1.0 - k))
	drift(c, 30, land, land + 0.2, 1.1, SNOW, [ICE, PEARL], func(): return within(spot, r * 0.5, 0.5, 1.5), func(): return around(rand(0.0, TAU)) * rand(1.0, 3.0) + Vector3.UP * rand(1.0, 3.0), 0.4, {gravity = 3.0, tumble = false, gain = 1.6})
	shine(c, spot + Vector3.UP, r * 1.7, ICE.main, func(age): return 0.4 + 0.5 * age / land if age < land else 2.6 * maxf(0.0, 1.0 - (age - land) / AFTER))


func frost_heart(c: Cast, r: float) -> void:
	const BEAT := 2.2
	const AFTER := 0.7
	var heart := Vector3(0.0, 1.3, r * 0.15)
	var ground := FxKit.flat(heart)
	mark(c, 0.0, BEAT + AFTER, FROSTFLAKE, ICE, ground, func(_k): return r * 0.85, func(k): return fade(k, 0.04, 0.3), {spin = 1.5, gain = 1.3})
	var pulse := func(k): return 1.0 + 0.12 * pow(maxf(0.0, sin(k * BEAT * 7.0)), 3.0)
	prop(c, 0.0, BEAT, shard_mesh, ice_block, func(k): return Transform3D(Basis(Vector3.UP, k * 3.0) * Basis.from_scale(Vector3(2.6, 3.4, 2.6) * overshoot(minf(k * BEAT / 0.3, 1.0)) * pulse.call(k)), heart))
	globe(c, "energy", HEXES, 0.0, BEAT, ICE, func(_k): return heart, func(k): return 1.25 * out(minf(k * BEAT / 0.3, 1.0)) * pulse.call(k), func(k): return fade(k, 0.03, 0.03) * 0.8, {gain = 1.3})
	flare(c, 0.0, BEAT, STAR, ICE, func(_k): return heart, func(k): return 1.6 * pulse.call(k) * pulse.call(k), func(k): return fade(k, 0.05, 0.03))
	var t := 0.2
	while t < BEAT:
		disc(c, t, 0.6, SHOCK, ICE, ground, func(k): return r * 1.1 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1, gain = 1.2})
		t += TAU / 7.0
	for i in 5:
		var phase := i * TAU / 5.0
		var at_fn := func(k): return heart + around(phase + k * BEAT * 2.5) * r * 0.55 + Vector3.UP * 0.4 * sin(k * BEAT * 3.0 + phase)
		glyph(c, 0.0, BEAT, GEM, ICE if i % 2 == 0 else PEARL, at_fn, func(_k): return 0.7, func(k): return fade(k, 0.05, 0.05), {gain = 1.7})
	cue(c, 0.2, func(): world.patch(at(c, ground), r * 0.8, BEAT + AFTER, frost_color(), FxGround.FROST))
	cue(c, BEAT, func(): world.explosion(at(c, heart), r * 0.8, frost_color(), FxBurst.FROST))
	hit(c, BEAT, ICE, heart, r)
	glyph_at(c, BEAT, 0.5, SNOW, PEARL, heart, 4.0, 1.8)
	twinkle(c, 30, 0.1, BEAT + 0.3, PEARL, func(): return heart + FxKit.random_direction() * rand(0.6, r * 0.8), 0.5)
	shine(c, heart, r * 1.6, ICE.main, func(age): return 0.7 + 0.3 * sin(age * 7.0) if age < BEAT else 2.6 * maxf(0.0, 1.0 - (age - BEAT) / AFTER))

# ---- Storm.

func star_call(c: Cast, r: float) -> void:
	const STARS := 8
	const FALL := 0.4
	const EVERY := 0.13
	mark(c, 0.0, STARS * EVERY + FALL + 0.6, GALAXY, STORM, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.3), {count = 9.0, spin = 1.5, gain = 1.4})
	var spots = spread(STARS, r * 0.85)
	for i in STARS:
		var spot: Vector3 = spots[i] + Vector3.UP * 0.25
		var sky: Vector3 = spot + Vector3(rand(1.0, 3.0), 11.0, -4.0)
		var start := i * EVERY
		var tone: Tone = STELLAR if i % 3 == 0 else STORM
		var at_fn := func(k): return sky.lerp(spot, k * k)
		mark(c, start, FALL, RETICLE, tone, FxKit.flat(spot), func(_k): return 0.75, func(_k): return 0.8, {count = 6.0, spin = 4.0})
		flare(c, start, FALL, STAR, tone, at_fn, func(_k): return 1.6, func(_k): return 1.0, 1.6)
		trail(c, start, FALL, tone, at_fn, 0.4, {tail = 0.45, gain = 1.5})
		trail(c, start, FALL, PEARL, at_fn, 0.12, {tail = 0.6, gain = 1.2})
		hit(c, start + FALL, tone, spot, 0.9)
		glyph_at(c, start + FALL, 0.45, GLINT, PEARL, spot + Vector3.UP * 0.4, 2.2, 1.8)
		disc(c, start + FALL, 0.8, CRACKS, tone, FxKit.flat(spot), func(_k): return 0.6, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	twinkle(c, 30, 0.0, STARS * EVERY + FALL, PEARL, func(): return within(Vector3.ZERO, r, 0.5, 5.0), 0.5)
	shine(c, Vector3.UP, r * 1.6, STORM.main, func(age): return 1.3 * fade(age / (STARS * EVERY + FALL + 0.4), 0.1, 0.3))


func thunder_halo(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var ring := r * 0.5
	mark(c, 0.0, LIFE, RETICLE, CYAN, Vector3.ZERO, func(_k): return ring * 1.5, func(k): return fade(k, 0.05, 0.15), {count = 12.0, spin = 3.0, gain = 1.2})
	for i in 2:
		var tilt := 0.3 if i == 0 else -0.3
		var way := 1.0 if i == 0 else -1.0
		disc_placed(c, 0.0, LIFE, BAND, STORM if i == 0 else CYAN, func(k): return Transform3D(Basis(Vector3.UP, k * LIFE * 3.0 * way) * Basis(Vector3.RIGHT, tilt) * Basis.from_scale(Vector3.ONE * ring * 1.15 * overshoot(minf(k * LIFE / 0.3, 1.0))), Vector3.UP * 1.1),
			func(k): return fade(k, 0.03, 0.1), {band = 0.16, gain = 1.8})
	var t := 0.3
	while t < LIFE - 0.3:
		var angle: float = rand(0.0, TAU)
		var from: Vector3 = around(angle) * ring + Vector3.UP * 1.1
		var to: Vector3 = around(angle + rand(-0.4, 0.4)) * r * rand(0.8, 1.0)
		cue(c, t, func(): world.lightning([[at(c, from) - Vector3.UP * Fx.LINE_LIFT, at(c, to) - Vector3.UP * Fx.LINE_LIFT]], 0.14, 6, 0.5))
		glyph_at(c, t, 0.3, GLINT, CYAN, to + Vector3.UP * 0.2, 1.3, 1.7)
		disc(c, t, 0.3, SHOCK, CYAN, to, func(k): return 0.8 * out(k), func(k): return 1.0 - k, {band = 0.1})
		t += 0.22
	for i in 4:
		bolt(c, rand(0.0, LIFE - 0.3), 0.3, CYAN, around(rand(0.0, TAU)) * ring + Vector3.UP * 1.1, around(rand(0.0, TAU)) * ring + Vector3.UP * 1.1, 0.05, 5, 0.2)
	twinkle(c, 20, 0.0, LIFE - 0.4, CYAN, func(): return around(rand(0.0, TAU)) * ring * 1.1 + Vector3.UP * rand(0.7, 1.5), 0.5, 0.3)
	shine(c, Vector3.UP, r * 1.2, CYAN.main, func(age): return (1.0 + 0.3 * sin(age * 23.0)) * fade(age / LIFE, 0.05, 0.1))


func volt_lattice(c: Cast, r: float) -> void:
	const LIFE := 2.8
	const NODES := 6
	mark(c, 0.0, LIFE, COMB, CYAN, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.2), {count = 8.0, spin = 1.5, gain = 1.3})
	disc(c, 0.0, LIFE, GLOW, CYAN, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.25)
	var nodes: Array[Vector3] = []
	for i in NODES:
		nodes.append(around(i * TAU / NODES) * r * 0.72 + Vector3.UP * 0.9)
	nodes.append(Vector3.UP * 1.3)
	for i in nodes.size():
		var here := nodes[i]
		var start := i * 0.05
		# C# read the loop's i inside this lambda after the loop had ended (i == 7, never NODES),
		# so every node, the middle one too, is the small size.
		globe(c, "energy", ORB, start, LIFE - start, CYAN, func(_k): return here, func(k): return 0.17 * overshoot(minf(k * 8.0, 1.0)), func(k): return fade(k, 0.02, 0.1), {gain = 1.7})
		flare(c, start, LIFE - start, STAR, CYAN, func(_k): return here, func(k): return 0.9 + 0.2 * sin(k * 60.0 + start * 50.0), func(k): return fade(k, 0.02, 0.1))
		column(c, start, LIFE - start, BEAM, CYAN, FxKit.flat(here), func(_k): return Vector2(0.03, here.y), func(k): return fade(k, 0.05, 0.1) * 0.6, {speed = 3.0})
	var t := 0.35
	while t < LIFE - 0.3:
		var a := int(randi() % nodes.size())
		var b := (a + 1 + int(randi() % (nodes.size() - 1))) % nodes.size()
		var p := nodes[a]
		var q := nodes[b]
		cue(c, t, func(): world.lightning([[at(c, p) - Vector3.UP * Fx.LINE_LIFT, at(c, q) - Vector3.UP * Fx.LINE_LIFT]], 0.13, 5, 0.5))
		glyph_at(c, t, 0.25, GLINT, PEARL, q, 1.2, 1.7)
		t += 0.16
	shine(c, Vector3.UP, r * 1.5, CYAN.main, func(age): return (1.0 + 0.25 * sin(age * 31.0)) * fade(age / LIFE, 0.05, 0.15))


func storm_wings(c: Cast, r: float) -> void:
	const LIFE := 2.8
	wing_pair(c, 0.0, LIFE, STORM, Vector3(0.0, 2.1, -0.25), 2.9, 1.7)
	mark(c, 0.0, LIFE, RETICLE, STORM, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.15), {count = 10.0, spin = 3.0, gain = 1.2})
	flare_at(c, 0.0, 0.4, STAR, STORM, Vector3.UP * 1.6, 4.0)
	disc(c, 0.0, 0.5, SHOCK, STORM, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	var t := 0.4
	while t < LIFE - 0.3:
		var side := 1.0 if int(t / 0.3) % 2 == 0 else -1.0
		var tip := Vector3(side * rand(1.2, 2.6), rand(2.2, 3.6), -0.25)
		var land := Vector3(side * rand(1.0, r * 0.8), 0.0, rand(-0.5, 1.0))
		cue(c, t, func(): world.lightning([[at(c, tip) - Vector3.UP * Fx.LINE_LIFT, at(c, land)]], 0.15, 6, 0.6))
		disc(c, t, 0.3, SHOCK, STORM, land, func(k): return 0.9 * out(k), func(k): return 1.0 - k, {band = 0.1})
		glyph_at(c, t, 0.3, GLINT, PEARL, land + Vector3.UP * 0.2, 1.4, 1.7)
		t += 0.3
	for i in 26:
		var side := 1.0 if i % 2 == 0 else -1.0
		var from := Vector3(side * rand(0.3, 2.6), rand(1.2, 3.6), -0.2)
		line(c, rand(0.0, LIFE - 0.5), 0.5, PEARL if i % 3 == 0 else STORM, func(k): return from + Vector3(side * 1.2, -0.4, 1.0) * k, func(_k): return Vector3(side * 0.6, -0.2, 0.5), 0.05, func(k): return fade(k, 0.2, 0.4))
	twinkle(c, 22, 0.1, LIFE - 0.5, PEARL, func(): return Vector3(rand(-2.6, 2.6), rand(0.6, 3.6), rand(-0.4, 0.4)), 0.5)
	shine(c, Vector3.UP * 1.5, r * 1.4, STORM.main, func(age): return (1.2 + 0.3 * sin(age * 27.0)) * fade(age / LIFE, 0.06, 0.15))


func plasma_bloom(c: Cast, r: float) -> void:
	const SWELL := 1.5
	const AFTER := 0.6
	const PETALS := 8
	var heart := Vector3(0.0, 1.2, r * 0.15)
	var ground := FxKit.flat(heart)
	mark(c, 0.0, SWELL + AFTER, LOTUS, CYAN, ground, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 8.0, spin = 1.5, gain = 1.4})
	globe(c, "energy", ORB, 0.0, SWELL, CYAN, func(_k): return heart, func(k): return 0.25 + 0.4 * k, func(_k): return 1.0, {gain = 1.7})
	globe(c, "energy", SHELL, 0.0, SWELL, FEY, func(_k): return heart, func(k): return 0.4 + 0.6 * k, func(_k): return 0.6, {gain = 1.2})
	flare(c, 0.0, SWELL, STAR, CYAN, func(_k): return heart, func(k): return 1.5 + k + 0.3 * sin(k * 80.0), func(_k): return 1.0)
	for i in PETALS:
		var tip: Vector3 = ground + around(i * TAU / PETALS) * r * 0.85 + Vector3.UP * 0.1
		for j in 4:
			bolt(c, 0.15 + j * 0.32 + i * 0.04, 0.22, CYAN if j % 2 == 0 else FEY, heart, tip, 0.06, 6, 0.3)
		# C# read the loop's i inside this lambda after the loop had ended: it is PETALS there.
		glyph(c, 0.15 + i * 0.04, SWELL - 0.2, GLINT, CYAN, func(_k): return tip, func(k): return 0.9 + 0.3 * sin(k * 40.0 + PETALS), func(k): return fade(k, 0.1, 0.1), {gain = 1.6})
	cue(c, SWELL, func(): world.explosion(at(c, heart), r * 0.8, FxTheme.of(FxElement.LIGHTNING), FxBurst.LIGHTNING))
	hit(c, SWELL, CYAN, heart, r)
	mark(c, SWELL, AFTER, LOTUS, PEARL, ground, func(k): return r * 0.9 * (1.0 + 0.25 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, count = 8.0, gain = 1.6})
	shine(c, heart, r * 1.6, CYAN.main, func(age): return 0.8 + 0.5 * age / SWELL if age < SWELL else 2.6 * maxf(0.0, 1.0 - (age - SWELL) / AFTER))


func ball_lightning_trio(c: Cast, r: float) -> void:
	const ROLL := 1.1
	var reach := r * 1.6
	var ball := func(i, k): return Vector3((i - 1) * 1.1 + 0.5 * sin(k * 9.0 + i * 2.1), 0.9 + 0.2 * sin(k * 14.0 + i), 0.5 + (reach - 0.5) * k)
	for i in 3:
		var mine := i
		var at_fn := func(k): return ball.call(mine, k)
		globe(c, "energy", ORB, 0.0, ROLL, STORM, at_fn, func(_k): return 0.36, func(k): return fade(k, 0.05, 0.02), {gain = 1.7})
		globe(c, "energy", HEXES, 0.0, ROLL, CYAN, at_fn, func(_k): return 0.5, func(k): return fade(k, 0.05, 0.02) * 0.7)
		flare(c, 0.0, ROLL, STAR, STORM, at_fn, func(k): return 1.5 + 0.3 * sin(k * 70.0), func(_k): return 1.0)
		trail(c, 0.0, ROLL, STORM, at_fn, 0.5, {tail = 0.2, gain = 1.3})
		disc_placed(c, 0.0, ROLL, GLOW, STORM, func(k): return lay(FxKit.flat(at_fn.call(k)), 0.9), func(_k): return 0.6)
		var end: Vector3 = at_fn.call(1.0)
		cue(c, ROLL, func(): world.explosion(at(c, end), 1.0, FxTheme.of(FxElement.LIGHTNING), FxBurst.LIGHTNING))
		hit(c, ROLL, STORM, end, 0.9)
	var t := 0.1
	while t < ROLL - 0.1:
		var a := int(t / 0.11) % 3
		var b := (a + 1) % 3
		var k := t / ROLL
		bolt(c, t, 0.12, CYAN, ball.call(a, k), ball.call(b, k), 0.06, 5, 0.2)
		t += 0.11
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, STORM.main, func(age): return 1.2 + 1.4 * bump(age, ROLL, 0.5))


func zephyr_ribbons(c: Cast, r: float) -> void:
	const LIFE := 2.6
	var reach := r * 0.5
	var winds := [WIND, MINT, PEARL, WIND]
	mark(c, 0.0, LIFE, RIPPLES, WIND, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.08, 0.2) * 0.7, {count = 3.0, spin = 1.2})
	disc(c, 0.0, LIFE, SWIRL, WIND, Vector3.ZERO, func(_k): return reach * 1.6, func(k): return fade(k, 0.08, 0.15) * 0.6, {spin = 8.0})
	for i in winds.size():
		var phase := i * TAU / winds.size()
		var start := i * 0.32
		# Each winds once from the ground to overhead, one starting after another.
		var path := func(s): return around(phase + s * 11.0) * reach * (0.6 + 0.5 * s) + Vector3.UP * (0.2 + 2.8 * s)
		ribbon(c, start, LIFE - start, 0, winds[i], path, func(k): return [maxf(0.0, k - 0.3), k], 0.42, func(k): return fade(k, 0.02, 0.15), 1.4)
	drift(c, 24, 0.0, LIFE - 1.0, 1.0, LEAFLET, [LEAF, MINT, HONEY], func(): return within(Vector3.ZERO, reach * 1.2, 0.2, 1.2), func(): return around(rand(0.0, TAU)) * 1.2 + Vector3.UP * rand(1.0, 2.0), 0.3, {sway = 0.5, slim = 0.5})
	for i in 24:
		var phase: float = rand(0.0, TAU)
		var high: float = rand(0.2, 2.6)
		var at_fn := func(k): return around(phase + k * 4.0) * reach * 1.2 + Vector3.UP * (high + 0.5 * k)
		line(c, rand(0.0, LIFE - 0.5), 0.5, WIND, at_fn, func(k): return heading(at_fn, k, 0.9), 0.05, func(k): return fade(k, 0.2, 0.3) * 0.8)
	shine(c, Vector3.UP, r, WIND.main, func(age): return 0.8 * fade(age / LIFE, 0.06, 0.15))


func tempest_crown(c: Cast, r: float) -> void:
	const POINTS := 6
	const EVERY := 0.1
	const FINAL := POINTS * EVERY + 0.25
	mark(c, 0.0, FINAL + 0.8, PENTACLE, STORM, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.03, 0.35), {progress = func(k): return minf(k * (FINAL + 0.8) / 0.5, 1.0), count = 6.0, spin = 1.0, gain = 1.4})
	for i in POINTS:
		var spot: Vector3 = around(i * TAU / POINTS) * r * 0.8
		var moment := i * EVERY
		var sky: Vector3 = spot + Vector3(rand(-1.0, 1.0), 12.0, rand(-1.0, 1.0))
		cue(c, moment, func(): world.lightning([[at(c, sky), at(c, spot)]], 0.2, 8, 1.0))
		hit(c, moment, STORM, spot + Vector3.UP * 0.2, 0.9)
		column(c, moment, FINAL - moment + 0.5, BEAM, STORM, spot, func(_k): return Vector2(0.06, 2.2), func(k): return fade(k, 0.02, 0.3), {speed = 4.0, gain = 1.5})
		glyph(c, moment, FINAL - moment + 0.5, GLINT, PEARL, func(_k): return spot + Vector3.UP * 2.2, func(k): return 1.0 + 0.3 * sin(k * 50.0), func(k): return fade(k, 0.02, 0.3), {gain = 1.7})
		disc(c, moment, 1.0, CRACKS, STORM, spot, func(_k): return 0.7, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	var sky0 := Vector3(0.0, 14.0, 0.0)
	cue(c, FINAL, func(): world.lightning([[at(c, sky0), at(c, Vector3.ZERO)]], 0.3, 12, 1.8))
	cue(c, FINAL, func(): world.explosion(at(c, Vector3.UP * 0.5), r * 0.7, FxTheme.of(FxElement.LIGHTNING), FxBurst.LIGHTNING))
	hit(c, FINAL, STORM, Vector3.UP * 0.3, r * 1.1)
	column(c, FINAL, 0.6, LIGHT, STORM, Vector3.ZERO, func(_k): return Vector2(r * 0.3, 12.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -3.0})
	shine(c, Vector3.UP, r * 1.8, STORM.main, func(age): return 1.2 if age < FINAL else 3.0 * maxf(0.0, 1.0 - (age - FINAL) / 0.6))

# ---- Water.

func lotus_pond(c: Cast, r: float) -> void:
	const LIFE := 3.4
	mark(c, 0.0, LIFE, CAUSTICS, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2), {count = 7.0, spin = 1.0, gain = 1.3})
	disc(c, 0.0, LIFE, GLOW, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.45)
	mark(c, 0.0, LIFE, RIPPLES, FOAM, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.5, {count = 3.0, spin = 0.4})
	var pads = spread(6, r * 0.75)
	pads.append(Vector3.ZERO)
	for i in pads.size():
		var pad: Vector3 = pads[i]
		var start := 0.2 + i * 0.12
		var life := LIFE - start
		var size: float = 0.9 if i == pads.size() - 1 else rand(0.45, 0.65)
		var tone: Tone = PETAL if i % 2 == 0 else PEARL
		mark_placed(c, start, life, LOTUS, tone, func(k): return lay(pad + Vector3.UP * 0.06, size * overshoot(minf(k * life / 0.4, 1.0)), Basis(Vector3.UP, k * 0.6)), func(k): return fade(k, 0.02, 0.2), {progress = func(_k): return 1.0, count = 7.0, gain = 1.6})
		flare(c, start, life, MOTE, HONEY, func(_k): return pad + Vector3.UP * 0.15, func(_k): return size * 0.9, func(k): return fade(k, 0.1, 0.2) * 0.7)
		mark(c, start, 0.7, RIPPLES, FOAM, pad, func(k): return size * (1.0 + 1.4 * k), func(k): return 1.0 - k, {count = 2.0, spin = 0.0})
	drift(c, 30, 0.4, LIFE - 1.3, 1.3, GLINT, [FOAM, PEARL, PETAL], func(): return within(Vector3.ZERO, r * 0.9, 0.1, 0.3), func(): return Vector3.UP * rand(0.5, 1.2), 0.4, {tumble = false, gain = 1.6})
	shine(c, Vector3.UP, r * 1.4, SEA.main, func(age): return 0.8 * fade(age / LIFE, 0.1, 0.2))


func rain_dance(c: Cast, r: float) -> void:
	const LIFE := 3.0
	mark(c, 0.0, LIFE, CAUSTICS, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.7, {count = 6.0, spin = 1.0})
	disc(c, 0.0, LIFE, GLOW, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.3)
	var slant := Vector3(0.25, -1.0, 0.1).normalized()
	for i in 90:
		var spot := within(Vector3.ZERO, r * 0.95)
		var moment: float = rand(0.0, LIFE - 0.5)
		const FALL := 0.22
		var from := spot - slant * 5.0
		line(c, moment, FALL, FOAM if i % 3 == 0 else SEA, func(k): return from.lerp(spot, k) - slant * 0.4, func(_k): return slant * 0.9, 0.035, func(_k): return 0.9)
		if i % 2 == 0:
			mark(c, moment + FALL, 0.45, RIPPLES, FOAM, spot, func(k): return 0.15 + 0.5 * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0, gain = 1.2})
			spark(c, moment + FALL, 0.25, FOAM, spot, Vector3(rand(-0.6, 0.6), 2.2, rand(-0.6, 0.6)), GRAVITY, 0.04, 0.03)
	twinkle(c, 20, 0.2, LIFE - 0.5, FOAM, func(): return within(Vector3.ZERO, r * 0.9, 0.05, 0.2), 0.4)
	shine(c, Vector3.UP, r * 1.3, SEA.main, func(age): return 0.7 * fade(age / LIFE, 0.1, 0.25))


func koi_stream(c: Cast, r: float) -> void:
	const LIFE := 3.2
	var ring := r * 0.5
	mark(c, 0.0, LIFE, CAUSTICS, SEA, Vector3.ZERO, func(_k): return ring * 1.7, func(k): return fade(k, 0.08, 0.15), {count = 6.0, spin = 1.5, gain = 1.2})
	mark(c, 0.0, LIFE, RIPPLES, FOAM, Vector3.ZERO, func(_k): return ring * 1.7, func(k): return fade(k, 0.08, 0.15) * 0.5, {count = 3.0, spin = 0.6})
	var koi := [DAWN, PEARL]
	for i in koi.size():
		var phase := i * PI
		# Each swims a circle, its body flexing, a tail-flick wider than its head.
		var path := func(s): return around(phase + s * 13.0) * ring * (1.0 + 0.12 * sin(s * 60.0 + phase)) + Vector3.UP * (0.5 + 0.15 * sin(s * 9.0 + phase))
		ribbon(c, 0.0, LIFE, 0, koi[i], path, func(k): return [maxf(0.0, k - 0.085), k], 0.75, func(k): return fade(k, 0.02, 0.08), 1.7)
		ribbon(c, 0.0, LIFE, 0, GOLD if i == 0 else ROSE, path, func(k): return [maxf(0.0, k - 0.05), maxf(0.0, k - 0.012)], 0.4, func(k): return fade(k, 0.02, 0.08), 1.4)
		globe(c, "energy", ORB, 0.0, LIFE, koi[i], path, func(_k): return 0.2, func(k): return fade(k, 0.02, 0.08), {gain = 1.6})
		glyph(c, 0.0, LIFE, LEAFLET, koi[i], func(k): return path.call(maxf(0.0, k - 0.095)), func(_k): return 0.7, func(k): return fade(k, 0.04, 0.08), {up = func(k): return -heading(path, maxf(0.0, k - 0.095), 1.0), gain = 1.4, slim = 0.8})
		for j in 12:
			var s := (j + 0.5) / 12.0
			mark(c, s * LIFE, 0.6, RIPPLES, FOAM, FxKit.flat(path.call(s)), func(k): return 0.25 + 0.6 * k, func(k): return (1.0 - k) * 0.8, {count = 2.0, spin = 0.0})
	drift(c, 22, 0.2, LIFE - 1.1, 1.1, BUBBLE, [FOAM], func(): return within(Vector3.ZERO, ring * 1.3, 0.1, 0.5), func(): return Vector3.UP * rand(0.6, 1.2), 0.2, {tumble = false, gain = 1.4})
	shine(c, Vector3.UP, r, SEA.main, func(age): return 0.8 * fade(age / LIFE, 0.06, 0.15))


func pearl_barrage(c: Cast, r: float) -> void:
	const PEARLS := 7
	const FLIGHT := 0.55
	const EVERY := 0.08
	var reach := r * 1.5
	var from := Vector3(0.0, 1.3, 0.3)
	for i in PEARLS:
		var land := Vector3(rand(-1.0, 1.0) * r * 0.5, 0.2, reach * rand(0.65, 1.05))
		var start := i * EVERY
		var at_fn := func(k): return from.lerp(land, k) + Vector3.UP * 2.0 * sin(k * PI)
		globe(c, "energy", ORB, start, FLIGHT, PEARL, at_fn, func(_k): return 0.2, func(_k): return 1.0, {gain = 1.7})
		glyph(c, start, FLIGHT, BUBBLE, FOAM, at_fn, func(_k): return 0.7, func(_k): return 1.0, {gain = 1.5})
		trail(c, start, FLIGHT, FOAM, at_fn, 0.24, {tail = 0.35})
		var pop := start + FLIGHT
		var ground := FxKit.flat(land)
		glyph(c, pop, 0.35, BUBBLE, FOAM, func(_k): return land + Vector3.UP * 0.3, func(k): return 0.6 + 2.2 * out(k), func(k): return 1.0 - k, {gain = 1.6})
		mark(c, pop, 0.7, RIPPLES, FOAM, ground, func(k): return 0.4 + 1.2 * k, func(k): return 1.0 - k, {count = 2.5, spin = 0.0, gain = 1.3})
		disc(c, pop, 0.35, SHOCK, SEA, ground, func(k): return 1.2 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.2})
		glyph_at(c, pop, 0.3, GLINT, PEARL, land + Vector3.UP * 0.3, 1.4, 1.7)
		for j in 7:
			spark(c, pop, rand(0.35, 0.55), FOAM if j % 2 == 0 else SEA, land, around(rand(0.0, TAU)) * rand(1.0, 3.0) + Vector3.UP * rand(3.0, 5.0), GRAVITY, 0.07, 0.04)
	disc(c, FLIGHT, PEARLS * EVERY + 1.0, GLOW, SEA, Vector3(0.0, 0.0, reach * 0.85), func(_k): return r * 0.7, func(k): return fade(k, 0.1, 0.5) * 0.45)
	shine(c, Vector3(0.0, 1.0, reach * 0.7), reach, SEA.main, func(age): return 1.0 * fade(age / (PEARLS * EVERY + FLIGHT + 0.4), 0.1, 0.3))


func mist_veil(c: Cast, r: float) -> void:
	const LIFE := 3.2
	mark(c, 0.0, LIFE, RIPPLES, FOAM, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.5, {count = 3.0, spin = 0.3})
	disc(c, 0.0, LIFE, GLOW, FOAM, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.35)
	for i in 46:
		var phase: float = rand(0.0, TAU)
		var far: float = r * sqrt(rand(0.02, 1.0)) * 0.95
		var high: float = rand(0.3, 1.5)
		var size: float = rand(1.6, 2.6)
		var life: float = rand(1.4, 2.2)
		glyph(c, rand(0.0, LIFE - life), life, PUFF, SEA if i % 3 == 0 else FOAM, func(k): return around(phase + k * 0.6) * far + Vector3.UP * (high + 0.3 * k), func(k): return size * (0.8 + 0.3 * k), func(k): return fade(k, 0.3, 0.4) * 0.55, {gain = 0.8})
	twinkle(c, 36, 0.2, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.3, 2.0), 0.4)
	shine(c, Vector3.UP, r * 1.2, FOAM.main, func(age): return 0.6 * fade(age / LIFE, 0.1, 0.25))


func moon_tide(c: Cast, r: float) -> void:
	const DRAW := 1.1
	const AFTER := 0.9
	var moon := Vector3.UP * 3.6
	mark(c, 0.0, DRAW + AFTER, CAUSTICS, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.3), {count = 6.0, spin = 1.5, gain = 1.2})
	glyph(c, 0.0, DRAW + AFTER, SICKLE, MOON, func(k): return moon + Vector3.UP * 0.1 * sin(k * 9.0), func(k): return 1.6 * overshoot(minf(k * (DRAW + AFTER) / 0.35, 1.0)), func(k): return fade(k, 0.05, 0.25), {gain = 1.9})
	flare(c, 0.0, DRAW + AFTER, MOTE, MOON, func(_k): return moon, func(_k): return 3.0, func(k): return fade(k, 0.1, 0.25) * 0.5, 1.0)
	column(c, 0.0, DRAW + AFTER, LIGHT, MOON, Vector3.ZERO, func(_k): return Vector2(r * 0.35, 3.6), func(k): return fade(k, 0.1, 0.3) * 0.4, {speed = -1.0, gain = 1.2})
	# The tide draws in to the middle under the moon, then rolls back out as a wave.
	for i in 5:
		disc(c, i * 0.2, 0.6, SHOCK, FOAM, Vector3.ZERO, func(k): return r * (1.05 - out(k) * 0.9), func(k): return fade(k, 0.2, 0.3) * 0.8, {band = 0.1})
	for i in 30:
		var way: Vector3 = around(rand(0.0, TAU))
		line(c, rand(0.0, DRAW - 0.4), 0.4, FOAM if i % 2 == 0 else SEA, func(k): return way * r * (1.0 - 0.8 * k) + Vector3.UP * 0.1, func(_k): return -way * 0.8, 0.06, func(k): return fade(k, 0.2, 0.2))
	column(c, DRAW - 0.1, 0.8, SPIRAL, SEA, Vector3.ZERO, func(k): return Vector2(r * 0.22, 3.4 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k, {twist = 1.5, speed = 3.0, gain = 1.5})
	hit(c, DRAW, FOAM, Vector3.UP * 0.3, r * 0.9)
	disc(c, DRAW + 0.15, 0.6, SHOCK, SEA, Vector3.ZERO, func(k): return r * 1.5 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	cue(c, DRAW, func(): world.explosion(at(c, Vector3.UP * 0.4), r * 0.5, water_color(), FxBurst.DOME))
	spray(c, DRAW, FOAM, Vector3.UP * 0.3, 36, 5.0, {up = 7.0, life = 0.7, width = 0.08})
	twinkle(c, 20, 0.0, DRAW + AFTER - 0.4, MOON, func(): return within(Vector3.ZERO, r * 0.8, 0.5, 3.6), 0.5)
	shine(c, Vector3.UP, r * 1.5, MOON.main, func(age): return 0.7 if age < DRAW else 0.7 + 1.4 * bump(age, DRAW, 0.6))


func bubble_stream(c: Cast, r: float) -> void:
	const LIFE := 1.6
	var reach := r * 1.6
	var from := Vector3(0.0, 1.1, 0.4)
	flare_at(c, 0.0, 0.3, STAR, FOAM, from, 2.0)
	for i in 40:
		var to := Vector3(rand(-1.0, 1.0) * r * 0.45, rand(0.3, 2.2), reach * rand(0.6, 1.05))
		var start: float = rand(0.0, 0.8)
		var life: float = rand(0.6, 0.8)
		var size: float = rand(0.3, 0.8)
		var wobble: float = rand(0.0, TAU)
		var at_fn := func(k): return from.lerp(to, out(k)) + Vector3(sin(k * 12.0 + wobble), cos(k * 9.0 + wobble), 0.0) * 0.15
		glyph(c, start, life, BUBBLE, SEA if i % 4 == 0 else FOAM, at_fn, func(k): return size * minf(1.0, 0.4 + k * 2.0), func(k): return fade(k, 0.1, 0.02), {gain = 1.5})
		# It pops: a quick wider ring and a few drops.
		glyph(c, start + life, 0.18, BUBBLE, PEARL, func(_k): return to, func(k): return size * (1.0 + 1.2 * k), func(k): return 1.0 - k, {gain = 1.6})
		if i % 2 == 0:
			glyph_at(c, start + life, 0.25, GLINT, PEARL, to, size * 1.4, 1.6)
		for j in 2:
			spark(c, start + life, 0.3, FOAM, to, FxKit.jitter(1.5), GRAVITY * 0.6, 0.04, 0.03)
	mark(c, 0.3, LIFE - 0.3, CAUSTICS, SEA, Vector3(0.0, 0.0, reach * 0.8), func(_k): return r * 0.6, func(k): return fade(k, 0.1, 0.4), {count = 6.0, spin = 2.0})
	shine(c, Vector3(0.0, 1.0, reach * 0.6), reach, SEA.main, func(age): return 0.9 * fade(age / LIFE, 0.1, 0.3))


func fountain_of_life(c: Cast, r: float) -> void:
	const LIFE := 3.0
	const JETS := 8
	mark(c, 0.0, LIFE, CAUSTICS, SEA, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.08, 0.2), {count = 7.0, spin = 1.0, gain = 1.2})
	mark(c, 0.0, LIFE, FILIGREE, FOAM, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.2) * 0.7, {count = 8.0, spin = 1.0})
	column(c, 0.0, LIFE, SPIRAL, SEA, Vector3.ZERO, func(k): return Vector2(0.4, 3.4 * out(minf(k * LIFE / 0.3, 1.0))), func(k): return fade(k, 0.03, 0.15), {twist = 2.0, speed = 3.5, gain = 1.5})
	column(c, 0.0, LIFE, LIGHT, FOAM, Vector3.ZERO, func(k): return Vector2(0.25, 3.8 * out(minf(k * LIFE / 0.3, 1.0))), func(k): return fade(k, 0.03, 0.15) * 0.7, {speed = 3.0, gain = 1.5})
	var top := Vector3.UP * 3.3
	for i in JETS:
		var land: Vector3 = around(i * TAU / JETS) * r * 0.75
		# An arc of water from the head of the column out and down to the rim, always flowing.
		var arc := func(s): return top.lerp(land, s) + Vector3.UP * (1.2 * sin(s * PI) - 0.0) * (1.0 - s * 0.3)
		const FLOW := 0.5
		var t := 0.25
		while t < LIFE - FLOW - 0.1:
			ribbon(c, t + i * 0.02, FLOW, 0, SEA if i % 2 == 0 else FOAM, arc, func(k): return [maxf(0.0, k * 1.3 - 0.5), minf(k * 1.3, 1.0)], 0.3, func(k): return fade(k, 0.1, 0.2), 1.4, 0.3)
			t += 0.22
		mark(c, 0.6, LIFE - 0.8, RIPPLES, FOAM, land, func(_k): return 0.8, func(k): return fade(k, 0.1, 0.2), {count = 2.5, spin = 2.5, gain = 1.2})
		for j in 8:
			spark(c, rand(0.7, LIFE - 0.5), 0.35, FOAM, land + Vector3.UP * 0.1, FxKit.jitter(1.2) + Vector3.UP * 2.5, GRAVITY, 0.05, 0.03)
	drift(c, 30, 0.4, LIFE - 1.2, 1.2, GLINT, [FOAM, PEARL, MINT], func(): return within(Vector3.ZERO, r * 0.8, 0.2, 0.6), func(): return Vector3.UP * rand(0.8, 1.6), 0.4, {tumble = false, gain = 1.6})
	shine(c, Vector3.UP * 1.5, r * 1.4, SEA.main, func(age): return 1.0 * fade(age / LIFE, 0.06, 0.15))

# ---- Earth.

## A crystal growing out of the ground at [param foot], leaning, and fading away at the end.
func crystal(c: Cast, start: float, life: float, block: Material, foot: Vector3, lean: Vector3, tall: float, wide: float) -> void:
	var turn: Basis = along(lean, 1.0, 1.0)
	var way := lean.normalized()
	add(c, shard_mesh, block, start, life, func(n, _k, t):
		var grown: float = overshoot(minf(t / 0.18, 1.0))
		# The shard is 0.41 tall and 0.22 across.
		n.transform = Transform3D(turn * Basis.from_scale(Vector3(wide / 0.22, tall * maxf(grown, 0.01) / 0.41, wide / 0.22)), foot + way * tall * 0.46 * grown)
		n.set_instance_shader_parameter("uFade", 1.0 - clampf((t - (life - 0.45)) / 0.45, 0.0, 1.0))
	)


func crystal_garden(c: Cast, r: float) -> void:
	const LIFE := 2.6
	var spot := Vector3(0.0, 0.0, r * 0.1)
	mark(c, 0.0, LIFE, PENTACLE, AMETHYST, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.25), {count = 7.0, spin = 0.8, gain = 1.2})
	disc(c, 0.0, LIFE, CRACKS, AMETHYST, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {progress = func(k): return k * 0.6})
	disc(c, 0.0, LIFE, GLOW, AMETHYST, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.25) * 0.35)
	for i in 13:
		var far := 0.0 if i == 0 else r * (0.35 if i < 5 else 0.75)
		var way: Vector3 = around(i * 2.4)
		var foot := spot + way * far
		var start: float = 0.1 + far / r * 0.5 + rand(0.0, 0.06)
		var tall: float = 2.8 if i == 0 else rand(1.0, 1.9) * (1.2 if i < 5 else 0.8)
		var lean: Vector3 = (Vector3.UP + way * (0.0 if i == 0 else rand(0.3, 0.7))).normalized()
		crystal(c, start, LIFE - start, amethyst_block, foot, lean, tall, tall * 0.2)
		disc(c, start, 0.3, SHOCK, AMETHYST, foot, func(k): return 0.9 * out(k), func(k): return 1.0 - k, {band = 0.1})
		glyph_at(c, start + 0.12, 0.4, GLINT, PEARL, foot + lean * tall * 0.9, 1.5, 1.8)
		for j in 4:
			spark(c, start, rand(0.3, 0.5), AMETHYST, foot + Vector3.UP * 0.2, FxKit.jitter(2.0) + Vector3.UP * 4.0, GRAVITY, 0.06, 0.03)
	twinkle(c, 44, 0.5, LIFE - 0.5, PEARL, func(): return within(spot, r * 0.8, 0.3, 2.4), 0.6)
	shine(c, spot + Vector3.UP, r * 1.5, AMETHYST.main, func(age): return 1.1 * fade(age / LIFE, 0.1, 0.2))


func geode_burst(c: Cast, r: float) -> void:
	const SHAKE := 0.7
	const AFTER := 1.1
	const SIZE := 1.05
	var here := Vector3(0.0, 0.95, r * 0.2)
	var ground := FxKit.flat(here)
	disc(c, 0.0, SHAKE, TELEGRAPH, AMETHYST, ground, func(_k): return r * 0.7, func(_k): return 0.6, {progress = func(k): return k})
	# A boulder heaves up and shakes harder and harder.
	var axis := Vector3(0.3, 1.0, 0.2).normalized()
	prop(c, 0.0, SHAKE, boulders[0], _stone, func(k): return Transform3D(Basis(axis, 0.22 * sin(k * k * 60.0)) * Basis.from_scale(Vector3.ONE * SIZE * overshoot(minf(k * 5.0, 1.0))), here + FxKit.jitter(0.04 * k)))
	disc(c, 0.0, 0.4, SHOCK, DUST, ground, func(k): return 1.8 * out(k), func(k): return 1.0 - k, {band = 0.12})
	disc(c, 0.0, SHAKE + AFTER, CRACKS, RUBBLE, ground, func(_k): return 1.5, func(k): return fade(k, 0.03, 0.3), {progress = func(k): return k * 0.6})
	# Light shows along the seam where it will part, and breaks out in rays.
	disc_placed(c, SHAKE * 0.3, SHAKE * 0.7, BAND, AMETHYST, func(_k): return Transform3D(stand(Vector3.RIGHT) * Basis.from_scale(Vector3.ONE * SIZE * 1.2), here), func(k): return k, {band = 0.1, gain = 1.9})
	for i in 9:
		var angle: float = rand(0.0, TAU)
		var way := Vector3(rand(-0.25, 0.25), cos(angle), sin(angle)).normalized()
		var start := SHAKE * (0.3 + 0.07 * i)
		line(c, start, SHAKE - start, AMETHYST, func(k): return here + way * (0.9 + 0.8 * k), func(k): return way * (0.5 + 1.6 * k), 0.1, func(_k): return 1.0)
	flare(c, 0.0, SHAKE, STAR, AMETHYST, func(_k): return here, func(k): return 0.5 + 2.4 * k * k, func(k): return k)
	hit(c, SHAKE, AMETHYST, here, r * 0.9)
	cue(c, SHAKE, func(): world.explosion(at(c, here), r * 0.5, AMETHYST.main, FxBurst.DOME))
	# It splits: the two halves fall open, each lined with crystal.
	for side in [1.0, -1.0]:
		var turn := Basis.IDENTITY if side > 0.0 else Basis(Vector3.UP, PI)
		var half := func(k):
			var open: float = out(minf(k * 2.5, 1.0))
			var gone := 1.0 - smoothstep(0.0, 1.0, clampf((k - 0.75) / 0.25, 0.0, 1.0))
			# Tipped outward onto its back, so the cut face and its crystals turn up to the sky.
			var tip := Basis(Vector3.BACK, -1.15 * open)
			return Transform3D(turn * tip * Basis.from_scale(Vector3.ONE * SIZE * gone), here + Vector3.RIGHT * side * (0.2 + 1.05 * open) + Vector3.DOWN * 0.4 * open)
		prop(c, SHAKE, AFTER, geode_half, _stone, half)
		for i in 7:
			var spot := Vector2.ZERO if i == 0 else Vector2(cos(i * TAU / 6.0), sin(i * TAU / 6.0)) * 0.48
			var tall: float = 0.75 if i == 0 else rand(0.35, 0.6)
			var lean := (Vector3.LEFT + Vector3(0.0, spot.x, spot.y) * 0.5).normalized()
			var shard := Transform3D(along(lean, 1.0, 1.0) * Basis.from_scale(Vector3(1.3, tall / 0.41, 1.3)), Vector3(-tall * 0.3, spot.x * 0.8, spot.y))
			prop(c, SHAKE, AFTER, shard_mesh, amethyst_block, func(k): return half.call(k) * shard)
		flare(c, SHAKE, AFTER, MOTE, AMETHYST, func(k): return half.call(k) * Vector3(-0.3, 0.0, 0.0), func(_k): return 2.2, func(k): return fade(k, 0.02, 0.3) * 0.7, 1.1)
		glyph(c, SHAKE + 0.35, AFTER - 0.5, GLINT, PEARL, func(k): return half.call((0.35 + k * (AFTER - 0.5)) / AFTER) * Vector3(-0.6, 0.1, 0.0), func(k): return 1.2 + 0.3 * sin(k * 30.0), func(k): return fade(k, 0.2, 0.3), {gain = 1.8})
	for i in 26:
		var v: Vector3 = FxKit.random_direction() * rand(2.5, 6.0) + Vector3.UP * rand(1.0, 4.0)
		var size: float = rand(0.45, 1.0)
		var spin: float = rand(0.0, TAU)
		var gem := func(k): return here + v * k * 0.7 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.3
		glyph(c, SHAKE, 0.75, GEM, PEARL if i % 3 == 0 else (AMETHYST if i % 3 == 1 else FEY), gem, func(k): return size * (1.0 - 0.3 * k), func(k): return 1.0 - k * k, {turn = func(k): return tumble(spin + k * 8.0, spin), gain = 1.8})
	for i in 12:
		var v: Vector3 = around(rand(0.0, TAU)) * rand(2.0, 5.0) + Vector3.UP * rand(3.0, 7.0)
		var spin := FxKit.random_direction()
		var size: float = rand(0.12, 0.26)
		var chunk: Mesh = boulders[1 + i % 2]
		prop(c, SHAKE, 0.8, chunk, _stone, func(k): return Transform3D(Basis(spin, k * 7.0) * Basis.from_scale(Vector3.ONE * size), here + v * k * 0.8 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.64))
	mark(c, SHAKE, AFTER, PENTACLE, AMETHYST, ground, func(_k): return r * 0.7, func(k): return fade(k, 0.02, 0.6), {progress = func(_k): return 1.0, count = 7.0, gain = 1.3})
	twinkle(c, 24, SHAKE, SHAKE + AFTER - 0.3, PEARL, func(): return here + FxKit.random_direction() * rand(0.5, 2.6), 0.7)
	shine(c, here, r * 1.6, AMETHYST.main, func(age): return 0.3 + 0.9 * age / SHAKE if age < SHAKE else 2.6 * maxf(0.0, 1.0 - (age - SHAKE) / AFTER))


func jade_pillars(c: Cast, r: float) -> void:
	const PILLARS := 5
	const RISE := 0.35
	const STAND1 := 2.2
	mark(c, 0.0, RISE + STAND1, FILIGREE, JADE, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.2), {count = 10.0, spin = 1.0, gain = 1.3})
	mark(c, 0.0, RISE + STAND1, PENTACLE, JADE, Vector3.ZERO, func(_k): return r * 0.72, func(k): return fade(k, 0.04, 0.2) * 0.8, {count = 5.0, spin = 0.0})
	for i in PILLARS:
		var foot: Vector3 = around(i * TAU / PILLARS) * r * 0.72
		var start := RISE + i * 0.08
		var life := STAND1 - i * 0.08
		var turn := Basis(Vector3.UP, rand(0.0, TAU))
		var size := Vector3(0.7, 2.6, 0.7)
		disc(c, i * 0.08, RISE, TELEGRAPH, JADE, foot, func(_k): return 0.6, func(_k): return 0.7, {progress = func(k): return k})
		prop(c, start, life, crags[i % crags.size()], jade_block, func(k):
			var t: float = k * life
			var up: float = out(minf(t / 0.12, 1.0)) - clampf((t - (life - 0.4)) / 0.4, 0.0, 1.0)
			return Transform3D(turn * Basis.from_scale(size), foot + Vector3.UP * size.y * (up - 1.0))
		)
		disc(c, start, 0.4, SHOCK, JADE, foot, func(k): return 1.4 * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.3})
		glyph_at(c, start + 0.1, 0.4, GLINT, PEARL, foot + Vector3.UP * 2.5, 1.6, 1.8)
		spray(c, start, JADE, foot + Vector3.UP * 0.2, 8, 3.0, {up = 6.0})
		# Each pillar is tied to the next by a thread of light.
		var next: Vector3 = around((i + 1) * TAU / PILLARS) * r * 0.72 + Vector3.UP * 2.0
		var top := foot + Vector3.UP * 2.0
		tube(c, RISE + 0.5 + i * 0.06, STAND1 - 1.0, BEAM, JADE, func(k): return [top, top.lerp(next, minf(k * 5.0, 1.0))], func(_k): return 0.04, func(k): return fade(k, 0.0, 0.3), {speed = 2.0, gain = 1.6})
	twinkle(c, 24, RISE + 0.3, RISE + STAND1 - 0.5, JADE, func(): return within(Vector3.ZERO, r * 0.8, 0.5, 2.6), 0.5)
	shine(c, Vector3.UP, r * 1.5, JADE.main, func(age): return 1.1 * fade(age / (RISE + STAND1), 0.1, 0.2))


func golden_fissure(c: Cast, r: float) -> void:
	const RUN := 0.5
	const HOLD := 1.2
	var reach := r * 1.7
	var path := func(s): return Vector3(0.35 * sin(s * 11.0), 0.06, 0.4 + (reach - 0.4) * s)
	# The seam is widest in its middle and runs out to a point at either end: two ribbons
	# laid head to head (a ribbon is fullest at its head and thins to nothing at its tail).
	const MID := 0.55
	var near := func(s): return path.call(s * MID)
	var far := func(s): return path.call(1.0 - s * (1.0 - MID))
	var run := func(k): return minf(k * (RUN + HOLD) / RUN, 1.0)
	for e in [[GOLD, 0.7, 1.7], [PEARL, 0.18, 1.5]]:
		var tone: Tone = e[0]
		var wide: float = e[1]
		var gain: float = e[2]
		ribbon(c, 0.0, RUN + HOLD, 0, tone, near, func(k): return [0.0, minf(run.call(k) / MID, 1.0)], wide, func(k): return fade(k, 0.0, 0.3), gain)
		ribbon(c, RUN * MID, RUN + HOLD - RUN * MID, 0, tone, far, func(k): return [1.0 - minf(k * (RUN + HOLD - RUN * MID) / (RUN * (1.0 - MID)), 1.0), 1.0], wide, func(k): return fade(k, 0.0, 0.3), gain)
	for i in 9:
		var s := (i + 0.5) / 9.0
		var here := FxKit.flat(path.call(s))
		var moment := s * RUN
		disc(c, moment, HOLD, CRACKS, GOLD, here, func(_k): return 0.9, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k * 0.8})
		column(c, moment, 0.6, LIGHT, GOLD, here, func(k): return Vector2(0.3, 2.6 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k, {gain = 1.6, speed = 3.0})
		disc(c, moment, 0.3, SHOCK, GOLD, here, func(k): return 1.0 * out(k), func(k): return 1.0 - k, {band = 0.1})
		# Coins thrown up out of the seam, flipping.
		for j in 5:
			var v := Vector3(rand(-2.0, 2.0), rand(4.0, 7.0), rand(-1.0, 1.0))
			var size: float = rand(0.25, 0.4)
			var coin := func(k): return here + Vector3.UP * 0.2 + v * k * 0.8 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.64
			glyph(c, moment + rand(0.0, 0.1), 0.8, COIN, GOLD if j % 2 == 0 else HONEY, coin, func(_k): return size, func(k): return 1.0 - k * k * k, {gain = 1.9})
		spray(c, moment, GOLD, here + Vector3.UP * 0.1, 5, 2.0, {up = 6.0, life = 0.5, width = 0.05})
	twinkle(c, 40, 0.1, RUN + HOLD - 0.4, GOLD, func(): return path.call(rand(0.0, 1.0)) + Vector3(rand(-0.8, 0.8), rand(0.2, 2.0), 0.0), 0.6)
	hit(c, RUN, GOLD, path.call(1.0) + Vector3.UP * 0.3, r * 0.5)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, GOLD.main, func(age): return 1.5 * fade(age / (RUN + HOLD), 0.1, 0.4))


func dune_roller(c: Cast, r: float) -> void:
	const LIFE := 1.4
	var reach := r * 1.8
	var half := r * 0.75
	var front := func(k): return 0.5 + (reach - 0.5) * smoothstep(0.0, 1.0, k)
	# It rises as it sets off and then keeps its height: at the end it thins away, not sinks.
	var tall := func(k): return 3.0 * out(minf(k / 0.15, 1.0))
	wall(c, 0.0, LIFE, 1, DUST, func(k): return [Vector3(-half, 0.0, front.call(k)), Vector3(half, 0.0, front.call(k))], tall, func(k): return fade(k, 0.05, 0.35), {speed = 2.5, gain = 2.2})
	wall(c, 0.0, LIFE, 0, DUST, func(k): return [Vector3(-half, 0.0, front.call(k) + 0.05), Vector3(half, 0.0, front.call(k) + 0.05)], func(k): return tall.call(k) * 0.9, func(k): return fade(k, 0.05, 0.35) * 0.5, {gain = 1.2})
	wall(c, 0.0, LIFE, 1, RUBBLE, func(k): return [Vector3(-half * 0.9, 0.0, front.call(k) - 0.45), Vector3(half * 0.9, 0.0, front.call(k) - 0.45)], func(k): return tall.call(k) * 0.6, func(k): return fade(k, 0.05, 0.35) * 0.8, {speed = 2.0, gain = 1.2})
	drift(c, 34, 0.0, LIFE - 0.5, 0.9, PUFF, [DUST, SMOKE], func(): return Vector3(rand(-half, half), rand(0.2, 1.2), front.call(rand(0.0, 0.85)) - 0.5), func(): return Vector3(0.0, 0.7, -0.6), 1.5, {tumble = false, gain = 0.7})
	for i in 40:
		var x: float = rand(-half, half)
		var k0: float = rand(0.05, 0.85)
		spark(c, k0 * LIFE, rand(0.3, 0.5), DUST if i % 2 == 0 else RUBBLE, Vector3(x, tall.call(k0) * rand(0.3, 1.0), front.call(k0)), Vector3(rand(-1.0, 1.0), rand(1.0, 3.0), rand(2.0, 5.0)), GRAVITY * 0.8, 0.07, 0.04)
	disc(c, 0.0, LIFE + 0.6, GLOW, DUST, Vector3(0.0, 0.0, reach * 0.5), func(_k): return 1.0, func(k): return fade(k, 0.1, 0.5) * 0.4, {stretch = Vector3(half, 1.0, reach * 0.5)})
	disc(c, LIFE - 0.15, 0.5, SHOCK, DUST, Vector3(0.0, 0.0, reach), func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.2})


func pebble_orbit(c: Cast, r: float) -> void:
	const LIFE := 3.0
	const STONES := 8
	var ring := r * 0.5
	mark(c, 0.0, LIFE, RETICLE, DUST, Vector3.ZERO, func(_k): return ring * 1.4, func(k): return fade(k, 0.05, 0.15), {count = 8.0, spin = 2.0, gain = 1.1})
	disc(c, 0.0, 0.4, SHOCK, DUST, Vector3.ZERO, func(k): return ring * 1.6 * out(k), func(k): return 1.0 - k, {band = 0.16})
	for i in STONES:
		var phase := i * TAU / STONES
		var size: float = rand(0.16, 0.3)
		var axis := FxKit.random_direction()
		var high := 0.8 + 0.5 * (i % 3)
		var far := ring * (0.85 + 0.12 * (i % 2))
		var at_fn := func(k): return around(phase + k * LIFE * 2.6) * far * out(minf(k * LIFE / 0.35, 1.0)) + Vector3.UP * (high * out(minf(k * LIFE / 0.35, 1.0)) + 0.1 * sin(k * LIFE * 4.0 + phase))
		prop(c, 0.0, LIFE, boulders[i % boulders.size()], _stone, func(k): return Transform3D(Basis(axis, k * LIFE * 3.0) * Basis.from_scale(Vector3.ONE * size), at_fn.call(k)))
		trail(c, 0.0, LIFE, DUST, at_fn, size * 1.6, {tail = 0.07, gain = 0.9})
		var last: Vector3 = at_fn.call(1.0)
		var away := FxKit.flat(last).normalized()
		prop(c, LIFE, 0.3, boulders[i % boulders.size()], _stone, func(k): return Transform3D(Basis.from_scale(Vector3.ONE * size), last + away * 5.0 * k + Vector3.DOWN * k * k))
		line(c, LIFE, 0.3, DUST, func(k): return last + away * (5.0 * k - 0.5), func(_k): return away * 1.2, 0.1, func(k): return 1.0 - k)
	disc(c, LIFE, 0.4, SHOCK, DUST, Vector3.ZERO, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.2})
	drift(c, 14, 0.0, LIFE - 1.0, 1.0, PUFF, [DUST], func(): return within(Vector3.ZERO, ring, 0.1, 0.4), func(): return Vector3.UP * 0.5, 1.0, {tumble = false, gain = 0.5})
	shine(c, Vector3.UP, r, DUST.main, func(age): return 0.5 * fade(age / LIFE, 0.05, 0.1))


func amber_tomb(c: Cast, r: float) -> void:
	const SEAL := 0.35
	const HOLD := 2.0
	const CRACK := 0.4
	var spot := Vector3(0.0, 0.0, r * 0.2)
	var heart := spot + Vector3.UP * 1.3
	var life := SEAL + HOLD
	mark(c, 0.0, life + CRACK, COMB, HONEY, spot, func(_k): return r * 0.6, func(k): return fade(k, 0.04, 0.25), {count = 8.0, spin = 0.8, gain = 1.3})
	# Drops of resin fly in and set.
	for i in 16:
		var from: Vector3 = heart + FxKit.random_direction() * rand(2.0, 3.0)
		var at_fn := func(k): return from.lerp(heart, k * k)
		glyph(c, rand(0.0, SEAL * 0.6), SEAL * 0.7, GLINT, HONEY, at_fn, func(_k): return 0.6, func(_k): return 1.0, {gain = 1.6})
	prop(c, SEAL * 0.5, life - SEAL * 0.5, shard_mesh, amber_block, func(k): return Transform3D(Basis(Vector3.UP, 0.4) * Basis.from_scale(Vector3(4.6, 6.6, 4.6) * overshoot(minf(k * life / SEAL, 1.0))), heart + Vector3.UP * 0.1))
	globe(c, "energy", SHELL, SEAL * 0.5, life - SEAL * 0.5, HONEY, func(_k): return heart, func(_k): return 1.5, func(k): return fade(k, 0.1, 0.05) * (0.5 + 0.15 * sin(k * 20.0)), {gain = 1.2})
	disc(c, SEAL, 0.4, SHOCK, HONEY, spot, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	flare_at(c, SEAL, 0.3, STAR, HONEY, heart, 3.4)
	disc(c, SEAL, HOLD, GLOW, HONEY, spot, func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.1) * 0.6)
	twinkle(c, 30, SEAL, life - 0.2, PEARL, func(): return heart + Vector3(rand(-0.7, 0.7), rand(-1.2, 1.4), rand(0.2, 0.8)), 0.55)
	hit(c, life, HONEY, heart, r * 0.7)
	for i in 18:
		var v: Vector3 = FxKit.random_direction() * rand(2.0, 5.0) + Vector3.UP * rand(1.0, 3.0)
		var spin := FxKit.random_direction()
		prop(c, life, CRACK + 0.2, shard_mesh, amber_block, func(k): return Transform3D(Basis(spin, k * 7.0) * Basis.from_scale(Vector3(0.6, 1.0, 0.6) * (1.0 - 0.6 * k)), heart + v * k * 0.6 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.36))
	shine(c, heart, r * 1.3, HONEY.main, func(age): return 0.9 * minf(age / SEAL, 1.0) if age < life else 2.0 * maxf(0.0, 1.0 - (age - life) / 0.5))

# ---- Arcane.

func star_map(c: Cast, r: float) -> void:
	const DRAW := 1.0
	const STRIKE := 1.35
	const AFTER := 0.7
	mark(c, 0.0, STRIKE + AFTER, GALAXY, AZURE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.3), {count = 10.0, spin = 1.0, gain = 1.4})
	mark(c, 0.0, STRIKE + AFTER, FILIGREE, STELLAR, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.3) * 0.6, {count = 12.0, spin = -1.0})
	# A constellation hung over the ground: stars lit in turn, joined by threads, then all fall.
	var plan: Array[Vector2] = [Vector2(-0.75, 0.2), Vector2(-0.4, -0.35), Vector2(0.0, 0.1), Vector2(0.35, -0.4), Vector2(0.75, -0.1), Vector2(0.5, 0.55), Vector2(-0.15, 0.65)]
	var stars: Array[Vector3] = []
	for p in plan:
		stars.append(Vector3(p.x * r, 2.2 + 0.5 * p.y, p.y * r))
	var links := [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 2], [6, 0]]
	const EACH := DRAW / 8.0
	for i in stars.size():
		var here := stars[i]
		var start := i * EACH
		# C# read the loop's i inside this lambda after the loop had ended: it is the star count there.
		var count := stars.size()
		flare(c, start, STRIKE - start, STAR, STELLAR, func(_k): return here, func(k): return 1.1 + 0.25 * sin(k * 30.0 + count), func(_k): return 1.0, 1.6)
		glyph_at(c, start, 0.3, GLINT, PEARL, here, 2.0, 1.8)
		column(c, start, STRIKE - start, BEAM, AZURE, FxKit.flat(here), func(_k): return Vector2(0.02, here.y), func(_k): return 0.35, {speed = 2.0})
		var land := FxKit.flat(here)
		var fall := func(k): return here.lerp(land + Vector3.UP * 0.2, k * k)
		flare(c, STRIKE, 0.16, STAR, STELLAR, fall, func(_k): return 1.4, func(_k): return 1.0)
		trail(c, STRIKE, 0.16, STELLAR, fall, 0.3, {tail = 0.7, gain = 1.5})
		hit(c, STRIKE + 0.16, STELLAR, land + Vector3.UP * 0.2, 0.9)
	for i in links.size():
		var a := stars[links[i][0]]
		var b := stars[links[i][1]]
		var start := (i + 0.5) * EACH
		var life := STRIKE - start
		tube(c, start, life, BEAM, AZURE, func(k): return [a, a.lerp(b, minf(k * life / EACH, 1.0))], func(_k): return 0.03, func(k): return fade(k, 0.0, 0.1), {speed = 2.0, gain = 1.6})
	cue(c, STRIKE + 0.16, func(): world.explosion(at(c, Vector3.UP * 0.4), r * 0.6, AZURE.main, FxBurst.DOME))
	twinkle(c, 30, 0.0, STRIKE, PEARL, func(): return within(Vector3.ZERO, r, 0.3, 3.0), 0.45)
	shine(c, Vector3.UP, r * 1.6, AZURE.main, func(age): return 0.8 if age < STRIKE else 2.4 * maxf(0.0, 1.0 - (age - STRIKE) / AFTER))


func clockwork_rewind(c: Cast, r: float) -> void:
	const LIFE := 2.6
	var reach := r * 0.6
	mark(c, 0.0, LIFE, DIAL, CHRONO, Vector3.ZERO, func(_k): return reach * 1.4, func(k): return fade(k, 0.05, 0.15), {spin = -9.0, gain = 1.5})
	mark_placed(c, 0.15, LIFE - 0.15, DIAL, GOLD, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 1.5 * overshoot(minf(k * LIFE / 0.3, 1.0))), Vector3(0.0, 2.2, -0.5)), func(k): return fade(k, 0.05, 0.15) * 0.9, {spin = -14.0, gain = 1.6})
	column(c, 0.0, LIFE, SPIRAL, CHRONO, Vector3.ZERO, func(_k): return Vector2(reach * 0.8, 2.6), func(k): return fade(k, 0.06, 0.15) * 0.6, {twist = 1.5, speed = -3.0, gain = 1.2})
	# Echoes of the caster stepping back along where they came from.
	for i in 5:
		var start := 0.2 + i * 0.4
		# C# read the loop's i inside this lambda after the loop had ended: it is 5 there, for every echo.
		var at_fn := func(k): return Vector3(0.0, 0.85, 0.0) + around(2.6 + 5 * 0.5) * (2.4 - 5 * 0.35) * (1.0 - out(k))
		globe(c, "energy", SHELL, start, 0.6, CHRONO if i % 2 == 0 else GOLD, at_fn, func(_k): return 1.0, func(k): return (1.0 - k) * 0.8, {mesh = _ghost, gain = 1.2})
	# Sparks run backwards: falling up and inward.
	for i in 40:
		var way: Vector3 = around(rand(0.0, TAU))
		var far: float = rand(1.0, r * 0.9)
		var high: float = rand(0.2, 2.4)
		line(c, rand(0.0, LIFE - 0.5), 0.5, CHRONO if i % 2 == 0 else GOLD, func(k): return way * far * (1.0 - 0.8 * k * k) + Vector3.UP * (high * (1.0 - k) + 1.0 * k), func(_k): return -way * 0.5 + Vector3.UP * 0.2, 0.05, func(k): return fade(k, 0.2, 0.2))
	var t := 0.3
	while t < LIFE - 0.5:
		disc(c, t, 0.5, SHOCK, CHRONO, Vector3.ZERO, func(k): return r * (1.0 - 0.8 * out(k)), func(k): return fade(k, 0.2, 0.3) * 0.8, {band = 0.1})
		t += 0.5
	twinkle(c, 20, 0.0, LIFE - 0.4, GOLD, func(): return within(Vector3.ZERO, reach * 1.3, 0.3, 2.6), 0.45)
	flare_at(c, LIFE - 0.3, 0.3, STAR, GOLD, Vector3.UP, 3.0)
	shine(c, Vector3.UP, r, CHRONO.main, func(age): return 1.0 * fade(age / LIFE, 0.06, 0.15))


func prism_ray(c: Cast, span: float) -> void:
	const CHARGE := 0.3
	const BEAM1 := 0.8
	var length := maxf(span, 2.0)
	var hand := Vector3(0.0, 1.2, 0.6)
	var end := Vector3(0.0, 1.2, length)
	glyph(c, 0.0, CHARGE + BEAM1, GEM, PEARL, func(_k): return hand, func(k): return 1.2 * overshoot(minf(k * (CHARGE + BEAM1) / CHARGE, 1.0)), func(k): return fade(k, 0.02, 0.15), {up = func(k): return Vector3(sin(k * 6.0), cos(k * 6.0), 0.0), gain = 1.9})
	flare(c, 0.0, CHARGE, STAR, PEARL, func(_k): return hand, func(k): return 0.6 + 1.8 * k, func(k): return k)
	tube(c, CHARGE - 0.05, 0.2, BEAM, PEARL, func(_k): return [hand + Vector3.FORWARD * 2.0, hand], func(_k): return 0.07, func(k): return 1.0 - k, {speed = 6.0, gain = 1.7})
	# The white ray splits into six colours that fan apart and braid on down the line.
	for i in PRISM.size():
		var phase := i * TAU / PRISM.size()
		var path := func(s): return hand.lerp(end, s) + Vector3(cos(s * 9.0 + phase), sin(s * 9.0 + phase), 0.0) * 0.42 * sin(minf(s * 4.0, 1.0) * PI * 0.5)
		ribbon(c, CHARGE, BEAM1, 0, PRISM[i], path, func(k): return [0.0, minf(k * 6.0, 1.0)], 0.24, func(k): return fade(k, 0.0, 0.35), 1.7)
	tube(c, CHARGE, BEAM1, BEAM, PEARL, func(_k): return [hand, end], func(k): return 0.1 * (1.0 - 0.5 * k), func(k): return fade(k, 0.0, 0.35), {speed = 6.0, gain = 1.6})
	hit(c, CHARGE + 0.1, PEARL, end, 1.1)
	for i in 36:
		spark(c, CHARGE + rand(0.1, BEAM1 - 0.3), rand(0.3, 0.5), PRISM[i % PRISM.size()], end, FxKit.random_direction() * rand(2.0, 6.0), GRAVITY * 0.5, 0.06, 0.04)
	mark(c, CHARGE + 0.1, BEAM1, SUNBURST, PEARL, FxKit.flat(end), func(_k): return 1.5, func(k): return fade(k, 0.05, 0.5), {count = 12.0, spin = 4.0, gain = 1.3})
	twinkle(c, 24, CHARGE, CHARGE + BEAM1 - 0.3, PEARL, func(): return hand.lerp(end, rand(0.0, 1.0)) + FxKit.jitter(0.5), 0.5, 0.3)
	shine(c, hand.lerp(end, 0.5), length, PEARL.main, func(age): return 0.5 if age < CHARGE else 1.8 * fade((age - CHARGE) / BEAM1, 0.0, 0.4))


func gravity_lens(c: Cast, r: float) -> void:
	const PULL := 1.8
	const AFTER := 0.6
	var heart := Vector3(0.0, 1.2, r * 0.15)
	var ground := FxKit.flat(heart)
	mark(c, 0.0, PULL, RIPPLES, AMETHYST, ground, func(_k): return r, func(k): return fade(k, 0.08, 0.05), {count = 5.0, spin = -1.6, gain = 1.3})
	mark(c, 0.0, PULL, GALAXY, VOID, ground, func(k): return r * (1.0 - 0.4 * k), func(k): return fade(k, 0.08, 0.05), {count = 9.0, spin = 5.0, gain = 1.3})
	globe(c, "void", 0, 0.0, PULL, VOID, func(_k): return heart, func(k): return 0.3 + 0.35 * k, func(_k): return 1.0)
	mark_placed(c, 0.0, PULL, CORONA, AMETHYST, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.6 + 0.7 * k) * 2.0), heart), func(k): return fade(k, 0.1, 0.05), {spin = 3.0, count = 10.0, gain = 1.5})
	# Rings of bent light closing in on it.
	for i in 7:
		glyph(c, i * 0.24, 0.5, BUBBLE, AMETHYST if i % 2 == 0 else FEY, func(_k): return heart, func(k): return 4.4 * (1.0 - k) + 0.9, func(k): return fade(k, 0.3, 0.2) * 0.8, {gain = 1.4})
	for i in 50:
		var phase: float = rand(0.0, TAU)
		var far: float = rand(1.6, r)
		var high: float = rand(-0.6, 1.2)
		var at_fn := func(k): return heart + around(phase + k * 4.0) * far * (1.0 - k) * (1.0 - k) + Vector3.UP * high * (1.0 - k)
		line(c, rand(0.0, PULL - 0.6), 0.6, PEARL if i % 3 == 0 else AMETHYST, at_fn, func(k): return heading(at_fn, k, 0.5 + k), 0.05, func(k): return fade(k, 0.2, 0.1))
	hit(c, PULL, AMETHYST, heart, r)
	cue(c, PULL, func(): world.explosion(at(c, heart), r * 0.7, AMETHYST.main, FxBurst.DOME))
	glyph(c, PULL, 0.5, BUBBLE, PEARL, func(_k): return heart, func(k): return 0.6 + 6.0 * out(k), func(k): return 1.0 - k, {gain = 1.7})
	mark(c, PULL, AFTER, RAYS, FEY, ground, func(_k): return r * 1.5, func(k): return 1.0 - k, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 18.0, gain = 1.4})
	twinkle(c, 20, PULL, PULL + 0.3, PEARL, func(): return heart + FxKit.random_direction() * rand(0.5, 2.6), 0.6)
	shine(c, heart, r * 1.6, AMETHYST.main, func(age): return 0.7 if age < PULL else 2.6 * maxf(0.0, 1.0 - (age - PULL) / AFTER))


func eye_of_insight(c: Cast, r: float) -> void:
	const OPEN := 0.4
	const LIFE := 3.0
	var eye := Vector3(0.0, 3.3, 0.0)
	mark(c, 0.0, LIFE, RETICLE, AZURE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.2), {count = 16.0, spin = 1.0, gain = 1.3})
	mark(c, 0.0, LIFE, RIPPLES, AZURE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.2) * 0.4, {count = 4.0, spin = 0.7})
	glyph(c, 0.0, LIFE, EYE, AZURE, func(k): return eye + Vector3.UP * 0.1 * sin(k * LIFE * 3.0), func(k): return 2.6 * overshoot(minf(k * LIFE / OPEN, 1.0)), func(k): return fade(k, 0.03, 0.12), {gain = 1.9, slim = 1.0})
	mark_placed(c, 0.0, LIFE, RAYS, AZURE, func(_k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 2.6), eye + Vector3.FORWARD * 0.05), func(k): return fade(k, 0.1, 0.15) * 0.6, {progress = func(k): return out(minf(k * 4.0, 1.0)), count = 18.0, spin = 1.5})
	# Its gaze sweeps round the circle, lighting what it finds.
	var gaze := func(k): return around(k * LIFE * 2.2) * r * (0.35 + 0.5 * (0.5 + 0.5 * sin(k * LIFE * 1.3)))
	tube(c, OPEN, LIFE - OPEN, BEAM, AZURE, func(k): return [eye + Vector3.DOWN * 0.3, gaze.call(k)], func(_k): return 0.12, func(k): return fade(k, 0.05, 0.15) * 0.8, {speed = 5.0, gain = 1.4})
	disc_placed(c, OPEN, LIFE - OPEN, GLOW, AZURE, func(k): return lay(gaze.call(k), 1.0), func(k): return fade(k, 0.05, 0.15) * 0.9, {gain = 1.4})
	mark_placed(c, OPEN, LIFE - OPEN, RETICLE, PEARL, func(k): return lay(gaze.call(k), 0.7, Basis(Vector3.UP, k * 9.0)), func(k): return fade(k, 0.05, 0.15), {progress = func(_k): return 1.0, count = 6.0, gain = 1.4})
	for i in 6:
		var k0 := (i + 1.0) / 7.5
		var spot: Vector3 = gaze.call(k0)
		var moment := OPEN + k0 * (LIFE - OPEN)
		glyph(c, moment, 0.9, EYE, PEARL, func(_k): return spot + Vector3.UP * 1.5, func(k): return 0.8 * overshoot(minf(k * 4.0, 1.0)), func(k): return fade(k, 0.05, 0.5), {gain = 1.6})
		mark(c, moment, 0.9, RETICLE, AZURE, spot, func(_k): return 0.6, func(k): return fade(k, 0.05, 0.5), {count = 4.0, spin = 4.0})
	twinkle(c, 20, 0.0, LIFE - 0.4, AZURE, func(): return within(Vector3.ZERO, r, 0.3, 3.0), 0.45)
	shine(c, Vector3.UP, r * 1.4, AZURE.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.15))


func charm_heart(c: Cast, span: float) -> void:
	const KISS := 0.2
	const FLIGHT := 0.55
	const HOLD := 1.2
	var length := maxf(span, 2.0)
	var hand := Vector3(0.0, 1.3, 0.5)
	var foe := Vector3(0.0, 1.2, length)
	glyph(c, 0.0, KISS + 0.1, HEART, ROSE, func(_k): return hand, func(k): return 0.4 + 0.7 * k, func(_k): return 1.0, {gain = 1.8})
	flare(c, 0.0, KISS, STAR, ROSE, func(_k): return hand, func(k): return 0.6 + 1.2 * k, func(_k): return 0.8)
	var at_fn := func(k): return hand.lerp(foe, k) + Vector3(0.35 * sin(k * 14.0), 0.25 * sin(k * PI), 0.0)
	glyph(c, KISS, FLIGHT, HEART, ROSE, at_fn, func(k): return 1.1 + 0.12 * sin(k * 40.0), func(_k): return 1.0, {gain = 1.9})
	flare(c, KISS, FLIGHT, MOTE, ROSE, at_fn, func(_k): return 1.8, func(_k): return 0.6, 1.0)
	trail(c, KISS, FLIGHT, ROSE, at_fn, 0.7, {tail = 0.3, gain = 1.5})
	trail(c, KISS, FLIGHT, PEARL, at_fn, 0.2, {tail = 0.4, gain = 1.2})
	for i in 12:
		var s: float = rand(0.05, 0.95)
		var p: Vector3 = at_fn.call(s)
		glyph(c, KISS + s * FLIGHT, 0.6, HEART, PETAL if i % 2 == 0 else PEARL, func(k): return p + Vector3.UP * 0.5 * k + FxKit.jitter(0.01), func(k): return 0.36 * (1.0 - 0.5 * k), func(k): return 1.0 - k, {gain = 1.6})
	var hit_at := KISS + FLIGHT
	var ground := FxKit.flat(foe)
	hit(c, hit_at, ROSE, foe, 1.1)
	glyph_at(c, hit_at, 0.5, HEART, ROSE, foe, 2.4, 1.6)
	mark(c, hit_at, HOLD, LOTUS, ROSE, ground, func(_k): return 1.4, func(k): return fade(k, 0.03, 0.3), {count = 6.0, spin = 3.0, gain = 1.5})
	# Charmed: a heart turning overhead, small ones drifting up.
	glyph(c, hit_at, HOLD, HEART, ROSE, func(k): return foe + Vector3.UP * (1.5 + 0.1 * sin(k * HOLD * 6.0)), func(k): return 0.9 * overshoot(minf(k * HOLD / 0.25, 1.0)), func(k): return fade(k, 0.03, 0.2), {gain = 1.8})
	drift(c, 16, hit_at, hit_at + HOLD - 0.8, 0.9, HEART, [ROSE, PETAL, PEARL], func(): return within(ground, 0.8, 0.4, 1.2), func(): return Vector3(rand(-0.2, 0.2), rand(0.9, 1.6), 0.0), 0.4, {sway = 0.2, tumble = false, gain = 1.7})
	column(c, hit_at, HOLD, SPIRAL, ROSE, ground, func(_k): return Vector2(0.7, 2.2), func(k): return fade(k, 0.05, 0.2) * 0.6, {twist = 1.5, speed = 2.0, gain = 1.2})
	twinkle(c, 16, hit_at, hit_at + HOLD - 0.4, PEARL, func(): return within(ground, 1.2, 0.3, 2.4), 0.45)
	shine(c, foe, 4.0, ROSE.main, func(age): return 0.5 if age < hit_at else 0.9 + 1.4 * bump(age, hit_at, 0.5))


func rune_cascade(c: Cast, r: float) -> void:
	const RINGS := 5
	const EVERY := 0.16
	const FIRE1 := RINGS * EVERY + 0.35
	const AFTER := 0.8
	var spot := Vector3(0.0, 0.0, r * 0.2)
	mark(c, 0.0, FIRE1 + AFTER, FILIGREE, ARCANE, spot, func(_k): return r * 0.85, func(k): return fade(k, 0.03, 0.3), {count = 12.0, spin = 1.0, gain = 1.3})
	# A tower of circles, each smaller and higher, turning against the one below.
	for i in RINGS:
		var high := 0.9 + i * 0.95
		var size := r * (0.62 - 0.09 * i)
		var way := 1.0 if i % 2 == 0 else -1.0
		var start := i * EVERY
		var life := FIRE1 + AFTER * 0.5 - start
		var style := PENTACLE if i % 2 == 0 else FILIGREE
		mark_placed(c, start, life, style, ARCANE if i % 2 == 0 else FEY, func(k): return lay(spot + Vector3.UP * high, size * overshoot(minf(k * life / 0.25, 1.0)), Basis(Vector3.UP, k * life * 1.2 * way)), func(k): return fade(k, 0.02, 0.2),
			{count = 6.0 if i % 2 == 0 else 9.0, gain = 1.6})
		disc_placed(c, start, life, BAND, ARCANE, func(_k): return lay(spot + Vector3.UP * high, size * 1.02), func(k): return fade(k, 0.02, 0.2) * 0.5, {band = 0.1, gain = 1.3})
		glyph_at(c, start, 0.3, GLINT, PEARL, spot + Vector3.UP * high, 1.6, 1.7)
	var crown_at := spot + Vector3.UP * (0.9 + RINGS * 0.95)
	flare(c, RINGS * EVERY, FIRE1 - RINGS * EVERY, STAR, ARCANE, func(_k): return crown_at, func(k): return 1.0 + 2.4 * k, func(_k): return 1.0)
	tube(c, FIRE1, AFTER, BEAM, ARCANE, func(_k): return [crown_at, spot], func(k): return 0.5 * (1.0 - k * 0.7), func(k): return fade(k, 0.0, 0.5), {speed = 6.0, gain = 1.8})
	tube(c, FIRE1, AFTER, BEAM, PEARL, func(_k): return [crown_at, spot], func(k): return 0.18 * (1.0 - k * 0.7), func(k): return fade(k, 0.0, 0.5), {speed = 6.0, gain = 1.6})
	hit(c, FIRE1, ARCANE, spot + Vector3.UP * 0.3, r * 0.9)
	cue(c, FIRE1, func(): world.explosion(at(c, spot + Vector3.UP * 0.4), r * 0.6, ARCANE.main, FxBurst.DOME))
	mark(c, FIRE1, AFTER, PENTACLE, PEARL, spot, func(k): return r * 0.85 * (1.0 + 0.2 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, count = 6.0, gain = 1.5})
	twinkle(c, 30, 0.0, FIRE1 + 0.3, PEARL, func(): return within(spot, r * 0.6, 0.5, 5.5), 0.5)
	shine(c, spot + Vector3.UP * 2.0, r * 1.7, ARCANE.main, func(age): return 0.4 + 0.8 * age / FIRE1 if age < FIRE1 else 2.6 * maxf(0.0, 1.0 - (age - FIRE1) / AFTER))


func nebula_burst(c: Cast, r: float) -> void:
	const GATHER := 1.4
	const AFTER := 0.8
	var heart := Vector3(0.0, 1.5, r * 0.15)
	var ground := FxKit.flat(heart)
	var gases := [NEBULA, AMETHYST, AZURE]
	mark(c, 0.0, GATHER + AFTER, GALAXY, NEBULA, ground, func(_k): return r, func(k): return fade(k, 0.05, 0.3), {count = 10.0, spin = 3.0, gain = 1.5})
	for i in 34:
		var phase: float = rand(0.0, TAU)
		var far: float = rand(0.6, 1.0) * r * 0.75
		var high: float = rand(-0.8, 1.0)
		var size: float = rand(1.4, 2.4)
		var start: float = rand(0.0, 0.5)
		var life := GATHER - start
		glyph(c, start, life, PUFF, gases[i % gases.size()], func(k): return heart + around(phase + k * 2.5) * far * (1.0 - 0.75 * k * k) + Vector3.UP * high * (1.0 - k), func(k): return size * (1.0 - 0.4 * k), func(k): return fade(k, 0.25, 0.1) * 0.75, {gain = 1.0})
	drift(c, 60, 0.0, GATHER - 0.5, 0.5, GLINT, [PEARL, NEBULA, AZURE], func(): return heart + FxKit.random_direction() * rand(0.4, r * 0.75), func(): return Vector3.ZERO, 0.5, {sway = 0.05, tumble = false, gain = 1.8})
	globe(c, "energy", ORB, 0.3, GATHER - 0.3, NEBULA, func(_k): return heart, func(k): return 0.15 + 0.4 * k * k, func(_k): return 1.0, {gain = 1.6})
	flare(c, 0.3, GATHER - 0.3, STAR, PEARL, func(_k): return heart, func(k): return 0.6 + 2.2 * k * k, func(_k): return 1.0)
	hit(c, GATHER, NEBULA, heart, r)
	cue(c, GATHER, func(): world.explosion(at(c, heart), r * 0.85, NEBULA.main, FxBurst.DOME))
	mark(c, GATHER, AFTER, RAYS, PEARL, ground, func(_k): return r * 1.6, func(k): return 1.0 - k, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 20.0, gain = 1.5})
	for i in 40:
		var way := FxKit.random_direction()
		var speed: float = rand(3.0, 7.0)
		var at_fn := func(k): return heart + way * speed * 0.7 * out(k)
		glyph(c, GATHER, rand(0.5, 0.8), GLINT, gases[i % gases.size()], at_fn, func(k): return 0.9 * (1.0 - k), func(_k): return 1.0, {gain = 1.8})
	shine(c, heart, r * 1.8, NEBULA.main, func(age): return 0.5 + 0.6 * age / GATHER if age < GATHER else 2.8 * maxf(0.0, 1.0 - (age - GATHER) / AFTER))


func umbral_eclipse(c: Cast, r: float) -> void:
	const COVER := 1.2
	const DARK := 0.6
	const AFTER := 0.8
	var sun := Vector3(0.0, 3.0, r * 0.1)
	var ground := FxKit.flat(sun)
	var stood: Basis = stand(Vector3.BACK)
	var total := COVER + DARK
	mark(c, 0.0, total + AFTER, SUNBURST, SUN, ground, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3) * (0.35 if k * (total + AFTER) > COVER and k * (total + AFTER) < total else 1.0), {count = 16.0, spin = 1.0, gain = 1.2})
	mark_placed(c, 0.0, total, CORONA, SUN, func(_k): return Transform3D(stood * Basis.from_scale(Vector3.ONE * 2.4), sun), func(k): return fade(k, 0.08, 0.02), {spin = 2.0, count = 12.0, gain = 1.8})
	globe(c, "energy", ORB, 0.0, COVER, SUN, func(_k): return sun, func(_k): return 1.05, func(k): return 1.0 - k * 0.9, {gain = 1.4})
	# The moon slides across the sun's face.
	globe(c, "void", 0, 0.0, total, VOID, func(k): return sun + Vector3(2.6 * (1.0 - smoothstep(0.0, 1.0, minf(k * total / COVER, 1.0))), 0.0, 0.35), func(_k): return 1.12, func(k): return fade(k, 0.1, 0.02))
	disc(c, COVER, DARK + AFTER, SWIRL, VOID, ground, func(_k): return r, func(k): return fade(k, 0.1, 0.4) * 0.8, {spin = 2.0})
	mark(c, COVER, DARK, CORONA, SHADOW, ground, func(_k): return r * 1.1, func(k): return fade(k, 0.2, 0.2), {spin = 2.0, count = 10.0, gain = 1.3})
	twinkle(c, 24, COVER, total, PEARL, func(): return within(ground, r, 0.4, 4.0), 0.5)
	# The diamond ring: light bursts back from one edge.
	var bead := sun + Vector3(-0.85, 0.85, 0.4)
	glyph_at(c, total - 0.05, 0.7, GLINT, PEARL, bead, 4.4, 2.0)
	flare_at(c, total, 0.5, STAR, SUN, bead, 5.0)
	column(c, total, AFTER, LIGHT, SUN, ground, func(_k): return Vector2(r * 0.5, 10.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -2.0})
	hit(c, total, SUN, ground + Vector3.UP * 0.3, r * 1.1)
	cue(c, total, func(): world.explosion(at(c, ground + Vector3.UP * 0.5), r * 0.7, SUN.main, FxBurst.DOME))
	mark(c, total, AFTER, RAYS, SUN, ground, func(_k): return r * 1.6, func(k): return 1.0 - k, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 20.0, gain = 1.5})
	shine(c, ground + Vector3.UP, r * 1.8, SUN.main, func(age): return 1.2 * (1.0 - 0.8 * age / COVER) if age < COVER else (0.2 if age < total else 3.0 * maxf(0.0, 1.0 - (age - total) / AFTER)))


func time_shatter(c: Cast, r: float) -> void:
	const TICK := 1.0
	const FREEZE := 0.35
	const AFTER := 0.9
	var spot := Vector3(0.0, 0.0, r * 0.15)
	var heart := spot + Vector3.UP * 1.2
	var crack := TICK + FREEZE
	mark(c, 0.0, crack, DIAL, CHRONO, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.02), {spin = 6.0, gain = 1.5})
	mark_placed(c, 0.0, TICK, DIAL, GOLD, func(_k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 1.3), heart + Vector3.UP * 1.2), func(k): return fade(k, 0.1, 0.05), {spin = 12.0, gain = 1.6})
	globe(c, "energy", HEXES, 0.0, crack, CHRONO, func(_k): return heart, func(k): return 1.5 * out(minf(k * crack / 0.3, 1.0)), func(k): return fade(k, 0.05, 0.02) * 0.7, {gain = 1.2})
	var t := 0.0
	while t < TICK:
		disc(c, t, 0.2, SHOCK, CHRONO, spot, func(k): return r * 0.9 * out(k), func(k): return (1.0 - k) * 0.6, {band = 0.08})
		glyph_at(c, t, 0.2, GLINT, GOLD, heart + Vector3.UP * 1.2, 1.0, 1.6)
		t += 0.2
	# It stops; everything hangs white for a breath; then it breaks like glass.
	flare(c, TICK, FREEZE, STAR, PEARL, func(_k): return heart, func(k): return 2.2 + 0.6 * k, func(_k): return 1.0)
	globe(c, "energy", SHELL, TICK, FREEZE, PEARL, func(_k): return heart, func(_k): return 1.5, func(_k): return 1.0, {gain = 1.5})
	bolt(c, TICK, FREEZE, PEARL, heart + Vector3(-1.3, 1.0, 0.2), heart + Vector3(1.1, -1.0, 0.2), 0.06, 7, 0.3)
	bolt(c, TICK + 0.1, FREEZE - 0.1, PEARL, heart + Vector3(0.9, 1.2, 0.2), heart + Vector3(-0.6, -1.1, 0.2), 0.05, 6, 0.3)
	hit(c, crack, CHRONO, heart, r)
	disc(c, crack, AFTER, CRACKS, CHRONO, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	for i in 40:
		var way := FxKit.random_direction()
		var v: Vector3 = way * rand(3.0, 7.0) + Vector3.UP * rand(0.0, 3.0)
		var size: float = rand(0.4, 1.0)
		var spin: float = rand(0.0, TAU)
		var turn: float = rand(-9.0, 9.0)
		var at_fn := func(k): return heart + way * 1.3 + v * k * 0.7 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.3
		glyph(c, crack, rand(0.6, 0.9), GEM, GOLD if i % 3 == 0 else (CHRONO if i % 3 == 1 else PEARL), at_fn, func(k): return size * (1.0 - 0.4 * k), func(k): return 1.0 - k * k, {turn = func(k): return tumble(spin + k * turn, spin), gain = 1.8, slim = 0.7})
	twinkle(c, 20, crack, crack + 0.5, PEARL, func(): return heart + FxKit.random_direction() * rand(0.5, 3.0), 0.7)
	shine(c, heart, r * 1.7, CHRONO.main, func(age): return 0.7 if age < TICK else (1.6 if age < crack else 2.6 * maxf(0.0, 1.0 - (age - crack) / AFTER)))


func wishing_stars(c: Cast, r: float) -> void:
	const RISE := 1.5
	const BURST := 1.9
	const AFTER := 1.1
	var wish := Vector3(0.0, 4.0, 0.0)
	mark(c, 0.0, BURST + AFTER, GALAXY, STELLAR, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.3), {count = 10.0, spin = 1.5, gain = 1.5})
	mark(c, 0.0, BURST + AFTER, PENTACLE, STELLAR, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.3), {count = 5.0, spin = 2.0, gain = 1.2})
	# Stars lift off the ground one by one and gather overhead.
	for i in 18:
		var from := within(Vector3.ZERO, r * 0.9, 0.1, 0.2)
		var start: float = rand(0.0, RISE - 0.7)
		var side: Vector3 = around(rand(0.0, TAU)) * rand(0.5, 1.5)
		var life := BURST - start
		var at_fn := func(k): return from.lerp(wish, smoothstep(0.0, 1.0, minf(k * life / 0.9, 1.0))) + side * sin(minf(k * life / 0.9, 1.0) * PI)
		flare(c, start, life, STAR, FEY if i % 3 == 0 else STELLAR, at_fn, func(_k): return 0.8, func(_k): return 1.0, 1.5)
		trail(c, start, 0.9, STELLAR, func(k): return at_fn.call(k * 0.9 / life), 0.16, {tail = 0.35, gain = 1.3})
		mark(c, start, 0.5, RIPPLES, STELLAR, from, func(k): return 0.2 + 0.6 * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0})
	flare(c, 0.6, BURST - 0.6, STAR, PEARL, func(_k): return wish, func(k): return 1.0 + 3.0 * k * k, func(_k): return 1.0)
	globe(c, "energy", ORB, 0.6, BURST - 0.6, STELLAR, func(_k): return wish, func(k): return 0.2 + 0.4 * k, func(_k): return 1.0, {gain = 1.7})
	# Then it bursts, and they come down everywhere as a slow rain of light.
	glyph_at(c, BURST, 0.5, GLINT, PEARL, wish, 6.0, 2.0)
	drift(c, 70, BURST, BURST + 0.15, AFTER, GLINT, [STELLAR, PEARL, FEY], func(): return wish + FxKit.random_direction() * 0.3, func(): return around(rand(0.0, TAU)) * rand(0.5, r * 0.9) + Vector3.DOWN * rand(2.6, 3.6), 0.6, {sway = 0.1, tumble = false, gain = 1.9})
	mark(c, BURST + 0.5, AFTER - 0.5, RAYS, STELLAR, Vector3.ZERO, func(_k): return r * 1.3, func(k): return (1.0 - k) * 0.8, {progress = func(k): return out(k), count = 18.0})
	disc(c, BURST + 0.6, 0.5, SHOCK, STELLAR, Vector3.ZERO, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	shine(c, Vector3.UP * 2.0, r * 1.8, STELLAR.main, func(age): return 0.5 + 0.6 * age / BURST if age < BURST else 2.4 * maxf(0.0, 1.0 - (age - BURST) / AFTER))


# ======== The Grace set (was FxSkillsGrace.cs) ========
# The fifth set's graceful half: blades that leave petals, stars and butterflies behind them,
# the living things of the woods, the light of heaven, and five blessings.

func grace(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.LOTUS_FLURRY: lotus_flurry(c, r)
		FxSkill.STARLIT_CRESCENT: starlit_crescent(c, r)
		FxSkill.BUTTERFLY_WALTZ: butterfly_waltz(c, r)
		FxSkill.TWIN_MOONS: twin_moons(c, r)
		FxSkill.FEATHER_FAN: feather_fan(c, r)
		FxSkill.IAIDO_BLOOM: iaido_bloom(c, r)
		FxSkill.RIBBON_DANCE: ribbon_dance(c, r)
		FxSkill.PRISMATIC_EDGE: prismatic_edge(c, r)
		FxSkill.DIAMOND_LANCE: diamond_lance(c, r)
		FxSkill.BLOSSOM_RAIN: blossom_rain(c, r)
		FxSkill.BUTTERFLY_SWARM: butterfly_swarm(c, r)
		FxSkill.FAIRY_RING: fairy_ring(c, r)
		FxSkill.LEAF_CYCLONE: leaf_cyclone(c, r)
		FxSkill.WISP_COMPANIONS: wisp_companions(c, r)
		FxSkill.DANDELION_DRIFT: dandelion_drift(c, r)
		FxSkill.THORN_CROWN: thorn_crown(c, r)
		FxSkill.SPIRIT_BLOOM: spirit_bloom(c, r)
		FxSkill.BLOOM_BURST: bloom_burst(c, r)
		FxSkill.WINGS_OF_DAWN: wings_of_dawn(c, r)
		FxSkill.HALO_DESCENT: halo_descent(c, r)
		FxSkill.FEATHER_STORM: feather_storm(c, r)
		FxSkill.DAWN_RAYS: dawn_rays(c, r)
		FxSkill.SACRED_LOTUS: sacred_lotus(c, r)
		FxSkill.STAR_OF_GRACE: star_of_grace(c, r)
		FxSkill.LANTERNS_OF_HOPE: lanterns_of_hope(c, r)
		FxSkill.CHOIR_OF_RINGS: choir_of_rings(c, r)
		FxSkill.GUARDIAN_SPIRIT: guardian_spirit(c, r)
		FxSkill.HEART_SURGE: heart_surge(c, r)
		FxSkill.STAR_BLESSING: star_blessing(c, r)
		FxSkill.BUTTERFLY_RENEWAL: butterfly_renewal(c, r)
		FxSkill.MOONLIT_VEIL: moonlit_veil(c, r)
		FxSkill.CRYSTAL_AEGIS: crystal_aegis(c, r)
		_: glory(skill, c, r, span)


## A random point in a disc of [param r] round [param centre], between two heights.
static func within(centre: Vector3, r: float, low := 0.0, high := 0.0) -> Vector3:
	return centre + around(rand(0.0, TAU)) * r * sqrt(rand(0.0, 1.0)) + Vector3.UP * rand(low, high)

# ---- Blades.

func lotus_flurry(c: Cast, r: float) -> void:
	const CUTS := 6
	const EVERY := 0.09
	const END := CUTS * EVERY + 0.1
	var spot := Vector3(0.0, 0.0, r * 0.35)
	mark(c, 0.0, END + 0.7, LOTUS, PETAL, spot, func(_k): return r * 0.7, func(k): return fade(k, 0.05, 0.4), {count = 8.0, gain = 1.3})
	for i in CUTS:
		var plane: Basis = Basis(Vector3.UP, rand(-0.6, 0.6)) * Basis(Vector3.BACK, deg_to_rad(rand(-70.0, 70.0)))
		crescent(c, i * EVERY, 0.26, Transform3D(plane, Vector3(0.0, 1.1, r * 0.05)), r * 0.75, 150.0, PETAL if i % 2 == 0 else PEARL, 0.22, 0.4, 1.5)
	drift(c, 44, 0.05, END, 1.1, LEAFLET, [PETAL, ROSE, PEARL], func(): return within(spot, r * 0.45, 0.5, 1.8), func(): return around(rand(0.0, TAU)) * rand(0.5, 2.0) + Vector3.UP * rand(0.0, 1.5), 0.36, {gravity = 2.0, slim = 0.5})
	hit(c, END, ROSE, spot + Vector3.UP * 0.8, r * 0.6)
	mark(c, END, 0.6, LOTUS, ROSE, spot, func(k): return r * 0.7 * (1.0 + 0.25 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, count = 8.0, gain = 1.6})
	twinkle(c, 16, 0.0, END + 0.3, PEARL, func(): return within(spot, r * 0.6, 0.3, 2.0), 0.6)
	shine(c, spot + Vector3.UP, r * 1.4, PETAL.main, func(age): return 0.8 + 1.4 * bump(age, END, 0.5))


func starlit_crescent(c: Cast, r: float) -> void:
	const LIFE := 0.36
	mark(c, 0.0, 1.2, GALAXY, STELLAR, Vector3.ZERO, func(_k): return r * 1.05, func(k): return fade(k, 0.1, 0.6), {count = 9.0, spin = 2.0, gain = 1.3})
	crescent(c, 0.0, LIFE, Transform3D(Basis(Vector3.BACK, deg_to_rad(-6.0)), Vector3.UP * 1.0), r, 190.0, STELLAR, 0.34, 0.32, 1.6)
	crescent(c, 0.04, LIFE, Transform3D(Basis(Vector3.BACK, deg_to_rad(-6.0)), Vector3.UP * 1.15), r * 0.86, 190.0, FEY, 0.18, 0.36, 1.2)
	# Stars left hanging along the arc of the cut.
	for i in 26:
		var angle := deg_to_rad(95.0) - i * deg_to_rad(190.0) / 25.0
		var here: Vector3 = around(angle) * r * rand(0.72, 1.0) + Vector3.UP * rand(0.7, 1.4)
		var s: float = rand(0.4, 0.9)
		glyph(c, i * 0.006 + 0.03, rand(0.5, 0.9), GLINT, FEY if i % 3 == 0 else STELLAR, func(k): return here + Vector3.DOWN * 0.4 * k, func(k): return s * sin(minf(k * 1.4, 1.0) * PI), func(_k): return 1.0, {gain = 1.7})
	disc(c, 0.04, 0.45, SHOCK, STELLAR, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	for i in 22:
		var way: Vector3 = around(rand(-1.6, 1.6))
		spark(c, rand(0.02, 0.14), rand(0.4, 0.6), STELLAR, way * r * 0.9 + Vector3.UP, way * rand(2.0, 5.0) + Vector3.UP * rand(0.0, 3.0), GRAVITY * 0.4, 0.05, 0.04)
	shine(c, Vector3.UP, r * 1.5, STELLAR.main, func(age): return 1.8 * maxf(0.0, 1.0 - age / 0.6))


func butterfly_waltz(c: Cast, r: float) -> void:
	const LIFE := 0.9
	mark(c, 0.0, LIFE + 0.6, LOTUS, FEY, Vector3.ZERO, func(_k): return r * 0.8, func(k): return fade(k, 0.05, 0.4), {count = 6.0, spin = 3.0, gain = 1.2})
	for i in 3:
		var start := i * 0.22
		var twist := i * 2.1
		var high := 0.8 + i * 0.3
		var tilt := Basis(Vector3.RIGHT, deg_to_rad(7.0 if i % 2 == 0 else -7.0))
		crescent_moving(c, start, 0.34, func(k): return Transform3D(tilt * Basis(Vector3.UP, k * 2.6 + twist) * Basis.from_scale(Vector3.ONE * (0.4 + 0.6 * out(k))), Vector3.UP * high),
			r, 360.0, FEY if i % 2 == 0 else ROSE, 0.18, 0.55, 1.5)
	for i in 28:
		var phase: float = rand(0.0, TAU)
		var far: float = rand(0.5, 1.0) * r
		var start: float = rand(0.0, 0.5)
		var high: float = rand(0.6, 1.2)
		var size: float = rand(0.4, 0.65)
		var at_fn := func(k): return around(phase + k * 2.4) * far * (0.35 + 0.75 * out(k)) + Vector3.UP * (high + 1.4 * k + 0.15 * sin(k * 20.0 + phase))
		glyph(c, start, 1.0, FLUTTER, ROSE if i % 3 == 0 else (FEY if i % 3 == 1 else PEARL), at_fn, func(_k): return size, func(k): return fade(k, 0.15, 0.3), {gain = 1.7})
	twinkle(c, 18, 0.1, LIFE, PEARL, func(): return within(Vector3.ZERO, r, 0.4, 2.2), 0.5)
	disc(c, 0.0, 0.45, SHOCK, FEY, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.2})
	shine(c, Vector3.UP, r * 1.4, FEY.main, func(age): return 1.2 * fade(age / (LIFE + 0.4), 0.05, 0.5))


func twin_moons(c: Cast, r: float) -> void:
	const SECOND := 0.16
	const LIFE := 0.34
	var hub := Vector3(0.0, 1.1, 0.0)
	mark(c, 0.0, 1.1, CORONA, MOON, Vector3(0.0, 0.0, r * 0.3), func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.6), {spin = 2.0, gain = 1.2})
	for i in 2:
		var roll := Basis(Vector3.BACK, deg_to_rad(42.0 if i == 0 else -42.0))
		var start := i * SECOND
		crescent(c, start, LIFE, Transform3D(roll, hub), r, 170.0, MOON, 0.36, 0.3, 1.6)
		crescent(c, start + 0.03, LIFE, Transform3D(roll, hub + Vector3.UP * 0.12), r * 0.85, 170.0, PHANTOM, 0.16, 0.36, 1.1)
		# A sickle moon hangs where each cut ends.
		var tip: Vector3 = hub + roll * around(deg_to_rad(-80.0)) * r * 0.9
		glyph_at(c, start + 0.1, 0.7, SICKLE, MOON, tip, 1.1, 1.6)
	var cross := hub + Vector3.BACK * r * 0.75
	hit(c, SECOND + 0.1, MOON, cross, r * 0.5)
	glyph(c, 0.0, 1.0, SICKLE, MOON, func(k): return Vector3.UP * (3.0 + 0.3 * k), func(k): return 1.5 * overshoot(minf(k * 4.0, 1.0)), func(k): return fade(k, 0.1, 0.5), {gain = 1.6})
	twinkle(c, 18, 0.05, 0.6, MOON, func(): return hub + around(rand(-1.5, 1.5)) * r * rand(0.6, 1.0) + Vector3.UP * rand(-0.6, 0.9), 0.55)
	shine(c, cross, r * 1.5, MOON.main, func(age): return 1.8 * maxf(0.0, 1.0 - age / 0.7))


func feather_fan(c: Cast, r: float) -> void:
	const FEATHERS := 9
	const FLIGHT := 0.38
	var reach := r * 1.5
	var hand := Vector3(0.0, 1.2, 0.4)
	flare_at(c, 0.0, 0.25, STAR, GOLD, hand, 2.2)
	crescent(c, 0.0, 0.26, Transform3D(Basis.IDENTITY, Vector3.UP * 1.1), 1.6, 150.0, GOLD, 0.3, 0.4, 1.4)
	for i in FEATHERS:
		var angle := (i - (FEATHERS - 1) * 0.5) * 0.14
		var to: Vector3 = around(angle) * reach + Vector3.UP * 0.9
		var start := absf(i - (FEATHERS - 1) * 0.5) * 0.015
		var way := (to - hand).normalized()
		var at_fn := func(k): return hand.lerp(to, k)
		glyph(c, start, FLIGHT, PLUME, GOLD if i % 2 == 0 else PEARL, at_fn, func(k): return 0.6 + 0.5 * minf(k * 4.0, 1.0), func(k): return fade(k, 0.2, 0.12), {up = func(_k): return way, gain = 1.8, slim = 0.38})
		line(c, start, FLIGHT, GOLD, func(k): return at_fn.call(maxf(k - 0.12, 0.0)), func(_k): return way * 1.8, 0.08, func(_k): return 0.8)
		glyph_at(c, start + FLIGHT, 0.3, GLINT, GOLD, to, 1.4, 1.7)
		mark(c, start + FLIGHT, 0.35, RAYS, GOLD, FxKit.flat(to), func(_k): return 0.9, func(k): return (1.0 - k) * (1.0 - k), {progress = func(k): return out(minf(k * 2.5, 1.0)), count = 10.0, gain = 1.2})
		# Where it lands it breaks into a few small feathers that drift down.
		drift(c, 3, start + FLIGHT - 0.04, start + FLIGHT + 0.04, 1.0, PLUME, [GOLD, PEARL], func(): return to + FxKit.jitter(0.2), func(): return FxKit.jitter(0.7) + Vector3.UP * rand(0.4, 1.2), 0.42, {gravity = 2.0, sway = 0.35, slim = 0.42})
	drift(c, 14, FLIGHT, FLIGHT + 0.2, 0.9, PLUME, [GOLD, PEARL], func(): return around(rand(-0.6, 0.6)) * reach * rand(0.8, 1.0) + Vector3.UP * rand(0.6, 1.6), func(): return Vector3(0.0, -0.8, 0.0), 0.45, {slim = 0.4})
	shine(c, Vector3(0.0, 1.0, reach * 0.6), reach, GOLD.main, func(age): return 1.5 * bump(age, 0.0, 0.8))


func iaido_bloom(c: Cast, r: float) -> void:
	const PAUSE := 0.38
	var mid := Vector3(0.0, 1.0, r * 0.3)
	var half := r * 1.05
	# The cut itself: one hairline across everything in front, gone almost at once.
	line(c, 0.0, 0.14, PEARL, func(_k): return mid, func(k): return Vector3.RIGHT * half * 2.0 * out(minf(k * 3.0, 1.0)), 0.22, func(k): return 1.0 - k * k)
	line(c, 0.0, PAUSE + 0.2, STEEL, func(_k): return mid, func(_k): return Vector3.RIGHT * half * 2.0, 0.035, func(k): return fade(k, 0.0, 0.3))
	glyph_at(c, 0.0, 0.2, GLINT, PEARL, mid + Vector3.LEFT * half, 2.2, 1.8)
	# A beat later it opens: blossom all along the line.
	for i in 9:
		var here := mid + Vector3.RIGHT * (i - 4) * half / 4.5
		var moment := PAUSE + absi(i - 4) * 0.025
		crescent(c, moment, 0.28, Transform3D(Basis(Vector3.UP, rand(0.0, TAU)) * Basis(Vector3.BACK, rand(-1.2, 1.2)), here), 0.95, 150.0, PETAL if i % 2 == 0 else ROSE, 0.3, 0.35, 1.5)
		glyph_at(c, moment, 0.3, GLINT, PEARL, here, 1.6, 1.6)
	drift(c, 60, PAUSE, PAUSE + 0.12, 1.3, LEAFLET, [PETAL, ROSE, PEARL], func(): return mid + Vector3.RIGHT * rand(-half, half) + Vector3.UP * rand(-0.3, 0.3),
		func(): return Vector3(rand(-1.0, 1.0), rand(0.5, 3.5), rand(-1.5, 1.5)), 0.36, {gravity = 3.0, slim = 0.5})
	mark(c, PAUSE, 0.9, LOTUS, PETAL, FxKit.flat(mid), func(_k): return r * 0.75, func(k): return fade(k, 0.02, 0.6), {count = 8.0, gain = 1.3})
	disc(c, PAUSE, 0.45, SHOCK, PETAL, FxKit.flat(mid), func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3, stretch = Vector3(1.0, 1.0, 0.5)})
	shine(c, mid, r * 1.5, PETAL.main, func(age): return 0.4 if age < PAUSE else 2.0 * maxf(0.0, 1.0 - (age - PAUSE) / 0.6))


func ribbon_dance(c: Cast, r: float) -> void:
	const LIFE := 2.4
	var silks := [ROSE, FEY, GOLD]
	mark(c, 0.0, LIFE, FILIGREE, ROSE, Vector3.ZERO, func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.2), {count = 9.0, spin = 3.0, gain = 1.2})
	for i in silks.size():
		var phase := i * TAU / silks.size()
		var far := r * (0.42 + 0.08 * i)
		var path := func(s): return around(phase + s * 15.0) * far * (0.8 + 0.2 * sin(s * 9.0 + phase)) + Vector3.UP * (1.2 + 0.8 * sin(s * 11.0 + phase))
		ribbon(c, 0.0, LIFE, 0, silks[i], path, func(k): return [maxf(0.0, k - 0.16), k], 0.5, func(k): return fade(k, 0.02, 0.12), 1.6)
		ribbon(c, 0.0, LIFE, 0, PEARL, path, func(k): return [maxf(0.0, k - 0.07), k], 0.16, func(k): return fade(k, 0.02, 0.12), 1.2)
		flare(c, 0.0, LIFE, STAR, silks[i], path, func(_k): return 0.9, func(k): return fade(k, 0.03, 0.1))
	twinkle(c, 40, 0.0, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, r * 0.6, 0.3, 2.3), 0.45)
	var t := 0.3
	while t < LIFE - 0.4:
		disc(c, t, 0.5, SHOCK, ROSE, Vector3.ZERO, func(k): return r * 0.8 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.1})
		t += 0.5
	shine(c, Vector3.UP, r, ROSE.main, func(age): return 0.9 * fade(age / LIFE, 0.05, 0.15))


func prismatic_edge(c: Cast, r: float) -> void:
	const EVERY := 0.05
	const LIFE := 0.34
	mark(c, 0.0, 1.0, SUNBURST, PEARL, Vector3.ZERO, func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.6), {count = 12.0, spin = 3.0, gain = 1.1})
	for i in PRISM.size():
		var roll := Basis(Vector3.BACK, deg_to_rad(-50.0 + i * 20.0))
		crescent(c, i * EVERY, LIFE, Transform3D(roll, Vector3.UP * 1.1), r * (0.82 + 0.035 * i), 150.0, PRISM[i], 0.22, 0.34, 1.5)
		var tip := Vector3.UP * 1.1 + roll * Vector3.BACK * r * 0.85
		glyph_at(c, i * EVERY + 0.08, 0.4, GLINT, PRISM[i], tip, 1.3, 1.7)
	var end := PRISM.size() * EVERY
	hit(c, end, PEARL, Vector3(0.0, 1.0, r * 0.8), r * 0.55)
	for i in 30:
		var way: Vector3 = around(rand(-1.2, 1.2))
		spark(c, rand(0.05, end), rand(0.4, 0.6), PRISM[i % PRISM.size()], way * r * 0.8 + Vector3.UP * rand(0.4, 1.8), way * rand(2.0, 5.0) + Vector3.UP * rand(0.0, 3.0), GRAVITY * 0.5, 0.06, 0.04)
	twinkle(c, 14, 0.0, end + 0.2, PEARL, func(): return around(rand(-1.2, 1.2)) * r * rand(0.5, 1.0) + Vector3.UP * rand(0.3, 2.0), 0.6)
	shine(c, Vector3(0.0, 1.0, r * 0.5), r * 1.5, PEARL.main, func(age): return 1.9 * maxf(0.0, 1.0 - age / 0.8))


func diamond_lance(c: Cast, r: float) -> void:
	const THRUST := 0.1
	const HOLD := 0.3
	var reach := r * 1.5
	var hand := Vector3(0.0, 1.1, 0.4)
	var tip := Vector3(0.0, 1.1, reach)
	tube(c, 0.0, THRUST + HOLD, BEAM, STEEL, func(k): return [hand, hand.lerp(tip, out(minf(k * (THRUST + HOLD) / THRUST, 1.0)))], func(k): return 0.14 * (1.0 - k * 0.7), func(k): return fade(k, 0.0, 0.5), {speed = 5.0, gain = 1.7})
	line(c, 0.0, THRUST + HOLD, PEARL, func(_k): return hand.lerp(tip, 0.5), func(_k): return (tip - hand) * 1.05, 0.3, func(k): return (1.0 - k) * (1.0 - k))
	for i in 7:
		var s := (i + 1.0) / 7.0
		var here := hand.lerp(tip, s)
		var moment := THRUST * s
		glyph(c, moment, 0.5, GEM, STEEL if i % 2 == 0 else AZURE, func(k): return here + Vector3.UP * 0.3 * k, func(k): return (0.5 + 0.5 * s) * (1.0 - 0.3 * k), func(k): return fade(k, 0.0, 0.5), {up = func(k): return Vector3(sin(k * 3.0 + s * 5.0), 1.0, 0.0), gain = 1.7})
		mark_placed(c, moment, 0.35, RIPPLES, STEEL, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.3 + (0.5 + s) * k)), here), func(k): return 1.0 - k, {count = 1.5, spin = 0.0, gain = 1.4})
	hit(c, THRUST, STEEL, tip, r * 0.5)
	glyph_at(c, THRUST, 0.5, GEM, PEARL, tip, 1.8, 1.8)
	for i in 20:
		spark(c, THRUST, rand(0.3, 0.5), STEEL if i % 2 == 0 else AZURE, tip, FxKit.random_direction() * rand(2.0, 6.0) + Vector3.BACK * 3.0, GRAVITY * 0.5, 0.06, 0.04)
	twinkle(c, 12, THRUST, THRUST + HOLD, PEARL, func(): return hand.lerp(tip, rand(0.2, 1.0)) + FxKit.jitter(0.4), 0.5, 0.35)
	shine(c, tip, r, STEEL.main, func(age): return 2.0 * bump(age, THRUST, 0.5))

# ---- The woods.

func blossom_rain(c: Cast, r: float) -> void:
	const LIFE := 3.0
	mark(c, 0.0, LIFE, LOTUS, PETAL, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.2), {count = 10.0, spin = 1.5, gain = 1.1})
	disc(c, 0.0, LIFE, GLOW, PETAL, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.3)
	drift(c, 110, 0.0, LIFE - 1.2, 1.5, LEAFLET, [PETAL, ROSE, PEARL, PETAL], func(): return within(Vector3.ZERO, r * 0.95, 2.6, 4.0), func(): return Vector3(rand(-0.4, 0.4), rand(-2.4, -1.6), rand(-0.4, 0.4)), 0.34, {sway = 0.4, slim = 0.5})
	for i in 16:
		var spot := within(Vector3.ZERO, r * 0.9)
		mark(c, rand(0.4, LIFE - 0.8), 0.7, RIPPLES, PETAL, spot, func(k): return 0.3 + 0.6 * k, func(k): return (1.0 - k) * 0.8, {count = 2.0, spin = 0.0})
	twinkle(c, 30, 0.2, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 2.5), 0.5)
	shine(c, Vector3.UP, r * 1.4, PETAL.main, func(age): return 0.8 * fade(age / LIFE, 0.1, 0.2))


func butterfly_swarm(c: Cast, r: float) -> void:
	const LIFE := 1.5
	var reach := r * 1.6
	var from := Vector3(0.0, 1.1, 0.3)
	var wings := [FEY, ROSE, HONEY, MINT]
	flare_at(c, 0.0, 0.3, STAR, FEY, from, 2.2)
	for i in 34:
		var to := Vector3(rand(-1.0, 1.0) * r * 0.5, rand(0.5, 2.0), reach * rand(0.8, 1.1))
		var bend := Vector3(rand(-1.5, 1.5), rand(-0.3, 1.2), 0.0)
		var start: float = rand(0.0, 0.6)
		var size: float = rand(0.4, 0.7)
		var flutter: float = rand(0.0, TAU)
		var tone: Tone = wings[i % wings.size()]
		var at_fn := func(k): return from.lerp(to, k) + bend * sin(k * PI) + Vector3.UP * 0.18 * sin(k * 22.0 + flutter)
		glyph(c, start, 0.85, FLUTTER, tone, at_fn, func(_k): return size, func(k): return fade(k, 0.12, 0.2), {up = func(k): return Vector3.UP + heading(at_fn, k, 0.5), gain = 1.8})
		if i % 2 == 0:
			trail(c, start, 0.85, tone, at_fn, 0.14, {tail = 0.22, gain = 1.0})
		if i % 3 == 0:
			glyph_at(c, start + 0.85, 0.3, GLINT, tone, to, 1.0, 1.6)
	twinkle(c, 40, 0.1, LIFE - 0.3, PEARL, func(): return from.lerp(Vector3(0.0, 1.2, reach), rand(0.0, 1.0)) + FxKit.jitter(0.9), 0.4)
	mark(c, 0.5, 0.9, LOTUS, FEY, Vector3(0.0, 0.0, reach), func(_k): return r * 0.55, func(k): return fade(k, 0.1, 0.5), {count = 6.0, gain = 1.3})
	shine(c, Vector3(0.0, 1.0, reach * 0.6), reach, FEY.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.3))


func fairy_ring(c: Cast, r: float) -> void:
	const LIFE := 3.2
	const LIGHTS := 10
	var ring := r * 0.75
	mark(c, 0.0, LIFE, LOTUS, MINT, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.2), {count = 6.0, spin = 2.0, gain = 1.2})
	mark(c, 0.0, LIFE, FILIGREE, MINT, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.2) * 0.8, {count = 10.0, spin = -1.0})
	for i in LIGHTS:
		var spot: Vector3 = around(i * TAU / LIGHTS) * ring
		var start := i * 0.05
		var life := LIFE - start
		var tone: Tone = MINT if i % 2 == 0 else HONEY
		mark(c, start, life, LOTUS, tone, spot, func(_k): return 0.34, func(k): return fade(k, 0.05, 0.2), {count = 5.0, gain = 1.4})
		glyph(c, start, life, WISP, tone, func(k): return spot + Vector3.UP * (0.45 + 0.06 * sin(k * life * 5.0 + start * 40.0)), func(k): return 0.7 * overshoot(minf(k * life / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.12), {gain = 1.6})
		flare(c, start, life, MOTE, tone, func(_k): return spot + Vector3.UP * 0.35, func(_k): return 0.9, func(k): return fade(k, 0.05, 0.15) * 0.5, 1.0)
	# Fairies: bright motes looping round the ring, leaving dust.
	for i in 4:
		var phase := i * TAU / 4.0
		var way := 1.0 if i % 2 == 0 else -1.0
		var at_fn := func(k): return around(phase + k * 7.0 * way) * ring * (0.85 + 0.2 * sin(k * 23.0 + phase)) + Vector3.UP * (0.9 + 0.4 * sin(k * 17.0 + phase))
		flare(c, 0.0, LIFE, STAR, PEARL, at_fn, func(_k): return 0.6, func(k): return fade(k, 0.05, 0.1))
		trail(c, 0.0, LIFE, MINT if i % 2 == 0 else FEY, at_fn, 0.2, {tail = 0.06, gain = 1.4})
	twinkle(c, 44, 0.1, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 1.8), 0.4)
	shine(c, Vector3.UP, r * 1.3, MINT.main, func(age): return 0.8 * fade(age / LIFE, 0.08, 0.15))


func leaf_cyclone(c: Cast, r: float) -> void:
	const LIFE := 2.6
	var reach := r * 0.55
	disc(c, 0.0, LIFE, SWIRL, LEAF, Vector3.ZERO, func(_k): return reach * 1.6, func(k): return fade(k, 0.08, 0.15) * 0.7, {spin = 7.0})
	column(c, 0.0, LIFE, SPIRAL, LEAF, Vector3.ZERO, func(_k): return Vector2(reach * 0.95, 3.0), func(k): return fade(k, 0.06, 0.15) * 0.5, {twist = 1.5, speed = 2.5, gain = 1.1})
	var leaves := [LEAF, HONEY, BARK, MINT]
	for i in 70:
		var phase: float = rand(0.0, TAU)
		var far: float = reach * rand(0.6, 1.3)
		var turn: float = rand(5.0, 8.0)
		var low: float = rand(0.1, 1.4)
		var size: float = rand(0.3, 0.5)
		var at_fn := func(k): return around(phase + k * turn) * far * (1.0 + 0.25 * k) + Vector3.UP * (low + 1.8 * k)
		glyph(c, rand(0.0, LIFE - 0.9), 0.9, LEAFLET, leaves[i % leaves.size()], at_fn, func(_k): return size, func(k): return fade(k, 0.15, 0.3), {up = func(k): return heading(at_fn, k, 1.0), gain = 1.6, slim = 0.5})
	for i in 20:
		var phase: float = rand(0.0, TAU)
		var high: float = rand(0.3, 2.4)
		var at_fn := func(k): return around(phase + k * 5.0) * reach * 1.1 + Vector3.UP * (high + 0.5 * k)
		line(c, rand(0.0, LIFE - 0.5), 0.5, WIND, at_fn, func(k): return heading(at_fn, k, 0.9), 0.05, func(k): return fade(k, 0.2, 0.3) * 0.8)
	shine(c, Vector3.UP, r, LEAF.main, func(age): return 0.8 * fade(age / LIFE, 0.06, 0.15))


func wisp_companions(c: Cast, r: float) -> void:
	const LIFE := 2.4
	const FIRST := 0.5
	const FLIGHT := 0.3
	var foe := Vector3(0.0, 0.8, r * 0.75)
	var kinds := [MINT, FEY, HONEY]
	mark(c, 0.0, LIFE, FILIGREE, MINT, Vector3.ZERO, func(_k): return r * 0.42, func(k): return fade(k, 0.05, 0.2), {count = 6.0, spin = 3.0, gain = 1.2})
	mark(c, FIRST, LIFE - FIRST, RETICLE, MINT, FxKit.flat(foe), func(_k): return 0.9, func(k): return fade(k, 0.05, 0.2) * 0.8, {count = 8.0, spin = 2.0})
	for i in kinds.size():
		var tone: Tone = kinds[i]
		var phase := i * TAU / kinds.size()
		var at_fn := func(k): return around(phase + k * LIFE * 2.4) * r * 0.36 + Vector3.UP * (1.5 + 0.25 * sin(k * LIFE * 5.0 + phase))
		globe(c, "energy", ORB, 0.0, LIFE, tone, at_fn, func(k): return 0.17 * overshoot(minf(k * LIFE / 0.25, 1.0)), func(k): return fade(k, 0.03, 0.1), {gain = 1.6})
		glyph(c, 0.0, LIFE, WISP, tone, func(k): return at_fn.call(k) + Vector3.UP * 0.2, func(_k): return 0.75, func(k): return fade(k, 0.03, 0.1), {gain = 1.5})
		trail(c, 0.0, LIFE, tone, at_fn, 0.22, {tail = 0.08})
		for shot in 4:
			var moment := FIRST + shot * 0.42 + i * 0.14
			var o: Vector3 = at_fn.call(moment / LIFE)
			var bolt_at := func(k): return o.lerp(foe, k) + Vector3.UP * 0.5 * sin(k * PI)
			flare(c, moment, FLIGHT, STAR, tone, bolt_at, func(_k): return 0.8, func(_k): return 1.0)
			trail(c, moment, FLIGHT, tone, bolt_at, 0.22, {tail = 0.5})
			glyph_at(c, moment + FLIGHT, 0.3, GLINT, tone, foe + FxKit.jitter(0.3), 1.3, 1.7)
			disc(c, moment + FLIGHT, 0.3, SHOCK, tone, FxKit.flat(foe), func(k): return 0.9 * out(k), func(k): return 1.0 - k, {band = 0.1})
	twinkle(c, 16, 0.0, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, r * 0.45, 0.8, 2.2), 0.4)
	shine(c, Vector3.UP, r, MINT.main, func(age): return 0.8 * fade(age / LIFE, 0.05, 0.1))


func dandelion_drift(c: Cast, r: float) -> void:
	const PUFF1 := 0.3
	const LIFE := 2.8
	var head := Vector3.UP * 1.2
	globe(c, "energy", SHELL, 0.0, PUFF1, PEARL, func(_k): return head, func(k): return 0.5 + 0.2 * k, func(k): return 0.5 + 0.5 * k, {gain = 1.4})
	glyph(c, 0.0, PUFF1, SNOW, PEARL, func(_k): return head, func(k): return 1.1 + 0.3 * k, func(_k): return 1.0, {gain = 1.6})
	flare_at(c, PUFF1, 0.3, STAR, PEARL, head, 2.6)
	disc(c, PUFF1, 0.5, SHOCK, MINT, Vector3.ZERO, func(k): return r * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.1})
	mark(c, PUFF1, LIFE - PUFF1, RIPPLES, MINT, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.4) * 0.5, {count = 3.0, spin = 0.4})
	# Seeds: each a tiny star on a hair, floating up and away on the wind.
	for i in 46:
		var way: Vector3 = around(rand(0.0, TAU))
		var far: float = rand(0.8, r)
		var rise: float = rand(0.4, 2.2)
		var sway: float = rand(0.0, TAU)
		var life: float = rand(1.6, LIFE - PUFF1)
		var size: float = rand(0.3, 0.5)
		var at_fn := func(k): return head + way * far * out(k) + Vector3.UP * (rise * k + 0.15 * sin(k * 8.0 + sway)) + Vector3(0.6, 0.0, 0.2) * k * k
		glyph(c, PUFF1 + rand(0.0, 0.12), life, SNOW, MINT if i % 4 == 0 else PEARL, at_fn, func(_k): return size, func(k): return fade(k, 0.05, 0.4), {gain = 1.5})
		line(c, PUFF1, life, PEARL, func(k): return at_fn.call(k) + Vector3.DOWN * 0.14, func(_k): return Vector3.UP * 0.26, 0.02, func(k): return fade(k, 0.05, 0.4) * 0.7)
	twinkle(c, 24, PUFF1, LIFE - 0.6, PEARL, func(): return within(head, r * 0.8, -0.5, 2.0), 0.4)
	shine(c, head, r * 1.2, PEARL.main, func(age): return 0.5 + 1.2 * bump(age, PUFF1, 0.6))


func thorn_crown(c: Cast, r: float) -> void:
	const THORNS := 14
	const BURST := 0.3
	const HOLD := 1.2
	var ring := r * 0.6
	mark(c, 0.0, BURST + HOLD, SUNBURST, LEAF, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.05, 0.3), {progress = func(k): return minf(k * (BURST + HOLD) / BURST, 1.0), count = 14.0, gain = 1.2})
	disc(c, 0.0, BURST, TELEGRAPH, LEAF, Vector3.ZERO, func(_k): return ring, func(_k): return 0.6, {progress = func(k): return k})
	for i in THORNS:
		var way: Vector3 = around(i * TAU / THORNS)
		var foot := way * ring * 0.85
		var lean := (way * 0.75 + Vector3.UP).normalized()
		var tall := 2.0 if i % 2 == 0 else 1.3
		var start := BURST + i * 0.012
		var out1 := func(k): return out(minf(k * HOLD / 0.1, 1.0)) * (1.0 - maxf(0.0, (k * HOLD - HOLD + 0.3) / 0.3))
		line(c, start, HOLD, BARK, func(k): return foot + lean * tall * 0.5 * out1.call(k), func(k): return lean * tall * out1.call(k), 0.34, func(k): return fade(k, 0.0, 0.1))
		line(c, start, HOLD, LEAF, func(k): return foot + lean * tall * 0.5 * out1.call(k), func(k): return lean * tall * out1.call(k), 0.12, func(k): return fade(k, 0.0, 0.1))
		glyph_at(c, start + 0.1, 0.4, GLINT, LEAF, foot + lean * tall, 0.9, 1.6)
	disc(c, BURST, 0.45, SHOCK, LEAF, Vector3.ZERO, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	disc(c, BURST, HOLD, CRACKS, BARK, Vector3.ZERO, func(_k): return r * 0.75, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
	drift(c, 30, BURST, BURST + 0.2, 1.1, LEAFLET, [ROSE, CRIMSON, PETAL], func(): return within(Vector3.ZERO, ring, 0.5, 1.6), func(): return around(rand(0.0, TAU)) * rand(0.5, 2.5) + Vector3.UP * rand(1.0, 3.0), 0.32, {gravity = 4.0, slim = 0.55})
	spray(c, BURST, LEAF, Vector3.UP * 0.3, 24, 5.0, {up = 6.0, life = 0.6})
	shine(c, Vector3.UP, r * 1.4, LEAF.main, func(age): return 0.4 if age < BURST else 1.6 * maxf(0.0, 1.0 - (age - BURST) / 0.8))


func spirit_bloom(c: Cast, r: float) -> void:
	const OPEN := 0.6
	const LIFE := 2.6
	const PETALS := 8
	var heart := Vector3.UP * 0.5
	mark(c, 0.0, LIFE, LOTUS, ROSE, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.25), {count = 8.0, spin = 1.0, gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, ROSE, Vector3.ZERO, func(_k): return r * 0.8, func(k): return fade(k, 0.1, 0.25) * 0.4)
	# Two rings of great petals laid outward round a heart of light, opening.
	# C# read the outer loop's layer inside the lambdas after the loops had ended, so there it is
	# always 2 (the loop's end), for both rings: LAYER_END below.
	const LAYER_END := 2
	for layer in 2:
		for i in PETALS:
			var way: Vector3 = around((i + layer * 0.5) * TAU / PETALS)
			var long1 := r * (0.78 if layer == 0 else 0.5)
			var delay := layer * 0.15 + i * 0.02
			var life := LIFE - delay
			var sway := float(i)
			var open := func(k): return overshoot(minf(k * life / OPEN, 1.0))
			glyph(c, delay, life, LEAFLET, ROSE if layer == 0 else PETAL, func(k): return heart + way * long1 * 0.55 * open.call(k) + Vector3.UP * (LAYER_END * 0.25 + 0.1 * sin(k * life * 2.0 + sway)),
				func(k): return long1 * open.call(k), func(k): return fade(k, 0.03, 0.2), {gain = 1.5, slim = 0.55, turn = func(_k): return face(way + Vector3.UP * (0.12 + LAYER_END * 0.4), Vector3.UP)})
	globe(c, "energy", ORB, 0.0, LIFE, HONEY, func(_k): return heart + Vector3.UP * 0.2, func(k): return r * 0.13 * overshoot(minf(k * LIFE / OPEN, 1.0)), func(k): return fade(k, 0.03, 0.15), {gain = 1.6})
	flare(c, 0.0, LIFE, STAR, HONEY, func(_k): return heart + Vector3.UP * 0.3, func(k): return 1.6 + 0.3 * sin(k * LIFE * 6.0), func(k): return fade(k, 0.05, 0.2))
	# Pollen rising from the heart.
	drift(c, 40, OPEN, LIFE - 1.0, 1.1, GLINT, [HONEY, PEARL], func(): return within(heart, r * 0.25, 0.2, 0.5), func(): return Vector3(rand(-0.5, 0.5), rand(0.8, 1.8), rand(-0.5, 0.5)), 0.4, {tumble = false, gain = 1.7})
	disc(c, OPEN * 0.6, 0.5, SHOCK, ROSE, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1})
	shine(c, Vector3.UP, r * 1.3, ROSE.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.2))


func bloom_burst(c: Cast, r: float) -> void:
	const FLIGHT := 0.45
	const GROW := 0.5
	const HOLD := 1.3
	var from := Vector3(0.0, 1.3, 0.3)
	var spot := Vector3(0.0, 0.0, r * 0.45)
	var seed_at := func(k): return from.lerp(spot + Vector3.UP * 0.15, k) + Vector3.UP * 1.6 * sin(k * PI)
	globe(c, "energy", ORB, 0.0, FLIGHT, LEAF, seed_at, func(_k): return 0.16, func(_k): return 1.0, {gain = 1.6})
	trail(c, 0.0, FLIGHT, LEAF, seed_at, 0.3, {tail = 0.4})
	hit(c, FLIGHT, LEAF, spot + Vector3.UP * 0.2, r * 0.45)
	mark(c, FLIGHT, GROW + HOLD, LOTUS, LEAF, spot, func(_k): return r * 0.4, func(k): return fade(k, 0.03, 0.3), {count = 6.0, gain = 1.3})
	var flowers := [ROSE, HONEY, FEY, PETAL, PEARL, ROSE]
	for i in 6:
		var tip: Vector3 = around(i * TAU / 6.0 + rand(-0.2, 0.2)) * r * rand(0.6, 0.8)
		var side: Vector3 = tip.cross(Vector3.UP).normalized() * rand(0.25, 0.45) * (1.0 if i % 2 == 0 else -1.0)
		var path := func(s): return spot + tip * s + side * sin(s * TAU) + Vector3.UP * 0.06
		ribbon(c, FLIGHT, GROW + HOLD, 0, LEAF, path, func(k): return [0.0, minf(k * (GROW + HOLD) / GROW, 1.0)], 0.36, func(k): return fade(k, 0.0, 0.25), 1.3)
		# A flower opens at the end of each vine.
		var end: Vector3 = path.call(1.0)
		var moment := FLIGHT + GROW
		var tone: Tone = flowers[i]
		mark(c, moment, HOLD, LOTUS, tone, FxKit.flat(end), func(k): return 0.55 * overshoot(minf(k * HOLD / 0.25, 1.0)), func(k): return fade(k, 0.0, 0.3), {progress = func(_k): return 1.0, count = 5.0, spin = 2.0, gain = 1.6})
		glyph_at(c, moment, 0.35, GLINT, tone, end + Vector3.UP * 0.3, 1.2, 1.6)
		drift(c, 5, moment, moment + 0.2, 0.9, LEAFLET, [tone], func(): return end + Vector3.UP * 0.3, func(): return FxKit.jitter(0.8) + Vector3.UP * 1.4, 0.28, {gravity = 2.0, slim = 0.5})
	twinkle(c, 18, FLIGHT + GROW, FLIGHT + GROW + HOLD - 0.4, PEARL, func(): return within(spot, r * 0.8, 0.2, 1.2), 0.45)
	shine(c, spot + Vector3.UP, r * 1.3, LEAF.main, func(age): return 0.3 if age < FLIGHT else 1.1 * fade((age - FLIGHT) / (GROW + HOLD), 0.02, 0.3))

# ---- Heaven.

## A pair of wings of light standing behind a point, unfolding. [param facing]
## turns them to the camera, for the back of a ghost that is itself a picture facing it.
func wing_pair(c: Cast, start: float, life: float, tone: Tone, here: Vector3, size: float, gain := 1.6, facing := false) -> void:
	if facing:
		facing_mark(c, start, life, WINGS, tone, func(_k): return here, func(k): return size * (1.0 + 0.03 * sin(k * life * 4.0)), func(k): return fade(k, 0.02, 0.15),
			{progress = func(k): return overshoot(minf(k * life / 0.45, 1.0)) * (0.96 + 0.04 * sin(k * life * 4.0)), count = 9.0, gain = gain, behind = 0.1})
		facing_mark(c, start, life, WINGS, tone.with_main(tone.hot), func(_k): return here, func(_k): return size * 0.72, func(k): return fade(k, 0.02, 0.15) * 0.6,
			{progress = func(k): return out(minf(k * life / 0.6, 1.0)), count = 6.0, gain = gain * 0.8, behind = 0.05})
		return
	var stood: Basis = stand(Vector3.BACK)
	mark_placed(c, start, life, WINGS, tone, func(k): return Transform3D(stood * Basis.from_scale(Vector3.ONE * size * (1.0 + 0.03 * sin(k * life * 4.0))), here), func(k): return fade(k, 0.02, 0.15),
		{progress = func(k): return overshoot(minf(k * life / 0.45, 1.0)) * (0.96 + 0.04 * sin(k * life * 4.0)), count = 9.0, gain = gain})
	mark_placed(c, start, life, WINGS, tone.with_main(tone.hot), func(_k): return Transform3D(stood * Basis.from_scale(Vector3.ONE * size * 0.72), here + Vector3.BACK * 0.05), func(k): return fade(k, 0.02, 0.15) * 0.6,
		{progress = func(k): return out(minf(k * life / 0.6, 1.0)), count = 6.0, gain = gain * 0.8})


func wings_of_dawn(c: Cast, r: float) -> void:
	const LIFE := 3.0
	wing_pair(c, 0.0, LIFE, GOLD, Vector3(0.0, 2.1, -0.25), 2.9)
	mark(c, 0.0, LIFE, SUNBURST, GOLD, Vector3.ZERO, func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.15), {count = 16.0, spin = 1.5, gain = 1.2})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(0.75, 9.0), func(k): return fade(k, 0.08, 0.2) * 0.5, {gain = 1.3, speed = -1.2})
	disc_placed(c, 0.15, LIFE - 0.15, BAND, GOLD, func(k): return lay(Vector3.UP * 2.35, 0.4 * overshoot(minf(k * LIFE / 0.3, 1.0))), func(k): return fade(k, 0.05, 0.15), {band = 0.1, gain = 1.9})
	flare_at(c, 0.0, 0.4, STAR, GOLD, Vector3.UP * 1.6, 4.0)
	disc(c, 0.0, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	drift(c, 30, 0.3, LIFE - 1.4, 1.4, PLUME, [GOLD, PEARL], func(): return Vector3(rand(-2.4, 2.4), rand(2.4, 3.8), rand(-0.6, 0.6)), func(): return Vector3(0.0, rand(-1.6, -1.0), 0.0), 0.5, {sway = 0.45, slim = 0.42})
	twinkle(c, 26, 0.1, LIFE - 0.5, PEARL, func(): return Vector3(rand(-2.6, 2.6), rand(0.6, 3.6), rand(-0.4, 0.4)), 0.5)
	shine(c, Vector3.UP * 1.5, r * 1.4, GOLD.main, func(age): return 1.3 * fade(age / LIFE, 0.06, 0.15))


func halo_descent(c: Cast, r: float) -> void:
	const FALL := 0.8
	const AFTER := 0.9
	var spot := Vector3(0.0, 0.0, r * 0.3)
	var high := func(k): return 7.0 * (1.0 - k) * (1.0 - k) + 0.1
	mark(c, 0.0, FALL + AFTER, SUNBURST, GOLD, spot, func(_k): return r * 0.7, func(k): return fade(k, 0.05, 0.4), {progress = func(k): return minf(k * (FALL + AFTER) / FALL, 1.0), count = 12.0, gain = 1.2})
	mark_placed(c, 0.0, FALL, FILIGREE, GOLD, func(k): return lay(spot + Vector3.UP * high.call(k), r * 0.6, Basis(Vector3.UP, k * 4.0)), func(k): return minf(k * 4.0, 1.0), {progress = func(_k): return 1.0, count = 10.0, gain = 1.7})
	disc_placed(c, 0.0, FALL, BAND, GOLD, func(k): return lay(spot + Vector3.UP * high.call(k), r * 0.62), func(k): return minf(k * 4.0, 1.0), {band = 0.16, gain = 1.6})
	column(c, 0.0, FALL, LIGHT, GOLD, spot, func(k): return Vector2(r * 0.5, high.call(k) + 0.5), func(k): return 0.25 + 0.3 * k, {gain = 1.2, speed = -2.0})
	twinkle(c, 20, 0.0, FALL, PEARL, func(): return within(spot, r * 0.6, 0.5, 5.0), 0.5)
	column(c, FALL, AFTER, LIGHT, GOLD, spot, func(_k): return Vector2(r * 0.62, 11.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -2.5})
	hit(c, FALL, GOLD, spot + Vector3.UP * 0.4, r * 0.75)
	mark(c, FALL, AFTER, FILIGREE, GOLD, spot, func(k): return r * 0.62 * (1.0 + 0.3 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, count = 10.0, gain = 1.6})
	cue(c, FALL, func(): world.explosion(at(c, spot + Vector3.UP * 0.4), r * 0.5, FxTheme.of(FxElement.HOLY), FxBurst.DOME))
	drift(c, 14, FALL, FALL + 0.2, 1.0, PLUME, [GOLD, PEARL], func(): return within(spot, r * 0.5, 1.0, 2.6), func(): return Vector3(0.0, -1.2, 0.0), 0.45, {slim = 0.42})
	shine(c, spot + Vector3.UP, r * 1.6, GOLD.main, func(age): return 0.3 + 0.7 * age / FALL if age < FALL else 2.4 * maxf(0.0, 1.0 - (age - FALL) / AFTER))


func feather_storm(c: Cast, r: float) -> void:
	const LIFE := 2.6
	disc(c, 0.0, LIFE, SWIRL, GOLD, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.15) * 0.6, {spin = 5.0})
	mark(c, 0.0, LIFE, FILIGREE, GOLD, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.15) * 0.8, {count = 12.0, spin = 2.0})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(r * 0.25, 8.0), func(k): return fade(k, 0.08, 0.2) * 0.5, {gain = 1.3, speed = -1.5})
	for i in 72:
		var phase: float = rand(0.0, TAU)
		var far: float = r * rand(0.25, 0.95)
		var turn: float = rand(3.5, 5.5)
		var high: float = rand(0.3, 2.4)
		var size: float = rand(0.55, 0.85)
		var at_fn := func(k): return around(phase + k * turn) * far + Vector3.UP * (high + 0.3 * sin(k * 9.0 + phase))
		glyph(c, rand(0.0, LIFE - 1.0), 1.0, PLUME, PEARL if i % 3 == 0 else GOLD, at_fn, func(_k): return size, func(k): return fade(k, 0.15, 0.25), {up = func(k): return heading(at_fn, k, 1.0) + Vector3.UP * 0.3, gain = 1.7, slim = 0.4})
	var t := 0.2
	while t < LIFE - 0.5:
		var spot := within(Vector3.ZERO, r * 0.8)
		glyph_at(c, t, 0.35, GLINT, PEARL, spot + Vector3.UP, 1.6, 1.7)
		disc(c, t, 0.35, SHOCK, GOLD, spot, func(k): return 1.0 * out(k), func(k): return 1.0 - k, {band = 0.16})
		t += 0.45
	twinkle(c, 24, 0.0, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, r, 0.3, 2.6), 0.45)
	shine(c, Vector3.UP, r * 1.4, GOLD.main, func(age): return 1.0 * fade(age / LIFE, 0.08, 0.15))


func dawn_rays(c: Cast, r: float) -> void:
	const LIFE := 2.2
	const SHAFTS := 7
	var sun := Vector3(-3.0, 12.0, -6.0)
	mark(c, 0.0, LIFE, SUNBURST, DAWN, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.2), {count = 16.0, spin = 1.0, gain = 1.2})
	mark(c, 0.0, LIFE, RAYS, DAWN, Vector3.ZERO, func(_k): return r * 1.1, func(k): return fade(k, 0.1, 0.3) * 0.5, {progress = func(k): return minf(k * 3.0, 1.0), count = 18.0, spin = 0.6})
	for i in SHAFTS:
		var spot: Vector3 = Vector3.ZERO if i == 0 else around(i * TAU / (SHAFTS - 1)) * r * 0.62
		var start := i * 0.13
		var life := LIFE - start
		var top := spot + (sun - spot).normalized() * 11.0
		var wide := 0.3 if i == 0 else 0.17
		tube(c, start, life, BEAM, DAWN, func(_k): return [top, spot], func(k): return wide * out(minf(k * life / 0.2, 1.0)), func(k): return fade(k, 0.0, 0.35) * 0.6, {speed = -1.5, gain = 1.2})
		disc(c, start, life, GLOW, DAWN, spot, func(_k): return 0.9, func(k): return fade(k, 0.05, 0.35) * 0.8, {gain = 1.3})
		mark(c, start, 0.4, RAYS, GOLD, spot, func(_k): return 1.1, func(k): return 1.0 - k, {progress = func(k): return out(k), count = 12.0, gain = 1.4})
		glyph_at(c, start, 0.35, GLINT, PEARL, spot + Vector3.UP * 0.3, 1.5, 1.7)
	drift(c, 34, 0.2, LIFE - 1.1, 1.1, GLINT, [DAWN, PEARL, GOLD], func(): return within(Vector3.ZERO, r * 0.9, 0.1, 0.4), func(): return (sun.normalized() * rand(1.0, 2.4)), 0.4, {tumble = false, gain = 1.6})
	shine(c, Vector3.UP, r * 1.6, DAWN.main, func(age): return 1.3 * fade(age / LIFE, 0.08, 0.25))


func sacred_lotus(c: Cast, r: float) -> void:
	const LIFE := 2.8
	mark(c, 0.0, LIFE, LOTUS, GOLD, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.05, 0.2), {count = 12.0, spin = 1.5, gain = 1.4})
	mark_placed(c, 0.2, LIFE - 0.2, LOTUS, PEARL, func(k): return lay(Vector3.UP * (0.25 + 0.6 * k), r * 0.5, Basis(Vector3.UP, -k * 1.5)), func(k): return fade(k, 0.05, 0.3) * 0.8, {count = 8.0, gain = 1.3})
	mark_placed(c, 0.4, LIFE - 0.4, LOTUS, GOLD, func(k): return lay(Vector3.UP * (0.4 + 1.3 * k), r * 0.28, Basis(Vector3.UP, k * 2.0)), func(k): return fade(k, 0.05, 0.3) * 0.8, {count = 6.0, gain = 1.4})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(r * 0.3, 9.0), func(k): return fade(k, 0.08, 0.25) * 0.8, {gain = 1.5, speed = -1.5})
	disc(c, 0.0, LIFE, GLOW, GOLD, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.2) * 0.35)
	drift(c, 40, 0.2, LIFE - 1.3, 1.3, LEAFLET, [GOLD, PEARL, DAWN], func(): return within(Vector3.ZERO, r * 0.8, 0.1, 0.3), func(): return Vector3(rand(-0.3, 0.3), rand(1.0, 2.2), rand(-0.3, 0.3)), 0.36, {sway = 0.35, slim = 0.5})
	for beat in [0.1, 0.9, 1.7]:
		disc(c, beat, 0.7, SHOCK, GOLD, Vector3.ZERO, func(k): return r * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1, gain = 1.2})
	twinkle(c, 30, 0.2, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.85, 0.2, 2.8), 0.5)
	shine(c, Vector3.UP, r * 1.4, GOLD.main, func(age): return 1.2 * fade(age / LIFE, 0.08, 0.2))


func star_of_grace(c: Cast, r: float) -> void:
	const FALL := 0.7
	const AFTER := 1.0
	var spot := Vector3(0.0, 0.0, r * 0.3)
	var sky := spot + Vector3(1.5, 13.0, -5.0)
	var at_fn := func(k): return sky.lerp(spot + Vector3.UP * 0.3, k * k)
	mark(c, 0.0, FALL + AFTER, PENTACLE, STELLAR, spot, func(_k): return r * 0.75, func(k): return fade(k, 0.04, 0.4), {progress = func(k): return minf(k * (FALL + AFTER) / FALL, 1.0), count = 8.0, spin = 2.0, gain = 1.3})
	flare(c, 0.0, FALL, STAR, STELLAR, at_fn, func(k): return 2.4 + 1.2 * k, func(_k): return 1.0, 1.6)
	globe(c, "energy", ORB, 0.0, FALL, STELLAR, at_fn, func(_k): return 0.3, func(_k): return 1.0, {gain = 1.7})
	trail(c, 0.0, FALL, STELLAR, at_fn, 0.9, {tail = 0.4, gain = 1.5})
	trail(c, 0.0, FALL, PEARL, at_fn, 0.3, {tail = 0.55, gain = 1.3})
	for i in 20:
		var s: float = rand(0.15, 1.0)
		var p: Vector3 = at_fn.call(s)
		glyph(c, s * FALL, rand(0.4, 0.7), GLINT, STELLAR, func(k): return p + FxKit.flat(sky - spot).normalized() * 0.3 * k + Vector3.DOWN * 0.4 * k, func(k): return 0.6 * sin(k * PI), func(_k): return 1.0, {gain = 1.7})
	hit(c, FALL, STELLAR, spot + Vector3.UP * 0.3, r * 0.85)
	cue(c, FALL, func(): world.explosion(at(c, spot + Vector3.UP * 0.3), r * 0.6, STELLAR.main, FxBurst.DOME))
	column(c, FALL, AFTER, LIGHT, STELLAR, spot, func(_k): return Vector2(r * 0.3, 10.0), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.8, speed = -2.0})
	mark(c, FALL, AFTER, RAYS, STELLAR, spot, func(_k): return r * 1.3, func(k): return 1.0 - k, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 16.0, spin = 1.0, gain = 1.4})
	for i in 8:
		var way: Vector3 = around(i * TAU / 8.0)
		var shard := func(k): return spot + way * r * 0.95 * out(k) + Vector3.UP * (0.3 + 1.2 * sin(k * PI))
		flare(c, FALL, 0.6, STAR, STELLAR, shard, func(k): return 1.0 - 0.5 * k, func(k): return 1.0 - k * k)
		trail(c, FALL, 0.6, STELLAR, shard, 0.2, {tail = 0.4})
	shine(c, spot + Vector3.UP, r * 1.8, STELLAR.main, func(age): return 0.3 + 0.6 * age / FALL if age < FALL else 2.6 * maxf(0.0, 1.0 - (age - FALL) / AFTER))


func lanterns_of_hope(c: Cast, r: float) -> void:
	const LIFE := 3.4
	const LANTERNS := 12
	mark(c, 0.0, LIFE, FILIGREE, DAWN, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.05, 0.2), {count = 12.0, spin = 1.0, gain = 1.1})
	disc(c, 0.0, LIFE, GLOW, DAWN, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.2) * 0.3)
	for i in LANTERNS:
		var spot: Vector3 = around(i * TAU / LANTERNS + rand(-0.15, 0.15)) * r * (0.75 if i % 2 == 0 else 0.4)
		var start: float = rand(0.0, 0.9)
		var life: float = LIFE - start - rand(0.0, 0.3)
		var rise: float = rand(2.6, 3.6)
		var sway: float = rand(0.0, TAU)
		var tone: Tone = GOLD if i % 3 == 0 else DAWN
		var at_fn := func(k): return spot + Vector3.UP * (0.3 + rise * k * (0.4 + 0.6 * k)) + Vector3(sin(k * 4.0 + sway), 0.0, cos(k * 3.0 + sway)) * 0.2
		globe(c, "energy", SHELL, start, life, tone, at_fn, func(_k): return 0.3, func(k): return fade(k, 0.08, 0.25), {gain = 1.4})
		glyph(c, start, life, WISP, tone, func(k): return at_fn.call(k) + Vector3.UP * 0.04, func(_k): return 0.5, func(k): return fade(k, 0.08, 0.25), {gain = 1.7})
		flare(c, start, life, MOTE, tone, at_fn, func(_k): return 1.1, func(k): return fade(k, 0.08, 0.25) * 0.55, 1.1)
		disc(c, start, life * 0.6, GLOW, tone, spot, func(k): return 0.6 * (1.0 - k), func(k): return (1.0 - k) * 0.8)
		mark(c, start, 0.5, RIPPLES, tone, spot, func(k): return 0.3 + 0.6 * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0})
	twinkle(c, 34, 0.3, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.4, 3.6), 0.4)
	shine(c, Vector3.UP, r * 1.4, DAWN.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.2))


func choir_of_rings(c: Cast, r: float) -> void:
	const LIFE := 2.8
	var reach := r * 0.45
	mark(c, 0.0, LIFE, RIPPLES, GOLD, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.08, 0.2) * 0.8, {count = 4.0, spin = 0.8, gain = 1.2})
	mark(c, 0.0, LIFE, SUNBURST, GOLD, Vector3.ZERO, func(_k): return reach * 1.1, func(k): return fade(k, 0.05, 0.2), {count = 12.0, spin = 2.0, gain = 1.2})
	# Halos lifting off the ground one after another and widening as they rise.
	for i in 9:
		var start := i * 0.26
		var tone: Tone = PEARL if i % 3 == 0 else GOLD
		disc_placed(c, start, 0.9, BAND, tone, func(k): return lay(Vector3.UP * (0.1 + 2.8 * k), reach * (0.7 + 0.9 * k)), func(k): return fade(k, 0.1, 0.5), {band = 0.14, gain = 1.7})
		mark_placed(c, start, 0.9, FILIGREE, tone, func(k): return lay(Vector3.UP * (0.1 + 2.8 * k), reach * (0.7 + 0.9 * k) * 1.15, Basis(Vector3.UP, k * 2.0)), func(k): return fade(k, 0.1, 0.5) * 0.7, {progress = func(_k): return 1.0, count = 8.0, gain = 1.3})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(reach * 0.5, 7.0), func(k): return fade(k, 0.08, 0.2) * 0.5, {gain = 1.3, speed = -1.5})
	drift(c, 30, 0.0, LIFE - 1.1, 1.1, GLINT, [GOLD, PEARL], func(): return within(Vector3.ZERO, reach * 1.2, 0.2, 0.6), func(): return Vector3.UP * rand(1.4, 2.6), 0.45, {tumble = false, gain = 1.7})
	shine(c, Vector3.UP, r * 1.2, GOLD.main, func(age): return (1.0 + 0.2 * sin(age * 12.0)) * fade(age / LIFE, 0.08, 0.15))


func guardian_spirit(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var behind := Vector3(0.0, 0.0, -0.7)
	mark(c, 0.0, LIFE, FILIGREE, GOLD, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.15), {count = 8.0, spin = 2.0, gain = 1.2})
	wing_pair(c, 0.15, LIFE - 0.15, GOLD, behind + Vector3.UP * 2.3, 2.6, 1.4, true)
	ghost(c, 0.0, LIFE, GOLD, func(_k): return behind, 3.3, 1.7)
	disc_placed(c, 0.3, LIFE - 0.3, BAND, GOLD, func(_k): return lay(behind + Vector3.UP * 3.5, 0.38), func(k): return fade(k, 0.05, 0.15), {band = 0.1, gain = 1.9})
	globe(c, "energy", HEXES, 0.2, LIFE - 0.2, GOLD, func(_k): return Vector3.UP * 1.0, func(k): return 1.25 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.1) * 0.7, {gain = 1.2})
	flare_at(c, 0.0, 0.4, STAR, GOLD, Vector3.UP * 1.5, 3.6)
	disc(c, 0.0, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	drift(c, 18, 0.3, LIFE - 1.3, 1.3, PLUME, [GOLD, PEARL], func(): return Vector3(rand(-2.0, 2.0), rand(2.4, 3.8), rand(-1.0, 0.0)), func(): return Vector3(0.0, rand(-1.4, -0.9), 0.0), 0.45, {sway = 0.4, slim = 0.42})
	twinkle(c, 20, 0.1, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.6, 0.4, 3.4), 0.45)
	shine(c, Vector3.UP * 1.5, r * 1.3, GOLD.main, func(age): return 1.2 * fade(age / LIFE, 0.06, 0.15))

# ---- Blessings.

func heart_surge(c: Cast, r: float) -> void:
	const LIFE := 2.4
	var reach := r * 0.4
	mark(c, 0.0, LIFE, LOTUS, ROSE, Vector3.ZERO, func(_k): return reach * 1.3, func(k): return fade(k, 0.05, 0.2), {count = 6.0, spin = 2.0, gain = 1.3})
	mark(c, 0.0, LIFE, RIPPLES, ROSE, Vector3.ZERO, func(_k): return r * 0.8, func(k): return fade(k, 0.08, 0.2) * 0.6, {count = 3.0, spin = 1.0})
	glyph(c, 0.0, LIFE, HEART, ROSE, func(k): return Vector3.UP * (2.6 + 0.1 * sin(k * LIFE * 6.0)), func(k): return 1.1 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.05, 0.15), {gain = 1.8})
	drift(c, 26, 0.0, LIFE - 1.1, 1.1, HEART, [ROSE, PETAL, PEARL], func(): return within(Vector3.ZERO, reach * 1.2, 0.2, 0.8), func(): return Vector3(rand(-0.3, 0.3), rand(1.2, 2.2), rand(-0.3, 0.3)), 0.42, {sway = 0.25, tumble = false, gain = 1.7})
	column(c, 0.0, LIFE, SPIRAL, ROSE, Vector3.ZERO, func(_k): return Vector2(reach, 2.4), func(k): return fade(k, 0.06, 0.15) * 0.6, {twist = 1.5, speed = 2.0, gain = 1.2})
	for beat in [0.0, 0.8, 1.6]:
		disc(c, beat, 0.6, SHOCK, ROSE, Vector3.ZERO, func(k): return r * 0.8 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1})
	twinkle(c, 18, 0.0, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, reach * 1.4, 0.4, 2.6), 0.45)
	shine(c, Vector3.UP, r, ROSE.main, func(age): return (1.0 + 0.25 * sin(age * 8.0)) * fade(age / LIFE, 0.06, 0.15))


func star_blessing(c: Cast, r: float) -> void:
	const LIFE := 2.8
	var reach := r * 0.45
	mark(c, 0.0, LIFE, GALAXY, STELLAR, Vector3.ZERO, func(_k): return r * 0.8, func(k): return fade(k, 0.08, 0.2), {count = 8.0, spin = 2.0, gain = 1.4})
	mark(c, 0.0, LIFE, PENTACLE, STELLAR, Vector3.ZERO, func(_k): return reach, func(k): return fade(k, 0.05, 0.2), {count = 5.0, spin = 2.0, gain = 1.3})
	for i in 5:
		var phase := i * TAU / 5.0
		var at_fn := func(k): return around(phase + k * LIFE * 2.6) * reach * 1.05 + Vector3.UP * (0.6 + 1.6 * k + 0.2 * sin(k * 14.0 + phase))
		flare(c, 0.0, LIFE, STAR, STELLAR, at_fn, func(_k): return 1.0, func(k): return fade(k, 0.05, 0.1), 1.6)
		trail(c, 0.0, LIFE, STELLAR, at_fn, 0.22, {tail = 0.1, gain = 1.4})
		var last: Vector3 = at_fn.call(1.0)
		glyph_at(c, LIFE, 0.4, GLINT, STELLAR, last, 1.8, 1.8)
	drift(c, 34, 0.0, LIFE - 1.2, 1.2, GLINT, [STELLAR, PEARL, FEY], func(): return within(Vector3.ZERO, reach * 1.3, 2.4, 3.4), func(): return Vector3.DOWN * rand(1.0, 2.0), 0.5, {sway = 0.1, tumble = false, gain = 1.8})
	column(c, 0.0, LIFE, LIGHT, STELLAR, Vector3.ZERO, func(_k): return Vector2(reach * 0.7, 6.0), func(k): return fade(k, 0.08, 0.2) * 0.4, {gain = 1.2, speed = -1.2})
	shine(c, Vector3.UP, r, STELLAR.main, func(age): return 1.0 * fade(age / LIFE, 0.06, 0.15))


func butterfly_renewal(c: Cast, r: float) -> void:
	const LIFE := 2.6
	var reach := r * 0.42
	mark(c, 0.0, LIFE, LOTUS, MINT, Vector3.ZERO, func(_k): return reach * 1.4, func(k): return fade(k, 0.05, 0.2), {count = 8.0, spin = 2.0, gain = 1.3})
	column(c, 0.0, LIFE, SPIRAL, MINT, Vector3.ZERO, func(_k): return Vector2(reach * 0.9, 2.6), func(k): return fade(k, 0.06, 0.15) * 0.7, {twist = 1.5, speed = 2.0, gain = 1.3})
	for i in 22:
		var phase: float = rand(0.0, TAU)
		var far: float = reach * rand(0.7, 1.3)
		var start: float = rand(0.0, LIFE - 1.2)
		var size: float = rand(0.4, 0.6)
		var turn: float = rand(3.0, 5.0)
		var at_fn := func(k): return around(phase + k * turn) * far + Vector3.UP * (0.2 + 2.6 * k + 0.12 * sin(k * 25.0 + phase))
		glyph(c, start, 1.2, FLUTTER, PEARL if i % 3 == 0 else (MINT if i % 3 == 1 else VERDANT), at_fn, func(_k): return size, func(k): return fade(k, 0.15, 0.3), {gain = 1.8})
		if i % 2 == 0:
			trail(c, start, 1.2, MINT, at_fn, 0.12, {tail = 0.2, gain = 1.0})
	for beat in [0.0, 0.9, 1.8]:
		disc(c, beat, 0.6, SHOCK, MINT, Vector3.ZERO, func(k): return r * 0.75 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1})
	twinkle(c, 22, 0.0, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, reach * 1.3, 0.3, 2.8), 0.45)
	shine(c, Vector3.UP, r, MINT.main, func(age): return 1.0 * fade(age / LIFE, 0.06, 0.15))


func moonlit_veil(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var reach := r * 0.45
	mark(c, 0.0, LIFE, CORONA, MOON, Vector3.ZERO, func(_k): return r * 0.85, func(k): return fade(k, 0.08, 0.2), {spin = 1.5, gain = 1.2})
	mark(c, 0.0, LIFE, FILIGREE, MOON, Vector3.ZERO, func(_k): return reach * 1.1, func(k): return fade(k, 0.05, 0.2), {count = 8.0, spin = -2.0, gain = 1.1})
	glyph(c, 0.0, LIFE, SICKLE, MOON, func(k): return Vector3.UP * (2.9 + 0.1 * sin(k * LIFE * 3.0)), func(k): return 1.2 * overshoot(minf(k * LIFE / 0.35, 1.0)), func(k): return fade(k, 0.05, 0.15), {gain = 1.8})
	globe(c, "energy", SHELL, 0.0, LIFE, MOON, func(_k): return Vector3.UP * 1.05, func(k): return 1.2 * out(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.05, 0.15) * (0.55 + 0.15 * sin(k * LIFE * 4.0)), {gain = 1.1})
	column(c, 0.0, LIFE, LIGHT, MOON, Vector3.ZERO, func(_k): return Vector2(reach * 0.9, 3.2), func(k): return fade(k, 0.08, 0.2) * 0.45, {gain = 1.2, speed = -1.0})
	drift(c, 30, 0.0, LIFE - 1.3, 1.3, GLINT, [MOON, PEARL], func(): return within(Vector3.UP * 2.8, reach, -0.2, 0.2), func(): return Vector3(rand(-0.3, 0.3), rand(-1.8, -1.0), rand(-0.3, 0.3)), 0.45, {sway = 0.15, tumble = false, gain = 1.7})
	shine(c, Vector3.UP, r, MOON.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.15))


func crystal_aegis(c: Cast, r: float) -> void:
	const LIFE := 3.0
	const GEMS := 6
	var ring := r * 0.42
	mark(c, 0.0, LIFE, COMB, AZURE, Vector3.ZERO, func(_k): return ring * 1.5, func(k): return fade(k, 0.05, 0.15), {count = 9.0, gain = 1.2})
	globe(c, "energy", HEXES, 0.0, LIFE, AZURE, func(_k): return Vector3.UP * 1.0, func(k): return 1.3 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.1) * 0.8, {gain = 1.3})
	disc(c, 0.0, 0.45, SHOCK, AZURE, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	for i in GEMS:
		var phase := i * TAU / GEMS
		var at_fn := func(k): return around(phase + k * LIFE * 1.8) * ring * out(minf(k * LIFE / 0.3, 1.0)) + Vector3.UP * (1.1 + 0.35 * sin(k * LIFE * 3.0 + phase * 2.0))
		glyph(c, 0.0, LIFE, GEM, AZURE if i % 2 == 0 else ICE, at_fn, func(_k): return 0.85, func(k): return fade(k, 0.03, 0.08), {gain = 1.8})
		flare(c, 0.0, LIFE, MOTE, AZURE, at_fn, func(_k): return 0.9, func(k): return fade(k, 0.05, 0.1) * 0.5, 1.0)
		var last: Vector3 = at_fn.call(1.0)
		spray(c, LIFE, ICE, last, 6, 3.0, {up = 2.0})
		glyph_at(c, LIFE, 0.3, GLINT, ICE, last, 1.5, 1.7)
	twinkle(c, 26, 0.0, LIFE - 0.4, ICE, func(): return Vector3.UP + FxKit.random_direction() * 1.35, 0.5)
	shine(c, Vector3.UP, r, AZURE.main, func(age): return 0.9 * fade(age / LIFE, 0.05, 0.1))


# ======== The Grand set (was FxSkillsGrand.cs) ========
# The fifth set of skills, and the finer pieces the last hundred are built from: ornate marks
# on the ground (fx_mark: a lotus, a star, wings, a dial, a snowflake, a skull), small pictures
# in the air (fx_glyph: glints, petals, feathers, butterflies, skulls, wraiths) and the ways
# they are scattered. This part holds the summoner's skills: ghostly minions, a raging aura
# of spirits, and skulls that fly screaming at what is ahead.

static var SPIRIT := Tone.new(Color(0.4, 1.0, 0.85), Color(0.92, 1.0, 0.98), Color(0.02, 0.22, 0.22))
static var BONE := Tone.new(Color(0.85, 0.82, 0.68), Color(1.0, 1.0, 0.92), Color(0.25, 0.2, 0.12))
static var STELLAR := Tone.new(Color(1.0, 0.9, 0.55), Color(1.0, 1.0, 0.95), Color(0.35, 0.22, 0.5))
static var NEBULA := Tone.new(Color(0.95, 0.4, 0.85), Color(1.0, 0.88, 1.0), Color(0.15, 0.1, 0.5))
static var AMETHYST := Tone.new(Color(0.7, 0.42, 1.0), Color(0.96, 0.88, 1.0), Color(0.2, 0.06, 0.4))
static var PEARL := Tone.new(Color(0.92, 0.88, 1.0), Color(1.0, 1.0, 1.0), Color(0.35, 0.3, 0.5))
static var DAWN := Tone.new(Color(1.0, 0.72, 0.45), Color(1.0, 0.96, 0.8), Color(0.5, 0.15, 0.2))
static var HONEY := Tone.new(Color(1.0, 0.72, 0.12), Color(1.0, 0.95, 0.6), Color(0.45, 0.2, 0.0))
static var MINT := Tone.new(Color(0.5, 1.0, 0.78), Color(0.94, 1.0, 0.96), Color(0.05, 0.3, 0.25))
static var AURORA := Tone.new(Color(0.3, 1.0, 0.7), Color(0.85, 0.9, 1.0), Color(0.25, 0.1, 0.55))

# fx_mark styles.
const LOTUS := 0
const PENTACLE := 1
const RAYS := 2
const RIPPLES := 3
const WINGS := 4
const DIAL := 5
const FROSTFLAKE := 6
const COBWEB := 7
const GALAXY := 8
const COMB := 9
const CORONA := 10
const CAUSTICS := 11
const DEATHMARK := 12
const FILIGREE := 13
const RETICLE := 14
const SUNBURST := 15
# fx_glyph styles.
const GLINT := 0
const LEAFLET := 1
const BUBBLE := 2
const SKULL := 3
const WRAITH := 4
const PLUME := 5
const HEART := 6
const PUFF := 7
const FLUTTER := 8
const SICKLE := 9
const GEM := 10
const SNOW := 11
const EYE := 12
const CROW := 13
const WISP := 14
const COIN := 15


func grand(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.GHOST_LEGION: ghost_legion(c, r)
		FxSkill.RAGING_SPIRITS: raging_spirits(c, r)
		FxSkill.WRATH_AURA: wrath_aura(c, r)
		FxSkill.SKULL_BARRAGE: skull_barrage(c, span)
		FxSkill.GRAVE_CALL: grave_call(c, r)
		FxSkill.SPIRIT_GUARD: spirit_guard(c, r)
		FxSkill.PHANTOM_HOST: phantom_host(c, r, span)
		FxSkill.CROW_MURDER: crow_murder(c, r)
		FxSkill.HAUNTED_GROUND: haunted_ground(c, r)
		FxSkill.BANSHEE_WAIL: banshee_wail(c, r)
		FxSkill.SOUL_BOMBER: soul_bomber(c, r)
		FxSkill.DEATHS_JAW: deaths_jaw(c, r)
		FxSkill.REAPER_SHADE: reaper_shade(c, r)
		FxSkill.SKULL_RAIN: skull_rain(c, r)
		FxSkill.POSSESSION: possession(c, r)
		FxSkill.NETHER_GATE: nether_gate(c, r)
		_: grace(skill, c, r, span)


# ---- Pieces.

## A basis that stands a disc or a mark upright facing [param facing], its +Z up.
static func stand(facing: Vector3) -> Basis:
	var f := FxKit.flat(facing)
	f = Vector3.BACK if f.length_squared() < 1e-6 else f.normalized()
	return Basis(f.cross(Vector3.UP), f, Vector3.UP)


## An ornament (fx_mark) at [param where], lying flat unless [code]basis[/code] stands it up,
## [code]size[/code] metres round, drawn out over a third of a second unless [code]progress[/code] says
## otherwise. Called [code]mark(c, start, life, style, tone, where: Vector3, size, alpha, o)[/code], with
## optional keys progress (Callable or null), count (8.0), spin (1.0), basis (Basis or null), gain (1.0).
##
## C#'s other overload, also here as [method mark_placed]: when [param where] is a Callable
## [code]place[/code] ([code]k -> Transform3D[/code]), it is [code]mark(c, start, life, style, tone, place, alpha, o)[/code].
func mark(c: Cast, start: float, life: float, style: int, tone: Tone, where: Variant, f1: Callable, f2: Variant = null, o: Dictionary = {}) -> void:
	if where is Callable:
		mark_placed(c, start, life, style, tone, where, f1, f2 if f2 is Dictionary else o)
		return
	var pos: Vector3 = where
	var size := f1
	var alpha: Callable = f2
	var progress = o.get("progress", null)
	var count: float = o.get("count", 8.0)
	var spin: float = o.get("spin", 1.0)
	var basis = o.get("basis", null)
	var gain: float = o.get("gain", 1.0)
	var turn: Basis = basis if basis != null else Basis.IDENTITY
	var lift := Vector3.UP * LIFT if basis == null else Vector3.ZERO
	mark_placed(c, start, life, style, tone, func(k): return Transform3D(turn * Basis.from_scale(Vector3.ONE * maxf(size.call(k), 0.05)), pos + lift), alpha,
		{progress = progress, count = count, spin = spin, gain = gain})


## An ornament placed every frame: a unit of [param place]'s scale is a metre of radius.
## (Options [param o]: progress, count, spin, gain.)
func mark_placed(c: Cast, start: float, life: float, style: int, tone: Tone, place: Callable, alpha: Callable, o: Dictionary = {}) -> void:
	var progress = o.get("progress", null)
	var count: float = o.get("count", 8.0)
	var spin: float = o.get("spin", 1.0)
	var gain: float = o.get("gain", 1.0)
	var mat: ShaderMaterial = material("mark", style, tone, gain, ["uCount", count], ["uSpin", spin])
	add(c, kit.ground, mat, start, life, func(n: GeometryInstance3D, k: float, t: float) -> void:
		n.transform = place.call(k)
		look(n, alpha.call(k), progress.call(k) if progress != null else minf(t / 0.35, 1.0))
	)


## A small picture (fx_glyph) along [param where], [param size] tall and [code]slim[/code] of that
## wide. Most are square on to the camera, their top toward [code]up[/code] as it sees
## them: lights, creatures and signs, which have no back. But a flat thing that is somewhere
## and faces some way (a card, a mask, and anything given a [code]turn[/code]) lies in
## its own plane instead, so it looks right from wherever it is seen: by default upright along
## [code]up[/code] and facing the way the skill does. A cut gem is the exception: it is
## a decal, always square on to the camera, and a [code]turn[/code] only rolls it.
## [code]sink[/code] hides that share of it from the top down: the part buried in what it struck.
## Optional keys of [param o]: up (Callable or null), gain (1.3), slim (1.0), sink (0.0), turn (Callable or null).
##
## C#'s other overload, also here as [method glyph_at]: when [param where] is a Vector3 and [param size] a
## float, [code]glyph(c, start, life, style, tone, where, size, gain := 1.4)[/code] is a picture that pops up.
func glyph(c: Cast, start: float, life: float, style: int, tone: Tone, where: Variant, size: Variant, alpha: Variant = null, o: Dictionary = {}) -> void:
	if where is Vector3:
		glyph_at(c, start, life, style, tone, where, size, alpha if alpha != null else 1.4)
		return
	var track: Callable = where
	var size_of: Callable = size
	var alpha_of: Callable = alpha
	var up = o.get("up", null)
	var gain: float = o.get("gain", 1.3)
	var slim: float = o.get("slim", 1.0)
	var sink: float = o.get("sink", 0.0)
	var turn = o.get("turn", null)
	var mat: ShaderMaterial = material("glyph", style, tone, gain)
	var noise_seed := rand(0.0, 1.0)
	var flat := style != GEM and (turn != null or style == CARD or style == MASK)
	add(c, kit.quad, mat, start, life, func(n: GeometryInstance3D, k: float, _t: float) -> void:
		var s := maxf(size_of.call(k), 1e-3)
		var y: Vector3
		if up != null:
			y = up.call(k)
		elif flat or turn == null:
			y = Vector3.UP
		else:
			var tb: Basis = turn.call(k)
			y = tb.y
		y = Vector3.UP if y.length_squared() < 1e-8 else y.normalized()
		if flat:
			var facing: Basis = turn.call(k) if turn != null else face(y, Vector3.BACK)
			n.transform = Transform3D(facing * Basis.from_scale(Vector3(s * slim, s, 1.0)), track.call(k))
		else:
			n.transform = Transform3D(along(y * s, s * slim, 1e-3), track.call(k))
		look(n, alpha_of.call(k), k)
		n.set_instance_shader_parameter("uSeed", noise_seed)
		n.set_instance_shader_parameter("uSink", sink)
		n.set_instance_shader_parameter("uFlat", 1.0 if flat else 0.0)
	)


## A flat thing's orientation: its top along [param up], its face turned as near [param toward] as that allows.
static func face(up: Vector3, toward: Vector3) -> Basis:
	var y := Vector3.UP if up.length_squared() < 1e-8 else up.normalized()
	var z := toward - y * toward.dot(y)
	if z.length_squared() < 1e-6:
		z = (Vector3.UP if absf(y.y) < 0.9 else Vector3.BACK) - y * (y.y if absf(y.y) < 0.9 else y.z)
	z = z.normalized()
	return Basis(y.cross(z), y, z)


## A flat thing turning end over end: [param angle] round an axis of its own, picked by [param noise_seed].
static func tumble(angle: float, noise_seed: float) -> Basis:
	var axis := Vector3(sin(noise_seed * 12.9 + 1.0), cos(noise_seed * 78.2), sin(noise_seed * 37.7 + 2.0))
	axis = Vector3.RIGHT if axis.length_squared() < 1e-4 else axis.normalized()
	return Basis(axis, angle) * Basis(Vector3.RIGHT, noise_seed * 5.0)


# Keyed by the tone's colours (C# keyed by the Tone record's value).
var _spectral: Dictionary = {}


## The see-through light a called-down weapon is drawn in, in a tone's colour.
func spectral_of(tone: Tone) -> ShaderMaterial:
	var key := "%s/%s/%s" % [tone.main, tone.hot, tone.deep]
	if _spectral.has(key):
		return _spectral[key]
	var mat: ShaderMaterial = FxKit.spectral(tone.main)
	mat.set_shader_parameter("uGain", 2.2)
	_spectral[key] = mat
	return mat


## A sword of light: the model, so it has a blade, a guard and a grip from every side. Its
## middle is at [param track], it is [param size] long and its point leads
## along [param point].
func sword3(c: Cast, start: float, life: float, tone: Tone, track: Callable, size: Callable, alpha: Callable, point: Callable) -> void:
	add(c, sword_mesh, spectral_of(tone), start, life, func(n: GeometryInstance3D, k: float, _t: float) -> void:
		var s := maxf(size.call(k), 1e-3)
		var way: Vector3 = point.call(k)
		way = Vector3.UP if way.length_squared() < 1e-8 else way.normalized()
		# The model stands on its point, 1.035 from point to pommel.
		# Drawn half as broad again as the model, so a blade a metre and a half long still reads from the game camera.
		n.transform = Transform3D(along(-way, 1.0, 1.0) * Basis.from_scale(Vector3(1.5, 1.0, 1.5) * s / 1.035), track.call(k) + way * s * 0.5)
		n.set_instance_shader_parameter("uAlpha", clampf(alpha.call(k), 0.0, 1.0))
		n.set_instance_shader_parameter("uImpact", 0.0)
		n.set_instance_shader_parameter("uDissolve", 0.0)
	)


## A picture that pops up, swells a little and fades.
func glyph_at(c: Cast, start: float, life: float, style: int, tone: Tone, pos: Vector3, size: float, gain: float = 1.4) -> void:
	glyph(c, start, life, style, tone, func(_k): return pos, func(k): return size * (0.5 + 0.5 * overshoot(minf(k * 3.0, 1.0))), func(k): return fade(k, 0.0, 0.5), {gain = gain})


## [param count] glints twinkling one after another between [param from] and [param to], each where [param where] puts it.
func twinkle(c: Cast, count: int, from: float, to: float, tone: Tone, where: Callable, size: float = 0.5, each: float = 0.45) -> void:
	for i in count:
		var pos: Vector3 = where.call()
		var s := size * rand(0.6, 1.3)
		glyph(c, rand(from, maxf(from, to)), each * rand(0.7, 1.3), GLINT, tone, func(_k): return pos, func(k): return s * sin(k * PI), func(_k): return 1.0, {gain = 1.6})


## [param count] pictures set adrift between [param from] and
## [param to]: each starts [param where], goes off at
## [param velocity], falls by [param gravity], sways, and (a petal, a
## feather) tumbles end over end as it goes.
## (Options [param o]: gravity, sway, slim, tumble, gain.)
func drift(c: Cast, count: int, from: float, to: float, life: float, style: int, tones: Array, where: Callable, velocity: Callable, size: float, o: Dictionary = {}) -> void:
	var gravity: float = o.get("gravity", 0.0)
	var sway: float = o.get("sway", 0.3)
	var slim: float = o.get("slim", 1.0)
	var tumbles: bool = o.get("tumble", true)
	var gain: float = o.get("gain", 1.4)
	for i in count:
		var p0: Vector3 = where.call()
		var v: Vector3 = velocity.call()
		var phase := rand(0.0, TAU)
		var side := around(rand(0.0, TAU))
		var s := size * rand(0.7, 1.3)
		var roll := rand(2.0, 5.0) * (1.0 if i % 2 == 0 else -1.0)
		var mine := life * rand(0.8, 1.2)
		var track := func(k: float) -> Vector3:
			var t := k * mine
			return p0 + v * t + Vector3.DOWN * 0.5 * gravity * t * t + side * sway * sin(t * 4.0 + phase)
		# What tumbles turns end over end in three dimensions, flashing as it comes face on.
		var turn = null
		if tumbles:
			turn = func(k): return tumble(phase + k * mine * roll, phase)
		glyph(c, rand(from, maxf(from, to)), mine, style, tones[i % tones.size()], track, func(_k): return s, func(k): return fade(k, 0.15, 0.3),
			{up = null, gain = gain, slim = slim, turn = turn})


## Sparks thrown out all round from a point.
## (Options [param o]: up, life, width.)
func spray(c: Cast, moment: float, tone: Tone, from: Vector3, count: int, speed: float, o: Dictionary = {}) -> void:
	var up: float = o.get("up", 4.0)
	var life: float = o.get("life", 0.5)
	var width: float = o.get("width", 0.06)
	for i in count:
		spark(c, moment, rand(life * 0.7, life * 1.3), tone, from, around(rand(0.0, TAU)) * rand(speed * 0.4, speed) + Vector3.UP * rand(up * 0.5, up), GRAVITY, width, 0.035)


## A blow landing: a ring, a sunburst on the ground, a flash and sparks.
func hit(c: Cast, moment: float, tone: Tone, spot: Vector3, r: float) -> void:
	var ground := FxKit.flat(spot)
	disc(c, moment, 0.4, SHOCK, tone, ground, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	mark(c, moment, 0.38, RAYS, tone, ground, func(_k): return r * 1.15, func(k): return (1.0 - k) * (1.0 - k),
		{progress = func(k): return out(minf(k * 2.5, 1.0)), count = 14.0, gain = 1.3})
	flare(c, moment, 0.25, STAR, tone, spot + Vector3.UP * 0.3, r * 1.6)
	spray(c, moment, tone, spot + Vector3.UP * 0.2, 8 + int(r * 6.0), 2.0 + r * 2.0)


## A ribbon streaming off a moving point: the last [param tail] of its window's path.
## (Options [param o]: tail, style, gain.)
func trail(c: Cast, start: float, life: float, tone: Tone, track: Callable, width: float, o: Dictionary = {}) -> void:
	var tail: float = o.get("tail", 0.25)
	var style: int = o.get("style", 0)
	var gain: float = o.get("gain", 1.4)
	ribbon(c, start, life, style, tone, track, func(k): return [maxf(0.0, k - tail), k], width, func(k): return fade(k, 0.0, 0.1), gain)


## A point on the curve from [param a] to [param d] pulled toward [param b] then [param e].
static func curve(a: Vector3, b: Vector3, e: Vector3, d: Vector3, k: float) -> Vector3:
	var u := 1.0 - k
	return a * (u * u * u) + b * (3.0 * u * u * k) + e * (3.0 * u * k * k) + d * (k * k * k)


## An ornament (fx_mark) that always faces the camera, its +Z up the screen, set
## [param behind] metres further off than [param track]: wings for
## something that is itself a picture facing the camera, so they stay on its back from
## wherever it is seen.
## (Options [param o]: progress, count, spin, gain, behind.)
func facing_mark(c: Cast, start: float, life: float, style: int, tone: Tone, track: Callable, size: Callable, alpha: Callable, o: Dictionary = {}) -> void:
	var progress = o.get("progress", null)
	var count: float = o.get("count", 8.0)
	var spin: float = o.get("spin", 1.0)
	var gain: float = o.get("gain", 1.0)
	var behind: float = o.get("behind", 0.05)
	var mat: ShaderMaterial = material("mark", style, tone, gain, ["uCount", count], ["uSpin", spin])
	add(c, kit.ground, mat, start, life, func(n: GeometryInstance3D, k: float, t: float) -> void:
		var p: Vector3 = track.call(k)
		var b := stand(Vector3.BACK)
		var viewport := n.get_viewport()
		var camera: Camera3D = viewport.get_camera_3d() if viewport != null else null
		if camera != null:
			var local := c.root.global_transform.affine_inverse()
			var to_eye := (local * camera.global_position - p).normalized()
			var up := local.basis * camera.global_basis.y
			up = (up - to_eye * up.dot(to_eye)).normalized()
			b = Basis(to_eye.cross(up), to_eye, up)
			p -= to_eye * behind
		n.transform = Transform3D(b * Basis.from_scale(Vector3.ONE * maxf(size.call(k), 0.05)), p)
		look(n, alpha.call(k), progress.call(k) if progress != null else minf(t / 0.35, 1.0))
	)


## A crown, the one every crowned skill wears: a band of light [param radius] round
## at [param track] with eight pointed leaves standing on it, tall and short by turns
## and leaning a little outward, a jewel on each tall one. It is built in the round, so it is
## a crown from every side, and it turns slowly.
func crown(c: Cast, start: float, life: float, tone: Tone, track: Callable, radius: float = 0.5, gain: float = 1.8) -> void:
	const POINTS := 8
	var grown := func(k: float) -> float: return overshoot(minf(k * life / 0.3, 1.0))
	# fx_disc's band is drawn at 0.85 of its plane.
	disc(c, start, life, BAND, tone, func(k): return lay(track.call(k), radius / 0.85 * grown.call(k)), func(k): return fade(k, 0.04, 0.12), {band = 0.16, gain = gain})
	for i in POINTS:
		var phase := i * TAU / POINTS
		var tall := radius * (1.9 if i % 2 == 0 else 1.2)
		var way := func(k: float) -> Vector3: return around(phase + k * life * 0.6)
		var lean := func(k: float) -> Vector3: return (Vector3.UP + way.call(k) * 0.3).normalized()
		glyph(c, start, life, LEAFLET, tone, func(k): return track.call(k) + way.call(k) * radius * grown.call(k) + lean.call(k) * tall * 0.5 * grown.call(k), func(k): return tall * grown.call(k), func(k): return fade(k, 0.04, 0.12),
			{gain = gain, slim = 0.5, turn = func(k): return face(lean.call(k), way.call(k))})
		if i % 2 == 0:
			glyph(c, start + 0.25, life - 0.25, GLINT, tone.with_main(tone.hot), func(k): return track.call(k) + way.call(k) * radius + lean.call(k) * tall, func(_k): return radius * 1.1, func(k): return fade(k, 0.08, 0.15), {gain = 1.7})


## A skull flying along [param track], leaning into its flight, fire streaming off it.
func flying_skull(c: Cast, start: float, life: float, tone: Tone, track: Callable, size: float, tail: float = 0.3) -> void:
	trail(c, start, life, tone, track, size * 1.1, {tail = tail, style = 1, gain = 1.5})
	trail(c, start, life, tone.with_main(tone.hot), track, size * 0.4, {tail = tail * 0.7, gain = 1.2})
	glyph(c, start, life, SKULL, tone, track, func(k): return size * out(minf(k * life / 0.12, 1.0)), func(k): return fade(k, 0.0, 0.05),
		{up = func(k): return Vector3.UP + heading(track, k, 0.6), gain = 1.7})


## A ghost standing on [param feet], [param tall] high, rising out of the
## ground as it comes, a glow under it. It burns with ghost fire: long tongues of flame that
## trail off above it and behind it. And from the waist down it streams out behind, whichever
## way it is going.
func ghost(c: Cast, start: float, life: float, tone: Tone, feet: Callable, tall: float, gain: float = 1.6) -> void:
	var grown := func(k: float) -> float: return tall * out(minf(k * life / 0.3, 1.0))
	# How fast it is going, in metres a second, in the skill's own space.
	var speed_of := func(k: float) -> Vector3: return (feet.call(minf(k + 0.02, 1.0)) - feet.call(maxf(k - 0.02, 0.0))) / (0.04 * life)
	var mat: ShaderMaterial = material("glyph", WRAITH, tone, gain)
	var noise_seed := rand(0.0, 1.0)
	add(c, kit.quad, mat, start, life, func(n: GeometryInstance3D, k: float, _t: float) -> void:
		var s := maxf(grown.call(k), 1e-3)
		n.transform = Transform3D(along(Vector3.UP * s, s * 0.75, 1e-3), feet.call(k) + Vector3.UP * (s * 0.5 + 0.1))
		look(n, fade(k, 0.04, 0.12), k)
		n.set_instance_shader_parameter("uSeed", noise_seed)
		n.set_instance_shader_parameter("uSink", 0.0)
		n.set_instance_shader_parameter("uFlat", 0.0)
		# The picture faces the camera, so "behind" is worked out across the screen.
		var swept := 0.0
		var viewport := n.get_viewport()
		var camera: Camera3D = viewport.get_camera_3d() if viewport != null else null
		if camera != null:
			swept = clampf(-(c.root.global_basis * speed_of.call(k)).dot(camera.global_basis.x) * 0.13, -0.55, 0.55)
		n.set_instance_shader_parameter("uTrail", swept)
	)
	for i in 4:
		var high := 0.9 - 0.2 * i
		var side := (-1.0 if i % 2 == 0 else 1.0) * (0.05 + 0.06 * i) * tall
		var wave := rand(0.0, TAU)
		var length := tall * rand(0.7, 1.1)
		# A ribbon's path knows only how far along it is, so the moment is noted as it is drawn.
		var now := [0.0]
		var tongue := func(s: float) -> Vector3:
			var back := 1.0 - s
			var t: float = now[0] * life
			# Mostly upward, bent back by how fast it is going (up to a point: flames, not streaks).
			var speed: Vector3 = speed_of.call(now[0])
			var away := Vector3.UP * 0.8 - speed.limit_length(5.0) * 0.13
			var lick := Vector3(sin(back * 5.0 + t * 4.0 + wave), 0.0, cos(back * 4.0 + t * 3.0 + wave)) * 0.1 * tall * back
			return feet.call(now[0]) + Vector3(side, grown.call(now[0]) * high, 0.0) + away * back * length + lick
		var window := func(k: float) -> Array:
			now[0] = k
			return [0.0, 1.0]
		ribbon(c, start, life, 1, tone, tongue, window, 0.3 * tall, func(k): return fade(k, 0.1, 0.15) * 0.85, 1.4)
	disc(c, start, life, GLOW, tone, func(k): return lay(FxKit.flat(feet.call(k)), tall * 0.45), func(k): return fade(k, 0.1, 0.15) * 0.6)


## Wisps of spirit rising off the ground round [param centre].
func wisps(c: Cast, count: int, from: float, to: float, tone: Tone, centre: Vector3, r: float, rise: float = 1.6) -> void:
	for i in count:
		var spot := centre + around(rand(0.0, TAU)) * r * sqrt(rand(0.0, 1.0))
		var high := rise * rand(0.6, 1.2)
		var s := rand(0.3, 0.5)
		glyph(c, rand(from, maxf(from, to)), rand(0.7, 1.0), WISP, tone, func(k): return spot + Vector3.UP * (0.15 + high * k), func(k): return s * (1.0 - 0.4 * k), func(k): return fade(k, 0.2, 0.4), {gain = 1.4})


# ---- The summoner.

func ghost_legion(c: Cast, r: float) -> void:
	const GHOSTS := 5
	const RISE := 0.5
	const MARCH := 1.2
	const LIFE := RISE + MARCH
	var reach := r * 1.5
	mark(c, 0.0, LIFE, DEATHMARK, SPIRIT, Vector3(0.0, 0.0, 0.4), func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.4), {spin = 1.0, gain = 1.2})
	for i in GHOSTS:
		var x := (i - (GHOSTS - 1) * 0.5) * r * 0.42
		var start := absf(i - (GHOSTS - 1) * 0.5) * 0.07
		var from := Vector3(x, 0.0, 0.5 - absf(x) * 0.25)
		var to := Vector3(x * 1.15, 0.0, reach - absf(x) * 0.25)
		var life := LIFE - start
		var feet := func(k: float) -> Vector3: return from.lerp(to, smoothstep(0.0, 1.0, clampf((k * life - RISE) / (life - RISE), 0.0, 1.0)))
		mark(c, start, RISE + 0.5, FILIGREE, SPIRIT, from, func(_k): return 0.6, func(k): return fade(k, 0.1, 0.5), {count = 6.0, gain = 1.3})
		column(c, start, RISE, LIGHT, SPIRIT, from, func(k): return Vector2(0.32, 2.6 * out(k)), func(k): return 1.0 - k, {gain = 1.5, speed = 2.0})
		ghost(c, start, life, SPIRIT, feet, 1.9)
		trail(c, start + RISE, life - RISE, SPIRIT, func(k): return feet.call((RISE + k * (life - RISE)) / life) + Vector3.UP * 0.5, 0.7, {tail = 0.35, gain = 1.1})
		crescent(c, start + life - 0.14, 0.3, Transform3D(Basis(Vector3.FORWARD, deg_to_rad(35.0 if i % 2 == 0 else -35.0)), to + Vector3(0.0, 1.0, -0.6)), 1.3, 140.0, SPIRIT, 0.3, 0.35, 1.5)
		hit(c, LIFE, SPIRIT, to + Vector3.UP * 0.5, 0.7)
	wisps(c, 24, 0.0, LIFE - 0.6, SPIRIT, Vector3(0.0, 0.0, reach * 0.5), r * 0.9)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), r * 1.8, SPIRIT.main, func(age): return 0.9 * minf(age / 0.3, 1.0) if age < LIFE else 2.0 * maxf(0.0, 1.0 - (age - LIFE) / 0.4))


func raging_spirits(c: Cast, r: float) -> void:
	const SKULLS := 3
	const HANG := 0.35
	const FLIGHT := 0.75
	var chest := Vector3.UP * 1.3
	mark(c, 0.0, 1.3, PENTACLE, RAGE, Vector3.ZERO, func(_k): return r * 0.42, func(k): return fade(k, 0.05, 0.5), {count = 5.0, spin = 2.0, gain = 1.4})
	column(c, 0.0, 0.6, FIRE, EMBER, Vector3.ZERO, func(k): return Vector2(0.7, 2.4 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k, {gain = 1.4, speed = 2.5})
	flare(c, 0.0, 0.3, STAR, RAGE, chest, 2.8)
	for i in SKULLS:
		var side := i - (SKULLS - 1) * 0.5
		var start := i * 0.12
		var perch := Vector3(side * 1.5, 2.3 + absf(side) * 0.3, -0.3)
		var foe := Vector3(side * 1.1, 0.9, r * 1.25)
		var life := HANG + FLIGHT
		var track := func(k: float) -> Vector3:
			var t := k * life
			if t < HANG:
				return chest.lerp(perch, out(t / HANG)) + Vector3.UP * 0.08 * sin(t * 30.0)
			var s := (t - HANG) / FLIGHT
			return curve(perch, perch + Vector3(side * 1.6, 0.8, 0.6), foe + Vector3(side * 0.8, 1.2, -1.6), foe, s * s * (3.0 - 2.0 * s))
		flying_skull(c, start, life, EMBER, track, 0.95)
		for j in 8:
			var t := rand(HANG, life)
			spark(c, start + t, rand(0.3, 0.5), FLAME, track.call(t / life), FxKit.jitter(1.5) + Vector3.UP * 1.5, GRAVITY * 0.3, 0.06, 0.04)
		var land := start + life
		hit(c, land, EMBER, foe, 0.9)
		cue(c, land, func(): world.explosion(at(c, foe), 0.9, EMBER.main, FxBurst.FIRE))
		glyph_at(c, land, 0.4, SKULL, RAGE, foe + Vector3.UP * 0.5, 1.8)
	shine(c, Vector3(0.0, 1.2, r * 0.6), r * 1.8, EMBER.main, func(age): return 1.1 + 1.2 * bump(age, HANG + FLIGHT, 0.5))


func wrath_aura(c: Cast, r: float) -> void:
	const LIFE := 3.2
	var reach := r * 0.5
	mark(c, 0.0, LIFE, DEATHMARK, SPIRIT, Vector3.ZERO, func(_k): return reach * 1.15, func(k): return fade(k, 0.05, 0.15), {gain = 1.2})
	disc(c, 0.0, LIFE, SWIRL, SPIRIT, Vector3.ZERO, func(_k): return reach * 1.5, func(k): return fade(k, 0.08, 0.15) * 0.5, {spin = -6.0})
	column(c, 0.0, LIFE, FIRE, SPIRIT, Vector3.ZERO, func(k): return Vector2(0.75 + 0.06 * sin(k * LIFE * 11.0), 2.7), func(k): return fade(k, 0.06, 0.12) * 0.85, {gain = 1.5, speed = 2.4})
	column(c, 0.0, LIFE, SPIRAL, SOUL, Vector3.ZERO, func(_k): return Vector2(1.0, 2.4), func(k): return fade(k, 0.06, 0.12) * 0.6, {twist = 2.0, speed = 2.5, gain = 1.2})
	# Howling faces whirl up round the caster, one after another.
	for i in 16:
		var phase := rand(0.0, TAU)
		var start := i * (LIFE - 1.0) / 16.0
		var turn := rand(4.0, 6.0) * (1.0 if i % 2 == 0 else -1.0)
		var far := rand(0.8, 1.25)
		var track := func(k: float) -> Vector3: return around(phase + k * turn) * far * (1.0 - 0.3 * k) + Vector3.UP * (0.3 + 2.9 * k)
		glyph(c, start, 1.0, SKULL if i % 4 == 0 else WRAITH, SPIRIT if i % 2 == 0 else SOUL, track, func(k): return 0.95 + 0.4 * k, func(k): return fade(k, 0.2, 0.4),
			{up = func(k): return Vector3.UP + heading(track, k, 0.8), gain = 1.5, slim = 0.8})
		trail(c, start, 1.0, SPIRIT, track, 0.4, {tail = 0.3, gain = 1.0})
	var t := 0.1
	while t < LIFE - 0.4:
		disc(c, t, 0.5, SHOCK, SPIRIT, Vector3.ZERO, func(k): return reach * 2.0 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.12, gain = 1.2})
		t += 0.55
	wisps(c, 26, 0.0, LIFE - 0.9, SPIRIT, Vector3.ZERO, reach * 1.3, 2.2)
	glyph(c, 0.0, LIFE, SKULL, SPIRIT, func(k): return Vector3.UP * (3.1 + 0.1 * sin(k * LIFE * 5.0)), func(k): return 1.25 * overshoot(minf(k * LIFE / 0.3, 1.0)) * (1.0 + 0.07 * sin(k * LIFE * 13.0)),
		func(k): return fade(k, 0.05, 0.1) * 0.9, {gain = 1.6})
	shine(c, Vector3.UP, r * 1.2, SPIRIT.main, func(age): return (1.1 + 0.3 * sin(age * 11.0)) * fade(age / LIFE, 0.06, 0.12))


func skull_barrage(c: Cast, span: float) -> void:
	const SKULLS := 5
	const FLIGHT := 0.5
	const EVERY := 0.11
	var length := maxf(span, 2.0)
	var from := Vector3(0.0, 1.3, 0.4)
	mark(c, 0.0, SKULLS * EVERY + 0.5, PENTACLE, SOUL, Vector3(0.0, 1.3, 0.25), func(_k): return 0.95, func(k): return fade(k, 0.08, 0.3),
		{count = 5.0, spin = 4.0, basis = stand(Vector3.BACK), gain = 1.5})
	for i in SKULLS:
		var start := i * EVERY
		var bend := (1.0 if i % 2 == 0 else -1.0) * rand(0.5, 1.1)
		var to := Vector3(rand(-0.5, 0.5), 1.0, length)
		var o := from + Vector3(rand(-0.3, 0.3), rand(-0.2, 0.3), 0.0)
		var track := func(k: float) -> Vector3: return o.lerp(to, k) + Vector3(bend, 0.4, 0.0) * sin(k * PI)
		flying_skull(c, start, FLIGHT, SOUL, track, 0.8)
		flare(c, start, 0.15, STAR, SOUL, o, 1.4)
		hit(c, start + FLIGHT, SOUL, to, 0.8)
		glyph_at(c, start + FLIGHT, 0.3, SKULL, DOOM, to + Vector3.UP * 0.3, 1.3)
	var end := Vector3(0.0, 0.0, length)
	cue(c, (SKULLS - 1) * EVERY + FLIGHT, func(): world.explosion(at(c, end + Vector3.UP), 1.1, SOUL.main, FxBurst.DOME))
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, SOUL.main, func(age): return 1.1 * fade(age / (SKULLS * EVERY + FLIGHT + 0.3), 0.05, 0.3))


func grave_call(c: Cast, r: float) -> void:
	const DIG := 0.5
	const STAND1 := 1.5
	const GONE := 0.35
	var graves: Array[Vector3] = [Vector3(-r * 0.5, 0.0, r * 0.35), Vector3(0.0, 0.0, r * 0.75), Vector3(r * 0.5, 0.0, r * 0.35)]
	mark(c, 0.0, DIG + STAND1, FILIGREE, BONE, Vector3(0.0, 0.0, r * 0.5), func(_k): return r * 0.85, func(k): return fade(k, 0.05, 0.3) * 0.8, {count = 12.0})
	for i in graves.size():
		var grave := graves[i]
		var start := i * 0.12
		mark(c, start, DIG + STAND1, DEATHMARK, BONE, grave, func(_k): return 0.85, func(k): return fade(k, 0.05, 0.3), {gain = 1.3})
		disc(c, start, DIG + 0.8, CRACKS, SPIRIT, grave, func(_k): return 0.9, func(k): return fade(k, 0.05, 0.4), {progress = func(k): return k})
		for j in 8:
			spark(c, start + rand(0.1, DIG), rand(0.4, 0.6), RUBBLE, grave + around(rand(0.0, TAU)) * 0.3, FxKit.jitter(1.5) + Vector3.UP * rand(3.0, 5.0), GRAVITY, 0.1, 0.02)
		column(c, start + DIG, 0.6, LIGHT, SPIRIT, grave, func(k): return Vector2(0.45, 4.0 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k, {gain = 1.6, speed = 3.0})
		disc(c, start + DIG, 0.4, SHOCK, SPIRIT, grave, func(k): return 1.5 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
		ghost(c, start + DIG, STAND1, SPIRIT if i == 1 else SOUL, func(_k): return grave, 2.3 if i == 1 else 1.9)
		glyph(c, start + DIG + STAND1 - 0.05, GONE, WRAITH, SPIRIT, func(k): return grave + Vector3.UP * (1.1 + 1.5 * k), func(k): return 2.0 + k, func(k): return (1.0 - k) * 0.7, {slim = 0.75})
		spray(c, start + DIG + STAND1, SPIRIT, grave + Vector3.UP, 10, 2.0, {up = 3.0})
	wisps(c, 20, DIG, DIG + STAND1 - 0.6, SPIRIT, Vector3(0.0, 0.0, r * 0.5), r * 0.8)
	shine(c, Vector3(0.0, 1.0, r * 0.5), r * 1.6, SPIRIT.main, func(age): return 1.1 * fade(age / (DIG + STAND1 + 0.4), 0.2, 0.2))


func spirit_guard(c: Cast, r: float) -> void:
	const SKULLS := 4
	const LIFE := 3.2
	const TURN := 3.2
	var ring := r * 0.5
	mark(c, 0.0, LIFE, FILIGREE, SPIRIT, Vector3.ZERO, func(_k): return ring * 1.25, func(k): return fade(k, 0.05, 0.15), {count = 8.0, spin = 3.0, gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, SPIRIT, Vector3.ZERO, func(_k): return ring * 1.2, func(k): return fade(k, 0.08, 0.15) * 0.35)
	for i in SKULLS:
		var phase := i * TAU / SKULLS
		var track := func(k: float) -> Vector3: return around(phase + k * LIFE * TURN) * ring * out(minf(k * LIFE / 0.3, 1.0)) + Vector3.UP * (1.2 + 0.2 * sin(k * LIFE * 4.0 + phase))
		flying_skull(c, 0.0, LIFE, SPIRIT, track, 0.75, 0.09)
		var last: Vector3 = track.call(1.0)
		var away := FxKit.flat(last).normalized()
		glyph(c, LIFE, 0.35, SKULL, SPIRIT, func(k): return last + away * 2.5 * out(k), func(k): return 0.75 + 0.6 * k, func(k): return 1.0 - k, {gain = 1.6})
		spray(c, LIFE, SPIRIT, last, 8, 3.0, {up = 2.0})
	disc(c, LIFE, 0.4, SHOCK, SPIRIT, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	wisps(c, 14, 0.0, LIFE - 0.9, SPIRIT, Vector3.ZERO, ring, 1.4)
	shine(c, Vector3.UP, r, SPIRIT.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.1))


func phantom_host(c: Cast, r: float, span: float) -> void:
	const GHOSTS := 7
	const LIFE := 1.5
	var length := clampf(span, 3.0, r * 2.5)
	var half := r * 0.8
	var front := func(k: float) -> float: return 0.4 + (length - 0.4) * smoothstep(0.0, 1.0, k)
	wall(c, 0.0, LIFE, 0, SPIRIT, func(k): return [Vector3(-half, 0.0, front.call(k) - 0.4), Vector3(half, 0.0, front.call(k) - 0.4)], func(_k): return 1.5, func(k): return fade(k, 0.1, 0.2) * 0.35, {gain = 1.1})
	for i in GHOSTS:
		var x := (i - (GHOSTS - 1) * 0.5) / ((GHOSTS - 1) * 0.5) * half
		var lag := rand(0.0, 0.5)
		var wob := float(i)
		var tall := rand(1.8, 2.4)
		var feet := func(k: float) -> Vector3: return Vector3(x + 0.15 * sin(k * 9.0 + wob), 0.0, front.call(k) - lag)
		ghost(c, rand(0.0, 0.1), LIFE, SOUL if i % 3 == 1 else SPIRIT, feet, tall)
		trail(c, 0.0, LIFE, SPIRIT, func(k): return feet.call(k) + Vector3.UP * 0.6, 0.8, {tail = 0.25, gain = 0.9})
	drift(c, 26, 0.0, LIFE - 0.5, 0.8, PUFF, [SPIRIT, SMOKE], func(): return Vector3(rand(-half, half), rand(0.2, 0.8), front.call(rand(0.0, 0.8)) - 0.6), func(): return Vector3(0.0, 0.6, -0.5), 1.3,
		{tumble = false, gain = 0.7})
	disc(c, 0.0, LIFE + 0.4, GLOW, SPIRIT, Vector3(0.0, 0.0, length * 0.5), func(_k): return 1.0, func(k): return fade(k, 0.1, 0.5) * 0.45, {stretch = Vector3(half, 1.0, length * 0.5)})
	var end := Vector3(0.0, 0.0, length)
	disc(c, LIFE - 0.1, 0.5, SHOCK, SPIRIT, end, func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	wisps(c, 16, LIFE - 0.2, LIFE + 0.1, SPIRIT, end, half)
	shine(c, Vector3(0.0, 1.0, length * 0.5), length, SPIRIT.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.2))


func crow_murder(c: Cast, r: float) -> void:
	const LIFE := 1.3
	var reach := r * 1.7
	var from := Vector3(0.0, 1.2, 0.2)
	flare(c, 0.0, 0.3, STAR, SHADOW, from, 2.6)
	disc(c, 0.0, 0.4, SHOCK, SHADOW, Vector3.ZERO, func(k): return 1.6 * out(k), func(k): return 1.0 - k, {band = 0.16})
	for i in 22:
		var to := around(rand(-0.5, 0.5)) * reach * rand(0.75, 1.1) + Vector3.UP * rand(0.6, 2.4)
		var bend := Vector3(rand(-1.2, 1.2), rand(0.2, 1.4), 0.0)
		var start := rand(0.0, 0.35)
		var life := rand(0.6, 0.85)
		var size := rand(0.7, 1.1)
		var track := func(k: float) -> Vector3: return from.lerp(to, k) + bend * sin(k * PI)
		glyph(c, start, life, CROW, VOID if i % 3 == 0 else SHADOW, track, func(_k): return size, func(k): return fade(k, 0.1, 0.25), {gain = 1.7})
		line(c, start, life, SHADOW, func(k): return track.call(maxf(k - 0.07, 0.0)), func(k): return heading(track, k, 0.9), 0.07, func(k): return fade(k, 0.1, 0.3) * 0.8)
	drift(c, 24, 0.2, LIFE - 0.5, 0.9, PLUME, [SHADOW, VOID], func(): return around(rand(-0.5, 0.5)) * rand(1.0, reach) + Vector3.UP * rand(1.0, 2.4), func(): return Vector3(0.0, -1.2, 0.6), 0.5,
		{slim = 0.45})
	hit(c, 0.55, SHADOW, Vector3(0.0, 0.8, reach * 0.8), 1.2)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, SHADOW.main, func(age): return 1.1 * fade(age / LIFE, 0.05, 0.4))


func haunted_ground(c: Cast, r: float) -> void:
	const LIFE := 3.4
	const GHOSTS := 6
	mark(c, 0.0, LIFE, DEATHMARK, SOUL, Vector3.ZERO, func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.15), {gain = 1.2})
	mark(c, 0.0, LIFE, FILIGREE, SPIRIT, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.15), {count = 14.0, spin = 2.0})
	disc(c, 0.0, LIFE, SWIRL, VOID, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.15) * 0.6, {spin = 2.5})
	cue(c, 0.2, func(): world.patch(at(c, Vector3.ZERO), r * 0.95, LIFE - 0.2, SOUL.main, FxGround.MIASMA))
	for i in GHOSTS:
		var phase := i * TAU / GHOSTS
		var far := r * (0.78 if i % 2 == 0 else 0.5)
		var turn := 1.1 if i % 2 == 0 else -1.5
		var feet := func(k: float) -> Vector3: return around(phase + k * LIFE * turn) * far
		ghost(c, i * 0.08, LIFE - i * 0.08, SPIRIT if i % 2 == 0 else SOUL, feet, 2.0 if i % 2 == 0 else 1.6)
	wisps(c, 40, 0.0, LIFE - 0.9, SPIRIT, Vector3.ZERO, r * 0.95)
	twinkle(c, 16, 0.2, LIFE - 0.5, SPIRIT, func(): return around(rand(0.0, TAU)) * rand(0.0, r) + Vector3.UP * rand(0.3, 2.0), 0.5)
	shine(c, Vector3.UP, r * 1.4, SOUL.main, func(age): return 0.9 * fade(age / LIFE, 0.08, 0.15))


func banshee_wail(c: Cast, r: float) -> void:
	const DRAW := 0.35
	const WAIL := 1.1
	var reach := r * 1.7
	var mouth := Vector3(0.0, 1.5, 0.6)
	glyph(c, 0.0, DRAW + WAIL, WRAITH, SPIRIT, func(k): return mouth + Vector3.UP * (0.25 + 0.1 * sin(k * 30.0)), func(k): return 3.0 * overshoot(minf(k * (DRAW + WAIL) / DRAW, 1.0)), func(k): return fade(k, 0.05, 0.2),
		{gain = 1.8, slim = 0.8})
	flare(c, 0.0, DRAW, MOTE, SPIRIT, func(_k): return mouth, func(k): return 2.0 - 1.4 * k, func(k): return k)
	# Rings of sound roll out along the cone, widening.
	for i in 7:
		var start := DRAW + i * 0.12
		mark_placed(c, start, 0.55, RIPPLES, SPIRIT if i % 2 == 0 else SOUL, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.5 + 1.6 * k)), mouth + Vector3.BACK * reach * 0.9 * k + Vector3.DOWN * 0.5 * k),
			func(k): return fade(k, 0.1, 0.5), {count = 2.0, spin = 0.0, gain = 1.5})
		glyph(c, start, 0.55, BUBBLE, SPIRIT, func(k): return mouth + Vector3.BACK * reach * 0.9 * k + Vector3.DOWN * 0.5 * k, func(k): return 1.0 + 3.4 * k, func(k): return fade(k, 0.1, 0.5) * 0.8)
	for i in 30:
		var way := around(rand(-0.45, 0.45))
		var high := rand(0.4, 2.0)
		line(c, DRAW + rand(0.0, WAIL - 0.4), 0.4, SPIRIT, func(k): return way * reach * (0.15 + 0.85 * k) + Vector3.UP * high, func(_k): return way * 1.3, 0.06, func(k): return fade(k, 0.2, 0.4))
	disc(c, DRAW, 0.4, SHOCK, SPIRIT, Vector3.ZERO, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	wisps(c, 14, DRAW, DRAW + WAIL - 0.5, SPIRIT, Vector3(0.0, 0.0, reach * 0.6), reach * 0.4)
	shine(c, Vector3(0.0, 1.0, reach * 0.4), reach, SPIRIT.main, func(age): return 0.5 if age < DRAW else 1.5 * fade((age - DRAW) / WAIL, 0.0, 0.5))


func soul_bomber(c: Cast, r: float) -> void:
	const RISE := 0.3
	const RUN := 0.6
	const BLOW := RISE + RUN
	var from := Vector3(0.0, 0.0, 0.6)
	var to := Vector3(0.0, 0.0, r * 1.15)
	var feet := func(k: float) -> Vector3: return from.lerp(to, clampf((k * BLOW - RISE) / RUN, 0.0, 1.0) * clampf((k * BLOW - RISE) / RUN, 0.0, 1.0))
	mark(c, 0.0, RISE + 0.4, FILIGREE, SOUL, from, func(_k): return 0.7, func(k): return fade(k, 0.1, 0.5), {count = 6.0, gain = 1.3})
	disc(c, 0.0, BLOW, TELEGRAPH, SOUL, to, func(_k): return r * 0.6, func(_k): return 0.7, {progress = func(k): return k})
	ghost(c, 0.0, BLOW, SOUL, feet, 1.7)
	trail(c, RISE, RUN, SOUL, func(k): return feet.call((RISE + k * RUN) / BLOW) + Vector3.UP * 0.6, 1.0, {tail = 0.5, gain = 1.3})
	# It swells and flickers faster as it nears the spot.
	globe(c, "energy", ORB, 0.0, BLOW, SOUL, func(k): return feet.call(k) + Vector3.UP * 0.9, func(k): return 0.25 + 0.3 * k * k, func(k): return 0.4 + 0.6 * (0.5 + 0.5 * sin(k * k * 60.0)), {gain = 1.5})
	var heart := to + Vector3.UP * 0.8
	cue(c, BLOW, func(): world.explosion(at(c, heart), r * 0.7, SOUL.main, FxBurst.DOME))
	hit(c, BLOW, SOUL, heart, r * 0.75)
	mark(c, BLOW, 1.2, DEATHMARK, SOUL, to, func(_k): return r * 0.55, func(k): return fade(k, 0.02, 0.6), {progress = func(_k): return 1.0, gain = 1.3})
	glyph(c, BLOW, 0.7, SKULL, SPIRIT, func(k): return heart + Vector3.UP * (0.4 + 1.6 * out(k)), func(k): return 1.6 + 1.6 * out(k), func(k): return (1.0 - k) * (1.0 - k), {gain = 1.7})
	wisps(c, 18, BLOW, BLOW + 0.3, SOUL, to, r * 0.6, 2.0)
	shine(c, heart, r * 1.6, SOUL.main, func(age): return 0.5 + 0.5 * age / BLOW if age < BLOW else 2.4 * maxf(0.0, 1.0 - (age - BLOW) / 0.6))


func deaths_jaw(c: Cast, r: float) -> void:
	const WARN := 0.55
	const BITE := 0.45
	const AFTER := 0.8
	var spot := Vector3(0.0, 0.0, r * 0.3)
	mark(c, 0.0, WARN + BITE + AFTER, DEATHMARK, DOOM, spot, func(_k): return r * 0.75, func(k): return fade(k, 0.03, 0.3),
		{progress = func(k): return minf(k * (WARN + BITE + AFTER) / WARN, 1.0), gain = 1.3})
	disc(c, 0.0, WARN + BITE, GLOW, DOOM, spot, func(_k): return r * 0.75, func(k): return 0.25 + 0.5 * k)
	# Small green fires catch round the mark while it draws.
	for i in 12:
		var foot: Vector3 = within(spot, r * 0.7)
		var tall := rand(0.7, 1.2)
		var moment := rand(0.0, WARN - 0.15)
		column(c, moment, 0.7, FIRE, SOUL if i % 3 == 0 else DOOM, foot, func(k): return Vector2(0.2, tall * out(minf(k * 5.0, 1.0))), func(k): return fade(k, 0.1, 0.5), {gain = 1.4, speed = 2.2})
		disc(c, moment, 0.9, GLOW, DOOM, foot, func(_k): return 0.45, func(k): return fade(k, 0.1, 0.5) * 0.8)
	# The skull heaves up out of the mark, hangs, and drops as its jaws shut.
	var heave := func(k: float) -> Vector3:
		var t := k * (BITE + 0.25)
		var up := out(t / BITE) if t < BITE else 1.0 - (t - BITE) / 0.25 * 0.5
		return spot + Vector3.UP * (-0.6 + 2.4 * up)
	glyph(c, WARN, BITE + 0.25, SKULL, SOUL, heave, func(k): return r * 1.25 * minf(1.0, 0.5 + k * 2.0), func(k): return fade(k, 0.08, 0.2), {gain = 1.9})
	column(c, WARN, BITE + 0.3, FIRE, DOOM, spot, func(k): return Vector2(r * 0.55, 3.4 * out(minf(k * 3.0, 1.0))), func(k): return (1.0 - k) * 0.9, {gain = 1.3, speed = 2.2})
	var snap := WARN + BITE
	hit(c, snap, SOUL, spot + Vector3.UP * 0.6, r * 0.8)
	disc(c, snap, AFTER, CRACKS, DOOM, spot, func(_k): return r * 0.8, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	cue(c, snap, func(): world.explosion(at(c, spot + Vector3.UP * 0.5), r * 0.5, SOUL.main, FxBurst.DOME))
	for i in 26:
		spark(c, snap, rand(0.5, 0.8), BONE if i % 2 == 0 else SOUL, spot + Vector3.UP * 0.5, around(rand(0.0, TAU)) * rand(2.0, 6.0) + Vector3.UP * rand(3.0, 8.0), GRAVITY, 0.1, 0.03)
	shine(c, spot + Vector3.UP, r * 1.6, SOUL.main, func(age): return 0.4 + 0.8 * age / snap if age < snap else 2.4 * maxf(0.0, 1.0 - (age - snap) / 0.6))


func reaper_shade(c: Cast, r: float) -> void:
	const LOOM := 0.45
	const SWING := 0.3
	const LIFE := LOOM + SWING + 0.5
	var back := Vector3(0.0, 0.0, -0.9)
	mark(c, 0.0, LIFE, FILIGREE, DOOM, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.3), {count = 10.0, gain = 1.2})
	ghost(c, 0.0, LIFE, DOOM, func(_k): return back, 3.8, 1.8)
	wisps(c, 16, 0.0, LOOM, DOOM, back, 1.0, 2.4)
	# Its scythe: a long shaft swung round with the crescent of the blade.
	crescent(c, LOOM, SWING + 0.14, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-10.0)), Vector3.UP * 1.1), r, 240.0, DOOM, 0.34, 0.4, 1.7)
	crescent(c, LOOM + 0.03, SWING + 0.14, Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-10.0)), Vector3.UP * 1.25), r * 0.86, 240.0, SOUL, 0.16, 0.45, 1.2)
	disc(c, LOOM + 0.08, 0.5, SHOCK, DOOM, Vector3.ZERO, func(k): return r * 1.15 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	for i in 9:
		var soul := around(-1.8 + i * 0.45) * r * 0.85 + Vector3.UP * 0.9
		var start := LOOM + 0.1 + i * 0.02
		var track := func(k: float) -> Vector3: return soul.lerp(back + Vector3.UP * 2.6, k * k) + Vector3.UP * sin(k * PI) * 0.8
		glyph(c, start, 0.6, WISP, SOUL, track, func(_k): return 0.6, func(k): return fade(k, 0.1, 0.2), {gain = 1.6})
		trail(c, start, 0.6, SOUL, track, 0.3, {tail = 0.3})
		flare(c, start - 0.05, 0.25, STAR, SOUL, soul, 1.2)
	shine(c, Vector3.UP, r * 1.5, DOOM.main, func(age): return 0.7 * age / LOOM if age < LOOM else 0.7 + 1.3 * bump(age, LOOM, 0.5))


func skull_rain(c: Cast, r: float) -> void:
	const SKULLS := 8
	const FALL := 0.45
	const EVERY := 0.1
	var centre := Vector3(0.0, 0.0, r * 0.4)
	mark(c, 0.0, SKULLS * EVERY + FALL + 0.5, DEATHMARK, SOUL, centre, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3) * 0.9, {gain = 1.1})
	var spots := spread(SKULLS, r * 0.8)
	for i in SKULLS:
		var spot := centre + spots[i] + Vector3.UP * 0.4
		var sky := spot + Vector3(rand(-2.0, 2.0), 10.0, -3.0)
		var start := i * EVERY
		var track := func(k: float) -> Vector3: return sky.lerp(spot, k * k)
		disc(c, start, FALL, TELEGRAPH, SOUL, FxKit.flat(spot), func(_k): return 0.7, func(_k): return 0.7, {progress = func(k): return k})
		flying_skull(c, start, FALL, SOUL if i % 2 == 0 else SPIRIT, track, 0.9, 0.4)
		hit(c, start + FALL, SOUL, spot, 0.8)
		disc(c, start + FALL, 0.9, CRACKS, SOUL, FxKit.flat(spot), func(_k): return 0.7, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
		wisps(c, 3, start + FALL, start + FALL + 0.1, SPIRIT, FxKit.flat(spot), 0.4, 1.4)
	shine(c, centre + Vector3.UP, r * 1.6, SOUL.main, func(age): return 1.2 * fade(age / (SKULLS * EVERY + FALL + 0.4), 0.1, 0.3))


func possession(c: Cast, r: float) -> void:
	const FLIGHT := 0.55
	const HOLD := 1.5
	var from := Vector3(0.0, 1.2, 0.3)
	var foe := Vector3(0.0, 0.0, r * 1.1)
	var chest := foe + Vector3.UP * 1.1
	var track := func(k: float) -> Vector3: return from.lerp(chest, k) + Vector3(0.9 * sin(k * TAU), 0.7 * sin(k * PI), 0.0)
	flare(c, 0.0, 0.25, STAR, SPIRIT, from, 2.0)
	glyph(c, 0.0, FLIGHT, WRAITH, SPIRIT, track, func(k): return 1.7 - 0.5 * k, func(k): return fade(k, 0.1, 0.05),
		{up = func(k): return Vector3.UP * 0.6 - heading(track, k, 1.0), gain = 1.7, slim = 0.75})
	trail(c, 0.0, FLIGHT, SPIRIT, track, 0.8, {tail = 0.4, gain = 1.3})
	flare(c, FLIGHT, 0.3, STAR, SPIRIT, chest, 3.0)
	disc(c, FLIGHT, 0.4, SHOCK, SPIRIT, foe, func(k): return 2.0 * out(k), func(k): return 1.0 - k, {band = 0.16, gain = 1.3})
	# The one possessed: a ghost flickering in and out over them, eyes burning above a seal.
	mark(c, FLIGHT, HOLD, PENTACLE, SPIRIT, foe, func(_k): return 1.2, func(k): return fade(k, 0.05, 0.2), {count = 5.0, spin = -3.0, gain = 1.4})
	column(c, FLIGHT, HOLD, FIRE, SPIRIT, foe, func(_k): return Vector2(0.6, 2.5), func(k): return fade(k, 0.08, 0.2) * 0.8, {gain = 1.4, speed = 2.0})
	glyph(c, FLIGHT, HOLD, WRAITH, SOUL, func(_k): return chest + Vector3.UP * 0.25, func(k): return 2.5 + 0.2 * sin(k * HOLD * 9.0), func(k): return fade(k, 0.08, 0.2) * (0.55 + 0.45 * sin(k * HOLD * 23.0)),
		{gain = 1.6, slim = 0.75})
	glyph(c, FLIGHT, HOLD, EYE, SPIRIT, func(_k): return chest + Vector3.UP * 1.6, func(k): return 0.9 * overshoot(minf(k * HOLD / 0.25, 1.0)), func(k): return fade(k, 0.05, 0.2), {gain = 1.6})
	wisps(c, 16, FLIGHT, FLIGHT + HOLD - 0.8, SPIRIT, foe, 0.9, 2.2)
	shine(c, chest, r, SPIRIT.main, func(age): return 0.5 if age < FLIGHT else 1.3 * fade((age - FLIGHT) / HOLD, 0.02, 0.3))


func nether_gate(c: Cast, r: float) -> void:
	const OPEN := 0.4
	const POUR := 1.5
	const LIFE := OPEN + POUR + 0.3
	var gate := Vector3(0.0, 1.6, 0.2)
	var face_basis := stand(Vector3.BACK)
	var wide := func(k: float) -> float: return 1.6 * overshoot(minf(k * LIFE / OPEN, 1.0)) * minf(1.0, (1.0 - k) * LIFE / 0.25)
	mark_placed(c, 0.0, LIFE, FILIGREE, AMETHYST, func(k): return Transform3D(face_basis * Basis.from_scale(Vector3.ONE * wide.call(k)), gate), func(k): return fade(k, 0.03, 0.05), {count = 10.0, spin = 5.0, gain = 1.6})
	disc(c, 0.0, LIFE, SWIRL, VOID, func(k): return Transform3D(face_basis * Basis.from_scale(Vector3.ONE * wide.call(k) * 0.9), gate + Vector3.BACK * 0.02), func(k): return fade(k, 0.03, 0.05), {spin = 7.0, gain = 1.5})
	disc(c, 0.0, LIFE, GLOW, SPIRIT, func(k): return Transform3D(face_basis * Basis.from_scale(Vector3.ONE * wide.call(k) * 0.7), gate + Vector3.BACK * 0.04), func(k): return fade(k, 0.03, 0.05) * 0.6)
	disc(c, 0.0, LIFE, GLOW, AMETHYST, Vector3(0.0, 0.0, 0.6), func(_k): return 1.8, func(k): return fade(k, 0.1, 0.1) * 0.5)
	for i in 6:
		var start := OPEN + i * 0.22
		var foe := Vector3((i % 3 - 1) * r * 0.5 + rand(-0.3, 0.3), 0.9, r * rand(1.2, 1.6))
		var bend := Vector3((1.0 if i % 2 == 0 else -1.0) * rand(0.6, 1.4), rand(0.5, 1.2), 0.0)
		var track := func(k: float) -> Vector3: return gate.lerp(foe, k) + bend * sin(k * PI)
		if i % 2 == 0:
			flying_skull(c, start, 0.6, SPIRIT, track, 0.85)
		else:
			glyph(c, start, 0.6, WRAITH, SOUL, track, func(k): return 1.3 + 0.4 * k, func(k): return fade(k, 0.1, 0.1),
				{up = func(k): return Vector3.UP * 0.6 - heading(track, k, 1.0), gain = 1.7, slim = 0.75})
			trail(c, start, 0.6, SOUL, track, 0.7, {tail = 0.35})
		flare(c, start, 0.2, STAR, AMETHYST, gate, 1.6)
		hit(c, start + 0.6, SPIRIT if i % 2 == 0 else SOUL, foe, 0.8)
	twinkle(c, 20, 0.0, LIFE - 0.4, AMETHYST, func(): return gate + Vector3(rand(-1.7, 1.7), rand(-1.5, 1.7), rand(0.0, 0.4)), 0.5)
	spray(c, LIFE - 0.05, AMETHYST, gate, 16, 4.0, {up = 3.0})
	shine(c, gate + Vector3.BACK, r * 1.5, AMETHYST.main, func(age): return 1.2 * fade(age / LIFE, 0.1, 0.1))


# ======== The Legend set (was FxSkillsLegend.cs) ========
# The sixth set of skills, built on more marks (yin and yang, a compass, a gear, a maze, a
# whorl, scales, chain, a rose window, a triad, a chequerboard) and more pictures (notes,
# stars, crosses, claws, cards, hourglasses, masks, swords, arrows, shields, crowns, daisies).
# This part holds the martial skills, more of the summoner's dead, and five blessings.

# More fx_mark styles.
const YIN_YANG := 16
const COMPASS := 17
const GEAR := 18
const MAZE := 19
const WHORL := 20
const SCALES := 21
const LINKS := 22
const WINDOW := 23
const TRIAD := 24
const CHECKER := 25
# More fx_glyph styles.
const NOTE := 16
const STARLET := 17
const ROOD := 18
const CLAW := 19
const CARD := 20
const SANDGLASS := 21
const MASK := 22
const RAPIER := 23
const SHAFT := 24
const BUCKLER := 25
const TIARA := 26
const DAISY := 27

var _shield_mesh: ArrayMesh = null
var _aegis_steel: ShaderMaterial = null
var _aegis_glow: ShaderMaterial = null

var shield_mesh: ArrayMesh:
	get:
		if _shield_mesh == null:
			_shield_mesh = FxProps.shield()
		return _shield_mesh
var aegis_steel: ShaderMaterial:
	get:
		if _aegis_steel == null:
			_aegis_steel = FxKit.crystal(Color(0.55, 0.62, 0.76), Color(1.0, 0.86, 0.5), 0.6, 0.14)
		return _aegis_steel
var aegis_glow: ShaderMaterial:
	get:
		if _aegis_glow == null:
			_aegis_glow = FxKit.spectral(GOLD.main)
		return _aegis_glow


## A shield: the model, steel in a shell of golden light, its face turned the way the skill
## goes. [param tall] is its height, [param at_fn] its middle.
func shield3(c: Cast, start: float, life: float, at_fn: Callable, tall: Callable, alpha: Callable) -> void:
	# The model is 1.3 tall and faces -Z.
	var place := func(k, grow): return Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * maxf(tall.call(k), 0.01) / 1.3 * grow), at_fn.call(k))
	var steel_pose := func(n, k, _t):
		n.transform = place.call(k, 1.0)
		n.set_instance_shader_parameter("uFade", clampf(alpha.call(k) * 2.0, 0.0, 1.0))
	add(c, shield_mesh, aegis_steel, start, life, steel_pose)
	var glow_pose := func(n, k, _t):
		n.transform = place.call(k, 1.12)
		n.set_instance_shader_parameter("uAlpha", clampf(alpha.call(k), 0.0, 1.0) * 0.8)
		n.set_instance_shader_parameter("uImpact", 0.0)
		n.set_instance_shader_parameter("uDissolve", 0.0)
	add(c, shield_mesh, aegis_glow, start, life, glow_pose)


var _mask_mesh: ArrayMesh = null
var _mask_solid := {}

var mask_mesh: ArrayMesh:
	get:
		if _mask_mesh == null:
			_mask_mesh = FxProps.mask()
		return _mask_mesh


## A great horned mask: the model, solid in the tone's colour inside a shell of its light,
## its eyes burning, its face turned the way the skill goes. [param size] is about
## its height, horns and all, and [param at_fn] the middle of its face.
func mask3(c: Cast, start: float, life: float, tone: Tone, at_fn: Callable, size: Callable, alpha: Callable) -> void:
	var solid: ShaderMaterial = _mask_solid.get(tone)
	if solid == null:
		solid = FxKit.crystal(tone.deep.lerp(tone.main, 0.6), tone.hot, 0.7, 0.3)
		_mask_solid[tone] = solid
	# The model faces -Z and is about 2 tall. It is tipped back, face half to the sky, so it shows
	# to a camera looking down as well as to whoever stands before it.
	var place := func(k, grow): return Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.5) * Basis.from_scale(Vector3.ONE * maxf(size.call(k), 0.01) / 2.0 * grow), at_fn.call(k))
	var solid_pose := func(n, k, _t):
		n.transform = place.call(k, 1.0)
		n.set_instance_shader_parameter("uFade", clampf(alpha.call(k) * 2.0, 0.0, 1.0))
	add(c, mask_mesh, solid, start, life, solid_pose)
	var shell_pose := func(n, k, _t):
		n.transform = place.call(k, 1.06)
		n.set_instance_shader_parameter("uAlpha", clampf(alpha.call(k), 0.0, 1.0) * 0.5)
		n.set_instance_shader_parameter("uImpact", 0.0)
		n.set_instance_shader_parameter("uDissolve", 0.0)
	add(c, mask_mesh, spectral_of(tone), start, life, shell_pose)
	for side in [-1.0, 1.0]:
		flare(c, start, life, STAR, tone.with_main(tone.hot), func(k): return place.call(k, 1.0) * Vector3(side * 0.23, 0.11, -0.26), func(k): return size.call(k) * 0.2 * (1.0 + 0.15 * sin(k * life * 23.0 + side)), alpha, 1.6)


func legend(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.TIGER_CLAWS:
			tiger_claws(c, r)
		FxSkill.SWORD_SAINT:
			sword_saint(c, r)
		FxSkill.FLICKER_CUTS:
			flicker_cuts(c, r)
		FxSkill.CRESCENT_KICK:
			crescent_kick(c, r)
		FxSkill.YIN_YANG_PALM:
			yin_yang_palm(c, r)
		FxSkill.ARROW_STORM:
			arrow_storm(c, r)
		FxSkill.PIERCING_ARROW:
			piercing_arrow(c, span)
		FxSkill.BLADE_LOTUS:
			blade_lotus(c, r)
		FxSkill.SHIELD_BASH:
			shield_bash(c, r)
		FxSkill.CHAKRAM_RETURN:
			chakram_return(c, r)
		FxSkill.SWORD_HALO:
			sword_halo(c, r)
		FxSkill.MASK_OF_DREAD:
			mask_of_dread(c, r)
		FxSkill.SPECTER_KNIGHTS:
			specter_knights(c, r)
		FxSkill.SOUL_CHAINS:
			soul_chains(c, r)
		FxSkill.WRAITHSTORM:
			wraithstorm(c, r)
		FxSkill.SKULL_PYRE:
			skull_pyre(c, r)
		FxSkill.PHANTOM_ARCHERS:
			phantom_archers(c, r)
		FxSkill.SPIRIT_PACK:
			spirit_pack(c, r)
		FxSkill.DARK_CROWN:
			dark_crown(c, r)
		FxSkill.NIGHTMARE_EYES:
			nightmare_eyes(c, r)
		FxSkill.BONE_WHORL:
			bone_whorl(c, r)
		FxSkill.DEATH_KNELL:
			death_knell(c, r)
		FxSkill.SHADOW_PUPPETS:
			shadow_puppets(c, r)
		FxSkill.LICH_FORM:
			lich_form(c, r)
		FxSkill.CROWN_OF_VICTORY:
			crown_of_victory(c, r)
		FxSkill.BATTLE_HYMN:
			battle_hymn(c, r)
		FxSkill.LUCKY_STAR:
			lucky_star(c, r)
		FxSkill.AEGIS_OATH:
			aegis_oath(c, r)
		FxSkill.TIME_SLIP:
			time_slip(c, r)
		_:
			lore(skill, c, r, span)


## A thing thrown from [param from] to land on [param to] after [param flight] seconds: where it is [param k] of the way.
static func lob(from: Vector3, to: Vector3, flight: float, k: float) -> Vector3:
	var v := (to - from) / flight + Vector3.UP * 0.5 * GRAVITY * flight
	var t := k * flight
	return from + v * t + Vector3.DOWN * 0.5 * GRAVITY * t * t


# ---- Martial.

func tiger_claws(c: Cast, r: float) -> void:
	const SECOND := 0.16
	const RAKE := 0.22
	mark(c, 0.0, 1.0, TRIAD, CRIT, Vector3(0.0, 0.0, r * 0.45), func(_k): return r * 0.6, func(k): return fade(k, 0.05, 0.5), {spin = 3.0, gain = 1.2})
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var start := i * SECOND
		# One paw: its three claws cut along three ellipses about the same centre (the
		# shoulder), so the cuts fan out from one place instead of running side by side.
		var hub := Vector3(side * 0.45, 1.5, -0.2)
		var plane := Basis(Vector3.BACK, deg_to_rad(side * 52.0)) * Basis(Vector3.RIGHT, deg_to_rad(-10.0))
		for claw in 3:
			var reach := r * (0.6 + 0.17 * claw)
			# Mirrored for the second paw, so both rake downward and across.
			var oval := plane * Basis.from_scale(Vector3(side, 1.0, 1.2 + 0.1 * claw))
			var when_t := start + claw * 0.012
			crescent(c, when_t, RAKE + 0.16, Transform3D(oval, hub), reach, 120.0, CRIT, 0.13, 0.45, 1.8)
			crescent(c, when_t + 0.02, RAKE + 0.16, Transform3D(oval, hub), reach * 0.985, 120.0, SUN, 0.05, 0.5, 1.4)
			glyph_pop(c, when_t + RAKE * 0.7, 0.3, GLINT, SUN, hub + oval * (around(deg_to_rad(-52.0)) * reach), 1.0, 1.7)
		var land := hub + plane * (Vector3.BACK * r * 1.05)
		hit(c, start + RAKE * 0.6, CRIT, land, r * 0.45)
		disc(c, start + RAKE * 0.6, 1.0, CRACKS, CRIT, FxKit.flat(land), func(_k): return r * 0.5, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k, stretch = Vector3(0.5, 1.0, 1.2), basis = Basis(Vector3.UP, -side * 0.7)})
		for j in 12:
			spark(c, start + rand(RAKE * 0.3, RAKE), rand(0.3, 0.6), CRIT if j % 2 == 0 else SUN, land + FxKit.jitter(0.5), FxKit.jitter(4.0) + Vector3(-side * 3.0, -1.0, 2.0), GRAVITY * 0.6, 0.07, 0.04)
	shine(c, Vector3(0.0, 1.0, r * 0.5), r * 1.4, CRIT.main, func(age): return 2.0 * bump(age, RAKE * 0.6, 0.6))


func sword_saint(c: Cast, r: float) -> void:
	const SWORDS := 8
	const DRAW := 0.5
	const FLIGHT := 0.22
	const AFTER := 0.5
	mark(c, 0.0, DRAW + FLIGHT + AFTER, COMPASS, STEEL, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.4), {spin = 2.0, gain = 1.3})
	for i in SWORDS:
		var way: Vector3 = around(i * TAU / SWORDS)
		var start := i * 0.04
		var hang := way * 0.9 + Vector3.UP * 1.5
		var end := way * r * 0.95 + Vector3.UP * 0.6
		var life := DRAW - start + FLIGHT
		var at_fn := func(k: float) -> Vector3:
			var t := k * life
			if t < DRAW - start:
				return hang + Vector3.UP * 0.08 * sin(t * 9.0)
			return hang.lerp(end, pow((t - (DRAW - start)) / FLIGHT, 2.0))
		# Point up while they hang, then swung down to point the way they fly.
		var dive := (way * 2.0 + Vector3.DOWN * 0.9).normalized()
		var up := func(k): return Vector3.UP.lerp(dive, smoothstep(0.0, 1.0, clampf((k * life - (DRAW - start) + 0.2) / 0.24, 0.0, 1.0)))
		sword3(c, start, life, STEEL if i % 2 == 0 else PEARL, at_fn, func(k): return 1.7 * out(minf(k * life / 0.15, 1.0)), func(k): return minf(k / 0.03, 1.0), up)
		glyph_pop(c, start, 0.25, GLINT, PEARL, hang + Vector3.UP * 0.7, 1.1, 1.7)
		line(c, DRAW, FLIGHT, STEEL, func(k): return hang.lerp(end, k * k * 0.6), func(_k): return way * 1.6, 0.1, func(k): return k)
		hit(c, DRAW + FLIGHT, STEEL, end, 0.7)
		# Stuck where it landed, still pointing the way it flew.
		sword3(c, DRAW + FLIGHT, AFTER, STEEL if i % 2 == 0 else PEARL, func(_k): return end, func(_k): return 1.7, func(k): return 1.0 - k * k, func(_k): return dive)
	disc(c, DRAW, 0.45, SHOCK, STEEL, Vector3.ZERO, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	flare_flash(c, DRAW - 0.05, 0.3, STAR, PEARL, Vector3.UP * 1.4, 3.4)
	shine(c, Vector3.UP, r * 1.5, STEEL.main, func(age): return 0.6 if age < DRAW else 2.2 * maxf(0.0, 1.0 - (age - DRAW) / 0.6))


func flicker_cuts(c: Cast, r: float) -> void:
	const FLURRY := 0.6
	const PAUSE := 0.2
	var heart := Vector3(0.0, 1.1, r * 0.3)
	var burst := FLURRY + PAUSE
	mark(c, 0.0, burst + 0.6, TRIAD, STEEL, FxKit.flat(heart), func(_k): return r * 0.6, func(k): return fade(k, 0.04, 0.4), {spin = 4.0, gain = 1.2})
	# Each cut: [where, way].
	var cuts := []
	cuts.resize(30)
	for i in cuts.size():
		var way: Vector3 = FxKit.random_direction()
		way = Vector3(way.x, way.y * 0.5, way.z).normalized()
		var at_pos: Vector3 = heart + FxKit.jitter(0.5)
		cuts[i] = [at_pos, way]
		var start := i * FLURRY / cuts.size()
		line(c, start, 0.1, PEARL, func(_k): return at_pos, func(k): return way * 3.4 * out(k), 0.14, func(k): return 1.0 - k * k)
		line(c, start, burst - start, STEEL, func(_k): return at_pos, func(_k): return way * 3.4, 0.02, func(k): return fade(k, 0.0, 0.1) * 0.8)
	# Stillness, then every cut opens at once.
	for cut in cuts:
		var at_pos: Vector3 = cut[0]
		var way: Vector3 = cut[1]
		line(c, burst, 0.25, PEARL, func(_k): return at_pos, func(k): return way * (3.4 + 1.5 * k), 0.2, func(k): return (1.0 - k) * (1.0 - k))
		glyph_pop(c, burst, 0.3, GLINT, PEARL, at_pos + way * rand(-1.6, 1.6), 1.0, 1.7)
	hit(c, burst, STEEL, heart, r * 0.7)
	globe(c, "energy", SHELL, burst, 0.3, STEEL, func(_k): return heart, func(k): return 1.2 + 1.2 * out(k), func(k): return (1.0 - k) * 0.5)
	for i in 30:
		spark(c, burst, rand(0.3, 0.6), CRIMSON if i % 3 == 0 else STEEL, heart, FxKit.random_direction() * rand(3.0, 8.0), GRAVITY * 0.6, 0.06, 0.04)
	shine(c, heart, r * 1.4, STEEL.main, func(age): return 0.6 if age < burst else 2.4 * maxf(0.0, 1.0 - (age - burst) / 0.5))


func crescent_kick(c: Cast, r: float) -> void:
	const LIFE := 0.36
	mark(c, 0.0, 1.1, YIN_YANG, PEARL, Vector3.ZERO, func(_k): return r * 0.55, func(k): return fade(k, 0.05, 0.5), {spin = 9.0, gain = 1.2})
	crescent(c, 0.0, LIFE, Transform3D(Basis(Vector3.BACK, deg_to_rad(8.0)), Vector3.UP * 0.6), r, 250.0, SUN, 0.4, 0.36, 1.6)
	crescent(c, 0.03, LIFE, Transform3D(Basis(Vector3.BACK, deg_to_rad(8.0)), Vector3.UP * 0.75), r * 0.84, 250.0, PEARL, 0.16, 0.4, 1.3)
	disc(c, 0.05, 0.45, SHOCK, SUN, Vector3.ZERO, func(k): return r * 1.15 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	drift(c, 16, 0.05, 0.2, 0.7, PUFF, [DUST], func(): return around(rand(-2.0, 2.0)) * r * rand(0.6, 0.9) + Vector3.UP * 0.3, func(): return Vector3.UP * 0.6, 1.2, {tumble = false, gain = 0.6})
	for _i in 24:
		var way: Vector3 = around(rand(-2.1, 2.1))
		spark(c, rand(0.02, 0.16), rand(0.3, 0.5), SUN, way * r * 0.9 + Vector3.UP * 0.6, way * rand(3.0, 6.0) + Vector3.UP * rand(1.0, 4.0), GRAVITY * 0.6, 0.06, 0.04)
	twinkle(c, 10, 0.05, 0.3, PEARL, func(): return around(rand(-2.0, 2.0)) * r * rand(0.7, 1.0) + Vector3.UP * rand(0.4, 1.0), 0.6, 0.3)
	shine(c, Vector3.UP, r * 1.4, SUN.main, func(age): return 1.8 * maxf(0.0, 1.0 - age / 0.6))


func yin_yang_palm(c: Cast, r: float) -> void:
	const GATHER := 0.6
	const FLIGHT := 0.35
	var reach := r * 1.5
	var hands := Vector3(0.0, 1.1, 0.7)
	var foe := Vector3(0.0, 1.1, reach)
	mark(c, 0.0, GATHER + FLIGHT + 0.5, YIN_YANG, PEARL, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.04, 0.3), {spin = 6.0, gain = 1.3})
	# Light and dark circle each other between the hands, closing.
	for i in 2:
		var phase := i * PI
		var at_fn := func(k): return hands + Vector3(cos(phase + k * 14.0), sin(phase + k * 14.0), 0.0) * 0.6 * (1.0 - k * 0.9)
		if i == 0:
			globe(c, "energy", ORB, 0.0, GATHER, PEARL, at_fn, func(_k): return 0.2, func(_k): return 1.0, {gain = 1.7})
		else:
			globe(c, "void", 0, 0.0, GATHER, VOID, at_fn, func(_k): return 0.22, func(_k): return 1.0)
		trail(c, 0.0, GATHER, PEARL if i == 0 else SHADOW, at_fn, 0.3, {tail = 0.2, gain = 1.4})
	var ball := func(k): return hands.lerp(foe, k)
	globe(c, "energy", ORB, GATHER, FLIGHT, PEARL, ball, func(_k): return 0.4, func(_k): return 1.0, {gain = 1.7})
	mark_placed(c, GATHER, FLIGHT, YIN_YANG, PEARL, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 0.75), ball.call(k) + Vector3.BACK * 0.42), func(_k): return 1.0, {progress = func(_k): return 1.0, spin = 20.0, gain = 1.8})
	trail(c, GATHER, FLIGHT, PEARL, ball, 0.8, {tail = 0.4, gain = 1.5})
	for i in 5:
		var ring: Vector3 = ball.call(i / 5.0)
		mark_placed(c, GATHER + i * 0.06, 0.4, RIPPLES, PEARL if i % 2 == 0 else SHADOW, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.5 + 1.4 * k)), ring), func(k): return 1.0 - k, {count = 1.5, spin = 0.0, gain = 1.5})
	disc(c, GATHER, 0.4, SHOCK, PEARL, Vector3.ZERO, func(k): return 2.2 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	hit(c, GATHER + FLIGHT, PEARL, foe, r * 0.7)
	mark(c, GATHER + FLIGHT, 0.6, YIN_YANG, PEARL, FxKit.flat(foe), func(k): return r * 0.6 * (1.0 + 0.3 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, spin = 12.0, gain = 1.6})
	cue(c, GATHER + FLIGHT, func(): world.explosion(at(c, foe), r * 0.5, PEARL.main, FxBurst.DOME))
	shine(c, hands.lerp(foe, 0.5), reach, PEARL.main, func(age): return 0.8 + 1.6 * bump(age, GATHER + FLIGHT, 0.5))


func arrow_storm(c: Cast, r: float) -> void:
	const ARROWS := 18
	const FLIGHT := 0.5
	const STUCK := 0.7
	var bow := Vector3(0.0, 1.5, 0.3)
	var zone := Vector3(0.0, 0.0, r * 1.2)
	mark(c, 0.0, FLIGHT + 0.9, RETICLE, GOLD, zone, func(_k): return r * 0.6, func(k): return fade(k, 0.04, 0.3), {count = 10.0, spin = 2.0, gain = 1.3})
	flare_flash(c, 0.0, 0.25, STAR, GOLD, bow, 2.0)
	for i in ARROWS:
		var start: float = rand(0.0, 0.3)
		var land: Vector3 = within(zone, r * 0.55)
		# Loosed almost straight up: a tall arc into the sky and down onto the mark.
		var apex: float = rand(6.5, 8.5)
		var at_fn := func(k): return bow.lerp(land, k * k * (3.0 - 2.0 * k)) + Vector3.UP * apex * 4.0 * k * (1.0 - k)
		glyph(c, start, FLIGHT, SHAFT, PEARL if i % 3 == 0 else GOLD, at_fn, func(_k): return 1.3, func(k): return fade(k, 0.05, 0.0), {up = func(k): return heading(at_fn, k, 1.0), gain = 1.8, slim = 0.5})
		line(c, start, FLIGHT, GOLD, func(k): return at_fn.call(maxf(k - 0.06, 0.0)), func(k): return heading(at_fn, k, 0.9), 0.05, func(_k): return 0.6)
		var dive: Vector3 = heading(at_fn, 1.0, 1.0)
		# Buried a quarter to half its length: only the tail end stands out of the ground, the
		# picture set so that where it is cut off sits exactly on the spot it struck.
		var sunk: float = rand(0.25, 0.5)
		glyph(c, start + FLIGHT, STUCK, SHAFT, GOLD, func(_k): return land - dive * 1.3 * (0.5 - sunk), func(_k): return 1.3, func(k): return 1.0 - k * k, {up = func(_k): return dive, gain = 1.5, slim = 0.5, sink = sunk})
		disc(c, start + FLIGHT, 0.3, SHOCK, GOLD, land, func(k): return 0.7 * out(k), func(k): return 1.0 - k, {band = 0.1})
		spray(c, start + FLIGHT, GOLD, land + Vector3.UP * 0.1, 3, 2.0, {up = 3.0, life = 0.35})
	shine(c, zone + Vector3.UP, r, GOLD.main, func(age): return 1.2 * fade(age / (FLIGHT + 0.8), 0.3, 0.3))


func piercing_arrow(c: Cast, span: float) -> void:
	const DRAW := 0.4
	const FLIGHT := 0.3
	var length := maxf(span, 2.0)
	var bow := Vector3(0.0, 1.2, 0.5)
	var end := Vector3(0.0, 1.2, length + 2.0)
	glyph(c, 0.0, DRAW, SHAFT, GOLD, func(k): return bow + Vector3.FORWARD * 0.4 * k, func(_k): return 2.2, func(k): return 0.4 + 0.6 * k, {up = func(_k): return Vector3.BACK, gain = 1.8, slim = 0.5})
	flare(c, 0.0, DRAW, STAR, GOLD, func(_k): return bow + Vector3.BACK * 1.1, func(k): return 0.5 + 2.0 * k, func(k): return k)
	mark_placed(c, 0.0, DRAW + 0.1, RETICLE, GOLD, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (1.3 - 0.6 * k)), bow + Vector3.BACK * 1.1), func(k): return fade(k, 0.1, 0.1), {count = 8.0, spin = 6.0, gain = 1.6})
	var at_fn := func(k): return bow.lerp(end, k)
	# The arrow's point rides the path; its picture is centred half its length behind.
	glyph(c, DRAW, FLIGHT, SHAFT, PEARL, func(k): return at_fn.call(k) + Vector3.FORWARD * 1.3, func(_k): return 2.6, func(_k): return 1.0, {up = func(_k): return Vector3.BACK, gain = 2.0, slim = 0.5})
	trail(c, DRAW, FLIGHT, GOLD, func(k): return at_fn.call(k) + Vector3.FORWARD * 2.5, 0.4, {tail = 0.5, gain = 1.6})
	line(c, DRAW, FLIGHT + 0.25, PEARL, func(_k): return bow.lerp(end, 0.5), func(_k): return (end - bow), 0.12, func(k): return (1.0 - k) * (1.0 - k))
	for i in 7:
		var s := (i + 0.5) / 7.0
		mark_placed(c, DRAW + s * FLIGHT, 0.45, RIPPLES, GOLD, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.3 + 1.5 * k)), at_fn.call(s)), func(k): return 1.0 - k, {count = 1.5, spin = 0.0, gain = 1.5})
		disc(c, DRAW + s * FLIGHT, 0.4, SHOCK, GOLD, FxKit.flat(at_fn.call(s)), func(k): return 1.2 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.1})
	hit(c, DRAW + FLIGHT * (length / (length + 2.0)), GOLD, Vector3(0.0, 1.2, length), 1.1)
	shine(c, bow.lerp(end, 0.5), length, GOLD.main, func(age): return 0.5 * age / DRAW if age < DRAW else 2.0 * maxf(0.0, 1.0 - (age - DRAW) / 0.6))


func blade_lotus(c: Cast, r: float) -> void:
	const OPEN := 0.5
	const SPIN := 1.1
	const LIFE := 1.5
	const BLADES := 8
	mark(c, 0.0, LIFE + 0.4, LOTUS, STEEL, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.3), {count = 8.0, spin = 2.0, gain = 1.3})
	for layer in 2:
		for i in BLADES:
			var a0 := (i + layer * 0.5) * TAU / BLADES
			var long1 := r * (0.95 if layer == 0 else 0.65)
			var high := 0.5 + layer * 0.5
			var turn := 1.0 if layer == 0 else -1.0
			# Opens like a flower, then the whole bloom spins and flies apart.
			var angle := func(k): return a0 + turn * 5.0 * pow(maxf(0.0, k * LIFE - OPEN) / (LIFE - OPEN), 2.0)
			var far := func(k): return 0.55 * overshoot(minf(k * LIFE / OPEN, 1.0)) + 0.9 * pow(maxf(0.0, (k * LIFE - SPIN) / (LIFE - SPIN)), 2.0)
			# Ported as it runs: a C# for loop shares its one variable with every lambda made in it,
			# so the blade's point reads layer as the loop left it (2), not as it was when made.
			var shared_layer := 2
			sword3(c, layer * 0.1, LIFE - layer * 0.1, STEEL if layer == 0 else PEARL, func(k): return around(angle.call(k)) * long1 * far.call(k) + Vector3.UP * high, func(_k): return long1 * 1.15, func(k): return fade(k, 0.05, 0.12),
				func(k): return around(angle.call(k)) + Vector3.UP * 0.25 * shared_layer)
	flare(c, 0.0, LIFE, STAR, PEARL, func(_k): return Vector3.UP * 0.8, func(k): return 1.4 + 0.4 * sin(k * 30.0), func(k): return fade(k, 0.05, 0.15))
	disc(c, OPEN * 0.6, 0.45, SHOCK, STEEL, Vector3.ZERO, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.2})
	disc(c, SPIN, 0.5, SHOCK, STEEL, Vector3.ZERO, func(k): return r * 1.5 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.5})
	spray(c, SPIN, STEEL, Vector3.UP * 0.6, 36, 8.0, {up = 3.0, life = 0.5})
	twinkle(c, 24, 0.2, LIFE, PEARL, func(): return within(Vector3.ZERO, r, 0.4, 1.6), 0.6)
	shine(c, Vector3.UP, r * 1.5, STEEL.main, func(age): return 1.0 + 1.2 * bump(age, SPIN, 0.5))


func shield_bash(c: Cast, r: float) -> void:
	const RUSH := 0.18
	const AFTER := 0.9
	var from := Vector3(0.0, 1.1, 0.5)
	var to := Vector3(0.0, 1.1, r * 0.95)
	var at_fn := func(k): return from.lerp(to, out(minf(k * (RUSH + 0.3) / RUSH, 1.0)))
	shield3(c, 0.0, RUSH + 0.3, at_fn, func(k): return 2.2 + 0.5 * minf(k * 3.0, 1.0), func(k): return fade(k, 0.05, 0.4))
	for _i in 10:
		var off := Vector3(rand(-0.9, 0.9), rand(-0.7, 0.9), 0.0)
		line(c, 0.0, RUSH + 0.1, STEEL, func(k): return at_fn.call(k * 0.9) + off + Vector3.FORWARD * 0.9, func(_k): return Vector3.BACK * 1.6, 0.05, func(k): return fade(k, 0.1, 0.4))
	hit(c, RUSH, STEEL, to, r * 0.7)
	mark_placed(c, RUSH, 0.5, RAYS, GOLD, func(_k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 2.6), to + Vector3.BACK * 0.2), func(k): return 1.0 - k, {progress = func(k): return out(k), count = 14.0, gain = 1.6})
	# Stars wheel over whoever was struck.
	var dazed := to + Vector3(0.0, 1.2, 0.7)
	disc_placed(c, RUSH + 0.1, AFTER, BAND, GOLD, func(_k): return lay(dazed, 0.6), func(k): return fade(k, 0.1, 0.3) * 0.6, {band = 0.1})
	for i in 4:
		var phase := i * TAU / 4.0
		glyph(c, RUSH + 0.1, AFTER, STARLET, GOLD, func(k): return dazed + around(phase + k * AFTER * 6.0) * 0.6, func(_k): return 0.5, func(k): return fade(k, 0.1, 0.3), {up = func(k): return Vector3(sin(k * 9.0 + phase), cos(k * 9.0 + phase), 0.0), gain = 1.9})
	shine(c, to, r * 1.3, STEEL.main, func(age): return 2.0 * bump(age, RUSH, 0.5))


func chakram_return(c: Cast, r: float) -> void:
	const LIFE := 1.6
	var reach := r * 2.5
	# A long narrow loop: out along one side, round the far end, and home along the other.
	var at_fn := func(k): return Vector3(1.7 * sin(k * TAU), 1.0, 0.6 + (reach - 0.6) * (0.5 - 0.5 * cos(k * TAU)))
	mark_placed(c, 0.0, LIFE, SUNBURST, GOLD, func(k): return lay(at_fn.call(k), 0.95, Basis(Vector3.UP, k * LIFE * 34.0)), func(k): return fade(k, 0.04, 0.06), {progress = func(_k): return 1.0, count = 10.0, gain = 1.9})
	disc_placed(c, 0.0, LIFE, BAND, PEARL, func(k): return lay(at_fn.call(k), 0.6), func(k): return fade(k, 0.04, 0.06), {band = 0.16, gain = 1.8})
	flare(c, 0.0, LIFE, MOTE, GOLD, at_fn, func(_k): return 1.6, func(k): return fade(k, 0.04, 0.06) * 0.6)
	trail(c, 0.0, LIFE, GOLD, at_fn, 1.3, {tail = 0.13, gain = 1.5})
	trail(c, 0.0, LIFE, PEARL, at_fn, 0.4, {tail = 0.18, gain = 1.3})
	disc_placed(c, 0.0, LIFE, GLOW, GOLD, func(k): return lay(FxKit.flat(at_fn.call(k)), 1.1), func(_k): return 0.5)
	for i in 9:
		var k0 := 0.12 + i * 0.09
		var spot: Vector3 = at_fn.call(k0)
		glyph_pop(c, k0 * LIFE, 0.3, GLINT, PEARL, spot + FxKit.jitter(0.3), 1.3, 1.7)
		crescent(c, k0 * LIFE, 0.2, Transform3D(Basis(Vector3.UP, rand(0.0, TAU)), spot), 1.1, 140.0, GOLD, 0.3, 0.4, 1.3)
		for _j in 3:
			spark(c, k0 * LIFE, 0.35, GOLD, spot, FxKit.jitter(3.0) + Vector3.UP * 1.5, GRAVITY * 0.5, 0.05, 0.04)
	hit(c, LIFE * 0.5, GOLD, at_fn.call(0.5), r * 0.5)
	flare_flash(c, LIFE - 0.05, 0.25, STAR, GOLD, at_fn.call(1.0), 2.0)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, GOLD.main, func(age): return 1.2 * fade(age / LIFE, 0.05, 0.2))


func sword_halo(c: Cast, r: float) -> void:
	const SWORDS := 6
	const LIFE := 3.0
	const FLING := 0.3
	var ring := r * 0.5
	mark(c, 0.0, LIFE, COMPASS, STEEL, Vector3.ZERO, func(_k): return ring * 1.5, func(k): return fade(k, 0.05, 0.15), {spin = 4.0, gain = 1.2})
	disc_placed(c, 0.0, LIFE, BAND, STEEL, func(k): return lay(Vector3.UP * 1.1, ring * out(minf(k * LIFE / 0.3, 1.0))), func(k): return fade(k, 0.05, 0.15) * 0.6, {band = 0.08, gain = 1.3})
	for i in SWORDS:
		var phase := i * TAU / SWORDS
		var angle := func(k): return phase + k * LIFE * 2.4
		var at_fn := func(k): return around(angle.call(k)) * ring * out(minf(k * LIFE / 0.3, 1.0)) + Vector3.UP * 1.1
		sword3(c, 0.0, LIFE, STEEL if i % 2 == 0 else PEARL, at_fn, func(_k): return 1.5, func(k): return fade(k, 0.03, 0.03), func(k): return around(angle.call(k)))
		trail(c, 0.0, LIFE, STEEL, at_fn, 0.3, {tail = 0.05, gain = 1.1})
		var way: Vector3 = around(angle.call(1.0))
		var last: Vector3 = at_fn.call(1.0)
		sword3(c, LIFE, FLING, PEARL, func(k): return last + way * r * 0.9 * k, func(_k): return 1.5, func(k): return 1.0 - k, func(_k): return way)
		line(c, LIFE, FLING, STEEL, func(k): return last + way * (r * 0.9 * k - 0.6), func(_k): return way * 1.6, 0.08, func(k): return 1.0 - k)
		glyph_pop(c, LIFE + FLING, 0.3, GLINT, PEARL, last + way * r * 0.9, 1.3, 1.7)
	disc(c, LIFE, 0.4, SHOCK, STEEL, Vector3.ZERO, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	twinkle(c, 20, 0.0, LIFE, PEARL, func(): return around(rand(0.0, TAU)) * ring * rand(0.9, 1.4) + Vector3.UP * rand(0.8, 1.5), 0.5, 0.3)
	shine(c, Vector3.UP, r, STEEL.main, func(age): return 0.9 * fade(age / (LIFE + FLING), 0.05, 0.1))


# ---- The dead.

func mask_of_dread(c: Cast, r: float) -> void:
	const LOOM := 0.4
	const STARE := 1.2
	var reach := r * 1.25
	var face_at := Vector3(0.0, 2.0, 0.7)
	mark(c, 0.0, LOOM + STARE, LINKS, HEX, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.2), {count = 6.0, spin = 3.0, gain = 1.2})
	mask3(c, 0.0, LOOM + STARE, HEX, func(k): return face_at + Vector3.UP * 0.1 * sin(k * 20.0), func(k): return 3.6 * overshoot(minf(k * (LOOM + STARE) / LOOM, 1.0)), func(k): return fade(k, 0.03, 0.2))
	for i in 30:
		var way: Vector3 = around(rand(-0.55, 0.55))
		var high: float = rand(0.3, 2.0)
		line(c, LOOM + rand(0.0, STARE - 0.4), 0.4, HEX if i % 2 == 0 else SHADOW, func(k): return way * reach * (0.2 + 0.8 * k) + Vector3.UP * high, func(_k): return way * 1.2, 0.05, func(k): return fade(k, 0.2, 0.4))
	# Those caught in it: an eye opens over each.
	for i in 4:
		var spot: Vector3 = around(-0.45 + i * 0.3) * reach * rand(0.6, 0.9)
		var when_t := LOOM + 0.15 + i * 0.08
		glyph(c, when_t, STARE - 0.3, EYE, HEX, func(_k): return spot + Vector3.UP * 2.0, func(k): return 0.9 * overshoot(minf(k * 5.0, 1.0)), func(k): return fade(k, 0.05, 0.3), {gain = 1.7})
		mark(c, when_t, STARE - 0.3, LINKS, HEX, spot, func(_k): return 0.6, func(k): return fade(k, 0.05, 0.3), {count = 4.0, spin = 5.0})
	wisps(c, 16, 0.0, LOOM + STARE - 0.6, HEX, Vector3(0.0, 0.0, 0.6), 1.2, 2.0)
	shine(c, Vector3(0.0, 1.0, reach * 0.4), reach, HEX.main, func(age): return 1.2 * fade(age / (LOOM + STARE), 0.1, 0.3))


func specter_knights(c: Cast, r: float) -> void:
	const RISE := 0.4
	const CHARGE := 0.7
	const LIFE := RISE + CHARGE
	var reach := r * 1.6
	for i in 3:
		var x := (i - 1) * r * 0.55
		var start := absi(i - 1) * 0.1
		var from := Vector3(x, 0.0, 0.5)
		var to := Vector3(x, 0.0, reach - absi(i - 1) * 0.5)
		var life := LIFE - start
		var go := func(k): return pow(clampf((k * life - RISE) / (life - RISE), 0.0, 1.0), 1.6)
		var feet := func(k): return from.lerp(to, go.call(k))
		mark(c, start, RISE + 0.5, TRIAD, SPIRIT, from, func(_k): return 0.7, func(k): return fade(k, 0.1, 0.5), {spin = 3.0, gain = 1.3})
		column(c, start, RISE, LIGHT, SPIRIT, from, func(k): return Vector2(0.4, 3.0 * out(k)), func(k): return 1.0 - k, {gain = 1.5, speed = 2.0})
		ghost(c, start, life, SPIRIT, feet, 2.4, 1.7)
		# Sword held upright as it rises, then levelled for the charge.
		sword3(c, start, life, PEARL, func(k): return feet.call(k) + Vector3(0.45, 1.5, 0.3 + 0.7 * go.call(k)), func(k): return 1.9 * out(minf(k * life / 0.3, 1.0)), func(k): return fade(k, 0.05, 0.08),
			func(k): return Vector3.UP.lerp(Vector3.BACK * 2.0 + Vector3.UP * 0.2, clampf((k * life - RISE + 0.15) / 0.2, 0.0, 1.0)))
		trail(c, start + RISE, life - RISE, SPIRIT, func(k): return feet.call((RISE + k * (life - RISE)) / life) + Vector3.UP * 0.8, 1.1, {tail = 0.4, gain = 1.2})
		crescent(c, start + life - 0.1, 0.3, Transform3D(Basis(Vector3.FORWARD, deg_to_rad(80.0 if i == 1 else (30.0 if i == 0 else -30.0))), to + Vector3(0.0, 1.2, -0.5)), 1.6, 150.0, SPIRIT, 0.32, 0.35, 1.6)
		hit(c, start + life, SPIRIT, to + Vector3.UP * 0.8, 0.9)
	wisps(c, 20, 0.0, LIFE - 0.5, SPIRIT, Vector3(0.0, 0.0, reach * 0.5), r * 0.9)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, SPIRIT.main, func(age): return 0.9 if age < LIFE else 2.0 * maxf(0.0, 1.0 - (age - LIFE) / 0.4))


func soul_chains(c: Cast, r: float) -> void:
	const BIND := 0.4
	const DRAG := 1.4
	const LIFE := BIND + DRAG
	const SOULS := 5
	var heart := Vector3(0.0, 1.2, r * 0.15)
	var ground: Vector3 = FxKit.flat(heart)
	mark(c, 0.0, LIFE + 0.5, LINKS, DOOM, ground, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.3), {count = 8.0, spin = 3.0, gain = 1.4})
	globe(c, "energy", ORB, 0.0, LIFE, DOOM, func(_k): return heart, func(k): return 0.25 + 0.3 * k, func(_k): return 1.0, {gain = 1.6})
	flare(c, 0.0, LIFE, STAR, SOUL, func(_k): return heart, func(k): return 1.2 + k, func(_k): return 1.0)
	for i in SOULS:
		var angle := i * TAU / SOULS + 0.3
		var far: Vector3 = around(angle) * r * 0.85
		var start := i * 0.06
		var life := LIFE - start
		var mine := float(i)
		# Each struggles on its chain as it is hauled in.
		var feet := func(k): return ground + far * (1.0 - 0.8 * pow(clampf((k * life - BIND) / (life - BIND), 0.0, 1.0), 2.0)) + around(angle + 1.57) * 0.25 * sin(k * 26.0 + mine)
		ghost(c, start, life, SPIRIT if i % 2 == 0 else SOUL, feet, 1.7)
		tube(c, start + 0.1, life - 0.1, SPIRAL, DOOM, func(k): return [heart, feet.call((0.1 + k * (life - 0.1)) / life) + Vector3.UP * 0.9], func(_k): return 0.07, func(k): return fade(k, 0.1, 0.02), {twist = 8.0, speed = -3.0, gain = 1.7})
		mark(c, start, BIND + 0.3, LINKS, SOUL, ground + far, func(_k): return 0.55, func(k): return fade(k, 0.1, 0.5), {count = 4.0, spin = 6.0, gain = 1.3})
		glyph_pop(c, start, 0.3, GLINT, SOUL, ground + far + Vector3.UP * 0.9, 1.2, 1.6)
	hit(c, LIFE, DOOM, heart, r * 0.8)
	cue(c, LIFE, func(): world.explosion(at(c, heart), r * 0.6, SOUL.main, FxBurst.DOME))
	glyph_pop(c, LIFE, 0.5, SKULL, SOUL, heart + Vector3.UP * 0.3, 2.4, 1.8)
	wisps(c, 16, LIFE, LIFE + 0.2, SOUL, ground, r * 0.5, 2.2)
	shine(c, heart, r * 1.5, DOOM.main, func(age): return 0.8 if age < LIFE else 2.2 * maxf(0.0, 1.0 - (age - LIFE) / 0.5))


func wraithstorm(c: Cast, r: float) -> void:
	const LIFE := 3.2
	var reach := r * 0.7
	mark(c, 0.0, LIFE, WHORL, SPIRIT, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.15), {count = 8.0, spin = -14.0, gain = 1.3})
	disc(c, 0.0, LIFE, SWIRL, SOUL, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.15) * 0.7, {spin = 7.0})
	column(c, 0.0, LIFE, SPIRAL, SPIRIT, Vector3.ZERO, func(k): return Vector2(reach * (0.5 + 0.1 * sin(k * 20.0)), 5.0 * out(minf(k * LIFE / 0.4, 1.0))), func(k): return fade(k, 0.05, 0.15) * 0.6, {twist = 2.5, speed = 3.5, gain = 1.3})
	column(c, 0.0, LIFE, FIRE, SOUL, Vector3.ZERO, func(_k): return Vector2(reach * 0.3, 4.0), func(k): return fade(k, 0.06, 0.15) * 0.7, {gain = 1.3, speed = 2.5})
	for i in 26:
		var phase: float = rand(0.0, TAU)
		var start := i * (LIFE - 1.2) / 26.0
		var turn: float = rand(6.0, 8.0)
		var far: float = reach * rand(0.6, 1.15)
		var low: float = rand(0.0, 1.2)
		var at_fn := func(k): return around(phase + k * turn) * far * (0.7 + 0.5 * k) + Vector3.UP * (low + 3.2 * k)
		glyph(c, start, 1.2, SKULL if i % 5 == 0 else WRAITH, SPIRIT if i % 2 == 0 else SOUL, at_fn, func(k): return 1.1 + 0.5 * k, func(k): return fade(k, 0.2, 0.35), {up = func(k): return Vector3.UP * 0.5 - heading(at_fn, k, 1.0), gain = 1.6, slim = 0.8})
		if i % 2 == 0:
			trail(c, start, 1.2, SPIRIT, at_fn, 0.45, {tail = 0.25, gain = 1.0})
	for _i in 36:
		var phase: float = rand(0.0, TAU)
		var high: float = rand(0.2, 3.6)
		var at_fn := func(k): return around(phase + k * 5.0) * reach * 1.15 + Vector3.UP * (high + 0.6 * k)
		line(c, rand(0.0, LIFE - 0.5), 0.5, SPIRIT, at_fn, func(k): return heading(at_fn, k, 1.0), 0.05, func(k): return fade(k, 0.2, 0.3) * 0.8)
	cue(c, 0.2, func(): world.patch(at(c, Vector3.ZERO), r * 0.9, LIFE - 0.2, SOUL.main, FxGround.MIASMA))
	shine(c, Vector3.UP * 1.5, r * 1.5, SPIRIT.main, func(age): return (1.1 + 0.2 * sin(age * 13.0)) * fade(age / LIFE, 0.06, 0.15))


func skull_pyre(c: Cast, r: float) -> void:
	const STACK := 0.5
	const BURN := 1.6
	const BLOW := STACK + BURN
	var spot := Vector3(0.0, 0.0, r * 0.15)
	mark(c, 0.0, BLOW + 0.6, TRIAD, SOUL, spot, func(_k): return r * 0.75, func(k): return fade(k, 0.04, 0.3), {spin = 1.5, gain = 1.3})
	mark(c, 0.0, BLOW + 0.6, FILIGREE, DOOM, spot, func(_k): return r * 0.85, func(k): return fade(k, 0.04, 0.3) * 0.7, {count = 9.0, spin = -1.0})
	# A pyramid of skulls dropped into place: three, two, one.
	var places: Array[Vector3] = [Vector3(-0.75, 0.45, 0.0), Vector3(0.0, 0.45, 0.15), Vector3(0.75, 0.45, 0.0), Vector3(-0.38, 1.15, 0.05), Vector3(0.38, 1.15, 0.05), Vector3(0.0, 1.85, 0.05)]
	for i in places.size():
		var at_pos := spot + places[i]
		var start := i * STACK / places.size()
		var life := BLOW - start
		glyph(c, start, life, SKULL, SPIRIT if i == 5 else BONE, func(k): return at_pos + Vector3.UP * 2.5 * pow(maxf(0.0, 1.0 - k * life / 0.15), 2.0), func(_k): return 0.95, func(k): return fade(k, 0.03, 0.02), {gain = 1.7})
		disc(c, start + 0.15, 0.25, SHOCK, BONE, FxKit.flat(at_pos), func(k): return 0.7 * out(k), func(k): return 1.0 - k, {band = 0.1})
		var way := (places[i] - Vector3(0.0, 0.6, 0.0)).normalized()
		var fly_path := func(k): return at_pos + (way * 5.0 + Vector3.UP * 3.0) * k * 0.6 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.36
		flying_skull(c, BLOW, 0.6, SOUL, fly_path, 0.9, 0.5)
	column(c, STACK, BURN, FIRE, SOUL, spot, func(k): return Vector2(1.1, 2.6 + 1.6 * k), func(k): return fade(k, 0.1, 0.05), {gain = 1.6, speed = 2.4})
	column(c, STACK, BURN, FIRE, DOOM, spot, func(k): return Vector2(0.6, 3.6 + 2.0 * k), func(k): return fade(k, 0.1, 0.05) * 0.8, {gain = 1.4, speed = 3.0})
	disc(c, STACK, BURN, GLOW, SOUL, spot, func(_k): return r * 0.7, func(k): return fade(k, 0.1, 0.1) * 0.7)
	wisps(c, 26, STACK, BLOW - 0.6, SOUL, spot, 1.2, 3.0)
	hit(c, BLOW, SOUL, spot + Vector3.UP, r * 0.9)
	cue(c, BLOW, func(): world.explosion(at(c, spot + Vector3.UP), r * 0.7, SOUL.main, FxBurst.DOME))
	shine(c, spot + Vector3.UP, r * 1.6, SOUL.main, func(age): return 1.2 * minf(age / STACK, 1.0) if age < BLOW else 2.6 * maxf(0.0, 1.0 - (age - BLOW) / 0.6))


func phantom_archers(c: Cast, r: float) -> void:
	const ARCHERS := 4
	const RISE := 0.4
	const FLIGHT := 0.3
	const LIFE := 1.9
	var reach := r * 1.7
	for i in ARCHERS:
		var x := (i - (ARCHERS - 1) * 0.5) * r * 0.42
		var feet := Vector3(x, 0.0, 0.3)
		var start := i * 0.07
		mark(c, start, LIFE - start, RETICLE, SPIRIT, feet, func(_k): return 0.55, func(k): return fade(k, 0.05, 0.2), {count = 6.0, spin = 3.0, gain = 1.2})
		ghost(c, start, LIFE - start, SPIRIT if i % 2 == 0 else SOUL, func(_k): return feet, 2.0)
		var bow := feet + Vector3(0.0, 1.3, 0.4)
		# The bow: a standing arc of light, drawn and loosed three times.
		crescent(c, start + RISE * 0.5, LIFE - start - RISE * 0.5 - 0.2, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), bow + Vector3.FORWARD * 0.5), 0.9, 130.0, SPIRIT, 0.12, 0.05, 1.5)
		for shot in 3:
			var when_t := start + RISE + shot * 0.36
			var to := Vector3(x * 1.3 + rand(-0.4, 0.4), 1.0, reach * rand(0.85, 1.0))
			var at_fn := func(k): return bow.lerp(to, k)
			glyph(c, when_t, FLIGHT, SHAFT, PEARL, at_fn, func(_k): return 1.5, func(_k): return 1.0, {up = func(_k): return to - bow, gain = 1.9, slim = 0.5})
			trail(c, when_t, FLIGHT, SPIRIT, at_fn, 0.3, {tail = 0.5, gain = 1.4})
			flare_flash(c, when_t, 0.15, STAR, SPIRIT, bow, 1.3)
			glyph_pop(c, when_t + FLIGHT, 0.3, GLINT, SPIRIT, to, 1.4, 1.7)
			disc(c, when_t + FLIGHT, 0.3, SHOCK, SPIRIT, FxKit.flat(to), func(k): return 0.9 * out(k), func(k): return 1.0 - k, {band = 0.1})
			spray(c, when_t + FLIGHT, SPIRIT, to, 4, 2.5, {up = 2.0, life = 0.35})
	wisps(c, 14, 0.0, LIFE - 0.8, SPIRIT, Vector3(0.0, 0.0, 0.3), r * 0.7)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, SPIRIT.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.2))


func spirit_pack(c: Cast, r: float) -> void:
	const RUN := 0.75
	var reach := r * 1.7
	for i in 4:
		var x := (i - 1.5) * r * 0.36
		var start: float = (i % 2) * 0.1 + rand(0.0, 0.05)
		var weave: float = rand(0.4, 0.8) * (1.0 if i % 2 == 0 else -1.0)
		var mine := float(i)
		# A low, long shape bounding forward: the body streams back from the head.
		var at_fn := func(k): return Vector3(x + weave * sin(k * 7.0 + mine), 0.55 + 0.3 * absf(sin(k * 14.0 + mine)), 0.4 + (reach - 0.4) * k)
		glyph(c, start, RUN, WRAITH, SPIRIT if i % 2 == 0 else SOUL, func(k): return at_fn.call(k) - heading(at_fn, k, 0.7), func(_k): return 2.2, func(k): return fade(k, 0.1, 0.08), {up = func(k): return heading(at_fn, k, 1.0), gain = 1.8, slim = 0.5})
		flare(c, start, RUN, MOTE, SPIRIT, at_fn, func(_k): return 1.0, func(k): return fade(k, 0.1, 0.1) * 0.6)
		trail(c, start, RUN, SPIRIT, at_fn, 0.7, {tail = 0.3, gain = 1.2})
		for j in 5:
			var k0 := (j + 0.5) / 5.0
			mark(c, start + k0 * RUN, 0.5, RIPPLES, SPIRIT, FxKit.flat(at_fn.call(k0)), func(k): return 0.2 + 0.5 * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0})
		var end: Vector3 = at_fn.call(1.0)
		glyph_pop(c, start + RUN - 0.05, 0.4, CLAW, SPIRIT, end + Vector3.UP * 0.5, 2.0, 1.9)
		hit(c, start + RUN, SPIRIT, end, 0.8)
	wisps(c, 14, 0.0, RUN, SPIRIT, Vector3(0.0, 0.0, reach * 0.5), r * 0.8)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, SPIRIT.main, func(age): return 1.0 + 1.2 * bump(age, RUN, 0.5))


func dark_crown(c: Cast, r: float) -> void:
	const LIFE := 3.2
	var reach := r * 0.45
	mark(c, 0.0, LIFE, LINKS, SHADOW, Vector3.ZERO, func(_k): return reach * 1.5, func(k): return fade(k, 0.05, 0.15), {count = 7.0, spin = 2.0, gain = 1.3})
	disc(c, 0.0, LIFE, SWIRL, VOID, Vector3.ZERO, func(_k): return reach * 1.6, func(k): return fade(k, 0.08, 0.15) * 0.7, {spin = -4.0})
	crown(c, 0.0, LIFE, AMETHYST, func(k): return Vector3.UP * (2.25 + 1.5 * pow(maxf(0.0, 1.0 - k * LIFE / 0.5), 2.0) + 0.06 * sin(k * LIFE * 4.0)))
	column(c, 0.0, LIFE, FIRE, SHADOW, Vector3.ZERO, func(_k): return Vector2(0.7, 2.3), func(k): return fade(k, 0.08, 0.15) * 0.6, {gain = 1.3, speed = 2.0})
	for i in 3:
		var phase := i * TAU / 3.0
		var at_fn := func(k): return around(phase - k * LIFE * 2.0) * reach + Vector3.UP * (1.2 + 0.3 * sin(k * LIFE * 3.0 + phase))
		glyph(c, 0.3, LIFE - 0.3, SKULL, SHADOW, at_fn, func(_k): return 0.6, func(k): return fade(k, 0.08, 0.1), {gain = 1.7})
		trail(c, 0.3, LIFE - 0.3, SHADOW, at_fn, 0.3, {tail = 0.08, gain = 1.2})
	disc(c, 0.5, 0.5, SHOCK, AMETHYST, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	twinkle(c, 24, 0.5, LIFE - 0.4, AMETHYST, func(): return Vector3.UP * 2.5 + Vector3(rand(-0.8, 0.8), rand(-0.4, 0.8), rand(-0.3, 0.3)), 0.5)
	wisps(c, 16, 0.0, LIFE - 0.9, SHADOW, Vector3.ZERO, reach * 1.2, 2.0)
	shine(c, Vector3.UP, r, AMETHYST.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.15))


func nightmare_eyes(c: Cast, r: float) -> void:
	const LIFE := 2.6
	const BLOW := 2.1
	var heart := Vector3(0.0, 1.0, r * 0.1)
	var ground: Vector3 = FxKit.flat(heart)
	disc(c, 0.0, LIFE, SWIRL, VOID, ground, func(_k): return r, func(k): return fade(k, 0.08, 0.15), {spin = 2.0, gain = 1.2})
	mark(c, 0.0, LIFE, MAZE, HEX, ground, func(_k): return r, func(k): return fade(k, 0.05, 0.2) * 0.9, {spin = 3.0, gain = 1.2})
	cue(c, 0.2, func(): world.patch(at(c, ground), r * 0.9, LIFE - 0.2, SHADOW.main, FxGround.MIASMA))
	for i in 12:
		var at_pos: Vector3 = ground + around(i * 2.4) * r * rand(0.45, 0.95) + Vector3.UP * rand(0.8, 2.6)
		var start: float = rand(0.1, 1.2)
		var size: float = rand(0.9, 1.6)
		var life := BLOW - start + 0.1
		# Each opens, blinks once, and fixes on the middle.
		glyph(c, start, life, EYE, AMETHYST if i % 3 == 0 else HEX, func(_k): return at_pos, func(k): return size * overshoot(minf(k * life / 0.2, 1.0)), func(k): return fade(k, 0.02, 0.05) * (0.1 if absf(k - 0.45) < 0.04 else 1.0), {gain = 1.9})
		line(c, start + 0.5 * life, 0.5 * life, HEX, func(_k): return (at_pos + heart) * 0.5, func(_k): return heart - at_pos, 0.03, func(k): return fade(k, 0.2, 0.05) * 0.8)
		line(c, BLOW, 0.2, PEARL, func(_k): return (at_pos + heart) * 0.5, func(_k): return heart - at_pos, 0.1, func(k): return 1.0 - k)
	globe(c, "void", 0, 0.6, BLOW - 0.6, VOID, func(_k): return heart, func(k): return 0.2 + 0.5 * k, func(_k): return 1.0)
	hit(c, BLOW, HEX, heart, r * 0.9)
	cue(c, BLOW, func(): world.explosion(at(c, heart), r * 0.6, HEX.main, FxBurst.DOME))
	wisps(c, 20, 0.0, LIFE - 0.9, SHADOW, ground, r * 0.9)
	shine(c, heart, r * 1.5, HEX.main, func(age): return 0.7 if age < BLOW else 2.2 * maxf(0.0, 1.0 - (age - BLOW) / 0.5))


func bone_whorl(c: Cast, r: float) -> void:
	const LIFE := 2.4
	mark(c, 0.0, LIFE, WHORL, BONE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.2), {count = 7.0, spin = 10.0, gain = 1.5})
	mark(c, 0.0, LIFE, DEATHMARK, BONE, Vector3.ZERO, func(_k): return r * 0.35, func(k): return fade(k, 0.04, 0.2), {gain = 1.3})
	disc(c, 0.0, LIFE, GLOW, SOUL, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.3)
	for i in 10:
		var phase := i * TAU / 10.0
		var start := i * 0.12
		const RIDE := 1.1
		# Skulls ride the spiral out from the middle.
		var at_fn := func(k): return around(phase + k * 6.5) * r * (0.1 + 0.9 * k) + Vector3.UP * (0.6 + 0.3 * sin(k * 9.0))
		flying_skull(c, start, RIDE, BONE if i % 2 == 0 else SOUL, at_fn, 0.7, 0.2)
		var end: Vector3 = at_fn.call(1.0)
		glyph_pop(c, start + RIDE, 0.3, GLINT, BONE, end, 1.3, 1.7)
		spray(c, start + RIDE, BONE, end, 5, 3.0, {up = 3.0, life = 0.4, width = 0.08})
	for _i in 40:
		var phase: float = rand(0.0, TAU)
		var at_fn := func(k): return around(phase + k * 5.0) * r * (0.1 + 0.9 * k) + Vector3.UP * 0.15
		line(c, rand(0.0, LIFE - 0.7), 0.7, BONE, at_fn, func(k): return heading(at_fn, k, 0.5), 0.07, func(k): return fade(k, 0.2, 0.3))
	disc(c, 0.0, 0.45, SHOCK, BONE, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	shine(c, Vector3.UP, r * 1.4, BONE.main, func(age): return 1.0 * fade(age / LIFE, 0.06, 0.2))


func death_knell(c: Cast, r: float) -> void:
	const TOLL := 0.6
	const TOLLS := 3
	var bell := Vector3(0.0, 3.0, 0.0)
	var last := (TOLLS - 1) * TOLL + 0.15
	mark(c, 0.0, last + 1.0, DIAL, DOOM, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {spin = 1.0, gain = 1.3})
	glyph(c, 0.0, last + 0.6, NOTE, DOOM, func(k): return bell + Vector3(0.25 * sin(k * (last + 0.6) / TOLL * TAU), 0.0, 0.0), func(k): return 2.0 * overshoot(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.03, 0.2),
		{up = func(k): return Vector3(0.3 * sin(k * (last + 0.6) / TOLL * TAU), 1.0, 0.0), gain = 1.9})
	for i in TOLLS:
		var when_t := 0.15 + i * TOLL
		var big := i == TOLLS - 1
		disc(c, when_t, 0.7, SHOCK, DOOM, Vector3.ZERO, func(k): return r * (1.6 if big else 1.1) * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.6 if big else 1.2})
		mark(c, when_t, 0.8, RIPPLES, SOUL, Vector3.ZERO, func(k): return r * (0.3 + 0.9 * k), func(k): return (1.0 - k) * 0.9, {count = 3.0, spin = 0.0, gain = 1.3})
		glyph(c, when_t, 0.5, BUBBLE, DOOM, func(_k): return bell, func(k): return 1.0 + 5.0 * k, func(k): return (1.0 - k) * 0.8, {gain = 1.4})
		glyph_pop(c, when_t, 0.5, SKULL, SOUL, Vector3.UP * 1.3, 3.0 if big else 1.4 + 0.5 * i, 1.7 if big else 1.3)
		flare_flash(c, when_t, 0.2, STAR, DOOM, bell, 2.0)
	hit(c, last, SOUL, Vector3.UP * 0.5, r)
	mark(c, last, 0.9, DEATHMARK, SOUL, Vector3.ZERO, func(_k): return r * 0.8, func(k): return fade(k, 0.02, 0.6), {progress = func(_k): return 1.0, gain = 1.5})
	wisps(c, 24, last, last + 0.3, SOUL, Vector3.ZERO, r * 0.8, 2.4)
	shine(c, Vector3.UP, r * 1.6, DOOM.main, func(age): return 0.6 + 1.4 * bump(age, 0.15, 0.4) + 1.4 * bump(age, 0.15 + TOLL, 0.4) + 2.2 * bump(age, last, 0.6))


func shadow_puppets(c: Cast, r: float) -> void:
	const DANCE := 1.6
	const FALL := 0.2
	mark(c, 0.0, DANCE + FALL + 0.6, CHECKER, HEX, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 8.0, spin = 1.0, gain = 1.2})
	for i in 3:
		var x := (i - 1) * r * 0.55
		var z := r * (0.35 if i == 1 else 0.1)
		var start := i * 0.1
		var phase := i * 2.1
		var life := DANCE - start
		var hang := func(k): return Vector3(x + 0.35 * sin(k * life * 4.0 + phase), 2.1 + 0.3 * absf(sin(k * life * 6.0 + phase)), z)
		var tone: Tone = HEX if i == 1 else SHADOW
		glyph(c, start, life, MASK, tone, hang, func(k): return 1.5 * overshoot(minf(k * life / 0.25, 1.0)), func(k): return fade(k, 0.03, 0.02), {up = func(k): return Vector3(0.25 * sin(k * life * 4.0 + phase), 1.0, 0.0), gain = 1.9})
		# The body dangles under it; strings run up out of sight.
		glyph(c, start, life, WRAITH, tone, func(k): return hang.call(k) + Vector3.DOWN * 1.2, func(_k): return 1.6, func(k): return fade(k, 0.05, 0.02) * 0.8, {up = func(k): return Vector3(-0.2 * sin(k * life * 4.0 + phase), 1.0, 0.0), gain = 1.3, slim = 0.7})
		for side in [-0.4, 0.0, 0.4]:
			line(c, start, life, PEARL, func(k): return hang.call(k) + Vector3(side * 0.5, 3.0, 0.0), func(_k): return Vector3(side, 6.0, 0.0), 0.015, func(k): return fade(k, 0.1, 0.02) * 0.6)
		# The strings are cut: it drops and bursts.
		var top: Vector3 = hang.call(1.0)
		var land := Vector3(top.x, 0.4, top.z)
		glyph(c, DANCE, FALL, MASK, tone, func(k): return top.lerp(land, k * k), func(_k): return 1.5, func(_k): return 1.0, {gain = 1.9})
		glyph_pop(c, DANCE - 0.05, 0.25, GLINT, PEARL, top + Vector3.UP * 0.9, 1.4, 1.7)
		hit(c, DANCE + FALL, tone, land, 0.9)
		wisps(c, 5, DANCE + FALL, DANCE + FALL + 0.1, tone, FxKit.flat(land), 0.5, 1.6)
	shine(c, Vector3.UP, r * 1.4, HEX.main, func(age): return 0.8 + 1.4 * bump(age, DANCE + FALL, 0.5))


func lich_form(c: Cast, r: float) -> void:
	const LIFE := 3.4
	var reach := r * 0.45
	mark(c, 0.0, LIFE, DEATHMARK, DOOM, Vector3.ZERO, func(_k): return reach * 1.4, func(k): return fade(k, 0.05, 0.15), {gain = 1.3})
	mark(c, 0.0, LIFE, LINKS, SOUL, Vector3.ZERO, func(_k): return reach * 2.0, func(k): return fade(k, 0.05, 0.15) * 0.8, {count = 8.0, spin = -2.0})
	glyph(c, 0.0, LIFE, WRAITH, DOOM, func(_k): return Vector3(0.0, 1.9, -0.5), func(k): return 4.2 * out(minf(k * LIFE / 0.4, 1.0)) * (1.0 + 0.03 * sin(k * LIFE * 5.0)), func(k): return fade(k, 0.04, 0.12) * 0.8, {gain = 1.5, slim = 0.8})
	column(c, 0.0, LIFE, FIRE, DOOM, Vector3.ZERO, func(_k): return Vector2(0.75, 2.6), func(k): return fade(k, 0.06, 0.12) * 0.7, {gain = 1.4, speed = 2.2})
	glyph(c, 0.2, LIFE - 0.2, SKULL, SOUL, func(k): return Vector3.UP * (2.75 + 0.06 * sin(k * LIFE * 4.0)), func(k): return 0.95 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.04, 0.12), {gain = 1.7})
	crown(c, 0.35, LIFE - 0.35, GOLD, func(k): return Vector3.UP * (3.3 + 0.06 * sin(k * LIFE * 4.0)), 0.34)
	# Phylacteries: three gems circling, each tied to the lich by a thread.
	for i in 3:
		var phase := i * TAU / 3.0
		var at_fn := func(k): return around(phase + k * LIFE * 1.8) * reach * 1.3 + Vector3.UP * (1.3 + 0.3 * sin(k * LIFE * 2.6 + phase))
		glyph(c, 0.3, LIFE - 0.3, GEM, SOUL, at_fn, func(_k): return 0.8, func(k): return fade(k, 0.08, 0.1), {gain = 1.8})
		tube(c, 0.4, LIFE - 0.4, BEAM, SOUL, func(k): return [at_fn.call(k), Vector3.UP * 1.4], func(_k): return 0.03, func(k): return fade(k, 0.1, 0.15) * 0.8, {speed = 3.0, gain = 1.4})
	var t := 0.2
	while t < LIFE - 0.5:
		disc(c, t, 0.6, SHOCK, DOOM, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1})
		t += 0.7
	wisps(c, 24, 0.0, LIFE - 0.9, SOUL, Vector3.ZERO, reach * 1.4, 2.4)
	shine(c, Vector3.UP, r * 1.2, DOOM.main, func(age): return (1.1 + 0.2 * sin(age * 9.0)) * fade(age / LIFE, 0.06, 0.12))


# ---- Blessings.

func crown_of_victory(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var reach := r * 0.42
	mark(c, 0.0, LIFE, SUNBURST, GOLD, Vector3.ZERO, func(_k): return reach * 1.5, func(k): return fade(k, 0.05, 0.15), {count = 12.0, spin = 2.0, gain = 1.3})
	var high := func(k): return 2.5 + 2.5 * pow(maxf(0.0, 1.0 - k * LIFE / 0.6), 2.0) + 0.05 * sin(k * LIFE * 4.0)
	crown(c, 0.0, LIFE, GOLD, func(k): return Vector3.UP * (high.call(k) - 0.3), 0.5, 2.0)
	mark_placed(c, 0.5, LIFE - 0.5, RAYS, GOLD, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 1.8), Vector3(0.0, high.call(k), -0.05)), func(k): return fade(k, 0.1, 0.2) * 0.7, {progress = func(k): return out(minf(k * 4.0, 1.0)), count = 16.0, spin = 2.0, gain = 1.3})
	column(c, 0.0, LIFE, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(reach * 0.8, 7.0), func(k): return fade(k, 0.08, 0.2) * 0.5, {gain = 1.3, speed = -1.5})
	flare_flash(c, 0.55, 0.35, STAR, GOLD, Vector3.UP * 2.5, 3.6)
	disc(c, 0.55, 0.5, SHOCK, GOLD, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.4})
	drift(c, 22, 0.5, LIFE - 1.2, 1.1, STARLET, [GOLD, PEARL], func(): return within(Vector3.ZERO, reach * 1.3, 0.2, 0.6), func(): return Vector3.UP * rand(1.2, 2.2), 0.4, {sway = 0.2, gain = 1.8})
	twinkle(c, 24, 0.5, LIFE - 0.4, PEARL, func(): return Vector3.UP * 2.5 + Vector3(rand(-0.9, 0.9), rand(-0.4, 0.8), rand(-0.3, 0.3)), 0.5)
	shine(c, Vector3.UP * 1.5, r, GOLD.main, func(age): return 1.1 * fade(age / LIFE, 0.06, 0.15))


func battle_hymn(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var reach := r * 0.5
	mark(c, 0.0, LIFE, RIPPLES, GOLD, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.08, 0.2) * 0.8, {count = 4.0, spin = 1.2, gain = 1.2})
	mark(c, 0.0, LIFE, FILIGREE, RAGE, Vector3.ZERO, func(_k): return reach * 1.2, func(k): return fade(k, 0.05, 0.15), {count = 8.0, spin = 3.0, gain = 1.2})
	# Notes wind up round the singer on a stave of five lines.
	for row in 5:
		var lift := row * 0.14
		var path := func(s): return around(s * 11.0) * reach * 1.05 + Vector3.UP * (0.3 + lift + 2.2 * s)
		ribbon(c, 0.0, LIFE, 0, GOLD, path, func(k): return [maxf(0.0, k - 0.3), k], 0.035, func(k): return fade(k, 0.03, 0.12) * 0.8, 1.4)
	for i in 20:
		var s0: float = rand(0.0, 0.25)
		var start := i * (LIFE - 0.9) / 20.0
		var lift: float = rand(0.0, 0.56)
		var size: float = rand(0.5, 0.75)
		var at_fn := func(k): return around((start / LIFE + k * 0.3 - s0 * 0.2) * 11.0) * reach * 1.05 + Vector3.UP * (0.3 + lift + 2.2 * (start / LIFE + k * 0.3))
		glyph(c, start, 0.9, NOTE, RAGE if i % 3 == 0 else (GOLD if i % 3 == 1 else PEARL), at_fn, func(_k): return size, func(k): return fade(k, 0.15, 0.3), {gain = 1.9})
	var t := 0.0
	while t < LIFE - 0.4:
		disc(c, t, 0.5, SHOCK, GOLD if int(t / 0.5) % 2 == 0 else RAGE, Vector3.ZERO, func(k): return r * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1, gain = 1.2})
		disc_placed(c, t, 0.5, BAND, GOLD, func(k): return lay(Vector3.UP * (0.2 + 2.4 * k), reach * (0.8 + 0.5 * k)), func(k): return fade(k, 0.1, 0.5) * 0.6, {band = 0.1})
		t += 0.5
	shine(c, Vector3.UP, r * 1.1, GOLD.main, func(age): return (1.0 + 0.3 * sin(age * TAU * 2.0)) * fade(age / LIFE, 0.06, 0.15))


func lucky_star(c: Cast, r: float) -> void:
	const LIFE := 2.8
	var reach := r * 0.45
	mark(c, 0.0, LIFE, GALAXY, GOLD, Vector3.ZERO, func(_k): return r * 0.7, func(k): return fade(k, 0.08, 0.2), {count = 8.0, spin = 3.0, gain = 1.3})
	mark(c, 0.0, LIFE, PENTACLE, GOLD, Vector3.ZERO, func(_k): return reach, func(k): return fade(k, 0.05, 0.2), {count = 5.0, spin = 3.0, gain = 1.3})
	glyph(c, 0.0, LIFE, STARLET, GOLD, func(k): return Vector3.UP * (2.7 + 0.1 * sin(k * LIFE * 5.0)), func(k): return 1.4 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.04, 0.12),
		{up = func(k): return Vector3(sin(k * LIFE * 3.0), cos(k * LIFE * 3.0), 0.0), gain = 2.1})
	flare(c, 0.0, LIFE, MOTE, GOLD, func(_k): return Vector3.UP * 2.7, func(_k): return 2.6, func(k): return fade(k, 0.05, 0.15) * 0.5, 1.0)
	# Coins shower down from it and bounce.
	for i in 26:
		var land: Vector3 = within(Vector3.ZERO, reach * 1.6)
		var start: float = rand(0.2, LIFE - 1.2)
		var size: float = rand(0.25, 0.38)
		var from := Vector3.UP * 2.6
		var fall := func(k): return lob(from, land + Vector3.UP * 0.15, 0.55, k)
		glyph(c, start, 0.55, COIN, HONEY if i % 3 == 0 else GOLD, fall, func(_k): return size, func(k): return fade(k, 0.1, 0.0), {gain = 2.0})
		var hop := func(k): return land + Vector3.UP * (0.15 + 0.5 * sin(k * PI)) + FxKit.flat(land).normalized() * 0.3 * k
		glyph(c, start + 0.55, 0.35, COIN, GOLD, hop, func(_k): return size, func(k): return 1.0 - k * k, {gain = 1.9})
		glyph_pop(c, start + 0.55, 0.25, GLINT, PEARL, land + Vector3.UP * 0.2, 0.8, 1.6)
	twinkle(c, 24, 0.0, LIFE - 0.4, PEARL, func(): return within(Vector3.ZERO, reach * 1.4, 0.4, 3.0), 0.5)
	shine(c, Vector3.UP, r, GOLD.main, func(age): return 1.0 * fade(age / LIFE, 0.06, 0.15))


func aegis_oath(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var ward := Vector3(0.0, 1.25, 0.95)
	mark(c, 0.0, LIFE, SCALES, STEEL, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.05, 0.15), {count = 9.0, spin = 1.0, gain = 1.3})
	# A real shield held out in front, facing the way the caster does: steel, in a shell of
	# golden light that flares with every blow. It sways a little, so its shape shows.
	const FIRST := 0.6
	const EVERY := 0.45
	var held := func(t, size): return Transform3D(Basis(Vector3.UP, PI + 0.28 * sin(t * 1.5)) * Basis(Vector3.RIGHT, 0.1) * Basis.from_scale(Vector3.ONE * size * overshoot(minf(t / 0.25, 1.0))),
		ward + Vector3.UP * 0.05 * sin(t * 3.0))
	var steel_pose := func(n, k, t):
		n.transform = held.call(t, 1.75)
		n.set_instance_shader_parameter("uFade", clampf((1.0 - k) / 0.12, 0.0, 1.0))
	add(c, shield_mesh, aegis_steel, 0.0, LIFE, steel_pose)
	var glow_pose := func(n, k, t):
		n.transform = held.call(t, 1.95)
		var blow: float = 0.0 if t < FIRST or t > LIFE - 0.4 else maxf(0.0, 1.0 - fmod(t - FIRST, EVERY) / 0.25)
		n.set_instance_shader_parameter("uAlpha", fade(k, 0.03, 0.1) * 0.75)
		n.set_instance_shader_parameter("uImpact", blow)
		n.set_instance_shader_parameter("uDissolve", 0.0)
	add(c, shield_mesh, aegis_glow, 0.0, LIFE, glow_pose)
	globe(c, "energy", HEXES, 0.1, LIFE - 0.1, STEEL, func(_k): return Vector3.UP * 1.0, func(k): return 1.3 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.1) * 0.6, {gain = 1.2})
	flare_flash(c, 0.0, 0.35, STAR, GOLD, ward, 3.6)
	disc(c, 0.0, 0.5, SHOCK, STEEL, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	# Blows glancing off it.
	var t := FIRST
	while t < LIFE - 0.4:
		var at_pos := ward + Vector3(rand(-0.6, 0.6), rand(-0.6, 0.7), 0.25)
		glyph_pop(c, t, 0.3, GLINT, PEARL, at_pos, 1.5, 1.8)
		mark_placed(c, t, 0.35, RIPPLES, GOLD, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * (0.2 + 0.9 * k)), at_pos), func(k): return 1.0 - k, {count = 1.5, spin = 0.0, gain = 1.4})
		for _j in 4:
			spark(c, t, 0.3, GOLD, at_pos, FxKit.jitter(3.0) + Vector3.BACK * 3.0, GRAVITY * 0.5, 0.05, 0.04)
		t += EVERY
	shine(c, ward, r, STEEL.main, func(age): return 0.9 * fade(age / LIFE, 0.05, 0.1))


func time_slip(c: Cast, r: float) -> void:
	const LIFE := 3.0
	var reach := r * 0.45
	mark(c, 0.0, LIFE, DIAL, CHRONO, Vector3.ZERO, func(_k): return reach * 1.6, func(k): return fade(k, 0.05, 0.15), {spin = 14.0, gain = 1.4})
	glyph(c, 0.0, LIFE, SANDGLASS, GOLD, func(k): return Vector3.UP * (2.8 + 0.08 * sin(k * LIFE * 4.0)), func(k): return 1.4 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.04, 0.12),
		{up = func(k): return Vector3(sin(floorf(k * LIFE / 1.0) * PI + smoothstep(0.0, 1.0, clampf(fmod(k * LIFE, 1.0) / 0.25, 0.0, 1.0)) * PI), cos(floorf(k * LIFE / 1.0) * PI + smoothstep(0.0, 1.0, clampf(fmod(k * LIFE, 1.0) / 0.25, 0.0, 1.0)) * PI), 0.0), gain = 2.0})
	column(c, 0.0, LIFE, SPIRAL, CHRONO, Vector3.ZERO, func(_k): return Vector2(reach, 2.5), func(k): return fade(k, 0.06, 0.15) * 0.6, {twist = 2.0, speed = 5.0, gain = 1.2})
	# Afterimages streaming off to either side: they are moving faster than they can be seen.
	for i in 8:
		var side := 1.0 if i % 2 == 0 else -1.0
		var start := 0.2 + i * 0.32
		globe(c, "energy", SHELL, start, 0.45, GOLD if i % 3 == 0 else CHRONO, func(k): return Vector3(side * 1.6 * out(k), 0.85, -0.3 * k), func(_k): return 1.0, func(k): return (1.0 - k) * 0.8, {mesh = _ghost, gain = 1.2})
	for i in 30:
		var high: float = rand(0.2, 2.2)
		var side := 1.0 if i % 2 == 0 else -1.0
		line(c, rand(0.0, LIFE - 0.3), 0.3, CHRONO if i % 2 == 0 else GOLD, func(k): return Vector3(side * (0.4 + 2.2 * k), high, 0.0), func(_k): return Vector3.RIGHT * side * 0.9, 0.04, func(k): return fade(k, 0.2, 0.4))
	twinkle(c, 18, 0.0, LIFE - 0.4, GOLD, func(): return within(Vector3.ZERO, reach * 1.3, 0.3, 3.0), 0.45)
	shine(c, Vector3.UP, r, CHRONO.main, func(age): return 0.9 * fade(age / LIFE, 0.06, 0.15))


# ======== The Lore set (was FxSkillsLore.cs) ========
# The sixth set's elements: standing stones and gems, crowns and wheels of fire, frost in
# windows and cages, gears and compasses of lightning, and water in whorls, scales and song.

var _obsidian_block: ShaderMaterial = null
var _ruby_block: ShaderMaterial = null

var obsidian_block: ShaderMaterial:
	get:
		if _obsidian_block == null:
			_obsidian_block = FxKit.crystal(Color(0.1, 0.08, 0.16), Color(0.75, 0.45, 1.0), 0.9, 0.1)
		return _obsidian_block

var ruby_block: ShaderMaterial:
	get:
		if _ruby_block == null:
			_ruby_block = FxKit.crystal(Color(0.85, 0.08, 0.15), Color(1.0, 0.7, 0.7), 0.8, 0.25)
		return _ruby_block

func lore(skill: int, c: Cast, r: float, span: float) -> void:
	match skill:
		FxSkill.STONE_CIRCLE: stone_circle(c, r)
		FxSkill.STONE_MAZE: stone_maze(c, r)
		FxSkill.SAND_CLOCK: sand_clock(c, r)
		FxSkill.RUBY_RAIN: ruby_rain(c, r)
		FxSkill.EMERALD_SPIRE: emerald_spire(c, r)
		FxSkill.QUICKSAND: quicksand(c, r)
		FxSkill.OBSIDIAN_SHARDS: obsidian_shards(c, r)
		FxSkill.FLAME_CROWN: flame_crown(c, r)
		FxSkill.EMBER_GARDEN: ember_garden(c, r)
		FxSkill.PHOENIX_FEATHERS: phoenix_feathers(c, r)
		FxSkill.SEARING_BRAND: searing_brand(c, r)
		FxSkill.MOLTEN_CHAINS: molten_chains(c, r)
		FxSkill.PYRE_STAR: pyre_star(c, r)
		FxSkill.FLAME_MASK: flame_mask(c, r)
		FxSkill.SUN_WHEEL: sun_wheel(c, r)
		FxSkill.ICE_CROWN: ice_crown(c, r)
		FxSkill.FROZEN_ROSE: frozen_rose(c, r)
		FxSkill.SNOW_OWL_DIVE: snow_owl_dive(c, r)
		FxSkill.FROST_BARS: frost_bars(c, r)
		FxSkill.FROST_COMPASS: frost_compass(c, r)
		FxSkill.CRYSTAL_RAIN: crystal_rain(c, r)
		FxSkill.AVALANCHE: avalanche(c, r)
		FxSkill.FROST_WINDOW: frost_window(c, r)
		FxSkill.GEAR_STORM: gear_storm(c, r)
		FxSkill.STORM_COMPASS: storm_compass(c, r)
		FxSkill.VOLT_CHAINS: volt_chains(c, r)
		FxSkill.SKY_ARROWS: sky_arrows(c, r)
		FxSkill.TESLA_GATE: tesla_gate(c, r)
		FxSkill.CYCLONE_WHORL: cyclone_whorl(c, r)
		FxSkill.SHOCK_TILES: shock_tiles(c, r)
		FxSkill.SCALE_SHIELD: scale_shield(c, r)
		FxSkill.TIDAL_WHORL: tidal_whorl(c, r)
		FxSkill.SILVER_SHOAL: silver_shoal(c, r)
		FxSkill.RAINBOW_MIST: rainbow_mist(c, r)
		FxSkill.SONG_OF_THE_DEEP: song_of_the_deep(c, r)
		FxSkill.TEAR_DROP: tear_drop(c, r)
		FxSkill.WATER_MIRROR: water_mirror(c, r)
		FxSkill.RIPTIDE: riptide(c, r)
		_: fable(skill, c, r, span)

var _menhirs = null
var _blocks = null

var menhirs: Array:
	get:
		if _menhirs == null:
			_menhirs = []
			for i in range(4):
				_menhirs.append(FxProps.menhir(i))
		return _menhirs

var blocks: Array:
	get:
		if _blocks == null:
			_blocks = []
			for i in range(4):
				_blocks.append(FxProps.block(i))
		return _blocks

## A stone (a unit tall, its foot at 0) thrust up out of the ground at [param foot]
## and sinking back at the end; [param shape] turns and sizes it.
func raise(c: Cast, start: float, life: float, mesh: Mesh, foot: Vector3, shape: Basis) -> void:
	var tall: float = shape.y.length()
	var place := func(k: float) -> Transform3D:
		var t: float = k * life
		var up: float = out(minf(t / 0.14, 1.0)) - clampf((t - (life - 0.4)) / 0.4, 0.0, 1.0)
		return Transform3D(shape, foot + Vector3.UP * tall * 1.15 * (up - 1.0))
	prop(c, start, life, mesh, _stone, place)

# ---- Earth.

func stone_circle(c: Cast, r: float) -> void:
	const STONES = 8
	const RISE = 0.3
	const STAND1 = 2.4
	mark(c, 0.0, RISE + STAND1, COMPASS, DUST, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.2), {spin = 1.0, gain = 1.3})
	disc(c, 0.0, RISE + STAND1, GLOW, GOLD, Vector3.ZERO, func(_k): return r * 0.5, func(k): return fade(k, 0.2, 0.2) * 0.5)
	for i in range(STONES):
		var angle: float = i * TAU / STONES
		var foot: Vector3 = around(angle) * r * 0.8
		var start: float = RISE + i * 0.06
		var tall: float = 2.7 if i % 2 == 0 else 2.1
		# A slab about a metre broad, its broad face turned to the middle of the ring.
		var shape: Basis = Basis(Vector3.UP, angle + rand(-0.2, 0.2)) * Basis(Vector3.RIGHT, rand(-0.06, 0.06)) * Basis.from_scale(Vector3(1.7, tall, 1.5))
		raise(c, start, STAND1 - i * 0.06, menhirs[i % menhirs.size()], foot, shape)
		disc(c, start, 0.4, SHOCK, DUST, foot, func(k): return 1.2 * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.2})
		disc(c, start, 1.2, CRACKS, RUBBLE, foot, func(_k): return 0.8, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
		spray(c, start, RUBBLE, foot + Vector3.UP * 0.2, 6, 3.0, {up = 6.0, life = 0.5, width = 0.1})
		# A rune lights on each stone's face.
		# (The C# lambda captured the loop's i, which reads STONES by the time it runs.)
		glyph(c, start + 0.3, STAND1 - 1.0, GLINT, GOLD, func(_k): return foot * 0.88 + Vector3.UP * tall * 0.6, func(k): return 0.8 + 0.2 * sin(k * 20.0 + STONES), func(k): return fade(k, 0.1, 0.2), {gain = 1.7})
	column(c, RISE + 0.6, STAND1 - 1.2, LIGHT, GOLD, Vector3.ZERO, func(_k): return Vector2(r * 0.25, 7.0), func(k): return fade(k, 0.15, 0.3) * 0.6, {gain = 1.3, speed = -1.5})
	drift(c, 16, RISE, RISE + 0.5, 1.0, PUFF, [DUST], func(): return around(rand(0.0, TAU)) * r * 0.8 + Vector3.UP * 0.3, func(): return Vector3.UP * 0.5, 1.2, {tumble = false, gain = 0.55})
	shine(c, Vector3.UP, r * 1.5, GOLD.main, func(age): return 0.9 * fade(age / (RISE + STAND1), 0.1, 0.2))

func stone_maze(c: Cast, r: float) -> void:
	const RISE = 0.4
	const STAND1 = 2.4
	mark(c, 0.0, RISE + STAND1, MAZE, DUST, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.2), {progress = func(k): return minf(k * (RISE + STAND1) / 0.6, 1.0), spin = 0.0, gain = 1.3})
	disc(c, RISE, STAND1, CRACKS, RUBBLE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.03, 0.3) * 0.7, {progress = func(k): return k * 0.6})
	# Dry-stone walls thrown up along the rings, block by block, leaving gaps to walk through.
	for ring in range(3):
		var far: float = r * (0.38 + 0.27 * ring)
		var count: int = 5 + ring * 3
		var skip: int = int(randi() % count)
		for i in range(count):
			if i == skip or i == (skip + count / 2) % count:
				continue
			var a0: float = i * TAU / count
			var a1: float = (i + 0.94) * TAU / count
			var tall: float = 1.05 + 0.2 * ring
			const PARTS = 2
			for part in range(PARTS):
				var p0: Vector3 = around(lerpf(a0, a1, part / float(PARTS))) * far
				var p1: Vector3 = around(lerpf(a0, a1, (part + 1.0) / PARTS)) * far
				var run: Vector3 = p1 - p0
				var x: Vector3 = run.normalized()
				var start: float = RISE + ring * 0.12 + i * 0.02 + part * 0.03
				# A block is 0.7 long and 0.32 through.
				var shape := Basis(x * run.length() / 0.7 * 1.06, Vector3.UP * tall * rand(0.8, 1.15), x.cross(Vector3.UP) * rand(1.1, 1.4))
				raise(c, start, RISE + STAND1 - start, blocks[(i + part + ring) % blocks.size()], (p0 + p1) * 0.5, shape)
				spray(c, start, RUBBLE, (p0 + p1) * 0.5 + Vector3.UP * 0.1, 3, 2.0, {up = 4.0, life = 0.4, width = 0.09})
			var mid: Vector3 = around((a0 + a1) * 0.5) * far
			glyph(c, RISE + ring * 0.12 + i * 0.02, 0.9, PUFF, DUST if i % 2 == 0 else SMOKE, func(k): return mid + Vector3.UP * (0.3 + 0.5 * k), func(k): return 1.1 + 0.6 * k, func(k): return fade(k, 0.15, 0.5) * 0.6, {gain = 0.7})
		disc(c, RISE + ring * 0.12, 0.4, SHOCK, DUST, Vector3.ZERO, func(k): return far * 1.2 * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.08})
	# A light wanders the paths.
	var light := func(k: float) -> Vector3: return around(k * 9.0) * r * (0.2 + 0.6 * (0.5 + 0.5 * sin(k * 5.0))) + Vector3.UP * 0.5
	flare(c, RISE, STAND1, STAR, GOLD, light, func(_k): return 0.9, func(k): return fade(k, 0.05, 0.15))
	trail(c, RISE, STAND1, GOLD, light, 0.2, {tail = 0.1, gain = 1.4})
	shine(c, Vector3.UP, r * 1.4, DUST.main, func(age): return 0.8 * fade(age / (RISE + STAND1), 0.1, 0.2))

func sand_clock(c: Cast, r: float) -> void:
	const RUN = 2.0
	const TURN = 0.4
	var glass := Vector3(0.0, 2.4, r * 0.1)
	var ground: Vector3 = FxKit.flat(glass)
	mark(c, 0.0, RUN + TURN + 0.6, WHORL, DUST, ground, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 6.0, spin = 4.0, gain = 1.3})
	mark(c, 0.0, RUN + TURN + 0.6, DIAL, GOLD, ground, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3) * 0.7, {spin = 3.0})
	glyph(c, 0.0, RUN, SANDGLASS, GOLD, func(k): return glass + Vector3.UP * 0.08 * sin(k * 9.0), func(k): return 3.2 * overshoot(minf(k * RUN / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.02), {gain = 2.0})
	# Sand runs out of it and heaps on the ground.
	line(c, 0.3, RUN - 0.3, DUST, func(_k): return (glass + Vector3.DOWN * 1.5 + ground) * 0.5, func(_k): return Vector3.DOWN * (glass.y - 1.5), 0.07, func(k): return fade(k, 0.05, 0.05) * 0.9)
	disc(c, 0.4, RUN - 0.4, GLOW, DUST, ground, func(k): return 0.3 + r * 0.5 * k, func(k): return 0.5 + 0.4 * k, {gain = 1.3})
	for i in range(40):
		spark(c, rand(0.4, RUN), rand(0.3, 0.5), DUST if i % 2 == 0 else GOLD, ground + Vector3.UP * 0.1, around(rand(0.0, TAU)) * rand(0.5, 2.0) + Vector3.UP * rand(1.0, 2.5), GRAVITY, 0.05, 0.03)
	# The last grain falls and it turns over.
	glyph(c, RUN, TURN, SANDGLASS, GOLD, func(_k): return glass, func(_k): return 3.2, func(k): return 1.0 - k * 0.5, {up = func(k): return Vector3(sin(k * PI), cos(k * PI), 0.0), gain = 2.0})
	hit(c, RUN + TURN, GOLD, ground + Vector3.UP * 0.3, r * 0.9)
	mark(c, RUN + TURN, 0.6, DIAL, GOLD, ground, func(k): return r * 0.9 * (1.0 + 0.3 * out(k)), func(k): return 1.0 - k, {progress = func(_k): return 1.0, spin = 3.0, gain = 1.6})
	disc(c, RUN + TURN, 0.6, SWIRL, DUST, ground, func(k): return r * 1.2, func(k): return (1.0 - k) * 0.8, {spin = 12.0})
	# Dust hangs over the heap as it grows, and is thrown wide when the glass turns.
	drift(c, 44, 0.4, RUN - 0.5, 1.0, PUFF, [DUST, SMOKE, DUST], func(): return within(ground, r * 0.55, 0.2, 1.0), func(): return around(rand(0.0, TAU)) * 0.8 + Vector3.UP * 0.6, 1.8, {tumble = false, gain = 1.0})
	drift(c, 20, RUN + TURN, RUN + TURN + 0.08, 0.9, PUFF, [DUST, SMOKE], func(): return within(ground, r * 0.5, 0.2, 1.0), func(): return around(rand(0.0, TAU)) * 2.0 + Vector3.UP * 0.5, 1.6, {tumble = false, gain = 0.7})
	for i in range(30):
		var way: Vector3 = around(rand(0.0, TAU))
		spark(c, RUN + TURN, rand(0.3, 0.5), DUST if i % 2 == 0 else RUBBLE, ground + Vector3.UP * 0.2, way * rand(3.0, 6.0) + Vector3.UP * rand(1.0, 3.0), GRAVITY * 0.8, 0.07, 0.04)
	twinkle(c, 20, 0.2, RUN, GOLD, func(): return glass + Vector3(rand(-0.9, 0.9), rand(-1.5, 1.5), 0.2), 0.5)
	shine(c, glass, r * 1.5, GOLD.main, func(age): return 0.8 if age < RUN + TURN else 2.2 * maxf(0.0, 1.0 - (age - RUN - TURN) / 0.5))

func ruby_rain(c: Cast, r: float) -> void:
	const RUBIES = 10
	const FALL = 0.3
	const EVERY = 0.1
	var centre := Vector3(0.0, 0.0, r * 0.15)
	mark(c, 0.0, RUBIES * EVERY + FALL + 0.7, TRIAD, CRIMSON, centre, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {spin = 1.5, gain = 1.3})
	var spots = spread(RUBIES, r * 0.8)
	for i in range(RUBIES):
		var spot: Vector3 = centre + spots[i]
		var sky: Vector3 = spot + Vector3(-1.5, 9.0, -2.0)
		var start: float = i * EVERY
		var way: Vector3 = (spot - sky).normalized()
		var place := func(k: float) -> Transform3D:
			var t: float = k * (FALL + 0.9)
			var fall: float = minf(t / FALL, 1.0)
			var sink: float = clampf((t - FALL - 0.6) / 0.3, 0.0, 1.0)
			return Transform3D(along(-way, 1.0, 1.0) * Basis.from_scale(Vector3(1.6, 2.6, 1.6) * (1.0 - sink)), sky.lerp(spot + Vector3.UP * 0.35, fall * fall))
		prop(c, start, FALL + 0.9, shard_mesh, ruby_block, place)
		line(c, start, FALL, CRIMSON, func(k): return sky.lerp(spot, k * k) - way * 1.2, func(_k): return way * 2.2, 0.1, func(_k): return 0.8)
		hit(c, start + FALL, CRIMSON, spot + Vector3.UP * 0.2, 0.7)
		glyph_at(c, start + FALL, 0.4, GEM, ROSE, spot + Vector3.UP * 0.9, 1.3, 1.8)
		disc(c, start + FALL, 0.9, CRACKS, CRIMSON, spot, func(_k): return 0.6, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	twinkle(c, 30, 0.2, RUBIES * EVERY + FALL + 0.4, ROSE, func(): return within(centre, r * 0.8, 0.2, 1.6), 0.55)
	shine(c, centre + Vector3.UP, r * 1.5, CRIMSON.main, func(age): return 1.2 * fade(age / (RUBIES * EVERY + FALL + 0.6), 0.1, 0.3))

func emerald_spire(c: Cast, r: float) -> void:
	const RISE = 0.35
	const STAND1 = 2.2
	var spot := Vector3(0.0, 0.0, r * 0.1)
	mark(c, 0.0, RISE + STAND1, COMPASS, JADE, spot, func(_k): return r * 0.85, func(k): return fade(k, 0.04, 0.2), {spin = 1.5, gain = 1.3})
	disc(c, 0.0, RISE, TELEGRAPH, JADE, spot, func(_k): return r * 0.4, func(_k): return 0.7, {progress = func(k): return k})
	crystal(c, RISE, STAND1, jade_block, spot, Vector3.UP, 4.6, 1.0)
	for i in range(6):
		var way: Vector3 = around(i * TAU / 6.0 + 0.3)
		crystal(c, RISE + 0.05 + i * 0.03, STAND1 - 0.1 - i * 0.03, jade_block, spot + way * 0.7, (Vector3.UP + way * 0.8).normalized(), rand(1.2, 1.9), 0.4)
	disc(c, RISE, 0.5, SHOCK, JADE, spot, func(k): return r * 1.3 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.4})
	disc(c, RISE, STAND1, CRACKS, JADE, spot, func(_k): return r * 0.8, func(k): return fade(k, 0.02, 0.3), {progress = func(k): return k * 0.7})
	flare(c, RISE + 0.1, STAND1 - 0.4, STAR, JADE, func(_k): return spot + Vector3.UP * 4.3, func(k): return 1.6 + 0.4 * sin(k * 30.0), func(k): return fade(k, 0.1, 0.2))
	column(c, RISE + 0.15, STAND1 - 0.5, BEAM, JADE, spot + Vector3.UP * 4.2, func(_k): return Vector2(0.08, 7.0), func(k): return fade(k, 0.1, 0.3), {speed = 4.0, gain = 1.5})
	spray(c, RISE, JADE, spot + Vector3.UP * 0.3, 30, 5.0, {up = 9.0, life = 0.7, width = 0.08})
	var t := RISE + 0.5
	while t < RISE + STAND1 - 0.5:
		disc(c, t, 0.6, SHOCK, JADE, spot, func(k): return r * out(k), func(k): return (1.0 - k) * 0.7, {band = 0.08})
		t += 0.5
	twinkle(c, 40, RISE + 0.2, RISE + STAND1 - 0.4, PEARL, func(): return spot + Vector3(rand(-0.9, 0.9), rand(0.3, 4.4), rand(0.0, 0.6)), 0.6)
	shine(c, spot + Vector3.UP * 2.0, r * 1.6, JADE.main, func(age): return 1.2 * fade(age / (RISE + STAND1), 0.12, 0.2))

func quicksand(c: Cast, r: float) -> void:
	const LIFE = 3.0
	mark(c, 0.0, LIFE, WHORL, DUST, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.15), {count = 9.0, spin = -9.0, gain = 1.5})
	disc(c, 0.0, LIFE, SWIRL, RUBBLE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.15) * 0.8, {spin = 4.0, gain = 1.2})
	disc(c, 0.0, LIFE, GLOW, DUST, Vector3.ZERO, func(_k): return r * 0.35, func(k): return fade(k, 0.08, 0.15) * 0.6)
	for i in range(6):
		disc(c, i * 0.45, 0.9, SHOCK, DUST, Vector3.ZERO, func(k): return r * (1.0 - 0.85 * out(k)), func(k): return fade(k, 0.2, 0.3) * 0.7, {band = 0.08})
	for i in range(26):
		var phase: float = rand(0.0, TAU)
		var size: float = rand(0.9, 1.5)
		glyph(c, rand(0.0, LIFE - 1.2), 1.2, PUFF, RUBBLE if i % 3 == 0 else DUST, func(k): return around(phase + k * 3.5) * r * (0.95 - 0.85 * k) + Vector3.UP * (0.3 - 0.2 * k), func(k): return size * (1.0 - 0.6 * k), func(k): return fade(k, 0.2, 0.3) * 0.7, {gain = 0.8})
	# Things going under: stones dragged round and down.
	for i in range(8):
		var phase: float = i * TAU / 8.0
		var start: float = rand(0.0, LIFE - 1.6)
		var size: float = rand(0.14, 0.26)
		prop(c, start, 1.6, boulders[i % boulders.size()], _stone, func(k): return Transform3D(Basis.from_scale(Vector3.ONE * size * (1.0 - 0.5 * k)), around(phase + k * 5.0) * r * (0.85 - 0.8 * k) + Vector3.UP * (0.15 - 0.3 * k)))
	shine(c, Vector3.UP, r * 1.2, DUST.main, func(age): return 0.5 * fade(age / LIFE, 0.08, 0.15))

func obsidian_shards(c: Cast, r: float) -> void:
	const STAND1 = 1.4
	var reach: float = r * 1.7
	for row in range(5):
		var far: float = 0.9 + (reach - 0.9) * row / 4.0
		var count: int = 1 + row
		for i in range(count):
			var angle: float = 0.0 if count == 1 else (i / (count - 1.0) - 0.5) * 0.8
			var way: Vector3 = around(angle)
			var foot: Vector3 = way * far
			var start: float = row * 0.07 + rand(0.0, 0.03)
			var tall: float = rand(1.3, 2.1) + row * 0.25
			crystal(c, start, STAND1 - start, obsidian_block, foot, (way * 0.9 + Vector3.UP).normalized(), tall, tall * 0.2)
			disc(c, start, 0.3, SHOCK, AMETHYST, foot, func(k): return 0.9 * out(k), func(k): return 1.0 - k, {band = 0.1})
			glyph_at(c, start + 0.12, 0.35, GLINT, AMETHYST, foot + (way * 0.9 + Vector3.UP).normalized() * tall * 0.9, 1.2, 1.7)
			disc(c, start, STAND1 - start, CRACKS, AMETHYST, foot, func(_k): return 0.6, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
			for j in range(3):
				spark(c, start, 0.4, AMETHYST, foot + Vector3.UP * 0.2, FxKit.jitter(2.0) + Vector3.UP * 4.0 + way * 2.0, GRAVITY, 0.06, 0.03)
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, AMETHYST.main, func(age): return 1.2 * fade(age / STAND1, 0.05, 0.4))

# ---- Fire.

func flame_crown(c: Cast, r: float) -> void:
	const LIFE = 3.0
	const TONGUES = 8
	var head: Vector3 = Vector3.UP * 2.35
	mark(c, 0.0, LIFE, SUNBURST, FLAME, Vector3.ZERO, func(_k): return r * 0.55, func(k): return fade(k, 0.05, 0.15), {count = 12.0, spin = 3.0, gain = 1.3})
	crown(c, 0.0, LIFE, FLAME, func(k): return head + Vector3.DOWN * 0.3 + Vector3.UP * 0.05 * sin(k * LIFE * 5.0), 0.5, 2.0)
	for i in range(TONGUES):
		var phase: float = i * TAU / TONGUES
		var at_fn := func(k: float) -> Vector3: return head + around(phase + k * LIFE * 1.5) * 0.52 + Vector3.UP * 0.1
		glyph(c, i * 0.04, LIFE - i * 0.04, WISP, FLAME if i % 2 == 0 else GOLD, at_fn, func(k): return 0.75 + 0.15 * sin(k * 40.0 + phase), func(k): return fade(k, 0.04, 0.12), {gain = 1.8})
	column(c, 0.0, LIFE, FIRE, FLAME, Vector3.ZERO, func(_k): return Vector2(0.6, 1.6), func(k): return fade(k, 0.08, 0.15) * 0.5, {gain = 1.3, speed = 2.0})
	for i in range(40):
		spark(c, rand(0.0, LIFE - 0.5), rand(0.4, 0.7), FLAME if i % 2 == 0 else GOLD, head + around(rand(0.0, TAU)) * 0.5, FxKit.jitter(0.8) + Vector3.UP * rand(1.5, 3.0), -2.0, 0.05, 0.04)
	var t := 0.0
	while t < LIFE - 0.5:
		disc(c, t, 0.6, SHOCK, FLAME, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return (1.0 - k) * 0.8, {band = 0.1, gain = 1.2})
		t += 0.75
	shine(c, Vector3.UP * 1.5, r * 1.2, FLAME.main, func(age): return (1.2 + 0.2 * sin(age * 15.0)) * fade(age / LIFE, 0.05, 0.12))

func ember_garden(c: Cast, r: float) -> void:
	const GROW = 0.5
	const BLOOM = 1.4
	const AFTER = 0.8
	const FLOWERS = 7
	mark(c, 0.0, BLOOM + AFTER, LOTUS, EMBER, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 7.0, spin = 1.0, gain = 1.2})
	var spots = spread(FLOWERS - 1, r * 0.75).duplicate()
	spots.append(Vector3.ZERO)
	var petals := [FLAME, GOLD, EMBER, SUN]
	for i in range(FLOWERS):
		var foot: Vector3 = spots[i]
		var start: float = i * 0.09
		var tall: float = 1.9 if i == FLOWERS - 1 else rand(1.0, 1.5)
		var head: Vector3 = foot + Vector3.UP * tall
		var tone: Tone = petals[i % petals.size()]
		var life: float = BLOOM - start
		var wide: float = 1.6 if i == FLOWERS - 1 else 1.1
		# A stem of fire climbs, and a flower of flame opens at its head.
		tube(c, start, life, FIRE, EMBER, func(k): return [foot, foot + Vector3.UP * tall * out(minf(k * life / GROW, 1.0))], func(_k): return 0.07, func(k): return fade(k, 0.0, 0.1), {speed = 2.0, gain = 1.5})
		glyph(c, start + GROW * 0.7, life - GROW * 0.7, DAISY, tone, func(_k): return head, func(k): return wide * overshoot(minf(k * 4.0, 1.0)), func(k): return fade(k, 0.03, 0.05), {gain = 1.9})
		disc(c, start, life, GLOW, EMBER, foot, func(_k): return 0.5, func(k): return fade(k, 0.1, 0.1) * 0.7)
		glyph_at(c, start + GROW * 0.7, 0.3, GLINT, GOLD, head, 1.3, 1.7)
		# Each seeds a burst of flame.
		column(c, BLOOM + i * 0.05, AFTER, FIRE, tone, foot, func(k): return Vector2(0.4, (tall + 1.2) * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.6, speed = 2.4})
		disc(c, BLOOM + i * 0.05, 0.35, SHOCK, FLAME, foot, func(k): return 1.2 * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.2})
		drift(c, 5, BLOOM, BLOOM + 0.2, 0.8, LEAFLET, [tone, GOLD], func(): return head, func(): return FxKit.jitter(1.5) + Vector3.UP * 2.0, 0.3, {gravity = 3.0, slim = 0.5})
	cue(c, BLOOM, func(): world.patch(at(c, Vector3.ZERO), r * 0.8, 2.0, fire_color(), FxGround.FIRE))
	shine(c, Vector3.UP, r * 1.5, FLAME.main, func(age): return 0.9 * minf(age / GROW, 1.0) if age < BLOOM else 2.2 * maxf(0.0, 1.0 - (age - BLOOM) / AFTER))

func phoenix_feathers(c: Cast, r: float) -> void:
	const FEATHERS = 9
	const FLIGHT = 0.42
	var reach: float = r * 1.6
	var hand := Vector3(0.0, 1.3, 0.4)
	flare(c, 0.0, 0.3, STAR, FLAME, hand, 2.6)
	mark_placed(c, 0.0, 0.6, WINGS, FLAME, func(k): return Transform3D(stand(Vector3.BACK) * Basis.from_scale(Vector3.ONE * 2.2), hand + Vector3(0.0, 0.6, -0.3)), func(k): return 1.0 - k, {progress = func(k): return out(minf(k * 3.0, 1.0)), count = 8.0, gain = 1.6})
	for i in range(FEATHERS):
		var angle: float = (i - (FEATHERS - 1) * 0.5) * 0.15
		var to: Vector3 = around(angle) * reach + Vector3.UP * 0.8
		var start: float = absf(i - (FEATHERS - 1) * 0.5) * 0.02
		var way: Vector3 = (to - hand).normalized()
		var at_fn := func(k: float) -> Vector3: return hand.lerp(to, k) + Vector3.UP * 0.5 * sin(k * PI)
		glyph(c, start, FLIGHT, PLUME, FLAME if i % 2 == 0 else GOLD, at_fn, func(_k): return 1.6, func(k): return fade(k, 0.05, 0.05), {up = func(k): return heading(at_fn, k, 1.0), gain = 1.9, slim = 0.38})
		trail(c, start, FLIGHT, FLAME, at_fn, 0.4, {tail = 0.4, style = 1, gain = 1.5})
		var ground: Vector3 = FxKit.flat(to)
		column(c, start + FLIGHT, 0.7, FIRE, FLAME, ground, func(k): return Vector2(0.3, 2.0 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.5, speed = 2.4})
		glyph_at(c, start + FLIGHT, 0.3, GLINT, GOLD, to, 1.4, 1.7)
		disc(c, start + FLIGHT, 0.3, SHOCK, FLAME, ground, func(k): return 0.9 * out(k), func(k): return 1.0 - k, {band = 0.1})
		cue(c, start + FLIGHT, func(): world.patch(at(c, ground), 0.7, 1.4, fire_color(), FxGround.FIRE))
	drift(c, 16, 0.1, FLIGHT, 1.0, PLUME, [FLAME, GOLD, EMBER], func(): return around(rand(-0.6, 0.6)) * reach * rand(0.3, 0.9) + Vector3.UP * rand(0.8, 1.8), func(): return Vector3(0.0, -0.9, 0.0), 0.45, {slim = 0.42, gain = 1.6})
	shine(c, Vector3(0.0, 1.0, reach * 0.6), reach, FLAME.main, func(age): return 1.6 * fade(age / (FLIGHT + 0.7), 0.05, 0.4))

func searing_brand(c: Cast, r: float) -> void:
	const DRAW = 0.9
	const AFTER = 1.0
	var spot := Vector3(0.0, 0.0, r * 0.15)
	var corners: Array[Vector3] = []
	for i in range(3):
		corners.append(spot + around(i * TAU / 3.0) * r * 0.78 + Vector3.UP * 0.08)
	mark(c, 0.0, DRAW + AFTER, TRIAD, EMBER, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.03, 0.3), {progress = func(k): return minf(k * (DRAW + AFTER) / DRAW, 1.0), spin = 0.0, gain = 1.6})
	disc(c, 0.0, DRAW, GLOW, EMBER, spot, func(_k): return r * 0.8, func(k): return 0.2 + 0.5 * k)
	# A point of white heat traces the triangle, leaving it burning.
	for i in range(3):
		var a: Vector3 = corners[i]
		var b: Vector3 = corners[(i + 1) % 3]
		var start: float = i * DRAW / 3.0
		var life: float = DRAW + AFTER - start
		tube(c, start, life, FIRE, FLAME, func(k): return [a, a.lerp(b, minf(k * life / (DRAW / 3.0), 1.0))], func(_k): return 0.14, func(k): return fade(k, 0.0, 0.25), {speed = 2.0, gain = 1.7})
		flare(c, start, DRAW / 3.0, STAR, GOLD, func(k): return a.lerp(b, k), func(_k): return 1.3, func(_k): return 1.0)
		for j in range(8):
			var s: float = rand(0.0, 1.0)
			spark(c, start + s * DRAW / 3.0, rand(0.3, 0.5), FLAME, a.lerp(b, s), FxKit.jitter(1.5) + Vector3.UP * 3.0, GRAVITY, 0.05, 0.03)
		column(c, DRAW + i * 0.05, AFTER, FIRE, FLAME, FxKit.flat(a), func(k): return Vector2(0.45, 3.6 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.7, speed = 2.4})
	cue(c, DRAW, func(): world.explosion(at(c, spot + Vector3.UP * 0.4), r * 0.6, fire_color(), FxBurst.FIRE))
	cue(c, DRAW, func(): world.patch(at(c, spot), r * 0.7, 2.4, fire_color(), FxGround.INFERNO))
	hit(c, DRAW, FLAME, spot + Vector3.UP * 0.3, r * 0.9)
	shine(c, spot + Vector3.UP, r * 1.6, FLAME.main, func(age): return 0.4 + 0.8 * age / DRAW if age < DRAW else 2.6 * maxf(0.0, 1.0 - (age - DRAW) / AFTER))

func molten_chains(c: Cast, r: float) -> void:
	const LASH = 0.35
	const HOLD = 1.8
	const LIFE = LASH + HOLD
	var heart := Vector3(0.0, 1.3, r * 0.15)
	var ground: Vector3 = FxKit.flat(heart)
	mark(c, 0.0, LIFE + 0.4, LINKS, MAGMA, ground, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 8.0, spin = 2.0, gain = 1.5})
	disc(c, 0.0, LIFE, CRACKS, MAGMA, ground, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {progress = func(k): return k * 0.6})
	for i in range(4):
		var anchor: Vector3 = ground + around(i * TAU / 4.0 + 0.785) * r * 0.8
		var start: float = i * 0.05
		var life: float = LIFE - start
		var taut := func(k: float) -> float: return out(minf(k * life / LASH, 1.0))
		tube(c, start, life, SPIRAL, MAGMA, func(k): return [anchor, anchor.lerp(heart, taut.call(k))], func(k): return 0.1 + 0.015 * sin(k * 50.0), func(k): return fade(k, 0.0, 0.1), {twist = 9.0, speed = 0.6, gain = 1.8})
		tube(c, start, life, BEAM, FLAME, func(k): return [anchor, anchor.lerp(heart, taut.call(k))], func(_k): return 0.035, func(k): return fade(k, 0.0, 0.1), {speed = 3.0, gain = 1.5})
		column(c, start, 0.6, FIRE, MAGMA, anchor, func(k): return Vector2(0.35, 2.0 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k, {gain = 1.5, speed = 2.4})
		disc(c, start, life, GLOW, MAGMA, anchor, func(_k): return 0.7, func(k): return fade(k, 0.05, 0.15) * 0.8)
		for j in range(10):
			var s: float = rand(0.1, 0.9)
			spark(c, start + rand(LASH, life), 0.5, FLAME, anchor.lerp(heart, s), Vector3(rand(-0.5, 0.5), 0.0, rand(-0.5, 0.5)), GRAVITY, 0.05, 0.03)
	globe(c, "energy", SHELL, LASH, HOLD, MAGMA, func(_k): return heart, func(k): return 0.9 + 0.08 * sin(k * HOLD * 14.0), func(k): return fade(k, 0.05, 0.05) * 0.8, {gain = 1.4})
	flare(c, LASH, 0.3, STAR, FLAME, heart, 3.0)
	disc(c, LASH, 0.4, SHOCK, FLAME, ground, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	hit(c, LIFE, FLAME, heart, r * 0.7)
	cue(c, LIFE, func(): world.explosion(at(c, heart), r * 0.5, fire_color(), FxBurst.FIRE))
	shine(c, heart, r * 1.4, FLAME.main, func(age): return 1.0 if age < LIFE else 2.2 * maxf(0.0, 1.0 - (age - LIFE) / 0.5))

func pyre_star(c: Cast, r: float) -> void:
	const EACH = 0.14
	const BLOW = 5 * EACH + 0.3
	const AFTER = 0.9
	mark(c, 0.0, BLOW + AFTER, PENTACLE, FLAME, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.03, 0.3), {progress = func(k): return minf(k * (BLOW + AFTER) / (5 * EACH), 1.0), count = 5.0, spin = 0.0, gain = 1.6})
	disc(c, 0.0, BLOW, GLOW, EMBER, Vector3.ZERO, func(_k): return r * 0.8, func(k): return 0.2 + 0.5 * k)
	for i in range(5):
		# In the order the star is drawn: every second point.
		var point: Vector3 = around(i * 2 * TAU / 5.0) * r * 0.86
		var when_t: float = i * EACH
		column(c, when_t, BLOW + AFTER - when_t, FIRE, FLAME, point, func(k): return Vector2(0.35, 2.4 * out(minf(k * 8.0, 1.0))), func(k): return fade(k, 0.0, 0.3), {gain = 1.6, speed = 2.2})
		glyph_at(c, when_t, 0.3, GLINT, GOLD, point + Vector3.UP * 0.5, 1.6, 1.8)
		disc(c, when_t, 0.35, SHOCK, FLAME, point, func(k): return 1.3 * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.3})
		spray(c, when_t, FLAME, point + Vector3.UP * 0.2, 6, 2.5, {up = 5.0})
		var streak := func(k: float) -> Vector3: return (point + Vector3.UP * 1.4).lerp(Vector3.UP * 1.2, k * k)
		flare(c, BLOW - 0.25, 0.25, STAR, FLAME, streak, func(_k): return 1.2, func(_k): return 1.0)
		trail(c, BLOW - 0.25, 0.25, FLAME, streak, 0.4, {tail = 0.6, style = 1, gain = 1.5})
	cue(c, BLOW, func(): world.explosion(at(c, Vector3.UP * 0.6), r * 0.9, fire_color(), FxBurst.FIRE))
	cue(c, BLOW, func(): world.patch(at(c, Vector3.ZERO), r * 0.85, 2.4, fire_color(), FxGround.INFERNO))
	hit(c, BLOW, FLAME, Vector3.UP * 0.5, r * 1.1)
	column(c, BLOW, AFTER, FIRE, FLAME, Vector3.ZERO, func(k): return Vector2(r * 0.35, 6.0 * out(minf(k * 4.0, 1.0))), func(k): return 1.0 - k * k, {gain = 1.8, speed = 2.6})
	glyph_at(c, BLOW, 0.6, STARLET, GOLD, Vector3.UP * 2.4, 3.4, 1.9)
	shine(c, Vector3.UP, r * 1.8, FLAME.main, func(age): return 0.5 + 0.9 * age / BLOW if age < BLOW else 3.0 * maxf(0.0, 1.0 - (age - BLOW) / AFTER))

func flame_mask(c: Cast, r: float) -> void:
	const LOOM = 0.35
	const BREATH = 1.1
	var reach: float = r * 1.25
	var face_at := Vector3(0.0, 1.9, 0.5)
	mask3(c, 0.0, LOOM + BREATH, FLAME, func(k): return face_at + Vector3.UP * 0.06 * sin(k * 30.0), func(k): return 3.2 * overshoot(minf(k * (LOOM + BREATH) / LOOM, 1.0)), func(k): return fade(k, 0.03, 0.2))
	var mouth: Vector3 = face_at + Vector3(0.0, -0.75, 0.55)
	for i in range(5):
		var angle: float = (i - 2) * 0.18
		var end: Vector3 = around(angle) * reach + Vector3.UP * 0.5
		var phase: float = i * 1.3
		var path := func(s: float) -> Vector3: return mouth.lerp(end, s) + Vector3(0.25 * sin(s * 12.0 + phase), 0.2 * sin(s * 9.0 + phase), 0.0) * s
		var t := 0.0
		while t < BREATH - 0.35:
			ribbon(c, LOOM + t + i * 0.03, 0.45, 1, FLAME if i % 2 == 0 else EMBER, path, func(k): return [maxf(0.0, k * 1.4 - 0.5), minf(k * 1.4, 1.0)], 1.1, func(k): return fade(k, 0.05, 0.3), 1.6, 0.45)
			t += 0.22
	for i in range(30):
		var way: Vector3 = around(rand(-0.4, 0.4))
		spark(c, LOOM + rand(0.0, BREATH - 0.3), rand(0.4, 0.6), FLAME, mouth, way * rand(6.0, 12.0) + Vector3.UP * rand(-1.0, 2.0), GRAVITY * 0.3, 0.06, 0.05)
	cue(c, LOOM + 0.3, func(): world.patch(at(c, Vector3(0.0, 0.0, reach * 0.6)), reach * 0.33, 2.0, fire_color(), FxGround.FIRE))
	shine(c, Vector3(0.0, 1.0, reach * 0.4), reach, FLAME.main, func(age): return 0.6 if age < LOOM else 1.8 * fade((age - LOOM) / BREATH, 0.0, 0.4))

func sun_wheel(c: Cast, r: float) -> void:
	const ROLL = 1.1
	const SIZE = 1.3
	var reach: float = r * 1.8
	var side: Basis = stand(Vector3.RIGHT)
	var hub := func(k: float) -> Vector3: return Vector3(0.0, SIZE, 0.6 + (reach - 0.6) * k)
	var turned := func(k: float) -> float: return (reach - 0.6) * k / SIZE
	mark_placed(c, 0.0, ROLL, GEAR, SUN, func(k): return Transform3D(side * Basis(Vector3.UP, -turned.call(k)) * Basis.from_scale(Vector3.ONE * SIZE), hub.call(k)), func(k): return fade(k, 0.06, 0.03), {progress = func(_k): return 1.0, count = 12.0, spin = 0.0, gain = 2.0})
	mark_placed(c, 0.0, ROLL, SUNBURST, FLAME, func(k): return Transform3D(side * Basis(Vector3.UP, -turned.call(k)) * Basis.from_scale(Vector3.ONE * SIZE * 0.75), hub.call(k) + Vector3.RIGHT * 0.03), func(k): return fade(k, 0.06, 0.03), {progress = func(_k): return 1.0, count = 12.0, spin = 0.0, gain = 1.7})
	globe(c, "energy", ORB, 0.0, ROLL, SUN, hub, func(_k): return 0.28, func(k): return fade(k, 0.06, 0.03), {gain = 1.7})
	flare(c, 0.0, ROLL, MOTE, FLAME, hub, func(_k): return SIZE * 2.6, func(k): return fade(k, 0.06, 0.03) * 0.45, 1.0)
	# Fire thrown off the rim behind it, and a burning track.
	for i in range(44):
		var k0: float = rand(0.03, 0.97)
		var a0: float = rand(0.0, TAU)
		var rim: Vector3 = hub.call(k0) + Vector3(0.0, cos(a0), sin(a0)) * SIZE
		spark(c, k0 * ROLL, rand(0.3, 0.5), FLAME if i % 2 == 0 else SUN, rim, Vector3(rand(-1.0, 1.0), sin(a0) * 4.0 + 2.0, -cos(a0) * 4.0 - 2.0), GRAVITY * 0.7, 0.06, 0.04)
	var track := func(s: float) -> Vector3: return Vector3(0.0, 0.08, 0.6 + (reach - 0.6) * s)
	ribbon(c, 0.0, ROLL + 0.8, 1, FLAME, track, func(k): return [maxf(0.0, k * (ROLL + 0.8) / ROLL - 0.6), minf(k * (ROLL + 0.8) / ROLL, 1.0)], 0.9, func(k): return fade(k, 0.0, 0.3), 1.5, 0.3)
	for i in range(6):
		var s: float = (i + 0.5) / 6.0
		var spot: Vector3 = FxKit.flat(track.call(s))
		cue(c, s * ROLL, func(): world.patch(at(c, spot), 0.7, 1.5, fire_color(), FxGround.FIRE))
	var end: Vector3 = hub.call(1.0)
	cue(c, ROLL, func(): world.explosion(at(c, end), r * 0.6, SUN.main, FxBurst.FIRE))
	hit(c, ROLL, SUN, end, r * 0.7)
	shine(c, hub.call(0.5), reach, SUN.main, func(age): return 1.3 + 1.4 * bump(age, ROLL, 0.5))

# ---- Frost.

func ice_crown(c: Cast, r: float) -> void:
	const LIFE = 3.0
	var head: Vector3 = Vector3.UP * 2.35
	mark(c, 0.0, LIFE, FROSTFLAKE, ICE, Vector3.ZERO, func(_k): return r * 0.55, func(k): return fade(k, 0.05, 0.15), {spin = 3.0, gain = 1.3})
	crown(c, 0.0, LIFE, ICE, func(k): return head + Vector3.DOWN * 0.3 + Vector3.UP * 0.05 * sin(k * LIFE * 4.0), 0.5, 2.0)
	for i in range(6):
		var phase: float = i * TAU / 6.0
		var at_fn := func(k: float) -> Vector3: return head + around(phase - k * LIFE * 1.2) * 0.55 + Vector3.UP * (0.15 + 0.08 * sin(k * LIFE * 3.0 + phase))
		glyph(c, i * 0.05, LIFE - i * 0.05, GEM, ICE if i % 2 == 0 else PEARL, at_fn, func(_k): return 0.6, func(k): return fade(k, 0.04, 0.1), {gain = 1.8})
	globe(c, "energy", SHELL, 0.0, LIFE, ICE, func(_k): return Vector3.UP * 1.0, func(_k): return 1.15, func(k): return fade(k, 0.08, 0.15) * 0.35)
	drift(c, 30, 0.0, LIFE - 1.2, 1.2, SNOW, [ICE, PEARL], func(): return head + Vector3(rand(-0.7, 0.7), rand(-0.2, 0.4), rand(-0.7, 0.7)), func(): return Vector3(rand(-0.3, 0.3), rand(-1.6, -0.9), rand(-0.3, 0.3)), 0.3, {tumble = false, gain = 1.6})
	cue(c, 0.2, func(): world.patch(at(c, Vector3.ZERO), r * 0.5, LIFE - 0.2, frost_color(), FxGround.FROST))
	twinkle(c, 20, 0.0, LIFE - 0.4, PEARL, func(): return head + Vector3(rand(-0.8, 0.8), rand(-0.4, 0.7), rand(-0.2, 0.2)), 0.5)
	shine(c, Vector3.UP * 1.5, r, ICE.main, func(age): return 0.9 * fade(age / LIFE, 0.05, 0.12))

func frozen_rose(c: Cast, r: float) -> void:
	const OPEN = 0.6
	const HOLD = 1.4
	const AFTER = 0.6
	const PETALS = 7
	var heart := Vector3(0.0, 0.6, r * 0.1)
	var ground: Vector3 = FxKit.flat(heart)
	var life: float = OPEN + HOLD
	mark(c, 0.0, life + AFTER, LOTUS, ICE, ground, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {count = 7.0, spin = 0.8, gain = 1.3})
	cue(c, 0.2, func(): world.patch(at(c, ground), r * 0.8, life + AFTER, frost_color(), FxGround.FROST))
	# Three rings of petals, the inner ones standing more upright: a rose rather than a daisy.
	for layer in range(3):
		for i in range(PETALS):
			var way: Vector3 = around((i + layer * 0.37) * TAU / PETALS)
			var long1: float = r * (0.7 - 0.2 * layer)
			var delay: float = layer * 0.14 + i * 0.015
			var mine: float = life - delay
			var lift: float = layer * 0.45
			var open := func(k: float) -> float: return overshoot(minf(k * mine / OPEN, 1.0))
			# (The C# turn lambda captured the loop's layer, which reads 3 by the time it runs.)
			glyph(c, delay, mine, LEAFLET, PEARL if layer == 1 else ICE, func(k): return heart + way * long1 * 0.5 * open.call(k) + Vector3.UP * lift, func(k): return long1 * open.call(k), func(k): return fade(k, 0.03, 0.02),
				{gain = 1.6, slim = 0.62, turn = func(_k): return face(way + Vector3.UP * (0.3 + 0.7 * 3), Vector3.UP)})
	crystal(c, OPEN * 0.5, life - OPEN * 0.5, ice_block, ground, Vector3.UP, 1.7, 0.5)
	flare(c, OPEN, HOLD, STAR, PEARL, func(_k): return heart + Vector3.UP * 1.1, func(k): return 1.2 + 0.3 * sin(k * 20.0), func(k): return fade(k, 0.1, 0.1))
	twinkle(c, 30, OPEN, life, PEARL, func(): return within(heart, r * 0.7, -0.2, 1.6), 0.55)
	# It shatters.
	hit(c, life, ICE, heart, r * 0.8)
	cue(c, life, func(): world.explosion(at(c, heart), r * 0.5, frost_color(), FxBurst.FROST))
	drift(c, 30, life, life + 0.05, AFTER, LEAFLET, [ICE, PEARL], func(): return within(heart, r * 0.4, 0.0, 1.0), func(): return around(rand(0.0, TAU)) * rand(2.0, 5.0) + Vector3.UP * rand(1.0, 4.0), 0.5, {gravity = 6.0, slim = 0.6})
	shine(c, heart, r * 1.4, ICE.main, func(age): return 0.9 * minf(age / OPEN, 1.0) if age < life else 2.2 * maxf(0.0, 1.0 - (age - life) / AFTER))

func snow_owl_dive(c: Cast, r: float) -> void:
	const DIVE = 0.7
	const AWAY1 = 0.5
	const LIFE = DIVE + AWAY1
	var spot := Vector3(0.0, 0.7, r * 0.2)
	var from: Vector3 = spot + Vector3(5.0, 6.0, -3.0)
	var gone: Vector3 = spot + Vector3(-5.0, 4.5, -1.0)
	var at_fn := func(k: float) -> Vector3:
		var t: float = k * LIFE
		return curve(from, from + Vector3(-2.0, -1.0, 1.0), spot + Vector3(2.0, 0.4, 0.0), spot, t / DIVE) if t < DIVE else curve(spot, spot + Vector3(-2.0, -0.2, 0.0), gone + Vector3(2.0, -1.5, 0.0), gone, (t - DIVE) / AWAY1)
	mark(c, 0.0, LIFE + 0.5, RETICLE, ICE, FxKit.flat(spot), func(_k): return r * 0.6, func(k): return fade(k, 0.04, 0.4), {count = 8.0, spin = 3.0, gain = 1.2})
	glyph(c, 0.0, LIFE, CROW, PEARL, at_fn, func(k): return 2.8, func(k): return fade(k, 0.1, 0.1), {gain = 2.0})
	glyph(c, 0.0, LIFE, CROW, ICE, func(k): return at_fn.call(maxf(k - 0.03, 0.0)), func(_k): return 3.4, func(k): return fade(k, 0.1, 0.1) * 0.5, {gain = 1.3})
	trail(c, 0.0, LIFE, ICE, at_fn, 0.8, {tail = 0.22, gain = 1.3})
	# Talons rake where it passes.
	glyph_at(c, DIVE - 0.05, 0.4, CLAW, PEARL, spot + Vector3.UP * 0.3, 2.2, 1.9)
	hit(c, DIVE, ICE, spot, r * 0.6)
	cue(c, DIVE, func(): world.patch(at(c, FxKit.flat(spot)), r * 0.6, 2.0, frost_color(), FxGround.FROST))
	cue(c, DIVE, func(): world.explosion(at(c, spot), r * 0.4, frost_color(), FxBurst.FROST))
	for i in range(18):
		var k0: float = rand(0.2, 0.95)
		var p0: Vector3 = at_fn.call(k0)
		drift(c, 1, k0 * LIFE, k0 * LIFE, 1.1, SNOW if i % 3 == 0 else PLUME, [PEARL, ICE], func(): return p0, func(): return Vector3(rand(-0.4, 0.4), -1.2, rand(-0.4, 0.4)), 0.45, {sway = 0.4, slim = 1.0 if i % 3 == 0 else 0.42, tumble = i % 3 != 0})
	shine(c, spot, r * 1.4, ICE.main, func(age): return 0.5 + 1.8 * bump(age, DIVE, 0.5))

func frost_bars(c: Cast, r: float) -> void:
	const BARS = 10
	const RISE = 0.3
	const HOLD = 1.9
	const LIFE = RISE + HOLD
	var spot := Vector3(0.0, 0.0, r * 0.15)
	var cage: float = r * 0.42
	const TALL = 2.6
	mark(c, 0.0, LIFE + 0.4, LINKS, ICE, spot, func(_k): return cage * 1.5, func(k): return fade(k, 0.04, 0.3), {count = 6.0, spin = 2.0, gain = 1.4})
	cue(c, 0.1, func(): world.patch(at(c, spot), cage * 1.5, LIFE, frost_color(), FxGround.FROST))
	for i in range(BARS):
		var foot: Vector3 = spot + around(i * TAU / BARS) * cage
		var start: float = i * 0.02
		var life: float = LIFE - start
		tube(c, start, life, BEAM, ICE, func(k): return [foot, foot + Vector3.UP * TALL * out(minf(k * life / RISE, 1.0))], func(_k): return 0.07, func(k): return fade(k, 0.0, 0.05), {speed = 1.5, gain = 1.7})
		glyph(c, start + RISE, life - RISE, GEM, ICE if i % 2 == 0 else PEARL, func(_k): return foot + Vector3.UP * (TALL + 0.15), func(_k): return 0.45, func(k): return fade(k, 0.05, 0.05), {gain = 1.8})
		disc(c, start, 0.3, SHOCK, ICE, foot, func(k): return 0.5 * out(k), func(k): return 1.0 - k, {band = 0.1})
		# At the end each bar breaks into shards.
		for j in range(3):
			var from: Vector3 = foot + Vector3.UP * rand(0.3, TALL)
			var v: Vector3 = (foot - spot).normalized() * rand(2.0, 5.0) + Vector3.UP * rand(0.0, 3.0)
			var spin: float = rand(0.0, TAU)
			glyph(c, LIFE, 0.5, GEM, ICE, func(k): return from + v * k * 0.5 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.25, func(k): return 0.5 * (1.0 - 0.5 * k), func(k): return 1.0 - k, {turn = func(k): return tumble(spin + k * 9.0, spin), gain = 1.7})
	for high in [TALL, TALL * 0.5]:
		disc(c, RISE, HOLD, BAND, ICE, func(k): return lay(spot + Vector3.UP * high, cage * 1.04), func(k): return fade(k, 0.05, 0.03), {band = 0.08, gain = 1.6})
	disc(c, RISE, 0.4, SHOCK, ICE, spot, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	twinkle(c, 26, RISE, LIFE, PEARL, func(): return spot + around(rand(0.0, TAU)) * cage + Vector3.UP * rand(0.2, TALL), 0.5)
	hit(c, LIFE, ICE, spot + Vector3.UP, r * 0.7)
	shine(c, spot + Vector3.UP, r * 1.3, ICE.main, func(age): return 0.9 if age < LIFE else 2.0 * maxf(0.0, 1.0 - (age - LIFE) / 0.5))

func frost_compass(c: Cast, r: float) -> void:
	const DRAW = 0.45
	const AFTER = 1.5
	mark(c, 0.0, DRAW + AFTER, COMPASS, ICE, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.03, 0.3), {spin = 0.0, gain = 1.6})
	disc(c, 0.0, DRAW, GLOW, ICE, Vector3.ZERO, func(_k): return r * 0.8, func(k): return 0.2 + 0.4 * k)
	# Ice runs out along the long points first, then the short.
	for i in range(8):
		var way: Vector3 = around(i * TAU / 8.0)
		var long1: bool = i % 2 == 0
		var when_t: float = DRAW + (0.0 if long1 else 0.15)
		var steps: int = 4 if long1 else 2
		for j in range(steps):
			var far: float = r * (0.25 + 0.2 * j)
			var delay: float = j * 0.05
			var tall: float = (1.7 if long1 else 1.1) - 0.2 * j
			var foot: Vector3 = way * far
			cue(c, when_t, func(): world.spike(at(c, foot), c.root.basis * way, tall, FxSpike.ICE, delay))
		line(c, when_t, 0.5, ICE, func(k): return way * r * 0.5 * out(k) + Vector3.UP * 0.1, func(k): return way * r * (0.95 if long1 else 0.6) * out(k), 0.3, func(k): return (1.0 - k) * (1.0 - k))
		glyph_at(c, when_t + 0.2, 0.4, GLINT, PEARL, way * r * (0.9 if long1 else 0.55) + Vector3.UP * 0.8, 1.4, 1.7)
	cue(c, DRAW, func(): world.explosion(at(c, Vector3.UP * 0.4), r * 0.45, frost_color(), FxBurst.FROST))
	cue(c, DRAW, func(): world.patch(at(c, Vector3.ZERO), r * 0.95, 2.4, frost_color(), FxGround.FROST))
	disc(c, DRAW, 0.5, SHOCK, ICE, Vector3.ZERO, func(k): return r * 1.4 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.5})
	flare(c, DRAW, 0.35, STAR, ICE, Vector3.UP * 0.6, 4.0)
	twinkle(c, 24, DRAW, DRAW + AFTER - 0.4, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.2, 1.8), 0.5)
	shine(c, Vector3.UP, r * 1.6, ICE.main, func(age): return 0.5 if age < DRAW else 2.2 * maxf(0.0, 1.0 - (age - DRAW) / 0.9))

func crystal_rain(c: Cast, r: float) -> void:
	const SHARDS = 12
	const FALL = 0.28
	const STAND1 = 0.9
	const EVERY = 0.08
	var centre := Vector3(0.0, 0.0, r * 0.15)
	mark(c, 0.0, SHARDS * EVERY + FALL + 0.8, FROSTFLAKE, ICE, centre, func(_k): return r * 0.9, func(k): return fade(k, 0.04, 0.3), {gain = 1.1})
	var spots = spread(SHARDS, r * 0.85)
	for i in range(SHARDS):
		var spot: Vector3 = centre + spots[i] * (0.4 if i % 3 == 0 else 1.0)
		var start: float = i * EVERY
		var lean: Vector3 = (Vector3.UP + around(rand(0.0, TAU)) * 0.25).normalized()
		var tall: float = rand(1.1, 1.8)
		var sky: Vector3 = spot + lean * 9.0
		var place := func(k: float) -> Transform3D:
			var t: float = k * (FALL + STAND1)
			var fall: float = minf(t / FALL, 1.0)
			var sink: float = clampf((t - FALL - STAND1 + 0.3) / 0.3, 0.0, 1.0)
			return Transform3D(along(lean, 1.0, 1.0) * Basis.from_scale(Vector3(1.3, tall / 0.41, 1.3) * (1.0 - sink * 0.9)), sky.lerp(spot + lean * tall * 0.3, fall * fall))
		prop(c, start, FALL + STAND1, shard_mesh, ice_block, place)
		line(c, start, FALL, ICE, func(k): return sky.lerp(spot, k * k) + lean * 1.4, func(_k): return lean * 2.4, 0.09, func(_k): return 0.7)
		disc(c, start + FALL, 0.3, SHOCK, ICE, spot, func(k): return 1.0 * out(k), func(k): return 1.0 - k, {band = 0.1, gain = 1.3})
		glyph_at(c, start + FALL, 0.35, GLINT, PEARL, spot + lean * tall * 0.7, 1.5, 1.8)
		disc(c, start + FALL, STAND1, CRACKS, ICE, spot, func(_k): return 0.6, func(k): return fade(k, 0.02, 0.4), {progress = func(k): return k})
		spray(c, start + FALL, ICE, spot + Vector3.UP * 0.1, 5, 2.5, {up = 4.0, life = 0.4})
	cue(c, FALL + 0.3, func(): world.patch(at(c, centre), r * 0.85, 2.4, frost_color(), FxGround.FROST))
	shine(c, centre + Vector3.UP, r * 1.5, ICE.main, func(age): return 1.2 * fade(age / (SHARDS * EVERY + FALL + 0.6), 0.1, 0.3))

func avalanche(c: Cast, r: float) -> void:
	const LIFE = 1.5
	var reach: float = r * 1.8
	var half: float = r * 0.8
	var front := func(k: float) -> float: return 0.4 + (reach - 0.4) * smoothstep(0.0, 1.0, k)
	# A tumbling front of powder with blocks of ice turning over in it.
	for i in range(44):
		var x: float = rand(-half, half)
		var lag: float = rand(0.0, 1.2)
		var high: float = rand(0.3, 1.8)
		var size: float = rand(1.4, 2.4)
		var start: float = rand(0.0, 0.25)
		var roll: float = rand(4.0, 9.0)
		# (The C# lambda captured the loop's i, which reads 44 by the time it runs.)
		glyph(c, start, LIFE - start, PUFF, ICE if i % 3 == 0 else PEARL, func(k): return Vector3(x, high * (0.6 + 0.4 * absf(sin(k * roll + 44))), front.call(k) - lag), func(k): return size * (0.7 + 0.5 * k), func(k): return fade(k, 0.15, 0.3) * 0.75, {gain = 0.95})
	for i in range(14):
		var x: float = rand(-half, half)
		var lag: float = rand(0.0, 0.8)
		var size: float = rand(0.8, 1.6)
		var axis: Vector3 = FxKit.random_direction()
		var hop: float = rand(5.0, 9.0)
		var phase: float = rand(0.0, TAU)
		var place := func(k: float) -> Transform3D:
			return Transform3D(Basis(axis, k * 14.0) * Basis.from_scale(Vector3.ONE * size * minf(1.0, k * 6.0) * minf(1.0, (1.0 - k) * 5.0)),
				Vector3(x, 0.3 + 0.9 * absf(sin(k * hop + phase)), front.call(k) - lag))
		prop(c, 0.1, LIFE - 0.1, shard_mesh, ice_block, place)
	wall(c, 0.0, LIFE, 1, PEARL, func(k): return [Vector3(-half, 0.0, front.call(k) + 0.2), Vector3(half, 0.0, front.call(k) + 0.2)], func(k): return 1.6 * fade(k, 0.15, 0.2), func(k): return fade(k, 0.05, 0.1) * 0.7, {speed = 2.0, gain = 1.4})
	disc(c, 0.0, LIFE + 0.8, GLOW, ICE, Vector3(0.0, 0.0, reach * 0.5), func(_k): return 1.0, func(k): return fade(k, 0.1, 0.5) * 0.45, {stretch = Vector3(half, 1.0, reach * 0.5)})
	for i in range(4):
		var z: float = reach * (i + 1.0) / 4.5
		var when_t: float = LIFE * (i + 1.0) / 5.0
		cue(c, when_t, func(): world.patch(at(c, Vector3(0.0, 0.0, z)), half * 0.9, 2.0, frost_color(), FxGround.FROST))
	var end := Vector3(0.0, 0.0, reach)
	disc(c, LIFE - 0.15, 0.5, SHOCK, ICE, end, func(k): return r * 1.2 * out(k), func(k): return 1.0 - k, {band = 0.14, gain = 1.3})
	spray(c, LIFE - 0.15, ICE, end + Vector3.UP * 0.4, 30, 5.0, {up = 6.0, life = 0.6, width = 0.08})
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, ICE.main, func(age): return 0.9 * fade(age / LIFE, 0.1, 0.2))

func frost_window(c: Cast, r: float) -> void:
	const FORM = 0.6
	const HOLD = 1.3
	const LIFE = FORM + HOLD
	const SIZE = 2.2
	var pos := Vector3(0.0, SIZE + 0.1, r * 0.25)
	var pane: Basis = stand(Vector3.BACK)
	mark_placed(c, 0.0, LIFE, WINDOW, ICE, func(k): return Transform3D(pane * Basis.from_scale(Vector3.ONE * SIZE), pos), func(k): return fade(k, 0.02, 0.02), {progress = func(k): return minf(k * LIFE / FORM, 1.0), count = 8.0, spin = 0.0, gain = 1.8})
	mark_placed(c, 0.0, LIFE, FROSTFLAKE, PEARL, func(k): return Transform3D(pane * Basis.from_scale(Vector3.ONE * SIZE * 0.45), pos + Vector3.BACK * 0.03), func(k): return fade(k, 0.1, 0.02) * 0.8, {progress = func(k): return minf(k * LIFE / FORM, 1.0), spin = 2.0, gain = 1.4})
	disc(c, 0.0, LIFE, GLOW, ICE, func(k): return Transform3D(pane * Basis.from_scale(Vector3.ONE * SIZE * 0.95), pos + Vector3.FORWARD * 0.03), func(k): return fade(k, 0.2, 0.02) * 0.35)
	mark(c, 0.0, LIFE + 0.5, WINDOW, ICE, FxKit.flat(pos) + Vector3.BACK * 1.6, func(_k): return 1.6, func(k): return fade(k, 0.2, 0.4) * 0.5, {count = 8.0, spin = 0.0})
	twinkle(c, 36, 0.1, LIFE, PEARL, func(): return pos + Vector3(rand(-SIZE, SIZE) * 0.7, rand(-SIZE, SIZE) * 0.7, 0.1), 0.55)
	line(c, 0.0, LIFE, ICE, func(_k): return FxKit.flat(pos) + Vector3.UP * 0.08, func(_k): return Vector3.RIGHT * SIZE * 1.6, 0.3, func(k): return fade(k, 0.1, 0.05) * 0.8)
	# It breaks outward: panes fly, turning.
	hit(c, LIFE, ICE, pos, r * 0.8)
	bolt(c, LIFE - 0.15, 0.15, PEARL, pos + Vector3(-1.5, 1.3, 0.05), pos + Vector3(1.2, -1.6, 0.05), 0.05, 7, 0.3)
	for i in range(40):
		var from: Vector3 = pos + Vector3(rand(-SIZE, SIZE) * 0.7, rand(-SIZE, SIZE) * 0.7, 0.0)
		var v := Vector3(rand(-2.0, 2.0), rand(-1.0, 3.0), rand(3.0, 8.0))
		var size: float = rand(0.4, 0.9)
		var spin: float = rand(0.0, TAU)
		var turn: float = rand(-10.0, 10.0)
		glyph(c, LIFE, rand(0.5, 0.8), GEM, PEARL if i % 3 == 0 else ICE, func(k): return from + v * k * 0.6 + Vector3.DOWN * 0.5 * GRAVITY * k * k * 0.3, func(k): return size * (1.0 - 0.4 * k), func(k): return 1.0 - k * k, {turn = func(k): return tumble(spin + k * turn, spin), gain = 1.8, slim = 0.7})
	cue(c, LIFE, func(): world.patch(at(c, FxKit.flat(pos) + Vector3.BACK * 1.6), r * 0.6, 2.0, frost_color(), FxGround.FROST))
	shine(c, pos, r * 1.5, ICE.main, func(age): return 0.8 if age < LIFE else 2.2 * maxf(0.0, 1.0 - (age - LIFE) / 0.5))

# ---- Storm.

func gear_storm(c: Cast, r: float) -> void:
	const LIFE = 3.0
	var big := Vector3.ZERO
	var small: Vector3 = around(0.6) * r * 0.98
	mark(c, 0.0, LIFE, GEAR, CYAN, big, func(_k): return r * 0.75, func(k): return fade(k, 0.04, 0.15), {count = 12.0, spin = 2.0, gain = 1.5})
	mark(c, 0.15, LIFE - 0.15, GEAR, STORM, small, func(_k): return r * 0.38, func(k): return fade(k, 0.04, 0.15), {count = 6.0, spin = -4.0, gain = 1.5})
	mark_placed(c, 0.3, LIFE - 0.3, GEAR, GOLD, func(k): return lay(Vector3.UP * 1.6, r * 0.42), func(k): return fade(k, 0.04, 0.15), {count = 8.0, spin = -3.0, gain = 1.6})
	column(c, 0.3, LIFE - 0.3, BEAM, CYAN, Vector3.ZERO, func(_k): return Vector2(0.07, 1.6), func(k): return fade(k, 0.05, 0.15), {speed = 3.0, gain = 1.5})
	# Sparks where the teeth mesh, and arcs thrown off the rims.
	var mesh: Vector3 = around(0.6) * r * 0.68 + Vector3.UP * 0.15
	var t := 0.3
	while t < LIFE - 0.3:
		for j in range(3):
			spark(c, t, 0.35, CYAN if j % 2 == 0 else GOLD, mesh, FxKit.jitter(2.5) + Vector3.UP * 3.0, GRAVITY, 0.05, 0.03)
		if int(t / 0.12) % 3 == 0:
			var a: Vector3 = around(rand(0.0, TAU)) * r * 0.42 + Vector3.UP * 1.6
			var b: Vector3 = around(rand(0.0, TAU)) * r * rand(0.6, 0.95)
			cue(c, t, func(): world.lightning([[at(c, a) - Vector3.UP * Fx.LINE_LIFT, at(c, b) - Vector3.UP * Fx.LINE_LIFT]], 0.13, 5, 0.5))
			glyph_at(c, t, 0.25, GLINT, CYAN, b + Vector3.UP * 0.2, 1.2, 1.7)
		t += 0.12
	flare(c, 0.3, LIFE - 0.3, STAR, CYAN, func(_k): return mesh, func(k): return 0.9 + 0.4 * sin(k * 90.0), func(k): return fade(k, 0.05, 0.15))
	shine(c, Vector3.UP, r * 1.4, CYAN.main, func(age): return (1.0 + 0.25 * sin(age * 29.0)) * fade(age / LIFE, 0.05, 0.15))

func storm_compass(c: Cast, r: float) -> void:
	const EACH = 0.75
	const STRIKES = 3
	var life: float = STRIKES * EACH + 0.6
	mark(c, 0.0, life, COMPASS, STORM, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.2), {spin = 1.0, gain = 1.4})
	# The needle swings, settles on a bearing, and the bolt comes down there.
	var bearings: Array[float] = []
	bearings.resize(STRIKES)
	var prev := 0.0
	for i in range(STRIKES):
		prev += rand(3.5, 6.5)
		bearings[i] = prev
	var needle := func(t: float) -> float:
		var i: int = mini(int(t / EACH), STRIKES - 1)
		var from: float = 0.0 if i == 0 else bearings[i - 1]
		return lerpf(from, bearings[i], out(clampf((t - i * EACH) / (EACH * 0.7), 0.0, 1.0)))
	line(c, 0.0, life, PEARL, func(k): return around(needle.call(k * life)) * r * 0.3 + Vector3.UP * 0.12, func(k): return around(needle.call(k * life)) * r * 1.3, 0.16, func(k): return fade(k, 0.05, 0.15))
	line(c, 0.0, life, STORM, func(k): return around(needle.call(k * life)) * r * 0.3 + Vector3.UP * 0.1, func(k): return around(needle.call(k * life)) * r * 1.4, 0.4, func(k): return fade(k, 0.05, 0.15) * 0.5)
	flare(c, 0.0, life, STAR, STORM, func(_k): return Vector3.UP * 0.3, func(_k): return 1.2, func(k): return fade(k, 0.05, 0.15))
	for i in range(STRIKES):
		var spot: Vector3 = around(bearings[i]) * r * 0.85
		var when_t: float = i * EACH + EACH * 0.75
		var sky: Vector3 = spot + Vector3(rand(-1.0, 1.0), 13.0, rand(-1.0, 1.0))
		mark(c, when_t - 0.3, 0.3, RETICLE, STORM, spot, func(_k): return 0.8, func(_k): return 0.9, {count = 6.0, spin = 6.0})
		cue(c, when_t, func(): world.lightning([[at(c, sky), at(c, spot)]], 0.22, 9, 1.2))
		cue(c, when_t, func(): world.explosion(at(c, spot + Vector3.UP * 0.4), 1.0, FxTheme.of(FxElement.LIGHTNING), FxBurst.LIGHTNING))
		hit(c, when_t, STORM, spot + Vector3.UP * 0.2, 1.1)
		disc(c, when_t, 1.0, CRACKS, STORM, spot, func(_k): return 0.9, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	shine(c, Vector3.UP, r * 1.6, STORM.main, func(age): return 0.8 + 2.0 * bump(age, EACH * 0.75, 0.3) + 2.0 * bump(age, EACH * 1.75, 0.3) + 2.0 * bump(age, EACH * 2.75, 0.3))

func volt_chains(c: Cast, r: float) -> void:
	const LIFE = 2.8
	const POSTS = 5
	mark(c, 0.0, LIFE, LINKS, CYAN, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.15), {count = 8.0, spin = 3.0, gain = 1.5})
	var tops: Array[Vector3] = []
	for i in range(POSTS):
		tops.append(around(i * TAU / POSTS) * r * 0.8 + Vector3.UP * 1.6)
	for i in range(POSTS):
		var top: Vector3 = tops[i]
		var start: float = i * 0.05
		column(c, start, LIFE - start, BEAM, CYAN, FxKit.flat(top), func(k): return Vector2(0.06, 1.6 * out(minf(k * 8.0, 1.0))), func(k): return fade(k, 0.02, 0.1), {speed = 3.0, gain = 1.5})
		globe(c, "energy", ORB, start, LIFE - start, CYAN, func(_k): return top, func(_k): return 0.2, func(k): return fade(k, 0.03, 0.1), {gain = 1.7})
		# (The C# lambda captured the loop's i, which reads POSTS by the time it runs.)
		flare(c, start, LIFE - start, STAR, CYAN, func(_k): return top, func(k): return 1.0 + 0.3 * sin(k * 70.0 + POSTS), func(k): return fade(k, 0.03, 0.1))
		mark(c, start, LIFE - start, LINKS, STORM, FxKit.flat(top), func(_k): return 0.5, func(k): return fade(k, 0.05, 0.15), {count = 3.0, spin = -5.0})
	# The current runs round the ring post to post, and every so often cuts across.
	var t := 0.3
	while t < LIFE - 0.2:
		var n: int = int(t / 0.09)
		var a: Vector3 = tops[n % POSTS]
		var b: Vector3 = tops[(n + 1) % POSTS]
		bolt(c, t, 0.14, CYAN if n % 2 == 0 else PEARL, a, b, 0.07, 6, 0.25)
		if n % 5 == 0:
			var p: Vector3 = tops[n % POSTS]
			var q: Vector3 = tops[(n + 2) % POSTS]
			cue(c, t, func(): world.lightning([[at(c, p) - Vector3.UP * Fx.LINE_LIFT, at(c, q) - Vector3.UP * Fx.LINE_LIFT]], 0.14, 6, 0.6))
		t += 0.09
	disc(c, 0.0, LIFE, GLOW, CYAN, Vector3.ZERO, func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.15) * 0.25)
	shine(c, Vector3.UP, r * 1.5, CYAN.main, func(age): return (1.1 + 0.3 * sin(age * 35.0)) * fade(age / LIFE, 0.05, 0.12))

func sky_arrows(c: Cast, r: float) -> void:
	const ARROWS = 9
	const FALL = 0.22
	const EVERY = 0.11
	const STUCK = 0.6
	var centre := Vector3(0.0, 0.0, r * 0.15)
	mark(c, 0.0, ARROWS * EVERY + FALL + 0.6, RETICLE, STORM, centre, func(_k): return r * 0.95, func(k): return fade(k, 0.04, 0.3), {count = 12.0, spin = 1.5, gain = 1.2})
	var spots = spread(ARROWS, r * 0.85)
	for i in range(ARROWS):
		var spot: Vector3 = centre + spots[i]
		var start: float = i * EVERY
		var sky: Vector3 = spot + Vector3(0.6, 11.0, -0.6)
		var way: Vector3 = (spot - sky).normalized()
		var at_fn := func(k: float) -> Vector3: return sky.lerp(spot + Vector3.UP * 0.9, k)
		mark(c, start, FALL + 0.1, RETICLE, CYAN, spot, func(_k): return 0.6, func(_k): return 0.8, {count = 4.0, spin = 8.0})
		glyph(c, start, FALL, SHAFT, PEARL, at_fn, func(_k): return 2.4, func(_k): return 1.0, {up = func(_k): return way, gain = 2.0, slim = 0.5})
		line(c, start, FALL, STORM, func(k): return at_fn.call(k) - way * 2.0, func(_k): return way * 3.5, 0.14, func(_k): return 0.9)
		var sunk: float = rand(0.25, 0.45)
		glyph(c, start + FALL, STUCK, SHAFT, STORM, func(_k): return spot - way * 2.4 * (0.5 - sunk), func(_k): return 2.4, func(k): return 1.0 - k * k, {up = func(_k): return way, gain = 1.6, slim = 0.5, sink = sunk})
		hit(c, start + FALL, STORM, spot + Vector3.UP * 0.2, 0.8)
		# The charge it carried earths itself.
		var next: Vector3 = spot + around(rand(0.0, TAU)) * 1.3
		bolt(c, start + FALL, 0.2, CYAN, spot + Vector3.UP * 1.6, next + Vector3.UP * 0.1, 0.05, 5, 0.2)
		disc(c, start + FALL, 0.8, CRACKS, STORM, spot, func(_k): return 0.6, func(k): return fade(k, 0.02, 0.5), {progress = func(k): return k})
	shine(c, centre + Vector3.UP, r * 1.5, STORM.main, func(age): return 1.3 * fade(age / (ARROWS * EVERY + FALL + 0.4), 0.1, 0.3))

func tesla_gate(c: Cast, r: float) -> void:
	const LIFE = 3.0
	const TALL = 2.6
	var left := Vector3(-r * 0.75, 0.0, r * 0.25)
	var right := Vector3(r * 0.75, 0.0, r * 0.25)
	for foot in [left, right]:
		mark(c, 0.0, LIFE, GEAR, CYAN, foot, func(_k): return 0.8, func(k): return fade(k, 0.04, 0.15), {count = 8.0, spin = 3.0, gain = 1.4})
		column(c, 0.0, LIFE, BEAM, CYAN, foot, func(k): return Vector2(0.1, TALL * out(minf(k * LIFE / 0.25, 1.0))), func(k): return fade(k, 0.03, 0.1), {speed = 3.0, gain = 1.6})
		column(c, 0.0, LIFE, SPIRAL, STORM, foot, func(k): return Vector2(0.22, TALL * out(minf(k * LIFE / 0.25, 1.0))), func(k): return fade(k, 0.03, 0.1), {twist = 4.0, speed = 3.0, gain = 1.4})
		globe(c, "energy", ORB, 0.2, LIFE - 0.2, CYAN, func(_k): return foot + Vector3.UP * TALL, func(k): return 0.3 * overshoot(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.03, 0.1), {gain = 1.7})
		flare(c, 0.2, LIFE - 0.2, STAR, CYAN, func(_k): return foot + Vector3.UP * TALL, func(k): return 1.4 + 0.3 * sin(k * 80.0), func(k): return fade(k, 0.03, 0.1))
	wall(c, 0.35, LIFE - 0.35, 0, CYAN, left, right, func(k): return TALL * out(minf(k * 6.0, 1.0)), func(k): return fade(k, 0.03, 0.12) * 0.9, {crumble = func(k): return maxf(0.0, (k - 0.92) / 0.08), speed = 2.0, gain = 1.5})
	var t := 0.35
	while t < LIFE - 0.2:
		var ha: float = rand(0.2, TALL)
		var hb: float = rand(0.2, TALL)
		bolt(c, t, 0.14, PEARL if int(t / 0.1) % 3 == 0 else CYAN, left + Vector3.UP * ha, right + Vector3.UP * hb, 0.06, 9, 0.35)
		t += 0.1
	line(c, 0.35, LIFE - 0.35, CYAN, func(_k): return (left + right) * 0.5 + Vector3.UP * 0.08, func(_k): return right - left, 0.5, func(k): return fade(k, 0.05, 0.12) * 0.8)
	twinkle(c, 26, 0.4, LIFE - 0.3, PEARL, func(): return left.lerp(right, rand(0.0, 1.0)) + Vector3.UP * rand(0.2, TALL), 0.5, 0.25)
	shine(c, (left + right) * 0.5 + Vector3.UP, r * 1.6, CYAN.main, func(age): return (1.2 + 0.3 * sin(age * 33.0)) * fade(age / LIFE, 0.05, 0.12))

func cyclone_whorl(c: Cast, r: float) -> void:
	const LIFE = 3.0
	var reach: float = r * 0.6
	mark(c, 0.0, LIFE, WHORL, WIND, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.15), {count = 8.0, spin = -16.0, gain = 1.4})
	disc(c, 0.0, LIFE, SWIRL, WIND, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.15) * 0.6, {spin = 9.0})
	column(c, 0.0, LIFE, SPIRAL, WIND, Vector3.ZERO, func(k): return Vector2(reach * (0.45 + 0.08 * sin(k * 24.0)), 6.0 * out(minf(k * LIFE / 0.4, 1.0))), func(k): return fade(k, 0.05, 0.15) * 0.75, {twist = 3.0, speed = 4.0, gain = 1.4})
	column(c, 0.0, LIFE, SPIRAL, PEARL, Vector3.ZERO, func(k): return Vector2(reach * 0.25, 5.0 * out(minf(k * LIFE / 0.4, 1.0))), func(k): return fade(k, 0.05, 0.15) * 0.6, {twist = 4.0, speed = 5.0, gain = 1.2})
	for i in range(4):
		var phase: float = i * TAU / 4.0
		var start: float = i * 0.4
		var path := func(s: float) -> Vector3: return around(phase + s * 14.0) * reach * (0.35 + 0.7 * s) + Vector3.UP * (0.2 + 4.4 * s)
		ribbon(c, start, LIFE - start - 0.2, 0, WIND if i % 2 == 0 else PEARL, path, func(k): return [maxf(0.0, k - 0.3), k], 0.5, func(k): return fade(k, 0.03, 0.15), 1.4)
	for i in range(44):
		var phase: float = rand(0.0, TAU)
		var high: float = rand(0.2, 4.0)
		var far: float = reach * (0.4 + 0.2 * high)
		var at_fn := func(k: float) -> Vector3: return around(phase + k * 6.0) * far + Vector3.UP * (high + 0.8 * k)
		line(c, rand(0.0, LIFE - 0.45), 0.45, DUST if i % 4 == 0 else WIND, at_fn, func(k): return heading(at_fn, k, 1.0), 0.05, func(k): return fade(k, 0.2, 0.3) * 0.8)
	drift(c, 20, 0.0, LIFE - 1.0, 1.0, LEAFLET, [LEAF, DUST], func(): return within(Vector3.ZERO, reach, 0.2, 1.0), func(): return around(rand(0.0, TAU)) * 2.0 + Vector3.UP * rand(1.5, 3.0), 0.3, {sway = 0.6, slim = 0.5})
	shine(c, Vector3.UP, r * 1.2, WIND.main, func(age): return 0.8 * fade(age / LIFE, 0.06, 0.15))

func shock_tiles(c: Cast, r: float) -> void:
	const LIFE = 3.0
	mark(c, 0.0, LIFE, CHECKER, CYAN, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.04, 0.15), {count = 8.0, spin = 1.5, gain = 1.5})
	disc(c, 0.0, LIFE, GLOW, CYAN, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.15) * 0.2)
	# The board's squares are r / 4 across and lie on the diagonal.
	var stride: float = r / 4.0
	var diag := Basis(Vector3.UP, -PI * 0.25)
	var t := 0.3
	while t < LIFE - 0.4:
		var cell: Vector3 = Vector3(floorf(rand(-3.5, 3.5)) + 0.5, 0.0, floorf(rand(-3.5, 3.5)) + 0.5) * stride
		var spot: Vector3 = diag * cell
		if spot.length() > r * 0.9:
			t += 0.07
			continue
		column(c, t, 0.35, BEAM, CYAN, spot, func(k): return Vector2(stride * 0.3, 2.4 * out(minf(k * 5.0, 1.0))), func(k): return 1.0 - k, {speed = 5.0, gain = 1.6})
		disc(c, t, 0.4, GLOW, PEARL, func(k): return lay(spot, stride * 0.62, Basis(Vector3.UP, PI * 0.25)), func(k): return 1.0 - k, {gain = 1.6})
		glyph_at(c, t, 0.3, GLINT, PEARL, spot + Vector3.UP * 0.3, 1.1, 1.7)
		for j in range(2):
			spark(c, t, 0.3, CYAN, spot + Vector3.UP * 0.1, FxKit.jitter(1.5) + Vector3.UP * 4.0, GRAVITY, 0.05, 0.03)
		t += 0.07
	t = 0.4
	while t < LIFE - 0.3:
		var a: Vector3 = within(Vector3.ZERO, r * 0.8)
		var b: Vector3 = within(Vector3.ZERO, r * 0.8)
		cue(c, t, func(): world.lightning([[at(c, a + Vector3.UP * 0.1), at(c, b + Vector3.UP * 0.1)]], 0.15, 5, 0.5))
		t += 0.5
	shine(c, Vector3.UP, r * 1.5, CYAN.main, func(age): return (1.0 + 0.3 * sin(age * 37.0)) * fade(age / LIFE, 0.05, 0.12))

# ---- Water.

func scale_shield(c: Cast, r: float) -> void:
	const LIFE = 3.0
	var reach: float = r * 0.45
	mark(c, 0.0, LIFE, SCALES, SEA, Vector3.ZERO, func(_k): return reach * 1.6, func(k): return fade(k, 0.05, 0.15), {count = 10.0, spin = 1.5, gain = 1.5})
	globe(c, "energy", HEXES, 0.0, LIFE, SEA, func(_k): return Vector3.UP * 1.0, func(k): return 1.3 * overshoot(minf(k * LIFE / 0.3, 1.0)), func(k): return fade(k, 0.03, 0.1) * 0.7, {gain = 1.2})
	# Plates of scale turning round them.
	for i in range(4):
		var phase: float = i * TAU / 4.0
		var place := func(k: float) -> Transform3D:
			var angle: float = phase + k * LIFE * 1.4
			return Transform3D(stand(around(angle)) * Basis.from_scale(Vector3.ONE * 0.8 * out(minf(k * LIFE / 0.3, 1.0))), around(angle) * reach * 1.25 + Vector3.UP * 1.1)
		mark_placed(c, 0.1, LIFE - 0.1, SCALES, FOAM if i % 2 == 0 else SEA, place, func(k): return fade(k, 0.03, 0.1), {progress = func(_k): return 1.0, count = 5.0, spin = 2.0, gain = 1.7})
	disc(c, 0.0, 0.5, SHOCK, FOAM, Vector3.ZERO, func(k): return r * 0.9 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	drift(c, 22, 0.0, LIFE - 1.1, 1.1, BUBBLE, [FOAM], func(): return within(Vector3.ZERO, reach * 1.2, 0.1, 0.6), func(): return Vector3.UP * rand(0.8, 1.6), 0.22, {tumble = false, gain = 1.4})
	twinkle(c, 20, 0.0, LIFE - 0.4, FOAM, func(): return Vector3.UP + FxKit.random_direction() * 1.35, 0.5)
	shine(c, Vector3.UP, r, SEA.main, func(age): return 0.9 * fade(age / LIFE, 0.05, 0.1))

func tidal_whorl(c: Cast, r: float) -> void:
	const DRAW = 1.6
	const AFTER = 0.9
	mark(c, 0.0, DRAW + AFTER, WHORL, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.05, 0.25), {count = 8.0, spin = -12.0, gain = 1.5})
	mark(c, 0.0, DRAW + AFTER, CAUSTICS, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.08, 0.25) * 0.8, {count = 6.0, spin = 2.0})
	disc(c, 0.0, DRAW, GLOW, SEA, Vector3.ZERO, func(_k): return r * 0.35, func(k): return 0.3 + 0.5 * k)
	for i in range(44):
		var phase: float = rand(0.0, TAU)
		var at_fn := func(k: float) -> Vector3: return around(phase + k * 5.5) * r * (1.0 - 0.9 * k) + Vector3.UP * 0.12
		line(c, rand(0.0, DRAW - 0.8), 0.8, SEA if i % 3 == 0 else FOAM, at_fn, func(k): return heading(at_fn, k, 0.6), 0.06, func(k): return fade(k, 0.2, 0.2))
	for i in range(4):
		disc(c, i * 0.4, 0.8, SHOCK, FOAM, Vector3.ZERO, func(k): return r * (1.0 - 0.85 * out(k)), func(k): return fade(k, 0.2, 0.3) * 0.8, {band = 0.08})
	# It gathers, and goes up in a spout.
	column(c, DRAW, AFTER, SPIRAL, SEA, Vector3.ZERO, func(k): return Vector2(r * 0.25, 6.0 * out(minf(k * 5.0, 1.0)) * (1.0 - 0.6 * maxf(0.0, (k - 0.6) / 0.4))), func(k): return fade(k, 0.0, 0.3), {twist = 2.0, speed = 4.0, gain = 1.6})
	column(c, DRAW, AFTER, LIGHT, FOAM, Vector3.ZERO, func(k): return Vector2(r * 0.15, 6.6 * out(minf(k * 5.0, 1.0)) * (1.0 - 0.6 * maxf(0.0, (k - 0.6) / 0.4))), func(k): return fade(k, 0.0, 0.3) * 0.7, {speed = 3.0, gain = 1.6})
	hit(c, DRAW, FOAM, Vector3.UP * 0.3, r * 0.8)
	cue(c, DRAW, func(): world.explosion(at(c, Vector3.UP * 0.4), r * 0.5, water_color(), FxBurst.DOME))
	disc(c, DRAW + 0.1, 0.6, SHOCK, SEA, Vector3.ZERO, func(k): return r * 1.5 * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	for i in range(40):
		spark(c, rand(DRAW, DRAW + 0.4), rand(0.6, 0.9), FOAM if i % 2 == 0 else SEA, Vector3.UP * rand(2.0, 5.5), around(rand(0.0, TAU)) * rand(1.5, 4.0) + Vector3.UP * rand(0.0, 3.0), GRAVITY, 0.08, 0.04)
	shine(c, Vector3.UP, r * 1.5, SEA.main, func(age): return 0.7 if age < DRAW else 2.0 * maxf(0.0, 1.0 - (age - DRAW) / AFTER))

func silver_shoal(c: Cast, r: float) -> void:
	const LIFE = 3.2
	var ring: float = r * 0.5
	mark(c, 0.0, LIFE, CAUSTICS, SEA, Vector3.ZERO, func(_k): return ring * 1.8, func(k): return fade(k, 0.08, 0.15), {count = 6.0, spin = 1.5, gain = 1.2})
	mark(c, 0.0, LIFE, SCALES, FOAM, Vector3.ZERO, func(_k): return ring * 1.1, func(k): return fade(k, 0.05, 0.15) * 0.6, {count = 9.0, spin = 1.0})
	# A shoal: each fish a sliver of silver, all turning together, a few breaking away and back.
	for i in range(26):
		var phase: float = i * 0.5 + rand(-0.15, 0.15)
		var far: float = ring * rand(0.85, 1.25)
		var high: float = 0.6 + (i % 4) * 0.35 + rand(-0.1, 0.1)
		var wave: float = rand(0.0, TAU)
		var size: float = rand(0.5, 0.8)
		var at_fn := func(k: float) -> Vector3: return around(phase + k * LIFE * 2.2) * far * (1.0 + 0.12 * sin(k * 9.0 + wave)) + Vector3.UP * (high + 0.15 * sin(k * 7.0 + wave))
		glyph(c, 0.0, LIFE, LEAFLET, SEA if i % 3 == 0 else PEARL, at_fn, func(_k): return size, func(k): return fade(k, 0.05, 0.08) * (0.75 + 0.25 * sin(k * 40.0 + wave)), {up = func(k): return heading(at_fn, k, 1.0), gain = 1.8, slim = 0.42})
	for i in range(20):
		var k0: float = rand(0.05, 0.9)
		mark(c, k0 * LIFE, 0.6, RIPPLES, FOAM, within(Vector3.ZERO, ring * 1.3), func(k): return 0.2 + 0.5 * k, func(k): return (1.0 - k) * 0.8, {count = 2.0, spin = 0.0})
	drift(c, 20, 0.0, LIFE - 1.0, 1.0, BUBBLE, [FOAM], func(): return within(Vector3.ZERO, ring * 1.3, 0.2, 1.6), func(): return Vector3.UP * rand(0.6, 1.2), 0.18, {tumble = false, gain = 1.4})
	twinkle(c, 24, 0.0, LIFE - 0.4, PEARL, func(): return around(rand(0.0, TAU)) * ring * rand(0.8, 1.3) + Vector3.UP * rand(0.5, 1.9), 0.45, 0.25)
	shine(c, Vector3.UP, r, SEA.main, func(age): return 0.8 * fade(age / LIFE, 0.06, 0.15))

func rainbow_mist(c: Cast, r: float) -> void:
	const DRAW = 0.9
	const LIFE = 3.0
	var foot := Vector3(0.0, 0.0, r * 0.1)
	var arc_span: float = r * 0.9
	mark(c, 0.0, LIFE, RIPPLES, FOAM, foot, func(_k): return r, func(k): return fade(k, 0.1, 0.25) * 0.5, {count = 3.0, spin = 0.4})
	# An arch of six colours drawn across from one side, standing in mist.
	for i in range(PRISM.size()):
		var far: float = arc_span * (1.0 - 0.075 * i)
		var arch := func(s: float) -> Vector3: return foot + Vector3(-cos(s * PI) * far, sin(s * PI) * far * 1.05, 0.0)
		for seg in range(6):
			var s0: float = seg / 6.0
			var s1: float = (seg + 1) / 6.0
			var tone: Tone = PRISM[i]
			# Short streaks laid end to end along the arch, so it stands square to the camera.
			line(c, s0 * DRAW, LIFE - s0 * DRAW, tone, func(_k): return (arch.call(s0) + arch.call(s1)) * 0.5, func(k): return (arch.call(s1) - arch.call(s0)) * 1.08 * minf(k * (LIFE - s0 * DRAW) / (DRAW / 6.0), 1.0), 0.2, func(k): return fade(k, 0.0, 0.25) * 0.9)
	for side in [-1.0, 1.0]:
		var end: Vector3 = foot + Vector3.RIGHT * side * arc_span * 0.84
		for i in range(12):
			var pos: Vector3 = within(end, 0.9, 0.2, 0.9)
			var size: float = rand(1.2, 2.0)
			glyph(c, rand(0.0, LIFE - 1.6), 1.6, PUFF, SEA if i % 3 == 0 else FOAM, func(k): return pos + Vector3.UP * 0.3 * k, func(k): return size * (0.8 + 0.3 * k), func(k): return fade(k, 0.3, 0.4) * 0.6, {gain = 0.85})
		mark(c, 0.0, LIFE, CAUSTICS, SEA, end, func(_k): return 1.3, func(k): return fade(k, 0.1, 0.25) * 0.8, {count = 5.0, spin = 1.0})
	twinkle(c, 40, 0.3, LIFE - 0.5, PEARL, func(): return foot + Vector3(rand(-arc_span, arc_span), rand(0.2, arc_span), rand(-0.3, 0.3)), 0.45)
	drift(c, 20, DRAW, LIFE - 1.2, 1.2, GLINT, PRISM, func(): return foot + Vector3(rand(-arc_span, arc_span) * 0.8, rand(arc_span * 0.5, arc_span), 0.0), func(): return Vector3.DOWN * rand(0.6, 1.2), 0.4, {tumble = false, gain = 1.6})
	shine(c, foot + Vector3.UP, r * 1.4, FOAM.main, func(age): return 0.7 * fade(age / LIFE, 0.1, 0.25))

func song_of_the_deep(c: Cast, r: float) -> void:
	const LIFE = 3.4
	mark(c, 0.0, LIFE, CAUSTICS, SEA, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2), {count = 6.0, spin = 0.8, gain = 1.2})
	mark(c, 0.0, LIFE, RIPPLES, FOAM, Vector3.ZERO, func(_k): return r, func(k): return fade(k, 0.1, 0.2) * 0.8, {count = 4.0, spin = 0.5, gain = 1.2})
	# A long call: slow rings swelling up out of the water.
	for i in range(5):
		var start: float = i * 0.6
		glyph(c, start, 1.4, BUBBLE, SEA if i % 2 == 0 else FOAM, func(k): return Vector3.UP * (0.4 + 2.2 * k), func(k): return 1.0 + r * 1.6 * k, func(k): return fade(k, 0.15, 0.5) * 0.8, {gain = 1.4})
		disc(c, start, 1.2, SHOCK, SEA, Vector3.ZERO, func(k): return r * 1.1 * out(k), func(k): return (1.0 - k) * 0.6, {band = 0.06})
	for i in range(22):
		var spot: Vector3 = within(Vector3.ZERO, r * 0.85)
		var start: float = rand(0.0, LIFE - 1.5)
		var sway: float = rand(0.0, TAU)
		var size: float = rand(0.5, 0.8)
		var at_fn := func(k: float) -> Vector3: return spot + Vector3.UP * (0.2 + 2.6 * k) + Vector3(sin(k * 6.0 + sway), 0.0, cos(k * 5.0 + sway)) * 0.25
		glyph(c, start, 1.5, NOTE, PEARL if i % 3 == 0 else (SEA if i % 3 == 1 else FOAM), at_fn, func(_k): return size, func(k): return fade(k, 0.15, 0.35), {up = func(k): return Vector3(0.3 * sin(k * 6.0 + sway), 1.0, 0.0), gain = 1.8})
		mark(c, start, 0.6, RIPPLES, FOAM, spot, func(k): return 0.2 + 0.5 * k, func(k): return 1.0 - k, {count = 2.0, spin = 0.0})
	twinkle(c, 24, 0.2, LIFE - 0.5, PEARL, func(): return within(Vector3.ZERO, r * 0.9, 0.3, 2.8), 0.4)
	shine(c, Vector3.UP, r * 1.3, SEA.main, func(age): return (0.7 + 0.2 * sin(age * TAU / 0.6)) * fade(age / LIFE, 0.1, 0.2))

func tear_drop(c: Cast, r: float) -> void:
	const HANG = 0.5
	const FALL = 0.35
	const AFTER = 1.3
	var spot := Vector3(0.0, 0.0, r * 0.1)
	var high: Vector3 = spot + Vector3.UP * 5.0
	var land: float = HANG + FALL
	mark(c, 0.0, land + AFTER, CAUSTICS, SEA, spot, func(_k): return r * 0.9, func(k): return fade(k, 0.1, 0.3) * (0.4 + 0.6 * minf(k * (land + AFTER) / land, 1.0)), {count = 6.0, spin = 1.0})
	var at_fn := func(k: float) -> Vector3:
		var t: float = k * land
		return high + Vector3.UP * 0.05 * sin(t * 12.0) if t < HANG else high.lerp(spot + Vector3.UP * 0.5, pow((t - HANG) / FALL, 2.0))
	# One great drop swells, lets go, and falls.
	glyph(c, 0.0, land, LEAFLET, SEA, at_fn, func(k): return 1.6 * out(minf(k * land / HANG, 1.0)), func(_k): return 1.0, {gain = 1.9, slim = 0.7})
	glyph(c, 0.0, land, LEAFLET, PEARL, func(k): return at_fn.call(k) + Vector3(-0.1, -0.15, 0.05), func(k): return 0.7 * out(minf(k * land / HANG, 1.0)), func(_k): return 0.9, {gain = 1.6, slim = 0.7})
	line(c, HANG, FALL, FOAM, func(k): return at_fn.call((HANG + k * FALL) / land) + Vector3.UP * 1.2, func(_k): return Vector3.UP * 2.0, 0.1, func(k): return k * 0.8)
	hit(c, land, FOAM, spot + Vector3.UP * 0.2, r * 0.7)
	cue(c, land, func(): world.explosion(at(c, spot + Vector3.UP * 0.3), r * 0.4, water_color(), FxBurst.DOME))
	# The splash: a crown of drops, a bead thrown back up, and rings going out and out.
	for i in range(16):
		var way: Vector3 = around(i * TAU / 16.0)
		var drop := func(k: float) -> Vector3: return spot + way * r * 0.5 * k + Vector3.UP * (0.2 + 1.9 * sin(k * PI))
		glyph(c, land, 0.6, LEAFLET, FOAM if i % 2 == 0 else SEA, drop, func(_k): return 0.45, func(k): return 1.0 - k * k, {up = func(k): return heading(drop, k, 1.0), gain = 1.8, slim = 0.6})
	var bead := func(k: float) -> Vector3: return spot + Vector3.UP * (0.3 + 2.6 * sin(k * PI))
	globe(c, "energy", ORB, land + 0.05, 0.7, FOAM, bead, func(_k): return 0.16, func(k): return 1.0 - k * k, {gain = 1.7})
	for i in range(5):
		mark(c, land + i * 0.2, 1.0, RIPPLES, FOAM if i % 2 == 0 else SEA, spot, func(k): return r * (0.2 + 1.0 * k), func(k): return (1.0 - k) * 0.9, {count = 2.0, spin = 0.0, gain = 1.4})
	twinkle(c, 16, land, land + 0.5, PEARL, func(): return within(spot, r * 0.5, 0.3, 2.2), 0.5)
	shine(c, spot + Vector3.UP, r * 1.4, SEA.main, func(age): return 0.4 if age < land else 2.0 * maxf(0.0, 1.0 - (age - land) / 0.8))

func water_mirror(c: Cast, r: float) -> void:
	const LIFE = 3.4
	mark(c, 0.0, LIFE, WINDOW, SEA, Vector3.ZERO, func(_k): return r * 0.95, func(k): return fade(k, 0.05, 0.2), {count = 12.0, spin = 0.6, gain = 1.4})
	disc(c, 0.0, LIFE, GLOW, PEARL, Vector3.ZERO, func(_k): return r * 0.85, func(k): return fade(k, 0.15, 0.2) * 0.35)
	mark(c, 0.0, LIFE, CAUSTICS, FOAM, Vector3.ZERO, func(_k): return r * 0.85, func(k): return fade(k, 0.15, 0.2) * 0.35, {count = 5.0, spin = 0.5})
	# A moon and stars hang over it, and their doubles lie in it.
	var moon := Vector3(-0.6, 2.8, 0.0)
	glyph(c, 0.2, LIFE - 0.2, SICKLE, MOON, func(k): return moon + Vector3.UP * 0.06 * sin(k * 8.0), func(k): return 1.3 * overshoot(minf(k * 5.0, 1.0)), func(k): return fade(k, 0.05, 0.15), {gain = 1.9})
	mark_placed(c, 0.2, LIFE - 0.2, CORONA, MOON, func(k): return lay(Vector3(moon.x, 0.05, 0.9 + 0.05 * sin(k * 12.0)), 0.7), func(k): return fade(k, 0.1, 0.15) * (0.7 + 0.2 * sin(k * 30.0)), {spin = 2.0, count = 8.0, gain = 1.5})
	for i in range(9):
		var star := Vector3(rand(-r, r) * 0.7, rand(1.6, 3.2), rand(-0.4, 0.4))
		var start: float = 0.3 + i * 0.12
		var glimmer: float = rand(0.0, TAU)
		glyph(c, start, LIFE - start, GLINT, PEARL, func(_k): return star, func(k): return 0.6 + 0.2 * sin(k * 20.0 + glimmer), func(k): return fade(k, 0.05, 0.15), {gain = 1.7})
		var below := Vector3(star.x, 0.06, star.y * 0.35 - 0.2)
		disc(c, start, LIFE - start, GLOW, PEARL, func(k): return lay(below, 0.22 + 0.05 * sin(k * 25.0 + glimmer)), func(k): return fade(k, 0.05, 0.15) * 0.9, {gain = 1.5})
	for i in range(7):
		mark(c, rand(0.4, LIFE - 1.0), 1.0, RIPPLES, FOAM, within(Vector3.ZERO, r * 0.7), func(k): return 0.3 + 1.1 * k, func(k): return (1.0 - k) * 0.6, {count = 2.0, spin = 0.0})
	shine(c, Vector3.UP, r * 1.2, MOON.main, func(age): return 0.6 * fade(age / LIFE, 0.1, 0.2))

func riptide(c: Cast, r: float) -> void:
	const LIFE = 1.6
	var reach: float = r * 1.8
	var half: float = r * 0.7
	disc(c, 0.0, LIFE + 0.4, GLOW, SEA, Vector3(0.0, 0.0, reach * 0.5), func(_k): return 1.0, func(k): return fade(k, 0.1, 0.4) * 0.6, {stretch = Vector3(half, 1.0, reach * 0.5)})
	# Currents running back toward the caster, dragging everything with them.
	for i in range(7):
		var x: float = (i - 3) * half / 3.2
		var wave: float = rand(0.0, TAU)
		var path := func(s: float) -> Vector3: return Vector3(x * (0.4 + 0.6 * s) + 0.3 * sin(s * 9.0 + wave), 0.1, 0.6 + (reach - 0.6) * s)
		var t := 0.0
		while t < LIFE - 0.55:
			ribbon(c, t + i * 0.04, 0.6, 0, SEA if i % 2 == 0 else FOAM, func(s): return path.call(1.0 - s), func(k): return [maxf(0.0, k * 1.4 - 0.45), minf(k * 1.4, 1.0)], 0.55, func(k): return fade(k, 0.1, 0.3), 1.5, 0.4)
			t += 0.3
	for i in range(40):
		var x: float = rand(-half, half)
		var z0: float = rand(reach * 0.4, reach)
		line(c, rand(0.0, LIFE - 0.4), 0.4, FOAM if i % 2 == 0 else SEA, func(k): return Vector3(x * (1.0 - 0.3 * k), 0.15, z0 - 2.4 * k), func(_k): return Vector3.FORWARD * 0.9, 0.06, func(k): return fade(k, 0.2, 0.3))
	for i in range(4):
		mark_placed(c, i * 0.3, 0.8, RIPPLES, FOAM, func(k): return lay(Vector3(0.0, 0.0, reach * (0.95 - 0.75 * k)), half * 1.1), func(k): return fade(k, 0.2, 0.4) * 0.8, {count = 2.0, spin = 0.0, gain = 1.2})
	# What it drags in piles up at the caster's feet.
	var mouth := Vector3(0.0, 0.0, 0.9)
	disc(c, 0.5, LIFE - 0.5, SWIRL, SEA, mouth, func(_k): return 1.4, func(k): return fade(k, 0.2, 0.3), {spin = 9.0, gain = 1.3})
	for i in range(30):
		spark(c, rand(0.5, LIFE - 0.2), rand(0.4, 0.6), FOAM, mouth + Vector3.UP * 0.2, around(rand(0.0, TAU)) * rand(0.5, 2.0) + Vector3.UP * rand(2.0, 5.0), GRAVITY, 0.07, 0.04)
	disc(c, LIFE - 0.2, 0.5, SHOCK, FOAM, mouth, func(k): return r * out(k), func(k): return 1.0 - k, {band = 0.12, gain = 1.3})
	shine(c, Vector3(0.0, 1.0, reach * 0.5), reach, SEA.main, func(age): return 1.0 * fade(age / LIFE, 0.1, 0.2))


# ---- Overload aliases
# C# overloads share a name; GDScript has one function per name. The base merges each set into
# one function that tells the forms apart by their arguments; these other names, which some
# skills use for one form, lead to the same function.

func disc_placed(c: Cast, start: float, life: float, style: int, tone: Tone, place: Callable, alpha: Callable, o: Dictionary = {}) -> void:
	disc(c, start, life, style, tone, place, alpha, o)


func crescent_moving(c: Cast, start: float, life: float, place: Callable, radius: float, arc: float, tone: Tone, thick: float, sweep: float, gain := 1.0) -> void:
	crescent(c, start, life, place, radius, arc, tone, thick, sweep, gain)


func flare_at(c: Cast, start: float, life: float, style: int, tone: Tone, where: Vector3, size: float) -> void:
	flare(c, start, life, style, tone, where, size)


func flare_flash(c: Cast, start: float, life: float, style: int, tone: Tone, where: Vector3, size: float) -> void:
	flare(c, start, life, style, tone, where, size)


func glyph_pop(c: Cast, start: float, life: float, style: int, tone: Tone, pos: Vector3, size: float, gain: float = 1.4) -> void:
	glyph_at(c, start, life, style, tone, pos, size, gain)


func wall_between(c: Cast, start: float, life: float, style: int, tone: Tone, a: Vector3, b: Vector3, height: Callable, alpha: Callable, o: Dictionary = {}) -> void:
	wall(c, start, life, style, tone, a, b, height, alpha, o)
