extends GutTest
## The screens that spec 15 added or changed (the creator, the accounts panel, the Fighters list
## with the Create card) at the five sizes in English, German and Swiss German (Step 24): nothing
## reaches over the edge and every button is a thumb tall. Headless, so the layout is checked with
## rectangles instead of a screenshot.

const CREATOR: PackedScene = preload("res://scenes/creator.tscn")
const PANEL: PackedScene = preload("res://scenes/ui/accounts_panel.tscn")
const LIST: PackedScene = preload("res://scenes/fighter_list.tscn")
const TEST_SAVE: String = "user://test/new_screens_languages.json"
const START: int = 1_764_000_000
const MIN_BUTTON_HEIGHT: float = 44.0
const LANGUAGES: Array[String] = ["en", "de", "gsw"]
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


func _show_in_viewport(scene: PackedScene, size: Vector2i) -> Array:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var root: Node = scene.instantiate()
	viewport.add_child(root)
	await wait_process_frames(2)
	return [viewport, root]


func _assert_button_sizes(node: Node, scale: float, label: String) -> void:
	for child: Node in node.get_children():
		_assert_button_sizes(child, scale, label)
	var button: Button = node as Button
	if button != null and button.is_visible_in_tree():
		assert_gte(button.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s tall" % [label, button.name])


func _assert_inside_width(control: Control, visible_rect: Rect2, label: String) -> void:
	var rect: Rect2 = control.get_global_rect()
	assert_gte(rect.position.x, visible_rect.position.x - 0.5, "%s %s left" % [label, control.name])
	assert_lte(rect.end.x, visible_rect.end.x + 0.5, "%s %s right" % [label, control.name])


func test_the_creator_fits_every_size_in_every_language_in_both_modes() -> void:
	var created: Dictionary = Profile.create_fighter("Zap", CreatedFighters.default_look("tank"))
	assert_true(created["ok"])
	GameState.credits = 0
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scale: float = UiScale.total(Vector2(size), _base_size())
		for language_id: String in LANGUAGES:
			Profile.set_language(language_id)
			# Create mode shows the "Need N more C" button, change mode the price chip.
			for viewed: String in ["", created["id"]]:
				GameState.viewed_fighter = viewed
				var shown: Array = await _show_in_viewport(CREATOR, size)
				var screen: Control = shown[1]
				var where: String = "%s %s %s" % [label, language_id, viewed]
				for path: String in [
					"Margin/Column/Header/BackButton",
					"Margin/Column/Header/Title",
					"Margin/Column/Body/StageFrame",
					"Margin/Column/Body/Scroll",
					"Margin/Column/Footer/PriceChip",
					"Margin/Column/Footer/SaveButton",
				]:
					_assert_inside_width(screen.get_node(path), visible_rect, where)
				_assert_button_sizes(screen, scale, where)
				shown[0].queue_free()


func test_the_accounts_panel_fits_every_size_in_every_language() -> void:
	for index: int in 4:
		_now += 1
		assert_true(Profile.add_account("Player %d" % (index + 2))["ok"])
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scale: float = UiScale.total(Vector2(size), _base_size())
		for language_id: String in LANGUAGES:
			Profile.set_language(language_id)
			var shown: Array = await _show_in_viewport(PANEL, size)
			var panel: AccountsPanel = shown[1]
			panel.open()
			for state: String in ["list", "message", "form", "problem"]:
				match state:
					"message":
						panel.get_node("Panel/Column/AddButton").pressed.emit()
					"form":
						panel.open()
						var first: String = GameState.accounts[0]["id"]
						(
							panel
							. get_node("Panel/Column/Scroll/Accounts/Row_%s/Rename" % first)
							. pressed
							. emit()
						)
					"problem":
						panel.submit("")
				await wait_process_frames(2)
				var box: Rect2 = (panel.get_node("Panel") as Control).get_global_rect()
				var where: String = "%s %s %s" % [label, language_id, state]
				assert_true(
					visible_rect.encloses(box), "%s: panel %s in %s" % [where, box, visible_rect]
				)
				_assert_button_sizes(panel, scale, where)
			shown[0].queue_free()


func test_the_fighters_list_with_a_created_fighter_and_the_create_card_fits() -> void:
	assert_true(Profile.create_fighter("Zap", CreatedFighters.default_look("thrower"))["ok"])
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		for language_id: String in LANGUAGES:
			Profile.set_language(language_id)
			var shown: Array = await _show_in_viewport(LIST, size)
			var screen: Control = shown[1]
			var where: String = "%s %s" % [label, language_id]
			var grid: GridContainer = screen.get_node("Margin/Column/Scroll/Grid")
			assert_true(grid.has_node("CreateCard"), "%s: the Create card is there" % where)
			assert_true(grid.has_node("Custom"), "%s: the created fighter's card is there" % where)
			for card: Control in grid.get_children():
				if card.visible:
					_assert_inside_width(card, visible_rect, where)
			_assert_inside_width(screen.get_node("Margin/Column/Header"), visible_rect, where)
			shown[0].queue_free()
