class_name WorldCard
extends PanelContainer
## One world on the worlds screen (spec 18, D14): a strip of its colours, its name (with a lock
## while no size of it is unlocked) and a button for each of the three sizes. A size button is
## **selected** (green, a tick), **unlocked** (choose it), **buyable** (its price in world coins,
## the package price on a locked world, 250 for the next size of an owned world) or **needs** the
## size before it (disabled). The card holds no rules: the states and prices come from
## `WorldCoins`, and a press only emits `size_pressed`.

signal size_pressed(world_id: String, size_id: String)

const STATE_SELECTED: String = "selected"
const STATE_UNLOCKED: String = "unlocked"
const STATE_BUY: String = "buy"
const STATE_NEEDS: String = "needs"
## The colour roles of a world's style shown in the strip, and the strip of the canyon, which has
## no style (its own scene: sand, rock, boulder, cactus and a flower).
const SWATCH_ROLES: Array[String] = ["ground", "border", "block_top", "plant", "accent_2"]
const CANYON_SWATCH: Array[Color] = [
	Color("d6ad7e"), Color("e65a2a"), Color("a83a20"), Color("3fd35c"), Color("ff4f9e")
]
const SWATCH_HEIGHT: float = 28.0
const BUTTON_HEIGHT: float = 76.0
const BUTTON_FONT_SIZE: int = 30
const BUTTON_ICON_WIDTH: int = 36
const LOCK_COLOR: Color = Color(1.0, 0.82, 0.2)

var world_id: String = ""

var _name_label: Label
var _lock: TextureRect
var _buttons: Dictionary[String, Button] = {}


func _init(new_world_id: String = "") -> void:
	world_id = new_world_id
	name = world_id.to_pascal_case()
	var column: VBoxContainer = VBoxContainer.new()
	column.name = "Column"
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	column.add_child(_build_swatch())
	column.add_child(_build_title())
	for size_id: String in WorldSizes.ids():
		var button: Button = _build_button(size_id)
		_buttons[size_id] = button
		column.add_child(button)


## Which state a size button of `world_id` is in for an account that bought `unlocked` and
## has `chosen_world` in `chosen_size` chosen.
static func button_state(
	unlocked: Dictionary[String, int],
	world_id: String,
	size_id: String,
	chosen_world: String,
	chosen_size: String
) -> String:
	if WorldCoins.is_unlocked(unlocked, world_id, size_id):
		if world_id == chosen_world and size_id == chosen_size:
			return STATE_SELECTED
		return STATE_UNLOCKED
	if WorldCoins.price(unlocked, world_id, size_id) != WorldCoins.NO_PRICE:
		return STATE_BUY
	return STATE_NEEDS


## The colours of the strip of a world: its style's, or the canyon's.
static func swatch_colors(for_world: String) -> Array[Color]:
	if not WorldStyles.has_style(for_world):
		return CANYON_SWATCH.duplicate()
	var colors: Dictionary = WorldStyles.style(for_world)["colors"]
	var result: Array[Color] = []
	for role: String in SWATCH_ROLES:
		result.append(colors[role])
	return result


## Writes the card from the account's worlds and choice, in the current language.
func refresh() -> void:
	var unlocked: Dictionary[String, int] = GameState.worlds.unlocked
	_name_label.text = Worlds.world_name(world_id)
	_lock.visible = WorldCoins.highest(unlocked, world_id) < 0
	for size_id: String in WorldSizes.ids():
		var state: String = button_state(
			unlocked, world_id, size_id, GameState.world, GameState.world_size
		)
		_show_state(_buttons[size_id], size_id, state, unlocked)


## The button of a size (`SmallButton`, `MediumButton`, `LargeButton`).
func size_button(size_id: String) -> Button:
	return _buttons[size_id]


## The state a size button shows now (one of the `STATE_` constants).
func state_of(size_id: String) -> String:
	return String(_buttons[size_id].get_meta("state", ""))


func _show_state(
	button: Button, size_id: String, state: String, unlocked: Dictionary[String, int]
) -> void:
	var size_name: String = WorldSizes.size_name(size_id)
	button.set_meta("state", state)
	button.disabled = state == STATE_NEEDS
	button.theme_type_variation = &"GreenButton" if state == STATE_SELECTED else &""
	match state:
		STATE_SELECTED:
			button.text = size_name
			button.icon = Icons.get_icon("check")
		STATE_UNLOCKED:
			button.text = size_name
			button.icon = Icons.get_icon("world")
		STATE_BUY:
			var price: int = WorldCoins.price(unlocked, world_id, size_id)
			button.text = Strings.t("worlds.sizeBuy", {"size": size_name, "price": price})
			button.icon = Icons.get_icon("world_coin")
		_:
			var first: String = WorldSizes.size_name(
				WorldSizes.IDS[WorldSizes.index_of(size_id) - 1]
			)
			button.text = Strings.t("worlds.sizeNeeds", {"size": size_name, "first": first})
			button.icon = Icons.get_icon("lock")


func _build_swatch() -> HBoxContainer:
	var strip: HBoxContainer = HBoxContainer.new()
	strip.name = "Swatch"
	strip.add_theme_constant_override("separation", 0)
	for color: Color in swatch_colors(world_id):
		var part: ColorRect = ColorRect.new()
		part.color = color
		part.custom_minimum_size = Vector2(0.0, SWATCH_HEIGHT)
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strip.add_child(part)
	return strip


func _build_title() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Title"
	_name_label = Label.new()
	_name_label.name = "NameLabel"
	_name_label.theme_type_variation = &"SubheadingLabel"
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_name_label)
	_lock = TextureRect.new()
	_lock.name = "Lock"
	_lock.texture = Icons.get_icon("lock")
	_lock.modulate = LOCK_COLOR
	_lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_lock.custom_minimum_size = Vector2.ONE * BUTTON_ICON_WIDTH
	row.add_child(_lock)
	return row


func _build_button(size_id: String) -> Button:
	var button: Button = Button.new()
	button.name = size_id.to_pascal_case() + "Button"
	button.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)
	button.add_theme_constant_override("icon_max_width", BUTTON_ICON_WIDTH)
	button.pressed.connect(func() -> void: size_pressed.emit(world_id, size_id))
	return button
