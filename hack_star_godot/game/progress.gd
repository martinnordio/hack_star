class_name Progress
extends RefCounted
## The rules of one account's progress as plain dictionaries (spec 15 D8, D9, D11): the progress
## of a new account, of a device with no save, after a reset, and the merge of two saves of one
## account. A progress has the fields `SaveData` reads: `trophies`, `power_levels`, `unlocked`,
## `owned_skins`, `credits`, `selected_fighter`, `selected_skins`, `settings` and `created` (the
## account's created fighters, `CreatedFighters` rows; their trophies, power levels and skins are
## in the ordinary fields under their ids) and the world fields of `WorldSave` (spec 18 D8, D18).


## A brand-new account (S5): the start credits and the start fighters, no trophies, power 1,
## the Default skins and the default settings.
static func starting() -> Dictionary:
	var result: Dictionary = {
		"trophies": _filled(0),
		"power_levels": _filled(1),
		"unlocked": Fighters.start_unlocked(),
		"owned_skins": [] as Array[String],
		"credits": SampleProgress.CREDITS,
		"selected_fighter": SampleProgress.SELECTED_FIGHTER,
		"selected_skins": _default_skins(),
		"settings": MatchSettings.new().chosen(),
		"created": [] as Array[Dictionary],
	}
	result.merge(WorldSave.starting(), true)
	return result


## The progress of a device with no save: the sample trophies and power levels (a fighter the
## sample does not name has 0 trophies and power 1). Its trophies are demo trophies: their steps
## count as paid and no coins are given (D18).
static func sample() -> Dictionary:
	var result: Dictionary = starting()
	var trophies: Dictionary[String, int] = _filled(0)
	trophies.merge(SampleProgress.TROPHIES, true)
	var power_levels: Dictionary[String, int] = _filled(1)
	power_levels.merge(SampleProgress.POWER_LEVELS, true)
	result["trophies"] = trophies
	result["power_levels"] = power_levels
	result["steps_paid"] = WorldCoins.steps_to_pay(Trophies.total(trophies), 0)["steps_paid"]
	return result


## The reset of S6 and D11: 0 credits, 0 trophies and power 1 for every fighter, only the start
## fighters, no bought skins, the Default skins worn and the sample fighter chosen; and S21: 0
## world coins, no step paid, no bought world or size, Canyon Small chosen and no used world-coin
## code (`WorldSave.reset`). The settings and the created fighters (`created`, with 0 trophies and
## power 1) are kept; nothing else of the account is in a progress.
static func reset(progress: Dictionary) -> Dictionary:
	var result: Dictionary = starting()
	result.merge(WorldSave.reset(), true)
	result["credits"] = 0
	var trophies: Dictionary[String, int] = _filled(0)
	var power_levels: Dictionary[String, int] = _filled(1)
	var created: Array = progress.get("created", [])
	for row: Variant in created:
		if row is Dictionary and row.get("id") is String:
			trophies[row["id"]] = 0
			power_levels[row["id"]] = 1
			result["selected_skins"][row["id"]] = Fighters.DEFAULT_SKIN
	result["trophies"] = trophies
	result["power_levels"] = power_levels
	if progress.has("settings"):
		result["settings"] = progress["settings"].duplicate()
	var kept: Array[Dictionary] = []
	for row: Variant in created:
		kept.append(row.duplicate(true))
	result["created"] = kept
	return result


## `stored` (another tab's save of the same account) joined into `local` (this tab's), D9:
## `unlocked` and `owned_skins` a union, trophies and power levels per fighter the higher,
## credits by their change (`stored + local - credits_base`, never below 0; `credits_base` is the
## credit count this tab last read or wrote), everything else (the chosen fighter and skins, the
## settings) stays local. The world fields (`WorldSave.merge`, D18): coins by their change since
## `coins_base` (below 0 takes the stored coins as they are), paid steps and unlocked sizes the
## higher, used-at dates the later, the choice local. Neither argument is changed.
static func merge(
	local: Dictionary, stored: Dictionary, credits_base: int, coins_base: int = -1
) -> Dictionary:
	var result: Dictionary = local.duplicate(true)
	result["trophies"] = _higher(local.get("trophies", {}), stored.get("trophies", {}))
	result["power_levels"] = _higher(local.get("power_levels", {}), stored.get("power_levels", {}))
	result["unlocked"] = _union(local.get("unlocked", []), stored.get("unlocked", []))
	result["owned_skins"] = _union(local.get("owned_skins", []), stored.get("owned_skins", []))
	result["created"] = CreatedFighters.merge(local.get("created", []), stored.get("created", []))
	if stored.has("credits"):
		var change: int = local.get("credits", credits_base) - credits_base
		result["credits"] = maxi(0, stored["credits"] + change)
	result.merge(WorldSave.merge(local, stored, coins_base), true)
	return result


static func _filled(value: int) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	for fighter_id: String in Fighters.ids():
		result[fighter_id] = value
	return result


static func _default_skins() -> Dictionary[String, String]:
	var result: Dictionary[String, String] = {}
	for fighter_id: String in Fighters.ids():
		result[fighter_id] = Fighters.DEFAULT_SKIN
	return result


static func _higher(first: Dictionary, second: Dictionary) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	for key: String in first:
		result[key] = first[key]
	for key: String in second:
		result[key] = maxi(result.get(key, second[key]), second[key])
	return result


static func _union(first: Array, second: Array) -> Array[String]:
	var result: Array[String] = []
	for entry: Variant in first + second:
		if entry is String and not entry in result:
			result.append(entry)
	return result
