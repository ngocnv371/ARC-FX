class_name FxPuffs
extends Node3D
## What a dead monster leaves behind as it shrinks away: a wisp of vapour in its body colour
## that swells and thins as it drifts up, and a cluster of bubbles in its accent colour that
## float off, wobble and pop one after another. Every puff and bubble in the field is one
## instance of a single multimesh (fx_bubble.gdshader draws both), so a horde dying at once
## costs one draw call; when the pool is full the oldest give way. Add one to the scene and
## call [method tick] from the game's clock.

const CAPACITY := 768
## The share of a bubble's life spent popping, at its end.
const POP_SHARE := 0.22


class Mote extends RefCounted:
	var position: Vector3
	var velocity: Vector3
	var size: float
	var age: float
	var life: float
	var seed_value: float
	var vapour: bool
	var color: Color


var _motes: Array[Mote] = []
var _count: int
var _multimesh: MultiMesh = null
var _random := RandomNumberGenerator.new() # its own: the game seeds GD's for reproducible runs


func _init() -> void:
	_motes.resize(CAPACITY)


func _ready() -> void:
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.use_custom_data = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_multimesh.mesh = quad
	_multimesh.instance_count = CAPACITY
	_multimesh.visible_instance_count = 0
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = _multimesh
	var material := ShaderMaterial.new()
	material.shader = FxShaders.shader("bubble")
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The motes are anywhere on the field, so the batch is never culled by its bounds.
	instance.custom_aabb = AABB(Vector3(-1e4, -10.0, -1e4), Vector3(2e4, 40.0, 2e4))
	add_child(instance)


## A body of [param size] (about its height in metres) evaporating where it stands
## at [param feet]: vapour in its [param body] colour, bubbles in it and
## its [param accent]. A [param big] one (an elite) gives off more.
func burst(feet: Vector3, size: float, body: Color, accent: Color, big := false) -> void:
	size = maxf(0.5, size)
	var centre := feet + Vector3.UP * size * 0.45
	body = body.lerp(Color.WHITE, 0.35)
	accent = accent.lerp(Color.WHITE, 0.25)

	var puffs := 3 if big else 2
	for i in puffs:
		var mote := Mote.new()
		mote.position = centre + _jitter(size * 0.25)
		mote.velocity = Vector3.UP * _rand(0.5, 0.9) + _jitter(0.3)
		mote.size = size * _rand(1.0, 1.4)
		mote.life = _rand(0.6, 0.85)
		mote.seed_value = _random.randf()
		mote.vapour = true
		mote.color = body
		_add(mote)

	var bubbles := roundi(5 + 4 * size) + (4 if big else 0)
	for i in bubbles:
		var jitter := _jitter(1.0)
		var spread := Vector3(jitter.x, 0.0, jitter.z)
		var mote := Mote.new()
		mote.position = centre + spread * size * 0.35 + Vector3.UP * _rand(-0.2, 0.25) * size
		mote.velocity = spread * _rand(0.4, 1.1) + Vector3.UP * _rand(0.9, 2.0)
		mote.size = size * _rand(0.16, 0.34)
		# Staggered, so they pop in a patter rather than all at once.
		mote.life = _rand(0.45, 1.0)
		mote.seed_value = _random.randf()
		mote.color = body if i % 3 == 0 else accent
		_add(mote)


## One small bubble of [param color] floating off from [param at], as a hit's mark.
func bubble(at: Vector3, color: Color) -> void:
	var jitter := _jitter(1.0)
	var spread := Vector3(jitter.x, 0.0, jitter.z)
	var mote := Mote.new()
	mote.position = at + spread * 0.15
	mote.velocity = spread * _rand(0.4, 0.9) + Vector3.UP * _rand(1.2, 1.8)
	mote.size = _rand(0.22, 0.3)
	mote.life = _rand(0.55, 0.75)
	mote.seed_value = _random.randf()
	mote.color = color
	_add(mote)


func tick(dt: float) -> void:
	for i in range(_count - 1, -1, -1):
		var m := _motes[i]
		m.age += dt
		if m.age >= m.life:
			_count -= 1
			_motes[i] = _motes[_count]
			continue
		# Bubbles wobble as they rise and slow down; vapour just drifts and spreads.
		var wobble := Vector3.ZERO if m.vapour else Vector3(sin(m.age * 9.0 + m.seed_value * 40.0), 0.0, cos(m.age * 7.0 + m.seed_value * 25.0)) * 0.6
		m.velocity *= exp(-(1.5 if m.vapour else 2.2) * dt)
		m.position += (m.velocity + wobble) * dt

	for i in _count:
		var m := _motes[i]
		var t := m.age / m.life
		var size: float
		var pop: float
		if m.vapour:
			size = m.size * (0.6 + 0.8 * sqrt(t))
			pop = 0.0
		else:
			# Blown up quickly, then held until it bursts.
			size = m.size * minf(1.0, 0.35 + t * 4.0)
			pop = maxf(0.0, (t - (1.0 - POP_SHARE)) / POP_SHARE)
		_multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), m.position))
		_multimesh.set_instance_color(i, m.color)
		_multimesh.set_instance_custom_data(i, Color(t, 1.0 if m.vapour else 0.0, m.seed_value, pop))
	_multimesh.visible_instance_count = _count


func _add(mote: Mote) -> void:
	# Full: the oldest makes way (the slot with the most of its life used up).
	if _count == CAPACITY:
		var oldest := 0
		for i in range(1, _count):
			if _motes[i].age / _motes[i].life > _motes[oldest].age / _motes[oldest].life:
				oldest = i
		_motes[oldest] = mote
		return
	_motes[_count] = mote
	_count += 1


func _rand(from: float, to: float) -> float:
	return _random.randf_range(from, to)


func _jitter(amount: float) -> Vector3:
	return Vector3(_rand(-1.0, 1.0), _rand(-1.0, 1.0), _rand(-1.0, 1.0)) * amount
