extends GutTest
## The world fields per account, after a reset and in the save (spec 18 Step 14, S19, S21, D9).

const TEST_SAVE: String = "user://test/game_state_world_accounts.json"
const START: int = 1_764_000_000
const CODE_500: String = "7NDDADRT"
const CODE_1000: String = "258E5NGN"

var _now: int = START
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": 404, "body": ""}


func after_each() -> void:
	HackServer.fake_responder = Callable()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _restart() -> void:
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


func test_accounts_have_their_own_coins_worlds_and_codes() -> void:
	await GameState.redeem_code(CODE_500)
	GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	var first: String = Profile.current_id()
	var second: String = Profile.add_account("Second")["id"]
	assert_ne(first, second)
	assert_eq(GameState.worlds.coins, 0)
	assert_true(GameState.worlds.used_codes.is_empty())
	assert_false(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	var result: Dictionary = await GameState.redeem_code(CODE_500)
	assert_eq(result["status"], WorldCoinCodes.STATUS_WORLD_COINS)
	Profile.switch_to(first)
	assert_eq(GameState.worlds.coins, 0)
	assert_true(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	assert_true(GameState.worlds.used_codes.has(CODE_500))


func test_a_reset_resets_coins_worlds_and_codes() -> void:
	await GameState.redeem_code(CODE_1000)
	GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	GameState.worlds.choose(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	Profile.reset_current()
	assert_eq(GameState.worlds.coins, 0)
	assert_eq(GameState.worlds.steps_paid, 0)
	assert_true(GameState.worlds.unlocked.is_empty())
	assert_true(GameState.worlds.used_codes.is_empty())
	assert_eq(GameState.world, Worlds.CANYON)
	var again: Dictionary = await GameState.redeem_code(CODE_1000)
	assert_eq(again["status"], WorldCoinCodes.STATUS_WORLD_COINS)
	_restart()
	assert_eq(GameState.worlds.coins, 1_000)
	assert_eq(GameState.worlds.steps_paid, 0)


func test_everything_survives_save_and_load() -> void:
	for fighter_id: String in GameState.trophies:
		GameState.trophies[fighter_id] = 0
	GameState.worlds.coins = 0
	await GameState.redeem_code(CODE_1000)
	GameState.worlds.buy(Worlds.SKY_ISLANDS, WorldSizes.MEDIUM)
	GameState.worlds.choose(Worlds.SKY_ISLANDS, WorldSizes.MEDIUM)
	GameState.trophies["blaze"] = 495
	GameState.worlds.steps_paid = 0
	GameState.award_trophies("blaze", Match.Result.VICTORY)
	var expected_coins: int = GameState.worlds.coins
	var expected_steps: int = GameState.worlds.steps_paid
	assert_gt(expected_steps, 0)
	_restart()
	assert_eq(GameState.worlds.coins, expected_coins)
	assert_eq(GameState.worlds.steps_paid, expected_steps)
	assert_true(GameState.worlds.is_unlocked(Worlds.SKY_ISLANDS, WorldSizes.MEDIUM))
	assert_false(GameState.worlds.is_unlocked(Worlds.SKY_ISLANDS, WorldSizes.LARGE))
	assert_eq(GameState.worlds.used_codes[CODE_1000], START)
	assert_eq(GameState.world, Worlds.SKY_ISLANDS)
	assert_eq(GameState.world_size, WorldSizes.MEDIUM)


func test_the_choice_is_kept_per_account() -> void:
	GameState.worlds.coins = 500
	GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	assert_true(GameState.worlds.choose(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	var first: String = Profile.current_id()
	Profile.add_account("Second")
	assert_eq(GameState.world, Worlds.CANYON)
	assert_false(GameState.worlds.choose(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	Profile.switch_to(first)
	assert_eq(GameState.world, Worlds.LAVA_FORGE)
	assert_eq(GameState.world_size, WorldSizes.SMALL)


func test_a_second_tab_keeps_the_coins_it_earned_by_their_change() -> void:
	GameState.worlds.coins = 100
	GameState.save()
	var stored: Dictionary = AccountsData.from_json(FileAccess.get_file_as_string(TEST_SAVE), START)
	var other: Dictionary = stored["accounts"][0]["progress"]
	other["world_coins"] = 400
	other["steps_paid"] = 3
	stored["revision"] += 1
	GameState.worlds.coins += 50
	DirAccess.remove_absolute(TEST_SAVE)
	var file: FileAccess = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(AccountsData.to_json(stored))
	file.close()
	GameState.save()
	assert_eq(GameState.worlds.coins, 450)
	assert_eq(GameState.worlds.steps_paid, 3)
