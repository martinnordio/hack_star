extends GutTest
## The Friends screen: create a room, join by a typed or scanned code or a room link, and the
## texts of what goes wrong (spec 14, D14, D20). The room client talks to a model of the server.

const FRIENDS: PackedScene = preload("res://scenes/friends.tscn")
const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const CONTENT: String = "Margin/Column/Scroll/Content/"
const CREATE_PATH: String = CONTENT + "CreateButton"
const EDIT_PATH: String = CONTENT + "CodeRow/CodeEdit"
const JOIN_PATH: String = CONTENT + "CodeRow/JoinButton"
const SCAN_PATH: String = CONTENT + "ScanButton"
const HINT_PATH: String = CONTENT + "ScanHint"
const MESSAGE_PATH: String = CONTENT + "Message"

var _server: FakeRoomServer
var _others: Array[RoomClientScript] = []
var _opened: Array[String] = []
var _factory: Callable


func before_all() -> void:
	_factory = RoomClient.transport_factory


func before_each() -> void:
	GameState.reset()
	_server = FakeRoomServer.new()
	_server.rng.seed = 11
	_others = []
	_opened = []
	RoomClient.leave()
	RoomClient.start_room = ""
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()


func after_each() -> void:
	for other: RoomClientScript in _others:
		other.leave()
		other.free()
	RoomClient.leave()
	RoomClient.start_room = ""
	RoomClient.transport_factory = _factory


func _open() -> Control:
	var screen: Control = autofree(FRIENDS.instantiate())
	screen.go_to = func(path: String) -> Error:
		_opened.append(path)
		return OK
	add_child(screen)
	return screen


# Runs the model server and the other clients while the autoload polls its own connection.
func _settle() -> void:
	for _round: int in 6:
		_server.poll()
		for other: RoomClientScript in _others:
			other.poll(0.0)
		await wait_process_frames(1)


func _other(code: String = "") -> RoomClientScript:
	var other: RoomClientScript = RoomClientScript.new()
	other.transport_factory = func() -> RoomTransport: return _server.connect_client()
	var member: Dictionary = RoomProtocol.member_for("rocko", "default", 3, false)
	if code.is_empty():
		other.create_room(member)
	else:
		other.join_room(code, member)
	_others.append(other)
	return other


func _host_code() -> String:
	var host: RoomClientScript = _other()
	await _settle()
	return host.state.code


func _type(screen: Control, text: String) -> void:
	var edit: LineEdit = screen.get_node(EDIT_PATH)
	edit.text = text
	edit.text_changed.emit(text)


func _message(screen: Control) -> String:
	return (screen.get_node(MESSAGE_PATH) as Label).text


func test_the_screen_has_its_controls_and_texts() -> void:
	var screen: Control = _open()
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Friends")
	assert_eq(screen.get_node("Margin/Column/Header/BackButton").text, "Back")
	assert_eq(screen.get_node(CREATE_PATH).text, "Create a room")
	assert_eq(screen.get_node(CONTENT + "CodeTitle").text, "Have a code?")
	assert_eq((screen.get_node(EDIT_PATH) as LineEdit).max_length, RoomProtocol.CODE_LENGTH)
	assert_true(screen.get_node(JOIN_PATH).disabled, "no code yet")
	assert_true(screen.get_node(SCAN_PATH).disabled, "the headless run cannot scan")
	assert_true(screen.get_node(HINT_PATH).visible)
	assert_eq(_message(screen), "")


func test_create_opens_the_lobby_as_the_host_with_a_code() -> void:
	var screen: Control = _open()
	screen.get_node(CREATE_PATH).pressed.emit()
	assert_eq(_message(screen), "Connecting…")
	assert_true(screen.get_node(CREATE_PATH).disabled, "busy while connecting")
	await _settle()
	assert_eq(_opened, [Screens.LOBBY])
	assert_eq(RoomClient.role, RoomClientScript.Role.HOST)
	assert_true(RoomLink.is_complete(RoomClient.state.code), RoomClient.state.code)
	assert_eq(RoomClient.state.members[0]["fighter"], GameState.selected_fighter)


func test_a_code_typed_in_lower_case_joins_the_room() -> void:
	var code: String = await _host_code()
	var screen: Control = _open()
	_type(screen, code.to_lower())
	assert_eq((screen.get_node(EDIT_PATH) as LineEdit).text, code, "upper case as typed")
	assert_false(screen.get_node(JOIN_PATH).disabled)
	screen.get_node(JOIN_PATH).pressed.emit()
	await _settle()
	assert_eq(_opened, [Screens.LOBBY])
	assert_eq(RoomClient.role, RoomClientScript.Role.FRIEND)
	assert_eq(RoomClient.state.code, code)
	assert_eq(RoomClient.state.people(), 2)


func test_join_waits_for_four_letters_and_keeps_only_letters() -> void:
	var screen: Control = _open()
	var join: Button = screen.get_node(JOIN_PATH)
	_type(screen, "ab")
	assert_true(join.disabled)
	_type(screen, "a1b")
	assert_eq((screen.get_node(EDIT_PATH) as LineEdit).text, "AB", "digits are not letters")
	assert_true(join.disabled)
	_type(screen, "abcd")
	assert_false(join.disabled)
	_type(screen, "abc")
	assert_true(join.disabled)


func test_a_wrong_code_shows_its_text_and_the_buttons_work_again() -> void:
	var screen: Control = _open()
	_type(screen, "zzzz")
	screen.get_node(JOIN_PATH).pressed.emit()
	await _settle()
	assert_eq(_message(screen), "No room with that code")
	assert_eq(_opened, [])
	assert_false(screen.get_node(CREATE_PATH).disabled)
	assert_false(screen.get_node(JOIN_PATH).disabled)
	screen.get_node(CREATE_PATH).pressed.emit()
	await _settle()
	assert_eq(_opened, [Screens.LOBBY], "a room can still be made")


func test_a_full_room_and_a_started_room_show_their_texts() -> void:
	var code: String = await _host_code()
	var second: RoomClientScript = _other(code)
	_other(code)
	await _settle()
	var screen: Control = _open()
	screen.join(code)
	await _settle()
	assert_eq(_message(screen), "The room is full")
	assert_false(screen.get_node(CREATE_PATH).disabled)
	second.leave()
	_others.erase(second)
	second.free()
	_others[0].send(RoomProtocol.start({}))
	await _settle()
	screen.join(code)
	await _settle()
	assert_eq(_message(screen), "The match has already started")
	assert_eq(_opened, [])


func test_an_unreachable_server_shows_its_text() -> void:
	RoomClient.transport_factory = func() -> RoomTransport: return RoomTransport.new()
	var screen: Control = _open()
	screen.get_node(CREATE_PATH).pressed.emit()
	await _settle()
	assert_eq(_message(screen), "Can't reach the room server. Is the game's server running?")
	assert_false(screen.get_node(CREATE_PATH).disabled)
	assert_eq(_opened, [])


func test_a_scanned_link_and_a_scanned_code_join() -> void:
	var code: String = await _host_code()
	var screen: Control = _open()
	screen.scanner.scanned.emit(RoomLink.link("http://192.168.1.5:8060/", code))
	await _settle()
	assert_eq(_opened, [Screens.LOBBY], "a scanned link joins")
	assert_eq(RoomClient.state.code, code)
	RoomClient.leave()
	screen.free()
	_opened = []
	var plain: Control = _open()
	plain.scanner.scanned.emit(code.to_lower())
	await _settle()
	assert_eq(_opened, [Screens.LOBBY], "a plain code joins")


func test_a_failed_scan_shows_the_camera_message_and_a_wrong_scan_its_own() -> void:
	var screen: Control = _open()
	screen.scanner.failed.emit(QrScanner.DENIED)
	assert_eq(_message(screen), "Camera permission refused — type the code")
	screen.scanner.failed.emit(QrScanner.NEEDS_HTTPS)
	assert_eq(_message(screen), "The camera needs https:// — type the code")
	screen.scanner.scanned.emit("hello world")
	assert_eq(_message(screen), "That is not a room code")
	assert_eq(_opened, [])


func test_a_room_code_from_the_address_joins_at_once_and_is_emptied() -> void:
	var code: String = await _host_code()
	RoomClient.start_room = code
	var screen: Control = _open()
	assert_eq(RoomClient.start_room, "", "the code is used once")
	await _settle()
	assert_eq(_opened, [Screens.LOBBY])
	assert_eq(RoomClient.state.code, code)
	assert_true(is_instance_valid(screen))


func test_back_while_connecting_gives_up_the_room() -> void:
	var screen: Control = _open()
	screen.get_node(CREATE_PATH).pressed.emit()
	assert_eq(RoomClient.state.status, RoomState.Status.CONNECTING)
	screen.queue_free()
	await wait_process_frames(2)
	assert_eq(RoomClient.state.status, RoomState.Status.IDLE)
	assert_eq(RoomClient.role, RoomClientScript.Role.NONE)
