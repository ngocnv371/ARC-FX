class_name FxModels
## Models a few effects borrow from the game: a game hands over its props here at startup, as
## Callables that return a fresh Node3D per call (or null). Left unset, each effect falls back to a
## shape of its own that reads the same from the game camera: a built prop for the shield, hammer
## and rock spike ([FxProps]), a plain one for the rest.

## A shield, for spectral shields (a shield ring, a shield charge). Fallback: a heater shield with a rim, a cross and a boss.
static var shield: Callable

## A rock spike, any of several (picked by the game per call). Fallback: a jagged crag of faceted rock, shards and rubble (a few looks).
static var rock_spike: Callable

## A large hammer, for the spectral hammer that smites. Fallback: a war maul with a banded, studded head.
static var hammer: Callable

## An arrow, any length (it is laid along its longest side, head at its +Z end, and scaled to 0.9 m). Fallback: a stick.
static var arrow: Callable

## A great axe, for the spectral thrown axe (scaled to 1.75 m along its haft). Fallback: a bar.
static var axe: Callable


## What [param hook] makes, or null when it is unset or makes nothing.
static func made(hook: Callable) -> Node3D:
	return hook.call() as Node3D if hook.is_valid() else null


static func shield_or_fallback() -> Node3D:
	var model := made(shield)
	if model != null:
		return model
	var mesh := MeshInstance3D.new()
	mesh.mesh = FxProps.shield()
	return FxKit.wrap(mesh)


static func rock_spike_or_fallback() -> Node3D:
	var model := made(rock_spike)
	if model != null:
		return model
	var mesh := MeshInstance3D.new()
	mesh.mesh = FxProps.rock_spike(randi_range(0, FxProps.ROCK_SPIKE_LOOKS - 1))
	# Flat facets lit by fx_crystal's fixed key light, so the jagged cut reads.
	mesh.material_override = FxKit.crystal(Color(0.44, 0.38, 0.32), Color(0.7, 0.6, 0.48), 0.25, 0.0)
	return FxKit.wrap(mesh)
