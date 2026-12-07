extends GutTest
## Starting a room match (spec 14, D6): the number of fighters, the start message and its checks.


func _person(slot: int, fighter: String, power: int = 5, hyper: bool = false) -> Dictionary:
	return {"slot": slot, "fighter": fighter, "skin": "default", "power": power, "hyper": hyper}


func _people(count: int) -> Array[Dictionary]:
	var all: Array[String] = ["blaze", "rocko", "turbo"]
	var people: Array[Dictionary] = []
	for slot: int in count:
		people.append(_person(slot, all[slot], 5 + slot, slot == 1))
	return people


func _plan(
	bots: int, people: int, seed_value: int = 7, world: String = Worlds.CANYON
) -> Dictionary:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_count = bots
	settings.bot_power = 9
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return RoomMatch.plan_start(
		settings, _people(people), world, WorldSizes.SMALL, Fighters.ids(), rng
	)


func test_fighter_count_follows_the_settings_and_the_people() -> void:
	assert_eq(RoomMatch.fighter_count(3, 3), 4, "3 bots and 3 people")
	assert_eq(RoomMatch.fighter_count(1, 3), 4, "1 bot and 3 people: one bot at least")
	assert_eq(RoomMatch.fighter_count(5, 1), 6)
	assert_eq(RoomMatch.fighter_count(1, 1), 2)


func test_plan_has_the_right_count_and_always_a_bot() -> void:
	for people: int in [1, 2, 3]:
		for bots: int in range(1, 6):
			var plan: Dictionary = _plan(bots, people)
			var fighters: Array = plan["fighters"]
			var expected: int = RoomMatch.fighter_count(bots, people)
			assert_eq(fighters.size(), expected, "%d bots %d people" % [bots, people])
			assert_eq(RoomMatch.humans_of(plan), people)
			assert_gt(fighters.size(), people, "at least one bot")


func test_people_come_first_sorted_by_slot_with_their_power_and_hyper() -> void:
	var settings: MatchSettings = MatchSettings.new()
	var shuffled: Array[Dictionary] = [_person(2, "turbo", 7), _person(0, "blaze", 3, true)]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var plan: Dictionary = RoomMatch.plan_start(
		settings, shuffled, Worlds.CANYON, WorldSizes.SMALL, Fighters.ids(), rng
	)
	var fighters: Array = plan["fighters"]
	assert_eq(fighters[0]["slot"], 0)
	assert_eq(fighters[0]["fighter"], "blaze")
	assert_eq(fighters[0]["power"], 3)
	assert_true(fighters[0]["hyper"])
	assert_eq(fighters[1]["slot"], 2)
	assert_eq(fighters[1]["power"], 7)
	assert_false(fighters[1]["hyper"])
	assert_eq(RoomMatch.index_of_slot(plan, 2), 1)
	assert_eq(RoomMatch.index_of_slot(plan, 1), -1, "nobody in slot 1")


func test_bots_are_not_the_people_and_not_repeated_while_the_pool_lasts() -> void:
	var plan: Dictionary = _plan(5, 3)
	var seen: Array[String] = []
	var people: Array[String] = ["blaze", "rocko", "turbo"]
	for entry: Dictionary in plan["fighters"]:
		if entry.has("slot"):
			continue
		assert_false(entry["fighter"] in people, "a bot plays a person's fighter")
		assert_false(entry["fighter"] in seen, "a repeated bot")
		seen.append(entry["fighter"])
		assert_eq(entry["power"], 9, "bot_power")
		assert_false(entry["hyper"])
		assert_eq(entry["skin"], Fighters.DEFAULT_SKIN)


func test_bots_repeat_when_there_are_more_than_fighters() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_count = 5
	var ids: Array[String] = ["blaze", "rocko", "turbo"]
	var plan: Dictionary = RoomMatch.plan_start(
		settings, _people(1), Worlds.CANYON, WorldSizes.SMALL, ids, RandomNumberGenerator.new()
	)
	assert_eq(plan["fighters"].size(), 6)
	for entry: Dictionary in plan["fighters"]:
		assert_true(entry["fighter"] in ids)


func test_same_seed_same_plan() -> void:
	assert_eq(_plan(4, 2, 11), _plan(4, 2, 11))
	assert_ne(_plan(4, 2, 11)["fighters"], _plan(4, 2, 12)["fighters"], "another seed")


func test_plan_carries_the_hosts_numbers_and_the_world() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = "hard"
	settings.overtime_seconds = 30.0
	settings.time_up_result = MatchSettings.TIME_UP_DEFEAT
	var plan: Dictionary = RoomMatch.plan_start(
		settings,
		_people(2),
		Worlds.SKY_ISLANDS,
		WorldSizes.LARGE,
		Fighters.ids(),
		RandomNumberGenerator.new()
	)
	assert_eq(plan["type"], "start")
	assert_eq(plan["v"], RoomProtocol.WORLDS_VERSION)
	assert_eq(plan["world"], Worlds.SKY_ISLANDS)
	assert_eq(plan["size"], WorldSizes.LARGE)
	assert_eq(plan["settings"]["bot_level"], "hard")
	assert_eq(plan["settings"]["overtime_seconds"], 30.0)
	assert_eq(plan["settings"]["time_up_result"], "defeat")


func test_is_valid_accepts_what_plan_start_makes_also_after_json() -> void:
	for people: int in [1, 2, 3]:
		var plan: Dictionary = _plan(3, people)
		assert_true(RoomMatch.is_valid(plan), "%d people" % people)
		var json: JSON = JSON.new()
		assert_eq(json.parse(JSON.stringify(plan)), OK)
		assert_true(RoomMatch.is_valid(json.data), "%d people as received" % people)
		assert_eq(RoomMatch.humans_of(json.data), people)
		assert_eq(RoomMatch.index_of_slot(json.data, people - 1), people - 1)


func test_is_valid_refuses_a_wrong_version_world_or_fighter() -> void:
	var plan: Dictionary = _plan(3, 2)
	var wrong: Dictionary = plan.duplicate(true)
	wrong["v"] = 3
	assert_false(RoomMatch.is_valid(wrong), "version")
	wrong = plan.duplicate(true)
	wrong.erase("v")
	assert_false(RoomMatch.is_valid(wrong), "no version")
	wrong = plan.duplicate(true)
	wrong["world"] = "moon"
	assert_false(RoomMatch.is_valid(wrong), "world")
	wrong = plan.duplicate(true)
	wrong["fighters"][3]["fighter"] = "nobody"
	assert_false(RoomMatch.is_valid(wrong), "fighter")
	wrong = plan.duplicate(true)
	wrong["fighters"][3]["skin"] = "nothing"
	assert_false(RoomMatch.is_valid(wrong), "skin")
	assert_false(RoomMatch.is_valid({}), "nothing")


func test_is_valid_refuses_a_bad_shape() -> void:
	var plan: Dictionary = _plan(3, 2)
	var wrong: Dictionary = plan.duplicate(true)
	wrong["fighters"] = wrong["fighters"].slice(0, 2)
	assert_false(RoomMatch.is_valid(wrong), "no bot")
	wrong = plan.duplicate(true)
	wrong["fighters"] = [wrong["fighters"][0]]
	assert_false(RoomMatch.is_valid(wrong), "one fighter")
	wrong = plan.duplicate(true)
	var fighters: Array = wrong["fighters"]
	var swap: Variant = fighters[1]
	fighters[1] = fighters[2]
	fighters[2] = swap
	assert_false(RoomMatch.is_valid(wrong), "a bot before a person")
	wrong = plan.duplicate(true)
	wrong["fighters"][1]["slot"] = 0
	assert_false(RoomMatch.is_valid(wrong), "slots not distinct")
	wrong = plan.duplicate(true)
	wrong["fighters"][1]["slot"] = 3
	assert_false(RoomMatch.is_valid(wrong), "a slot above 2")
	wrong = plan.duplicate(true)
	for i: int in 8:
		wrong["fighters"].append(wrong["fighters"][3].duplicate())
	assert_eq(wrong["fighters"].size(), 12)
	assert_false(RoomMatch.is_valid(wrong), "too many fighters")
	wrong = plan.duplicate(true)
	wrong["fighters"].insert(2, _person(2, "rocko"))
	wrong["fighters"].insert(3, _person(3, "luna"))
	assert_false(RoomMatch.is_valid(wrong), "four people")


func test_nine_fighters_are_valid_and_ten_are_not() -> void:
	var plan: Dictionary = _plan(8, 1)
	assert_eq(plan["fighters"].size(), 9)
	assert_true(RoomMatch.is_valid(plan))
	plan["fighters"].append(plan["fighters"][8].duplicate())
	assert_false(RoomMatch.is_valid(plan))


func test_settings_from_copies_the_hosts_numbers_and_leaves_the_players_alone() -> void:
	var before: MatchSettings = GameState.match_settings
	var level_before: String = before.bot_level
	var host: MatchSettings = MatchSettings.new()
	host.match_seconds = 90.0
	host.overtime_seconds = 20.0
	host.overtime_removes_cover = false
	host.countdown_seconds = 5
	host.time_up_result = MatchSettings.TIME_UP_DEFEAT
	host.bot_level = "hard"
	host.supers_per_hypercharge = 3
	host.bot_count = 4
	host.bot_power = 12
	var plan: Dictionary = RoomMatch.plan_start(
		host,
		_people(2),
		Worlds.CANYON,
		WorldSizes.SMALL,
		Fighters.ids(),
		RandomNumberGenerator.new()
	)
	var json: JSON = JSON.new()
	assert_eq(json.parse(JSON.stringify(plan)), OK)
	var copy: MatchSettings = RoomMatch.settings_from(json.data)
	assert_ne(copy, GameState.match_settings)
	assert_eq(copy.match_seconds, 90.0)
	assert_eq(copy.overtime_seconds, 20.0)
	assert_false(copy.overtime_removes_cover)
	assert_eq(copy.countdown_seconds, 5)
	assert_eq(copy.time_up_result, "defeat")
	assert_eq(copy.bot_level, "hard")
	assert_eq(copy.supers_per_hypercharge, 3)
	assert_eq(copy.bot_count, 3, "5 fighters less 2 people")
	assert_eq(copy.bot_power, 12)
	assert_eq(GameState.match_settings, before, "the player's settings are the same object")
	assert_eq(GameState.match_settings.bot_level, level_before)


func test_settings_from_ignores_what_it_cannot_read() -> void:
	var copy: MatchSettings = RoomMatch.settings_from(
		{"settings": {"match_seconds": "soon", "bot_level": "godlike"}, "fighters": []}
	)
	assert_eq(copy.match_seconds, MatchSettings.MATCH_SECONDS)
	assert_eq(copy.bot_level, MatchSettings.BOT_LEVEL)
