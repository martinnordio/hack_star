extends GutTest
## The accounts on the home screen (spec 15 Step 13, D19; S1, S2, S3, S21, S23): the current
## account's name is a button in the top bar, two taps (the button, a row) switch the account and
## the home screen shows the other account's credits, trophies, fighter, skin and hacks, a rename
## shows at once, and the top bar fits the five sizes even with the longest name.

const HOME: PackedScene = preload("res://scenes/home.tscn")
const TEST_SAVE: String = "user://test/home_account.json"
const START: int = 1_764_000_000
const BUTTON_PATH: String = "%AccountButton"
const PANEL_PATH: String = "AccountsPanel"
const LONGEST: String = "WWWWWWWWWWWWWWWW"
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const HOME_PATHS: Array[String] = [
	"Margin/Column/TopBar/TrophiesChip",
	"%AccountButton",
	"Margin/Column/TopBar/WorldButton",
	"Margin/Column/TopBar/FriendsButton",
	"Margin/Column/TopBar/CreditsChip",
	"Margin/Column/Title",
	"Margin/Column/Body/FighterStage",
	"Margin/Column/Body/Controls/PlayButton",
]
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
	var root: Node = HOME.instantiate()
	viewport.add_child(root)
	await wait_process_frames(2)
	return [viewport, root]


func _show_home() -> Control:
	var screen: Control = autofree(HOME.instantiate())
	add_child(screen)
	return screen


# Player 1 is rich, has INFINITY, Rocko with a bought skin and 321 trophies; Luca starts new.
# Returns the id of Player 1; Luca is the current account.
func _two_accounts() -> String:
	GameState.credits = 777
	GameState.trophies["blaze"] = 321
	GameState.owned_skins.append(Fighters.skin_key("rocko", "crystal"))
	GameState.select("rocko", "crystal")
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	var first: String = Profile.current_id()
	_now += 1
	assert_true(Profile.add_account("Luca")["ok"])
	return first


func _assert_minimums(node: Node, scale: float, label: String) -> void:
	for child: Node in node.get_children():
		_assert_minimums(child, scale, label)
	var control: Control = node as Control
	if control == null or not control.is_visible_in_tree():
		return
	if control is Button:
		assert_gte(
			control.size.y * scale, MIN_BUTTON_HEIGHT, "%s button %s" % [label, control.name]
		)
	if (control is Button or control is Label) and not control.text.is_empty():
		var font_size: float = control.get_theme_font_size("font_size") * scale
		assert_gte(font_size, MIN_TEXT_SIZE, "%s text '%s'" % [label, control.text.left(12)])


func test_the_name_of_the_account_is_on_the_home_screen() -> void:
	var screen: Control = _show_home()
	var button: Button = screen.get_node(BUTTON_PATH)
	assert_eq(button.text, "Player 1")
	assert_eq(button.icon, Icons.get_icon("person"))
	assert_eq(button.tooltip_text, "Account Player 1, change account")
	assert_gte(button.custom_minimum_size.y, 76.0, "big enough for a thumb")
	assert_false(screen.get_node(PANEL_PATH).visible, "the panel is closed")


func test_the_button_opens_the_panel_with_the_current_account_marked() -> void:
	var first: String = _two_accounts()
	var screen: Control = _show_home()
	(screen.get_node(BUTTON_PATH) as Button).pressed.emit()
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	assert_true(panel.visible)
	var rows: Node = panel.get_node("Panel/Column/Scroll/Accounts")
	assert_eq(rows.get_child_count(), 2)
	assert_eq(rows.get_node("Row_" + first + "/Switch").theme_type_variation, &"")
	assert_eq(
		rows.get_node("Row_" + Profile.current_id() + "/Switch").theme_type_variation,
		&"GreenButton"
	)


func test_two_taps_switch_the_account_and_home_shows_the_other_one() -> void:
	for use_touch: bool in [false, true]:
		GameState.reset()
		DirAccess.remove_absolute(TEST_SAVE)
		var first: String = _two_accounts()
		GameState.entrance_played = true
		var opened: Dictionary = await UiInput.open(self, HOME)
		var screen: Control = opened["screen"]
		var viewport: Viewport = opened["viewport"]
		var credits: IconChip = screen.get_node("Margin/Column/TopBar/CreditsChip")
		var trophies: IconChip = screen.get_node("Margin/Column/TopBar/TrophiesChip")
		var luca_credits: String = credits.text
		assert_eq(luca_credits, "500", "Luca's credits")
		assert_eq(trophies.text, "0")
		var press: Callable = UiInput.touch if use_touch else UiInput.click
		press.call(viewport, screen.get_node(BUTTON_PATH))
		await wait_process_frames(2)
		var panel: AccountsPanel = screen.get_node(PANEL_PATH)
		assert_true(panel.visible, "tap 1 opens the panel")
		press.call(viewport, panel.get_node("Panel/Column/Scroll/Accounts/Row_%s/Switch" % first))
		await wait_process_frames(2)
		assert_false(panel.visible, "tap 2 switches and closes")
		var label: String = "touch: %s" % use_touch
		assert_eq(screen.get_node(BUTTON_PATH).text, "Player 1", label)
		assert_eq(credits.text, Hacks.credits_amount(777, GameState.active_hacks), label)
		assert_ne(credits.text, luca_credits, label)
		assert_true(GameState.has_hack(Hacks.INFINITE_CREDITS), "%s: its hack" % label)
		assert_eq(trophies.text, str(Trophies.total(GameState.trophies)), label)
		assert_ne(trophies.text, "0", label)
		assert_eq(
			screen.get_node("Margin/Column/Body/Controls/NameRow/NameLabel").text, "Rocko", label
		)
		var stage: FighterStage = screen.get_node("Margin/Column/Body/FighterStage")
		assert_eq(stage.model.fighter_id, "rocko", label)
		assert_eq(stage.model.skin_id, "crystal", label)
		await UiInput.close(self, await UiInput.settle(self, opened))


func test_switching_back_gives_luca_his_own_progress_again() -> void:
	var first: String = _two_accounts()
	var luca: String = Profile.current_id()
	var screen: Control = _show_home()
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	panel.choose(first)
	assert_eq(screen.get_node("Margin/Column/Body/Controls/NameRow/NameLabel").text, "Rocko")
	panel.open()
	panel.choose(luca)
	assert_eq(screen.get_node(BUTTON_PATH).text, "Luca")
	assert_eq(screen.get_node("Margin/Column/TopBar/CreditsChip").text, "500")
	assert_eq(screen.get_node("Margin/Column/Body/Controls/NameRow/NameLabel").text, "Blaze")
	assert_false(GameState.has_hack(Hacks.INFINITE_CREDITS), "INFINITY stayed on the other account")


func test_adding_an_account_shows_its_name_at_once() -> void:
	var screen: Control = _show_home()
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	(panel.get_node("Panel/Column/AddButton") as Button).pressed.emit()
	panel.get_node("Panel/Column/Form/NameEdit").text = "Sara"
	(panel.get_node("Panel/Column/Form/Buttons/OkButton") as Button).pressed.emit()
	assert_eq(screen.get_node(BUTTON_PATH).text, "Sara")
	assert_eq(screen.get_node("Margin/Column/TopBar/CreditsChip").text, "500")


func test_a_rename_shows_at_once_on_the_home_button() -> void:
	var screen: Control = _show_home()
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	var id: String = Profile.current_id()
	panel.get_node("Panel/Column/Scroll/Accounts/Row_%s/Rename" % id).pressed.emit()
	panel.get_node("Panel/Column/Form/NameEdit").text = "Mattia"
	(panel.get_node("Panel/Column/Form/Buttons/OkButton") as Button).pressed.emit()
	assert_eq(screen.get_node(BUTTON_PATH).text, "Mattia")
	assert_eq(screen.get_node(BUTTON_PATH).tooltip_text, "Account Mattia, change account")


func test_the_button_tooltip_follows_the_language() -> void:
	var screen: Control = _show_home()
	Profile.set_language("de")
	assert_eq(screen.get_node(BUTTON_PATH).tooltip_text, "Konto Player 1, Konto wechseln")
	Profile.set_language("en")
	assert_eq(screen.get_node(BUTTON_PATH).tooltip_text, "Account Player 1, change account")


func test_the_top_bar_fits_every_size_with_the_longest_name() -> void:
	GameState.accounts[0]["name"] = LONGEST
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		for path: String in HOME_PATHS:
			var rect: Rect2 = (shown[1].get_node(path) as Control).get_global_rect()
			assert_true(
				visible_rect.encloses(rect), "%s %s %s in %s" % [label, path, rect, visible_rect]
			)
		var button: Button = shown[1].get_node(BUTTON_PATH)
		assert_eq(button.text, LONGEST)
		var wide: bool = size.x > size.y
		assert_eq(button.get_parent().name, &"TopBar" if wide else &"AccountRow", label)
		var chips: Rect2 = (
			(shown[1].get_node("Margin/Column/TopBar/TrophiesChip") as Control).get_global_rect()
		)
		assert_false(
			chips.intersects(button.get_global_rect()), "%s: no overlap with the trophies" % label
		)
		var scale: float = UiScale.total(Vector2(size), _base_size())
		_assert_minimums(shown[1], scale, label)
		shown[0].queue_free()
