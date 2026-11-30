extends GutTest
## The creator's part rows (spec 17 Step 3; S1, S2, S4, S29, S30): five heads, five bodies, three
## hands and three legs, one tap changes only its own part, the preview follows, a saved fighter
## reopens with its parts, the texts exist in the five languages and the longer page fits the five
## sizes. Headless, so the layout is checked with rectangles instead of a screenshot.

const CREATOR: PackedScene = preload("res://scenes/creator.tscn")
const TEST_SAVE: String = "user://test/creator_parts.json"
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
const BODY: String = "Margin/Column/Body/"
const ROWS: String = "Margin/Column/Body/Scroll/Rows/"
const FOOTER: String = "Margin/Column/Footer/"
const NEW_KEYS: Array[String] = [
	"creator.hands",
	"creator.legs",
	"creator.head.3",
	"creator.head.4",
	"creator.body.3",
	"creator.body.4",
	"creator.hands.0",
	"creator.hands.1",
	"creator.hands.2",
	"creator.legs.0",
	"creator.legs.1",
	"creator.legs.2",
	"creator.problem.look",
]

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
	Strings.use("en")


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


func _open(viewed: String = "") -> Dictionary:
	GameState.viewed_fighter = viewed
	return await UiInput.open(self, CREATOR)


func _reveal(screen: Control, control: Control) -> void:
	screen.get_node(BODY + "Scroll").ensure_control_visible(control)
	await wait_process_frames(2)


func _finish(opened: Dictionary) -> Node:
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
	return shown


func _pressed(screen: Control, row_name: String) -> Array[int]:
	var pressed: Array[int] = []
	var buttons: Array[Node] = screen.get_node(ROWS + row_name).get_children()
	for index: int in buttons.size():
		if (buttons[index] as Button).button_pressed:
			pressed.append(index)
	return pressed


func test_the_rows_have_five_heads_five_bodies_three_hands_and_three_legs() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var counts: Dictionary[String, int] = {"HeadRow": 5, "BodyRow": 5, "HandsRow": 3, "LegsRow": 3}
	for row_name: String in counts:
		assert_eq(screen.get_node(ROWS + row_name).get_child_count(), counts[row_name], row_name)
	assert_not_null(screen.get_node(ROWS + "HandsHeading"))
	assert_not_null(screen.get_node(ROWS + "LegsHeading"))
	assert_eq(screen.get_node(ROWS + "HandsHeading").text, "Hands")
	assert_eq(screen.get_node(ROWS + "LegsRow/Legs2Button").text, "Wheels")
	assert_eq(screen.get_node(ROWS + "HeadRow/Head4Button").text, "Cone")
	assert_eq(screen.get_node(ROWS + "BodyRow/Body3Button").text, "Barrel")
	for row_name: String in counts:
		for button: Button in screen.get_node(ROWS + row_name).get_children():
			assert_eq(button.custom_minimum_size.y, 76.0, "%s keeps the height" % button.name)
			assert_eq(button.custom_minimum_size.x, 130.0, "%s keeps the width" % button.name)
	await _finish(opened)


func test_a_tap_changes_only_its_own_part_and_presses_only_that_button() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var before: Dictionary = screen.look.duplicate()
	var taps: Dictionary[String, Array] = {
		"HandsRow/Hands2Button": ["hands", 2],
		"LegsRow/Legs1Button": ["legs", 1],
		"HeadRow/Head3Button": ["head", 3],
		"BodyRow/Body4Button": ["body", 4],
	}
	var expected: Dictionary = before.duplicate()
	for path: String in taps:
		var key: String = taps[path][0]
		var button: Button = screen.get_node(ROWS + path)
		await _reveal(screen, button)
		UiInput.touch(opened["viewport"], button)
		expected[key] = taps[path][1]
		assert_eq(screen.look, expected, "%s changes %s alone" % [path, key])
		assert_true(button.button_pressed)
		assert_eq(_pressed(screen, path.get_slice("/", 0)).size(), 1, "one %s button" % key)
	assert_eq(screen.look["hands"], 2)
	assert_eq(screen.look["legs"], 1)
	assert_eq(screen.look["head"], 3)
	assert_eq(screen.look["body"], 4)
	assert_eq(screen.look["type"], before["type"])
	assert_eq(screen.look["main"], before["main"])
	assert_eq(screen.look["second"], before["second"])
	await _finish(opened)


func test_the_preview_follows_each_part_tap() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	var stage: FighterStage = screen.get_node(BODY + "StageFrame/FighterStage")
	var codes: Array[String] = [CreatedFighters.look_code(screen.look)]
	assert_eq(stage.model.skin_id, codes[0])
	for path: String in ["HandsRow/Hands1Button", "LegsRow/Legs2Button", "HeadRow/Head4Button"]:
		var button: Button = screen.get_node(ROWS + path)
		await _reveal(screen, button)
		UiInput.touch(opened["viewport"], button)
		var code: String = CreatedFighters.look_code(screen.look)
		assert_false(codes.has(code), "%s changes the look" % path)
		assert_eq(code.length(), 18, "%s needs the long code" % path)
		assert_eq(stage.model.skin_id, code, "the preview shows %s" % code)
		assert_true(CreatedFighters.is_created_id(stage.model.fighter_id), "a created fighter")
		assert_not_null(stage.model.find_child("HeadShape", true, false), "it is drawn")
		codes.append(code)
	await _finish(opened)


func test_a_fighter_saved_with_hands_and_legs_reopens_with_them_pressed() -> void:
	var look: Dictionary = CreatedFighters.default_look("tank")
	look["hands"] = 2
	look["legs"] = 1
	look["head"] = 4
	assert_true(Profile.create_fighter("Zap", look)["ok"])
	var opened: Dictionary = await _open(GameState.created[0]["id"])
	var screen: Control = opened["screen"]
	assert_eq(_pressed(screen, "HandsRow"), [2] as Array[int])
	assert_eq(_pressed(screen, "LegsRow"), [1] as Array[int])
	assert_eq(_pressed(screen, "HeadRow"), [4] as Array[int])
	assert_eq(_pressed(screen, "BodyRow"), [0] as Array[int])
	await _finish(opened)


func test_save_changes_keeps_the_new_parts() -> void:
	assert_true(Profile.create_fighter("Zap", CreatedFighters.default_look("tank"))["ok"])
	var opened: Dictionary = await _open(GameState.created[0]["id"])
	var screen: Control = opened["screen"]
	for path: String in ["HandsRow/Hands1Button", "LegsRow/Legs2Button", "BodyRow/Body3Button"]:
		var button: Button = screen.get_node(ROWS + path)
		await _reveal(screen, button)
		UiInput.touch(opened["viewport"], button)
	var save: Button = screen.get_node(FOOTER + "SaveButton")
	assert_false(save.disabled)
	UiInput.click(opened["viewport"], save)
	var saved: Dictionary = GameState.created[0]["look"]
	assert_eq(saved["hands"], 1)
	assert_eq(saved["legs"], 2)
	assert_eq(saved["body"], 3)
	assert_eq(saved["head"], 0)
	assert_eq(GameState.created[0]["rev"], 1)
	await _finish(opened)


func test_every_new_text_exists_in_the_five_languages() -> void:
	for language_id: String in Languages.IDS:
		for key: String in NEW_KEYS:
			var text: String = Strings.in_language(language_id, key)
			assert_ne(text, key, "%s has %s" % [language_id, key])
			assert_false(text.is_empty(), "%s %s is not empty" % [language_id, key])
	var heading: Dictionary[String, String] = {}
	for language_id: String in Languages.IDS:
		heading[language_id] = Strings.in_language(language_id, "creator.problem.look")
	assert_eq(heading["en"], "Pick a type, two colours and the parts.")
	assert_ne(heading["de"], heading["en"])
	assert_ne(heading["es"], heading["en"])
	assert_ne(heading["it"], heading["en"])


func test_the_new_rows_follow_the_language_at_once() -> void:
	var opened: Dictionary = await _open()
	var screen: Control = opened["screen"]
	assert_true(Profile.set_language("es"))
	assert_eq(screen.get_node(ROWS + "HandsHeading").text, "Manos")
	assert_eq(screen.get_node(ROWS + "LegsRow/Legs1Button").text, "Muelles")
	assert_true(Profile.set_language("en"))
	assert_eq(screen.get_node(ROWS + "HandsHeading").text, "Hands")
	await _finish(opened)


func test_the_longer_page_fits_every_size_and_scrolls_to_the_last_row() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var screen: Control = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scale: float = UiScale.total(Vector2(size), _base_size())
		var scroll: ScrollContainer = screen.get_node(BODY + "Scroll")
		var rows: Control = scroll.get_node("Rows")
		assert_lte(rows.size.x, scroll.size.x + 0.5, "%s the choices fit the width" % label)
		for row_name: String in ["HeadRow", "BodyRow", "HandsRow", "LegsRow"]:
			var row: Control = rows.get_node(row_name)
			assert_lte(
				row.get_global_rect().end.x, visible_rect.end.x + 0.5, "%s %s" % [label, row_name]
			)
			for button: Button in row.get_children():
				assert_gte(
					button.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s tall" % [label, button.name]
				)
				assert_gte(
					button.get_theme_font_size("font_size") * scale,
					MIN_TEXT_SIZE,
					"%s %s text" % [label, button.name]
				)
		var last: Button = rows.get_node("LegsRow/Legs2Button")
		await _reveal(screen, last)
		var box: Rect2 = scroll.get_global_rect()
		assert_true(
			box.encloses(last.get_global_rect()), "%s the last button can be reached" % label
		)
		shown[0].queue_free()


func test_the_longer_page_fits_in_every_language() -> void:
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		for label: String in ["phone portrait 390x844", "phone landscape 844x390"]:
			var size: Vector2i = SIZES[label]
			var shown: Array = await _show_in_viewport(size)
			var rows: Control = shown[1].get_node(ROWS)
			var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
			for row_name: String in ["HandsRow", "LegsRow"]:
				var row: Control = rows.get_node(row_name)
				assert_lte(
					row.get_global_rect().end.x,
					visible_rect.end.x + 0.5,
					"%s %s %s" % [language_id, label, row_name]
				)
				for button: Button in row.get_children():
					assert_lte(button.size.x, visible_rect.size.x, "%s fits" % button.name)
			shown[0].queue_free()
