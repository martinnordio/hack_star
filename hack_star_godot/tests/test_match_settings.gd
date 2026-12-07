extends GutTest


func test_defaults() -> void:
	var settings: MatchSettings = MatchSettings.new()
	assert_eq(settings.match_seconds, 120.0)
	assert_eq(settings.bot_count, 3)
	assert_eq(settings.bot_level, "easy")
	assert_eq(settings.time_up_result, "draw")
	assert_true(settings.bots_fight_each_other)
	assert_eq(settings.bush_sight, 2.5)


func test_bot_count_is_clamped_to_1_to_8() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_count = 0
	assert_eq(settings.bot_count, 1)
	settings.bot_count = 20
	assert_eq(settings.bot_count, 8)
	settings.bot_count = 5
	assert_eq(settings.bot_count, 5)


func test_easy_is_slower_and_worse_than_hard() -> void:
	var easy: Dictionary = MatchSettings.level("easy")
	var hard: Dictionary = MatchSettings.level("hard")
	assert_gt(easy["reaction"], hard["reaction"])
	assert_gt(easy["aim_error"], hard["aim_error"])
	assert_gt(easy["cooldown"], hard["cooldown"])
	assert_lt(easy["speed"], hard["speed"])


func test_an_unknown_level_gives_easy() -> void:
	assert_eq(MatchSettings.level("impossible"), MatchSettings.level("easy"))


func test_game_state_holds_new_settings_after_reset() -> void:
	GameState.match_settings.bot_count = 6
	GameState.reset()
	assert_eq(GameState.match_settings.bot_count, MatchSettings.BOT_COUNT)


func test_trophy_settings_are_clamped() -> void:
	var settings: MatchSettings = MatchSettings.new()
	assert_eq(settings.trophies_per_win, 10)
	assert_eq(settings.trophies_per_defeat, 0)
	settings.trophies_per_win = -4
	assert_eq(settings.trophies_per_win, 0)
	settings.trophies_per_defeat = 7
	assert_eq(settings.trophies_per_defeat, 0)
	settings.trophies_per_defeat = -7
	assert_eq(settings.trophies_per_defeat, -7)


func test_super_defaults() -> void:
	var settings: MatchSettings = MatchSettings.new()
	assert_eq(settings.hits_to_super, 5)
	assert_eq(settings.supers_per_hypercharge, 2)
	assert_eq(settings.hypercharge_seconds, 5.0)
	assert_eq(settings.hypercharge_boost, 0.25)
	assert_eq(settings.super_shots, 5)
	assert_eq(settings.hyper_super_shots, 7)
	assert_eq(settings.super_damage, 1.2)
	assert_eq(settings.super_range_factor, 1.3)
	assert_eq(settings.super_spread, 0.14)
	assert_eq(settings.super_shot_size, 2.0)
	assert_eq(settings.hack_charge_gain, 3.0)


func test_super_settings_are_kept_sane() -> void:
	var settings: MatchSettings = MatchSettings.new()
	settings.hits_to_super = 0
	settings.supers_per_hypercharge = -3
	settings.super_shots = 0
	settings.hyper_super_shots = 0
	assert_eq(settings.hits_to_super, 1)
	assert_eq(settings.supers_per_hypercharge, 1)
	assert_eq(settings.super_shots, 1)
	assert_eq(settings.hyper_super_shots, 1)
	settings.hypercharge_seconds = -2.0
	settings.hypercharge_boost = -1.0
	settings.super_damage = -1.0
	settings.super_range_factor = -1.0
	settings.super_spread = -1.0
	settings.super_shot_size = 0.0
	settings.hack_charge_gain = -1.0
	assert_eq(settings.hypercharge_seconds, 0.0)
	assert_eq(settings.hypercharge_boost, 0.0)
	assert_eq(settings.super_damage, 0.0)
	assert_eq(settings.super_range_factor, 0.0)
	assert_eq(settings.super_spread, 0.0)
	assert_gt(settings.super_shot_size, 0.0)
	assert_eq(settings.hack_charge_gain, 0.0)
	settings.hits_to_super = 8
	settings.hypercharge_seconds = 2.5
	assert_eq(settings.hits_to_super, 8)
	assert_eq(settings.hypercharge_seconds, 2.5)


func test_only_medium_and_hard_bots_can_hypercharge() -> void:
	assert_false(MatchSettings.level("easy")["hyper"])
	assert_true(MatchSettings.level("medium")["hyper"])
	assert_true(MatchSettings.level("hard")["hyper"])


func test_game_state_reset_restores_the_super_numbers() -> void:
	GameState.match_settings.hits_to_super = 9
	GameState.reset()
	assert_eq(GameState.match_settings.hits_to_super, MatchSettings.HITS_TO_SUPER)


func test_credit_and_bot_power_settings() -> void:
	var settings: MatchSettings = MatchSettings.new()
	assert_eq(settings.credits_per_win, 100)
	assert_eq(settings.credits_per_defeat, 20)
	assert_eq(settings.credits_per_time_up, 20)
	assert_eq(settings.bot_power, 5)
	settings.credits_per_win = -1
	settings.credits_per_defeat = -1
	settings.credits_per_time_up = -1
	assert_eq(settings.credits_per_win, 0)
	assert_eq(settings.credits_per_defeat, 0)
	assert_eq(settings.credits_per_time_up, 0)
	settings.bot_power = 0
	assert_eq(settings.bot_power, 1)
	settings.bot_power = 40
	assert_eq(settings.bot_power, 22)
	settings.bot_power = 11
	assert_eq(settings.bot_power, 11)
