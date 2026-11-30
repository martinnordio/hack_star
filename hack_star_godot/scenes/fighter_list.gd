extends Control
## The fighter list: a scrolling grid with one card per fighter. The pictures come from the
## cache of `GameState` and are rendered once per game start. The cards follow
## `CreatedFighters.list_order`: the unlocked fighters, then the account's created fighters and the
## "Create a fighter" card (while the account may create one), then the locked fighters. The list
## follows the progress, so a new fighter shows at once and a card changes when CREATOR ends.

const CARD: PackedScene = preload("res://scenes/ui/fighter_card.tscn")
const CREATE_CARD: PackedScene = preload("res://scenes/ui/create_card.tscn")
const CARD_WIDTH: float = 300.0

var _create_card: CreateCard

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _scroll: ScrollContainer = $Margin/Column/Scroll
@onready var _grid: GridContainer = $Margin/Column/Scroll/Grid


func _ready() -> void:
	_create_card = CREATE_CARD.instantiate()
	_create_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_create_card.opened.connect(_on_create_opened)
	_grid.add_child(_create_card)
	_apply_texts()
	_scroll.resized.connect(_update_columns)
	GameState.progress_changed.connect(_refresh_cards)
	Profile.created_changed.connect(_on_created_changed)
	Profile.language_changed.connect(_apply_texts)
	_update_columns()
	await _show_pictures()


# The title and the cards' texts (each card is filled again from the catalogue and `GameState`).
func _apply_texts() -> void:
	_title.text = Strings.t("fighters.title")
	_sync_cards()


# The cards of the fighters the account has now, in order, and the Create card where it belongs.
func _sync_cards() -> void:
	var order: Array[String] = CreatedFighters.list_order(
		Fighters.ids(), GameState.created, GameState.unlocked, GameState.active_hacks
	)
	var by_id: Dictionary[String, FighterCard] = {}
	for card: FighterCard in _cards():
		if order.has(card.fighter_id):
			by_id[card.fighter_id] = card
		else:
			_grid.remove_child(card)
			card.queue_free()
	var position: int = 0
	for fighter_id: String in order:
		var card: FighterCard = by_id.get(fighter_id)
		if card == null:
			card = CARD.instantiate()
			card.name = fighter_id.capitalize()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_grid.add_child(card)
			card.opened.connect(_on_card_opened)
		_grid.move_child(card, position)
		card.setup(fighter_id)
		position += 1
	_create_card.visible = CreatedFighters.show_create_card(
		GameState.created, GameState.active_hacks
	)
	_grid.move_child(_create_card, order.size() - _locked_count())


func _locked_count() -> int:
	var locked: int = 0
	for fighter_id: String in Fighters.ids():
		if not Hacks.is_fighter_unlocked(fighter_id, GameState.unlocked, GameState.active_hacks):
			locked += 1
	return locked


func _refresh_cards() -> void:
	_sync_cards()
	await _show_pictures()


func _on_created_changed(_id: String) -> void:
	await _refresh_cards()


# Renders the pictures that are not cached yet (a new or changed created fighter) and shows them.
func _show_pictures() -> void:
	await FighterPictures.ensure(self)
	if is_inside_tree():
		for card: FighterCard in _cards():
			card.set_picture(FighterPictures.cached(card.fighter_id))


func _cards() -> Array[FighterCard]:
	var cards: Array[FighterCard] = []
	for child: Node in _grid.get_children():
		if child is FighterCard:
			cards.append(child)
	return cards


# As many columns as fit the width, at least one.
func _update_columns() -> void:
	_grid.columns = maxi(1, int(_scroll.size.x / CARD_WIDTH))


func _on_card_opened(fighter_id: String) -> void:
	GameState.viewed_fighter = fighter_id
	Screens.go_to(Screens.FIGHTER)


func _on_create_opened() -> void:
	GameState.viewed_fighter = ""
	Screens.go_to(Screens.CREATOR)
