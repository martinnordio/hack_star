extends GutTest
## The creator screen in skin mode (spec 17 Step 6; S5, S6, S7, S29, S30; D8): **Make a skin** and
## **Change skin** hide the name, type, price and credits, a tap changes only its own part, **Save
## skin** is free and goes back to the fighter screen, **Delete skin** asks first, and the fighter
## mode is unchanged. Headless, so the look is checked by the preview's skin and the layout with
## rectangles instead of a screenshot.

const CREATOR: PackedScene = preload("res://scenes/creator.tscn")
const TEST_SAVE: String = "user://test/creator_skin_mode.json"
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const BODY: String = "Margin/Column/Body/"
const ROWS: String = "Margin/Column/Body/Scroll/Rows/"
const FOOTER: String = "Margin/Column/Footer/"
const HEADER: String = "Margin/Column/Header/"
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
const FIGHTER_ONLY: Array[String] = [
	ROWS + "NameHeading",
	ROWS + "NameEdit",
	ROWS + "TypeHeading",
	ROWS + "TypeRow",
	FOOTER + "PriceChip",
	HEADER + "CreditsChip",
]

var _player_save_path: String = ""
var _fighter: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	Profile.locales_source = func() -> Array[String]: return ["en"]
	var look: Dictionary = CreatedFighters.default_look("tank")
	_fighter = Profile.create_fighter("Zap", look)["id"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()
	Strings.use("en")


func _skin_look(main: String = "39d353", head: int = 3) -> Dictionary:
	return {"main": main, "second": "ff5fa8", "head": head, "body": 4, "hands": 1, "legs": 2}


func _skin_ids() -> Array:
	return GameState.created[0]["skins"].map(func(skin: Dictionary) -> String: return skin["id"])


func _open(viewed_skin: String) -> Dictionary:
	GameState.viewed_fighter = _fighter
	GameState.viewed_skin = viewed_skin
	return await UiInput.open(self, CREATOR)


func _finish(opened: Dictionary) -> Node:
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
	GameState.viewed_skin = ""
	return shown


func _reveal(screen: Control, control: Control) -> void:
	screen.get_node(BODY + "Scroll").ensure_control_visible(control)
	await wait_process_frames(2)


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _show_in_viewport(size: Vector2i, viewed_skin: String) -> Array:
	var content: Vector2 = Vector2(size) / UiScale.total(Vector2(size), _base_size())
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(content.round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	GameState.viewed_fighter = _fighter
	GameState.viewed_skin = viewed_skin
	var screen: Control = CREATOR.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return [viewport, screen]


func test_make_a_skin_hides_the_name_type_price_and_credits() -> void:
	var opened: Dictionary = await _open(CreatedSkins.NEW)
	var screen: Control = opened["screen"]
	for path: String in FIGHTER_ONLY:
		assert_false((screen.get_node(path) as Control).visible, "%s is hidden" % path)
	assert_eq(screen.get_node(HEADER + "Title").text, "Make a skin")
	assert_eq(screen.get_node(FOOTER + "SaveButton").text, "Save skin")
	assert_false(screen.get_node(FOOTER + "SaveButton").disabled, "free and always valid")
	assert_false(screen.get_node(FOOTER + "DeleteSkinButton").visible, "nothing to delete")
	assert_eq(screen.look, GameState.created[0]["look"], "it starts from the fighter's look")
	for path: String in ["MainRow", "SecondRow", "HeadRow", "BodyRow", "HandsRow", "LegsRow"]:
		assert_true((screen.get_node(ROWS + path) as Control).visible, path)
	await _finish(opened)


func test_the_fighter_mode_is_unchanged() -> void:
	var opened: Dictionary = await _open("")
	var screen: Control = opened["screen"]
	for path: String in FIGHTER_ONLY:
		assert_true((screen.get_node(path) as Control).visible, "%s is shown" % path)
	assert_eq(screen.get_node(HEADER + "Title").text, "Change your fighter")
	assert_eq(screen.get_node(FOOTER + "SaveButton").text, "Save changes")
	assert_false(screen.get_node(FOOTER + "DeleteSkinButton").visible)
	await _finish(opened)


func test_a_tap_changes_only_its_own_part_and_the_preview_keeps_the_fighters_type() -> void:
	var opened: Dictionary = await _open(CreatedSkins.NEW)
	var screen: Control = opened["screen"]
	var stage: FighterStage = screen.get_node(BODY + "StageFrame/FighterStage")
	var expected: Dictionary = screen.look.duplicate()
	var taps: Dictionary[String, Array] = {
		"HandsRow/Hands2Button": ["hands", 2],
		"LegsRow/Legs1Button": ["legs", 1],
		"HeadRow/Head3Button": ["head", 3],
	}
	for path: String in taps:
		var button: Button = screen.get_node(ROWS + path)
		await _reveal(screen, button)
		UiInput.touch(opened["viewport"], button)
		expected[taps[path][0]] = taps[path][1]
		assert_eq(screen.look, expected, "%s changes %s alone" % [path, taps[path][0]])
	assert_eq(screen.look["type"], "tank", "the type is the fighter's")
	assert_eq(stage.model.skin_id, CreatedFighters.look_code(screen.look))
	assert_eq(stage.model.fighter_id, _fighter)
	await _finish(opened)


func test_save_adds_a_free_skin_and_goes_back_to_the_fighter_screen() -> void:
	var credits: int = GameState.credits
	var opened: Dictionary = await _open(CreatedSkins.NEW)
	var screen: Control = opened["screen"]
	var button: Button = screen.get_node(ROWS + "BodyRow/Body4Button")
	await _reveal(screen, button)
	UiInput.touch(opened["viewport"], button)
	UiInput.click(opened["viewport"], screen.get_node(FOOTER + "SaveButton"))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(_skin_ids(), ["s1"])
	assert_eq(GameState.created[0]["skins"][0]["look"]["body"], 4)
	assert_eq(GameState.created[0]["look"], CreatedFighters.default_look("tank"), "S7: own look")
	assert_eq(GameState.credits, credits, "free")
	assert_eq(shown.scene_file_path, Screens.FIGHTER)
	var row: Container = shown.get_node("Margin/Column/Body/Details/SkinScroll/SkinRow")
	assert_eq(row.get_child_count(), 2, "Default and the new skin")
	assert_true((row.get_child(1) as SkinButton).button_pressed)
	await UiInput.close(self, shown)


func test_change_skin_reopens_it_with_its_parts_and_saves_the_change() -> void:
	Profile.add_skin(_fighter, _skin_look())
	Profile.add_skin(_fighter, _skin_look("ff5fa8", 4))
	var rev: int = GameState.created[0]["rev"]
	var opened: Dictionary = await _open("s2")
	var screen: Control = opened["screen"]
	assert_eq(screen.get_node(HEADER + "Title").text, "Change a skin")
	assert_true(screen.get_node(FOOTER + "DeleteSkinButton").visible)
	assert_true(screen.get_node(ROWS + "HeadRow/Head4Button").button_pressed)
	assert_true(screen.get_node(ROWS + "HandsRow/Hands1Button").button_pressed)
	assert_true(screen.get_node(ROWS + "LegsRow/Legs2Button").button_pressed)
	var button: Button = screen.get_node(ROWS + "HeadRow/Head0Button")
	await _reveal(screen, button)
	UiInput.touch(opened["viewport"], button)
	UiInput.click(opened["viewport"], screen.get_node(FOOTER + "SaveButton"))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(_skin_ids(), ["s1", "s2"], "the ids stay")
	assert_eq(GameState.created[0]["skins"][1]["look"]["head"], 0)
	assert_eq(GameState.created[0]["skins"][0]["look"]["head"], 3, "the other skin stays")
	assert_eq(GameState.created[0]["rev"], rev + 1)
	assert_eq(shown.scene_file_path, Screens.FIGHTER)
	await UiInput.close(self, shown)


func test_delete_skin_asks_first_cancel_keeps_it_and_ok_removes_it() -> void:
	Profile.add_skin(_fighter, _skin_look())
	Profile.add_skin(_fighter, _skin_look("ff5fa8"))
	assert_true(GameState.select(_fighter, "s1"))
	var opened: Dictionary = await _open("s1")
	var screen: Control = opened["screen"]
	var dialog: ConfirmationDialog = screen.get_node("ConfirmDialog")
	assert_false(dialog.visible)
	UiInput.click(opened["viewport"], screen.get_node(FOOTER + "DeleteSkinButton"))
	assert_true(dialog.visible, "it asks first")
	assert_eq(dialog.dialog_text, "Delete this skin?")
	assert_eq(dialog.cancel_button_text, "Cancel")
	dialog.get_cancel_button().pressed.emit()
	await wait_process_frames(2)
	assert_false(dialog.visible)
	assert_eq(_skin_ids(), ["s1", "s2"], "Cancel keeps it")
	UiInput.click(opened["viewport"], screen.get_node(FOOTER + "DeleteSkinButton"))
	dialog.get_ok_button().pressed.emit()
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(_skin_ids(), ["s2"], "OK removes it")
	assert_eq(GameState.selected_skins[_fighter], "default", "the worn skin goes back to Default")
	assert_eq(shown.scene_file_path, Screens.FIGHTER)
	await UiInput.close(self, shown)
	GameState.viewed_skin = ""


func test_a_skin_id_that_is_gone_is_treated_as_a_new_skin() -> void:
	var opened: Dictionary = await _open("s4")
	var screen: Control = opened["screen"]
	assert_eq(screen.get_node(HEADER + "Title").text, "Make a skin")
	assert_false(screen.get_node(FOOTER + "DeleteSkinButton").visible)
	await _finish(opened)


func test_a_sixth_skin_from_another_tab_shows_the_limit_notice() -> void:
	var opened: Dictionary = await _open(CreatedSkins.NEW)
	var screen: Control = opened["screen"]
	for index: int in CreatedSkins.MAX_SKINS:
		Profile.add_skin(_fighter, _skin_look(CreatedFighters.COLORS[index]))
	screen.get_node(FOOTER + "SaveButton").pressed.emit()
	var notice: Label = screen.get_node(ROWS + "Notice")
	assert_true(notice.visible)
	assert_eq(notice.text, "A fighter can have up to 5 skins.")
	assert_eq(_skin_ids().size(), CreatedSkins.MAX_SKINS)
	await _finish(opened)


func test_the_texts_follow_the_language_at_once() -> void:
	Profile.add_skin(_fighter, _skin_look())
	var opened: Dictionary = await _open("s1")
	var screen: Control = opened["screen"]
	assert_true(Profile.set_language("es"))
	assert_eq(
		screen.get_node(HEADER + "Title").text, Strings.in_language("es", "creator.skinChangeTitle")
	)
	assert_eq(
		screen.get_node(FOOTER + "SaveButton").text, Strings.in_language("es", "creator.saveSkin")
	)
	assert_eq(
		screen.get_node(FOOTER + "DeleteSkinButton").text,
		Strings.in_language("es", "creator.deleteSkin")
	)
	assert_eq(
		(screen.get_node("ConfirmDialog") as ConfirmationDialog).dialog_text,
		Strings.in_language("es", "creator.deleteSkin.confirm")
	)
	assert_true(Profile.set_language("en"))
	await _finish(opened)


func test_it_fits_every_size_in_both_modes_and_in_every_language() -> void:
	Profile.add_skin(_fighter, _skin_look())
	var base: Vector2 = _base_size()
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var shown: Array = await _show_in_viewport(size, "s1")
			var screen: Control = shown[1]
			var scale: float = UiScale.total(Vector2(size), base)
			var window: Rect2 = Rect2(Vector2.ZERO, Vector2(size) / scale)
			for path: String in [
				FOOTER + "SaveButton", FOOTER + "DeleteSkinButton", HEADER + "Title"
			]:
				var control: Control = screen.get_node(path)
				assert_true(
					window.encloses(control.get_global_rect()),
					"%s %s %s inside %s" % [language_id, label, path, window]
				)
			for path: String in [FOOTER + "SaveButton", FOOTER + "DeleteSkinButton"]:
				var button: Button = screen.get_node(path)
				assert_gte(button.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s tall" % [label, path])
				assert_gte(
					button.get_theme_font_size("font_size") * scale,
					MIN_TEXT_SIZE,
					"%s %s text" % [label, path]
				)
			var scroll: ScrollContainer = screen.get_node(BODY + "Scroll")
			var last: Button = scroll.get_node("Rows/LegsRow/Legs2Button")
			scroll.ensure_control_visible(last)
			await wait_process_frames(2)
			assert_true(
				scroll.get_global_rect().encloses(last.get_global_rect()), "%s reach" % label
			)
			shown[0].queue_free()
	Profile.set_language("en")
