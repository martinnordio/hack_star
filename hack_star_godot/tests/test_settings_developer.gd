extends GutTest
## Developer mode in the Settings (spec 17 Step 12, D17; S24, S25): the toggle asks for the code,
## only the right one turns it on (saved, device-level) and shows **Developer page**, Cancel puts
## the switch back, turning it off needs no code, and a player who never turned it on has no
## button to the page anywhere in the Settings.

const SETTINGS: PackedScene = preload("res://scenes/settings.tscn")
const TEST_SAVE: String = "user://test/settings_developer.json"
const ROWS: String = "Margin/Column/ContentScroll/Rows/"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	GameState.entrance_played = true
	GameState.clock = func() -> int: return 1_764_000_000


func after_each() -> void:
	Strings.use("en")


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _show() -> Control:
	var screen: Control = autofree(SETTINGS.instantiate())
	add_child(screen)
	return screen


func _switch(screen: Control) -> Button:
	return screen.get_node(ROWS + "DeveloperSwitch")


func _page_button(screen: Control) -> Button:
	return screen.get_node(ROWS + "DeveloperPageButton")


func _panel(screen: Control) -> DeveloperCode:
	for child: Node in screen.get_children():
		if child is DeveloperCode and not child.is_queued_for_deletion():
			return child
	return null


func _type_code(panel: DeveloperCode, text: String) -> void:
	panel.get_node("Layout/Middle/Panel/Column/CodeEdit").text = text
	panel.get_node("Layout/Middle/Panel/Column/Buttons/OkButton").pressed.emit()


func _reload() -> void:
	GameState.reset()
	GameState.load_saved()


func test_developer_mode_is_off_at_first_and_there_is_no_page_button() -> void:
	var screen: Control = _show()
	assert_false(GameState.device["developer"])
	assert_false(_switch(screen).button_pressed)
	assert_eq(_switch(screen).text, "Developer mode")
	assert_false(_page_button(screen).visible)
	assert_null(_panel(screen))


func test_a_player_who_never_turned_it_on_has_no_visible_page_button_anywhere() -> void:
	var screen: Control = _show()
	for node: Node in screen.find_children("*", "Button", true, false):
		var button: Button = node
		if button.is_visible_in_tree():
			assert_ne(button.text, Strings.t("dev.page"), "no developer page button")
	_switch(screen).pressed.emit()
	_type_code(_panel(screen), "m6d2")
	assert_false(_page_button(screen).is_visible_in_tree(), "a wrong code opens nothing")


func test_the_toggle_opens_the_code_panel_and_changes_nothing_yet() -> void:
	var screen: Control = _show()
	_switch(screen).pressed.emit()
	assert_not_null(_panel(screen))
	assert_false(GameState.device["developer"], "not on before the code")
	assert_true(_switch(screen).button_pressed, "the switch shows the wish while it asks")


func test_a_wrong_code_shows_the_message_and_leaves_developer_mode_off() -> void:
	var screen: Control = _show()
	_switch(screen).pressed.emit()
	for wrong: String in ["m6d2", " M6D2", ""]:
		var panel: DeveloperCode = _panel(screen)
		_type_code(panel, wrong)
		assert_eq(
			panel.get_node("Layout/Middle/Panel/Column/Message").text, "Wrong code", "'%s'" % wrong
		)
		assert_false(GameState.device["developer"])
		assert_false(_page_button(screen).visible)
	assert_not_null(_panel(screen), "the panel stays until OK with the right code or Cancel")


func test_the_right_code_turns_it_on_saves_it_and_shows_the_page_button() -> void:
	var screen: Control = _show()
	_switch(screen).pressed.emit()
	_type_code(_panel(screen), QrPassword.PASSWORD)
	assert_true(GameState.device["developer"])
	assert_true(_switch(screen).button_pressed)
	assert_true(_page_button(screen).visible)
	assert_eq(_page_button(screen).text, "Developer page")
	assert_null(_panel(screen), "the panel closes")
	_reload()
	assert_true(GameState.device["developer"], "kept after a restart")
	var again: Control = _show()
	assert_true(_switch(again).button_pressed)
	assert_true(_page_button(again).visible)


func test_developer_mode_is_the_same_after_switching_account() -> void:
	var first: String = Profile.current_id()
	var other: String = Profile.add_account("Luca")["id"]
	var screen: Control = _show()
	_switch(screen).pressed.emit()
	_type_code(_panel(screen), "M6D2")
	Profile.switch_to(first)
	assert_true(_page_button(screen).visible, "device-level, not the account's")
	Profile.switch_to(other)
	assert_true(GameState.device["developer"])


func test_cancel_puts_the_switch_back() -> void:
	var screen: Control = _show()
	_switch(screen).pressed.emit()
	_panel(screen).get_node("Layout/Middle/Panel/Column/Buttons/CancelButton").pressed.emit()
	assert_null(_panel(screen))
	assert_false(_switch(screen).button_pressed)
	assert_false(GameState.device["developer"])
	assert_false(_page_button(screen).visible)


func test_turning_it_off_needs_no_code_and_hides_the_button() -> void:
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	var screen: Control = _show()
	assert_true(_page_button(screen).visible)
	_switch(screen).pressed.emit()
	assert_null(_panel(screen), "no code to turn it off")
	assert_false(GameState.device["developer"])
	assert_false(_switch(screen).button_pressed)
	assert_false(_page_button(screen).visible)
	_reload()
	assert_false(GameState.device["developer"], "saved")


func test_another_tab_turning_it_on_shows_the_button() -> void:
	var screen: Control = _show()
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	GameState.progress_changed.emit()
	assert_true(_page_button(screen).visible)
	assert_true(_switch(screen).button_pressed)


func test_the_page_button_leads_to_the_developer_page_and_the_texts_follow_the_language() -> void:
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	var screen: Control = _show()
	assert_eq(_page_button(screen).pressed.get_connections().size(), 1)
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		assert_eq(_switch(screen).text, Strings.in_language(language_id, "dev.mode"), language_id)
		assert_eq(
			_page_button(screen).text, Strings.in_language(language_id, "dev.page"), language_id
		)


func test_touch_and_click_work_on_the_switch() -> void:
	var opened: Dictionary = await UiInput.open(self, SETTINGS)
	var screen: Control = opened["screen"]
	(screen.get_node("Margin/Column/ContentScroll") as ScrollContainer).ensure_control_visible(
		_switch(screen)
	)
	await wait_process_frames(2)
	UiInput.click(opened["viewport"], _switch(screen))
	assert_not_null(_panel(screen), "a click asks for the code")
	_panel(screen).get_node("Layout/Middle/Panel/Column/Buttons/CancelButton").pressed.emit()
	await wait_process_frames(2)
	UiInput.touch(opened["viewport"], _switch(screen))
	assert_not_null(_panel(screen), "a touch asks for the code")
	_type_code(_panel(screen), "M6D2")
	assert_true(GameState.device["developer"])
	await UiInput.close(self, await UiInput.settle(self, opened))
