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
const DEVELOPER_CODE: PackedScene = preload("res://scenes/ui/developer_code.tscn")

var _level_buttons: Dictionary[String, Button] = {}
var _count_buttons: Dictionary[int, Button] = {}
var _language_buttons: Dictionary[String, Button] = {}
var _track_buttons: Dictionary[String, Button] = {}
## The name of the account that was just reset (the message names it); "" while no message shows.
var _reset_name: String = ""
var _code_panel: DeveloperCode = null

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _level_heading: Label = $Margin/Column/ContentScroll/Rows/LevelHeading
@onready var _level_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/LevelRow
@onready var _count_heading: Label = $Margin/Column/ContentScroll/Rows/CountHeading
@onready var _count_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/CountRow
@onready var _language_heading: Label = $Margin/Column/ContentScroll/Rows/LanguageHeading
@onready var _language_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/LanguageRow
@onready var _music_heading: Label = $Margin/Column/ContentScroll/Rows/MusicHeading
@onready var _music_switch: Button = $Margin/Column/ContentScroll/Rows/MusicSwitch
@onready var _track_heading: Label = $Margin/Column/ContentScroll/Rows/MusicTrackHeading
@onready var _tracks_row: HFlowContainer = $Margin/Column/ContentScroll/Rows/MusicTracksRow
@onready var _music_none: Label = $Margin/Column/ContentScroll/Rows/MusicNone
@onready var _about_button: Button = $Margin/Column/ContentScroll/Rows/AboutButton
@onready var _developer_switch: Button = $Margin/Column/ContentScroll/Rows/DeveloperSwitch
@onready var _developer_page: Button = $Margin/Column/ContentScroll/Rows/DeveloperPageButton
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
	_music_switch.pressed.connect(_on_music_pressed)
	_about_button.pressed.connect(func() -> void: Screens.go_to(Screens.ABOUT))
	_developer_switch.pressed.connect(_on_developer_pressed)
	_developer_page.pressed.connect(func() -> void: Screens.go_to(Screens.DEV))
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


func _on_music_pressed() -> void:
	var music: Dictionary = GameState.device["music"]
	_set_device(DeviceSettings.with_music(GameState.device, not music["on"], music["track"]))


func _on_track_pressed(track_id: String) -> void:
	var music: Dictionary = GameState.device["music"]
	_set_device(DeviceSettings.with_music(GameState.device, music["on"], track_id))


# Turning developer mode on asks for the code first; only `accepted` sets it. Off needs no code.
func _on_developer_pressed() -> void:
	if GameState.device["developer"]:
		_set_device(DeviceSettings.with_developer(GameState.device, false))
		return
	if _code_panel != null:
		return
	_code_panel = DEVELOPER_CODE.instantiate()
	_code_panel.accepted.connect(_on_code_accepted)
	_code_panel.cancelled.connect(_close_code_panel)
	add_child(_code_panel)
	_refresh()


func _on_code_accepted() -> void:
	_close_code_panel()
	_set_device(DeviceSettings.with_developer(GameState.device, true))


func _close_code_panel() -> void:
	if _code_panel != null:
		_code_panel.queue_free()
		_code_panel = null
	_refresh()


# A device choice is saved at once; a running track follows it (nothing starts outside a match).
func _set_device(device: Dictionary) -> void:
	GameState.device = device
	GameState.save()
	Music.refresh()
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
	_music_heading.text = Strings.t("music.title")
	_track_heading.text = Strings.t("music.track")
	_music_none.text = Strings.t("music.none")
	_about_button.text = Strings.t("settings.about")
	_developer_switch.text = Strings.t("dev.mode")
	_developer_page.text = Strings.t("dev.page")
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
	_refresh_music()
	var developer: bool = GameState.device["developer"]
	_developer_switch.set_pressed_no_signal(developer or _code_panel != null)
	_developer_page.visible = developer
	_choice_label.text = settings.summary()


# The Music block: the switch, one button per shipped track (the chosen one, or the first when
# none is chosen, is pressed) or the "no tracks" line.
func _refresh_music() -> void:
	var music: Dictionary = GameState.device["music"]
	_music_switch.set_pressed_no_signal(music["on"])
	_music_switch.text = Strings.t("music.on" if music["on"] else "music.off")
	var tracks: Array[Dictionary] = _shipped_tracks()
	var ids: Array[String] = []
	for track: Dictionary in tracks:
		ids.append(track["id"])
	if ids != _track_buttons.keys():
		_rebuild_track_buttons(tracks)
	var playing: String = MusicLibrary.track_for(tracks, music["track"]).get("id", "")
	for track_id: String in _track_buttons:
		_track_buttons[track_id].set_pressed_no_signal(track_id == playing)
	_track_heading.visible = not tracks.is_empty()
	_tracks_row.visible = not tracks.is_empty()
	_music_none.visible = tracks.is_empty()


func _shipped_tracks() -> Array[Dictionary]:
	var tracks: Array[Dictionary] = []
	var given: Variant = Music.tracks_source.call()
	if given is Array:
		for track: Variant in given:
			if track is Dictionary and track.get("id") is String and track.get("title") is String:
				tracks.append(track)
	return tracks


func _rebuild_track_buttons(tracks: Array[Dictionary]) -> void:
	for button: Button in _track_buttons.values():
		_tracks_row.remove_child(button)
		button.queue_free()
	_track_buttons.clear()
	var group: ButtonGroup = ButtonGroup.new()
	for track: Dictionary in tracks:
		var track_id: String = track["id"]
		var button: Button = _toggle("Track_%s" % track_id, track["title"], group)
		button.pressed.connect(_on_track_pressed.bind(track_id))
		_tracks_row.add_child(button)
		_track_buttons[track_id] = button


static func _toggle(node_name: String, text: String, group: ButtonGroup) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.toggle_mode = true
	button.button_group = group
	button.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)
	return button
