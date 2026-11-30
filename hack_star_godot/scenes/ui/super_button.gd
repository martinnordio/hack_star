class_name SuperButton
extends Control
## The Super button of the touch screen, above the aim stick (spec 12, D10): a disc with a ring
## that fills to the Super charge (gold and pulsing when full) and a thin outer Hypercharge ring
## in one segment per Super. It takes its own touches, so a thumb can press it while another
## finger holds a stick, and a left click for a laptop with a touch screen. It draws itself and
## holds no rules: the arena feeds it with `show_state`.

signal pressed

const DISC_COLOR: Color = Color(0.1, 0.1, 0.18, 0.7)
const RING_BACK_COLOR: Color = Color(1.0, 1.0, 1.0, 0.18)
const CHARGE_RADIUS: float = 40.0
const CHARGE_WIDTH: float = 8.0
const HYPER_RADIUS: float = 46.0
const HYPER_WIDTH: float = 3.0
const SEGMENT_GAP: float = 0.18
const PULSE_PER_SECOND: float = 3.0

## The Hypercharge ring has one segment per Super up to a Hypercharge.
var segments: int = 2

var _charge: float = 0.0
var _hyper_charge: float = 0.0
var _hyper_ready: bool = false
var _hyper_active: bool = false

@onready var _label: Label = $Label


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	_show_text()
	Profile.language_changed.connect(_show_text)


func _process(_delta: float) -> void:
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var at: Vector2
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if not touch.pressed:
			return
		at = touch.position
	elif event is InputEventMouseButton:
		var click: InputEventMouseButton = event
		# A touch also makes a mouse click of its own; the touch has been counted already.
		if (
			not click.pressed
			or click.button_index != MOUSE_BUTTON_LEFT
			or click.device == InputEvent.DEVICE_ID_EMULATION
		):
			return
		at = click.position
	else:
		return
	if get_global_rect().has_point(at):
		get_viewport().set_input_as_handled()
		pressed.emit()


## Shows the Super `charge` and the Hypercharge meter (both 0 to 1); `hyper_ready` when the
## next Super is a Hypercharge, `hyper_active` while one runs.
func show_state(charge: float, hyper_charge: float, hyper_ready: bool, hyper_active: bool) -> void:
	_charge = clampf(charge, 0.0, 1.0)
	_hyper_charge = clampf(hyper_charge, 0.0, 1.0)
	_hyper_ready = hyper_ready
	_hyper_active = hyper_active
	set_process(_is_full())
	_show_text()
	queue_redraw()


## The word on the button: "HYPER" when the next Super is a Hypercharge, else "SUPER".
func text() -> String:
	return _label.text


func _draw() -> void:
	var centre: Vector2 = size / 2.0
	draw_circle(centre, CHARGE_RADIUS + CHARGE_WIDTH / 2.0, DISC_COLOR)
	var start: float = -PI / 2.0
	draw_arc(centre, CHARGE_RADIUS, 0.0, TAU, 48, RING_BACK_COLOR, CHARGE_WIDTH, true)
	var ring: Color = _ring_color()
	if _is_full():
		var phase: float = Time.get_ticks_msec() / 1000.0 * TAU * PULSE_PER_SECOND
		ring.a = lerpf(0.6, 1.0, 0.5 + 0.5 * sin(phase))
	var share: float = 1.0 if _hyper_active else _charge
	if share > 0.0:
		draw_arc(centre, CHARGE_RADIUS, start, start + TAU * share, 48, ring, CHARGE_WIDTH, true)
	_draw_hyper_ring(centre, start)


func _draw_hyper_ring(centre: Vector2, start: float) -> void:
	var count: int = maxi(segments, 1)
	var span: float = TAU / float(count)
	for index: int in count:
		var from: float = start + span * index + SEGMENT_GAP / 2.0
		var to: float = from + span - SEGMENT_GAP
		draw_arc(centre, HYPER_RADIUS, from, to, 16, RING_BACK_COLOR, HYPER_WIDTH, true)
		var filled: float = clampf(_hyper_charge * count - index, 0.0, 1.0)
		if _hyper_active or _hyper_ready:
			filled = 1.0
		if filled > 0.0:
			var color: Color = SuperMeter.CYAN if _hyper_active else SuperMeter.MAGENTA
			draw_arc(
				centre,
				HYPER_RADIUS,
				from,
				from + (to - from) * filled,
				16,
				color,
				HYPER_WIDTH,
				true
			)


func _is_full() -> bool:
	return _charge >= 1.0 - SuperMeter.FULL_TOLERANCE and not _hyper_active


func _ring_color() -> Color:
	if _hyper_active:
		return SuperMeter.CYAN
	if _hyper_ready and _is_full():
		return SuperMeter.MAGENTA
	if _is_full():
		return SuperMeter.GOLD
	return SuperMeter.BLUE


func _show_text() -> void:
	if _label != null:
		_label.text = Strings.t("match.hyper" if _hyper_ready or _hyper_active else "match.super")
