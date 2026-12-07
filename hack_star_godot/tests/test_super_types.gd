extends GutTest
## The Super of each fighter type in Training and in matches (spec 13, Step 7): the shockwave of a
## Tank, the beam of a Sharpshooter, the bomb of a Thrower and the unchanged blast of a Spreader.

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
	await _open()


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
	await wait_physics_frames(2)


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


func _shots() -> Array[Shot]:
	var shots: Array[Shot] = []
	for node: Node in _arena.get_node("Shots").get_children():
		shots.append(node as Shot)
	return shots


## The fighter of `type_id` at the start of the free line with a full meter.
func _ready_to_use(type_id: String) -> void:
	_fighter.set_type(type_id)
	_fighter.position = Vector3(LINE_START_X, 0.0, LINE_Z)
	_fighter.meter.charge = 1.0


## Moves a dummy onto the free line, `distance` metres east of the fighter.
func _dummy_on_the_line(index: int, distance: float) -> TargetDummy:
	var dummy: TargetDummy = _dummy(index)
	dummy.position = Vector3(LINE_START_X + distance, 0.0, LINE_Z)
	return dummy


func _lost(dummy: TargetDummy) -> int:
	return Combat.DUMMY_HEALTH - dummy.health


func test_a_tanks_super_is_a_ring_of_sixteen_shots_and_empties_the_meter() -> void:
	_ready_to_use("tank")
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	assert_eq(_fighter.meter.charge, 0.0, "the meter is empty")
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), 16, "sixteen shots")
	var damage: int = roundi(
		float(_fighter.shot_damage()) * float(FighterTypes.SUPERS["shockwave"]["damage"])
	)
	var facing: Array[float] = []
	for shot: Shot in shots:
		assert_eq(shot.damage, damage, "the shockwave's damage")
		assert_almost_eq(shot.max_range, 5.5, 0.001, "range 5.5")
		assert_eq(shot.speed, 14.0, "speed 14")
		assert_true(shot.through_walls, "through walls")
		facing.append(snappedf(Vector2(shot.direction.x, shot.direction.z).angle(), 0.01))
	var steps: Array[float] = []
	for index: int in 16:
		steps.append(snappedf(wrapf(TAU * float(index) / 16.0, -PI, PI), 0.01))
	facing.sort()
	steps.sort()
	assert_eq(facing, steps, "all around, 22.5 degrees apart")


func test_a_tanks_ring_hurts_a_dummy_within_5_5_metres_and_not_one_beyond() -> void:
	_ready_to_use("tank")
	var near: TargetDummy = _dummy_on_the_line(0, 4.0)
	var far: TargetDummy = _dummy_on_the_line(1, 7.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	await wait_until(func() -> bool: return near.health < Combat.DUMMY_HEALTH, 2.0)
	await wait_seconds(0.8)
	assert_gt(_lost(near), 0, "hit at 4 m")
	assert_eq(far.health, Combat.DUMMY_HEALTH, "7 m is out of its reach")


func test_a_hypercharged_ring_has_24_shots_and_reaches_seven_metres() -> void:
	_ready_to_use("tank")
	_fighter.meter.always_hyper = true
	var near: TargetDummy = _dummy_on_the_line(0, 6.5)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	assert_true(_fighter.meter.is_hyper(), "hypercharged")
	assert_eq(_shots().size(), 24, "24 shots")
	assert_almost_eq(_shots()[0].max_range, 7.0, 0.001, "range 7")
	await wait_until(func() -> bool: return near.health < Combat.DUMMY_HEALTH, 2.0)
	assert_gt(_lost(near), 0, "hit at 6.5 m")


func test_a_sharpshooters_beam_is_one_piercing_shot() -> void:
	_ready_to_use("sharpshooter")
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	assert_eq(_fighter.meter.charge, 0.0, "the meter is empty")
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), 1, "one shot")
	var beam: float = float(FighterTypes.SUPERS["beam"]["damage"])
	assert_eq(shots[0].damage, roundi(float(_fighter.shot_damage()) * beam), "the beam's damage")
	assert_almost_eq(shots[0].max_range, 15.0, 0.001, "range 15")
	assert_eq(shots[0].speed, 30.0, "speed 30")
	assert_almost_eq(shots[0].size_scale, 0.6, 0.001, "size 0.6")
	assert_true(shots[0].pierce, "it goes on after a hit")
	assert_true(shots[0].through_walls, "through walls")


func test_the_beam_passes_a_rock_and_hurts_two_dummies_in_a_line_once_each() -> void:
	_ready_to_use("sharpshooter")
	_fighter.position = Vector3(0.0, 0.0, 3.0)
	var first: TargetDummy = _dummy(0)
	var second: TargetDummy = _dummy(1)
	var aside: TargetDummy = _dummy(2)
	first.position = Vector3(0.0, 0.0, -3.0)
	second.position = Vector3(0.0, 0.0, -7.0)
	aside.position = Vector3(6.0, 0.0, 3.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.UP), "the Super works")
	await wait_until(func() -> bool: return second.health < Combat.DUMMY_HEALTH, 3.0)
	await wait_seconds(0.5)
	var damage: int = roundi(
		float(_fighter.shot_damage()) * float(FighterTypes.SUPERS["beam"]["damage"])
	)
	assert_eq(first.health, Combat.DUMMY_HEALTH - damage, "the first one, once, behind a rock")
	assert_eq(second.health, Combat.DUMMY_HEALTH - damage, "the second one, once")
	assert_eq(aside.health, Combat.DUMMY_HEALTH, "the dummy off the line is fine")


func test_a_throwers_bomb_is_one_big_lobbed_shot() -> void:
	_ready_to_use("thrower")
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	assert_eq(_fighter.meter.charge, 0.0, "the meter is empty")
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), 1, "one shot")
	assert_eq(shots[0].damage, roundi(float(_fighter.shot_damage()) * 2.2), "2.2 x the damage")
	assert_almost_eq(shots[0].max_range, 10.0, 0.001, "range 10")
	assert_eq(shots[0].speed, 12.0, "speed 12")
	assert_almost_eq(shots[0].blast_radius, 3.0, 0.001, "blast radius 3")
	assert_eq(shots[0].size_scale, GameState.match_settings.super_shot_size, "a big shot")
	assert_true(shots[0].through_walls, "over walls")


func test_the_bomb_passes_a_rock_and_hurts_every_dummy_within_three_metres() -> void:
	_ready_to_use("thrower")
	_fighter.position = Vector3(0.0, 0.0, 3.0)
	var hit: TargetDummy = _dummy(0)
	var near: TargetDummy = _dummy(1)
	var outside: TargetDummy = _dummy(2)
	hit.position = Vector3(0.0, 0.0, -3.0)
	near.position = Vector3(2.5, 0.0, -3.0)
	outside.position = Vector3(3.6, 0.0, -3.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.UP), "the Super works")
	await wait_until(func() -> bool: return hit.health < Combat.DUMMY_HEALTH, 3.0)
	await wait_physics_frames(2)
	var damage: int = roundi(float(_fighter.shot_damage()) * 2.2)
	assert_eq(hit.health, Combat.DUMMY_HEALTH - damage, "the target, behind a rock, once")
	assert_eq(near.health, Combat.DUMMY_HEALTH - damage, "the blast hurt the next one")
	assert_eq(outside.health, Combat.DUMMY_HEALTH, "3.6 m is out of the blast")


func test_a_hypercharged_bomb_has_a_blast_of_four_metres() -> void:
	_ready_to_use("thrower")
	_fighter.meter.always_hyper = true
	_fighter.position = Vector3(0.0, 0.0, 3.0)
	var hit: TargetDummy = _dummy(0)
	var outside: TargetDummy = _dummy(1)
	hit.position = Vector3(0.0, 0.0, -3.0)
	outside.position = Vector3(3.6, 0.0, -3.0)
	_dummy(2).position = Vector3(8.0, 0.0, -8.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.UP), "the Super works")
	assert_almost_eq(_shots()[0].blast_radius, 4.0, 0.001, "blast radius 4")
	await wait_until(func() -> bool: return outside.health < Combat.DUMMY_HEALTH, 3.0)
	assert_gt(_lost(outside), 0, "3.6 m is inside the hypercharged blast")


func test_a_spreaders_super_is_still_the_blast_of_spec_12() -> void:
	_ready_to_use("spreader")
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), GameState.match_settings.super_shots, "the fan of the blast")
	for shot: Shot in shots:
		assert_eq(
			shot.damage, roundi(_fighter.shot_damage() * GameState.match_settings.super_damage)
		)
		assert_false(shot.pierce, "no beam")
		assert_eq(shot.blast_radius, 0.0, "no bomb")


func test_super_shots_never_charge_the_meter() -> void:
	_ready_to_use("sharpshooter")
	var dummy: TargetDummy = _dummy_on_the_line(0, 5.0)
	await wait_physics_frames(2)
	assert_true(_arena.use_super(_fighter, Vector2.RIGHT), "the Super works")
	await wait_until(func() -> bool: return dummy.health < Combat.DUMMY_HEALTH, 2.0)
	await wait_seconds(0.3)
	assert_eq(_fighter.meter.charge, 0.0, "the beam charged nothing")


func test_a_knocked_out_fighter_or_a_zero_aim_does_nothing() -> void:
	for type_id: String in ["tank", "sharpshooter", "thrower"]:
		_ready_to_use(type_id)
		assert_false(_arena.use_super(_fighter, Vector2.ZERO), "%s: no direction" % type_id)
		assert_eq(_fighter.meter.charge, 1.0, "%s: nothing spent" % type_id)
	_fighter.knock_out()
	_fighter.meter.charge = 1.0
	assert_false(_arena.use_super(_fighter, Vector2.RIGHT), "knocked out")
	assert_eq(_shots().size(), 0, "no shots")


func test_a_bot_of_each_type_uses_its_super_with_a_full_meter_within_its_reach() -> void:
	# The player's start is (0, 9.5); each bot stands north of it, within its type's reach.
	var distances: Dictionary = {"tank": 3.5, "sharpshooter": 8.0, "thrower": 6.0, "spreader": 5.0}
	for type_id: String in distances:
		var arena: MatchArena = await _open_match()
		var player: Fighter = arena.get_node("Fighter")
		player.invulnerable = true
		var bot: Fighter = arena.bots()[0]
		bot.set_type(type_id)
		bot.position = Vector3(0.0, 0.0, ArenaLayout.START.y - float(distances[type_id]))
		bot.meter.charge = 1.0
		await wait_until(func() -> bool: return bot.meter.charge < 1.0, 4.0)
		assert_lt(bot.meter.charge, 1.0, "the %s bot used its Super" % type_id)
		await after_each()
