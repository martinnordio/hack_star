extends GutTest
## S6 (spec 18, D16): bots still reach the other fighters in every world and size, Large
## included. `BotMatchSim.measure` plays seeded matches of 4 bots in a layout. Measured with 10
## seeds (seed 7) in all 39 layouts and the three bot levels: the first sighting comes after at
## most 4.4 s (3 s on average at most) and every layout has a winner in at least 9 of 10 matches,
## so `BotBrain` needs no search rule; the limits below leave a small margin.

const FOUR: Array[String] = ["tank", "sharpshooter", "speedy", "thrower"]
const MATCHES: int = 10
const SEED: int = 7
const MIN_DECIDED: int = 9
const MAX_AVERAGE_CONTACT: float = 3.0
const MAX_LATEST_CONTACT: float = 5.0


func before_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func after_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func _settings(level: String, seconds: float = 120.0, overtime: float = 60.0) -> MatchSettings:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = level
	settings.match_seconds = seconds
	settings.overtime_seconds = overtime
	return settings


func _check(level: String, world: String, size: String) -> void:
	var found: Dictionary = BotMatchSim.measure(FOUR, MATCHES, SEED, _settings(level), world, size)
	var label: String = "%s %s %s: %s" % [level, world, size, found]
	assert_gte(int(found["decided"]), MIN_DECIDED, "matches with a winner, " + label)
	assert_lte(float(found["average_contact"]), MAX_AVERAGE_CONTACT, "first sighting, " + label)
	assert_lte(float(found["latest_contact"]), MAX_LATEST_CONTACT, "latest sighting, " + label)


func test_medium_bots_meet_and_decide_in_all_39_layouts() -> void:
	for world: String in Worlds.built_ids():
		for size: String in WorldSizes.IDS:
			_check("medium", world, size)


func test_the_slowest_and_the_fastest_bots_meet_and_decide_in_every_large_world() -> void:
	for world: String in Worlds.built_ids():
		_check("easy", world, WorldSizes.LARGE)
		_check("hard", world, WorldSizes.LARGE)


func test_overtime_opens_every_layout_so_two_bots_meet() -> void:
	var types: Array[String] = ["tank", "tank"]
	for world: String in Worlds.built_ids():
		for size: String in WorldSizes.IDS:
			ArenaLayout.use(world, size)
			var starts: Array[Vector2] = ArenaLayout.starts()
			var far: Array[Vector2] = [starts[0], starts[starts.size() - 1]]
			var sim: BotMatchSim = BotMatchSim.new()
			sim.setup(types, 3, _settings("easy", 1.0, 60.0), far)
			while sim.first_contact < 0.0 and not sim.step():
				pass
			var label: String = "%s %s" % [world, size]
			assert_gte(sim.first_contact, 0.0, "the bots meet, " + label)
			assert_lte(sim.first_contact, 61.0, "within the overtime, " + label)
			sim.finish()


func test_overtime_takes_the_cover_out_of_the_simulated_match() -> void:
	ArenaLayout.use(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	var sim: BotMatchSim = BotMatchSim.new()
	var types: Array[String] = ["tank", "tank"]
	sim.setup(types, 1, _settings("easy", 1.0, 5.0))
	sim.bots_think = false
	while not sim.in_overtime:
		sim.step()
	assert_eq(ArenaLayout.walls().size(), ArenaLayout.border_count(), "only the border is left")
	sim.finish()
	assert_gt(ArenaLayout.walls().size(), ArenaLayout.border_count(), "the cover is back")


func test_run_match_plays_the_chosen_layout_and_puts_the_active_one_back() -> void:
	ArenaLayout.use(Worlds.MOON_BASE, WorldSizes.MEDIUM)
	var settings: MatchSettings = _settings("hard", 5.0, 0.0)
	var in_large: Dictionary = BotMatchSim.run_match(
		FOUR, 5, settings, [], Worlds.PIRATE_COVE, WorldSizes.LARGE
	)
	assert_eq(ArenaLayout.world(), Worlds.MOON_BASE)
	assert_eq(ArenaLayout.size_id(), WorldSizes.MEDIUM)
	var again: Dictionary = BotMatchSim.run_match(
		FOUR, 5, settings, [], Worlds.PIRATE_COVE, WorldSizes.LARGE
	)
	assert_eq(again, in_large, "the same layout and seed, the same match")
	ArenaLayout.use(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	var active: Dictionary = BotMatchSim.run_match(FOUR, 5, settings)
	assert_eq(active, in_large, "no world given: the active layout")


func test_the_first_sighting_is_when_a_fighter_is_in_another_ones_sight() -> void:
	var sim: BotMatchSim = BotMatchSim.new()
	var types: Array[String] = ["tank", "tank"]
	var apart: Array[Vector2] = [Vector2(-9.0, 0.0), Vector2(9.0, 0.0)]
	ArenaLayout.use(Worlds.CANYON)
	sim.setup(types, 1, _settings("hard", 30.0, 0.0), apart)
	sim.bots_think = false
	sim.step()
	assert_eq(sim.first_contact, -1.0, "18 m apart is out of the 12 m sight")
	var near: Array[Vector2] = [Vector2(-3.0, 0.0), Vector2(3.0, 0.0)]
	sim.setup(types, 1, _settings("hard", 30.0, 0.0), near)
	sim.bots_think = false
	sim.step()
	assert_almost_eq(sim.first_contact, BotMatchSim.STEP_SECONDS, 0.0001)
