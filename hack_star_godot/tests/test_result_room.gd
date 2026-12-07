extends GutTest
## The result screen of a room match (spec 14, Step 11, D16): the team lines, **Play again** goes
## back to the lobby (the host tells the friends) and **Home** leaves the room.

const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const RESULT_SCENE: PackedScene = preload("res://scenes/result_screen.tscn")
const LINE: String = "Margin/Column/Line"
const PLAY_AGAIN: String = "Margin/Column/Body/Controls/PlayAgainButton"
const HOME_BUTTON: String = "Margin/Column/Body/Controls/HomeButton"

var _server: FakeRoomServer
var _other: RoomClientScript
var _messages: Array[Dictionary] = []
var _factory: Callable


func before_all() -> void:
	_factory = RoomClient.transport_factory


func before_each() -> void:
	GameState.reset()
	_server = FakeRoomServer.new()
	_server.rng.seed = 9
	_messages = []
	RoomClient.leave()
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()


func after_each() -> void:
	if _other != null:
		_other.leave()
		_other.free()
		_other = null
	RoomClient.leave()
	RoomClient.transport_factory = _factory
	GameState.reset()


func _result(room: bool, team_size: int) -> void:
	GameState.last_result = {
		"outcome": Match.Result.VICTORY,
		"place": 1,
		"fighter": GameState.selected_fighter,
		"skin": GameState.selected_skins[GameState.selected_fighter],
		"team_size": team_size,
		"room": room,
	}


func _settle() -> void:
	for _round: int in 6:
		_server.poll()
		if _other != null:
			_other.poll(0.0)
		await wait_process_frames(1)


# A room of two: this device and another person; `host` says who has made it. The match was
# started, as it is when a result comes.
func _room(host: bool) -> void:
	var mine: Dictionary = RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false)
	var theirs: Dictionary = RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 7, false)
	_other = RoomClientScript.new()
	_other.transport_factory = func() -> RoomTransport: return _server.connect_client()
	_other.message_received.connect(func(message: Dictionary) -> void: _messages.append(message))
	if host:
		RoomClient.create_room(mine)
		await _settle()
		_other.join_room(RoomClient.state.code, theirs)
		await _settle()
		RoomClient.send(RoomProtocol.start({}))
	else:
		_other.create_room(theirs)
		await _settle()
		RoomClient.join_room(_other.state.code, mine)
		await _settle()
		_other.send(RoomProtocol.start({}))
	await _settle()
	RoomClient.pending_start = {}
	_messages.clear()


func _press(button_path: String) -> Node:
	var opened: Dictionary = await UiInput.open(self, RESULT_SCENE)
	UiInput.click(opened["viewport"], opened["screen"].get_node(button_path))
	var shown: Node = await UiInput.settle(self, opened)
	return shown


func test_a_room_result_shows_the_team_lines() -> void:
	_result(true, 3)
	var screen: Control = autofree(RESULT_SCENE.instantiate())
	add_child(screen)
	assert_eq(screen.get_node(LINE).text, "Your team is the last one standing!")


func test_play_again_opens_the_lobby_and_the_host_tells_the_friends() -> void:
	await _room(true)
	_result(true, 2)
	assert_true(_server.rooms[RoomClient.state.code]["started"])
	var shown: Node = await _press(PLAY_AGAIN)
	assert_eq(shown.scene_file_path, Screens.LOBBY)
	await _settle()
	assert_eq(_messages.size(), 1)
	assert_eq(_messages[0]["type"], "lobby")
	assert_false(_server.rooms[RoomClient.state.code]["started"])
	assert_eq(RoomClient.role, RoomClientScript.Role.HOST, "the room stays open")
	await UiInput.close(self, shown)


func test_a_friends_play_again_opens_the_lobby_and_waits() -> void:
	await _room(false)
	_result(true, 2)
	var shown: Node = await _press(PLAY_AGAIN)
	assert_eq(shown.scene_file_path, Screens.LOBBY)
	await _settle()
	assert_true(_server.rooms[RoomClient.state.code]["started"], "only the host goes back")
	assert_eq(RoomClient.role, RoomClientScript.Role.FRIEND)
	assert_eq(RoomClient.state.status, RoomState.Status.IN_ROOM)
	await UiInput.close(self, shown)


func test_home_leaves_the_room_of_a_room_match() -> void:
	await _room(false)
	_result(true, 2)
	var shown: Node = await _press(HOME_BUTTON)
	assert_eq(shown.scene_file_path, Screens.HOME)
	assert_eq(RoomClient.role, RoomClientScript.Role.NONE)
	await _settle()
	assert_eq(_other.state.people(), 1, "the host sees the friend go")
	await UiInput.close(self, shown)


func test_a_match_without_a_room_goes_on_as_before() -> void:
	await _room(true)
	_result(false, 1)
	var shown: Node = await _press(PLAY_AGAIN)
	assert_eq(shown.scene_file_path, Screens.MATCH)
	await UiInput.close(self, shown)
	await _settle()
	assert_eq(_messages.size(), 0, "no lobby message")
	shown = await _press(HOME_BUTTON)
	assert_eq(shown.scene_file_path, Screens.HOME)
	assert_eq(RoomClient.role, RoomClientScript.Role.HOST, "a match alone does not touch a room")
	await UiInput.close(self, shown)
