extends GutTest

var _settings: MatchSettings
var _no_hacks: Array[String] = []
var _unlimited: Array[String] = [Hacks.INFINITE_CREDITS]
var _power22: Array[String] = [Hacks.POWER22]


func before_each() -> void:
	_settings = MatchSettings.new()


func test_unlock_prices_by_rarity() -> void:
	assert_eq(Economy.unlock_price("Rare"), 160)
	assert_eq(Economy.unlock_price("Super Rare"), 430)
	assert_eq(Economy.unlock_price("Epic"), 925)
	assert_eq(Economy.unlock_price("Mythic"), 1900)
	assert_eq(Economy.unlock_price("Legendary"), 3800)
	assert_eq(Economy.unlock_price("Common"), 0)


func test_every_rarity_has_a_price() -> void:
	for rarity: String in Rarity.NAMES:
		assert_gt(Economy.unlock_price(rarity), 0, rarity)


func test_upgrade_cost_is_20_times_the_level() -> void:
	assert_eq(Economy.upgrade_cost(1), 20)
	assert_eq(Economy.upgrade_cost(10), 200)
	assert_eq(Economy.upgrade_cost(21), 420)


func test_stats_of_power_1_11_and_22() -> void:
	assert_eq(Economy.stats(1), {"health": 3200, "damage": 480})
	assert_eq(Economy.stats(11), {"health": 6400, "damage": 960})
	assert_eq(Economy.stats(22), {"health": 9920, "damage": 1488})


func test_stats_of_the_bots_power_5() -> void:
	assert_eq(Economy.stats(5), {"health": 4480, "damage": 672})


func test_stats_below_power_1_count_as_power_1() -> void:
	assert_eq(Economy.stats(0), Economy.stats(1))


func test_stats_follow_the_fighter_type() -> void:
	assert_eq(Economy.stats(1, "tank"), {"health": 4640, "damage": 600})
	assert_eq(Economy.stats(1, "sharpshooter"), {"health": 2080, "damage": 456})
	assert_eq(Economy.stats(5, "speedy"), {"health": 4032, "damage": 538})
	assert_eq(Economy.stats(1, "spreader"), {"health": 3200, "damage": 480})
	assert_eq(Economy.stats(11, ""), {"health": 6400, "damage": 960})
	assert_eq(Economy.stats(11, "nobody"), Economy.stats(11))


func test_credits_per_result() -> void:
	assert_eq(Economy.credits_for(Match.Result.VICTORY, _settings), 100)
	assert_eq(Economy.credits_for(Match.Result.DEFEAT, _settings), 20)
	assert_eq(Economy.credits_for(Match.Result.TIME_UP, _settings), 20)
	assert_eq(Economy.credits_for(Match.Result.NONE, _settings), 0)


func test_credits_per_result_follow_the_settings() -> void:
	_settings.credits_per_win = 250
	_settings.credits_per_defeat = 5
	_settings.credits_per_time_up = 7
	assert_eq(Economy.credits_for(Match.Result.VICTORY, _settings), 250)
	assert_eq(Economy.credits_for(Match.Result.DEFEAT, _settings), 5)
	assert_eq(Economy.credits_for(Match.Result.TIME_UP, _settings), 7)


func test_power_of_is_limited_to_11_without_the_hack() -> void:
	assert_eq(Economy.power_of(7, _no_hacks), 7)
	assert_eq(Economy.power_of(15, _no_hacks), 11)
	assert_eq(Economy.power_of(15, _unlimited), 11)


func test_power_of_counts_levels_up_to_22_with_the_hack() -> void:
	assert_eq(Economy.power_of(15, _power22), 15)
	assert_eq(Economy.power_of(30, _power22), 22)
	assert_eq(Economy.power_of(0, _no_hacks), 1)


func test_unlock_with_enough_credits() -> void:
	var result: Dictionary = Economy.try_unlock(160, 160, _no_hacks)
	assert_eq(result, {"ok": true, "cost": 160, "missing": 0, "reason": ""})


func test_unlock_with_too_few_credits_says_how_many_are_missing() -> void:
	var result: Dictionary = Economy.try_unlock(120, 160, _no_hacks)
	assert_false(result["ok"])
	assert_eq(result["missing"], 40)
	assert_eq(result["cost"], 160)
	assert_eq(result["reason"], Economy.REASON_CREDITS)


func test_unlock_is_free_with_unlimited_credits() -> void:
	var result: Dictionary = Economy.try_unlock(0, 3800, _unlimited)
	assert_true(result["ok"])
	assert_eq(result["missing"], 0)


func test_upgrade_with_enough_and_too_few_credits() -> void:
	var enough: Dictionary = Economy.try_upgrade(20, 1, _no_hacks)
	assert_eq(enough, {"ok": true, "cost": 20, "missing": 0, "reason": ""})
	var short: Dictionary = Economy.try_upgrade(150, 10, _no_hacks)
	assert_false(short["ok"])
	assert_eq(short["cost"], 200)
	assert_eq(short["missing"], 50)
	assert_eq(short["reason"], Economy.REASON_CREDITS)


func test_upgrade_stops_at_11_without_the_hack() -> void:
	var result: Dictionary = Economy.try_upgrade(99999, 11, _no_hacks)
	assert_false(result["ok"])
	assert_eq(result["reason"], Economy.REASON_MAX_POWER)
	assert_true(Economy.try_upgrade(99999, 10, _no_hacks)["ok"])
	assert_eq(Economy.try_upgrade(99999, 15, _no_hacks)["reason"], Economy.REASON_MAX_POWER)


func test_upgrade_goes_up_to_22_with_the_power_22_hack() -> void:
	assert_true(Economy.try_upgrade(99999, 21, _power22)["ok"])
	var result: Dictionary = Economy.try_upgrade(99999, 22, _power22)
	assert_false(result["ok"])
	assert_eq(result["reason"], Economy.REASON_MAX_POWER)


func test_upgrade_is_free_with_unlimited_credits() -> void:
	var result: Dictionary = Economy.try_upgrade(0, 10, _unlimited)
	assert_true(result["ok"])
	assert_eq(result["cost"], 200)
	assert_eq(result["missing"], 0)


func test_max_power_is_reported_before_the_credits() -> void:
	assert_eq(Economy.try_upgrade(0, 11, _no_hacks)["reason"], Economy.REASON_MAX_POWER)
