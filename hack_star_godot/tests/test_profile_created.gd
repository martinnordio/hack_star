extends GutTest
## Creating and changing a fighter through `Profile` (spec 15 Step 8, D14; S9 as replaced by S32,
## S24, S25, S26, S28, S29, S30, S33, S34, S37): the price, the lock-free new fighter, the saved
## state and the signals, and two `GameState` objects on one file standing for two tabs.

const GAME_STATE: GDScript = preload("res://scenes/autoload/game_state.gd")
const TEST_SAVE: String = "user://test/profile_created.json"
const START: int = 1_764_000_000

var _now: int = START
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _look(main: String = CreatedFighters.COLORS[4]) -> Dictionary:
	var look: Dictionary = CreatedFighters.default_look("thrower")
	look["main"] = main
	return look


func _entry(fighter_id: String) -> Dictionary:
	return {"id": fighter_id, "name": "F", "look": _look(), "skins": [], "rev": 0}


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


func test_the_first_fighter_is_free_and_usable_at_once() -> void:
	var credits: int = GameState.credits
	var result: Dictionary = Profile.create_fighter("Zap", _look())
	assert_true(result["ok"])
	assert_eq(result["id"], "custom")
	assert_eq(result["cost"], 0)
	assert_eq(GameState.credits, credits)
	assert_true(GameState.is_unlocked("custom"))
	assert_true(GameState.select("custom", Fighters.DEFAULT_SKIN))
	assert_eq(Fighters.get_fighter("custom")["name"], "Zap")
	assert_eq(GameState.trophies["custom"], 0)
	assert_eq(GameState.power_levels["custom"], 1)
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)
	assert_true(Fighters.all_ids().has("custom"))


func test_the_new_fighter_is_saved_at_once() -> void:
	Profile.create_fighter("Zap", _look())
	var created: Array = _stored()["created"]
	assert_eq(created.size(), 1)
	assert_eq(created[0]["name"], "Zap")
	assert_eq(created[0]["look"]["main"], CreatedFighters.COLORS[4])
	assert_eq(_stored()["trophies"]["custom"], 0)


func test_a_second_fighter_without_creator_is_refused() -> void:
	Profile.create_fighter("Zap", _look())
	var credits: int = GameState.credits
	var result: Dictionary = Profile.create_fighter("Boom", _look())
	assert_false(result["ok"])
	assert_eq(result["reason"], CreatedFighters.REASON_CREATOR)
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.credits, credits)


func test_an_extra_fighter_with_creator_costs_500() -> void:
	Profile.create_fighter("Zap", _look())
	GameState.activate_hack(Hacks.CREATOR)
	GameState.credits = 700
	var result: Dictionary = Profile.create_fighter("Boom", _look())
	assert_true(result["ok"])
	assert_eq(result["id"], "custom-2")
	assert_eq(result["cost"], 500)
	assert_eq(GameState.credits, 200)
	assert_true(GameState.is_unlocked("custom-2"))
	assert_eq(_stored()["credits"], 200)


func test_499_credits_miss_one_and_create_nothing() -> void:
	Profile.create_fighter("Zap", _look())
	GameState.activate_hack(Hacks.CREATOR)
	GameState.credits = 499
	var result: Dictionary = Profile.create_fighter("Boom", _look())
	assert_false(result["ok"])
	assert_eq(result["reason"], CreatedFighters.REASON_CREDITS)
	assert_eq(result["missing"], 1)
	assert_eq(GameState.created.size(), 1)
	assert_eq(GameState.credits, 499)
	assert_false(Fighters.is_created("custom-2"))


func test_infinity_creates_and_changes_with_no_credits() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.credits = 0
	assert_true(Profile.create_fighter("Zap", _look())["ok"])
	var changed: Dictionary = Profile.change_fighter("custom", "Zip", _look())
	assert_true(changed["ok"])
	assert_eq(changed["cost"], 0)
	assert_eq(GameState.credits, 0)
	assert_eq(Fighters.get_fighter("custom")["name"], "Zip")
	GameState.activate_hack(Hacks.CREATOR)
	assert_true(Profile.create_fighter("Boom", _look())["ok"])
	assert_eq(GameState.credits, 0)


func test_a_sixteenth_fighter_is_refused() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	for number: int in range(1, CreatedFighters.MAX_CREATED + 1):
		var fighter_id: String = "custom" if number == 1 else "custom-%d" % number
		GameState.created.append(_entry(fighter_id))
	GameState.credits = 10_000
	var result: Dictionary = Profile.create_fighter("Late", _look())
	assert_false(result["ok"])
	assert_eq(result["reason"], CreatedFighters.REASON_LIMIT)
	assert_eq(GameState.created.size(), CreatedFighters.MAX_CREATED)
	assert_eq(GameState.credits, 10_000)


func test_a_change_costs_500_and_keeps_trophies_power_and_skin() -> void:
	Profile.create_fighter("Zap", _look())
	GameState.trophies["custom"] = 42
	GameState.power_levels["custom"] = 3
	GameState.credits = 600
	var result: Dictionary = Profile.change_fighter("custom", "Zip", _look("ff5fa8"))
	assert_true(result["ok"])
	assert_eq(result["cost"], 500)
	assert_eq(GameState.credits, 100)
	assert_eq(GameState.created[0]["name"], "Zip")
	assert_eq(GameState.created[0]["look"]["main"], "ff5fa8")
	assert_eq(GameState.created[0]["rev"], 1)
	assert_eq(GameState.trophies["custom"], 42)
	assert_eq(GameState.power_levels["custom"], 3)
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)
	assert_eq(_stored()["created"][0]["name"], "Zip")
	assert_eq(_stored()["credits"], 100)


func test_a_change_with_too_few_credits_changes_nothing() -> void:
	Profile.create_fighter("Zap", _look())
	GameState.credits = 450
	var result: Dictionary = Profile.change_fighter("custom", "Zip", _look())
	assert_false(result["ok"])
	assert_eq(result["missing"], 50)
	assert_eq(GameState.created[0]["name"], "Zap")
	assert_eq(GameState.created[0]["rev"], 0)
	assert_eq(GameState.credits, 450)


func test_a_change_stays_after_infinity_and_creator_end() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	Profile.create_fighter("Zap", _look())
	Profile.create_fighter("Boom", _look())
	assert_true(Profile.change_fighter("custom-2", "Bam", _look("b64dff"))["ok"])
	_now += Hacks.TIMED_SECONDS + 1
	assert_true(GameState.expire_hacks())
	assert_eq(Fighters.get_fighter("custom-2")["name"], "Bam")
	assert_eq(GameState.created[1]["look"]["main"], "b64dff")
	var refused: Dictionary = Profile.change_fighter("custom-2", "Bom", _look())
	assert_eq(refused["reason"], CreatedFighters.REASON_INACTIVE)
	assert_eq(GameState.created[1]["name"], "Bam")


func test_a_refused_call_emits_nothing_and_changes_nothing() -> void:
	Profile.create_fighter("Zap", _look())
	var before: Array[Dictionary] = GameState.created.duplicate(true)
	watch_signals(GameState)
	watch_signals(Profile)
	assert_eq(Profile.create_fighter("   ", _look())["reason"], CreatedFighters.REASON_NAME)
	assert_eq(Profile.create_fighter("Boom", _look())["reason"], CreatedFighters.REASON_CREATOR)
	assert_eq(
		Profile.change_fighter("custom-9", "Boom", _look())["reason"],
		CreatedFighters.REASON_UNKNOWN
	)
	var bad: Dictionary = _look()
	bad["main"] = "123456"
	assert_eq(Profile.change_fighter("custom", "Zap", bad)["reason"], CreatedFighters.REASON_LOOK)
	assert_signal_not_emitted(GameState, "progress_changed")
	assert_signal_not_emitted(Profile, "created_changed")
	assert_eq(GameState.created, before)


func test_a_success_emits_both_signals_once() -> void:
	watch_signals(GameState)
	watch_signals(Profile)
	Profile.create_fighter("Zap", _look())
	assert_signal_emit_count(GameState, "progress_changed", 1)
	assert_signal_emit_count(Profile, "created_changed", 1)
	assert_signal_emitted_with_parameters(Profile, "created_changed", ["custom"])
	GameState.credits = 600
	Profile.change_fighter("custom", "Zip", _look())
	assert_signal_emit_count(GameState, "progress_changed", 2)
	assert_signal_emit_count(Profile, "created_changed", 2)


func test_a_change_erases_only_the_pictures_of_that_fighter() -> void:
	Profile.create_fighter("Zap", _look())
	GameState.pictures[FighterPictures.key("custom", Fighters.DEFAULT_SKIN)] = ImageTexture.new()
	GameState.pictures[FighterPictures.key("blaze", Fighters.DEFAULT_SKIN)] = ImageTexture.new()
	GameState.credits = 600
	Profile.change_fighter("custom", "Zip", _look())
	assert_false(GameState.pictures.has(FighterPictures.key("custom", Fighters.DEFAULT_SKIN)))
	assert_true(GameState.pictures.has(FighterPictures.key("blaze", Fighters.DEFAULT_SKIN)))
	GameState.pictures.clear()


func test_another_tab_shows_a_new_fighter_and_its_payment_after_sync() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	GameState.credits = 2000
	GameState.save()
	var other: Node = _open_tab()
	Profile.create_fighter("Zap", _look())
	Profile.create_fighter("Boom", _look())
	assert_true(other.sync_from_store())
	assert_eq(other.created.size(), 2)
	assert_eq(other.credits, 1500)
	assert_true(other.is_unlocked("custom-2"))
	other.save()
	assert_eq(_stored()["created"].size(), 2)
	assert_eq(_stored()["credits"], 1500)


func test_an_unsynced_tab_does_not_undo_a_fighter_or_its_price() -> void:
	GameState.credits = 2000
	GameState.save()
	var other: Node = _open_tab()
	Profile.create_fighter("Zap", _look())
	GameState.credits = 2000
	Profile.change_fighter("custom", "Zip", _look())
	other.save()
	var stored: Dictionary = _stored()
	assert_eq(stored["created"].size(), 1)
	assert_eq(stored["created"][0]["name"], "Zip")
	assert_eq(stored["credits"], 1500)
	assert_eq(other.created[0]["name"], "Zip")


func test_a_change_in_both_tabs_keeps_the_higher_rev() -> void:
	GameState.credits = 5000
	Profile.create_fighter("Zap", _look())
	var other: Node = _open_tab()
	for next_name: String in ["Two", "Three"]:
		var result: Dictionary = CreatedFighters.try_change(
			other.created, "custom", next_name, _look("ff5fa8"), other.credits, other.active_hacks
		)
		other.created.assign(result["created"])
		other.credits = result["credits"]
		other.save()
	# This tab changed it once (rev 1) while the other changed it twice (rev 2): the other wins.
	GameState.created[0]["name"] = "One"
	GameState.created[0]["rev"] = 1
	GameState.save()
	assert_eq(GameState.created[0]["name"], "Three")
	assert_eq(GameState.created[0]["rev"], 2)
	assert_eq(_stored()["created"][0]["name"], "Three")
	assert_eq(_stored()["credits"], 4000)


func test_two_extras_made_in_two_tabs_are_both_kept() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	GameState.credits = 5000
	Profile.create_fighter("Zap", _look())
	var other: Node = _open_tab()
	var made: Dictionary = CreatedFighters.try_create(
		other.created, "Bee", _look("ff8a1a"), other.credits, other.active_hacks
	)
	other.created.assign(made["created"])
	other.credits = made["credits"]
	other.trophies["custom-2"] = 0
	other.save()
	var result: Dictionary = Profile.create_fighter("Ay", _look("3a5bff"))
	assert_true(result["ok"])
	assert_eq(result["id"], "custom-3")
	var names: Array[String] = []
	for entry: Dictionary in GameState.created:
		names.append(entry["name"])
	assert_eq(names, ["Zap", "Bee", "Ay"] as Array[String])
	assert_eq(GameState.credits, 4000)
	assert_eq(_stored()["created"].size(), 3)
	assert_eq(_stored()["credits"], 4000)
