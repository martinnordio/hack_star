extends GutTest
## The Friends screen and the home screen with the Play with friends button fit desktop, iPad and
## phone sizes (spec 14, D14; the checks of `test_screen_sizes_match.gd`).

const FRIENDS_SCENE: PackedScene = preload("res://scenes/friends.tscn")
const HOME_SCENE: PackedScene = preload("res://scenes/home.tscn")
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const FRIENDS_PATHS: Array[String] = [
	"Margin/Column/Header/BackButton",
	"Margin/Column/Header/Title",
	"Margin/Column/Scroll",
	"Margin/Column/Scroll/Content/CreateButton",
	"Margin/Column/Scroll/Content/CodeRow/CodeEdit",
	"Margin/Column/Scroll/Content/CodeRow/JoinButton",
	"Margin/Column/Scroll/Content/ScanButton",
]
const HOME_PATHS: Array[String] = [
	"Margin/Column/TopBar/TrophiesChip",
	"Margin/Column/TopBar/CreditsChip",
	"Margin/Column/TopBar/FriendsButton",
	"Margin/Column/Title",
	"Margin/Column/Body/FighterStage",
	"Margin/Column/Body/Controls/PlayButton",
	"Margin/Column/Body/Controls/MoreRow/TrainingButton",
	"Margin/Column/Body/Controls/MoreRow/FightersButton",
	"Margin/Column/Body/Controls/MoreRow/ShopButton",
	"Margin/Column/Body/Controls/MoreRow/InfoButton",
	"Margin/Column/Body/Controls/MoreRow/HackButton",
]
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}


func before_each() -> void:
	GameState.reset()
	GameState.entrance_played = true


func after_each() -> void:
	GameState.reset()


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


# Every visible button is at least 44 px tall and every visible text at least 14 px, in screen
# pixels (after the stretch and the content scale factor).
func _assert_minimums(node: Node, scale: float, label: String) -> void:
	for child: Node in node.get_children():
		_assert_minimums(child, scale, label)
	var control: Control = node as Control
	if control == null or not control.is_visible_in_tree():
		return
	if control is Button:
		var height: float = control.size.y * scale
		assert_gte(
			height, MIN_BUTTON_HEIGHT, "%s button %s is %.1f px" % [label, control.name, height]
		)
	if control is Button or control is Label:
		var font_size: float = control.get_theme_font_size("font_size") * scale
		if not control.text.is_empty():
			assert_gte(
				font_size,
				MIN_TEXT_SIZE,
				"%s text '%s' is %.1f px" % [label, control.text.left(12), font_size]
			)


func _check(scene: PackedScene, paths: Array[String], name: String) -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(scene, size)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		for path: String in paths:
			var rect: Rect2 = (shown[1].get_node(path) as Control).get_global_rect()
			var message: String = (
				"%s %s %s %s is inside %s" % [label, name, path, rect, visible_rect]
			)
			assert_true(visible_rect.encloses(rect), message)
		var scale: float = UiScale.total(Vector2(size), _base_size())
		_assert_minimums(shown[1], scale, "%s %s" % [label, name])
		shown[0].queue_free()


func test_the_friends_screen_fits_every_size() -> void:
	await _check(FRIENDS_SCENE, FRIENDS_PATHS, "friends")


func test_home_with_the_friends_button_fits_every_size() -> void:
	await _check(HOME_SCENE, HOME_PATHS, "home")


func test_the_friends_screen_with_a_message_and_the_hint_fits_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(FRIENDS_SCENE, size)
		shown[1].scanner.failed.emit(QrScanner.NEEDS_HTTPS)
		await wait_process_frames(2)
		var scroll: ScrollContainer = shown[1].get_node("Margin/Column/Scroll")
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		assert_true(visible_rect.encloses(scroll.get_global_rect()), "%s scroll inside" % label)
		var message: Control = shown[1].get_node("Margin/Column/Scroll/Content/Message")
		assert_gt(message.size.x, 0.0, "%s message has room" % label)
		shown[0].queue_free()
