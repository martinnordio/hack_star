class_name Shop
extends RefCounted
## The skins shop rules: what a skin costs, the skin of the day and buying. Pure, so a test can
## call it without a scene. The numbers are constants here, as in `Economy` (not match numbers).

const PRICES: Dictionary[String, int] = {
	"Rare": 100,
	"Super Rare": 200,
	"Epic": 300,
	"Mythic": 600,
	"Legendary": 1500,
}
## The share taken off the price of the skin of the day.
const DAILY_DISCOUNT: float = 0.3
const DAY_SECONDS: int = 86400


## The credits a skin of a rarity costs; 0 for the Default look or an unknown rarity.
static func price(rarity: String) -> int:
	return PRICES.get(rarity, 0)


## The price of the skin of the day: the normal price less `DAILY_DISCOUNT`, rounded.
static func daily_price(rarity: String) -> int:
	return roundi(price(rarity) * (1.0 - DAILY_DISCOUNT))


## Every skin except the Default ones, in catalogue order, as `{fighter_id, skin_id}`.
static func skins() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for fighter: Dictionary in Fighters.LIST:
		var fighter_skins: Array = fighter["skins"]
		for skin: Dictionary in fighter_skins:
			if skin["id"] != Fighters.DEFAULT_SKIN:
				result.append({"fighter_id": fighter["id"], "skin_id": skin["id"]})
	return result


## The number of the local day: 0 for 1970-01-01, one more at each local midnight.
## `utc_offset_minutes` is the local time zone's distance from UTC (+120 for UTC+2).
static func day_number(unix_seconds: int, utc_offset_minutes: int) -> int:
	return floori(float(unix_seconds + utc_offset_minutes * 60) / DAY_SECONDS)


## The skin of the day as `{fighter_id, skin_id}`: among the skins not owned (hacks counted), in
## catalogue order, number `day` mod their count. `{}` when every skin is owned.
static func skin_of_the_day(owned: Array[String], hacks: Array[String], day: int) -> Dictionary:
	var candidates: Array[Dictionary] = []
	for skin: Dictionary in skins():
		if not Hacks.is_skin_unlocked(skin["fighter_id"], skin["skin_id"], owned, hacks):
			candidates.append(skin)
	if candidates.is_empty():
		return {}
	return candidates[posmod(day, candidates.size())]


## Buying for `skin_price` with `credits`: `{ok, cost, missing, reason}`, the rule of
## `Economy.try_unlock` (free with the unlimited-credits hack).
static func try_buy(credits: int, skin_price: int, hacks: Array[String]) -> Dictionary:
	return Economy.try_unlock(credits, skin_price, hacks)


## The price shown on a skin button: "300 C", or "free" with unlimited credits (in the current
## language).
static func price_text(cost: int, hacks: Array[String]) -> String:
	if Hacks.INFINITE_CREDITS in hacks:
		return Strings.t("common.free")
	return Strings.t("common.price", {"credits": cost})


## The text of a buy button for a `try_buy` result: "Buy · 300 C", "Buy · free" with unlimited
## credits, or "Need 40 more C" when short (in the current language).
static func buy_text(result: Dictionary, hacks: Array[String]) -> String:
	if not result["ok"]:
		return Strings.t("common.needMore", {"credits": result["missing"]})
	return Strings.t("fighters.buyPrice", {"price": price_text(result["cost"], hacks)})
