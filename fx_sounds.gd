class_name FxSounds
extends RefCounted
## What every effect sounds like, and how loud. Effects called from the game play their own sounds
## (a meteor's rush, then its blast as it lands; a skill's cast, then its hit at
## [method FxTiming.skill_hit]); what an effect spawns as part of itself stays quiet, so one
## call is one sound or one cast-and-hit. A game that has its own sounds for some effects turns
## these off with [member on], or plays them itself with [method Fx.sound].

## Where the sounds live (see [member FxShaders.ROOT]).
const ROOT := "res://addons/arc_fx/audio/"

## False: effects are silent ([method Fx.sound] too).
static var on := true

## The audio bus they play on.
static var bus: StringName = &"Master"

## Raises or lowers them all, in decibels.
static var volume_db := 0.0

## Each sound's takes ([code]name_1..takes[/code], or just [code]name[/code] for one) and how loud it is against the rest.
## Returns [name, takes, ext, gain].
static func file(sound: int) -> Array:
	match sound:
		FxSound.SWING: return ["swing", 3, "ogg", 0.9]
		FxSound.CHOP: return ["chop", 3, "ogg", 0.8]
		FxSound.HIT: return ["hit_physical", 3, "ogg", 0.9]
		FxSound.PLATE: return ["plate", 3, "ogg", 0.7]
		FxSound.GLASS: return ["glass", 3, "ogg", 0.7]
		FxSound.BOW: return ["bow", 4, "ogg", 0.9]
		FxSound.DODGE: return ["dodge", 2, "ogg", 0.9]
		FxSound.FIRE_CAST: return ["cast_fire", 3, "ogg", 0.9]
		FxSound.FROST_CAST: return ["cast_cold", 3, "ogg", 0.9]
		FxSound.LIGHTNING_CAST: return ["cast_lightning", 3, "ogg", 0.9]
		FxSound.FROST_HIT: return ["hit_cold", 3, "ogg", 0.8]
		FxSound.HOLY_HIT: return ["hit_holy", 3, "ogg", 0.6]
		FxSound.WHIRL: return ["whirl", 1, "wav", 0.9]
		FxSound.THROW: return ["throw", 1, "wav", 0.9]
		FxSound.LOB: return ["lob", 1, "wav", 0.9]
		FxSound.POISON_CAST: return ["cast_poison", 1, "wav", 0.9]
		FxSound.HOLY_CAST: return ["cast_holy", 1, "wav", 0.8]
		FxSound.SHADOW_CAST: return ["cast_shadow", 1, "wav", 0.9]
		FxSound.ARCANE_CAST: return ["cast_arcane", 1, "wav", 0.8]
		FxSound.WATER_CAST: return ["cast_water", 1, "wav", 0.9]
		FxSound.NATURE_CAST: return ["cast_nature", 1, "wav", 0.9]
		FxSound.FIRE_HIT: return ["hit_fire", 1, "wav", 1.0]
		FxSound.LIGHTNING_HIT: return ["hit_lightning", 1, "wav", 0.9]
		FxSound.POISON_HIT: return ["hit_poison", 1, "wav", 1.0]
		FxSound.SHADOW_HIT: return ["hit_shadow", 1, "wav", 1.0]
		FxSound.ARCANE_HIT: return ["hit_arcane", 1, "wav", 0.9]
		FxSound.WATER_HIT: return ["hit_water", 1, "wav", 1.0]
		FxSound.BOOM: return ["boom", 1, "wav", 0.9]
		FxSound.SLAM: return ["slam", 1, "wav", 0.9]
		FxSound.RUMBLE: return ["rumble", 1, "wav", 0.9]
		FxSound.BLINK: return ["blink", 1, "wav", 0.9]
		FxSound.BEAM: return ["beam", 1, "wav", 0.85]
		FxSound.AURA: return ["aura", 1, "wav", 0.7]
		FxSound.HEAL: return ["heal", 1, "wav", 0.8]
	return ["level_up", 1, "wav", 0.8]


## How loud something [param radius] across is: small things quieter, huge ones a little louder.
static func size(radius: float) -> float:
	return clampf(0.5 + radius / 6.0, 0.6, 1.15)


## A blast: fire booms, frost shatters, lightning cracks; any other is told by its colour
## (green splashes as poison, gold rings as holy, violet thumps as shadow, a strong blue
## chimes as arcane, the rest booms as dust).
static func blast(color: Color, burst: int) -> int:
	match burst:
		FxBurst.FIRE: return FxSound.BOOM
		FxBurst.FROST: return FxSound.GLASS
		FxBurst.LIGHTNING: return FxSound.LIGHTNING_HIT
	if color.s < 0.3:
		return FxSound.BOOM
	var hue := color.h * 360.0
	if hue < 30.0 or hue >= 335.0:
		return FxSound.BOOM
	elif hue < 65.0:
		return FxSound.HOLY_HIT
	elif hue < 170.0:
		return FxSound.POISON_HIT
	elif hue < 250.0:
		return FxSound.ARCANE_HIT
	return FxSound.SHADOW_HIT


## A patch of ground or an aura appearing; null for a plain glow or a warning, which are marks, not happenings.
static func ground(look: int) -> Variant:
	match look:
		FxGround.FIRE, FxGround.INFERNO: return FxSound.FIRE_CAST
		FxGround.FROST: return FxSound.FROST_CAST
		FxGround.POISON, FxGround.MIASMA: return FxSound.POISON_CAST
	return null


## A projectile leaving the hand.
static func launch(look: int) -> int:
	match look:
		FxShotLook.ARROW, FxShotLook.LIGHTNING_ARROW, FxShotLook.POISON_ARROW, FxShotLook.PHANTOM_ARROW, FxShotLook.FIRE_ARROW, FxShotLook.ICE_ARROW:
			return FxSound.BOW
		FxShotLook.AXE, FxShotLook.BONE_SPEAR: return FxSound.THROW
		FxShotLook.FIRE_BOLT, FxShotLook.FIREBALL: return FxSound.FIRE_CAST
		FxShotLook.ICE_SPEAR, FxShotLook.FROSTBOLT, FxShotLook.COLD_WAVE: return FxSound.FROST_CAST
		FxShotLook.SPARK: return FxSound.LIGHTNING_CAST
		FxShotLook.STEEL_WAVE: return FxSound.SWING
		FxShotLook.SKY_SPLIT: return FxSound.HOLY_CAST
	return FxSound.WHIRL


## A skill's sounds: one as it is cast, and one as it lands ([method FxTiming.skill_hit]),
## either null. Most go by their theme; what is drawn, thrown or done by the body
## (a bow, a dash, a blink, a whirl, a boulder, a heal) has its own.
## Returns [cast_or_null, hit_or_null].
static func of(skill: int) -> Array:
	var pair: Array
	match FxSkillThemes.of(skill):
		FxSkillTheme.BLADE: pair = [FxSound.SWING, FxSound.CHOP]
		FxSkillTheme.EARTH: pair = [FxSound.RUMBLE, FxSound.SLAM]
		FxSkillTheme.FIRE: pair = [FxSound.FIRE_CAST, FxSound.FIRE_HIT]
		FxSkillTheme.FROST: pair = [FxSound.FROST_CAST, FxSound.FROST_HIT]
		FxSkillTheme.STORM: pair = [FxSound.LIGHTNING_CAST, FxSound.LIGHTNING_HIT]
		FxSkillTheme.WATER: pair = [FxSound.WATER_CAST, FxSound.WATER_HIT]
		FxSkillTheme.NATURE: pair = [FxSound.NATURE_CAST, null]
		FxSkillTheme.ARCANE: pair = [FxSound.ARCANE_CAST, FxSound.ARCANE_HIT]
		FxSkillTheme.HOLY: pair = [FxSound.HOLY_CAST, FxSound.HOLY_HIT]
		FxSkillTheme.SHADOW: pair = [FxSound.SHADOW_CAST, FxSound.SHADOW_HIT]
		_: pair = [FxSound.AURA, null]
	var own_cast: Variant = cast_of(skill)
	var own_hit: Variant = hit_of(skill)
	return [own_cast if own_cast != null else pair[0], own_hit if own_hit != null else pair[1]]


static func cast_of(skill: int) -> Variant:
	if skill in [FxSkill.PHANTOM_DASH, FxSkill.GALE_STEP, FxSkill.LANDSLIDE_CHARGE, FxSkill.LEAP_SLAM, FxSkill.BLAZING_DASH,
			FxSkill.REWIND_STEP, FxSkill.SPIRIT_STEPS, FxSkill.FIREWING_DIVE, FxSkill.SNOW_OWL_DIVE]:
		return FxSound.DODGE
	if skill in [FxSkill.SHADOW_BLINK, FxSkill.FEY_RIFT, FxSkill.SHIFT_SHOT, FxSkill.THOUSAND_STEPS, FxSkill.PORTAL,
			FxSkill.NETHER_GATE, FxSkill.RIFT_TEAR, FxSkill.TIME_SLIP]:
		return FxSound.BLINK
	if skill in [FxSkill.ARROW_STORM, FxSkill.PIERCING_ARROW, FxSkill.LONGSHOT_BARRAGE, FxSkill.PHANTOM_ARCHERS,
			FxSkill.SKY_ARROWS, FxSkill.EMBER_VOLLEY, FxSkill.THORN_VOLLEY]:
		return FxSound.BOW
	if skill in [FxSkill.BOULDER_TOSS, FxSkill.CHAKRAM_RETURN, FxSkill.DIAMOND_LANCE, FxSkill.FEATHER_FAN, FxSkill.FROST_LANCE,
			FxSkill.GRAPPLE, FxSkill.REAPING_HOOK, FxSkill.OBSIDIAN_SHARDS, FxSkill.STONESHOT_FAN,
			FxSkill.PHOENIX_FEATHERS, FxSkill.CHAIN_SWEEP]:
		return FxSound.THROW
	if skill in [FxSkill.NAPALM_FLASK, FxSkill.LANTERN_TOSS, FxSkill.VENOM_SPIT, FxSkill.SOUL_BOMBER]:
		return FxSound.LOB
	if skill in [FxSkill.WHIRLWIND, FxSkill.STEEL_CYCLONE, FxSkill.TEMPEST, FxSkill.CYCLONE_WHORL, FxSkill.SAND_VORTEX,
			FxSkill.LEAF_CYCLONE, FxSkill.WHIRLPOOL, FxSkill.TIDAL_WHORL, FxSkill.BONE_WHORL, FxSkill.PETAL_STORM,
			FxSkill.MAPLE_GUST, FxSkill.GEAR_STORM, FxSkill.WRAITHSTORM, FxSkill.BUTTERFLY_WALTZ,
			FxSkill.RIBBON_DANCE, FxSkill.SWORD_HALO, FxSkill.HALO_CUT, FxSkill.EYE_OF_THE_STORM,
			FxSkill.ZEPHYR_RIBBONS]:
		return FxSound.WHIRL
	if skill in [FxSkill.TOXIC_NOVA, FxSkill.PLAGUE_CLOUD, FxSkill.SPORE_CLOUD, FxSkill.SWARM, FxSkill.BEE_SWARM,
			FxSkill.BLIGHT_POOL]:
		return FxSound.POISON_CAST
	if skill in [FxSkill.REGROWTH, FxSkill.MENDING_TOTEM, FxSkill.FOUNTAIN_OF_LIFE, FxSkill.BENEDICTION, FxSkill.SPIRIT_BLOOM,
			FxSkill.BUTTERFLY_RENEWAL, FxSkill.HEART_SURGE, FxSkill.SANCTUARY, FxSkill.LANTERNS_OF_HOPE,
			FxSkill.BLESSED_RAIN, FxSkill.RAIN_DANCE]:
		return FxSound.HEAL
	if skill in [FxSkill.LEVEL_UP, FxSkill.CROWN_OF_VICTORY, FxSkill.STAR_BLESSING, FxSkill.LUCKY_STAR]:
		return FxSound.LEVEL_UP
	if skill in [FxSkill.BLOODRAGE, FxSkill.WRATH_AURA]:
		return FxSound.FIRE_CAST
	if skill in [FxSkill.DARK_CROWN, FxSkill.LICH_FORM, FxSkill.UMBRAL_WARD]:
		return FxSound.SHADOW_CAST
	if skill in [FxSkill.AEGIS_OATH, FxSkill.CRYSTAL_AEGIS, FxSkill.SCALE_SHIELD, FxSkill.STONE_ARMOR, FxSkill.PEBBLE_ORBIT]:
		return FxSound.PLATE
	if skill in [FxSkill.MANA_SHIELD, FxSkill.MOONLIT_VEIL, FxSkill.MIRROR_IMAGES]:
		return FxSound.ARCANE_CAST
	return null


static func hit_of(skill: int) -> Variant:
	if skill in [FxSkill.SINGULARITY, FxSkill.COMBUSTION, FxSkill.SKYFIRE_METEOR, FxSkill.GLACIAL_COMET, FxSkill.GRAND_ROCKET,
			FxSkill.REBORN_STAR, FxSkill.SOUL_BOMBER, FxSkill.NEBULA_BURST, FxSkill.EMBER_MARK, FxSkill.FLAME_PILLAR,
			FxSkill.PYRE_STAR, FxSkill.SUN_FLARE, FxSkill.FIREWORK_BLOOM, FxSkill.THUNDERCLAP,
			FxSkill.NAPALM_FLASK]:
		return FxSound.BOOM
	if skill in [FxSkill.EXECUTION, FxSkill.ROLLING_CINDERSTONE, FxSkill.AVALANCHE, FxSkill.GUARDIANS_FALL,
			FxSkill.SNOW_OWL_DIVE, FxSkill.CHANDELIER_DROP, FxSkill.DUNE_ROLLER]:
		return FxSound.SLAM
	if skill in [FxSkill.MIRROR_SHARDS, FxSkill.RIME_SHACKLE, FxSkill.TIME_SHATTER, FxSkill.FROST_HEART, FxSkill.FROST_LANCE,
			FxSkill.ICE_PRISON, FxSkill.FROZEN_ROSE, FxSkill.FROST_WINDOW, FxSkill.GEODE_BURST,
			FxSkill.AMBER_TOMB]:
		return FxSound.GLASS
	if skill in [FxSkill.JUDGMENT, FxSkill.SOLAR_BRAND, FxSkill.RIFT_BEAM, FxSkill.PRISM_RAY, FxSkill.SOLAR_LANCE,
			FxSkill.RADIANT_LANCE, FxSkill.HALO_DESCENT, FxSkill.RECALL, FxSkill.SUNDERING_FINGER,
			FxSkill.DAWN_RAYS, FxSkill.SEAL_OF_LIGHT]:
		return FxSound.BEAM
	if skill in [FxSkill.SHADOW_BLINK, FxSkill.FEY_RIFT, FxSkill.SHIFT_SHOT, FxSkill.PORTAL]:
		return FxSound.BLINK
	if skill in [FxSkill.ARROW_STORM, FxSkill.PIERCING_ARROW, FxSkill.PHANTOM_ARCHERS, FxSkill.CRESCENT_KICK,
			FxSkill.YIN_YANG_PALM, FxSkill.CHAKRAM_RETURN]:
		return FxSound.HIT
	if skill in [FxSkill.SHIELD_BASH, FxSkill.RIPOSTE, FxSkill.SACRED_SHIELD]:
		return FxSound.PLATE
	if skill in [FxSkill.TOXIC_NOVA, FxSkill.VENOM_SPIT, FxSkill.SWARM, FxSkill.BEE_SWARM]:
		return FxSound.POISON_HIT
	if skill in [FxSkill.THORNBIND, FxSkill.THORN_VOLLEY, FxSkill.THORN_CROWN, FxSkill.THORN_MAZE, FxSkill.CREEPING_ROOTS,
			FxSkill.THORNLINE, FxSkill.WIDOWS_WEB]:
		return FxSound.CHOP
	if skill == FxSkill.HOLY_NOVA:
		return FxSound.HEAL
	return null
