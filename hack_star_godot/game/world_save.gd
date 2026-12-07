class_name WorldSave
extends RefCounted
## The world fields of an account's saved progress (spec 18, S19–S21, D8, D18), as plain
## dictionaries. Save format 4 keeps its version: the fields are optional, an older build ignores
## them and a save without them still reads.
##   `world_coins` (int ≥ 0), `steps_paid` (the highest 500-step already paid), `unlocked_worlds`
##   (`{world_id: highest bought size index}`, the free worlds at Small are implied), `world` and
##   `world_size` (the choice) and `used_codes` (`{CODE: used-at Unix seconds}`).

const FIELDS: Array[String] = [
	"world_coins", "steps_paid", "unlocked_worlds", "world", "world_size", "used_codes"
]


## A brand-new account (S8, D18): no coins, no step paid, only the free worlds, Canyon Small
## chosen, no code used.
static func starting() -> Dictionary:
	var unlocked: Dictionary[String, int] = {}
	var used: Dictionary[String, int] = {}
	return {
		"world_coins": 0,
		"steps_paid": 0,
		"unlocked_worlds": unlocked,
		"world": Worlds.CANYON,
		"world_size": WorldSizes.SMALL,
		"used_codes": used,
	}


## The reset of an account (S21): everything back to the start; every code can be used again.
static func reset() -> Dictionary:
	return starting()


## Only the world fields of `progress` (copies), the ones it has.
static func fields_of(progress: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key: String in FIELDS:
		if progress.has(key):
			var value: Variant = progress[key]
			result[key] = value.duplicate(true) if value is Dictionary else value
	return result


## The world fields of a saved progress that pass the checks (D8): wrong types, negative numbers,
## unknown worlds, sizes and codes are left out; a chosen world or size that is not unlocked
## becomes Canyon Small. A progress without a valid `steps_paid` is an old save (S20): when
## `total_trophies` is known (≥ 0), it gets the steps of that total as paid and 250 coins for each,
## once, because the saved result has the field. A negative total never migrates.
static func read(saved: Dictionary, total_trophies: int = -1) -> Dictionary:
	var result: Dictionary = {}
	var coins: int = _whole_number(saved.get("world_coins"))
	if coins >= 0:
		result["world_coins"] = coins
	var steps: int = _whole_number(saved.get("steps_paid"))
	if steps >= 0:
		result["steps_paid"] = steps
	elif total_trophies >= 0:
		var paid: Dictionary = WorldCoins.steps_to_pay(total_trophies, 0)
		result["steps_paid"] = paid["steps_paid"]
		result["world_coins"] = maxi(coins, 0) + int(paid["coins"])
	var unlocked: Dictionary[String, int] = _read_unlocked(saved.get("unlocked_worlds"))
	if saved.get("unlocked_worlds") is Dictionary:
		result["unlocked_worlds"] = unlocked
	if saved.has("world") or saved.has("world_size"):
		var world: Variant = saved.get("world")
		var size: Variant = saved.get("world_size")
		var chosen: bool = (
			world is String and size is String and WorldCoins.is_unlocked(unlocked, world, size)
		)
		result["world"] = world if chosen else Worlds.CANYON
		result["world_size"] = size if chosen else WorldSizes.SMALL
	if saved.get("used_codes") is Dictionary:
		result["used_codes"] = _read_used(saved["used_codes"])
	return result


## `stored` (another tab's save of the same account) joined into `local` (this tab's), D18: the
## world coins by their change (`stored + local - coins_base`, never below 0; `coins_base` is what
## this tab last read or wrote, below 0 takes the stored coins as they are), the paid steps and
## the unlocked sizes the higher, the used-at dates the later; the choice stays local. Returns the
## world fields only; neither argument is changed.
static func merge(local: Dictionary, stored: Dictionary, coins_base: int) -> Dictionary:
	var result: Dictionary = fields_of(local)
	if stored.has("world_coins"):
		var base: int = coins_base if coins_base >= 0 else int(local.get("world_coins", 0))
		var change: int = int(local.get("world_coins", base)) - base
		result["world_coins"] = maxi(0, int(stored["world_coins"]) + change)
	if local.has("steps_paid") or stored.has("steps_paid"):
		result["steps_paid"] = maxi(
			int(local.get("steps_paid", 0)), int(stored.get("steps_paid", 0))
		)
	if local.has("unlocked_worlds") or stored.has("unlocked_worlds"):
		result["unlocked_worlds"] = _higher(
			local.get("unlocked_worlds", {}), stored.get("unlocked_worlds", {})
		)
	if local.has("used_codes") or stored.has("used_codes"):
		result["used_codes"] = _higher(local.get("used_codes", {}), stored.get("used_codes", {}))
	return result


# `{world_id: size index}` for the known worlds with an index of a size.
static func _read_unlocked(saved: Variant) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	if not saved is Dictionary:
		return result
	for world_id: Variant in saved:
		var index: int = _whole_number(saved[world_id])
		if world_id is String and Worlds.ids().has(world_id) and index >= 0:
			if index < WorldSizes.IDS.size():
				result[world_id] = index
	return result


# `{CODE: used-at}` for the known world-coin codes with a time of at least 1.
static func _read_used(saved: Dictionary) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	for code: Variant in saved:
		var used_at: int = _whole_number(saved[code])
		if code is String and WorldCoinCodes.find(code).get("code", "") == code and used_at >= 1:
			result[code] = used_at
	return result


static func _higher(first: Dictionary, second: Dictionary) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	for key: String in first:
		result[key] = int(first[key])
	for key: String in second:
		result[key] = maxi(result.get(key, int(second[key])), int(second[key]))
	return result


# A JSON number without a fraction as an int; anything else gives -1 (not valid).
static func _whole_number(value: Variant) -> int:
	if value is int:
		return value
	if value is float and is_finite(value) and value == floorf(value) and absf(value) < 1e15:
		return int(value)
	return -1
