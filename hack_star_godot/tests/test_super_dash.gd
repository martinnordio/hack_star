extends GutTest
## The dash Super of the Speedy type (spec 13, Step 8): a rush that hurts what it touches, takes no
## input and no shot, stops at a rock, and that bots use.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
## A free line along the south of the canyon: no rock, no border wall between x = -8.5 and 8.5.
const LINE_Z: float = 9.5
const LINE_START_X: float = -8.5

var _arena: Node3D
var _fighter: Fighter
var _previous: Node
var _opened: bool = false
var _root_size: Vector2i


func before_each() -> void:
	GameState.reset()
	_arena = ARENA_SCENE.instantiate()
	_arena.read_player_input = false
	add_child_autofree(_arena)
	_fighter = _arena.get_node("Fighter")
	await wait_physics_frames(2)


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


## Opens a match as the current scene, so its end can change the screen without harm.
func _open_match() -> MatchArena:
	GameState.match_settings.bot_count = 1
	GameState.match_settings.countdown_seconds = 0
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


func _dummy(index: int) -> TargetDummy:
	return _arena.get_node("Dummies").get_child(index)


## A Speedy fighter at the start of the free line with a full meter.
func _ready_to_dash() -> void:
	_fighter.set_type("speedy")
	_fighter.position = Vector3(LINE_START_X, 0.0, LINE_Z)
	_fighter.meter.charge = 1.0


## Moves a dummy onto the free line, `distance` metres east of the start.
func _dummy_on_the_line(index: int, distance: float) -> TargetDummy:
	var dummy: TargetDummy = _dummy(index)
	dummy.position = Vector3(LINE_START_X + distance, 0.0, LINE_Z)
	return dummy


func _dash_damage() -> int:
	return roundi(float(_fighter.shot_damage()) * 2.2)


func _wait_for_the_end() -> void:
	await wait_until(func() -> bool: return not _fighter.is_dashing(), 2.0)
	await wait_physics_frames(2)


func test_the_dash_covers_about_six_metres_and_empties_the_meter() -> void:
	_ready_to_dash()
	assert_false(_fighter.is_dashing(), "not dashing yet")
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	assert_true(_fighter.is_dashing(), "dashing")
	assert_eq(_fighter.meter.charge, 0.0, "the meter is empty")
	assert_eq(get_tree().get_nodes_in_group("fighters").size(), 1, "no shot, no other fighter")
	await _wait_for_the_end()
	assert_false(_fighter.is_dashing(), "the dash is over")
	assert_almost_eq(_fighter.position.x - LINE_START_X, 6.0, 0.4, "about 6 m in 0.3 s")
	assert_almost_eq(_fighter.position.z, LINE_Z, 0.05, "straight")


func test_a_hypercharged_dash_covers_about_nine_metres() -> void:
	_ready_to_dash()
	_fighter.meter.always_hyper = true
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	await _wait_for_the_end()
	assert_almost_eq(_fighter.position.x - LINE_START_X, 9.0, 0.5, "about 9 m in 0.45 s")


func test_the_dash_hurts_a_dummy_in_its_way_once_for_2_2_times_the_damage() -> void:
	_ready_to_dash()
	var dummy: TargetDummy = _dummy_on_the_line(0, 3.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	await _wait_for_the_end()
	assert_eq(dummy.health, Combat.DUMMY_HEALTH - _dash_damage(), "hurt once")
	assert_eq(_dash_damage(), roundi(float(_fighter.shot_damage()) * 2.2), "2.2 x the damage")


func test_the_dash_goes_through_two_dummies_in_a_row_hurting_each_once() -> void:
	_ready_to_dash()
	var first: TargetDummy = _dummy_on_the_line(0, 2.0)
	var second: TargetDummy = _dummy_on_the_line(1, 4.0)
	var behind: TargetDummy = _dummy_on_the_line(2, 8.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	await _wait_for_the_end()
	assert_eq(first.health, Combat.DUMMY_HEALTH - _dash_damage(), "the first, once")
	assert_eq(second.health, Combat.DUMMY_HEALTH - _dash_damage(), "the second, once")
	assert_eq(behind.health, Combat.DUMMY_HEALTH, "the one out of reach is fine")
	assert_gt(_fighter.position.x, LINE_START_X + 5.0, "it went through them")


func test_the_dash_stops_at_a_rock() -> void:
	_ready_to_dash()
	_fighter.position = Vector3(0.0, 0.0, 3.0)
	var behind: TargetDummy = _dummy(0)
	behind.position = Vector3(0.0, 0.0, -3.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.UP), "the Super works")
	await _wait_for_the_end()
	assert_lt(_fighter.position.z, 2.0, "it rushed on")
	assert_gt(_fighter.position.z, 0.75, "the rock (z 0.75 to -0.75) stopped it")
	assert_eq(behind.health, Combat.DUMMY_HEALTH, "the dummy behind the rock is fine")
	assert_eq(_fighter.collision_mask, 5, "the walking collision is back")


func test_no_input_and_no_shot_while_dashing_then_walking_and_firing_work_again() -> void:
	_ready_to_dash()
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	_fighter.input_direction = Vector2.UP
	_fighter.meter.charge = 1.0
	assert_false(_arena.fire(Vector2.RIGHT), "no normal shot")
	assert_false(_arena.use_super(_fighter, Vector2.RIGHT), "no second Super")
	assert_eq(_fighter.meter.charge, 1.0, "nothing spent")
	await wait_physics_frames(5)
	assert_true(_fighter.is_dashing(), "still dashing")
	assert_almost_eq(_fighter.position.z, LINE_Z, 0.01, "the input did not steer the dash")
	_fighter.input_direction = Vector2.ZERO
	await _wait_for_the_end()
	_fighter.input_direction = Vector2.LEFT
	var before: float = _fighter.position.x
	await wait_physics_frames(10)
	assert_lt(_fighter.position.x, before - 0.3, "it walks again")
	assert_true(_arena.fire(Vector2.RIGHT), "and fires again")


func test_a_knock_out_ends_the_dash() -> void:
	_ready_to_dash()
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	_fighter.knock_out()
	assert_false(_fighter.is_dashing(), "the dash ended")
	assert_eq(_fighter.collision_mask, 5, "the walking collision is back")
	_fighter.start_dash(Vector2.RIGHT, 0.3, 20.0, 100)
	assert_false(_fighter.is_dashing(), "a knocked-out fighter cannot dash")


func test_a_bot_speedy_with_a_full_meter_dashes_at_a_target_within_six_metres() -> void:
	var arena: MatchArena = await _open_match()
	var player: Fighter = arena.get_node("Fighter")
	player.invulnerable = true
	var bot: Fighter = arena.bots()[0]
	bot.set_type("speedy")
	bot.position = Vector3(0.0, 0.0, ArenaLayout.START.y - 5.0)
	bot.meter.charge = 1.0
	await wait_until(func() -> bool: return bot.is_dashing() or bot.meter.charge < 1.0, 4.0)
	assert_lt(bot.meter.charge, 1.0, "the Speedy bot used its Super")
