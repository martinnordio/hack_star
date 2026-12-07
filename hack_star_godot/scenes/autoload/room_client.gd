extends Node
## The room of this device (spec 14, D12): opens the transport, sends the first message when it is
## open, polls it each frame, keeps the `RoomState` and passes the other messages on. The screens
## read `state` and `role`, listen to the signals and call `create_room`, `join_room`, `send` and
## `leave`. Nothing of the match is here: the host's `start` / `state` / `input` messages go through
## `message_received` for the scenes of the match.

## The room changed: `state` has the new code, members or error.
signal room_changed
## A `left`, `start`, `state`, `lobby` or `input` message of the server.
signal message_received(message: Dictionary)
## The room is over (a failed join, the host left, the connection was lost), not by `leave()`.
signal ended(reason: String)

enum Role { NONE, HOST, FRIEND }

## How long the connection may stay `CONNECTING` before the room is given up.
const CONNECT_TIMEOUT_SECONDS: float = 8.0

## `func() -> RoomTransport`; a test replaces it. By default a room gets a `WebSocketTransport`.
var transport_factory: Callable = func() -> RoomTransport: return WebSocketTransport.new()
var state: RoomState = RoomState.new()
var role: Role = Role.NONE
## The `start` message of the host's match (a screen sets it for the next screen).
var start_info: Dictionary = {}
## A friend's newest `start` message that its lobby has not used yet (it may arrive while the
## friend is still on the result screen); a `lobby` message or `leave()` empties it.
var pending_start: Dictionary = {}
## A room code from the game's address (`?room=CODE`) waiting for the Friends screen.
var start_room: String = ""

var _transport: RoomTransport = null
var _first_message: Dictionary = {}
var _connecting_seconds: float = 0.0


func _ready() -> void:
	set_process(false)
	if OS.has_feature("web"):
		start_room = _take_start_room()


func _process(delta: float) -> void:
	poll(delta)


## The address of the room socket: the page's own address, nothing else (D19).
func socket_url() -> String:
	return RoomLink.socket_url(HackServer.base_url())


## Opens a new room; this device is its host.
func create_room(member: Dictionary) -> void:
	_begin(Role.HOST, RoomProtocol.create(member))


## Joins the room with `code` (any case); this device is a friend.
func join_room(code: String, member: Dictionary) -> void:
	_begin(Role.FRIEND, RoomProtocol.join(RoomLink.normalize(code), member))


## Sends a message to the server; dropped while the connection is not open.
func send(message: Dictionary) -> void:
	if _transport == null:
		return
	var kind: Variant = message.get("type")
	if state.status == RoomState.Status.IN_ROOM and role == Role.HOST:
		if kind == "start":
			state.started = true
		elif kind == "lobby":
			state.started = false
	_transport.send_text(JSON.stringify(message))


## Reads the transport: opens it, sends the first message, routes what arrived and notices a
## closed or never opened connection. Called each frame (and by tests).
func poll(delta: float) -> void:
	if _transport == null:
		return
	var current: RoomTransport = _transport
	current.poll()
	if current.state() == RoomTransport.State.OPEN and not _first_message.is_empty():
		var first: Dictionary = _first_message
		_first_message = {}
		current.send_text(JSON.stringify(first))
	for text: String in current.take_messages():
		_route(RoomProtocol.parse(text))
		if _transport != current:
			return
	if current.state() == RoomTransport.State.CLOSED:
		state.lose_connection()
		_finish()
	elif current.state() == RoomTransport.State.CONNECTING:
		_connecting_seconds += delta
		if _connecting_seconds >= CONNECT_TIMEOUT_SECONDS:
			state.lose_connection()
			_finish()


## Leaves the room: closes the connection and forgets the room (the next room starts clean).
func leave() -> void:
	_close_transport()
	state = RoomState.new()
	role = Role.NONE
	start_info = {}
	pending_start = {}


func _begin(new_role: Role, first_message: Dictionary) -> void:
	leave()
	role = new_role
	state.begin_connecting()
	_first_message = first_message
	_connecting_seconds = 0.0
	_transport = _make_transport()
	_transport.open(socket_url())
	set_process(true)
	room_changed.emit()


func _make_transport() -> RoomTransport:
	if transport_factory.is_valid():
		var made: Variant = transport_factory.call()
		if made is RoomTransport:
			return made
	return RoomTransport.new()


func _route(message: Dictionary) -> void:
	match message.get("type"):
		"room", "error", "closed":
			if not state.apply(message):
				return
			if state.status == RoomState.Status.FAILED or state.status == RoomState.Status.CLOSED:
				_finish()
			else:
				room_changed.emit()
		"start":
			state.started = true
			if role == Role.FRIEND:
				pending_start = message
			message_received.emit(message)
		"lobby":
			state.started = false
			pending_start = {}
			message_received.emit(message)
		"left", "state", "input":
			message_received.emit(message)


# The room is over: close the connection and tell the screens why (the state keeps the reason).
func _finish() -> void:
	_close_transport()
	var reason: String = state.error
	room_changed.emit()
	ended.emit(reason)


# Reads `?room=` from the page address and removes it, so a reload does not join again.
func _take_start_room() -> String:
	var address: Variant = JavaScriptBridge.eval("location.href")
	if not address is String:
		return ""
	var code: String = RoomLink.code_from_address(address)
	if not code.is_empty():
		JavaScriptBridge.eval(
			(
				"(function () { var u = new URL(location.href); u.searchParams.delete('room');"
				+ " history.replaceState(null, '', u.pathname + u.search + u.hash); })()"
			)
		)
	return code


func _close_transport() -> void:
	if _transport != null:
		_transport.close()
	_transport = null
	_first_message = {}
	set_process(false)
