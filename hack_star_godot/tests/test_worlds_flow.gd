extends GutTest
## The worlds feature end to end (spec 18, Step 20; S1, S8–S13): a match that crosses two 500-trophy
## steps pays 500 world coins and the result shows them, Pirate Cove is bought in three sizes on
## the worlds screen, Large is chosen, a match and Training are played in it (the layout, the start
## points, overtime breaking the cover), and after a reload the choice, the sizes and the coins are
## still there. Real clicks go through `UiInput`; the screens change as in the game.

const HOME: PackedScene = preload("res://scenes/home.tscn")
const TEST_SAVE: String = "user://test/worlds_flow.json"
const CONTROLS: String = "Margin/Column/Body/Controls"
const START: int = 1_800_000_000
const WORLD: String = Worlds.PIRATE_COVE

var _previous: Node
var _root_size: Vector2i
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	GameState.entrance_played = true
	GameState.clock = func() -> int: return START
	for fighter_id: String in GameState.trophies:
		GameState.trophies[fighter_id] = 0
	GameState.trophies["blaze"] = 995
	GameState.worlds.steps_paid = 0
	GameState.worlds.coins = 0
	GameState.match_settings.bot_count = 1
	GameState.match_settings.countdown_seconds = 0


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
	ArenaLayout.use(Worlds.CANYON)


# Clicks the control at `path` of the current screen and waits for the screen change.
func _click(path: String) -> Node:
	UiInput.click(get_tree().root, _current().get_node(path))
	await wait_process_frames(3)
	return _current()


# The shown screen; the first one sits under the placeholder of `UiInput.open`.
func _current() -> Node:
	var scene: Node = get_tree().current_scene
	return scene if not scene.scene_file_path.is_empty() else scene.get_child(0)


# Presses a size button of the worlds screen (the screen keeps its state; no scroll is needed).
func _press(screen: Node, world_id: String, size_id: String) -> void:
	var card: WorldCard = screen.get_node(
		"Margin/Column/Scroll/Content/Grid/" + world_id.to_pascal_case()
	)
	card.size_button(size_id).pressed.emit()
	await wait_process_frames(2)


func _assert_in_pirate_cove_large(arena: Arena, where: String) -> void:
	assert_eq(ArenaLayout.world(), WORLD, where + ": world")
	assert_eq(ArenaLayout.size_id(), WorldSizes.LARGE, where + ": size")
	assert_eq(ArenaLayout.size(), WorldSizes.size_of(WorldSizes.LARGE), where + ": ground")
	assert_true(arena.has_node("World"), where + ": built by the world builder")
	assert_false(arena.has_node("Canyon"), where + ": not the canyon")
	var layout: Array[Rect2] = ArenaLayout.walls()
	assert_eq(
		arena.get_node("Walls").get_child_count(), layout.size(), where + ": one body per wall"
	)


func test_from_a_won_match_over_buying_pirate_cove_to_playing_it_large() -> void:
	var opened: Dictionary = await UiInput.open(self, HOME)
	_previous = opened["previous"]
	_root_size = opened["root_size"]
	var tree: SceneTree = get_tree()

	# The match that crosses 1000 trophies pays both steps at once.
	var arena: MatchArena = await _click(CONTROLS + "/PlayButton")
	assert_eq(arena.scene_file_path, Screens.MATCH)
	assert_eq(ArenaLayout.world(), Worlds.CANYON, "the first time it is the canyon")
	arena.bots()[0].knock_out()
	await wait_seconds(MatchArena.END_WAIT_SECONDS + 0.3)
	var result: Node = tree.current_scene
	assert_eq(result.scene_file_path, Screens.RESULT)
	var chip: IconChip = result.get_node("Margin/Column/WorldCoinsChip")
	assert_true(chip.is_visible_in_tree(), "the result shows the world coins")
	assert_eq(chip.text, "+500 world coins")
	assert_eq(GameState.worlds.coins, 500)
	assert_eq(GameState.worlds.steps_paid, 2, "the steps 500 and 1000 are paid")

	var home: Node = await _click("Margin/Column/Body/Controls/HomeButton")
	assert_eq(home.scene_file_path, Screens.HOME)
	assert_eq(home.get_node("Margin/Column/TopBar/WorldCoinsChip").text, "500")
	assert_eq(home.get_node("%WorldButton").text, "Canyon · Small")

	# Buying: Small for 500, then Medium and Large for 250 each.
	var screen: Node = await _click("Margin/Column/TopBar/WorldButton")
	assert_eq(screen.scene_file_path, Screens.WORLDS)
	await _press(screen, WORLD, WorldSizes.SMALL)
	assert_eq(GameState.worlds.coins, 0, "Pirate Cove Small costs 500")
	assert_true(GameState.worlds.is_unlocked(WORLD, WorldSizes.SMALL))
	await _press(screen, WORLD, WorldSizes.MEDIUM)
	assert_false(GameState.worlds.is_unlocked(WORLD, WorldSizes.MEDIUM), "nothing to pay with")
	assert_eq(GameState.worlds.coins, 0)
	assert_eq(screen.get_node("Margin/Column/MessageLabel").text, "Need 250 more world coins")
	var code: Dictionary = WorldCoinCodes.CODES[0]
	var redeemed: Dictionary = await GameState.redeem_code(code["code"])
	assert_eq(redeemed["coins"], 500)
	await _press(screen, WORLD, WorldSizes.MEDIUM)
	await _press(screen, WORLD, WorldSizes.LARGE)
	assert_true(GameState.worlds.is_unlocked(WORLD, WorldSizes.LARGE))
	assert_eq(GameState.worlds.coins, 0, "Medium and Large cost 250 each")
	assert_eq(GameState.world, Worlds.CANYON, "buying does not choose")

	# Choosing Large goes home and names the world.
	await _press(screen, WORLD, WorldSizes.LARGE)
	home = _current()
	assert_eq(home.scene_file_path, Screens.HOME, "choosing goes home")
	assert_eq(GameState.world, WORLD)
	assert_eq(GameState.world_size, WorldSizes.LARGE)
	assert_eq(home.get_node("%WorldButton").text, "Pirate Cove · Large")

	# A match in it: the layout, the start points, then overtime breaks the cover.
	arena = await _click(CONTROLS + "/PlayButton")
	assert_eq(arena.scene_file_path, Screens.MATCH)
	_assert_in_pirate_cove_large(arena, "match")
	var start: Vector2 = ArenaLayout.team_starts(1)[0]
	assert_eq(Vector2(arena.fighters[0].position.x, arena.fighters[0].position.z), start)
	var bot_at: Vector3 = arena.bots()[0].position
	var bot_start: Vector2 = ArenaLayout.starts()[1]
	assert_lt(Vector2(bot_at.x, bot_at.z).distance_to(bot_start), 2.0, "the bot began at its start")
	var cover: int = ArenaLayout.walls().size()
	arena.match_state.advance(GameState.match_settings.match_seconds + 0.5)
	await wait_physics_frames(2)
	assert_true(arena.match_state.cover_gone(), "overtime")
	assert_lt(ArenaLayout.walls().size(), cover, "the cover is gone")
	assert_true(ArenaLayout.bushes().is_empty())
	arena.bots()[0].knock_out()
	await wait_seconds(MatchArena.END_WAIT_SECONDS + 0.3)
	result = tree.current_scene
	assert_eq(result.scene_file_path, Screens.RESULT)
	assert_false(result.get_node("Margin/Column/WorldCoinsChip").visible, "a step pays once")
	assert_eq(ArenaLayout.world(), WORLD, "the layout is the choice again, with its cover")
	assert_eq(ArenaLayout.size_id(), WorldSizes.LARGE)
	assert_eq(ArenaLayout.walls().size(), cover)

	GameState.reset()
	GameState.load_saved()
	assert_eq(GameState.world, WORLD, "the choice is kept")
	assert_eq(GameState.world_size, WorldSizes.LARGE)
	assert_true(GameState.worlds.is_unlocked(WORLD, WorldSizes.LARGE))
	assert_true(GameState.worlds.is_unlocked(WORLD, WorldSizes.MEDIUM))
	assert_false(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	assert_eq(GameState.worlds.coins, 0, "the coins are kept")
	assert_eq(GameState.worlds.steps_paid, 2)
	assert_true(GameState.worlds.used_codes.has(code["code"]), "the used code is kept")


func test_training_is_played_in_the_bought_and_chosen_world() -> void:
	GameState.worlds.coins = 1000
	assert_true(GameState.worlds.buy(WORLD, WorldSizes.LARGE)["ok"], "the package for 1000")
	assert_eq(GameState.worlds.coins, 0)
	var opened: Dictionary = await UiInput.open(self, HOME)
	_previous = opened["previous"]
	_root_size = opened["root_size"]
	var screen: Node = await _click("Margin/Column/TopBar/WorldButton")
	await _press(screen, WORLD, WorldSizes.LARGE)
	assert_eq(_current().scene_file_path, Screens.HOME)

	var arena: Arena = await _click(CONTROLS + "/MoreRow/TrainingButton")
	assert_eq(arena.scene_file_path, Screens.ARENA)
	_assert_in_pirate_cove_large(arena, "training")
	var fighter: Fighter = arena.get_node("Fighter")
	assert_eq(Vector2(fighter.position.x, fighter.position.z), ArenaLayout.start())
	var dummies: Array[Node] = arena.get_node("Dummies").get_children()
	assert_eq(dummies.size(), ArenaLayout.dummies().size())
	for index: int in dummies.size():
		var at: Vector3 = (dummies[index] as Node3D).position
		assert_eq(Vector2(at.x, at.z), ArenaLayout.dummies()[index])
	var cover: int = ArenaLayout.walls().size()
	arena.break_cover()
	assert_lt(ArenaLayout.walls().size(), cover, "the cover breaks")

	Screens.go_home()
	await wait_process_frames(3)
	assert_eq(ArenaLayout.world(), WORLD, "leaving puts the choice's layout back")
	assert_eq(ArenaLayout.size_id(), WorldSizes.LARGE)
	assert_eq(ArenaLayout.walls().size(), cover, "with its cover")

	GameState.reset()
	GameState.load_saved()
	assert_eq(GameState.world, WORLD)
	assert_eq(GameState.world_size, WorldSizes.LARGE)
