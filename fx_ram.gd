class_name FxRam
## How a ram looks: a spectral shield held out in front, or a ball tumbling over (with dust and a tail of wind).
## (Generated from the C# enum; each value is a plain int.)

enum {
	SHIELD = 0,
	STONE = 1,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1]

## Each value's name, as written above.
const NAMES := {
	0: "SHIELD",
	1: "STONE",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
