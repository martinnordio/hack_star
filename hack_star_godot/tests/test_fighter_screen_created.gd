extends GutTest
## The fighter screen of a created fighter (spec 15 Step 11, D13, D18; S12, S24, S29, S39, S40):
## no skins and no Unlock, Change opens the creator in change mode, Select and Upgrade work as
## for any usable fighter, an extra one that waits for CREATOR is disabled with a line that says
## when it is active again, and the home screen shows the chosen one. Headless, so the layout is
## checked with rectangles instead of a screenshot.

const FIGHTER_SCREEN: PackedScene = preload("res://scenes/fighter_screen.tscn")
const HOME: PackedScene = preload("res://scenes/home.tscn")
const TEST_SAVE: String = "user://test/fighter_screen_created.json"
const START: int = 1_764_000_000
const MIN_BUTTON_HEIGHT: float = 44.0
const DETAILS: String = "Margin/Column/Body/Details/"
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _now: int = START
var _player_save_path: String = ""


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


func _create(fighter_name: String, type: String = "thrower") -> String:
	var result: Dictionary = Profile.create_fighter(
		fighter_name, CreatedFighters.default_look(type)
	)
	assert_true(result["ok"], "created %s" % fighter_name)
	return result["id"]


# One fighter made without CREATOR, one extra made with it, CREATOR over again.
func _first_and_waiting_extra() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	_create("One")
	_create("Two", "tank")
	_now += Hacks.TIMED_SECONDS + 1
	GameState.expire_hacks()


func _show(fighter_id: String) -> Control:
	GameState.viewed_fighter = fighter_id
	var screen: Control = autofree(FIGHTER_SCREEN.instantiate())
	add_child(screen)
	return screen


func _button(screen: Control, button_name: String) -> Button:
	var path: String = "SkinActions/ChangeButton" if button_name == "ChangeButton" else button_name
	return screen.get_node(DETAILS + path)


func test_a_usable_created_fighter_has_change_select_and_upgrade_and_only_the_default_skin(
) -> void:
	var id: String = _create("Zap")
	var screen: Control = _show(id)
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Zap")
	assert_eq(screen.get_node(DETAILS + "RarityLabel").text.begins_with("Epic"), true)
	assert_true(screen.get_node(DETAILS + "SkinScroll").visible, "the skin row shows (spec 17)")
	assert_true(screen.get_node(DETAILS + "SkinsLabel").visible)
	assert_eq(screen.get_node(DETAILS + "SkinScroll/SkinRow").get_child_count(), 1, "Default only")
	assert_false(_button(screen, "UnlockButton").visible, "no Unlock")
	assert_true(_button(screen, "ChangeButton").visible)
	assert_false(_button(screen, "ChangeButton").disabled)
	assert_eq(_button(screen, "ChangeButton").text, "Change")
	assert_false(screen.get_node(DETAILS + "InactiveLabel").visible)
	assert_true(_button(screen, "SelectButton").visible)
	assert_false(_button(screen, "SelectButton").disabled)
	assert_eq(_button(screen, "SelectButton").text, "Select")
	assert_true(_button(screen, "UpgradeButton").visible)
	assert_false(_button(screen, "UpgradeButton").disabled)
	assert_false(_button(screen, "BuySkinButton").visible)


func test_upgrade_raises_the_power_of_the_created_fighter() -> void:
	var id: String = _create("Zap")
	var screen: Control = _show(id)
	var credits: int = GameState.credits
	_button(screen, "UpgradeButton").pressed.emit()
	assert_eq(GameState.power_levels[id], 2)
	assert_lt(GameState.credits, credits)
	assert_eq(screen.get_node(DETAILS + "Stats/PowerChip").text, "2 / 11")


func test_change_opens_the_creator_in_change_mode() -> void:
	var id: String = _create("Zap")
	var opened: Dictionary = await _open_in_root(id)
	UiInput.click(opened["viewport"], _button(opened["screen"], "ChangeButton"))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.CREATOR)
	assert_eq(GameState.viewed_fighter, id)
	assert_eq(shown.get_node("Margin/Column/Header/Title").text, "Change your fighter")
	await UiInput.close(self, shown)


func _open_in_root(fighter_id: String) -> Dictionary:
	GameState.viewed_fighter = fighter_id
	return await UiInput.open(self, FIGHTER_SCREEN)


func test_select_makes_the_home_screen_show_the_created_fighter() -> void:
	var id: String = _create("Zap", "tank")
	var opened: Dictionary = await _open_in_root(id)
	UiInput.touch(opened["viewport"], _button(opened["screen"], "SelectButton"))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(GameState.selected_fighter, id)
	assert_eq(shown.scene_file_path, Screens.HOME, "Select goes home")
	assert_eq(shown.get_node("Margin/Column/Body/Controls/NameRow/NameLabel").text, "Zap")
	await UiInput.close(self, shown)


func test_an_extra_waiting_for_creator_is_disabled_with_a_line() -> void:
	_first_and_waiting_extra()
	var screen: Control = _show("custom-2")
	assert_true(_button(screen, "ChangeButton").visible)
	assert_true(_button(screen, "ChangeButton").disabled, "Change is disabled")
	var line: Label = screen.get_node(DETAILS + "InactiveLabel")
	assert_true(line.visible)
	assert_eq(line.text, "Active again when you enter the CREATOR code")
	assert_true(_button(screen, "SelectButton").disabled, "not selectable")
	assert_false(_button(screen, "UnlockButton").visible, "it cannot be unlocked with credits")
	assert_false(_button(screen, "UpgradeButton").visible)
	Profile.set_language("de")
	assert_eq(line.text, Strings.in_language("de", "creator.inactive"))
	assert_ne(line.text, Strings.in_language("en", "creator.inactive"))
	assert_eq(_button(screen, "ChangeButton").text, Strings.in_language("de", "creator.change"))
	Profile.set_language("en")


func test_the_first_created_fighter_stays_usable_when_creator_ends() -> void:
	_first_and_waiting_extra()
	var screen: Control = _show("custom")
	assert_false(_button(screen, "ChangeButton").disabled, "S40")
	assert_false(screen.get_node(DETAILS + "InactiveLabel").visible)
	assert_false(_button(screen, "SelectButton").disabled)


func test_the_screen_follows_creator_coming_back() -> void:
	_first_and_waiting_extra()
	var screen: Control = _show("custom-2")
	GameState.activate_hack(Hacks.CREATOR)
	GameState.progress_changed.emit()
	assert_false(_button(screen, "ChangeButton").disabled)
	assert_false(screen.get_node(DETAILS + "InactiveLabel").visible)
	assert_false(_button(screen, "SelectButton").disabled)


func test_a_selected_extra_that_waits_gives_the_home_screen_another_fighter() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	_create("One")
	var extra: String = _create("Two", "tank")
	assert_true(GameState.select(extra, Fighters.DEFAULT_SKIN))
	_now += Hacks.TIMED_SECONDS + 1
	GameState.expire_hacks()
	assert_ne(GameState.selected_fighter, extra)
	assert_true(GameState.is_unlocked(GameState.selected_fighter))
	var home: Control = autofree(HOME.instantiate())
	add_child(home)
	var shown_name: String = home.get_node("Margin/Column/Body/Controls/NameRow/NameLabel").text
	assert_ne(shown_name, "Two")
	assert_eq(shown_name, Fighters.get_fighter(GameState.selected_fighter)["name"])


func test_it_fits_every_size() -> void:
	_first_and_waiting_extra()
	var base: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	for label: String in SIZES:
		for fighter_id: String in ["custom", "custom-2"]:
			var size: Vector2i = SIZES[label]
			var scale: float = UiScale.total(Vector2(size), base)
			var content: Vector2 = Vector2(size) / scale
			var viewport: SubViewport = SubViewport.new()
			viewport.size = size
			viewport.size_2d_override = Vector2i(content.round())
			viewport.size_2d_override_stretch = true
			add_child_autofree(viewport)
			GameState.viewed_fighter = fighter_id
			var screen: Control = FIGHTER_SCREEN.instantiate()
			viewport.add_child(screen)
			await wait_process_frames(2)
			var window: Rect2 = Rect2(Vector2.ZERO, content)
			for button_name: String in ["ChangeButton", "SelectButton"]:
				var button: Button = _button(screen, button_name)
				var rect: Rect2 = button.get_global_rect()
				assert_gte(
					rect.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s tall" % [label, button_name]
				)
				assert_lte(rect.end.x, window.end.x + 0.5, "%s %s inside" % [label, button_name])
			var line: Control = screen.get_node(DETAILS + "InactiveLabel")
			if line.visible:
				assert_lte(line.get_global_rect().end.x, window.end.x + 0.5, "%s line" % label)
			viewport.queue_free()
