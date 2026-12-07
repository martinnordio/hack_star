extends GutTest
## The world chosen on the worlds screen is the world of Training and of a match (moved from the
## old world choice test, spec 09 W2; spec 18 Step 16): the layout, the start points and the bots
## follow it, the canyon stays the canyon, and a world that is not unlocked is not kept.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/chosen_world.json"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.reset()
	GameState.entrance_played = true


func after_each() -> void:
	GameState.reset()
	ArenaLayout.use(Worlds.CANYON)


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path


func _show(scene: PackedScene) -> Arena:
	var arena: Arena = scene.instantiate()
	arena.read_player_input = false
	add_child_autofree(arena)
	await wait_physics_frames(2)
	return arena


func test_the_canyon_is_the_default_world() -> void:
	assert_eq(GameState.world, Worlds.CANYON)
	assert_eq(GameState.world_size, WorldSizes.SMALL)


func test_training_is_played_in_the_chosen_world() -> void:
	GameState.world = Worlds.SKY_ISLANDS
	var arena: Arena = await _show(ARENA_SCENE)
	assert_eq(ArenaLayout.world(), Worlds.SKY_ISLANDS)
	assert_true(arena.has_node("GlimmerIsles"), "Glimmer Isles is built")
	assert_false(arena.has_node("Canyon"), "instead of the canyon")
	var walls: Array[Node] = arena.get_node("Walls").get_children()
	assert_eq(walls.size(), GlimmerIslesLayout.WALLS.size(), "one body per wall of the layout")
	var fighter: Fighter = arena.get_node("Fighter")
	assert_eq(Vector2(fighter.position.x, fighter.position.z), GlimmerIslesLayout.STARTS[0])
	var dummies: Array[Node] = arena.get_node("Dummies").get_children()
	assert_eq(dummies.size(), GlimmerIslesLayout.DUMMIES.size())
	for index: int in dummies.size():
		var at: Vector3 = (dummies[index] as Node3D).position
		assert_eq(Vector2(at.x, at.z), GlimmerIslesLayout.DUMMIES[index])


func test_a_match_is_played_in_the_chosen_world() -> void:
	GameState.world = Worlds.SKY_ISLANDS
	var arena: MatchArena = await _show(MATCH_SCENE)
	assert_true(arena.has_node("GlimmerIsles"))
	var bots: Array[Fighter] = arena.bots()
	for i: int in bots.size():
		var at: Vector2 = Vector2(bots[i].position.x, bots[i].position.z)
		assert_eq(at, GlimmerIslesLayout.STARTS[i + 1], "%s at its start" % bots[i].name)


func test_the_canyon_stays_the_canyon() -> void:
	GameState.world = Worlds.SKY_ISLANDS
	await _show(ARENA_SCENE)
	GameState.world = Worlds.CANYON
	var arena: Arena = await _show(ARENA_SCENE)
	assert_eq(ArenaLayout.world(), Worlds.CANYON)
	assert_true(arena.has_node("Canyon"))
	assert_eq(arena.get_node("Walls").get_child_count(), ArenaLayout.WALLS.size())


func test_a_bot_finds_the_player_in_sky_islands() -> void:
	GameState.world = Worlds.SKY_ISLANDS
	GameState.match_settings.bot_count = 1
	GameState.match_settings.countdown_seconds = 0
	var arena: MatchArena = await _show(MATCH_SCENE)
	var bot: Fighter = arena.bots()[0]
	var at: Vector2 = ArenaLayout.start() + Vector2(3.0, -3.0)
	bot.position = Vector3(at.x, 0.0, at.y)
	var shots: Array[Node] = []
	arena.get_node("Shots").child_entered_tree.connect(func(shot: Node) -> void: shots.append(shot))
	await wait_until(func() -> bool: return not shots.is_empty(), 2.0)
	assert_false(shots.is_empty(), "the bot fired at the player")


func test_a_wandering_bot_picks_free_points_of_sky_islands() -> void:
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	var brain: BotBrain = BotBrain.new(rng)
	var level: Dictionary = MatchSettings.level(MatchSettings.BOT_LEVEL)
	var none: Array[Dictionary] = []
	for i: int in 20:
		brain.think(float(i) * BotBrain.WANDER_SECONDS, ArenaLayout.start(), none, level)
		assert_true(ArenaLayout.is_free(brain.wander_point, BotBrain.WANDER_CLEARANCE))


func test_a_world_that_is_not_unlocked_is_not_kept_after_loading() -> void:
	GameState.save_path = TEST_SAVE
	GameState.world = Worlds.SKY_ISLANDS
	GameState.save()
	var text: String = FileAccess.get_file_as_string(TEST_SAVE)
	assert_false(text.is_empty(), "saved")
	GameState.reset()
	GameState.load_saved()
	assert_eq(GameState.world, Worlds.CANYON, "the canyon, the world is locked")
