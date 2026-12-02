class_name WorldAccount
extends RefCounted
## The world fields of the current account while the game is open (spec 18, D9): the world coins,
## the paid trophy steps, the bought worlds and sizes, the used world-coin codes and the choice.
## `GameState.worlds` holds one; `GameState` writes it into the progress and reads it back
## (`fields` / `load_fields`, the format of `WorldSave`). A change that must be kept (`buy`,
## `redeem`, `choose`) calls the `saver` afterwards; `earn_for` does not, because the caller saves
## (a match result saves once). No function takes the hacks list: credits and hacks have no effect
## here (S10).

var coins: int = 0
## The highest 500-step of trophies already paid.
var steps_paid: int = 0
## What was bought: `{world_id: highest size index}` (see `WorldCoins`).
var unlocked: Dictionary[String, int] = {}
## `{CODE: used-at Unix seconds}` of the world-coin codes used (see `WorldCoinCodes`).
var used_codes: Dictionary[String, int] = {}
## The chosen world and size, kept per account.
var world: String = Worlds.CANYON
var world_size: String = WorldSizes.SMALL
## Called after a purchase, a redeemed code or a new choice, to save and tell the screens.
var saver: Callable = Callable()


func _init(save_callable: Callable = Callable()) -> void:
	saver = save_callable


## The fields as a progress holds them (`WorldSave.FIELDS`); copies.
func fields() -> Dictionary:
	return {
		"world_coins": coins,
		"steps_paid": steps_paid,
		"unlocked_worlds": unlocked.duplicate(),
		"world": world,
		"world_size": world_size,
		"used_codes": used_codes.duplicate(),
	}


## Takes the world fields a progress has (`WorldSave.fields_of`); a field it lacks stays as it is.
func load_fields(progress: Dictionary) -> void:
	coins = int(progress.get("world_coins", coins))
	steps_paid = int(progress.get("steps_paid", steps_paid))
	if progress.has("unlocked_worlds"):
		unlocked.assign(progress["unlocked_worlds"])
	if progress.has("used_codes"):
		used_codes.assign(progress["used_codes"])
	world = progress.get("world", world)
	world_size = progress.get("world_size", world_size)


## Pays the steps of 500 trophies `total_trophies` newly reached (S9): adds 250 world coins for
## each and remembers them as paid. Returns the coins added. Does not save.
func earn_for(total_trophies: int) -> int:
	var paid: Dictionary = WorldCoins.steps_to_pay(total_trophies, steps_paid)
	steps_paid = paid["steps_paid"]
	coins += int(paid["coins"])
	return int(paid["coins"])


## Buys a world size (`WorldCoins.try_buy`): takes the coins, unlocks at once and saves. Returns
## `{ok, reason, cost, missing, ...}`; nothing changes when `ok` is false.
func buy(world_id: String, size_id: String) -> Dictionary:
	var result: Dictionary = WorldCoins.try_buy(coins, unlocked, world_id, size_id)
	if result["ok"]:
		coins = result["coins"]
		unlocked.assign(result["unlocked"])
		_save()
	return result


## Uses a world-coin code at `now` (`WorldCoinCodes.try_use`): adds its coins, remembers the time
## and saves. Returns `{status, coins, until}`; the status is `STATUS_UNKNOWN` for a text that is
## no world-coin code, `STATUS_WAIT` (with `until`) for a code still waiting; nothing changes then.
func redeem(text: String, now: int) -> Dictionary:
	var result: Dictionary = WorldCoinCodes.try_use(text, used_codes, now)
	if result["status"] == WorldCoinCodes.STATUS_WORLD_COINS:
		coins += int(result["coins"])
		used_codes.assign(result["used_codes"])
		_save()
	result.erase("used_codes")
	return result


## Chooses a world and size; false (nothing changes) when it is not unlocked (S1, S13).
func choose(world_id: String, size_id: String) -> bool:
	if not is_unlocked(world_id, size_id):
		return false
	world = world_id
	world_size = size_id
	_save()
	return true


func is_unlocked(world_id: String, size_id: String) -> bool:
	return WorldCoins.is_unlocked(unlocked, world_id, size_id)


func _save() -> void:
	if saver.is_valid():
		saver.call()
