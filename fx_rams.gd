class_name FxRams
extends RefCounted
## Something running a line through the crowd. A shield charge holds a spectral shield
## (fx_spectral) out in front at chest height, tipped back so the camera sees its face. A
## rolling stone throws up dust behind it and trails a few pale strands of wind off the path it
## has just rolled, which drain away once it stops. Each follows a position the game gives
## (a function, called every frame) until that gives null or its time is up.

const DUST_EVERY := 0.07
const FADE := 0.08
## How far the shield's face is tipped up (rise over run): far enough to show its face even running away from the camera.
const SHIELD_TIP := 1.5
## How far ahead of the one charging the shield is held, in metres at size 1.
const SHIELD_REACH := 1.35
const SHIELD_COLOR := Color(1.0, 0.8, 0.42)
## A stone's wind tail: how long a point of it lasts, how many strands twist round its path, their colour.
const TAIL_TIME := 0.22
const TAIL_STRANDS := 3
const TAIL_SAMPLES := 28 # along each strand, so it curves smoothly whatever the frame rate
const TAIL_TWIST := 4.5 # radians a strand turns round the path from the ball to its end
const TAIL_COLOR := Color(0.85, 0.95, 1.0)


class Ram extends FxItem:
	## A Callable returning a Vector3, or null once it is over.
	var at: Callable
	var shield: Node3D = null
	var parts: Array[GeometryInstance3D] = []
	var look: int
	var direction: Vector3
	var size: float
	var next_dust: float
	## A stone's wind tail: where the ball has been lately (on the ground) and how long ago.
	var tail: MeshInstance3D = null
	## Each point is [at: Vector3, age: float].
	var trail: Array = []
	## Still under way; once over, it stays active only while its tail fades.
	var running: bool


var kit: FxKit
var world: FxWorld
var _pool: Array[Ram] = []
var _tail_material: StandardMaterial3D = null


func _init(kit: FxKit, world: FxWorld) -> void:
	self.kit = kit
	self.world = world


func spawn(look: int, at: Callable, direction: Vector3, life: float, size: float) -> FxHandle:
	var ram: Ram = null
	for r in _pool:
		if not r.active and r.look == look:
			ram = r
			break
	if ram == null:
		ram = Ram.new()
		ram.at = at
		ram.look = look
		_pool.append(ram)
		if look == FxRam.SHIELD:
			_make_shield(ram)
		else:
			_make_tail(ram)
	ram.begin(life)
	ram.running = true
	ram.trail.clear()
	ram.at = at
	ram.direction = FxKit.flat(direction).normalized() if FxKit.flat(direction).length_squared() > 1e-4 else Vector3.FORWARD
	ram.size = size
	ram.next_dust = 0.0
	if ram.shield != null:
		ram.shield.visible = true
	_tick_ram(ram, 0.0)
	return FxHandle.new(ram)


func tick(dt: float) -> void:
	for ram in _pool:
		if ram.active:
			_tick_ram(ram, dt)


func _tick_ram(ram: Ram, dt: float) -> void:
	ram.age += dt
	var at = ram.at.call() if ram.running and ram.age <= ram.life else null
	if at == null and ram.running:
		ram.running = false
		if ram.shield != null:
			ram.shield.visible = false
	if ram.tail != null:
		_draw_tail(ram, dt, at)
	if at == null:
		ram.active = ram.trail.size() > 0
		return
	var now: Vector3 = FxKit.flat(at)

	if ram.shield != null:
		# Held well out in front at chest height (clear of the body even tipped back), its face
		# forward and tipped back so the camera sees it. The model's face is on its +Z side, so it
		# is turned round after look_at aims -Z.
		var shield := ram.shield
		shield.position = now + ram.direction * SHIELD_REACH * ram.size + Vector3.UP * 1.1 * ram.size
		shield.look_at(shield.position + ram.direction + Vector3.UP * SHIELD_TIP, Vector3.UP)
		shield.rotate_object_local(Vector3.UP, PI)
		shield.scale = Vector3.ONE * ram.size
		var alpha := minf(1.0, ram.age / FADE) * minf(1.0, (ram.life - ram.age) / FADE)
		for part in ram.parts:
			part.set_instance_shader_parameter("uAlpha", alpha)
	else:
		ram.next_dust -= dt
		if ram.next_dust <= 0.0:
			# A trail of dust thrown up behind the tumbling ball.
			ram.next_dust = DUST_EVERY
			world.patch(now - ram.direction * 0.4 * ram.size, 0.55 * ram.size, 0.45, FxSlams.DUST_COLOR)


## The stone's tail of wind: a few pale strands streaming off the path the ball has just
## rolled, waving from side to side, brightest at the ball, thinning and spreading out as they trail off.
## Once the ball stops ([param at] null) the tail drains away behind it.
func _draw_tail(ram: Ram, dt: float, at) -> void:
	var trail := ram.trail
	for i in trail.size():
		trail[i] = [trail[i][0], trail[i][1] + dt]
	for i in range(trail.size() - 1, -1, -1):
		if trail[i][1] >= TAIL_TIME:
			trail.remove_at(i)
	if at != null:
		trail.insert(0, [FxKit.flat(at), 0.0])
	var mesh := ram.tail.mesh as ImmediateMesh
	mesh.clear_surfaces()
	ram.tail.visible = trail.size() > 1
	if trail.size() < 2:
		return

	var eye := Vector3.UP * 20.0
	var viewport := kit.parent.get_viewport()
	if viewport != null and viewport.get_camera_3d() != null:
		eye = viewport.get_camera_3d().global_position
	var middle := Vector3.UP * 0.55 * ram.size
	var side := Vector3.UP.cross(ram.direction)
	var length: float = trail[-1][1]
	for strand in TAIL_STRANDS:
		var phase := TAU * strand / TAIL_STRANDS + ram.age * 6.0
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _tail_material)
		for j in TAIL_SAMPLES + 1:
			var age := length * j / TAIL_SAMPLES
			var k := age / TAIL_TIME
			# Each strand at its own height, waving from side to side and opening out as it trails off
			# (a sideways wave, not a coil, which the high camera would see as jagged cusps).
			var height := lerpf(-0.45, 0.45, strand / (TAIL_STRANDS - 1.0) if TAIL_STRANDS > 1 else 0.5) * ram.size
			var wave := side * sin(phase - k * TAIL_TWIST) * ram.size * lerpf(0.15, 0.6, k)
			var spot := _trail_at(trail, age) + middle + Vector3.UP * height + wave
			# Flat across the roll rather than the strand, so the ribbon never twists edge-on into a kink.
			var across := ram.direction.cross(eye - spot)
			across = across.normalized() if across.length_squared() > 1e-6 else side
			# Thin at the ball, fullest a little behind it, tapering to nothing at the end.
			var width := 0.11 * ram.size * sin(PI * pow(minf(k, 1.0), 0.6))
			var alpha := 0.8 * (1.0 - k) * minf(1.0, j / 3.0)
			mesh.surface_set_color(Color(TAIL_COLOR, alpha))
			mesh.surface_add_vertex(spot - across * width)
			mesh.surface_add_vertex(spot + across * width)
		mesh.surface_end()


## Where the ball was [param age] seconds ago, between the trail's points (newest first).
static func _trail_at(trail: Array, age: float) -> Vector3:
	for i in range(1, trail.size()):
		if trail[i][1] >= age:
			var span: float = trail[i][1] - trail[i - 1][1]
			var a: Vector3 = trail[i - 1][0]
			return a.lerp(trail[i][0], (age - trail[i - 1][1]) / span if span > 1e-6 else 0.0)
	return trail[-1][0]


func _make_tail(ram: Ram) -> void:
	if _tail_material == null:
		_tail_material = StandardMaterial3D.new()
		_tail_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_tail_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_tail_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_tail_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_tail_material.vertex_color_use_as_albedo = true
		_tail_material.no_depth_test = false
	ram.tail = MeshInstance3D.new()
	ram.tail.mesh = ImmediateMesh.new()
	ram.tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ram.tail.visible = false
	kit.parent.add_child(ram.tail)


func _make_shield(ram: Ram) -> void:
	var shield := Node3D.new()
	shield.visible = false
	shield.add_child(FxKit.facing(FxModels.shield_or_fallback(), 1.5))
	ram.parts = FxKit.paint(shield, FxKit.spectral(SHIELD_COLOR))
	kit.parent.add_child(shield)
	ram.shield = shield
