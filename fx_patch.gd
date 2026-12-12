class_name FxPatch
extends RefCounted
## A handle on a patch of ground that is still showing. Lets the game move it, keep it longer or
## end it; does nothing once the patch has gone, even if its slot was reused.

var _patch: FxPatches.Patch = null
var _generation := 0


func _init(patch: FxPatches.Patch = null) -> void:
	_patch = patch
	if patch != null:
		_generation = patch.generation


func _live() -> FxPatches.Patch:
	if _patch != null and _patch.active and _patch.generation == _generation:
		return _patch
	return null


## Still on screen.
var alive: bool:
	get:
		return _live() != null

## How long it has been showing (0 the frame it is made).
var age: float:
	get:
		var p := _live()
		return p.age if p != null else 0.0

## Its centre on the ground (only X and Z count). Ignored while it follows a node.
var position: Vector3:
	get:
		var p := _live()
		return p.position if p != null else Vector3.ZERO
	set(value):
		var p := _live()
		if p != null:
			p.position = Vector3(value.x, 0.0, value.z)

var radius: float:
	get:
		var p := _live()
		return p.radius if p != null else 0.0
	set(value):
		var p := _live()
		if p != null:
			p.radius = value

## How strongly it shows, 1 by default: scales its glow, its darkening of the ground and the
## light it casts alike (a game's warnings, say, turned down so they don't shout over the fight).
var strength: float:
	get:
		var p := _live()
		return p.strength if p != null else 0.0
	set(value):
		var p := _live()
		if p != null:
			p.strength = maxf(0.0, value)
			p.ground_material.set_shader_parameter("uStrength", p.strength)


## Shows for [param seconds] more from now.
func keep(seconds: float) -> void:
	var p := _live()
	if p != null:
		p.life = p.age + seconds


## Fades out now, over the shader's own fade.
func stop() -> void:
	keep(0.3)
