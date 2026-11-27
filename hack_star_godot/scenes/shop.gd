extends Control
## The Shop (spec 10, D8): a card for every skin except the Default ones, with its picture, names,
## rarity and its price or "Owned". The skin of the day is alone and first, with a gold ribbon and
## its discount; the others follow in a scrolling grid whose columns follow the width. **Buy**
## goes to `GameState.buy_skin`; the screen follows `progress_changed` (a purchase, a hack, or
## progress from another tab). The screen holds no rules.

const CARD: PackedScene = preload("res://scenes/ui/shop_card.tscn")
const CARD_WIDTH: float = 300.0

var _cards: Dictionary[String, ShopCard] = {}

@onready var _credits_chip: IconChip = $Margin/Column/Header/CreditsChip
@onready var _scroll: ScrollContainer = $Margin/Column/Scroll
@onready var _daily_box: Container = $Margin/Column/Scroll/Content/DailyBox
@onready var _grid: GridContainer = $Margin/Column/Scroll/Content/Grid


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
	GameState.progress_changed.connect(_refresh)
	_refresh()
	_update_columns()
	await FighterPictures.ensure_shop(self)
	if is_inside_tree():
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


# As many columns as fit the width, at least one.
func _update_columns() -> void:
	_grid.columns = maxi(1, int(_scroll.size.x / CARD_WIDTH))


func _on_buy_pressed(fighter_id: String, skin_id: String) -> void:
	GameState.buy_skin(fighter_id, skin_id)
