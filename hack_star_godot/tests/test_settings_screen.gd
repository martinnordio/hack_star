extends GutTest
## The Settings screen (`scenes/settings.tscn`, spec 11, S2, S3, D9): the bot level and the
## number of bots as toggle buttons, saved at once and used by the next match.

const SETTINGS: PackedScene = preload("res://scenes/settings.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/settings_screen.json"
const NOW: int = 1_764_000_000
const ROWS: String = "Margin/Column/ContentScroll/Rows/"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _show_screen() -> Control:
	var screen: Control = autofree(SETTINGS.instantiate())
	add_child(screen)
	return screen


func _level(screen: Control, level_id: String) -> Button:
	return screen.get_node(ROWS + "LevelRow/%sButton" % level_id.capitalize())


func _count(screen: Control, count: int) -> Button:
	return screen.get_node(ROWS + "CountRow/Count%dButton" % count)


# The ids of the buttons that are pressed in a row.
func _pressed_in(row: Node) -> Array[String]:
	var pressed: Array[String] = []
	for button: Button in row.get_children():
		if button.button_pressed:
			pressed.append(button.name)
	return pressed


func _saved_settings() -> Dictionary:
	var text: String = FileAccess.get_file_as_string(TEST_SAVE)
	return SaveData.from_json(text, NOW)["progress"]["settings"]


func test_it_shows_easy_and_three_bots_by_default() -> void:
	var screen: Control = _show_screen()
	assert_eq(_pressed_in(screen.get_node(ROWS + "LevelRow")), ["EasyButton"])
	assert_eq(_pressed_in(screen.get_node(ROWS + "CountRow")), ["Count3Button"])
	assert_eq(screen.get_node("Margin/Column/ChoiceLabel").text, "Easy · 3 bots")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Settings")


func test_it_has_three_levels_and_one_to_five_bots() -> void:
	var screen: Control = _show_screen()
	assert_eq(screen.get_node(ROWS + "LevelRow").get_child_count(), 3)
	assert_eq(screen.get_node(ROWS + "CountRow").get_child_count(), 5)
	assert_eq(_level(screen, "medium").text, "Medium")
	assert_eq(_count(screen, 5).text, "5")


func test_it_shows_the_saved_choice() -> void:
	GameState.match_settings.bot_level = "hard"
	GameState.match_settings.bot_count = 5
	var screen: Control = _show_screen()
	assert_true(_level(screen, "hard").button_pressed)
	assert_true(_count(screen, 5).button_pressed)
	assert_eq(screen.get_node("Margin/Column/ChoiceLabel").text, "Hard · 5 bots")


func test_a_tap_changes_the_settings_and_the_save_file_at_once() -> void:
	var opened: Dictionary = await UiInput.open(self, SETTINGS)
	var screen: Control = opened["screen"]
	UiInput.click(opened["viewport"], _level(screen, "hard"))
	assert_eq(GameState.match_settings.bot_level, "hard")
	assert_eq(_saved_settings(), {"bot_level": "hard", "bot_count": 3})
	UiInput.touch(opened["viewport"], _count(screen, 1))
	assert_eq(GameState.match_settings.bot_count, 1)
	assert_eq(_saved_settings(), {"bot_level": "hard", "bot_count": 1})
	assert_eq(screen.get_node("Margin/Column/ChoiceLabel").text, "Hard · 1 bot")
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)


func test_exactly_one_level_and_one_count_are_pressed_at_a_time() -> void:
	var opened: Dictionary = await UiInput.open(self, SETTINGS)
	var screen: Control = opened["screen"]
	for level_id: String in ["medium", "hard", "easy"]:
		UiInput.click(opened["viewport"], _level(screen, level_id))
		assert_eq(
			_pressed_in(screen.get_node(ROWS + "LevelRow")), ["%sButton" % level_id.capitalize()]
		)
	for count: int in [5, 2, 2]:
		UiInput.click(opened["viewport"], _count(screen, count))
		assert_eq(_pressed_in(screen.get_node(ROWS + "CountRow")), ["Count%dButton" % count])
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)


func test_a_change_from_another_tab_moves_the_pressed_buttons() -> void:
	var screen: Control = _show_screen()
	GameState.match_settings.bot_level = "medium"
	GameState.match_settings.bot_count = 4
	GameState.progress_changed.emit()
	assert_eq(_pressed_in(screen.get_node(ROWS + "LevelRow")), ["MediumButton"])
	assert_eq(_pressed_in(screen.get_node(ROWS + "CountRow")), ["Count4Button"])
	assert_eq(screen.get_node("Margin/Column/ChoiceLabel").text, "Medium · 4 bots")


func test_the_home_settings_button_opens_the_screen() -> void:
	GameState.entrance_played = true
	var opened: Dictionary = await UiInput.open(self, load("res://scenes/home.tscn"))
	var button: Control = opened["screen"].get_node(
		"Margin/Column/Body/Controls/MoreRow/SettingsButton"
	)
	UiInput.click(opened["viewport"], button)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.SETTINGS)
	await UiInput.close(self, shown)


func test_the_choice_reaches_the_next_match() -> void:
	var opened: Dictionary = await UiInput.open(self, SETTINGS)
	UiInput.click(opened["viewport"], _count(opened["screen"], 2))
	var speeds: Dictionary[String, float] = {}
	for level_id: String in ["hard", "easy"]:
		UiInput.click(opened["viewport"], _level(opened["screen"], level_id))
		var arena: MatchArena = autofree(MATCH_SCENE.instantiate())
		arena.rng.seed = 7
		add_child(arena)
		assert_eq(arena.bots().size(), 2, "two bots")
		speeds[level_id] = arena.bots()[0].speed_per_second
	assert_gt(speeds["hard"], speeds["easy"], "the level reaches the bots")
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
