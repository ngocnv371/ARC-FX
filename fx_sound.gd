class_name FxSound
## The sounds effects make, shared: many effects play the same one (every fire spell leaves the
## hand with [FireCast]). Each is a few takes in [code]audio/[/code], played at random a touch
## above or below pitch so repeats don't drone.
## (Generated from the C# enum; each value is a plain int.)

enum {
	SWING = 0,
	CHOP = 1,
	HIT = 2,
	PLATE = 3,
	GLASS = 4,
	BOW = 5,
	DODGE = 6,
	WHIRL = 7,
	THROW = 8,
	LOB = 9,
	FIRE_CAST = 10,
	FROST_CAST = 11,
	LIGHTNING_CAST = 12,
	POISON_CAST = 13,
	HOLY_CAST = 14,
	SHADOW_CAST = 15,
	ARCANE_CAST = 16,
	WATER_CAST = 17,
	NATURE_CAST = 18,
	FIRE_HIT = 19,
	FROST_HIT = 20,
	LIGHTNING_HIT = 21,
	POISON_HIT = 22,
	HOLY_HIT = 23,
	SHADOW_HIT = 24,
	ARCANE_HIT = 25,
	WATER_HIT = 26,
	BOOM = 27,
	SLAM = 28,
	RUMBLE = 29,
	BLINK = 30,
	BEAM = 31,
	AURA = 32,
	HEAL = 33,
	LEVEL_UP = 34,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34]

## Each value's name, as written above.
const NAMES := {
	0: "SWING",
	1: "CHOP",
	2: "HIT",
	3: "PLATE",
	4: "GLASS",
	5: "BOW",
	6: "DODGE",
	7: "WHIRL",
	8: "THROW",
	9: "LOB",
	10: "FIRE_CAST",
	11: "FROST_CAST",
	12: "LIGHTNING_CAST",
	13: "POISON_CAST",
	14: "HOLY_CAST",
	15: "SHADOW_CAST",
	16: "ARCANE_CAST",
	17: "WATER_CAST",
	18: "NATURE_CAST",
	19: "FIRE_HIT",
	20: "FROST_HIT",
	21: "LIGHTNING_HIT",
	22: "POISON_HIT",
	23: "HOLY_HIT",
	24: "SHADOW_HIT",
	25: "ARCANE_HIT",
	26: "WATER_HIT",
	27: "BOOM",
	28: "SLAM",
	29: "RUMBLE",
	30: "BLINK",
	31: "BEAM",
	32: "AURA",
	33: "HEAL",
	34: "LEVEL_UP",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
