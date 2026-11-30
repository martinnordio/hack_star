class_name CreatedSkins
extends RefCounted
## The rules of the skins of a created fighter (spec 17 D7, D8). Pure. A created fighter has from
## zero to `MAX_SKINS` skins besides its default look; a skin is `{"id": "s1".."s5", "look":
## {"main", "second", "head", "body", "hands", "legs"}}` — only colours and parts, no type and no
## name (S7), the fighter's type is always used. Making, changing and deleting a skin is free; it
## raises the fighter's `rev` by one (so the union of tabs takes the newer list) and changes
## nothing else. `try_add`, `try_change` and `try_delete` return `{"ok", "reason", "id",
## "created"}`: the new list on success, otherwise a reason (`unknown`, `look`, `limit`) and the
## list as it was. They live here and not in `CreatedFighters` (gdlint's limit of public functions).

const MAX_SKINS: int = 5
## The value of `GameState.viewed_skin` for a skin that is not made yet.
const NEW: String = "new"
const ID_PREFIX: String = "s"

const REASON_UNKNOWN: String = "unknown"
const REASON_LOOK: String = "look"
const REASON_LIMIT: String = "limit"

const _LOOK_KEYS: Array[String] = ["main", "second", "head", "body", "hands", "legs"]


## True for `s1` … `s5`, the ids a skin can have.
static func is_skin_id(skin_id: String) -> bool:
	for number: int in range(1, MAX_SKINS + 1):
		if skin_id == "%s%d" % [ID_PREFIX, number]:
			return true
	return false


## The lowest free skin id of a list of skins, or an empty string when all five exist.
static func next_id(skins: Array) -> String:
	var used: Array[String] = _ids(skins)
	for number: int in range(1, MAX_SKINS + 1):
		var candidate: String = "%s%d" % [ID_PREFIX, number]
		if not used.has(candidate):
			return candidate
	return ""


## True when the look is one this version can draw: colours from `CreatedFighters.COLORS`, a head,
## body, hands and legs from the lists of `CreatedFighters`. A type in it is ignored.
static func valid_look(look: Dictionary) -> bool:
	var full: Dictionary = look.duplicate()
	full["type"] = FighterTypes.IDS[0]
	for key: String in ["head", "body"]:
		if not full.has(key):
			return false
	return CreatedFighters.valid_look(full)


## The skins in a saved value: only entries with an id `s1`–`s5` used once and a valid look, in
## saved order, at most `MAX_SKINS`; each as `{"id", "look"}` with the look cleaned.
static func read(saved: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not saved is Array:
		return result
	for entry: Variant in saved:
		if result.size() >= MAX_SKINS:
			break
		if not entry is Dictionary or not entry.get("id") is String:
			continue
		var skin_id: String = entry["id"]
		if not is_skin_id(skin_id) or _ids(result).has(skin_id):
			continue
		var look: Variant = entry.get("look")
		if look is Dictionary and valid_look(look):
			result.append({"id": skin_id, "look": _clean(look)})
	return result


## The look the fighter is drawn with in this skin: the fighter's type with the skin's colours and
## parts. The fighter's own look for `default` and for an unknown skin id. It also takes a
## catalogue row (`CreatedFighters.row`), whose Default skin has no look.
static func look_of(entry: Dictionary, skin_id: String) -> Dictionary:
	var own: Dictionary = entry.get("look", {})
	for skin: Dictionary in entry.get("skins", []):
		if skin.get("id") == skin_id and skin.get("look") is Dictionary:
			var result: Dictionary = skin["look"].duplicate()
			result["type"] = own.get("type", "")
			return result
	return own.duplicate()


## Adds a skin with this look to the created fighter `fighter_id` (the lowest free id).
static func try_add(created: Array[Dictionary], fighter_id: String, look: Dictionary) -> Dictionary:
	var index: int = _index(created, fighter_id)
	if index < 0:
		return _refused(REASON_UNKNOWN, created)
	if not valid_look(look):
		return _refused(REASON_LOOK, created)
	var skin_id: String = next_id(created[index].get("skins", []))
	if skin_id.is_empty():
		return _refused(REASON_LIMIT, created)
	var changed: Array[Dictionary] = created.duplicate(true)
	var skins: Array = changed[index].get("skins", [])
	skins.append({"id": skin_id, "look": _clean(look)})
	changed[index]["skins"] = skins
	return _changed(changed, index, skin_id)


## Changes the look of the skin `skin_id`; its id and the other skins stay.
static func try_change(
	created: Array[Dictionary], fighter_id: String, skin_id: String, look: Dictionary
) -> Dictionary:
	var index: int = _index(created, fighter_id)
	if index < 0:
		return _refused(REASON_UNKNOWN, created)
	var skins: Array = created[index].get("skins", [])
	if not _ids(skins).has(skin_id):
		return _refused(REASON_UNKNOWN, created)
	if not valid_look(look):
		return _refused(REASON_LOOK, created)
	var changed: Array[Dictionary] = created.duplicate(true)
	var changed_skins: Array = changed[index]["skins"]
	changed_skins[_ids(changed_skins).find(skin_id)]["look"] = _clean(look)
	return _changed(changed, index, skin_id)


## Deletes the skin `skin_id`; its id is free again.
static func try_delete(
	created: Array[Dictionary], fighter_id: String, skin_id: String
) -> Dictionary:
	var index: int = _index(created, fighter_id)
	if index < 0:
		return _refused(REASON_UNKNOWN, created)
	if not _ids(created[index].get("skins", [])).has(skin_id):
		return _refused(REASON_UNKNOWN, created)
	var changed: Array[Dictionary] = created.duplicate(true)
	var changed_skins: Array = changed[index]["skins"]
	changed_skins.remove_at(_ids(changed_skins).find(skin_id))
	return _changed(changed, index, skin_id)


static func _ids(skins: Array) -> Array[String]:
	var result: Array[String] = []
	for skin: Dictionary in skins:
		result.append(str(skin.get("id", "")))
	return result


static func _index(created: Array[Dictionary], fighter_id: String) -> int:
	for index: int in created.size():
		if created[index].get("id") == fighter_id:
			return index
	return -1


## The whole number in a value (a float from JSON counts when it has no fraction), else -1.
static func _whole(value: Variant) -> int:
	if value is int:
		return value
	if value is float and value == floorf(value):
		return int(value)
	return -1


static func _clean(look: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key: String in _LOOK_KEYS:
		var value: Variant = look.get(key, 0)
		result[key] = value if value is String else _whole(value)
	return result


static func _changed(created: Array[Dictionary], index: int, skin_id: String) -> Dictionary:
	created[index]["rev"] = int(created[index].get("rev", 0)) + 1
	return {"ok": true, "reason": "", "id": skin_id, "created": created}


static func _refused(reason: String, created: Array[Dictionary]) -> Dictionary:
	return {"ok": false, "reason": reason, "id": "", "created": created}
