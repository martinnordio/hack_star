extends Control
## The info page: "How to play" (`ControlsHelp`, spec 16 S30), then every word of the vocabulary
## with its meaning, in a scrolling list (spec S9); under it the **Show FPS (play-test)** switch
## for the author's play-test on a device (spec 09, D8). The texts follow the language at once
## (spec 15 Step 22): the rows are built again on `Profile.language_changed`.

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _rows: VBoxContainer = $Margin/Column/Scroll/Rows
@onready var _fps_switch: CheckButton = $Margin/Column/FpsSwitch


func _ready() -> void:
	_fps_switch.button_pressed = GameState.show_fps
	_fps_switch.toggled.connect(_on_fps_switch_toggled)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()


func _apply_texts() -> void:
	_title.text = Strings.t("info.title")
	_fps_switch.text = Strings.t("info.showFps")
	for row: Node in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	_rows.add_child(_heading("HowToPlayHeading", Strings.t("info.howToPlay")))
	for section: Dictionary in ControlsHelp.how_to_play():
		_rows.add_child(_row(section["title"], section["text"]))
	_rows.add_child(_heading("WordsHeading", Strings.t("info.words")))
	for entry: Dictionary in Vocabulary.list():
		_rows.add_child(_row(entry["word"], entry["meaning"]))


func _on_fps_switch_toggled(on: bool) -> void:
	GameState.show_fps = on


static func _heading(node_name: String, text: String) -> Label:
	var heading: Label = Label.new()
	heading.name = node_name
	heading.text = text
	heading.theme_type_variation = &"SubheadingLabel"
	return heading


static func _row(title: String, text: String) -> VBoxContainer:
	var row: VBoxContainer = VBoxContainer.new()
	row.name = title.validate_node_name()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var word: Label = Label.new()
	word.name = "Word"
	word.text = title
	word.theme_type_variation = &"WordLabel"
	var meaning: Label = Label.new()
	meaning.name = "Meaning"
	meaning.text = text
	meaning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	meaning.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(word)
	row.add_child(meaning)
	return row
