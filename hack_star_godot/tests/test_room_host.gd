extends GutTest
## What the host does with a friend's message (spec 14, D8, D17).

var _host: RoomHost


func before_each() -> void:
	ArenaLayout.use(Worlds.CANYON)
	var members: Array[Dictionary] = []
	for slot: int in 3:
		members.append(
			{"slot": slot, "fighter": "blaze", "skin": "default", "power": 5, "hyper": false}
		)
	var start: Dictionary = RoomMatch.plan_start(
		MatchSettings.new(),
		members,
		Worlds.CANYON,
		WorldSizes.SMALL,
		Fighters.ids(),
		RandomNumberGenerator.new()
	)
	_host = RoomHost.new(start)


func _msg(slot: Variant, body: Dictionary) -> Dictionary:
	var message: Dictionary = body.duplicate()
	message["type"] = "input"
	message["slot"] = slot
	return message


func test_a_move_goes_to_the_friends_own_index() -> void:
	var one: Array[Dictionary] = _host.receive(
		_msg(1.0, RoomProtocol.input_move(2.5, -3.0, 1.2)), 1.0
	)
	assert_eq(one.size(), 1)
	assert_eq(one[0]["kind"], "move")
	assert_eq(one[0]["index"], 1)
	assert_eq(one[0]["x"], 2.5)
	assert_eq(one[0]["z"], -3.0)
	assert_eq(one[0]["facing"], 1.2)
	var two: Array[Dictionary] = _host.receive(_msg(2, RoomProtocol.input_move(0.0, 0.0, 0.0)), 1.0)
	assert_eq(two[0]["index"], 2)


func test_fire_and_super_go_to_the_right_index_with_their_aim() -> void:
	var fire: Array[Dictionary] = _host.receive(
		_msg(2, RoomProtocol.input_fire(Vector2(0, -1))), 1.0
	)
	assert_eq(fire, [{"kind": "fire", "index": 2, "aim": Vector2(0, -1)}] as Array[Dictionary])
	var power: Array[Dictionary] = _host.receive(
		_msg(1.0, RoomProtocol.input_super(Vector2(0.6, 0.8))), 1.0
	)
	assert_eq(power.size(), 1)
	assert_eq(power[0]["kind"], "super")
	assert_eq(power[0]["index"], 1)
	assert_almost_eq(power[0]["aim"] as Vector2, Vector2(0.6, 0.8), Vector2(0.001, 0.001))


func test_the_hosts_slot_and_bot_slots_are_ignored() -> void:
	assert_eq(_host.receive(_msg(0, RoomProtocol.input_move(1, 1, 0)), 1.0).size(), 0, "host")
	assert_eq(_host.receive(_msg(3, RoomProtocol.input_move(1, 1, 0)), 1.0).size(), 0, "bot")
	assert_eq(_host.receive(_msg(-1, RoomProtocol.input_fire(Vector2.UP)), 1.0).size(), 0)
	assert_eq(_host.receive(RoomProtocol.input_move(1, 1, 0), 1.0).size(), 0, "no slot")
	assert_eq(_host.receive(_msg(0, RoomProtocol.input_quit()), 1.0).size(), 0, "host quit")


func test_numbers_that_are_not_numbers_are_ignored() -> void:
	assert_eq(_host.receive(_msg(1, {"x": NAN, "z": 0.0, "facing": 0.0}), 1.0).size(), 0, "NaN")
	assert_eq(_host.receive(_msg(1, {"x": INF, "z": 0.0, "facing": 0.0}), 1.0).size(), 0, "INF")
	assert_eq(_host.receive(_msg(1, {"x": "left", "z": 0.0, "facing": 0.0}), 1.0).size(), 0)
	assert_eq(_host.receive(_msg(1, {"x": 1.0}), 1.0).size(), 0, "no z")
	assert_eq(_host.receive(_msg(1, {"fire": [NAN, 1.0]}), 1.0).size(), 0)
	assert_eq(_host.receive(_msg(1, {"fire": "up"}), 1.0).size(), 0)
	assert_eq(_host.receive(_msg(1, {"super": [1.0]}), 1.0).size(), 0, "one number")
	assert_eq(_host.receive(_msg(1, {"fire": [0.0, 0.0]}), 1.0).size(), 0, "no direction")
	assert_eq(_host.receive(_msg("1", RoomProtocol.input_move(0, 0, 0)), 1.0).size(), 0)
	assert_eq(_host.receive({"type": "state"}, 1.0).size(), 0, "another type")


func test_a_position_outside_the_arena_is_brought_inside() -> void:
	var bounds: Rect2 = ArenaLayout.bounds()
	var commands: Array[Dictionary] = _host.receive(
		_msg(1, RoomProtocol.input_move(500.0, -500.0, 0.0)), 1.0
	)
	assert_eq(commands[0]["x"], bounds.end.x)
	assert_eq(commands[0]["z"], bounds.position.y)


func test_quit_and_left_give_one_takeover_and_then_nothing() -> void:
	assert_true(_host.is_remote(1))
	var quit: Array[Dictionary] = _host.receive(_msg(1, RoomProtocol.input_quit()), 1.0)
	assert_eq(quit, [{"kind": "takeover", "index": 1}] as Array[Dictionary])
	assert_false(_host.is_remote(1))
	assert_true(_host.is_remote(2), "the other friend")
	assert_eq(_host.receive(_msg(1, RoomProtocol.input_move(1, 1, 0)), 2.0).size(), 0)
	assert_eq(_host.receive({"type": "left", "slot": 1}, 2.0).size(), 0, "left after quit")
	var left: Array[Dictionary] = _host.receive({"type": "left", "slot": 2}, 3.0)
	assert_eq(left, [{"kind": "takeover", "index": 2}] as Array[Dictionary])
	assert_eq(_host.receive({"type": "left", "slot": 2}, 3.0).size(), 0, "left twice")
	assert_eq(_host.receive({"type": "left", "slot": 0}, 3.0).size(), 0, "the host's slot")
	assert_false(_host.is_remote(0))
	assert_false(_host.is_remote(3), "a bot")


func test_wants_position_around_a_dash() -> void:
	assert_true(_host.wants_position(1, false, 1.0), "never dashed")
	assert_false(_host.wants_position(1, true, 2.0), "dashing")
	assert_false(_host.wants_position(1, false, 2.1), "just after")
	assert_false(_host.wants_position(1, false, 2.29), "still in the 0.3 s")
	assert_true(_host.wants_position(1, false, 2.31), "after 0.3 s")
	assert_true(_host.wants_position(2, false, 2.1), "another fighter")
