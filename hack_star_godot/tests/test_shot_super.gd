extends GutTest

const WALL_X: float = 3.0
const WALL_THICKNESS: float = 0.5
const DUMMY_SCENE: PackedScene = preload("res://scenes/target_dummy.tscn")
const FIGHTER_SCENE: PackedScene = preload("res://scenes/fighter.tscn")


func _shot(
	toward: Vector3 = Vector3.RIGHT, hit_damage: int = Combat.DAMAGE, shooter: Fighter = null
) -> Shot:
	var shot: Shot = Shot.new()
	shot.launch(
		Vector3(0.0, 0.6, 0.0), toward, Color.ORANGE, Vector3.INF, shooter, null, hit_damage
	)
	return shot


func _add_wall() -> void:
	var wall: StaticBody3D = StaticBody3D.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(WALL_THICKNESS, 2.0, 4.0)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(WALL_X + WALL_THICKNESS / 2.0, 1.0, 0.0)
	add_child_autofree(wall)


func _add_dummy(x: float) -> TargetDummy:
	var dummy: TargetDummy = DUMMY_SCENE.instantiate()
	dummy.position = Vector3(x, 0.0, 0.0)
	add_child_autofree(dummy)
	return dummy


## Adds the shot to the scene and waits for `ended`; returns the events in order.
func _fly(shot: Shot) -> Array[String]:
	var events: Array[String] = []
	shot.hit_target.connect(func(target: Object) -> void: events.append("hit " + target.name))
	shot.ended.connect(func(_at: Vector3, _hit: bool) -> void: events.append("ended"))
	add_child_autofree(shot)
	await wait_until(func() -> bool: return events.has("ended"), 2.0)
	return events


func test_a_shot_has_the_normal_numbers_by_default() -> void:
	var shot: Shot = autofree(_shot())
	assert_eq(shot.max_range, Combat.SHOT_RANGE)
	assert_false(shot.through_walls)
	assert_eq(shot.size_scale, 1.0)
	assert_eq(shot.scale, Vector3.ONE)
	assert_eq(shot.speed, Combat.SHOT_SPEED)
	assert_false(shot.pierce)
	assert_eq(shot.blast_radius, 0.0)


func test_a_piercing_shot_hits_each_dummy_in_a_line_once() -> void:
	var first: TargetDummy = _add_dummy(4.0)
	var second: TargetDummy = _add_dummy(6.0)
	await wait_physics_frames(2)
	var shot: Shot = _shot()
	shot.pierce = true
	var events: Array[String] = await _fly(shot)
	assert_eq(events.size(), 3, "two hits, then the end")
	assert_eq(first.health, Combat.DUMMY_HEALTH - Combat.DAMAGE, "the first once")
	assert_eq(second.health, Combat.DUMMY_HEALTH - Combat.DAMAGE, "the second once")


func test_a_blast_hurts_what_stands_near_where_the_shot_ends_but_not_the_shooter() -> void:
	var target: TargetDummy = _add_dummy(4.0)
	var near: TargetDummy = _add_dummy(4.0)
	near.position.z = 1.1
	var far: TargetDummy = _add_dummy(4.0)
	far.position.z = -3.0
	var shooter: Fighter = FIGHTER_SCENE.instantiate()
	shooter.position = Vector3(3.0, 0.0, 0.8)
	add_child_autofree(shooter)
	await wait_physics_frames(2)
	var shot: Shot = _shot(Vector3.RIGHT, Combat.DAMAGE, shooter)
	shot.blast_radius = 1.4
	shot.blast_by = shooter
	await _fly(shot)
	assert_eq(target.health, Combat.DUMMY_HEALTH - Combat.DAMAGE, "the target took one hit")
	assert_eq(near.health, Combat.DUMMY_HEALTH - Combat.DAMAGE, "the dummy in the blast one hit")
	assert_eq(far.health, Combat.DUMMY_HEALTH, "the dummy outside the blast none")
	assert_eq(shooter.health, shooter.max_health, "the shooter is never hurt by its own blast")


func test_a_normal_shot_stops_at_a_wall_in_front_of_a_dummy() -> void:
	_add_wall()
	var dummy: TargetDummy = _add_dummy(6.0)
	await wait_physics_frames(2)
	var events: Array[String] = await _fly(_shot())
	assert_eq(events, ["ended"] as Array[String], "stopped at the wall, hit no target")
	assert_eq(dummy.health, Combat.DUMMY_HEALTH)


func test_a_through_walls_shot_hits_the_dummy_behind_the_wall_for_its_own_damage() -> void:
	_add_wall()
	var dummy: TargetDummy = _add_dummy(6.0)
	await wait_physics_frames(2)
	var shot: Shot = _shot(Vector3.RIGHT, 576)
	shot.through_walls = true
	var events: Array[String] = await _fly(shot)
	assert_eq(events.size(), 2)
	assert_eq(dummy.health, Combat.DUMMY_HEALTH - 576, "the shot's own damage")


func test_a_longer_range_reaches_a_dummy_that_a_normal_shot_does_not() -> void:
	var dummy: TargetDummy = _add_dummy(10.0)
	await wait_physics_frames(2)
	var normal: Array[String] = await _fly(_shot())
	assert_eq(normal, ["ended"] as Array[String], "9 m is not enough")
	assert_eq(dummy.health, Combat.DUMMY_HEALTH)
	var far: Shot = _shot()
	far.max_range = Combat.SHOT_RANGE * 1.3
	var events: Array[String] = await _fly(far)
	assert_eq(events.size(), 2, "11.7 m reaches it")
	assert_lt(dummy.health, Combat.DUMMY_HEALTH)


func test_a_shot_without_a_target_ends_after_its_own_range() -> void:
	var shot: Shot = _shot(Vector3.BACK)
	shot.max_range = 11.7
	var ends: Array[Vector3] = []
	shot.ended.connect(func(at: Vector3, _hit: bool) -> void: ends.append(at))
	add_child_autofree(shot)
	await wait_until(func() -> bool: return not ends.is_empty(), 2.0)
	assert_almost_eq(ends[0].z, 11.7, 0.01)


func test_the_size_scale_scales_the_whole_shot() -> void:
	var shot: Shot = Shot.new()
	shot.size_scale = 2.0
	shot.launch(Vector3.ZERO, Vector3.RIGHT, Color.ORANGE)
	add_child_autofree(shot)
	assert_eq(shot.scale, Vector3.ONE * 2.0)
	assert_gt(shot.get_child_count(), 0)


func test_hit_target_comes_once_with_the_dummy_and_before_ended() -> void:
	var dummy: TargetDummy = _add_dummy(WALL_X)
	await wait_physics_frames(2)
	var events: Array[String] = await _fly(_shot())
	assert_eq(events, ["hit " + dummy.name, "ended"] as Array[String])


func test_hit_target_comes_with_a_fighter_and_the_shooter_is_never_hit() -> void:
	var shooter: Fighter = FIGHTER_SCENE.instantiate()
	add_child_autofree(shooter)
	var target: Fighter = FIGHTER_SCENE.instantiate()
	target.position = Vector3(WALL_X, 0.0, 0.0)
	add_child_autofree(target)
	await wait_physics_frames(2)
	var shot: Shot = _shot(Vector3.RIGHT, Combat.DAMAGE, shooter)
	shot.through_walls = true
	var events: Array[String] = await _fly(shot)
	assert_eq(events, ["hit " + target.name, "ended"] as Array[String])
	assert_eq(shooter.health, shooter.max_health, "not hit by its own shot")
	assert_eq(target.health, target.max_health - Combat.DAMAGE)


func test_hit_target_does_not_come_for_a_wall() -> void:
	_add_wall()
	await wait_physics_frames(2)
	var events: Array[String] = await _fly(_shot())
	assert_eq(events, ["ended"] as Array[String])
