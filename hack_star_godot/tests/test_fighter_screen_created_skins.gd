extends GutTest
## The skins on the fighter screen of a created fighter (spec 17 Step 6; S5, S6, S29, S30): Default
## and up to five own skins with their pictures, a tap previews and **Select** wears one, **Make a
## skin** and **Change skin** open the creator in skin mode, the catalogue fighters' screen is
## unchanged and the screen fits the five sizes. Headless, so the look is checked by the skin id of
## the preview and the layout with rectangles instead of a screenshot.

const FIGHTER_SCREEN: PackedScene = preload("res://scenes/fighter_screen.tscn")
const TEST_SAVE: String = "user://test/fighter_screen_created_skins.json"
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const DETAILS: String = "Margin/Column/Body/Details/"
const STAGE: String = "Margin/Column/Body/StageFrame/FighterStage"
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
const NEW_KEYS: Array[String] = [
	"creator.skins",
	"creator.skin.n",
	"creator.makeSkin",
	"creator.changeSkin",
	"creator.skinTitle",
	"creator.skinChangeTitle",
	"creator.saveSkin",
	"creator.deleteSkin",
	"creator.deleteSkin.confirm",
	"creator.skinLimit",
]

var _player_save_path: String = ""
var _fighter: String = ""
var _now: int = 1_764_000_000


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = 1_764_000_000
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return ["en"]
	_fighter = Profile.create_fighter("Zap", CreatedFighters.default_look("tank"))["id"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()
	Strings.use("en")


func _skin_look(main: String = "39d353", head: int = 3) -> Dictionary:
	return {"main": main, "second": "ff5fa8", "head": head, "body": 4, "hands": 1, "legs": 2}


func _add_skins(count: int) -> void:
	for index: int in count:
		assert_true(Profile.add_skin(_fighter, _skin_look(CreatedFighters.COLORS[index]))["ok"])


func _show(fighter_id: String) -> Control:
	GameState.viewed_fighter = fighter_id
	var screen: Control = autofree(FIGHTER_SCREEN.instantiate())
	add_child(screen)
	return screen


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _show_in_viewport(size: Vector2i) -> Array:
	var content: Vector2 = Vector2(size) / UiScale.total(Vector2(size), _base_size())
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(content.round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	GameState.viewed_fighter = _fighter
	var screen: Control = FIGHTER_SCREEN.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return [viewport, screen]


func _skin_ids(screen: Control) -> Array[String]:
	var ids: Array[String] = []
	for button: SkinButton in screen.get_node(DETAILS + "SkinScroll/SkinRow").get_children():
		ids.append(button.skin_id)
	return ids


func _skin_button(screen: Control, skin_id: String) -> SkinButton:
	for button: SkinButton in screen.get_node(DETAILS + "SkinScroll/SkinRow").get_children():
		if button.skin_id == skin_id:
			return button
	return null


func _button(screen: Control, path: String) -> Button:
	return screen.get_node(DETAILS + path)


func test_the_skin_row_has_default_and_the_own_skins_named_in_order() -> void:
	_add_skins(2)
	var screen: Control = _show(_fighter)
	assert_true(screen.get_node(DETAILS + "SkinScroll").visible)
	assert_true(screen.get_node(DETAILS + "SkinsLabel").visible)
	assert_eq(screen.get_node(DETAILS + "SkinsLabel").text, "Skins")
	assert_eq(_skin_ids(screen), ["default", "s1", "s2"] as Array[String])
	assert_true(_skin_button(screen, "default").button_pressed, "the worn one is marked")
	assert_true(_skin_button(screen, "s1").text.begins_with("Skin 1"))
	assert_true(_skin_button(screen, "s2").text.begins_with("Skin 2"))
	for skin_id: String in ["s1", "s2"]:
		assert_false(_skin_button(screen, skin_id).is_locked(), "%s is owned, no lock" % skin_id)
	assert_false(_button(screen, "BuySkinButton").visible, "an own skin is never bought")


func test_the_names_follow_the_language_at_once() -> void:
	_add_skins(1)
	var screen: Control = _show(_fighter)
	assert_true(Profile.set_language("de"))
	assert_eq(_button(screen, "SkinActions/MakeSkinButton").text, "Skin erstellen")
	assert_eq(_button(screen, "SkinActions/ChangeSkinButton").text, "Skin ändern")
	assert_true(_skin_button(screen, "s1").text.begins_with("Skin 1"))
	assert_true(Profile.set_language("en"))
	assert_eq(_button(screen, "SkinActions/MakeSkinButton").text, "Make a skin")


func test_a_catalogue_fighter_screen_is_unchanged() -> void:
	var screen: Control = _show("blaze")
	assert_eq(_skin_ids(screen).size(), Fighters.get_fighter("blaze")["skins"].size())
	assert_false(_button(screen, "SkinActions/MakeSkinButton").visible)
	assert_false(_button(screen, "SkinActions/ChangeSkinButton").visible)
	assert_eq(screen.get_node(DETAILS + "SkinsLabel").text, "Skins")
	assert_true(_skin_button(screen, "lava").text.begins_with("Lava"))


func test_a_tap_previews_a_skin_and_select_wears_it() -> void:
	_add_skins(2)
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var stage: FighterStage = screen.get_node(STAGE)
	assert_eq(stage.model.skin_id, "default")
	_skin_button(screen, "s2").pressed.emit()
	assert_eq(stage.model.skin_id, "s2", "the preview shows the skin")
	assert_eq(GameState.selected_skins[_fighter], "default", "nothing is worn yet")
	_button(screen, "SelectButton").pressed.emit()
	assert_eq(GameState.selected_skins[_fighter], "s2")
	assert_eq(GameState.selected_fighter, _fighter)
	await UiInput.close(self, await UiInput.settle(self, opened))


func test_make_a_skin_shows_until_five_skins_then_the_limit_line_does() -> void:
	var screen: Control = _show(_fighter)
	assert_true(_button(screen, "SkinActions/MakeSkinButton").visible)
	assert_eq(screen.get_node(DETAILS + "SkinsLabel").text, "Skins")
	_add_skins(CreatedSkins.MAX_SKINS)
	var full: Control = _show(_fighter)
	assert_false(_button(full, "SkinActions/MakeSkinButton").visible, "hidden at five skins")
	assert_eq(full.get_node(DETAILS + "SkinsLabel").text, "A fighter can have up to 5 skins.")


func test_change_skin_shows_only_for_an_own_skin() -> void:
	_add_skins(1)
	var screen: Control = _show(_fighter)
	var change: Button = _button(screen, "SkinActions/ChangeSkinButton")
	assert_false(change.visible, "not for Default")
	_skin_button(screen, "s1").pressed.emit()
	assert_true(change.visible)
	_skin_button(screen, "default").pressed.emit()
	assert_false(change.visible)


func test_an_extra_waiting_for_creator_cannot_make_or_change_skins() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	Profile.create_fighter("Two", CreatedFighters.default_look("thrower"))
	_now += Hacks.TIMED_SECONDS + 1
	GameState.expire_hacks()
	var screen: Control = _show("custom-2")
	assert_false(_button(screen, "SkinActions/MakeSkinButton").visible)
	assert_false(_button(screen, "SkinActions/ChangeSkinButton").visible)


func test_make_a_skin_opens_the_creator_in_skin_mode() -> void:
	var opened: Dictionary = await _open()
	await wait_process_frames(3)
	UiInput.touch(opened["viewport"], _button(opened["screen"], "SkinActions/MakeSkinButton"))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.CREATOR)
	assert_eq(GameState.viewed_fighter, _fighter)
	assert_eq(GameState.viewed_skin, CreatedSkins.NEW)
	await UiInput.close(self, shown)
	GameState.viewed_skin = ""


func test_change_skin_opens_the_creator_with_that_skin() -> void:
	_add_skins(2)
	var opened: Dictionary = await _open()
	_skin_button(opened["screen"], "s2").pressed.emit()
	await wait_process_frames(2)
	UiInput.click(opened["viewport"], _button(opened["screen"], "SkinActions/ChangeSkinButton"))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.CREATOR)
	assert_eq(GameState.viewed_skin, "s2")
	await UiInput.close(self, shown)
	GameState.viewed_skin = ""


func test_the_fighter_screen_opens_on_the_skin_just_saved() -> void:
	_add_skins(2)
	GameState.viewed_skin = "s2"
	var screen: Control = _show(_fighter)
	assert_true(_skin_button(screen, "s2").button_pressed)
	assert_eq((screen.get_node(STAGE) as FighterStage).model.skin_id, "s2")
	assert_eq(GameState.viewed_skin, "", "the hint is used up")
	GameState.viewed_skin = "lava"
	var other: Control = _show("blaze")
	assert_eq(GameState.viewed_skin, "")
	assert_true(_skin_button(other, "default").button_pressed, "a catalogue fighter ignores it")


func _open() -> Dictionary:
	GameState.viewed_fighter = _fighter
	return await UiInput.open(self, FIGHTER_SCREEN)


func test_every_new_text_exists_in_the_five_languages() -> void:
	for language_id: String in Languages.IDS:
		for key: String in NEW_KEYS:
			var text: String = Strings.in_language(language_id, key)
			assert_ne(text, key, "%s has %s" % [language_id, key])
			assert_false(text.is_empty())
	assert_ne(
		Strings.in_language("de", "creator.makeSkin"), Strings.in_language("en", "creator.makeSkin")
	)
	assert_ne(
		Strings.in_language("es", "creator.makeSkin"), Strings.in_language("en", "creator.makeSkin")
	)
	assert_ne(
		Strings.in_language("it", "creator.makeSkin"), Strings.in_language("en", "creator.makeSkin")
	)
	assert_ne(
		Strings.in_language("gsw", "creator.makeSkin"),
		Strings.in_language("de", "creator.makeSkin")
	)


func test_it_fits_every_size_with_five_skins_and_with_none() -> void:
	var base: Vector2 = _base_size()
	for skins: int in [0, CreatedSkins.MAX_SKINS]:
		DirAccess.remove_absolute(TEST_SAVE)
		GameState.reset()
		_fighter = Profile.create_fighter("Zap", CreatedFighters.default_look("tank"))["id"]
		_add_skins(skins)
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var shown: Array = await _show_in_viewport(size)
			var screen: Control = shown[1]
			var scale: float = UiScale.total(Vector2(size), base)
			var window: Rect2 = Rect2(Vector2.ZERO, Vector2(size) / scale)
			if skins > 0:
				_skin_button(screen, "s1").pressed.emit()
				await wait_process_frames(2)
			var paths: Array[String] = ["SelectButton", "UpgradeButton", "SkinScroll"]
			assert_true(
				window.encloses(
					screen.get_node("Margin/Column/Header/BackButton").get_global_rect()
				),
				"%s the whole screen fits, Back is not pushed out" % label
			)
			if skins == 0:
				paths.append("SkinActions/MakeSkinButton")
			else:
				paths.append("SkinActions/ChangeSkinButton")
			for path: String in paths:
				var control: Control = screen.get_node(DETAILS + path)
				assert_true(control.visible, "%s %s %d shows" % [label, path, skins])
				assert_true(
					window.encloses(control.get_global_rect()),
					"%s %s %d inside %s" % [label, path, skins, window]
				)
			for path: String in ["SkinActions/MakeSkinButton", "SkinActions/ChangeSkinButton"]:
				var action: Button = _button(screen, path)
				if action.visible:
					assert_gte(
						action.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s tall" % [label, path]
					)
					assert_gte(
						action.get_theme_font_size("font_size") * scale,
						MIN_TEXT_SIZE,
						"%s %s text" % [label, path]
					)
			if skins > 0:
				var scroll: ScrollContainer = screen.get_node(DETAILS + "SkinScroll")
				scroll.ensure_control_visible(_skin_button(screen, "s5"))
				await wait_process_frames(2)
				assert_true(
					scroll.get_global_rect().encloses(_skin_button(screen, "s5").get_global_rect()),
					"%s the fifth skin can be reached by scrolling" % label
				)
			shown[0].queue_free()
