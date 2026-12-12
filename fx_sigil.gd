class_name FxSigil
## What an aura does, shown as the emblem in the middle of its sigil. The values are fx_sigil.gdshader's styles.
## (Generated from the C# enum; each value is a plain int.)

enum {
	## Lightning made stronger: a flickering bolt.
	LIGHTNING = 0,
	## Fire made stronger: three licking flames.
	FIRE = 1,
	## Frost made stronger: a slowly turning snowflake.
	FROST = 2,
	## Poison made stronger: a drop of venom with bubbles rising past it.
	POISON = 3,
	## Life (more of it, or regeneration): a beating cross.
	LIFE = 4,
	## Might (more damage): crossed swords with a gleam running along them.
	MIGHT = 5,
	## Guard (armour, less damage taken): a kite shield with a sheen sweeping across.
	GUARD = 6,
	## Haste (speed): three chevrons lit one after another.
	HASTE = 7,
	## Holy, or a blessing: a sun in a turning ring of rays.
	HOLY = 8,
	## Arcane (mana, spell power): a four-pointed star round a smaller one, a mote circling.
	ARCANE = 9,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]

## Each value's name, as written above.
const NAMES := {
	0: "LIGHTNING",
	1: "FIRE",
	2: "FROST",
	3: "POISON",
	4: "LIFE",
	5: "MIGHT",
	6: "GUARD",
	7: "HASTE",
	8: "HOLY",
	9: "ARCANE",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
