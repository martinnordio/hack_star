extends GutTest
## Making, changing, deleting and wearing the skins of a created fighter through `Profile` (spec 17
## Step 5: S5, S6, S7, S13; D7, D9, D10): free skins, the worn skin at home, in Training and in a
## match, the saved file and two `GameState` objects on one file standing for two tabs. Headless,
## so the fighter is checked by its skin id and colours, not by a screenshot.

const GAME_STATE: GDScript = preload("res://scenes/autoload/game_state.gd")
const HOME: PackedScene = preload("res://scenes/home.tscn")
const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/profile_skins.json"
const START: int = 1_764_000_000
const STAGE: String = "Margin/Column/Body/FighterStage"

var _now: int = START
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
	GameState.entrance_played = true
	_now = START
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return ["en"]
	Profile.create_fighter("Zap", CreatedFighters.default_look("tank"))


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


func _skin(main: String = "39d353", head: int = 3) -> Dictionary:
	return {"main": main, "second": "ff5fa8", "head": head, "body": 4, "hands": 1, "legs": 2}


# A second game state on the same file: another browser tab opened now.
func _open_tab() -> Node:
	var tab: Node = autofree(GAME_STATE.new())
	tab.reset()
	tab.save_path = TEST_SAVE
	tab.clock = func() -> int: return _now
	tab.load_saved()
	return tab


func _stored() -> Dictionary:
	return SaveFiles.read(TEST_SAVE, _now)["progress"]


func _skin_ids(source: Array) -> Array:
	return source[0]["skins"].map(func(skin: Dictionary) -> String: return skin["id"])


func _show_home() -> Control:
	var screen: Control = autofree(HOME.instantiate())
	add_child(screen)
	await wait_process_frames(2)
	return screen


# What the player sees of the fighter: the registry row's name and look, the numbers of the save.
func _same_fighter() -> Array:
	return [
		GameState.created[0]["name"],
		GameState.created[0]["look"].duplicate(),
		GameState.trophies["custom"],
		GameState.power_levels["custom"],
		GameState.credits,
	]


func _open_match() -> MatchArena:
	GameState.match_settings.bot_count = 1
	GameState.match_settings.countdown_seconds = 0
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_opened = true
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.rng.seed = 3
	arena.read_player_input = false
	placeholder.add_child(arena)
	await wait_process_frames(2)
	return arena


func test_five_skins_are_made_and_a_sixth_is_refused() -> void:
	for index: int in CreatedSkins.MAX_SKINS:
		var result: Dictionary = Profile.add_skin("custom", _skin("39d353", index % 5))
		assert_true(result["ok"])
		assert_eq(result["id"], "s%d" % (index + 1))
	var sixth: Dictionary = Profile.add_skin("custom", _skin())
	assert_false(sixth["ok"])
	assert_eq(sixth["reason"], CreatedSkins.REASON_LIMIT)
	assert_eq(_skin_ids(GameState.created), ["s1", "s2", "s3", "s4", "s5"])
	assert_true(Fighters.has_skin("custom", "s5"))
	assert_false(Fighters.has_skin("custom", "s6"))
	assert_eq(_skin_ids(_stored()["created"]), ["s1", "s2", "s3", "s4", "s5"])


func test_a_skin_costs_nothing_and_asks_for_no_creator() -> void:
	GameState.credits = 123
	assert_false(GameState.has_hack(Hacks.CREATOR))
	assert_true(Profile.add_skin("custom", _skin())["ok"])
	assert_true(Profile.change_skin("custom", "s1", _skin("ff5fa8"))["ok"])
	assert_eq(GameState.credits, 123)
	assert_eq(_stored()["credits"], 123)
	GameState.credits = 0
	assert_true(Profile.add_skin("custom", _skin())["ok"], "free with no credits at all")
	assert_eq(GameState.credits, 0)


func test_a_new_skin_is_not_worn_until_it_is_chosen() -> void:
	Profile.add_skin("custom", _skin())
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)
	assert_true(GameState.owns_skin("custom", "s1"), "an own skin is owned")
	assert_true(GameState.select("custom", "s1"))
	assert_eq(GameState.selected_skins["custom"], "s1")
	assert_eq(_stored()["selected_skins"]["custom"], "s1")
	assert_false(GameState.select("custom", "s2"), "a skin that does not exist")


func test_the_home_screen_shows_the_chosen_skin() -> void:
	Profile.add_skin("custom", _skin("ff5fa8"))
	GameState.select("custom", "s1")
	GameState.selected_fighter = "custom"
	var screen: Control = await _show_home()
	var stage: FighterStage = screen.get_node(STAGE)
	assert_eq(stage.model.fighter_id, "custom")
	assert_eq(stage.model.skin_id, "s1")
	assert_eq(stage.model.main_color, Color("ff5fa8"))


func test_a_skin_that_is_changed_shows_its_new_colours() -> void:
	Profile.add_skin("custom", _skin("ff5fa8"))
	GameState.select("custom", "s1")
	GameState.selected_fighter = "custom"
	var before: Control = await _show_home()
	assert_eq((before.get_node(STAGE) as FighterStage).model.main_color, Color("ff5fa8"))
	assert_true(Profile.change_skin("custom", "s1", _skin("3a5bff"))["ok"])
	var after: Control = await _show_home()
	var model: FighterModel = (after.get_node(STAGE) as FighterStage).model
	assert_eq(model.skin_id, "s1", "the same skin id")
	assert_eq(model.main_color, Color("3a5bff"), "the new colour")
	assert_eq(GameState.selected_skins["custom"], "s1", "still worn")


func test_training_and_a_match_build_the_player_with_the_chosen_skin() -> void:
	Profile.add_skin("custom", _skin("ff5fa8"))
	GameState.select("custom", "s1")
	GameState.selected_fighter = "custom"
	var training: Node3D = ARENA_SCENE.instantiate()
	add_child_autofree(training)
	var trainee: Fighter = training.get_node("Fighter")
	assert_eq(trainee.model.fighter_id, "custom")
	assert_eq(trainee.model.skin_id, "s1")
	assert_eq(trainee.model.main_color, Color("ff5fa8"))
	assert_eq(trainee.type_id, "tank", "the fighter's own type")
	var arena: MatchArena = await _open_match()
	assert_eq(arena._player_skin, "s1")
	var player: Fighter = arena.get_node("Fighter")
	assert_eq(player.model.skin_id, "s1")
	assert_eq(player.model.main_color, Color("ff5fa8"))


func test_deleting_the_worn_skin_puts_the_default_look_back() -> void:
	Profile.add_skin("custom", _skin("ff5fa8"))
	Profile.add_skin("custom", _skin("3a5bff"))
	GameState.select("custom", "s2")
	GameState.selected_fighter = "custom"
	assert_true(Profile.delete_skin("custom", "s2")["ok"])
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)
	assert_eq(_stored()["selected_skins"]["custom"], Fighters.DEFAULT_SKIN)
	assert_eq(_skin_ids(GameState.created), ["s1"])
	var screen: Control = await _show_home()
	var stage: FighterStage = screen.get_node(STAGE)
	assert_eq(stage.model.skin_id, Fighters.DEFAULT_SKIN)
	assert_eq(stage.model.main_color, Color(CreatedFighters.default_look("tank")["main"]))


func test_deleting_another_skin_keeps_the_worn_one() -> void:
	Profile.add_skin("custom", _skin("ff5fa8"))
	Profile.add_skin("custom", _skin("3a5bff"))
	GameState.select("custom", "s2")
	assert_true(Profile.delete_skin("custom", "s1")["ok"])
	assert_eq(GameState.selected_skins["custom"], "s2")
	assert_eq(_skin_ids(GameState.created), ["s2"])
	assert_eq(_stored()["selected_skins"]["custom"], "s2")


func test_a_skin_changes_nothing_but_the_look() -> void:
	GameState.trophies["custom"] = 77
	GameState.power_levels["custom"] = 4
	GameState.credits = 321
	var before: Array = _same_fighter()
	Profile.add_skin("custom", _skin())
	assert_eq(_same_fighter(), before)
	Profile.change_skin("custom", "s1", _skin("ff5fa8", 4))
	assert_eq(_same_fighter(), before)
	GameState.select("custom", "s1")
	assert_eq(_same_fighter(), before)
	Profile.delete_skin("custom", "s1")
	assert_eq(_same_fighter(), before)
	assert_eq(GameState.created[0]["look"]["type"], "tank")
	assert_eq(Fighters.get_fighter("custom")["look"]["type"], "tank")


func test_a_refused_call_changes_and_emits_nothing() -> void:
	Profile.add_skin("custom", _skin())
	var before: Array[Dictionary] = GameState.created.duplicate(true)
	watch_signals(GameState)
	watch_signals(Profile)
	var bad: Dictionary = _skin()
	bad["main"] = "123456"
	assert_eq(Profile.add_skin("custom", bad)["reason"], CreatedSkins.REASON_LOOK)
	assert_eq(Profile.add_skin("custom-9", _skin())["reason"], CreatedSkins.REASON_UNKNOWN)
	assert_eq(Profile.change_skin("custom", "s4", _skin())["reason"], CreatedSkins.REASON_UNKNOWN)
	assert_eq(Profile.change_skin("custom", "s1", bad)["reason"], CreatedSkins.REASON_LOOK)
	assert_eq(Profile.delete_skin("custom", "s4")["reason"], CreatedSkins.REASON_UNKNOWN)
	assert_signal_not_emitted(GameState, "progress_changed")
	assert_signal_not_emitted(Profile, "created_changed")
	assert_eq(GameState.created, before)


func test_a_success_emits_both_signals_once_and_erases_the_pictures() -> void:
	GameState.pictures[FighterPictures.key("custom", Fighters.DEFAULT_SKIN)] = ImageTexture.new()
	GameState.pictures[FighterPictures.key("blaze", Fighters.DEFAULT_SKIN)] = ImageTexture.new()
	watch_signals(GameState)
	watch_signals(Profile)
	Profile.add_skin("custom", _skin())
	assert_signal_emit_count(GameState, "progress_changed", 1)
	assert_signal_emit_count(Profile, "created_changed", 1)
	assert_signal_emitted_with_parameters(Profile, "created_changed", ["custom"])
	assert_false(GameState.pictures.has(FighterPictures.key("custom", Fighters.DEFAULT_SKIN)))
	assert_true(GameState.pictures.has(FighterPictures.key("blaze", Fighters.DEFAULT_SKIN)))
	Profile.delete_skin("custom", "s1")
	assert_signal_emit_count(Profile, "created_changed", 2)
	GameState.pictures.clear()


func test_a_fresh_game_state_reads_back_the_skins_and_the_chosen_one() -> void:
	Profile.add_skin("custom", _skin("ff5fa8"))
	Profile.add_skin("custom", _skin("3a5bff"))
	GameState.select("custom", "s2")
	var fresh: Node = _open_tab()
	assert_eq(_skin_ids(fresh.created), ["s1", "s2"])
	assert_eq(fresh.created[0]["skins"][1]["look"]["main"], "3a5bff")
	assert_eq(fresh.selected_skins["custom"], "s2")
	assert_true(fresh.owns_skin("custom", "s2"))


func test_a_skin_made_in_another_tab_shows_after_sync() -> void:
	var other: Node = _open_tab()
	Profile.add_skin("custom", _skin("ff5fa8"))
	assert_true(other.sync_from_store())
	assert_eq(_skin_ids(other.created), ["s1"])
	assert_eq(other.created[0]["skins"][0]["look"]["main"], "ff5fa8")
	assert_true(other.owns_skin("custom", "s1"))
	other.save()
	assert_eq(_skin_ids(_stored()["created"]), ["s1"])


func test_an_unsynced_tab_does_not_undo_a_skin() -> void:
	var other: Node = _open_tab()
	Profile.add_skin("custom", _skin())
	other.save()
	assert_eq(_skin_ids(_stored()["created"]), ["s1"])
	assert_eq(_skin_ids(other.created), ["s1"])


func test_the_entry_with_the_higher_rev_wins_with_its_skins() -> void:
	var other: Node = _open_tab()
	for main: String in ["ff5fa8", "3a5bff"]:
		var result: Dictionary = CreatedSkins.try_add(other.created, "custom", _skin(main))
		other.created.assign(result["created"])
	other.save()
	# This tab made one skin (a lower rev) while the other made two: the other's list wins.
	var mine: Dictionary = CreatedSkins.try_add(GameState.created, "custom", _skin("39d353"))
	GameState.created.assign(mine["created"])
	GameState.save()
	assert_eq(_skin_ids(GameState.created), ["s1", "s2"])
	assert_eq(GameState.created[0]["rev"], 2)
	assert_eq(_skin_ids(_stored()["created"]), ["s1", "s2"])
	assert_eq(_stored()["created"][0]["skins"][0]["look"]["main"], "ff5fa8")
