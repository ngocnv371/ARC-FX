class_name FxExplosions
extends RefCounted
## Pooled explosions: a ground plane (fx_ground: shockwave, ring of fire or ice, or nova) under
## a dome (fx_blast) or a globe (fx_fireball, fx_iceball, fx_sparkball) that swells and pops.

## How long a dome churns, then how long its shockwave's afterglow lingers.
const DOME_TIME := 0.3
const AFTERGLOW_TIME := 0.6
## A fire or frost blast's ring and what it leaves on the ground, until that has faded.
const BURST_LIFE := 1.8
## How long a lightning blast's nova lasts, and how long its rings take to reach the radius.
const NOVA_LIFE := 0.7
const NOVA_SPREAD := 0.25
## Where a nova's inner ring of sparks stops, as a share of the radius.
const NOVA_INNER := 0.55

## How far a burst's ground reaches past its radius, for flame tongues and crystals (BLAST_PAD in fx_ground).
const BURST_PAD := 1.3
const GROUND_LIFT := 0.05

## fx_ground.gdshader's styles for explosions.
const SHOCK_STYLE := 4
const NOVA_STYLE := 5
const FIRE_STYLE := 6
const FROST_STYLE := 7

## How long a fire or frost globe swells and pops (riding its ring out), and when in that it starts to pop.
const GLOBE_TIME := 0.45
const GLOBE_POP := 0.6
## A lightning globe is quicker: it rides the nova's outer ring out (see [method FxTiming.nova_front])
## and pops as the rings land.
const SPARK_TIME := 0.32
const SPARK_POP := 0.75
## A globe is raised by this share of its size, so it meets the ground a little inside its size.
const GLOBE_LIFT := 0.3


class Blast:
	var ground: MeshInstance3D
	var ground_material: ShaderMaterial
	var dome: MeshInstance3D
	var dome_material: ShaderMaterial
	## A burst's globe material for the dome node, remade when the shape changes.
	var globe_material: ShaderMaterial = null
	var position: Vector3
	var radius: float
	var age: float
	var life: float
	var color: Color
	var burst: int
	var active: bool


var parent: Node3D

var _pool: Array[Blast] = []
var _ground_mesh := PlaneMesh.new()
# Fine enough for fx_blast's billows to bend its outline.
var _dome_mesh := SphereMesh.new()
var _globe_mesh := SphereMesh.new()
# Few faces, so the shader's flat shading makes it read as cut crystal.
var _crystal_mesh := SphereMesh.new()


func _init(parent: Node3D) -> void:
	self.parent = parent
	_ground_mesh.size = Vector2(2.0, 2.0)
	_dome_mesh.radius = 1.0
	_dome_mesh.height = 1.0
	_dome_mesh.radial_segments = 48
	_dome_mesh.rings = 24
	_globe_mesh.radius = 1.0
	_globe_mesh.height = 2.0
	_globe_mesh.radial_segments = 32
	_globe_mesh.rings = 16
	_crystal_mesh.radius = 1.0
	_crystal_mesh.height = 2.0
	_crystal_mesh.radial_segments = 12
	_crystal_mesh.rings = 6


static func burst_of(element: int) -> int:
	match element:
		FxElement.FIRE: return FxBurst.FIRE
		FxElement.FROST: return FxBurst.FROST
		FxElement.LIGHTNING: return FxBurst.LIGHTNING
	return FxBurst.DOME


## How long an explosion of this shape is on screen.
static func life_of(burst: int) -> float:
	match burst:
		FxBurst.DOME: return DOME_TIME + AFTERGLOW_TIME
		FxBurst.LIGHTNING: return NOVA_LIFE
	return BURST_LIFE


func spawn(at: Vector3, radius: float, color: Color, burst: int) -> void:
	var blast: Blast = null
	for b in _pool:
		if not b.active:
			blast = b
			break
	if blast == null:
		blast = make()
	blast.active = true
	blast.age = 0.0
	blast.position = Vector3(at.x, 0.0, at.z)
	blast.radius = radius
	blast.color = color
	blast.burst = burst
	blast.life = life_of(burst)

	var ground := blast.ground_material
	ground.set_shader_parameter("uColor", FxKit.rgb(color))
	blast.dome_material.set_shader_parameter("uColor", FxKit.rgb(color))
	match burst:
		FxBurst.DOME:
			ground.set_shader_parameter("uStyle", SHOCK_STYLE)
		FxBurst.LIGHTNING:
			# The ground is a small nova: sparks inside, crackling lightning round the edge.
			ground.set_shader_parameter("uStyle", NOVA_STYLE)
			ground.set_shader_parameter("uSpread", NOVA_SPREAD)
			ground.set_shader_parameter("uRings", Vector3(NOVA_INNER / BURST_PAD, 1.0 / BURST_PAD, 0.3 / BURST_PAD))
		_:
			ground.set_shader_parameter("uStyle", FROST_STYLE if burst == FxBurst.FROST else FIRE_STYLE)

	if burst != FxBurst.DOME:
		var globe_name := "fireball"
		match burst:
			FxBurst.LIGHTNING: globe_name = "sparkball"
			FxBurst.FROST: globe_name = "iceball"
		var shader: Shader = FxShaders.shader(globe_name)
		if blast.globe_material == null or blast.globe_material.shader != shader:
			blast.globe_material = ShaderMaterial.new()
			blast.globe_material.shader = shader
		blast.globe_material.set_shader_parameter("uColor", FxKit.rgb(color))
	# A burst's dome node draws the globe instead.
	match burst:
		FxBurst.DOME: blast.dome.mesh = _dome_mesh
		FxBurst.FROST: blast.dome.mesh = _crystal_mesh
		_: blast.dome.mesh = _globe_mesh
	blast.dome.material_override = blast.dome_material if burst == FxBurst.DOME else blast.globe_material
	blast.ground.visible = true
	blast.dome.visible = true
	draw(blast)


func tick(dt: float) -> void:
	for blast in _pool:
		if not blast.active:
			continue
		blast.age += dt
		if blast.age >= blast.life:
			blast.active = false
			blast.ground.visible = false
			blast.dome.visible = false
			continue
		draw(blast)
		light(blast)


func make() -> Blast:
	# Drawn before every other effect: its soot darkens whatever is already there, and a
	# flame sorted behind it would show its quad's edges as dark steps.
	var ground_material := ShaderMaterial.new()
	ground_material.shader = FxShaders.shader("ground")
	ground_material.render_priority = -1
	var ground := MeshInstance3D.new()
	ground.mesh = _ground_mesh
	ground.material_override = ground_material
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.visible = false
	var dome_material := ShaderMaterial.new()
	dome_material.shader = FxShaders.shader("blast")
	var dome := MeshInstance3D.new()
	dome.mesh = _dome_mesh
	dome.material_override = dome_material
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dome.visible = false
	parent.add_child(ground)
	parent.add_child(dome)
	var blast := Blast.new()
	blast.ground = ground
	blast.ground_material = ground_material
	blast.dome = dome
	blast.dome_material = dome_material
	_pool.append(blast)
	return blast


func draw(blast: Blast) -> void:
	# The shader fades the ground in and out and animates it; this places it.
	var extent := blast.radius * BURST_PAD if blast.burst != FxBurst.DOME else blast.radius
	blast.ground.position = blast.position + Vector3.UP * GROUND_LIFT
	blast.ground.scale = Vector3(extent, 1.0, extent)
	blast.ground_material.set_shader_parameter("uExtent", Vector2(extent, extent))
	blast.ground_material.set_shader_parameter("uAge", blast.age)
	blast.ground_material.set_shader_parameter("uLife", blast.life)

	if blast.burst != FxBurst.DOME and blast.globe_material != null:
		place_globe(blast.dome, blast.globe_material, blast.position, blast.radius, blast.age, blast.burst)
		return

	var u := blast.age / DOME_TIME
	blast.dome.visible = u < 1.0
	if u >= 1.0:
		return
	var grow := 0.4 + 0.6 * (1.0 - (1.0 - u) * (1.0 - u))
	blast.dome.position = blast.position
	blast.dome.scale = Vector3(blast.radius * grow, blast.radius * grow * 0.8, blast.radius * grow)
	blast.dome_material.set_shader_parameter("uProgress", u)


## A globe swells fast and slows, then gives a last puff outward as it pops. Shared with
## effects that pop a globe of their own (a nova's, as [constant FxBurst.LIGHTNING]).
static func place_globe(node: MeshInstance3D, material: ShaderMaterial, centre: Vector3, radius: float, age: float, shape: int) -> void:
	var spark := shape == FxBurst.LIGHTNING
	var time := SPARK_TIME if spark else GLOBE_TIME
	var pop := SPARK_POP if spark else GLOBE_POP
	var u := age / time
	node.visible = u < 1.0
	if u >= 1.0:
		return
	var puff := maxf(u - pop, 0.0) / (1.0 - pop) * 0.2
	var swell := 1.0 - pow(1.0 - minf(u / pop, 1.0), 3.0)
	# Meets the ground where its ring's front is (the nova's outer ring, or the fire or ice
	# ring, on fx_ground's blast_front, the same ease as the swell), so the two read as one
	# burst.
	var front := FxTiming.nova_front(age, radius) if spark else radius * swell
	var footprint := maxf(front, radius * 0.15)
	var size := footprint / sqrt(1.0 - GLOBE_LIFT * GLOBE_LIFT) * (1.0 + puff)
	# Sunk a little into the ground, as if it burst out of it.
	node.position = centre + Vector3.UP * size * GLOBE_LIFT
	node.scale = Vector3.ONE * size
	material.set_shader_parameter("uProgress", u)


## A blast flashes as it goes off and dies down with its ring.
static func light(blast: Blast) -> void:
	var fade := clampf(minf(blast.age / 0.15, (blast.life - blast.age) / 0.5), 0.0, 1.0)
	var color: Color = FxTheme.fire_light() if blast.burst == FxBurst.FIRE else blast.color
	Fx.light(blast.position + Vector3.UP * 0.8, blast.radius * 2.2 + 1.0, color, 1.5 * exp(-blast.age * 3.5) * fade)
