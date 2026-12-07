extends GutTest
## The rules of world coins (spec 18, Step 11; S9–S13, D10): `WorldCoins`, pure, with no hacks.

var _none: Dictionary[String, int] = {}


func after_each() -> void:
	GameState.reset_hacks()


func test_a_step_of_500_trophies_pays_250_coins() -> void:
	assert_eq(WorldCoins.steps_to_pay(499, 0), {"steps": 0, "coins": 0, "steps_paid": 0})
	assert_eq(WorldCoins.steps_to_pay(500, 0), {"steps": 1, "coins": 250, "steps_paid": 1})
	assert_eq(WorldCoins.steps_to_pay(1240, 0), {"steps": 2, "coins": 500, "steps_paid": 2})


func test_a_jump_over_two_steps_pays_both() -> void:
	assert_eq(WorldCoins.steps_to_pay(1500, 1), {"steps": 2, "coins": 500, "steps_paid": 3})
	assert_eq(WorldCoins.steps_to_pay(2000, 0)["coins"], 1000)


func test_the_total_falling_and_rising_again_pays_nothing_twice() -> void:
	var paid: int = WorldCoins.steps_to_pay(1000, 0)["steps_paid"]
	assert_eq(paid, 2)
	var fallen: Dictionary = WorldCoins.steps_to_pay(480, paid)
	assert_eq(fallen["coins"], 0)
	assert_eq(fallen["steps_paid"], 2, "the paid step stays")
	var risen: Dictionary = WorldCoins.steps_to_pay(1000, fallen["steps_paid"])
	assert_eq(risen["coins"], 0)
	assert_eq(WorldCoins.steps_to_pay(1500, risen["steps_paid"])["coins"], 250)


func test_nonsense_totals_pay_nothing() -> void:
	assert_eq(WorldCoins.steps_to_pay(-300, 0)["coins"], 0)
	assert_eq(WorldCoins.steps_to_pay(900, -4), {"steps": 1, "coins": 250, "steps_paid": 1})


func test_an_old_save_gets_250_coins_for_each_step_it_already_reached() -> void:
	assert_eq(WorldCoins.legacy_coins(1240), 500)
	assert_eq(WorldCoins.legacy_coins(499), 0)
	assert_eq(WorldCoins.legacy_coins(500), 250)
	assert_eq(WorldCoins.legacy_coins(-10), 0)


func test_the_free_worlds_are_unlocked_in_small_only() -> void:
	for world_id: String in ["canyon", "jungle_ruins", "neon_docks"]:
		assert_eq(WorldCoins.highest(_none, world_id), 0, world_id)
		assert_true(WorldCoins.is_unlocked(_none, world_id, "small"), world_id)
		assert_false(WorldCoins.is_unlocked(_none, world_id, "medium"), world_id)
		assert_false(WorldCoins.is_unlocked(_none, world_id, "large"), world_id)
		assert_true(Worlds.is_unlocked(world_id, "small", _none), world_id)
	for world_id: String in ["lava_forge", "moon_base"]:
		assert_eq(WorldCoins.highest(_none, world_id), -1, world_id)
		assert_false(WorldCoins.is_unlocked(_none, world_id, "small"), world_id)
		assert_false(Worlds.is_unlocked(world_id, "small", _none), world_id)
	assert_eq(WorldCoins.highest(_none, "moon"), -1, "an unknown world")
	assert_false(WorldCoins.is_unlocked(_none, "canyon", "huge"), "an unknown size")


func test_a_locked_world_is_bought_in_a_package() -> void:
	assert_eq(WorldCoins.price(_none, "lava_forge", "small"), 500)
	assert_eq(WorldCoins.price(_none, "lava_forge", "medium"), 750)
	assert_eq(WorldCoins.price(_none, "lava_forge", "large"), 1000)
	var small: Dictionary = WorldCoins.try_buy(2000, _none, "lava_forge", "small")
	assert_true(small["ok"])
	assert_eq(small["cost"], 500)
	assert_eq(small["coins"], 1500)
	assert_eq(small["unlocked"], {"lava_forge": 0})
	var medium: Dictionary = WorldCoins.try_buy(2000, _none, "lava_forge", "medium")
	assert_eq(medium["coins"], 1250)
	assert_eq(medium["unlocked"], {"lava_forge": 1})
	var large: Dictionary = WorldCoins.try_buy(1000, _none, "lava_forge", "large")
	assert_true(large["ok"])
	assert_eq(large["coins"], 0)
	assert_true(WorldCoins.is_unlocked(large["unlocked"], "lava_forge", "small"))
	assert_true(WorldCoins.is_unlocked(large["unlocked"], "lava_forge", "medium"))
	assert_true(WorldCoins.is_unlocked(large["unlocked"], "lava_forge", "large"))


func test_the_next_size_of_an_owned_world_costs_250() -> void:
	var owned: Dictionary[String, int] = {"mini_city": 0}
	assert_eq(WorldCoins.price(owned, "mini_city", "medium"), 250)
	var medium: Dictionary = WorldCoins.try_buy(300, owned, "mini_city", "medium")
	assert_true(medium["ok"])
	assert_eq(medium["coins"], 50)
	assert_eq(medium["unlocked"], {"mini_city": 1})
	assert_eq(WorldCoins.price(medium["unlocked"], "mini_city", "large"), 250)
	assert_true(WorldCoins.try_buy(250, medium["unlocked"], "mini_city", "large")["ok"])


func test_a_free_world_buys_its_bigger_sizes_for_250_each() -> void:
	assert_eq(WorldCoins.price(_none, "canyon", "medium"), 250)
	var medium: Dictionary = WorldCoins.try_buy(250, _none, "canyon", "medium")
	assert_true(medium["ok"])
	assert_eq(medium["coins"], 0)
	assert_eq(medium["unlocked"], {"canyon": 1})
	assert_true(WorldCoins.is_unlocked(medium["unlocked"], "canyon", "small"))
	assert_true(WorldCoins.is_unlocked(medium["unlocked"], "canyon", "medium"))
	assert_false(WorldCoins.is_unlocked(medium["unlocked"], "canyon", "large"))
	assert_eq(WorldCoins.price(medium["unlocked"], "canyon", "large"), 250)


func test_large_needs_medium_on_an_owned_world() -> void:
	var owned: Dictionary[String, int] = {"neon_docks": 0}
	assert_eq(WorldCoins.price(owned, "neon_docks", "large"), WorldCoins.NO_PRICE)
	var result: Dictionary = WorldCoins.try_buy(5000, owned, "neon_docks", "large")
	assert_false(result["ok"])
	assert_eq(result["reason"], WorldCoins.REASON_NEEDS_PREVIOUS)
	assert_eq(result["coins"], 5000)
	assert_eq(result["unlocked"], owned)
	var free: Dictionary = WorldCoins.try_buy(5000, _none, "canyon", "large")
	assert_eq(free["reason"], WorldCoins.REASON_NEEDS_PREVIOUS, "also on a free world")


func test_something_already_unlocked_cannot_be_bought_again() -> void:
	var owned: Dictionary[String, int] = {"lava_forge": 1}
	for pair: Array in [["canyon", "small"], ["lava_forge", "small"], ["lava_forge", "medium"]]:
		var target: Dictionary = WorldCoins.try_buy(5000, owned, pair[0], pair[1])
		assert_false(target["ok"], str(pair))
		assert_eq(target["reason"], WorldCoins.REASON_OWNED, str(pair))
		assert_eq(target["coins"], 5000, str(pair))
		assert_eq(WorldCoins.price(owned, pair[0], pair[1]), WorldCoins.NO_PRICE, str(pair))


func test_too_few_coins_say_how_many_more_are_needed() -> void:
	var result: Dictionary = WorldCoins.try_buy(120, _none, "sky_islands", "small")
	assert_false(result["ok"])
	assert_eq(result["reason"], WorldCoins.REASON_COINS)
	assert_eq(result["cost"], 500)
	assert_eq(result["missing"], 380)
	assert_eq(result["coins"], 120)
	assert_eq(result["unlocked"], {})
	var next_size: Dictionary = WorldCoins.try_buy(249, _none, "canyon", "medium")
	assert_eq(next_size["missing"], 1)
	assert_true(WorldCoins.try_buy(500, _none, "sky_islands", "small")["ok"], "exactly enough")


func test_a_refusal_changes_nothing() -> void:
	var owned: Dictionary[String, int] = {"lava_forge": 0}
	var before: Dictionary[String, int] = owned.duplicate()
	for target: Array in [["moon_base", "large"], ["lava_forge", "large"], ["moon", "small"]]:
		var result: Dictionary = WorldCoins.try_buy(100, owned, target[0], target[1])
		assert_false(result["ok"], str(target))
		assert_eq(result["coins"], 100, str(target))
		assert_eq(result["unlocked"], before, str(target))
	assert_eq(WorldCoins.try_buy(100, owned, "lava_forge", "huge")["reason"], "unknown")
	assert_eq(WorldCoins.try_buy(100, owned, "moon", "small")["reason"], "unknown")
	assert_eq(owned, before, "the argument is never changed")


func test_a_purchase_leaves_the_argument_alone() -> void:
	var owned: Dictionary[String, int] = {}
	var result: Dictionary = WorldCoins.try_buy(500, owned, "moon_base", "small")
	assert_true(result["ok"])
	assert_eq(owned, {})
	assert_eq(result["unlocked"], {"moon_base": 0})


func test_the_hacks_have_no_effect_on_world_coins() -> void:
	var owned: Dictionary[String, int] = {"mini_city": 0}
	var before: Array = [
		WorldCoins.steps_to_pay(1240, 1),
		WorldCoins.legacy_coins(1240),
		WorldCoins.highest(owned, "mini_city"),
		WorldCoins.is_unlocked(owned, "moon_base", "small"),
		WorldCoins.price(owned, "moon_base", "large"),
		WorldCoins.try_buy(100, owned, "moon_base", "small"),
	]
	assert_true(GameState.activate_hack(Hacks.UNLOCK_ALL))
	assert_true(GameState.activate_hack(Hacks.INFINITE_CREDITS))
	var after: Array = [
		WorldCoins.steps_to_pay(1240, 1),
		WorldCoins.legacy_coins(1240),
		WorldCoins.highest(owned, "mini_city"),
		WorldCoins.is_unlocked(owned, "moon_base", "small"),
		WorldCoins.price(owned, "moon_base", "large"),
		WorldCoins.try_buy(100, owned, "moon_base", "small"),
	]
	assert_eq(after, before)
	assert_false(WorldCoins.is_unlocked(_none, "moon_base", "small"), "UNLOCK_ALL opens no world")
	assert_false(WorldCoins.try_buy(100, _none, "moon_base", "small")["ok"], "credits buy nothing")
