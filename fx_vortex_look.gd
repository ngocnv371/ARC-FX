class_name FxVortexLook
## What a blade vortex's blades are made of: plain steel, or one of the elements.
## (Generated from the C# enum; each value is a plain int.)

enum {
	## Bright steel trailing pale streaks.
	STEEL = 0,
	## Crimson blades trailing deep red streaks (the physical one).
	BLOOD = 1,
	## Charred blades glowing at the edges, trailing flickering flame.
	FIRE = 2,
	## Ice blades trailing finely streaked cold light.
	FROST = 3,
	## Blades of bright blue-white light trailing streaks whose cores crackle and jump.
	LIGHTNING = 4,
	## Venom-dark blades trailing deep green streaks.
	POISON = 5,
	## Gold blades trailing golden light.
	HOLY = 6,
	## Pale glowing blades trailing soft, drawn-out wisps.
	SPIRIT = 7,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]

## Each value's name, as written above.
const NAMES := {
	0: "STEEL",
	1: "BLOOD",
	2: "FIRE",
	3: "FROST",
	4: "LIGHTNING",
	5: "POISON",
	6: "HOLY",
	7: "SPIRIT",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
