class_name FxSpike
## What spikes thrust out of the ground are made of.
## (Generated from the C# enum; each value is a plain int.)

enum {
	STONE = 0,
	ICE = 1,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1]

## Each value's name, as written above.
const NAMES := {
	0: "STONE",
	1: "ICE",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
