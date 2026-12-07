class_name QrPage
extends Control
## The QR page: a password first (S13, D20), then a large QR code for each hack code, to scan from
## the screen or to save as an image (spec 05, S10 and D10). The world-coin codes (spec 18, S18)
## come first, from `WorldCoinCodes`, so they show at once; the hack codes come from the server
## (`HackServer.list_hacks`), asked only after the right password.

const MESSAGE_COLOR: Color = Color(0.94, 0.95, 1.0)
const ERROR_COLOR: Color = Color(1.0, 0.55, 0.5)
const QR_DISPLAY_SIZE: float = 320.0
const LOCAL_GAME_ADDRESS: String = "http://localhost:8060/"

## Where **Save image** writes a file outside the web export.
var save_folder: String = "user://"

var _codes_shown: bool = false
# The key of the message on screen, so a language change rewrites it.
var _message_key: String = ""

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _password: VBoxContainer = $Margin/Column/Password
@onready var _intro: Label = $Margin/Column/Password/Intro
@onready var _password_edit: LineEdit = $Margin/Column/Password/PasswordEdit
@onready var _password_message: Label = $Margin/Column/Password/PasswordMessage
@onready var _ok_button: Button = $Margin/Column/Password/OkButton
@onready var _scroll: ScrollContainer = $Margin/Column/Scroll
@onready var _world_title: Label = $Margin/Column/Scroll/Content/WorldTitle
@onready var _world_rows: HFlowContainer = $Margin/Column/Scroll/Content/WorldRows
@onready var _message: Label = $Margin/Column/Scroll/Content/Message
@onready var _rows: HFlowContainer = $Margin/Column/Scroll/Content/Rows


func _ready() -> void:
	_password_message.add_theme_color_override("font_color", ERROR_COLOR)
	_password_edit.text_submitted.connect(submit_password)
	_ok_button.pressed.connect(func() -> void: submit_password(_password_edit.text))
	_ok_button.icon = Icons.get_icon("check")
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	_scroll.hide()
	_password.show()
	_password_edit.grab_focus()


## Checks the password (S13). The right one shows the codes, loaded from the server only now; a
## wrong one shows "Wrong password" and no code, and the server is not asked. Returns whether
## the password was right.
func submit_password(text: String) -> bool:
	if _codes_shown:
		return true
	if not QrPassword.accepts(text):
		_password_message.text = Strings.t("qr.wrongPassword")
		_password_edit.clear()
		_password_edit.grab_focus()
		return false
	_codes_shown = true
	_password_message.text = ""
	_password.hide()
	_scroll.show()
	_show_world_coin_codes()
	_load_codes()
	return true


func _apply_texts() -> void:
	_title.text = Strings.t("qr.title")
	_intro.text = Strings.t("qr.passwordIntro")
	_password_edit.placeholder_text = Strings.t("qr.passwordLabel")
	_ok_button.text = Strings.t("common.ok")
	_world_title.text = Strings.t("worlds.qrTitle")
	if not _password_message.text.is_empty():
		_password_message.text = Strings.t("qr.wrongPassword")
	_write_message()
	for row: Node in _world_rows.get_children():
		_apply_row_texts(row)
	for row: Node in _rows.get_children():
		_apply_row_texts(row)


# The page's message in the current language (`_message_key` is "" until the list is asked for).
func _write_message() -> void:
	_message.text = Strings.t(_message_key) if not _message_key.is_empty() else ""


func _show_message(key: String, color: Color) -> void:
	_message_key = key
	_write_message()
	_message.add_theme_color_override("font_color", color)


# The world-coin codes are the game's own (`WorldCoinCodes`), so they show at once, before and
# without the server's list.
func _show_world_coin_codes() -> void:
	for entry: Dictionary in WorldCoinCodes.CODES:
		var row: Control = _build_row(
			{"code": entry["code"], "id": "", "name": "", "coins": entry["coins"]}
		)
		_world_rows.add_child(row)


func _load_codes() -> void:
	_show_message("common.loading", MESSAGE_COLOR)
	var result: Dictionary = await HackServer.list_hacks()
	if not is_inside_tree():
		return
	if result["status"] != HackServer.STATUS_OK:
		_show_message("hackScreen.serverDown", ERROR_COLOR)
		return
	_show_message("qr.intro", MESSAGE_COLOR)
	var hacks: Array[Dictionary] = []
	hacks.assign(result["hacks"])
	for hack: Dictionary in hacks:
		_rows.add_child(_build_row(hack))


## The address of the game, which a QR code opens (D9 of spec 05).
static func game_address() -> String:
	if OS.has_feature("web"):
		var address: Variant = JavaScriptBridge.eval("location.origin + location.pathname")
		if address is String and not (address as String).is_empty():
			return address
	return LOCAL_GAME_ADDRESS


## Saves the QR image of a hack code: a download in the web export, else a PNG in
## `save_folder`. Returns the path of the file, or an empty string for a download or a failure.
func save_image(code: String) -> String:
	var image: Image = QrImage.image_for(Hacks.link(game_address(), code))
	if image == null:
		return ""
	var png: PackedByteArray = image.save_png_to_buffer()
	var file_name: String = "hack-%s.png" % code.to_lower()
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(png, file_name, "image/png")
		return ""
	var path: String = save_folder.path_join(file_name)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return ""
	file.store_buffer(png)
	file.close()
	return path


func _build_row(hack: Dictionary) -> Control:
	var code: String = hack["code"]
	var row: PanelContainer = PanelContainer.new()
	row.name = code.validate_node_name()
	row.theme_type_variation = &"CardPanel"
	var column: VBoxContainer = VBoxContainer.new()
	column.name = "Column"
	column.add_theme_constant_override("separation", 12)
	row.add_child(column)
	var title: Label = Label.new()
	title.name = "Name"
	title.text = hack["name"]
	title.theme_type_variation = &"SubheadingLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var code_label: Label = Label.new()
	code_label.name = "Code"
	code_label.text = code
	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(code_label)
	var description: Label = Label.new()
	description.name = "Description"
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(description)
	var picture: TextureRect = TextureRect.new()
	picture.name = "Picture"
	picture.texture = QrImage.texture_for(Hacks.link(game_address(), code))
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(QR_DISPLAY_SIZE, QR_DISPLAY_SIZE)
	column.add_child(picture)
	var save: Button = Button.new()
	save.name = "SaveButton"
	save.custom_minimum_size = Vector2(0, 80)
	save.theme_type_variation = &"BlueButton"
	column.add_child(save)
	var saved: Label = Label.new()
	saved.name = "Saved"
	saved.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	saved.visible = false
	column.add_child(saved)
	save.pressed.connect(_on_save_pressed.bind(code, saved))
	row.set_meta("hack_id", hack["id"])
	row.set_meta("server_name", hack["name"])
	if hack.has("coins"):
		row.set_meta("coins", hack["coins"])
	_apply_row_texts(row)
	return row


# The name and the description of a hack's row, in the current language; an id the game does
# not know keeps the server's name.
func _apply_row_texts(row: Node) -> void:
	var title: Label = row.get_node("Column/Name")
	var description: Label = row.get_node("Column/Description")
	if row.has_meta("coins"):
		title.text = Strings.t("worlds.coinsAmount", {"coins": row.get_meta("coins")})
		description.hide()
	else:
		var hack_id: String = row.get_meta("hack_id", "")
		var known: bool = Hacks.is_known(hack_id)
		title.text = Hacks.display_name(hack_id) if known else row.get_meta("server_name", "")
		description.text = Hacks.description(hack_id)
		description.visible = not description.text.is_empty()
	(row.get_node("Column/SaveButton") as Button).text = Strings.t("qr.save")
	var saved: Label = row.get_node("Column/Saved")
	var saved_key: String = saved.get_meta("key", "")
	if not saved_key.is_empty():
		saved.text = Strings.t(saved_key, saved.get_meta("params", {}))


func _on_save_pressed(code: String, saved: Label) -> void:
	var path: String = save_image(code)
	var key: String = "qr.savedTo"
	if QrImage.image_for(Hacks.link(game_address(), code)) == null:
		key = "qr.saveFailed"
	elif OS.has_feature("web"):
		key = "qr.downloaded"
	elif path.is_empty():
		key = "qr.saveFailed"
	var params: Dictionary = {"path": ProjectSettings.globalize_path(path)}
	saved.set_meta("key", key)
	saved.set_meta("params", params)
	saved.text = Strings.t(key, params)
	saved.visible = true
