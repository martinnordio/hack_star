extends GutTest
## Leaving a match before it ends changes nothing (spec 17 Step 8, S16): no reward, the save file is
## the same text, and a new start is at home with no match to resume.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/match_unfinished.json"
const START: int = 1_764_000_000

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
	GameState.clock = func() -> int: return START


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


func _open_match() -> MatchArena:
	GameState.match_settings.bot_count = 2
	GameState.match_settings.countdown_seconds = 0
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: MatchArena = MATCH_SCENE.instantiate()
	placeholder.add_child(arena)
	await wait_process_frames(2)
	return arena


func test_leaving_a_match_early_leaves_the_save_file_as_it_was() -> void:
	GameState.earn_credits(50)
	var before: String = FileAccess.get_file_as_string(TEST_SAVE)
	assert_false(before.is_empty(), "there is a save to compare")
	var credits: int = GameState.credits
	var trophies: Dictionary = GameState.trophies.duplicate()
	var arena: MatchArena = await _open_match()
	await wait_seconds(0.3)
	(arena.get_node("Hud/BackButton") as Button).pressed.emit()
	await wait_process_frames(2)
	assert_eq(FileAccess.get_file_as_string(TEST_SAVE), before, "the same text")
	assert_eq(GameState.credits, credits)
	assert_eq_deep(GameState.trophies, trophies)
	assert_true(GameState.last_result.is_empty(), "no result")


func test_a_new_start_is_at_home_with_no_match_resumed() -> void:
	GameState.earn_credits(50)
	var arena: MatchArena = await _open_match()
	(arena.get_node("Hud/BackButton") as Button).pressed.emit()
	await wait_process_frames(2)
	assert_eq(get_tree().current_scene.scene_file_path, Screens.HOME, "home after Back")
	GameState.reset()
	GameState.load_saved()
	assert_true(GameState.last_result.is_empty(), "no result to resume")
	assert_eq(GameState.credits, SampleProgress.CREDITS + 50)
	assert_eq(GameState.trophies["blaze"], SampleProgress.TROPHIES["blaze"])
	assert_eq(GameState.viewed_fighter, GameState.selected_fighter)
