extends GutTest

const ROOMS_PY: String = "../server/src/hack_star_server/rooms.py"
const FIGHTERS_PY: String = "../server/src/hack_star_server/fighters.py"


func _round_trip(message: Dictionary) -> Dictionary:
	return RoomProtocol.parse(JSON.stringify(message))


func _member(fighter_id: String = "luna") -> Dictionary:
	return RoomProtocol.member_for(fighter_id, "default", 7, true)


func test_create_and_join_survive_json() -> void:
	var created: Dictionary = _round_trip(RoomProtocol.create(_member()))
	assert_eq(created["type"], "create")
	assert_eq(created["member"]["fighter"], "luna")
	assert_eq(created["member"]["power"], 7.0)
	assert_eq(RoomProtocol.whole(created["member"]["power"]), 7)
	assert_true(created["member"]["hyper"])
	var joined: Dictionary = _round_trip(RoomProtocol.join("abcd", _member("rocko")))
	assert_eq(joined["type"], "join")
	assert_eq(joined["code"], "abcd")
	assert_eq(joined["member"]["fighter"], "rocko")


func test_a_member_has_only_the_four_fields_the_server_knows() -> void:
	var extra: Dictionary = {"fighter": "luna", "skin": "galaxy", "power": 3, "slot": 2, "x": 1}
	var member: Dictionary = RoomProtocol.create(extra)["member"]
	assert_eq(member.keys().size(), 4)
	assert_eq(member["skin"], "galaxy")


func test_start_and_lobby_carry_the_type_and_the_version() -> void:
	var info: Dictionary = {"world": "canyon", "fighters": [], "type": "other", "v": 9}
	var started: Dictionary = _round_trip(RoomProtocol.start(info))
	assert_eq(started["type"], "start")
	assert_eq(RoomProtocol.whole(started["v"]), RoomProtocol.VERSION)
	assert_eq(started["world"], "canyon")
	assert_eq(info["type"], "other", "the plan is not changed")
	assert_eq(_round_trip(RoomProtocol.lobby()), {"type": "lobby"})


func test_the_four_inputs_survive_json() -> void:
	var moved: Dictionary = _round_trip(RoomProtocol.input_move(1.234, -5.0, 0.5))
	assert_eq(moved["type"], "input")
	assert_almost_eq(float(moved["x"]), 1.23, 0.0001)
	assert_eq(moved["z"], -5.0)
	assert_eq(moved["facing"], 0.5)
	var fired: Dictionary = _round_trip(RoomProtocol.input_fire(Vector2(0.6, -0.8)))
	assert_eq(fired["fire"], [0.6, -0.8])
	var used: Dictionary = _round_trip(RoomProtocol.input_super(Vector2(1, 0)))
	assert_eq(used["super"], [1.0, 0.0])
	assert_eq(_round_trip(RoomProtocol.input_quit())["quit"], true)


func test_parse_gives_a_message_only_for_an_object_with_a_text_type() -> void:
	assert_eq(RoomProtocol.parse("{"), {})
	assert_eq(RoomProtocol.parse(""), {})
	assert_eq(RoomProtocol.parse("[1, 2]"), {})
	assert_eq(RoomProtocol.parse("42"), {})
	assert_eq(RoomProtocol.parse('"input"'), {})
	assert_eq(RoomProtocol.parse('{"x": 1}'), {})
	assert_eq(RoomProtocol.parse('{"type": 3}'), {})
	assert_eq(RoomProtocol.parse('{"type": "room", "code": "ABCD"}')["code"], "ABCD")


func test_parse_refuses_a_text_over_the_limit() -> void:
	var filler: String = "x".repeat(RoomProtocol.MAX_MESSAGE)
	assert_eq(RoomProtocol.parse('{"type": "state", "pad": "%s"}' % filler), {})


func test_whole_takes_numbers_and_gives_the_fallback_for_anything_else() -> void:
	assert_eq(RoomProtocol.whole(3), 3)
	assert_eq(RoomProtocol.whole(3.0), 3)
	assert_eq(RoomProtocol.whole(2.6), 3)
	assert_eq(RoomProtocol.whole("3", 9), 9)
	assert_eq(RoomProtocol.whole(null, 4), 4)
	assert_eq(RoomProtocol.whole(true, 5), 5)
	assert_eq(RoomProtocol.whole(INF, 6), 6)
	assert_eq(RoomProtocol.whole(NAN, 7), 7)


func test_every_fighter_and_skin_goes_over_the_wire_and_back() -> void:
	assert_eq(Fighters.ids().size(), 20)
	for fighter_id: String in Fighters.ids():
		var fighter: Dictionary = Fighters.get_fighter(fighter_id)
		for skin: Dictionary in fighter["skins"]:
			var skin_id: String = skin["id"]
			var member: Dictionary = RoomProtocol.member_for(fighter_id, skin_id, 5, false)
			var label: String = "%s:%s" % [fighter_id, skin_id]
			assert_true(member["fighter"] in RoomProtocol.SERVER_FIGHTERS, label)
			assert_lte((member["skin"] as String).length(), RoomProtocol.MAX_FIGHTER_LENGTH, label)
			assert_lte(
				(member["fighter"] as String).length(), RoomProtocol.MAX_FIGHTER_LENGTH, label
			)
			var seat: Dictionary = _round_trip({"type": "room", "members": [member]})["members"][0]
			var back: Dictionary = RoomProtocol.member_from_wire(seat)
			assert_eq(back["fighter"], fighter_id, label)
			assert_eq(back["skin"], skin_id, label)
			assert_eq(back["power"], 5, label)


func test_known_fighters_travel_as_they_are_and_the_others_as_the_stand_in() -> void:
	var known: Dictionary = RoomProtocol.member_for("kira", "sakura", 3, false)
	assert_eq(known["fighter"], "kira")
	assert_eq(known["skin"], "sakura")
	var flarekid: Dictionary = RoomProtocol.member_for("flarekid", "default", 3, false)
	assert_eq(flarekid["fighter"], RoomProtocol.STAND_IN)
	assert_eq(flarekid["skin"], "flarekid:default")
	var longest: Dictionary = RoomProtocol.member_for("beatbolt2", "default", 3, false)
	assert_eq(longest["skin"], "beatbolt2:default")


func test_power_is_clamped_from_1_to_22() -> void:
	assert_eq(RoomProtocol.member_for("blaze", "default", 0, false)["power"], 1)
	assert_eq(RoomProtocol.member_for("blaze", "default", -4, false)["power"], 1)
	assert_eq(RoomProtocol.member_for("blaze", "default", 22, false)["power"], 22)
	assert_eq(RoomProtocol.member_for("blaze", "default", 23, false)["power"], 22)
	var wire: Dictionary = {"fighter": "blaze", "skin": "default", "power": 0.0}
	assert_eq(RoomProtocol.member_from_wire(wire)["power"], 1)
	wire["power"] = 23.0
	assert_eq(RoomProtocol.member_from_wire(wire)["power"], 22)
	wire["power"] = "many"
	assert_eq(RoomProtocol.member_from_wire(wire)["power"], 1)


func test_an_unknown_fighter_or_skin_comes_back_as_blaze_or_default() -> void:
	var unknown: Dictionary = RoomProtocol.member_for("nobody", "shiny", 4, false)
	assert_eq(unknown["fighter"], "blaze")
	assert_eq(unknown["skin"], "default")
	var bad_skin: Dictionary = RoomProtocol.member_for("luna", "shiny", 4, false)
	assert_eq(bad_skin["fighter"], "luna")
	assert_eq(bad_skin["skin"], "default")
	var from_server: Dictionary = RoomProtocol.member_from_wire(
		{"fighter": "nobody", "skin": "default", "power": 3.0}
	)
	assert_eq(from_server["fighter"], "blaze", "an id the game does not know")
	assert_eq(from_server["skin"], "default")
	var marina: Dictionary = RoomProtocol.member_from_wire(
		{"fighter": "marina", "skin": "default", "power": 3.0}
	)
	assert_eq(marina["fighter"], "marina", "a new fighter is known since spec 15")
	var stand_in: Dictionary = RoomProtocol.member_from_wire(
		{"fighter": "blaze", "skin": "nobody:default", "power": 3.0}
	)
	assert_eq(stand_in["fighter"], "blaze")
	assert_eq(stand_in["skin"], "default")
	var bad_real_skin: Dictionary = RoomProtocol.member_from_wire(
		{"fighter": "blaze", "skin": "echo:shiny", "power": 3.0}
	)
	assert_eq(bad_real_skin["fighter"], "echo")
	assert_eq(bad_real_skin["skin"], "default")
	var empty: Dictionary = RoomProtocol.member_from_wire({})
	assert_eq(empty["fighter"], "blaze")
	assert_eq(empty["skin"], "default")
	assert_eq(empty["power"], 1)
	assert_false(empty["hyper"])
	assert_false(empty.has("slot"))


func test_a_seat_keeps_its_slot_and_hypercharge() -> void:
	var seat: Dictionary = {
		"slot": 2.0, "fighter": "luna", "skin": "galaxy", "power": 9.0, "hyper": true
	}
	var member: Dictionary = RoomProtocol.member_from_wire(seat)
	assert_eq(member["slot"], 2)
	assert_eq(member["power"], 9)
	assert_true(member["hyper"])


func test_every_reason_has_its_own_text() -> void:
	var seen: Array[String] = []
	for reason: String in RoomProtocol.REASONS:
		var text: String = RoomProtocol.error_text(reason)
		assert_ne(text, RoomProtocol.error_text("nonsense"), reason)
		if reason not in ["too-big", "bad-message"]:
			assert_false(text in seen, "%s has its own text" % reason)
		seen.append(text)
	assert_eq(RoomProtocol.error_text("no-room"), "No room with that code")
	assert_eq(RoomProtocol.error_text("full"), "The room is full")
	assert_eq(RoomProtocol.error_text("started"), "The match has already started")


func test_the_reasons_cover_the_ones_the_server_sends() -> void:
	var source: String = _read(ROOMS_PY)
	if source.is_empty():
		pending("server/src/hack_star_server/rooms.py is not next to the project")
		return
	var sent: Array[String] = []
	var errors: RegEx = RegEx.create_from_string('error\\(socket, "([a-z-]+)"\\)')
	for found: RegExMatch in errors.search_all(source):
		sent.append(found.get_string(1))
	assert_gt(sent.size(), 5)
	for reason: String in sent:
		assert_true(reason in RoomProtocol.REASONS, "%s has a text" % reason)


func test_the_constants_equal_the_servers() -> void:
	var source: String = _read(ROOMS_PY)
	if source.is_empty():
		pending("server/src/hack_star_server/rooms.py is not next to the project")
		return
	assert_eq(_number_after(source, "CODE_LENGTH"), RoomProtocol.CODE_LENGTH)
	assert_eq(_number_after(source, "MAX_MEMBERS"), RoomProtocol.MAX_MEMBERS)
	assert_eq(_number_after(source, "MAX_MESSAGE"), RoomProtocol.MAX_MESSAGE)
	assert_eq(RoomProtocol.MAX_FRIENDS, RoomProtocol.MAX_MEMBERS - 1)
	var letters: RegExMatch = RegEx.create_from_string('LETTERS = "([A-Z]+)"').search(source)
	assert_not_null(letters)
	if letters != null:
		assert_eq(letters.get_string(1), RoomProtocol.LETTERS)


func test_the_server_fighters_equal_the_servers_catalogue() -> void:
	var source: String = _read(FIGHTERS_PY)
	if source.is_empty():
		pending("server/src/hack_star_server/fighters.py is not next to the project")
		return
	var ids: Array[String] = []
	var id_pattern: RegEx = RegEx.create_from_string('\\bid="([a-z0-9_]+)",\\s*\\n\\s*name=')
	for found: RegExMatch in id_pattern.search_all(source):
		ids.append(found.get_string(1))
	assert_gt(ids.size(), 10)
	for fighter_id: String in ids:
		assert_true(fighter_id in RoomProtocol.SERVER_FIGHTERS, fighter_id)
	for fighter_id: String in RoomProtocol.SERVER_FIGHTERS:
		assert_true(fighter_id in ids, fighter_id)


func _read(relative_path: String) -> String:
	var path: String = ProjectSettings.globalize_path("res://").path_join(relative_path)
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)


func _number_after(source: String, name: String) -> int:
	var pattern: RegEx = RegEx.create_from_string("%s = (\\d+)(?: \\* (\\d+))?" % name)
	var found: RegExMatch = pattern.search(source)
	if found == null:
		return -1
	var value: int = int(found.get_string(1))
	if not found.get_string(2).is_empty():
		value *= int(found.get_string(2))
	return value
