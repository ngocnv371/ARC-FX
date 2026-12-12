class_name FxSmite
## What a smite brings down from the sky.
## (Generated from the C# enum; each value is a plain int.)

enum {
	FIST = 0,
	HAMMER = 1,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1]

## Each value's name, as written above.
const NAMES := {
	0: "FIST",
	1: "HAMMER",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
