extends Node
## Keeps the browser's saved data and tells the player when saving is blocked (spec 17 S14, S15,
## D12). In the web export it asks the browser once to keep the data (`navigator.storage.persist`);
## the first failed save of a visit shows a notice over every screen, later failures show nothing.

const NOTICE_LAYER: int = 100
const PERSIST_SCRIPT: String = (
	"try { if (navigator.storage && navigator.storage.persist) {"
	+ " navigator.storage.persist().catch(function () {}); } } catch (e) {}"
)
const MARGIN: int = 12
const MIN_TARGET: float = 44.0

## What `_ready` calls to ask the browser to keep the data; a test replaces it.
var persist_request: Callable = _ask_persist
## The layer that holds the notice; null until the first failed save.
var layer: CanvasLayer = null
## The notice itself; null until the first failed save.
var notice: PanelContainer = null

var _shown: bool = false


func _ready() -> void:
	GameState.save_failed.connect(_on_save_failed)
	if OS.has_feature("web"):
		persist_request.call()


## Whether the notice is still to be shown in this visit; `shown` is true once it was.
func notice_due(shown: bool) -> bool:
	return not shown


## The notice panel: the text and an OK button, anchored along the bottom.
func build_notice() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "SavingNotice"
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var margin: MarginContainer = MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, MARGIN)
	panel.add_child(margin)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", MARGIN)
	margin.add_child(row)
	var text: Label = Label.new()
	text.name = "Text"
	text.text = Strings.t("saving.blocked")
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(text)
	var ok: Button = Button.new()
	ok.name = "OkButton"
	ok.text = Strings.t("saving.ok")
	ok.custom_minimum_size = Vector2(MIN_TARGET * 2, MIN_TARGET)
	ok.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(panel.hide)
	row.add_child(ok)
	return panel


## Forgets that the notice was shown and removes it (for the tests).
func reset() -> void:
	_shown = false
	if layer != null:
		layer.queue_free()
	layer = null
	notice = null


func _on_save_failed() -> void:
	if not notice_due(_shown):
		return
	_shown = true
	layer = CanvasLayer.new()
	layer.layer = NOTICE_LAYER
	notice = build_notice()
	layer.add_child(notice)
	add_child(layer)


func _ask_persist() -> void:
	JavaScriptBridge.eval(PERSIST_SCRIPT, true)
