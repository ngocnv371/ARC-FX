class_name FxTheme
## The ARC palette: one colour per element, so every game's fire is the same fire. Colours are
## display (sRGB) values, as the shaders take them. A game may retint an element by assigning
## to [member colors] at startup, but the point is to leave it alone.

static var colors := {
	FxElement.PHYSICAL: Color(0.85, 0.92, 1.0),
	FxElement.FIRE: Color(1.0, 0.45, 0.1),
	FxElement.FROST: Color(0.6, 0.85, 1.0),
	FxElement.LIGHTNING: Color(0.75, 0.85, 1.0),
	FxElement.POISON: Color(0.35, 0.9, 0.2),
	FxElement.HOLY: Color(1.0, 0.78, 0.35),
	FxElement.SPIRIT: Color(0.6, 0.82, 1.0),
}


## The colour of [param element] (an [FxElement]).
static func of(element: int) -> Color:
	return colors[element]


## Each aura sigil's colour: an element's own for the elemental ones (so a retint carries
## over), the rest the ARC look's: green life, red might, silver guard, pale gold haste and
## violet arcane.
static func of_sigil(sigil: int) -> Color:
	match sigil:
		FxSigil.LIGHTNING:
			return colors[FxElement.LIGHTNING]
		FxSigil.FIRE:
			return colors[FxElement.FIRE]
		FxSigil.FROST:
			return colors[FxElement.FROST]
		FxSigil.POISON:
			return colors[FxElement.POISON]
		FxSigil.HOLY:
			return colors[FxElement.HOLY]
		FxSigil.LIFE:
			return Color(0.45, 1.0, 0.5)
		FxSigil.MIGHT:
			return Color(1.0, 0.3, 0.22)
		FxSigil.GUARD:
			return Color(0.82, 0.88, 0.98)
		FxSigil.HASTE:
			return Color(1.0, 0.95, 0.45)
		_:
			return Color(0.72, 0.45, 1.0)


## The colour a fire effect lights its surroundings with, whatever it is tinted.
static func fire_light() -> Color:
	return colors[FxElement.FIRE]
