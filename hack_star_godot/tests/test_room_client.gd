extends GutTest
## The room client against the model of the server (spec 14, D12, D13): instances of the script,
## not the autoload, with the transport factory pointing at the fake server.

const RoomClientScript = preload("res://scenes/autoload/room_client.gd")

var _server: FakeRoomServer
var _clients: Array[RoomClientScript] = []
var _ends: Array[MemoryTransport] = []


func before_each() -> void:
	_server = FakeRoomServer.new()
	_server.rng.seed = 7
	_clients = []
	_ends = []


func after_each() -> void:
	for client: RoomClientScript in _clients:
		client.leave()
		client.free()


func _client() -> RoomClientScript:
	var client: RoomClientScript = RoomClientScript.new()
	client.transport_factory = func() -> RoomTransport:
		var end: MemoryTransport = _server.connect_client()
		_ends.append(end)
		return end
	_clients.append(client)
	return client


func _member(fighter: String = "blaze", power: int = 5) -> Dictionary:
	return RoomProtocol.member_for(fighter, "default", power, false)


func _pump() -> void:
	for _round: int in 4:
		_server.poll()
		for client: RoomClientScript in _clients:
			client.poll(0.0)


# A host with a room and its code.
func _host() -> RoomClientScript:
	var host: RoomClientScript = _client()
	host.create_room(_member())
	_pump()
	return host


func _friend(host: RoomClientScript, fighter: String = "rocko") -> RoomClientScript:
	var friend: RoomClientScript = _client()
	friend.join_room(host.state.code, _member(fighter))
	_pump()
	return friend


func _collect(client: RoomClientScript) -> Array[Dictionary]:
	var seen: Array[Dictionary] = []
	client.message_received.connect(func(message: Dictionary) -> void: seen.append(message))
	return seen


func test_create_gives_a_four_letter_code_and_the_hosts_slot() -> void:
	var host: RoomClientScript = _host()
	assert_eq(host.state.status, RoomState.Status.IN_ROOM)
	assert_eq(host.role, RoomClientScript.Role.HOST)
	assert_eq(host.state.slot, 0)
	assert_true(host.state.is_host())
	assert_true(RoomLink.is_complete(host.state.code), host.state.code)
	assert_eq(host.state.people(), 1)
	assert_eq(_server.room_count(), 1)


func test_a_friend_joins_by_the_code_in_any_case_and_both_see_both() -> void:
	var host: RoomClientScript = _host()
	watch_signals(host)
	var friend: RoomClientScript = _client()
	friend.join_room(" " + host.state.code.to_lower() + " ", _member("flarekid", 7))
	_pump()
	assert_signal_emitted(host, "room_changed")
	assert_eq(friend.role, RoomClientScript.Role.FRIEND)
	assert_eq(friend.state.status, RoomState.Status.IN_ROOM)
	assert_eq(friend.state.slot, 1)
	for client: RoomClientScript in [host, friend]:
		assert_eq(client.state.people(), 2)
		assert_eq(client.state.members[0]["fighter"], "blaze")
		assert_eq(client.state.members[1]["fighter"], "flarekid", "a fighter the server stand-in")
		assert_eq(client.state.members[1]["power"], 7)
	assert_eq(host.state.friend_count(), 1)


func test_two_friends_fit_and_the_fourth_device_gets_full() -> void:
	var host: RoomClientScript = _host()
	var first: RoomClientScript = _friend(host, "rocko")
	var second: RoomClientScript = _friend(host, "luna")
	assert_eq(second.state.slot, 2)
	assert_eq(host.state.people(), 3)
	assert_eq(first.state.people(), 3)
	var fourth: RoomClientScript = _client()
	watch_signals(fourth)
	fourth.join_room(host.state.code, _member())
	_pump()
	assert_eq(fourth.state.status, RoomState.Status.FAILED)
	assert_eq(fourth.state.error, "full")
	assert_signal_emitted_with_parameters(fourth, "ended", ["full"])
	assert_eq(host.state.people(), 3, "the room is as it was")


func test_a_wrong_code_is_no_room() -> void:
	_host()
	var friend: RoomClientScript = _client()
	friend.join_room("ZZZZ", _member())
	_pump()
	assert_eq(friend.state.status, RoomState.Status.FAILED)
	assert_eq(friend.state.error, "no-room")


func test_a_member_the_server_refuses_is_bad_member() -> void:
	var host: RoomClientScript = _client()
	var member: Dictionary = _member()
	member["power"] = 23
	host.create_room(member)
	_pump()
	assert_eq(host.state.status, RoomState.Status.FAILED)
	assert_eq(host.state.error, "bad-member")
	assert_eq(_server.room_count(), 0)


func test_a_room_that_has_started_refuses_and_lobby_opens_it_again() -> void:
	var host: RoomClientScript = _host()
	var friend: RoomClientScript = _friend(host)
	host.send(RoomProtocol.start({"fighters": []}))
	_pump()
	assert_true(host.state.started)
	assert_true(friend.state.started)
	var late: RoomClientScript = _client()
	late.join_room(host.state.code, _member())
	_pump()
	assert_eq(late.state.error, "started")
	host.send(RoomProtocol.lobby())
	_pump()
	assert_false(host.state.started)
	assert_false(friend.state.started)
	var again: RoomClientScript = _friend(host, "luna")
	assert_eq(again.state.status, RoomState.Status.IN_ROOM)
	assert_eq(host.state.people(), 3)


func test_start_and_state_reach_the_friends_and_not_the_host() -> void:
	var host: RoomClientScript = _host()
	var friend: RoomClientScript = _friend(host)
	var other: RoomClientScript = _friend(host, "luna")
	var host_seen: Array[Dictionary] = _collect(host)
	var friend_seen: Array[Dictionary] = _collect(friend)
	var other_seen: Array[Dictionary] = _collect(other)
	host.send(RoomProtocol.start({"world": "canyon"}))
	host.send({"type": "state", "v": 1, "seq": 1})
	host.send(RoomProtocol.lobby())
	_pump()
	assert_eq(host_seen.size(), 0)
	for seen: Array[Dictionary] in [friend_seen, other_seen]:
		assert_eq(seen.size(), 3)
		assert_eq(seen[0]["type"], "start")
		assert_eq(seen[0]["world"], "canyon")
		assert_eq(seen[1]["type"], "state")
		assert_eq(seen[2]["type"], "lobby")


func test_a_friends_input_reaches_the_host_with_its_slot_only_while_started() -> void:
	var host: RoomClientScript = _host()
	var friend: RoomClientScript = _friend(host)
	var other: RoomClientScript = _friend(host, "luna")
	var host_seen: Array[Dictionary] = _collect(host)
	friend.send(RoomProtocol.input_move(1.0, 2.0, 0.5))
	_pump()
	assert_eq(host_seen.size(), 0, "nothing before the match starts")
	host.send(RoomProtocol.start({}))
	_pump()
	friend.send(RoomProtocol.input_move(1.0, 2.0, 0.5))
	other.send(RoomProtocol.input_fire(Vector2(0.0, 1.0)))
	_pump()
	assert_eq(host_seen.size(), 2)
	assert_eq(host_seen[0]["type"], "input")
	assert_eq(host_seen[0]["slot"], 1.0)
	assert_eq(host_seen[0]["x"], 1.0)
	assert_eq(host_seen[1]["slot"], 2.0)
	assert_true(host_seen[1].has("fire"))


func test_a_friend_leaving_tells_the_host_and_the_others() -> void:
	var host: RoomClientScript = _host()
	var friend: RoomClientScript = _friend(host)
	var other: RoomClientScript = _friend(host, "luna")
	var host_seen: Array[Dictionary] = _collect(host)
	friend.leave()
	_pump()
	assert_eq(host_seen.size(), 1)
	assert_eq(host_seen[0]["type"], "left")
	assert_eq(host_seen[0]["slot"], 1.0)
	assert_eq(host.state.people(), 2)
	assert_eq(other.state.people(), 2)
	assert_eq(other.state.slot, 2)
	assert_eq(friend.state.status, RoomState.Status.IDLE)


func test_the_host_leaving_closes_the_room_for_the_friends() -> void:
	var host: RoomClientScript = _host()
	var friend: RoomClientScript = _friend(host)
	watch_signals(friend)
	host.leave()
	_pump()
	assert_eq(friend.state.status, RoomState.Status.CLOSED)
	assert_eq(friend.state.error, "closed")
	assert_signal_emitted_with_parameters(friend, "ended", ["closed"])
	assert_eq(_server.room_count(), 0)


func test_leave_resets_and_a_later_room_works() -> void:
	var host: RoomClientScript = _host()
	host.start_info = {"world": "canyon"}
	watch_signals(host)
	host.leave()
	_pump()
	assert_eq(host.state.status, RoomState.Status.IDLE)
	assert_eq(host.role, RoomClientScript.Role.NONE)
	assert_eq(host.start_info, {})
	assert_signal_not_emitted(host, "ended")
	assert_eq(_server.room_count(), 0)
	host.create_room(_member())
	_pump()
	assert_eq(host.state.status, RoomState.Status.IN_ROOM)
	assert_eq(host.state.slot, 0)
	assert_eq(_server.room_count(), 1)


func test_the_first_message_waits_for_the_transport_to_open() -> void:
	var host: RoomClientScript = _client()
	var ends: Array[MemoryTransport] = MemoryTransport.pair(true)
	var server_end: MemoryTransport = ends[0]
	host.transport_factory = func() -> RoomTransport: return ends[1]
	host.create_room(_member())
	host.poll(0.1)
	assert_eq(server_end.take_messages().size(), 0)
	assert_eq(host.state.status, RoomState.Status.CONNECTING)
	server_end.finish_opening()
	host.poll(0.1)
	var sent: Array[String] = server_end.take_messages()
	assert_eq(sent.size(), 1)
	assert_eq(RoomProtocol.parse(sent[0])["type"], "create")


func test_a_transport_that_never_opens_gives_disconnected() -> void:
	var host: RoomClientScript = _client()
	var ends: Array[MemoryTransport] = MemoryTransport.pair(true)
	host.transport_factory = func() -> RoomTransport: return ends[1]
	watch_signals(host)
	host.create_room(_member())
	host.poll(RoomClientScript.CONNECT_TIMEOUT_SECONDS - 1.0)
	assert_eq(host.state.status, RoomState.Status.CONNECTING)
	host.poll(2.0)
	assert_eq(host.state.status, RoomState.Status.FAILED)
	assert_eq(host.state.error, "disconnected")
	assert_signal_emitted_with_parameters(host, "ended", ["disconnected"])


func test_a_transport_that_does_not_open_ends_the_room() -> void:
	var host: RoomClientScript = _client()
	host.transport_factory = func() -> RoomTransport: return RoomTransport.new()
	host.create_room(_member())
	host.poll(0.0)
	assert_eq(host.state.status, RoomState.Status.FAILED)
	assert_eq(host.state.error, "disconnected")


func test_the_default_transport_is_the_websocket_and_no_room_code_waits_outside_the_web() -> void:
	var client: RoomClientScript = RoomClientScript.new()
	_clients.append(client)
	assert_true(client.transport_factory.call() is WebSocketTransport)
	client._ready()
	assert_eq(client.start_room, "")


func test_a_connection_lost_in_a_room_ends_it() -> void:
	var host: RoomClientScript = _host()
	var friend: RoomClientScript = _friend(host)
	watch_signals(friend)
	_ends[1].close()
	friend.poll(0.0)
	assert_eq(friend.state.status, RoomState.Status.CLOSED)
	assert_eq(friend.state.error, "disconnected")
	assert_signal_emitted_with_parameters(friend, "ended", ["disconnected"])


func test_broken_messages_from_the_server_are_ignored() -> void:
	var client: RoomClientScript = _client()
	var ends: Array[MemoryTransport] = MemoryTransport.pair()
	client.transport_factory = func() -> RoomTransport: return ends[1]
	client.create_room(_member())
	client.poll(0.0)
	watch_signals(client)
	var broken: Array[String] = [
		"not json", "[1, 2]", "42", '{"no": "type"}', '{"type": 5}', '{"type": "zzz"}'
	]
	for text: String in broken:
		ends[0].send_text(text)
	ends[0].send_text('{"type": "room", "code": 5, "you": 0, "members": []}')
	client.poll(0.0)
	assert_eq(client.state.status, RoomState.Status.CONNECTING)
	assert_signal_not_emitted(client, "message_received")
	assert_signal_not_emitted(client, "room_changed")
	assert_signal_not_emitted(client, "ended")


func test_the_socket_address_is_the_servers_own() -> void:
	var host: RoomClientScript = _client()
	var ends: Array[MemoryTransport] = MemoryTransport.pair()
	host.transport_factory = func() -> RoomTransport: return ends[1]
	host.create_room(_member())
	assert_eq(ends[1].url, RoomLink.socket_url(HackServer.base_url()))
	assert_eq(host.socket_url(), ends[1].url)
