class_name FxShrines
extends RefCounted
## Pooled shrines: a stone pillar ([code]FxProps.shrine[/code], fx_crystal) cradling a gem of
## what the shrine gives, hanging and turning in a column of light (fx_column) with motes (fx_mote)
## drifting up round it, over the sigil of what it does ([FxSigils]). Taken, the gem
## breaks in a burst, its light streams into the taker as a heal, and the stone stands dark.

## How many motes drift up round a charged shrine, and how long each takes to rise.
const MOTE_COUNT := 12
const MOTE_RISE := 2.4
## How many sparks of light stream into the taker.
const SPARK_COUNT := 14
## How big the gem is drawn (the shard mesh is about 0.4 metres tall).
const GEM_SCALE := 1.7
## How tall the column of light stands above the gem, and how wide it is.
const COLUMN_HEIGHT := 4.5
const COLUMN_RADIUS := 0.3
## How wide the sigil under a shrine is, and how often it is renewed.
const SIGIL_RADIUS := 1.7
const SIGIL_EVERY := 0.2
## How long a taken shrine takes to go dark.
const DARKEN := 0.9
## The stone, and the dull glint it is left with once spent.
const STONE := Color(0.24, 0.23, 0.26)
const SPENT := Color(0.3, 0.3, 0.34)


class Shrine extends FxItem:
	var root: Node3D
	var pillar: MeshInstance3D
	var gem: MeshInstance3D
	var halo: MeshInstance3D
	var column: MeshInstance3D
	var motes: Array[MeshInstance3D]
	var sparks: Array[MeshInstance3D]
	var pillar_material: ShaderMaterial
	var gem_material: ShaderMaterial
	var glow_material: ShaderMaterial
	var column_material: ShaderMaterial
	var sigil: int
	var color: Color
	var size: float
	var next_sigil: float
	var taker: Node3D = null
	var taker_at: Vector3
	var boon: float
	var taken_at: float
	var burst: bool
	var arrived: bool
	var mote_phase := PackedFloat32Array()
	var spark_bend: Array[Vector3] = []
	var spark_delay := PackedFloat32Array()

	func _init() -> void:
		mote_phase.resize(MOTE_COUNT)
		spark_bend.resize(SPARK_COUNT)
		spark_bend.fill(Vector3.ZERO)
		spark_delay.resize(SPARK_COUNT)


var kit: FxKit
var world: FxWorld
var _shrines: Array[Shrine] = []
var _stone_mesh: ArrayMesh = FxProps.shrine()
var _gem_mesh: ArrayMesh = FxCrystalMesh.shard(6)
var _tube: CylinderMesh


func _init(kit: FxKit, world: FxWorld) -> void:
	self.kit = kit
	self.world = world
	_tube = CylinderMesh.new()
	_tube.top_radius = 1.0
	_tube.bottom_radius = 1.0
	_tube.height = 1.0
	_tube.radial_segments = 24
	_tube.rings = 2
	_tube.cap_top = false
	_tube.cap_bottom = false


func spawn(at: Vector3, sigil: int, color: Color, size: float) -> FxShrine:
	var shrine: Shrine = null
	for s in _shrines:
		if not s.active:
			shrine = s
			break
	if shrine == null:
		shrine = _make()
	shrine.begin(3.4028235e38) # C# float.MaxValue
	shrine.root.position = Vector3(at.x, 0.0, at.z)
	shrine.root.scale = Vector3.ONE * size
	# Unturned: the prongs then stand either side and behind the gem as the game camera sees it, never across it.
	shrine.sigil = sigil
	shrine.size = size
	shrine.next_sigil = 0.0
	shrine.taker = null
	shrine.burst = false
	shrine.arrived = false
	shrine.color = color
	var rgb := FxKit.rgb(color)
	shrine.pillar_material.set_shader_parameter("uAccent", rgb)
	shrine.pillar_material.set_shader_parameter("uGlow", 0.08)
	shrine.gem_material.set_shader_parameter("uBase", rgb)
	shrine.gem_material.set_shader_parameter("uAccent", FxKit.rgb(color.lerp(Color.WHITE, 0.45)))
	shrine.glow_material.set_shader_parameter("uColor", rgb)
	shrine.column_material.set_shader_parameter("uColor", rgb)
	shrine.column_material.set_shader_parameter("uHot", FxKit.rgb(color.lerp(Color.WHITE, 0.7)))
	shrine.column_material.set_shader_parameter("uDeep", FxKit.rgb(color.darkened(0.6)))
	for i in MOTE_COUNT:
		shrine.mote_phase[i] = (i + randf_range(-0.3, 0.3)) / MOTE_COUNT
	shrine.root.visible = true
	shrine.gem.visible = true
	shrine.halo.visible = true
	shrine.column.visible = true
	for spark in shrine.sparks:
		spark.visible = false
	_tick_shrine(shrine, 0.0)
	return FxShrine.new(FxHandle.new(shrine))


static func take(shrine: Shrine, who: Node3D, boon: float) -> void:
	shrine.taker = who
	shrine.taker_at = who.position
	shrine.boon = boon
	shrine.taken_at = shrine.age
	for i in SPARK_COUNT:
		# Each bows out its own way, up and to one side, so the stream braids.
		var side := (1.0 if i % 2 == 0 else -1.0) * randf_range(0.4, 1.6)
		shrine.spark_bend[i] = Vector3(side, randf_range(0.8, 2.2), randf_range(-0.6, 0.6))
		shrine.spark_delay[i] = FxTiming.SHRINE_REACH * 0.3 * i / (SPARK_COUNT - 1)


func tick(dt: float) -> void:
	for shrine in _shrines:
		if shrine.active:
			_tick_shrine(shrine, dt)


func _tick_shrine(shrine: Shrine, dt: float) -> void:
	shrine.age += dt
	if shrine.age >= shrine.life:
		shrine.active = false
		shrine.root.visible = false
		for spark in shrine.sparks:
			spark.visible = false
		shrine.taker = null
		return
	var size := shrine.size
	var foot := shrine.root.position
	var cradle := foot + Vector3.UP * FxProps.SHRINE_CRADLE * size
	var since := shrine.age - shrine.taken_at if shrine.taker != null else -1.0
	# 1 while charged, falling to 0 as it goes dark once taken.
	var charge := 1.0 if since < 0.0 else clampf(1.0 - since / DARKEN, 0.0, 1.0)
	var swell := clampf(shrine.age / 0.4, 0.0, 1.0)

	if charge > 0.0:
		shrine.next_sigil -= dt
		if shrine.next_sigil <= 0.0:
			shrine.next_sigil = SIGIL_EVERY
			if since < 0.0:
				world.sigil(shrine.root, shrine.sigil, SIGIL_RADIUS * size, SIGIL_EVERY * 2.0, shrine.color)

	# The stone's rim of light dims to a cold glint as it goes dark.
	var accent := shrine.color if since < 0.0 else SPENT.lerp(shrine.color, charge * charge)
	if since >= 0.0 and since - dt < DARKEN + 0.1:
		shrine.pillar_material.set_shader_parameter("uAccent", FxKit.rgb(accent))
		shrine.pillar_material.set_shader_parameter("uGlow", 0.08 * charge)

	# The gem hangs in its cradle, bobbing and turning; taken, it flares and breaks.
	var bob := sin(shrine.age * 1.7) * 0.06
	var flare: float
	if since < 0.0:
		flare = 1.0
	elif since < 0.12:
		flare = 1.0 + 2.5 * since
	else:
		flare = maxf(0.0, 1.3 * (1.0 - (since - 0.12) / 0.12))
	shrine.gem.visible = flare > 0.0
	shrine.gem.position = Vector3.UP * (FxProps.SHRINE_CRADLE + bob)
	shrine.gem.rotation = Vector3(0.0, shrine.age * 0.9, 0.0)
	shrine.gem.scale = Vector3.ONE * GEM_SCALE * swell * maxf(flare, 0.001)

	var pulse := 0.85 + 0.15 * sin(shrine.age * 3.1)
	var flash := 1.0 - since / 0.35 if since >= 0.0 and since < 0.35 else 0.0
	shrine.halo.visible = charge > 0.0
	shrine.halo.position = shrine.gem.position
	shrine.halo.scale = Vector3.ONE * (1.5 * pulse + 2.5 * flash)
	shrine.halo.set_instance_shader_parameter("uAlpha", swell * maxf(charge * 0.8, flash))

	# The column of light rising out of the gem, flaring up as it is taken and then gone.
	shrine.column.visible = charge > 0.0
	var height := COLUMN_HEIGHT * (0.4 + 0.6 * swell) * (1.0 + 0.5 * flash)
	shrine.column.position = Vector3.UP * (FxProps.SHRINE_CRADLE - 0.3 + height * 0.5)
	shrine.column.scale = Vector3(COLUMN_RADIUS * (1.0 - 0.5 * (1.0 - charge)), height, COLUMN_RADIUS * (1.0 - 0.5 * (1.0 - charge)))
	shrine.column.set_instance_shader_parameter("uAlpha", swell * charge * (0.75 + 0.25 * pulse + 1.2 * flash))

	# Motes drifting up round the stone, winding in toward the column as they climb.
	for i in MOTE_COUNT:
		var mote := shrine.motes[i]
		var t := fposmod(shrine.age / MOTE_RISE + shrine.mote_phase[i], 1.0)
		var angle := shrine.mote_phase[i] * TAU * 3.0 + t * 2.6
		var reach := 0.85 * (1.0 - 0.55 * t)
		mote.visible = charge > 0.0
		mote.position = Vector3(sin(angle) * reach, 0.25 + t * 3.0, cos(angle) * reach)
		mote.scale = Vector3.ONE * 0.32 * (1.0 - 0.4 * t)
		var twinkle := 0.75 + 0.25 * sin(shrine.age * 19.0 + i * 2.3)
		mote.set_instance_shader_parameter("uAlpha", swell * charge * sin(t * PI) * twinkle)

	if since >= 0.0:
		_stream(shrine, since, cradle)

	var glow := 0.7 * pulse if since < 0.0 else 0.7 * charge + 2.0 * flash
	Fx.light(cradle, 3.5 * size, shrine.color, swell * glow)


## The taken shrine's light streaming into its taker, and what it does when it reaches them.
func _stream(shrine: Shrine, since: float, cradle: Vector3) -> void:
	var taker = shrine.taker
	if is_instance_valid(taker):
		shrine.taker_at = taker.position
	var size := shrine.size
	var into := shrine.taker_at + Vector3.UP * 1.0 * size
	if not shrine.burst:
		shrine.burst = true
		world.explosion(shrine.root.position, 1.8 * size, shrine.color, FxBurst.DOME)

	# Each spark flies a bowed path from the gem into the taker, quickening as it goes.
	var way := into - cradle
	var flat := Vector3(way.x, 0.0, way.z)
	var right := Vector3.UP.cross(flat).normalized() if flat.length_squared() > 1e-4 else Vector3.RIGHT
	var flight := FxTiming.SHRINE_REACH * 0.7
	for i in SPARK_COUNT:
		var spark := shrine.sparks[i]
		var t := (since - shrine.spark_delay[i]) / flight
		if t <= 0.0 or t >= 1.0:
			spark.visible = false
			continue
		var bend := shrine.spark_bend[i]
		var k := t * t * (3.0 - 2.0 * t)
		var bow := right * bend.x + Vector3.UP * bend.y + flat.normalized() * bend.z
		var mid := (cradle + into) * 0.5 + bow * size
		var at := cradle.lerp(mid, k).lerp(mid.lerp(into, k), k)
		spark.visible = true
		spark.position = at
		spark.scale = Vector3.ONE * 0.45 * size * (1.0 - 0.35 * t)
		spark.set_instance_shader_parameter("uAlpha", clampf(t / 0.1, 0.0, 1.0) * (1.0 - t * t * 0.5))

	if not shrine.arrived and since >= FxTiming.SHRINE_REACH:
		shrine.arrived = true
		if is_instance_valid(taker):
			world.heal(taker, shrine.color, size)
			if shrine.boon > 0.0:
				world.sigil(taker, shrine.sigil, 1.3 * size, shrine.boon, shrine.color)


func _make() -> Shrine:
	var root := Node3D.new()
	root.visible = false
	var pillar_material := FxKit.crystal(STONE, Color.WHITE, 0.55, 0.08)
	var pillar := FxKit.mesh(_stone_mesh, pillar_material)
	root.add_child(pillar)
	var gem_material := FxKit.crystal(Color.WHITE, Color(1.0, 1.0, 0.95), 0.9, 0.55)
	var gem := FxKit.mesh(_gem_mesh, gem_material)
	root.add_child(gem)
	var glow_material := FxKit.shader("mote")
	var halo := FxKit.mesh(kit.quad, glow_material)
	root.add_child(halo)
	var column_material := FxKit.shader("column")
	column_material.set_shader_parameter("uStyle", 0)
	column_material.set_shader_parameter("uGain", 1.1)
	column_material.set_shader_parameter("uSpeed", 0.5)
	var column := FxKit.mesh(_tube, column_material)
	root.add_child(column)
	var motes: Array[MeshInstance3D] = []
	motes.resize(MOTE_COUNT)
	for i in MOTE_COUNT:
		motes[i] = FxKit.mesh(kit.quad, glow_material)
		root.add_child(motes[i])
	# Sparks fly in the world's space, not the shrine's, so they are not under the root.
	var sparks_node := Node3D.new()
	var sparks: Array[MeshInstance3D] = []
	sparks.resize(SPARK_COUNT)
	for i in SPARK_COUNT:
		sparks[i] = FxKit.mesh(kit.quad, glow_material)
		sparks[i].visible = false
		sparks_node.add_child(sparks[i])
	kit.parent.add_child(root)
	kit.parent.add_child(sparks_node)
	var shrine := Shrine.new()
	shrine.root = root
	shrine.pillar = pillar
	shrine.gem = gem
	shrine.halo = halo
	shrine.column = column
	shrine.motes = motes
	shrine.sparks = sparks
	shrine.pillar_material = pillar_material
	shrine.gem_material = gem_material
	shrine.glow_material = glow_material
	shrine.column_material = column_material
	_shrines.append(shrine)
	return shrine
