class_name SettingsScreen
extends Control
## The Settings screen (spec 11, S2, S3): the bot level (Easy, Medium, Hard) and the number of bots
## (1 to 5) as two rows of toggle buttons. A tap sets `GameState.match_settings` and saves at once;
## the buttons follow `GameState.progress_changed` (another tab saved a different choice).

const BUTTON_HEIGHT: float = 72.0

var _level_buttons: Dictionary[String, Button] = {}
var _count_buttons: Dictionary[int, Button] = {}

@onready var _level_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/LevelRow
@onready var _count_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/CountRow
@onready var _choice_label: Label = $Margin/Column/ChoiceLabel


func _ready() -> void:
	var level_group: ButtonGroup = ButtonGroup.new()
	for level_id: String in MatchSettings.level_ids():
		var button: Button = _toggle(
			"%sButton" % level_id.capitalize(), level_id.capitalize(), level_group
		)
		button.custom_minimum_size.x = 150.0
		button.pressed.connect(_on_level_pressed.bind(level_id))
		_level_row.add_child(button)
		_level_buttons[level_id] = button
	var count_group: ButtonGroup = ButtonGroup.new()
	for count: int in range(MatchSettings.MIN_BOTS, MatchSettings.MAX_SETTINGS_BOTS + 1):
		var button: Button = _toggle("Count%dButton" % count, str(count), count_group)
		button.custom_minimum_size.x = BUTTON_HEIGHT
		button.pressed.connect(_on_count_pressed.bind(count))
		_count_row.add_child(button)
		_count_buttons[count] = button
	GameState.progress_changed.connect(_refresh)
	_refresh()


func _on_level_pressed(level_id: String) -> void:
	GameState.match_settings.bot_level = level_id
	GameState.save()
	_refresh()


func _on_count_pressed(count: int) -> void:
	GameState.match_settings.bot_count = count
	GameState.save()
	_refresh()


# Shows the choice in `GameState.match_settings`, without a tap.
func _refresh() -> void:
	var settings: MatchSettings = GameState.match_settings
	for level_id: String in _level_buttons:
		_level_buttons[level_id].set_pressed_no_signal(level_id == settings.bot_level)
	for count: int in _count_buttons:
		_count_buttons[count].set_pressed_no_signal(count == settings.bot_count)
	_choice_label.text = settings.summary()


static func _toggle(node_name: String, text: String, group: ButtonGroup) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.toggle_mode = true
	button.button_group = group
	button.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)
	return button
