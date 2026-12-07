class_name SaveData
extends RefCounted
## The save file: `{"version": 3, "revision": n, "hacks": [{"id": ..., "until": ...}],
## "progress": {...}}`. `until` is the Unix time (seconds) a hack turns off, `Hacks.FOREVER` (0)
## for a hack that never does; `revision` counts the saves. The progress holds `trophies` and
## `power_levels` per fighter, `unlocked`, `credits`, `selected_fighter`, `selected_skins` per
## fighter and `owned_skins` (the keys `Fighters.skin_key` of the bought non-default skins, spec 10
## D4; a progress without the field gets the non-default skins it had chosen as owned, so no skin
## is lost) and an optional `settings` (`{"bot_level", "bot_count"}`, spec 11 D6: only the valid
## fields are kept, a progress without it gives the default choice) and, in a progress of save
## format 4, `created` (the created fighters, spec 15 D12; see `CreatedFighters.read`) and the
## optional world fields (spec 18 D8, `WorldSave.read`; a progress with trophies but no
## `steps_paid` is migrated once). A version 1 file (spec 05) gives its hacks and an empty
## progress, a version 2 file
## (spec 08) its hacks and its progress; their hacks get their time from `now` (the 3 days start
## at the first start of version 3). A missing, broken or newer file gives no hacks and an empty
## progress. Every field is checked: unknown fighters, hacks and skins, wrong types and numbers
## out of range are left out, so the game fills them from the sample progress.

const VERSION: int = 3


static func to_json(hacks: Dictionary[String, int], progress: Dictionary, revision: int) -> String:
	var saved_hacks: Array[Dictionary] = []
	for hack_id: String in hacks:
		saved_hacks.append({"id": hack_id, "until": hacks[hack_id]})
	return JSON.stringify(
		{"version": VERSION, "revision": revision, "hacks": saved_hacks, "progress": progress}
	)


## `{"hacks": Dictionary[String, int] (id → until), "progress": Dictionary, "revision": int}`;
## the progress has only the fields that passed the checks. `now` is the Unix time in seconds.
static func from_json(text: String, now: int) -> Dictionary:
	var hacks: Dictionary[String, int] = {}
	var result: Dictionary = {"hacks": hacks, "progress": {}, "revision": 0}
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return result
	var data: Variant = json.data
	if not data is Dictionary:
		return result
	var version: int = _whole_number(data.get("version"), 1)
	if version < 1 or version > VERSION:
		return result
	if version >= 3:
		result["hacks"] = read_timed_hacks(data.get("hacks"), now)
		result["revision"] = maxi(_whole_number(data.get("revision"), 0), 0)
	else:
		for hack_id: String in _read_hacks(data.get("hacks")):
			hacks[hack_id] = Hacks.until_for(hack_id, now)
	if version >= 2:
		result["progress"] = read_progress(data.get("progress"))
	return result


## Version 3 and 4: `[{"id", "until"}]`. Known ids once each; a for-ever hack gets `FOREVER`; a
## timed hack needs a whole `until` > 0, cut to `now` + its duration when it lies further ahead; an
## expired one is kept (`GameState` turns it off).
static func read_timed_hacks(saved: Variant, now: int) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	if not saved is Array:
		return result
	for entry: Variant in saved:
		if not entry is Dictionary:
			continue
		var hack_id: Variant = entry.get("id")
		if not hack_id is String or not Hacks.is_known(hack_id) or result.has(hack_id):
			continue
		if not Hacks.is_timed(hack_id):
			result[hack_id] = Hacks.FOREVER
			continue
		var until: int = _whole_number(entry.get("until"), 1)
		if until >= 1:
			result[hack_id] = mini(until, Hacks.until_for(hack_id, now))
	return result


## The fields of a progress that pass the checks. `known_ids` are the fighters that count
## (default: `Fighters.ids()`); the account's own created fighters (`created`, checked by
## `CreatedFighters.read`) count too, so their trophies, power levels, skins and unlocked entries
## are read.
static func read_progress(saved: Variant, known_ids: Array[String] = []) -> Dictionary:
	var result: Dictionary = {}
	if not saved is Dictionary:
		return result
	var ids: Array[String] = known_ids.duplicate() if not known_ids.is_empty() else Fighters.ids()
	var created: Array[Dictionary] = []
	if saved.get("created") is Array:
		created = CreatedFighters.read(saved["created"])
		result["created"] = created
		for entry: Dictionary in created:
			if not entry["id"] in ids:
				ids.append(entry["id"])
	if saved.get("trophies") is Dictionary:
		result["trophies"] = _read_numbers(saved["trophies"], 0, ids)
	if saved.get("power_levels") is Dictionary:
		result["power_levels"] = _read_numbers(saved["power_levels"], 1, ids)
	if saved.get("unlocked") is Array:
		result["unlocked"] = _read_unlocked(saved["unlocked"], ids)
	var credits: int = _whole_number(saved.get("credits"), 0)
	if credits >= 0:
		result["credits"] = credits
	var selected: Variant = saved.get("selected_fighter")
	if selected is String and ids.has(selected):
		result["selected_fighter"] = selected
	if saved.get("selected_skins") is Dictionary:
		result["selected_skins"] = _read_skins(saved["selected_skins"], ids, created)
	if saved.get("owned_skins") is Array:
		result["owned_skins"] = _read_owned_skins(saved["owned_skins"])
	else:
		result["owned_skins"] = _chosen_skin_keys(result.get("selected_skins", {}))
	var settings: Dictionary = _read_settings(saved.get("settings"))
	if not settings.is_empty():
		result["settings"] = settings
	# A progress with no trophies keeps the sample's, so it is no old save to migrate.
	var total: int = -1
	if result.has("trophies"):
		total = Trophies.total(result["trophies"])
	result.merge(WorldSave.read(saved, total), true)
	return result


# Version 1 and 2: a list of hack ids.
static func _read_hacks(saved: Variant) -> Array[String]:
	var result: Array[String] = []
	if not saved is Array:
		return result
	for hack_id: Variant in saved:
		if hack_id is String and Hacks.is_known(hack_id) and not hack_id in result:
			result.append(hack_id)
	return result


# The bot level and the bot count that pass the checks; a wrong or missing field is left out.
static func _read_settings(saved: Variant) -> Dictionary:
	var result: Dictionary = {}
	if not saved is Dictionary:
		return result
	var bot_level: Variant = saved.get("bot_level")
	if bot_level is String and MatchSettings.LEVELS.has(bot_level):
		result["bot_level"] = bot_level
	var bot_count: int = _whole_number(saved.get("bot_count"), MatchSettings.MIN_BOTS)
	if bot_count >= MatchSettings.MIN_BOTS and bot_count <= MatchSettings.MAX_SETTINGS_BOTS:
		result["bot_count"] = bot_count
	return result


# The whole numbers of known fighters that are at least `minimum`.
static func _read_numbers(
	saved: Dictionary, minimum: int, ids: Array[String]
) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	for fighter_id: String in ids:
		var value: int = _whole_number(saved.get(fighter_id), minimum)
		if value >= minimum:
			result[fighter_id] = value
	return result


static func _read_unlocked(saved: Array, ids: Array[String]) -> Array[String]:
	var result: Array[String] = []
	for fighter_id: Variant in saved:
		if fighter_id is String and ids.has(fighter_id) and not fighter_id in result:
			result.append(fighter_id)
	return result


## The chosen skins of the known fighters; a created fighter may wear one of its own skins (`s1`…)
## as found in `created` (the same progress, spec 17 D9).
static func _read_skins(
	saved: Dictionary, ids: Array[String], created: Array[Dictionary]
) -> Dictionary[String, String]:
	var result: Dictionary[String, String] = {}
	for fighter_id: String in ids:
		var skin_id: Variant = saved.get(fighter_id)
		if (
			skin_id is String
			and (
				Fighters.has_skin(fighter_id, skin_id)
				or (skin_id == Fighters.DEFAULT_SKIN and CreatedFighters.is_created_id(fighter_id))
				or _is_own_skin(created, fighter_id, skin_id)
			)
		):
			result[fighter_id] = skin_id
	return result


static func _is_own_skin(created: Array[Dictionary], fighter_id: String, skin_id: String) -> bool:
	for entry: Dictionary in created:
		if entry["id"] == fighter_id:
			for skin: Dictionary in entry["skins"]:
				if skin["id"] == skin_id:
					return true
	return false


# Keys of known, non-default skins once each.
static func _read_owned_skins(saved: Array) -> Array[String]:
	var result: Array[String] = []
	for key: Variant in saved:
		if not key is String or key in result:
			continue
		var parts: PackedStringArray = key.split(":")
		if (
			parts.size() == 2
			and parts[1] != Fighters.DEFAULT_SKIN
			and not CreatedFighters.is_created_id(parts[0])
			and Fighters.has_skin(parts[0], parts[1])
		):
			result.append(key)
	return result


# The migration of a progress without `owned_skins`: the non-default skins it had chosen.
static func _chosen_skin_keys(chosen: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for fighter_id: String in chosen:
		if (
			chosen[fighter_id] != Fighters.DEFAULT_SKIN
			and not CreatedFighters.is_created_id(fighter_id)
		):
			result.append(Fighters.skin_key(fighter_id, chosen[fighter_id]))
	return result


# A JSON number without a fraction as an int; anything else gives `minimum - 1` (not valid).
static func _whole_number(value: Variant, minimum: int) -> int:
	if value is int:
		return value
	if value is float and is_finite(value) and value == floorf(value) and absf(value) < 1e15:
		return int(value)
	return minimum - 1
