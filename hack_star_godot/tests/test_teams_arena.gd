extends GutTest
## Teammates in the arena (spec 14, D10): a shot flies through a teammate, a blast and a dash spare
## it, a fighter with no team behaves as always, and a display-only shot hurts nobody.

const FIGHTER_SCENE: PackedScene = preload("res://scenes/fighter.tscn")
const DUMMY_SCENE: PackedScene = preload("res://scenes/target_dummy.tscn")


func before_each() -> void:
	GameState.reset()


func _fighter(at: Vector2, team: int) -> Fighter:
	var fighter: Fighter = FIGHTER_SCENE.instantiate()
	fighter.position = Vector3(at.x, 0.0, at.y)
	fighter.team = team
	add_child_autofree(fighter)
	return fighter


func _shot(shooter: Fighter) -> Shot:
	var shot: Shot = Shot.new()
	shot.launch(
		Vector3(0.0, 0.6, 0.0), Vector3.RIGHT, Color.ORANGE, Vector3.INF, shooter, null, 100
	)
	shot.team = shooter.team
	shot.shooter = shooter
	shot.blast_by = shooter
	return shot


func _fly(shot: Shot) -> Array[String]:
	var events: Array[String] = []
	shot.hit_target.connect(func(target: Object) -> void: events.append("hit " + target.name))
	shot.ended.connect(func(_at: Vector3, _hit: bool) -> void: events.append("ended"))
	add_child_autofree(shot)
	await wait_until(func() -> bool: return events.has("ended"), 2.0)
	return events


func test_a_shot_passes_a_teammate_and_hurts_the_enemy_behind() -> void:
	var shooter: Fighter = _fighter(Vector2.ZERO, 0)
	var mate: Fighter = _fighter(Vector2(3.0, 0.0), 0)
	var enemy: Fighter = _fighter(Vector2(6.0, 0.0), 4)
	await wait_physics_frames(2)
	var events: Array[String] = await _fly(_shot(shooter))
	assert_eq(events, ["hit " + enemy.name, "ended"] as Array[String], "only the enemy is hit")
	assert_eq(mate.health, mate.max_health, "the teammate is not hurt")
	assert_eq(enemy.health, enemy.max_health - 100.0, "the enemy took the shot")
	assert_true(shooter.is_ally_of(mate))
	assert_false(shooter.is_ally_of(enemy))


func test_a_fighter_without_a_team_is_hit_as_before() -> void:
	var shooter: Fighter = _fighter(Vector2.ZERO, -1)
	var other: Fighter = _fighter(Vector2(3.0, 0.0), -1)
	await wait_physics_frames(2)
	var events: Array[String] = await _fly(_shot(shooter))
	assert_eq(events, ["hit " + other.name, "ended"] as Array[String], "the first body stops it")
	assert_eq(other.health, other.max_health - 100.0)
	assert_false(shooter.is_ally_of(other), "no team, no allies")


func test_a_shot_that_only_meets_a_teammate_flies_on_to_its_end() -> void:
	var shooter: Fighter = _fighter(Vector2.ZERO, 0)
	var mate: Fighter = _fighter(Vector2(3.0, 0.0), 0)
	await wait_physics_frames(2)
	var events: Array[String] = await _fly(_shot(shooter))
	assert_eq(events, ["ended"] as Array[String], "no hit_target, no early end")
	assert_eq(mate.health, mate.max_health)


func test_a_blast_hurts_the_enemy_and_spares_the_teammate() -> void:
	var shooter: Fighter = _fighter(Vector2.ZERO, 0)
	var mate: Fighter = _fighter(Vector2(4.0, 1.0), 0)
	var enemy: Fighter = _fighter(Vector2(4.0, -1.0), 4)
	var dummy: TargetDummy = DUMMY_SCENE.instantiate()
	dummy.position = Vector3(4.0, 0.0, 0.0)
	add_child_autofree(dummy)
	await wait_physics_frames(2)
	var shot: Shot = _shot(shooter)
	shot.blast_radius = 1.5
	await _fly(shot)
	assert_eq(dummy.health, Combat.DUMMY_HEALTH - 100, "the dummy was hit")
	assert_eq(enemy.health, enemy.max_health - 100.0, "the enemy is in the blast")
	assert_eq(mate.health, mate.max_health, "the teammate is spared")


func test_a_dash_hurts_the_enemy_and_spares_the_teammate() -> void:
	var dasher: Fighter = _fighter(Vector2.ZERO, 0)
	var mate: Fighter = _fighter(Vector2(2.0, 0.0), 0)
	var enemy: Fighter = _fighter(Vector2(3.0, 0.0), 4)
	await wait_physics_frames(2)
	dasher.start_dash(Vector2.RIGHT, 0.3, 20.0, 80)
	await wait_until(func() -> bool: return not dasher.is_dashing(), 2.0)
	assert_eq(enemy.health, enemy.max_health - 80.0, "the enemy is hurt once")
	assert_eq(mate.health, mate.max_health, "the teammate is spared")


func test_a_display_only_shot_flies_its_range_and_hurts_nobody() -> void:
	var enemy: Fighter = _fighter(Vector2(3.0, 0.0), 4)
	var shot: Shot = Shot.new()
	shot.launch(Vector3(0.0, 0.6, 0.0), Vector3.RIGHT, Color.ORANGE)
	shot.display_only = true
	shot.max_range = 5.0
	shot.speed = 20.0
	var ends: Array[Vector3] = []
	var hits: Array[Object] = []
	shot.ended.connect(func(at: Vector3, _hit: bool) -> void: ends.append(at))
	shot.hit_target.connect(func(target: Object) -> void: hits.append(target))
	add_child_autofree(shot)
	await wait_physics_frames(2)
	assert_gt(shot.global_position.x, 0.0, "it moves")
	await wait_until(func() -> bool: return not ends.is_empty(), 2.0)
	assert_eq(ends.size(), 1, "it ends once")
	assert_almost_eq(ends[0].x, 5.0, 0.01, "after its range")
	assert_true(hits.is_empty(), "no hit")
	assert_eq(enemy.health, enemy.max_health, "no damage")
