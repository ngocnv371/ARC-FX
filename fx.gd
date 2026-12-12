class_name Fx
## The front door: spawn an effect by name and forget it. Every call draws only; what an
## effect does to the game (damage, statuses, knockback) is the caller's business.
## Calls go to the [FxWorld] in the tree; with none, they do nothing (and return inert handles).
## [codeblock]
## Fx.explosion(at, 3.0, FxElement.FIRE)
## [/codeblock]

## How far above their ends lightning is drawn.
const LINE_LIFT := FxLines.LIFT

## The most blades a blade vortex shows.
const BLADE_VORTEX_MAX := FxVortices.MAX_BLADES

## How high above the ground shots are meant to fly: waves and tornados reach down this far to the ground.
const SHOT_HEIGHT := FxShots.HEIGHT

const _ARC_THICKNESS := 0.5

## The scene's effects, set when an [FxWorld] enters the tree.
static var world: FxWorld

## Where effects report the light they give off: a Callable taking
## [code](at: Vector3, reach: float, color: Color, strength: float)[/code], called each frame for
## each pool of light (strength 0 to about 1.5). ARC's shaders are unlit, so an effect cannot cast
## real light; the game's ground and model shaders add these pools instead. Left unset, the
## effects still look right on their own; they just don't light the ground.
static var lighting: Callable


## A blast at [param at] reaching [param radius]. [param element_or_color] is an [FxElement] or a
## Color. Fire swells into a globe of flame that pops into a rolling ring and leaves a scorch;
## frost into a crystal globe that shatters into a ring of ice over hoarfrost; lightning into a
## crackling globe over a small nova. Anything else is a churning dome over a shockwave in the
## element's colour. A Color is shaped as [param burst] (an [FxBurst], [constant FxBurst.DOME]
## when left out); for an element the element picks it.
static func explosion(at: Vector3, radius: float, element_or_color: Variant, burst: int = -1) -> void:
	if world == null:
		return
	if element_or_color is Color:
		world.explosion(at, radius, element_or_color, FxBurst.DOME if burst < 0 else burst)
	else:
		var element: int = element_or_color
		world.explosion(at, radius, FxTheme.of(element), FxExplosions.burst_of(element) if burst < 0 else burst)


## A patch of ground at [param at] for [param life] seconds: for an [FxElement], burning
## ground for fire, hoarfrost for frost, a bubbling pool for poison, otherwise a glow in the
## element's colour; for a Color, [param look] (an [FxGround], a glow when left out). The handle
## moves, keeps or ends it.
static func patch(at: Vector3, radius: float, life: float, element_or_color: Variant, look: int = -1) -> FxPatch:
	if world == null:
		return FxPatch.new()
	var color := _color(element_or_color)
	return world.patch(at, radius, life, color, _ground(element_or_color, look))


## A patch that rides on [param follow] for [param keep] more seconds, of an [FxElement] or in a
## Color and [param look]. Calling again for the same node and look refreshes that one, so an aura
## can be renewed every time it ticks. [constant FxGround.INFERNO] raises a bubble of fire over it,
## [constant FxGround.MIASMA] a dome of poison vapour.
static func aura(follow: Node3D, radius: float, keep: float, element_or_color: Variant, look: int = -1) -> FxPatch:
	if world == null:
		return FxPatch.new()
	return world.aura(follow, radius, keep, _color(element_or_color), _ground(element_or_color, look))


static func _color(element_or_color: Variant) -> Color:
	if element_or_color is Color:
		return element_or_color
	return FxTheme.of(element_or_color)


static func _ground(element_or_color: Variant, look: int) -> int:
	if look >= 0:
		return look
	if element_or_color is Color:
		return FxGround.GLOW
	return FxPatches.ground_of(element_or_color)


## An aura's sigil at [param follow]'s feet for [param keep] more seconds: a disc of light
## [param radius] round, its rings and runes slowly turning round the emblem of what the aura
## does, in [method FxTheme.of_sigil]'s colour unless [param color] is given. Calling again for
## the same node and sigil renews that one; once nothing does, it fades.
## [br][br]
## For a character who may wear several auras at once, use [constant FxSigilLook.RING]: all of
## them then share one ring of runes [param radius] round (the widest asked for) with nothing in
## the middle, and each aura adds a small badge with its emblem just outside it, at that sigil's
## own angle, so they sit side by side and never overlap.
static func sigil(follow: Node3D, kind: int, radius: float, keep: float, look: int = FxSigilLook.DISC, color: Variant = null) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.sigil(follow, kind, radius, keep, color if color is Color else FxTheme.of_sigil(kind), look)


## Lightning along each segment (an Array of [code][a, b][/code] pairs) for [param life] seconds:
## jagged strands that flicker as they reshape, with [param tendrils] tiny twigs off each (finer
## than the bolt, purely decoration). [param thickness] scales the bolt and its twigs (0.5: half as
## thick). Drawn [constant LINE_LIFT] above both ends, so a segment along the ground is a fence at
## chest height and one from the sky to a spot on the ground is a strike.
static func lightning(segments: Array, life: float, tendrils: int = 0, thickness: float = 1.0) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.lightning(segments, life, tendrils, thickness)


## One jump of an arc (chain lightning) from [param from] to [param to], both on the ground: a
## bolt half as thick as other lightning at chest height, with small twigs along it (about one and
## a half a metre, 4 to 14), showing for [constant FxTiming.ARC_LIFE]. With [param burst] above 0,
## a lightning blast that wide goes off where it lands. For a chain, call it once a jump, from the
## last foe struck to the next, [constant FxTiming.ARC_LEAP] apart, so the eye can follow it from
## foe to foe.
static func arc(from: Vector3, to: Vector3, burst: float = 0.0) -> FxHandle:
	var twigs := clampi(int(Vector2(to.x - from.x, to.z - from.z).length() * 1.5), 4, 14)
	var bolt := lightning([[from, to]], FxTiming.ARC_LIFE, twigs, _ARC_THICKNESS)
	if burst > 0.0:
		explosion(to + Vector3.UP * 0.6, burst, FxElement.LIGHTNING)
	return bolt


## A blade vortex round [param follow] for [param keep] more seconds: [param blades] small
## blades (up to [constant BLADE_VORTEX_MAX]) whirling round them within [param radius], each on
## its own tilted orbit trailing a streak, made as [param look] ([FxVortexLook]) says: steel,
## blood, fire, frost and so on. Calling again for the same node renews it and sets its blade
## count, so stacks can grow and shrink (new blades swell in, dropped ones shrink away); once
## nothing renews it, the blades fly out and go.
static func blade_vortex(follow: Node3D, blades: int, radius: float, keep: float, look: int = FxVortexLook.STEEL) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.blade_vortex(follow, blades, radius, keep, look)


## A blade vortex of an [FxElement]: blood for physical, otherwise the element's own look.
static func blade_vortex_of(follow: Node3D, blades: int, radius: float, keep: float, element: int) -> FxHandle:
	return blade_vortex(follow, blades, radius, keep, FxVortices.look_of(element))


## A column of light from the sky down to [param at], lighting the ground round its foot.
static func beam(at: Vector3, radius: float, life: float, color: Color) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.beam(at, radius, life, color)


## A crackling orb hanging over [param centre] for [param life] seconds, over a glow marking
## [param radius]. Strikes from it are the game's: draw them with [method lightning] from
## [member FxOrb.heart] (less [constant LINE_LIFT]).
static func storm_orb(centre: Vector3, radius: float, life: float) -> FxOrb:
	if world == null:
		return FxOrb.new()
	return world.storm_orb(centre, radius, life)


## An ice crystal rising out of hoarfrost over [param radius], charging for [param fuse]
## seconds, then bursting as a frost explosion. Stopping it defuses it.
static func frost_bomb(centre: Vector3, radius: float, fuse: float) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.frost_bomb(centre, radius, fuse)


## A nova: two rings racing out to [param radius] (see [method FxTiming.nova_front]) over a globe
## of lightning, sparks inside and lightning at the edge, bolts arcing round the rim as they land.
static func nova(centre: Vector3, radius: float) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.nova(centre, radius)


## Divine Ire: light gathers in front of [param caster] for [constant FxTiming.IRE_WINDUP]
## seconds (keep it there and aimed with [method FxIreCast.aim]), then a beam [param length] by
## [param width] fires along the aim and lingers.
static func divine_ire(caster: Vector3, direction: Vector3, length: float, width: float) -> FxIreCast:
	if world == null:
		return FxIreCast.new()
	return world.divine_ire(caster, direction, length, width)


## A slam: a blast (frost for ice, dust for stone) and a ring of spikes thrusting up across it.
## [param look] is an [FxSpike].
static func slam(centre: Vector3, radius: float, look: int) -> void:
	if world != null:
		world.slam(centre, radius, look)


## A ring of spikes thrusting up across [param radius], a few close in and more round the edge.
static func spike_ring(centre: Vector3, radius: float, look: int) -> void:
	if world != null:
		world.spike_ring(centre, radius, look)


## One spike [param height] metres tall thrusting up at [param at], leaning toward [param lean].
static func spike(at: Vector3, lean: Vector3, height: float, look: int, delay: float = 0.0) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.spike(at, lean, height, look, delay)


## A line of rock spikes racing out from [param from] along [param direction] for [param length]
## metres at [constant FxTiming.RUPTURE_SPEED], either side of it within half of [param width].
static func rupture(from: Vector3, direction: Vector3, length: float, width: float) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.rupture(from, direction, length, width)


## [param count] spectral shields pushed out from [param centre] to [param radius] (see
## [method FxTiming.shield_ring_radius]). The shield is [member FxModels.shield].
static func shield_ring(centre: Vector3, count: int, radius: float) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.shield_ring(centre, count, radius)


## A huge spectral fist (punching down from the sky) or hammer (swung down from upright), as
## [param look] ([FxSmite]) says, onto [param centre], seen from [param facing]; after
## [constant FxTiming.SMITE_FALL] it lands as a blast throwing up rock.
static func smite(look: int, centre: Vector3, facing: Vector3, radius: float) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.smite(look, centre, facing, radius)


## A ram ([FxRam]) along [param direction] for up to [param life] seconds, following [param at]
## (a Callable returning a Vector3, called every frame; it ends early once that returns null): a
## spectral shield held out in front, or a rolling stone's dust and tail of wind. [param size]
## scales it to the one ramming.
static func ram(look: int, at: Callable, direction: Vector3, life: float, size: float = 1.0) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.ram(look, at, direction, life, size)


## A meteor onto [param at]: a burning rock falls slanting out of the sky and, after
## [constant FxTiming.METEOR_FALL], lands as a fire blast [param radius] across and leaves the
## ground burning. Stopping it calls it off. It marks nothing on the ground first: a game that
## warns does so itself (a [constant FxGround.WARNING] patch for METEOR_FALL).
static func meteor(at: Vector3, radius: float) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.meteor(at, radius)


## Bladefall onto [param at]: a volley of spectral swords rains point first out of the sky across
## [param radius], each burying its tip with a flash, then disintegrating where it stands moments
## later. They land over [constant FxTiming.BLADEFALL_SPREAD], starting
## [constant FxTiming.BLADEFALL_DROP] after the call. [param color] tints them (a Color; left out,
## the swords' own spectral blue).
static func bladefall(at: Vector3, radius: float, color: Variant = null) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.bladefall(at, radius, color if color is Color else FxBladefalls.BLADE_COLOR)


## A hero's skill ([FxSkill]) at [param at], facing along [param facing], in the bold look of a
## top-down hero brawler: see [FxSkill] for each. [param radius] is how far it reaches (about 3
## for most; for [constant FxSkill.PHANTOM_DASH] how wide the dash is). For those that go
## somewhere (dashes, blinks and leaps, and whatever is thrown, fired, breathed or sent along a
## line), [param facing] is the whole way, from [param at] to where they end up; a facing under a
## metre long is taken as a bare direction, and they go 3 radii. With [param follow] it rides on
## them (the ones worn by the caster, such as WHIRLWIND, LEVEL_UP, RECALL, BLOODRAGE and the
## shields, are meant to). It lands [method FxTiming.skill_hit] after the call; stopping it ends it.
static func skill(kind: int, at: Vector3, facing: Vector3, radius: float = 3.0, follow: Node3D = null) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.skill(kind, at, facing, radius, follow)


## A heal on [param target]: motes of light spiral up round them through a band of light washing
## up their body, over a glow at their feet. [param size] scales it to whoever is healed.
static func heal(target: Node3D, color: Color, size: float = 1.0) -> FxHandle:
	if world == null:
		return FxHandle.new()
	return world.heal(target, color, size)


## A barrier round [param target] for [param life] seconds: a bubble of light [param radius]
## round that swells in, ripples where [method FxBarrier.hit] says a blow landed, and fades at the
## end or bursts on [method FxBarrier.burst].
static func barrier(target: Node3D, radius: float, life: float, color: Color) -> FxBarrier:
	if world == null:
		return FxBarrier.new()
	return world.barrier(target, radius, life, color)


## A shrine at [param at], standing until stopped: a stone pillar about two metres tall (times
## [param size]) whose prongs cradle a gem of [method FxTheme.of_sigil]'s colour (or
## [param color]), turning in a column of light with motes drifting up round it, over the sigil of
## what it gives. [method FxShrine.take] spends it: the gem breaks in a burst and its light streams
## into the taker, reaching them [constant FxTiming.SHRINE_REACH] later, and the stone stands dark.
## Who may take it, and the boon itself, are the game's.
static func shrine(at: Vector3, kind: int, size: float = 1.0, color: Variant = null) -> FxShrine:
	if world == null:
		return FxShrine.new()
	return world.shrine(at, kind, color if color is Color else FxTheme.of_sigil(kind), size)


## A projectile's look ([FxShotLook]), shown until released: the game flies it and calls
## [method FxShot.place] every frame. Shots fly [constant SHOT_HEIGHT] above the ground.
static func shot(look: int) -> FxShot:
	if world == null:
		return FxShot.new()
	return world.shot(look)


## How wide a cold or steel wave is drawn (and so should hit) with [param left] of its flight to go, 1 to 0.
static func wave_half_width(look: int, left: float) -> float:
	return FxShots.wave_half_width(look, left)


## Whether this look is a tornado (it stands upright on the ground and whirls, whatever way it flies).
static func is_tornado(look: int) -> bool:
	return FxShots.is_tornado(look)


## One of the effects' sounds ([FxSound]) at [param at], after [param delay] seconds of the
## world's clock: for a game that draws something of its own and wants it to sound like ours
## (every effect here already plays its own; see [FxSounds]).
static func sound(kind: int, at: Vector3, volume: float = 1.0, delay: float = 0.0) -> void:
	if world != null:
		world.sound(kind, at, volume, delay)


static func light(at: Vector3, reach: float, color: Color, strength: float) -> void:
	if lighting.is_valid():
		lighting.call(at, reach, color, strength)
