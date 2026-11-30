extends GutTest
## The creator screen (`scenes/creator.tscn`, spec 15 Step 10, D18; S8, S21, S24, S25, S27, S34):
## the title, the price chip and the button agree, every tap changes the preview's look, Create and
## Save changes go through `Profile`, the texts follow the language, and the screen fits the five
## sizes. Headless, so the layout is checked with rectangles instead of a screenshot.

const CREATOR: PackedScene = preload("res://scenes/creator.tscn")
const TEST_SAVE: String = "user://test/creator_screen.json"
const MIN_BUTTON_HEIGHT: float = 44.0
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
const HEADER: String = "Margin/Column/Header/"
const BODY: String = "Margin/Column/Body/"
const ROWS: String = "Margin/Column/Body/Scroll/Rows/"
const FOOTER: String = "Margin/Column/Footer/"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _content_size(window_size: Vector2i) -> Vector2:
	return Vector2(window_size) / UiScale.total(Vector2(window_size), _base_size())


func _show_in_viewport(size: Vector2i) -> Array:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var root: Node = CREATOR.instantiate()
	viewport.add_child(root)
	await wait_process_frames(2)
	return [viewport, root]


func _assert_inside(control: Control, visible_rect: Rect2, label: String) -> void:
	var rect: Rect2 = control.get_global_rect()
	assert_true(visible_rect.encloses(rect), "%s %s is inside %s" % [label, rect, visible_rect])


func _assert_button_sizes(node: Node, scale: float, label: String) -> void:
	for child: Node in node.get_children():
		_assert_button_sizes(child, scale, label)
	var button: Button = node as Button
	if button != null and button.is_visible_in_tree():
		assert_gte(button.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s tall" % [label, button.name])


func _look(main: String = CreatedFighters.COLORS[4]) -> Dictionary:
	var look: Dictionary = CreatedFighters.default_look("thrower")
	look["main"] = main
	return look


func _open(viewed: String = "") -> Dictionary:
	GameState.viewed_fighter = viewed
	return await UiInput.open(self, CREATOR)


# Brings a control of the scrolling page into view, then waits for the scroll to settle.
func _reveal(screen: Control, control: Control) -> void:
	screen.get_node(BODY + "Scroll").ensure_control_visible(control)
	await wait_process_frames(2)


func _type_name(screen: Control, text: String) -> void:
	var edit: LineEdit = screen.get_node(ROWS + "NameEdit")
	edit.text = text
	edit.text_changed.emit(text)


func _finish(opened: Dictionary) -> Node:
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
	return shown


func test_it_fits_every_size_and_the_buttons_are_big_enough() -> void:
	var paths: Array[String] = [
		HEADER + "BackButton",
		HEADER + "Title",
		HEADER + "CreditsChip",
		BODY + "StageFrame",
		BODY + "StageFrame/FighterStage",
		BODY + "Scroll",
		FOOTER + "PriceChip",
		FOOTER + "SaveButton",
	]
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var screen: Control = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		for path: String in paths:
			_assert_inside(screen.get_node(path), visible_rect, "%s %s" % [label, path])
		var stage: Control = screen.get_node(BODY + "StageFrame/FighterStage")
		assert_gt(stage.size.x, 100.0, "%s the preview is visible" % label)
		assert_gt(stage.size.y, 80.0, "%s the preview is visible" % label)
		var scroll: ScrollContainer = screen.get_node(BODY + "Scroll")
		var rows: Control = scroll.get_node("Rows")
		assert_lte(rows.size.x, scroll.size.x + 0.5, "%s the choices fit the width" % label)
		for row_name: String in ["TypeRow", "MainRow", "SecondRow", "HeadRow", "BodyRow"]:
			var row: Control = rows.get_node(row_name)
			assert_lte(
				row.get_global_rect().end.x, visible_rect.end.x + 0.5, "%s %s" % [label, row_name]
			)
		var scale: float = UiScale.total(Vector2(size), _base_size())
		_assert_button_sizes(screen, scale, label)
		shown[0].queue_free()


func test_the_page_scrolls_on_a_phone_held_sideways() -> void:
	var shown: Array = await _show_in_viewport(Vector2i(844, 390))
	var scroll: ScrollContainer = shown[1].get_node(BODY + "Scroll")
	var bar: ScrollBar = scroll.get_v_scroll_bar()
	assert_gt(bar.max_value, bar.page + 1.0, "there is more below than fits")
	scroll.scroll_vertical = int(bar.max_value)
	await wait_process_frames(1)
	assert_gt(scroll.scroll_vertical, 0)
	shown[0].queue_free()


func test_create_mode_shows_a_free_create_button() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	assert_eq(screen.get_node(HEADER + "Title").text, "Create a fighter")
	var button: Button = screen.get_node(FOOTER + "SaveButton")
	assert_eq(button.text, "Create")
	assert_eq(screen.get_node(FOOTER + "PriceChip").text, "free")
	assert_true(button.disabled, "no name yet")
	assert_false(screen.get_node(ROWS + "Notice").visible, "no scolding before the first try")
	_type_name(screen, "Zap")
	assert_false(button.disabled)
	assert_eq(button.text, "Create")
	await _finish(opened)


func test_change_mode_shows_the_price_and_the_fighter() -> void:
	Profile.create_fighter("Zap", _look())
	var opened: Dictionary = await _open("custom")
	var screen: Control = opened["screen"]
	assert_eq(screen.get_node(HEADER + "Title").text, "Change your fighter")
	assert_eq(screen.get_node(FOOTER + "SaveButton").text, "Save changes")
	assert_eq(screen.get_node(FOOTER + "PriceChip").text, "500 C")
	assert_eq(screen.get_node(ROWS + "NameEdit").text, "Zap")
	assert_eq(screen.look["type"], "thrower")
	assert_true(screen.get_node(ROWS + "TypeRow/ThrowerButton").button_pressed)
	assert_true(screen.get_node(ROWS + "MainRow/Main4").button_pressed)
	await _finish(opened)


func test_title_and_button_agree_when_an_account_already_has_a_fighter() -> void:
	Profile.create_fighter("Zap", _look())
	var opened: Dictionary = await _open("blaze")
	var screen: Control = opened["screen"]
	assert_eq(screen.get_node(HEADER + "Title").text, "Create a fighter")
	assert_eq(screen.get_node(FOOTER + "SaveButton").text, "Create")
	assert_true(screen.get_node(FOOTER + "SaveButton").disabled, "one fighter without CREATOR")
	assert_true(screen.get_node(ROWS + "Notice").visible)
	assert_eq(screen.get_node(ROWS + "Notice").text, "Enter CREATOR to create more fighters.")
	await _finish(opened)


func test_name_problems_are_shown_in_words() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var edit: LineEdit = screen.get_node(ROWS + "NameEdit")
	assert_eq(edit.max_length, CreatedFighters.MAX_NAME)
	_type_name(screen, "   ")
	var notice: Label = screen.get_node(ROWS + "Notice")
	assert_true(notice.visible)
	assert_eq(notice.text, "Give your fighter a name (1–12 characters).")
	assert_true(screen.get_node(FOOTER + "SaveButton").disabled)
	_type_name(screen, "ABCDEFGHIJKLM")
	assert_lte(edit.text.length(), CreatedFighters.MAX_NAME, "a 13th character is not taken")
	assert_eq(screen.check()["reason"], "" if edit.text.length() <= 12 else "name")
	_type_name(screen, "Zap")
	assert_false(notice.visible)
	assert_false(screen.get_node(FOOTER + "SaveButton").disabled)
	await _finish(opened)


func test_every_tap_changes_the_preview() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var stage: FighterStage = screen.get_node(BODY + "StageFrame/FighterStage")
	var taps: Array[String] = [
		ROWS + "TypeRow/TankButton",
		ROWS + "MainRow/Main0",
		ROWS + "SecondRow/Second7",
		ROWS + "HeadRow/Head2Button",
		ROWS + "BodyRow/Body1Button",
	]
	var codes: Array[String] = [CreatedFighters.look_code(screen.look)]
	assert_eq(stage.model.skin_id, codes[0])
	for path: String in taps:
		var button: Button = screen.get_node(path)
		await _reveal(screen, button)
		UiInput.touch(opened["viewport"], button)
		var code: String = CreatedFighters.look_code(screen.look)
		assert_false(codes.has(code), "%s changes the look" % path)
		assert_eq(stage.model.skin_id, code, "the preview shows %s" % code)
		assert_true(button.button_pressed)
		codes.append(code)
	assert_eq(screen.look["type"], "tank")
	assert_eq(screen.look["main"], CreatedFighters.COLORS[0])
	assert_eq(screen.look["second"], CreatedFighters.COLORS[7])
	assert_eq(screen.look["head"], 2)
	assert_eq(screen.look["body"], 1)
	await _finish(opened)


func test_there_are_five_types_eight_colours_three_heads_and_three_bodies() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	assert_eq(screen.get_node(ROWS + "TypeRow").get_child_count(), 5)
	assert_eq(screen.get_node(ROWS + "MainRow").get_child_count(), 8)
	assert_eq(screen.get_node(ROWS + "SecondRow").get_child_count(), 8)
	assert_eq(screen.get_node(ROWS + "HeadRow").get_child_count(), 3)
	assert_eq(screen.get_node(ROWS + "BodyRow").get_child_count(), 3)
	await _finish(opened)


func test_create_makes_the_fighter_and_opens_the_fighters_list() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	_type_name(screen, "Zap")
	var button: Button = screen.get_node(FOOTER + "SaveButton")
	UiInput.click(opened["viewport"], button)
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.created[0]["name"], "Zap")
	assert_eq(GameState.credits, SampleProgress.CREDITS, "the first fighter is free")
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.FIGHTERS)
	await UiInput.close(self, shown)


func test_save_changes_costs_500_and_keeps_trophies() -> void:
	Profile.create_fighter("Zap", _look())
	GameState.trophies["custom"] = 33
	var opened: Dictionary = await _open("custom")
	var screen: Control = opened["screen"]
	await _reveal(screen, screen.get_node(ROWS + "TypeRow/TankButton"))
	UiInput.touch(opened["viewport"], screen.get_node(ROWS + "TypeRow/TankButton"))
	_type_name(screen, "Zapper")
	UiInput.click(opened["viewport"], screen.get_node(FOOTER + "SaveButton"))
	assert_eq(GameState.credits, SampleProgress.CREDITS - 500)
	assert_eq(GameState.created[0]["name"], "Zapper")
	assert_eq(GameState.created[0]["look"]["type"], "tank")
	assert_eq(GameState.created[0]["rev"], 1)
	assert_eq(GameState.trophies["custom"], 33)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.FIGHTERS)
	await UiInput.close(self, shown)


func test_with_499_credits_the_change_is_refused_and_says_what_is_missing() -> void:
	Profile.create_fighter("Zap", _look())
	GameState.credits = 499
	var opened: Dictionary = await _open("custom")
	var screen: Control = opened["screen"]
	var button: Button = screen.get_node(FOOTER + "SaveButton")
	assert_true(button.disabled)
	assert_eq(button.text, "Need 1 more C")
	assert_eq(screen.get_node(FOOTER + "PriceChip").text, "500 C")
	UiInput.click(opened["viewport"], button)
	assert_eq(GameState.credits, 499)
	assert_eq(GameState.created[0]["rev"], 0)
	GameState.credits = 500
	GameState.progress_changed.emit()
	assert_false(button.disabled, "credits from another tab enable it")
	assert_eq(button.text, "Save changes")
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, "", "the refused click stayed on the creator")
	await UiInput.close(self, shown)


func test_with_infinity_and_no_credits_both_work_and_show_free() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.credits = 0
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	assert_eq(screen.get_node(FOOTER + "PriceChip").text, "free")
	_type_name(screen, "Zap")
	UiInput.click(opened["viewport"], screen.get_node(FOOTER + "SaveButton"))
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.credits, 0)
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
	var again: Dictionary = await _open("custom")
	var change: Control = again["screen"]
	assert_eq(change.get_node(FOOTER + "PriceChip").text, "free")
	assert_eq(change.get_node(FOOTER + "SaveButton").text, "Save changes")
	_type_name(change, "Zapper")
	UiInput.click(again["viewport"], change.get_node(FOOTER + "SaveButton"))
	assert_eq(GameState.created[0]["name"], "Zapper")
	assert_eq(GameState.credits, 0)
	await _finish(again)


func test_an_inactive_extra_opens_no_change() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	Profile.create_fighter("One", _look())
	Profile.create_fighter("Two", _look(CreatedFighters.COLORS[0]))
	GameState.active_hacks.erase(Hacks.CREATOR)
	var opened: Dictionary = await _open("custom-2")
	var screen: Control = opened["screen"]
	var button: Button = screen.get_node(FOOTER + "SaveButton")
	assert_true(button.disabled)
	assert_eq(screen.get_node(ROWS + "Notice").text, "Active again when you enter the CREATOR code")
	var credits: int = GameState.credits
	UiInput.click(opened["viewport"], button)
	assert_eq(GameState.credits, credits)
	assert_eq(GameState.created[1]["rev"], 0)
	await _finish(opened)


func test_the_texts_are_german_and_swiss_german_and_follow_the_language_at_once() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var title: Label = screen.get_node(HEADER + "Title")
	var english_head: String = screen.get_node(ROWS + "HeadHeading").text
	assert_eq(title.text, "Create a fighter")
	assert_true(Profile.set_language("de"))
	assert_eq(title.text, "Kämpfer erstellen")
	assert_eq(screen.get_node(FOOTER + "SaveButton").text, "Erstellen")
	assert_ne(screen.get_node(ROWS + "HeadHeading").text, english_head)
	assert_eq(screen.get_node(ROWS + "TypeRow/TankButton").text, FighterTypes.name_of("tank"))
	assert_eq(screen.get_node(FOOTER + "PriceChip").text, "gratis")
	assert_true(Profile.set_language("gsw"))
	assert_eq(title.text, "Kämpfer mache")
	assert_eq(screen.get_node(FOOTER + "SaveButton").text, "Mache")
	assert_true(Profile.set_language("en"))
	assert_eq(title.text, "Create a fighter")
	await _finish(opened)


func test_keyboard_tab_and_enter_work() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var edit: LineEdit = screen.get_node(ROWS + "NameEdit")
	edit.grab_focus()
	assert_true(edit.has_focus())
	var tab: InputEventKey = InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	opened["viewport"].push_input(tab, true)
	var next: Control = opened["viewport"].gui_get_focus_owner()
	assert_not_null(next)
	assert_ne(next, edit, "Tab leaves the name")
	var head: Button = screen.get_node(ROWS + "HeadRow/Head1Button")
	head.grab_focus()
	var enter: InputEventKey = InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	opened["viewport"].push_input(enter, true)
	var released: InputEventKey = enter.duplicate()
	released.pressed = false
	opened["viewport"].push_input(released, true)
	assert_eq(screen.look["head"], 1, "Enter on a focused option chooses it")
	_type_name(screen, "Zap")
	edit.text_submitted.emit("Zap")
	assert_eq(GameState.created.size(), 1, "Enter in the name creates")
	await _finish(opened)
