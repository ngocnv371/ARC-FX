class_name FxBurst
## An explosion's shape.
## (Generated from the C# enum; each value is a plain int.)

enum {
	## A churning dome that burns away over a shockwave and its afterglow.
	DOME = 0,
	## A globe of flame swelling over a ring of fire that rolls out with it, leaving a scorch.
	FIRE = 1,
	## A crystal globe swelling over a ring of ice that rolls out with it, then shattering, leaving hoarfrost.
	FROST = 2,
	## A globe of crackling lightning that pops as a small nova's rings land.
	LIGHTNING = 3,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3]

## Each value's name, as written above.
const NAMES := {
	0: "DOME",
	1: "FIRE",
	2: "FROST",
	3: "LIGHTNING",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
