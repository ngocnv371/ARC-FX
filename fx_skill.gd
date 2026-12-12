class_name FxSkill
## A hero's skill, in the bold, saturated look of a top-down hero brawler: big shapes that read
## at a glance from the game camera, white-hot cores over strong colour. See [Skill].
## (Generated from the C# enum; each value is a plain int.)

enum {
	## A huge blood-red crescent swept right to left, layered, throwing off drops of blood.
	CRIMSON_SLASH = 0,
	## Two azure crescents slashed across each other in front, an X with a flash where they cross.
	CROSS_SLASH = 1,
	## A golden crescent cleaving up out of the ground in front, sparks flying up off a crack.
	RISING_CLEAVE = 2,
	## Spinning steel crescents round the caster over a swirl of dust (follows them).
	WHIRLWIND = 3,
	## A violet dash along [code]facing[/code]: speed lines, fading afterimages and a slash where it ends.
	PHANTOM_DASH = 4,
	## A shockwave of dust rolling out over glowing cracks, throwing up rubble.
	SHOCKWAVE = 5,
	## Arcane light gathering into an orb over a rune circle, then bursting.
	ARCANE_BURST = 6,
	## A black hole hanging over a swirling disc, drawing streaks in, then collapsing with a blast.
	SINGULARITY = 7,
	## A dome of hexagons over a rune circle, motes held still inside it.
	STASIS_DOME = 8,
	## A ring of frost racing out, ice spikes thrusting up across it, hoarfrost left behind.
	GLACIAL_BURST = 9,
	## A telegraph filling, then a pillar of flame erupting from it with a fire blast.
	FLAME_PILLAR = 10,
	## A golden rune circle drawn under motes falling from the sky, then a pillar of holy light.
	JUDGMENT = 11,
	## A storm circle, then bolt after bolt striking across it, each cracking the ground.
	THUNDER_CALL = 12,
	## A thick green ring of toxin rolling out, puffs of gas and a bubbling pool behind it.
	TOXIC_NOVA = 13,
	## A shadow blink along [code]facing[/code]: a void swallows them, a thin streak, and one spits them out.
	SHADOW_BLINK = 14,
	## A green rune circle with a curtain of light round its edge, motes rising all through it.
	SANCTUARY = 15,
	## A golden spiral rising round the caster, a star at their head and rings rolling out (follows them).
	LEVEL_UP = 16,
	## A blue rune circle and a spiral winding up round the caster, ending in a column of light (follows them).
	RECALL = 17,
	## A red burst, then flames licking round the caster and embers rising (follows them).
	BLOODRAGE = 18,
	## A star flare with spikes radiating out of it, a quick slash and sparks: a critical hit.
	CRITICAL_STRIKE = 19,
	## A flurry of small steel slashes in every direction round a spot in front, ending in a flash.
	THOUSAND_CUTS = 20,
	## A gilded red cleave chopped straight down in front, cracking the ground with a blast.
	EXECUTION = 21,
	## Three jade crescents slashed one after another, each a step further forward.
	BLADE_DANCE = 22,
	## A golden spear-thrust straight ahead, a ring of air bursting off its point.
	LUNGE = 23,
	## An upright azure crescent sent skimming along the ground, cracking it as it goes.
	GROUND_WAVE = 24,
	## A golden arc of parry in front, a flash and sparks bouncing off it.
	RIPOSTE = 25,
	## A leap along facing on an arc of dust, landing in a shockwave, cracks and stone spikes.
	LEAP_SLAM = 26,
	## An iron chain hurled ahead and yanked back, flashing where it hooks.
	GRAPPLE = 27,
	## A wall of rock spikes thrusting up across the way in front.
	EARTHEN_WALL = 28,
	## A glowing fissure of magma tearing open along facing, flames spitting from it.
	MAGMA_FISSURE = 29,
	## Three shockwaves, each wider, over cracks that spread with them.
	QUAKE = 30,
	## A boulder heaved along facing, smashing into a cloud of dust and rubble.
	BOULDER_TOSS = 31,
	## Rocks orbiting the caster, flung out at the end (follows them).
	STONE_ARMOR = 32,
	## A ring of flame columns round the edge over burning ground.
	INFERNO_RING = 33,
	## A cone of billowing flame breathed along facing, scorching the ground.
	DRAGON_BREATH = 34,
	## Fireballs raining across the area, each landing as a fire blast.
	FIRE_RAIN = 35,
	## A dash along facing leaving burning ground behind, bursting into flame where it ends.
	BLAZING_DASH = 36,
	## A fire orb swelling over a rune circle, then exploding with flame columns round it.
	COMBUSTION = 37,
	## A burning mark over the head pulsing three times, then exploding.
	EMBER_MARK = 38,
	## Ice shards hailing down over a swirl of snow and hoarfrost.
	BLIZZARD = 39,
	## Ice spikes leaning in round a spot under a dome of frost: a cage.
	ICE_PRISON = 40,
	## An ice spear thrown along facing, bursting into a frost blast.
	FROST_LANCE = 41,
	## A path of hoarfrost and ice spikes spreading along facing.
	GLACIER_PATH = 42,
	## A slow orb of ice drifting along facing, spitting shards all round, bursting at the end.
	FROZEN_ORB = 43,
	## Lightning leaping from target to target along facing, a burst at each.
	CHAIN_LIGHTNING = 44,
	## A dome of crackling hexagons, bolts snapping across it.
	STATIC_FIELD = 45,
	## A ball of lightning drifting along facing, striking the ground under it.
	BALL_LIGHTNING = 46,
	## Light gathering, then one huge bolt from the sky and a nova.
	THUNDERCLAP = 47,
	## A tornado whirling on the spot over a swirl of dust and leaves.
	TEMPEST = 48,
	## Thorny vines spiralling up out of cracked ground round a spot.
	THORNBIND = 49,
	## A gob of venom spat along facing, splashing into a bubbling pool.
	VENOM_SPIT = 50,
	## A cloud of plague with motes rising and flies buzzing through it.
	PLAGUE_CLOUD = 51,
	## Leaves spiralling up round the caster, a green ring rolling out (follows them).
	REGROWTH = 52,
	## A buzzing swarm surging along facing.
	SWARM = 53,
	## Five arcane missiles curving in along facing, popping one after another.
	ARCANE_MISSILES = 54,
	## A dome of arcane hexagons round the caster, motes orbiting (follows them).
	MANA_SHIELD = 55,
	## A beam of arcane light fired along facing from an upright rune circle.
	RIFT_BEAM = 56,
	## Rings closing in over a swirling disc, motes dragged down into it.
	GRAVITY_WELL = 57,
	## Two upright portals, here and along facing, motes streaming from one to the other.
	PORTAL = 58,
	## A cone of streaks in every colour sprayed along facing.
	PRISMATIC_SPRAY = 59,
	## A golden dome of hexagons round the caster, light rising inside (follows them).
	DIVINE_SHIELD = 60,
	## Holy ground: a rune circle, rays of light rising all through it.
	CONSECRATION = 61,
	## Golden rings and healing motes bursting out from a column of light.
	HOLY_NOVA = 62,
	## Wings of golden light spreading and beating behind the caster (follows them).
	SERAPH_WINGS = 63,
	## Spears of light falling from the sky across the area.
	SACRED_LANCES = 64,
	## Three parallel violet claw marks raked across in front.
	SHADOW_CLAWS = 65,
	## A shadow tether along facing, motes of life flowing back to the caster.
	SOUL_DRAIN = 66,
	## A coil of darkness hurled along facing, bursting where it lands.
	DEATH_COIL = 67,
	## Three shades of the caster dashing out and slashing.
	SHADE_CLONES = 68,
	## A crimson-violet rune circle under a dark sigil, darkness dripping round it.
	CURSE = 69,
	## A front of flame sweeping out along a widening cone, scorching it.
	CINDER_WAVE = 70,
	## A tight warning ring, then a squat eruption of fire inside it.
	PYRE_STRIKE = 71,
	## A thick, jagged red-and-black bolt from the hand, a hard flash where it lands.
	CRIMSON_VERDICT = 72,
	## A burst of frost with a snowflake rune left in the hoarfrost.
	RIME_BLOOM = 73,
	## Ice crystals growing round a spot, holding, then shattering.
	RIME_SHACKLE = 74,
	## A snowstorm round the caster, frost bursting at random inside it (follows them).
	FROZEN_EXPANSE = 75,
	## A cloud swirling overhead, then a single bolt from it.
	SKYBOLT = 76,
	## A charge-up round the caster, then bolts from the sky on several points at once.
	HEAVENS_WRATH = 77,
	## A faint gold ring narrowing for a second and a half, then a needle of sunlight.
	SOLAR_BRAND = 78,
	## A burning boulder dropping in, then rolling on along facing, leaving fire behind.
	ROLLING_CINDERSTONE = 79,
	## A broad pale wave of force rolling out along facing, kicking up dust.
	CONCUSSIVE_WAVE = 80,
	## A rampart of ice blocks thrusting up across the way in front.
	RIME_RAMPART = 81,
	## A whirling column of steel round the caster, sparks flung off it (follows them).
	STEEL_CYCLONE = 82,
	## A spectral totem rising out of the ground, green pulses rolling out of it.
	MENDING_TOTEM = 83,
	## A string of blinks between points round the spot, a slash and a shade at each.
	THOUSAND_STEPS = 84,
	## A dash along facing with a trail of shades and clock marks at both ends.
	REWIND_STEP = 85,
	## A flash, then a clock ring standing still round the spot.
	STILLED_MOMENT = 86,
	## A wide dome over a clock face whose hands turn, motes stopped mid-air inside.
	STOPPED_HOUR = 87,
	## A ridge of rock tearing up along facing, standing, then crumbling.
	RIVEN_RIDGE = 88,
	## A quick ring of dust and cracks at the feet.
	TREMOR_RING = 89,
	## A slam, then echoes racing out to points round it, each ringing out again.
	RESOUNDING_SLAM = 90,
	## A slow pastel orb drifting along facing on a long glittering trail.
	DRIFTING_MOTE = 91,
	## A blink along facing in pastel sparkles, a hush ring at each end.
	FEY_RIFT = 92,
	## A coil at the spot, tethered to points round it, the tethers snapping at the end.
	DREAMTETHER = 93,
	## A line of stone spikes erupting one after another along facing, growing as they go.
	THORNLINE = 94,
	## A puff of pastel smoke and sparkles.
	POLYMORPH_PUFF = 95,
	## A forked dark-green beam from the hand, spectral claws closing where it lands.
	SUNDERING_FINGER = 96,
	## A swooping dive out along facing and back, leaving a ribbon of fire.
	FIREWING_DIVE = 97,
	## Four fire wisps orbiting the caster, launched one by one along facing.
	EMBER_WISPS = 98,
	## A long held beam of sunlight along facing, sweeping a little as it burns.
	SOLAR_LANCE = 99,
	## A sun swelling over the spot, rings turning round it, then a great fire blast.
	REBORN_STAR = 100,
	## A thrust of wind along facing that sends a tornado on.
	GALE_THRUST = 101,
	## A curved wall of streaming wind standing in front.
	GALE_BARRIER = 102,
	## A short dash along facing on a ribbon of wind.
	GALE_STEP = 103,
	## A gust lifting from the spot, a flurry of slashes overhead, a cut down to finish.
	SKYWARD_CUT = 104,
	## An orb thrown along facing and back again, blue going out and white coming back.
	RETURNING_ORB = 105,
	## Three wisps orbiting the caster, then darting off ahead (follows them).
	SPIRIT_WISPS = 106,
	## A rose-pink orb with a ring glyph sent along facing, bursting where it lands.
	BEGUILING_MOTE = 107,
	## Three short dashes along facing, bolts fired from each stop.
	SPIRIT_STEPS = 108,
	## An orb of light along facing, then rings of light closing round where it lands.
	BIND_OF_DAWN = 109,
	## A spinning prism thrown along facing and back, a shield flashing at its turn.
	PRISM_WARD = 110,
	## A star thrown along facing, glowing in a pulsing ring, then bursting.
	LINGERING_STAR = 111,
	## A thin aiming line along facing, then a huge beam of white-gold light.
	RADIANT_LANCE = 112,
	## A charge at the hand, then a crackling cyan line shot along facing.
	SHOCK_LINE = 113,
	## Three traps tossed along facing, snapping shut in bursts of fire.
	SNAP_TRAPS = 114,
	## A rocket flying along facing on smoke and fire, landing in a great blast.
	GRAND_ROCKET = 115,
	## A ghostly green chain hurled along facing, hooking and pulled back.
	REAPING_HOOK = 116,
	## A lantern tossed along facing, landing aglow.
	LANTERN_TOSS = 117,
	## A green lash arcing across in front.
	CHAIN_SWEEP = 118,
	## A pentagon of spectral green walls standing round the spot.
	SPECTRAL_CAGE = 119,
	## A quick gold bolt along facing.
	ARCANE_BOLT = 120,
	## A blink along facing, then a bolt fired on from where it lands.
	SHIFT_SHOT = 121,
	## A charge, then a wide band of golden light rolling a long way along facing.
	LONGSHOT_BARRAGE = 122,
	## A charge along facing in the form of a rolling boulder, erupting into stone where it ends.
	LANDSLIDE_CHARGE = 123,
	## A burst of fire in a cone in front, the wedge left scorched.
	FLARE_FAN = 124,
	## Ribbons of fire swirling round the caster (follows them).
	EMBER_SHROUD = 125,
	## Something heavy falling from the sky into a fire blast over a rune circle.
	GUARDIANS_FALL = 126,
	## A giant spectral sword falling into the spot, a pillar of gold where it lands.
	SWORD_OF_VERDICT = 127,
	## A dark orb along facing, then dark chains wrapping where it lands.
	UMBRAL_BIND = 128,
	## A dark violet pool, spirits drifting over it.
	BLIGHT_POOL = 129,
	## A dark dome of runes round the caster (follows them).
	UMBRAL_WARD = 130,
	## Dark tethers to points round the spot, brightening, then snapping in bursts.
	SOUL_FETTERS = 131,
	## A pale crescent swept from overhead down into the ground in front, cutting a line into it.
	MOONFALL_CUT = 132,
	## Spectral swords falling one after another round the spot over a rune circle, each stabbing in.
	BLADE_RAIN = 133,
	## Two rings of steel and gold spun out at waist height round the caster (follows them).
	HALO_CUT = 134,
	## A swirling pit of sand, streams of grit spiralling down into it.
	SAND_VORTEX = 135,
	## A warning ring, then a great crag thrusting up out of it, stone spikes round it.
	MONOLITH = 136,
	## A cone of rocks flung out in front, each landing in a puff of dust.
	STONESHOT_FAN = 137,
	## A warning ring, then a burning meteor plunging from the sky into a great fire blast.
	SKYFIRE_METEOR = 138,
	## A serpent of fire slithering along facing on a ribbon of flame, rearing up in a burst at the end.
	FLAME_SERPENT = 139,
	## Three fireballs fanned out along facing, each bursting where it lands.
	EMBER_VOLLEY = 140,
	## A flask lobbed along facing that shatters into a spreading pool of fire.
	NAPALM_FLASK = 141,
	## A volley of icicles shot along facing, shattering where they strike.
	ICICLE_BARRAGE = 142,
	## A great ice crystal plunging from the sky, ice spikes and shards bursting out where it lands.
	GLACIAL_COMET = 143,
	## Ice spikes erupting outward along three spiral arms over a swirl of frost.
	PERMAFROST_SPIRAL = 144,
	## A charge, then a lance of lightning thrown along facing, the bolt leaping on to three more.
	STORM_LANCE = 145,
	## An orb of lightning on a stalk over a rune circle, zapping the ground round it.
	TESLA_COIL = 146,
	## Four tornadoes circling the caster, lightning leaping between them (follows them).
	EYE_OF_THE_STORM = 147,
	## A wall of water rising and rolling along facing, crashing down in spray at the end.
	TIDAL_WAVE = 148,
	## Bubbling in a ring, then a spout of water bursting high, spray raining down.
	GEYSER = 149,
	## A swirling whirlpool, rings and streams of foam drawn into its middle.
	WHIRLPOOL = 150,
	## A wobbling bubble of water round the spot, popping in a splash.
	BUBBLE_PRISON = 151,
	## Petals swirling up round the spot over a rune circle, then bursting outward.
	PETAL_STORM = 152,
	## Roots creeping out across the ground to points round the spot, coiling up where they reach.
	CREEPING_ROOTS = 153,
	## A volley of thorns lobbed up and raining down into the area in front, left stuck in the ground.
	THORN_VOLLEY = 154,
	## A flash, then four shimmering copies of the caster sliding out round them and shattering (follows them).
	MIRROR_IMAGES = 155,
	## Three upright rune circles over the caster, each firing a beam into one spot in front.
	ASTRAL_SIGILS = 156,
	## A tear in the air in front, motes drawn into it, snapping shut in a blast.
	RIFT_TEAR = 157,
	## A beam of light on the caster, a halo over their head and feathers drifting down (follows them).
	BENEDICTION = 158,
	## Six pillars of light round the spot joined into a hexagram, then a flash of light.
	SEAL_OF_LIGHT = 159,
	## Dark tendrils rising out of a pool of shadow in front, lashing.
	SHADOW_TENDRILS = 160,
	## A sweep of a green scythe round the caster, then souls drawn in from all round.
	SOUL_HARVEST = 161,
	## Five ghosts rising out of seals in a row and gliding forward to cut at what is ahead.
	GHOST_LEGION = 162,
	## Three burning skulls bursting from the caster, hanging a moment, then diving screaming at foes ahead.
	RAGING_SPIRITS = 163,
	## A raging aura of spirits: ghostly fire round the caster, howling faces whirling up it under a skull (follows them).
	WRATH_AURA = 164,
	## Five green skulls fired one after another down the line, weaving, each bursting.
	SKULL_BARRAGE = 165,
	## Three graves cracking open in front, a ghost standing up out of each in a pillar of light.
	GRAVE_CALL = 166,
	## Four ghostly skulls circling the caster with fire streaming off them, flung outward at the end (follows them).
	SPIRIT_GUARD = 167,
	## A rank of ghosts sweeping forward together through a veil of mist.
	PHANTOM_HOST = 168,
	## A flock of spectral crows bursting from the caster in a cone, feathers falling behind them.
	CROW_MURDER = 169,
	## A haunted circle: a skull mark in a ring of filigree, ghosts pacing round it, wisps rising.
	HAUNTED_GROUND = 170,
	## A great wraith rearing up and screaming: rings of sound rolling out along a cone.
	BANSHEE_WAIL = 171,
	## A ghost rising, rushing at a spot ahead as it swells and flickers, and blowing up in a skull of light.
	SOUL_BOMBER = 172,
	## A skull mark drawn in front, then a huge skull heaving up out of it and snapping shut.
	DEATHS_JAW = 173,
	## A towering shade looming behind the caster and sweeping a scythe round, souls drawn up to it.
	REAPER_SHADE = 174,
	## Skulls falling one after another onto a skull mark, each trailing fire and cracking the ground.
	SKULL_RAIN = 175,
	## A wraith flying into a foe ahead, who then burns with ghostly fire under a staring eye.
	POSSESSION = 176,
	## A gate of filigree and shadow standing open at the caster, skulls and wraiths pouring out of it.
	NETHER_GATE = 177,
	## Six quick pink and white cuts over a lotus drawn on the ground, petals flying, then the lotus flaring.
	LOTUS_FLURRY = 178,
	## A wide golden crescent that leaves stars hanging along its arc over a field of them.
	STARLIT_CRESCENT = 179,
	## Three turning rings of violet and rose round the caster, butterflies spiralling up out of them (follows them).
	BUTTERFLY_WALTZ = 180,
	## Two pale crescents crossed in front under a sickle moon, a small moon left where each ends.
	TWIN_MOONS = 181,
	## Nine golden feathers thrown in a fan, each sticking in the ground where it lands.
	FEATHER_FAN = 182,
	## One hairline cut across everything in front, a beat of stillness, then blossom bursting all along it.
	IAIDO_BLOOM = 183,
	## Three silk ribbons of rose, violet and gold winding round the caster, sparkling (follows them).
	RIBBON_DANCE = 184,
	## Six crescents in the colours of the rainbow fanned one after another in front.
	PRISMATIC_EDGE = 185,
	## A thrust of steel light, gems flashing along it and rings opening round it, bursting at its tip.
	DIAMOND_LANCE = 186,
	## Petals drifting down over a great lotus on the ground, ripples where they settle.
	BLOSSOM_RAIN = 187,
	## A stream of butterflies in four colours flying out at what is ahead, leaving sparkles.
	BUTTERFLY_SWARM = 188,
	## A ring of small lights, each a flame over a tiny lotus, fairies looping round it trailing dust.
	FAIRY_RING = 189,
	## Leaves of green and gold spiralling up round the caster in the wind (follows them).
	LEAF_CYCLONE = 190,
	## Three wisps circling the caster, each firing motes at a marked spot in front.
	WISP_COMPANIONS = 191,
	## A puff of dandelion seeds, each a tiny star on a hair, floating up and away on the wind.
	DANDELION_DRIFT = 192,
	## A crown of thorns thrusting up and outward round the spot, rose petals thrown from it.
	THORN_CROWN = 193,
	## A giant flower opening on the ground: two rings of petals round a heart of light, pollen rising.
	SPIRIT_BLOOM = 194,
	## A seed lobbed at a spot, vines winding out from it, a flower opening at the end of each.
	BLOOM_BURST = 195,
	## A halo of filigree turning as it comes down out of the sky onto a spot, landing in a pillar of light.
	HALO_DESCENT = 196,
	## A whirl of golden feathers round the spot, glints striking through it.
	FEATHER_STORM = 197,
	## Shafts of dawn light slanting down one after another onto a great sun on the ground.
	DAWN_RAYS = 198,
	## A golden lotus on the ground, smaller ones rising above it through a pillar of light.
	SACRED_LOTUS = 199,
	## A star falling onto an eight-pointed star drawn on the ground, breaking into eight.
	STAR_OF_GRACE = 200,
	## A dozen lanterns lifting off the ground one after another and floating up.
	LANTERNS_OF_HOPE = 201,
	## Halos lifting off the ground round the caster one after another, widening as they rise (follows them).
	CHOIR_OF_RINGS = 202,
	## A tall winged spirit of light standing behind the caster under a halo, a shell of light round them (follows them).
	GUARDIAN_SPIRIT = 203,
	## Hearts rising round the caster under one large beating heart (follows them).
	HEART_SURGE = 204,
	## Five stars circling up round the caster over a field of stars, more falling (follows them).
	STAR_BLESSING = 205,
	## Mint butterflies spiralling up round the caster (follows them).
	BUTTERFLY_RENEWAL = 206,
	## A sickle moon over the caster, a pale veil round them and a corona at their feet (follows them).
	MOONLIT_VEIL = 207,
	## Six cut gems circling the caster inside a dome of hexagons (follows them).
	CRYSTAL_AEGIS = 208,
	## A phoenix rising out of an eruption: wings of flame opening as it climbs, feathers falling.
	PHOENIX_RISE = 209,
	## A small sun swelling in a flickering corona and bursting in rays.
	SUN_FLARE = 210,
	## Nine candle flames lit one after another in a ring, all flaring up into pillars together.
	CANDLE_VIGIL = 211,
	## A swarm of burning butterflies flying ahead, each going out in a small pop of flame.
	EMBER_BUTTERFLIES = 212,
	## Five rockets climbing and bursting into balls of coloured stars.
	FIREWORK_BLOOM = 213,
	## A lotus of molten petals opening on the ground, then erupting from every petal tip.
	LAVA_LOTUS = 214,
	## Three small comets circling the caster, fire streaming off them (follows them).
	COMET_DANCE = 215,
	## Two ribbons of fire twisting round each other down a line through opening rings, bursting at the end.
	DRAGON_SPIRAL = 216,
	## Glowing cinders drifting down over a smouldering circle, small flames catching where they land.
	CINDER_FALL = 217,
	## Snowflakes falling over a great snowflake drawn on the ground, frost glinting.
	SNOWFALL_SANCTUM = 218,
	## A lotus of frost drawn on the ground, ice thrusting up along every petal.
	FROST_LOTUS = 219,
	## Icicles growing down from a ring in the air, glinting, then dropping and shattering.
	CHANDELIER_DROP = 220,
	## Three curtains of aurora waving across in green, violet and mint.
	AURORA_VEIL = 221,
	## A glittering cloud of ice dust, gems and snowflakes turning round the caster (follows them).
	DIAMOND_DUST = 222,
	## Six mirrors of ice round a spot, light thrown between them and then through the middle.
	MIRROR_SHARDS = 223,
	## Two ribbons of snow winding round the caster, each led by a snowflake (follows them).
	WINTER_WALTZ = 224,
	## A huge snowflake forming in the air, then dropping flat onto the spot and bursting into ice.
	FROZEN_STAR = 225,
	## A heart of ice beating inside a dome of hexagons, gems circling it, then bursting.
	FROST_HEART = 226,
	## Stars falling one after another onto marked spots across a field of stars.
	STAR_CALL = 227,
	## Two tilted rings of lightning turning round the caster, bolts leaping out from them (follows them).
	THUNDER_HALO = 228,
	## A honeycomb of light with seven glowing nodes, lightning jumping between them.
	VOLT_LATTICE = 229,
	## Wings of storm light unfurling behind the caster, bolts striking down from their tips (follows them).
	STORM_WINGS = 230,
	## A ball of plasma swelling over a lotus, arcs reaching to every petal, then bursting.
	PLASMA_BLOOM = 231,
	## Three balls of lightning rolling forward side by side, arcs jumping between them.
	BALL_LIGHTNING_TRIO = 232,
	## Four ribbons of wind winding up round the caster, leaves riding on them (follows them).
	ZEPHYR_RIBBONS = 233,
	## Six bolts striking round a hexagram one after another, then one great bolt in the middle.
	TEMPEST_CROWN = 234,
	## A pond of shifting light with lotuses opening on it, ripples spreading.
	LOTUS_POND = 235,
	## Slanting rain over a circle, a ripple where each drop lands.
	RAIN_DANCE = 236,
	## Two koi of light swimming a circle round the caster, ripples in their wake (follows them).
	KOI_STREAM = 237,
	## Seven pearls lobbed ahead in bubbles, each bursting in a splash and a ring.
	PEARL_BARRAGE = 238,
	## A bank of mist rolling slowly over a circle, glints in it.
	MIST_VEIL = 239,
	## A sickle moon overhead drawing the tide in to the middle, then a wave rolling back out.
	MOON_TIDE = 240,
	## A stream of bubbles blown ahead, each popping in a glint.
	BUBBLE_STREAM = 241,
	## A fountain: a spout in the middle, eight arcs of water falling from it to the rim.
	FOUNTAIN_OF_LIFE = 242,
	## Violet crystals growing out of the ground, the tallest in the middle, glinting.
	CRYSTAL_GARDEN = 243,
	## A boulder shaking as light breaks through it, then splitting in a burst of cut gems.
	GEODE_BURST = 244,
	## Five pillars of jade rising in a ring, tied to each other by threads of light.
	JADE_PILLARS = 245,
	## A seam of gold running ahead through the ground, light and coins thrown up along it.
	GOLDEN_FISSURE = 246,
	## A dune of sand rolling forward, grit flying from its crest.
	DUNE_ROLLER = 247,
	## Eight stones circling the caster at three heights, flung outward at the end (follows them).
	PEBBLE_ORBIT = 248,
	## Drops of resin flying in and setting into a block of amber round a spot, then cracking apart.
	AMBER_TOMB = 249,
	## A constellation lit star by star over the ground and joined by threads, then every star falling.
	STAR_MAP = 250,
	## Clock faces spinning backwards under and behind the caster, echoes of them stepping back in (follows them).
	CLOCKWORK_REWIND = 251,
	## A white ray through a gem, split into six colours braiding down the line.
	PRISM_RAY = 252,
	## Rings of bent light closing on a dark heart, everything spiralling in, then flung back out.
	GRAVITY_LENS = 253,
	## A great eye opening overhead, its gaze sweeping the circle and marking what it finds.
	EYE_OF_INSIGHT = 254,
	## A blown heart flying down the line, leaving the one it reaches under a turning heart.
	CHARM_HEART = 255,
	## A tower of rune circles stacking upward, each smaller, then a beam down through all of them.
	RUNE_CASCADE = 256,
	## Clouds of coloured gas and stars drawing together round a point, then a nova.
	NEBULA_BURST = 257,
	## A moon sliding across a sun overhead, darkness, then light bursting back from its edge.
	UMBRAL_ECLIPSE = 258,
	## A dial ticking round a spot, a white standstill, then everything breaking like glass.
	TIME_SHATTER = 259,
	## Stars lifting off the ground and gathering overhead, then bursting and raining down as light.
	WISHING_STARS = 260,
	## Great wings of light unfurling behind the caster under a halo, feathers falling (follows them).
	WINGS_OF_DAWN = 261,
	## Two raking swipes of three claws crossing in front, tearing the ground.
	TIGER_CLAWS = 262,
	## Eight swords of light drawn in a ring round the caster, then all thrust outward at once.
	SWORD_SAINT = 263,
	## Thirty hairline cuts through one spot faster than they can be seen, a pause, then all of them opening.
	FLICKER_CUTS = 264,
	## A low sweeping crescent round the caster over a spinning yin and yang.
	CRESCENT_KICK = 265,
	## Light and dark circling between the hands, then thrown as one ball that bursts in a yin and yang.
	YIN_YANG_PALM = 266,
	## A volley of arrows arcing up and coming down across a marked circle, sticking where they land.
	ARROW_STORM = 267,
	## One great arrow drawn inside a reticle and loosed down the line through everything, rings opening behind it.
	PIERCING_ARROW = 268,
	## Two rings of swords laid out like petals, opening, then spinning and flying apart.
	BLADE_LOTUS = 269,
	## A great shield driven forward into what is ahead, stars wheeling over whoever it strikes.
	SHIELD_BASH = 270,
	## A spinning ring thrown out in a loop and back to the hand, cutting as it goes.
	CHAKRAM_RETURN = 271,
	## Six swords circling the caster point outward, flung away at the end (follows them).
	SWORD_HALO = 272,
	## A huge horned mask looming over the caster and staring down a cone, an eye opening over each one caught.
	MASK_OF_DREAD = 273,
	## Three ghostly knights rising with swords upright, levelling them and charging.
	SPECTER_KNIGHTS = 274,
	## Five ghosts chained to a heart of green fire and hauled in to it.
	SOUL_CHAINS = 275,
	## A whirlwind of wraiths and skulls spiralling up over a turning whorl.
	WRAITHSTORM = 276,
	## A pyramid of skulls dropped into place and set burning green, then blown apart.
	SKULL_PYRE = 277,
	## Four ghostly archers standing in a rank and loosing three volleys.
	PHANTOM_ARCHERS = 278,
	## Four spectral beasts bounding forward low and fast, each ending in a rake of claws.
	SPIRIT_PACK = 279,
	## A crown of shadow lowering onto the caster, skulls circling them (follows them).
	DARK_CROWN = 280,
	## Eyes opening all through a patch of darkness, each fixing on the middle, then the dark bursting.
	NIGHTMARE_EYES = 281,
	## A spinning whorl of bone, skulls riding it outward from the middle.
	BONE_WHORL = 282,
	## A bell tolling three times overhead, each toll a wider ring and a larger skull.
	DEATH_KNELL = 283,
	## Three masked puppets dancing on strings over a chequerboard, then cut down.
	SHADOW_PUPPETS = 284,
	## The caster as a lich: a towering shade behind them, a crowned skull above, three gems circling (follows them).
	LICH_FORM = 285,
	## A golden crown descending onto the caster in rays, stars rising round them (follows them).
	CROWN_OF_VICTORY = 286,
	## Notes winding up round the caster on a stave of light, rings beating out (follows them).
	BATTLE_HYMN = 287,
	## A turning star over the caster showering coins that bounce (follows them).
	LUCKY_STAR = 288,
	## A great shield held before the caster inside a dome, blows glancing off it (follows them).
	AEGIS_OATH = 289,
	## An hourglass turning over above the caster, afterimages streaming off to either side (follows them).
	TIME_SLIP = 290,
	## Eight standing stones thrust up in a ring, a rune lighting on each.
	STONE_CIRCLE = 291,
	## A maze drawn on the ground, low walls rising along its rings, a light wandering its paths.
	STONE_MAZE = 292,
	## A great hourglass running out onto the ground, then turning over.
	SAND_CLOCK = 293,
	## Rubies falling one after another and standing in the ground.
	RUBY_RAIN = 294,
	## One great spire of green crystal thrust up among smaller ones, a beam rising from its tip.
	EMERALD_SPIRE = 295,
	## A slow whorl of sinking sand, stones dragged round and under.
	QUICKSAND = 296,
	## A widening fan of black glass shards erupting ahead, row after row.
	OBSIDIAN_SHARDS = 297,
	## A crown of fire on the caster's head, tongues of flame circling it (follows them).
	FLAME_CROWN = 298,
	## Stems of fire climbing and opening in flowers of flame, then each seeding a burst.
	EMBER_GARDEN = 299,
	## Nine burning feathers thrown in a fan, each lighting a fire where it lands.
	PHOENIX_FEATHERS = 300,
	## A triangle traced on the ground by a point of white heat, then erupting at its corners.
	SEARING_BRAND = 301,
	## Four chains of molten links lashing in from the ground to bind one spot.
	MOLTEN_CHAINS = 302,
	## A five-pointed star drawn in fire, a pillar lit at each point in turn, then the middle going up.
	PYRE_STAR = 303,
	## A horned mask of fire looming over the caster and breathing flame down a cone.
	FLAME_MASK = 304,
	## A burning cogwheel rolling ahead, throwing fire off its rim and leaving a burning track.
	SUN_WHEEL = 305,
	## A crown of ice over the caster, gems circling it and snow falling (follows them).
	ICE_CROWN = 306,
	## A rose of ice opening in three rings of petals round a crystal, then shattering.
	FROZEN_ROSE = 307,
	## A white owl swooping down across a spot and away, raking it with its talons.
	SNOW_OWL_DIVE = 308,
	## A cage of ice bars rising round a spot under two rings, then breaking apart.
	FROST_BARS = 309,
	## A compass rose of frost, ice running out along its eight points.
	FROST_COMPASS = 310,
	## Shards of ice falling one after another and standing where they land.
	CRYSTAL_RAIN = 311,
	## A tumbling front of powder snow rolling ahead, blocks of ice turning over in it.
	AVALANCHE = 312,
	## A window of frost tracery standing in the air, then breaking outward in panes.
	FROST_WINDOW = 313,
	## Three cogwheels of light turning against each other, sparks at their teeth and arcs off their rims.
	GEAR_STORM = 314,
	## A needle swinging round a compass rose and settling three times, a bolt landing where it points.
	STORM_COMPASS = 315,
	## Five posts in a ring, current running round them post to post.
	VOLT_CHAINS = 316,
	## Arrows of lightning falling straight onto reticles, each earthing itself.
	SKY_ARROWS = 317,
	## Two pylons with a wall of lightning standing between them.
	TESLA_GATE = 318,
	## A tall funnel of wind over a racing whorl, ribbons and leaves wound up it.
	CYCLONE_WHORL = 319,
	## A chequerboard of light, squares discharging at random.
	SHOCK_TILES = 320,
	## Plates of shining scale turning round the caster inside a dome (follows them).
	SCALE_SHIELD = 321,
	## Water winding in to the middle of a whorl and going up in a spout.
	TIDAL_WHORL = 322,
	## A shoal of silver fish turning together round the caster (follows them).
	SILVER_SHOAL = 323,
	## A rainbow drawn across from one side, its feet standing in mist.
	RAINBOW_MIST = 324,
	## Slow rings swelling up out of the water and notes rising through them.
	SONG_OF_THE_DEEP = 325,
	## One great drop swelling, falling, and splashing in a crown of droplets and widening rings.
	TEAR_DROP = 326,
	## A still round pool, a moon and stars hanging over it and their doubles lying in it.
	WATER_MIRROR = 327,
	## Currents running back toward the caster from ahead, dragging everything with them.
	RIPTIDE = 328,
	## A ring of daisies opening one after another, each tied to the next, turning slowly.
	DAISY_CHAIN = 329,
	## Glowing paw prints running ahead of something unseen, ending in a rake of claws.
	PAW_PRINTS = 330,
	## Two great eyes opening in the dark overhead, their gaze sweeping the ground.
	OWL_WATCH = 331,
	## A maze of briars standing up along its rings, roses opening here and there.
	THORN_MAZE = 332,
	## A gust carrying autumn leaves ahead in a stream.
	MAPLE_GUST = 333,
	## Puffballs going off round a ring, each throwing up a cloud of spores.
	SPORE_CLOUD = 334,
	## A web spun across the ground, a spider letting herself down into it and striking.
	WIDOWS_WEB = 335,
	## A swarm pouring out of a hive of light and circling what it finds, stinging.
	BEE_SWARM = 336,
	## Fiddleheads uncoiling on the ground, each sending up a spiral of green.
	FERN_UNFURL = 337,
	## Seven cards thrown in a fan, spinning, each sticking where it lands.
	CARD_TRICK = 338,
	## Five cards dealt in a fan overhead, then brought down one after another, coins flying.
	ROYAL_FLUSH = 339,
	## A dome where time has all but stopped: grains of sand hanging in the air under an hourglass.
	HOURGLASS_TURN = 340,
	## Notes climbing round the caster, each larger and higher, ending in one great chord (follows them).
	CRESCENDO = 341,
	## Notes rocking down like feathers under a swaying moon, soft mist where they settle.
	LULLABY = 342,
	## Three walls of sound blasted ahead one behind another, notes and jagged bolts thrown with them.
	POWER_CHORD = 343,
	## Pieces of light standing on a chequerboard, one leaping the knight's move to take the dark king.
	CHESS_GAMBIT = 344,
	## Five masks of different colours circling the caster in a shower of confetti (follows them).
	MASKED_REVEL = 345,
	## A compass rose of light, a lance fired down each of its long points and then each short one.
	COMPASS_ROSE = 346,
	## A maze drawn on the ground and a thread of light finding its way to the middle.
	LABYRINTH = 347,
	## A window of coloured glass standing in the air, light falling through each pane onto the ground.
	STAINED_GLASS = 348,
	## Three orbs winding in from the corners of a triangle to the middle, then a beam.
	TRIQUETRA = 349,
	## Bolts thrown off a heart of light riding a spiral outward and coming down on its rim.
	ARCANE_WHORL = 350,
	## Seven stars flying up to circle the caster's head in a tilted ring (follows them).
	STAR_CROWN = 351,
	## A great wheel spinning and slowing to a stop, then paying out in coins.
	FORTUNE_WHEEL = 352,
	## A great cross coming down out of the sky and throwing its shape across the ground in light.
	HOLY_CROSS = 353,
	## A band of light over the caster's head with long and short rays standing on it (follows them).
	CROWN_OF_LIGHT = 354,
	## A rose window drawn in gold on the ground, light standing up out of each pane in turn.
	ROSE_WINDOW = 355,
	## Four small winged figures of light circling overhead, singing.
	ANGEL_CHOIR = 356,
	## A great golden shield bearing a cross standing before the caster on a wall of light.
	SACRED_SHIELD = 357,
	## A star climbing to hang over a place, lights lit one after another along the way to it.
	PILGRIM_STAR = 358,
	## Drops of light falling straight and slow, here and there one a small cross.
	BLESSED_RAIN = 359,
	## A sun of light standing behind the caster's head, its rays turning (follows them).
	AUREOLE = 360,
	## Two bars of holy ground drawn out from the middle into a cross, a small cross standing at each end.
	HALLOWED_CROSS = 361,
}

## Every value, in order.
const VALUES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 276, 277, 278, 279, 280, 281, 282, 283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303, 304, 305, 306, 307, 308, 309, 310, 311, 312, 313, 314, 315, 316, 317, 318, 319, 320, 321, 322, 323, 324, 325, 326, 327, 328, 329, 330, 331, 332, 333, 334, 335, 336, 337, 338, 339, 340, 341, 342, 343, 344, 345, 346, 347, 348, 349, 350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361]

## Each value's name, as written above.
const NAMES := {
	0: "CRIMSON_SLASH",
	1: "CROSS_SLASH",
	2: "RISING_CLEAVE",
	3: "WHIRLWIND",
	4: "PHANTOM_DASH",
	5: "SHOCKWAVE",
	6: "ARCANE_BURST",
	7: "SINGULARITY",
	8: "STASIS_DOME",
	9: "GLACIAL_BURST",
	10: "FLAME_PILLAR",
	11: "JUDGMENT",
	12: "THUNDER_CALL",
	13: "TOXIC_NOVA",
	14: "SHADOW_BLINK",
	15: "SANCTUARY",
	16: "LEVEL_UP",
	17: "RECALL",
	18: "BLOODRAGE",
	19: "CRITICAL_STRIKE",
	20: "THOUSAND_CUTS",
	21: "EXECUTION",
	22: "BLADE_DANCE",
	23: "LUNGE",
	24: "GROUND_WAVE",
	25: "RIPOSTE",
	26: "LEAP_SLAM",
	27: "GRAPPLE",
	28: "EARTHEN_WALL",
	29: "MAGMA_FISSURE",
	30: "QUAKE",
	31: "BOULDER_TOSS",
	32: "STONE_ARMOR",
	33: "INFERNO_RING",
	34: "DRAGON_BREATH",
	35: "FIRE_RAIN",
	36: "BLAZING_DASH",
	37: "COMBUSTION",
	38: "EMBER_MARK",
	39: "BLIZZARD",
	40: "ICE_PRISON",
	41: "FROST_LANCE",
	42: "GLACIER_PATH",
	43: "FROZEN_ORB",
	44: "CHAIN_LIGHTNING",
	45: "STATIC_FIELD",
	46: "BALL_LIGHTNING",
	47: "THUNDERCLAP",
	48: "TEMPEST",
	49: "THORNBIND",
	50: "VENOM_SPIT",
	51: "PLAGUE_CLOUD",
	52: "REGROWTH",
	53: "SWARM",
	54: "ARCANE_MISSILES",
	55: "MANA_SHIELD",
	56: "RIFT_BEAM",
	57: "GRAVITY_WELL",
	58: "PORTAL",
	59: "PRISMATIC_SPRAY",
	60: "DIVINE_SHIELD",
	61: "CONSECRATION",
	62: "HOLY_NOVA",
	63: "SERAPH_WINGS",
	64: "SACRED_LANCES",
	65: "SHADOW_CLAWS",
	66: "SOUL_DRAIN",
	67: "DEATH_COIL",
	68: "SHADE_CLONES",
	69: "CURSE",
	70: "CINDER_WAVE",
	71: "PYRE_STRIKE",
	72: "CRIMSON_VERDICT",
	73: "RIME_BLOOM",
	74: "RIME_SHACKLE",
	75: "FROZEN_EXPANSE",
	76: "SKYBOLT",
	77: "HEAVENS_WRATH",
	78: "SOLAR_BRAND",
	79: "ROLLING_CINDERSTONE",
	80: "CONCUSSIVE_WAVE",
	81: "RIME_RAMPART",
	82: "STEEL_CYCLONE",
	83: "MENDING_TOTEM",
	84: "THOUSAND_STEPS",
	85: "REWIND_STEP",
	86: "STILLED_MOMENT",
	87: "STOPPED_HOUR",
	88: "RIVEN_RIDGE",
	89: "TREMOR_RING",
	90: "RESOUNDING_SLAM",
	91: "DRIFTING_MOTE",
	92: "FEY_RIFT",
	93: "DREAMTETHER",
	94: "THORNLINE",
	95: "POLYMORPH_PUFF",
	96: "SUNDERING_FINGER",
	97: "FIREWING_DIVE",
	98: "EMBER_WISPS",
	99: "SOLAR_LANCE",
	100: "REBORN_STAR",
	101: "GALE_THRUST",
	102: "GALE_BARRIER",
	103: "GALE_STEP",
	104: "SKYWARD_CUT",
	105: "RETURNING_ORB",
	106: "SPIRIT_WISPS",
	107: "BEGUILING_MOTE",
	108: "SPIRIT_STEPS",
	109: "BIND_OF_DAWN",
	110: "PRISM_WARD",
	111: "LINGERING_STAR",
	112: "RADIANT_LANCE",
	113: "SHOCK_LINE",
	114: "SNAP_TRAPS",
	115: "GRAND_ROCKET",
	116: "REAPING_HOOK",
	117: "LANTERN_TOSS",
	118: "CHAIN_SWEEP",
	119: "SPECTRAL_CAGE",
	120: "ARCANE_BOLT",
	121: "SHIFT_SHOT",
	122: "LONGSHOT_BARRAGE",
	123: "LANDSLIDE_CHARGE",
	124: "FLARE_FAN",
	125: "EMBER_SHROUD",
	126: "GUARDIANS_FALL",
	127: "SWORD_OF_VERDICT",
	128: "UMBRAL_BIND",
	129: "BLIGHT_POOL",
	130: "UMBRAL_WARD",
	131: "SOUL_FETTERS",
	132: "MOONFALL_CUT",
	133: "BLADE_RAIN",
	134: "HALO_CUT",
	135: "SAND_VORTEX",
	136: "MONOLITH",
	137: "STONESHOT_FAN",
	138: "SKYFIRE_METEOR",
	139: "FLAME_SERPENT",
	140: "EMBER_VOLLEY",
	141: "NAPALM_FLASK",
	142: "ICICLE_BARRAGE",
	143: "GLACIAL_COMET",
	144: "PERMAFROST_SPIRAL",
	145: "STORM_LANCE",
	146: "TESLA_COIL",
	147: "EYE_OF_THE_STORM",
	148: "TIDAL_WAVE",
	149: "GEYSER",
	150: "WHIRLPOOL",
	151: "BUBBLE_PRISON",
	152: "PETAL_STORM",
	153: "CREEPING_ROOTS",
	154: "THORN_VOLLEY",
	155: "MIRROR_IMAGES",
	156: "ASTRAL_SIGILS",
	157: "RIFT_TEAR",
	158: "BENEDICTION",
	159: "SEAL_OF_LIGHT",
	160: "SHADOW_TENDRILS",
	161: "SOUL_HARVEST",
	162: "GHOST_LEGION",
	163: "RAGING_SPIRITS",
	164: "WRATH_AURA",
	165: "SKULL_BARRAGE",
	166: "GRAVE_CALL",
	167: "SPIRIT_GUARD",
	168: "PHANTOM_HOST",
	169: "CROW_MURDER",
	170: "HAUNTED_GROUND",
	171: "BANSHEE_WAIL",
	172: "SOUL_BOMBER",
	173: "DEATHS_JAW",
	174: "REAPER_SHADE",
	175: "SKULL_RAIN",
	176: "POSSESSION",
	177: "NETHER_GATE",
	178: "LOTUS_FLURRY",
	179: "STARLIT_CRESCENT",
	180: "BUTTERFLY_WALTZ",
	181: "TWIN_MOONS",
	182: "FEATHER_FAN",
	183: "IAIDO_BLOOM",
	184: "RIBBON_DANCE",
	185: "PRISMATIC_EDGE",
	186: "DIAMOND_LANCE",
	187: "BLOSSOM_RAIN",
	188: "BUTTERFLY_SWARM",
	189: "FAIRY_RING",
	190: "LEAF_CYCLONE",
	191: "WISP_COMPANIONS",
	192: "DANDELION_DRIFT",
	193: "THORN_CROWN",
	194: "SPIRIT_BLOOM",
	195: "BLOOM_BURST",
	196: "HALO_DESCENT",
	197: "FEATHER_STORM",
	198: "DAWN_RAYS",
	199: "SACRED_LOTUS",
	200: "STAR_OF_GRACE",
	201: "LANTERNS_OF_HOPE",
	202: "CHOIR_OF_RINGS",
	203: "GUARDIAN_SPIRIT",
	204: "HEART_SURGE",
	205: "STAR_BLESSING",
	206: "BUTTERFLY_RENEWAL",
	207: "MOONLIT_VEIL",
	208: "CRYSTAL_AEGIS",
	209: "PHOENIX_RISE",
	210: "SUN_FLARE",
	211: "CANDLE_VIGIL",
	212: "EMBER_BUTTERFLIES",
	213: "FIREWORK_BLOOM",
	214: "LAVA_LOTUS",
	215: "COMET_DANCE",
	216: "DRAGON_SPIRAL",
	217: "CINDER_FALL",
	218: "SNOWFALL_SANCTUM",
	219: "FROST_LOTUS",
	220: "CHANDELIER_DROP",
	221: "AURORA_VEIL",
	222: "DIAMOND_DUST",
	223: "MIRROR_SHARDS",
	224: "WINTER_WALTZ",
	225: "FROZEN_STAR",
	226: "FROST_HEART",
	227: "STAR_CALL",
	228: "THUNDER_HALO",
	229: "VOLT_LATTICE",
	230: "STORM_WINGS",
	231: "PLASMA_BLOOM",
	232: "BALL_LIGHTNING_TRIO",
	233: "ZEPHYR_RIBBONS",
	234: "TEMPEST_CROWN",
	235: "LOTUS_POND",
	236: "RAIN_DANCE",
	237: "KOI_STREAM",
	238: "PEARL_BARRAGE",
	239: "MIST_VEIL",
	240: "MOON_TIDE",
	241: "BUBBLE_STREAM",
	242: "FOUNTAIN_OF_LIFE",
	243: "CRYSTAL_GARDEN",
	244: "GEODE_BURST",
	245: "JADE_PILLARS",
	246: "GOLDEN_FISSURE",
	247: "DUNE_ROLLER",
	248: "PEBBLE_ORBIT",
	249: "AMBER_TOMB",
	250: "STAR_MAP",
	251: "CLOCKWORK_REWIND",
	252: "PRISM_RAY",
	253: "GRAVITY_LENS",
	254: "EYE_OF_INSIGHT",
	255: "CHARM_HEART",
	256: "RUNE_CASCADE",
	257: "NEBULA_BURST",
	258: "UMBRAL_ECLIPSE",
	259: "TIME_SHATTER",
	260: "WISHING_STARS",
	261: "WINGS_OF_DAWN",
	262: "TIGER_CLAWS",
	263: "SWORD_SAINT",
	264: "FLICKER_CUTS",
	265: "CRESCENT_KICK",
	266: "YIN_YANG_PALM",
	267: "ARROW_STORM",
	268: "PIERCING_ARROW",
	269: "BLADE_LOTUS",
	270: "SHIELD_BASH",
	271: "CHAKRAM_RETURN",
	272: "SWORD_HALO",
	273: "MASK_OF_DREAD",
	274: "SPECTER_KNIGHTS",
	275: "SOUL_CHAINS",
	276: "WRAITHSTORM",
	277: "SKULL_PYRE",
	278: "PHANTOM_ARCHERS",
	279: "SPIRIT_PACK",
	280: "DARK_CROWN",
	281: "NIGHTMARE_EYES",
	282: "BONE_WHORL",
	283: "DEATH_KNELL",
	284: "SHADOW_PUPPETS",
	285: "LICH_FORM",
	286: "CROWN_OF_VICTORY",
	287: "BATTLE_HYMN",
	288: "LUCKY_STAR",
	289: "AEGIS_OATH",
	290: "TIME_SLIP",
	291: "STONE_CIRCLE",
	292: "STONE_MAZE",
	293: "SAND_CLOCK",
	294: "RUBY_RAIN",
	295: "EMERALD_SPIRE",
	296: "QUICKSAND",
	297: "OBSIDIAN_SHARDS",
	298: "FLAME_CROWN",
	299: "EMBER_GARDEN",
	300: "PHOENIX_FEATHERS",
	301: "SEARING_BRAND",
	302: "MOLTEN_CHAINS",
	303: "PYRE_STAR",
	304: "FLAME_MASK",
	305: "SUN_WHEEL",
	306: "ICE_CROWN",
	307: "FROZEN_ROSE",
	308: "SNOW_OWL_DIVE",
	309: "FROST_BARS",
	310: "FROST_COMPASS",
	311: "CRYSTAL_RAIN",
	312: "AVALANCHE",
	313: "FROST_WINDOW",
	314: "GEAR_STORM",
	315: "STORM_COMPASS",
	316: "VOLT_CHAINS",
	317: "SKY_ARROWS",
	318: "TESLA_GATE",
	319: "CYCLONE_WHORL",
	320: "SHOCK_TILES",
	321: "SCALE_SHIELD",
	322: "TIDAL_WHORL",
	323: "SILVER_SHOAL",
	324: "RAINBOW_MIST",
	325: "SONG_OF_THE_DEEP",
	326: "TEAR_DROP",
	327: "WATER_MIRROR",
	328: "RIPTIDE",
	329: "DAISY_CHAIN",
	330: "PAW_PRINTS",
	331: "OWL_WATCH",
	332: "THORN_MAZE",
	333: "MAPLE_GUST",
	334: "SPORE_CLOUD",
	335: "WIDOWS_WEB",
	336: "BEE_SWARM",
	337: "FERN_UNFURL",
	338: "CARD_TRICK",
	339: "ROYAL_FLUSH",
	340: "HOURGLASS_TURN",
	341: "CRESCENDO",
	342: "LULLABY",
	343: "POWER_CHORD",
	344: "CHESS_GAMBIT",
	345: "MASKED_REVEL",
	346: "COMPASS_ROSE",
	347: "LABYRINTH",
	348: "STAINED_GLASS",
	349: "TRIQUETRA",
	350: "ARCANE_WHORL",
	351: "STAR_CROWN",
	352: "FORTUNE_WHEEL",
	353: "HOLY_CROSS",
	354: "CROWN_OF_LIGHT",
	355: "ROSE_WINDOW",
	356: "ANGEL_CHOIR",
	357: "SACRED_SHIELD",
	358: "PILGRIM_STAR",
	359: "BLESSED_RAIN",
	360: "AUREOLE",
	361: "HALLOWED_CROSS",
}

## The name of [param value], as written above.
static func name_of(value: int) -> String:
	return NAMES.get(value, str(value))
