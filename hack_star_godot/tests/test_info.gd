extends GutTest

const INFO: PackedScene = preload("res://scenes/info.tscn")
const ROWS_PATH: String = "Margin/Column/Scroll/Rows"


func after_each() -> void:
	GameState.show_fps = false


func _show_info() -> Control:
	var screen: Control = autofree(INFO.instantiate())
	add_child(screen)
	return screen


func test_how_to_play_comes_first_then_one_row_per_word_in_order() -> void:
	var rows: Node = _show_info().get_node(ROWS_PATH)
	var sections: Array[Dictionary] = ControlsHelp.how_to_play()
	var words: Array[Dictionary] = Vocabulary.list()
	assert_eq(rows.get_child_count(), sections.size() + words.size() + 2)
	assert_eq((rows.get_child(0) as Label).text, "How to play")
	for index: int in sections.size():
		var row: Node = rows.get_child(1 + index)
		assert_eq(row.get_node("Word").text, sections[index]["title"])
		assert_eq(row.get_node("Meaning").text, sections[index]["text"])
	var words_at: int = sections.size() + 1
	assert_eq((rows.get_child(words_at) as Label).text, "Words")
	for index: int in words.size():
		var row: Node = rows.get_child(words_at + 1 + index)
		var entry: Dictionary = words[index]
		assert_eq(row.get_node("Word").text, entry["word"])
		assert_eq(row.get_node("Meaning").text, entry["meaning"])


func test_words_are_bold_and_meanings_wrap() -> void:
	var row: Node = _show_info().get_node(ROWS_PATH).get_child(2)
	var word: Label = row.get_node("Word")
	assert_eq(word.theme_type_variation, &"WordLabel")
	assert_gt(word.get_theme_constant("outline_size"), 0, "the theme makes the word bold")
	assert_eq(row.get_node("Meaning").get_theme_constant("outline_size"), 0)
	var meaning: Label = row.get_node("Meaning")
	assert_eq(meaning.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)
	assert_eq(meaning.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART)


func test_back_goes_home_by_click_and_by_touch() -> void:
	for use_touch: bool in [false, true]:
		var opened: Dictionary = await UiInput.open(self, INFO)
		var back: Control = opened["screen"].get_node("Margin/Column/Header/BackButton")
		if use_touch:
			UiInput.touch(opened["viewport"], back)
		else:
			UiInput.click(opened["viewport"], back)
		var shown: Node = await UiInput.settle(self, opened)
		assert_eq(shown.scene_file_path, Screens.HOME, "Back opens home (touch: %s)" % use_touch)
		await UiInput.close(self, shown)


func test_the_fps_switch_turns_the_play_test_fps_on_by_click_and_off_by_touch() -> void:
	GameState.show_fps = false
	var opened: Dictionary = await UiInput.open(self, INFO)
	var switch: CheckButton = opened["screen"].get_node("Margin/Column/FpsSwitch")
	assert_eq(switch.text, "Show FPS (play-test)")
	assert_false(switch.button_pressed, "off by default")
	UiInput.click(opened["viewport"], switch)
	assert_true(GameState.show_fps, "a click turns it on")
	UiInput.touch(opened["viewport"], switch)
	assert_false(GameState.show_fps, "a touch turns it off")
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
