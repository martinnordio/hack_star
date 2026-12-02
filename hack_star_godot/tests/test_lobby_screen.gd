extends GutTest
## The lobby (spec 14, Step 11, D14, D16, D20): the code and its QR code, the people in the room,
## the host's Start and a friend's wait. The room client of the game is this device; the other
## people are room clients of their own on the model of the server.

const LOBBY: PackedScene = preload("res://scenes/lobby.tscn")
const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const CONTENT: String = "Margin/Column/Scroll/Content/"
const FOOTER: String = "Margin/Column/Footer/"
const MEMBERS_PATH: String = CONTENT + "Members"
const CODE_PATH: String = CONTENT + "CodeLabel"
const QR_PATH: String = CONTENT + "QrPicture"
const COUNT_PATH: String = CONTENT + "CountLabel"
const SETTINGS_PATH: String = CONTENT + "SettingsLabel"
const STATUS_PATH: String = FOOTER + "StatusLabel"
const START_PATH: String = FOOTER + "StartButton"
const HOME_PATH: String = FOOTER + "HomeButton"
const BACK_PATH: String = "Margin/Column/Header/BackButton"

var _server: FakeRoomServer
var _others: Array[RoomClientScript] = []
var _messages: Array[Dictionary] = []
var _opened: Array[String] = []
var _factory: Callable


func before_all() -> void:
	_factory = RoomClient.transport_factory


func before_each() -> void:
	GameState.reset()
	_server = FakeRoomServer.new()
	_server.rng.seed = 5
	_others = []
	_messages = []
	_opened = []
	RoomClient.leave()
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()


func after_each() -> void:
	for other: RoomClientScript in _others:
		other.leave()
		other.free()
	RoomClient.leave()
	RoomClient.transport_factory = _factory
	GameState.reset()


func _member(fighter_id: String, power: int) -> Dictionary:
	return RoomProtocol.member_for(fighter_id, Fighters.DEFAULT_SKIN, power, false)


func _settle() -> void:
	for _round: int in 6:
		_server.poll()
		for other: RoomClientScript in _others:
			other.poll(0.0)
		await wait_process_frames(1)


# This device hosts a room.
func _host_room() -> void:
	RoomClient.create_room(_member("blaze", 5))
	await _settle()


# Another person in the room with this code (a room of their own when the code is empty).
func _other(fighter_id: String, power: int, code: String = "") -> RoomClientScript:
	var other: RoomClientScript = RoomClientScript.new()
	other.transport_factory = func() -> RoomTransport: return _server.connect_client()
	other.message_received.connect(func(message: Dictionary) -> void: _messages.append(message))
	if code.is_empty():
		other.create_room(_member(fighter_id, power))
	else:
		other.join_room(code, _member(fighter_id, power))
	_others.append(other)
	return other


# This device joins the room of another person as a friend.
func _friend_room() -> RoomClientScript:
	var host: RoomClientScript = _other("rocko", 7)
	await _settle()
	RoomClient.join_room(host.state.code, _member("blaze", 5))
	await _settle()
	return host


func _show() -> Control:
	var screen: Control = autofree(LOBBY.instantiate())
	screen.go_to = func(path: String) -> Error:
		_opened.append(path)
		return OK
	add_child(screen)
	return screen


func _rows(screen: Control) -> Array[String]:
	var rows: Array[String] = []
	for row: Node in screen.get_node(MEMBERS_PATH).get_children():
		(
			rows
			. append(
				(
					"%s %s %s"
					% [
						row.get_node("Line/Names/Who").text,
						row.get_node("Line/Names/Fighter").text,
						row.get_node("Line/Power").text,
					]
				)
			)
		)
	return rows


func _text(screen: Control, path: String) -> String:
	return (screen.get_node(path) as Label).text


func test_the_host_lobby_shows_the_code_and_the_qr_code_of_the_link() -> void:
	await _host_room()
	var screen: Control = _show()
	var code: String = RoomClient.state.code
	assert_true(RoomLink.is_complete(code), code)
	assert_eq(_text(screen, CODE_PATH), code)
	var picture: TextureRect = screen.get_node(QR_PATH)
	assert_eq(picture.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST)
	var expected: Image = QrImage.image_for(RoomLink.link(QrPage.game_address(), code))
	assert_eq(picture.texture.get_image().get_data(), expected.get_data(), "the link's QR code")
	assert_string_contains(_text(screen, CONTENT + "QrHint"), "Wi-Fi address")
	assert_eq(_text(screen, CONTENT + "AddressLabel"), QrPage.game_address())
	assert_eq(screen.get_node(START_PATH).text, "Start")
	assert_true(screen.get_node(START_PATH).visible)
	assert_false(screen.get_node(HOME_PATH).visible)


func test_the_rows_follow_the_people_who_join_and_leave() -> void:
	await _host_room()
	var screen: Control = _show()
	assert_eq(_rows(screen), ["You Blaze 5"])
	var first: RoomClientScript = _other("rocko", 7, RoomClient.state.code)
	await _settle()
	assert_eq(_rows(screen), ["You Blaze 5", "Friend 1 Rocko 7"])
	var second: RoomClientScript = _other("turbo", 3, RoomClient.state.code)
	await _settle()
	assert_eq(_rows(screen), ["You Blaze 5", "Friend 1 Rocko 7", "Friend 2 Turbo 3"])
	first.leave()
	await _settle()
	assert_eq(_rows(screen), ["You Blaze 5", "Friend 2 Turbo 3"])
	second.leave()
	await _settle()
	assert_eq(_rows(screen), ["You Blaze 5"])


func test_the_host_sees_the_settings_and_how_many_fighters() -> void:
	await _host_room()
	GameState.match_settings.bot_level = "hard"
	GameState.match_settings.bot_count = 3
	var screen: Control = _show()
	assert_eq(_text(screen, SETTINGS_PATH), "Hard · 3 bots")
	assert_eq(_text(screen, COUNT_PATH), "4 fighters: you and 3 bots")
	_other("rocko", 7, RoomClient.state.code)
	_other("turbo", 3, RoomClient.state.code)
	await _settle()
	assert_eq(_text(screen, COUNT_PATH), "4 fighters: you, 2 friends and 1 bot")
	GameState.match_settings.bot_count = 5
	RoomClient.room_changed.emit()
	assert_eq(_text(screen, COUNT_PATH), "6 fighters: you, 2 friends and 3 bots")
	assert_eq(RoomMatch.lineup_text(1, 2), "3 fighters: you, 1 friend and 1 bot")


func test_start_sends_a_valid_start_message_and_opens_the_match() -> void:
	await _host_room()
	var screen: Control = _show()
	var code: String = RoomClient.state.code
	_other("rocko", 7, code)
	_other("turbo", 3, code)
	await _settle()
	GameState.world = Worlds.SKY_ISLANDS
	GameState.match_settings.bot_count = 3
	screen.get_node(START_PATH).pressed.emit()
	await _settle()
	assert_eq(_opened, [Screens.MATCH])
	var starts: Array[Dictionary] = _messages.filter(
		func(message: Dictionary) -> bool: return message.get("type") == "start"
	)
	assert_eq(starts.size(), 2, "both friends got it")
	assert_true(RoomMatch.is_valid(starts[0]))
	assert_eq(starts[0]["world"], Worlds.SKY_ISLANDS)
	assert_eq(starts[0]["fighters"].size(), 4, "3 people and 1 bot")
	assert_eq(RoomMatch.humans_of(starts[0]), 3)
	assert_eq(RoomClient.start_info["fighters"].size(), 4)
	assert_true(_server.rooms[code]["started"])
	assert_eq(RoomClient.role, RoomClientScript.Role.HOST, "the room stays open")


func test_start_is_possible_without_friends() -> void:
	await _host_room()
	var screen: Control = _show()
	screen.get_node(START_PATH).pressed.emit()
	assert_eq(_opened, [Screens.MATCH])
	assert_eq(RoomMatch.humans_of(RoomClient.start_info), 1)
	assert_true(RoomMatch.is_valid(RoomClient.start_info))


func test_a_friend_waits_and_opens_the_guest_match_with_the_hosts_world() -> void:
	var host: RoomClientScript = await _friend_room()
	var screen: Control = _show()
	assert_eq(_text(screen, STATUS_PATH), "Waiting for the host to start…")
	assert_false(screen.get_node(START_PATH).visible)
	assert_false(screen.get_node(SETTINGS_PATH).visible, "the host's settings are not known")
	assert_eq(_rows(screen), ["Host Rocko 7", "You Blaze 5"])
	GameState.world = Worlds.CANYON
	GameState.world_size = WorldSizes.SMALL
	var members: Array[Dictionary] = RoomClient.state.members
	var start: Dictionary = RoomMatch.plan_start(
		GameState.match_settings,
		members,
		Worlds.SKY_ISLANDS,
		WorldSizes.MEDIUM,
		Fighters.ids(),
		_rng()
	)
	host.send(start)
	await _settle()
	assert_eq(_opened, [Screens.GUEST])
	assert_eq(GameState.world, Worlds.CANYON, "the friend's own choice is not overwritten")
	assert_eq(GameState.world_size, WorldSizes.SMALL)
	assert_eq(RoomMatch.place_of(RoomClient.start_info)["world"], Worlds.SKY_ISLANDS)
	assert_true(RoomMatch.is_valid(RoomClient.start_info))
	assert_true(RoomClient.pending_start.is_empty())


func test_an_invalid_start_is_refused_and_the_room_is_left() -> void:
	var host: RoomClientScript = await _friend_room()
	var screen: Control = _show()
	host.send({"type": "start", "v": 99, "world": "canyon", "fighters": []})
	await _settle()
	assert_eq(_opened, [])
	assert_eq(
		_text(screen, STATUS_PATH), "This room is from another version of the game. Update the game"
	)
	assert_true(screen.get_node(HOME_PATH).visible)
	assert_eq(RoomClient.role, RoomClientScript.Role.NONE)
	assert_eq(RoomClient.state.status, RoomState.Status.IDLE, "the room was left")
	assert_eq(GameState.world, Worlds.CANYON)


func test_when_the_host_goes_the_lobby_says_so_and_offers_home() -> void:
	var host: RoomClientScript = await _friend_room()
	var screen: Control = _show()
	host.leave()
	await _settle()
	assert_eq(_text(screen, STATUS_PATH), "The host left, the room is closed")
	assert_true(screen.get_node(HOME_PATH).visible)
	assert_false(screen.get_node(START_PATH).visible)
	assert_false(screen.get_node("Margin/Column/Scroll").visible)
	screen.get_node(HOME_PATH).pressed.emit()
	assert_eq(_opened, [Screens.HOME])
	assert_eq(RoomClient.state.status, RoomState.Status.IDLE)


func test_back_leaves_the_room_and_the_others_see_it() -> void:
	var host: RoomClientScript = await _friend_room()
	var opened: Dictionary = await UiInput.open(self, LOBBY)
	UiInput.click(opened["viewport"], opened["screen"].get_node(BACK_PATH))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.HOME)
	await UiInput.close(self, shown)
	assert_eq(RoomClient.role, RoomClientScript.Role.NONE)
	await _settle()
	assert_eq(host.state.people(), 1, "the host sees the friend go")
	var left: Array[Dictionary] = _messages.filter(
		func(message: Dictionary) -> bool: return message.get("type") == "left"
	)
	assert_eq(left.size(), 1)


func test_the_host_going_back_closes_the_room_for_the_friends() -> void:
	await _host_room()
	var friend: RoomClientScript = _other("rocko", 7, RoomClient.state.code)
	await _settle()
	var opened: Dictionary = await UiInput.open(self, LOBBY)
	UiInput.click(opened["viewport"], opened["screen"].get_node(BACK_PATH))
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
	await _settle()
	assert_eq(friend.state.status, RoomState.Status.CLOSED)
	assert_eq(friend.state.error, "closed")


func test_after_a_match_the_host_goes_back_and_start_works_again() -> void:
	await _host_room()
	var screen: Control = _show()
	var code: String = RoomClient.state.code
	var friend: RoomClientScript = _other("rocko", 7, code)
	await _settle()
	screen.get_node(START_PATH).pressed.emit()
	await _settle()
	assert_true(_server.rooms[code]["started"])
	# What the result screen's Play again does on the host, then a new lobby.
	RoomClient.send(RoomProtocol.lobby())
	await _settle()
	assert_false(_server.rooms[code]["started"], "the server's started flag is cleared")
	assert_false(friend.state.started, "the lobby message reached the friend")
	_messages.clear()
	var again: Control = _show()
	assert_eq(_rows(again).size(), 2, "the friend is still in the room")
	again.get_node(START_PATH).pressed.emit()
	await _settle()
	assert_eq(_opened, [Screens.MATCH, Screens.MATCH])
	assert_eq(_messages.size(), 1)
	assert_eq(_messages[0]["type"], "start")
	assert_true(_server.rooms[code]["started"])


func test_a_friend_that_was_on_the_result_screen_still_gets_the_new_start() -> void:
	var host: RoomClientScript = await _friend_room()
	var members: Array[Dictionary] = RoomClient.state.members
	host.send(
		RoomMatch.plan_start(
			GameState.match_settings, members, "canyon", WorldSizes.SMALL, Fighters.ids(), _rng()
		)
	)
	await _settle()
	assert_false(RoomClient.pending_start.is_empty(), "the start waits for a lobby")
	host.send(RoomProtocol.lobby())
	await _settle()
	assert_true(RoomClient.pending_start.is_empty(), "the host went back to the lobby")
	host.send(
		RoomMatch.plan_start(
			GameState.match_settings, members, "canyon", WorldSizes.SMALL, Fighters.ids(), _rng()
		)
	)
	await _settle()
	var screen: Control = _show()
	assert_eq(_opened, [Screens.GUEST], "the new start is used at once")
	assert_true(is_instance_valid(screen))


func _rng() -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	return rng
