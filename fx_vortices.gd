class_name FxVortices
extends RefCounted
## Blade vortices: small blades (steel, or of an element: see [FxVortexLook])
## whirling round someone, each on its own slightly tilted orbit at its own radius and height,
## so together they swirl rather than turn as one ring. Each blade is a faceted leaf blade lying
## flat (fx_crystal, so its facets glint as it turns) with a fading streak bent along its orbit
## behind it (fx_trail, in the look's colour and style). A vortex rides
## on a node and is renewed by calling again, which can also change how many blades it has:
## new ones swell in, dropped ones shrink away. Once nothing renews it, the blades fly out and go.

## The most blades one vortex shows.
const MAX_BLADES := 12
## How long the vortex takes to wind up, how long its blades take to fly out at the end, and how long one blade takes to come or go.
const IN := 0.25
const OUT := 0.3
const BLADE_FADE := 0.2
## A blade's length in metres, and how far round its orbit its streak reaches behind it (radians).
const BLADE_LENGTH := 0.5
const TRAIL_ARC := 1.4
## Radians a second the blades whirl round.
const SPIN := 8.5
## How far round each blade starts from the one before: the golden angle, so however many
## there are they are spread round evenly, and each new one lands in the widest gap.
const GOLDEN_ANGLE := 2.39996

## fx_trail.gdshader's styles.
const PLAIN_TRAIL := 0
const BLOOD_TRAIL := 1
const FIRE_TRAIL := 2
const FROST_TRAIL := 3
const LIGHTNING_TRAIL := 4
const SPIRIT_TRAIL := 5


## Each look's blades (fx_crystal's base and accent colours, its rim and glow) and trail
## (colour and fx_trail style). The trail colour also lights the ground.
## Returns [base, accent, rim, glow, trail, style].
static func _look_style(look: int) -> Array:
	match look:
		FxVortexLook.BLOOD:
			return [Color(0.36, 0.02, 0.03), Color(1.0, 0.25, 0.2), 0.9, 0.35, Color(0.85, 0.08, 0.06), BLOOD_TRAIL]
		FxVortexLook.FIRE:
			return [Color(0.12, 0.05, 0.03), Color(1.0, 0.5, 0.12), 1.0, 0.6, FxTheme.fire_light(), FIRE_TRAIL]
		FxVortexLook.FROST:
			return [Color(0.55, 0.8, 0.95), Color(0.85, 0.97, 1.0), 0.9, 0.35, FxTheme.of(FxElement.FROST), FROST_TRAIL]
		FxVortexLook.LIGHTNING:
			return [Color(0.5, 0.62, 0.95), Color(0.8, 0.9, 1.0), 1.0, 0.6, Color(0.55, 0.7, 1.0), LIGHTNING_TRAIL]
		FxVortexLook.POISON:
			return [Color(0.1, 0.2, 0.06), Color(0.5, 1.0, 0.3), 0.9, 0.45, FxTheme.of(FxElement.POISON), BLOOD_TRAIL]
		FxVortexLook.HOLY:
			return [Color(0.75, 0.55, 0.2), Color(1.0, 0.9, 0.6), 0.9, 0.5, FxTheme.of(FxElement.HOLY), PLAIN_TRAIL]
		FxVortexLook.SPIRIT:
			return [Color(0.35, 0.5, 0.8), Color(0.7, 0.88, 1.0), 1.0, 0.6, FxTheme.of(FxElement.SPIRIT), SPIRIT_TRAIL]
		_:
			return [Color(0.5, 0.55, 0.66), Color(0.88, 0.95, 1.0), 0.9, 0.3, Color(0.85, 0.92, 1.0), PLAIN_TRAIL]


## The look for an element's vortex: blood for physical.
static func look_of(element: int) -> int:
	match element:
		FxElement.FIRE:
			return FxVortexLook.FIRE
		FxElement.FROST:
			return FxVortexLook.FROST
		FxElement.LIGHTNING:
			return FxVortexLook.LIGHTNING
		FxElement.POISON:
			return FxVortexLook.POISON
		FxElement.HOLY:
			return FxVortexLook.HOLY
		FxElement.SPIRIT:
			return FxVortexLook.SPIRIT
		_:
			return FxVortexLook.BLOOD


class Blade extends RefCounted:
	var pivot: Node3D
	var steel: MeshInstance3D
	var trail: MeshInstance3D
	## Its orbit's share of the vortex's radius, its height, its tilt and how far round it is.
	var reach: float
	var height: float
	var tilt: Basis
	var angle: float
	var roll: float
	## How fully it is there, 0 to 1, easing toward whether it should be.
	var shown: float


class Vortex extends FxItem:
	var blades: Array[Blade] = []
	var follow: Node3D = null
	var count: int
	var radius: float
	var look: int
	var light: Color
	var dressed: bool


var kit: FxKit
var _vortices: Array[Vortex] = []
## FxVortexLook -> [blade ShaderMaterial, trail ShaderMaterial].
var _materials: Dictionary = {}
var _blade_mesh: ArrayMesh = _make_blade_mesh()
var _trail_mesh: ArrayMesh = _make_trail_mesh(TRAIL_ARC, 24)


func _init(kit: FxKit) -> void:
	self.kit = kit


func spawn(follow: Node3D, blades: int, radius: float, keep: float, look: int) -> FxHandle:
	var vortex: Vortex = null
	for v in _vortices:
		if v.active and v.follow == follow:
			vortex = v
			break
	if vortex == null:
		for v in _vortices:
			if not v.active:
				vortex = v
				break
		if vortex == null:
			vortex = _make()
		vortex.begin(keep)
		vortex.follow = follow
		var turn := randf() * TAU
		for i in vortex.blades.size():
			_shuffle(vortex.blades[i], turn + i * GOLDEN_ANGLE)
			vortex.blades[i].shown = 0.0
	elif vortex.age > vortex.life:
		# Renewed while flying out: wind back up from where it had got to.
		vortex.age = IN * (1.0 - (vortex.age - vortex.life) / OUT)
	vortex.life = vortex.age + keep
	vortex.count = clampi(blades, 0, MAX_BLADES)
	vortex.radius = radius
	if vortex.look != look or not vortex.dressed:
		vortex.look = look
		vortex.dressed = true
		vortex.light = _look_style(look)[4]
		var pair := _materials_of(look)
		var blade: ShaderMaterial = pair[0]
		var trail: ShaderMaterial = pair[1]
		for b in vortex.blades:
			b.steel.material_override = blade
			b.trail.material_override = trail
	_tick_vortex(vortex, 0.0)
	return FxHandle.new(vortex)


func tick(dt: float) -> void:
	for vortex in _vortices:
		if vortex.active:
			_tick_vortex(vortex, dt)


func _tick_vortex(vortex: Vortex, dt: float) -> void:
	vortex.age += dt
	var gone := vortex.follow == null or not is_instance_valid(vortex.follow)
	var after := vortex.age - vortex.life
	if after >= OUT or gone:
		vortex.active = false
		vortex.follow = null
		for blade in vortex.blades:
			blade.pivot.visible = false
		return
	# Winds up from tight to its full reach, and at the end flings its blades outward.
	var wind := clampf(vortex.age / IN, 0.0, 1.0)
	var fling := after / OUT if after > 0.0 else 0.0
	var reach := vortex.radius * (0.35 + 0.65 * (1.0 - (1.0 - wind) * (1.0 - wind))) * (1.0 + 0.6 * fling)
	var fade := 1.0 - fling
	var centre := Vector3(vortex.follow.position.x, 0.0, vortex.follow.position.z)

	var lit := 0.0
	for i in vortex.blades.size():
		var blade := vortex.blades[i]
		# Every blade turns, shown or not, so one that comes in later arrives in its gap.
		blade.angle += dt * SPIN * (0.6 + 0.4 * wind)
		var want := 1.0 if i < vortex.count else 0.0
		blade.shown = move_toward(blade.shown, want, dt / BLADE_FADE)
		if blade.shown <= 0.0:
			blade.pivot.visible = false
			continue
		blade.pivot.visible = true
		var shown := blade.shown * fade
		var r := reach * blade.reach
		blade.pivot.position = centre + Vector3.UP * blade.height
		blade.pivot.basis = blade.tilt * Basis(Vector3.UP, blade.angle)
		# The blade lies flat on its orbit, tip forward along its flight, rolling a little.
		blade.steel.transform = Transform3D(
			Basis(Vector3.FORWARD, sin(blade.angle * 0.5 + blade.roll) * 0.35).scaled(Vector3.ONE * BLADE_LENGTH * shown),
			Vector3(r, 0.0, 0.0))
		blade.trail.scale = Vector3(r, 1.0, r)
		blade.trail.set_instance_shader_parameter("uAlpha", shown)
		lit += shown
	Fx.light(centre + Vector3.UP * 0.9, vortex.radius * 1.5, vortex.light, 0.06 * lit)


## A fresh orbit for a blade starting at [param angle], so each vortex swirls its own
## way. They all turn at one speed, so they keep their spacing; the swirl comes from their
## differing reach, height and tilt.
static func _shuffle(blade: Blade, angle: float) -> void:
	blade.reach = randf_range(0.6, 1.0)
	blade.height = randf_range(0.55, 1.35)
	var axis := Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
	blade.tilt = Basis(axis, randf_range(-0.25, 0.25))
	blade.angle = angle
	blade.roll = randf() * TAU


## Returns [blade ShaderMaterial, trail ShaderMaterial].
func _materials_of(look: int) -> Array:
	if _materials.has(look):
		return _materials[look]
	var style_of := _look_style(look)
	var colour: Color = style_of[0]
	var accent: Color = style_of[1]
	var rim: float = style_of[2]
	var glow: float = style_of[3]
	var trail_colour: Color = style_of[4]
	var style: int = style_of[5]
	var trail := FxKit.shader("trail")
	trail.set_shader_parameter("uColor", FxKit.rgb(trail_colour))
	trail.set_shader_parameter("uStyle", style)
	var pair := [FxKit.crystal(colour, accent, rim, glow), trail]
	_materials[look] = pair
	return pair


func _make() -> Vortex:
	var blades: Array[Blade] = []
	blades.resize(MAX_BLADES)
	for i in MAX_BLADES:
		var pivot := Node3D.new()
		pivot.visible = false
		var pair := _materials_of(FxVortexLook.STEEL)
		var blade_material: ShaderMaterial = pair[0]
		var trail_material: ShaderMaterial = pair[1]
		var steel := FxKit.mesh(_blade_mesh, blade_material)
		var trail := FxKit.mesh(_trail_mesh, trail_material)
		pivot.add_child(steel)
		pivot.add_child(trail)
		kit.parent.add_child(pivot)
		var blade := Blade.new()
		blade.pivot = pivot
		blade.steel = steel
		blade.trail = trail
		blade.tilt = Basis.IDENTITY
		blades[i] = blade
	var vortex := Vortex.new()
	vortex.blades = blades
	_vortices.append(vortex)
	return vortex


## A leaf blade a metre long lying flat, its tip toward -Z (the way it flies): a kite outline
## with a ridge down its middle on both faces, flat shaded so each half catches the light
## on its own, and a short tang behind.
static func _make_blade_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0xFFFFFFFF)
	var tip := Vector3(0.0, 0.0, -0.5)
	var left := Vector3(-0.13, 0.0, 0.12)
	var right := Vector3(0.13, 0.0, 0.12)
	var heel := Vector3(0.0, 0.0, 0.3)
	var up := Vector3(0.0, 0.035, 0.02)
	var down := Vector3(0.0, -0.035, 0.02)
	# Wound to face away from the centre of the piece it is on (each piece is convex);
	# Godot's front faces wind clockwise as seen from outside.
	var centre := Vector3.ZERO
	for ridge in [up, down]:
		_tri(st, centre, tip, left, ridge)
		_tri(st, centre, tip, ridge, right)
		_tri(st, centre, left, heel, ridge)
		_tri(st, centre, ridge, heel, right)
	# The tang: a thin wedge behind the heel.
	var tang_end := Vector3(0.0, 0.0, 0.5)
	var tang_l := Vector3(-0.03, 0.0, 0.3)
	var tang_r := Vector3(0.03, 0.0, 0.3)
	var tang_up := Vector3(0.0, 0.02, 0.38)
	var tang_down := Vector3(0.0, -0.02, 0.38)
	centre = Vector3(0.0, 0.0, 0.38)
	for ridge in [tang_up, tang_down]:
		_tri(st, centre, tang_l, tang_end, ridge)
		_tri(st, centre, ridge, tang_end, tang_r)
		_tri(st, centre, tang_l, ridge, tang_r)
	st.generate_normals()
	return st.commit()


## [method _make_blade_mesh]'s local [code]Tri[/code]: one face, wound away from [param centre].
static func _tri(st: SurfaceTool, centre: Vector3, a: Vector3, b: Vector3, c: Vector3) -> void:
	if (b - a).cross(c - a).dot((a + b + c) / 3.0 - centre) < 0.0:
		var swap := b
		b = c
		c = swap
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)


## A flat ribbon along a unit circle in the XZ plane, from [param arc] radians behind
## +X up to +X (orbits turn from +X toward -Z): UV.x 0 at its tail to 1 at its head, UV.y across.
## Scaled by the orbit's radius, its width scales with it.
static func _make_trail_mesh(arc: float, steps: int) -> ArrayMesh:
	const HALF_WIDTH := 0.09
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Behind the blade is the way it came: from +X back toward +Z.
	var at := func(u: float, side: float) -> Vector3:
		var a := arc * (1.0 - u)
		return Vector3(cos(a), 0.0, sin(a)) * (1.0 + side * HALF_WIDTH)
	var v := func(p: Vector3, u: float, w: float) -> void:
		st.set_uv(Vector2(u, w))
		st.add_vertex(p)
	for i in steps:
		var u0 := float(i) / steps
		var u1 := float(i + 1) / steps
		var a0: Vector3 = at.call(u0, -1.0)
		var b0: Vector3 = at.call(u0, 1.0)
		var a1: Vector3 = at.call(u1, -1.0)
		var b1: Vector3 = at.call(u1, 1.0)
		v.call(a0, u0, 0.0)
		v.call(b0, u0, 1.0)
		v.call(a1, u1, 0.0)
		v.call(b0, u0, 1.0)
		v.call(b1, u1, 1.0)
		v.call(a1, u1, 0.0)
	return st.commit()
