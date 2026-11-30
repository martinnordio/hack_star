extends GutTest
## Language and reset on the Settings screen (spec 15 Step 14, D19; S6, S18, S20, S21): five
## language buttons named in their own language, a tap changes the texts at once (also the home
## screen) and is the account's language, **Reset coins and trophies** asks first and puts only
## the current account back to the start. Headless, so the layout is checked with rectangles, not
## a screenshot.

const SETTINGS: PackedScene = preload("res://scenes/settings.tscn")
const TEST_SAVE: String = "user://test/settings_account.json"
const START: int = 1_764_000_000
const ROWS: String = "Margin/Column/ContentScroll/Rows/"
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
	GameState.entrance_played = true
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
	var screen: Control = SETTINGS.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return [viewport, screen]


func _show() -> Control:
	var screen: Control = autofree(SETTINGS.instantiate())
	add_child(screen)
	return screen


func _language(screen: Control, language_id: String) -> Button:
	return screen.get_node(ROWS + "LanguageRow/Language_" + language_id)


func _pressed_languages(screen: Control) -> Array[String]:
	var pressed: Array[String] = []
	for button: Button in screen.get_node(ROWS + "LanguageRow").get_children():
		if button.button_pressed:
			pressed.append(button.name)
	return pressed


func _reload() -> void:
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


# The first account (current) is rich, has bought and unlocked things, a hack, a created fighter
# and speaks Spanish; Luca (Italian, 123 credits, 55 trophies) is the other one. Returns Luca's id.
func _two_accounts() -> String:
	var locked: String = ""
	for fighter_id: String in Fighters.ids():
		if not Fighters.start_unlocked().has(fighter_id):
			locked = fighter_id
			break
	GameState.credits = 5000
	GameState.trophies["blaze"] = 321
	GameState.power_levels["blaze"] = 4
	GameState.unlocked.append(locked)
	GameState.owned_skins.append(Fighters.skin_key("rocko", "crystal"))
	GameState.select("rocko", "crystal")
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.match_settings.bot_level = "hard"
	assert_true(Profile.create_fighter("Zed", CreatedFighters.default_look())["ok"])
	GameState.trophies["custom"] = 40
	assert_true(Profile.set_language("es"))
	var first: String = Profile.current_id()
	Profile.locales_source = func() -> Array[String]: return ["it"]
	_now += 1
	var luca: String = Profile.add_account("Luca")["id"]
	GameState.credits = 123
	GameState.trophies["blaze"] = 55
	Profile.switch_to(first)
	return luca


func _ask_reset(screen: Control) -> void:
	screen.get_node(ROWS + "ResetButton").pressed.emit()


func _press_key(viewport: Viewport, keycode: Key) -> void:
	var pressed: InputEventKey = InputEventKey.new()
	pressed.keycode = keycode
	pressed.physical_keycode = keycode
	pressed.pressed = true
	viewport.push_input(pressed, true)
	var released: InputEventKey = pressed.duplicate()
	released.pressed = false
	viewport.push_input(released, true)


func test_there_are_five_language_buttons_named_in_their_own_language() -> void:
	var screen: Control = _show()
	var row: Node = screen.get_node(ROWS + "LanguageRow")
	assert_eq(row.get_child_count(), 5)
	for language_id: String in Languages.IDS:
		assert_eq(_language(screen, language_id).text, Languages.NAMES[language_id], language_id)
	assert_eq(_language(screen, "gsw").text, "Schwiizerdütsch")
	assert_eq(_pressed_languages(screen), ["Language_en"])
	assert_eq(screen.get_node(ROWS + "LanguageHeading").text, "Language")
	assert_eq(screen.get_node(ROWS + "ResetButton").text, "Reset coins and trophies")


func test_a_tap_on_deutsch_changes_the_texts_at_once_and_the_home_screen() -> void:
	var opened: Dictionary = await UiInput.open(self, SETTINGS)
	var screen: Control = opened["screen"]
	UiInput.click(opened["viewport"], _language(screen, "de"))
	assert_eq(Strings.language, "de")
	assert_eq(GameState.language, "de")
	assert_eq(_pressed_languages(screen), ["Language_de"])
	assert_eq(screen.get_node(ROWS + "LanguageHeading").text, "Sprache")
	assert_eq(screen.get_node(ROWS + "ResetButton").text, "Credits und Trophäen zurücksetzen")
	assert_eq(_language(screen, "de").text, "Deutsch", "the names never change")
	UiInput.click(opened["viewport"], screen.get_node("Margin/Column/Header/BackButton"))
	var home: Node = await UiInput.settle(self, opened)
	assert_eq(home.scene_file_path, Screens.HOME)
	var account: Button = home.get_node("%AccountButton")
	assert_eq(account.tooltip_text, "Konto Player 1, Konto wechseln")
	await UiInput.close(self, home)


func test_a_language_change_repaints_the_open_screen_without_a_reload() -> void:
	var screen: Control = _show()
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		assert_eq(
			screen.get_node(ROWS + "ResetButton").text,
			Strings.in_language(language_id, "settings.reset"),
			language_id
		)
		assert_eq(_pressed_languages(screen), ["Language_" + language_id])
	Profile.set_language("en")
	assert_eq(screen.get_node(ROWS + "LanguageHeading").text, "Language")


func test_the_language_is_the_accounts_and_is_kept_after_a_reload() -> void:
	var luca: String = _two_accounts()
	var first: String = Profile.current_id()
	var screen: Control = _show()
	assert_eq(_pressed_languages(screen), ["Language_es"])
	Profile.switch_to(luca)
	assert_eq(_pressed_languages(screen), ["Language_it"], "the other account's language")
	assert_eq(screen.get_node(ROWS + "ResetButton").text, "Azzera crediti e trofei")
	_language(screen, "gsw").pressed.emit()
	assert_eq(GameState.language, "gsw")
	Profile.switch_to(first)
	assert_eq(_pressed_languages(screen), ["Language_es"], "the first one's again on return")
	assert_eq(screen.get_node(ROWS + "ResetButton").text, "Reiniciar créditos y trofeos")
	_reload()
	assert_eq(GameState.current_account, first)
	assert_eq(GameState.language, "es", "kept after a reload")
	assert_eq(Strings.language, "es")
	Profile.switch_to(luca)
	assert_eq(GameState.language, "gsw")


func test_reset_asks_first_and_cancel_changes_nothing() -> void:
	_two_accounts()
	var screen: Control = _show()
	var dialog: ConfirmationDialog = screen.get_node("ConfirmDialog")
	assert_false(dialog.visible)
	screen.get_node(ROWS + "ResetButton").pressed.emit()
	assert_true(dialog.visible, "it asks first")
	assert_eq(
		dialog.dialog_text,
		Strings.in_language("es", "settings.reset.confirm", {"name": "Player 1"})
	)
	assert_eq(dialog.ok_button_text, Strings.in_language("es", "common.yesReset"))
	assert_eq(dialog.cancel_button_text, Strings.in_language("es", "common.cancel"))
	assert_eq(GameState.credits, 5000, "nothing changed yet")
	dialog.get_cancel_button().pressed.emit()
	await wait_process_frames(2)
	assert_false(dialog.visible)
	assert_eq(GameState.credits, 5000)
	assert_eq(GameState.trophies["blaze"], 321)
	assert_false(screen.get_node(ROWS + "ResetMessage").visible, "no message after Cancel")


func test_confirm_resets_the_account_and_keeps_the_rest() -> void:
	var luca: String = _two_accounts()
	var first: String = Profile.current_id()
	var screen: Control = _show()
	var dialog: ConfirmationDialog = screen.get_node("ConfirmDialog")
	screen.get_node(ROWS + "ResetButton").pressed.emit()
	assert_eq(dialog.dialog_text.count("Player 1"), 1, "it names the account")
	dialog.get_ok_button().pressed.emit()
	assert_eq(GameState.credits, 0)
	assert_eq(Trophies.total(GameState.trophies), 0, "no trophies, so no Prestige badge")
	assert_eq(GameState.trophies["custom"], 0, "the created fighter keeps 0 trophies")
	for fighter_id: String in Fighters.all_ids():
		assert_eq(GameState.power_of(fighter_id), 1, fighter_id)
	assert_eq(GameState.unlocked, Fighters.start_unlocked())
	assert_true(GameState.owned_skins.is_empty())
	assert_eq(GameState.selected_skins["rocko"], Fighters.DEFAULT_SKIN)
	assert_eq(Profile.current_name(), "Player 1")
	assert_eq(GameState.language, "es")
	assert_true(GameState.has_hack(Hacks.INFINITE_CREDITS))
	assert_eq(GameState.match_settings.bot_level, "hard")
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.created[0]["name"], "Zed")
	var message: Label = screen.get_node(ROWS + "ResetMessage")
	assert_true(message.visible)
	assert_eq(message.text, Strings.in_language("es", "settings.reset.done", {"name": "Player 1"}))
	Profile.set_language("en")
	assert_eq(message.text, "Player 1 is back at the start.", "the message follows the language")
	_reload()
	assert_eq(GameState.current_account, first)
	assert_eq(GameState.credits, 0, "saved")
	assert_eq(Trophies.total(GameState.trophies), 0)
	Profile.switch_to(luca)
	assert_eq(GameState.credits, 123, "the other account is unchanged")
	assert_eq(GameState.trophies["blaze"], 55)
	assert_eq(GameState.language, "it")


func test_touch_and_keyboard_work_on_the_language_row_and_the_reset_button() -> void:
	var opened: Dictionary = await UiInput.open(self, SETTINGS)
	var screen: Control = opened["screen"]
	var viewport: Viewport = opened["viewport"]
	UiInput.touch(viewport, _language(screen, "it"))
	assert_eq(GameState.language, "it", "a touch")
	_language(screen, "es").grab_focus()
	_press_key(viewport, KEY_ENTER)
	assert_eq(GameState.language, "es", "Enter on a focused button")
	assert_eq(_pressed_languages(screen), ["Language_es"])
	var reset: Button = screen.get_node(ROWS + "ResetButton")
	reset.grab_focus()
	_press_key(viewport, KEY_ENTER)
	assert_true((screen.get_node("ConfirmDialog") as ConfirmationDialog).visible, "Enter asks")
	screen.get_node("ConfirmDialog").hide()
	await UiInput.close(self, await UiInput.settle(self, opened))


func test_it_fits_every_size_in_every_language_and_the_dialog_too() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var screen: Control = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scale: float = UiScale.total(Vector2(size), _base_size())
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			for button: Button in screen.get_node(ROWS + "LanguageRow").get_children():
				var box: Rect2 = button.get_global_rect()
				var where: String = "%s %s %s" % [label, language_id, button.name]
				assert_gte(box.position.x, visible_rect.position.x - 0.5, where)
				assert_lte(box.end.x, visible_rect.end.x + 0.5, where)
				assert_gte(box.size.y * scale, MIN_BUTTON_HEIGHT, where)
				assert_gt(button.size.x, 0.0, where)
			var reset: Button = screen.get_node(ROWS + "ResetButton")
			assert_lte(reset.get_global_rect().end.x, visible_rect.end.x + 0.5, label)
			assert_gte(reset.size.y * scale, MIN_BUTTON_HEIGHT, label)
		var dialog: ConfirmationDialog = screen.get_node("ConfirmDialog")
		_ask_reset(screen)
		await wait_process_frames(2)
		var dialog_box: Rect2 = Rect2(Vector2(dialog.position), Vector2(dialog.size))
		assert_true(
			visible_rect.grow(0.5).encloses(dialog_box),
			"%s: dialog %s in %s" % [label, dialog_box, visible_rect]
		)
		assert_gte(dialog.get_ok_button().size.y * scale, MIN_BUTTON_HEIGHT, label)
		dialog.hide()
		shown[0].queue_free()
