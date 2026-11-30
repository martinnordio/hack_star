extends GutTest
## The created fighters in the saved progress (spec 15 Step 7, D12, D13): the field is written and
## read, every wrong field is left out, and the merge keeps the higher `rev`.


func _look() -> Dictionary:
	return {
		"type": "thrower",
		"main": "e8322b",
		"second": "39d353",
		"head": 2,
		"body": 1,
		"hands": 0,
		"legs": 0,
	}


func _entry(fighter_id: String, rev: int = 0, name: String = "Zap") -> Dictionary:
	return {"id": fighter_id, "name": name, "look": _look(), "skins": [], "rev": rev}


# What a progress becomes when it goes through JSON and `SaveData.read_progress`.
func _round_trip(progress: Dictionary) -> Dictionary:
	var json: JSON = JSON.new()
	assert_eq(json.parse(JSON.stringify(progress)), OK)
	return SaveData.read_progress(json.data)


func test_created_fighters_are_written_and_read() -> void:
	var progress: Dictionary = {
		"created": [_entry("custom", 3), _entry("custom-2", 0, "Boom")],
		"trophies": {"custom": 40, "custom-2": 7},
		"power_levels": {"custom": 4},
		"selected_skins": {"custom": "default"},
		"unlocked": ["blaze", "custom"],
	}
	var read: Dictionary = _round_trip(progress)
	assert_eq(read["created"].size(), 2)
	assert_eq(read["created"][0], _entry("custom", 3))
	assert_eq(read["created"][1]["name"], "Boom")
	assert_eq(read["trophies"]["custom"], 40)
	assert_eq(read["trophies"]["custom-2"], 7)
	assert_eq(read["power_levels"]["custom"], 4)
	assert_eq(read["selected_skins"]["custom"], "default")
	assert_true("custom" in read["unlocked"])


func test_a_progress_without_the_field_has_no_created_key() -> void:
	assert_false(SaveData.read_progress({"credits": 5}).has("created"))


func test_trophies_of_a_created_id_nobody_owns_are_ignored() -> void:
	var progress: Dictionary = {
		"created": [_entry("custom")],
		"trophies": {"custom": 10, "custom-2": 99},
		"selected_skins": {"custom-2": "default"},
	}
	var read: Dictionary = _round_trip(progress)
	assert_eq(read["trophies"]["custom"], 10)
	assert_false(read["trophies"].has("custom-2"))
	assert_false(read["selected_skins"].has("custom-2"))
	assert_false(_round_trip({"trophies": {"custom": 10}})["trophies"].has("custom"))


func test_wrong_fields_leave_the_fighter_out() -> void:
	var bad_name_empty: Dictionary = _entry("custom-2", 0, "   ")
	var bad_name_long: Dictionary = _entry("custom-3", 0, "ThirteenChars")
	var bad_id: Dictionary = _entry("custom-16")
	var bad_id_zero: Dictionary = _entry("custom-02")
	var bad_type: Dictionary = _entry("custom-4")
	bad_type["look"]["type"] = "wizard"
	var bad_colour: Dictionary = _entry("custom-5")
	bad_colour["look"]["main"] = "123456"
	var bad_head: Dictionary = _entry("custom-6")
	bad_head["look"]["head"] = 5
	var bad_body: Dictionary = _entry("custom-7")
	bad_body["look"]["body"] = 1.5
	var no_look: Dictionary = {"id": "custom-8", "name": "Zap"}
	var read: Dictionary = _round_trip(
		{
			"created":
			[
				_entry("custom"),
				bad_name_empty,
				bad_name_long,
				bad_id,
				bad_id_zero,
				bad_type,
				bad_colour,
				bad_head,
				bad_body,
				no_look,
				"custom-9",
				_entry("custom-10"),
			]
		}
	)
	var ids: Array[String] = []
	for entry: Dictionary in read["created"]:
		ids.append(entry["id"])
	assert_eq(ids, ["custom", "custom-10"] as Array[String])


func test_a_repeated_id_is_read_once_and_a_negative_rev_is_zero() -> void:
	var read: Dictionary = _round_trip(
		{"created": [_entry("custom", 2), _entry("custom", 9, "Other"), _entry("custom-2", -4)]}
	)
	assert_eq(read["created"].size(), 2)
	assert_eq(read["created"][0]["name"], "Zap")
	assert_eq(read["created"][0]["rev"], 2)
	assert_eq(read["created"][1]["rev"], 0)


func test_sixteen_rows_give_fifteen() -> void:
	var rows: Array = []
	for number: int in range(1, CreatedFighters.MAX_CREATED + 2):
		var fighter_id: String = "custom" if number == 1 else "custom-%d" % number
		rows.append(_entry(fighter_id))
	assert_eq(rows.size(), 16)
	var read: Array[Dictionary] = CreatedFighters.read(rows)
	assert_eq(read.size(), CreatedFighters.MAX_CREATED)
	assert_eq(read[14]["id"], "custom-15")


func test_the_account_book_round_trips_created_fighters() -> void:
	var progress: Dictionary = Progress.starting()
	progress["created"] = [_entry("custom", 1)] as Array[Dictionary]
	var account: Dictionary = Accounts.entry("a1", "Mattia", "en", progress)
	var text: String = AccountsData.to_json(
		AccountsData.book([account] as Array[Dictionary], "a1", 1)
	)
	var read: Dictionary = AccountsData.from_json(text, 1_764_000_000)
	assert_eq(read["accounts"][0]["progress"]["created"], [_entry("custom", 1)])


func test_merge_keeps_the_higher_rev_and_adds_fighters_of_the_other_tab() -> void:
	var local: Dictionary = {
		"created": [_entry("custom", 1, "Mine"), _entry("custom-2", 5, "Left")]
	}
	var stored: Dictionary = {
		"created":
		[_entry("custom", 3, "Theirs"), _entry("custom-2", 2, "Right"), _entry("custom-3")]
	}
	var merged: Dictionary = Progress.merge(local, stored, 0)
	assert_eq(merged["created"].size(), 3)
	assert_eq(merged["created"][0]["name"], "Theirs")
	assert_eq(merged["created"][1]["name"], "Left")
	assert_eq(merged["created"][2]["id"], "custom-3")
	assert_eq(local["created"][0]["name"], "Mine")


func test_merge_never_goes_past_fifteen() -> void:
	var local: Array[Dictionary] = []
	for number: int in range(1, 15):
		local.append(_entry("custom" if number == 1 else "custom-%d" % number))
	var stored: Array[Dictionary] = [_entry("custom-14"), _entry("custom-15")]
	stored.append_array(local)
	assert_eq(CreatedFighters.merge(local, stored).size(), 15)


func test_reset_keeps_the_rows_with_zero_trophies_and_power_one() -> void:
	var progress: Dictionary = Progress.starting()
	progress["created"] = [_entry("custom", 2)] as Array[Dictionary]
	progress["trophies"]["custom"] = 80
	var fresh: Dictionary = Progress.reset(progress)
	assert_eq(fresh["created"], [_entry("custom", 2)])
	assert_eq(fresh["trophies"]["custom"], 0)
	assert_eq(fresh["power_levels"]["custom"], 1)
	assert_eq(fresh["selected_skins"]["custom"], "default")
	assert_eq(Progress.starting()["created"], [])
