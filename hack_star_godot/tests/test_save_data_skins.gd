extends GutTest
## The owned skins in the saved progress and the migration of older files (spec 10, S1, S9, D4).

const NOW: int = 1_764_000_000


func _progress(text: String) -> Dictionary:
	return SaveData.from_json(text, NOW)["progress"]


func test_the_owned_skins_are_written_and_read() -> void:
	var owned: Array[String] = ["blaze:lava", "luna:supernova"]
	var progress: Dictionary = {"owned_skins": owned, "selected_skins": {"blaze": "default"}}
	var loaded: Dictionary = SaveData.from_json(SaveData.to_json({}, progress, 1), NOW)
	assert_eq(loaded["progress"]["owned_skins"], owned)


func test_unknown_default_duplicate_and_wrong_type_entries_are_left_out() -> void:
	var saved: Array = [
		"blaze:lava",
		"nobody:lava",
		"blaze:galaxy",
		"blaze:default",
		"blaze:lava",
		"blaze:lava:extra",
		"blaze",
		"",
		7,
		null,
		["rocko:crystal"],
		"rocko:crystal",
	]
	var text: String = JSON.stringify(
		{"version": 3, "revision": 1, "hacks": [], "progress": {"owned_skins": saved}}
	)
	assert_eq(_progress(text)["owned_skins"], ["blaze:lava", "rocko:crystal"])


func test_a_file_with_the_field_is_taken_as_it_is() -> void:
	var text: String = (
		JSON
		. stringify(
			{
				"version": 3,
				"revision": 1,
				"hacks": [],
				"progress": {"owned_skins": [], "selected_skins": {"blaze": "lava"}},
			}
		)
	)
	assert_eq(_progress(text)["owned_skins"], [])


func test_a_version_3_file_without_the_field_owns_the_skins_it_had_chosen() -> void:
	var text: String = (
		JSON
		. stringify(
			{
				"version": 3,
				"revision": 4,
				"hacks": [],
				"progress":
				{"selected_skins": {"blaze": "lava", "rocko": "default", "luna": "galaxy"}},
			}
		)
	)
	assert_eq(_progress(text)["owned_skins"], ["blaze:lava", "luna:galaxy"])


func test_a_version_2_file_gets_its_chosen_skins_and_a_version_1_file_has_no_progress() -> void:
	var v2: String = JSON.stringify(
		{"version": 2, "hacks": [], "progress": {"selected_skins": {"turbo": "neon"}}}
	)
	assert_eq(_progress(v2)["owned_skins"], ["turbo:neon"])
	var v1: String = '{"version": 1, "hacks": [], "progress": {"selected_skins": {"turbo": "neon"}}}'
	assert_eq_deep(_progress(v1), {})


func test_the_keys_of_the_new_skins_are_known() -> void:
	var saved: Array = ["blaze:frost", "frosty:candy_floss", "pixel:gold_bot", "blaze:candy_floss"]
	var text: String = JSON.stringify(
		{"version": 3, "revision": 1, "hacks": [], "progress": {"owned_skins": saved}}
	)
	assert_eq(
		_progress(text)["owned_skins"],
		["blaze:frost", "frosty:candy_floss", "pixel:gold_bot"],
		"another fighter's skin id is left out"
	)


func test_a_wrong_type_of_the_field_counts_as_missing() -> void:
	var text: String = (
		JSON
		. stringify(
			{
				"version": 3,
				"revision": 1,
				"hacks": [],
				"progress": {"owned_skins": "blaze:lava", "selected_skins": {"rocko": "crystal"}},
			}
		)
	)
	assert_eq(_progress(text)["owned_skins"], ["rocko:crystal"])


func test_a_chosen_skin_that_does_not_exist_is_not_migrated() -> void:
	var text: String = (
		JSON
		. stringify(
			{
				"version": 3,
				"revision": 1,
				"hacks": [],
				"progress": {"selected_skins": {"blaze": "galaxy", "nobody": "lava"}},
			}
		)
	)
	assert_eq(_progress(text)["owned_skins"], [])
