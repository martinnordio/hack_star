extends GutTest
## The Super button of the touch screen (spec 12, D10).

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const BUTTON_SCENE: PackedScene = preload("res://scenes/ui/super_button.tscn")

var _arena: Arena
var _fighter: Fighter
var _button: SuperButton
var _aim_stick: TouchJoystick


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	GameState.reset()


func _open() -> void:
	_arena = ARENA_SCENE.instantiate()
	_arena.read_player_input = false
	_arena.touch_controls = true
	add_child_autofree(_arena)
	_fighter = _arena.get_node("Fighter")
	_button = _arena.get_node("Hud/SuperButton")
	_aim_stick = _arena.get_node("Hud/AimJoystick")
	# The sticks hide themselves without a touch screen, which is the case in headless runs.
	_aim_stick.visible = true
	await wait_process_frames(2)


func _touch(index: int, position: Vector2, pressed: bool = true) -> InputEventScreenTouch:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = index
	event.position = position
	event.pressed = pressed
	return event


func _click(position: Vector2, device: int = 0) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = position
	event.device = device
	return event


func _shots() -> Array[Shot]:
	var shots: Array[Shot] = []
	for node: Node in _arena.get_node("Shots").get_children():
		shots.append(node as Shot)
	return shots


func test_the_state_is_shown_in_the_ring_and_the_word() -> void:
	var button: SuperButton = BUTTON_SCENE.instantiate()
	add_child_autofree(button)
	await wait_process_frames(1)
	assert_eq(button.text(), "SUPER")
	button.show_state(0.6, 0.5, false, false)
	assert_almost_eq(button._charge, 0.6, 0.001, "the charge ring")
	assert_almost_eq(button._hyper_charge, 0.5, 0.001, "the Hypercharge ring")
	assert_eq(button.text(), "SUPER", "charging")
	button.show_state(1.0, 1.0, true, false)
	assert_eq(button.text(), "HYPER", "the next Super is a Hypercharge")
	button.show_state(0.0, 0.0, false, true)
	assert_eq(button.text(), "HYPER", "while hypercharged")
	button.show_state(7.0, -1.0, false, false)
	assert_eq(button._charge, 1.0, "kept between 0 and 1")
	assert_eq(button._hyper_charge, 0.0, "kept between 0 and 1")
	assert_eq(button.text(), "SUPER")


func test_the_arena_feeds_the_button_from_the_meter() -> void:
	await _open()
	_fighter.meter.charge = 0.6
	_fighter.meter.hyper_charge = 1.0
	await wait_process_frames(2)
	assert_almost_eq(_button._charge, 0.6, 0.001, "the charge")
	assert_eq(_button._hyper_charge, 1.0, "the Hypercharge meter")
	assert_eq(_button.text(), "HYPER", "a Hypercharge is next")
	assert_eq(_button.segments, GameState.match_settings.supers_per_hypercharge, "one per Super")


func test_a_touch_inside_presses_and_a_touch_outside_does_not() -> void:
	await _open()
	watch_signals(_button)
	var centre: Vector2 = _button.get_global_rect().get_center()
	_button._input(_touch(0, centre + Vector2(200.0, 0.0)))
	_button._input(_touch(0, centre, false))
	assert_signal_not_emitted(_button, "pressed", "outside, and a lifted finger")
	_button._input(_touch(0, centre))
	assert_signal_emit_count(_button, "pressed", 1, "inside")
	_button._input(_click(centre))
	assert_signal_emit_count(_button, "pressed", 2, "a left click")
	_button._input(_click(centre, InputEvent.DEVICE_ID_EMULATION))
	assert_signal_emit_count(_button, "pressed", 2, "the click a touch makes is not counted twice")
	_button.visible = false
	_button._input(_touch(0, centre))
	assert_signal_emit_count(_button, "pressed", 2, "a hidden button ignores touches")


func test_the_button_shows_only_with_touch_controls() -> void:
	var arena: Arena = ARENA_SCENE.instantiate()
	arena.read_player_input = false
	arena.touch_controls = false
	add_child_autofree(arena)
	await wait_process_frames(2)
	assert_false(arena.get_node("Hud/SuperButton").visible, "no button on a computer")


func test_a_press_with_a_full_meter_fires_the_blast_and_with_an_empty_one_nothing() -> void:
	await _open()
	var centre: Vector2 = _button.get_global_rect().get_center()
	_button._input(_touch(0, centre))
	assert_eq(_shots().size(), 0, "an empty meter fires nothing")
	_fighter.meter.charge = 1.0
	_button._input(_touch(0, centre))
	assert_eq(_shots().size(), 5, "five shots")
	assert_eq(_fighter.meter.charge, 0.0, "the meter is empty")
	_button._input(_touch(0, centre))
	assert_eq(_shots().size(), 5, "a second press does nothing")


func test_it_can_be_pressed_while_a_stick_holds_another_finger() -> void:
	await _open()
	var stick_centre: Vector2 = _aim_stick.get_global_rect().get_center()
	_aim_stick._input(_touch(0, stick_centre))
	assert_true(_aim_stick.is_held(), "the first finger holds the aim stick")
	_fighter.meter.charge = 1.0
	_button._input(_touch(1, _button.get_global_rect().get_center()))
	assert_eq(_shots().size(), 5, "the second finger presses the button")
	assert_true(_aim_stick.is_held(), "the stick is still held")


func test_the_aim_stick_gives_the_direction_when_held() -> void:
	await _open()
	var stick_centre: Vector2 = _aim_stick.get_global_rect().get_center()
	_aim_stick._input(_touch(0, stick_centre + Vector2(_aim_stick.radius, 0.0)))
	_fighter.meter.charge = 1.0
	_button._input(_touch(1, _button.get_global_rect().get_center()))
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), 5)
	var wanted: Vector2 = _arena.to_world(Vector2.RIGHT).normalized()
	var middle: Shot = shots[2]
	assert_almost_eq(Vector2(middle.direction.x, middle.direction.z), wanted, Vector2.ONE * 0.05)
