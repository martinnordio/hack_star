class_name DeviceSettings
extends RefCounted
## What belongs to the device, not to an account (spec 17 D11): the music switch and track, and
## developer mode. It is the `device` block of the accounts file: `{"music": {"on": bool, "track":
## String}, "developer": bool, "rev": int}`. Every change raises `rev`, so when two tabs saved,
## the block with the higher `rev` wins. Reading checks every field and gives the default of a
## wrong one; a file without the block (every file before spec 17) gives the defaults, so music
## is on the first time.

const MAX_TRACK_LENGTH: int = 40


## Music on, no track chosen (the first shipped one plays), developer mode off.
static func defaults() -> Dictionary:
	return {"music": {"on": true, "track": ""}, "developer": false, "rev": 0}


## The block in `saved` (any value, a JSON text's data): each wrong field is its default.
static func read(saved: Variant) -> Dictionary:
	var result: Dictionary = defaults()
	if not saved is Dictionary:
		return result
	var music: Variant = saved.get("music")
	if music is Dictionary:
		if music.get("on") is bool:
			result["music"]["on"] = music["on"]
		if _is_track(music.get("track")):
			result["music"]["track"] = music["track"]
	if saved.get("developer") is bool:
		result["developer"] = saved["developer"]
	result["rev"] = _rev(saved.get("rev"))
	return result


## `local` (this tab's block) or `stored` (another tab's) when its `rev` is higher. Neither
## argument is changed.
static func merge(local: Dictionary, stored: Dictionary) -> Dictionary:
	if stored["rev"] > local["rev"]:
		return stored.duplicate(true)
	return local.duplicate(true)


## `device` with the music switch and track changed and `rev` raised.
static func with_music(device: Dictionary, on: bool, track: String) -> Dictionary:
	var result: Dictionary = device.duplicate(true)
	result["music"] = {"on": on, "track": track}
	result["rev"] += 1
	return result


## `device` with developer mode changed and `rev` raised.
static func with_developer(device: Dictionary, developer: bool) -> Dictionary:
	var result: Dictionary = device.duplicate(true)
	result["developer"] = developer
	result["rev"] += 1
	return result


# A track id: empty, or up to 40 characters of a-z, 0-9 and "-".
static func _is_track(value: Variant) -> bool:
	if not value is String or value.length() > MAX_TRACK_LENGTH:
		return false
	for character: String in value:
		var code: int = character.unicode_at(0)
		var allowed: bool = (
			(code >= 97 and code <= 122) or (code >= 48 and code <= 57) or code == 45
		)
		if not allowed:
			return false
	return true


# A whole, non-negative number (JSON gives floats), else 0.
static func _rev(value: Variant) -> int:
	if value is int and value >= 0:
		return value
	if value is float and is_finite(value) and value >= 0.0 and value < 1e15:
		if value == floorf(value):
			return int(value)
	return 0
