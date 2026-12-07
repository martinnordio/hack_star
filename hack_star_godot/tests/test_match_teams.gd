extends GutTest
## The match with a team of people (spec 14, D10) and the state a friend copies (D15).

var _settings: MatchSettings


func before_each() -> void:
	_settings = MatchSettings.new()


func _fighting(fighter_count: int, humans: int) -> Match:
	var match_state: Match = Match.new(_settings, fighter_count, humans)
	match_state.advance(float(_settings.countdown_seconds))
	return match_state


func test_the_match_goes_on_while_one_person_is_left() -> void:
	var match_state: Match = _fighting(4, 3)
	match_state.knock_out(0)
	match_state.knock_out(1)
	assert_eq(match_state.phase, Match.Phase.FIGHT)
	assert_eq(match_state.result, Match.Result.NONE)
	assert_true(match_state.can_act())


func test_a_defeat_when_all_three_are_out_with_the_place_after_the_bots_left() -> void:
	var match_state: Match = _fighting(4, 3)
	match_state.knock_out(2)
	match_state.knock_out(0)
	match_state.knock_out(1)
	assert_eq(match_state.phase, Match.Phase.OVER)
	assert_eq(match_state.result, Match.Result.DEFEAT)
	assert_eq(match_state.place, 2, "one bot left")


func test_a_defeat_with_two_bots_left_is_place_3() -> void:
	var match_state: Match = _fighting(5, 3)
	for index: int in 3:
		match_state.knock_out(index)
	assert_eq(match_state.place, 3)


func test_a_victory_when_the_bot_is_out_even_with_people_down() -> void:
	var match_state: Match = _fighting(4, 3)
	match_state.knock_out(1)
	match_state.knock_out(2)
	match_state.knock_out(3)
	assert_eq(match_state.result, Match.Result.VICTORY)
	assert_eq(match_state.place, 1)


func test_people_knocked_out_after_the_bots_changes_nothing() -> void:
	var match_state: Match = _fighting(4, 3)
	match_state.knock_out(3)
	match_state.knock_out(0)
	assert_eq(match_state.result, Match.Result.VICTORY, "the match was already over")


func test_two_bots_are_both_needed_for_a_victory() -> void:
	var match_state: Match = _fighting(5, 2)
	match_state.knock_out(2)
	match_state.knock_out(3)
	assert_eq(match_state.phase, Match.Phase.FIGHT)
	match_state.knock_out(4)
	assert_eq(match_state.result, Match.Result.VICTORY)


func test_the_time_up_draw_with_a_team() -> void:
	var match_state: Match = _fighting(4, 3)
	match_state.knock_out(0)
	match_state.advance(_settings.match_seconds + _settings.overtime_seconds + 1.0)
	assert_eq(match_state.phase, Match.Phase.OVER)
	assert_eq(match_state.result, Match.Result.TIME_UP)
	assert_eq(match_state.place, 0)


func test_one_human_is_unchanged() -> void:
	var lost: Match = _fighting(4, 1)
	lost.knock_out(1)
	lost.knock_out(0)
	assert_eq(lost.result, Match.Result.DEFEAT)
	assert_eq(lost.place, 3)
	var won: Match = Match.new(_settings, 4)
	assert_eq(won.humans, 1, "the default")
	won.knock_out(1)
	won.knock_out(2)
	won.knock_out(3)
	assert_eq(won.result, Match.Result.VICTORY)


func test_the_number_of_people_is_kept_between_one_and_the_fighters() -> void:
	assert_eq(Match.new(_settings, 4, 0).humans, 1)
	assert_eq(Match.new(_settings, 4, 9).humans, 4)


func test_restore_gives_the_same_texts_at_every_moment() -> void:
	var moments: Array[float] = [0.0, 1.2, 2.9, 3.0, 3.3, 3.8, 60.0, 119.5, 123.0, 125.0, 175.0]
	var host: Match = Match.new(_settings, 4, 2)
	var seen_overtime: bool = false
	var elapsed: float = 0.0
	for moment: float in moments:
		host.advance(moment - elapsed)
		elapsed = moment
		var friend: Match = Match.new(_settings, 4, 2)
		friend.restore(_through_json(host.view_state()))
		_assert_same_texts(host, friend, "at %.1f s" % moment)
		seen_overtime = seen_overtime or host.in_overtime
	assert_true(seen_overtime, "the moments include overtime")
	host.advance(100.0)
	var ended: Match = Match.new(_settings, 4, 2)
	ended.restore(_through_json(host.view_state()))
	_assert_same_texts(host, ended, "at the end")
	assert_eq(ended.phase, Match.Phase.OVER)
	assert_eq(ended.result, host.result)


func test_restore_copies_who_is_out_the_result_and_the_place() -> void:
	var host: Match = _fighting(5, 3)
	host.knock_out(4)
	host.knock_out(1)
	host.knock_out(0)
	host.knock_out(2)
	var friend: Match = Match.new(_settings, 5, 3)
	friend.restore(_through_json(host.view_state()))
	assert_eq(friend.result, Match.Result.DEFEAT)
	assert_eq(friend.place, host.place)
	assert_eq(friend.fighters_left(), 1)
	for index: int in 5:
		assert_eq(friend.is_alive(index), host.is_alive(index), "fighter %d" % index)


func test_restore_checks_and_clamps_the_values() -> void:
	var friend: Match = Match.new(_settings, 4, 2)
	(
		friend
		. restore(
			{
				"phase": 9,
				"elapsed": -5.0,
				"overtime": "yes",
				"result": -2,
				"place": 99,
				"alive": [1, 0, 1],
			}
		)
	)
	assert_eq(friend.phase, Match.Phase.COUNTDOWN, "a bad phase is ignored")
	assert_eq(friend.result, Match.Result.NONE, "a bad result is ignored")
	assert_false(friend.in_overtime, "a text is not a flag")
	assert_eq(friend.countdown_text(), "3", "elapsed time never below 0")
	assert_eq(friend.place, 4, "a place is at most the number of fighters")
	assert_eq(friend.fighters_left(), 4, "a list of the wrong length is ignored")
	friend.restore({"elapsed": INF})
	assert_eq(friend.countdown_text(), "3", "an infinite time is ignored")
	friend.restore({"phase": 1, "elapsed": 1.0e9})
	assert_eq(friend.timer_text(), "0:00", "a huge time is clamped")
	friend.restore({})
	assert_eq(friend.timer_text(), "0:00", "an empty state changes nothing")


func _through_json(state: Dictionary) -> Dictionary:
	var parsed: Variant = JSON.parse_string(JSON.stringify(state))
	return parsed as Dictionary


func _assert_same_texts(host: Match, friend: Match, label: String) -> void:
	assert_eq(friend.countdown_text(), host.countdown_text(), "countdown %s" % label)
	assert_eq(friend.timer_text(), host.timer_text(), "timer %s" % label)
	assert_eq(friend.timer_red(), host.timer_red(), "red timer %s" % label)
	assert_eq(friend.overtime_banner_text(), host.overtime_banner_text(), "banner %s" % label)
	assert_eq(friend.fighters_left(), host.fighters_left(), "fighters left %s" % label)
	assert_eq(friend.cover_gone(), host.cover_gone(), "cover %s" % label)
	assert_eq(friend.can_act(), host.can_act(), "can act %s" % label)
