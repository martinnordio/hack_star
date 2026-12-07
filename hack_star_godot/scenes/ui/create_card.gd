class_name CreateCard
extends PanelContainer
## The "Create a fighter" card of the fighter list (spec 15, S7, S32, S33): a plus sign on a
## backdrop and the title of the creator. Pressing it emits `opened` (a button over the card, like
## the fighter cards, so a drag that scrolls the list does not open it).

signal opened

@onready var _label: Label = $Column/TitleLabel
@onready var _open_button: Button = $OpenButton


func _ready() -> void:
	_open_button.pressed.connect(func() -> void: opened.emit())
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()


func _apply_texts() -> void:
	_label.text = Strings.t("creator.title")
