class_name FxSkillTheme
## What a skill is made of, by look: the gallery groups skills by it and [FxSounds] picks their sounds by it.
## (Generated from the C# enum; each value is a plain int.)

enum {
	BLADE = 0,
	EARTH = 1,
	FIRE = 2,
	FROST = 3,
	STORM = 4,
	WATER = 5,
	NATURE = 6,
	ARCANE = 7,
	HOLY = 8,
	SHADOW = 9,
	BUFF = 10,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

## Each value's name, as written above.
const NAMES := {
	0: "BLADE",
	1: "EARTH",
	2: "FIRE",
	3: "FROST",
	4: "STORM",
	5: "WATER",
	6: "NATURE",
	7: "ARCANE",
	8: "HOLY",
	9: "SHADOW",
	10: "BUFF",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
