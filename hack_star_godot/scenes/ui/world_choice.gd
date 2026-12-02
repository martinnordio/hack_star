class_name WorldChoice
extends Control
## The minimal world choice of home (spec 09, W2, D9, D10): a small panel over the screen with the
## built worlds (`Worlds.LIST`) as a scrolling list of buttons, the current one marked green with a
## tick, and a temporary row of buttons for the built sizes of the current world (spec 18, D14: it
## goes with the worlds screen of Step 16). A choice sets `GameState.world` and `world_size` (used
## by Play and Training, kept while the game is open) and closes the panel; a tap beside the panel
## closes it without a change.

signal chosen(world_id: String)

const BUTTON_SIZE: Vector2 = Vector2(400, 84)
const SIZE_BUTTON_SIZE: Vector2 = Vector2(128, 84)

@onready var _dim: ColorRect = $Dim
@onready var _title: Label = $Panel/Column/Title
@onready var _list: VBoxContainer = $Panel/Column/Scroll/Worlds
@onready var _sizes: HBoxContainer = $Panel/Column/Sizes


func _ready() -> void:
	_dim.gui_input.connect(_on_dim_input)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	for world_id: String in Worlds.built_ids():
		var button: Button = Button.new()
		button.name = button_name(world_id)
		button.custom_minimum_size = BUTTON_SIZE
		button.pressed.connect(choose.bind(world_id))
		_list.add_child(button)
	for size_id: String in WorldSizes.ids():
		var size_button: Button = Button.new()
		size_button.name = size_button_name(size_id)
		size_button.custom_minimum_size = SIZE_BUTTON_SIZE
		size_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_button.pressed.connect(choose_size.bind(size_id))
		_sizes.add_child(size_button)
	_mark()


## The node name of a world's button (`CanyonButton`, `SkyIslandsButton`).
static func button_name(world_id: String) -> String:
	return world_id.to_pascal_case() + "Button"


## The node name of a size's button (`SmallButton`, `MediumButton`, `LargeButton`).
static func size_button_name(size_id: String) -> String:
	return size_id.to_pascal_case() + "Button"


## Shows the panel with the current world marked.
func open() -> void:
	_mark()
	show()


## Makes `world_id` the world of Play and Training and closes the panel. The size stays when
## the world is built in it, else it is Small.
func choose(world_id: String) -> void:
	if Worlds.has_built_size(world_id):
		GameState.world = world_id
		if not Worlds.is_built(world_id, GameState.world_size):
			GameState.world_size = WorldSizes.SMALL
	hide()
	chosen.emit(GameState.world)


## Makes `size_id` the size of the current world, if the game has it built, and closes the panel.
func choose_size(size_id: String) -> void:
	if Worlds.is_built(GameState.world, size_id):
		GameState.world_size = size_id
	hide()
	chosen.emit(GameState.world)


func _apply_texts() -> void:
	_title.text = Strings.t("home.chooseWorld")


func _mark() -> void:
	for world_id: String in Worlds.built_ids():
		var button: Button = _list.get_node(button_name(world_id))
		var current: bool = world_id == GameState.world
		button.text = Worlds.world_name(world_id)
		button.theme_type_variation = &"GreenButton" if current else &""
		button.icon = Icons.get_icon("check" if current else "world")
	for size_id: String in WorldSizes.ids():
		var size_button: Button = _sizes.get_node(size_button_name(size_id))
		var current_size: bool = size_id == GameState.world_size
		size_button.visible = Worlds.is_built(GameState.world, size_id)
		size_button.text = WorldSizes.size_name(size_id)
		size_button.theme_type_variation = &"GreenButton" if current_size else &""


func _on_dim_input(event: InputEvent) -> void:
	var press: bool = event is InputEventMouseButton or event is InputEventScreenTouch
	if press and event.is_pressed():
		hide()
