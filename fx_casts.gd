class_name FxCasts
extends RefCounted
## What casters call on themselves and others: a meteor (a burning rock that falls slanting out of
## the sky and lands as a fire blast over burning ground; any warning on the ground is the game's), a heal
## (motes spiralling up round someone through a band of light washing up their body, over a
## glow at their feet) and a barrier (a bubble of light, fx_barrier, round someone that ripples
## where it is hit and bursts when it breaks).

## Where a meteor starts, back from and above where it lands.
const METEOR_FROM := Vector3(-4.0, 12.0, -2.5)
const METEOR_ROCK := Color(0.07, 0.04, 0.03)
const METEOR_EMBER := Color(1.0, 0.42, 0.08)
## How long burning ground smoulders where a meteor landed.
const METEOR_BURN := 2.5

## How long a heal plays, how many motes rise in it and how high its band of light climbs.
const HEAL_LIFE := 1.2
const HEAL_MOTES := 16
const HEAL_HEIGHT := 2.1

## How long a barrier takes to swell in, to fade, and to burst when it breaks; how high its centre sits as a share of its radius.
const BARRIER_IN := 0.2
const BARRIER_OUT := 0.25
const BARRIER_LIFT := 0.55


class Meteor extends FxItem:
	var rock: MeshInstance3D
	var flame: FxShot
	var at: Vector3
	var from: Vector3
	var radius: float
	var tumble: Vector3


class Heal extends FxItem:
	var node: Node3D
	var band: MeshInstance3D
	var motes: Array[MeshInstance3D]
	var material: ShaderMaterial
	var band_material: ShaderMaterial
	var follow: Node3D = null
	var at: Vector3
	var color: Color
	var size: float
	var phase := PackedFloat32Array()
	var delay := PackedFloat32Array()
	var reach := PackedFloat32Array()

	func _init() -> void:
		phase.resize(HEAL_MOTES)
		delay.resize(HEAL_MOTES)
		reach.resize(HEAL_MOTES)


class Bubble extends FxItem:
	var shell: MeshInstance3D
	var material: ShaderMaterial
	var follow: Node3D = null
	var at: Vector3
	var color: Color
	var radius: float
	var fading := -1.0
	var broken: bool
	var hits := PackedVector4Array([Vector4(0.0, 1.0, 0.0, 9.0), Vector4(0.0, 1.0, 0.0, 9.0), Vector4(0.0, 1.0, 0.0, 9.0), Vector4(0.0, 1.0, 0.0, 9.0)])
	var next_hit: int

	# A barrier fades rather than vanishing (or bursts, if broken).
	func stop() -> void:
		if fading < 0.0:
			fading = 0.0


var kit: FxKit
var world: FxWorld
var _meteors: Array[Meteor] = []
var _heals: Array[Heal] = []
var _bubbles: Array[Bubble] = []
# Few faces, flat shaded by fx_crystal, so it reads as a lump of rock.
var _rock_mesh: SphereMesh
var _band_mesh: CylinderMesh
var _bubble_mesh: SphereMesh


func _init(kit: FxKit, world: FxWorld) -> void:
	self.kit = kit
	self.world = world
	_rock_mesh = SphereMesh.new()
	_rock_mesh.radius = 1.0
	_rock_mesh.height = 2.0
	_rock_mesh.radial_segments = 7
	_rock_mesh.rings = 4
	_band_mesh = CylinderMesh.new()
	_band_mesh.top_radius = 1.0
	_band_mesh.bottom_radius = 1.0
	_band_mesh.height = 1.0
	_band_mesh.radial_segments = 24
	_band_mesh.rings = 1
	_band_mesh.cap_top = false
	_band_mesh.cap_bottom = false
	_bubble_mesh = SphereMesh.new()
	_bubble_mesh.radius = 1.0
	_bubble_mesh.height = 2.0
	_bubble_mesh.radial_segments = 48
	_bubble_mesh.rings = 24


func spawn_meteor(at: Vector3, radius: float) -> FxHandle:
	var meteor: Meteor = null
	for m in _meteors:
		if not m.active:
			meteor = m
			break
	if meteor == null:
		meteor = _make_meteor()
	meteor.begin(FxTiming.METEOR_FALL)
	meteor.at = Vector3(at.x, 0.0, at.z)
	meteor.radius = radius
	# Each falls from a slightly different way, tumbling its own way.
	meteor.from = meteor.at + METEOR_FROM.rotated(Vector3.UP, randf_range(-0.35, 0.35))
	meteor.tumble = FxKit.random_direction() * 7.0
	meteor.rock.visible = true
	meteor.flame = world.shot(FxShotLook.FIREBALL)
	_tick_meteor(meteor, 0.0)
	return FxHandle.new(meteor)


func spawn_heal(follow: Node3D, at: Vector3, color: Color, size: float) -> FxHandle:
	var heal: Heal = null
	for h in _heals:
		if not h.active:
			heal = h
			break
	if heal == null:
		heal = _make_heal()
	heal.begin(HEAL_LIFE)
	heal.follow = follow
	var where := follow.position if follow != null else at
	heal.at = Vector3(where.x, 0.0, where.z)
	heal.size = size
	if heal.color != color:
		heal.color = color
		heal.material.set_shader_parameter("uColor", FxKit.rgb(color))
		heal.band_material.set_shader_parameter("uColor", FxKit.rgb(color))
	for i in HEAL_MOTES:
		heal.phase[i] = TAU * i / HEAL_MOTES + randf_range(-0.2, 0.2)
		heal.delay[i] = randf_range(0.0, 0.35)
		heal.reach[i] = randf_range(0.45, 0.75)
	heal.node.visible = true
	world.patch(heal.at, 1.1 * size, HEAL_LIFE * 0.8, color)
	_tick_heal(heal, 0.0)
	return FxHandle.new(heal)


func spawn_barrier(follow: Node3D, at: Vector3, radius: float, life: float, color: Color) -> FxBarrier:
	var bubble: Bubble = null
	for b in _bubbles:
		if not b.active:
			bubble = b
			break
	if bubble == null:
		bubble = _make_bubble()
	bubble.begin(life)
	bubble.follow = follow
	var where := follow.position if follow != null else at
	bubble.at = Vector3(where.x, 0.0, where.z)
	bubble.radius = radius
	bubble.fading = -1.0
	bubble.broken = false
	bubble.next_hit = 0
	for i in bubble.hits.size():
		bubble.hits[i] = Vector4(0.0, 1.0, 0.0, 9.0)
	if bubble.color != color:
		bubble.color = color
		bubble.material.set_shader_parameter("uColor", FxKit.rgb(color))
	bubble.shell.visible = true
	_tick_bubble(bubble, 0.0)
	return FxBarrier.new(FxHandle.new(bubble))


static func hit(bubble: Bubble, from: Vector3) -> void:
	var centre := bubble.shell.position
	var way := from - centre
	# From straight above or inside: strike the crown.
	way = way.normalized() if way.length_squared() > 1e-4 else Vector3.UP
	bubble.hits[bubble.next_hit] = Vector4(way.x, way.y, way.z, 0.0)
	bubble.next_hit = (bubble.next_hit + 1) % bubble.hits.size()


func tick(dt: float) -> void:
	for meteor in _meteors:
		if meteor.active:
			_tick_meteor(meteor, dt)
	for heal in _heals:
		if heal.active:
			_tick_heal(heal, dt)
	for bubble in _bubbles:
		if bubble.active:
			_tick_bubble(bubble, dt)


func _tick_meteor(meteor: Meteor, dt: float) -> void:
	meteor.age += dt
	if meteor.age >= meteor.life:
		meteor.active = false
		meteor.rock.visible = false
		meteor.flame.release()
		# Stopped early (called off): it simply goes.
		if meteor.age < FxTiming.METEOR_FALL - 1e-3:
			return
		world.explosion(meteor.at, meteor.radius, FxTheme.fire_light(), FxBurst.FIRE)
		world.patch(meteor.at, meteor.radius * 0.75, METEOR_BURN, FxTheme.fire_light(), FxGround.FIRE)
		return
	# Falls faster as it comes: eased in, so it hangs a moment high up and then slams down.
	var u := meteor.age / FxTiming.METEOR_FALL
	var fall := pow(u, 1.7)
	var position := meteor.from.lerp(meteor.at, fall)
	var velocity := (meteor.at - meteor.from) * (1.7 * pow(maxf(u, 0.05), 0.7) / FxTiming.METEOR_FALL)
	var size := clampf(meteor.radius / 3.0, 0.6, 2.0)
	meteor.flame.place(position, velocity, 2.2 * size, clampf(meteor.age / 0.15, 0.0, 1.0))
	meteor.rock.position = position
	meteor.rock.rotation = meteor.tumble * meteor.age
	meteor.rock.scale = Vector3.ONE * 0.42 * size


func _tick_heal(heal: Heal, dt: float) -> void:
	heal.age += dt
	if heal.age >= heal.life:
		heal.active = false
		heal.node.visible = false
		return
	if heal.follow != null and is_instance_valid(heal.follow):
		heal.at = Vector3(heal.follow.position.x, 0.0, heal.follow.position.z)
	heal.node.position = heal.at
	var u := heal.age / heal.life
	var size := heal.size

	# The band washes up the body, easing out, and thins as it goes.
	var climb := 1.0 - (1.0 - u) * (1.0 - u)
	heal.band.position = Vector3.UP * (0.1 + climb * HEAL_HEIGHT * 0.7) * size + Vector3.UP * 0.25 * size
	heal.band.scale = Vector3(0.7 * size * (1.0 - 0.25 * climb), 0.5 * size, 0.7 * size * (1.0 - 0.25 * climb))
	heal.band.set_instance_shader_parameter("uAlpha", 1.5 * clampf(heal.age / 0.1, 0.0, 1.0) * (1.0 - u) * (1.0 - u))

	# Motes spiral up, drawing in toward the body as they rise, then wink out at the top.
	for i in HEAL_MOTES:
		var mote := heal.motes[i]
		var t := (heal.age - heal.delay[i]) / (heal.life - heal.delay[i])
		if t <= 0.0:
			mote.visible = false
			continue
		mote.visible = true
		var angle := heal.phase[i] + t * 3.2
		var reach := heal.reach[i] * (1.0 - 0.45 * t) * size
		var height := (0.1 + t * HEAL_HEIGHT) * size
		mote.position = Vector3(sin(angle) * reach, height, cos(angle) * reach)
		var twinkle := 0.75 + 0.25 * sin(heal.age * 22.0 + i * 1.7)
		mote.scale = Vector3.ONE * 0.45 * size * (1.0 - 0.5 * t)
		mote.set_instance_shader_parameter("uAlpha", clampf(t / 0.12, 0.0, 1.0) * (1.0 - t * t) * twinkle)
	Fx.light(heal.at + Vector3.UP * 0.8, 2.5 * size, heal.color, 0.6 * (1.0 - u))


func _tick_bubble(bubble: Bubble, dt: float) -> void:
	bubble.age += dt
	# Running out of life or told to stop: fade (or burst) rather than vanish.
	if bubble.age >= bubble.life and bubble.fading < 0.0:
		bubble.fading = 0.0
	if bubble.fading >= 0.0:
		bubble.fading += dt
	if bubble.follow != null and is_instance_valid(bubble.follow):
		bubble.at = Vector3(bubble.follow.position.x, 0.0, bubble.follow.position.z)

	if bubble.broken and bubble.fading >= 0.0:
		# It gives way at once: a burst of its colour in its place.
		world.explosion(bubble.at, bubble.radius * 1.1, bubble.color, FxBurst.DOME)
		_end(bubble)
		return
	if bubble.fading >= BARRIER_OUT:
		_end(bubble)
		return

	# Swells in with a little overshoot; shrinks a touch as it fades.
	var swell := clampf(bubble.age / BARRIER_IN, 0.0, 1.0)
	var pop := 1.0 + 0.12 * sin(swell * PI)
	var fade := 1.0 - bubble.fading / BARRIER_OUT if bubble.fading >= 0.0 else 1.0
	var radius := bubble.radius * swell * pop * (0.9 + 0.1 * fade)
	bubble.shell.position = bubble.at + Vector3.UP * bubble.radius * BARRIER_LIFT
	bubble.shell.scale = Vector3.ONE * maxf(radius, 0.01)
	bubble.material.set_shader_parameter("uAlpha", minf(swell * 1.5, 1.0) * fade)

	# Hits age; the latest is brightest.
	var lit := 0.0
	for i in bubble.hits.size():
		var h := bubble.hits[i]
		h.w += dt
		bubble.hits[i] = h
		if h.w < 0.3:
			lit = maxf(lit, 1.0 - h.w / 0.3)
	bubble.material.set_shader_parameter("uHits", bubble.hits)
	Fx.light(bubble.shell.position, bubble.radius * 1.6, bubble.color, (0.25 + 0.9 * lit) * fade * swell)


static func _end(bubble: Bubble) -> void:
	bubble.active = false
	bubble.shell.visible = false


func _make_meteor() -> Meteor:
	var rock := FxKit.mesh(_rock_mesh, FxKit.crystal(METEOR_ROCK, METEOR_EMBER, 0.9, 0.35))
	rock.visible = false
	kit.parent.add_child(rock)
	var meteor := Meteor.new()
	meteor.rock = rock
	_meteors.append(meteor)
	return meteor


func _make_heal() -> Heal:
	var node := Node3D.new()
	node.visible = false
	var material := FxKit.shader("mote")
	var band_material := FxKit.shader("rise")
	var band := FxKit.mesh(_band_mesh, band_material)
	node.add_child(band)
	var motes: Array[MeshInstance3D] = []
	motes.resize(HEAL_MOTES)
	for i in HEAL_MOTES:
		motes[i] = FxKit.mesh(kit.quad, material)
		node.add_child(motes[i])
	kit.parent.add_child(node)
	var heal := Heal.new()
	heal.node = node
	heal.band = band
	heal.motes = motes
	heal.material = material
	heal.band_material = band_material
	heal.color = Color.TRANSPARENT
	_heals.append(heal)
	return heal


func _make_bubble() -> Bubble:
	var material := FxKit.shader("barrier")
	var shell := FxKit.mesh(_bubble_mesh, material)
	shell.visible = false
	kit.parent.add_child(shell)
	var bubble := Bubble.new()
	bubble.shell = shell
	bubble.material = material
	bubble.color = Color.TRANSPARENT
	_bubbles.append(bubble)
	return bubble
