class_name WorldCoins
extends RefCounted
## The rules of world coins (spec 18, S9–S13, D10): a step of 500 trophies pays 250 coins once, a
## locked world is bought in a package up to a size, the next size of an owned world costs 250.
## Pure functions: no hacks list is ever an argument, so credits and hacks have no effect on
## world coins or worlds (S10).
##
## `unlocked` is what was bought, `{world_id: highest size index (0 Small, 1 Medium, 2 Large)}`.
## The three free worlds are implied at Small and need no entry.

## The total of trophies that pays one step.
const STEP_TROPHIES: int = 500
## The world coins one step pays.
const STEP_REWARD: int = 250
## What a locked world costs up to Small, up to Medium and up to Large (S11), by size index.
const PACKAGE_PRICES: Array[int] = [500, 750, 1000]
## What the next size of an owned world costs (S12).
const NEXT_SIZE_PRICE: int = 250
## No price: the world or size is owned, unknown or not yet buyable.
const NO_PRICE: int = -1
## `try_buy` refusal reasons: too few coins, already owned, the size before it is missing, unknown
## world or size.
const REASON_COINS: String = "coins"
const REASON_OWNED: String = "owned"
const REASON_NEEDS_PREVIOUS: String = "needs_previous"
const REASON_UNKNOWN: String = "unknown"


## The steps a total of trophies newly pays after `steps_paid` steps were paid:
## `{steps (new ones), coins (250 each), steps_paid (the highest step now paid)}`. A total that
## falls and rises again pays nothing twice, because only a higher step counts.
static func steps_to_pay(total_trophies: int, steps_paid: int) -> Dictionary:
	var reached: int = maxi(total_trophies, 0) / STEP_TROPHIES
	var paid: int = maxi(steps_paid, 0)
	var steps: int = maxi(reached - paid, 0)
	return {"steps": steps, "coins": steps * STEP_REWARD, "steps_paid": maxi(reached, paid)}


## The coins an old save gets once for the steps its total trophies already reached (S20).
static func legacy_coins(total_trophies: int) -> int:
	return maxi(total_trophies, 0) / STEP_TROPHIES * STEP_REWARD


## The highest size index of the world that is unlocked: -1 for a locked world, at least 0
## (Small) for a free one, 2 when everything is. An unknown world gives -1.
static func highest(unlocked: Dictionary[String, int], world_id: String) -> int:
	if not Worlds.ids().has(world_id):
		return -1
	var bought: int = clampi(unlocked.get(world_id, -1), -1, WorldSizes.IDS.size() - 1)
	return maxi(bought, 0) if Worlds.is_free(world_id) else bought


## True when the world is unlocked in this size (S2, S12).
static func is_unlocked(
	unlocked: Dictionary[String, int], world_id: String, size_id: String
) -> bool:
	var index: int = WorldSizes.index_of(size_id)
	return index >= 0 and index <= highest(unlocked, world_id)


## The world coins buying this size would cost, or `NO_PRICE` when it is owned, unknown, or an
## owned world lacks the size before it. A locked world is bought up to the size at the package
## price (S11), the next size of an owned world costs 250 (S12).
static func price(unlocked: Dictionary[String, int], world_id: String, size_id: String) -> int:
	var index: int = WorldSizes.index_of(size_id)
	var owned: int = highest(unlocked, world_id)
	if index < 0 or not Worlds.ids().has(world_id) or index <= owned:
		return NO_PRICE
	if owned < 0:
		return PACKAGE_PRICES[index]
	return NEXT_SIZE_PRICE if index == owned + 1 else NO_PRICE


## Buys this size with `coins`: `{ok, reason, cost, missing, coins, unlocked}`. On success `coins`
## is the new balance and `unlocked` has the world up to this size; a refusal (`reason` is one of
## the `REASON_` constants, `missing` the coins still needed for `REASON_COINS`) changes nothing.
static func try_buy(
	coins: int, unlocked: Dictionary[String, int], world_id: String, size_id: String
) -> Dictionary:
	var result: Dictionary = {
		"ok": false,
		"reason": "",
		"cost": 0,
		"missing": 0,
		"coins": coins,
		"unlocked": unlocked.duplicate(),
	}
	var index: int = WorldSizes.index_of(size_id)
	if index < 0 or not Worlds.ids().has(world_id):
		result["reason"] = REASON_UNKNOWN
		return result
	if index <= highest(unlocked, world_id):
		result["reason"] = REASON_OWNED
		return result
	var cost: int = price(unlocked, world_id, size_id)
	if cost == NO_PRICE:
		result["reason"] = REASON_NEEDS_PREVIOUS
		return result
	result["cost"] = cost
	if coins < cost:
		result["reason"] = REASON_COINS
		result["missing"] = cost - coins
		return result
	var now_unlocked: Dictionary[String, int] = unlocked.duplicate()
	now_unlocked[world_id] = index
	result["ok"] = true
	result["coins"] = coins - cost
	result["unlocked"] = now_unlocked
	return result
