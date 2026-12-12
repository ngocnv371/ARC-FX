class_name FxSlams
extends RefCounted
## Things out of and onto the ground. Spikes (rock, or ice crystal) thrust up and sink back,
## alone, in a ring across a slam, or racing along a rupture. A ring of spectral shields
## (fx_spectral) pushes out from a point. A smite brings a huge spectral fist (punching down
## from the sky) or hammer (swung down from upright) onto a spot, where it lands as a blast
## throwing up rock.

## How long a spike takes to thrust up, stays up, and takes to sink back.
const SPIKE_RISE := 0.08
const SPIKE_HOLD := 0.4
const SPIKE_SINK := 0.3
const ICE_COLOR := Color(0.6, 0.85, 1.0)
const DUST_COLOR := Color(0.85, 0.7, 0.5)

## How far apart a rupture's spikes come up along it.
const RUPTURE_STEP := 0.5

const SHIELD_HEIGHT := 2.0
## How far a shield's face is tipped up toward the sky (rise over run).
const SHIELD_TIP := 1.1
const SHIELD_COLOR := Color(1.0, 0.8, 0.42)

## Where a fist starts, from the spot: this far back and this high.
const FIST_BACK := 5.0
const FIST_HIGH := 11.0
const FIST_COLOR := Color(1.0, 0.78, 0.35)
const HAMMER_COLOR := Color(0.62, 0.8, 1.0)


class Spike extends FxItem:
	var node: Node3D
	var look: int
	var delay: float
	var height: float
	var base: Vector3


class Ruptured extends FxItem:
	var from: Vector3
	var direction: Vector3
	var length: float
	var half_width: float
	var travel: float
	var next_spike: float
	var side: int


class ShieldSet extends FxItem:
	var shields: Array[Node3D]
	var parts: Array[GeometryInstance3D]
	var centre: Vector3
	var radius: float
	var turn: float


class Smiting extends FxItem:
	var node: Node3D
	var parts: Array[GeometryInstance3D]
	var look: int
	var centre: Vector3
	var facing: Vector3
	var size: float
	var radius: float
	var landed: bool


var kit: FxKit
var world: FxWorld
var _spikes: Array[Spike] = []
var _ruptures: Array[Ruptured] = []
var _rings: Array[ShieldSet] = []
var _smites: Array[Smiting] = []
var _ice_spike_mesh: ArrayMesh = FxCrystalMesh.shard(6)
var _ice_spike_material: ShaderMaterial = null


func _init(kit: FxKit, world: FxWorld) -> void:
	self.kit = kit
	self.world = world


## A slam: a blast (a frost blast for ice, a burst of dust for stone) and a ring of spikes across it.
func slam(centre: Vector3, radius: float, look: int) -> void:
	centre.y = 0.0
	if look == FxSpike.ICE:
		world.explosion(centre, radius, ICE_COLOR, FxBurst.FROST)
	else:
		world.explosion(centre, radius, DUST_COLOR)
	spike_ring(centre, radius, look)


## A few spikes close in and more round the edge, each ring a moment later, leaning outward.
func spike_ring(centre: Vector3, radius: float, look: int) -> void:
	var size := 1.4 if look == FxSpike.ICE else 1.6
	for pair in [[0.35, 0.35], [0.75, 1.0]]:
		var reach: float = pair[0]
		var share: float = pair[1]
		var count := maxi(3, roundi(radius * 2.6 * share))
		var turn := randf() * TAU
		for i in count:
			var way := Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * (i + randf_range(-0.3, 0.3)) / count)
			var at := centre + way * radius * reach * randf_range(0.85, 1.15)
			jut(at, way, size * randf_range(0.7, 1.1) * lerpf(1.15, 0.85, reach), reach * 0.1, look)


## A spike [param height] metres tall thrusting up at [param at] after [param delay] seconds, leaning toward [param lean].
func jut(at: Vector3, lean: Vector3, height: float, delay: float, look: int) -> FxHandle:
	var spike: Spike = null
	for s in _spikes:
		if not s.active and s.look == look:
			spike = s
			break
	if spike == null:
		spike = _make_spike(look)
	spike.begin(delay + SPIKE_RISE + SPIKE_HOLD + SPIKE_SINK)
	spike.delay = delay
	spike.height = height
	spike.base = FxKit.flat(at)
	var basis := Basis(Vector3.UP, randf() * TAU)
	lean = FxKit.flat(lean)
	if lean.length_squared() > 1e-4:
		basis = Basis(Vector3.UP.cross(lean.normalized()).normalized(), randf_range(0.15, 0.45)) * basis
	spike.node.basis = basis.scaled(Vector3.ONE * height)
	spike.node.visible = false
	_tick_spike(spike, 0.0)
	return FxHandle.new(spike)


## A line of rock spikes racing out from [param from] at [code]FxTiming.RUPTURE_SPEED[/code], either side of the line within half of [param width].
func rupture(from: Vector3, direction: Vector3, length: float, width: float) -> FxHandle:
	var ruptured: Ruptured = null
	for r in _ruptures:
		if not r.active:
			ruptured = r
			break
	if ruptured == null:
		ruptured = Ruptured.new()
		_ruptures.append(ruptured)
	ruptured.begin(length / FxTiming.RUPTURE_SPEED + 1.0)
	ruptured.from = FxKit.flat(from)
	ruptured.direction = FxKit.flat(direction).normalized()
	ruptured.length = length
	ruptured.half_width = width * 0.5
	ruptured.travel = 0.0
	ruptured.next_spike = 0.6
	ruptured.side = 1
	return FxHandle.new(ruptured)


func shield_ring(centre: Vector3, count: int, radius: float) -> FxHandle:
	var ring: ShieldSet = null
	for r in _rings:
		if not r.active and r.shields.size() == count:
			ring = r
			break
	if ring == null:
		ring = _make_shield_ring(count)
	ring.begin(FxTiming.SHIELD_LIFE)
	ring.centre = FxKit.flat(centre)
	ring.radius = radius
	ring.turn = randf() * TAU
	for shield in ring.shields:
		shield.visible = true
	_tick_ring(ring, 0.0)
	return FxHandle.new(ring)


func smite(look: int, centre: Vector3, facing: Vector3, radius: float) -> FxHandle:
	var smiting: Smiting = null
	for s in _smites:
		if not s.active and s.look == look:
			smiting = s
			break
	if smiting == null:
		smiting = _make_smite(look)
	smiting.begin(FxTiming.SMITE_FALL + FxTiming.SMITE_LINGER)
	smiting.centre = FxKit.flat(centre)
	smiting.facing = FxKit.flat(facing).normalized() if FxKit.flat(facing).length_squared() > 1e-4 else Vector3.FORWARD
	smiting.radius = radius
	smiting.size = radius * 1.1 if look == FxSmite.FIST else radius * 1.7
	smiting.landed = false
	smiting.node.visible = true
	_tick_smite(smiting, 0.0)
	return FxHandle.new(smiting)


func tick(dt: float) -> void:
	for spike in _spikes:
		if spike.active:
			_tick_spike(spike, dt)
	for ruptured in _ruptures:
		if ruptured.active:
			_tick_rupture(ruptured, dt)
	for ring in _rings:
		if ring.active:
			_tick_ring(ring, dt)
	for smiting in _smites:
		if smiting.active:
			_tick_smite(smiting, dt)


static func _tick_spike(spike: Spike, dt: float) -> void:
	spike.age += dt
	var t := spike.age - spike.delay
	if spike.age >= spike.life:
		spike.active = false
		spike.node.visible = false
		return
	if t < 0.0:
		return
	# Out fast with a little overshoot, then down slower.
	var up: float
	if t < SPIKE_RISE:
		up = sin(t / SPIKE_RISE * PI * 0.6) / sin(PI * 0.6)
	elif t < SPIKE_RISE + SPIKE_HOLD:
		up = 1.0
	else:
		up = 1.0 - smoothstep(0.0, 1.0, (t - SPIKE_RISE - SPIKE_HOLD) / SPIKE_SINK)
	spike.node.visible = true
	spike.node.position = spike.base + Vector3.UP * (up - 1.0) * spike.height


func _tick_rupture(ruptured: Ruptured, dt: float) -> void:
	ruptured.age += dt
	ruptured.travel = minf(ruptured.length, ruptured.travel + FxTiming.RUPTURE_SPEED * dt)
	var side := Vector3.UP.cross(ruptured.direction)
	while ruptured.next_spike <= ruptured.travel:
		var at := ruptured.from + ruptured.direction * ruptured.next_spike \
			+ side * ruptured.side * ruptured.half_width * randf_range(0.05, 0.45)
		var grow := lerpf(0.8, 1.25, ruptured.next_spike / ruptured.length)
		jut(at, ruptured.direction + side * ruptured.side * 0.6, randf_range(0.9, 1.4) * grow, 0.0, FxSpike.STONE)
		ruptured.next_spike += RUPTURE_STEP * randf_range(0.8, 1.2)
		ruptured.side = -ruptured.side
	if ruptured.travel >= ruptured.length or ruptured.age >= ruptured.life:
		ruptured.active = false


static func _tick_ring(ring: ShieldSet, dt: float) -> void:
	ring.age += dt
	if ring.age >= ring.life:
		ring.active = false
		for shield in ring.shields:
			shield.visible = false
		return
	var spread := minf(1.0, ring.age / FxTiming.SHIELD_SPREAD)
	var radius := FxTiming.shield_ring_radius(ring.age, ring.radius)
	var alpha := minf(1.0, ring.age / 0.06) \
		* (1.0 - smoothstep(0.0, 1.0, (ring.age - FxTiming.SHIELD_SPREAD) / (FxTiming.SHIELD_LIFE - FxTiming.SHIELD_SPREAD)))
	var count := ring.shields.size()
	for i in count:
		var way := Vector3.FORWARD.rotated(Vector3.UP, ring.turn + TAU * i / count)
		var shield := ring.shields[i]
		shield.position = ring.centre + way * radius + Vector3.UP * SHIELD_HEIGHT * 0.5
		# Faced outward and tipped back, so the high camera sees their faces rather than their rims.
		shield.look_at(shield.position + way + Vector3.UP * SHIELD_TIP, Vector3.UP)
		shield.scale = Vector3.ONE * lerpf(0.8, 1.15, spread)
	for part in ring.parts:
		part.set_instance_shader_parameter("uAlpha", alpha)


func _tick_smite(smiting: Smiting, dt: float) -> void:
	smiting.age += dt
	if smiting.age >= smiting.life:
		smiting.active = false
		smiting.node.visible = false
		return
	var fall := minf(1.0, smiting.age / FxTiming.SMITE_FALL)
	# It gathers speed all the way down.
	var k := fall * fall * fall
	var after := maxf(0.0, smiting.age - FxTiming.SMITE_FALL) / FxTiming.SMITE_LINGER
	var yaw := Basis(Vector3.UP, atan2(-smiting.facing.x, -smiting.facing.z))
	if smiting.look == FxSmite.FIST:
		# Punching down along a slant from high behind the spot, the arm trailing back up it.
		var start := smiting.centre - smiting.facing * FIST_BACK + Vector3.UP * FIST_HIGH
		var travel := (smiting.centre - start).normalized()
		var at := start.lerp(smiting.centre, k) + Vector3.DOWN * after * 0.6
		var tilt := Basis(yaw.x, acos(clampf(-travel.y, -1.0, 1.0)))
		smiting.node.basis = (tilt * yaw).scaled(Vector3.ONE * smiting.size)
		smiting.node.position = at
	else:
		# Swung down from leaning back past upright, about the end of its haft behind the spot.
		var pivot := smiting.centre - smiting.facing * smiting.size + Vector3.UP * smiting.size * 0.12
		var swing := lerpf(-0.4, PI * 0.5, k)
		smiting.node.basis = (Basis(yaw.x, -swing) * yaw).scaled(Vector3.ONE * smiting.size)
		smiting.node.position = pivot
	var alpha := minf(1.0, smiting.age / 0.1) * (1.0 - smoothstep(0.0, 1.0, after))
	var flash := maxf(0.0, 1.0 - after * 3.0) if smiting.landed else 0.0
	for part in smiting.parts:
		part.set_instance_shader_parameter("uAlpha", alpha)
		part.set_instance_shader_parameter("uImpact", flash)
	if smiting.landed or fall < 1.0:
		return
	smiting.landed = true
	var hammer := smiting.look == FxSmite.HAMMER
	world.explosion(smiting.centre, smiting.radius, HAMMER_COLOR if hammer else FIST_COLOR, FxBurst.LIGHTNING if hammer else FxBurst.DOME)
	spike_ring(smiting.centre, smiting.radius * 0.85, FxSpike.STONE)


func _make_spike(look: int) -> Spike:
	var node: Node3D
	if look == FxSpike.ICE:
		if _ice_spike_material == null:
			_ice_spike_material = FxKit.crystal(ICE_COLOR, Color(0.9, 0.98, 1.0), 0.8)
		node = FxKit.upright(FxKit.wrap(FxKit.mesh(_ice_spike_mesh, _ice_spike_material)), 0.45)
	else:
		node = FxKit.upright(FxModels.rock_spike_or_fallback(), 0.45)
	kit.parent.add_child(node)
	var spike := Spike.new()
	spike.node = node
	spike.look = look
	_spikes.append(spike)
	return spike


func _make_shield_ring(count: int) -> ShieldSet:
	var shields: Array[Node3D] = []
	shields.resize(count)
	var parts: Array[GeometryInstance3D] = []
	var material := FxKit.spectral(SHIELD_COLOR)
	for i in count:
		var shield := Node3D.new()
		shield.add_child(FxKit.facing(FxModels.shield_or_fallback(), SHIELD_HEIGHT))
		parts.append_array(FxKit.paint(shield, material))
		shield.visible = false
		kit.parent.add_child(shield)
		shields[i] = shield
	var ring := ShieldSet.new()
	ring.shields = shields
	ring.parts = parts
	_rings.append(ring)
	return ring


func _make_smite(look: int) -> Smiting:
	var node := Node3D.new()
	node.visible = false
	node.add_child(_build_fist() if look == FxSmite.FIST else _build_hammer())
	var material: ShaderMaterial = FxKit.spectral(FIST_COLOR if look == FxSmite.FIST else HAMMER_COLOR)
	if look == FxSmite.FIST:
		# The forearm fades out above the gauntlet's cuff, so the fist is what reads.
		material.set_shader_parameter("uFadeFrom", FxProps.FIST_FADE.x)
		material.set_shader_parameter("uFadeTo", FxProps.FIST_FADE.y)
	var parts := FxKit.paint(node, material)
	kit.parent.add_child(node)
	var smiting := Smiting.new()
	smiting.node = node
	smiting.parts = parts
	smiting.look = look
	_smites.append(smiting)
	return smiting


## A clenched fist about a metre across, knuckles down on the origin and the forearm rising
## from it along +Y, the fingers curled toward -Z (the way it faces): [code]FxProps.fist[/code].
static func _build_fist() -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = FxProps.fist()
	return FxKit.wrap(mi)


## A war hammer a metre long, the end of its haft on the origin and the head at +Y, lying
## along Z: the smite swings it down about X, so a face (the one at -Z) is what lands.
static func _build_hammer() -> Node3D:
	var model: Node3D = FxModels.hammer.call() if FxModels.hammer.is_valid() else null
	if model == null:
		var mi := MeshInstance3D.new()
		mi.mesh = FxProps.hammer()
		return FxKit.wrap(mi)
	var hammer: Node3D = FxKit.upright(model, 0.0)
	# The model's head may be at either end of its haft: put it at the top.
	if FxKit.head_low(hammer):
		var flip := Node3D.new()
		flip.basis = Basis(Vector3.RIGHT, PI)
		flip.position = Vector3.UP
		flip.add_child(hammer)
		hammer = Node3D.new()
		hammer.add_child(flip)
	# And its head may lie across the swing: turn it to lie along it.
	if not FxKit.head_across(hammer):
		return hammer
	var turn := Node3D.new()
	turn.basis = Basis(Vector3.UP, PI / 2.0)
	turn.add_child(hammer)
	var holder := Node3D.new()
	holder.add_child(turn)
	return holder
