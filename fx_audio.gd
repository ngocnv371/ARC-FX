class_name FxAudio
extends RefCounted
## Plays the sounds, from a few pooled 3D voices under the world, on the world's clock: a sound
## for later waits for its moment and, if tied to an effect, is dropped should that end first.

const VOICES := 24
## The same sound starting again within this long is one sound (a chain of arcs, a crowd of blasts).
const MERGE := 0.045
const JITTER := 0.06

var parent: Node3D

var _voices: Array[AudioStreamPlayer3D] = []
## Each entry is [at, sound, where, volume, while_alive (FxHandle or null)].
var _later: Array = []
## Sound → Array[AudioStream].
var _takes := {}
## Sound → [at, take].
var _last := {}
var _clock := 0.0


func _init(parent: Node3D) -> void:
	self.parent = parent


func play(sound: int, at: Vector3, volume := 1.0, delay := 0.0, while_alive: FxHandle = null) -> void:
	if not FxSounds.on:
		return
	if delay > 0.0:
		_later.append([_clock + delay, sound, at, volume, while_alive])
	elif while_alive == null or while_alive.alive:
		start(sound, at, volume)


func tick(dt: float) -> void:
	_clock += dt
	for i in range(_later.size() - 1, -1, -1):
		var entry: Array = _later[i]
		var when: float = entry[0]
		var sound: int = entry[1]
		var at: Vector3 = entry[2]
		var volume: float = entry[3]
		var while_alive: FxHandle = entry[4]
		if when > _clock:
			continue
		_later.remove_at(i)
		if FxSounds.on and (while_alive == null or while_alive.alive):
			start(sound, at, volume)


func start(sound: int, at: Vector3, volume: float) -> void:
	var streams: Array = takes(sound)
	if streams.size() == 0:
		return
	var take := randi_range(0, streams.size() - 1)
	if _last.has(sound):
		var last: Array = _last[sound]
		if _clock - last[0] < MERGE:
			return
		if take == last[1] and streams.size() > 1:
			take = (take + 1) % streams.size()
	_last[sound] = [_clock, take]

	var player := voice()
	player.stream = streams[take]
	player.position = at
	player.bus = FxSounds.bus
	player.volume_db = FxSounds.volume_db + linear_to_db(maxf(volume * FxSounds.file(sound)[3], 1e-4))
	player.pitch_scale = 1.0 + randf_range(-JITTER, JITTER)
	player.play()


## A free voice, or the one furthest through its sound.
func voice() -> AudioStreamPlayer3D:
	var oldest: AudioStreamPlayer3D = null
	for player in _voices:
		if not player.playing:
			return player
		if oldest == null or player.get_playback_position() > oldest.get_playback_position():
			oldest = player
	if _voices.size() >= VOICES and oldest != null:
		return oldest
	# Heard over the whole battlefield from a camera high above it: a gentle fall-off, no
	# muffling with distance, and only a little panning.
	var made := AudioStreamPlayer3D.new()
	made.unit_size = 24.0
	made.max_db = 3.0
	made.attenuation_filter_db = 0.0
	made.panning_strength = 0.5
	parent.add_child(made)
	_voices.append(made)
	return made


func takes(sound: int) -> Array:
	if _takes.has(sound):
		return _takes[sound]
	var entry := FxSounds.file(sound)
	var file_name: String = entry[0]
	var count: int = entry[1]
	var ext: String = entry[2]
	var paths: Array[String] = []
	if count == 1:
		paths.append("%s%s.%s" % [FxSounds.ROOT, file_name, ext])
	else:
		for i in range(1, count + 1):
			paths.append("%s%s_%d.%s" % [FxSounds.ROOT, file_name, i, ext])
	var streams: Array[AudioStream] = []
	for path in paths:
		if not ResourceLoader.exists(path):
			continue
		var stream := load(path) as AudioStream
		if stream != null:
			streams.append(stream)
	if streams.size() == 0:
		push_warning("ARC FX: no sound for %s under %s" % [FxSound.name_of(sound), FxSounds.ROOT])
	_takes[sound] = streams
	return streams
