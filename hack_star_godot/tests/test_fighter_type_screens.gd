extends GutTest
## The fighter type on the fighter card and the fighter screen (spec 13, S3, D13): the card and
## the screen show each fighter's type, the chips follow the type, and the screen fits desktop,
## iPad and phone sizes with the minimum size of touch targets and text. Headless runs cannot
## take a screenshot: these are layout and state checks.

const LIST_SCENE: PackedScene = preload("res://scenes/fighter_list.tscn")
const FIGHTER_SCENE: PackedScene = preload("res://scenes/fighter_screen.tscn")
const SAVE_FILE: String = "user://test/fighter_type_screens.json"
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
## One fighter of each type for the layout checks.
const ONE_OF_EACH: Array[String] = ["rocko", "luna", "turbo", "frosty", "blaze"]
const DETAILS: String = "Margin/Column/Body/Details/"
const GRID: String = "Margin/Column/Scroll/Grid"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = SAVE_FILE
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.reset()
	GameState.entrance_played = true


func after_all() -> void:
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _scale(size: Vector2i) -> float:
	return UiScale.total(Vector2(size), _base_size())


func _visible_rect(size: Vector2i) -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(size) / _scale(size))


func _show_in_viewport(scene: PackedScene, size: Vector2i) -> Array:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_visible_rect(size).size.round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var root: Node = scene.instantiate()
	viewport.add_child(root)
	await wait_process_frames(2)
	return [viewport, root]


func _assert_minimums(node: Node, scale: float, label: String) -> void:
	for child: Node in node.get_children():
		_assert_minimums(child, scale, label)
	var control: Control = node as Control
	if control == null or not control.is_visible_in_tree():
		return
	if control is Button:
		var tall: float = control.size.y * scale
		assert_gte(tall, MIN_BUTTON_HEIGHT, "%s button %s is %.1f px" % [label, control.name, tall])
	if (control is Button or control is Label) and not control.text.is_empty():
		var font_px: float = control.get_theme_font_size("font_size") * scale
		assert_gte(
			font_px, MIN_TEXT_SIZE, "%s text '%s' is %.1f px" % [label, control.text, font_px]
		)


func test_every_card_of_the_list_shows_its_type_at_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(LIST_SCENE, size)
		var screen: Control = shown[1]
		var grid: GridContainer = screen.get_node(GRID)
		assert_eq(grid.get_child_count(), 21, "%s: 20 cards and the Create card" % label)
		var visible_rect: Rect2 = _visible_rect(size)
		for child: Node in grid.get_children():
			if not child is FighterCard:
				continue
			var card: FighterCard = child
			var expected: String = FighterTypes.name_of(FighterTypes.of_fighter(card.fighter_id))
			var type_label: Label = card.get_node("Column/TypeLabel")
			assert_eq(type_label.text, expected, "%s %s" % [label, card.fighter_id])
			assert_ne(type_label.text, "Basic", card.fighter_id)
			assert_true(type_label.is_visible_in_tree(), card.fighter_id)
			var rect: Rect2 = card.get_global_rect()
			assert_true(
				rect.position.x >= -0.5 and rect.end.x <= visible_rect.end.x + 0.5,
				"%s card %s %s fits the width" % [label, card.fighter_id, rect]
			)
		_assert_minimums(screen, _scale(size), "%s list" % label)
		shown[0].queue_free()


func test_the_fighter_screen_of_all_15_shows_the_type_and_its_numbers() -> void:
	for fighter_id: String in Fighters.ids():
		GameState.viewed_fighter = fighter_id
		var shown: Array = await _show_in_viewport(FIGHTER_SCENE, Vector2i(1280, 720))
		var screen: Control = shown[1]
		var type_id: String = FighterTypes.of_fighter(fighter_id)
		var type_label: Label = screen.get_node(DETAILS + "TypeLabel")
		assert_true(type_label.text.begins_with(FighterTypes.name_of(type_id)), fighter_id)
		assert_true(type_label.text.ends_with(FighterTypes.about(type_id)), fighter_id)
		var stats: Dictionary = Economy.stats(GameState.power_of(fighter_id), type_id)
		assert_eq(screen.get_node(DETAILS + "Stats/HealthChip").text, str(stats["health"]))
		assert_eq(screen.get_node(DETAILS + "Stats/DamageChip").text, str(stats["damage"]))
		shown[0].queue_free()


func test_the_chips_follow_the_type_and_the_power_level() -> void:
	GameState.viewed_fighter = "rocko"
	GameState.power_levels["rocko"] = 5
	var shown: Array = await _show_in_viewport(FIGHTER_SCENE, Vector2i(1280, 720))
	var screen: Control = shown[1]
	assert_eq(screen.get_node(DETAILS + "Stats/HealthChip").text, "6496")
	assert_eq(screen.get_node(DETAILS + "Stats/DamageChip").text, "840")
	shown[0].queue_free()
	GameState.viewed_fighter = "luna"
	shown = await _show_in_viewport(FIGHTER_SCENE, Vector2i(1280, 720))
	assert_eq(shown[1].get_node(DETAILS + "Stats/HealthChip").text, "2080")
	assert_eq(shown[1].get_node(DETAILS + "Stats/DamageChip").text, "456")


func test_the_type_fits_the_fighter_screen_at_every_size() -> void:
	for fighter_id: String in ONE_OF_EACH:
		GameState.viewed_fighter = fighter_id
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var shown: Array = await _show_in_viewport(FIGHTER_SCENE, size)
			var screen: Control = shown[1]
			var where: String = "%s %s" % [label, fighter_id]
			var visible_rect: Rect2 = _visible_rect(size)
			var type_name: String = FighterTypes.name_of(FighterTypes.of_fighter(fighter_id))
			var type_label: Label = screen.get_node(DETAILS + "TypeLabel")
			if type_label.visible:
				assert_true(type_label.text.begins_with(type_name), where)
			else:
				var rarity: Label = screen.get_node(DETAILS + "RarityLabel")
				assert_true(
					rarity.text.ends_with(type_name), "%s: the type joins the rarity" % where
				)
				assert_eq(label, "phone landscape 844x390", "only a phone held sideways is compact")
			for path: String in [
				DETAILS + "RarityLabel",
				DETAILS + "Stats/HealthChip",
				DETAILS + "Stats/DamageChip",
				DETAILS + "SkinScroll/SkinRow/Default",
				DETAILS + "UpgradeButton",
				DETAILS + "SelectButton",
			]:
				var rect: Rect2 = screen.get_node(path).get_global_rect()
				assert_true(visible_rect.encloses(rect), "%s %s %s is inside" % [where, path, rect])
			_assert_minimums(screen, _scale(size), where)
			shown[0].queue_free()
