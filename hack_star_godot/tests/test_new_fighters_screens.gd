extends GutTest
## The four new fighters on the screens that show fighters (spec 13, S8, D17): the fighter list
## with 15 cards, the fighter screen of each new fighter (locked, with its Unlock price and its
## skin buttons), home with a new fighter chosen and the Shop with 30 cards, at desktop, iPad and
## phone sizes with the minimum size of touch targets and text. Headless runs cannot take a
## screenshot: these are layout and state checks.

const HOME_SCENE: PackedScene = preload("res://scenes/home.tscn")
const LIST_SCENE: PackedScene = preload("res://scenes/fighter_list.tscn")
const FIGHTER_SCENE: PackedScene = preload("res://scenes/fighter_screen.tscn")
const SHOP_SCENE: PackedScene = preload("res://scenes/shop.tscn")
const SAVE_FILE: String = "user://test/new_fighters_screens.json"
const MIN_BUTTON_HEIGHT: float = 44.0
const MIN_TEXT_SIZE: float = 14.0
# 2025-11-08 16:00 UTC: the skin of the day is Blaze Lava, so no skin of these fighters has the
# daily price.
const START: int = 1_762_617_600
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
## id, name, the skin's node name on the fighter screen, its button text without the price.
const NEW: Array[Array] = [
	["coco", "Coco", "Pirate", "Pirate\nEpic"],
	["sparky", "Sparky", "Gold", "Gold\nMythic"],
	["clank", "Sir Clank", "Dragon", "Dragon Knight\nLegendary"],
	["kira", "Kira", "Sakura", "Sakura\nLegendary"],
]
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
	GameState.utc_offset_minutes = 0
	GameState.clock = func() -> int: return START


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


func _assert_inside(control: Control, visible_rect: Rect2, label: String) -> void:
	var rect: Rect2 = control.get_global_rect()
	assert_true(visible_rect.encloses(rect), "%s %s is inside %s" % [label, rect, visible_rect])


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


func _price(fighter_id: String) -> int:
	return Economy.unlock_price(Fighters.get_fighter(fighter_id)["rarity"])


func test_the_fighter_list_has_17_cards_and_the_new_ones_fit_at_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(LIST_SCENE, size)
		var screen: Control = shown[1]
		var grid: GridContainer = screen.get_node(GRID)
		assert_eq(grid.get_child_count(), 21, "%s: 20 cards and the Create card" % label)
		var scroll: ScrollContainer = screen.get_node("Margin/Column/Scroll")
		assert_lte(grid.size.x, scroll.size.x + 0.5, "%s grid is not wider than the screen" % label)
		for expected: Array in NEW:
			var card: FighterCard = grid.get_node(String(expected[0]).capitalize())
			assert_eq(card.get_node("Column/NameLabel").text, expected[1])
			assert_eq(
				card.get_node("Column/LockChip").text, "%d C" % _price(expected[0]), expected[0]
			)
			var rect: Rect2 = card.get_global_rect()
			var visible_rect: Rect2 = _visible_rect(size)
			assert_true(
				rect.position.x >= -0.5 and rect.end.x <= visible_rect.end.x + 0.5,
				"%s card %s %s fits the width" % [label, expected[0], rect]
			)
		_assert_minimums(screen, _scale(size), "%s list" % label)
		shown[0].queue_free()


func test_a_locked_new_fighter_shows_unlock_with_its_price_and_its_skins_at_every_size() -> void:
	for expected: Array in NEW:
		GameState.viewed_fighter = expected[0]
		GameState.credits = _price(expected[0])
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var shown: Array = await _show_in_viewport(FIGHTER_SCENE, size)
			var screen: Control = shown[1]
			var where: String = "%s %s" % [label, expected[0]]
			assert_eq(screen.get_node("Margin/Column/Header/Title").text, expected[1], where)
			var unlock: Button = screen.get_node(DETAILS + "UnlockButton")
			assert_true(unlock.visible, where)
			assert_false(unlock.disabled, where)
			assert_true(unlock.text.ends_with("%d C" % _price(expected[0])), unlock.text)
			assert_eq(screen.get_node(DETAILS + "SelectButton").text, "Locked", where)
			var skin: SkinButton = screen.get_node(DETAILS + "SkinScroll/SkinRow/" + expected[2])
			assert_true(skin.is_locked(), "%s: the skin shows a lock" % where)
			var skin_price: int = Shop.price(
				Fighters.get_skin(expected[0], skin.name.to_lower())["rarity"]
			)
			assert_true(skin.text.begins_with(expected[3]), skin.text)
			assert_true(skin.text.ends_with("%d C" % skin_price), "%s: its price" % where)
			var stage: FighterStage = screen.get_node("Margin/Column/Body/StageFrame/FighterStage")
			assert_eq(stage.model.fighter_id, expected[0], "%s: its own 3D look" % where)
			var visible_rect: Rect2 = _visible_rect(size)
			for path: String in [
				"Margin/Column/Header/Title",
				"Margin/Column/Header/CreditsChip",
				DETAILS + "RarityLabel",
				DETAILS + "Stats/HealthChip",
				DETAILS + "Stats/DamageChip",
				DETAILS + "SkinScroll/SkinRow/Default",
				DETAILS + "SkinScroll/SkinRow/" + expected[2],
				DETAILS + "UnlockButton",
				DETAILS + "SelectButton",
			]:
				_assert_inside(screen.get_node(path), visible_rect, "%s %s" % [where, path])
			_assert_minimums(screen, _scale(size), where)
			shown[0].queue_free()


func test_home_shows_a_chosen_new_fighter_at_every_size() -> void:
	for expected: Array in NEW:
		GameState.reset()
		GameState.entrance_played = true
		GameState.unlocked.append(expected[0])
		assert_true(GameState.select(expected[0], Fighters.DEFAULT_SKIN))
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var shown: Array = await _show_in_viewport(HOME_SCENE, size)
			var screen: Control = shown[1]
			var where: String = "%s %s" % [label, expected[0]]
			var name_path: String = "Margin/Column/Body/Controls/NameRow/NameLabel"
			assert_eq(screen.get_node(name_path).text, expected[1], where)
			var stage: FighterStage = screen.get_node("Margin/Column/Body/FighterStage")
			assert_eq(stage.model.fighter_id, expected[0], "%s: its own 3D look" % where)
			var visible_rect: Rect2 = _visible_rect(size)
			for path: String in [
				"Margin/Column/Body/FighterStage",
				name_path,
				"Margin/Column/Body/Controls/PlayButton",
			]:
				_assert_inside(screen.get_node(path), visible_rect, "%s %s" % [where, path])
			_assert_minimums(screen, _scale(size), where)
			shown[0].queue_free()


func test_the_shop_has_30_cards_and_the_new_legendary_skins_glow_at_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(SHOP_SCENE, size)
		var screen: Control = shown[1]
		var content: Control = screen.get_node("Margin/Column/Scroll/Content")
		var cards: Array[Node] = content.get_node("Grid").get_children()
		cards.append_array(content.get_node("DailyBox").get_children())
		assert_eq(cards.size(), 30, "%s: 30 cards" % label)
		var visible_rect: Rect2 = _visible_rect(size)
		var found: int = 0
		for card: ShopCard in cards:
			var rect: Rect2 = card.get_global_rect()
			assert_true(
				rect.position.x >= -0.5 and rect.end.x <= visible_rect.end.x + 0.5,
				"%s card %s fits the width" % [label, card.name]
			)
			for expected: Array in NEW:
				if card.fighter_id == expected[0]:
					found += 1
					assert_eq(card.skin_id, expected[2].to_lower())
					assert_eq(
						card.has_glow(),
						Fighters.get_skin(card.fighter_id, card.skin_id)["rarity"] == "Legendary"
					)
		assert_eq(found, 4, "%s: a card for each new skin" % label)
		_assert_minimums(screen, _scale(size), "%s shop" % label)
		shown[0].queue_free()
