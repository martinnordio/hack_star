extends GutTest
## The normal attack of each fighter type in Training (spec 13, Step 6): a fan, a longer or a
## shorter range, a faster walk, a lobbed shot that flies over rocks and explodes, the reload and
## the Super meter.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
## A free line along the south of the canyon: no rock, no border wall between x = -8.5 and 8.5.
const LINE_Z: float = 9.5
const LINE_START_X: float = -8.5

var _arena: Node3D
var _fighter: Fighter


func before_each() -> void:
	GameState.reset()
	await _open()


func after_each() -> void:
	GameState.reset()


func _open() -> void:
	if is_instance_valid(_arena):
		_arena.free()
	_arena = ARENA_SCENE.instantiate()
	_arena.read_player_input = false
	add_child_autofree(_arena)
	_fighter = _arena.get_node("Fighter")
	await wait_physics_frames(2)


func _dummy(index: int) -> TargetDummy:
	return _arena.get_node("Dummies").get_child(index)


func _shots() -> Array[Shot]:
	var shots: Array[Shot] = []
	for node: Node in _arena.get_node("Shots").get_children():
		shots.append(node as Shot)
	return shots


## The fighter of `type_id` at the start of the free line, aiming east.
func _on_the_line(type_id: String) -> void:
	_fighter.set_type(type_id)
	_fighter.position = Vector3(LINE_START_X, 0.0, LINE_Z)


## Moves a dummy onto the free line, `distance` metres east of the fighter.
func _dummy_on_the_line(index: int, distance: float) -> TargetDummy:
	var dummy: TargetDummy = _dummy(index)
	dummy.position = Vector3(LINE_START_X + distance, 0.0, LINE_Z)
	return dummy


func test_blaze_the_default_fighter_is_a_spreader_and_fires_three_shots_in_a_fan() -> void:
	assert_eq(_fighter.type_id, "spreader", "Blaze is a Spreader")
	assert_true(_arena.fire(Vector2.UP), "fired")
	var shots: Array[Shot] = _shots()
	assert_eq(shots.size(), 3, "three shots")
	var wanted: Array[float] = SuperMeter.fan_angles(3, 0.2)
	var damage: int = roundi(float(_fighter.damage) * 0.46)
	for index: int in shots.size():
		var angle: float = Vector2(shots[index].direction.x, shots[index].direction.z).angle_to(
			Vector2.UP
		)
		assert_almost_eq(angle, -wanted[index], 0.001, "pellet %d" % index)
		assert_eq(shots[index].damage, damage, "a pellet does 0.46 of the damage")
		assert_almost_eq(shots[index].max_range, 7.5, 0.001, "the Spreader's range")


func test_a_fighter_without_a_type_keeps_the_plain_shot() -> void:
	_fighter.set_type("")
	assert_true(_arena.fire(Vector2.UP), "fired")
	assert_eq(_shots().size(), 1, "one shot")
	assert_eq(_shots()[0].damage, _fighter.damage)
	assert_almost_eq(_shots()[0].max_range, Combat.SHOT_RANGE, 0.001)
	assert_eq(_shots()[0].speed, Combat.SHOT_SPEED)


func test_the_players_type_comes_from_the_chosen_fighter() -> void:
	GameState.select("rocko", Fighters.DEFAULT_SKIN)
	await _open()
	assert_eq(_fighter.type_id, "tank", "Rocko is a Tank")
	assert_almost_eq(
		_fighter.speed_per_second,
		Fighter.WALK_SPEED * float(FighterTypes.numbers("tank")["speed"]),
		0.001,
		"slower"
	)
	assert_eq(
		_fighter.damage,
		roundi(float(Combat.DAMAGE) * float(FighterTypes.numbers("tank")["damage"])),
		"Training damage follows it"
	)
	assert_almost_eq(_fighter.attack_range(), 5.5, 0.001, "a short range")


func test_a_sharpshooters_shot_reaches_a_dummy_farther_than_the_normal_range() -> void:
	_on_the_line("sharpshooter")
	var dummy: TargetDummy = _dummy_on_the_line(0, 11.0)
	await wait_physics_frames(2)
	assert_true(_arena.fire(Vector2.RIGHT), "fired")
	assert_almost_eq(
		_shots()[0].max_range,
		FighterTypes.numbers("sharpshooter")["attack"]["range"],
		0.001,
		"the Sharpshooter's range"
	)
	await wait_until(func() -> bool: return dummy.health < Combat.DUMMY_HEALTH, 2.0)
	assert_lt(dummy.health, Combat.DUMMY_HEALTH, "hit at 11 m, beyond the 9 m of a plain shot")


func test_a_plain_shot_does_not_reach_that_far() -> void:
	_on_the_line("")
	var dummy: TargetDummy = _dummy_on_the_line(0, 11.0)
	await wait_physics_frames(2)
	assert_true(_arena.fire(Vector2.RIGHT), "fired")
	await wait_until(func() -> bool: return _shots().is_empty(), 2.0)
	assert_eq(dummy.health, Combat.DUMMY_HEALTH, "not hit at 11 m")


func test_a_tanks_shot_stops_short_of_six_metres() -> void:
	_on_the_line("tank")
	var near: TargetDummy = _dummy_on_the_line(0, 4.0)
	var far: TargetDummy = _dummy_on_the_line(1, 7.0)
	await wait_physics_frames(2)
	assert_true(_arena.fire(Vector2.RIGHT), "fired")
	await wait_until(func() -> bool: return near.health < Combat.DUMMY_HEALTH, 2.0)
	assert_lt(near.health, Combat.DUMMY_HEALTH, "hit at 4 m")
	_fighter.last_fire_seconds = -INF
	near.position = Vector3(0.0, 0.0, -20.0)
	await wait_physics_frames(2)
	assert_true(_arena.fire(Vector2.RIGHT), "fired again")
	await wait_until(func() -> bool: return _shots().is_empty(), 2.0)
	assert_eq(far.health, Combat.DUMMY_HEALTH, "the dummy at 7 m was not reached")


func test_a_speedy_fighter_walks_faster_than_the_others() -> void:
	var distances: Dictionary = {}
	for type_id: String in ["", "speedy", "tank"]:
		_on_the_line(type_id)
		_fighter.input_direction = Vector2.RIGHT
		await wait_physics_frames(20)
		distances[type_id] = _fighter.position.x - LINE_START_X
		_fighter.input_direction = Vector2.ZERO
	assert_gt(distances["speedy"], distances[""] * 1.15, "faster than a plain fighter")
	assert_lt(distances["tank"], distances[""] * 0.97, "a Tank is slower")


func test_a_throwers_shot_flies_over_a_rock_and_its_blast_hurts_the_next_dummy() -> void:
	_fighter.set_type("thrower")
	_fighter.position = Vector3(0.0, 0.0, 3.0)
	var hit: TargetDummy = _dummy(0)
	var next_to_it: TargetDummy = _dummy(1)
	var farther: TargetDummy = _dummy(2)
	hit.position = Vector3(0.0, 0.0, -3.0)
	next_to_it.position = Vector3(1.1, 0.0, -3.0)
	farther.position = Vector3(0.0, 0.0, -9.0)
	await wait_physics_frames(2)
	assert_true(_arena.fire(Vector2.UP), "fired")
	assert_true(_shots()[0].through_walls, "a lobbed shot")
	assert_almost_eq(_shots()[0].blast_radius, 1.4, 0.001, "with a blast")
	await wait_until(func() -> bool: return hit.health < Combat.DUMMY_HEALTH, 3.0)
	assert_eq(hit.health, Combat.DUMMY_HEALTH - _fighter.damage, "the target took the damage")
	assert_eq(next_to_it.health, Combat.DUMMY_HEALTH - _fighter.damage, "the blast hurt the next")
	assert_eq(farther.health, Combat.DUMMY_HEALTH, "the dummy outside the blast is fine")


func test_a_plain_shot_is_stopped_by_that_rock() -> void:
	_fighter.set_type("")
	_fighter.position = Vector3(0.0, 0.0, 3.0)
	var behind: TargetDummy = _dummy(0)
	behind.position = Vector3(0.0, 0.0, -3.0)
	await wait_physics_frames(2)
	assert_true(_arena.fire(Vector2.UP), "fired")
	await wait_until(func() -> bool: return _shots().is_empty(), 2.0)
	assert_eq(behind.health, Combat.DUMMY_HEALTH, "the rock took the shot")


func test_the_pellets_of_a_fan_charge_the_meter_by_their_shares() -> void:
	_fighter.position = Vector3(LINE_START_X, 0.0, LINE_Z)
	var dummy: TargetDummy = _dummy_on_the_line(0, 1.5)
	await wait_physics_frames(2)
	assert_true(_arena.fire(Vector2.RIGHT), "fired")
	await wait_until(func() -> bool: return _shots().is_empty(), 2.0)
	var damage: int = roundi(float(_fighter.damage) * 0.46)
	var pellets: int = roundi(float(Combat.DUMMY_HEALTH - dummy.health) / float(damage))
	assert_eq(pellets, 3, "all three pellets hit")
	var wanted: float = 3.0 * 0.46 / float(GameState.match_settings.hits_to_super)
	assert_almost_eq(_fighter.meter.charge, wanted, 0.001, "each pellet charges by its share")


func test_the_reload_follows_the_type() -> void:
	_fighter.set_type("thrower")
	assert_true(_arena.fire(Vector2.UP), "fired")
	await wait_seconds(Combat.COOLDOWN + 0.05)
	assert_false(_arena.fire(Vector2.UP), "a Thrower reloads slower than 0.35 s")
	await wait_seconds(Combat.COOLDOWN * 1.5 - Combat.COOLDOWN + 0.1)
	assert_true(_arena.fire(Vector2.UP), "after the Thrower's reload")
	_fighter.set_type("speedy")
	await wait_seconds(Combat.COOLDOWN * 0.8 + 0.05)
	assert_true(_arena.fire(Vector2.UP), "a Speedy fires after 0.28 s")


func test_a_quick_tap_aims_within_the_range_of_the_type() -> void:
	var stick: TouchJoystick = _arena.get_node("Hud/AimJoystick")
	for type_id: String in ["sharpshooter", "tank"]:
		_on_the_line(type_id)
		_fighter.rotation.y = 0.0
		for node: Node in _arena.get_node("Shots").get_children():
			node.free()
		_dummy_on_the_line(0, 11.0)
		await wait_physics_frames(2)
		stick.released.emit(Vector2.ZERO, 0.1)
		var shot: Shot = _shots()[0]
		if type_id == "sharpshooter":
			assert_almost_eq(shot.direction, Vector3.RIGHT, Vector3.ONE * 0.05, "at the dummy")
		else:
			assert_almost_eq(shot.direction, Vector3.FORWARD, Vector3.ONE * 0.05, "straight ahead")
		_fighter.last_fire_seconds = -INF
