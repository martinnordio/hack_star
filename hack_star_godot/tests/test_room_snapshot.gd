extends GutTest
## The host's snapshot message (spec 14, D7).


func _view(fighter_count: int = 4, shot_count: int = 3) -> Dictionary:
	var fighters: Array[Dictionary] = []
	for i: int in fighter_count:
		(
			fighters
			. append(
				{
					"x": 1.234 + i,
					"z": -2.345 - i,
					"facing": 0.5 * i,
					"health": 3000 - 100 * i,
					"out": i == 3,
					"charge": 0.25,
					"hyper_charge": 0.1,
					"hyper_left": 0.0,
					"dash": i == 1,
				}
			)
		)
	var shots: Array[Dictionary] = []
	for i: int in shot_count:
		(
			shots
			. append(
				{
					"id": 10 + i,
					"owner": i % fighter_count,
					"x": 3.0 + i,
					"z": 4.0,
					"dx": 1.0,
					"dz": 0.0,
					"speed": 14.0,
					"range": 8.0,
					"size": 1.0,
					"travelled": 1.5,
				}
			)
		)
	var alive: Array[int] = []
	for i: int in fighter_count:
		alive.append(0 if i == 3 else 1)
	return {
		"seq": 7,
		"m":
		{
			"phase": int(Match.Phase.FIGHT),
			"elapsed": 12.5,
			"overtime": false,
			"result": int(Match.Result.NONE),
			"place": 0,
			"alive": alive,
		},
		"fighters": fighters,
		"shots": shots,
	}


## What the friend gets from the server: the JSON text parsed again (whole numbers become floats).
func _over_the_wire(message: Dictionary) -> Dictionary:
	return RoomProtocol.parse(JSON.stringify(message))


func test_a_snapshot_round_trips_through_json() -> void:
	var message: Dictionary = RoomSnapshot.encode(_view())
	assert_eq(message["type"], "state")
	assert_eq(message["v"], RoomProtocol.VERSION)
	var snapshot: Dictionary = RoomSnapshot.decode(_over_the_wire(message), 4)
	assert_false(snapshot.is_empty())
	assert_eq(snapshot["seq"], 7)
	assert_eq(snapshot["m"]["phase"], int(Match.Phase.FIGHT))
	assert_almost_eq(float(snapshot["m"]["elapsed"]), 12.5, 0.001)
	assert_eq(snapshot["m"]["overtime"], false)
	assert_eq(snapshot["m"]["alive"], [1, 1, 1, 0])
	assert_eq(snapshot["fighters"].size(), 4)
	assert_eq(snapshot["fighters"][2]["health"], 2800)
	assert_true(snapshot["fighters"][2]["health"] is int)
	assert_true(snapshot["fighters"][3]["out"])
	assert_false(snapshot["fighters"][0]["out"])
	assert_true(snapshot["fighters"][1]["dash"])
	assert_eq(snapshot["shots"].size(), 3)
	assert_eq(snapshot["shots"][1]["id"], 11)
	assert_true(snapshot["shots"][1]["id"] is int)
	assert_almost_eq(float(snapshot["shots"][1]["x"]), 4.0, 0.001)
	assert_almost_eq(float(snapshot["shots"][1]["travelled"]), 1.5, 0.001)


func test_numbers_are_rounded_to_two_decimals_and_the_meters_to_three() -> void:
	var view: Dictionary = _view()
	view["fighters"][0]["x"] = 1.23456
	view["fighters"][0]["charge"] = 0.123456
	view["shots"][0]["z"] = -7.8999
	var message: Dictionary = RoomSnapshot.encode(view)
	assert_almost_eq(float(message["f"][0][0]), 1.23, 0.00001)
	assert_almost_eq(float(message["f"][0][5]), 0.123, 0.00001)
	assert_almost_eq(float(message["s"][0][3]), -7.9, 0.00001)


func test_every_kind_of_broken_message_gives_an_empty_snapshot() -> void:
	var good: Dictionary = _over_the_wire(RoomSnapshot.encode(_view()))
	assert_false(RoomSnapshot.decode(good, 4).is_empty())
	assert_true(RoomSnapshot.decode(good, 5).is_empty(), "other fighter count")
	var broken: Dictionary = good.duplicate(true)
	broken["v"] = 2
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "version")
	broken = good.duplicate(true)
	broken.erase("v")
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "no version")
	for part: String in ["seq", "m", "f", "s"]:
		broken = good.duplicate(true)
		broken.erase(part)
		assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "missing " + part)
	broken = good.duplicate(true)
	broken["f"][1] = [1.0, 2.0]
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "short fighter row")
	broken = good.duplicate(true)
	broken["f"].pop_back()
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "three rows for four fighters")
	broken = good.duplicate(true)
	broken["s"][0] = [1.0]
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "short shot row")
	broken = good.duplicate(true)
	broken["f"][0][0] = NAN
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "NaN")
	broken = good.duplicate(true)
	broken["s"][2][2] = INF
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "infinity")
	broken = good.duplicate(true)
	broken["f"][0][3] = -1.0
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "negative health")
	broken = good.duplicate(true)
	broken["f"][0][0] = "x"
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "a text for a number")
	broken = good.duplicate(true)
	broken["m"]["alive"] = [1, 1]
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "wrong alive length")
	broken = good.duplicate(true)
	broken["m"]["overtime"] = "no"
	assert_true(RoomSnapshot.decode(broken, 4).is_empty(), "overtime not a boolean")
	assert_true(RoomSnapshot.decode({}, 4).is_empty())


func test_more_than_the_most_shots_is_refused_and_the_most_is_accepted() -> void:
	var full: Dictionary = _over_the_wire(RoomSnapshot.encode(_view(4, RoomSnapshot.MAX_SHOTS)))
	assert_eq(RoomSnapshot.decode(full, 4)["shots"].size(), RoomSnapshot.MAX_SHOTS)
	var too_many: Dictionary = _over_the_wire(
		RoomSnapshot.encode(_view(4, RoomSnapshot.MAX_SHOTS + 1))
	)
	assert_true(RoomSnapshot.decode(too_many, 4).is_empty())


func test_the_biggest_legal_message_is_far_under_the_servers_limit() -> void:
	var text: String = JSON.stringify(RoomSnapshot.encode(_view(9, RoomSnapshot.MAX_SHOTS)))
	assert_lt(text.length(), 8192)
	assert_lt(text.length() * 8, RoomProtocol.MAX_MESSAGE)
