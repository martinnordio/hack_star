extends GutTest
## A smoke test of the arena in every world and size (spec 18, Step 20; S1, S5, S6, D17): a
## Training arena or a match starts without an error for all 39 pairs, the active layout is the
## chosen one, the fighter and the bots stand at its start points, the cover breaks, and the
## layout is the player's choice again, with its cover, once the arena is left. The 13 Large worlds
## run in the match scene and the Medium and Small ones in Training, so the run stays short.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")


func before_each() -> void:
	GameState.reset()
	GameState.entrance_played = true
	GameState.match_settings.bot_count = 3
	GameState.match_settings.countdown_seconds = 0


func after_each() -> void:
	GameState.reset()
	ArenaLayout.use(Worlds.CANYON)


# Plays `scene` in the pair as the player's choice and checks what the arena builds.
func _check(scene: PackedScene, world_id: String, size_id: String) -> void:
	var where: String = "%s %s" % [world_id, size_id]
	assert_true(Worlds.is_built(world_id, size_id), where + ": built")
	GameState.world = world_id
	GameState.world_size = size_id
	var covered: int = 0
	var arena: Arena = scene.instantiate()
	arena.read_player_input = false
	add_child(arena)
	await wait_physics_frames(2)
	assert_eq(ArenaLayout.world(), world_id, where + ": world")
	assert_eq(ArenaLayout.size_id(), size_id, where + ": size")
	assert_eq(ArenaLayout.size(), WorldSizes.size_of(size_id), where + ": ground")
	assert_not_null(arena.world(), where + ": the scenery is built")
	var fighter: Fighter = arena.get_node("Fighter")
	var start: Vector2 = ArenaLayout.team_starts(1)[0]
	assert_eq(Vector2(fighter.position.x, fighter.position.z), start, where + ": player start")
	assert_eq(
		arena.get_node("Walls").get_child_count(),
		ArenaLayout.walls().size(),
		where + ": one body per wall"
	)
	if arena is MatchArena:
		var match_arena: MatchArena = arena
		assert_eq(match_arena.bots().size(), 3, where + ": three bots")
		for bot: Fighter in match_arena.bots():
			var at: Vector2 = Vector2(bot.position.x, bot.position.z)
			assert_true(ArenaLayout.is_free(at, 0.3), where + ": a bot starts on free ground")
	else:
		assert_eq(
			arena.get_node("Dummies").get_child_count(),
			ArenaLayout.dummies().size(),
			where + ": the dummies"
		)
	covered = ArenaLayout.walls().size()
	arena.break_cover()
	assert_lt(ArenaLayout.walls().size(), covered, where + ": the cover breaks")
	arena.queue_free()
	await wait_process_frames(2)
	assert_eq(ArenaLayout.world(), world_id, where + ": the choice is back")
	assert_eq(ArenaLayout.size_id(), size_id, where + ": the size is back")
	assert_eq(ArenaLayout.walls().size(), covered, where + ": with its cover")


func test_training_starts_in_every_small_and_medium_world() -> void:
	for world_id: String in Worlds.ids():
		for size_id: String in [WorldSizes.SMALL, WorldSizes.MEDIUM]:
			await _check(ARENA_SCENE, world_id, size_id)


func test_a_match_starts_in_every_large_world() -> void:
	for world_id: String in Worlds.ids():
		await _check(MATCH_SCENE, world_id, WorldSizes.LARGE)
