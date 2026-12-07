extends GutTest
## The accounts panel (`scenes/ui/accounts_panel.tscn`, spec 15 Step 13, D19; S1, S2, S3, S21, S23):
## one row per account with the current one marked, a tap switches and closes, a pencil renames,
## **Add account** opens the name form whose refusals are shown in words, the sixth account is
## refused with its message, nothing can be deleted, and the panel fits the five sizes and works
## with touch and keyboard. Headless, so the layout is checked with rectangles, not a screenshot.

const PANEL: PackedScene = preload("res://scenes/ui/accounts_panel.tscn")
const TEST_SAVE: String = "user://test/accounts_panel.json"
const START: int = 1_764_000_000
const MIN_BUTTON_HEIGHT: float = 44.0
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _player_save_path: String = ""
var _now: int = START


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now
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
	var panel: AccountsPanel = PANEL.instantiate()
	viewport.add_child(panel)
	await wait_process_frames(2)
	return [viewport, panel]


func _show() -> AccountsPanel:
	var panel: AccountsPanel = PANEL.instantiate()
	add_child_autofree(panel)
	return panel


# Adds accounts until the device has `count` (Player 1 is the first); returns their ids.
func _fill(count: int) -> Array[String]:
	var names: Array[String] = ["Luca", "Sara", "Tom", "Eva"]
	for index: int in count - 1:
		_now += 1
		assert_true(Profile.add_account(names[index])["ok"])
	var ids: Array[String] = []
	for account: Dictionary in GameState.accounts:
		ids.append(account["id"])
	return ids


func _row(panel: AccountsPanel, id: String) -> HBoxContainer:
	return panel.get_node("Panel/Column/Scroll/Accounts/Row_" + id)


func _switch(panel: AccountsPanel, id: String) -> Button:
	return _row(panel, id).get_node("Switch")


func _button(panel: AccountsPanel, path: String) -> Button:
	return panel.get_node("Panel/Column/" + path)


func _assert_button_sizes(node: Node, scale: float, label: String) -> void:
	for child: Node in node.get_children():
		_assert_button_sizes(child, scale, label)
	var button: Button = node as Button
	if button != null and button.is_visible_in_tree():
		assert_gte(button.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s tall" % [label, button.name])


func _press_key(viewport: Viewport, keycode: Key) -> void:
	var pressed: InputEventKey = InputEventKey.new()
	pressed.keycode = keycode
	pressed.physical_keycode = keycode
	pressed.pressed = true
	viewport.push_input(pressed, true)
	var released: InputEventKey = pressed.duplicate()
	released.pressed = false
	viewport.push_input(released, true)


func test_there_is_one_row_per_account_and_the_current_one_is_marked() -> void:
	var ids: Array[String] = _fill(3)
	var panel: AccountsPanel = _show()
	panel.open()
	assert_true(panel.visible)
	assert_eq(panel.get_node("Panel/Column/Scroll/Accounts").get_child_count(), 3)
	for id: String in ids:
		var current: bool = id == ids[2]
		var button: Button = _switch(panel, id)
		assert_eq(button.text, Accounts.find(GameState.accounts, id)["name"])
		assert_eq(button.theme_type_variation, &"GreenButton" if current else &"", id)
		assert_eq(button.icon, Icons.get_icon("check" if current else "person"), id)
		assert_eq(_row(panel, id).get_node("Rename").icon, Icons.get_icon("pencil"))
	assert_eq(_button(panel, "AddButton").text, "Add account")


func test_a_tap_on_a_row_switches_and_closes_the_panel() -> void:
	var ids: Array[String] = _fill(2)
	Profile.switch_to(ids[0])
	GameState.credits = 321
	var panel: AccountsPanel = _show()
	panel.open()
	_switch(panel, ids[1]).pressed.emit()
	assert_false(panel.visible, "the panel closes")
	assert_eq(GameState.current_account, ids[1])
	assert_eq(Profile.current_name(), "Luca")
	assert_eq(GameState.credits, 500, "Luca's credits")


func test_a_tap_on_the_current_row_only_closes_the_panel() -> void:
	var ids: Array[String] = _fill(2)
	var panel: AccountsPanel = _show()
	panel.open()
	_switch(panel, ids[1]).pressed.emit()
	assert_false(panel.visible)
	assert_eq(GameState.current_account, ids[1])


func test_there_is_no_way_to_delete_an_account() -> void:
	_fill(3)
	var panel: AccountsPanel = _show()
	panel.open()
	for row: Node in panel.get_node("Panel/Column/Scroll/Accounts").get_children():
		var names: Array[String] = []
		for child: Node in row.get_children():
			names.append(child.name)
		assert_eq(
			names, ["Switch", "Rename"] as Array[String], "%s: switch and rename only" % row.name
		)
	var buttons: Array[String] = []
	for node: Node in panel.find_children("*", "Button", true, false):
		var text: String = (node as Button).text.to_lower()
		assert_false(text.contains("delete") or text.contains("remove"), node.name)
		buttons.append(node.name)
	assert_false(buttons.has("DeleteButton"))


func test_add_account_opens_the_form_and_a_good_name_adds_and_switches() -> void:
	var panel: AccountsPanel = _show()
	panel.open()
	_button(panel, "AddButton").pressed.emit()
	assert_true(panel.get_node("Panel/Column/Form").visible)
	assert_false(panel.get_node("Panel/Column/Scroll").visible, "the list steps aside")
	var edit: LineEdit = panel.get_node("Panel/Column/Form/NameEdit")
	assert_eq(edit.max_length, Accounts.MAX_NAME)
	edit.text = "Luca"
	_button(panel, "Form/Buttons/OkButton").pressed.emit()
	assert_false(panel.visible, "the panel closes after adding")
	assert_eq(Profile.current_name(), "Luca", "the new account is the current one")
	assert_eq(Profile.account_names(), ["Player 1", "Luca"] as Array[String])


func test_names_of_one_and_sixteen_characters_are_accepted() -> void:
	var panel: AccountsPanel = _show()
	for account_name: String in ["A", "b".repeat(16)]:
		_now += 1
		panel.open()
		_button(panel, "AddButton").pressed.emit()
		panel.get_node("Panel/Column/Form/NameEdit").text = account_name
		_button(panel, "Form/Buttons/OkButton").pressed.emit()
		assert_eq(Profile.current_name(), account_name)
	assert_eq(Profile.account_names().size(), 3)


func test_refused_names_show_their_reason_and_add_nothing() -> void:
	var panel: AccountsPanel = _show()
	panel.open()
	_button(panel, "AddButton").pressed.emit()
	var problem: Label = panel.get_node("Panel/Column/Form/Problem")
	var cases: Dictionary = {
		"": "Type a name",
		"   ": "Type a name",
		"player 1": "That name is already used",
		"PLAYER 1": "That name is already used",
		"a".repeat(17): "A name has at most 16 characters",
	}
	for text: String in cases:
		assert_false(panel.submit(text), "'%s' is refused" % text)
		assert_true(problem.visible, "'%s' shows the reason" % text)
		assert_eq(problem.text, cases[text])
		assert_true(panel.get_node("Panel/Column/Form").visible, "the form stays open")
	assert_eq(Profile.account_names(), ["Player 1"] as Array[String])


func test_the_sixth_account_is_refused_with_the_message_and_no_form() -> void:
	_fill(5)
	var panel: AccountsPanel = _show()
	panel.open()
	_button(panel, "AddButton").pressed.emit()
	var message: Label = panel.get_node("Panel/Column/Message")
	assert_true(message.visible)
	assert_eq(message.text, "You can have up to 5 accounts")
	assert_false(panel.get_node("Panel/Column/Form").visible, "no form to fill in")
	assert_eq(Profile.account_names().size(), 5)
	panel.open()
	assert_false(message.visible, "the message goes when the panel opens again")


func test_the_pencil_renames_with_the_name_filled_in() -> void:
	var ids: Array[String] = _fill(2)
	var panel: AccountsPanel = _show()
	panel.open()
	_row(panel, ids[0]).get_node("Rename").pressed.emit()
	var edit: LineEdit = panel.get_node("Panel/Column/Form/NameEdit")
	assert_eq(edit.text, "Player 1")
	assert_eq(panel.get_node("Panel/Column/Title").text, "Rename")
	assert_false(panel.submit("luca"), "another account's name in other case")
	assert_eq(panel.get_node("Panel/Column/Form/Problem").text, "That name is already used")
	edit.text = "Mattia"
	_button(panel, "Form/Buttons/OkButton").pressed.emit()
	assert_true(panel.visible, "a rename keeps the list open")
	assert_false(panel.get_node("Panel/Column/Form").visible)
	assert_eq(_switch(panel, ids[0]).text, "Mattia", "the row shows the new name")
	assert_eq(GameState.current_account, ids[1], "a rename does not switch")
	assert_eq(panel.get_node("Panel/Column/Title").text, "Account")


func test_cancel_and_a_tap_beside_the_panel_change_nothing() -> void:
	var ids: Array[String] = _fill(2)
	var panel: AccountsPanel = _show()
	panel.open()
	_row(panel, ids[0]).get_node("Rename").pressed.emit()
	panel.get_node("Panel/Column/Form/NameEdit").text = "Zed"
	_button(panel, "Form/Buttons/CancelButton").pressed.emit()
	assert_true(panel.get_node("Panel/Column/Scroll").visible, "back to the list")
	assert_eq(Profile.account_names(), ["Player 1", "Luca"] as Array[String])
	var touch: InputEventScreenTouch = InputEventScreenTouch.new()
	touch.pressed = true
	panel.get_node("Dim").gui_input.emit(touch)
	assert_false(panel.visible)
	assert_eq(GameState.current_account, ids[1])


func test_the_texts_follow_the_language() -> void:
	_fill(2)
	var panel: AccountsPanel = _show()
	panel.open()
	Profile.set_language("de")
	assert_eq(panel.get_node("Panel/Column/Title").text, "Konto")
	assert_eq(_button(panel, "AddButton").text, "Konto hinzufügen")
	assert_eq(_button(panel, "Form/Buttons/CancelButton").text, Strings.t("common.cancel"))
	Profile.set_language("gsw")
	assert_eq(_button(panel, "AddButton").text, "Konto dezuetue")


func test_it_fits_every_size_with_five_accounts_the_form_and_the_message() -> void:
	_fill(5)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var panel: AccountsPanel = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scale: float = UiScale.total(Vector2(size), _base_size())
		panel.open()
		await wait_process_frames(2)
		for state: String in ["list", "message", "form", "problem"]:
			match state:
				"message":
					_button(panel, "AddButton").pressed.emit()
				"form":
					panel.open()
					_row(panel, GameState.accounts[0]["id"]).get_node("Rename").pressed.emit()
				"problem":
					panel.submit("")
			await wait_process_frames(2)
			var box: Rect2 = (panel.get_node("Panel") as Control).get_global_rect()
			assert_true(
				visible_rect.encloses(box),
				"%s %s: panel %s in %s" % [label, state, box, visible_rect]
			)
			_assert_button_sizes(panel, scale, "%s %s" % [label, state])
		shown[0].queue_free()


func test_the_list_scrolls_instead_of_overflowing_on_a_phone_held_sideways() -> void:
	_fill(5)
	var size: Vector2i = SIZES["phone landscape 844x390"]
	var shown: Array = await _show_in_viewport(size)
	var panel: AccountsPanel = shown[1]
	panel.open()
	await wait_process_frames(2)
	var scroll: ScrollContainer = panel.get_node("Panel/Column/Scroll")
	var rows: Control = panel.get_node("Panel/Column/Scroll/Accounts")
	assert_lt(scroll.size.y, rows.size.y, "five rows do not all fit: the list scrolls")
	var last: Control = _switch(panel, GameState.accounts[4]["id"])
	scroll.ensure_control_visible(last)
	await wait_process_frames(2)
	var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
	assert_true(visible_rect.encloses(last.get_global_rect()), "the last account can be reached")


func test_keyboard_tab_and_enter_switch_and_submit() -> void:
	var ids: Array[String] = _fill(3)
	Profile.switch_to(ids[0])
	var opened: Dictionary = await UiInput.open(self, PANEL)
	var panel: AccountsPanel = opened["screen"]
	panel.open()
	var viewport: Viewport = opened["viewport"]
	assert_eq(viewport.gui_get_focus_owner(), _switch(panel, ids[0]), "the current row has focus")
	var tab: InputEventKey = InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.physical_keycode = KEY_TAB
	tab.pressed = true
	viewport.push_input(tab, true)
	assert_eq(
		viewport.gui_get_focus_owner(), _row(panel, ids[0]).get_node("Rename"), "Tab moves on"
	)
	_switch(panel, ids[1]).grab_focus()
	_press_key(viewport, KEY_ENTER)
	assert_eq(GameState.current_account, ids[1], "Enter on a focused row switches")
	assert_false(panel.visible)
	panel.open()
	_button(panel, "AddButton").pressed.emit()
	assert_eq(viewport.gui_get_focus_owner(), panel.get_node("Panel/Column/Form/NameEdit"))
	var edit: LineEdit = panel.get_node("Panel/Column/Form/NameEdit")
	edit.text = "Zoe"
	edit.text_submitted.emit("Zoe")
	assert_eq(Profile.current_name(), "Zoe", "Enter in the name adds")
	await UiInput.close(self, await UiInput.settle(self, opened))


func test_touch_and_click_on_a_row_switch() -> void:
	for use_touch: bool in [false, true]:
		GameState.reset()
		DirAccess.remove_absolute(TEST_SAVE)
		var ids: Array[String] = _fill(2)
		Profile.switch_to(ids[0])
		var opened: Dictionary = await UiInput.open(self, PANEL)
		var panel: AccountsPanel = opened["screen"]
		panel.open()
		await wait_process_frames(2)
		var row: Button = _switch(panel, ids[1])
		if use_touch:
			UiInput.touch(opened["viewport"], row)
		else:
			UiInput.click(opened["viewport"], row)
		assert_eq(GameState.current_account, ids[1], "touch: %s" % use_touch)
		assert_false(panel.visible)
		await UiInput.close(self, await UiInput.settle(self, opened))
