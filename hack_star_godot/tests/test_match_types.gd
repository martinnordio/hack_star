extends GutTest
## Types in a match (spec 13, Step 6): health, speed and attack by type for the player and the
## bots, and the match still ends and stores its result.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const SEED: int = 7
## A free line along the south of the canyon (no rock between x = -8.5 and 8.5).
const LINE_Z: float = 9.5
const LONG_DISTANCE: float = 11.0

var _previous: Node
var _opened: bool = false
var _root_size: Vector2i


func before_each() -> void:
	GameState.reset()
	GameState.match_settings.countdown_seconds = 0
	GameState.match_settings.bot_level = "hard"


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


func _open(bot_count: int = 1) -> MatchArena:
	GameState.match_settings.bot_count = bot_count
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_opened = true
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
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


## The player and one bot of `bot_type` face each other along the free line, 11 m apart.
func _face_off(arena: MatchArena, bot_type: String) -> Fighter:
	var player: Fighter = arena.get_node("Fighter")
	var bot: Fighter = arena.bots()[0]
	bot.set_type(bot_type)
	_place(player, Vector2(-LONG_DISTANCE / 2.0, LINE_Z))
	_place(bot, Vector2(LONG_DISTANCE / 2.0, LINE_Z))
	return bot


func test_the_player_and_the_bots_have_the_health_and_speed_of_their_type() -> void:
	GameState.select("rocko", Fighters.DEFAULT_SKIN)
	var arena: MatchArena = await _open(8)
	var player: Fighter = arena.get_node("Fighter")
	assert_eq(player.type_id, "tank", "Rocko is a Tank")
	var stats: Dictionary = Economy.stats(GameState.power_of("rocko"), "tank")
	assert_eq(player.max_health, float(stats["health"]), "the Tank's health")
	assert_eq(player.damage, stats["damage"], "and damage")
	assert_almost_eq(
		player.speed_per_second,
		Fighter.WALK_SPEED * float(FighterTypes.numbers("tank")["speed"]),
		0.001,
		"and speed"
	)
	var level: Dictionary = MatchSettings.level(GameState.match_settings.bot_level)
	var types: Dictionary = {}
	for bot: Fighter in arena.bots():
		var bot_type: String = FighterTypes.of_fighter(bot.model.fighter_id)
		types[bot_type] = true
		assert_eq(bot.type_id, bot_type, "%s has the type of its fighter" % bot.name)
		var bot_stats: Dictionary = Economy.stats(MatchSettings.BOT_POWER, bot_type)
		assert_eq(bot.max_health, float(bot_stats["health"]), "%s health" % bot.name)
		assert_eq(bot.damage, bot_stats["damage"], "%s damage" % bot.name)
		var factor: float = float(FighterTypes.numbers(bot_type)["speed"])
		var wanted: float = Fighter.WALK_SPEED * factor * float(level["speed"])
		assert_almost_eq(bot.speed_per_second, wanted, 0.001, "%s speed" % bot.name)
	assert_gt(types.size(), 1, "the bots are of more than one type")


func test_a_bot_sharpshooter_shoots_from_its_long_range() -> void:
	var arena: MatchArena = await _open()
	var bot: Fighter = _face_off(arena, "sharpshooter")
	var shots: Array[Shot] = []
	arena.get_node("Shots").child_entered_tree.connect(
		func(shot: Node) -> void: shots.append(shot as Shot)
	)
	await wait_until(func() -> bool: return not shots.is_empty(), 3.0)
	assert_false(shots.is_empty(), "the bot fires at 11 m")
	assert_almost_eq(
		shots[0].max_range,
		FighterTypes.numbers("sharpshooter")["attack"]["range"],
		0.001,
		"a long shot"
	)
	assert_lt(bot.position.x, LONG_DISTANCE / 2.0 + 0.5, "it did not have to come closer first")


func test_a_bot_tank_closes_in_and_does_not_shoot_from_far_away() -> void:
	var arena: MatchArena = await _open()
	var bot: Fighter = _face_off(arena, "tank")
	var shots: Array[Shot] = []
	arena.get_node("Shots").child_entered_tree.connect(
		func(shot: Node) -> void: shots.append(shot as Shot)
	)
	await wait_seconds(1.0)
	assert_lt(bot.position.x, LONG_DISTANCE / 2.0 - 0.5, "the Tank walks towards the player")
	assert_true(shots.is_empty(), "and holds its fire beyond its range of 5.5 m")


func test_a_bot_thrower_fires_a_lobbed_shot() -> void:
	var arena: MatchArena = await _open()
	var bot: Fighter = _face_off(arena, "thrower")
	_place(bot, Vector2(-LONG_DISTANCE / 2.0 + 7.0, LINE_Z))
	var shots: Array[Shot] = []
	arena.get_node("Shots").child_entered_tree.connect(
		func(shot: Node) -> void: shots.append(shot as Shot)
	)
	await wait_until(func() -> bool: return not shots.is_empty(), 3.0)
	assert_false(shots.is_empty(), "the bot fires")
	assert_true(shots[0].through_walls, "over walls")
	assert_gt(shots[0].blast_radius, 0.0, "with a blast")


func test_the_match_still_ends_and_stores_its_result() -> void:
	GameState.select("rocko", Fighters.DEFAULT_SKIN)
	var arena: MatchArena = await _open()
	arena.bots()[0].knock_out()
	assert_eq(GameState.last_result["outcome"], Match.Result.VICTORY, "a victory")
	assert_eq(GameState.last_result["fighter"], "rocko")
	assert_false(arena.player_can_act(), "nobody acts after the end")
