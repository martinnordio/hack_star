extends GutTest


func test_defaults() -> void:
	var settings: MatchSettings = MatchSettings.new()
	assert_eq(settings.bot_level, "easy")
	assert_eq(settings.bot_count, 3)
	assert_eq(settings.match_seconds, 120.0)
	assert_eq(settings.overtime_seconds, 60.0)
	assert_true(settings.overtime_removes_cover)
	assert_eq(MatchSettings.MAX_SETTINGS_BOTS, 5)


func test_overtime_seconds_is_never_negative() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.overtime_seconds = -5.0
	assert_eq(settings.overtime_seconds, 0.0)
	settings.overtime_seconds = 30.0
	assert_eq(settings.overtime_seconds, 30.0)


func test_level_ids_are_in_order() -> void:
	assert_eq(MatchSettings.level_ids(), ["easy", "medium", "hard"] as Array[String])


func test_summary_for_every_level_and_count() -> void:
	var settings: MatchSettings = MatchSettings.new()
	assert_eq(settings.summary(), "Easy · 3 bots")
	settings.bot_count = 1
	assert_eq(settings.summary(), "Easy · 1 bot")
	settings.bot_level = "medium"
	assert_eq(settings.summary(), "Medium · 1 bot")
	settings.bot_level = "hard"
	settings.bot_count = 3
	assert_eq(settings.summary(), "Hard · 3 bots")


func test_chosen_and_apply_chosen_round_trip() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = "hard"
	settings.bot_count = 5
	var saved: Dictionary = settings.chosen()
	assert_eq(saved, {"bot_level": "hard", "bot_count": 5})
	var other: MatchSettings = MatchSettings.new()
	other.apply_chosen(saved)
	assert_eq(other.bot_level, "hard")
	assert_eq(other.bot_count, 5)


func test_apply_chosen_sets_only_the_keys_present() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.apply_chosen({"bot_level": "medium"})
	assert_eq(settings.bot_level, "medium")
	assert_eq(settings.bot_count, 3)
	settings.apply_chosen({"bot_count": 2})
	assert_eq(settings.bot_level, "medium")
	assert_eq(settings.bot_count, 2)
	settings.apply_chosen({})
	assert_eq(settings.chosen(), {"bot_level": "medium", "bot_count": 2})


func test_apply_chosen_ignores_wrong_values() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = "hard"
	settings.bot_count = 4
	for level_value: Variant in ["impossible", "", 3, null]:
		settings.apply_chosen({"bot_level": level_value})
		assert_eq(settings.bot_level, "hard")
	for count_value: Variant in [0, 6, 8, -1, "3", 2.5, null]:
		settings.apply_chosen({"bot_count": count_value})
		assert_eq(settings.bot_count, 4)


func test_the_three_levels_pay_the_same() -> void:
	var results: Array[Match.Result] = [
		Match.Result.NONE, Match.Result.VICTORY, Match.Result.DEFEAT, Match.Result.TIME_UP
	]
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = "easy"
	for result: Match.Result in results:
		var credits: int = Economy.credits_for(result, settings)
		var trophies: int = Trophies.change_for(result, settings)
		for level_id: String in ["medium", "hard"]:
			var other: MatchSettings = MatchSettings.new()
			other.bot_level = level_id
			assert_eq(Economy.credits_for(result, other), credits, "credits %s" % level_id)
			assert_eq(Trophies.change_for(result, other), trophies, "trophies %s" % level_id)
