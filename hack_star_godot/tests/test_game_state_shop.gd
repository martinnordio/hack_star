extends GutTest
## Buying skins and the skin of the day in `GameState` (spec 10, S4, S5, S6, S8, S9, S13, D6,
## D7): saved at once, kept when a hack ends.

const TEST_SAVE: String = "user://test/game_state_shop.json"
# 2025-11-08 16:00 UTC: with no time zone offset the local day number is 20400, so the skin of
# the day is the first of the 30 (Blaze Lava, Epic).
const START: int = 1_762_617_600

var _now: int = START
var _player_save_path: String = ""
var _changes: int = 0


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	GameState.utc_offset_minutes = 0
	_now = START
	GameState.clock = func() -> int: return _now


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


# A new game start: the sample progress, then the file.
func _restart() -> void:
	GameState.reset()
	GameState.utc_offset_minutes = 0
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


func _count_change() -> void:
	_changes += 1


func _daily_key() -> String:
	var pick: Dictionary = GameState.skin_of_the_day()
	return Fighters.skin_key(pick["fighter_id"], pick["skin_id"])


func test_buying_takes_the_price_and_makes_the_skin_owned() -> void:
	GameState.credits = 1000
	var result: Dictionary = GameState.buy_skin("rocko", "crystal")
	assert_true(result["ok"])
	assert_eq(result["cost"], 300)
	assert_eq(GameState.credits, 700)
	assert_true(GameState.owns_skin("rocko", "crystal"))
	assert_true(GameState.select("rocko", "crystal"))


func test_a_new_skin_is_bought_at_the_price_of_its_rarity_and_worn() -> void:
	GameState.credits = 1000
	var result: Dictionary = GameState.buy_skin("blaze", "shadow")
	assert_true(result["ok"])
	assert_eq(result["cost"], 200, "Super Rare")
	assert_eq(GameState.credits, 800)
	assert_true(GameState.owns_skin("blaze", "shadow"))
	assert_true(GameState.select("blaze", "shadow"))
	assert_eq(GameState.selected_skins["blaze"], "shadow")
	_restart()
	assert_true(GameState.owns_skin("blaze", "shadow"), "the new key is kept in the save")
	assert_eq(GameState.selected_skins["blaze"], "shadow")


func test_buying_with_too_few_credits_changes_nothing() -> void:
	GameState.credits = 100
	var result: Dictionary = GameState.buy_skin("rocko", "crystal")
	assert_false(result["ok"])
	assert_eq(result["reason"], Economy.REASON_CREDITS)
	assert_eq(result["missing"], 200)
	assert_eq(GameState.credits, 100)
	assert_false(GameState.owns_skin("rocko", "crystal"))
	assert_false(FileAccess.file_exists(TEST_SAVE))


func test_unknown_and_owned_skins_are_refused() -> void:
	GameState.credits = 5000
	assert_eq(GameState.buy_skin("blaze", "crystal")["reason"], GameState.REASON_UNKNOWN)
	assert_eq(GameState.buy_skin("nobody", "default")["reason"], GameState.REASON_UNKNOWN)
	assert_eq(GameState.buy_skin("blaze", "default")["reason"], GameState.REASON_OWNED)
	GameState.buy_skin("rocko", "crystal")
	assert_eq(GameState.buy_skin("rocko", "crystal")["reason"], GameState.REASON_OWNED)
	assert_eq(GameState.credits, 4700, "only the first buy was charged")


func test_the_skin_of_the_day_costs_the_daily_price_and_the_next_day_the_normal_price() -> void:
	assert_eq(_daily_key(), "blaze:lava")
	assert_eq(GameState.skin_price("blaze", "lava"), 210)
	assert_eq(GameState.skin_price("blaze", "phoenix"), 1500, "only one skin is of the day")
	_now += Shop.DAY_SECONDS
	assert_ne(_daily_key(), "blaze:lava")
	assert_eq(GameState.skin_price("blaze", "lava"), 300)
	GameState.credits = 250
	assert_eq(GameState.buy_skin("blaze", "lava")["missing"], 50)


func test_buying_the_skin_of_the_day_charges_the_daily_price() -> void:
	GameState.credits = 250
	var result: Dictionary = GameState.buy_skin("blaze", "lava")
	assert_true(result["ok"])
	assert_eq(result["cost"], 210)
	assert_eq(GameState.credits, 40)


func test_the_pick_stays_the_same_all_day_also_after_it_is_bought() -> void:
	GameState.credits = 1000
	GameState.buy_skin("blaze", "lava")
	_now += 7 * 3600
	assert_eq(_daily_key(), "blaze:lava", "an owned skin is still the one of the day")
	assert_eq(GameState.skin_of_the_day()["skin_id"], "lava")
	_now += Shop.DAY_SECONDS
	assert_ne(_daily_key(), "blaze:lava", "the next day picks among the skins left")


func test_the_day_changes_at_local_midnight() -> void:
	GameState.utc_offset_minutes = 480
	assert_ne(_daily_key(), "blaze:lava", "it is already the next day at UTC+8")
	GameState.utc_offset_minutes = -300
	assert_eq(_daily_key(), "blaze:lava")


func test_a_skin_of_a_locked_fighter_cannot_be_bought_until_the_fighter_is_unlocked() -> void:
	GameState.credits = 20000
	var result: Dictionary = GameState.buy_skin("pixel", "glitch")
	assert_false(result["ok"])
	assert_eq(result["reason"], GameState.REASON_LOCKED)
	assert_eq(GameState.credits, 20000)
	assert_false(GameState.owns_skin("pixel", "glitch"))
	assert_true(GameState.unlock("pixel")["ok"])
	var credits_after_unlock: int = GameState.credits
	assert_true(GameState.buy_skin("pixel", "glitch")["ok"])
	assert_eq(GameState.credits, credits_after_unlock - 1500)


func test_unlimited_credits_make_a_skin_free_and_keep_the_credits() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.credits = 0
	var result: Dictionary = GameState.buy_skin("blaze", "phoenix")
	assert_true(result["ok"])
	assert_eq(GameState.credits, 0)
	assert_true(GameState.owns_skin("blaze", "phoenix"))


func test_a_bought_skin_is_saved_and_comes_back_after_a_restart() -> void:
	GameState.credits = 1000
	GameState.buy_skin("rocko", "crystal")
	_restart()
	assert_true(GameState.owns_skin("rocko", "crystal"))
	assert_eq(GameState.credits, 700)
	assert_true(GameState.select("rocko", "crystal"))


func test_what_was_bought_with_a_hack_stays_when_it_ends() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.buy_skin("blaze", "phoenix")
	_now += Hacks.TIMED_SECONDS
	assert_true(GameState.expire_hacks())
	assert_true(GameState.owns_skin("blaze", "phoenix"))
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.buy_skin("rocko", "crystal")
	GameState.reset_hacks()
	assert_true(GameState.owns_skin("rocko", "crystal"))
	_restart()
	assert_true(GameState.owns_skin("blaze", "phoenix"))
	assert_true(GameState.owns_skin("rocko", "crystal"))


func test_skins_not_bought_are_not_owned_when_unlock_everything_ends() -> void:
	GameState.credits = 1000
	GameState.buy_skin("rocko", "crystal")
	GameState.activate_hack(Hacks.UNLOCK_ALL)
	assert_true(GameState.owns_skin("blaze", "phoenix"))
	assert_eq(GameState.buy_skin("blaze", "phoenix")["reason"], GameState.REASON_OWNED)
	_now += Hacks.TIMED_SECONDS
	assert_true(GameState.expire_hacks())
	assert_false(GameState.owns_skin("blaze", "phoenix"))
	assert_true(GameState.owns_skin("rocko", "crystal"))


func test_each_purchase_emits_progress_changed_once_and_a_refusal_none() -> void:
	GameState.progress_changed.connect(_count_change)
	_changes = 0
	GameState.credits = 400
	GameState.buy_skin("rocko", "crystal")
	assert_eq(_changes, 1)
	GameState.buy_skin("rocko", "crystal")
	GameState.buy_skin("blaze", "phoenix")
	GameState.buy_skin("blaze", "nothing")
	GameState.progress_changed.disconnect(_count_change)
	assert_eq(_changes, 1)
