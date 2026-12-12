class_name FxSigilLook
## How an aura's sigil is drawn.
## (Generated from the C# enum; each value is a plain int.)

enum {
	## A whole disc with the emblem in the middle: best for an aura on its own.
	DISC = 0,
	## Stacking: every aura on one character shares a single ring of runes round an empty middle
	## where they stand, and each adds a small badge with its emblem just outside it, at that
	## sigil's own angle, so any set of auras sits side by side.
	RING = 1,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1]

## Each value's name, as written above.
const NAMES := {
	0: "DISC",
	1: "RING",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
