class_name FxGround
## What a patch of ground looks like. The values are fx_ground.gdshader's styles.
## (Generated from the C# enum; each value is a plain int.)

enum {
	## A soft glow in the patch's colour.
	GLOW = 0,
	## Burning ground: flickering embers over a scorch.
	FIRE = 1,
	## A bubbling pool.
	POISON = 2,
	## Hoarfrost.
	FROST = 3,
	## A blow about to land: a thin red rim, and a ring growing out to meet it.
	WARNING = 8,
	## A ring of flame under a slowly turning bubble of fire.
	INFERNO = 9,
	## A poison cloud: a bubbling pool under a low dome of drifting green vapour.
	MIASMA = 10,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 8, 9, 10]

## Each value's name, as written above.
const NAMES := {
	0: "GLOW",
	1: "FIRE",
	2: "POISON",
	3: "FROST",
	8: "WARNING",
	9: "INFERNO",
	10: "MIASMA",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
