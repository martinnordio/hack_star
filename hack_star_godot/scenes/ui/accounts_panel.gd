class_name AccountsPanel
extends Control
## The accounts of the device (spec 15 D19; S1, S2, S3, S23): a small panel over the home screen
## with one row per account (the current one green with a tick; a tap switches to it and closes
## the panel), a pencil per row that renames it, and **Add account**. A name is typed in a small
## form (16 characters, OK / Cancel) whose refusals are shown in words (`Accounts.problem_text`);
## at 5 accounts **Add account** shows "You can have up to 5 accounts" instead of the form.
## Accounts cannot be deleted. A tap beside the panel closes it.

const ROW_HEIGHT: float = 76.0
const PENCIL_WIDTH: float = 88.0
## The room kept above and below the list of accounts (title, buttons, panel margins).
const CHROME_HEIGHT: float = 330.0

## The account being renamed while the form is open; "" when the form adds an account.
var _editing_id: String = ""

@onready var _dim: ColorRect = $Dim
@onready var _title: Label = $Panel/Column/Title
@onready var _scroll: ScrollContainer = $Panel/Column/Scroll
@onready var _rows: VBoxContainer = $Panel/Column/Scroll/Accounts
@onready var _add_button: Button = $Panel/Column/AddButton
@onready var _message: Label = $Panel/Column/Message
@onready var _form: VBoxContainer = $Panel/Column/Form
@onready var _name_edit: LineEdit = $Panel/Column/Form/NameEdit
@onready var _problem: Label = $Panel/Column/Form/Problem
@onready var _cancel_button: Button = $Panel/Column/Form/Buttons/CancelButton
@onready var _ok_button: Button = $Panel/Column/Form/Buttons/OkButton


func _ready() -> void:
	_dim.gui_input.connect(_on_dim_input)
	_add_button.pressed.connect(_on_add_pressed)
	_add_button.icon = Icons.get_icon("person")
	_cancel_button.pressed.connect(_close_form)
	_ok_button.pressed.connect(_on_ok_pressed)
	_ok_button.icon = Icons.get_icon("check")
	_name_edit.max_length = Accounts.MAX_NAME
	_name_edit.text_submitted.connect(_on_name_submitted)
	Profile.account_changed.connect(_rebuild)
	Profile.language_changed.connect(_apply_texts)
	resized.connect(_fit)
	_apply_texts()
	_rebuild()


## Shows the panel with the accounts listed and the current one marked.
func open() -> void:
	_close_form()
	_message.hide()
	_rebuild()
	show()
	_fit()
	var current: Control = _rows.get_node_or_null(_row_name(Profile.current_id()) + "/Switch")
	if current != null:
		current.grab_focus()


## Hides the panel without a change.
func close() -> void:
	_close_form()
	hide()


## Switches to the account and closes the panel.
func choose(id: String) -> void:
	hide()
	if id != Profile.current_id():
		Profile.switch_to(id)


## Adds an account (the form's OK): on success it is the current one and the panel closes; a
## refusal shows its reason in the form. Returns whether the account was added.
func submit(account_name: String) -> bool:
	var result: Dictionary
	if _editing_id.is_empty():
		result = Profile.add_account(account_name)
	else:
		result = Profile.rename_account(_editing_id, account_name)
	if not result["ok"]:
		_show_problem(Accounts.problem_text(result["reason"]))
		return false
	var added: bool = _editing_id.is_empty()
	_close_form()
	if added:
		hide()
	return true


# The node name of an account's row (`Row_a1`); its children are `Switch` and `Rename`.
static func _row_name(id: String) -> String:
	return "Row_" + id


func _rebuild() -> void:
	for row: Node in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	for account: Dictionary in GameState.accounts:
		_rows.add_child(_make_row(account))
	_fit()


func _make_row(account: Dictionary) -> HBoxContainer:
	var id: String = account["id"]
	var current: bool = id == Profile.current_id()
	var row: HBoxContainer = HBoxContainer.new()
	row.name = _row_name(id)
	row.add_theme_constant_override("separation", 12)
	var switch_button: Button = Button.new()
	switch_button.name = "Switch"
	switch_button.text = account["name"]
	switch_button.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	switch_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	switch_button.clip_text = true
	switch_button.theme_type_variation = &"GreenButton" if current else &""
	switch_button.icon = Icons.get_icon("check" if current else "person")
	switch_button.pressed.connect(choose.bind(id))
	row.add_child(switch_button)
	var rename_button: Button = Button.new()
	rename_button.name = "Rename"
	rename_button.custom_minimum_size = Vector2(PENCIL_WIDTH, ROW_HEIGHT)
	rename_button.tooltip_text = Strings.t("accounts.rename")
	rename_button.icon = Icons.get_icon("pencil")
	rename_button.pressed.connect(_open_form.bind(id))
	row.add_child(rename_button)
	return row


# The list scrolls when the panel would be taller than the screen (a phone held sideways).
func _fit() -> void:
	if not is_node_ready():
		return
	var wanted: float = _rows.get_combined_minimum_size().y
	var room: float = maxf(ROW_HEIGHT, size.y - CHROME_HEIGHT)
	_scroll.custom_minimum_size.y = minf(wanted, room)


func _apply_texts() -> void:
	_title.text = Strings.t("accounts.title")
	_add_button.text = Strings.t("accounts.add")
	_cancel_button.text = Strings.t("common.cancel")
	_ok_button.text = Strings.t("common.ok")
	_name_edit.placeholder_text = Strings.t("accounts.name")
	for row: Node in _rows.get_children():
		(row.get_node("Rename") as Button).tooltip_text = Strings.t("accounts.rename")


func _open_form(id: String) -> void:
	_editing_id = id
	var current_name: String = Accounts.find(GameState.accounts, id).get("name", "")
	_title.text = Strings.t("accounts.rename" if not id.is_empty() else "accounts.add")
	_scroll.hide()
	_add_button.hide()
	_message.hide()
	_problem.hide()
	_form.show()
	_name_edit.text = current_name
	_name_edit.grab_focus()
	_name_edit.select_all()


func _close_form() -> void:
	if not is_node_ready():
		return
	_editing_id = ""
	_form.hide()
	_problem.hide()
	_title.text = Strings.t("accounts.title")
	_scroll.show()
	_add_button.show()


func _show_problem(text: String) -> void:
	_problem.text = text
	_problem.show()


func _on_add_pressed() -> void:
	if GameState.accounts.size() >= Accounts.MAX_ACCOUNTS:
		_message.text = Accounts.problem_text(Accounts.REASON_FULL)
		_message.show()
		return
	_open_form("")


func _on_ok_pressed() -> void:
	submit(_name_edit.text)


func _on_name_submitted(text: String) -> void:
	submit(text)


func _on_dim_input(event: InputEvent) -> void:
	var press: bool = event is InputEventMouseButton or event is InputEventScreenTouch
	if press and event.is_pressed():
		close()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
