class_name Gallery
extends Node3D
## ARC FX Gallery: every effect in the library on a plain floor, under the camera the ARC games
## use, replaying every few seconds, with the call that makes it written underneath. Up and
## Down (or the list) pick one, Space plays it again, V switches between the game camera and a
## close look, F the floor, - and + slow it down or speed it back up, P pauses, M mutes, Esc quits.
## The box over the list (/ or Ctrl+F to type in it) narrows the list to entries matching every
## word typed, in their name, group, tags ([member GalleryMeta.META], and their [member GalleryMeta.SYNONYMS])
## or description, best matches first; [code]#word[/code] must be a tag and [code]-word[/code] leaves out what
## matches it. Enter or Esc leaves it. Under it, [constant PRESETS] put common filters a click
## away. The selected entry's card along the bottom shows its name, description, tags (click one
## to filter by it) and call. Dragging on the stage turns the camera round what it looks at, the
## wheel moves it in and out, and a double click (or V) puts it back.
## Options: [code]--effect=name[/code] starts on one; [code]--filter=words[/code] starts with the list narrowed; [code]--view=close[/code]; [code]--orbit=yaw,pitch[/code] (degrees) starts with the camera turned; [code]--speed=0.25[/code];
## [code]--shot=dir[/code] plays each in turn and saves dir/name.png as it peaks, then quits
## ([code]--only=a,b[/code] limits that to a few).


## One effect in the list. [param badge] shows beside its name (a skill's theme);
## [member tags] and [member look] come from [GalleryMeta], the badge among the tags.
class Entry extends RefCounted:
	var group: String
	var name: String
	var code: String
	var every: float
	var peak: float
	var play: Callable
	var badge: String
	var tags := PackedStringArray()
	var look := ""

	func _init(group: String, name: String, code: String, every: float, peak: float, play: Callable, badge := "") -> void:
		self.group = group
		self.name = name
		self.code = code
		self.every = every
		self.peak = peak
		self.play = play
		self.badge = badge

	## A copy with these tags and description (C# [code]with { Tags, Look }[/code]).
	func with_meta(tags: PackedStringArray, look: String) -> Entry:
		var copy := Entry.new(group, name, code, every, peak, play, badge)
		copy.tags = tags
		copy.look = look
		return copy


const VIEWS := [
	# As in a run: 55 degrees down, a little closer than the games' follow camera.
	["Game camera", Vector3(0.0, 16.0 * 0.819, 16.0 * 0.574), Vector3(0.0, 0.5, 0.0)],
	["Close look", Vector3(0.0, 4.5, 8.0), Vector3(0.0, 1.0, 0.0)],
]
const FLOORS := [["Meadow", Color(0.32, 0.42, 0.3)], ["Scorched", Color(0.12, 0.08, 0.06)], ["Snow", Color(0.78, 0.82, 0.86)]]

# Slow motion for fast things (arrows cross the stage in a fraction of a second). It sets
# Engine.time_scale, which scales process delta and shader TIME alike, so the effects, the
# replay clock and their flicker all slow together.
const SPEEDS: Array[float] = [1.0, 0.5, 0.25, 0.1, 0.05]

var _camera := Camera3D.new()
var _floor := MeshInstance3D.new()
var _floor_material := StandardMaterial3D.new()
var _caster := Node3D.new()
var _runners: Array[Callable] = []
var _list := ItemList.new()
var _filter := LineEdit.new()
# The entries the list shows, in order: indices into _entries.
var _shown: Array[int] = []
var _count := Label.new()
var _title := Label.new()
var _look := Label.new()
var _tags := HFlowContainer.new()
var _preset_chips: Array = []
var _code := Label.new()
var _hint := Label.new()
var _world: FxWorld = null
var _puffs: FxPuffs = null
var _entries: Array[Entry] = []
var _selected: int = 0
var _view: int = 0
# How far the camera has been dragged round from the view it started on: turned about the
# upright, tipped up or down, and moved in or out.
var _orbit_yaw := 0.0
var _orbit_pitch := 0.0
var _orbit_zoom := 1.0
var _orbiting := false
var _floor_index: int = 0
var _speed: int = 0
var _paused := false
var _clock := 0.0
var _options: Dictionary = {}


func _init() -> void:
	# The C# field initialisers.
	_camera.fov = 34.0
	_camera.near = 0.1
	_camera.far = 300.0
	var plane := PlaneMesh.new()
	plane.size = Vector2(300.0, 300.0)
	_floor.mesh = plane
	_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_floor_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_caster.name = "Caster"
	_filter.placeholder_text = "Filter: skill, fire, slash..."
	_filter.clear_button_enabled = true


func _ready() -> void:
	_options = parse_options()
	_entries = with_meta(build_entries())
	add_child(_camera)
	_floor.material_override = _floor_material
	add_child(_floor)
	# Whoever casts: a plain grey capsule, so auras, beams and rams have something to come from.
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.3
	capsule.height = 1.6
	body.mesh = capsule
	body.position = Vector3.UP * 0.8
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.55, 0.55, 0.6)
	skin.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	body.material_override = skin
	_caster.add_child(body)
	add_child(_caster)
	new_world()
	build_ui()

	_view = 1 if _options.get("view") == "close" else 0
	# --orbit=yaw[,pitch] in degrees starts with the camera already turned (for a bake from another side).
	if _options.has("orbit"):
		var turns: Array[float] = []
		for v: String in (_options["orbit"] as String).split(","):
			turns.append(deg_to_rad(v.to_float()) if v.is_valid_float() else 0.0)
		_orbit_yaw = turns[0] if turns.size() > 0 else 0.0
		_orbit_pitch = turns[1] if turns.size() > 1 else 0.0
	apply_view()
	apply_floor()
	if _options.has("speed") and (_options["speed"] as String).is_valid_float():
		var wanted := (_options["speed"] as String).to_float()
		# The nearest step at or below what was asked for.
		_speed = -1
		for i in SPEEDS.size():
			if SPEEDS[i] <= wanted + 0.001:
				_speed = i
				break
		if _speed < 0:
			_speed = SPEEDS.size() - 1
	# A bake times its pictures by the effects' own clock, so it always runs at full speed.
	if not _options.has("shot"):
		apply_speed()
	if _options.has("effect"):
		var start := (_options["effect"] as String).to_lower()
		var found := -1
		for i in _entries.size():
			if name_of(_entries[i]).to_lower() == start:
				found = i
				break
		_selected = maxi(0, found)
	if _options.has("filter"):
		_filter.text = (_options["filter"] as String).replace(",", " ")
		apply_filter()
		if _shown.size() > 0 and not _shown.has(_selected):
			_selected = _shown[0]
	if _options.has("shot"):
		# Pictures need no sound, and a bake runs while you work on something else.
		FxSounds.on = false
		bake(_options["shot"])
	else:
		select(_selected)


func _process(delta: float) -> void:
	var dt := delta
	_puffs.tick(dt)
	for i in range(_runners.size() - 1, -1, -1):
		if not _runners[i].call(dt):
			_runners.remove_at(i)
	if _options.has("shot"):
		return
	_clock += dt
	if _clock >= _entries[_selected].every:
		play()


func _unhandled_input(e: InputEvent) -> void:
	# Drag on the stage to turn the camera round what it looks at; the wheel moves it in and
	# out; a double click (or V) puts it back. Clicks on the list and the card never get here.
	if e is InputEventMouseButton:
		var button := e as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT or button.button_index == MOUSE_BUTTON_RIGHT:
			_orbiting = button.pressed
			if button.pressed and button.double_click:
				reset_orbit()
		elif button.pressed and (button.button_index == MOUSE_BUTTON_WHEEL_UP or button.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			_orbit_zoom = clampf(_orbit_zoom * (0.9 if button.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1), 0.25, 3.0)
			apply_view()
		return
	if e is InputEventMouseMotion:
		var motion := e as InputEventMouseMotion
		if _orbiting:
			_orbit_yaw -= motion.relative.x * 0.008
			_orbit_pitch += motion.relative.y * 0.006
			apply_view()
		return
	var key := e as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var code := key.keycode
	if code == KEY_ESCAPE:
		get_tree().quit()
	elif code == KEY_SLASH or (code == KEY_F and key.ctrl_pressed):
		_filter.grab_focus()
		_filter.select_all()
		get_viewport().set_input_as_handled()
	elif code == KEY_DOWN:
		step(1)
	elif code == KEY_UP:
		step(-1)
	elif code == KEY_SPACE:
		play()
	elif code == KEY_V:
		_view = (_view + 1) % VIEWS.size()
		reset_orbit()
	elif code == KEY_F:
		_floor_index = (_floor_index + 1) % FLOORS.size()
		apply_floor()
	elif code == KEY_MINUS or code == KEY_KP_SUBTRACT or code == KEY_BRACKETLEFT:
		_speed = mini(_speed + 1, SPEEDS.size() - 1)
		apply_speed()
	elif code == KEY_EQUAL or code == KEY_PLUS or code == KEY_KP_ADD or code == KEY_BRACKETRIGHT:
		_speed = maxi(_speed - 1, 0)
		apply_speed()
	elif code == KEY_P:
		_paused = not _paused
		apply_speed()
	elif code == KEY_M:
		FxSounds.on = not FxSounds.on
		update_hint()


## Moves to the next (or previous) entry the list shows, wrapping round.
func step(by: int) -> void:
	if _shown.size() == 0:
		return
	var at := _shown.find(_selected)
	if at < 0:
		at = 0 if by > 0 else _shown.size() - 1
	else:
		at = (at + by + _shown.size()) % _shown.size()
	select(_shown[at])


## Highlights entry [param index] in the list, if the filter lets it show.
func mark(index: int) -> void:
	var at := _shown.find(index)
	if at < 0:
		_list.deselect_all()
		return
	_list.select(at)
	_list.ensure_current_is_visible()


## Fills the list with the entries matching every word in the filter, best first (see
## [method score]); with no words, every entry in order.
func apply_filter() -> void:
	var wanted := _filter.text.to_lower().replace(",", " ").split(" ", false)
	_shown.clear()
	_list.clear()
	var ranked: Array = []
	for i in _entries.size():
		var points = score(_entries[i], wanted)
		if points != null:
			ranked.append([i, points])
	# Always by group, then name, whatever the filter: a match is in the same place in the list every time.
	ranked.sort_custom(func(a: Array, b: Array) -> bool:
		var ea: Entry = _entries[a[0]]
		var eb: Entry = _entries[b[0]]
		var ga := ea.group.to_upper()
		var gb := eb.group.to_upper()
		if ga != gb:
			return ga < gb
		var na := ea.name.to_upper()
		var nb := eb.name.to_upper()
		if na != nb:
			return na < nb
		return a[0] < b[0]
	)
	for r: Array in ranked:
		var i: int = r[0]
		var entry := _entries[i]
		_shown.append(i)
		_list.add_item("%s · %s" % [entry.group, entry.name] if entry.badge == "" else "%s · %s  (%s)" % [entry.group, entry.name, entry.badge])
		var hashed := PackedStringArray()
		for t in entry.tags:
			hashed.append("#" + t)
		_list.set_item_tooltip(_list.item_count - 1, "%s\n%s" % [entry.look, "  ".join(hashed)])
	_count.text = ("%d effects" % _entries.size()) if wanted.size() == 0 else ("%d of %d match" % [_shown.size(), _entries.size()])
	for pair: Array in _preset_chips:
		(pair[0] as Button).set_pressed_no_signal(wanted.has((pair[1] as String).to_lower()))
	mark(_selected)


## How well [param entry] matches the filter's [param wanted] words, or null if
## it doesn't: every plain word must turn up somewhere (its best place counts: the name, then
## the group, its tags, a synonym's tag, the description, the call), a [code]#word[/code] must be
## one of its tags or a synonym of one, and a [code]-word[/code] must turn up nowhere.
static func score(entry: Entry, wanted: PackedStringArray) -> Variant:
	var name_words := words(entry.name)
	var group_words := words(entry.group)
	var look_words := words(entry.look)
	var code := ("%s %s" % [name_of(entry), entry.code]).to_lower()
	var total := 0
	for raw: String in wanted:
		if raw.begins_with("-"):
			var unwanted := raw.substr(1)
			if unwanted.length() > 0 and _best(entry, name_words, group_words, look_words, code, unwanted) > 0:
				return null
			continue
		if raw.begins_with("#"):
			var tag := raw.substr(1)
			if tag.length() == 0:
				continue
			var hit := 0
			if _any_same(entry.tags, tag):
				hit = 50
			elif _any_alike(entry.tags, tag):
				hit = 40
			if hit == 0:
				return null
			total += hit
			continue
		var best := _best(entry, name_words, group_words, look_words, code, raw)
		if best == 0:
			return null
		total += best
	return total


## Where [param w] turns up best in an entry (C# [code]Score[/code]'s local [code]Best[/code]).
static func _best(entry: Entry, name_words: PackedStringArray, group_words: PackedStringArray, look_words: PackedStringArray, code: String, w: String) -> int:
	if _any_same(name_words, w):
		return 100
	if _any_begins(name_words, w):
		return 70
	if _any_same(group_words, w):
		return 60
	if _any_same(entry.tags, w):
		return 50
	if _any_alike(entry.tags, w):
		return 40
	if _any_begins(entry.tags, w) or _any_begins(group_words, w):
		return 30
	if _any_same(look_words, w):
		return 15
	if _any_begins(look_words, w):
		return 10
	return 5 if code.contains(w) else 0


static func _any_same(list: PackedStringArray, w: String) -> bool:
	for item in list:
		if same(item, w):
			return true
	return false


static func _any_alike(tags: PackedStringArray, w: String) -> bool:
	for t in tags:
		if alike(t, w):
			return true
	return false


static func _any_begins(list: PackedStringArray, w: String) -> bool:
	for item in list:
		if item.begins_with(w):
			return true
	return false


## Lower-case words in [param text].
static func words(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	var word := ""
	for c in text.to_lower():
		if _letter_or_digit(c):
			word += c
		elif word != "":
			out.append(word)
			word = ""
	if word != "":
		out.append(word)
	return out


## C#'s [code]char.IsLetterOrDigit[/code], near enough: ASCII letters and digits, and any other
## character that has a case.
static func _letter_or_digit(c: String) -> bool:
	if (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or (c >= "0" and c <= "9"):
		return true
	return c.unicode_at(0) > 127 and c.to_upper() != c.to_lower()


## The same word, give or take a plural (slash, slashes; spike, spikes).
static func same(a: String, b: String) -> bool:
	return a == b or singular(a) == singular(b)


static func singular(w: String) -> String:
	if w.ends_with("es") and w.length() > 4 and (w.ends_with("ses") or w.ends_with("xes") or w.ends_with("zes") or w.ends_with("ches") or w.ends_with("shes")):
		return w.substr(0, w.length() - 2)
	return w.substr(0, w.length() - 1) if w.ends_with("s") and not w.ends_with("ss") and w.length() > 3 else w


## Whether [param tag] is a synonym of [param word] (see [member GalleryMeta.SYNONYMS]).
static func alike(tag: String, word: String) -> bool:
	for synonyms: Array in GalleryMeta.SYNONYMS:
		var has_tag := false
		for s: String in synonyms:
			if same(s, tag):
				has_tag = true
				break
		if not has_tag:
			continue
		for s: String in synonyms:
			if same(s, word):
				return true
	return false


## The entries with their tags and description from [member GalleryMeta.META], the badge (a skill's
## theme) among the tags. Warns about any entry without meta, and any meta with no entry.
static func with_meta(entries: Array[Entry]) -> Array[Entry]:
	var names := {}
	for e in entries:
		names[name_of(e)] = true
	var missing := PackedStringArray()
	for n: String in names:
		if not GalleryMeta.META.has(n):
			missing.append(n)
	if missing.size() > 0:
		push_warning("Gallery: no tags or description (GalleryMeta.META) for %s" % ", ".join(missing))
	var stale := PackedStringArray()
	for k: String in GalleryMeta.META:
		if not names.has(k):
			stale.append(k)
	if stale.size() > 0:
		push_warning("Gallery: GalleryMeta.META for entries that aren't there: %s" % ", ".join(stale))
	var out: Array[Entry] = []
	for e in entries:
		var meta: Array = GalleryMeta.META.get(name_of(e), ["", ""])
		var tags := PackedStringArray()
		for t in ("%s %s" % [e.badge, meta[0]]).split(" ", false):
			if not tags.has(t):
				tags.append(t)
		out.append(e.with_meta(tags, meta[1]))
	return out


func select(index: int) -> void:
	_selected = index
	mark(index)
	describe(_entries[index])
	play()


## Writes an entry's description, tags and call under the picture.
func describe(entry: Entry) -> void:
	_title.text = "%s · %s" % [entry.group, entry.name] if entry.badge == "" else "%s · %s  (%s)" % [entry.group, entry.name, entry.badge]
	_look.text = entry.look
	for old in _tags.get_children():
		_tags.remove_child(old)
		old.queue_free()
	for tag in entry.tags:
		var button := chip("#" + tag, func() -> void: toggle("#" + tag, []))
		button.flat = true
		button.add_theme_color_override("font_color", Color(0.55, 0.8, 1.0))
		button.tooltip_text = "Filter by #%s" % tag
		_tags.add_child(button)
	_code.text = entry.code


## Clears the stage and plays the selected effect from the start.
func play() -> void:
	_clock = 0.0
	new_world()
	_entries[_selected].play.call(self)


## A fresh FxWorld (and puffs), so nothing from the last effect lingers.
func new_world() -> void:
	_runners.clear()
	if _world != null:
		remove_child(_world)
		_world.queue_free()
		remove_child(_puffs)
		_puffs.queue_free()
	_world = FxWorld.new()
	_world.name = "Fx"
	add_child(_world)
	_puffs = FxPuffs.new()
	_puffs.name = "Puffs"
	add_child(_puffs)
	_caster.position = Vector3.ZERO


func apply_view() -> void:
	var eye: Vector3 = VIEWS[_view][1]
	var target: Vector3 = VIEWS[_view][2]
	# The view's own eye, swung round its target by however far it has been dragged. It
	# stops short of straight down and of the floor.
	var arm := eye - target
	var reach := arm.length()
	var pitch := asin(arm.y / reach)
	_orbit_pitch = clampf(pitch + _orbit_pitch, deg_to_rad(4.0), deg_to_rad(88.0)) - pitch
	var yaw := atan2(arm.x, arm.z) + _orbit_yaw
	var tip := pitch + _orbit_pitch
	_camera.position = target + Vector3(sin(yaw) * cos(tip), sin(tip), cos(yaw) * cos(tip)) * reach * _orbit_zoom
	_camera.look_at(target, Vector3.UP)
	update_hint()


func reset_orbit() -> void:
	_orbit_yaw = 0.0
	_orbit_pitch = 0.0
	_orbit_zoom = 1.0
	apply_view()


func apply_floor() -> void:
	_floor_material.albedo_color = FLOORS[_floor_index][1]
	update_hint()


func apply_speed() -> void:
	Engine.time_scale = 0.0 if _paused else SPEEDS[_speed]
	update_hint()


func update_hint() -> void:
	_hint.text = ("↑↓ effect   / filter   Space replay   V view: %s   F floor: %s   " % [VIEWS[_view][0], FLOORS[_floor_index][0]]) + \
		("−/+ speed: %s×%s   P pause   M sound: %s   drag turn   wheel zoom   Esc quit" % [String.num(SPEEDS[_speed], 2).trim_suffix(".0"), " (paused)" if _paused else "", "on" if FxSounds.on else "off"])


func build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 16.0)
	panel.custom_minimum_size = Vector2(280.0, 0.0)
	panel.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	panel.offset_left = 16.0
	panel.offset_top = 16.0
	panel.offset_bottom = -16.0
	panel.offset_right = 296.0
	ui.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	column.add_child(_filter)
	_filter.tooltip_text = "Every word must match: name, group, tags (and their synonyms) or description. #tag: a tag only. -word: leave out."
	for row in PRESETS.size():
		column.add_child(preset_row(row))
	_count.add_theme_color_override("font_color", Color(0.65, 0.65, 0.7))
	_count.add_theme_font_size_override("font_size", 13)
	column.add_child(_count)
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.item_selected.connect(func(at: int) -> void: select(_shown[at]))
	column.add_child(_list)
	_filter.text_changed.connect(func(_text: String) -> void: filter_changed())
	# Enter or Esc hands the keys back to the gallery (Up and Down, Space, V...).
	_filter.text_submitted.connect(func(_text: String) -> void: _filter.release_focus())
	_filter.gui_input.connect(func(e: InputEvent) -> void:
		var key := e as InputEventKey
		if key == null or not key.pressed:
			return
		if key.keycode == KEY_ESCAPE:
			_filter.release_focus()
			_filter.accept_event()
		elif key.keycode == KEY_DOWN or key.keycode == KEY_UP:
			step(1 if key.keycode == KEY_DOWN else -1)
			_filter.accept_event()
	)
	apply_filter()

	# The selected effect's card, right of the list along the bottom, growing up to fit: its
	# name, what it looks like, its tags (click one to filter by it), its call, then the keys.
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.1, 0.86)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	card.add_theme_stylebox_override("panel", style)
	card.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	card.offset_left = 312.0
	card.offset_right = -16.0
	card.offset_top = -16.0
	card.offset_bottom = -16.0
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ui.add_child(card)
	var bottom := VBoxContainer.new()
	bottom.add_theme_constant_override("separation", 6)
	card.add_child(bottom)
	_title.add_theme_font_size_override("font_size", 22)
	_title.add_theme_color_override("font_color", Color.WHITE)
	bottom.add_child(_title)
	_look.add_theme_font_size_override("font_size", 17)
	_look.add_theme_color_override("font_color", Color(0.86, 0.88, 0.93))
	_look.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom.add_child(_look)
	_tags.add_theme_constant_override("h_separation", 4)
	_tags.add_theme_constant_override("v_separation", 4)
	bottom.add_child(_tags)
	_code.add_theme_font_size_override("font_size", 18)
	_code.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
	_code.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom.add_child(_code)
	_hint.add_theme_font_size_override("font_size", 13)
	_hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.66))
	bottom.add_child(_hint)
	update_hint()


## The premade filters over the list, a row each ([code][row, [[label, words], ...]][/code]): one
## click puts its words in the filter box, replacing any other from the same row (so an element
## and a kind combine, two elements don't); clicking a lit one takes it out again. Typing the same
## words lights them too.
const PRESETS := [
	["Element", [["Fire", "#fire"], ["Frost", "#frost"], ["Lightning", "#lightning"], ["Poison", "#poison"],
		["Holy", "#holy"], ["Arcane", "#arcane"], ["Shadow", "#shadow"], ["Physical", "#physical"]]],
	["Kind", [["Melee", "#melee"], ["Projectile", "#projectile"], ["Area", "#aoe"], ["Ground", "#ground"],
		["From the sky", "#sky"], ["Buff", "#buff"], ["Defense", "#defense"], ["Movement", "#movement"], ["Summon", "#summon"]]],
	["Source", [["Skills", "skill"], ["Case study", "#study"], ["Not skills", "-skill"], ["Shrines", "#shrine"], ["Sigils", "#sigil"], ["New", "#new"]]],
]


func preset_row(row: int) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 3)
	flow.add_theme_constant_override("v_separation", 3)
	var chips: Array = PRESETS[row][1]
	var rivals: Array = chips.map(func(c: Array) -> String: return c[1])
	for pair: Array in chips:
		var label: String = pair[0]
		var chip_words: String = pair[1]
		var button := chip(label, func() -> void: toggle(chip_words, rivals))
		button.toggle_mode = true
		# Lit while its words are in the filter.
		var lit := StyleBoxFlat.new()
		lit.bg_color = Color(0.95, 0.75, 0.35)
		lit.corner_radius_top_left = 3
		lit.corner_radius_top_right = 3
		lit.corner_radius_bottom_left = 3
		lit.corner_radius_bottom_right = 3
		lit.content_margin_left = 4.0
		lit.content_margin_right = 4.0
		lit.content_margin_top = 2.0
		lit.content_margin_bottom = 2.0
		button.add_theme_stylebox_override("pressed", lit)
		button.add_theme_stylebox_override("hover_pressed", lit)
		button.add_theme_color_override("font_pressed_color", Color(0.1, 0.08, 0.05))
		button.add_theme_color_override("font_hover_pressed_color", Color(0.1, 0.08, 0.05))
		button.tooltip_text = "%s: %s" % [PRESETS[row][0], chip_words]
		_preset_chips.append([button, chip_words])
		flow.add_child(button)
	return flow


## A small button that never takes the keys (Space, Up and Down stay the gallery's).
static func chip(text: String, pressed: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 13)
	button.pressed.connect(pressed)
	return button


## Puts [param wanted] in the filter, taking out any of [param rivals]; takes it out if it was already in.
func toggle(wanted: String, rivals: Array) -> void:
	var typed := _filter.text.replace(",", " ").split(" ", false)
	var had := false
	for t in typed:
		if t.to_lower() == wanted.to_lower():
			had = true
			break
	var others := {}
	for r: String in rivals:
		others[r.to_lower()] = true
	others[wanted.to_lower()] = true
	var kept := PackedStringArray()
	for t in typed:
		if not others.has(t.to_lower()):
			kept.append(t)
	if not had:
		kept.append(wanted)
	_filter.text = " ".join(kept)
	_filter.caret_column = _filter.text.length()
	filter_changed()


## Refilters the list, and shows its first match straight away unless what is playing still matches.
func filter_changed() -> void:
	apply_filter()
	if _shown.size() > 0 and not _shown.has(_selected):
		select(_shown[0])


## Plays every effect in turn (or the --only ones), saving dir/name.png as each peaks, then quits.
func bake(dir: String) -> void:
	var only = (_options["only"] as String).split(",") if _options.has("only") else null
	var cwd := OS.get_environment("GALLERY_CWD") if OS.has_environment("GALLERY_CWD") else "."
	var root := dir if dir.is_absolute_path() else cwd.path_join(dir)
	DirAccess.make_dir_recursive_absolute(root)
	# A few frames first, so the window has drawn once and the first picture isn't black.
	for i in 5:
		await get_tree().process_frame
	for i in _entries.size():
		var entry := _entries[i]
		if only != null:
			var listed := false
			for o: String in only:
				if o.to_lower() == name_of(entry).to_lower():
					listed = true
					break
			if not listed:
				continue
		_selected = i
		describe(entry)
		mark(i)
		# Once untimed first: the first frame that draws a new shader stalls while it compiles,
		# and a long frame would carry the effect past its peak before the picture is taken.
		play()
		for f in 3:
			await get_tree().process_frame
		play()
		var waited := 0.0
		while waited < entry.peak:
			await get_tree().process_frame
			waited += get_process_delta_time()
		# Read in process, as the games' --shot does: a minimised window never signals a drawn frame.
		get_viewport().get_texture().get_image().save_png(root.path_join(name_of(entry) + ".png"))
	get_tree().quit()


static func name_of(entry: Entry) -> String:
	return ("%s_%s" % [entry.group, entry.name]).to_lower().replace(" ", "_")


static func parse_options() -> Dictionary:
	var options := {}
	for arg: String in OS.get_cmdline_user_args():
		var text := arg.lstrip("-")
		var eq := text.find("=")
		options[text if eq < 0 else text.substr(0, eq)] = "" if eq < 0 else text.substr(eq + 1)
	return options


## Runs [param stride] every frame until it returns false.
func run(stride: Callable) -> void:
	_runners.append(stride)


## Runs [param stepper]'s [code]step(dt)[/code] every frame until it returns false (C# passed
## [code]new X(...).Step[/code]; a lambda holds the object, which a bare method Callable would not).
func run_step(stepper: RefCounted) -> void:
	run(func(dt: float) -> bool: return stepper.step(dt))


## A shot flying across the stage, placed every frame as a game would.
func fly(look: int, speed := 14.0, span := 16.0) -> void:
	var shot: FxShot = Fx.shot(look)
	# Right to left across the stage.
	var from := Vector3(span * 0.5, Fx.SHOT_HEIGHT, 1.5)
	var velocity := Vector3.LEFT * speed
	var state := {"age": 0.0}
	var life := span / speed
	run(func(dt: float) -> bool:
		state.age += dt
		var age: float = state.age
		if age >= life:
			shot.release()
			return false
		var grow := smoothstep(0.0, 1.0, clampf(minf(age / 0.3, (life - age) / 0.4), 0.0, 1.0)) if Fx.is_tornado(look) else 1.0
		shot.place(from + velocity * age, velocity, 1.0, grow)
		shot.strength(1.0 - age / life)
		return true
	)


## The C# enum name ([code]EYE_OF_THE_STORM[/code] → [code]EyeOfTheStorm[/code]), for names and
## file names that must match the C# gallery's.
static func pascal(constant: String) -> String:
	var out := ""
	for w in constant.split("_", false):
		out += w.substr(0, 1) + w.substr(1).to_lower()
	return out


func build_entries() -> Array[Entry]:
	var entries: Array[Entry] = []
	entries.append(Entry.new("Explosion", "Fire", "Fx.explosion(at, 3.0, FxElement.FIRE)", 2.5, 0.35, func(_g: Gallery) -> void: Fx.explosion(Vector3.ZERO, 3.0, FxElement.FIRE)))
	entries.append(Entry.new("Explosion", "Frost", "Fx.explosion(at, 3.0, FxElement.FROST)", 2.5, 0.35, func(_g: Gallery) -> void: Fx.explosion(Vector3.ZERO, 3.0, FxElement.FROST)))
	entries.append(Entry.new("Explosion", "Lightning", "Fx.explosion(at, 3.0, FxElement.LIGHTNING)", 2.0, 0.25, func(_g: Gallery) -> void: Fx.explosion(Vector3.ZERO, 3.0, FxElement.LIGHTNING)))
	entries.append(Entry.new("Explosion", "Holy dome", "Fx.explosion(at, 3.0, FxElement.HOLY)", 2.0, 0.15, func(_g: Gallery) -> void: Fx.explosion(Vector3.ZERO, 3.0, FxElement.HOLY)))
	entries.append(Entry.new("Explosion", "Poison dome", "Fx.explosion(at, 3.0, FxElement.POISON)", 2.0, 0.15, func(_g: Gallery) -> void: Fx.explosion(Vector3.ZERO, 3.0, FxElement.POISON)))

	entries.append(Entry.new("Ground", "Burning", "Fx.patch(at, 3.0, 3.0, FxElement.FIRE)", 3.5, 1.0, func(_g: Gallery) -> void: Fx.patch(Vector3.ZERO, 3.0, 3.0, FxElement.FIRE)))
	entries.append(Entry.new("Ground", "Poison pool", "Fx.patch(at, 3.0, 3.0, FxElement.POISON)", 3.5, 1.0, func(_g: Gallery) -> void: Fx.patch(Vector3.ZERO, 3.0, 3.0, FxElement.POISON)))
	entries.append(Entry.new("Ground", "Poison cloud", "Fx.patch(at, 3.0, 4.0, poison, FxGround.MIASMA)", 4.5, 1.5,
		func(_g: Gallery) -> void: Fx.patch(Vector3.ZERO, 3.0, 4.0, FxTheme.of(FxElement.POISON), FxGround.MIASMA)))
	entries.append(Entry.new("Ground", "Hoarfrost", "Fx.patch(at, 3.0, 3.0, FxElement.FROST)", 3.5, 1.0, func(_g: Gallery) -> void: Fx.patch(Vector3.ZERO, 3.0, 3.0, FxElement.FROST)))
	entries.append(Entry.new("Ground", "Glow", "Fx.patch(at, 3.0, 3.0, FxElement.HOLY)", 3.5, 1.0, func(_g: Gallery) -> void: Fx.patch(Vector3.ZERO, 3.0, 3.0, FxElement.HOLY)))
	entries.append(Entry.new("Ground", "Warning", "Fx.patch(at, 2.5, 1.2, red, FxGround.WARNING)", 2.0, 0.9,
		func(_g: Gallery) -> void: Fx.patch(Vector3.ZERO, 2.5, 1.2, Color(1.0, 0.25, 0.15), FxGround.WARNING)))
	entries.append(Entry.new("Ground", "Inferno aura", "Fx.aura(caster, 3.5, 1.0, gold, FxGround.INFERNO)  # renewed as it ticks", 4.0, 1.5,
		func(g: Gallery) -> void: g.run_step(Aura.new(g._caster, Color(1.0, 0.55, 0.15), FxGround.INFERNO, 3.5))))
	entries.append(Entry.new("Ground", "Frost aura", "Fx.aura(caster, 3.5, 1.0, FxElement.FROST)  # renewed as it ticks", 4.0, 1.5,
		func(g: Gallery) -> void: g.run_step(Aura.new(g._caster, FxTheme.of(FxElement.FROST), FxGround.FROST, 3.5))))

	for sigil in FxSigil.VALUES:
		entries.append(Entry.new("Sigil", pascal(FxSigil.name_of(sigil)),
			"Fx.sigil(caster, FxSigil.%s, 1.6, 1.0)  # renewed as the aura ticks" % FxSigil.name_of(sigil), 4.0, 1.5,
			func(g: Gallery) -> void: g.run_step(Sigil.new(g._caster, sigil))))
	entries.append(Entry.new("Sigil ring", "One", "Fx.sigil(caster, FxSigil.MIGHT, 1.4, 1.0, FxSigilLook.RING)", 4.5, 1.5,
		func(g: Gallery) -> void: g.run_step(Stack.new(g._caster, [FxSigil.MIGHT]))))
	entries.append(Entry.new("Sigil ring", "Two", "Fx.sigil(caster, FxSigil.FIRE, 1.4, 1.0, FxSigilLook.RING);  Fx.sigil(caster, FxSigil.LIFE, ...)", 4.5, 1.5,
		func(g: Gallery) -> void: g.run_step(Stack.new(g._caster, [FxSigil.FIRE, FxSigil.LIFE]))))
	entries.append(Entry.new("Sigil ring", "Three", "# lightning, guard and haste, arriving one after another: they share one ring", 4.5, 1.8,
		func(g: Gallery) -> void: g.run_step(Stack.new(g._caster, [FxSigil.LIGHTNING, FxSigil.GUARD, FxSigil.HASTE]))))
	entries.append(Entry.new("Sigil ring", "All ten", "# every sigil at once, each at its own angle round the one ring", 5.0, 2.4,
		func(g: Gallery) -> void: g.run_step(Stack.new(g._caster, FxSigil.VALUES))))

	entries.append(Entry.new("Line", "Lightning strike", "Fx.lightning([[at + Vector3.UP * 12.0, at]], 0.2, 12, 0.6)  # fine, like an arc", 1.0, 0.05,
		func(_g: Gallery) -> void: Fx.lightning([[Vector3.UP * 12.0, Vector3.ZERO]], 0.2, 12, 0.6)))
	entries.append(Entry.new("Line", "Lightning fence", "Fx.lightning([[a, b], [b, c], [c, a]], 2.0, 8, 0.6)  # fine, like an arc", 2.5, 0.5,
		func(_g: Gallery) -> void: Fx.lightning([[Vector3(-3.0, 0.0, 2.0), Vector3(3.0, 0.0, 2.0)], [Vector3(3.0, 0.0, 2.0), Vector3(0.0, 0.0, -3.0)], [Vector3(0.0, 0.0, -3.0), Vector3(-3.0, 0.0, 2.0)]], 2.0, 8, 0.6)))
	entries.append(Entry.new("Line", "Arc", "Fx.arc(from, to)  # one jump; a chain calls it once a jump, FxTiming.ARC_LEAP apart", 1.5, 0.17,
		func(g: Gallery) -> void: g.run_step(Chain.new([Vector3(0.0, 0.0, 4.0), Vector3(-2.5, 0.0, -1.0), Vector3(1.0, 0.0, -3.5), Vector3(3.5, 0.0, -0.5)], 0.0))))
	entries.append(Entry.new("Line", "Arc with blasts", "Fx.arc(from, to, 1.6)  # a lightning blast where each jump lands", 1.5, 0.2,
		func(g: Gallery) -> void: g.run_step(Chain.new([Vector3(0.0, 0.0, 4.0), Vector3(-2.5, 0.0, -1.0), Vector3(1.0, 0.0, -3.5), Vector3(3.5, 0.0, -0.5)], 1.6))))

	entries.append(Entry.new("Melee", "Blade vortex", "Fx.blade_vortex(caster, 6, 1.6, 1.0)  # renewed as it ticks", 4.0, 1.5,
		func(g: Gallery) -> void: g.run_step(Vortex.new(g._caster, 6, 6))))
	entries.append(Entry.new("Melee", "Blade vortex stacking", "Fx.blade_vortex(caster, stacks, 1.6, 1.0)  # a blade more each cast, up to Fx.BLADE_VORTEX_MAX", 5.0, 3.0,
		func(g: Gallery) -> void: g.run_step(Vortex.new(g._caster, 1, Fx.BLADE_VORTEX_MAX))))
	for look in FxVortexLook.VALUES:
		if look == FxVortexLook.STEEL:
			continue
		entries.append(Entry.new("Melee", "%s vortex" % pascal(FxVortexLook.name_of(look)),
			"Fx.blade_vortex(caster, 8, 1.6, 1.0, FxVortexLook.%s)" % FxVortexLook.name_of(look), 4.0, 1.5,
			func(g: Gallery) -> void: g.run_step(Vortex.new(g._caster, 8, 8, look))))

	entries.append(Entry.new("Sky", "Beam", "Fx.beam(at, 1.2, 2.0, gold)", 2.5, 0.5, func(_g: Gallery) -> void: Fx.beam(Vector3.ZERO, 1.2, 2.0, Color(1.0, 0.62, 0.25))))
	entries.append(Entry.new("Storm", "Storm orb", "var orb := Fx.storm_orb(at, 5.0, 4.0)  # strikes: Fx.lightning from orb.heart", 4.5, 1.2,
		func(g: Gallery) -> void: g.run_step(Orb.new(Fx.storm_orb(Vector3.ZERO, 5.0, 4.0)))))
	entries.append(Entry.new("Storm", "Frost bomb", "Fx.frost_bomb(at, 3.0, 1.5)", 3.0, 1.3, func(_g: Gallery) -> void: Fx.frost_bomb(Vector3.ZERO, 3.0, 1.5)))
	entries.append(Entry.new("Storm", "Nova", "Fx.nova(at, 6.0)", 1.5, 0.3, func(_g: Gallery) -> void: Fx.nova(Vector3.ZERO, 6.0)))
	var divine_ire := func(g: Gallery) -> void:
		var ire: FxIreCast = Fx.divine_ire(g._caster.position, Vector3.RIGHT, 14.0, 2.5)
		g.run(func(_dt: float) -> bool:
			ire.aim(g._caster.position, Vector3.RIGHT)
			return ire.alive
		)
	entries.append(Entry.new("Storm", "Divine Ire", "var ire := Fx.divine_ire(caster, aim, 14.0, 2.5)  # ire.aim(...) while it gathers", 2.0, 0.7, divine_ire))

	entries.append(Entry.new("Cast", "Meteor", "Fx.meteor(at, 3.0)  # lands after FxTiming.METEOR_FALL", 2.8, 0.7, func(_g: Gallery) -> void: Fx.meteor(Vector3.ZERO, 3.0)))
	var meteor_warned := func(_g: Gallery) -> void:
		Fx.meteor(Vector3.ZERO, 3.0)
		Fx.patch(Vector3.ZERO, 3.0, FxTiming.METEOR_FALL, Color(1.0, 0.25, 0.15), FxGround.WARNING)
	entries.append(Entry.new("Cast", "Meteor with warning", "Fx.meteor(at, 3.0);  Fx.patch(at, 3.0, FxTiming.METEOR_FALL, red, FxGround.WARNING)  # the game's own warning", 2.8, 0.7, meteor_warned))
	entries.append(Entry.new("Cast", "Bladefall", "Fx.bladefall(at, 4.0)  # blades land from FxTiming.BLADEFALL_DROP over FxTiming.BLADEFALL_SPREAD", 2.5, 0.6,
		func(_g: Gallery) -> void: Fx.bladefall(Vector3.ZERO, 4.0)))
	entries.append(Entry.new("Cast", "Heal", "Fx.heal(target, green)", 1.6, 0.45, func(g: Gallery) -> void: Fx.heal(g._caster, Color(0.55, 1.0, 0.6))))
	entries.append(Entry.new("Cast", "Barrier", "var barrier := Fx.barrier(target, 1.4, 3.0, spirit)  # barrier.hit(from), barrier.burst()", 3.2, 1.0,
		func(g: Gallery) -> void: g.run_step(Barrier.new(Fx.barrier(g._caster, 1.4, 3.0, FxTheme.of(FxElement.SPIRIT))))))

	for sigil in FxSigil.VALUES:
		entries.append(Entry.new("Shrine", pascal(FxSigil.name_of(sigil)),
			"var shrine := Fx.shrine(at, FxSigil.%s)  # shrine.take(hero, 4.0) when they reach it" % FxSigil.name_of(sigil), 4.5, 1.2,
			func(g: Gallery) -> void: g.run_step(Visit.new(g._caster, sigil))))
	entries.append(Entry.new("Shrine", "Taken", "shrine.take(hero, 4.0)  # its light reaches them FxTiming.SHRINE_REACH later: give the boon then", 4.5, 1.8,
		func(g: Gallery) -> void: g.run_step(Visit.new(g._caster, FxSigil.HASTE))))

	# Every skill, by theme (a stable sort, as C#'s OrderBy).
	var skills: Array[int] = []
	skills.assign(FxSkill.VALUES)
	skills.sort_custom(func(a: int, b: int) -> bool:
		var ta: int = FxSkillThemes.of(a)
		var tb: int = FxSkillThemes.of(b)
		return ta < tb if ta != tb else a < b
	)
	for skill in skills:
		entries.append(skill_entry(skill))

	entries.append(Entry.new("Earth", "Stone slam", "Fx.slam(at, 3.0, FxSpike.STONE)", 2.0, 0.2, func(_g: Gallery) -> void: Fx.slam(Vector3.ZERO, 3.0, FxSpike.STONE)))
	entries.append(Entry.new("Earth", "Ice slam", "Fx.slam(at, 3.0, FxSpike.ICE)", 2.0, 0.2, func(_g: Gallery) -> void: Fx.slam(Vector3.ZERO, 3.0, FxSpike.ICE)))
	entries.append(Entry.new("Earth", "Rupture", "Fx.rupture(from, forward, 12.0, 2.0)", 2.0, 0.45, func(_g: Gallery) -> void: Fx.rupture(Vector3(-6.0, 0.0, 0.0), Vector3.RIGHT, 12.0, 2.0)))
	entries.append(Entry.new("Earth", "Shield ring", "Fx.shield_ring(at, 6, 4.0)", 1.5, 0.25, func(_g: Gallery) -> void: Fx.shield_ring(Vector3.ZERO, 6, 4.0)))
	entries.append(Entry.new("Earth", "Fist", "Fx.smite(FxSmite.FIST, at, facing, 3.0)", 2.0, 0.3, func(_g: Gallery) -> void: Fx.smite(FxSmite.FIST, Vector3.ZERO, Vector3.FORWARD, 3.0)))
	entries.append(Entry.new("Earth", "Hammer", "Fx.smite(FxSmite.HAMMER, at, facing, 3.0)", 2.0, 0.28, func(_g: Gallery) -> void: Fx.smite(FxSmite.HAMMER, Vector3.ZERO, Vector3.FORWARD, 3.0)))
	entries.append(Entry.new("Earth", "Shield charge", "Fx.ram(FxRam.SHIELD, func(): return runner.position, way, 1.0)", 2.0, 0.5,
		func(g: Gallery) -> void: g.charge(FxRam.SHIELD)))
	entries.append(Entry.new("Earth", "Rolling stone", "Fx.ram(FxRam.STONE, func(): return runner.position, way, 1.0)", 2.0, 0.6,
		func(g: Gallery) -> void: g.charge(FxRam.STONE)))

	entries.append(Entry.new("Shot", "Arrow", "var shot := Fx.shot(FxShotLook.ARROW)  # shot.place(position, velocity) each frame", 1.5, 0.3, func(g: Gallery) -> void: g.fly(FxShotLook.ARROW, 26.0)))
	entries.append(Entry.new("Shot", "Fire arrow", "Fx.shot(FxShotLook.FIRE_ARROW)", 1.5, 0.3, func(g: Gallery) -> void: g.fly(FxShotLook.FIRE_ARROW, 26.0)))
	entries.append(Entry.new("Shot", "Ice arrow", "Fx.shot(FxShotLook.ICE_ARROW)", 1.5, 0.3, func(g: Gallery) -> void: g.fly(FxShotLook.ICE_ARROW, 26.0)))
	entries.append(Entry.new("Shot", "Lightning arrow", "Fx.shot(FxShotLook.LIGHTNING_ARROW)", 1.5, 0.3, func(g: Gallery) -> void: g.fly(FxShotLook.LIGHTNING_ARROW, 26.0)))
	entries.append(Entry.new("Shot", "Poison arrow", "Fx.shot(FxShotLook.POISON_ARROW)", 1.5, 0.3, func(g: Gallery) -> void: g.fly(FxShotLook.POISON_ARROW, 26.0)))
	entries.append(Entry.new("Shot", "Phantom arrow", "Fx.shot(FxShotLook.PHANTOM_ARROW)", 1.5, 0.3, func(g: Gallery) -> void: g.fly(FxShotLook.PHANTOM_ARROW, 26.0)))
	entries.append(Entry.new("Shot", "Fire bolt", "Fx.shot(FxShotLook.FIRE_BOLT)", 1.5, 0.55, func(g: Gallery) -> void: g.fly(FxShotLook.FIRE_BOLT, 18.0)))
	entries.append(Entry.new("Shot", "Fireball", "Fx.shot(FxShotLook.FIREBALL)", 1.8, 0.55, func(g: Gallery) -> void: g.fly(FxShotLook.FIREBALL, 15.0)))
	entries.append(Entry.new("Shot", "Ice spear", "Fx.shot(FxShotLook.ICE_SPEAR)", 1.5, 0.55, func(g: Gallery) -> void: g.fly(FxShotLook.ICE_SPEAR, 20.0)))
	entries.append(Entry.new("Shot", "Frostbolt", "Fx.shot(FxShotLook.FROSTBOLT)  # shot.strength(left) as it fades", 1.8, 0.55, func(g: Gallery) -> void: g.fly(FxShotLook.FROSTBOLT, 12.0)))
	entries.append(Entry.new("Shot", "Spark", "Fx.shot(FxShotLook.SPARK)", 1.8, 0.55, func(g: Gallery) -> void: g.fly(FxShotLook.SPARK, 12.0)))
	entries.append(Entry.new("Shot", "Cold wave", "Fx.shot(FxShotLook.COLD_WAVE)  # shot.strength(left) widens it", 1.8, 0.6, func(g: Gallery) -> void: g.fly(FxShotLook.COLD_WAVE, 12.0)))
	entries.append(Entry.new("Shot", "Steel wave", "Fx.shot(FxShotLook.STEEL_WAVE)", 1.8, 0.6, func(g: Gallery) -> void: g.fly(FxShotLook.STEEL_WAVE, 12.0)))
	entries.append(Entry.new("Shot", "Sky split", "Fx.shot(FxShotLook.SKY_SPLIT)", 1.2, 0.4, func(g: Gallery) -> void: g.fly(FxShotLook.SKY_SPLIT, 18.0)))
	entries.append(Entry.new("Shot", "Bone spear", "Fx.shot(FxShotLook.BONE_SPEAR)", 1.2, 0.4, func(g: Gallery) -> void: g.fly(FxShotLook.BONE_SPEAR, 24.0)))
	entries.append(Entry.new("Shot", "Thrown axe", "Fx.shot(FxShotLook.AXE)", 1.8, 0.55, func(g: Gallery) -> void: g.fly(FxShotLook.AXE, 16.0)))
	entries.append(Entry.new("Shot", "Tornado", "Fx.shot(FxShotLook.TORNADO)", 3.5, 1.5, func(g: Gallery) -> void: g.fly(FxShotLook.TORNADO, 5.0)))
	entries.append(Entry.new("Shot", "Storm tornado", "Fx.shot(FxShotLook.STORM_TORNADO)  # calls down its own bolts", 3.5, 1.5, func(g: Gallery) -> void: g.fly(FxShotLook.STORM_TORNADO, 5.0)))
	entries.append(Entry.new("Shot", "Fire tornado", "Fx.shot(FxShotLook.FIRE_TORNADO)", 3.5, 1.5, func(g: Gallery) -> void: g.fly(FxShotLook.FIRE_TORNADO, 5.0)))
	entries.append(Entry.new("Shot", "Ice tornado", "Fx.shot(FxShotLook.ICE_TORNADO)", 3.5, 1.5, func(g: Gallery) -> void: g.fly(FxShotLook.ICE_TORNADO, 5.0)))

	entries.append(Entry.new("Death", "Puff", "puffs.burst(feet, 1.2, body, accent)  # an FxPuffs node", 1.5, 0.35,
		func(g: Gallery) -> void: g._puffs.burst(Vector3.ZERO, 1.2, Color(0.55, 0.35, 0.75), Color(0.4, 0.9, 0.8))))
	entries.append(Entry.new("Death", "Elite puff", "puffs.burst(feet, 2.0, body, accent, true)", 1.8, 0.35,
		func(g: Gallery) -> void: g._puffs.burst(Vector3.ZERO, 2.0, Color(0.8, 0.3, 0.25), Color(1.0, 0.8, 0.3), true)))
	return entries


## The skill themes, in the order the list shows them.
## How the gallery casts a skill: in front, side on, a step beside the caster, away from the camera, on the caster, along a line, or travelling.
enum Cast { FRONT, SIDE, ASIDE, AWAY, FOLLOW, LINE, DASH, BLINK }

## How often a skill replays, when it peaks, and how it is cast ([code][every, peak, how][/code]);
## a skill not listed gets [code][2.0, 0.5, Cast.FRONT][/code]. Its theme (shown in the list and
## matched by the filter) is [code]FxSkillThemes.of[/code].
const SKILL_LOOKS := {
	FxSkill.CRIMSON_SLASH: [1.2, 0.09, Cast.FRONT],
	FxSkill.CROSS_SLASH: [1.2, 0.2, Cast.FRONT],
	FxSkill.RISING_CLEAVE: [1.2, 0.1, Cast.SIDE],
	FxSkill.WHIRLWIND: [2.4, 0.5, Cast.FOLLOW],
	FxSkill.PHANTOM_DASH: [1.6, 0.21, Cast.DASH],
	FxSkill.SHOCKWAVE: [2.0, 0.18, Cast.FRONT],
	FxSkill.ARCANE_BURST: [1.8, 0.5, Cast.FRONT],
	FxSkill.SINGULARITY: [3.2, 1.5, Cast.FRONT],
	FxSkill.STASIS_DOME: [3.6, 1.2, Cast.FRONT],
	FxSkill.GLACIAL_BURST: [2.5, 0.4, Cast.FRONT],
	FxSkill.FLAME_PILLAR: [2.2, 0.65, Cast.FRONT],
	FxSkill.JUDGMENT: [2.2, 0.68, Cast.FRONT],
	FxSkill.THUNDER_CALL: [2.2, 0.62, Cast.FRONT],
	FxSkill.TOXIC_NOVA: [2.0, 0.3, Cast.FRONT],
	FxSkill.SHADOW_BLINK: [1.5, 0.15, Cast.BLINK],
	FxSkill.SANCTUARY: [3.8, 1.5, Cast.FRONT],
	FxSkill.LEVEL_UP: [2.0, 0.3, Cast.FOLLOW],
	FxSkill.RECALL: [3.2, 2.44, Cast.FOLLOW],
	FxSkill.BLOODRAGE: [3.0, 1.0, Cast.FOLLOW],
	FxSkill.CRITICAL_STRIKE: [1.0, 0.06, Cast.FRONT],
	FxSkill.THOUSAND_CUTS: [1.4, 0.45, Cast.FRONT],
	FxSkill.EXECUTION: [1.4, 0.14, Cast.SIDE],
	FxSkill.BLADE_DANCE: [1.4, 0.4, Cast.FRONT],
	FxSkill.LUNGE: [1.2, 0.1, Cast.LINE],
	FxSkill.GROUND_WAVE: [1.4, 0.3, Cast.LINE],
	FxSkill.RIPOSTE: [1.2, 0.08, Cast.FRONT],
	FxSkill.LEAP_SLAM: [1.6, 0.4, Cast.DASH],
	FxSkill.GRAPPLE: [1.2, 0.22, Cast.LINE],
	FxSkill.EARTHEN_WALL: [2.2, 0.4, Cast.FRONT],
	FxSkill.MAGMA_FISSURE: [2.6, 0.6, Cast.LINE],
	FxSkill.QUAKE: [2.0, 0.85, Cast.FRONT],
	FxSkill.BOULDER_TOSS: [1.8, 0.53, Cast.LINE],
	FxSkill.STONE_ARMOR: [3.0, 1.0, Cast.FOLLOW],
	FxSkill.INFERNO_RING: [2.6, 0.8, Cast.FRONT],
	FxSkill.DRAGON_BREATH: [1.8, 0.6, Cast.LINE],
	FxSkill.FIRE_RAIN: [2.6, 1.0, Cast.FRONT],
	FxSkill.BLAZING_DASH: [1.6, 0.25, Cast.DASH],
	FxSkill.COMBUSTION: [2.0, 0.6, Cast.FRONT],
	FxSkill.EMBER_MARK: [2.2, 1.55, Cast.FRONT],
	FxSkill.BLIZZARD: [3.4, 1.5, Cast.FRONT],
	FxSkill.ICE_PRISON: [2.6, 0.5, Cast.FRONT],
	FxSkill.FROST_LANCE: [1.6, 0.36, Cast.LINE],
	FxSkill.GLACIER_PATH: [2.6, 0.6, Cast.LINE],
	FxSkill.FROZEN_ORB: [2.2, 0.9, Cast.LINE],
	FxSkill.CHAIN_LIGHTNING: [1.2, 0.3, Cast.LINE],
	FxSkill.STATIC_FIELD: [2.8, 1.0, Cast.FRONT],
	FxSkill.BALL_LIGHTNING: [1.8, 0.7, Cast.LINE],
	FxSkill.THUNDERCLAP: [1.6, 0.34, Cast.FRONT],
	FxSkill.TEMPEST: [3.0, 1.2, Cast.FRONT],
	FxSkill.THORNBIND: [2.4, 0.6, Cast.FRONT],
	FxSkill.VENOM_SPIT: [2.0, 0.56, Cast.LINE],
	FxSkill.PLAGUE_CLOUD: [3.6, 1.5, Cast.FRONT],
	FxSkill.REGROWTH: [2.0, 0.5, Cast.FOLLOW],
	FxSkill.SWARM: [2.0, 0.8, Cast.LINE],
	FxSkill.ARCANE_MISSILES: [1.6, 0.5, Cast.LINE],
	FxSkill.MANA_SHIELD: [3.4, 1.0, Cast.FOLLOW],
	FxSkill.RIFT_BEAM: [1.6, 0.5, Cast.LINE],
	FxSkill.GRAVITY_WELL: [2.6, 1.0, Cast.FRONT],
	FxSkill.PORTAL: [2.6, 1.0, Cast.LINE],
	FxSkill.PRISMATIC_SPRAY: [1.2, 0.2, Cast.LINE],
	FxSkill.DIVINE_SHIELD: [3.4, 1.0, Cast.FOLLOW],
	FxSkill.CONSECRATION: [3.6, 1.5, Cast.FRONT],
	FxSkill.HOLY_NOVA: [1.6, 0.2, Cast.FRONT],
	FxSkill.SERAPH_WINGS: [2.4, 0.8, Cast.FOLLOW],
	FxSkill.SACRED_LANCES: [1.8, 0.5, Cast.FRONT],
	FxSkill.SHADOW_CLAWS: [1.1, 0.1, Cast.FRONT],
	FxSkill.SOUL_DRAIN: [2.0, 0.8, Cast.LINE],
	FxSkill.DEATH_COIL: [1.6, 0.42, Cast.LINE],
	FxSkill.SHADE_CLONES: [1.4, 0.35, Cast.FRONT],
	FxSkill.CURSE: [2.6, 1.0, Cast.FRONT],
	FxSkill.CINDER_WAVE: [1.6, 0.35, Cast.LINE],
	FxSkill.PYRE_STRIKE: [1.6, 0.42, Cast.FRONT],
	FxSkill.CRIMSON_VERDICT: [1.4, 0.22, Cast.LINE],
	FxSkill.RIME_BLOOM: [2.2, 0.25, Cast.FRONT],
	FxSkill.RIME_SHACKLE: [2.4, 0.6, Cast.FRONT],
	FxSkill.FROZEN_EXPANSE: [3.6, 1.5, Cast.FOLLOW],
	FxSkill.SKYBOLT: [1.4, 0.38, Cast.FRONT],
	FxSkill.HEAVENS_WRATH: [2.2, 0.66, Cast.FRONT],
	FxSkill.SOLAR_BRAND: [2.4, 1.46, Cast.FRONT],
	FxSkill.ROLLING_CINDERSTONE: [2.8, 1.2, Cast.LINE],
	FxSkill.CONCUSSIVE_WAVE: [1.6, 0.35, Cast.LINE],
	FxSkill.RIME_RAMPART: [3.6, 0.6, Cast.FRONT],
	FxSkill.STEEL_CYCLONE: [3.0, 1.0, Cast.FOLLOW],
	FxSkill.MENDING_TOTEM: [4.2, 1.6, Cast.ASIDE],
	FxSkill.THOUSAND_STEPS: [1.6, 0.55, Cast.FRONT],
	FxSkill.REWIND_STEP: [1.6, 0.24, Cast.DASH],
	FxSkill.STILLED_MOMENT: [2.0, 0.4, Cast.FRONT],
	FxSkill.STOPPED_HOUR: [4.0, 1.5, Cast.FRONT],
	FxSkill.RIVEN_RIDGE: [3.6, 0.6, Cast.LINE],
	FxSkill.TREMOR_RING: [1.0, 0.1, Cast.FRONT],
	FxSkill.RESOUNDING_SLAM: [2.0, 0.4, Cast.FRONT],
	FxSkill.DRIFTING_MOTE: [2.4, 1.0, Cast.LINE],
	FxSkill.FEY_RIFT: [1.4, 0.14, Cast.BLINK],
	FxSkill.DREAMTETHER: [2.8, 1.2, Cast.FRONT],
	FxSkill.THORNLINE: [1.8, 0.45, Cast.LINE],
	FxSkill.POLYMORPH_PUFF: [1.4, 0.2, Cast.FRONT],
	FxSkill.SUNDERING_FINGER: [1.6, 0.26, Cast.LINE],
	FxSkill.FIREWING_DIVE: [1.8, 0.55, Cast.LINE],
	FxSkill.EMBER_WISPS: [2.6, 1.45, Cast.LINE],
	FxSkill.SOLAR_LANCE: [2.8, 1.2, Cast.LINE],
	FxSkill.REBORN_STAR: [3.0, 1.8, Cast.FRONT],
	FxSkill.GALE_THRUST: [1.6, 0.4, Cast.LINE],
	FxSkill.GALE_BARRIER: [3.6, 1.0, Cast.FRONT],
	FxSkill.GALE_STEP: [1.4, 0.2, Cast.DASH],
	FxSkill.SKYWARD_CUT: [1.6, 0.5, Cast.FRONT],
	FxSkill.RETURNING_ORB: [1.8, 0.75, Cast.LINE],
	FxSkill.SPIRIT_WISPS: [2.2, 0.6, Cast.FOLLOW],
	FxSkill.BEGUILING_MOTE: [1.4, 0.5, Cast.LINE],
	FxSkill.SPIRIT_STEPS: [1.8, 0.6, Cast.DASH],
	FxSkill.BIND_OF_DAWN: [2.2, 0.7, Cast.LINE],
	FxSkill.PRISM_WARD: [1.8, 0.55, Cast.LINE],
	FxSkill.LINGERING_STAR: [2.8, 1.2, Cast.LINE],
	FxSkill.RADIANT_LANCE: [2.2, 1.2, Cast.LINE],
	FxSkill.SHOCK_LINE: [1.4, 0.42, Cast.LINE],
	FxSkill.SNAP_TRAPS: [2.4, 0.8, Cast.LINE],
	FxSkill.GRAND_ROCKET: [2.0, 0.7, Cast.LINE],
	FxSkill.REAPING_HOOK: [1.2, 0.22, Cast.LINE],
	FxSkill.LANTERN_TOSS: [3.6, 1.0, Cast.LINE],
	FxSkill.CHAIN_SWEEP: [1.2, 0.1, Cast.FRONT],
	FxSkill.SPECTRAL_CAGE: [3.8, 1.0, Cast.FRONT],
	FxSkill.ARCANE_BOLT: [1.0, 0.15, Cast.LINE],
	FxSkill.SHIFT_SHOT: [1.4, 0.25, Cast.BLINK],
	FxSkill.LONGSHOT_BARRAGE: [2.2, 1.1, Cast.LINE],
	FxSkill.LANDSLIDE_CHARGE: [1.8, 0.66, Cast.DASH],
	FxSkill.FLARE_FAN: [1.2, 0.15, Cast.FRONT],
	FxSkill.EMBER_SHROUD: [3.0, 1.0, Cast.FOLLOW],
	FxSkill.GUARDIANS_FALL: [2.0, 0.55, Cast.FRONT],
	FxSkill.SWORD_OF_VERDICT: [2.2, 0.5, Cast.FRONT],
	FxSkill.UMBRAL_BIND: [2.2, 0.8, Cast.LINE],
	FxSkill.BLIGHT_POOL: [3.6, 1.2, Cast.FRONT],
	FxSkill.UMBRAL_WARD: [3.0, 1.0, Cast.FOLLOW],
	FxSkill.SOUL_FETTERS: [3.0, 1.8, Cast.FRONT],
	FxSkill.MOONFALL_CUT: [1.6, 0.1, Cast.FRONT],
	FxSkill.BLADE_RAIN: [2.4, 0.6, Cast.FRONT],
	FxSkill.HALO_CUT: [1.4, 0.15, Cast.FOLLOW],
	FxSkill.SAND_VORTEX: [3.4, 1.2, Cast.FRONT],
	FxSkill.MONOLITH: [3.2, 0.6, Cast.FRONT],
	FxSkill.STONESHOT_FAN: [1.8, 0.4, Cast.FRONT],
	FxSkill.SKYFIRE_METEOR: [3.0, 1.1, Cast.FRONT],
	FxSkill.FLAME_SERPENT: [2.2, 0.6, Cast.LINE],
	FxSkill.EMBER_VOLLEY: [1.8, 0.5, Cast.LINE],
	FxSkill.NAPALM_FLASK: [3.6, 1.0, Cast.LINE],
	FxSkill.ICICLE_BARRAGE: [1.8, 0.5, Cast.LINE],
	FxSkill.GLACIAL_COMET: [3.0, 0.9, Cast.FRONT],
	FxSkill.PERMAFROST_SPIRAL: [2.6, 0.6, Cast.FRONT],
	FxSkill.STORM_LANCE: [1.8, 0.5, Cast.LINE],
	FxSkill.TESLA_COIL: [3.6, 1.2, Cast.FRONT],
	FxSkill.EYE_OF_THE_STORM: [3.6, 1.5, Cast.FOLLOW],
	FxSkill.TIDAL_WAVE: [2.0, 0.6, Cast.AWAY],
	FxSkill.GEYSER: [2.6, 0.9, Cast.FRONT],
	FxSkill.WHIRLPOOL: [3.4, 1.5, Cast.FRONT],
	FxSkill.BUBBLE_PRISON: [2.8, 1.2, Cast.FRONT],
	FxSkill.PETAL_STORM: [2.6, 1.7, Cast.FRONT],
	FxSkill.CREEPING_ROOTS: [2.6, 1.0, Cast.FRONT],
	FxSkill.THORN_VOLLEY: [2.0, 0.8, Cast.FRONT],
	FxSkill.MIRROR_IMAGES: [2.4, 0.8, Cast.FOLLOW],
	FxSkill.ASTRAL_SIGILS: [2.0, 0.6, Cast.FRONT],
	FxSkill.RIFT_TEAR: [2.6, 1.0, Cast.FRONT],
	FxSkill.BENEDICTION: [3.0, 1.0, Cast.FOLLOW],
	FxSkill.SEAL_OF_LIGHT: [2.6, 1.3, Cast.FRONT],
	FxSkill.SHADOW_TENDRILS: [2.6, 0.9, Cast.FRONT],
	FxSkill.SOUL_HARVEST: [2.4, 0.65, Cast.FRONT],
	FxSkill.GHOST_LEGION: [2.6, 1.2, Cast.AWAY],
	FxSkill.RAGING_SPIRITS: [2.2, 1.0, Cast.AWAY],
	FxSkill.WRATH_AURA: [3.8, 1.6, Cast.FOLLOW],
	FxSkill.SKULL_BARRAGE: [2.0, 0.6, Cast.LINE],
	FxSkill.GRAVE_CALL: [3.0, 1.2, Cast.FRONT],
	FxSkill.SPIRIT_GUARD: [3.8, 1.5, Cast.FOLLOW],
	FxSkill.PHANTOM_HOST: [2.2, 0.8, Cast.AWAY],
	FxSkill.CROW_MURDER: [2.0, 0.5, Cast.AWAY],
	FxSkill.HAUNTED_GROUND: [4.0, 1.8, Cast.FRONT],
	FxSkill.BANSHEE_WAIL: [2.4, 0.7, Cast.AWAY],
	FxSkill.SOUL_BOMBER: [2.4, 1.0, Cast.AWAY],
	FxSkill.DEATHS_JAW: [2.6, 1.0, Cast.FRONT],
	FxSkill.REAPER_SHADE: [2.6, 0.6, Cast.FRONT],
	FxSkill.SKULL_RAIN: [2.6, 0.9, Cast.FRONT],
	FxSkill.POSSESSION: [2.8, 1.0, Cast.AWAY],
	FxSkill.NETHER_GATE: [3.0, 1.2, Cast.AWAY],
	FxSkill.LOTUS_FLURRY: [1.8, 0.45, Cast.FRONT],
	FxSkill.STARLIT_CRESCENT: [1.4, 0.2, Cast.FRONT],
	FxSkill.BUTTERFLY_WALTZ: [1.8, 0.6, Cast.FOLLOW],
	FxSkill.TWIN_MOONS: [1.5, 0.3, Cast.FRONT],
	FxSkill.FEATHER_FAN: [1.6, 0.5, Cast.AWAY],
	FxSkill.IAIDO_BLOOM: [1.8, 0.55, Cast.FRONT],
	FxSkill.RIBBON_DANCE: [3.0, 1.2, Cast.FOLLOW],
	FxSkill.PRISMATIC_EDGE: [1.5, 0.3, Cast.FRONT],
	FxSkill.DIAMOND_LANCE: [1.4, 0.2, Cast.AWAY],
	FxSkill.BLOSSOM_RAIN: [3.6, 1.6, Cast.FRONT],
	FxSkill.BUTTERFLY_SWARM: [2.2, 0.7, Cast.AWAY],
	FxSkill.FAIRY_RING: [3.8, 1.6, Cast.FRONT],
	FxSkill.LEAF_CYCLONE: [3.2, 1.3, Cast.FOLLOW],
	FxSkill.WISP_COMPANIONS: [3.0, 1.2, Cast.FRONT],
	FxSkill.DANDELION_DRIFT: [3.4, 1.2, Cast.FRONT],
	FxSkill.THORN_CROWN: [2.4, 0.5, Cast.FRONT],
	FxSkill.SPIRIT_BLOOM: [3.2, 1.2, Cast.FRONT],
	FxSkill.BLOOM_BURST: [2.8, 1.3, Cast.FRONT],
	FxSkill.HALO_DESCENT: [2.4, 0.85, Cast.FRONT],
	FxSkill.FEATHER_STORM: [3.2, 1.3, Cast.FRONT],
	FxSkill.DAWN_RAYS: [2.8, 1.2, Cast.FRONT],
	FxSkill.SACRED_LOTUS: [3.4, 1.3, Cast.FRONT],
	FxSkill.STAR_OF_GRACE: [2.4, 0.8, Cast.FRONT],
	FxSkill.LANTERNS_OF_HOPE: [4.0, 1.8, Cast.FRONT],
	FxSkill.CHOIR_OF_RINGS: [3.4, 1.3, Cast.FOLLOW],
	FxSkill.GUARDIAN_SPIRIT: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.HEART_SURGE: [3.0, 1.2, Cast.FOLLOW],
	FxSkill.STAR_BLESSING: [3.4, 1.4, Cast.FOLLOW],
	FxSkill.BUTTERFLY_RENEWAL: [3.2, 1.3, Cast.FOLLOW],
	FxSkill.MOONLIT_VEIL: [3.6, 1.4, Cast.FOLLOW],
	FxSkill.CRYSTAL_AEGIS: [3.6, 1.4, Cast.FOLLOW],
	FxSkill.PHOENIX_RISE: [3.0, 1.0, Cast.FRONT],
	FxSkill.SUN_FLARE: [2.4, 1.0, Cast.FRONT],
	FxSkill.CANDLE_VIGIL: [2.8, 1.5, Cast.FRONT],
	FxSkill.EMBER_BUTTERFLIES: [2.2, 0.7, Cast.AWAY],
	FxSkill.FIREWORK_BLOOM: [3.0, 1.2, Cast.FRONT],
	FxSkill.LAVA_LOTUS: [2.8, 1.3, Cast.FRONT],
	FxSkill.COMET_DANCE: [3.4, 1.3, Cast.FOLLOW],
	FxSkill.DRAGON_SPIRAL: [2.0, 0.6, Cast.SIDE],
	FxSkill.CINDER_FALL: [3.6, 1.6, Cast.FRONT],
	FxSkill.SNOWFALL_SANCTUM: [3.8, 1.6, Cast.FRONT],
	FxSkill.FROST_LOTUS: [2.6, 0.7, Cast.FRONT],
	FxSkill.CHANDELIER_DROP: [2.6, 0.7, Cast.FRONT],
	FxSkill.AURORA_VEIL: [3.6, 1.5, Cast.AWAY],
	FxSkill.DIAMOND_DUST: [3.6, 1.4, Cast.FOLLOW],
	FxSkill.MIRROR_SHARDS: [2.4, 0.95, Cast.FRONT],
	FxSkill.WINTER_WALTZ: [3.4, 1.3, Cast.FOLLOW],
	FxSkill.FROZEN_STAR: [2.6, 0.95, Cast.FRONT],
	FxSkill.FROST_HEART: [3.4, 1.2, Cast.FRONT],
	FxSkill.STAR_CALL: [2.8, 0.9, Cast.FRONT],
	FxSkill.THUNDER_HALO: [3.6, 1.4, Cast.FOLLOW],
	FxSkill.VOLT_LATTICE: [3.4, 1.4, Cast.FRONT],
	FxSkill.STORM_WINGS: [3.4, 1.2, Cast.FOLLOW],
	FxSkill.PLASMA_BLOOM: [2.8, 1.0, Cast.FRONT],
	FxSkill.BALL_LIGHTNING_TRIO: [2.0, 0.7, Cast.SIDE],
	FxSkill.ZEPHYR_RIBBONS: [3.2, 1.3, Cast.FOLLOW],
	FxSkill.TEMPEST_CROWN: [2.2, 0.9, Cast.FRONT],
	FxSkill.LOTUS_POND: [4.0, 1.8, Cast.FRONT],
	FxSkill.RAIN_DANCE: [3.6, 1.5, Cast.FRONT],
	FxSkill.KOI_STREAM: [3.8, 1.5, Cast.FOLLOW],
	FxSkill.PEARL_BARRAGE: [2.2, 0.75, Cast.AWAY],
	FxSkill.MIST_VEIL: [3.8, 1.6, Cast.FRONT],
	FxSkill.MOON_TIDE: [2.6, 1.2, Cast.FRONT],
	FxSkill.BUBBLE_STREAM: [2.2, 0.8, Cast.AWAY],
	FxSkill.FOUNTAIN_OF_LIFE: [3.6, 1.5, Cast.FRONT],
	FxSkill.CRYSTAL_GARDEN: [3.2, 1.3, Cast.FRONT],
	FxSkill.GEODE_BURST: [2.4, 1.0, Cast.FRONT],
	FxSkill.JADE_PILLARS: [3.2, 1.2, Cast.FRONT],
	FxSkill.GOLDEN_FISSURE: [2.4, 1.0, Cast.SIDE],
	FxSkill.DUNE_ROLLER: [2.2, 0.7, Cast.AWAY],
	FxSkill.PEBBLE_ORBIT: [3.6, 1.4, Cast.FOLLOW],
	FxSkill.AMBER_TOMB: [3.2, 1.2, Cast.FRONT],
	FxSkill.STAR_MAP: [2.8, 1.2, Cast.FRONT],
	FxSkill.CLOCKWORK_REWIND: [3.2, 1.2, Cast.FOLLOW],
	FxSkill.PRISM_RAY: [2.0, 0.6, Cast.LINE],
	FxSkill.GRAVITY_LENS: [3.0, 1.3, Cast.FRONT],
	FxSkill.EYE_OF_INSIGHT: [3.6, 1.4, Cast.FRONT],
	FxSkill.CHARM_HEART: [2.6, 0.9, Cast.LINE],
	FxSkill.RUNE_CASCADE: [2.8, 1.2, Cast.FRONT],
	FxSkill.NEBULA_BURST: [2.8, 1.45, Cast.FRONT],
	FxSkill.UMBRAL_ECLIPSE: [3.2, 1.9, Cast.FRONT],
	FxSkill.TIME_SHATTER: [2.8, 1.6, Cast.FRONT],
	FxSkill.WISHING_STARS: [3.4, 2.1, Cast.FRONT],
	FxSkill.WINGS_OF_DAWN: [3.6, 1.2, Cast.FOLLOW],
	FxSkill.TIGER_CLAWS: [1.5, 0.24, Cast.FRONT],
	FxSkill.SWORD_SAINT: [2.2, 0.75, Cast.FRONT],
	FxSkill.FLICKER_CUTS: [2.0, 0.85, Cast.FRONT],
	FxSkill.CRESCENT_KICK: [1.4, 0.2, Cast.FRONT],
	FxSkill.YIN_YANG_PALM: [2.2, 0.7, Cast.AWAY],
	FxSkill.ARROW_STORM: [2.2, 0.85, Cast.AWAY],
	FxSkill.PIERCING_ARROW: [1.8, 0.5, Cast.LINE],
	FxSkill.BLADE_LOTUS: [2.4, 0.8, Cast.FRONT],
	FxSkill.SHIELD_BASH: [1.8, 0.3, Cast.SIDE],
	FxSkill.CHAKRAM_RETURN: [2.2, 0.8, Cast.AWAY],
	FxSkill.SWORD_HALO: [3.6, 1.4, Cast.FOLLOW],
	FxSkill.MASK_OF_DREAD: [2.4, 0.7, Cast.FRONT],
	FxSkill.SPECTER_KNIGHTS: [2.2, 0.9, Cast.AWAY],
	FxSkill.SOUL_CHAINS: [2.8, 1.2, Cast.FRONT],
	FxSkill.WRAITHSTORM: [3.8, 1.6, Cast.FRONT],
	FxSkill.SKULL_PYRE: [3.2, 1.3, Cast.FRONT],
	FxSkill.PHANTOM_ARCHERS: [2.6, 1.0, Cast.AWAY],
	FxSkill.SPIRIT_PACK: [2.0, 0.6, Cast.AWAY],
	FxSkill.DARK_CROWN: [3.8, 1.4, Cast.FOLLOW],
	FxSkill.NIGHTMARE_EYES: [3.0, 1.5, Cast.FRONT],
	FxSkill.BONE_WHORL: [3.0, 1.0, Cast.FRONT],
	FxSkill.DEATH_KNELL: [2.8, 1.4, Cast.FRONT],
	FxSkill.SHADOW_PUPPETS: [2.8, 1.0, Cast.FRONT],
	FxSkill.LICH_FORM: [4.0, 1.6, Cast.FOLLOW],
	FxSkill.CROWN_OF_VICTORY: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.BATTLE_HYMN: [3.6, 1.4, Cast.FOLLOW],
	FxSkill.LUCKY_STAR: [3.4, 1.4, Cast.FOLLOW],
	FxSkill.AEGIS_OATH: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.TIME_SLIP: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.STONE_CIRCLE: [3.4, 1.3, Cast.FRONT],
	FxSkill.STONE_MAZE: [3.4, 1.4, Cast.FRONT],
	FxSkill.SAND_CLOCK: [3.2, 1.3, Cast.FRONT],
	FxSkill.RUBY_RAIN: [2.8, 1.0, Cast.FRONT],
	FxSkill.EMERALD_SPIRE: [3.0, 1.2, Cast.FRONT],
	FxSkill.QUICKSAND: [3.6, 1.5, Cast.FRONT],
	FxSkill.OBSIDIAN_SHARDS: [2.0, 0.6, Cast.AWAY],
	FxSkill.FLAME_CROWN: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.EMBER_GARDEN: [2.8, 1.0, Cast.FRONT],
	FxSkill.PHOENIX_FEATHERS: [1.8, 0.4, Cast.AWAY],
	FxSkill.SEARING_BRAND: [2.4, 1.0, Cast.FRONT],
	FxSkill.MOLTEN_CHAINS: [2.8, 0.9, Cast.FRONT],
	FxSkill.PYRE_STAR: [2.6, 1.1, Cast.FRONT],
	FxSkill.FLAME_MASK: [2.2, 0.8, Cast.FRONT],
	FxSkill.SUN_WHEEL: [2.0, 0.6, Cast.SIDE],
	FxSkill.ICE_CROWN: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.FROZEN_ROSE: [2.8, 1.2, Cast.FRONT],
	FxSkill.SNOW_OWL_DIVE: [2.0, 0.65, Cast.FRONT],
	FxSkill.FROST_BARS: [2.8, 1.0, Cast.FRONT],
	FxSkill.FROST_COMPASS: [2.4, 0.8, Cast.FRONT],
	FxSkill.CRYSTAL_RAIN: [2.8, 1.0, Cast.FRONT],
	FxSkill.AVALANCHE: [2.2, 0.8, Cast.AWAY],
	FxSkill.FROST_WINDOW: [2.6, 1.1, Cast.FRONT],
	FxSkill.GEAR_STORM: [3.6, 1.4, Cast.FRONT],
	FxSkill.STORM_COMPASS: [3.0, 0.6, Cast.FRONT],
	FxSkill.VOLT_CHAINS: [3.4, 1.3, Cast.FRONT],
	FxSkill.SKY_ARROWS: [2.4, 1.0, Cast.FRONT],
	FxSkill.TESLA_GATE: [3.6, 1.4, Cast.FRONT],
	FxSkill.CYCLONE_WHORL: [3.6, 1.5, Cast.FRONT],
	FxSkill.SHOCK_TILES: [3.6, 1.4, Cast.FRONT],
	FxSkill.SCALE_SHIELD: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.TIDAL_WHORL: [2.8, 1.75, Cast.FRONT],
	FxSkill.SILVER_SHOAL: [3.8, 1.5, Cast.FOLLOW],
	FxSkill.RAINBOW_MIST: [3.6, 1.6, Cast.FRONT],
	FxSkill.SONG_OF_THE_DEEP: [4.0, 1.7, Cast.FRONT],
	FxSkill.TEAR_DROP: [2.6, 0.95, Cast.FRONT],
	FxSkill.WATER_MIRROR: [4.0, 1.7, Cast.FRONT],
	FxSkill.RIPTIDE: [2.2, 0.9, Cast.AWAY],
	FxSkill.DAISY_CHAIN: [3.6, 1.4, Cast.FRONT],
	FxSkill.PAW_PRINTS: [2.0, 0.7, Cast.AWAY],
	FxSkill.OWL_WATCH: [3.6, 1.4, Cast.FRONT],
	FxSkill.THORN_MAZE: [3.6, 1.4, Cast.FRONT],
	FxSkill.MAPLE_GUST: [2.2, 0.8, Cast.AWAY],
	FxSkill.SPORE_CLOUD: [3.8, 1.3, Cast.FRONT],
	FxSkill.WIDOWS_WEB: [3.2, 1.8, Cast.FRONT],
	FxSkill.BEE_SWARM: [2.4, 1.0, Cast.AWAY],
	FxSkill.FERN_UNFURL: [3.8, 1.5, Cast.FRONT],
	FxSkill.CARD_TRICK: [1.8, 0.3, Cast.AWAY],
	FxSkill.ROYAL_FLUSH: [3.0, 1.0, Cast.FRONT],
	FxSkill.HOURGLASS_TURN: [4.0, 1.7, Cast.FRONT],
	FxSkill.CRESCENDO: [3.2, 2.1, Cast.FOLLOW],
	FxSkill.LULLABY: [4.2, 1.8, Cast.FRONT],
	FxSkill.POWER_CHORD: [1.8, 0.5, Cast.AWAY],
	FxSkill.CHESS_GAMBIT: [3.0, 1.55, Cast.FRONT],
	FxSkill.MASKED_REVEL: [3.8, 1.5, Cast.FOLLOW],
	FxSkill.COMPASS_ROSE: [2.2, 0.75, Cast.FRONT],
	FxSkill.LABYRINTH: [3.6, 1.6, Cast.FRONT],
	FxSkill.STAINED_GLASS: [3.8, 1.5, Cast.FRONT],
	FxSkill.TRIQUETRA: [2.6, 1.55, Cast.FRONT],
	FxSkill.ARCANE_WHORL: [3.0, 1.0, Cast.FRONT],
	FxSkill.STAR_CROWN: [3.8, 1.4, Cast.FOLLOW],
	FxSkill.FORTUNE_WHEEL: [3.2, 1.9, Cast.FRONT],
	FxSkill.HOLY_CROSS: [2.4, 0.8, Cast.FRONT],
	FxSkill.CROWN_OF_LIGHT: [3.6, 1.3, Cast.FOLLOW],
	FxSkill.ROSE_WINDOW: [3.8, 1.5, Cast.FRONT],
	FxSkill.ANGEL_CHOIR: [4.0, 1.6, Cast.FRONT],
	FxSkill.SACRED_SHIELD: [3.6, 1.3, Cast.FRONT],
	FxSkill.PILGRIM_STAR: [3.8, 1.6, Cast.FRONT],
	FxSkill.BLESSED_RAIN: [3.8, 1.6, Cast.FRONT],
	FxSkill.AUREOLE: [3.8, 1.4, Cast.FOLLOW],
	FxSkill.HALLOWED_CROSS: [3.8, 1.3, Cast.FRONT],
}


static func skill_look(skill: int) -> Array:
	return SKILL_LOOKS.get(skill, [2.0, 0.5, Cast.FRONT])


## A skill's entry in the list.
static func skill_entry(skill: int) -> Entry:
	var look := skill_look(skill)
	var every: float = look[0]
	var peak: float = look[1]
	var how: int = look[2]
	var theme: String = FxSkillTheme.name_of(FxSkillThemes.of(skill)).to_lower().replace("_", "")
	var arrive: float = 0.82 if skill == FxSkill.SPIRIT_STEPS else FxTiming.skill_hit(skill)
	# "Eye of the storm": the C# name with a space before each capital after the first, lowered.
	var label := ""
	var parts: PackedStringArray = FxSkill.name_of(skill).split("_", false)
	for i in parts.size():
		if i == 0:
			label += parts[i].substr(0, 1) + parts[i].substr(1).to_lower()
		else:
			label += " " + parts[i].to_lower()
	var head := "Fx.skill(FxSkill.%s" % FxSkill.name_of(skill)
	var lands := "  # lands after FxTiming.skill_hit" if FxTiming.skill_hit(skill) > 0.0 else ""
	match how:
		Cast.DASH:
			return Entry.new("Skill", label, "%s, from, to - from, 1.5)%s" % [head, lands], every, peak,
				func(g: Gallery) -> void: g.travel(skill, 3.0 if skill == FxSkill.LEAP_SLAM or skill == FxSkill.LANDSLIDE_CHARGE else 1.5, arrive, true), theme)
		Cast.BLINK:
			return Entry.new("Skill", label, "%s, from, to - from)%s" % [head, lands], every, peak,
				func(g: Gallery) -> void: g.travel(skill, 3.0, arrive, false), theme)
		Cast.FOLLOW:
			return Entry.new("Skill", label, "%s, caster.position, facing, 3.0, caster)" % head, every, peak,
				func(g: Gallery) -> void: Fx.skill(skill, g._caster.position, Vector3.BACK, 3.0, g._caster), theme)
		Cast.LINE:
			var line := func(g: Gallery) -> void:
				g._caster.position = Vector3(-3.5, 0.0, 1.0)
				Fx.skill(skill, g._caster.position, Vector3.RIGHT * 7.0, 3.0)
			return Entry.new("Skill", label, "%s, caster.position, target - caster.position, 3.0)%s" % [head, lands], every, peak, line, theme)
		Cast.ASIDE:
			# Something planted: a step to the side, so the caster doesn't stand in it.
			return Entry.new("Skill", label, "%s, at, facing, 3.0)%s" % [head, lands], every, peak, func(_g: Gallery) -> void: Fx.skill(skill, Vector3(1.8, 0.0, 0.6), Vector3.BACK, 3.0), theme)
		Cast.SIDE:
			# Upright along its facing, so it is cast across the camera's view.
			return Entry.new("Skill", label, "%s, at, facing, 3.0)%s" % [head, lands], every, peak, func(_g: Gallery) -> void: Fx.skill(skill, Vector3.ZERO, Vector3.RIGHT, 3.0), theme)
		Cast.AWAY:
			# Something broad that rolls on: from nearer the camera, away from it, so its face shows.
			return Entry.new("Skill", label, "%s, at, facing, 3.0)%s" % [head, lands], every, peak, func(_g: Gallery) -> void: Fx.skill(skill, Vector3(0.0, 0.0, 2.5), Vector3.FORWARD * 6.0, 3.0), theme)
	return Entry.new("Skill", label, "%s, at, facing, 3.0)%s" % [head, lands], every, peak, func(_g: Gallery) -> void: Fx.skill(skill, Vector3.ZERO, Vector3.BACK, 3.0), theme)


## A dash or blink across the stage: the caster runs (or jumps, at [param arrive]) from left to right.
func travel(skill: int, radius: float, arrive: float, smooth: bool) -> void:
	var from := Vector3(-4.0, 0.0, 1.0)
	var to := Vector3(4.0, 0.0, 1.0)
	var state := {"age": 0.0}
	_caster.position = from
	Fx.skill(skill, from, to - from, radius)
	run(func(dt: float) -> bool:
		state.age += dt
		var age: float = state.age
		var k := minf(age / arrive, 1.0)
		_caster.position = from.lerp(to, k) if smooth else (from if k < 1.0 else to)
		return age <= arrive + 0.5
	)


## A shield charge or rolling stone, run across the stage by the caster.
func charge(look: int) -> void:
	var from := Vector3(-6.0, 0.0, 1.0)
	var state := {"age": 0.0}
	const LIFE := 1.0
	_caster.position = from
	Fx.ram(look, func() -> Variant: return _caster.position if state.age <= LIFE else null, Vector3.RIGHT, LIFE)
	run(func(dt: float) -> bool:
		state.age += dt
		_caster.position = from + Vector3.RIGHT * 12.0 * minf(state.age / LIFE, 1.0)
		return state.age <= LIFE + 0.5
	)


## An aura renewed every half second, as a game's aura skill would.
## An aura's sigil renewed every half second for three seconds, then left to fade.
class Sigil extends RefCounted:
	var caster: Node3D
	var sigil: int
	var _next := 0.0
	var _age := 0.0

	func _init(caster: Node3D, sigil: int) -> void:
		self.caster = caster
		self.sigil = sigil

	func step(dt: float) -> bool:
		_age += dt
		if _age < 3.0:
			_next -= dt
			if _next <= 0.0:
				_next = 0.5
				Fx.sigil(caster, sigil, 1.6, 1.0)
		return _age < 3.0


## Several ring sigils on one caster, each arriving a fifth of a second after the last and
## renewed every half second; the first leaves early, so one can be seen going while others stay.
class Stack extends RefCounted:
	var caster: Node3D
	var sigils: Array
	var _next := 0.0
	var _age := 0.0

	func _init(caster: Node3D, sigils: Array) -> void:
		self.caster = caster
		self.sigils = sigils

	func step(dt: float) -> bool:
		_age += dt
		_next -= dt
		if _next <= 0.0:
			_next = 0.1
			for i in sigils.size():
				var until := 3.0 if i == 0 and sigils.size() > 1 else 3.8
				if _age >= i * 0.2 and _age < until:
					Fx.sigil(caster, sigils[i], 1.4, 0.5, FxSigilLook.RING)
		return _age < 3.8


## A blade vortex renewed every quarter second, its blades rising from [param from] to [param to], then left to fly out.
class Vortex extends RefCounted:
	var caster: Node3D
	var from: int
	var to: int
	var look: int
	var _next := 0.0
	var _age := 0.0

	func _init(caster: Node3D, from: int, to: int, look: int = FxVortexLook.STEEL) -> void:
		self.caster = caster
		self.from = from
		self.to = to
		self.look = look

	func step(dt: float) -> bool:
		_age += dt
		if _age < 3.5:
			_next -= dt
			if _next <= 0.0:
				_next = 0.25
				var blades := mini(to, from + int(_age / 0.28))
				Fx.blade_vortex(caster, blades, 1.6, 0.5, look)
		return _age < 3.5


class Aura extends RefCounted:
	var caster: Node3D
	var color: Color
	var look: int
	var radius: float
	var _next := 0.0
	var _age := 0.0

	func _init(caster: Node3D, color: Color, look: int, radius: float) -> void:
		self.caster = caster
		self.color = color
		self.look = look
		self.radius = radius

	func step(dt: float) -> bool:
		_age += dt
		if _age < 3.0:
			_next -= dt
			if _next <= 0.0:
				_next = 0.5
				Fx.aura(caster, radius, 1.0, color, look)
		return _age < 3.0


## A barrier struck from somewhere round it every so often, giving way at the end.
class Barrier extends RefCounted:
	var barrier: FxBarrier
	var _next := 0.5
	var _age := 0.0

	func _init(barrier: FxBarrier) -> void:
		self.barrier = barrier

	func step(dt: float) -> bool:
		if not barrier.alive:
			return false
		_age += dt
		if _age >= 2.6:
			barrier.burst()
			return false
		_next -= dt
		if _next > 0.0:
			return true
		_next = 0.45
		# Mostly from the camera's side, so the ripples show.
		var from := Vector3.BACK.rotated(Vector3.UP, randf_range(-1.3, 1.3)) * 4.0 + Vector3.UP * randf_range(0.4, 1.6)
		barrier.hit(from)
		return true


## A shrine the caster walks up to and takes, wearing its sigil for a while after.
class Visit extends RefCounted:
	const FROM := Vector3(3.2, 0.0, 1.6)
	const TO := Vector3(0.5, 0.0, 0.6)
	var _caster: Node3D
	var _shrine: FxShrine
	var _age := 0.0

	func _init(caster: Node3D, sigil: int) -> void:
		_caster = caster
		_caster.position = FROM
		_shrine = Fx.shrine(Vector3(-1.3, 0.0, -0.6), sigil)

	func step(dt: float) -> bool:
		_age += dt
		var k := clampf((_age - 0.2) / 1.1, 0.0, 1.0)
		_caster.position = FROM.lerp(TO, k * k * (3.0 - 2.0 * k))
		if _age >= 1.5 and not _shrine.taken:
			_shrine.take(_caster, 2.5)
		return _age < 4.5


## An arc chaining along [param points]: one jump every [code]FxTiming.ARC_LEAP[/code].
class Chain extends RefCounted:
	var points: Array
	var burst: float
	var _jump := 0
	var _next := 0.0

	func _init(points: Array, burst: float) -> void:
		self.points = points
		self.burst = burst

	func step(dt: float) -> bool:
		# Every jump that is due, so a long frame doesn't hold the chain back.
		_next -= dt
		while _next <= 0.0:
			Fx.arc(points[_jump], points[_jump + 1], burst)
			_jump += 1
			if _jump >= points.size() - 1:
				return false
			_next += FxTiming.ARC_LEAP
		return true


## A storm orb's strikes: every half second a bolt from its heart to a spot under it.
class Orb extends RefCounted:
	var orb: FxOrb
	var _next := 0.25

	func _init(orb: FxOrb) -> void:
		self.orb = orb

	func step(dt: float) -> bool:
		if not orb.alive:
			return false
		_next -= dt
		if _next > 0.0:
			return true
		_next = 0.5
		var spot := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 4.0 * sqrt(randf())
		Fx.lightning([[orb.heart - Vector3.UP * Fx.LINE_LIFT, spot]], 0.16)
		return true
