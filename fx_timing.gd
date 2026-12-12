class_name FxTiming
extends RefCounted
## When effects that unfold over time reach things, so a game's hits can land as the picture
## says they do. Effects only draw; these numbers are the contract between the two.

## A nova's rings reach their full radius after this long (easing out), and are gone after [constant NOVA_LIFE].
const NOVA_SPREAD := 0.25
const NOVA_LIFE := 0.7
## How deep the ring of lightning at a nova's edge is, in metres.
const NOVA_BAND := 1.2
## Where a nova's inner ring of sparks stops, as a share of its radius.
const NOVA_INNER := 0.55


## How far a nova's rings have come after [param age] seconds.
static func nova_front(age: float, radius: float) -> float:
	var spread := minf(age / NOVA_SPREAD, 1.0)
	return radius * (1.0 - (1.0 - spread) * (1.0 - spread))


## Divine Ire: how long light gathers before the beam fires, then how long the beam lingers.
const IRE_WINDUP := 0.6
const IRE_LINGER := 0.5
## How far ahead of the caster the beam starts.
const IRE_LEAD := 0.6

## An arc's jump ([method Fx.arc]): how long its bolt shows, and the beat between one jump and the next.
const ARC_LIFE := 0.22
const ARC_LEAP := 0.07

## A shield ring reaches its radius after this long (easing out), and is gone after [constant SHIELD_LIFE].
const SHIELD_SPREAD := 0.3
const SHIELD_LIFE := 0.6


## How far a shield ring's shields have come after [param age] seconds.
static func shield_ring_radius(age: float, radius: float) -> float:
	var spread := minf(1.0, age / SHIELD_SPREAD)
	return 0.9 + (radius - 0.9) * (1.0 - (1.0 - spread) * (1.0 - spread))


## A smite lands this long after it starts, then lingers fading.
const SMITE_FALL := 0.32
const SMITE_LINGER := 0.45

## A meteor lands (and its blast goes off) this long after it is called.
const METEOR_FALL := 0.9

## A bladefall's blades: each takes [constant BLADEFALL_DROP] to fall, and they start over
## [constant BLADEFALL_SPREAD], so they land from BLADEFALL_DROP after the call until
## BLADEFALL_DROP + BLADEFALL_SPREAD.
const BLADEFALL_DROP := 0.22
const BLADEFALL_SPREAD := 0.7

## A taken shrine's light reaches whoever took it this long after [method FxShrine.take]: the moment to give the boon.
const SHRINE_REACH := 0.55

## A rupture's spikes race along the ground at this many metres a second.
const RUPTURE_SPEED := 26.0


## When a skill ([method Fx.skill]) lands, in seconds after the call: the second blow of
## a cross slash, a dash's arrival, a blink's reappearance, a burst after its gathering, a
## pillar after its telegraph, Judgment's strike, Thunder Call's first bolt, a singularity's
## collapse, a recall's flash, a thrown or fired thing's arrival and the first of a volley's
## landings. Skills that land at once, and those that last (Whirlwind, Stasis Dome, Sanctuary,
## Bloodrage, Blizzard...), give 0.
static func skill_hit(skill: int) -> float:
	match skill:
		FxSkill.CRIMSON_SLASH: return 0.05
		FxSkill.CROSS_SLASH: return 0.17
		FxSkill.RISING_CLEAVE: return 0.06
		FxSkill.PHANTOM_DASH: return 0.18
		FxSkill.ARCANE_BURST: return 0.45
		FxSkill.SINGULARITY: return 2.3
		FxSkill.FLAME_PILLAR: return 0.5
		FxSkill.JUDGMENT: return 0.6
		FxSkill.THUNDER_CALL: return 0.25
		FxSkill.SHADOW_BLINK: return 0.12
		FxSkill.RECALL: return 2.4
		FxSkill.EXECUTION: return 0.1
		FxSkill.LUNGE: return 0.07
		FxSkill.GRAPPLE: return 0.22
		FxSkill.LEAP_SLAM: return 0.35
		FxSkill.BOULDER_TOSS: return 0.5
		FxSkill.DRAGON_BREATH: return 0.1
		FxSkill.FIRE_RAIN: return 0.4
		FxSkill.BLAZING_DASH: return 0.2
		FxSkill.COMBUSTION: return 0.55
		FxSkill.EMBER_MARK: return 1.5
		FxSkill.FROST_LANCE: return 0.32
		FxSkill.THUNDERCLAP: return 0.3
		FxSkill.THORNBIND: return 0.15
		FxSkill.VENOM_SPIT: return 0.5
		FxSkill.ARCANE_MISSILES: return 0.4
		FxSkill.RIFT_BEAM: return 0.08
		FxSkill.SACRED_LANCES: return 0.2
		FxSkill.SHADOW_CLAWS: return 0.05
		FxSkill.DEATH_COIL: return 0.4
		FxSkill.SHADE_CLONES: return 0.3
		FxSkill.PYRE_STRIKE: return 0.35
		FxSkill.CRIMSON_VERDICT: return 0.15
		FxSkill.SKYBOLT: return 0.35
		FxSkill.HEAVENS_WRATH: return 0.6
		FxSkill.SOLAR_BRAND: return 1.4
		FxSkill.ROLLING_CINDERSTONE: return 0.5
		FxSkill.THOUSAND_STEPS: return 0.12
		FxSkill.REWIND_STEP: return 0.2
		FxSkill.FEY_RIFT: return 0.1
		FxSkill.SUNDERING_FINGER: return 0.2
		FxSkill.EMBER_WISPS: return 1.55
		FxSkill.SOLAR_LANCE: return 0.1
		FxSkill.REBORN_STAR: return 2.2
		FxSkill.GALE_THRUST: return 0.07
		FxSkill.GALE_STEP: return 0.18
		FxSkill.SKYWARD_CUT: return 0.25
		FxSkill.BEGUILING_MOTE: return 0.6
		FxSkill.SPIRIT_STEPS: return 0.12
		FxSkill.BIND_OF_DAWN: return 0.4
		FxSkill.PRISM_WARD: return 0.5
		FxSkill.LINGERING_STAR: return 2.0
		FxSkill.RADIANT_LANCE: return 1.0
		FxSkill.SHOCK_LINE: return 0.35
		FxSkill.SNAP_TRAPS: return 1.2
		FxSkill.GRAND_ROCKET: return 0.9
		FxSkill.REAPING_HOOK: return 0.22
		FxSkill.LANTERN_TOSS: return 0.5
		FxSkill.CHAIN_SWEEP: return 0.05
		FxSkill.ARCANE_BOLT: return 0.25
		FxSkill.SHIFT_SHOT: return 0.08
		FxSkill.LONGSHOT_BARRAGE: return 0.8
		FxSkill.LANDSLIDE_CHARGE: return 0.6
		FxSkill.FLARE_FAN: return 0.05
		FxSkill.GUARDIANS_FALL: return 0.5
		FxSkill.SWORD_OF_VERDICT: return 0.45
		FxSkill.UMBRAL_BIND: return 0.45
		FxSkill.SOUL_FETTERS: return 2.4
		FxSkill.DREAMTETHER: return 2.2
		FxSkill.RIME_SHACKLE: return 1.6
		FxSkill.MOONFALL_CUT: return 0.18
		FxSkill.BLADE_RAIN: return 0.25
		FxSkill.MONOLITH: return 0.4
		FxSkill.STONESHOT_FAN: return 0.4
		FxSkill.SKYFIRE_METEOR: return 1.0
		FxSkill.FLAME_SERPENT: return 0.9
		FxSkill.EMBER_VOLLEY: return 0.45
		FxSkill.NAPALM_FLASK: return 0.5
		FxSkill.ICICLE_BARRAGE: return 0.3
		FxSkill.GLACIAL_COMET: return 0.8
		FxSkill.STORM_LANCE: return 0.45
		FxSkill.TESLA_COIL: return 0.4
		FxSkill.TIDAL_WAVE: return 0.5
		FxSkill.GEYSER: return 0.6
		FxSkill.BUBBLE_PRISON: return 0.15
		FxSkill.PETAL_STORM: return 1.6
		FxSkill.CREEPING_ROOTS: return 0.6
		FxSkill.THORN_VOLLEY: return 0.7
		FxSkill.MIRROR_IMAGES: return 0.25
		FxSkill.ASTRAL_SIGILS: return 0.55
		FxSkill.RIFT_TEAR: return 1.6
		FxSkill.SEAL_OF_LIGHT: return 1.2
		FxSkill.SHADOW_TENDRILS: return 0.3
		FxSkill.SOUL_HARVEST: return 0.15
		FxSkill.GHOST_LEGION: return 1.7
		FxSkill.RAGING_SPIRITS: return 1.1
		FxSkill.SKULL_BARRAGE: return 0.5
		FxSkill.GRAVE_CALL: return 0.5
		FxSkill.PHANTOM_HOST: return 0.8
		FxSkill.CROW_MURDER: return 0.5
		FxSkill.HAUNTED_GROUND: return 0.2
		FxSkill.BANSHEE_WAIL: return 0.35
		FxSkill.SOUL_BOMBER: return 0.9
		FxSkill.DEATHS_JAW: return 1.0
		FxSkill.REAPER_SHADE: return 0.5
		FxSkill.SKULL_RAIN: return 0.45
		FxSkill.POSSESSION: return 0.55
		FxSkill.NETHER_GATE: return 1.0
		FxSkill.LOTUS_FLURRY: return 0.64
		FxSkill.STARLIT_CRESCENT: return 0.1
		FxSkill.BUTTERFLY_WALTZ: return 0.15
		FxSkill.TWIN_MOONS: return 0.26
		FxSkill.FEATHER_FAN: return 0.38
		FxSkill.IAIDO_BLOOM: return 0.38
		FxSkill.PRISMATIC_EDGE: return 0.3
		FxSkill.DIAMOND_LANCE: return 0.1
		FxSkill.BUTTERFLY_SWARM: return 0.85
		FxSkill.WISP_COMPANIONS: return 0.8
		FxSkill.DANDELION_DRIFT: return 0.3
		FxSkill.THORN_CROWN: return 0.3
		FxSkill.SPIRIT_BLOOM: return 0.6
		FxSkill.BLOOM_BURST: return 0.45
		FxSkill.HALO_DESCENT: return 0.8
		FxSkill.DAWN_RAYS: return 0.15
		FxSkill.STAR_OF_GRACE: return 0.7
		FxSkill.PHOENIX_RISE: return 0.3
		FxSkill.SUN_FLARE: return 0.9
		FxSkill.CANDLE_VIGIL: return 1.29
		FxSkill.EMBER_BUTTERFLIES: return 0.85
		FxSkill.FIREWORK_BLOOM: return 0.45
		FxSkill.LAVA_LOTUS: return 1.1
		FxSkill.DRAGON_SPIRAL: return 0.9
		FxSkill.CINDER_FALL: return 0.4
		FxSkill.SNOWFALL_SANCTUM: return 0.2
		FxSkill.FROST_LOTUS: return 0.5
		FxSkill.CHANDELIER_DROP: return 1.02
		FxSkill.MIRROR_SHARDS: return 0.9
		FxSkill.FROZEN_STAR: return 0.9
		FxSkill.FROST_HEART: return 2.2
		FxSkill.STAR_CALL: return 0.4
		FxSkill.VOLT_LATTICE: return 0.35
		FxSkill.PLASMA_BLOOM: return 1.5
		FxSkill.BALL_LIGHTNING_TRIO: return 1.1
		FxSkill.TEMPEST_CROWN: return 0.85
		FxSkill.PEARL_BARRAGE: return 0.55
		FxSkill.MOON_TIDE: return 1.1
		FxSkill.BUBBLE_STREAM: return 0.6
		FxSkill.CRYSTAL_GARDEN: return 0.3
		FxSkill.GEODE_BURST: return 0.7
		FxSkill.JADE_PILLARS: return 0.35
		FxSkill.GOLDEN_FISSURE: return 0.5
		FxSkill.DUNE_ROLLER: return 1.2
		FxSkill.AMBER_TOMB: return 0.35
		FxSkill.STAR_MAP: return 1.5
		FxSkill.PRISM_RAY: return 0.4
		FxSkill.GRAVITY_LENS: return 1.8
		FxSkill.EYE_OF_INSIGHT: return 0.4
		FxSkill.CHARM_HEART: return 0.75
		FxSkill.RUNE_CASCADE: return 1.15
		FxSkill.NEBULA_BURST: return 1.4
		FxSkill.UMBRAL_ECLIPSE: return 1.8
		FxSkill.TIME_SHATTER: return 1.35
		FxSkill.WISHING_STARS: return 1.9
		FxSkill.TIGER_CLAWS: return 0.2
		FxSkill.SWORD_SAINT: return 0.72
		FxSkill.FLICKER_CUTS: return 0.8
		FxSkill.CRESCENT_KICK: return 0.1
		FxSkill.YIN_YANG_PALM: return 0.95
		FxSkill.ARROW_STORM: return 0.5
		FxSkill.PIERCING_ARROW: return 0.6
		FxSkill.BLADE_LOTUS: return 1.1
		FxSkill.SHIELD_BASH: return 0.18
		FxSkill.CHAKRAM_RETURN: return 0.8
		FxSkill.MASK_OF_DREAD: return 0.4
		FxSkill.SPECTER_KNIGHTS: return 1.1
		FxSkill.SOUL_CHAINS: return 1.8
		FxSkill.WRAITHSTORM: return 0.2
		FxSkill.SKULL_PYRE: return 2.1
		FxSkill.PHANTOM_ARCHERS: return 0.7
		FxSkill.SPIRIT_PACK: return 0.8
		FxSkill.NIGHTMARE_EYES: return 2.1
		FxSkill.BONE_WHORL: return 0.6
		FxSkill.DEATH_KNELL: return 1.35
		FxSkill.SHADOW_PUPPETS: return 1.8
		FxSkill.STONE_CIRCLE: return 0.3
		FxSkill.STONE_MAZE: return 0.4
		FxSkill.SAND_CLOCK: return 2.4
		FxSkill.RUBY_RAIN: return 0.3
		FxSkill.EMERALD_SPIRE: return 0.35
		FxSkill.OBSIDIAN_SHARDS: return 0.3
		FxSkill.EMBER_GARDEN: return 1.4
		FxSkill.PHOENIX_FEATHERS: return 0.42
		FxSkill.SEARING_BRAND: return 0.9
		FxSkill.MOLTEN_CHAINS: return 0.35
		FxSkill.PYRE_STAR: return 1.0
		FxSkill.FLAME_MASK: return 0.35
		FxSkill.SUN_WHEEL: return 1.1
		FxSkill.FROZEN_ROSE: return 2.0
		FxSkill.SNOW_OWL_DIVE: return 0.7
		FxSkill.FROST_BARS: return 0.3
		FxSkill.FROST_COMPASS: return 0.45
		FxSkill.CRYSTAL_RAIN: return 0.28
		FxSkill.AVALANCHE: return 1.2
		FxSkill.FROST_WINDOW: return 1.9
		FxSkill.GEAR_STORM: return 0.3
		FxSkill.STORM_COMPASS: return 0.56
		FxSkill.VOLT_CHAINS: return 0.3
		FxSkill.SKY_ARROWS: return 0.22
		FxSkill.TESLA_GATE: return 0.35
		FxSkill.SHOCK_TILES: return 0.3
		FxSkill.TIDAL_WHORL: return 1.6
		FxSkill.TEAR_DROP: return 0.85
		FxSkill.RIPTIDE: return 0.5
		FxSkill.PAW_PRINTS: return 0.9
		FxSkill.OWL_WATCH: return 0.4
		FxSkill.THORN_MAZE: return 0.6
		FxSkill.MAPLE_GUST: return 0.6
		FxSkill.SPORE_CLOUD: return 0.3
		FxSkill.WIDOWS_WEB: return 2.3
		FxSkill.BEE_SWARM: return 0.7
		FxSkill.CARD_TRICK: return 0.4
		FxSkill.ROYAL_FLUSH: return 1.31
		FxSkill.CRESCENDO: return 2.0
		FxSkill.POWER_CHORD: return 0.25
		FxSkill.CHESS_GAMBIT: return 1.5
		FxSkill.COMPASS_ROSE: return 0.5
		FxSkill.LABYRINTH: return 2.6
		FxSkill.TRIQUETRA: return 1.5
		FxSkill.ARCANE_WHORL: return 0.8
		FxSkill.FORTUNE_WHEEL: return 1.7
		FxSkill.HOLY_CROSS: return 0.7
		FxSkill.ROSE_WINDOW: return 0.6
		FxSkill.SACRED_SHIELD: return 0.1
		FxSkill.PILGRIM_STAR: return 0.6
		FxSkill.HALLOWED_CROSS: return 0.5
	return 0.0
