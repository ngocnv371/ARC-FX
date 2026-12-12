class_name FxHandle
extends RefCounted
## A handle on an effect that is still showing: keep it longer, or stop it. Does nothing once
## the effect has gone, even if its pooled slot was reused. [code]FxHandle.new()[/code] is inert.

var _item: FxItem
var _generation := 0

## Still on screen.
var alive: bool:
	get:
		return live() != null

## How long it has been showing.
var age: float:
	get:
		var item := live()
		return item.age if item != null else 0.0


func _init(item: FxItem = null) -> void:
	_item = item
	if item != null:
		_generation = item.generation


## The effect while it is still this one's, else null.
func live() -> FxItem:
	if _item != null and _item.active and _item.generation == _generation:
		return _item
	return null


## Shows for [param seconds] more from now.
func keep(seconds: float) -> void:
	var item := live()
	if item != null:
		item.life = item.age + seconds


## Ends it (most effects vanish; a few fade out).
func stop() -> void:
	var item := live()
	if item != null:
		item.stop()
