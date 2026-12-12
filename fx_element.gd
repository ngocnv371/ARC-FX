class_name FxElement
## What an effect is made of. Picks its colour from [FxTheme] and, for some effects, its shape.
## (Generated from the C# enum; each value is a plain int.)

enum {
	PHYSICAL = 0,
	FIRE = 1,
	FROST = 2,
	LIGHTNING = 3,
	POISON = 4,
	HOLY = 5,
	SPIRIT = 6,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 4, 5, 6]

## Each value's name, as written above.
const NAMES := {
	0: "PHYSICAL",
	1: "FIRE",
	2: "FROST",
	3: "LIGHTNING",
	4: "POISON",
	5: "HOLY",
	6: "SPIRIT",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
