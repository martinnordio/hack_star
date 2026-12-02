extends GutTest
## The world coins in `GameState` (spec 18 Step 14, S8–S10, S13, S15, S19, S21, D9, D12): earning
## per 500 trophies, buying worlds and sizes, the world-coin codes, per account, saved.

const TEST_SAVE: String = "user://test/game_state_worlds.json"
const START: int = 1_764_000_000
const CODE_500: String = "7NDDADRT"
const CODE_1000: String = "258E5NGN"

var _now: int = START
var _player_save_path: String = ""
var _server_calls: int = 0
var _changes: int = 0


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	_now = START
	_server_calls = 0
	GameState.clock = func() -> int: return _now
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		_server_calls += 1
		return {"status": 404, "body": ""}
	_set_total(0)


func after_each() -> void:
	HackServer.fake_responder = Callable()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


# Every fighter at 0 trophies except Blaze, who has `total`; the steps of it count as paid, 0 coins.
func _set_total(total: int) -> void:
	for fighter_id: String in GameState.trophies:
		GameState.trophies[fighter_id] = 0
	GameState.trophies["blaze"] = total
	GameState.worlds.steps_paid = total / WorldCoins.STEP_TROPHIES
	GameState.worlds.coins = 0


func _restart() -> void:
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


func _win() -> Dictionary:
	return GameState.award_trophies("blaze", Match.Result.VICTORY)


func _count_change() -> void:
	_changes += 1


func test_a_new_game_starts_with_no_world_coins() -> void:
	GameState.reset()
	assert_eq(GameState.worlds.coins, 0)
	assert_eq(GameState.world, Worlds.CANYON)
	assert_eq(GameState.world_size, WorldSizes.SMALL)


func test_crossing_500_pays_250_once_and_the_reward_has_it() -> void:
	_set_total(495)
	var reward: Dictionary = _win()
	assert_eq(reward["world_coins"], 250)
	assert_eq(GameState.worlds.coins, 250)
	assert_eq(GameState.worlds.steps_paid, 1)
	var next: Dictionary = _win()
	assert_false(next.has("world_coins"))
	assert_eq(GameState.worlds.coins, 250)


func test_a_step_pays_once_after_a_fall_and_a_rise() -> void:
	_set_total(495)
	_win()
	GameState.trophies["blaze"] = 490
	_win()
	assert_eq(GameState.trophies["blaze"], 500)
	assert_eq(GameState.worlds.coins, 250)


func test_a_jump_over_two_steps_pays_both() -> void:
	_set_total(0)
	GameState.trophies["blaze"] = 1_000
	GameState.worlds.steps_paid = 0
	var reward: Dictionary = _win()
	assert_eq(reward["world_coins"], 500)
	assert_eq(GameState.worlds.steps_paid, 2)


func test_a_defeat_without_a_new_step_pays_nothing() -> void:
	_set_total(100)
	var reward: Dictionary = GameState.award_trophies("blaze", Match.Result.DEFEAT)
	assert_false(reward.has("world_coins"))
	assert_eq(GameState.worlds.coins, 0)


func test_the_total_counts_every_fighter() -> void:
	_set_total(0)
	GameState.trophies["rocko"] = 495
	GameState.worlds.steps_paid = 0
	var reward: Dictionary = _win()
	assert_eq(reward["world_coins"], 250)


func test_match_rewards_put_the_coins_into_the_last_result() -> void:
	_set_total(495)
	var settings: MatchSettings = MatchSettings.new()
	var last: Dictionary = MatchRewards.give(Match.Result.VICTORY, 1, "blaze", "default", settings)
	assert_eq(last["world_coins"], 250)
	assert_eq(GameState.last_result["world_coins"], 250)
	var again: Dictionary = MatchRewards.give(Match.Result.VICTORY, 1, "blaze", "default", settings)
	assert_false(again.has("world_coins"))


func test_a_purchase_takes_the_coins_and_unlocks_at_once() -> void:
	GameState.worlds.coins = 2_000
	assert_true(GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)["ok"])
	assert_eq(GameState.worlds.coins, 1_500)
	assert_true(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	assert_false(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.MEDIUM))
	assert_true(GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.MEDIUM)["ok"])
	assert_eq(GameState.worlds.coins, 1_250)
	assert_true(GameState.worlds.buy(Worlds.MOON_BASE, WorldSizes.MEDIUM)["ok"])
	assert_eq(GameState.worlds.coins, 500)
	assert_true(GameState.worlds.is_unlocked(Worlds.MOON_BASE, WorldSizes.SMALL))
	assert_true(GameState.worlds.buy(Worlds.MINI_CITY, WorldSizes.SMALL)["ok"])
	assert_eq(GameState.worlds.coins, 0)


func test_a_whole_package_costs_1000_and_a_free_worlds_next_size_250() -> void:
	GameState.worlds.coins = 1_250
	assert_true(GameState.worlds.buy(Worlds.CRYSTAL_CAVES, WorldSizes.LARGE)["ok"])
	assert_eq(GameState.worlds.coins, 250)
	assert_true(GameState.worlds.buy(Worlds.CANYON, WorldSizes.MEDIUM)["ok"])
	assert_eq(GameState.worlds.coins, 0)
	assert_true(GameState.worlds.is_unlocked(Worlds.CANYON, WorldSizes.MEDIUM))


func test_too_few_coins_refuse_with_the_missing_amount_and_change_nothing() -> void:
	GameState.worlds.coins = 300
	var result: Dictionary = GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	assert_false(result["ok"])
	assert_eq(result["reason"], WorldCoins.REASON_COINS)
	assert_eq(result["missing"], 200)
	assert_eq(GameState.worlds.coins, 300)
	assert_false(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	var owned: Dictionary = GameState.worlds.buy(Worlds.CANYON, WorldSizes.SMALL)
	assert_eq(owned["reason"], WorldCoins.REASON_OWNED)
	assert_eq(GameState.worlds.coins, 300)


func test_infinite_credits_give_no_world_coins_and_no_free_world() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	assert_eq(GameState.worlds.coins, 0)
	var result: Dictionary = GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	assert_false(result["ok"])
	assert_eq(result["missing"], 500)
	GameState.credits = 99_999
	assert_false(GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)["ok"])


func test_unlock_all_unlocks_no_world_or_size() -> void:
	GameState.activate_hack(Hacks.UNLOCK_ALL)
	assert_false(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	assert_false(GameState.worlds.is_unlocked(Worlds.CANYON, WorldSizes.MEDIUM))
	assert_false(GameState.worlds.choose(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	assert_eq(GameState.world, Worlds.CANYON)


func test_a_choice_that_is_not_unlocked_changes_nothing() -> void:
	assert_false(GameState.worlds.choose(Worlds.CANYON, WorldSizes.LARGE))
	assert_false(GameState.worlds.choose("nowhere", WorldSizes.SMALL))
	assert_eq(GameState.world, Worlds.CANYON)
	assert_eq(GameState.world_size, WorldSizes.SMALL)
	assert_true(GameState.worlds.choose(Worlds.NEON_DOCKS, WorldSizes.SMALL))
	assert_eq(GameState.world, Worlds.NEON_DOCKS)


func test_progress_changed_is_emitted_for_a_purchase_a_code_and_a_choice_only() -> void:
	GameState.progress_changed.connect(_count_change)
	_changes = 0
	GameState.worlds.coins = 500
	GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	assert_eq(_changes, 1)
	GameState.worlds.buy(Worlds.MINI_CITY, WorldSizes.SMALL)
	assert_eq(_changes, 1)
	await GameState.redeem_code(CODE_500)
	assert_eq(_changes, 2)
	await GameState.redeem_code(CODE_500)
	assert_eq(_changes, 2)
	GameState.worlds.choose(Worlds.NEON_DOCKS, WorldSizes.SMALL)
	assert_eq(_changes, 3)
	GameState.progress_changed.disconnect(_count_change)


func test_a_purchase_is_saved_at_once() -> void:
	GameState.worlds.coins = 500
	GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	_restart()
	assert_eq(GameState.worlds.coins, 0)
	assert_true(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
