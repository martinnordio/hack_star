extends GutTest
## The "NEW SKIN!" celebration of the Shop (spec 10, S4, D12): it shows once per purchase with the
## skin and fighter name, offers **Wear it** and **Later**, closes on a tap beside it, and never
## covers the credits chip or Back. Headless runs cannot take a screenshot: the layout of the open
## panel at the five sizes is in `test_screen_sizes.gd`.

const SCENE: PackedScene = preload("res://scenes/shop.tscn")
const SAVE_FILE: String = "user://test/shop_celebration.json"
const LAYER: String = "Celebration"
const PANEL: String = "Celebration/Center/Panel"
const WEAR: String = "Celebration/Center/Panel/Column/Buttons/WearButton"
const LATER: String = "Celebration/Center/Panel/Column/Buttons/LaterButton"
# 2025-11-14 16:00 UTC: with no time zone offset the skin of the day is Blaze Lava: the local day
# number 20406 is a multiple of the 57 skins of the Shop.
const START: int = 1_763_136_000

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = SAVE_FILE
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.reset()
	GameState.utc_offset_minutes = 0
	GameState.clock = func() -> int: return START
	GameState.entrance_played = true
	GameState.credits = 2000


func after_all() -> void:
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _show() -> Control:
	var screen: Control = autofree(SCENE.instantiate())
	add_child(screen)
	return screen


func _buy(screen: Control, key: String) -> void:
	var names: PackedStringArray = key.split(":")
	var card_name: String = ("%s %s" % [names[0], names[1]]).capitalize().replace(" ", "")
	var card: ShopCard = screen.find_child(card_name, true, false)
	card.buy_button().pressed.emit()


func test_no_panel_before_a_buy_and_none_when_the_buy_is_refused() -> void:
	GameState.credits = 10
	var screen: Control = _show()
	assert_false(screen.get_node(LAYER).visible)
	_buy(screen, "rocko:crystal")
	assert_false(screen.get_node(LAYER).visible, "too few credits")
	assert_false(GameState.owns_skin("rocko", "crystal"))


func test_a_buy_shows_the_panel_with_the_names() -> void:
	var screen: Control = _show()
	_buy(screen, "rocko:crystal")
	await wait_process_frames(2)
	assert_true(screen.get_node(LAYER).visible)
	assert_eq(screen.get_node(PANEL + "/Column/NewSkinLabel").text, "NEW SKIN!")
	assert_eq(screen.get_node(PANEL + "/Column/SkinLabel").text, "Crystal")
	assert_eq(screen.get_node(PANEL + "/Column/FighterLabel").text, "Rocko")
	assert_eq(screen.get_node(WEAR).text, "Wear it")
	assert_eq(screen.get_node(LATER).text, "Later")
	assert_not_null(screen.get_node(LAYER).get_node_or_null("Stars"), "the burst of stars")


func test_the_panel_shows_once_per_purchase() -> void:
	var screen: Control = _show()
	_buy(screen, "rocko:crystal")
	screen.get_node(LATER).pressed.emit()
	assert_false(screen.get_node(LAYER).visible)
	GameState.earn_credits(1)
	assert_false(screen.get_node(LAYER).visible, "other changes do not bring it back")
	_buy(screen, "turbo:neon")
	assert_true(screen.get_node(LAYER).visible)
	assert_eq(screen.get_node(PANEL + "/Column/SkinLabel").text, "Neon")
	assert_eq(screen.get_node(PANEL + "/Column/FighterLabel").text, "Turbo")


func test_wear_it_selects_the_skin_and_closes_the_panel() -> void:
	var screen: Control = _show()
	_buy(screen, "rocko:crystal")
	screen.get_node(WEAR).pressed.emit()
	assert_eq(GameState.selected_fighter, "rocko")
	assert_eq(GameState.selected_skins["rocko"], "crystal")
	assert_false(screen.get_node(LAYER).visible)


func test_later_changes_nothing_and_closes_the_panel() -> void:
	var screen: Control = _show()
	var fighter: String = GameState.selected_fighter
	var skins: Dictionary = GameState.selected_skins.duplicate()
	_buy(screen, "rocko:crystal")
	screen.get_node(LATER).pressed.emit()
	assert_false(screen.get_node(LAYER).visible)
	assert_eq(GameState.selected_fighter, fighter)
	assert_eq(GameState.selected_skins, skins)
	assert_true(GameState.owns_skin("rocko", "crystal"), "the skin stays bought")


func test_a_tap_beside_the_panel_closes_it_and_a_tap_on_it_does_not() -> void:
	var opened: Dictionary = await UiInput.open(self, SCENE)
	var screen: Control = opened["screen"]
	_buy(screen, "rocko:crystal")
	await wait_process_frames(2)
	var viewport: Viewport = opened["viewport"]
	var layer: Control = screen.get_node(LAYER)
	var reached: Array[int] = [0]
	layer.gui_input.connect(func(_event: InputEvent) -> void: reached[0] += 1)
	UiInput.click(viewport, screen.get_node(PANEL + "/Column/SkinLabel"))
	assert_eq(reached[0], 0, "a tap on the panel does not reach the layer")
	assert_true(layer.visible)
	var beside: Vector2 = layer.get_global_rect().get_center() - Vector2(0, 250)
	assert_false(screen.get_node(PANEL).get_global_rect().has_point(beside))
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		event.position = beside
		event.global_position = beside
		viewport.push_input(event, true)
		await wait_process_frames(1)
	assert_gt(reached[0], 0, "a tap beside it reaches the layer")
	assert_false(layer.visible, "and closes it")
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)


func test_a_touch_beside_the_panel_closes_it() -> void:
	var screen: Control = _show()
	_buy(screen, "rocko:crystal")
	var touch: InputEventScreenTouch = InputEventScreenTouch.new()
	touch.pressed = true
	screen.get_node(LAYER).gui_input.emit(touch)
	assert_false(screen.get_node(LAYER).visible)
