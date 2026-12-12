class_name FxWorld
extends Node3D
## The node that holds and animates a scene's effects. Add one to the scene; it registers
## itself as [member Fx.world] while in the tree. By default it advances in
## [code]_process[/code]; a game that runs its own clock (hit-stop, slow motion, a fixed tick order)
## sets [member auto_tick] false and calls [method tick] itself.

## Advance in [code]_process[/code]; false: the game calls [method tick].
var auto_tick := true

var _kit: FxKit
var _explosions: FxExplosions
var _patches: FxPatches
var _lines: FxLines
var _beams: FxBeams
var _storms: FxStorms
var _ires: FxIres
var _slams: FxSlams
var _rams: FxRams
var _shots: FxShots
var _casts: FxCasts
var _sigils: FxSigils
var _vortices: FxVortices
var _bladefalls: FxBladefalls
var _skills: FxSkills
var _shrines: FxShrines
var _audio: FxAudio

## How deep we are in making effects: above 0, an effect (or the tick) is making its own
## parts, which stay quiet, as the effect the game asked for has made its sounds already.
var _depth := 0


func _kit_() -> FxKit:
	if _kit == null:
		_kit = FxKit.new(self)
	return _kit


func _explosions_() -> FxExplosions:
	if _explosions == null:
		_explosions = FxExplosions.new(self)
	return _explosions


func _patches_() -> FxPatches:
	if _patches == null:
		_patches = FxPatches.new(self)
	return _patches


func _lines_() -> FxLines:
	if _lines == null:
		_lines = FxLines.new(_kit_())
	return _lines


func _beams_() -> FxBeams:
	if _beams == null:
		_beams = FxBeams.new(_kit_())
	return _beams


func _storms_() -> FxStorms:
	if _storms == null:
		_storms = FxStorms.new(_kit_(), self)
	return _storms


func _ires_() -> FxIres:
	if _ires == null:
		_ires = FxIres.new(_kit_())
	return _ires


func _slams_() -> FxSlams:
	if _slams == null:
		_slams = FxSlams.new(_kit_(), self)
	return _slams


func _rams_() -> FxRams:
	if _rams == null:
		_rams = FxRams.new(_kit_(), self)
	return _rams


func _shots_() -> FxShots:
	if _shots == null:
		_shots = FxShots.new(_kit_())
	return _shots


func _casts_() -> FxCasts:
	if _casts == null:
		_casts = FxCasts.new(_kit_(), self)
	return _casts


func _sigils_() -> FxSigils:
	if _sigils == null:
		_sigils = FxSigils.new(_kit_())
	return _sigils


func _vortices_() -> FxVortices:
	if _vortices == null:
		_vortices = FxVortices.new(_kit_())
	return _vortices


func _bladefalls_() -> FxBladefalls:
	if _bladefalls == null:
		_bladefalls = FxBladefalls.new(_kit_(), self)
	return _bladefalls


func _skills_() -> FxSkills:
	if _skills == null:
		_skills = FxSkills.new(_kit_(), self)
	return _skills


func _shrines_() -> FxShrines:
	if _shrines == null:
		_shrines = FxShrines.new(_kit_(), self)
	return _shrines


func _audio_() -> FxAudio:
	if _audio == null:
		_audio = FxAudio.new(self)
	return _audio


func _enter_tree() -> void:
	Fx.world = self


func _exit_tree() -> void:
	if Fx.world == self:
		Fx.world = null
	if _shots != null:
		_shots.release()


func _process(delta: float) -> void:
	if auto_tick:
		tick(delta)


## Advances every effect by [param dt] seconds.
func tick(dt: float) -> void:
	_depth += 1
	_advance(dt)
	_depth -= 1


func _advance(dt: float) -> void:
	if _audio != null:
		_audio.tick(dt)
	# Things that spawn others (a storm's crackles, a smite's blast, a bomb's burst, a ram's
	# dust, a meteor's flame and blast, a bladefall's glows, a skill's cues, a shrine's sigil, burst and heal) go first, so what they spawn starts this frame.
	if _shrines != null:
		_shrines.tick(dt)
	if _casts != null:
		_casts.tick(dt)
	if _skills != null:
		_skills.tick(dt)
	if _bladefalls != null:
		_bladefalls.tick(dt)
	if _shots != null:
		_shots.tick(dt)
	if _storms != null:
		_storms.tick(dt)
	if _ires != null:
		_ires.tick(dt)
	if _slams != null:
		_slams.tick(dt)
	if _rams != null:
		_rams.tick(dt)
	if _beams != null:
		_beams.tick(dt)
	if _vortices != null:
		_vortices.tick(dt)
	if _lines != null:
		_lines.tick(dt)
	if _patches != null:
		_patches.tick(dt)
	if _sigils != null:
		_sigils.tick(dt)
	if _explosions != null:
		_explosions.tick(dt)


## See [method Fx.explosion]; [param burst] is an [FxBurst].
func explosion(at: Vector3, radius: float, color: Color, burst: int = FxBurst.DOME) -> void:
	_play(FxSounds.blast(color, burst), at, FxSounds.size(radius))
	_depth += 1
	_explosions_().spawn(at, radius, color, burst)
	_depth -= 1


## See [method Fx.patch].
func patch(at: Vector3, radius: float, life: float, color: Color, look: int = FxGround.GLOW) -> FxPatch:
	_play(FxSounds.ground(look), at, 0.6 * FxSounds.size(radius))
	_depth += 1
	var made: FxPatch = _patches_().spawn(at, radius, life, color, look)
	_depth -= 1
	return made


## See [method Fx.aura].
func aura(follow: Node3D, radius: float, keep: float, color: Color, look: int = FxGround.GLOW) -> FxPatch:
	_depth += 1
	var made: FxPatch = _patches_().aura(follow, radius, keep, color, look)
	_depth -= 1
	# Renewed every tick: only its arrival sounds.
	if made.age == 0.0:
		var sound_: Variant = FxSounds.ground(look)
		_play(sound_ if sound_ != null else FxSound.AURA, follow.position, 0.6)
	return made


## See [method Fx.sigil].
func sigil(follow: Node3D, kind: int, radius: float, keep: float, color: Color, look: int = FxSigilLook.DISC) -> FxHandle:
	_depth += 1
	var mark: FxHandle = _sigils_().spawn(follow, kind, radius, keep, color, look)
	_depth -= 1
	if mark.age == 0.0:
		_play(FxSound.AURA, follow.position, 0.6)
	return mark


## See [method Fx.lightning].
func lightning(segments: Array, life: float, tendrils: int = 0, thickness: float = 1.0) -> FxHandle:
	if segments.size() > 0:
		_play(FxSound.LIGHTNING_HIT, segments[-1][1], clampf(0.6 + 0.4 * thickness, 0.6, 1.1))
	_depth += 1
	var made: FxHandle = _lines_().spawn(segments, life, tendrils, thickness)
	_depth -= 1
	return made


## See [method Fx.blade_vortex].
func blade_vortex(follow: Node3D, blades: int, radius: float, keep: float, look: int = FxVortexLook.STEEL) -> FxHandle:
	_depth += 1
	var vortex: FxHandle = _vortices_().spawn(follow, blades, radius, keep, look)
	_depth -= 1
	if vortex.age == 0.0:
		_play(FxSound.WHIRL, follow.position, 0.8)
	return vortex


## See [method Fx.beam].
func beam(at: Vector3, radius: float, life: float, color: Color) -> FxHandle:
	_play(FxSound.BEAM, at, FxSounds.size(radius * 2.0))
	_depth += 1
	var made: FxHandle = _beams_().spawn(at, radius, life, color)
	_depth -= 1
	return made


## See [method Fx.storm_orb].
func storm_orb(centre: Vector3, radius: float, life: float) -> FxOrb:
	_play(FxSound.LIGHTNING_CAST, centre, FxSounds.size(radius))
	_depth += 1
	var made: FxOrb = _storms_().storm_orb(centre, radius, life)
	_depth -= 1
	return made


## See [method Fx.frost_bomb].
func frost_bomb(centre: Vector3, radius: float, fuse: float) -> FxHandle:
	_depth += 1
	var bomb: FxHandle = _storms_().frost_bomb(centre, radius, fuse)
	_depth -= 1
	_play(FxSound.FROST_CAST, centre, 0.8)
	# It bursts as the fuse runs out: sound just before, while it is still there to be defused.
	_play(FxSound.GLASS, centre, FxSounds.size(radius), maxf(fuse - 0.02, 0.0), bomb)
	return bomb


## See [method Fx.nova].
func nova(centre: Vector3, radius: float) -> FxHandle:
	_play(FxSound.LIGHTNING_CAST, centre, FxSounds.size(radius))
	_depth += 1
	var made: FxHandle = _storms_().nova(centre, radius)
	_depth -= 1
	return made


## See [method Fx.divine_ire].
func divine_ire(caster: Vector3, direction: Vector3, length: float, width: float) -> FxIreCast:
	_depth += 1
	var ire: FxIreCast = _ires_().spawn(caster, direction, length, width)
	_depth -= 1
	_play(FxSound.HOLY_CAST, caster)
	_play(FxSound.BEAM, caster, 1.0, FxTiming.IRE_WINDUP - 0.02, ire.handle)
	return ire


## See [method Fx.slam].
func slam(centre: Vector3, radius: float, look: int) -> void:
	_play(FxSound.SLAM, centre, FxSounds.size(radius))
	if look == FxSpike.ICE:
		_play(FxSound.FROST_HIT, centre, FxSounds.size(radius))
	_depth += 1
	_slams_().slam(centre, radius, look)
	_depth -= 1


## See [method Fx.spike_ring].
func spike_ring(centre: Vector3, radius: float, look: int) -> void:
	_play(FxSound.FROST_HIT if look == FxSpike.ICE else FxSound.RUMBLE, centre, FxSounds.size(radius))
	_depth += 1
	_slams_().spike_ring(centre, radius, look)
	_depth -= 1


## See [method Fx.spike].
func spike(at: Vector3, lean: Vector3, height: float, look: int, delay: float = 0.0) -> FxHandle:
	_depth += 1
	var made: FxHandle = _slams_().jut(at, lean, height, delay, look)
	_depth -= 1
	_play(FxSound.FROST_HIT if look == FxSpike.ICE else FxSound.RUMBLE, at, clampf(height / 2.0, 0.4, 1.0), delay, made)
	return made


## See [method Fx.rupture].
func rupture(from: Vector3, direction: Vector3, length: float, width: float) -> FxHandle:
	_play(FxSound.RUMBLE, from, FxSounds.size(length / 2.0))
	_depth += 1
	var made: FxHandle = _slams_().rupture(from, direction, length, width)
	_depth -= 1
	return made


## See [method Fx.shield_ring].
func shield_ring(centre: Vector3, count: int, radius: float) -> FxHandle:
	_play(FxSound.PLATE, centre, FxSounds.size(radius))
	_depth += 1
	var made: FxHandle = _slams_().shield_ring(centre, count, radius)
	_depth -= 1
	return made


## See [method Fx.smite].
func smite(look: int, centre: Vector3, facing: Vector3, radius: float) -> FxHandle:
	_depth += 1
	var made: FxHandle = _slams_().smite(look, centre, facing, radius)
	_depth -= 1
	_play(FxSound.WHIRL, centre, 0.8)
	_play(FxSound.SLAM, centre, FxSounds.size(radius), FxTiming.SMITE_FALL, made)
	if look == FxSmite.HAMMER:
		_play(FxSound.LIGHTNING_HIT, centre, FxSounds.size(radius), FxTiming.SMITE_FALL, made)
	return made


## See [method Fx.ram].
func ram(look: int, at: Callable, direction: Vector3, life: float, size: float = 1.0) -> FxHandle:
	var where: Variant = at.call()
	_play(FxSound.RUMBLE if look == FxRam.STONE else FxSound.DODGE, where if where is Vector3 else Vector3.ZERO, size)
	_depth += 1
	var made: FxHandle = _rams_().spawn(look, at, direction, life, size)
	_depth -= 1
	return made


## See [method Fx.meteor].
func meteor(at: Vector3, radius: float) -> FxHandle:
	_depth += 1
	var made: FxHandle = _casts_().spawn_meteor(at, radius)
	_depth -= 1
	_play(FxSound.FIRE_CAST, at, 0.8)
	_play(FxSound.BOOM, at, FxSounds.size(radius) * 1.1, FxTiming.METEOR_FALL, made)
	return made


## See [method Fx.bladefall].
func bladefall(at: Vector3, radius: float, color: Color) -> FxHandle:
	_depth += 1
	var fall: FxHandle = _bladefalls_().spawn(at, radius, color)
	_depth -= 1
	_play(FxSound.SWING, at, 0.8)
	# The swords land over a spread: a few strikes stand for the volley.
	for i in 4:
		_play(FxSound.CHOP, at, 0.8, FxTiming.BLADEFALL_DROP + FxTiming.BLADEFALL_SPREAD * i / 3.0, fall)
	return fall


## See [method Fx.skill].
func skill(kind: int, at: Vector3, facing: Vector3, radius: float, follow: Node3D = null) -> FxHandle:
	_depth += 1
	var cast: FxHandle = _skills_().spawn(kind, at, facing, radius, follow)
	_depth -= 1
	var sounds: Array = FxSounds.of(kind)
	var volume := FxSounds.size(radius)
	_play(sounds[0], at, volume)
	_play(sounds[1], at, volume, FxTiming.skill_hit(kind), cast)
	return cast


## See [method Fx.heal].
func heal(target: Node3D, color: Color, size: float = 1.0) -> FxHandle:
	_play(FxSound.HEAL, target.position, size)
	_depth += 1
	var made: FxHandle = _casts_().spawn_heal(target, target.position, color, size)
	_depth -= 1
	return made


## See [method Fx.barrier].
func barrier(target: Node3D, radius: float, life: float, color: Color) -> FxBarrier:
	_play(FxSound.AURA, target.position, 0.8)
	_depth += 1
	var made: FxBarrier = _casts_().spawn_barrier(target, target.position, radius, life, color)
	_depth -= 1
	return made


## See [method Fx.shrine].
func shrine(at: Vector3, kind: int, color: Color, size: float = 1.0) -> FxShrine:
	_depth += 1
	var made: FxShrine = _shrines_().spawn(at, kind, color, size)
	_depth -= 1
	return made


## See [method Fx.shot].
func shot(look: int) -> FxShot:
	var asked := _depth == 0
	_depth += 1
	var made: FxShot = _shots_().spawn(look)
	_depth -= 1
	# Where it leaves from is known only once the game places it: it sounds then.
	if asked:
		made.launch(FxSounds.launch(look))
	return made


## See [method Fx.sound].
func sound(kind: int, at: Vector3, volume: float = 1.0, delay: float = 0.0) -> void:
	_audio_().play(kind, at, volume, delay)


## An effect's sound (an [FxSound], or null for none), if the game asked for the effect; one for
## later is dropped if [param while_alive] ends first.
func _play(kind: Variant, at: Vector3, volume: float = 1.0, delay: float = 0.0, while_alive: FxHandle = null) -> void:
	if kind != null and _depth == 0:
		_audio_().play(kind, at, volume, delay, while_alive)


## A sound an effect makes when the game acts on it later (a barrier struck, a shrine taken, a shot first placed).
func later(kind: int, at: Vector3, volume: float = 1.0, delay: float = 0.0) -> void:
	_audio_().play(kind, at, volume, delay)


## The world an effect's node is drawn under (its sounds go on that world's clock), or null once it has gone.
static func of(node: Node) -> FxWorld:
	if node == null or not is_instance_valid(node):
		return null
	return node.get_parent() as FxWorld


## The fx shaders take display colours and decode them themselves.
static func rgb(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)
