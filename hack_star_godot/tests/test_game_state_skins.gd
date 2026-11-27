extends GutTest
## Owned skins in `GameState` (spec 10, S1, S8, S9, S13, D3, D5, D13, D14).

const GAME_STATE: GDScript = preload("res://scenes/autoload/game_state.gd")
const TEST_SAVE: String = "user://test/game_state_skins.json"
const START: int = 1_764_000_000

var _now: int = START
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


# A new game start: the sample progress, then the file.
func _restart() -> void:
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


func _open_tab() -> Node:
	var tab: Node = autofree(GAME_STATE.new())
	tab.reset()
	tab.save_path = TEST_SAVE
	tab.clock = func() -> int: return _now
	tab.load_saved()
	return tab


func test_a_new_game_owns_only_the_default_skins() -> void:
	assert_eq(GameState.owned_skins, [])
	assert_true(GameState.owns_skin("blaze", "default"))
	assert_false(GameState.owns_skin("blaze", "lava"))


func test_a_bought_skin_is_owned() -> void:
	GameState.owned_skins.append(Fighters.skin_key("blaze", "lava"))
	assert_true(GameState.owns_skin("blaze", "lava"))
	assert_false(GameState.owns_skin("blaze", "phoenix"))
	assert_false(GameState.owns_skin("rocko", "crystal"))


func test_unlock_everything_owns_every_skin_without_writing_it() -> void:
	GameState.activate_hack(Hacks.UNLOCK_ALL)
	for entry: Dictionary in Shop.skins():
		assert_true(GameState.owns_skin(entry["fighter_id"], entry["skin_id"]))
	assert_eq(GameState.owned_skins, [])
	GameState.reset_hacks()
	assert_false(GameState.owns_skin("blaze", "lava"))


func test_select_refuses_a_skin_that_is_not_owned_and_accepts_an_owned_one() -> void:
	assert_false(GameState.select("blaze", "lava"))
	assert_eq(GameState.selected_skins["blaze"], Fighters.DEFAULT_SKIN)
	GameState.owned_skins.append(Fighters.skin_key("blaze", "lava"))
	assert_true(GameState.select("blaze", "lava"))
	assert_eq(GameState.selected_skins[GameState.selected_fighter], "lava")
	assert_true(GameState.select("blaze", Fighters.DEFAULT_SKIN))


func test_the_owned_skins_are_saved_and_come_back_after_a_restart() -> void:
	GameState.owned_skins.append(Fighters.skin_key("blaze", "lava"))
	GameState.owned_skins.append(Fighters.skin_key("rocko", "crystal"))
	GameState.save()
	_restart()
	assert_eq(GameState.owned_skins, ["blaze:lava", "rocko:crystal"])
	assert_true(GameState.owns_skin("rocko", "crystal"))


func test_a_file_from_before_the_shop_keeps_the_skin_it_had_chosen() -> void:
	var file: FileAccess = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(
		(
			'{"version": 3, "revision": 5, "hacks": [], "progress": {"selected_fighter": "rocko", '
			+ '"selected_skins": {"rocko": "crystal", "blaze": "lava"}}}'
		)
	)
	file.close()
	_restart()
	assert_true(GameState.owns_skin("rocko", "crystal"))
	assert_true(GameState.owns_skin("blaze", "lava"))
	assert_eq(GameState.selected_skins["rocko"], "crystal")
	assert_eq(GameState.selected_skins["blaze"], "lava")


func test_two_tabs_join_their_owned_skins() -> void:
	var first: Node = _open_tab()
	var second: Node = _open_tab()
	second.owned_skins.append(Fighters.skin_key("turbo", "neon"))
	second.save()
	first.owned_skins.append(Fighters.skin_key("blaze", "lava"))
	first.save()
	var stored: Dictionary = SaveData.from_json(FileAccess.get_file_as_string(TEST_SAVE), _now)
	assert_eq(stored["progress"]["owned_skins"], ["blaze:lava", "turbo:neon"])
	assert_true(first.owns_skin("turbo", "neon"))


func test_sync_reads_the_skins_the_other_tab_bought() -> void:
	var first: Node = _open_tab()
	var second: Node = _open_tab()
	second.owned_skins.append(Fighters.skin_key("rocko", "crystal"))
	second.save()
	assert_false(first.owns_skin("rocko", "crystal"))
	assert_true(first.sync_from_store())
	assert_true(first.owns_skin("rocko", "crystal"))


func test_a_skin_worn_only_under_the_hack_is_default_again_when_it_ends() -> void:
	GameState.owned_skins.append(Fighters.skin_key("rocko", "crystal"))
	GameState.activate_hack(Hacks.UNLOCK_ALL)
	assert_true(GameState.select("rocko", "crystal"))
	assert_true(GameState.select("blaze", "phoenix"))
	_now += Hacks.TIMED_SECONDS
	assert_true(GameState.expire_hacks())
	assert_eq(GameState.selected_skins["blaze"], Fighters.DEFAULT_SKIN)
	assert_eq(GameState.selected_skins["rocko"], "crystal", "a bought skin stays")
	assert_true(GameState.owns_skin("rocko", "crystal"))


func test_resetting_the_hacks_puts_a_skin_not_bought_back_to_default() -> void:
	GameState.owned_skins.append(Fighters.skin_key("rocko", "crystal"))
	GameState.activate_hack(Hacks.UNLOCK_ALL)
	GameState.select("rocko", "crystal")
	GameState.select("blaze", "lava")
	GameState.reset_hacks()
	assert_eq(GameState.selected_skins["blaze"], Fighters.DEFAULT_SKIN)
	assert_eq(GameState.selected_skins["rocko"], "crystal")
	var saved: Dictionary = SaveData.from_json(FileAccess.get_file_as_string(TEST_SAVE), _now)
	assert_eq(saved["progress"]["selected_skins"]["blaze"], Fighters.DEFAULT_SKIN)


func test_a_game_started_after_the_hack_ended_does_not_wear_a_skin_not_owned() -> void:
	GameState.activate_hack(Hacks.UNLOCK_ALL)
	GameState.select("blaze", "lava")
	_now += Hacks.TIMED_SECONDS + 60
	_restart()
	assert_false(GameState.has_hack(Hacks.UNLOCK_ALL))
	assert_eq(GameState.selected_skins["blaze"], Fighters.DEFAULT_SKIN)
