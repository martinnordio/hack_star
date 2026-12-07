extends GutTest
## The world fields of an account's save: coins, steps paid, unlocked worlds and sizes, the choice
## and the used codes; old saves migrate once, tabs merge, a reset clears all (spec 18, Step 13,
## S19, S20, S21, D8, D18).

const NOW: int = 1_764_000_000
const CODE: String = "7NDDADRT"
const OTHER_CODE: String = "ETM894YZ"
const FIELDS: Dictionary = {
	"world_coins": 300,
	"steps_paid": 2,
	"unlocked_worlds": {"lava_forge": 1, "canyon": 2},
	"world": "lava_forge",
	"world_size": "medium",
	"used_codes": {"7NDDADRT": NOW},
}


func _book_with(progress: Dictionary, id: String = "a1", name: String = "Mia") -> Dictionary:
	var account: Dictionary = Accounts.entry(id, name, "en", progress)
	return AccountsData.book([account] as Array[Dictionary], id, 1)


func _round_trip(book: Dictionary) -> Dictionary:
	return AccountsData.from_json(AccountsData.to_json(book), NOW)


func _progress_of(book: Dictionary, index: int = 0) -> Dictionary:
	return book["accounts"][index]["progress"]


func _old_text(version: int, trophies: Dictionary) -> String:
	return JSON.stringify({"version": version, "hacks": [], "progress": {"trophies": trophies}})


func test_every_world_field_round_trips_through_the_file() -> void:
	var progress: Dictionary = Progress.starting()
	progress.merge(FIELDS, true)
	var loaded: Dictionary = _progress_of(_round_trip(_book_with(progress)))
	assert_eq_deep(WorldSave.fields_of(loaded), WorldSave.fields_of(progress))
	assert_eq(loaded["world_coins"], 300)
	assert_eq(loaded["steps_paid"], 2)
	assert_eq(loaded["world"], "lava_forge")
	assert_eq(loaded["world_size"], "medium")
	assert_eq(loaded["unlocked_worlds"]["canyon"], 2)
	assert_eq(loaded["used_codes"][CODE], NOW)


func test_a_new_account_and_the_sample_start_without_world_coins() -> void:
	assert_eq_deep(WorldSave.fields_of(Progress.starting()), WorldSave.starting())
	var sample: Dictionary = Progress.sample()
	assert_eq(sample["world_coins"], 0, "demo trophies pay nothing")
	assert_eq(sample["steps_paid"], 3, "but the steps of 1745 sample trophies count as paid")
	assert_eq(sample["world"], "canyon")
	assert_eq(sample["world_size"], "small")


func test_every_wrong_value_is_dropped() -> void:
	var read: Dictionary = (
		WorldSave
		. read(
			{
				"world_coins": -5,
				"steps_paid": "two",
				"unlocked_worlds":
				{
					"lava_forge": 1,
					"atlantis": 1,
					"moon_base": 3,
					"mini_city": -1,
					"candy_factory": "x",
					"kata_jungle": 1.5,
					"pirate_cove": 2.0,
				},
				"world": 7,
				"world_size": ["small"],
				"used_codes":
				{CODE: NOW, "NOSUCHCODE": NOW, OTHER_CODE: -3, "258E5NGN": "x", "ZKM8W67L": 0},
			}
		)
	)
	assert_false(read.has("world_coins"))
	assert_false(read.has("steps_paid"))
	assert_eq_deep(read["unlocked_worlds"], {"lava_forge": 1, "pirate_cove": 2})
	assert_eq(read["world"], "canyon")
	assert_eq(read["world_size"], "small")
	assert_eq_deep(read["used_codes"], {CODE: NOW})
	var not_dictionaries: Dictionary = WorldSave.read(
		{"unlocked_worlds": [1], "used_codes": "no", "world_coins": 2.5}
	)
	assert_true(not_dictionaries.is_empty())


func test_a_chosen_world_or_size_that_is_not_unlocked_is_canyon_small() -> void:
	var locked_world: Dictionary = WorldSave.read({"world": "moon_base", "world_size": "small"})
	assert_eq([locked_world["world"], locked_world["world_size"]], ["canyon", "small"])
	var locked_size: Dictionary = WorldSave.read({"world": "jungle_ruins", "world_size": "large"})
	assert_eq([locked_size["world"], locked_size["world_size"]], ["canyon", "small"])
	var only_world: Dictionary = WorldSave.read({"world": "jungle_ruins"})
	assert_eq([only_world["world"], only_world["world_size"]], ["canyon", "small"])
	var bought: Dictionary = WorldSave.read(
		{"world": "moon_base", "world_size": "medium", "unlocked_worlds": {"moon_base": 1}}
	)
	assert_eq([bought["world"], bought["world_size"]], ["moon_base", "medium"])
	var free: Dictionary = WorldSave.read({"world": "neon_docks", "world_size": "small"})
	assert_eq([free["world"], free["world_size"]], ["neon_docks", "small"], "free worlds in Small")


func test_an_old_save_with_1240_trophies_gets_500_coins_once() -> void:
	var first: Dictionary = SaveData.read_progress({"trophies": {"blaze": 1240}})
	assert_eq(first["steps_paid"], 2)
	assert_eq(first["world_coins"], 500)
	var again: Dictionary = _progress_of(_round_trip(_book_with(first)))
	assert_eq(again["world_coins"], 500, "not a second time after saving and loading again")
	assert_eq(again["steps_paid"], 2)
	var more: Dictionary = first.duplicate(true)
	more["trophies"] = {"blaze": 3000}
	assert_eq(SaveData.read_progress(more)["world_coins"], 500, "reading never pays again")


func test_an_old_save_with_499_trophies_gets_nothing() -> void:
	var read: Dictionary = SaveData.read_progress({"trophies": {"blaze": 499}})
	assert_eq(read["steps_paid"], 0)
	assert_eq(read["world_coins"], 0)
	assert_false(read.has("world"), "no choice saved: nothing invented")
	assert_false(SaveData.read_progress({"trophies": {"blaze": 499}}).has("used_codes"))


func test_a_progress_without_trophies_is_not_migrated() -> void:
	var read: Dictionary = SaveData.read_progress({"credits": 5})
	assert_false(read.has("steps_paid"), "the game starts it from the sample (D18)")
	assert_false(read.has("world_coins"))


func test_the_old_save_versions_1_2_and_3_migrate_through_the_first_account() -> void:
	for version: int in [2, 3]:
		var first: Dictionary = (
			AccountsData.from_legacy(_old_text(version, {"blaze": 1240}), NOW, "en")["accounts"][0]
		)
		assert_eq(first["progress"]["world_coins"], 500, "version %d" % version)
		assert_eq(first["progress"]["steps_paid"], 2, "version %d" % version)
	var v1: Dictionary = (
		AccountsData
		. from_legacy(JSON.stringify({"version": 1, "hacks": ["power22"]}), NOW, "en")["accounts"][0]
	)
	assert_false(v1["progress"].has("world_coins"), "no trophies were saved: the sample counts")


func test_an_account_made_in_spec_15_without_world_fields_gets_the_migration() -> void:
	var text: String = (
		JSON
		. stringify(
			{
				"version": 4,
				"revision": 3,
				"current": "a2",
				"accounts":
				[
					{
						"id": "a1",
						"name": "Mia",
						"language": "en",
						"hacks": [],
						"progress": {"trophies": {"blaze": 1240}, "credits": 10},
					},
					{
						"id": "a2",
						"name": "Leo",
						"language": "en",
						"hacks": [],
						"progress": {"trophies": {"blaze": 2600}},
					},
				]
			}
		)
	)
	var book: Dictionary = AccountsData.from_json(text, NOW)
	assert_eq(_progress_of(book, 0)["world_coins"], 500)
	assert_eq(_progress_of(book, 1)["world_coins"], 1250, "5 steps of 250, per account")
	assert_eq(_progress_of(book, 1)["steps_paid"], 5)
	assert_eq(_progress_of(book, 0)["credits"], 10, "nothing else is lost")
	assert_eq(_progress_of(_round_trip(book), 1)["world_coins"], 1250, "and once only")


func test_two_accounts_keep_separate_world_fields() -> void:
	var mia: Dictionary = Progress.starting()
	mia.merge(FIELDS, true)
	var leo: Dictionary = Progress.starting()
	leo["world_coins"] = 40
	var book: Dictionary = AccountsData.book(
		[Accounts.entry("a1", "Mia", "en", mia), Accounts.entry("a2", "Leo", "en", leo)], "a1", 1
	)
	var loaded: Dictionary = _round_trip(book)
	assert_eq(_progress_of(loaded, 0)["world_coins"], 300)
	assert_eq(_progress_of(loaded, 1)["world_coins"], 40)
	assert_true(_progress_of(loaded, 1)["used_codes"].is_empty())
	assert_eq(_progress_of(loaded, 1)["world"], "canyon")


func test_the_reset_clears_coins_steps_worlds_choice_and_used_codes() -> void:
	var progress: Dictionary = Progress.starting()
	progress.merge(FIELDS, true)
	var reset: Dictionary = Progress.reset(progress)
	assert_eq_deep(WorldSave.fields_of(reset), WorldSave.reset())
	assert_eq(reset["world_coins"], 0)
	assert_eq(reset["steps_paid"], 0)
	assert_true(reset["unlocked_worlds"].is_empty())
	assert_true(reset["used_codes"].is_empty(), "every code can be used again at once")
	assert_eq([reset["world"], reset["world_size"]], ["canyon", "small"])
	assert_eq(WorldCoinCodes.try_use(CODE, reset["used_codes"], NOW)["status"], "world_coins")


func test_fields_of_copies_only_the_world_fields() -> void:
	var progress: Dictionary = {"credits": 5, "world_coins": 9, "used_codes": {CODE: NOW}}
	var fields: Dictionary = WorldSave.fields_of(progress)
	assert_eq(fields.keys(), ["world_coins", "used_codes"])
	fields["used_codes"]["X"] = 1
	assert_eq(progress["used_codes"].size(), 1, "a copy")


func test_the_merge_of_two_tabs() -> void:
	var local: Dictionary = {
		"world_coins": 400,
		"steps_paid": 2,
		"unlocked_worlds": {"lava_forge": 0, "canyon": 2},
		"world": "lava_forge",
		"world_size": "small",
		"used_codes": {CODE: NOW, OTHER_CODE: NOW + 10},
	}
	var stored: Dictionary = {
		"world_coins": 1000,
		"steps_paid": 3,
		"unlocked_worlds": {"lava_forge": 1, "moon_base": 0, "canyon": 1},
		"world": "moon_base",
		"world_size": "small",
		"used_codes": {CODE: NOW + 500, "258E5NGN": NOW + 5},
	}
	var merged: Dictionary = WorldSave.merge(local, stored, 300)
	assert_eq(merged["world_coins"], 1100, "stored 1000 + the change here (400 - 300)")
	assert_eq(merged["steps_paid"], 3)
	assert_eq_deep(merged["unlocked_worlds"], {"lava_forge": 1, "moon_base": 0, "canyon": 2})
	assert_eq(merged["used_codes"][CODE], NOW + 500, "the later date")
	assert_eq(merged["used_codes"][OTHER_CODE], NOW + 10)
	assert_eq(merged["used_codes"]["258E5NGN"], NOW + 5)
	assert_eq(
		[merged["world"], merged["world_size"]], ["lava_forge", "small"], "the choice is local"
	)
	assert_eq(local["world_coins"], 400, "neither argument changes")
	assert_eq(stored["world_coins"], 1000)


func test_the_merge_never_goes_below_0_and_a_store_without_fields_changes_nothing() -> void:
	assert_eq(WorldSave.merge({"world_coins": 0}, {"world_coins": 100}, 500)["world_coins"], 0)
	var kept: Dictionary = WorldSave.merge({"world_coins": 7, "steps_paid": 1}, {}, 7)
	assert_eq_deep(kept, {"world_coins": 7, "steps_paid": 1})
	assert_eq(
		WorldSave.merge({"world_coins": 7}, {"world_coins": 50}, -1)["world_coins"],
		50,
		"no base: the store's coins as they are"
	)
	var from_store: Dictionary = WorldSave.merge(
		{}, {"steps_paid": 4, "used_codes": {CODE: NOW}}, 0
	)
	assert_eq(from_store["steps_paid"], 4)
	assert_eq(from_store["used_codes"][CODE], NOW)


func test_progress_and_accounts_merge_use_the_world_merge() -> void:
	var local: Dictionary = Progress.starting()
	local.merge(FIELDS, true)
	var stored: Dictionary = local.duplicate(true)
	stored["world_coins"] = 900
	stored["steps_paid"] = 4
	var joined: Dictionary = Progress.merge(local, stored, local["credits"], 300)
	assert_eq(joined["world_coins"], 900)
	assert_eq(joined["steps_paid"], 4)
	var book_local: Dictionary = _book_with(local)
	var book_stored: Dictionary = _book_with(stored)
	var merged: Dictionary = AccountsData.merge(
		book_local, book_stored, local["credits"], "a1", 200
	)
	assert_eq(_progress_of(merged)["world_coins"], 1000, "900 + (300 - 200)")
	var other: Dictionary = AccountsData.merge(
		book_local, book_stored, local["credits"], "zzz", 200
	)
	assert_eq(_progress_of(other)["world_coins"], 900, "an account this tab does not use")
