extends GutTest
## The Settings screen and the home Settings button fit desktop, iPad and phone sizes (spec 11,
## S10); the touch targets and the text are big enough. The tests run headless and render no
## pictures, so the layout is checked by rectangles.

const SETTINGS_SCENE: PackedScene = preload("res://scenes/settings.tscn")
const HOME_SCENE: PackedScene = preload("res://scenes/home.tscn")
const ROWS: String = "Margin/Column/ContentScroll/Rows/"
const SETTINGS_BUTTON: String = "Margin/Column/Body/Controls/MoreRow/SettingsButton"
const MIN_TARGET: float = 44.0
const MIN_FONT: int = 14
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}


func before_each() -> void:
	GameState.reset()
	# Played already: the entrance would take the first tap to skip itself.
	GameState.entrance_played = true


func after_each() -> void:
	GameState.reset()


func _content_size(window_size: Vector2i) -> Vector2:
	var base: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	return Vector2(window_size) / UiScale.total(Vector2(window_size), base)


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


func _assert_inside(control: Control, visible_rect: Rect2, label: String) -> void:
	var rect: Rect2 = control.get_global_rect()
	assert_true(visible_rect.encloses(rect), "%s %s is inside %s" % [label, rect, visible_rect])


func test_the_settings_screen_fits_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(SETTINGS_SCENE, size)
		var screen: Control = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scroll: ScrollContainer = screen.get_node("Margin/Column/ContentScroll")
		var controls: Array[Control] = [
			screen.get_node("Margin/Column/Header/BackButton"),
			screen.get_node("Margin/Column/Header/Title"),
			scroll,
			screen.get_node("Margin/Column/ChoiceLabel"),
		]
		for row_path: String in ["LevelRow", "CountRow"]:
			var row: Control = screen.get_node(ROWS + row_path)
			controls.append(row)
			for button: Control in row.get_children():
				controls.append(button)
		for control: Control in controls:
			_assert_inside(control, visible_rect, "%s %s" % [label, control.name])
		var rows: Control = screen.get_node(ROWS.trim_suffix("/"))
		assert_lte(rows.size.x, scroll.size.x, "%s: no sideways scrolling" % label)
		shown[0].queue_free()


func test_the_settings_buttons_are_big_enough_to_tap_and_read() -> void:
	var shown: Array = await _show_in_viewport(SETTINGS_SCENE, Vector2i(390, 844))
	var buttons: Array[Button] = []
	for row_path: String in ["LevelRow", "CountRow"]:
		for button: Button in shown[1].get_node(ROWS + row_path).get_children():
			buttons.append(button)
	assert_eq(buttons.size(), 8)
	for button: Button in buttons:
		var rect: Rect2 = button.get_global_rect()
		assert_gte(rect.size.y, MIN_TARGET, "%s tall enough" % button.name)
		assert_gte(rect.size.x, MIN_TARGET, "%s wide enough" % button.name)
		assert_gte(button.get_theme_font_size("font_size"), MIN_FONT, "%s text" % button.name)
	shown[0].queue_free()


func test_the_home_settings_button_fits_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(HOME_SCENE, size)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var button: Button = shown[1].get_node(SETTINGS_BUTTON)
		_assert_inside(button, visible_rect, "%s Settings" % label)
		assert_gte(button.get_global_rect().size.y, MIN_TARGET, "%s tall enough" % label)
		assert_gte(button.get_theme_font_size("font_size"), MIN_FONT, "%s text" % label)
		assert_eq(button.icon, Icons.get_icon("settings"), "%s icon" % label)
		assert_eq(button.tooltip_text, "Settings", "%s the gear says what it is" % label)
		for sibling: Control in button.get_parent().get_children():
			if sibling != button:
				var apart: bool = not button.get_global_rect().intersects(sibling.get_global_rect())
				assert_true(apart, "%s Settings and %s apart" % [label, sibling.name])
		shown[0].queue_free()


## Presses the button at `path` by click and by touch; its own handler is dropped, so the
## scene stays.
func _assert_press(scene: PackedScene, path: String, size: Vector2i) -> void:
	for use_touch: bool in [false, true]:
		var shown: Array = await _show_in_viewport(scene, size)
		var button: Button = shown[1].get_node(path)
		for connection: Dictionary in button.pressed.get_connections():
			button.pressed.disconnect(connection["callable"])
		watch_signals(button)
		if use_touch:
			UiInput.touch(shown[0], button)
		else:
			UiInput.click(shown[0], button)
		assert_signal_emit_count(button, "pressed", 1, "%s (touch: %s)" % [path, use_touch])
		# The watcher keeps the button as a dictionary key: freed keys make GUT's clear loop forever.
		clear_signal_watcher()
		shown[0].queue_free()


func test_back_and_the_home_button_react_to_a_click_and_a_touch() -> void:
	await _assert_press(SETTINGS_SCENE, "Margin/Column/Header/BackButton", Vector2i(844, 390))
	await _assert_press(HOME_SCENE, SETTINGS_BUTTON, Vector2i(390, 844))
	await _assert_press(HOME_SCENE, SETTINGS_BUTTON, Vector2i(1280, 720))
