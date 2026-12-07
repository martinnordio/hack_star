extends Control
## The Shop (spec 10, D8): a card for every skin except the Default ones, with its picture, names,
## rarity and its price or "Owned". The skin of the day is alone and first, with a gold ribbon and
## its discount; the others follow in a scrolling grid whose columns follow the width. **Buy**
## goes to `GameState.buy_skin`; the screen follows `progress_changed` (a purchase, a hack, or
## progress from another tab). The screen holds no rules.

const CARD: PackedScene = preload("res://scenes/ui/shop_card.tscn")
const CARD_WIDTH: float = 300.0
const CELEBRATION_COLOR: Color = Color(1.0, 0.85, 0.3)
const CELEBRATION_GAP: float = 8.0

var _cards: Dictionary[String, ShopCard] = {}
var _celebration: Celebration = Celebration.new()
var _new_fighter_id: String = ""
var _new_skin_id: String = ""

@onready var _header: Control = $Margin/Column/Header
@onready var _title: Label = $Margin/Column/Header/Title
@onready var _credits_chip: IconChip = $Margin/Column/Header/CreditsChip
@onready var _scroll: ScrollContainer = $Margin/Column/Scroll
@onready var _daily_box: Container = $Margin/Column/Scroll/Content/DailyBox
@onready var _grid: GridContainer = $Margin/Column/Scroll/Content/Grid
@onready var _layer: Control = $Celebration
@onready var _new_skin_label: Label = $Celebration/Center/Panel/Column/NewSkinLabel
@onready var _skin_label: Label = $Celebration/Center/Panel/Column/SkinLabel
@onready var _fighter_label: Label = $Celebration/Center/Panel/Column/FighterLabel
@onready var _wear_button: Button = $Celebration/Center/Panel/Column/Buttons/WearButton
@onready var _later_button: Button = $Celebration/Center/Panel/Column/Buttons/LaterButton


func _ready() -> void:
	for skin: Dictionary in Shop.skins():
		var card: ShopCard = CARD.instantiate()
		card.name = (("%s %s" % [skin["fighter_id"], skin["skin_id"]]).capitalize().replace(
			" ", ""
		))
		_grid.add_child(card)
		card.buy_pressed.connect(_on_buy_pressed)
		_cards[Fighters.skin_key(skin["fighter_id"], skin["skin_id"])] = card
	_scroll.resized.connect(_update_columns)
	_wear_button.pressed.connect(_on_wear_pressed)
	_later_button.pressed.connect(_close_celebration)
	_layer.gui_input.connect(_on_layer_input)
	resized.connect(_place_layer)
	GameState.progress_changed.connect(_refresh)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	_update_columns()
	await FighterPictures.ensure_shop(self)
	if is_inside_tree():
		_refresh()


# The title, the celebration's texts and every card.
func _apply_texts() -> void:
	_title.text = Strings.t("shop.title")
	_new_skin_label.text = Strings.t("common.newSkin")
	_wear_button.text = Strings.t("shop.wearIt")
	_later_button.text = Strings.t("shop.later")
	_refresh()


# The credits and every card; the skin of the day moves to its own place at the top.
func _refresh() -> void:
	_credits_chip.text = Hacks.credits_amount(GameState.credits, GameState.active_hacks)
	var pick: Dictionary = GameState.skin_of_the_day()
	var daily_key: String = ""
	if not pick.is_empty():
		daily_key = Fighters.skin_key(pick["fighter_id"], pick["skin_id"])
	_daily_box.visible = not pick.is_empty()
	var grid_index: int = 0
	for skin: Dictionary in Shop.skins():
		var key: String = Fighters.skin_key(skin["fighter_id"], skin["skin_id"])
		var card: ShopCard = _cards[key]
		var daily: bool = key == daily_key
		var target: Container = _daily_box if daily else _grid
		if card.get_parent() != target:
			card.reparent(target)
		card.size_flags_horizontal = (
			Control.SIZE_SHRINK_CENTER if daily else Control.SIZE_EXPAND_FILL
		)
		if not daily:
			_grid.move_child(card, grid_index)
			grid_index += 1
		card.setup(skin["fighter_id"], skin["skin_id"], daily)
	_update_columns()


# As many columns as fit the width, at least one: a column is as wide as the widest card needs
# (a long "Unlock Sir Clank first" or "Need 1000 more C" is wider than `CARD_WIDTH`), and the
# bar of the scrolling list always keeps its room.
func _update_columns() -> void:
	var widest: float = CARD_WIDTH
	for card: Node in _grid.get_children():
		widest = maxf(widest, (card as Control).get_combined_minimum_size().x)
	var gap: float = _grid.get_theme_constant("h_separation")
	var room: float = _scroll.size.x - _scroll.get_v_scroll_bar().get_combined_minimum_size().x
	_grid.columns = maxi(1, int((room + gap) / (widest + gap)))


func _on_buy_pressed(fighter_id: String, skin_id: String) -> void:
	if GameState.buy_skin(fighter_id, skin_id)["ok"]:
		_celebrate(fighter_id, skin_id)


# "NEW SKIN!" pops with a burst of stars over the cards, below the header (the credits chip and
# Back stay free), and offers to wear the skin.
func _celebrate(fighter_id: String, skin_id: String) -> void:
	_new_fighter_id = fighter_id
	_new_skin_id = skin_id
	_skin_label.text = Fighters.get_skin(fighter_id, skin_id)["name"]
	_fighter_label.text = Fighters.get_fighter(fighter_id)["name"]
	_layer.visible = true
	_place_layer()
	await get_tree().process_frame
	if is_inside_tree() and _layer.visible:
		_celebration.play(_layer, _new_skin_label, CELEBRATION_COLOR)


func _place_layer() -> void:
	if _layer.visible:
		_layer.offset_top = _header.get_global_rect().end.y - global_position.y + CELEBRATION_GAP


func _on_wear_pressed() -> void:
	GameState.select(_new_fighter_id, _new_skin_id)
	_close_celebration()


func _close_celebration() -> void:
	_layer.visible = false


# A tap beside the panel closes it (the panel itself takes its own taps).
func _on_layer_input(event: InputEvent) -> void:
	var tapped: bool = (
		(event is InputEventMouseButton and event.pressed)
		or (event is InputEventScreenTouch and event.pressed)
	)
	if tapped:
		_close_celebration()
