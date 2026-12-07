class_name CreatorScreen
extends Control
## The creator screen (spec 15 D18, spec 17 D6; S1, S8, S21, S24, S25, S27, S34): the player designs
## a fighter — a name, one of the 5 types, a main and a second colour of 8, 5 heads, 5 bodies, 3
## hands and 3 legs — with a live 3D preview. `GameState.viewed_fighter` says what it does: a
## created fighter's id changes that
## fighter, anything else creates a new one. The title, the price and the button all come from
## `CreatedFighters` (`mode`, `cost`, `try_create` / `try_change`), so they never disagree.
## **Create** and **Save changes** call `Profile` and then open the Fighters list. Every text is a
## `Strings` key, painted again at a language change.
## Skin mode (spec 17 Step 6, D8; S5, S6, S7): when `GameState.viewed_skin` is not empty and the
## viewed fighter is a created one, the screen designs a skin of it — colours and parts only, so the
## name, type, price and credits are hidden. `CreatedSkins.NEW` makes a skin, "s1" … changes that
## one; **Save skin** is free, **Delete skin** (change only) asks first, and both go back to the
## fighter screen.

const SWATCH_SIZE: float = 76.0
const OPTION_HEIGHT: float = 76.0
const SWATCH_BORDER: float = 4.0
const SWATCH_CORNER: int = 12
const FOCUS_COLOR: Color = Color(1.0, 0.85, 0.3)
const DIALOG_WIDTH: int = 560
## Reasons of a refused creation or change that the notice (not the button) explains.
const NOTICE_KEYS: Dictionary[String, String] = {
	CreatedFighters.REASON_NAME: "creator.problem.name",
	CreatedFighters.REASON_LOOK: "creator.problem.look",
	CreatedFighters.REASON_LIMIT: "creator.problem.limit",
	CreatedFighters.REASON_CREATOR: "creator.problem.creator",
	CreatedFighters.REASON_INACTIVE: "creator.inactive",
}

## The look being designed, in the form of `CreatedFighters` (`type`, `main`, `second`, `head`,
## `body`, `hands`, `legs`).
var look: Dictionary = {}

# The id of the fighter being changed, "" when a new one is created.
var _fighter_id: String = ""
# Skin mode: a skin of the created fighter `_fighter_id` is designed (`_skin_id` "" = a new one).
var _skin_mode: bool = false
var _skin_id: String = ""
# The name problem is shown only after the player typed a name or tried to save.
var _name_touched: bool = false
var _preview_shown: bool = false
var _type_buttons: Dictionary[String, Button] = {}
var _main_buttons: Array[Button] = []
var _second_buttons: Array[Button] = []
var _head_buttons: Array[Button] = []
var _body_buttons: Array[Button] = []
var _hands_buttons: Array[Button] = []
var _legs_buttons: Array[Button] = []
@onready var _title: Label = $Margin/Column/Header/Title
@onready var _credits_chip: IconChip = $Margin/Column/Header/CreditsChip
@onready var _body: BoxContainer = $Margin/Column/Body
@onready var _stage: FighterStage = $Margin/Column/Body/StageFrame/FighterStage
@onready var _name_heading: Label = $Margin/Column/Body/Scroll/Rows/NameHeading
@onready var _name_edit: LineEdit = $Margin/Column/Body/Scroll/Rows/NameEdit
@onready var _notice: Label = $Margin/Column/Body/Scroll/Rows/Notice
@onready var _type_heading: Label = $Margin/Column/Body/Scroll/Rows/TypeHeading
@onready var _type_row: HFlowContainer = $Margin/Column/Body/Scroll/Rows/TypeRow
@onready var _main_heading: Label = $Margin/Column/Body/Scroll/Rows/MainHeading
@onready var _main_row: HFlowContainer = $Margin/Column/Body/Scroll/Rows/MainRow
@onready var _second_heading: Label = $Margin/Column/Body/Scroll/Rows/SecondHeading
@onready var _second_row: HFlowContainer = $Margin/Column/Body/Scroll/Rows/SecondRow
@onready var _head_heading: Label = $Margin/Column/Body/Scroll/Rows/HeadHeading
@onready var _head_row: HFlowContainer = $Margin/Column/Body/Scroll/Rows/HeadRow
@onready var _body_heading: Label = $Margin/Column/Body/Scroll/Rows/BodyHeading
@onready var _body_row: HFlowContainer = $Margin/Column/Body/Scroll/Rows/BodyRow
@onready var _hands_heading: Label = $Margin/Column/Body/Scroll/Rows/HandsHeading
@onready var _hands_row: HFlowContainer = $Margin/Column/Body/Scroll/Rows/HandsRow
@onready var _legs_heading: Label = $Margin/Column/Body/Scroll/Rows/LegsHeading
@onready var _legs_row: HFlowContainer = $Margin/Column/Body/Scroll/Rows/LegsRow
@onready var _price_chip: IconChip = $Margin/Column/Footer/PriceChip
@onready var _save_button: Button = $Margin/Column/Footer/SaveButton
@onready var _delete_skin_button: Button = $Margin/Column/Footer/DeleteSkinButton
@onready var _confirm: ConfirmationDialog = $ConfirmDialog


func _ready() -> void:
	_fighter_id = _opened_fighter()
	var row: Dictionary = _row_of(_fighter_id)
	_skin_mode = not _fighter_id.is_empty() and not GameState.viewed_skin.is_empty()
	var opened_look: Dictionary = row.get("look", CreatedFighters.default_look())
	if _skin_mode:
		_skin_id = _opened_skin(row)
		if not _skin_id.is_empty():
			opened_look = CreatedSkins.look_of(row, _skin_id)
	look = opened_look.duplicate()
	var opened_name: String = row.get("name", "")
	_name_edit.text = opened_name
	_build_options()
	_name_edit.text_changed.connect(_on_name_changed)
	_name_edit.text_submitted.connect(_on_name_submitted)
	_save_button.pressed.connect(_on_save_pressed)
	_save_button.icon = Icons.get_icon("check")
	_delete_skin_button.pressed.connect(_on_delete_skin_pressed)
	_confirm.confirmed.connect(_on_delete_skin_confirmed)
	for hidden: Control in _fighter_only_controls():
		hidden.visible = not _skin_mode
	_delete_skin_button.visible = _skin_mode and not _skin_id.is_empty()
	GameState.progress_changed.connect(_refresh)
	Profile.language_changed.connect(_apply_texts)
	resized.connect(_arrange)
	_arrange()
	_apply_texts()
	_show_preview()


## The result `Create` or `Save changes` would give now, without doing it (`CreatedFighters`'
## `try_create` / `try_change`: `ok`, `reason`, `cost`, `missing`). A new fighter that the account
## may not add (no CREATOR, or 15 already) is refused for that first, before the name. In skin mode
## it is free and only the look is checked.
func check() -> Dictionary:
	if _skin_mode:
		var valid: bool = CreatedSkins.valid_look(look)
		return {
			"ok": valid,
			"reason": "" if valid else CreatedFighters.REASON_LOOK,
			"cost": 0,
			"missing": 0
		}
	if _fighter_id.is_empty():
		if not CreatedFighters.can_add(GameState.created, GameState.active_hacks):
			var full: bool = GameState.created.size() >= CreatedFighters.MAX_CREATED
			var blocked: String = (
				CreatedFighters.REASON_LIMIT if full else CreatedFighters.REASON_CREATOR
			)
			return {"ok": false, "reason": blocked, "cost": 0, "missing": 0}
		return CreatedFighters.try_create(
			GameState.created, _name_edit.text, look, GameState.credits, GameState.active_hacks
		)
	return CreatedFighters.try_change(
		GameState.created,
		_fighter_id,
		_name_edit.text,
		look,
		GameState.credits,
		GameState.active_hacks
	)


# The created fighter to change (the viewed one), or "" to create a new one.
func _opened_fighter() -> String:
	var viewed: String = GameState.viewed_fighter
	var mode: String = CreatedFighters.mode(GameState.created, GameState.active_hacks, viewed)
	return viewed if mode == CreatedFighters.MODE_CHANGE else ""


func _row_of(fighter_id: String) -> Dictionary:
	for entry: Dictionary in GameState.created:
		if entry["id"] == fighter_id:
			return entry
	return {}


# The skin to change ("s1" …) when the viewed skin is one of the fighter's, else "" (a new skin).
func _opened_skin(row: Dictionary) -> String:
	for skin: Dictionary in row.get("skins", []):
		if skin["id"] == GameState.viewed_skin:
			return skin["id"]
	return ""


# What a skin does not have: a name, a type, a price and the credits.
func _fighter_only_controls() -> Array[Control]:
	return [_name_heading, _name_edit, _type_heading, _type_row, _price_chip, _credits_chip]


func _build_options() -> void:
	var type_group: ButtonGroup = ButtonGroup.new()
	for type_id: String in FighterTypes.IDS:
		var button: Button = _option("%sButton" % type_id.capitalize(), type_group)
		button.custom_minimum_size.x = 150.0
		button.pressed.connect(_on_type_pressed.bind(type_id))
		_type_row.add_child(button)
		_type_buttons[type_id] = button
	_build_swatches(_main_row, _main_buttons, "Main", "main")
	_build_swatches(_second_row, _second_buttons, "Second", "second")
	_build_shapes(_head_row, _head_buttons, "Head", "head", CreatedFighters.HEADS)
	_build_shapes(_body_row, _body_buttons, "Body", "body", CreatedFighters.BODIES)
	_build_shapes(_hands_row, _hands_buttons, "Hands", "hands", CreatedFighters.HANDS)
	_build_shapes(_legs_row, _legs_buttons, "Legs", "legs", CreatedFighters.LEGS)


func _build_swatches(
	row: HFlowContainer, buttons: Array[Button], prefix: String, key: String
) -> void:
	var group: ButtonGroup = ButtonGroup.new()
	for index: int in CreatedFighters.COLORS.size():
		var button: Button = _option("%s%d" % [prefix, index], group)
		var color: Color = Color.html(CreatedFighters.COLORS[index])
		button.custom_minimum_size = Vector2.ONE * SWATCH_SIZE
		for style_name: String in ["normal", "hover", "pressed", "hover_pressed"]:
			var selected: bool = style_name.ends_with("pressed")
			button.add_theme_stylebox_override(style_name, _swatch_style(color, selected))
		button.add_theme_stylebox_override("focus", _focus_style())
		button.pressed.connect(_on_color_pressed.bind(key, CreatedFighters.COLORS[index]))
		row.add_child(button)
		buttons.append(button)


func _build_shapes(
	row: HFlowContainer, buttons: Array[Button], prefix: String, key: String, shapes: Array[int]
) -> void:
	var group: ButtonGroup = ButtonGroup.new()
	for shape: int in shapes:
		var button: Button = _option("%s%dButton" % [prefix, shape], group)
		button.custom_minimum_size.x = 130.0
		button.pressed.connect(_on_shape_pressed.bind(key, shape))
		row.add_child(button)
		buttons.append(button)


static func _option(node_name: String, group: ButtonGroup) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.toggle_mode = true
	button.button_group = group
	button.custom_minimum_size = Vector2(0.0, OPTION_HEIGHT)
	return button


static func _swatch_style(color: Color, selected: bool) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(SWATCH_CORNER)
	style.set_border_width_all(int(SWATCH_BORDER))
	style.border_color = Color.WHITE if selected else color.darkened(0.45)
	return style


static func _focus_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.draw_center = false
	style.set_corner_radius_all(SWATCH_CORNER)
	style.set_border_width_all(int(SWATCH_BORDER))
	style.border_color = FOCUS_COLOR
	return style


func _apply_texts() -> void:
	_name_heading.text = Strings.t("creator.name")
	_name_edit.placeholder_text = Strings.t("creator.namePlaceholder")
	_type_heading.text = Strings.t("creator.type")
	_main_heading.text = Strings.t("creator.mainColor")
	_second_heading.text = Strings.t("creator.secondColor")
	_head_heading.text = Strings.t("creator.head")
	_body_heading.text = Strings.t("creator.body")
	_hands_heading.text = Strings.t("creator.hands")
	_legs_heading.text = Strings.t("creator.legs")
	_delete_skin_button.text = Strings.t("creator.deleteSkin")
	_confirm.title = Strings.t("creator.deleteSkin")
	_confirm.dialog_text = Strings.t("creator.deleteSkin.confirm")
	_confirm.ok_button_text = Strings.t("common.ok")
	_confirm.cancel_button_text = Strings.t("common.cancel")
	for type_id: String in _type_buttons:
		_type_buttons[type_id].text = FighterTypes.name_of(type_id)
	for buttons: Array[Button] in [_main_buttons, _second_buttons]:
		for index: int in buttons.size():
			buttons[index].tooltip_text = Strings.t("creator.color", {"n": index + 1})
	for index: int in _head_buttons.size():
		_head_buttons[index].text = Strings.t("creator.head.%d" % index)
	for index: int in _body_buttons.size():
		_body_buttons[index].text = Strings.t("creator.body.%d" % index)
	for index: int in _hands_buttons.size():
		_hands_buttons[index].text = Strings.t("creator.hands.%d" % index)
	for index: int in _legs_buttons.size():
		_legs_buttons[index].text = Strings.t("creator.legs.%d" % index)
	_refresh()


# The title, price, button and notice from `check()`, and the pressed options from `look`.
func _refresh() -> void:
	var changing: bool = not _fighter_id.is_empty()
	_title.text = Strings.t("creator.changeTitle" if changing else "creator.title")
	if _skin_mode:
		_title.text = Strings.t(
			"creator.skinChangeTitle" if not _skin_id.is_empty() else "creator.skinTitle"
		)
	_credits_chip.text = Hacks.credits_amount(GameState.credits, GameState.active_hacks)
	var price: int = CreatedFighters.cost(GameState.created, _fighter_id, GameState.active_hacks)
	_price_chip.text = Strings.t(
		"common.free" if price == 0 else "common.price", {"credits": price}
	)
	var result: Dictionary = check()
	_save_button.disabled = not result["ok"]
	_save_button.text = Strings.t("creator.saveChanges" if changing else "creator.create")
	if _skin_mode:
		_save_button.text = Strings.t("creator.saveSkin")
	if result["reason"] == CreatedFighters.REASON_CREDITS:
		_save_button.text = Strings.t("common.needMore", {"credits": result["missing"]})
	var notice: String = ""
	var notice_key: String = NOTICE_KEYS.get(result["reason"], "")
	if not notice_key.is_empty() and (_name_touched or result["reason"] != "name"):
		var maximum: int = CreatedFighters.MAX_NAME
		if result["reason"] == CreatedFighters.REASON_LIMIT:
			maximum = CreatedFighters.MAX_CREATED
		notice = Strings.t(notice_key, {"max": maximum})
	_notice.text = notice
	_notice.visible = not notice.is_empty()
	_show_choice()


# Presses the buttons of the current look, without a signal.
func _show_choice() -> void:
	for type_id: String in _type_buttons:
		_type_buttons[type_id].set_pressed_no_signal(type_id == look["type"])
	for index: int in CreatedFighters.COLORS.size():
		_main_buttons[index].set_pressed_no_signal(CreatedFighters.COLORS[index] == look["main"])
		_second_buttons[index].set_pressed_no_signal(
			CreatedFighters.COLORS[index] == look["second"]
		)
	for index: int in _head_buttons.size():
		_head_buttons[index].set_pressed_no_signal(CreatedFighters.HEADS[index] == look["head"])
	for index: int in _body_buttons.size():
		_body_buttons[index].set_pressed_no_signal(CreatedFighters.BODIES[index] == look["body"])
	for index: int in _hands_buttons.size():
		_hands_buttons[index].set_pressed_no_signal(
			CreatedFighters.HANDS[index] == look.get("hands", 0)
		)
	for index: int in _legs_buttons.size():
		_legs_buttons[index].set_pressed_no_signal(
			CreatedFighters.LEGS[index] == look.get("legs", 0)
		)


# The fighter in 3D in the look being designed; the look code is the skin (spec 15 D16). Only the
# first picture pops in: the later ones follow the taps at once.
func _show_preview() -> void:
	var preview_id: String = _fighter_id
	if preview_id.is_empty():
		preview_id = CreatedFighters.next_id(GameState.created)
	if preview_id.is_empty():
		preview_id = CreatedFighters.FIRST_ID
	_stage.show_fighter(preview_id, CreatedFighters.look_code(look))
	if _preview_shown:
		_stage.finish_reveal()
	_preview_shown = true


# Wide: the fighter on the left, the choices on the right. Tall: one column.
func _arrange() -> void:
	_body.vertical = size.x <= size.y


func _on_type_pressed(type_id: String) -> void:
	look["type"] = type_id
	_changed()


func _on_color_pressed(key: String, color: String) -> void:
	look[key] = color
	_changed()


func _on_shape_pressed(key: String, shape: int) -> void:
	look[key] = shape
	_changed()


func _changed() -> void:
	_show_preview()
	_refresh()


func _on_name_changed(_text: String) -> void:
	_name_touched = true
	_refresh()


func _on_name_submitted(_text: String) -> void:
	_on_save_pressed()


func _on_save_pressed() -> void:
	if _skin_mode:
		_save_skin()
		return
	_name_touched = true
	var result: Dictionary = check()
	if result["ok"]:
		if _fighter_id.is_empty():
			result = Profile.create_fighter(_name_edit.text, look)
		else:
			result = Profile.change_fighter(_fighter_id, _name_edit.text, look)
	if result["ok"]:
		Screens.go_to(Screens.FIGHTERS)
	else:
		_refresh()


# Saves the skin (free) and goes back to the fighter screen, which shows it. The player may have
# five skins already from another tab: then the notice says so.
func _save_skin() -> void:
	var result: Dictionary = check()
	if result["ok"]:
		if _skin_id.is_empty():
			result = Profile.add_skin(_fighter_id, look)
		else:
			result = Profile.change_skin(_fighter_id, _skin_id, look)
	if result["ok"]:
		GameState.viewed_skin = result["id"]
		Screens.go_to(Screens.FIGHTER)
		return
	_refresh()
	if result["reason"] == CreatedSkins.REASON_LIMIT:
		_notice.text = Strings.t("creator.skinLimit", {"max": CreatedSkins.MAX_SKINS})
		_notice.visible = true


func _on_delete_skin_pressed() -> void:
	_confirm.popup_centered_clamped(Vector2i(DIALOG_WIDTH, 0), 0.9)


func _on_delete_skin_confirmed() -> void:
	if Profile.delete_skin(_fighter_id, _skin_id)["ok"]:
		GameState.viewed_skin = ""
		Screens.go_to(Screens.FIGHTER)
