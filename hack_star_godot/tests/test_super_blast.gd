extends GutTest
## The Super: hits charge the meter, the blast fires from it, `super` is an input action
## (spec 12, D8, D9, D12).

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
## The fighter and the dummy in front of it stand 5 m apart: a fan shot 0.14 rad off misses it.
const FIGHTER_AT: Vector3 = Vector3(-4.0, 0.0, 2.5)
const DUMMY_INDEX: int = 0
const SUPER_DAMAGE: int = 576

var _arena: Arena
var _fighter: Fighter
var _previous: Node
var _opened: bool = false
var _root_size: Vector2i


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	var tree: SceneTree = get_tree()
	if _opened:
		var shown: Node = tree.current_scene
		tree.current_scene = _previous
		tree.root.size = _root_size
		if is_instance_valid(shown) and shown != _previous:
			shown.queue_free()
		_opened = false
		await wait_process_frames(1)
	GameState.reset()


func _open() -> void:
	_arena = ARENA_SCENE.instantiate()
	_arena.read_player_input = false
	add_child_autofree(_arena)
	_fighter = _arena.get_node("Fighter")
	# Plain shots, one hit each, so five hits fill the meter (a Spreader's fan fills it by shares).
	_fighter.set_type("")
	_fighter.position = FIGHTER_AT
	await wait_physics_frames(2)


## Opens a match as the current scene, so its end can change the screen without harm.
func _open_match(countdown: int) -> MatchArena:
	GameState.match_settings.bot_count = 1
	GameState.match_settings.countdown_seconds = countdown
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_opened = true
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.read_player_input = false
	placeholder.add_child(arena)
	await wait_process_frames(2)
	return arena


func _dummy() -> TargetDummy:
	return _arena.get_node("Dummies").get_child(DUMMY_INDEX)


func _shots() -> Array[Shot]:
	var shots: Array[Shot] = []
	for node: Node in _arena.get_node("Shots").get_children():
		shots.append(node as Shot)
	return shots


## A rock between the fighter and the dummy in front of it.
func _add_wall() -> void:
	var wall: StaticBody3D = StaticBody3D.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(4.0, 2.0, 0.4)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(FIGHTER_AT.x, 1.0, 0.0)
	add_child_autofree(wall)


## A normal shot that hits the dummy, with no cool-down; waits until the meter has counted it.
func _hit_dummy_once() -> void:
	var before: float = _fighter.meter.charge
	assert_true(_arena.fire_from(_fighter, Vector2.UP, 0.0), "fired")
	await wait_until(func() -> bool: return _fighter.meter.charge > before, 2.0)


func _action(action: String) -> InputEventAction:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func _fill() -> void:
	_fighter.meter.charge = 1.0


func test_five_hits_fill_the_meter_and_four_are_not_enough() -> void:
	await _open()
	for hit: int in 4:
		await _hit_dummy_once()
	assert_almost_eq(_fighter.meter.charge, 0.8, 0.001, "four hits")
	assert_false(_arena.use_super(_fighter, Vector2.UP), "refused at 4 hits")
	assert_eq(_shots().size(), 0, "no blast")
	await _hit_dummy_once()
	assert_true(_fighter.meter.is_full(), "five hits fill it")
	assert_true(_arena.use_super(_fighter, Vector2.UP), "the Super works")


func test_the_blast_is_a_fan_of_five_big_shots_and_empties_the_meter() -> void:
	await _open()
	_fill()
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	assert_eq(_fighter.meter.charge, 0.0, "the meter is empty")
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), 5, "five shots")
	var settings: MatchSettings = GameState.match_settings
	var angles: Array[float] = []
	for shot: Shot in shots:
		angles.append(Vector2(shot.direction.x, shot.direction.z).angle_to(Vector2.UP))
		assert_eq(shot.damage, SUPER_DAMAGE, "roundi(480 x 1.2) each")
		assert_almost_eq(shot.max_range, Combat.SHOT_RANGE * 1.3, 0.001, "flies farther")
		assert_true(shot.through_walls, "through walls")
		assert_eq(shot.size_scale, settings.super_shot_size, "bigger")
	angles.sort()
	var wanted: Array[float] = SuperMeter.fan_angles(5, settings.super_spread)
	wanted.sort()
	for index: int in wanted.size():
		assert_almost_eq(angles[index], wanted[index], 0.001, "shot %d of the fan" % index)


func test_the_super_is_refused_when_empty_without_aim_or_knocked_out() -> void:
	await _open()
	assert_false(_arena.use_super(_fighter, Vector2.UP), "empty meter")
	_fill()
	assert_false(_arena.use_super(_fighter, Vector2.ZERO), "no direction")
	assert_eq(_fighter.meter.charge, 1.0, "nothing spent")
	_fighter.knock_out()
	_fill()
	assert_false(_arena.use_super(_fighter, Vector2.UP), "knocked out")
	assert_eq(_shots().size(), 0)


func test_the_blast_goes_through_a_wall_and_hurts_the_dummy_behind_it() -> void:
	await _open()
	_add_wall()
	await wait_physics_frames(2)
	var dummy: TargetDummy = _dummy()
	assert_true(_arena.fire_from(_fighter, Vector2.UP, 0.0), "a normal shot")
	await wait_seconds(0.8)
	assert_eq(dummy.health, Combat.DUMMY_HEALTH, "the wall stops a normal shot")
	_fill()
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	await wait_until(func() -> bool: return dummy.health < Combat.DUMMY_HEALTH, 2.0)
	assert_eq(dummy.health, Combat.DUMMY_HEALTH - SUPER_DAMAGE, "the middle shot, more than 480")
	assert_gt(SUPER_DAMAGE, Combat.DAMAGE)


func test_the_blast_reaches_a_dummy_farther_than_a_normal_shot() -> void:
	await _open()
	var far: TargetDummy = _arena.get_node("Dummies").get_child(2)
	_fighter.position = Vector3(far.position.x, 0.0, 1.5)
	await wait_physics_frames(2)
	assert_gt(_fighter.position.z - far.position.z, Combat.SHOT_RANGE, "out of a normal range")
	assert_true(_arena.fire_from(_fighter, Vector2.UP, 0.0))
	await wait_seconds(1.0)
	assert_eq(far.health, Combat.DUMMY_HEALTH, "a normal shot does not reach")
	_fill()
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	await wait_until(func() -> bool: return far.health < Combat.DUMMY_HEALTH, 2.0)
	assert_eq(far.health, Combat.DUMMY_HEALTH - SUPER_DAMAGE, "the blast reaches it")


func test_the_hits_of_the_blast_do_not_charge() -> void:
	await _open()
	var dummy: TargetDummy = _dummy()
	_fill()
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	await wait_until(func() -> bool: return dummy.health < Combat.DUMMY_HEALTH, 2.0)
	await wait_seconds(0.3)
	assert_eq(_fighter.meter.charge, 0.0, "the blast charged nothing")


func test_the_third_super_is_a_hypercharge_of_seven_stronger_shots() -> void:
	await _open()
	for super_number: int in 2:
		_fill()
		assert_true(_arena.use_super(_fighter, Vector2.UP), "Super %d" % (super_number + 1))
		assert_false(_fighter.meter.is_hyper(), "an ordinary Super")
	assert_eq(_shots().size(), 10, "two blasts of five")
	for shot: Shot in _shots():
		shot.free()
	_fill()
	assert_true(_fighter.meter.hyper_ready(), "the next one is a Hypercharge")
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	assert_true(_fighter.meter.is_hyper(), "hypercharged")
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), 7, "seven shots")
	assert_eq(shots[0].damage, roundi(roundi(Combat.DAMAGE * 1.25) * 1.2), "+25% damage")
	assert_eq(_fighter.move_speed(), 6.25, "+25% speed")
	assert_eq(_arena.toast().text(), "HYPERCHARGE!", "the toast")


func test_the_hypercharge_ends_after_its_seconds() -> void:
	GameState.match_settings.hypercharge_seconds = 0.3
	await _open()
	_fighter.meter.always_hyper = true
	_fill()
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	assert_true(_fighter.meter.is_hyper())
	await wait_seconds(0.6)
	assert_false(_fighter.meter.is_hyper(), "over")
	assert_eq(_fighter.move_speed(), 5.0)


func test_with_the_hack_two_hits_fill_the_meter_and_every_super_is_a_hypercharge() -> void:
	GameState.active_hacks = [Hacks.HYPERCHARGE] as Array[String]
	await _open()
	assert_eq(_fighter.meter.gain, 3.0, "3 times faster")
	await _hit_dummy_once()
	await _hit_dummy_once()
	assert_true(_fighter.meter.is_full(), "two hits")
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	assert_true(_fighter.meter.is_hyper(), "a Hypercharge at once")
	assert_eq(_shots().size() - _count_normal(), 7, "seven shots")


func _count_normal() -> int:
	var normal: int = 0
	for shot: Shot in _shots():
		if not shot.through_walls:
			normal += 1
	return normal


func test_the_hack_is_read_at_the_start() -> void:
	GameState.active_hacks = [Hacks.HYPERCHARGE] as Array[String]
	await _open()
	GameState.active_hacks = [] as Array[String]
	_fill()
	assert_true(_arena.use_super(_fighter, Vector2.UP))
	assert_true(_fighter.meter.is_hyper(), "still a Hypercharge")
	assert_eq(_fighter.meter.gain, 3.0)
	GameState.reset()
	var later: Arena = ARENA_SCENE.instantiate()
	add_child_autofree(later)
	await wait_process_frames(1)
	assert_eq((later.get_node("Fighter") as Fighter).meter.gain, 1.0, "no hack, no boost")
	assert_false((later.get_node("Fighter") as Fighter).meter.always_hyper)


func test_the_super_action_fires_it_with_the_auto_aim() -> void:
	await _open()
	_fill()
	get_tree().root.push_input(_action("super"), true)
	assert_eq(_shots().size(), 5, "E fires the blast")
	assert_eq(_fighter.meter.charge, 0.0)
	var middle: Shot = null
	for shot: Shot in _shots():
		if middle == null or absf(shot.direction.x) < absf(middle.direction.x):
			middle = shot
	assert_almost_eq(middle.direction, Vector3.FORWARD, Vector3.ONE * 0.01, "at the dummy")


func test_e_and_the_right_mouse_button_are_the_super_input() -> void:
	assert_true(InputMap.has_action("super"))
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_E
	key.pressed = true
	assert_true(InputMap.action_has_event("super", key), "E")
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_RIGHT
	mouse.pressed = true
	assert_true(InputMap.action_has_event("super", mouse), "right mouse button")
	var left: InputEventMouseButton = InputEventMouseButton.new()
	left.button_index = MOUSE_BUTTON_LEFT
	left.pressed = true
	assert_false(InputMap.action_has_event("super", left), "not the left one")
	assert_false(InputMap.action_has_event("shoot", mouse), "the mouse still does not shoot")


func test_a_click_on_back_does_not_fire_the_super() -> void:
	await _open()
	_fill()
	var back: Control = _arena.get_node("Hud/BackButton")
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.position = back.get_global_rect().get_center()
	click.global_position = click.position
	click.button_mask = MOUSE_BUTTON_MASK_RIGHT
	click.pressed = true
	get_tree().root.push_input(click, true)
	await wait_process_frames(1)
	assert_eq(_shots().size(), 0, "no blast")
	assert_eq(_fighter.meter.charge, 1.0, "the meter is still full")


func test_a_match_does_not_allow_the_super_during_the_countdown_or_after_the_end() -> void:
	var countdown: MatchArena = await _open_match(3)
	var player: Fighter = countdown.get_node("Fighter")
	player.meter.charge = 1.0
	assert_false(countdown.player_can_act(), "the countdown runs")
	get_tree().root.push_input(_action("super"), true)
	assert_eq(countdown.get_node("Shots").get_child_count(), 0, "no blast in the countdown")
	assert_eq(player.meter.charge, 1.0, "nothing spent")
	await after_each()
	var fight: MatchArena = await _open_match(0)
	var fighter: Fighter = fight.get_node("Fighter")
	fighter.meter.charge = 1.0
	fight.bots()[0].hit(int(fight.bots()[0].health))
	assert_false(fight.player_can_act(), "the match is over")
	get_tree().root.push_input(_action("super"), true)
	assert_eq(fight.get_node("Shots").get_child_count(), 0, "no blast after the end")
	assert_eq(fighter.meter.charge, 1.0, "nothing spent")
