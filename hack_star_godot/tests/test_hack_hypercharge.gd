extends GutTest
## The HYPERCHARGE hack: typed or scanned, 3 days, saved, shown, reset, and what it changes
## (spec 12, S5, S11, D3).

const HACK_SCREEN: PackedScene = preload("res://scenes/hack_screen.tscn")
const TEST_SAVE: String = "user://test/hack_hypercharge.json"
const LIST_PATH: String = "Margin/Column/Scroll/Content/ActiveList"
const BODY: String = '{"id": "hypercharge", "code": "HYPERCHARGE", "name": "Hypercharge"}'
const START: int = 1_764_000_000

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
		return {"status": 200, "body": BODY}


func after_each() -> void:
	HackServer.fake_responder = Callable()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _show_screen() -> Control:
	var screen: Control = autofree(HACK_SCREEN.instantiate())
	add_child(screen)
	return screen


func _listed(screen: Control) -> Array[String]:
	var texts: Array[String] = []
	for row: Control in screen.get_node(LIST_PATH).get_children():
		texts.append((row.get_node("Title") as Label).text)
	return texts


func test_the_code_typed_in_lower_case_turns_the_hack_on() -> void:
	var result: Dictionary = await GameState.redeem_code(" hypercharge ")
	assert_eq(result["status"], HackServer.STATUS_OK)
	assert_true(GameState.has_hack(Hacks.HYPERCHARGE))


func test_the_scanned_link_turns_the_hack_on() -> void:
	var code: String = Hacks.code_from_scan("http://localhost:8060/?hack=hypercharge")
	assert_eq(code, "HYPERCHARGE")
	await GameState.redeem_code(code)
	assert_true(GameState.has_hack(Hacks.HYPERCHARGE))


func test_it_is_saved_in_the_hacks_of_the_account_and_read_back() -> void:
	GameState.activate_hack(Hacks.HYPERCHARGE)
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	assert_eq(int(data["version"]), AccountsData.VERSION)
	var saved: Array = data["accounts"][0]["hacks"]
	assert_eq(saved.size(), 1)
	assert_eq(saved[0]["id"], "hypercharge")
	assert_eq(int(saved[0]["until"]), START + Hacks.TIMED_SECONDS)
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()
	assert_eq(GameState.active_hacks, [Hacks.HYPERCHARGE] as Array[String])
	assert_eq(GameState.hack_until[Hacks.HYPERCHARGE], START + Hacks.TIMED_SECONDS)


func test_it_lasts_three_days() -> void:
	assert_eq(Hacks.duration_seconds(Hacks.HYPERCHARGE), 3 * Hacks.DAY_SECONDS)
	assert_true(Hacks.is_timed(Hacks.HYPERCHARGE))
	assert_eq(Hacks.until_for(Hacks.HYPERCHARGE, START), START + 3 * Hacks.DAY_SECONDS)


func test_the_hack_screen_shows_its_name_and_time_left() -> void:
	GameState.activate_hack(Hacks.HYPERCHARGE)
	var screen: Control = _show_screen()
	assert_eq(_listed(screen), ["Hypercharge · 3 days left"])
	_now += Hacks.DAY_SECONDS
	screen._refresh()
	assert_eq(_listed(screen), ["Hypercharge · 2 days left"])


func test_entering_it_again_starts_new_three_days() -> void:
	GameState.activate_hack(Hacks.HYPERCHARGE)
	_now += 2 * Hacks.DAY_SECONDS
	assert_true(GameState.activate_hack(Hacks.HYPERCHARGE))
	assert_eq(GameState.hack_until[Hacks.HYPERCHARGE], _now + Hacks.TIMED_SECONDS)
	assert_eq(GameState.active_hacks.count(Hacks.HYPERCHARGE), 1)


func test_it_turns_off_by_itself_after_three_days() -> void:
	GameState.activate_hack(Hacks.HYPERCHARGE)
	_now = START + Hacks.TIMED_SECONDS - 1
	assert_false(GameState.expire_hacks())
	assert_true(GameState.has_hack(Hacks.HYPERCHARGE))
	_now = START + Hacks.TIMED_SECONDS
	assert_true(GameState.expire_hacks())
	assert_false(GameState.has_hack(Hacks.HYPERCHARGE))


func test_reset_all_hacks_turns_it_off() -> void:
	GameState.activate_hack(Hacks.HYPERCHARGE)
	GameState.activate_hack(Hacks.POWER22)
	GameState.reset_hacks()
	assert_false(GameState.has_hack(Hacks.HYPERCHARGE))
	assert_eq(Hacks.super_charge_gain(GameState.active_hacks), 1.0)


func test_the_effects_are_three_times_charge_and_every_super_a_hypercharge() -> void:
	var with_hack: Array[String] = [Hacks.HYPERCHARGE]
	var without: Array[String] = []
	assert_eq(Hacks.super_charge_gain(with_hack), 3.0)
	assert_eq(Hacks.super_charge_gain(without), 1.0)
	assert_true(Hacks.always_hypercharge(with_hack))
	assert_false(Hacks.always_hypercharge(without))


func test_the_other_hacks_change_neither_effect() -> void:
	var others: Array[String] = [Hacks.INFINITE_CREDITS, Hacks.UNLOCK_ALL, Hacks.POWER22]
	assert_eq(Hacks.super_charge_gain(others), 1.0)
	assert_false(Hacks.always_hypercharge(others))
	var only: Array[String] = [Hacks.HYPERCHARGE]
	assert_eq(Hacks.max_power(only), Hacks.NORMAL_MAX_POWER)
	assert_eq(Hacks.credits_amount(321, only), "321")
	assert_false(Hacks.is_fighter_unlocked("luna", [] as Array[String], only))
