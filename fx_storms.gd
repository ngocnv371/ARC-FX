class_name FxStorms
extends RefCounted
## The crackling things: a storm orb (a big crackling clump of lightning, drawn as a spark's is
## by fx_spark, over a glow marking its reach), a frost bomb (a crystal cluster rising out of
## hoarfrost, spinning faster and glowing brighter until it bursts) and a nova (two rings racing
## out over a globe of lightning, jagged bolts arcing round the rim as they land).

const ORB_HEIGHT := 2.0
## The side of the orb's camera-facing quad; its tendrils reach 0.3 to 0.5 of it from the heart.
const ORB_SIZE := 2.6
const ORB_COLOR := Color(0.45, 0.65, 1.0)

## How big a bomb's crystal cluster is drawn (the mesh is about a quarter metre tall).
const BOMB_SIZE := 6.0
const BOMB_COLOR := Color(0.55, 0.85, 1.0)

## The ground plane reaches this far past a nova's ring, so its crackle isn't clipped.
const NOVA_PLANE := 1.25
const NOVA_STYLE := 5
const NOVA_COLOR := Color(0.45, 0.7, 1.0)


class Orb extends FxItem:
	var node: Node3D
	var clump: MeshInstance3D
	var light: OmniLight3D
	var centre: Vector3
	var heart: Vector3


class Bomb extends FxItem:
	var node: Node3D
	var crystal: MeshInstance3D
	var material: ShaderMaterial
	var halo: MeshInstance3D
	var light: OmniLight3D
	var centre: Vector3
	var radius: float
	var turn: float
	var burst: bool

	func stop() -> void:
		burst = false
		life = age


class Ring extends FxItem:
	var ground: MeshInstance3D
	var material: ShaderMaterial
	var globe: MeshInstance3D
	var globe_material: ShaderMaterial
	var centre: Vector3
	var radius: float
	var arced: bool


var kit: FxKit
var world: FxWorld
var _orbs: Array[Orb] = []
var _bombs: Array[Bomb] = []
var _novas: Array[Ring] = []
var _bomb_halo_material := FxKit.glow(Color(0.3, 0.65, 1.0, 0.2))
var _bomb_mesh: ArrayMesh = FxCrystalMesh.cluster()


func _init(kit: FxKit, world: FxWorld) -> void:
	self.kit = kit
	self.world = world


func storm_orb(centre: Vector3, radius: float, life: float) -> FxOrb:
	var orb: Orb = null
	for o in _orbs:
		if not o.active:
			orb = o
			break
	if orb == null:
		orb = _make_orb()
	orb.begin(life)
	orb.centre = Vector3(centre.x, 0.0, centre.z)
	orb.node.visible = true
	# fx_spark takes its pattern from the way the node faces, so each orb crackles its own way.
	orb.node.rotation = Vector3(0.0, randf() * TAU, 0.0)
	world.patch(orb.centre, radius, life, ORB_COLOR)
	_tick_orb(orb, 0.0)
	return FxOrb.new(FxHandle.new(orb))


func frost_bomb(centre: Vector3, radius: float, fuse: float) -> FxHandle:
	var bomb: Bomb = null
	for b in _bombs:
		if not b.active:
			bomb = b
			break
	if bomb == null:
		bomb = _make_bomb()
	bomb.begin(fuse)
	bomb.centre = Vector3(centre.x, 0.0, centre.z)
	bomb.radius = radius
	bomb.burst = true
	bomb.turn = randf() * TAU
	bomb.node.visible = true
	world.patch(bomb.centre, radius, fuse, BOMB_COLOR, FxGround.FROST)
	_tick_bomb(bomb, 0.0)
	return FxHandle.new(bomb)


func nova(centre: Vector3, radius: float) -> FxHandle:
	var ring: Ring = null
	for n in _novas:
		if not n.active:
			ring = n
			break
	if ring == null:
		ring = _make_nova()
	ring.begin(FxTiming.NOVA_LIFE)
	ring.centre = Vector3(centre.x, 0.0, centre.z)
	ring.radius = radius
	ring.arced = false
	var extent := radius * NOVA_PLANE
	ring.ground.position = ring.centre + Vector3.UP * FxKit.GROUND_LIFT
	ring.ground.scale = Vector3(extent, 1.0, extent)
	ring.material.set_shader_parameter("uExtent", Vector2(extent, extent))
	ring.material.set_shader_parameter("uRings", Vector3(FxTiming.NOVA_INNER / NOVA_PLANE, 1.0 / NOVA_PLANE, FxTiming.NOVA_BAND / extent))
	ring.ground.visible = true
	ring.globe.visible = true
	_tick_nova(ring, 0.0)
	return FxHandle.new(ring)


func tick(dt: float) -> void:
	for ring in _novas:
		if ring.active:
			_tick_nova(ring, dt)
	for orb in _orbs:
		if orb.active:
			_tick_orb(orb, dt)
	for bomb in _bombs:
		if bomb.active:
			_tick_bomb(bomb, dt)


func _tick_orb(orb: Orb, dt: float) -> void:
	orb.age += dt
	if orb.age >= orb.life:
		orb.active = false
		orb.node.visible = false
		return
	# Swells in, bobs and flickers while it lasts, and shrinks away at the end.
	var size := ORB_SIZE * clampf(minf(orb.age / 0.25, (orb.life - orb.age) / 0.3), 0.0, 1.0)
	var height := ORB_HEIGHT + 0.12 * sin(orb.age * 3.0)
	orb.heart = orb.centre + Vector3.UP * height
	orb.node.position = orb.heart
	# A slight throb, so it reads as live rather than a still picture.
	orb.clump.scale = Vector3.ONE * size * randf_range(0.93, 1.05)
	orb.light.light_energy = randf_range(1.6, 2.4) * size / ORB_SIZE
	FxKit.pool(orb.light, 0.35)


func _tick_bomb(bomb: Bomb, dt: float) -> void:
	bomb.age += dt
	if bomb.age >= bomb.life:
		bomb.active = false
		bomb.node.visible = false
		if bomb.burst:
			world.explosion(bomb.centre, bomb.radius, BOMB_COLOR, FxBurst.FROST)
		return
	# Rises out of the ground, then spins faster and glows brighter as the fuse burns down,
	# and shivers for the last moments before it bursts.
	var charge := bomb.age / bomb.life
	var rise := clampf(bomb.age / 0.2, 0.0, 1.0)
	bomb.turn += dt * lerpf(0.6, 7.0, charge * charge)
	var shiver := (charge - 0.75) * 0.6 if charge > 0.75 else 0.0
	var jitter := Vector3(randf_range(-shiver, shiver), 0.0, randf_range(-shiver, shiver))
	var size := BOMB_SIZE * rise * (1.0 + 0.12 * charge)
	bomb.node.position = bomb.centre + jitter + Vector3.UP * (size * 0.17)
	bomb.crystal.scale = Vector3.ONE * size
	bomb.crystal.rotation = Vector3(0.0, bomb.turn, 0.0)
	# Throbs quicker as it charges.
	var throb := 0.5 + 0.5 * sin(bomb.age * lerpf(6.0, 30.0, charge))
	bomb.material.set_shader_parameter("uGlow", lerpf(0.15, 0.8, charge) + 0.2 * throb * charge)
	bomb.halo.scale = Vector3.ONE * size * 0.22 * (1.0 + 0.6 * charge + 0.15 * throb)
	bomb.light.light_energy = rise * lerpf(0.8, 4.0, charge * charge) * (0.85 + 0.3 * throb)
	FxKit.pool(bomb.light, 0.3)


func _tick_nova(ring: Ring, dt: float) -> void:
	ring.age += dt
	if ring.age >= ring.life:
		ring.active = false
		ring.ground.visible = false
		ring.globe.visible = false
		return
	ring.material.set_shader_parameter("uAge", ring.age)
	FxExplosions.place_globe(ring.globe, ring.globe_material, ring.centre, ring.radius, ring.age, FxBurst.LIGHTNING)
	var spent := 1.0 - ring.age / FxTiming.NOVA_LIFE
	Fx.light(ring.centre + Vector3.UP * 0.8, ring.radius * 1.6 + 1.0, NOVA_COLOR, 1.4 * spent * spent)

	# Once the ring lands, jagged bolts arc round its rim for a moment.
	if ring.age < FxTiming.NOVA_SPREAD or ring.arced:
		return
	ring.arced = true
	var count := maxi(10, roundi(TAU * ring.radius / 1.1))
	var turn := randf() * TAU
	# Lines are drawn LIFT above their ends: this keeps them just off the ground.
	var low := Vector3.UP * (0.3 - FxLines.LIFT)
	var segments := []
	segments.resize(count)
	for i in count:
		var a := Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * i / count) * (ring.radius - randf_range(0.0, 0.4))
		var b := Vector3.FORWARD.rotated(Vector3.UP, turn + TAU * (i + 1) / count) * (ring.radius - randf_range(0.0, 0.4))
		segments[i] = [ring.centre + a + low, ring.centre + b + low]
	world.lightning(segments, 0.3)


func _make_orb() -> Orb:
	var node := Node3D.new()
	# fx_spark turns its quad to the camera and draws the clump on it, as for a spark in flight.
	var clump := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	clump.mesh = quad
	clump.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clump.material_override = FxKit.shader("spark")
	var light := OmniLight3D.new()
	light.light_color = ORB_COLOR
	light.omni_range = 6.0
	light.shadow_enabled = false
	node.add_child(clump)
	node.add_child(light)
	kit.parent.add_child(node)
	var orb := Orb.new()
	orb.node = node
	orb.clump = clump
	orb.light = light
	_orbs.append(orb)
	return orb


func _make_bomb() -> Bomb:
	var node := Node3D.new()
	var material := FxKit.crystal(BOMB_COLOR, Color(0.9, 0.98, 1.0), 0.8)
	var crystal := MeshInstance3D.new()
	crystal.mesh = _bomb_mesh
	crystal.material_override = material
	var halo := FxKit.mesh(kit.orb, _bomb_halo_material)
	var light := OmniLight3D.new()
	light.light_color = BOMB_COLOR
	light.omni_range = 5.0
	light.shadow_enabled = false
	node.add_child(crystal)
	node.add_child(halo)
	node.add_child(light)
	kit.parent.add_child(node)
	var bomb := Bomb.new()
	bomb.node = node
	bomb.crystal = crystal
	bomb.material = material
	bomb.halo = halo
	bomb.light = light
	_bombs.append(bomb)
	return bomb


func _make_nova() -> Ring:
	var material := FxKit.ground_material(NOVA_STYLE, NOVA_COLOR)
	material.set_shader_parameter("uLife", FxTiming.NOVA_LIFE)
	material.set_shader_parameter("uSpread", FxTiming.NOVA_SPREAD)
	var globe_material := FxKit.shader("sparkball")
	globe_material.set_shader_parameter("uColor", FxKit.rgb(NOVA_COLOR))
	var globe := FxKit.mesh(kit.globe, globe_material)
	kit.parent.add_child(globe)
	var ring := Ring.new()
	ring.ground = kit.plane(material)
	ring.material = material
	ring.globe = globe
	ring.globe_material = globe_material
	_novas.append(ring)
	return ring
