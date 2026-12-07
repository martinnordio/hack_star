extends GutTest
## Teams (spec 14, D10): the people are team 0, every bot is its own team.


func _all_alive(count: int) -> Array[bool]:
	var alive: Array[bool] = []
	for i: int in count:
		alive.append(true)
	return alive


func test_the_people_are_team_0_and_each_bot_is_its_own_team() -> void:
	for humans: int in [1, 2, 3]:
		for index: int in 6:
			var expected: int = 0 if index < humans else index
			assert_eq(Teams.team_of(index, humans), expected, "%d of %d people" % [index, humans])
	assert_true(Teams.same_team(0, 2, 3))
	assert_false(Teams.same_team(0, 2, 2))
	assert_false(Teams.same_team(3, 4, 3), "two bots")
	assert_true(Teams.same_team(4, 4, 3))


func test_opponents_of_a_person_are_all_the_live_bots() -> void:
	var alive: Array[bool] = _all_alive(5)
	assert_eq(Teams.opponents(0, 3, alive, true), [3, 4] as Array[int])
	assert_eq(Teams.opponents(1, 3, alive, true), [3, 4] as Array[int])
	assert_eq(Teams.opponents(1, 3, alive, false), [3, 4] as Array[int], "whatever the setting")


func test_opponents_of_a_bot_with_and_without_bots_fighting_each_other() -> void:
	var alive: Array[bool] = _all_alive(5)
	assert_eq(Teams.opponents(3, 3, alive, true), [0, 1, 2, 4] as Array[int])
	assert_eq(Teams.opponents(3, 3, alive, false), [0, 1, 2] as Array[int])


func test_a_friends_replacement_bot_fights_the_enemy_bots_not_its_team() -> void:
	var alive: Array[bool] = _all_alive(5)
	# Fighter 1 is a friend's place taken by a bot: same index, same team.
	assert_eq(Teams.opponents(1, 3, alive, false), [3, 4] as Array[int])
	assert_false(Teams.opponents(1, 3, alive, true).has(0))
	assert_false(Teams.opponents(1, 3, alive, true).has(2))


func test_a_knocked_out_fighter_is_left_out_and_never_itself() -> void:
	var alive: Array[bool] = _all_alive(4)
	alive[3] = false
	alive[0] = false
	assert_eq(Teams.opponents(2, 3, alive, true), [] as Array[int], "no bot left")
	assert_eq(Teams.opponents(1, 1, alive, true), [2] as Array[int])
	assert_false(Teams.opponents(2, 1, alive, true).has(2))


func test_one_human_gives_the_old_rule() -> void:
	for flag: bool in [true, false]:
		for knocked: int in [-1, 2]:
			var alive: Array[bool] = _all_alive(5)
			if knocked >= 0:
				alive[knocked] = false
			for index: int in range(1, 5):
				var old: Array[int] = []
				for i: int in 5:
					if i == index or not alive[i] or (i > 0 and not flag):
						continue
					old.append(i)
				assert_eq(Teams.opponents(index, 1, alive, flag), old, "bot %d, %s" % [index, flag])


func test_enemies_left_counts_the_live_bots() -> void:
	var alive: Array[bool] = _all_alive(5)
	assert_eq(Teams.enemies_left(alive, 3), 2)
	assert_eq(Teams.enemies_left(alive, 1), 4)
	alive[3] = false
	alive[0] = false
	assert_eq(Teams.enemies_left(alive, 3), 1, "people out do not count")
