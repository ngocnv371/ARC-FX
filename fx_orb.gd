class_name FxOrb
extends RefCounted
## A storm orb that is still hanging in the air: where its heart is, for strikes to leave from.

var _handle: FxHandle


func _init(handle: FxHandle = null) -> void:
	_handle = handle if handle != null else FxHandle.new()


var alive: bool:
	get:
		return _handle.alive

## The orb's centre in the air (it bobs).
var heart: Vector3:
	get:
		var orb := _handle.live() as FxStorms.Orb
		return orb.heart if orb != null else Vector3.ZERO


func stop() -> void:
	_handle.stop()
