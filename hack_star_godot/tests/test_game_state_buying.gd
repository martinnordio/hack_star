extends GutTest
## Unlocking, upgrading and earning credits in `GameState` (spec 09, S3, S4, S7, S8, S9, S13, D4,
## D5): saved at once, kept when a hack ends.

const TEST_SAVE: String = "user://test/game_state_buying.json"
const START: int = 1_764_000_000

var _now: int = START
var _player_save_path: String = ""
var _changes: int = 0


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _locked_fighter() -> String:
	for fighter_id: String in Fighters.ids():
		if not fighter_id in Fighters.start_unlocked():
			return fighter_id
	return ""


func _price(fighter_id: String) -> int:
	return Economy.unlock_price(Fighters.get_fighter(fighter_id)["rarity"])


# A new game start: the sample progress, then the file.
func _restart() -> void:
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


func _count_change() -> void:
	_changes += 1


func test_unlock_takes_the_price_and_unlocks() -> void:
	var fighter_id: String = _locked_fighter()
	GameState.credits = _price(fighter_id) + 30
	var result: Dictionary = GameState.unlock(fighter_id)
	assert_true(result["ok"])
	assert_eq(result["cost"], _price(fighter_id))
	assert_eq(GameState.credits, 30)
	assert_true(GameState.unlocked.has(fighter_id))
	assert_true(GameState.select(fighter_id, Fighters.DEFAULT_SKIN))


func test_unlock_with_too_few_credits_changes_nothing() -> void:
	var fighter_id: String = _locked_fighter()
	GameState.credits = _price(fighter_id) - 40
	var result: Dictionary = GameState.unlock(fighter_id)
	assert_false(result["ok"])
	assert_eq(result["reason"], Economy.REASON_CREDITS)
	assert_eq(result["missing"], 40)
	assert_eq(GameState.credits, _price(fighter_id) - 40)
	assert_false(GameState.is_unlocked(fighter_id))
	assert_false(FileAccess.file_exists(TEST_SAVE))


func test_unlock_refuses_an_unlocked_or_unknown_fighter() -> void:
	var before: int = GameState.credits
	assert_eq(GameState.unlock("blaze")["reason"], GameState.REASON_UNLOCKED)
	assert_eq(GameState.unlock("nobody")["reason"], GameState.REASON_UNKNOWN)
	assert_eq(GameState.credits, before)
	assert_eq(GameState.unlocked, Fighters.start_unlocked())


func test_upgrade_takes_20_times_the_level() -> void:
	GameState.power_levels["blaze"] = 7
	GameState.credits = 500
	var result: Dictionary = GameState.upgrade("blaze")
	assert_true(result["ok"])
	assert_eq(result["cost"], 140)
	assert_eq(GameState.power_levels["blaze"], 8)
	assert_eq(GameState.credits, 360)


func test_upgrade_with_too_few_credits_changes_nothing() -> void:
	GameState.power_levels["blaze"] = 7
	GameState.credits = 100
	var result: Dictionary = GameState.upgrade("blaze")
	assert_false(result["ok"])
	assert_eq(result["missing"], 40)
	assert_eq(GameState.power_levels["blaze"], 7)
	assert_eq(GameState.credits, 100)


func test_upgrade_refuses_a_locked_fighter() -> void:
	var fighter_id: String = _locked_fighter()
	GameState.credits = 5000
	assert_eq(GameState.upgrade(fighter_id)["reason"], GameState.REASON_LOCKED)
	assert_eq(GameState.power_levels[fighter_id], 1)
	assert_eq(GameState.credits, 5000)


func test_upgrade_stops_at_11_and_goes_on_to_22_with_power_22() -> void:
	GameState.credits = 100000
	GameState.power_levels["blaze"] = 11
	assert_eq(GameState.upgrade("blaze")["reason"], Economy.REASON_MAX_POWER)
	assert_eq(GameState.power_levels["blaze"], 11)
	GameState.activate_hack(Hacks.POWER22)
	GameState.power_levels["blaze"] = 21
	assert_true(GameState.upgrade("blaze")["ok"])
	assert_eq(GameState.power_levels["blaze"], 22)
	assert_eq(GameState.upgrade("blaze")["reason"], Economy.REASON_MAX_POWER)
	assert_eq(GameState.power_levels["blaze"], 22)


func test_unlimited_credits_make_buying_free_and_keep_the_credits() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	var fighter_id: String = _locked_fighter()
	GameState.credits = 0
	assert_true(GameState.unlock(fighter_id)["ok"])
	assert_true(GameState.upgrade(fighter_id)["ok"])
	assert_eq(GameState.credits, 0)
	assert_eq(GameState.power_levels[fighter_id], 2)
	assert_true(GameState.unlocked.has(fighter_id))


func test_earn_credits_adds_and_never_goes_below_zero() -> void:
	GameState.credits = 50
	GameState.earn_credits(100)
	assert_eq(GameState.credits, 150)
	GameState.earn_credits(-1000)
	assert_eq(GameState.credits, 0)


func test_earn_credits_grows_the_hidden_credits_with_unlimited_credits() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.credits = 500
	GameState.earn_credits(20)
	assert_eq(GameState.credits, 520)
	assert_eq(Hacks.credits_amount(GameState.credits, GameState.active_hacks), "∞")


func test_buying_and_earning_are_saved_and_come_back_after_a_restart() -> void:
	var fighter_id: String = _locked_fighter()
	GameState.credits = _price(fighter_id) + 400
	GameState.unlock(fighter_id)
	GameState.upgrade("blaze")
	GameState.earn_credits(100)
	var expected_credits: int = GameState.credits
	_restart()
	assert_true(GameState.unlocked.has(fighter_id))
	assert_eq(GameState.power_levels["blaze"], 8)
	assert_eq(GameState.credits, expected_credits)


func test_buying_and_earning_emit_progress_changed() -> void:
	GameState.progress_changed.connect(_count_change)
	_changes = 0
	GameState.credits = 5000
	GameState.unlock(_locked_fighter())
	GameState.upgrade("blaze")
	GameState.earn_credits(20)
	GameState.upgrade("nobody")
	GameState.progress_changed.disconnect(_count_change)
	assert_eq(_changes, 3)


func test_what_was_bought_with_a_hack_stays_when_it_ends() -> void:
	var fighter_id: String = _locked_fighter()
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.activate_hack(Hacks.POWER22)
	GameState.unlock(fighter_id)
	GameState.power_levels["blaze"] = 12
	GameState.upgrade("blaze")
	_now += Hacks.TIMED_SECONDS
	assert_true(GameState.expire_hacks())
	assert_true(GameState.unlocked.has(fighter_id))
	assert_eq(GameState.power_levels["blaze"], 13)
	GameState.reset_hacks()
	assert_true(GameState.unlocked.has(fighter_id))
	assert_true(GameState.is_unlocked(fighter_id))
	assert_eq(GameState.power_levels["blaze"], 13)
	_restart()
	assert_true(GameState.unlocked.has(fighter_id))
	assert_eq(GameState.power_levels["blaze"], 13)


func test_a_level_above_11_counts_as_11_until_power_22_is_on_again() -> void:
	GameState.power_levels["blaze"] = 15
	assert_eq(GameState.power_of("blaze"), 11)
	assert_eq(Hacks.power_amount(GameState.power_of("blaze"), GameState.active_hacks), "11 / 11")
	GameState.activate_hack(Hacks.POWER22)
	assert_eq(GameState.power_of("blaze"), 15)
	GameState.reset_hacks()
	assert_eq(GameState.power_of("blaze"), 11)
	assert_eq(GameState.power_levels["blaze"], 15)
	GameState.activate_hack(Hacks.POWER22)
	assert_eq(GameState.power_of("blaze"), 15)


func test_power_amount_clamps_a_saved_level_above_the_limit() -> void:
	var none: Array[String] = []
	var power: Array[String] = [Hacks.POWER22]
	assert_eq(Hacks.power_amount(15, none), "11 / 11")
	assert_eq(Hacks.power_amount(15, power), "15 / 22")
