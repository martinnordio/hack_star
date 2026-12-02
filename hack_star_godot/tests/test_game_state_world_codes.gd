extends GutTest
## `GameState.redeem_code` with world-coin codes (spec 18 Step 14, S10, S15, D11, D12): checked in
## the game, never by the server, once per 30 days per account.

const TEST_SAVE: String = "user://test/game_state_world_codes.json"
const START: int = 1_764_000_000
const CODE_500: String = "7NDDADRT"
const CODE_1000: String = "258E5NGN"

var _now: int = START
var _player_save_path: String = ""
var _server_calls: int = 0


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


func after_each() -> void:
	HackServer.fake_responder = Callable()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func test_a_world_coin_code_adds_its_coins_and_the_server_is_not_asked() -> void:
	var result: Dictionary = await GameState.redeem_code(CODE_500)
	assert_eq(result["status"], WorldCoinCodes.STATUS_WORLD_COINS)
	assert_eq(result["coins"], 500)
	assert_eq(GameState.worlds.coins, 500)
	assert_eq(GameState.worlds.used_codes[CODE_500], START)
	assert_eq(_server_calls, 0)
	var big: Dictionary = await GameState.redeem_code("  " + CODE_1000.to_lower() + " ")
	assert_eq(big["coins"], 1_000)
	assert_eq(GameState.worlds.coins, 1_500)


func test_a_world_coin_code_gives_no_hack_and_no_credits() -> void:
	var credits: int = GameState.credits
	await GameState.redeem_code(CODE_500)
	assert_eq(GameState.credits, credits)
	assert_true(GameState.active_hacks.is_empty())


func test_the_second_use_is_refused_with_the_date() -> void:
	await GameState.redeem_code(CODE_500)
	_now += 30 * Hacks.DAY_SECONDS - 3_600
	var result: Dictionary = await GameState.redeem_code(CODE_500)
	assert_eq(result["status"], WorldCoinCodes.STATUS_WAIT)
	assert_eq(result["until"], START + 30 * Hacks.DAY_SECONDS)
	assert_eq(GameState.worlds.coins, 500)


func test_the_code_works_again_after_30_days() -> void:
	await GameState.redeem_code(CODE_500)
	_now += 30 * Hacks.DAY_SECONDS
	var result: Dictionary = await GameState.redeem_code(CODE_500)
	assert_eq(result["status"], WorldCoinCodes.STATUS_WORLD_COINS)
	assert_eq(GameState.worlds.coins, 1_000)
	assert_eq(GameState.worlds.used_codes[CODE_500], _now)


func test_a_server_code_still_goes_to_the_server() -> void:
	var result: Dictionary = await GameState.redeem_code("NOTACODE")
	assert_eq(result["status"], HackServer.STATUS_UNKNOWN)
	assert_eq(_server_calls, 1)
