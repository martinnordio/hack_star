class_name WorldsScreen
extends Control
## The worlds screen (spec 18, D14): every world as a card (`WorldCard`) in a scrolling grid, the
## free ones first, with the world-coin balance under the title. A size button chooses an
## unlocked world and size (kept per account, then back to home) or buys a locked one with
## world coins: the celebration shows it, or "Need N more world coins" when the balance is too
## low and nothing changes. The screen follows `progress_changed` and the language; it holds no
## rules (`WorldCoins` and `GameState.worlds` do).

const CARD_WIDTH: float = 340.0
const CELEBRATION_COLOR: Color = Color(1.0, 0.85, 0.3)
const NOTICE_NONE: String = ""
const NOTICE_NEED: String = "need"
const NOTICE_UNLOCKED: String = "unlocked"

var _cards: Dictionary[String, WorldCard] = {}
var _celebration: Celebration = Celebration.new()
var _notice: String = NOTICE_NONE
var _notice_missing: int = 0
var _notice_world: String = ""
var _notice_size: String = ""

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _chip: IconChip = $Margin/Column/BalanceRow/WorldCoinsChip
@onready var _message: Label = $Margin/Column/MessageLabel
@onready var _scroll: ScrollContainer = $Margin/Column/Scroll
@onready var _grid: GridContainer = $Margin/Column/Scroll/Content/Grid
@onready var _layer: Control = $Layer


func _ready() -> void:
	for world_id: String in Worlds.ids():
		var card: WorldCard = WorldCard.new(world_id)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_pressed.connect(_on_size_pressed)
		_grid.add_child(card)
		_cards[world_id] = card
	_scroll.resized.connect(_update_columns)
	GameState.progress_changed.connect(_refresh)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()


# The title, the balance, every card and the notice, in the current language.
func _apply_texts() -> void:
	_title.text = Strings.t("home.chooseWorld")
	_refresh()


func _refresh() -> void:
	_chip.text = str(GameState.worlds.coins)
	for card: WorldCard in _cards.values():
		card.refresh()
	_message.text = _notice_text()
	_message.visible = _notice != NOTICE_NONE
	_update_columns()


# As many columns as fit the width, at least one; a column is as wide as the widest card needs.
func _update_columns() -> void:
	var widest: float = CARD_WIDTH
	for card: Control in _grid.get_children():
		widest = maxf(widest, card.get_combined_minimum_size().x)
	var gap: float = _grid.get_theme_constant("h_separation")
	var room: float = _scroll.size.x - _scroll.get_v_scroll_bar().get_combined_minimum_size().x
	_grid.columns = maxi(1, int((room + gap) / (widest + gap)))


# An unlocked size is chosen and the screen goes home; a locked one is bought.
func _on_size_pressed(world_id: String, size_id: String) -> void:
	if GameState.worlds.is_unlocked(world_id, size_id):
		if GameState.worlds.choose(world_id, size_id):
			Screens.go_home()
		return
	var result: Dictionary = GameState.worlds.buy(world_id, size_id)
	if result["ok"]:
		_show_notice(NOTICE_UNLOCKED, 0, world_id, size_id)
		_celebrate()
	elif result["reason"] == WorldCoins.REASON_COINS:
		_show_notice(NOTICE_NEED, int(result["missing"]), world_id, size_id)


func _show_notice(kind: String, missing: int, world_id: String, size_id: String) -> void:
	_notice = kind
	_notice_missing = missing
	_notice_world = world_id
	_notice_size = size_id
	_refresh()


func _notice_text() -> String:
	match _notice:
		NOTICE_NEED:
			return Strings.t("worlds.needMore", {"coins": _notice_missing})
		NOTICE_UNLOCKED:
			return (
				Strings
				. t(
					"worlds.unlocked",
					{
						"world": Worlds.world_name(_notice_world),
						"size": WorldSizes.size_name(_notice_size),
					}
				)
			)
	return ""


# The notice pops with a burst of stars.
func _celebrate() -> void:
	await get_tree().process_frame
	if is_inside_tree() and _message.visible:
		_celebration.play(_layer, _message, CELEBRATION_COLOR)
