extends GutTest
## Overtime in the match flow (spec 11, D3 and D4): `Match` decides it all without a scene.

var _settings: MatchSettings


func before_each() -> void:
	_settings = MatchSettings.new()


func _fighting(fighter_count: int = 4) -> Match:
	var match_state: Match = Match.new(_settings, fighter_count)
	match_state.advance(_settings.countdown_seconds)
	return match_state


func _in_overtime(fighter_count: int = 4) -> Match:
	var match_state: Match = _fighting(fighter_count)
	match_state.advance(_settings.match_seconds)
	return match_state


func test_no_overtime_before_the_time_is_up() -> void:
	var match_state: Match = _fighting()
	match_state.advance(_settings.match_seconds - 0.5)
	assert_false(match_state.in_overtime)
	assert_false(match_state.cover_gone())
	assert_eq(match_state.overtime_banner_text(), "")
	assert_eq(match_state.phase, Match.Phase.FIGHT)


func test_overtime_starts_when_the_time_is_up_with_bots_in() -> void:
	var match_state: Match = _in_overtime()
	assert_true(match_state.in_overtime)
	assert_eq(match_state.phase, Match.Phase.FIGHT)
	assert_eq(match_state.result, Match.Result.NONE)
	assert_true(match_state.can_act())
	assert_eq(match_state.timer_text(), "1:00")
	match_state.advance(1.0)
	assert_eq(match_state.timer_text(), "0:59")
	assert_false(match_state.timer_red())


func test_the_timer_turns_red_in_the_last_ten_seconds_of_overtime() -> void:
	var match_state: Match = _in_overtime()
	match_state.advance(50.0)
	assert_eq(match_state.timer_text(), "0:10")
	assert_true(match_state.timer_red())


func test_the_banner_shows_for_two_seconds_only() -> void:
	var match_state: Match = _in_overtime()
	assert_eq(match_state.overtime_banner_text(), "OVERTIME!")
	match_state.advance(Match.OVERTIME_BANNER_SECONDS - 0.1)
	assert_eq(match_state.overtime_banner_text(), "OVERTIME!")
	match_state.advance(0.2)
	assert_eq(match_state.overtime_banner_text(), "")


func test_the_cover_is_gone_in_overtime_unless_the_setting_is_off() -> void:
	assert_true(_in_overtime().cover_gone())
	_settings.overtime_removes_cover = false
	var kept: Match = _in_overtime()
	assert_true(kept.in_overtime)
	assert_false(kept.cover_gone())


func test_the_last_bot_out_in_overtime_is_a_victory() -> void:
	var match_state: Match = _in_overtime()
	match_state.knock_out(1)
	match_state.knock_out(2)
	assert_eq(match_state.phase, Match.Phase.FIGHT)
	match_state.knock_out(3)
	assert_eq(match_state.result, Match.Result.VICTORY)
	assert_eq(match_state.place, 1)


func test_the_player_out_in_overtime_is_a_defeat_with_its_place() -> void:
	var match_state: Match = _in_overtime()
	match_state.knock_out(3)
	match_state.knock_out(0)
	assert_eq(match_state.result, Match.Result.DEFEAT)
	assert_eq(match_state.place, 3)


func test_overtime_ending_with_bots_in_is_a_draw() -> void:
	var match_state: Match = _in_overtime()
	match_state.advance(_settings.overtime_seconds - 0.5)
	assert_eq(match_state.phase, Match.Phase.FIGHT)
	match_state.advance(0.5)
	assert_eq(match_state.phase, Match.Phase.OVER)
	assert_eq(match_state.result, Match.Result.TIME_UP)
	assert_eq(match_state.place, 0)
	assert_eq(match_state.timer_text(), "0:00")
	assert_eq(match_state.overtime_banner_text(), "")


func test_overtime_ending_as_a_defeat_when_time_up_counts_as_one() -> void:
	_settings.time_up_result = MatchSettings.TIME_UP_DEFEAT
	var match_state: Match = _in_overtime()
	match_state.advance(_settings.overtime_seconds)
	assert_eq(match_state.result, Match.Result.DEFEAT)


func test_no_overtime_gives_the_old_time_up() -> void:
	_settings.overtime_seconds = 0.0
	var match_state: Match = _in_overtime()
	assert_false(match_state.in_overtime)
	assert_eq(match_state.result, Match.Result.TIME_UP)
	assert_false(match_state.cover_gone())


func test_one_big_advance_ends_the_match() -> void:
	var match_state: Match = _fighting()
	match_state.advance(500.0)
	assert_eq(match_state.result, Match.Result.TIME_UP)
	assert_true(match_state.in_overtime, "it went through the overtime")


func test_a_draw_after_overtime_gives_no_trophies_and_20_credits() -> void:
	assert_eq(Trophies.change_for(Match.Result.TIME_UP, _settings), 0)
	assert_eq(Economy.credits_for(Match.Result.TIME_UP, _settings), 20)
