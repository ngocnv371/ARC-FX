class_name FxShot
extends RefCounted
## A projectile's look, placed by the game every frame along its flight. ARC FX turns it to face
## its velocity (an axe spins flat instead, a tornado stands upright with its debris whirling),
## lights the ground under a spell (a storm tornado also calls down bolts that strike it), and shows the parts it has for being stuck in the ground.
## Release it when the flight is over; the handle goes inert once released.

var _handle: FxHandle

var alive: bool:
	get:
		return _handle.alive


func _init(handle: FxHandle = null) -> void:
	_handle = handle if handle != null else FxHandle.new()


func _live() -> FxShots.Shot:
	return _handle.live() as FxShots.Shot


## Puts it at [param position] heading along [param velocity], drawn at
## [param size] (and lighting that far round a spell) times [param grow]
## (for one swelling in or dying away). A [param lit] spell lights the ground under it.
func place(position: Vector3, velocity: Vector3, size := 1.0, grow := 1.0, lit := true) -> void:
	var shot := _live()
	if shot != null:
		if shot.launch != null:
			var launch_sound: int = shot.launch
			shot.launch = null
			var world := FxWorld.of(shot.node)
			if world != null:
				world.later(launch_sound, position)
		FxShots.place(shot, position, velocity, size, grow, lit)


## Sounds [param sound] where it is first placed.
func launch(sound: int) -> void:
	var shot := _live()
	if shot != null:
		shot.launch = sound


## Shows or hides it (a shot waiting its turn to drop is hidden).
func show(visible: bool) -> void:
	var shot := _live()
	if shot != null:
		shot.node.visible = visible


## Swaps the parts shown in flight for those shown once stuck in the ground, or back.
func stick(stuck: bool) -> void:
	var shot := _live()
	if shot != null:
		FxShots.show_stuck(shot, stuck)


## For a fading shot or a wave: how much of its flight is left, 1 at launch to 0 at the end (it dims, or widens).
func strength(left: float) -> void:
	var shot := _live()
	if shot != null and shot.fading != null:
		shot.fading.set_instance_shader_parameter("uStrength", left)


## Hides it and gives its node back to the pool.
func release() -> void:
	_handle.stop()
