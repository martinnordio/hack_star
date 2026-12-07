extends GutTest
## The match settings in the saved progress (spec 11, S3, D6).

const NOW: int = 1_764_000_000


func _progress_with(settings: Variant) -> Dictionary:
	var text: String = JSON.stringify(
		{"version": 3, "revision": 1, "hacks": [], "progress": {"settings": settings}}
	)
	return SaveData.from_json(text, NOW)["progress"]


func test_the_settings_are_written_and_read() -> void:
	var settings: Dictionary = {"bot_level": "hard", "bot_count": 5}
	var text: String = SaveData.to_json({}, {"settings": settings}, 1)
	assert_eq(SaveData.from_json(text, NOW)["progress"]["settings"], settings)


func test_a_version_3_file_from_before_has_no_settings() -> void:
	var text: String = '{"version": 3, "revision": 2, "hacks": [], "progress": {"credits": 5}}'
	var progress: Dictionary = SaveData.from_json(text, NOW)["progress"]
	assert_false(progress.has("settings"))
	assert_eq(progress["credits"], 5)


func test_a_version_2_file_has_no_settings() -> void:
	var text: String = '{"version": 2, "hacks": [], "progress": {"credits": 5}}'
	var progress: Dictionary = SaveData.from_json(text, NOW)["progress"]
	assert_false(progress.has("settings"))
	assert_eq(progress["credits"], 5)


func test_an_unknown_level_is_left_out_and_the_count_stays() -> void:
	var settings: Dictionary = _progress_with({"bot_level": "insane", "bot_count": 4})["settings"]
	assert_eq(settings, {"bot_count": 4})


func test_a_count_out_of_range_or_not_whole_is_left_out_and_the_level_stays() -> void:
	for count: Variant in [0, 6, -1, 2.5, "3", null, [3], true]:
		var settings: Dictionary = _progress_with({"bot_level": "medium", "bot_count": count})["settings"]
		assert_eq(settings, {"bot_level": "medium"}, "count %s" % [count])


func test_a_whole_number_written_as_a_float_is_read_as_an_int() -> void:
	var text: String = (
		'{"version": 3, "revision": 1, "hacks": [],'
		+ ' "progress": {"settings": {"bot_level": "easy", "bot_count": 4.0}}}'
	)
	var settings: Dictionary = SaveData.from_json(text, NOW)["progress"]["settings"]
	assert_eq(settings["bot_count"], 4)
	assert_true(settings["bot_count"] is int)


func test_settings_that_are_not_a_dictionary_are_left_out() -> void:
	for settings: Variant in ["hard", 3, ["hard", 3], null, true]:
		assert_false(_progress_with(settings).has("settings"), "settings %s" % [settings])


func test_a_dictionary_without_a_valid_field_is_left_out() -> void:
	assert_false(_progress_with({"bot_level": 7, "bot_count": 99}).has("settings"))
	assert_false(_progress_with({}).has("settings"))
