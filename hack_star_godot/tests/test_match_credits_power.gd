extends GutTest
## Credits and power in matches (spec 09, S1, S6, S10, D3, D6, D7): the credits of a result are
## added and saved, the fighters play with the health and damage of their power level.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/match_credits_power.json"
const SEED: int = 7

var _previous: Node
var _root_size: Vector2i
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()


func after_each() -> void:
	var tree: SceneTree = get_tree()
	var shown: Node = tree.current_scene
	tree.current_scene = _previous
	tree.root.size = _root_size
	if is_instance_valid(shown) and shown != _previous:
		shown.queue_free()
	await wait_process_frames(1)
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _open_match(bot_count: int = 1) -> MatchArena:
	GameState.match_settings.bot_count = bot_count
	GameState.match_settings.countdown_seconds = 0
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.rng.seed = SEED
	placeholder.add_child(arena)
	# The plain shot for the player: the default fighter is a Spreader that fires a fan.
	_player(arena).set_type("")
	await wait_process_frames(2)
	return arena


func _player(arena: MatchArena) -> Fighter:
	return arena.get_node("Fighter")


func _saved_credits() -> int:
	var text: String = FileAccess.get_file_as_string(TEST_SAVE)
	return SaveData.from_json(text, int(GameState.clock.call()))["progress"]["credits"]


func test_a_victory_gives_100_credits_saved_and_stored_in_the_result() -> void:
	var arena: MatchArena = await _open_match()
	var before: int = GameState.credits
	arena.bots()[0].knock_out()
	assert_eq(GameState.credits, before + 100)
	assert_eq(_saved_credits(), before + 100, "saved at once")
	assert_eq(GameState.last_result["credits"], 100)


func test_a_defeat_gives_20_credits() -> void:
	var arena: MatchArena = await _open_match(3)
	var before: int = GameState.credits
	_player(arena).hit(int(_player(arena).max_health))
	assert_eq(GameState.last_result["outcome"], Match.Result.DEFEAT)
	assert_eq(GameState.credits, before + 20)
	assert_eq(_saved_credits(), before + 20)
	assert_eq(GameState.last_result["credits"], 20)


func test_a_time_up_gives_20_credits_once() -> void:
	GameState.match_settings.match_seconds = 1.0
	GameState.match_settings.overtime_seconds = 0.0
	await _open_match()
	var before: int = GameState.credits
	await wait_until(func() -> bool: return not GameState.last_result.is_empty(), 5.0)
	assert_eq(GameState.last_result["outcome"], Match.Result.TIME_UP)
	await wait_physics_frames(5)
	assert_eq(GameState.credits, before + 20, "added once")
	assert_eq(GameState.last_result["credits"], 20)


func test_the_credits_per_result_come_from_the_match_settings() -> void:
	GameState.match_settings.credits_per_win = 250
	var arena: MatchArena = await _open_match()
	var before: int = GameState.credits
	arena.bots()[0].knock_out()
	assert_eq(GameState.credits, before + 250)
	assert_eq(GameState.last_result["credits"], 250)


func test_with_unlimited_credits_the_saved_credits_still_grow() -> void:
	GameState.active_hacks = [Hacks.INFINITE_CREDITS]
	var arena: MatchArena = await _open_match()
	var before: int = GameState.credits
	arena.bots()[0].knock_out()
	assert_eq(GameState.credits, before + 100)


func test_the_player_plays_with_the_health_of_its_power_level() -> void:
	GameState.power_levels[GameState.selected_fighter] = 11
	var arena: MatchArena = await _open_match()
	var player: Fighter = _player(arena)
	assert_eq(player.max_health, 6400.0)
	assert_eq(player.health, 6400.0)
	assert_eq(player.damage, 960)


func test_a_player_at_power_1_keeps_3200_health_and_480_damage() -> void:
	GameState.power_levels[GameState.selected_fighter] = 1
	var arena: MatchArena = await _open_match()
	assert_eq(_player(arena).max_health, 3200.0)
	assert_eq(_player(arena).damage, 480)


func test_a_level_above_the_hack_limit_counts_as_the_limit() -> void:
	GameState.power_levels[GameState.selected_fighter] = 15
	var arena: MatchArena = await _open_match()
	assert_eq(_player(arena).max_health, 6400.0, "11 counts without the power-22 hack")


func test_the_players_shot_does_the_damage_of_its_power_level() -> void:
	GameState.power_levels[GameState.selected_fighter] = 11
	var arena: MatchArena = await _open_match()
	var bot: Fighter = arena.bots()[0]
	bot.position = Vector3(ArenaLayout.START.x + 3.0, 0.0, ArenaLayout.START.y)
	await wait_physics_frames(2)
	watch_signals(bot)
	assert_true(arena.fire(Vector2.RIGHT), "the player fires")
	await wait_until(func() -> bool: return bot.health < bot.max_health, 1.0)
	assert_signal_emitted_with_parameters(bot, "hurt", [960])


func test_bots_play_at_the_bot_power_with_its_health_and_damage() -> void:
	var arena: MatchArena = await _open_match(3)
	var basic: Dictionary = Economy.stats(MatchSettings.BOT_POWER)
	assert_eq(basic["health"], 4480, "a fighter without a type: power 5 is 4480 health")
	assert_eq(basic["damage"], 672, "and 672 damage")
	for bot: Fighter in arena.bots():
		var stats: Dictionary = Economy.stats(MatchSettings.BOT_POWER, bot.type_id)
		assert_eq(bot.max_health, float(stats["health"]), "%s health" % bot.name)
		assert_eq(bot.health, float(stats["health"]))
		assert_eq(bot.damage, stats["damage"], "%s damage" % bot.name)


func test_a_bots_shot_does_the_damage_of_its_power_level_and_type() -> void:
	var arena: MatchArena = await _open_match()
	var player: Fighter = _player(arena)
	var bot: Fighter = arena.bots()[0]
	var wanted: int = Economy.stats(MatchSettings.BOT_POWER, bot.type_id)["damage"]
	# One plain shot, so a single hit shows the damage.
	bot.set_type("")
	bot.position = Vector3(ArenaLayout.START.x, 0.0, ArenaLayout.START.y - 4.0)
	await wait_physics_frames(2)
	watch_signals(player)
	assert_true(arena.fire_from(bot, Vector2.DOWN, 0.0), "the bot fires")
	await wait_until(func() -> bool: return player.health < player.max_health, 1.0)
	assert_signal_emitted_with_parameters(player, "hurt", [wanted])


func test_the_bot_power_is_a_setting() -> void:
	GameState.match_settings.bot_power = 11
	var arena: MatchArena = await _open_match()
	var stats: Dictionary = Economy.stats(11, arena.bots()[0].type_id)
	assert_eq(arena.bots()[0].max_health, float(stats["health"]))
	assert_eq(arena.bots()[0].damage, stats["damage"])
	assert_eq(Economy.stats(11)["health"], 6400, "a fighter without a type: 6400 at power 11")
