extends Control
## The hack screen: type or scan a code, see what it unlocked, the list of active hacks and a way
## to turn them all off (spec 05, D6–D9). The server checks every code (`HackServer`).

const MESSAGE_COLOR: Color = Color(0.94, 0.95, 1.0)
const SUCCESS_COLOR: Color = Color(1.0, 0.85, 0.3)
const ERROR_COLOR: Color = Color(1.0, 0.55, 0.5)
const MAX_CODE_LENGTH: int = 100
## The time left of the active hacks is refreshed this often while the screen is open.
const REFRESH_SECONDS: float = 60.0
## The `Strings` key of the camera messages of D8, by the reason `QrScanner` gives.
const CAMERA_MESSAGES: Dictionary[String, String] = {
	QrScanner.NOT_WEB: "hackScreen.noCamera",
	QrScanner.NO_CAMERA: "hackScreen.noCamera",
	QrScanner.DENIED: "hackScreen.cameraDenied",
	QrScanner.NEEDS_HTTPS: "hackScreen.needsHttps",
}
const CONFIRM_WIDTH: int = 560
## The message keys of the world-coin results (D12).
const WORLD_COIN_KEY: String = "worlds.codeEarned"
const WORLD_WAIT_KEY: String = "worlds.codeWait"

## True while a code is being checked.
var busy: bool = false
## Opens the camera; a test emits its signals instead.
var scanner: QrScanner
## Whether this build can scan (D10); a test sets it before the screen is added.
var can_scan: bool = QrScanner.can_scan()
## Minutes the dates are shifted from UTC (the device's time zone); a test sets it.
var utc_offset_minutes: int = int(Time.get_time_zone_from_system()["bias"])

var _celebration: Celebration = Celebration.new()
# The message on screen as a `Strings` key with its parameters, so a language change rewrites it.
var _message_key: String = ""
var _message_params: Dictionary = {}

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _code_edit: LineEdit = $Margin/Column/Scroll/Content/CodeRow/CodeEdit
@onready var _use_button: Button = $Margin/Column/Scroll/Content/CodeRow/UseButton
@onready var _scan_button: Button = $Margin/Column/Scroll/Content/ScanButton
@onready var _scan_hint: Label = $Margin/Column/Scroll/Content/ScanHint
@onready var _message: Label = $Margin/Column/Scroll/Content/Message
@onready var _active_title: Label = $Margin/Column/Scroll/Content/ActiveTitle
@onready var _active_list: VBoxContainer = $Margin/Column/Scroll/Content/ActiveList
@onready var _world_title: Label = $Margin/Column/Scroll/Content/WorldTitle
@onready var _world_list: VBoxContainer = $Margin/Column/Scroll/Content/WorldList
@onready var _reset_button: Button = $Margin/Column/Scroll/Content/ResetButton
@onready var _qr_button: Button = $Margin/Column/Scroll/Content/QrButton
@onready var _confirm: ConfirmationDialog = $ConfirmDialog


func _ready() -> void:
	_code_edit.max_length = MAX_CODE_LENGTH
	_code_edit.text_submitted.connect(submit)
	_use_button.pressed.connect(_on_use_pressed)
	_reset_button.pressed.connect(_on_reset_pressed)
	_qr_button.pressed.connect(_on_qr_pressed)
	_scan_button.pressed.connect(_on_scan_pressed)
	_confirm.confirmed.connect(_on_reset_confirmed)
	_message.resized.connect(_center_message_pivot)
	_use_button.icon = Icons.get_icon("check")
	_scan_button.icon = Icons.get_icon("eye")
	_reset_button.icon = Icons.get_icon("close")
	_qr_button.icon = Icons.get_icon("qr")
	scanner = QrScanner.new()
	scanner.name = "QrScanner"
	scanner.scanned.connect(_on_scanned)
	scanner.failed.connect(_on_scan_failed)
	add_child(scanner)
	_scan_hint.visible = not can_scan
	_scan_hint.add_theme_color_override("font_color", MESSAGE_COLOR)
	_scan_button.disabled = not can_scan
	GameState.progress_changed.connect(_refresh)
	Profile.language_changed.connect(_apply_texts)
	var refresh_timer: Timer = Timer.new()
	refresh_timer.name = "RefreshTimer"
	refresh_timer.wait_time = REFRESH_SECONDS
	refresh_timer.timeout.connect(_refresh)
	add_child(refresh_timer)
	refresh_timer.start()
	_apply_texts()
	# A game opened from a QR link (`?hack=`, D9) redeems its code here.
	if not GameState.start_code.is_empty():
		var code: String = GameState.start_code
		GameState.start_code = ""
		submit(code)


## Checks a typed or scanned code (a world-coin code in the game, any other with the server) and
## shows the outcome.
func submit(text: String) -> void:
	if busy or Hacks.normalize_code(text).is_empty():
		return
	_set_busy(true)
	_show_message("hackScreen.checking", MESSAGE_COLOR)
	var result: Dictionary = await GameState.redeem_code(text)
	if not is_inside_tree():
		return
	_set_busy(false)
	match result["status"]:
		HackServer.STATUS_OK:
			_code_edit.text = ""
			_refresh()
			_celebrate(
				"hackScreen.unlocked", {"name": result["name"], "hack_id": result.get("id", "")}
			)
		WorldCoinCodes.STATUS_WORLD_COINS:
			_code_edit.text = ""
			_refresh()
			_celebrate(WORLD_COIN_KEY, {"coins": result["coins"]})
		WorldCoinCodes.STATUS_WAIT:
			_show_message(WORLD_WAIT_KEY, ERROR_COLOR, {"until": result["until"]})
		HackServer.STATUS_UNKNOWN:
			_show_message("hackScreen.unknownCode", ERROR_COLOR)
		_:
			_show_message("hackScreen.serverDown", ERROR_COLOR)


func _on_use_pressed() -> void:
	submit(_code_edit.text)


func _on_scan_pressed() -> void:
	if not busy:
		_show_message("", MESSAGE_COLOR)
		scanner.start()


## A scanned link or plain code goes the same way as a typed code.
func _on_scanned(text: String) -> void:
	var code: String = Hacks.code_from_scan(text)
	if code.is_empty():
		_show_message("hackScreen.unknownCode", ERROR_COLOR)
		return
	submit(code)


func _on_scan_failed(reason: String) -> void:
	_show_message(CAMERA_MESSAGES.get(reason, ""), ERROR_COLOR)


func _on_qr_pressed() -> void:
	Screens.go_to(Screens.QR)


func _on_reset_pressed() -> void:
	if not GameState.active_hacks.is_empty():
		_confirm.popup_centered_clamped(Vector2i(CONFIRM_WIDTH, 0), 0.9)


func _on_reset_confirmed() -> void:
	GameState.reset_hacks()
	_refresh()
	_show_message("hackScreen.allOff", MESSAGE_COLOR)


func _set_busy(value: bool) -> void:
	busy = value
	_code_edit.editable = not value
	_use_button.disabled = value
	_scan_button.disabled = value or not can_scan
	_qr_button.disabled = value
	_reset_button.disabled = value or GameState.active_hacks.is_empty()


func _refresh() -> void:
	for row: Node in _active_list.get_children():
		_active_list.remove_child(row)
		row.queue_free()
	var current: int = int(GameState.clock.call())
	for hack_id: String in GameState.active_hacks:
		var until: int = GameState.hack_until.get(hack_id, Hacks.FOREVER)
		_add_row(
			"Row_" + hack_id,
			"%s · %s" % [Hacks.display_name(hack_id), Hacks.time_left_text(until, current)],
			Hacks.description(hack_id)
		)
	if GameState.active_hacks.is_empty():
		_add_row("Row_none", Strings.t("hackScreen.none"), "")
	_reset_button.disabled = busy or GameState.active_hacks.is_empty()
	_refresh_world_codes(current)


# The world-coin codes this account used, each with when it works again (S16).
func _refresh_world_codes(current: int) -> void:
	for row: Node in _world_list.get_children():
		_world_list.remove_child(row)
		row.queue_free()
	var used: Array[Dictionary] = WorldCoinCodes.entries(GameState.worlds.used_codes, current)
	for entry: Dictionary in used:
		var again: String = Strings.t("worlds.usedReady")
		if not entry["ready"]:
			again = Strings.t("worlds.usedAgain", {"date": _date_text(entry["again_at"])})
		var title: String = (
			"%s · %s" % [entry["code"], Strings.t("worlds.coinsAmount", {"coins": entry["coins"]})]
		)
		_add_row("Row_" + String(entry["code"]), title, again, _world_list)
	if used.is_empty():
		_add_row("Row_none", Strings.t("worlds.usedNone"), "", _world_list)


func _date_text(unix: int) -> String:
	return WorldCoinCodes.date_text(unix, utc_offset_minutes)


# Writes every text of this screen that has a `Strings` key, in the current language.
func _apply_texts() -> void:
	_title.text = Strings.t("hackScreen.title")
	_code_edit.placeholder_text = Strings.t("hackScreen.codePlaceholder")
	_use_button.text = Strings.t("hackScreen.use")
	_scan_button.text = Strings.t("hackScreen.scan")
	_scan_hint.text = Strings.t("hackScreen.scanHint")
	_active_title.text = Strings.t("hackScreen.active")
	_world_title.text = Strings.t("worlds.usedTitle")
	_reset_button.text = Strings.t("hackScreen.turnOff")
	_qr_button.text = Strings.t("hackScreen.qr")
	_confirm.title = Strings.t("hackScreen.turnOffConfirm")
	_confirm.dialog_text = Strings.t("hackScreen.turnOffConfirm")
	_confirm.ok_button_text = Strings.t("hackScreen.turnOffYes")
	_confirm.cancel_button_text = Strings.t("common.cancel")
	_write_message()
	_refresh()


# A row of a list: the name and time left, and under it what the hack does.
func _add_row(
	row_name: String, title: String, description: String, list: VBoxContainer = _active_list
) -> void:
	var row: VBoxContainer = VBoxContainer.new()
	row.name = row_name
	var title_label: Label = Label.new()
	title_label.name = "Title"
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(title_label)
	if not description.is_empty():
		var description_label: Label = Label.new()
		description_label.name = "Description"
		description_label.text = description
		description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description_label.modulate = Color(1, 1, 1, 0.8)
		row.add_child(description_label)
	list.add_child(row)


func _show_message(key: String, color: Color, params: Dictionary = {}) -> void:
	_message_key = key
	_message_params = params
	_write_message()
	_message.add_theme_color_override("font_color", color)


# The message's text in the current language; a hack the game knows is named in it by its own
# translated name, one it does not know by the server's name.
func _write_message() -> void:
	var params: Dictionary = _message_params.duplicate()
	var hack_id: String = params.get("hack_id", "")
	if Hacks.is_known(hack_id):
		params["name"] = Hacks.display_name(hack_id)
	if params.has("until"):
		params["date"] = _date_text(int(params["until"]))
	_message.text = Strings.t(_message_key, params) if not _message_key.is_empty() else ""


func _center_message_pivot() -> void:
	_message.pivot_offset = _message.size / 2.0


# The message pops and a burst of stars flies out of it.
func _celebrate(key: String, params: Dictionary) -> void:
	_show_message(key, SUCCESS_COLOR, params)
	_celebration.play(self, _message, SUCCESS_COLOR)
