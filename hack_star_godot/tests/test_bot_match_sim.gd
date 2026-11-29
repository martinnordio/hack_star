extends GutTest
## `BotMatchSim`: a bot-only match without a scene (spec 13, D14).

const LINE_Z: float = 9.5
const FIVE: Array[String] = ["tank", "sharpshooter", "speedy", "thrower", "spreader"]


func after_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func _settings(match_seconds: float, overtime_seconds: float) -> MatchSettings:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = "hard"
	settings.match_seconds = match_seconds
	settings.overtime_seconds = overtime_seconds
	return settings


func _pair(first: String, second: String, a: Vector2, b: Vector2) -> BotMatchSim:
	var sim: BotMatchSim = BotMatchSim.new()
	var types: Array[String] = [first, second]
	var positions: Array[Vector2] = [a, b]
	sim.setup(types, 1, _settings(30.0, 0.0), positions)
	sim.bots_think = false
	return sim


func test_a_match_is_the_same_for_the_same_seed() -> void:
	var first: Dictionary = BotMatchSim.run_match(FIVE, 11)
	var second: Dictionary = BotMatchSim.run_match(FIVE, 11)
	assert_eq(first, second)
	assert_ne(BotMatchSim.run_match(FIVE, 12), first, "another seed, another match")


func test_a_match_ends_within_the_normal_and_overtime_seconds() -> void:
	var settings: MatchSettings = _settings(1.0, 0.5)
	var positions: Array[Vector2] = [Vector2(-8.0, LINE_Z), Vector2(8.0, LINE_Z)]
	var played: Dictionary = BotMatchSim.run_match(["tank", "tank"], 3, settings, positions)
	assert_eq(played["winner"], -1, "nobody is out in a second and a half")
	assert_almost_eq(float(played["seconds"]), 1.5, BotMatchSim.STEP_SECONDS)
	var whole: Dictionary = BotMatchSim.run_match(FIVE, 5)
	assert_lte(float(whole["seconds"]), 180.0 + BotMatchSim.STEP_SECONDS)


func test_the_cover_goes_in_overtime_and_the_full_layout_is_back_after_the_match() -> void:
	var sim: BotMatchSim = BotMatchSim.new()
	var types: Array[String] = ["tank", "tank"]
	var positions: Array[Vector2] = [Vector2(-8.0, LINE_Z), Vector2(8.0, LINE_Z)]
	sim.setup(types, 3, _settings(0.5, 0.5), positions)
	while not sim.in_overtime:
		sim.step()
	assert_eq(ArenaLayout.walls().size(), ArenaLayout.border_count(), "only the border is left")
	assert_true(ArenaLayout.bushes().is_empty(), "no bush")
	while not sim.step():
		pass
	sim.finish()
	assert_eq(ArenaLayout.walls().size(), ArenaLayout.WALLS.size())
	assert_eq(ArenaLayout.bushes().size(), ArenaLayout.BUSHES.size())
	BotMatchSim.run_match(types, 3, _settings(0.5, 0.5), positions)
	assert_eq(ArenaLayout.walls().size(), ArenaLayout.WALLS.size(), "run_match puts it back too")


func test_a_sharpshooter_hits_a_tank_at_12_metres_before_the_tank_can_answer() -> void:
	var positions: Array[Vector2] = [Vector2(-6.0, LINE_Z), Vector2(6.0, LINE_Z)]
	var sharp_health: float = float(
		Economy.stats(MatchSettings.BOT_POWER, "sharpshooter")["health"]
	)
	var tank_health: float = float(Economy.stats(MatchSettings.BOT_POWER, "tank")["health"])
	var tank_hurt: int = 0
	for match_seed: int in range(1, 9):
		var played: Dictionary = BotMatchSim.run_match(
			["sharpshooter", "tank"], match_seed, _settings(0.8, 0.0), positions
		)
		assert_eq(
			played["health"][0], sharp_health, "the Tank never reaches it (seed %d)" % match_seed
		)
		if played["health"][1] < tank_health:
			tank_hurt += 1
	assert_gt(tank_hurt, 0, "the Sharpshooter hits from afar")


func test_a_lobbed_shot_passes_a_rock_and_a_normal_shot_does_not() -> void:
	var from: Vector2 = Vector2(0.0, -3.0)
	var to: Vector2 = Vector2(0.0, 3.0)
	var lobbed: BotMatchSim = _pair("thrower", "tank", from, to)
	assert_true(lobbed.fire(0, Vector2.DOWN), "fired")
	for index: int in 40:
		lobbed.advance_shots()
	assert_lt(lobbed.bodies[1].health, lobbed.bodies[1].max_health, "over the rock")
	var plain: BotMatchSim = _pair("", "tank", from, to)
	assert_true(plain.fire(0, Vector2.DOWN), "fired")
	for index: int in 40:
		plain.advance_shots()
	assert_eq(plain.bodies[1].health, plain.bodies[1].max_health, "the rock took it")
	assert_true(plain.shots.is_empty(), "and the shot is gone")


func test_a_dash_hurts_what_it_touches_once() -> void:
	var sim: BotMatchSim = _pair("speedy", "tank", Vector2(-6.0, LINE_Z), Vector2(-2.0, LINE_Z))
	sim.bodies[0].meter.charge = 1.0
	assert_true(sim.use_super(0, Vector2.RIGHT), "the Super works")
	for index: int in 10:
		sim.step()
	var dash: Dictionary = Attacks.dash("speedy", false, sim.bodies[0].shot_damage())
	assert_eq(sim.bodies[1].health, sim.bodies[1].max_health - float(dash["damage"]))
	assert_almost_eq(sim.bodies[0].position.x, 0.0, 0.1, "it rushed about 6 m")


func test_a_fighter_cannot_walk_into_a_rock() -> void:
	var sim: BotMatchSim = _pair("tank", "tank", Vector2(-5.0, -4.0), Vector2(8.0, LINE_Z))
	sim.bodies[0].input_direction = Vector2.LEFT
	for index: int in 60:
		sim.step()
	var rock: Rect2 = ArenaLayout.WALLS[7]
	assert_almost_eq(sim.bodies[0].position.x, rock.end.x + BotMatchSim.BODY_RADIUS, 0.01)


func test_a_tournament_counts_every_match_once() -> void:
	var types: Array[String] = ["tank", "speedy"]
	var played: Dictionary = BotMatchSim.tournament(3, 7, types, _settings(5.0, 0.0))
	assert_eq(played["matches"], 3)
	assert_eq(played["decided"] + played["draws"], 3)
	assert_eq(played["wins"]["tank"] + played["wins"]["speedy"], played["decided"])
	assert_lte(float(played["average_seconds"]), 5.0 + BotMatchSim.STEP_SECONDS)


func test_the_sim_walks_as_fast_as_the_game() -> void:
	assert_eq(BotMatchSim.WALK_SPEED, Fighter.WALK_SPEED)
