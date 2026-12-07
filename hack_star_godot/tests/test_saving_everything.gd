extends GutTest
## Everything the player owns or chooses is saved when it is changed (spec 17 Step 8, S10, S11,
## S12; D13): each change is made through the public operation, then the file is read back by a
## fresh start (`reset` + `load_saved`) with no `save()` call in the test.

const SETTINGS: PackedScene = preload("res://scenes/settings.tscn")
const TEST_SAVE: String = "user://test/saving_everything.json"
const LEGACY_SAVE: String = "user://test/saving_everything_legacy.json"
const START: int = 1_764_000_000
const ROWS: String = "Margin/Column/ContentScroll/Rows"

var _now: int = START
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	DirAccess.remove_absolute(LEGACY_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	DirAccess.remove_absolute(LEGACY_SAVE)
	GameState.legacy_save_path = ""
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


# The game closed and opened again: the sample progress, then the file.
func _restart() -> void:
	var clock: Callable = GameState.clock
	GameState.reset()
	GameState.clock = clock
	GameState.load_saved()


func _look(head: int = 4, body: int = 3, hands: int = 2, legs: int = 1) -> Dictionary:
	return {
		"type": "thrower",
		"main": "e8322b",
		"second": "39d353",
		"head": head,
		"body": body,
		"hands": hands,
		"legs": legs,
	}


func _skin_look() -> Dictionary:
	return {"main": "39d353", "second": "ff5fa8", "head": 3, "body": 4, "hands": 1, "legs": 2}


func _write_text(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_a_hack_is_kept() -> void:
	assert_true(GameState.activate_hack(Hacks.INFINITE_CREDITS))
	assert_true(GameState.activate_hack(Hacks.POWER22))
	_restart()
	assert_true(GameState.has_hack(Hacks.INFINITE_CREDITS))
	assert_true(GameState.has_hack(Hacks.POWER22))
	assert_eq(GameState.hack_until[Hacks.INFINITE_CREDITS], START + Hacks.TIMED_SECONDS)


func test_a_bought_skin_and_the_credits_it_cost_are_kept() -> void:
	GameState.credits = 100_000
	var skin: String = Fighters.get_fighter("blaze")["skins"][1]["id"]
	assert_true(GameState.buy_skin("blaze", skin)["ok"])
	var credits: int = GameState.credits
	assert_lt(credits, 100_000)
	_restart()
	assert_true(GameState.owned_skins.has(Fighters.skin_key("blaze", skin)))
	assert_eq(GameState.credits, credits)


func test_the_chosen_fighter_and_skin_are_kept() -> void:
	var skin: String = Fighters.get_fighter("rocko")["skins"][1]["id"]
	GameState.credits = 100_000
	GameState.buy_skin("rocko", skin)
	assert_true(GameState.select("rocko", skin))
	_restart()
	assert_eq(GameState.selected_fighter, "rocko")
	assert_eq(GameState.selected_skins["rocko"], skin)


func test_an_unlock_and_an_upgrade_are_kept() -> void:
	GameState.credits = 100_000
	assert_false(GameState.is_unlocked("pixel"))
	assert_true(GameState.unlock("pixel")["ok"])
	var power: int = GameState.power_levels["blaze"]
	assert_true(GameState.upgrade("blaze")["ok"])
	var credits: int = GameState.credits
	_restart()
	assert_true(GameState.is_unlocked("pixel"))
	assert_eq(GameState.power_levels["blaze"], power + 1)
	assert_eq(GameState.credits, credits)


func test_credits_and_trophies_earned_are_kept() -> void:
	var credits: int = GameState.credits
	GameState.earn_credits(123)
	GameState.award_trophies("blaze", Match.Result.VICTORY)
	_restart()
	assert_eq(GameState.credits, credits + 123)
	assert_eq(GameState.trophies["blaze"], SampleProgress.TROPHIES["blaze"] + 10)


func test_a_created_fighter_with_its_parts_is_kept() -> void:
	assert_true(Profile.create_fighter("Zap", _look())["ok"])
	_restart()
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.created[0]["name"], "Zap")
	assert_eq(GameState.created[0]["look"], _look())
	assert_true(Fighters.is_created("custom"))
	assert_eq(Fighters.get_fighter("custom")["look"], _look())
	assert_eq(GameState.power_levels["custom"], Economy.MIN_POWER)
	GameState.credits = 100_000
	assert_true(Profile.change_fighter("custom", "Zap II", _look(0, 1, 0, 2))["ok"])
	_restart()
	assert_eq(GameState.created[0]["name"], "Zap II")
	assert_eq(GameState.created[0]["look"], _look(0, 1, 0, 2))


func test_a_skin_and_the_worn_skin_are_kept_and_a_deleted_one_is_gone() -> void:
	Profile.create_fighter("Zap", _look())
	assert_true(Profile.add_skin("custom", _skin_look())["ok"])
	assert_true(Profile.add_skin("custom", _skin_look())["ok"])
	assert_true(GameState.select("custom", "s2"))
	_restart()
	var ids: Array = GameState.created[0]["skins"].map(
		func(s: Dictionary) -> String: return s["id"]
	)
	assert_eq(ids, ["s1", "s2"])
	assert_eq(GameState.created[0]["skins"][0]["look"], _skin_look())
	assert_eq(GameState.selected_fighter, "custom")
	assert_eq(GameState.selected_skins["custom"], "s2")
	assert_true(Profile.delete_skin("custom", "s2")["ok"])
	_restart()
	assert_eq(GameState.created[0]["skins"].size(), 1)
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)


func test_the_bot_level_and_count_chosen_in_the_settings_are_kept() -> void:
	var screen: Control = autofree(SETTINGS.instantiate())
	add_child(screen)
	await wait_process_frames(1)
	(screen.get_node(ROWS + "/LevelRow/HardButton") as Button).pressed.emit()
	(screen.get_node(ROWS + "/CountRow/Count5Button") as Button).pressed.emit()
	_restart()
	assert_eq(GameState.match_settings.bot_level, "hard")
	assert_eq(GameState.match_settings.bot_count, 5)


func test_the_language_is_kept() -> void:
	assert_true(Profile.set_language("it"))
	_restart()
	assert_eq(GameState.language, "it")
	assert_eq(Strings.language, "it")


func test_a_rename_is_kept() -> void:
	assert_true(Profile.rename_account(Profile.current_id(), "Mattia")["ok"])
	_restart()
	assert_eq(Profile.current_name(), "Mattia")


func test_a_new_account_and_a_switch_are_kept() -> void:
	GameState.credits = 777
	var first: String = Profile.current_id()
	_now += 1
	var added: Dictionary = Profile.add_account("Luca")
	assert_true(added["ok"])
	_restart()
	assert_eq(Profile.account_names(), ["Player 1", "Luca"])
	assert_eq(Profile.current_id(), added["id"], "the new account is the current one")
	assert_true(Profile.switch_to(first))
	_restart()
	assert_eq(Profile.current_id(), first, "the switch is kept")
	assert_eq(GameState.credits, 777)


func test_a_save_of_spec_15_loads_with_the_same_look_and_no_skins() -> void:
	var created: Dictionary = {
		"id": "custom",
		"name": "Zap",
		"look": _look(2, 1, 0, 0),
		"skins": [],
		"rev": 2,
	}
	var progress: Dictionary = {
		"created": [created],
		"trophies": {"custom": 40},
		"power_levels": {"custom": 4},
		"unlocked": ["blaze", "custom"],
		"selected_fighter": "custom",
	}
	SaveFiles.write(TEST_SAVE, progress, {}, 5)
	GameState.load_saved()
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.created[0]["look"], _look(2, 1, 0, 0))
	assert_eq(GameState.created[0]["skins"], [])
	assert_eq(GameState.selected_fighter, "custom")
	assert_eq(GameState.trophies["custom"], 40)
	assert_eq(GameState.power_levels["custom"], 4)
	assert_eq(CreatedFighters.look_code(GameState.created[0]["look"]).length(), 16)
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)


func test_a_version_1_2_and_3_file_still_loads() -> void:
	var progress: Dictionary = {
		"credits": 321, "trophies": {"blaze": 1300}, "unlocked": ["blaze", "pixel"]
	}
	var v1: String = '{"version": 1, "hacks": ["power22"]}'
	var v2: String = JSON.stringify({"version": 2, "hacks": ["power22"], "progress": progress})
	var hacks: Dictionary[String, int] = {"power22": Hacks.FOREVER}
	var v3: String = SaveData.to_json(hacks, progress, 3)
	var files: Dictionary = {1: v1, 2: v2, 3: v3}
	for version: int in files:
		DirAccess.remove_absolute(TEST_SAVE)
		_write_text(LEGACY_SAVE, files[version])
		GameState.reset()
		GameState.clock = func() -> int: return _now
		GameState.legacy_save_path = LEGACY_SAVE
		GameState.load_saved()
		GameState.legacy_save_path = ""
		var label: String = "version %d" % version
		assert_true(GameState.has_hack(Hacks.POWER22), label)
		assert_eq(GameState.accounts.size(), 1, label)
		if version > 1:
			assert_eq(GameState.credits, 321, label)
			assert_eq(GameState.trophies["blaze"], 1300, label)
			assert_true(GameState.is_unlocked("pixel"), label)
		else:
			assert_eq(GameState.credits, SampleProgress.CREDITS, label)
		assert_eq(FileAccess.get_file_as_string(LEGACY_SAVE), files[version], label)
