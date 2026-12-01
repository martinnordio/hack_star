extends GutTest
## The device block in `GameState` (spec 17 D11): saved with everything else, shared by every
## account, merged between tabs.

const GAME_STATE: GDScript = preload("res://scenes/autoload/game_state.gd")
const TEST_SAVE: String = "user://test/game_state_device.json"
const START: int = 1_764_000_000


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	GameState.save_path = TEST_SAVE


func after_each() -> void:
	GameState.reset()
	GameState.save_path = "user://hack_star_accounts.json"


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)


# A tab opened now: the sample progress, then the store.
func _open_tab() -> Node:
	var tab: Node = autofree(GAME_STATE.new())
	tab.reset()
	tab.save_path = TEST_SAVE
	tab.clock = func() -> int: return START
	tab.load_saved()
	return tab


func _reload() -> void:
	GameState.reset()
	GameState.save_path = TEST_SAVE
	GameState.load_saved()


func test_a_new_game_has_the_defaults() -> void:
	assert_eq(GameState.device, DeviceSettings.defaults())
	GameState.load_saved()
	assert_eq(GameState.device, DeviceSettings.defaults())


func test_a_save_and_reload_keeps_the_block() -> void:
	GameState.device = DeviceSettings.with_music(GameState.device, false, "funked-up")
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	var expected: Dictionary = GameState.device.duplicate(true)
	GameState.save()
	_reload()
	assert_eq(GameState.device, expected)


func test_reset_puts_the_defaults_back() -> void:
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	GameState.reset()
	assert_eq(GameState.device, DeviceSettings.defaults())


func test_a_file_without_the_block_loads_with_the_defaults_and_the_same_account() -> void:
	SaveFiles.write(TEST_SAVE, {"credits": 77}, {}, 3, "de")
	var text: String = FileAccess.get_file_as_string(TEST_SAVE)
	var data: Dictionary = JSON.parse_string(text)
	data.erase("device")
	var file: FileAccess = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_reload()
	assert_eq(GameState.device, DeviceSettings.defaults())
	assert_eq(GameState.credits, 77)
	assert_eq(GameState.language, "de")
	assert_eq(Accounts.find(GameState.accounts, "a1")["name"], Accounts.FIRST_NAME)


func test_a_switch_of_account_keeps_the_block() -> void:
	GameState.load_saved()
	Profile.add_account("Mia")
	GameState.device = DeviceSettings.with_music(GameState.device, false, "abc")
	GameState.save()
	var expected: Dictionary = GameState.device.duplicate(true)
	assert_true(Profile.switch_to(Accounts.FIRST_ID))
	assert_eq(GameState.device, expected)
	_reload()
	assert_eq(GameState.device, expected)


func test_resetting_the_current_account_keeps_the_block() -> void:
	GameState.load_saved()
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	GameState.save()
	var expected: Dictionary = GameState.device.duplicate(true)
	Profile.reset_current()
	assert_eq(GameState.device, expected)
	_reload()
	assert_eq(GameState.device, expected)


func test_a_higher_stored_block_replaces_this_tabs_after_sync() -> void:
	var first: Node = _open_tab()
	var second: Node = _open_tab()
	second.device = DeviceSettings.with_music(second.device, false, "abc")
	second.save()
	assert_true(first.sync_from_store())
	assert_eq(first.device, second.device)


func test_a_lower_stored_block_does_not_replace_this_tabs() -> void:
	var first: Node = _open_tab()
	var second: Node = _open_tab()
	first.device = DeviceSettings.with_developer(first.device, true)
	first.device = DeviceSettings.with_music(first.device, false, "mine")
	var mine: Dictionary = first.device.duplicate(true)
	first.save()
	second.award_trophies("blaze", Match.Result.VICTORY)
	assert_true(first.sync_from_store())
	assert_eq(first.device, mine)
	assert_eq(second.device, mine, "the other tab took the higher block when it saved")


func test_a_tab_that_never_touched_the_block_does_not_overwrite_another_tabs_choice() -> void:
	var first: Node = _open_tab()
	var second: Node = _open_tab()
	second.device = DeviceSettings.with_developer(second.device, true)
	second.save()
	first.award_trophies("blaze", Match.Result.VICTORY)
	assert_true(first.device["developer"])
	var stored: Dictionary = SaveFiles.read_book(TEST_SAVE, START)
	assert_true(stored["device"]["developer"])
