extends GutTest
## The skins of a created fighter (spec 17 Step 4: S5, S6, S7, S12, S13; D7–D10): the pure rules of
## `CreatedSkins`, the catalogue row, the union of tabs, the saved progress and an old save with no
## skins.

const TEST_SAVE: String = "user://test/created_skins.json"
const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")
const START: int = 1_764_000_000

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.reset()
	Fighters.use_created([] as Array[Dictionary])


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Fighters.use_created([] as Array[Dictionary])


func _skin_look(overrides: Dictionary = {}) -> Dictionary:
	var look: Dictionary = {
		"main": "39d353", "second": "ff5fa8", "head": 3, "body": 4, "hands": 1, "legs": 2
	}
	look.merge(overrides, true)
	return look


func _fighter(rev: int = 0, skins: Variant = []) -> Dictionary:
	return {
		"id": "custom",
		"name": "Zap",
		"look": CreatedFighters.default_look("tank"),
		"skins": skins,
		"rev": rev,
	}


func _created(rev: int = 0, skins: Array = []) -> Array[Dictionary]:
	return [_fighter(rev, skins)] as Array[Dictionary]


func _with_skins(count: int) -> Array[Dictionary]:
	var created: Array[Dictionary] = _created()
	for index: int in count:
		created = CreatedSkins.try_add(created, "custom", _skin_look({"head": index}))["created"]
	return created


func _round_trip(progress: Dictionary) -> Dictionary:
	var json: JSON = JSON.new()
	assert_eq(json.parse(JSON.stringify(progress)), OK)
	return SaveData.read_progress(json.data)


func test_the_lowest_free_id_is_used_and_a_deleted_id_is_free_again() -> void:
	var created: Array[Dictionary] = _with_skins(3)
	assert_eq(
		created[0]["skins"].map(func(skin: Dictionary) -> String: return skin["id"]),
		["s1", "s2", "s3"]
	)
	var deleted: Dictionary = CreatedSkins.try_delete(created, "custom", "s2")
	assert_true(deleted["ok"])
	assert_eq(CreatedSkins.next_id(deleted["created"][0]["skins"]), "s2")
	var added: Dictionary = CreatedSkins.try_add(deleted["created"], "custom", _skin_look())
	assert_eq(added["id"], "s2")
	assert_eq(added["created"][0]["skins"].size(), 3)


func test_a_sixth_skin_a_bad_look_and_an_unknown_fighter_are_refused() -> void:
	var full: Array[Dictionary] = _with_skins(CreatedSkins.MAX_SKINS)
	var sixth: Dictionary = CreatedSkins.try_add(full, "custom", _skin_look())
	assert_false(sixth["ok"])
	assert_eq(sixth["reason"], CreatedSkins.REASON_LIMIT)
	assert_eq(sixth["created"], full)
	for bad: Dictionary in [
		_skin_look({"main": "123456"}),
		_skin_look({"head": 5}),
		_skin_look({"hands": 3}),
		_skin_look({"legs": -1}),
	]:
		var refused: Dictionary = CreatedSkins.try_add(_created(), "custom", bad)
		assert_eq(refused["reason"], CreatedSkins.REASON_LOOK, str(bad))
		assert_eq(refused["created"], _created())
	var unknown: Dictionary = CreatedSkins.try_add(_created(), "custom-2", _skin_look())
	assert_eq(unknown["reason"], CreatedSkins.REASON_UNKNOWN)
	assert_eq(
		CreatedSkins.try_change(_created(), "custom-2", "s1", _skin_look())["reason"], "unknown"
	)
	assert_eq(
		CreatedSkins.try_change(_with_skins(1), "custom", "s2", _skin_look())["reason"], "unknown"
	)
	assert_eq(CreatedSkins.try_delete(_with_skins(1), "custom", "s4")["reason"], "unknown")
	assert_eq(CreatedSkins.try_delete(_created(), "nobody", "s1")["reason"], "unknown")


func test_every_change_raises_rev_by_one_and_changes_nothing_else() -> void:
	var start: Array[Dictionary] = _created(4)
	var added: Dictionary = CreatedSkins.try_add(start, "custom", _skin_look())
	assert_eq(added["created"][0]["rev"], 5)
	var changed: Dictionary = CreatedSkins.try_change(
		added["created"], "custom", "s1", _skin_look({"main": "e8322b"})
	)
	assert_eq(changed["created"][0]["rev"], 6)
	var deleted: Dictionary = CreatedSkins.try_delete(changed["created"], "custom", "s1")
	assert_eq(deleted["created"][0]["rev"], 7)
	for result: Dictionary in [added, changed, deleted]:
		assert_eq(result["created"][0]["name"], "Zap")
		assert_eq(result["created"][0]["look"], start[0]["look"])
		assert_eq(result["created"][0]["id"], "custom")
	assert_eq(start, _created(4), "the list given is not changed")


func test_a_skin_changed_keeps_its_id_and_the_other_skins() -> void:
	var created: Array[Dictionary] = _with_skins(3)
	var changed: Dictionary = CreatedSkins.try_change(
		created, "custom", "s2", _skin_look({"main": "e8322b", "legs": 0})
	)
	assert_true(changed["ok"])
	assert_eq(changed["id"], "s2")
	var skins: Array = changed["created"][0]["skins"]
	assert_eq(skins.size(), 3)
	assert_eq(skins[0], created[0]["skins"][0])
	assert_eq(skins[2], created[0]["skins"][2])
	assert_eq(skins[1]["id"], "s2")
	assert_eq(skins[1]["look"]["main"], "e8322b")
	assert_eq(skins[1]["look"]["legs"], 0)


func test_a_skin_has_no_type_and_look_of_adds_the_fighters_type() -> void:
	var created: Array[Dictionary] = (
		CreatedSkins.try_add(_created(), "custom", _skin_look())["created"]
	)
	assert_false(created[0]["skins"][0]["look"].has("type"))
	var worn: Dictionary = CreatedSkins.look_of(created[0], "s1")
	assert_eq(worn["type"], "tank")
	assert_eq(worn["head"], 3)
	assert_eq(worn["body"], 4)
	assert_eq(worn["hands"], 1)
	assert_eq(worn["legs"], 2)
	assert_eq(worn["main"], "39d353")
	assert_eq(CreatedSkins.look_of(created[0], "default"), created[0]["look"])
	assert_eq(CreatedSkins.look_of(created[0], "s5"), created[0]["look"])
	assert_true(CreatedFighters.valid_look(worn))


func test_a_type_in_a_look_given_to_a_skin_is_not_kept() -> void:
	var look: Dictionary = _skin_look({"type": "speedy"})
	var created: Array[Dictionary] = CreatedSkins.try_add(_created(), "custom", look)["created"]
	assert_false(created[0]["skins"][0]["look"].has("type"))
	assert_eq(CreatedSkins.look_of(created[0], "s1")["type"], "tank")


func test_read_leaves_out_a_bad_id_a_duplicate_a_sixth_and_a_bad_look() -> void:
	var good: Array = [{"id": "s1", "look": _skin_look()}]
	var saved: Array = [
		{"id": "s1", "look": _skin_look()},
		{"id": "s1", "look": _skin_look({"head": 0})},
		{"id": "s9", "look": _skin_look()},
		{"id": "x", "look": _skin_look()},
		{"id": 4, "look": _skin_look()},
		{"id": "s2", "look": _skin_look({"head": 7})},
		{"id": "s3"},
		"nonsense",
		{"id": "s4", "look": _skin_look({"head": 1})},
	]
	var read: Array[Dictionary] = CreatedSkins.read(saved)
	assert_eq(read.size(), 2)
	assert_eq(read[0], good[0])
	assert_eq(read[1]["id"], "s4")
	var six: Array = []
	for number: int in range(1, 7):
		six.append({"id": "s%d" % number, "look": _skin_look()})
	assert_eq(CreatedSkins.read(six).size(), 5)
	assert_eq(CreatedSkins.read("nonsense").size(), 0)


func test_the_catalogue_row_has_the_skins() -> void:
	var created: Array[Dictionary] = _with_skins(2)
	Fighters.use_created(created)
	assert_true(Fighters.has_skin("custom", "s1"))
	assert_true(Fighters.has_skin("custom", "s2"))
	assert_false(Fighters.has_skin("custom", "s3"))
	assert_true(Fighters.has_skin("custom", "default"))
	var skin: Dictionary = Fighters.get_skin("custom", "s2")
	assert_eq(skin["look"]["type"], "tank")
	assert_eq(skin["look"]["head"], 1)
	assert_eq(skin["rarity"], "")
	assert_eq(Fighters.get_fighter("custom")["skins"].size(), 3)


func test_the_merge_takes_the_higher_rev_with_its_skins() -> void:
	var older: Array[Dictionary] = _created(1)
	var newer: Array[Dictionary] = (
		CreatedSkins.try_add(_created(1), "custom", _skin_look())["created"]
	)
	assert_eq(CreatedFighters.merge(older, newer)[0]["skins"].size(), 1)
	assert_eq(CreatedFighters.merge(newer, older)[0]["skins"].size(), 1)
	var deleted: Dictionary = CreatedSkins.try_delete(newer, "custom", "s1")
	assert_eq(CreatedFighters.merge(newer, deleted["created"])[0]["skins"].size(), 0)


func test_the_skins_survive_json_and_an_entry_without_skins_has_none() -> void:
	var created: Array[Dictionary] = _with_skins(2)
	var read: Dictionary = _round_trip({"created": created})
	assert_eq(read["created"][0]["skins"], created[0]["skins"])
	assert_eq(read["created"][0]["rev"], created[0]["rev"])
	var old: Dictionary = _fighter()
	old.erase("skins")
	assert_eq(_round_trip({"created": [old]})["created"][0]["skins"], [])
	assert_eq(_round_trip({"created": [_fighter(0, "nonsense")]})["created"][0]["skins"], [])


func test_an_old_save_with_a_created_fighter_loads_as_before() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.clock = func() -> int: return START
	var old: Dictionary = _fighter(2)
	old.erase("skins")
	old["look"].erase("hands")
	old["look"].erase("legs")
	var progress: Dictionary = Progress.starting()
	progress["created"] = [old]
	progress["selected_skins"] = {"custom": "default"}
	SaveFiles.write(TEST_SAVE, progress)
	GameState.reset()
	GameState.clock = func() -> int: return START
	GameState.load_saved()
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.created[0]["skins"], [])
	assert_eq(GameState.created[0]["rev"], 2)
	assert_eq(GameState.created[0]["look"]["hands"], 0)
	assert_eq(GameState.selected_skins["custom"], "default")


func test_own_skins_are_always_owned_and_other_ids_are_not() -> void:
	Fighters.use_created(_with_skins(1))
	var none: Array[String] = []
	assert_true(Hacks.is_skin_unlocked("custom", "s1", none, none))
	assert_false(Hacks.is_skin_unlocked("custom", "s2", none, none))
	assert_false(Hacks.is_skin_unlocked("blaze", "s1", none, none))
	assert_true(GameState.owns_skin("custom", "s1"))
	assert_eq(GameState.buy_skin("custom", "s1")["reason"], GameState.REASON_OWNED)
	assert_eq(GameState.owned_skins.size(), 0)


func test_the_saved_progress_keeps_an_own_skin_and_drops_an_unknown_one() -> void:
	var created: Array[Dictionary] = _with_skins(2)
	var kept: Dictionary = _round_trip({"created": created, "selected_skins": {"custom": "s2"}})
	assert_eq(kept["selected_skins"]["custom"], "s2")
	assert_eq(kept["owned_skins"].size(), 0, "an own skin is never in the bought list")
	var unknown: Dictionary = _round_trip({"created": created, "selected_skins": {"custom": "s4"}})
	assert_false(unknown["selected_skins"].has("custom"))
	var without: Dictionary = _round_trip({"selected_skins": {"custom": "s1"}})
	assert_false(without["selected_skins"].has("custom"))


func test_the_chosen_skin_and_the_skins_are_kept_after_a_reload() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.clock = func() -> int: return START
	GameState.created = _with_skins(2)
	Fighters.use_created(GameState.created)
	GameState.trophies["custom"] = 0
	GameState.power_levels["custom"] = 1
	assert_true(GameState.select("custom", "s2"))
	GameState.reset()
	GameState.clock = func() -> int: return START
	GameState.load_saved()
	assert_eq(GameState.created[0]["skins"].size(), 2)
	assert_eq(GameState.selected_skins["custom"], "s2")
	assert_true(Fighters.has_skin("custom", "s2"))


func test_a_skin_id_gives_the_skins_look_and_the_old_rules_still_hold() -> void:
	Fighters.use_created(_with_skins(2))
	var skin: Dictionary = CreatedModel.look_for("custom", "s2")
	assert_eq(skin["type"], "tank")
	assert_eq(skin["head"], 1)
	assert_eq(CreatedModel.look_for("custom", "default"), CreatedFighters.default_look("tank"))
	assert_eq(CreatedModel.look_for("custom", "s5"), CreatedFighters.default_look("tank"))
	assert_eq(CreatedModel.look_for("custom", "x"), CreatedFighters.default_look("tank"))
	var friend: Dictionary = CreatedFighters.default_look("speedy")
	friend["head"] = 4
	var code: String = CreatedFighters.look_code(friend)
	assert_eq(CreatedModel.look_for("custom", code)["type"], "speedy", "a look code still wins")
	assert_eq(CreatedModel.look_for("blaze", "s1"), {})
	assert_eq(CreatedModel.look_for("custom-2", "s1"), {})


func test_the_model_wears_the_skin_and_an_unknown_id_shows_the_default_look() -> void:
	var created: Array[Dictionary] = _with_skins(1)
	Fighters.use_created(created)
	var model: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(model)
	model.setup("custom", "s1")
	assert_eq(model.skin_id, "s1")
	assert_eq(model.main_color, Color("39d353"))
	model.setup("custom", "s3")
	assert_eq(model.skin_id, Fighters.DEFAULT_SKIN)
	assert_eq(model.main_color, Color(CreatedFighters.default_look("tank")["main"]))
