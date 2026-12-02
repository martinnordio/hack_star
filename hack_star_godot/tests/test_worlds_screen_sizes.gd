extends GutTest
## The worlds screen at the five window sizes in the five languages (spec 18 Step 16; S22, S23):
## everything that shows is inside the screen sideways, no list scrolls sideways, every button is
## at least 44 px tall on the screen, the list scrolls to the last card, and a mouse click and a
## touch press a size button. Headless, so the layout is checked with rectangles, not a screenshot.

const WORLDS_SCENE: PackedScene = preload("res://scenes/worlds_screen.tscn")
const TEST_SAVE: String = "user://test/worlds_screen_sizes.json"
const START: int = 1_800_000_000
const MIN_TARGET: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const SCROLL: String = "Margin/Column/Scroll"
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.reset()
	GameState.entrance_played = true
	GameState.clock = func() -> int: return START
	GameState.worlds.unlocked[Worlds.JUNGLE_RUINS] = 1


func after_each() -> void:
	Profile.set_language("en")
	GameState.reset()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _scale(window_size: Vector2i) -> float:
	return UiScale.total(Vector2(window_size), _base_size())


func _content_size(window_size: Vector2i) -> Vector2:
	return Vector2(window_size) / _scale(window_size)


func _open_sized(size: Vector2i) -> Control:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var screen: Control = WORLDS_SCENE.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(3)
	return screen


func test_the_screen_fits_every_size_and_language_with_a_message() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(size)
		# A refusal shows the longest message; the balance is 0, so every price is too high.
		screen.get_node("Margin/Column/Scroll/Content/Grid/LavaForge").size_pressed.emit(
			Worlds.LAVA_FORGE, WorldSizes.LARGE
		)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			var where: String = "%s %s" % [label, language_id]
			assert_true(screen.get_node("Margin/Column/MessageLabel").visible, where)
			_assert_fits(screen, size, where)
			_assert_targets(screen, _scale(size), where)
		Profile.set_language("en")


func test_the_list_scrolls_to_the_last_card_at_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(size)
		var scroll: ScrollContainer = screen.get_node(SCROLL)
		var last: Control = screen.get_node(SCROLL + "/Content/Grid/DesertOasis")
		var bar: VScrollBar = scroll.get_v_scroll_bar()
		scroll.scroll_vertical = int(bar.max_value)
		await wait_process_frames(2)
		var area: Rect2 = scroll.get_global_rect().grow(1.0)
		var rect: Rect2 = last.get_global_rect()
		assert_gt(bar.max_value, bar.page, "%s: the 13 cards need scrolling" % label)
		assert_true(area.encloses(rect), "%s: the last card %s is in %s" % [label, rect, area])


func test_a_click_and_a_touch_press_a_size_button_at_a_phone_size() -> void:
	var opened: Dictionary = await UiInput.open(self, WORLDS_SCENE)
	var screen: Control = opened["screen"]
	var canyon: WorldCard = screen.get_node("Margin/Column/Scroll/Content/Grid/Canyon")
	var medium: Button = canyon.size_button(WorldSizes.MEDIUM)
	watch_signals(canyon)
	UiInput.click(opened["viewport"], medium)
	UiInput.touch(opened["viewport"], medium)
	assert_signal_emit_count(canyon, "size_pressed", 2, "a click and a touch press the button")
	assert_signal_emitted_with_parameters(
		canyon, "size_pressed", [Worlds.CANYON, WorldSizes.MEDIUM]
	)
	clear_signal_watcher()
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)


# Every label and button that shows is inside the screen sideways, the header and the balance
# are inside it fully, and the cards are not wider than the list (no sideways scroll).
func _assert_fits(screen: Control, size: Vector2i, where: String) -> void:
	var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
	var checked: int = 0
	for control: Control in _shown_controls(screen):
		if not (control is Label or control is Button):
			continue
		checked += 1
		var rect: Rect2 = control.get_global_rect()
		var inside: bool = rect.position.x >= visible_rect.position.x
		inside = inside and rect.end.x <= visible_rect.end.x
		if not _in_scroll(control, screen):
			inside = inside and rect.position.y >= visible_rect.position.y
			inside = inside and rect.end.y <= visible_rect.end.y
		assert_true(inside, "%s: %s %s is inside %s" % [where, control.name, rect, visible_rect])
	assert_gt(checked, 10, "%s: controls were checked" % where)
	var scroll: ScrollContainer = screen.get_node(SCROLL)
	var content: Control = scroll.get_node("Content")
	assert_lte(content.size.x, scroll.size.x + 0.5, "%s: no sideways scroll" % where)


# Every button is at least 44 px tall and every text at least 14 px, in screen pixels.
func _assert_targets(screen: Control, scale: float, where: String) -> void:
	for control: Control in _shown_controls(screen):
		if control is Button:
			assert_gte(
				control.size.y * scale, MIN_TARGET, "%s: %s is tall enough" % [where, control.name]
			)
			assert_gte(
				control.size.x * scale, MIN_TARGET, "%s: %s is wide enough" % [where, control.name]
			)
		if control is Button or control is Label:
			var font_size: int = control.get_theme_font_size("font_size")
			assert_gte(font_size * scale, MIN_TEXT_SIZE, "%s: %s text" % [where, control.name])


func _shown_controls(node: Node) -> Array[Control]:
	var shown: Array[Control] = []
	for child: Node in node.get_children():
		if child is Control:
			if not (child as Control).visible:
				continue
			shown.append(child)
		if not child is Window:
			shown.append_array(_shown_controls(child))
	return shown


func _in_scroll(control: Control, root: Node) -> bool:
	var parent: Node = control.get_parent()
	while parent != null and parent != root:
		if parent is ScrollContainer:
			return true
		parent = parent.get_parent()
	return false
