extends GutTest
## Bots charge and use Supers in a match (spec 12, D11, D12).

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
## A bot 5 m north of the player's start shoots south (+z).
const BOT_AT: Vector2 = Vector2(0.0, -5.0)

var _previous: Node
var _root_size: Vector2i


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	var tree: SceneTree = get_tree()
	var shown: Node = tree.current_scene
	tree.current_scene = _previous
	tree.root.size = _root_size
	if is_instance_valid(shown) and shown != _previous:
		shown.queue_free()
	await wait_process_frames(1)
	GameState.reset()


## Opens a match as the current scene; during the countdown the bots stand still.
func _open(countdown: int = 3, level: String = MatchSettings.BOT_LEVEL) -> MatchArena:
	GameState.match_settings.bot_count = 1
	GameState.match_settings.bot_level = level
	GameState.match_settings.countdown_seconds = countdown
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.read_player_input = false
	arena.rng.seed = 7
	placeholder.add_child(arena)
	await wait_process_frames(2)
	var bot: Fighter = arena.bots()[0]
	# A plain shot (one hit each): the bot's type comes from the pool by chance.
	bot.set_type("")
	var at: Vector2 = ArenaLayout.START + BOT_AT
	bot.position = Vector3(at.x, 0.0, at.y)
	await wait_physics_frames(2)
	return arena


func _shots(arena: MatchArena) -> Array[Shot]:
	var shots: Array[Shot] = []
	for node: Node in arena.get_node("Shots").get_children():
		shots.append(node as Shot)
	return shots


func _supers_used(arena: MatchArena, bot: Fighter, count: int) -> void:
	for number: int in count:
		bot.meter.charge = 1.0
		assert_true(arena.use_super(bot, Vector2.DOWN), "Super %d" % (number + 1))


func test_a_bot_charges_with_its_hits_on_the_player() -> void:
	var arena: MatchArena = await _open()
	var bot: Fighter = arena.bots()[0]
	for hit: int in 4:
		var before: float = bot.meter.charge
		assert_true(arena.fire_from(bot, Vector2.DOWN, 0.0), "the bot fires")
		await wait_until(func() -> bool: return bot.meter.charge > before, 2.0)
	assert_almost_eq(bot.meter.charge, 0.8, 0.001, "four hits")
	var player: Fighter = arena.get_node("Fighter")
	assert_lt(player.health, player.max_health, "the player was hit")
	assert_eq(player.meter.charge, 0.0, "the player is not charged by being hit")
	assert_false(bot.meter.is_full())
	assert_false(arena.use_super(bot, Vector2.DOWN), "refused below 5 hits")


func test_a_bot_with_a_full_meter_fires_five_super_shots_and_empties_it() -> void:
	var arena: MatchArena = await _open(0)
	var bot: Fighter = arena.bots()[0]
	bot.meter.charge = 1.0
	var supers: Array[Shot] = []
	arena.get_node("Shots").child_entered_tree.connect(
		func(shot: Node) -> void:
			if (shot as Shot).through_walls:
				supers.append(shot as Shot)
	)
	await wait_until(func() -> bool: return not supers.is_empty(), 3.0)
	assert_eq(supers.size(), 5, "a blast of five")
	assert_eq(bot.meter.charge, 0.0, "the meter is empty")
	for shot: Shot in supers:
		assert_eq(shot.damage, roundi(bot.damage * GameState.match_settings.super_damage))


func test_a_bot_does_not_use_the_super_before_it_is_full() -> void:
	var arena: MatchArena = await _open(0)
	var bot: Fighter = arena.bots()[0]
	bot.meter.charge = 0.8
	# A lucky shot of the bot (its brain depends on the seeded pool) must not fill the meter.
	bot.meter.gain = 0.0
	var fired: Array[bool] = []
	arena.get_node("Shots").child_entered_tree.connect(
		func(shot: Node) -> void: fired.append((shot as Shot).through_walls)
	)
	await wait_until(func() -> bool: return not fired.is_empty(), 5.0)
	await wait_seconds(1.0)
	assert_false(fired.is_empty(), "the bot shoots")
	assert_false(true in fired, "only normal shots")


func test_medium_and_hard_bots_hypercharge_after_two_supers_easy_never() -> void:
	for level: String in ["medium", "hard"]:
		var arena: MatchArena = await _open(3, level)
		var bot: Fighter = arena.bots()[0]
		assert_true(bot.meter.can_hyper, "%s can hypercharge" % level)
		_supers_used(arena, bot, 2)
		assert_false(bot.meter.is_hyper(), "two ordinary Supers")
		assert_true(bot.meter.hyper_ready(), "the next one is a Hypercharge")
		_supers_used(arena, bot, 1)
		assert_true(bot.meter.is_hyper(), "%s: the third is a Hypercharge" % level)
		await after_each()
	var easy: MatchArena = await _open(3, "easy")
	var bot: Fighter = easy.bots()[0]
	assert_false(bot.meter.can_hyper, "easy cannot")
	_supers_used(easy, bot, 4)
	assert_false(bot.meter.is_hyper(), "never on easy")
	assert_false(bot.meter.hyper_ready())


func test_the_players_hack_never_reaches_the_bots() -> void:
	GameState.active_hacks = [Hacks.HYPERCHARGE] as Array[String]
	var arena: MatchArena = await _open()
	var player: Fighter = arena.get_node("Fighter")
	assert_eq(player.meter.gain, 3.0, "the player charges 3 times faster")
	assert_true(player.meter.always_hyper)
	var bot: Fighter = arena.bots()[0]
	assert_eq(bot.meter.gain, 1.0, "the bot's gain stays 1")
	assert_false(bot.meter.always_hyper, "the bot's Supers are ordinary")
	bot.meter.register_hit()
	assert_almost_eq(bot.meter.charge, 0.2, 0.001, "one hit is a fifth")


func test_the_super_bar_shows_over_a_bot() -> void:
	var arena: MatchArena = await _open()
	var bot: Fighter = arena.bots()[0]
	var bar: HealthBar = bot.super_bar()
	assert_not_null(bar, "a bot has a Super bar")
	assert_eq(bar.get_parent(), bot)
	assert_true(bar.visible)
	bot.meter.charge = 1.0
	await wait_process_frames(2)
	assert_eq(bar.fixed_color, SuperMeter.GOLD, "gold when full")
