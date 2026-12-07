class_name DeveloperCode
extends Control
## The developer code panel (spec 17 D17, S24, S25): a dimmed overlay with a field, **OK**,
## **Cancel** and a message, shown by the Settings (and later the developer page) when developer
## mode is asked for. The code is `DeveloperMode.accepts` (the QR page's code). The right code
## emits `accepted`, **Cancel** emits `cancelled`; a wrong code shows `dev.wrongCode` and clears
## the field. It changes nothing itself: the caller sets developer mode.

signal accepted
signal cancelled

const ERROR_COLOR: Color = Color(1.0, 0.55, 0.5)

var _wrong: bool = false

@onready var _intro: Label = $Layout/Middle/Panel/Column/Intro
@onready var _edit: LineEdit = $Layout/Middle/Panel/Column/CodeEdit
@onready var _message: Label = $Layout/Middle/Panel/Column/Message
@onready var _cancel_button: Button = $Layout/Middle/Panel/Column/Buttons/CancelButton
@onready var _ok_button: Button = $Layout/Middle/Panel/Column/Buttons/OkButton


func _ready() -> void:
	_message.add_theme_color_override("font_color", ERROR_COLOR)
	_edit.text_submitted.connect(submit)
	_ok_button.pressed.connect(func() -> void: submit(_edit.text))
	_cancel_button.pressed.connect(cancelled.emit)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	_edit.grab_focus()


## Checks the code: the right one emits `accepted`; a wrong one shows the message and clears the
## field. Returns whether the code was right.
func submit(text: String) -> bool:
	if not DeveloperMode.accepts(text):
		_wrong = true
		_apply_texts()
		_edit.clear()
		_edit.grab_focus()
		return false
	_wrong = false
	_apply_texts()
	accepted.emit()
	return true


func _apply_texts() -> void:
	_intro.text = Strings.t("dev.codeIntro")
	_message.text = Strings.t("dev.wrongCode") if _wrong else ""
	_ok_button.text = Strings.t("common.ok")
	_cancel_button.text = Strings.t("common.cancel")
