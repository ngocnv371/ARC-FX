class_name FxIreCast
extends RefCounted
## A Divine Ire being cast. Until it fires ([code]FxTiming.IRE_WINDUP[/code] after it starts),
## the game keeps it on the caster and turned toward its aim with [method aim]; after
## that it ignores aiming and fires along the last line it was given.

var _handle: FxHandle


func _init(handle: FxHandle = null) -> void:
	_handle = handle if handle != null else FxHandle.new()


var alive: bool:
	get:
		return _handle.alive

var handle: FxHandle:
	get:
		return _handle


## Holds the gathering light in front of [param caster], aimed along [param direction].
func aim(caster: Vector3, direction: Vector3) -> void:
	var ire := _handle.live() as FxIres.Ire
	if ire != null and not ire.fired:
		ire.caster = caster
		ire.direction = FxKit.flat(direction).normalized()
