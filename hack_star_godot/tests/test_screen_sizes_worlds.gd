extends GutTest
## The hack screen with used world-coin codes and a refusal, and the QR page with its ten
## world-coin codes, fit the five sizes in the five languages (spec 18, Step 15; S22, S23).
## Headless, so the layout is checked with rectangles, not a screenshot; the lists scroll.

const HACK_SCREEN: PackedScene = preload("res://scenes/hack_screen.tscn")
const QR_PAGE: PackedScene = preload("res://scenes/qr_page.tscn")
const TEST_SAVE: String = "user://test/screen_sizes_worlds_save.json"
const START: int = 1_800_000_000
const LONGEST: String = "WWWWWWWWWWWWWWWW"
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const HOME: PackedScene = preload("res://scenes/home.tscn")
const RESULT: PackedScene = preload("res://scenes/result_screen.tscn")
const HOME_PATHS: Array[String] = [
	"Margin/Column/TopBar/TrophiesChip",
	"%AccountButton",
	"%WorldButton",
	"Margin/Column/TopBar/FriendsButton",
	"Margin/Column/TopBar/WorldCoinsChip",
	"Margin/Column/TopBar/CreditsChip",
	"Margin/Column/Title",
	"Margin/Column/Body/FighterStage",
	"Margin/Column/Body/Controls/PlayButton",
]
const RESULT_PATHS: Array[String] = [
	"Margin/Column/Heading",
	"Margin/Column/Line",
	"Margin/Column/CreditsChip",
	"Margin/Column/WorldCoinsChip",
	"Margin/Column/TrophyPanel",
	"Margin/Column/Body/Controls/PlayAgainButton",
	"Margin/Column/Body/Controls/HomeButton",
]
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
	GameState.clock = func() -> int: return START
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": 0, "body": ""}


func after_each() -> void:
	HackServer.fake_responder = Callable()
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


func _content_size(window_size: Vector2i) -> Vector2:
	return Vector2(window_size) / UiScale.total(Vector2(window_size), _base_size())


func _open_sized(scene: PackedScene, size: Vector2i) -> Control:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var screen: Control = scene.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return screen


func test_the_hack_screen_with_used_codes_and_a_refusal_fits_every_size_and_language() -> void:
	GameState.worlds.redeem(WorldCoinCodes.CODES[0]["code"], START)
	GameState.worlds.redeem(WorldCoinCodes.CODES[5]["code"], START - 40 * 86400)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(HACK_SCREEN, size)
		await screen.submit(WorldCoinCodes.CODES[0]["code"])
		var rows: Node = screen.get_node("Margin/Column/Scroll/Content/WorldList")
		assert_eq(rows.get_child_count(), 2, "%s: both used codes are listed" % label)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			_assert_fits(screen, size, "hack %s %s" % [label, language_id])
		Profile.set_language("en")


func test_the_qr_page_with_the_world_coin_codes_fits_every_size_and_language() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var page: Control = await _open_sized(QR_PAGE, size)
		page.submit_password(QrPassword.PASSWORD)
		await wait_process_frames(3)
		var rows: Node = page.get_node("Margin/Column/Scroll/Content/WorldRows")
		assert_eq(rows.get_child_count(), 10, "%s: the ten codes" % label)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			_assert_fits(page, size, "QR %s %s" % [label, language_id])
		Profile.set_language("en")


# Every label, button and field that shows is inside the screen sideways, and nothing in the
# scrolling list is wider than the list (no sideways scroll); the top bar is inside the screen.
func _assert_fits(screen: Control, size: Vector2i, where: String) -> void:
	var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
	var checked: int = 0
	for control: Control in _shown_controls(screen):
		if not (control is Label or control is Button or control is LineEdit):
			continue
		checked += 1
		var rect: Rect2 = control.get_global_rect()
		var inside: bool = rect.position.x >= visible_rect.position.x
		inside = inside and rect.end.x <= visible_rect.end.x
		if not _in_scroll(control, screen):
			inside = inside and rect.position.y >= visible_rect.position.y
			inside = inside and rect.end.y <= visible_rect.end.y
		assert_true(inside, "%s: %s %s is inside %s" % [where, control.name, rect, visible_rect])
	assert_gt(checked, 3, "%s: controls were checked" % where)
	var scroll: ScrollContainer = screen.get_node("Margin/Column/Scroll")
	var content: Control = scroll.get_node("Content")
	assert_lte(content.size.x, scroll.size.x + 0.5, "%s: no sideways scroll" % where)


func test_the_home_top_bar_with_world_coins_fits_every_size_and_language() -> void:
	GameState.entrance_played = true
	GameState.accounts[0]["name"] = LONGEST
	GameState.world = Worlds.SKY_ISLANDS
	GameState.world_size = WorldSizes.MEDIUM
	GameState.worlds.coins = 123_450
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(HOME, size)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			var where: String = "home %s %s" % [label, language_id]
			for path: String in HOME_PATHS:
				var rect: Rect2 = (screen.get_node(path) as Control).get_global_rect()
				assert_true(
					visible_rect.encloses(rect),
					"%s %s %s in %s" % [where, path, rect, visible_rect]
				)
			_assert_top_bar_apart(screen, where)
			_assert_minimums(screen, UiScale.total(Vector2(size), _base_size()), where)
		Profile.set_language("en")


func test_the_result_with_world_coins_fits_every_size_and_language() -> void:
	for fighter_id: String in GameState.trophies:
		GameState.trophies[fighter_id] = 0
	GameState.trophies["blaze"] = 495
	GameState.worlds.steps_paid = 0
	MatchRewards.give(Match.Result.VICTORY, 1, "blaze", "default", MatchSettings.new())
	assert_eq(GameState.last_result["world_coins"], 250)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(RESULT, size)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			var where: String = "result %s %s" % [label, language_id]
			for path: String in RESULT_PATHS:
				var rect: Rect2 = (screen.get_node(path) as Control).get_global_rect()
				assert_true(
					visible_rect.encloses(rect),
					"%s %s %s in %s" % [where, path, rect, visible_rect]
				)
			assert_true(screen.get_node("Margin/Column/WorldCoinsChip").is_visible_in_tree(), where)
			_assert_minimums(screen, UiScale.total(Vector2(size), _base_size()), where)
		Profile.set_language("en")


# The chips and buttons of the top bar (and of the account row on a tall screen) do not cover
# each other.
func _assert_top_bar_apart(screen: Control, where: String) -> void:
	for row_path: String in ["Margin/Column/TopBar", "Margin/Column/AccountRow"]:
		var shown: Array[Control] = []
		for child: Control in (screen.get_node(row_path) as Control).get_children():
			if child.visible and child.size.x > 0.0 and not child.name.begins_with("Spacer"):
				shown.append(child)
		for first: int in shown.size():
			for second: int in range(first + 1, shown.size()):
				var a: Rect2 = shown[first].get_global_rect()
				var b: Rect2 = shown[second].get_global_rect()
				var names: String = "%s and %s" % [shown[first].name, shown[second].name]
				assert_false(a.intersects(b), "%s: %s overlap" % [where, names])


func _assert_minimums(node: Node, scale: float, where: String) -> void:
	for child: Node in node.get_children():
		_assert_minimums(child, scale, where)
	var control: Control = node as Control
	if control == null or not control.is_visible_in_tree():
		return
	if control is Button:
		assert_gte(
			control.size.y * scale, MIN_BUTTON_HEIGHT, "%s %s is tall" % [where, control.name]
		)
	if (control is Button or control is Label) and not control.text.is_empty():
		var font_size: float = control.get_theme_font_size("font_size") * scale
		assert_gte(font_size, MIN_TEXT_SIZE, "%s text '%s'" % [where, control.text.left(12)])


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
