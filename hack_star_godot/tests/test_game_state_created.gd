extends GutTest
## Created fighters in the catalogue and in `GameState` (spec 15 Step 7, S9 as replaced by S32,
## S26, S29, S31, S39, S40; D13): the registry in `Fighters`, who is usable, the selection when
## CREATOR ends, per account and after a reload.

const TEST_SAVE: String = "user://test/game_state_created.json"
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


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _entry(fighter_id: String, name: String, type: String = "thrower") -> Dictionary:
	var look: Dictionary = CreatedFighters.default_look(type)
	return {"id": fighter_id, "name": name, "look": look, "skins": [], "rev": 0}


# Writes a book with one account that has two created fighters and a few trophies on them.
func _write_two_created(hacks: Dictionary = {}) -> void:
	var progress: Dictionary = Progress.starting()
	progress["created"] = [_entry("custom", "Zap"), _entry("custom-2", "Boom", "tank")]
	progress["trophies"]["custom"] = 25
	progress["trophies"]["custom-2"] = 60
	progress["power_levels"]["custom-2"] = 5
	SaveFiles.write(TEST_SAVE, progress, hacks)
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


func _creator_hacks() -> Dictionary:
	return {Hacks.CREATOR: START + Hacks.TIMED_SECONDS}


func test_a_created_fighter_is_in_the_catalogue_lookups() -> void:
	_write_two_created()
	var fighter: Dictionary = Fighters.get_fighter("custom-2")
	assert_eq(fighter["name"], "Boom")
	assert_eq(fighter["type"], "tank")
	assert_eq(fighter["rarity"], "Epic")
	assert_true(Fighters.is_created("custom"))
	assert_true(Fighters.has_skin("custom", Fighters.DEFAULT_SKIN))
	assert_false(Fighters.has_skin("custom", "lava"))
	assert_false(Fighters.is_created("blaze"))
	assert_false(Fighters.is_created("custom-3"))


func test_ids_is_the_catalogue_and_all_ids_adds_the_created() -> void:
	var catalogue: Array[String] = Fighters.ids()
	_write_two_created()
	assert_eq(Fighters.ids(), catalogue)
	assert_false("custom" in Fighters.ids())
	var all: Array[String] = Fighters.all_ids()
	assert_eq(all.size(), catalogue.size() + 2)
	assert_eq(all.slice(catalogue.size()), ["custom", "custom-2"] as Array[String])


func test_reset_empties_the_registry() -> void:
	_write_two_created()
	GameState.reset()
	assert_eq(GameState.created.size(), 0)
	assert_eq(Fighters.get_fighter("custom"), {})
	assert_eq(Fighters.all_ids(), Fighters.ids())


func test_the_first_is_usable_without_creator_and_the_extra_is_not() -> void:
	_write_two_created()
	assert_true(GameState.is_unlocked("custom"))
	assert_false(GameState.is_unlocked("custom-2"))
	assert_true(GameState.select("custom", Fighters.DEFAULT_SKIN))
	assert_eq(GameState.selected_fighter, "custom")
	assert_false(GameState.select("custom-2", Fighters.DEFAULT_SKIN))
	assert_eq(GameState.selected_fighter, "custom")


func test_with_creator_both_are_usable_and_can_be_selected() -> void:
	_write_two_created(_creator_hacks())
	assert_true(GameState.is_unlocked("custom-2"))
	assert_true(GameState.select("custom-2", Fighters.DEFAULT_SKIN))
	assert_eq(GameState.selected_fighter, "custom-2")


func test_a_created_id_that_is_not_in_the_account_is_not_usable() -> void:
	_write_two_created(_creator_hacks())
	assert_false(GameState.is_unlocked("custom-3"))
	assert_false(GameState.select("custom-3", Fighters.DEFAULT_SKIN))


func test_creator_ending_moves_the_selection_and_keeps_trophies_and_power() -> void:
	_write_two_created(_creator_hacks())
	GameState.select("custom-2", Fighters.DEFAULT_SKIN)
	GameState.viewed_fighter = "custom-2"
	_now += Hacks.TIMED_SECONDS + 1
	assert_true(GameState.expire_hacks())
	assert_false(GameState.is_unlocked("custom-2"))
	assert_eq(GameState.selected_fighter, SampleProgress.SELECTED_FIGHTER)
	assert_eq(GameState.viewed_fighter, SampleProgress.SELECTED_FIGHTER)
	assert_eq(GameState.trophies["custom-2"], 60)
	assert_eq(GameState.power_levels["custom-2"], 5)
	assert_true(Fighters.is_created("custom-2"))


func test_the_first_fighter_stays_selected_when_creator_ends() -> void:
	_write_two_created(_creator_hacks())
	GameState.select("custom", Fighters.DEFAULT_SKIN)
	_now += Hacks.TIMED_SECONDS + 1
	GameState.expire_hacks()
	assert_true(GameState.is_unlocked("custom"))
	assert_eq(GameState.selected_fighter, "custom")


func test_creator_again_makes_the_extra_usable() -> void:
	_write_two_created(_creator_hacks())
	_now += Hacks.TIMED_SECONDS + 1
	GameState.expire_hacks()
	assert_false(GameState.select("custom-2", Fighters.DEFAULT_SKIN))
	assert_true(GameState.activate_hack(Hacks.CREATOR))
	assert_true(GameState.is_unlocked("custom-2"))
	assert_true(GameState.select("custom-2", Fighters.DEFAULT_SKIN))
	assert_eq(GameState.trophies["custom-2"], 60)


func test_a_chosen_extra_is_not_applied_while_creator_is_off() -> void:
	var progress: Dictionary = Progress.starting()
	progress["created"] = [_entry("custom", "Zap"), _entry("custom-2", "Boom")]
	progress["selected_fighter"] = "custom-2"
	SaveFiles.write(TEST_SAVE, progress)
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()
	assert_ne(GameState.selected_fighter, "custom-2")
	assert_true(GameState.is_unlocked(GameState.selected_fighter))


func test_unlock_and_buying_refuse_a_created_fighter() -> void:
	_write_two_created(_creator_hacks())
	GameState.credits = 100000
	var result: Dictionary = GameState.unlock("custom-2")
	assert_false(result["ok"])
	assert_eq(result["reason"], GameState.REASON_UNKNOWN)
	assert_eq(GameState.credits, 100000)
	assert_false(GameState.buy_skin("custom", "lava")["ok"])


func test_a_usable_created_fighter_can_be_upgraded() -> void:
	_write_two_created()
	GameState.credits = 100000
	var result: Dictionary = GameState.upgrade("custom")
	assert_true(result["ok"])
	assert_eq(GameState.power_levels["custom"], 2)
	assert_eq(GameState.upgrade("custom-2")["reason"], GameState.REASON_LOCKED)


func test_the_rows_belong_to_the_account_and_survive_a_reload() -> void:
	_write_two_created()
	assert_true(Profile.add_account("Luca")["ok"])
	assert_eq(GameState.created.size(), 0)
	assert_eq(Fighters.get_fighter("custom"), {})
	assert_false(GameState.is_unlocked("custom"))
	Profile.switch_to("a1")
	assert_eq(GameState.created.size(), 2)
	assert_eq(Fighters.get_fighter("custom")["name"], "Zap")
	assert_eq(GameState.trophies["custom"], 25)
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()
	assert_eq(GameState.created.size(), 2)
	assert_eq(GameState.created[1]["name"], "Boom")
	assert_eq(GameState.trophies["custom-2"], 60)
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)


func test_a_loaded_created_fighter_has_numbers_even_if_the_save_had_none() -> void:
	var progress: Dictionary = Progress.starting()
	progress["created"] = [_entry("custom", "Zap")]
	progress.erase("trophies")
	progress.erase("power_levels")
	progress.erase("selected_skins")
	SaveFiles.write(TEST_SAVE, progress)
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()
	assert_eq(GameState.trophies["custom"], 0)
	assert_eq(GameState.power_levels["custom"], 1)
	assert_eq(GameState.selected_skins["custom"], Fighters.DEFAULT_SKIN)


func test_the_profile_reset_keeps_the_rows_with_zero_trophies() -> void:
	_write_two_created(_creator_hacks())
	Profile.reset_current()
	assert_eq(GameState.created.size(), 2)
	assert_eq(GameState.trophies["custom"], 0)
	assert_eq(GameState.power_levels["custom-2"], 1)
	assert_true(Fighters.is_created("custom-2"))
	assert_true(GameState.is_unlocked("custom-2"))
