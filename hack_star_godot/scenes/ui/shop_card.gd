class_name ShopCard
extends PanelContainer
## One skin in the Shop (spec 10, D8, D9): its picture on a backdrop in the rarity's colour, the
## skin and fighter name, the rarity, and one of "Owned", "Unlock <fighter> first" or a **Buy**
## button (its price, "free" with unlimited credits, or how many credits are missing). The skin of
## the day has a gold ribbon and its discount; a Legendary skin glows (a gold border and a soft
## gold shadow). The card holds no rules: every text and state comes from `Shop` and `GameState`.

signal buy_pressed(fighter_id: String, skin_id: String)

const GLOW_COLOR: Color = Color(1.0, 0.82, 0.2, 0.55)
const GLOW_SIZE: int = 18
const CHIP_FONT_SIZE: int = 26
const CHIP_ICON_SIZE: float = 30.0

var fighter_id: String = ""
var skin_id: String = ""

@onready var _ribbon: Label = $Column/Ribbon
@onready var _backdrop: PanelContainer = $Column/Backdrop
@onready var _picture: TextureRect = $Column/Backdrop/Picture
@onready var _skin_label: Label = $Column/SkinLabel
@onready var _fighter_label: Label = $Column/FighterLabel
@onready var _rarity_label: Label = $Column/RarityLabel
@onready var _discount_label: Label = $Column/DiscountLabel
@onready var _status_chip: IconChip = $Column/StatusChip
@onready var _buy_button: Button = $Column/BuyButton


func _ready() -> void:
	_buy_button.pressed.connect(func() -> void: buy_pressed.emit(fighter_id, skin_id))
	_buy_button.icon = Icons.get_icon("coin")
	_status_chip.get_node("Row/Label").add_theme_font_size_override("font_size", CHIP_FONT_SIZE)
	_status_chip.get_node("Row/Icon").custom_minimum_size = Vector2.ONE * CHIP_ICON_SIZE


## Fills the card for one skin; `daily` marks the skin of the day (ribbon and discount line).
func setup(new_fighter_id: String, new_skin_id: String, daily: bool) -> void:
	fighter_id = new_fighter_id
	skin_id = new_skin_id
	var fighter: Dictionary = Fighters.get_fighter(fighter_id)
	var skin: Dictionary = Fighters.get_skin(fighter_id, skin_id)
	var rarity: String = skin["rarity"]
	_skin_label.text = skin["name"]
	_fighter_label.text = fighter["name"]
	_rarity_label.text = Rarity.display_name(rarity)
	_rarity_label.add_theme_color_override("font_color", Rarity.color(rarity))
	(_backdrop.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Rarity.color(rarity)
	_ribbon.text = Strings.t("shop.skinOfTheDay")
	_ribbon.visible = daily
	_set_glow(rarity == "Legendary")
	set_picture(FighterPictures.cached_skin(fighter_id, skin_id))
	var owned: bool = GameState.owns_skin(fighter_id, skin_id)
	var fighter_unlocked: bool = GameState.is_unlocked(fighter_id)
	_discount_label.visible = daily and not owned
	_discount_label.text = (
		Strings
		. t(
			"shop.discount",
			{
				"percent": roundi(Shop.DAILY_DISCOUNT * 100.0),
				"price": Strings.t("common.price", {"credits": Shop.price(rarity)}),
			}
		)
	)
	_status_chip.visible = owned or not fighter_unlocked
	_buy_button.visible = not owned and fighter_unlocked
	if owned:
		_status_chip.icon_name = "check"
		_status_chip.icon_color = Color(0.45, 0.9, 0.5)
		_status_chip.text = Strings.t("shop.owned")
	elif not fighter_unlocked:
		_status_chip.icon_name = "lock"
		_status_chip.icon_color = Rarity.LEGENDARY_GOLD
		_status_chip.text = Strings.t("fighters.unlockFirst", {"name": fighter["name"]})
	else:
		var cost: int = GameState.skin_price(fighter_id, skin_id)
		var result: Dictionary = Shop.try_buy(GameState.credits, cost, GameState.active_hacks)
		_buy_button.disabled = not result["ok"]
		_buy_button.text = Shop.buy_text(result, GameState.active_hacks)


func set_picture(texture: Texture2D) -> void:
	_picture.texture = texture


## True while the card glows (a Legendary skin).
func has_glow() -> bool:
	return (get_theme_stylebox("panel") as StyleBoxFlat).shadow_size > 0


## The text of the card's status: "Owned", "Unlock <fighter> first", or the Buy button's text.
func status_text() -> String:
	return _buy_button.text if _buy_button.visible else _status_chip.text


## The colour behind the picture.
func backdrop_color() -> Color:
	return (_backdrop.get_theme_stylebox("panel") as StyleBoxFlat).bg_color


## The line under the rarity of the skin of the day ("30% off · was 300 C"); empty when hidden.
func discount_text() -> String:
	return _discount_label.text if _discount_label.visible else ""


## True while the gold ribbon "SKIN OF THE DAY" shows.
func has_ribbon() -> bool:
	return _ribbon.visible


## The Buy button, shown while the skin can be bought or is too dear.
func buy_button() -> Button:
	return _buy_button


# A copy of the card style with a gold border and a soft gold shadow; the theme's style for
# the others.
func _set_glow(glowing: bool) -> void:
	if not glowing:
		remove_theme_stylebox_override("panel")
		return
	var style: StyleBoxFlat = (get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	style.border_color = Rarity.LEGENDARY_GOLD
	style.shadow_color = GLOW_COLOR
	style.shadow_size = GLOW_SIZE
	add_theme_stylebox_override("panel", style)
