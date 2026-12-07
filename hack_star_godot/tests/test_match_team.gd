extends GutTest
## A match of a team of people against bots, as the host of a room runs it (spec 14, Step 7, D10,
## D16, D18): the start message is set in `RoomClient.start_info` with no network.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const SEED: int = 7
## A free line along the south of the canyon: no rock, no border wall between x = -8.5 and 8.5.
const LINE_Z: float = 9.5
const TEST_SAVE: String = "user://test/match_team_save.json"

var _previous: Node
var _placeholder: Node
var _root_size: Vector2i
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()


func after_each() -> void:
	RoomClient.role = RoomClient.Role.NONE
	RoomClient.start_info = {}
	var tree: SceneTree = get_tree()
	var shown: Node = tree.current_scene
	if _previous != null:
		tree.current_scene = _previous
		tree.root.size = _root_size
		if is_instance_valid(shown) and shown != _previous:
			shown.queue_free()
		_previous = null
	# The placeholder is freed also when there was no current scene to go back to, so no match
	# (and no host driver) is left running for the next test script.
	if is_instance_valid(_placeholder):
		_placeholder.queue_free()
	_placeholder = null
	await wait_process_frames(1)
	GameState.reset()


func _person(fighter_id: String, power: int, hyper: bool, slot: int) -> Dictionary:
	return {
		"fighter": fighter_id,
		"skin": Fighters.DEFAULT_SKIN,
		"power": power,
		"hyper": hyper,
		"slot": slot,
	}


## Opens a match the host of a room runs: the host, a friend (rocko, power 7) and a friend
## (turbo, power 9, with the Hypercharge hack) against the Settings' bots.
func _open_room(bot_count: int = 1, people: int = 3) -> MatchArena:
	GameState.match_settings.bot_count = bot_count
	GameState.match_settings.countdown_seconds = 3
	var members: Array[Dictionary] = [_person(GameState.selected_fighter, 5, false, 0)]
	if people > 1:
		members.append(_person("rocko", 7, false, 1))
	if people > 2:
		members.append(_person("turbo", 9, true, 2))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	RoomClient.start_info = RoomMatch.plan_start(
		GameState.match_settings,
		members,
		GameState.world,
		GameState.world_size,
		Fighters.ids(),
		rng
	)
	RoomClient.role = RoomClient.Role.HOST
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	_placeholder = placeholder
	tree.current_scene = placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.rng.seed = SEED
	arena.read_player_input = false
	placeholder.add_child(arena)
	await wait_process_frames(2)
	return arena


func _place(fighter: Fighter, at: Vector2) -> void:
	fighter.position = Vector3(at.x, 0.0, at.y)


func test_three_people_and_a_bot_make_four_fighters_with_the_people_at_the_team_starts() -> void:
	var arena: MatchArena = await _open_room(3)
	assert_eq(arena.fighters.size(), 4, "3 people and 1 bot")
	assert_eq(arena.bots().size(), 1, "one enemy")
	var starts: Array[Vector2] = ArenaLayout.team_starts(3)
	for index: int in 3:
		var at: Vector3 = arena.fighters[index].position
		assert_eq(Vector2(at.x, at.z), starts[index], "person %d at its team start" % index)
	for index: int in 3:
		assert_eq(arena.fighters[index].team, 0, "the people are one team")
	assert_eq(arena.fighters[3].team, 3, "the bot is its own team")
	assert_eq(arena.match_state.humans, 3)


func test_a_single_bot_with_three_people_holds() -> void:
	var arena: MatchArena = await _open_room(1)
	assert_eq(arena.fighters.size(), 4, "at least one bot more than the people")
	assert_eq(arena.bots().size(), 1)


func test_five_bots_with_two_people_make_six_fighters() -> void:
	var arena: MatchArena = await _open_room(5, 2)
	assert_eq(arena.fighters.size(), 6, "5 bots and the host, 2 people")
	assert_eq(arena.bots().size(), 4, "the friend takes a bot's place")


func test_the_friends_have_their_types_powers_and_hypercharge_only_for_their_own_fighter() -> void:
	var arena: MatchArena = await _open_room(3)
	var rocko: Fighter = arena.fighters[1]
	var turbo: Fighter = arena.fighters[2]
	assert_eq(rocko.type_id, FighterTypes.of_fighter("rocko"))
	assert_eq(turbo.type_id, FighterTypes.of_fighter("turbo"))
	assert_eq(rocko.max_health, float(Economy.stats(7, rocko.type_id)["health"]), "power 7")
	assert_eq(turbo.max_health, float(Economy.stats(9, turbo.type_id)["health"]), "power 9")
	assert_eq(turbo.damage, Economy.stats(9, turbo.type_id)["damage"])
	assert_true(turbo.meter.always_hyper, "its own hack")
	assert_eq(turbo.meter.gain, MatchSettings.HACK_CHARGE_GAIN)
	for other: Fighter in [arena.fighters[0], rocko, arena.fighters[3]]:
		assert_false(other.meter.always_hyper, "nobody else gets it")
		assert_eq(other.meter.gain, 1.0)
	assert_not_null(rocko.health_bar(), "a health bar for the friend")


func test_the_bot_attacks_a_person_and_never_a_teammate_of_its_team() -> void:
	var arena: MatchArena = await _open_room(3)
	var enemies: Array[Dictionary] = arena._opponents_of(3)
	var ids: Array[int] = []
	for enemy: Dictionary in enemies:
		ids.append(enemy["id"])
	assert_eq(ids, [0, 1, 2] as Array[int], "the three people")
	arena.fighters[1].knock_out()
	ids.clear()
	for enemy: Dictionary in arena._opponents_of(3):
		ids.append(enemy["id"])
	assert_eq(ids, [0, 2] as Array[int], "a knocked-out person is left out")
	assert_eq(arena._opponents_of(0).size(), 1, "the people's enemy is the bot")
	assert_false(arena._brains.has(1), "a friend has no brain")
	assert_true(arena._brains.has(3), "the bot has one")


func test_a_friends_shot_passes_the_host_and_hurts_the_bot() -> void:
	var arena: MatchArena = await _open_room(3)
	var host: Fighter = arena.fighters[0]
	var friend: Fighter = arena.fighters[1]
	var bot: Fighter = arena.fighters[3]
	_place(friend, Vector2(-8.0, LINE_Z))
	_place(host, Vector2(-5.5, LINE_Z))
	_place(bot, Vector2(-2.0, LINE_Z))
	await wait_physics_frames(2)
	assert_true(arena.fire_from(friend, Vector2.RIGHT, 0.0), "the friend fires")
	await wait_until(func() -> bool: return bot.health < bot.max_health, 2.0)
	assert_eq(host.health, host.max_health, "the shot passed the host")
	assert_lt(bot.health, bot.max_health, "the bot took it")


func test_the_shot_view_has_an_id_an_owner_and_the_numbers() -> void:
	var arena: MatchArena = await _open_room(3)
	var friend: Fighter = arena.fighters[1]
	_place(friend, Vector2(-8.0, LINE_Z))
	assert_true(arena.fire_from(friend, Vector2.RIGHT, 0.0))
	var view: Array[Dictionary] = arena.shots_view()
	assert_gt(view.size(), 0, "a shot in flight")
	var first: Dictionary = view[0]
	assert_gt(first["id"], 0, "a number to know it by")
	assert_eq(first["owner"], 1, "the friend's index")
	assert_eq(Vector2(first["dx"], first["dz"]), Vector2.RIGHT)
	for key: String in ["x", "z", "speed", "range", "size", "travelled"]:
		assert_true(first.has(key), key)
	var ids: Array[int] = []
	for shot: Dictionary in view:
		assert_false(ids.has(shot["id"]), "ids are unique")
		ids.append(shot["id"])


func test_knocking_out_the_bot_is_a_team_victory_with_the_rewards_stored() -> void:
	var arena: MatchArena = await _open_room(3)
	var trophies_before: int = GameState.trophies.get(GameState.selected_fighter, 0)
	var credits_before: int = GameState.credits
	arena.bots()[0].knock_out()
	var result: Dictionary = GameState.last_result
	assert_eq(result["outcome"], Match.Result.VICTORY)
	assert_eq(result["place"], 1)
	assert_eq(result["team_size"], 3)
	assert_true(result["room"], "a room match")
	assert_gt(GameState.trophies.get(GameState.selected_fighter, 0), trophies_before, "trophies")
	assert_eq(
		GameState.credits,
		credits_before + Economy.credits_for(Match.Result.VICTORY, GameState.match_settings)
	)


func test_all_three_people_out_is_a_defeat_and_one_left_keeps_the_fight_going() -> void:
	var arena: MatchArena = await _open_room(3)
	arena.fighters[0].knock_out()
	arena.fighters[2].knock_out()
	assert_true(GameState.last_result.is_empty(), "one person left: the match goes on")
	assert_eq(arena.match_state.result, Match.Result.NONE)
	arena.fighters[1].knock_out()
	assert_eq(GameState.last_result["outcome"], Match.Result.DEFEAT)
	assert_eq(GameState.last_result["place"], 2, "one bot is left")
	assert_eq(GameState.last_result["team_size"], 3)


func test_without_a_room_the_match_is_as_before() -> void:
	RoomClient.role = RoomClient.Role.NONE
	GameState.match_settings.bot_count = 1
	GameState.match_settings.countdown_seconds = 3
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	_placeholder = placeholder
	tree.current_scene = placeholder
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.rng.seed = SEED
	placeholder.add_child(arena)
	await wait_process_frames(2)
	assert_eq(arena.bots().size(), GameState.match_settings.bot_count)
	assert_eq(arena.match_state.humans, 1)
	arena.bots()[0].knock_out()
	assert_eq(GameState.last_result["team_size"], 1)
	assert_false(GameState.last_result["room"])
