class_name FxShotLook
## What a projectile looks like: an arrow (plain or elemental), a thrown axe, or a spell.
## (Generated from the C# enum; each value is a plain int.)

enum {
	ARROW = 0,
	FIRE_BOLT = 1,
	FIREBALL = 2,
	ICE_SPEAR = 3,
	SPARK = 4,
	AXE = 5,
	LIGHTNING_ARROW = 6,
	POISON_ARROW = 7,
	PHANTOM_ARROW = 8,
	FIRE_ARROW = 9,
	ICE_ARROW = 10,
	COLD_WAVE = 11,
	FROSTBOLT = 12,
	TORNADO = 13,
	STEEL_WAVE = 14,
	STORM_TORNADO = 15,
	FIRE_TORNADO = 16,
	ICE_TORNADO = 17,
	SKY_SPLIT = 18,
	BONE_SPEAR = 19,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19]

## Each value's name, as written above.
const NAMES := {
	0: "ARROW",
	1: "FIRE_BOLT",
	2: "FIREBALL",
	3: "ICE_SPEAR",
	4: "SPARK",
	5: "AXE",
	6: "LIGHTNING_ARROW",
	7: "POISON_ARROW",
	8: "PHANTOM_ARROW",
	9: "FIRE_ARROW",
	10: "ICE_ARROW",
	11: "COLD_WAVE",
	12: "FROSTBOLT",
	13: "TORNADO",
	14: "STEEL_WAVE",
	15: "STORM_TORNADO",
	16: "FIRE_TORNADO",
	17: "ICE_TORNADO",
	18: "SKY_SPLIT",
	19: "BONE_SPEAR",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
