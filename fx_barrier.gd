class_name FxBarrier
extends RefCounted
## A barrier that is still up round someone: light it where it is hit, keep it, or end it.

var _handle: FxHandle


func _init(handle: FxHandle = null) -> void:
	_handle = handle if handle != null else FxHandle.new()


func _live() -> FxCasts.Bubble:
	return _handle.live() as FxCasts.Bubble


var alive: bool:
	get:
		return _handle.alive


## Shows for [param seconds] more from now.
func keep(seconds: float) -> void:
	_handle.keep(seconds)


## A blow lands on it from [param from]: a flash where it strikes and a ripple of
## lit cells running out across the skin. The four latest hits show at once.
func hit(from: Vector3) -> void:
	var bubble := _live()
	if bubble != null:
		FxCasts.hit(bubble, from)
		var world := FxWorld.of(bubble.shell)
		if world != null:
			world.later(FxSound.PLATE, bubble.shell.global_position, 0.6)


## Fades it away.
func stop() -> void:
	_handle.stop()


## It gives way: it bursts in a flash of its colour and is gone. (C# [code]Break[/code].)
func burst() -> void:
	var bubble := _live()
	if bubble != null:
		bubble.broken = true
		var world := FxWorld.of(bubble.shell)
		if world != null:
			world.later(FxSound.GLASS, bubble.shell.global_position)
	_handle.stop()
