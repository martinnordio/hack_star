extends GutTest
## Overtime breaks the cover in the match (spec 11, S6, S7, D10, D11): the match arena removes the
## rocks and bushes of its world once, at the start of overtime, and puts the full layout back
## when it leaves. Both worlds.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const RAY_HEIGHT: float = 0.5
const FIGHTER_RADIUS: float = 0.4
const TEST_SAVE: String = "user://test/match_overtime_cover_save.json"

var _arena: MatchArena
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
	GameState.reset()


# A one-second match against `bots` bots in `world_id`, no countdown.
func _open(world_id: String, bots: int = 1) -> void:
	GameState.world = world_id
	GameState.match_settings.bot_count = bots
	GameState.match_settings.countdown_seconds = 0
	GameState.match_settings.match_seconds = 1.0
	_arena = MATCH_SCENE.instantiate()
	_arena.read_player_input = false
	add_child_autofree(_arena)
	await wait_physics_frames(2)


func _start_overtime() -> void:
	_arena.match_state.advance(1.0)
	await wait_physics_frames(3)


func _bodies() -> Array[String]:
	var found: Array[String] = []
	for child: Node in _arena.get_node("Walls").get_children():
		if child is StaticBody3D and not child.is_queued_for_deletion():
			found.append(String(child.name))
	return found


# The first thing a shot's ray meets across a rock, or an empty dictionary.
func _ray_across(rock: Rect2) -> Dictionary:
	var centre: Vector2 = rock.get_center()
	var reach: float = maxf(rock.size.x, rock.size.y) / 2.0 + 0.5
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		Vector3(centre.x - reach, RAY_HEIGHT, centre.y),
		Vector3(centre.x + reach, RAY_HEIGHT, centre.y),
		Shot.COLLISION_MASK
	)
	return _arena.get_world_3d().direct_space_state.intersect_ray(query)


func test_the_arena_is_intact_before_the_time_is_up_and_open_in_overtime() -> void:
	for world_id: String in Worlds.built_ids():
		await _open(world_id)
		var all: int = ArenaLayout.walls().size()
		assert_gt(all, ArenaLayout.border_count(), "%s: rocks stand" % world_id)
		assert_eq(_bodies().size(), all, "%s: a body for every wall" % world_id)
		assert_false(ArenaLayout.bushes().is_empty(), "%s: bushes" % world_id)
		assert_false(_arena.match_state.in_overtime)
		await _start_overtime()
		assert_true(_arena.match_state.in_overtime, "%s: overtime" % world_id)
		assert_eq(ArenaLayout.walls().size(), ArenaLayout.border_count(), "%s: border" % world_id)
		assert_eq(ArenaLayout.bushes().size(), 0, "%s: no bushes" % world_id)
		var names: Array[String] = _bodies()
		assert_eq(names.size(), 4, "%s: only the border is left" % world_id)
		for node_name: String in names:
			assert_true(node_name.begins_with("Border"), node_name)
		_arena.queue_free()
		await wait_process_frames(2)


func test_a_ray_goes_through_a_former_rock_and_the_player_can_walk_there() -> void:
	for world_id: String in Worlds.built_ids():
		await _open(world_id)
		var rock: Rect2 = ArenaLayout.walls()[ArenaLayout.border_count()]
		var centre: Vector2 = rock.get_center()
		assert_false(_ray_across(rock).is_empty(), "%s: the rock stops a ray" % world_id)
		assert_false(ArenaLayout.is_free(centre, FIGHTER_RADIUS), "%s: blocked" % world_id)
		await _start_overtime()
		assert_true(_ray_across(rock).is_empty(), "%s: the ray reaches the other side" % world_id)
		assert_true(ArenaLayout.is_free(centre, FIGHTER_RADIUS), "%s: free" % world_id)
		var player: Fighter = _arena.get_node("Fighter")
		player.position = Vector3(centre.x - 1.5, 0.0, centre.y)
		player.input_direction = Vector2.RIGHT
		await wait_physics_frames(30)
		assert_gt(player.position.x, centre.x, "%s: through the former rock" % world_id)
		_arena.queue_free()
		await wait_process_frames(2)


func test_a_bot_in_a_bush_is_seen_once_the_bush_is_gone() -> void:
	for world_id: String in Worlds.built_ids():
		await _open(world_id)
		var bot: Fighter = _arena.bots()[0]
		var bush: Vector2 = ArenaLayout.bushes()[0].get_center()
		bot.position = Vector3(bush.x, 0.0, bush.y)
		await wait_physics_frames(2)
		assert_true(bot.model.see_through, "%s: hidden in the bush" % world_id)
		await _start_overtime()
		assert_false(bot.model.see_through, "%s: nothing to hide in" % world_id)
		_arena.queue_free()
		await wait_process_frames(2)


func test_bots_see_the_whole_arena_and_keep_choosing_after_the_cover_is_gone() -> void:
	for world_id: String in Worlds.built_ids():
		ArenaLayout.use(world_id)
		var level: Dictionary = MatchSettings.level("easy")
		var bush: Vector2 = ArenaLayout.bushes()[0].get_center()
		var me: Vector2 = bush + Vector2(-5.0, 0.0)
		var hidden: Array[Dictionary] = [
			{"id": 0, "at": bush, "in_bush": ArenaLayout.in_bush(bush)}
		]
		var brain: BotBrain = BotBrain.new()
		brain.think(0.0, me, hidden, level)
		assert_eq(brain.think(10.0, me, hidden, level)["aim"], Combat.NO_SHOT, "hidden")
		ArenaLayout.remove_cover()
		var open: Array[Dictionary] = [{"id": 0, "at": bush, "in_bush": ArenaLayout.in_bush(bush)}]
		var other: BotBrain = BotBrain.new()
		other.think(0.0, me, open, level)
		var choice: Dictionary = other.think(10.0, me, open, level)
		assert_ne(choice["aim"], Combat.NO_SHOT, "%s: a target in the open" % world_id)
		assert_ne(choice["move"], Vector2.ZERO, "%s: it moves" % world_id)
		var wandering: Dictionary = BotBrain.new().think(0.0, me, [] as Array[Dictionary], level)
		assert_ne(wandering["move"], Vector2.ZERO, "%s: it wanders" % world_id)


func test_bots_keep_moving_in_the_open_arena() -> void:
	await _open(Worlds.CANYON)
	await _start_overtime()
	var bot: Fighter = _arena.bots()[0]
	var before: Vector3 = bot.position
	await wait_physics_frames(30)
	assert_gt(bot.position.distance_to(before), 0.05, "the bot moved")


func test_nothing_breaks_with_the_rule_off() -> void:
	for world_id: String in Worlds.built_ids():
		GameState.match_settings.overtime_removes_cover = false
		await _open(world_id)
		var walls: int = ArenaLayout.walls().size()
		await _start_overtime()
		assert_true(_arena.match_state.in_overtime, "%s: overtime" % world_id)
		assert_eq(ArenaLayout.walls().size(), walls, "%s: the walls stay" % world_id)
		assert_false(ArenaLayout.bushes().is_empty(), "%s: the bushes stay" % world_id)
		assert_eq(_bodies().size(), walls, "%s: the bodies stay" % world_id)
		_arena.queue_free()
		await wait_process_frames(2)


func test_the_cover_breaks_once() -> void:
	await _open(Worlds.CANYON)
	await _start_overtime()
	_arena.break_cover()
	assert_eq(_bodies().size(), 4)
	await wait_physics_frames(2)
	assert_eq(ArenaLayout.walls().size(), 4)


func test_a_victory_in_overtime_is_stored() -> void:
	await _open(Worlds.CANYON)
	await _start_overtime()
	_arena.bots()[0].knock_out()
	assert_eq(GameState.last_result["outcome"], Match.Result.VICTORY)
	assert_eq(GameState.last_result["place"], 1)


func test_a_draw_at_the_end_of_overtime_is_time_up_with_credits_and_no_trophies() -> void:
	await _open(Worlds.SKY_ISLANDS)
	var before: int = GameState.credits
	await _start_overtime()
	_arena.match_state.advance(GameState.match_settings.overtime_seconds)
	await wait_physics_frames(3)
	assert_eq(GameState.last_result["outcome"], Match.Result.TIME_UP)
	assert_eq(GameState.last_result["place"], 0)
	assert_eq(GameState.last_result["credits"], 20)
	assert_eq(GameState.last_result["reward"]["change"], 0)
	assert_eq(GameState.credits, before + 20)


func test_leaving_the_match_puts_the_full_layout_back() -> void:
	for world_id: String in Worlds.built_ids():
		await _open(world_id)
		var walls: Array[Rect2] = ArenaLayout.walls().duplicate()
		var bushes: Array[Rect2] = ArenaLayout.bushes().duplicate()
		await _start_overtime()
		assert_ne(ArenaLayout.walls(), walls, "%s: the cover is gone" % world_id)
		_arena.queue_free()
		await wait_process_frames(2)
		assert_eq(ArenaLayout.walls(), walls, "%s: the walls are back" % world_id)
		assert_eq(ArenaLayout.bushes(), bushes, "%s: the bushes are back" % world_id)
