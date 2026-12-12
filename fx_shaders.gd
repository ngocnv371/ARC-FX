class_name FxShaders
## Where ARC FX's shaders live. Every load goes through here, so the folder can be mounted
## anywhere by changing [constant ROOT] alone (shaders include each other by relative path).

const ROOT := "res://addons/arc_fx/shaders/"

static var _cache := {}


## The shader [code]fx_<name>.gdshader[/code], loaded once.
static func shader(name: String) -> Shader:
	var found: Shader = _cache.get(name)
	if found == null:
		found = load("%sfx_%s.gdshader" % [ROOT, name])
		_cache[name] = found
	return found
