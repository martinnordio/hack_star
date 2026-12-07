extends GutTest
## The Friends screen and the home screen with the Play with friends button fit desktop, iPad and
## phone sizes (spec 14, D14; the checks of `test_screen_sizes_match.gd`).

const FRIENDS_SCENE: PackedScene = preload("res://scenes/friends.tscn")
const HOME_SCENE: PackedScene = preload("res://scenes/home.tscn")
const LOBBY_SCENE: PackedScene = preload("res://scenes/lobby.tscn")
const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const LOBBY_PATHS: Array[String] = [
	"Margin/Column/Header/BackButton",
	"Margin/Column/Header/Title",
	"Margin/Column/Scroll",
	"Margin/Column/Footer/StartButton",
]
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

var _server: FakeRoomServer
var _others: Array[RoomClientScript] = []
var _factory: Callable


func before_each() -> void:
	GameState.reset()
	GameState.entrance_played = true
	_factory = RoomClient.transport_factory


func after_each() -> void:
	_close_room()
	RoomClient.transport_factory = _factory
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


func test_the_lobby_with_one_two_and_three_people_fits_every_size() -> void:
	for people: int in [1, 2, 3]:
		await _open_room(people)
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var shown: Array = await _show_in_viewport(LOBBY_SCENE, size)
			var name: String = "%s lobby of %d" % [label, people]
			var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
			for path: String in LOBBY_PATHS:
				var rect: Rect2 = (shown[1].get_node(path) as Control).get_global_rect()
				assert_true(visible_rect.encloses(rect), "%s %s %s is inside" % [name, path, rect])
			var scroll: Control = shown[1].get_node("Margin/Column/Scroll")
			var members: Node = shown[1].get_node("Margin/Column/Scroll/Content/Members")
			assert_eq(members.get_child_count(), people, name)
			for row: Control in members.get_children():
				var rect: Rect2 = row.get_global_rect()
				assert_true(
					(
						rect.position.x >= scroll.get_global_rect().position.x - 0.5
						and rect.end.x <= scroll.get_global_rect().end.x + 0.5
					),
					(
						"%s %s fits the width: %s in %s"
						% [name, row.name, rect, scroll.get_global_rect()]
					)
				)
			var scale: float = UiScale.total(Vector2(size), _base_size())
			_assert_minimums(shown[1], scale, name)
			shown[0].queue_free()
		_close_room()


# A room of `people` with this device as its host; the others are clients of their own.
func _open_room(people: int) -> void:
	_server = FakeRoomServer.new()
	_server.rng.seed = 4
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	RoomClient.create_room(RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false))
	_settle_room()
	for index: int in people - 1:
		var other: RoomClientScript = RoomClientScript.new()
		other.transport_factory = func() -> RoomTransport: return _server.connect_client()
		other.join_room(
			RoomClient.state.code,
			RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 7 + index, false)
		)
		_others.append(other)
	_settle_room()
	assert_eq(RoomClient.state.people(), people)


func _settle_room() -> void:
	for _round: int in 4:
		_server.poll()
		for other: RoomClientScript in _others:
			other.poll(0.0)
		RoomClient.poll(0.0)


func _close_room() -> void:
	for other: RoomClientScript in _others:
		other.leave()
		other.free()
	_others = []
	RoomClient.leave()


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
