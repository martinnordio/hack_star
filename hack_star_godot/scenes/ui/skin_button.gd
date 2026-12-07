class_name SkinButton
extends Button
## One skin on the fighter screen (spec 09, G8): a picture of the fighter in that skin, its name
## and rarity (in the rarity's colour), framed in the rarity's colour — Legendary in a thicker
## gold frame; the Default skin keeps the plain frame. Choosing it previews it. A skin that is
## not owned shows a lock and its price (spec 10, S7).

const STYLES: Array[String] = ["normal", "hover", "pressed", "hover_pressed", "focus"]

var skin_id: String = ""
var _skin: Dictionary = {}
var _base_text: String = ""

@onready var _lock_badge: TextureRect = $LockBadge


func _ready() -> void:
	_lock_badge.texture = Icons.get_icon("lock")


## Fills the button from a skin of the catalogue; the buttons of one `group` choose one skin.
## Sizes and the plain and Legendary frames come from the theme.
func setup(skin: Dictionary, group: ButtonGroup) -> void:
	skin_id = skin["id"]
	_skin = skin
	var rarity: String = skin["rarity"]
	update_texts()
	toggle_mode = true
	button_group = group
	theme_type_variation = &"LegendarySkinButton" if rarity == "Legendary" else &"SkinButton"
	if rarity.is_empty():
		return
	var color: Color = Rarity.color(rarity)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		add_theme_color_override(color_name, color)
	add_theme_color_override("font_hover_pressed_color", color)
	for style_name: String in STYLES:
		var style: StyleBoxFlat = get_theme_stylebox(style_name).duplicate()
		style.border_color = color
		add_theme_stylebox_override(style_name, style)


## Writes the skin's name and the rarity in the current language again (the lock line goes; the
## screen sets it again with `set_lock`). The skin's name is never translated.
func update_texts() -> void:
	var rarity: String = _skin["rarity"]
	var rarity_name: String = Rarity.display_name(rarity)
	_base_text = _skin["name"] if rarity.is_empty() else "%s\n%s" % [_skin["name"], rarity_name]
	text = _base_text


## The skin's name again (a created fighter's skins are named in the current language); call
## `update_texts` after it.
func rename(skin_name: String) -> void:
	_skin["name"] = skin_name


## The colour of the frame around the picture.
func frame_color() -> Color:
	return (get_theme_stylebox("normal") as StyleBoxFlat).border_color


## A skin that is not owned shows a lock and `price_text` as a third line; an empty text takes
## both away (the skin is owned). The button still previews the skin.
func set_lock(price_text: String) -> void:
	_lock_badge.visible = not price_text.is_empty()
	text = _base_text if price_text.is_empty() else "%s\n%s" % [_base_text, price_text]


## True while the lock shows.
func is_locked() -> bool:
	return _lock_badge.visible


## Shows the fighter in this skin (null while the picture is not rendered yet).
func set_picture(texture: Texture2D) -> void:
	icon = texture
