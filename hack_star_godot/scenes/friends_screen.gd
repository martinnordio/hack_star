class_name FriendsScreen
extends Control
## The Friends screen: **Create a room** (this device is the host), or join a room by typing its
## code, scanning its QR code or opening a `?room=` address (spec 14, D14). It opens the lobby as
## soon as the room is entered and shows the server's reason in words when it is not.

const MESSAGE_COLOR: Color = Color(0.94, 0.95, 1.0)
const ERROR_COLOR: Color = Color(1.0, 0.55, 0.5)
## The `Strings` key of the camera messages, by the reason `QrScanner` gives (the hack screen's).
const CAMERA_MESSAGES: Dictionary[String, String] = {
	QrScanner.NOT_WEB: "hackScreen.noCamera",
	QrScanner.NO_CAMERA: "hackScreen.noCamera",
	QrScanner.DENIED: "hackScreen.cameraDenied",
	QrScanner.NEEDS_HTTPS: "hackScreen.needsHttps",
}

## True while a room is being opened.
var busy: bool = false
## Opens the camera; a test emits its signals instead.
var scanner: QrScanner
## Whether this build can scan; a test sets it before the screen is added.
var can_scan: bool = QrScanner.can_scan()
## How a screen is opened; a test replaces it to stay on this screen.
var go_to: Callable = Screens.go_to

var _entered: bool = false
# What the message line says: a `Strings` key, or the reason of a room error, so a language
# switch rewrites it.
var _message_key: String = ""
var _message_params: Dictionary = {}
var _message_is_room_error: bool = false

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _code_title: Label = $Margin/Column/Scroll/Content/CodeTitle
@onready var _create_button: Button = $Margin/Column/Scroll/Content/CreateButton
@onready var _code_edit: LineEdit = $Margin/Column/Scroll/Content/CodeRow/CodeEdit
@onready var _join_button: Button = $Margin/Column/Scroll/Content/CodeRow/JoinButton
@onready var _scan_button: Button = $Margin/Column/Scroll/Content/ScanButton
@onready var _scan_hint: Label = $Margin/Column/Scroll/Content/ScanHint
@onready var _message: Label = $Margin/Column/Scroll/Content/Message


func _ready() -> void:
	_create_button.pressed.connect(create_room)
	_join_button.pressed.connect(_on_join_pressed)
	_scan_button.pressed.connect(_on_scan_pressed)
	_code_edit.text_changed.connect(_on_code_changed)
	_code_edit.text_submitted.connect(join)
	_create_button.icon = Icons.get_icon("fighters")
	_join_button.icon = Icons.get_icon("check")
	_scan_button.icon = Icons.get_icon("eye")
	scanner = QrScanner.new()
	scanner.name = "QrScanner"
	scanner.scanned.connect(_on_scanned)
	scanner.failed.connect(_on_scan_failed)
	add_child(scanner)
	_scan_hint.visible = not can_scan
	_scan_hint.add_theme_color_override("font_color", MESSAGE_COLOR)
	_scan_button.disabled = not can_scan
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	RoomClient.room_changed.connect(_on_room_changed)
	# A game opened from a room link (`?room=`) joins at once.
	if not RoomClient.start_room.is_empty():
		var code: String = RoomClient.start_room
		RoomClient.start_room = ""
		join(code)


# A room that was not entered is given up when the screen goes (Back while connecting).
func _exit_tree() -> void:
	if RoomClient.room_changed.is_connected(_on_room_changed):
		RoomClient.room_changed.disconnect(_on_room_changed)
	if not _entered:
		RoomClient.leave()


## Opens a room; this device is its host.
func create_room() -> void:
	if busy:
		return
	_set_busy(true)
	RoomClient.create_room(_member())


## Joins the room with `text` (a code in any case, or a link with `?room=`).
func join(text: String) -> void:
	if busy:
		return
	var code: String = RoomLink.normalize(text)
	if not RoomLink.is_complete(code):
		_show_message("friends.codeLength", ERROR_COLOR, {"n": RoomProtocol.CODE_LENGTH})
		return
	_set_busy(true)
	RoomClient.join_room(code, _member())


# This device's player as the room sees it: the chosen fighter and skin, its power and the
# HYPERCHARGE hack.
func _member() -> Dictionary:
	var fighter: String = GameState.selected_fighter
	return RoomProtocol.member_for(
		fighter,
		GameState.selected_skins[fighter],
		GameState.power_of(fighter),
		Hacks.always_hypercharge(GameState.active_hacks)
	)


func _on_join_pressed() -> void:
	join(_code_edit.text)


func _on_scan_pressed() -> void:
	if not busy:
		_show_message("", MESSAGE_COLOR)
		scanner.start()


func _on_scanned(text: String) -> void:
	var code: String = RoomLink.normalize(text)
	# Other text that happens to start with four letters is not a code.
	var plain: bool = text.find("?") < 0
	if plain and text.strip_edges().length() != RoomProtocol.CODE_LENGTH:
		code = ""
	if RoomLink.is_complete(code):
		_code_edit.text = code
		join(code)
	else:
		_show_message("friends.notCode", ERROR_COLOR)


func _on_scan_failed(reason: String) -> void:
	_show_message(CAMERA_MESSAGES.get(reason, ""), ERROR_COLOR)


# Upper-case letters only, as they are typed.
func _on_code_changed(text: String) -> void:
	var letters: String = ""
	for character: String in text.to_upper():
		if character >= "A" and character <= "Z":
			letters += character
	if letters != text:
		_code_edit.text = letters
		_code_edit.caret_column = letters.length()
	_join_button.disabled = busy or not RoomLink.is_complete(letters)


func _on_room_changed() -> void:
	match RoomClient.state.status:
		RoomState.Status.IN_ROOM:
			_entered = true
			_show_message("", MESSAGE_COLOR)
			go_to.call(Screens.LOBBY)
		RoomState.Status.CONNECTING:
			_show_message("friends.connecting", MESSAGE_COLOR)
		RoomState.Status.FAILED, RoomState.Status.CLOSED:
			_set_busy(false)
			_show_room_error(RoomClient.state.error)


func _set_busy(value: bool) -> void:
	busy = value
	_create_button.disabled = value
	_code_edit.editable = not value
	_scan_button.disabled = value or not can_scan
	_join_button.disabled = value or not RoomLink.is_complete(_code_edit.text.to_upper())
	if value:
		_show_message("friends.connecting", MESSAGE_COLOR)


# Writes every text of this screen in the current language (D4).
func _apply_texts() -> void:
	_title.text = Strings.t("friends.title")
	_create_button.text = Strings.t("friends.create")
	_code_title.text = Strings.t("friends.haveCode")
	_code_edit.placeholder_text = Strings.t("friends.codePlaceholder")
	_join_button.text = Strings.t("friends.join")
	_scan_button.text = Strings.t("hackScreen.scan")
	_scan_hint.text = Strings.t("hackScreen.scanHint")
	_write_message()


# Shows `key` (a `Strings` key, "" for none).
func _show_message(key: String, color: Color, params: Dictionary = {}) -> void:
	_message_key = key
	_message_params = params
	_message_is_room_error = false
	_write_message()
	_message.add_theme_color_override("font_color", color)


# Shows the words of the room error `reason`.
func _show_room_error(reason: String) -> void:
	_message_key = reason
	_message_is_room_error = true
	_write_message()
	_message.add_theme_color_override("font_color", ERROR_COLOR)


func _write_message() -> void:
	if _message_is_room_error:
		_message.text = RoomProtocol.error_text(_message_key)
	elif _message_key.is_empty():
		_message.text = ""
	else:
		_message.text = Strings.t(_message_key, _message_params)
