class_name SettingsScreen
extends Control
## The Settings screen (spec 11, S2, S3; spec 15 Step 14, S6, S18, S20): the bot level (Easy,
## Medium, Hard) and the number of bots (1 to 5) as two rows of toggle buttons, the language (five
## toggle buttons named in their own language) and **Reset coins and trophies**, which asks first.
## A tap sets `GameState.match_settings` and saves at once, a language tap calls
## `Profile.set_language`; the buttons follow `GameState.progress_changed` (another tab saved a
## different choice) and the texts follow `Profile.language_changed`.

const BUTTON_HEIGHT: float = 72.0
const DIALOG_WIDTH: int = 560

var _level_buttons: Dictionary[String, Button] = {}
var _count_buttons: Dictionary[int, Button] = {}
var _language_buttons: Dictionary[String, Button] = {}
## The name of the account that was just reset (the message names it); "" while no message shows.
var _reset_name: String = ""

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _level_heading: Label = $Margin/Column/ContentScroll/Rows/LevelHeading
@onready var _level_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/LevelRow
@onready var _count_heading: Label = $Margin/Column/ContentScroll/Rows/CountHeading
@onready var _count_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/CountRow
@onready var _language_heading: Label = $Margin/Column/ContentScroll/Rows/LanguageHeading
@onready var _language_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/LanguageRow
@onready var _reset_button: Button = $Margin/Column/ContentScroll/Rows/ResetButton
@onready var _reset_message: Label = $Margin/Column/ContentScroll/Rows/ResetMessage
@onready var _choice_label: Label = $Margin/Column/ChoiceLabel
@onready var _confirm: ConfirmationDialog = $ConfirmDialog


func _ready() -> void:
	var level_group: ButtonGroup = ButtonGroup.new()
	for level_id: String in MatchSettings.level_ids():
		var button: Button = _toggle("%sButton" % level_id.capitalize(), "", level_group)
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
	var language_group: ButtonGroup = ButtonGroup.new()
	for language_id: String in Languages.IDS:
		var button: Button = _toggle(
			"Language_%s" % language_id, Languages.NAMES[language_id], language_group
		)
		button.custom_minimum_size.x = 150.0
		button.pressed.connect(_on_language_pressed.bind(language_id))
		_language_row.add_child(button)
		_language_buttons[language_id] = button
	_reset_button.pressed.connect(_on_reset_pressed)
	_confirm.confirmed.connect(_on_reset_confirmed)
	GameState.progress_changed.connect(_refresh)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	_refresh()


func _on_level_pressed(level_id: String) -> void:
	GameState.match_settings.bot_level = level_id
	GameState.save()
	_refresh()


func _on_count_pressed(count: int) -> void:
	GameState.match_settings.bot_count = count
	GameState.save()
	_refresh()


func _on_language_pressed(language_id: String) -> void:
	Profile.set_language(language_id)
	_refresh()


func _on_reset_pressed() -> void:
	_confirm.dialog_text = Strings.t("settings.reset.confirm", {"name": Profile.current_name()})
	_confirm.popup_centered_clamped(Vector2i(DIALOG_WIDTH, 0), 0.9)


func _on_reset_confirmed() -> void:
	_reset_name = Profile.current_name()
	Profile.reset_current()
	_apply_texts()


# Writes every text of this screen that has a `Strings` key, in the current language.
func _apply_texts() -> void:
	_title.text = Strings.t("settings.title")
	_level_heading.text = Strings.t("settings.botLevel")
	_count_heading.text = Strings.t("settings.botCount")
	for level_id: String in _level_buttons:
		_level_buttons[level_id].text = Strings.t("settings.level.%s" % level_id)
	_language_heading.text = Strings.t("settings.language")
	_reset_button.text = Strings.t("settings.reset")
	_confirm.title = Strings.t("settings.reset")
	_confirm.ok_button_text = Strings.t("common.yesReset")
	_confirm.cancel_button_text = Strings.t("common.cancel")
	_reset_message.visible = not _reset_name.is_empty()
	_reset_message.text = Strings.t("settings.reset.done", {"name": _reset_name})
	_refresh()


# Shows the choice in `GameState.match_settings` and `GameState.language`, without a tap.
func _refresh() -> void:
	var settings: MatchSettings = GameState.match_settings
	for level_id: String in _level_buttons:
		_level_buttons[level_id].set_pressed_no_signal(level_id == settings.bot_level)
	for count: int in _count_buttons:
		_count_buttons[count].set_pressed_no_signal(count == settings.bot_count)
	for language_id: String in _language_buttons:
		_language_buttons[language_id].set_pressed_no_signal(language_id == GameState.language)
	_choice_label.text = settings.summary()


static func _toggle(node_name: String, text: String, group: ButtonGroup) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.toggle_mode = true
	button.button_group = group
	button.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)
	return button
