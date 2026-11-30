extends GutTest

const HOUR: int = 3600
## 2026-11-27 00:00:00 UTC
const MIDNIGHT_UTC: int = 1795737600

var _none: Array[String] = []
var _unlimited: Array[String] = [Hacks.INFINITE_CREDITS]
var _unlock_all: Array[String] = [Hacks.UNLOCK_ALL]


func test_prices_by_rarity() -> void:
	assert_eq(Shop.price("Epic"), 300)
	assert_eq(Shop.price("Mythic"), 600)
	assert_eq(Shop.price("Legendary"), 1500)
	assert_eq(Shop.price("Rare"), 100)
	assert_eq(Shop.price("Super Rare"), 200)
	assert_eq(Shop.price(""), 0, "the Default look is not for sale")


func test_every_skin_of_the_shop_has_a_price() -> void:
	for skin: Dictionary in Shop.skins():
		var rarity: String = Fighters.get_skin(skin["fighter_id"], skin["skin_id"])["rarity"]
		assert_gt(Shop.price(rarity), 0, str(skin))


func test_daily_prices_are_30_percent_off() -> void:
	assert_eq(Shop.daily_price("Epic"), 210)
	assert_eq(Shop.daily_price("Mythic"), 420)
	assert_eq(Shop.daily_price("Legendary"), 1050)


func test_the_shop_has_the_fifty_seven_skins_in_catalogue_order_and_no_default() -> void:
	var keys: Array[String] = []
	for skin: Dictionary in Shop.skins():
		keys.append(Fighters.skin_key(skin["fighter_id"], skin["skin_id"]))
	assert_eq(
		keys,
		[
			"blaze:lava",
			"blaze:phoenix",
			"blaze:frost",
			"blaze:shadow",
			"blaze:candy",
			"rocko:crystal",
			"rocko:emerald",
			"rocko:magma",
			"rocko:snowman",
			"turbo:neon",
			"turbo:golden",
			"turbo:jungle",
			"turbo:midnight",
			"frosty:snow_king",
			"frosty:lava_yeti",
			"frosty:candy_floss",
			"frosty:abominable",
			"luna:galaxy",
			"luna:supernova",
			"luna:solar",
			"luna:neon_cat",
			"luna:shadow_cat",
			"pixel:glitch",
			"pixel:retro",
			"pixel:gold_bot",
			"pixel:virus",
			"coco:pirate",
			"coco:astro",
			"coco:king",
			"coco:banana",
			"sparky:gold",
			"sparky:ice_dog",
			"sparky:hot_dog",
			"sparky:cyber",
			"clank:dragon",
			"clank:paladin",
			"clank:dark_knight",
			"clank:royal",
			"kira:sakura",
			"kira:storm",
			"kira:samurai",
			"kira:ghost",
			"marina:lava_surf",
			"marina:tropical",
			"marina:mermaid",
			"drako:ice_dragon",
			"drako:gold_dragon",
			"drako:shadow_dragon",
			"spectra:pumpkin",
			"spectra:snow_ghost",
			"spectra:rainbow",
			"mecha:red_mech",
			"mecha:camo",
			"mecha:golden_mech",
			"zeus:poseidon",
			"zeus:hades",
			"zeus:sun_god",
		]
	)


func test_the_new_skins_cost_the_price_of_their_rarity_and_the_daily_price() -> void:
	var expected: Dictionary[String, int] = {
		"blaze:frost": 300,
		"blaze:shadow": 200,
		"blaze:candy": 100,
		"rocko:emerald": 600,
		"turbo:golden": 1500,
		"pixel:retro": 100,
		"coco:astro": 300,
		"coco:king": 1500,
		"coco:banana": 100,
		"sparky:cyber": 600,
		"kira:ghost": 100,
		"marina:mermaid": 1500,
		"drako:shadow_dragon": 600,
		"mecha:red_mech": 100,
		"zeus:poseidon": 300,
	}
	for key: String in expected:
		var parts: PackedStringArray = key.split(":")
		var rarity: String = Fighters.get_skin(parts[0], parts[1])["rarity"]
		assert_eq(Shop.price(rarity), expected[key], key)
	assert_eq(Shop.daily_price("Rare"), 70)
	assert_eq(Shop.daily_price("Super Rare"), 140)


func test_the_day_changes_at_local_midnight() -> void:
	var utc_day: int = Shop.day_number(MIDNIGHT_UTC, 0)
	assert_eq(Shop.day_number(MIDNIGHT_UTC - 1, 0), utc_day - 1)
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 24 * HOUR - 1, 0), utc_day)
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 24 * HOUR, 0), utc_day + 1)


func test_the_day_follows_the_offset_east_and_west_of_utc() -> void:
	var utc_day: int = Shop.day_number(MIDNIGHT_UTC, 0)
	# UTC+2: local midnight is 22:00 UTC the evening before.
	assert_eq(Shop.day_number(MIDNIGHT_UTC - 2 * HOUR - 1, 120), utc_day - 1)
	assert_eq(Shop.day_number(MIDNIGHT_UTC - 2 * HOUR, 120), utc_day)
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 22 * HOUR - 1, 120), utc_day)
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 22 * HOUR, 120), utc_day + 1)
	# UTC-5 (-300 minutes): local midnight is 05:00 UTC.
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 5 * HOUR - 1, -300), utc_day - 1)
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 5 * HOUR, -300), utc_day)
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 29 * HOUR - 1, -300), utc_day)
	assert_eq(Shop.day_number(MIDNIGHT_UTC + 29 * HOUR, -300), utc_day + 1)


func test_the_skin_of_the_day_is_the_same_all_day_and_changes_the_next() -> void:
	var day: int = Shop.day_number(MIDNIGHT_UTC, 0)
	var first: Dictionary = Shop.skin_of_the_day(_none_owned(), _none, day)
	for seconds: int in [0, HOUR, 12 * HOUR, 24 * HOUR - 1]:
		var same_day: int = Shop.day_number(MIDNIGHT_UTC + seconds, 0)
		assert_eq(Shop.skin_of_the_day(_none_owned(), _none, same_day), first)
	assert_ne(Shop.skin_of_the_day(_none_owned(), _none, day + 1), first)


func test_the_skin_of_the_day_goes_through_all_skins_in_catalogue_order() -> void:
	var all_skins: Array[Dictionary] = Shop.skins()
	for index: int in all_skins.size():
		assert_eq(
			Shop.skin_of_the_day(_none_owned(), _none, 800 + index), all_skins[(800 + index) % 57]
		)
	assert_eq(Shop.skin_of_the_day(_none_owned(), _none, 0), all_skins[0])
	assert_eq(Shop.skin_of_the_day(_none_owned(), _none, 57), all_skins[0])


func test_the_skin_of_the_day_skips_owned_skins() -> void:
	var owned: Array[String] = ["blaze:lava"]
	assert_eq(Shop.skin_of_the_day(owned, _none, 0), {"fighter_id": "blaze", "skin_id": "phoenix"})
	assert_eq(Shop.skin_of_the_day(owned, _none, 55), {"fighter_id": "zeus", "skin_id": "sun_god"})
	assert_eq(Shop.skin_of_the_day(owned, _none, 56), {"fighter_id": "blaze", "skin_id": "phoenix"})


func test_no_skin_of_the_day_when_everything_is_owned_or_with_unlock_all() -> void:
	var owned: Array[String] = []
	for skin: Dictionary in Shop.skins():
		owned.append(Fighters.skin_key(skin["fighter_id"], skin["skin_id"]))
	assert_true(Shop.skin_of_the_day(owned, _none, 3).is_empty())
	assert_true(Shop.skin_of_the_day(_none_owned(), _unlock_all, 3).is_empty())


func test_buying_with_enough_credits() -> void:
	var result: Dictionary = Shop.try_buy(300, 300, _none)
	assert_eq(result, {"ok": true, "cost": 300, "missing": 0, "reason": ""})


func test_buying_without_enough_credits_says_how_many_are_missing() -> void:
	var result: Dictionary = Shop.try_buy(250, 600, _none)
	assert_false(result["ok"])
	assert_eq(result["cost"], 600)
	assert_eq(result["missing"], 350)
	assert_eq(result["reason"], Economy.REASON_CREDITS)


func test_buying_is_free_with_unlimited_credits() -> void:
	var result: Dictionary = Shop.try_buy(0, 1500, _unlimited)
	assert_true(result["ok"])
	assert_eq(result["missing"], 0)


func test_the_buy_text_by_result() -> void:
	assert_eq(Shop.buy_text(Shop.try_buy(300, 300, _none), _none), "Buy · 300 C")
	assert_eq(Shop.buy_text(Shop.try_buy(250, 600, _none), _none), "Need 350 more C")
	assert_eq(Shop.buy_text(Shop.try_buy(0, 1500, _unlimited), _unlimited), "Buy · free")


func _none_owned() -> Array[String]:
	return []
