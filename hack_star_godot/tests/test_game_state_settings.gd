extends GutTest
## The bot level and the number of bots are saved with the progress (spec 11, S3, D6, D7).

const TEST_SAVE: String = "user://test/game_state_settings.json"

var _player_save_path: String = ""
var _progress_changes: int = 0


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	_progress_changes = 0


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _restart() -> void:
	GameState.reset()
	GameState.load_saved()


func _on_progress_changed() -> void:
	_progress_changes += 1


func test_the_choice_comes_back_after_a_restart() -> void:
	GameState.match_settings.bot_level = "hard"
	GameState.match_settings.bot_count = 5
	GameState.save()
	_restart()
	assert_eq(GameState.match_settings.bot_level, "hard")
	assert_eq(GameState.match_settings.bot_count, 5)


func test_an_account_without_settings_leaves_easy_and_three_bots() -> void:
	SaveFiles.write(TEST_SAVE, {"credits": 50}, {}, 4)
	_restart()
	assert_eq(GameState.credits, 50)
	assert_eq(GameState.match_settings.bot_level, "easy")
	assert_eq(GameState.match_settings.bot_count, 3)


func test_a_count_above_the_screens_limit_in_the_file_is_ignored() -> void:
	SaveFiles.write(TEST_SAVE, {"settings": {"bot_level": "medium", "bot_count": 8}})
	_restart()
	assert_eq(GameState.match_settings.bot_level, "medium")
	assert_eq(GameState.match_settings.bot_count, 3)


func test_sync_from_store_takes_the_choice_another_tab_saved() -> void:
	GameState.save()
	SaveFiles.write(TEST_SAVE, {"settings": {"bot_level": "hard", "bot_count": 2}}, {}, 9)
	GameState.progress_changed.connect(_on_progress_changed)
	assert_true(GameState.sync_from_store())
	GameState.progress_changed.disconnect(_on_progress_changed)
	assert_eq(GameState.match_settings.bot_level, "hard")
	assert_eq(GameState.match_settings.bot_count, 2)
	assert_eq(_progress_changes, 1)


func test_a_merge_keeps_this_games_choice() -> void:
	GameState.match_settings.bot_level = "medium"
	GameState.match_settings.bot_count = 4
	SaveFiles.write(
		TEST_SAVE, {"credits": 7, "settings": {"bot_level": "hard", "bot_count": 1}}, {}, 9
	)
	GameState.save()
	assert_eq(GameState.match_settings.bot_level, "medium")
	assert_eq(GameState.match_settings.bot_count, 4)
	_restart()
	assert_eq(GameState.match_settings.bot_level, "medium")
	assert_eq(GameState.match_settings.bot_count, 4)


func test_reset_gives_the_defaults() -> void:
	GameState.match_settings.bot_level = "hard"
	GameState.match_settings.bot_count = 5
	GameState.reset()
	assert_eq(GameState.match_settings.bot_level, MatchSettings.BOT_LEVEL)
	assert_eq(GameState.match_settings.bot_count, MatchSettings.BOT_COUNT)
