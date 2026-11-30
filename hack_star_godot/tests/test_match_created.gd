extends GutTest
## A created fighter in Training and in a match (spec 15 Step 11, D13; S12, S29): the player's
## fighter is the created one with its type's numbers, the bots never are created fighters, and
## the trophies and credits of a won match go to its id. Headless, so the model is checked by its
## fighter id and look, not by a screenshot.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/match_created.json"
const SEED: int = 11

var _player_save_path: String = ""
var _previous: Node
var _opened: bool = false
var _root_size: Vector2i


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_each() -> void:
	var tree: SceneTree = get_tree()
	var shown: Node = tree.current_scene
	if _opened:
		tree.current_scene = _previous
		tree.root.size = _root_size
		if is_instance_valid(shown) and shown != _previous:
			shown.queue_free()
		_opened = false
	await wait_process_frames(1)


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


# Creates a fighter of `type`, makes it the chosen one and returns its id.
func _chosen_created(type: String) -> String:
	var result: Dictionary = Profile.create_fighter("Zap", CreatedFighters.default_look(type))
	assert_true(result["ok"])
	assert_true(GameState.select(result["id"], Fighters.DEFAULT_SKIN))
	return result["id"]


func _open_match(bot_count: int, countdown: int) -> MatchArena:
	GameState.match_settings.bot_count = bot_count
	GameState.match_settings.countdown_seconds = countdown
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
	arena.read_player_input = countdown > 0
	placeholder.add_child(arena)
	await wait_process_frames(2)
	return arena


func test_training_starts_with_the_created_fighter_and_its_type() -> void:
	var id: String = _chosen_created("tank")
	var arena: Node3D = ARENA_SCENE.instantiate()
	add_child_autofree(arena)
	var fighter: Fighter = arena.get_node("Fighter")
	assert_eq(fighter.model.fighter_id, id)
	assert_eq(fighter.type_id, "tank", "the row's type, not Basic")
	assert_eq(fighter.model.skin_id, Fighters.DEFAULT_SKIN)


func test_a_match_starts_with_the_created_fighter_and_its_type() -> void:
	var id: String = _chosen_created("sharpshooter")
	var arena: MatchArena = await _open_match(3, 0)
	var player: Fighter = arena.get_node("Fighter")
	assert_eq(player.model.fighter_id, id)
	assert_eq(player.type_id, "sharpshooter")
	assert_eq(
		FighterTypes.numbers(player.type_id)["super_reach"],
		FighterTypes.numbers("sharpshooter")["super_reach"],
		"the Super is the type's"
	)
	assert_true(arena.fire(Vector2.RIGHT), "it fires its type's attack")


func test_the_player_is_the_power_level_of_the_created_fighter() -> void:
	var id: String = _chosen_created("thrower")
	GameState.power_levels[id] = 5
	var arena: MatchArena = await _open_match(1, 0)
	var player: Fighter = arena.get_node("Fighter")
	var expected: Dictionary = Economy.stats(GameState.power_of(id), "thrower")
	assert_eq(player.max_health, float(expected["health"]))
	assert_eq(player.damage, int(expected["damage"]))


func test_no_bot_is_a_created_fighter() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	var chosen: String = _chosen_created("spreader")
	for n: int in range(2, 6):
		Profile.create_fighter("F%d" % n, CreatedFighters.default_look())
	var arena: MatchArena = await _open_match(MatchSettings.MAX_BOTS, 0)
	assert_eq(arena.bots().size(), MatchSettings.MAX_BOTS)
	for bot: Fighter in arena.bots():
		var bot_id: String = bot.model.fighter_id
		assert_false(CreatedFighters.is_created_id(bot_id), "%s is a catalogue fighter" % bot_id)
		assert_true(bot_id in Fighters.ids())
	assert_eq((arena.get_node("Fighter") as Fighter).model.fighter_id, chosen)


func test_trophies_and_credits_of_a_won_match_go_to_the_created_fighter() -> void:
	var id: String = _chosen_created("thrower")
	var credits: int = GameState.credits
	var trophies: int = GameState.trophies[id]
	var arena: MatchArena = await _open_match(1, 0)
	var bot: Fighter = arena.bots()[0]
	bot.hit(int(bot.health))
	assert_eq(GameState.last_result["outcome"], Match.Result.VICTORY)
	assert_eq(GameState.last_result["fighter"], id)
	assert_eq(GameState.last_result["skin"], Fighters.DEFAULT_SKIN)
	assert_eq(GameState.trophies[id], trophies + MatchSettings.TROPHIES_PER_WIN)
	assert_gt(GameState.credits, credits, "the credits of the win")


func test_an_extra_that_waits_for_creator_is_not_played() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	Profile.create_fighter("One", CreatedFighters.default_look())
	var extra: String = _chosen_created("tank")
	assert_eq(extra, "custom-2")
	var later: int = int(GameState.clock.call()) + Hacks.TIMED_SECONDS + 1
	GameState.clock = func() -> int: return later
	GameState.expire_hacks()
	assert_ne(GameState.selected_fighter, extra)
	var arena: MatchArena = await _open_match(1, 0)
	assert_ne((arena.get_node("Fighter") as Fighter).model.fighter_id, extra)
