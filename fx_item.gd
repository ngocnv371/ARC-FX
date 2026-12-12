class_name FxItem
extends RefCounted
## Something pooled that a handle can point at: alive while active and of the same generation.

var active := false
var generation := 0
var age := 0.0
var life := 0.0


## Marks it in use with a fresh generation, so handles to its last use go inert.
func begin(span: float) -> void:
	active = true
	generation += 1
	age = 0.0
	life = span


## Called by [method FxHandle.stop]; by default it ends now.
func stop() -> void:
	life = age
