class_name FxShrine
extends RefCounted
## A shrine standing somewhere: take it, ask whether it has been, or take it away.

var _handle: FxHandle


func _init(handle: FxHandle = null) -> void:
	_handle = handle if handle != null else FxHandle.new()


func _live() -> FxShrines.Shrine:
	return _handle.live() as FxShrines.Shrine


## Still standing (charged or spent).
var alive: bool:
	get:
		return _handle.alive


## Its power has been taken: it stands dark.
var taken: bool:
	get:
		var shrine := _live()
		return shrine != null and shrine.taker != null


## [param who] takes it: its gem flares and breaks, its light rushes out across the
## ground in a burst and streams into them (reaching them [code]FxTiming.SHRINE_REACH[/code]
## later, the moment to give the boon, where a heal washes up them), and the stone goes dark.
## With [param boon] above 0, the shrine's sigil then lies at their feet for that many
## seconds, the boon's time; renew or end it with [method Fx.sigil]
## as for any aura. Taking a spent shrine does nothing.
func take(who: Node3D, boon: float = 0.0) -> void:
	var shrine := _live()
	if shrine != null and shrine.taker == null:
		FxShrines.take(shrine, who, boon)
		# The gem breaks, and its light reaches the taker.
		var world := FxWorld.of(shrine.root)
		if world != null:
			world.later(FxSound.GLASS, shrine.root.position, 0.7)
			world.later(FxSound.LEVEL_UP, who.position, 0.8, FxTiming.SHRINE_REACH)


## Takes it away, charged or spent.
func stop() -> void:
	_handle.stop()
