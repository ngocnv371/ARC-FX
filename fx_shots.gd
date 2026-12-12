class_name FxShots
extends RefCounted
## Projectile looks, pooled by look. Arrows are the arrow model ([member FxModels.arrow])
## with what an elemental arrow carries (fx_missile flame, rime, lightning or venom, an ice-crusted
## head, or the arrow itself as phantasmal light); the axe is a spectral great axe
## ([member FxModels.axe], fx_spectral); spells are fire bolts and fireballs, sparks
## (fx_spark), ice spears (fx_shard), frostbolts (fx_orb), cold and steel waves (fx_wave,
## fx_steel_wave), bone spears (fx_shard in bone), Sky Split's upright blade of light (fx_sky_split) and tornados (fx_tornado with whirling debris: dust, a storm struck by
## lightning again and again, fire or ice).

## How high above the ground shots fly; looks that touch the ground (waves, tornados) reach down this far.
const HEIGHT := 1.1
const AXE_SPIN := 18.0 # radians per second
const AXE_LENGTH := 1.75
const SPECTRAL_AXE := Color(0.6, 0.82, 1.0)
## How far ahead of its centre the 0.9 m arrow's point is.
const ARROW_TIP := 0.4
const SPARK_SIZE := 1.3
const FIRE_COLOR := Color(1.0, 0.36, 0.05)

## A wave's half-width at launch and at the end of its range; fx_wave.gdshader draws the same.
const WAVE_START := 0.8
const WAVE_END := 1.8
## The same for a steel wave, which is wider (fx_steel_wave.gdshader's uStart and uEnd).
const STEEL_START := 1.3
const STEEL_END := 2.4
## A wave's quad, across and along the flight, in metres, and how far its front is ahead of the node (fx_wave.gdshader's uSize and uLead).
const WAVE_QUAD := Vector2(4.2, 4.6)
## A steel wave's quad (fx_steel_wave.gdshader's uSize), wide enough for its horns.
const STEEL_QUAD := Vector2(5.6, 4.6)
const WAVE_LEAD := 0.5

## Sky Split's blade: how tall it stands from the ground, how long it is along its flight, and how far its front is ahead of the node.
const BLADE_HEIGHT := 3.6
const BLADE_LENGTH := 2.2
const BLADE_LEAD := 0.6
## The line it scores on the ground: how wide and how long.
const BLADE_SCORE := Vector2(0.7, 3.2)

## A tornado's funnel: its height, and how wide it is at the foot and the top.
const FUNNEL_HEIGHT := 3.6
const FUNNEL_FOOT := 0.25
const FUNNEL_TOP := 1.3

## Names of a shot's parts shown only in flight, or only once stuck in the ground.
const IN_FLIGHT := "InFlight"
const STUCK := "Stuck"
## The name of a shot's part that dims or widens with its flight (uStrength).
const FADING_PART := "Fading"
## The name of a tornado's rings of debris, spun as it flies.
const SPIN_PART := "Spin"
## The names of a tornado's funnel layers, which a storm tornado's strikes light up (uFlash).
const FUNNEL_PART := "Funnel"
## How long between bolts striking a storm tornado, shortest and longest, and how fast its flash dies (per second).
const STRIKE_MIN := 0.25
const STRIKE_MAX := 0.7
const FLASH_FADE := 6.0
const STORM_GLOW := Color(0.6, 0.72, 1.0)


class Shot extends FxItem:
	var node: Node3D
	var look: int
	var fading: GeometryInstance3D
	var spin: Node3D
	var funnels: Array[GeometryInstance3D] = []
	var position: Vector3
	var next_strike: float
	var flash: float
	var size := 1.0
	var lit: bool
	## Its launch, still to sound where the game first places it (an [FxSound] value, or null).
	var launch = null

	func stop() -> void:
		active = false
		node.visible = false


var kit: FxKit
var _pool: Array[Shot] = []
var _prototypes := {}


func _init(kit: FxKit) -> void:
	self.kit = kit


## A wave's half-width (how wide it hits) with [param left] of its flight still to go.
static func wave_half_width(look: int, left: float) -> float:
	return lerpf(STEEL_START, STEEL_END, 1.0 - left) if look == FxShotLook.STEEL_WAVE \
		else lerpf(WAVE_START, WAVE_END, 1.0 - left)


func spawn(look: int) -> FxShot:
	var shot: Shot = null
	for s in _pool:
		if not s.active and s.look == look:
			shot = s
			break
	if shot == null:
		shot = _make(look)
	shot.begin(3.4028235e38)
	shot.lit = false
	shot.launch = null
	shot.next_strike = 0.15
	shot.flash = 0.0
	shot.node.visible = true
	show_stuck(shot, false)
	return FxShot.new(FxHandle.new(shot))


func tick(dt: float) -> void:
	for shot in _pool:
		if not shot.active:
			continue
		shot.age += dt
		if shot.look == FxShotLook.STORM_TORNADO and shot.node.visible:
			_storm(shot, dt)
		if shot.lit and shot.node.visible:
			_shine(shot)


static func is_tornado(look: int) -> bool:
	return look == FxShotLook.TORNADO or look == FxShotLook.STORM_TORNADO or look == FxShotLook.FIRE_TORNADO or look == FxShotLook.ICE_TORNADO


## A storm tornado: every so often a bolt comes down from the sky into the top of its funnel
## and on down through its core to the ground, and the funnel flashes as it does.
static func _storm(shot: Shot, dt: float) -> void:
	shot.flash = maxf(shot.flash - dt * FLASH_FADE, 0.0)
	if shot.age >= shot.next_strike:
		shot.next_strike = shot.age + randf_range(STRIKE_MIN, STRIKE_MAX)
		shot.flash = 1.0
		var scale := shot.node.scale.y
		var foot := shot.node.position + Vector3.DOWN * HEIGHT * scale
		var off := func(reach: float) -> Vector3:
			return Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * reach * randf()
		var top: Vector3 = foot + Vector3.UP * FUNNEL_HEIGHT * 0.85 * scale + off.call(FUNNEL_TOP * 0.5 * scale)
		var mid: Vector3 = foot + Vector3.UP * FUNNEL_HEIGHT * 0.45 * scale + off.call(FUNNEL_FOOT * scale)
		var sky: Vector3 = top + Vector3.UP * 9.0 + off.call(1.5)
		# Lines are drawn LINE_LIFT above their ends: this keeps the bolt where it is meant to be.
		var lift := Vector3.UP * Fx.LINE_LIFT
		Fx.lightning([[sky - lift, top - lift], [top - lift, mid - lift], [mid - lift, foot + Vector3.UP * 0.1 - lift]], 0.12, 1)
	for funnel in shot.funnels:
		funnel.set_instance_shader_parameter("uFlash", shot.flash)


## Frees the prototypes: they are never in the tree, so the tree will not free them.
func release() -> void:
	for prototype in _prototypes.values():
		prototype.free()
	_prototypes.clear()


static func place(shot: Shot, position: Vector3, velocity: Vector3, size: float, grow: float, lit: bool) -> void:
	shot.position = position
	shot.size = size
	shot.lit = lit
	shot.node.position = position
	# A thrown axe spins flat, whichever way it flies.
	if shot.look == FxShotLook.AXE:
		shot.node.rotation = Vector3(0.0, -shot.age * AXE_SPIN, 0.0)
	elif is_tornado(shot.look):
		shot.node.rotation = Vector3.ZERO
		if shot.spin != null:
			for i in shot.spin.get_child_count():
				(shot.spin.get_child(i) as Node3D).rotation = Vector3(0.0, shot.age * (7.0 - 1.5 * i), 0.0)
	elif velocity.length_squared() > 1e-8:
		shot.node.look_at(position + velocity, Vector3.RIGHT if absf(velocity.normalized().y) > 0.99 else Vector3.UP)
	shot.node.scale = Vector3.ONE * maxf(size * grow, 0.01)


## Spells light the ground they fly over; plain arrows and axes do not.
static func _shine(shot: Shot) -> void:
	var color: Color
	var reach: float
	var strength: float
	match shot.look:
		FxShotLook.FIREBALL:
			color = Color(1.0, 0.5, 0.15); reach = 4.5; strength = 0.8
		FxShotLook.FIRE_BOLT, FxShotLook.FIRE_ARROW:
			color = Color(1.0, 0.5, 0.15); reach = 3.2; strength = 0.6
		FxShotLook.SPARK, FxShotLook.LIGHTNING_ARROW:
			color = Color(0.55, 0.7, 1.0); reach = 3.0; strength = 0.55
		FxShotLook.ICE_SPEAR, FxShotLook.ICE_ARROW, FxShotLook.FROSTBOLT, FxShotLook.COLD_WAVE:
			color = Color(0.5, 0.8, 1.0); reach = 3.0; strength = 0.2
		FxShotLook.POISON_ARROW:
			color = Color(0.5, 1.0, 0.3); reach = 2.5; strength = 0.3
		FxShotLook.PHANTOM_ARROW:
			color = Color(0.6, 0.75, 1.0); reach = 2.5; strength = 0.3
		FxShotLook.SKY_SPLIT:
			color = Color(0.72, 0.86, 1.0); reach = 3.0; strength = 0.35
		FxShotLook.FIRE_TORNADO:
			color = Color(1.0, 0.5, 0.15); reach = 5.0; strength = 0.9
		FxShotLook.ICE_TORNADO:
			color = Color(0.5, 0.8, 1.0); reach = 3.5; strength = 0.25
		FxShotLook.STORM_TORNADO:
			color = STORM_GLOW; reach = 5.0; strength = 0.15 + shot.flash * 1.6
		_:
			color = Color.BLACK; reach = 0.0; strength = 0.0
	if strength > 0.0:
		Fx.light(shot.position, reach * shot.size, color, strength)


static func show_stuck(shot: Shot, stuck: bool) -> void:
	var flight := shot.node.get_node_or_null(IN_FLIGHT) as Node3D
	if flight != null:
		flight.visible = not stuck
	var still := shot.node.get_node_or_null(STUCK) as Node3D
	if still != null:
		still.visible = stuck


func _make(look: int) -> Shot:
	var prototype: Node3D = _prototypes.get(look)
	if prototype == null:
		match look:
			FxShotLook.ARROW, FxShotLook.LIGHTNING_ARROW, FxShotLook.POISON_ARROW, FxShotLook.PHANTOM_ARROW, FxShotLook.FIRE_ARROW, FxShotLook.ICE_ARROW:
				prototype = _build_arrow(look)
			FxShotLook.AXE:
				prototype = _build_axe()
			_:
				prototype = _build_spell(look)
		_prototypes[look] = prototype
	var node := prototype.duplicate() as Node3D
	kit.parent.add_child(node)
	var shot := Shot.new()
	shot.node = node
	shot.look = look
	shot.fading = node.get_node_or_null(FADING_PART) as GeometryInstance3D
	shot.spin = node.get_node_or_null(SPIN_PART) as Node3D
	var funnels: Array[GeometryInstance3D] = []
	for found in node.find_children(FUNNEL_PART + "*", "MeshInstance3D", false, false):
		funnels.append(found as GeometryInstance3D)
	shot.funnels = funnels
	_pool.append(shot)
	return shot


## A spectral copy of a great axe lying flat, its haft's middle on the origin, 1.75 m long:
## see-through steel-blue light (fx_spectral.gdshader), its edges glowing.
static func _build_axe() -> Node3D:
	var holder := Node3D.new()
	holder.name = "Axe"
	var model: Node3D = FxModels.axe.call() if FxModels.axe.is_valid() else null
	if model == null:
		var stand_in := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.1, 0.1, 1.3)
		stand_in.mesh = box
		holder.add_child(stand_in)
		return _spectral(holder)
	var bounds := FxKit.bounds(model)
	var size := bounds.size
	# Haft (the longest side) along X, the blade's breadth along Z and its thin side up.
	# (A stable sort, largest first, as LINQ's OrderByDescending.)
	var order: Array[int] = [0, 1, 2]
	for i in range(1, 3):
		var k := order[i]
		var j := i - 1
		while j >= 0 and size[order[j]] < size[k]:
			order[j + 1] = order[j]
			j -= 1
		order[j + 1] = k
	var columns: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	columns[order[0]] = Vector3.RIGHT
	columns[order[1]] = Vector3.BACK
	columns[order[2]] = Vector3.UP
	var basis := Basis(columns[0], columns[1], columns[2])
	if basis.determinant() < 0.0:
		columns[order[1]] = Vector3.FORWARD
	basis = Basis(columns[0], columns[1], columns[2])
	# Drawn a little larger than an axe in hand, so the see-through copy reads in flight.
	var orient := Node3D.new()
	orient.basis = basis.scaled(Vector3.ONE * (AXE_LENGTH / maxf(size[order[0]], 1e-4)))
	model.position = -bounds.get_center()
	orient.add_child(model)
	holder.add_child(orient)
	return _spectral(holder)


## Draws every mesh under [param holder] as spectral light.
static func _spectral(holder: Node3D) -> Node3D:
	var material := FxKit.spectral(SPECTRAL_AXE)
	material.set_shader_parameter("uGain", 2.2)
	FxKit.paint(holder, material)
	return holder


## The arrow model, turned so its shaft runs along -Z (Godot's forward) and scaled to 0.9 m,
## with what an elemental arrow carries: flame pouring off its head, an ice-crusted head
## trailing rime, lightning crawling over it, venom streaming off it, or (phantasmal) the
## arrow itself as green light trailing wisps.
static func _build_arrow(look: int) -> Node3D:
	var holder := _build_arrow_model()
	match look:
		FxShotLook.FIRE_ARROW:
			# The flame's head sits on the arrowhead and pours back over the shaft.
			var flame := _missile(0, FIRE_COLOR, 1.7, 0.6, 0.1, 0.0, 0.09)
			flame.position = Vector3.FORWARD * ARROW_TIP
			holder.add_child(flame)
		FxShotLook.ICE_ARROW:
			# An ice-crusted head trailing rime.
			var tip := Node3D.new()
			tip.position = Vector3.FORWARD * (ARROW_TIP - 0.1)
			_add_shard(tip, 0.2, 0.08, 0.045, Color(0.12, 0.38, 0.75), Color(0.7, 0.92, 1.0), Color.WHITE,
				Color(0.6, 0.85, 1.0))
			holder.add_child(tip)
			holder.add_child(_missile(1, Color(0.55, 0.85, 1.0), 2.4, 0.4, 0.2, -0.3))
		FxShotLook.LIGHTNING_ARROW:
			var arcs := _missile(2, Color(0.45, 0.4, 1.0), 1.8, 0.7, 0.3, 0.0, 0.45)
			arcs.name = IN_FLIGHT
			holder.add_child(arcs)
			# Stuck in the ground (a post), it crackles in a clump instead.
			var clump := MeshInstance3D.new()
			clump.name = STUCK
			var quad := QuadMesh.new()
			quad.size = Vector2.ONE * 1.1
			clump.mesh = quad
			clump.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			clump.material_override = FxKit.shader("spark")
			clump.visible = false
			holder.add_child(clump)
		FxShotLook.POISON_ARROW:
			holder.add_child(_missile(4, Color(0.6, 0.9, 0.15), 2.4, 0.6, 0.22, 0.0, 0.45))
		FxShotLook.PHANTOM_ARROW:
			var ghost := FxKit.shader("ghost")
			for mesh in holder.find_children("*", "MeshInstance3D", true, false):
				(mesh as MeshInstance3D).material_override = ghost
			holder.add_child(_missile(3, Color(0.25, 1.0, 0.5), 2.8, 0.7, 0.2, 0.0, 0.45))
	return holder


static func _build_arrow_model() -> Node3D:
	var holder := Node3D.new()
	holder.name = "Arrow"
	var model: Node3D = FxModels.arrow.call() if FxModels.arrow.is_valid() else null
	if model == null:
		# A pale shaft with a dark head, enough to read from the game camera.
		var wood := StandardMaterial3D.new()
		wood.albedo_color = Color(0.85, 0.75, 0.55)
		wood.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var iron := StandardMaterial3D.new()
		iron.albedo_color = Color(0.3, 0.32, 0.36)
		iron.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var shaft := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.05, 0.05, 0.75)
		shaft.mesh = box
		shaft.material_override = wood
		shaft.position = Vector3.BACK * 0.05
		holder.add_child(shaft)
		var head := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.06
		cone.height = 0.15
		cone.radial_segments = 4
		cone.rings = 1
		head.mesh = cone
		head.material_override = iron
		head.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
		head.position = Vector3.FORWARD * 0.37
		holder.add_child(head)
		return holder

	var bounds := FxKit.bounds(model)
	var size := bounds.size
	var axis := Vector3.AXIS_X if size.x >= size.y and size.x >= size.z else (Vector3.AXIS_Y if size.y >= size.z else Vector3.AXIS_Z)
	var length := size[axis]
	var basis: Basis
	match axis:
		Vector3.AXIS_X:
			basis = Basis(Vector3.UP, PI / 2.0)
		Vector3.AXIS_Y:
			basis = Basis(Vector3.RIGHT, -PI / 2.0)
		_:
			basis = Basis.IDENTITY
	var scale := 0.9 / maxf(length, 1e-4)
	# The model's head is at its +Z end once laid along Z; a half turn puts it in front.
	basis = Basis(Vector3.UP, PI) * basis
	var orient := Node3D.new()
	orient.basis = basis.scaled(Vector3.ONE * scale)
	model.position = -bounds.get_center()
	orient.add_child(model)
	holder.add_child(orient)
	return holder


## A spell: a fire bolt or fireball (a hot head trailing flame and embers), a spark's clump
## of lightning, or an ice shard with its point along -Z trailing frost. The fire, frost and
## lightning are camera-facing quads the fx shaders draw; the shard is a mesh. A cold wave is
## a crescent of frost on a flat quad skimming the ground (fx_wave; a steel wave is a wider
## crescent of polished steel, fx_steel_wave); a frostbolt a glassy orb of swirling cold
## (fx_orb) trailing frost.
static func _build_spell(look: int) -> Node3D:
	var holder := Node3D.new()
	# The C# name of the look ("FireBolt"), not FxShotLook's CONSTANT_CASE one.
	holder.name = FxShotLook.name_of(look).to_pascal_case()
	match look:
		FxShotLook.SPARK:
			# A clump of crackling lightning; fx_spark.gdshader turns it to the camera and draws it.
			var spark := MeshInstance3D.new()
			var quad := QuadMesh.new()
			quad.size = Vector2.ONE * SPARK_SIZE
			spark.mesh = quad
			spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			spark.material_override = FxKit.shader("spark")
			holder.add_child(spark)
		FxShotLook.COLD_WAVE, FxShotLook.STEEL_WAVE:
			# Flat on the ground below the flight height, its crescent's front just ahead of the node.
			var steel := look == FxShotLook.STEEL_WAVE
			var quad := STEEL_QUAD if steel else WAVE_QUAD
			var wave := MeshInstance3D.new()
			wave.name = FADING_PART
			var plane := QuadMesh.new()
			plane.size = quad
			wave.mesh = plane
			wave.material_override = FxKit.shader("steel_wave" if steel else "wave")
			wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wave.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
			wave.position = Vector3(0.0, 0.35 - HEIGHT, quad.y * 0.5 - WAVE_LEAD)
			holder.add_child(wave)
		FxShotLook.SKY_SPLIT:
			var blade := MeshInstance3D.new()
			blade.name = FADING_PART
			blade.mesh = _sky_blade()
			blade.material_override = FxKit.shader("sky_split")
			blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(blade)
		FxShotLook.FROSTBOLT:
			var orb := MeshInstance3D.new()
			orb.name = FADING_PART
			var quad := QuadMesh.new()
			quad.size = Vector2.ONE * 1.5
			orb.mesh = quad
			orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			orb.material_override = FxKit.shader("orb")
			holder.add_child(orb)
			holder.add_child(_missile(1, Color(0.55, 0.85, 1.0), 2.2, 0.8, 0.1, 0.35))
		FxShotLook.TORNADO, FxShotLook.STORM_TORNADO, FxShotLook.FIRE_TORNADO, FxShotLook.ICE_TORNADO:
			_build_tornado(holder, look)
		FxShotLook.FIREBALL:
			holder.add_child(_missile(0, FIRE_COLOR, 3.0, 1.8, 0.15, 0.0, 0.32))
		FxShotLook.BONE_SPEAR:
			# A long splinter of old bone, pale at its point, with a thin pale wake.
			_add_shard(holder, 1.0, 0.34, 0.1, Color(0.5, 0.44, 0.34), Color(0.93, 0.9, 0.8), Color.WHITE,
				Color(1.0, 0.97, 0.88))
			holder.add_child(_missile(1, Color(0.9, 0.86, 0.74), 2.2, 0.35, 0.1, 0.5))
		FxShotLook.ICE_SPEAR:
			_add_shard(holder, 0.85, 0.28, 0.11, Color(0.12, 0.38, 0.75), Color(0.7, 0.92, 1.0), Color.WHITE,
				Color(0.6, 0.85, 1.0))
			holder.add_child(_missile(1, Color(0.55, 0.85, 1.0), 2.6, 0.45, 0.12, 0.45))
		_:
			# A charred bolt, its edges smouldering, inside the flame.
			holder.add_child(_missile(0, FIRE_COLOR, 1.8, 0.7, 0.1, 0.0, 0.12))
			_add_shard(holder, 0.42, 0.14, 0.045, Color(0.02, 0.015, 0.015), Color(0.1, 0.05, 0.04), Color(0.5, 0.12, 0.02),
				Color(1.0, 0.5, 0.1))
	return holder


## Sky Split's mesh, round a node flying toward -Z at [constant HEIGHT]: an upright quad
## along the flight from the ground up (vertex colour 0: UV.x from its front to its back, UV.y
## from its foot to its top) and a quad flat on the ground under it (vertex colour 1: UV.x
## across, UV.y from its front back). fx_sky_split.gdshader draws both.
static func _sky_blade() -> ArrayMesh:
	var foot := -HEIGHT
	var front := -BLADE_LEAD
	var ground := foot + 0.06
	var half := BLADE_SCORE.x * 0.5
	var vertices := PackedVector3Array([
		Vector3(0.0, foot, front), Vector3(0.0, foot, front + BLADE_LENGTH), Vector3(0.0, foot + BLADE_HEIGHT, front), Vector3(0.0, foot + BLADE_HEIGHT, front + BLADE_LENGTH),
		Vector3(-half, ground, front), Vector3(half, ground, front), Vector3(-half, ground, front + BLADE_SCORE.y), Vector3(half, ground, front + BLADE_SCORE.y),
	])
	var uvs := PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 1.0)])
	var colors := PackedColorArray([Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK, Color.RED, Color.RED, Color.RED, Color.RED])
	var indices := PackedInt32Array([0, 1, 2, 1, 3, 2, 4, 5, 6, 5, 7, 6])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## A tornado standing on the ground under the node: a funnel of dust and wind (fx_tornado.gdshader)
## round a denser, darker core, over a swirl of dust on the ground, with rings of debris
## (clods, stones and splinters) whirling round it, the low ones fastest. A storm tornado is
## slate cloud with lightning in its core and dark stones; a fire tornado flame round a
## white-hot core, whirling embers; an ice tornado frost and snow, whirling chunks of ice.
static func _build_tornado(holder: Node3D, look: int) -> void:
	var shader := FxShaders.shader("tornado")
	# fx_tornado's style, its dust and dirt (outer funnel and core), what glows, and the debris.
	var style: int
	var dust: Color
	var dirt: Color
	var glow: Color
	var colors: Array[Color]
	match look:
		FxShotLook.STORM_TORNADO:
			style = 1; dust = Color(0.4, 0.44, 0.54); dirt = Color(0.13, 0.14, 0.2); glow = STORM_GLOW
			colors = [Color(0.3, 0.3, 0.34), Color(0.45, 0.46, 0.5), Color(0.22, 0.22, 0.26), Color(0.38, 0.36, 0.34)]
		FxShotLook.FIRE_TORNADO:
			style = 2; dust = Color(0.3, 0.16, 0.09); dirt = Color(0.12, 0.07, 0.05); glow = FIRE_COLOR
			colors = [Color(1.0, 0.55, 0.15), Color(1.0, 0.8, 0.35), Color(0.9, 0.3, 0.05), Color(0.2, 0.1, 0.06)]
		FxShotLook.ICE_TORNADO:
			style = 3; dust = Color(0.8, 0.9, 0.98); dirt = Color(0.32, 0.52, 0.78); glow = Color(0.5, 0.8, 1.0)
			colors = [Color(0.75, 0.9, 1.0), Color(0.55, 0.78, 0.98), Color(0.92, 0.97, 1.0), Color(0.45, 0.68, 0.92)]
		_:
			style = 0; dust = Color(0.72, 0.64, 0.52); dirt = Color(0.34, 0.27, 0.19); glow = Color.WHITE
			colors = [Color(0.42, 0.31, 0.2), Color(0.58, 0.55, 0.5), Color(0.62, 0.45, 0.26), Color(0.35, 0.42, 0.2)]
	var layer_material := func(layer: int) -> ShaderMaterial:
		# The ground swirl first, then the core, then the outer funnel over both.
		var material := ShaderMaterial.new()
		material.shader = shader
		material.render_priority = -1 if layer == 2 else (0 if layer == 1 else 1)
		material.set_shader_parameter("uLayer", layer)
		material.set_shader_parameter("uHeight", FUNNEL_HEIGHT)
		material.set_shader_parameter("uStyle", style)
		material.set_shader_parameter("uDust", FxKit.rgb(dust))
		material.set_shader_parameter("uDirt", FxKit.rgb(dirt))
		material.set_shader_parameter("uGlow", FxKit.rgb(glow))
		return material
	const FOOT := -HEIGHT
	var swirl := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 3.4
	swirl.mesh = quad
	swirl.material_override = layer_material.call(2)
	swirl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	swirl.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	swirl.position = Vector3(0.0, FOOT + 0.05, 0.0)
	holder.add_child(swirl)
	for pair in [[1, 0.55], [0, 1.0]]:
		var layer: int = pair[0]
		var widen: float = pair[1]
		var funnel := MeshInstance3D.new()
		funnel.name = FUNNEL_PART + str(layer)
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = FUNNEL_TOP * widen
		cylinder.bottom_radius = FUNNEL_FOOT * widen
		cylinder.height = FUNNEL_HEIGHT
		cylinder.radial_segments = 32
		cylinder.rings = 16
		cylinder.cap_top = false
		cylinder.cap_bottom = false
		funnel.mesh = cylinder
		funnel.material_override = layer_material.call(layer)
		funnel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		funnel.position = Vector3(0.0, FOOT + FUNNEL_HEIGHT * 0.5, 0.0)
		# The shader bends it about; keep it drawn when the bend takes it off its bounds.
		funnel.extra_cull_margin = 1.0
		holder.add_child(funnel)

	var spin := Node3D.new()
	spin.name = SPIN_PART
	holder.add_child(spin)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for r in 3:
		var ring := Node3D.new()
		spin.add_child(ring)
		var height := 0.35 + r * 1.05
		var radius := lerpf(FUNNEL_FOOT, FUNNEL_TOP, height / FUNNEL_HEIGHT) + 0.25
		const PIECES := 4
		for i in PIECES:
			var angle := TAU * (i + rng.randf() * 0.5) / PIECES
			var size := rng.randf_range(0.1, 0.2)
			var piece := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(size, size * rng.randf_range(0.4, 0.9), size * rng.randf_range(0.6, 1.6))
			piece.mesh = box
			var material := StandardMaterial3D.new()
			material.albedo_color = colors[(r + i) % colors.size()]
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			piece.material_override = material
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			piece.position = Vector3(cos(angle) * radius, FOOT + height + rng.randf_range(-0.25, 0.25), sin(angle) * radius)
			piece.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)
			ring.add_child(piece)


## A quad fx_missile.gdshader stretches along the flight, its head on the node.
static func _missile(style: int, color: Color, length: float, width: float, head: float, gap := 0.0, radius := 0.1) -> MeshInstance3D:
	var material := FxKit.shader("missile")
	material.set_shader_parameter("uStyle", style)
	material.set_shader_parameter("uColor", FxKit.rgb(color))
	material.set_shader_parameter("uLength", length)
	material.set_shader_parameter("uWidth", width)
	material.set_shader_parameter("uHead", head)
	material.set_shader_parameter("uGap", gap)
	material.set_shader_parameter("uRadius", radius)
	var missile := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	missile.mesh = quad
	missile.material_override = material
	missile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The shader moves the corners well off the unit quad the bounds are taken from.
	missile.extra_cull_margin = length
	return missile


## A shard drawn by fx_shard.gdshader: a long five-sided point ahead and a short one behind,
## base to base. Drawn after the light around it, so it stays solid in the middle of it.
static func _add_shard(holder: Node3D, front: float, back: float, radius: float, deep: Color, pale: Color, rim: Color, glint: Color) -> void:
	var material := ShaderMaterial.new()
	material.shader = FxShaders.shader("shard")
	material.render_priority = 1
	material.set_shader_parameter("uDeep", FxKit.rgb(deep))
	material.set_shader_parameter("uPale", FxKit.rgb(pale))
	material.set_shader_parameter("uRim", FxKit.rgb(rim))
	material.set_shader_parameter("uGlint", FxKit.rgb(glint))
	# The cones stand along +Y with their points up; lay the front one along -Z, the back one along +Z.
	var ahead := MeshInstance3D.new()
	var ahead_cone := CylinderMesh.new()
	ahead_cone.top_radius = 0.0
	ahead_cone.bottom_radius = radius
	ahead_cone.height = front
	ahead_cone.radial_segments = 5
	ahead_cone.rings = 0
	ahead.mesh = ahead_cone
	ahead.material_override = material
	ahead.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ahead.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	holder.add_child(ahead)
	var behind := MeshInstance3D.new()
	var behind_cone := CylinderMesh.new()
	behind_cone.top_radius = 0.0
	behind_cone.bottom_radius = radius
	behind_cone.height = back
	behind_cone.radial_segments = 5
	behind_cone.rings = 0
	behind.mesh = behind_cone
	behind.material_override = material
	behind.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	behind.rotation = Vector3(PI / 2.0, 0.0, 0.0)
	behind.position = Vector3(0.0, 0.0, (front + back) * 0.5)
	holder.add_child(behind)
