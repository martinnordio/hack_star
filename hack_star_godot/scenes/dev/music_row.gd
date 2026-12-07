class_name MusicRow
extends PanelContainer
## One track of the developer page's Music section (spec 17 D19; S26, S27, S33): title, author,
## the source and the licence as links, the credit the source asks for, a **Chosen** mark and the
## buttons **Play / Stop**, **Choose / Unchoose** and **Delete** (disabled for a chosen track).
## English only (D19). The buttons are there only when the tools work (`can_act`); the row only
## reports a press, the section does the work.

signal play_pressed(id: String)
signal choose_pressed(id: String)
signal delete_pressed(id: String)

const TOUCH_HEIGHT: float = 44.0
const WARNING_COLOR: Color = Color(1.0, 0.55, 0.5)
const CHOSEN_COLOR: Color = Color(0.55, 1.0, 0.6)

var track_id: String = ""


## Builds the row for `track` (a candidate with its `chosen` flag). `playing` shows Stop,
## `confirming` shows that a second press deletes.
func setup(track: Dictionary, can_act: bool, playing: bool, confirming: bool) -> void:
	track_id = track["id"]
	name = "Row_%s" % track_id
	var column: VBoxContainer = VBoxContainer.new()
	column.name = "Column"
	add_child(column)
	var head: HBoxContainer = HBoxContainer.new()
	head.name = "Head"
	head.add_theme_constant_override("separation", 16)
	column.add_child(head)
	var title: Label = _label("TitleLabel", track["title"], true)
	title.theme_type_variation = &"SubheadingLabel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var mark: Label = _label("ChosenMark", "Chosen", false)
	mark.add_theme_color_override("font_color", CHOSEN_COLOR)
	mark.visible = track["chosen"]
	head.add_child(mark)
	column.add_child(_label("AuthorLabel", "Author: %s" % track["author"], true))
	column.add_child(_links(track))
	var credit: String = track.get("credit", "")
	var asked: String = credit if not credit.is_empty() else track["author"]
	column.add_child(_label("CreditLabel", "Credit: %s" % asked, true))
	if can_act:
		column.add_child(_buttons(track, playing, confirming))


func _links(track: Dictionary) -> HFlowContainer:
	var links: HFlowContainer = HFlowContainer.new()
	links.name = "Links"
	links.add_theme_constant_override("h_separation", 16)
	links.add_child(_label("SourceHeading", "Source:", false))
	links.add_child(_link("SourceLink", "Open the source page", track["source"]))
	links.add_child(_label("LicenceHeading", "Licence:", false))
	var url: String = MusicLibrary.licence_url(track["licence"])
	if url.is_empty():
		links.add_child(_label("LicenceLabel", track["licence"], false))
	else:
		links.add_child(_link("LicenceLink", track["licence"], url))
	if not MusicLibrary.is_allowed_licence(track["licence"]):
		var warning: Label = _label("LicenceWarning", "not allowed", false)
		warning.add_theme_color_override("font_color", WARNING_COLOR)
		links.add_child(warning)
	return links


func _buttons(track: Dictionary, playing: bool, confirming: bool) -> HFlowContainer:
	var buttons: HFlowContainer = HFlowContainer.new()
	buttons.name = "Buttons"
	buttons.add_theme_constant_override("h_separation", 12)
	var play: Button = _button("PlayButton", "Stop" if playing else "Play")
	play.pressed.connect(func() -> void: play_pressed.emit(track_id))
	buttons.add_child(play)
	var choose: Button = _button("ChooseButton", "Unchoose" if track["chosen"] else "Choose")
	choose.pressed.connect(func() -> void: choose_pressed.emit(track_id))
	buttons.add_child(choose)
	var delete: Button = _button("DeleteButton", "Delete again?" if confirming else "Delete")
	delete.disabled = track["chosen"]
	delete.pressed.connect(func() -> void: delete_pressed.emit(track_id))
	buttons.add_child(delete)
	return buttons


# `wrap` is for labels in a column; a label inside a flow container must not wrap (it would be
# laid out one word wide).
static func _label(node_name: String, text: String, wrap: bool) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.text = text
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


static func _link(node_name: String, text: String, uri: String) -> LinkButton:
	var link: LinkButton = LinkButton.new()
	link.name = node_name
	link.text = text
	link.uri = uri
	link.tooltip_text = uri
	link.custom_minimum_size.y = TOUCH_HEIGHT
	return link


static func _button(node_name: String, text: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(120.0, TOUCH_HEIGHT)
	return button
