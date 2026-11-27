class_name Economy
extends RefCounted
## The credit rules: what unlocking and upgrading cost, what a power level does to health and
## damage, and the credits a match result gives. Pure, so a test can call it without a scene.
## What a match reads (credits per result, the bots' power) is in `MatchSettings`.

const UNLOCK_PRICES: Dictionary[String, int] = {
	"Rare": 160,
	"Super Rare": 430,
	"Epic": 925,
	"Mythic": 1900,
	"Legendary": 3800,
}
const UPGRADE_COST_PER_LEVEL: int = 20
const POWER_BONUS_PER_LEVEL: float = 0.1
const BASE_HEALTH: int = 3200
const BASE_DAMAGE: int = 480
const MIN_POWER: int = 1

const REASON_CREDITS: String = "credits"
const REASON_MAX_POWER: String = "max-power"


## The credits that unlock a fighter of a rarity; 0 for an unknown rarity.
static func unlock_price(rarity: String) -> int:
	return UNLOCK_PRICES.get(rarity, 0)


## The credits that raise a fighter from `level` to the next one: 20 × the level.
static func upgrade_cost(level: int) -> int:
	return UPGRADE_COST_PER_LEVEL * maxi(level, MIN_POWER)


## The health and damage of a power level: each level above 1 adds 10 % of the start number,
## then the fighter type's factors (`FighterTypes`; no type or Basic: 1) apply.
static func stats(level: int, type_id: String = "") -> Dictionary:
	var factor: float = 1.0 + POWER_BONUS_PER_LEVEL * (maxi(level, MIN_POWER) - MIN_POWER)
	var type_numbers: Dictionary = FighterTypes.numbers(type_id)
	return {
		"health": roundi(BASE_HEALTH * factor * type_numbers["health"]),
		"damage": roundi(BASE_DAMAGE * factor * type_numbers["damage"]),
	}


## The credits a match result gives: a victory, a defeat, a time's up, or 0 for no result.
static func credits_for(outcome: Match.Result, settings: MatchSettings) -> int:
	match outcome:
		Match.Result.VICTORY:
			return settings.credits_per_win
		Match.Result.DEFEAT:
			return settings.credits_per_defeat
		Match.Result.TIME_UP:
			return settings.credits_per_time_up
	return 0


## The power level that counts in matches and on the screens: the saved level, but never above
## the limit of the active hacks. The saved level itself is never lowered.
static func power_of(saved_level: int, hacks: Array[String]) -> int:
	return clampi(saved_level, MIN_POWER, Hacks.max_power(hacks))


## Unlocking for `price` with `credits`: `{ok, cost, missing, reason}`. Free with the
## unlimited-credits hack. `reason` is "" when it works, else `REASON_CREDITS`.
static func try_unlock(credits: int, price: int, hacks: Array[String]) -> Dictionary:
	return _purchase(credits, price, hacks)


## Upgrading from `level` for `upgrade_cost(level)`: the same answer as `try_unlock`, or
## `REASON_MAX_POWER` at the limit of the active hacks.
static func try_upgrade(credits: int, level: int, hacks: Array[String]) -> Dictionary:
	var cost: int = upgrade_cost(level)
	if level >= Hacks.max_power(hacks):
		return {"ok": false, "cost": cost, "missing": 0, "reason": REASON_MAX_POWER}
	return _purchase(credits, cost, hacks)


static func _purchase(credits: int, price: int, hacks: Array[String]) -> Dictionary:
	var missing: int = maxi(-Hacks.spend(credits, price, hacks), 0)
	if missing > 0:
		return {"ok": false, "cost": price, "missing": missing, "reason": REASON_CREDITS}
	return {"ok": true, "cost": price, "missing": 0, "reason": ""}
