extends GutTest
## The room scenario against the real Python server through `WebSocketTransport` (spec 14, D13).
## Not part of the default run (`tools/test.ps1` runs `test_*` only): `tools/test_rooms_e2e.ps1`
## starts the server and sets `HACK_STAR_E2E_URL`; without it every test is pending.

const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const WAIT_SECONDS: float = 4.0
const STEP_SECONDS: float = 0.02

var _url: String = ""
var _clients: Array[RoomClientScript] = []


## The real transport, pointed at the server of the test instead of the page's address.
class E2eTransport:
	extends WebSocketTransport
	var target: String = ""

	func open(_address: String) -> void:
		super.open(target)


func before_each() -> void:
	_url = OS.get_environment("HACK_STAR_E2E_URL")
	_clients = []


func after_each() -> void:
	for client: RoomClientScript in _clients:
		client.leave()
		client.free()


func _skip() -> bool:
	if _url.is_empty():
		pending("HACK_STAR_E2E_URL is not set (run tools\\test_rooms_e2e.ps1)")
		return true
	return false


func _client() -> RoomClientScript:
	var client: RoomClientScript = RoomClientScript.new()
	var target: String = _url
	client.transport_factory = func() -> RoomTransport:
		var transport: E2eTransport = E2eTransport.new()
		transport.target = target
		return transport
	_clients.append(client)
	return client


func _member(fighter: String = "blaze", power: int = 5) -> Dictionary:
	return RoomProtocol.member_for(fighter, "default", power, false)


func _collect(client: RoomClientScript) -> Array[Dictionary]:
	var seen: Array[Dictionary] = []
	client.message_received.connect(func(message: Dictionary) -> void: seen.append(message))
	return seen


func _poll_all() -> void:
	for client: RoomClientScript in _clients:
		client.poll(STEP_SECONDS)


# Polls every client until `done` is true; false after WAIT_SECONDS.
func _until(done: Callable) -> bool:
	var waited: float = 0.0
	while waited < WAIT_SECONDS:
		_poll_all()
		if done.call():
			return true
		await get_tree().create_timer(STEP_SECONDS).timeout
		waited += STEP_SECONDS
	return false


# Lets everything in flight arrive, for the checks that nothing came.
func _settle() -> void:
	for _round: int in 15:
		_poll_all()
		await get_tree().create_timer(STEP_SECONDS).timeout


func _host() -> RoomClientScript:
	var host: RoomClientScript = _client()
	host.create_room(_member())
	await _until(func() -> bool: return host.state.status == RoomState.Status.IN_ROOM)
	return host


func _friend(host: RoomClientScript, fighter: String = "rocko") -> RoomClientScript:
	var friend: RoomClientScript = _client()
	friend.join_room(host.state.code, _member(fighter))
	await _until(
		func() -> bool:
			return friend.state.status in [RoomState.Status.IN_ROOM, RoomState.Status.FAILED]
	)
	return friend


func _snapshot(fighter_count: int, shot_count: int) -> Dictionary:
	var fighters: Array[Dictionary] = []
	var alive: Array[int] = []
	for i: int in fighter_count:
		alive.append(1)
		(
			fighters
			. append(
				{
					"x": 1.5 + i,
					"z": -2.5 - i,
					"facing": 0.5,
					"health": 3000,
					"out": false,
					"charge": 0.25,
					"hyper_charge": 0.1,
					"hyper_left": 0.0,
					"dash": false,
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


func test_create_join_the_fourth_device_full_and_a_wrong_code() -> void:
	if _skip():
		return
	var host: RoomClientScript = await _host()
	assert_eq(host.state.status, RoomState.Status.IN_ROOM)
	assert_eq(host.state.slot, 0)
	assert_true(RoomLink.is_complete(host.state.code), host.state.code)
	var friend: RoomClientScript = _client()
	friend.join_room(host.state.code.to_lower(), _member("flarekid", 7))
	await _until(func() -> bool: return host.state.people() == 2)
	assert_eq(friend.state.status, RoomState.Status.IN_ROOM)
	assert_eq(friend.state.slot, 1)
	var second: RoomClientScript = await _friend(host, "luna")
	assert_eq(second.state.slot, 2)
	await _until(func() -> bool: return friend.state.people() == 3)
	for client: RoomClientScript in [host, friend, second]:
		assert_eq(client.state.people(), 3)
		assert_eq(client.state.members[1]["fighter"], "flarekid", "the stand-in comes back")
		assert_eq(client.state.members[1]["power"], 7)
	var fourth: RoomClientScript = await _friend(host)
	assert_eq(fourth.state.status, RoomState.Status.FAILED)
	assert_eq(fourth.state.error, "full")
	var lost: RoomClientScript = _client()
	lost.join_room("ZZZZ", _member())
	await _until(func() -> bool: return lost.state.status == RoomState.Status.FAILED)
	assert_eq(lost.state.error, "no-room")


func test_created_fighters_travel_with_their_look_and_name() -> void:
	if _skip():
		return
	var look: Dictionary = CreatedFighters.default_look("tank")
	var other: Dictionary = CreatedFighters.default_look("sharpshooter")
	other["head"] = 2
	var host: RoomClientScript = _client()
	(
		host
		. create_room(
			{
				"fighter": "custom",
				"skin": CreatedFighters.look_code(look),
				"power": 5,
				"hyper": false,
				"name": "Zap",
			}
		)
	)
	await _until(func() -> bool: return host.state.status == RoomState.Status.IN_ROOM)
	assert_eq(host.state.status, RoomState.Status.IN_ROOM, "the server accepts a created fighter")
	var friend: RoomClientScript = _client()
	(
		friend
		. join_room(
			host.state.code,
			{
				"fighter": "custom-15",
				"skin": CreatedFighters.look_code(other),
				"power": 7,
				"hyper": false,
				"name": "Boom",
			}
		)
	)
	await _until(func() -> bool: return host.state.people() == 2)
	for client: RoomClientScript in [host, friend]:
		assert_eq(client.state.members[0]["fighter"], "custom")
		assert_eq(client.state.members[0]["name"], "Zap")
		assert_eq(client.state.members[0]["skin"], CreatedFighters.look_code(look))
		assert_eq(client.state.members[1]["fighter"], "custom-15")
		assert_eq(client.state.members[1]["name"], "Boom")
		assert_eq(client.state.members[1]["skin"], CreatedFighters.look_code(other))
	var nameless: RoomClientScript = _client()
	var member: Dictionary = _member()
	member["fighter"] = "custom"
	member["skin"] = CreatedFighters.look_code(look)
	nameless.create_room(member)
	await _until(func() -> bool: return nameless.state.status == RoomState.Status.FAILED)
	assert_eq(nameless.state.error, "bad-member", "a created fighter needs a name")


func test_a_power_of_23_is_a_bad_member() -> void:
	if _skip():
		return
	var host: RoomClientScript = _client()
	var member: Dictionary = _member()
	member["power"] = 23
	host.create_room(member)
	await _until(func() -> bool: return host.state.status == RoomState.Status.FAILED)
	assert_eq(host.state.error, "bad-member")


func test_start_state_input_and_lobby() -> void:
	if _skip():
		return
	var host: RoomClientScript = await _host()
	var friend: RoomClientScript = await _friend(host)
	var other: RoomClientScript = await _friend(host, "luna")
	var host_seen: Array[Dictionary] = _collect(host)
	var friend_seen: Array[Dictionary] = _collect(friend)
	var other_seen: Array[Dictionary] = _collect(other)
	friend.send(RoomProtocol.input_move(1.0, 2.0, 0.5))
	await _settle()
	assert_eq(host_seen.size(), 0, "no input before the match starts")
	host.send(RoomProtocol.start({"world": "canyon"}))
	host.send({"type": "state", "v": 1, "seq": 1})
	await _until(func() -> bool: return friend_seen.size() == 2 and other_seen.size() == 2)
	assert_eq(friend_seen[0]["type"], "start")
	assert_eq(friend_seen[0]["world"], "canyon")
	assert_eq(friend_seen[1]["type"], "state")
	assert_true(friend.state.started)
	friend.send(RoomProtocol.input_move(1.0, 2.0, 0.5))
	other.send(RoomProtocol.input_fire(Vector2(0.0, 1.0)))
	await _until(func() -> bool: return host_seen.size() == 2)
	assert_eq(host_seen.size(), 2)
	assert_eq(host_seen[0]["slot"], 1.0)
	assert_eq(host_seen[0]["x"], 1.0)
	assert_eq(host_seen[1]["slot"], 2.0)
	assert_true(host_seen[1].has("fire"))
	other.leave()
	await _until(func() -> bool: return host_seen.size() == 3)
	var late: RoomClientScript = await _friend(host)
	assert_eq(late.state.error, "started")
	host.send(RoomProtocol.lobby())
	await _until(func() -> bool: return not friend.state.started)
	assert_false(friend.state.started)
	assert_eq(friend_seen[2]["type"], "lobby")
	var again: RoomClientScript = await _friend(host, "coco")
	assert_eq(again.state.status, RoomState.Status.IN_ROOM)


func test_a_friend_leaves_and_then_the_host_leaves() -> void:
	if _skip():
		return
	var host: RoomClientScript = await _host()
	var friend: RoomClientScript = await _friend(host)
	var other: RoomClientScript = await _friend(host, "luna")
	await _until(func() -> bool: return host.state.people() == 3)
	var host_seen: Array[Dictionary] = _collect(host)
	friend.leave()
	await _until(func() -> bool: return host_seen.size() == 1 and other.state.people() == 2)
	assert_eq(host_seen[0]["type"], "left")
	assert_eq(host_seen[0]["slot"], 1.0)
	assert_eq(host.state.people(), 2)
	assert_eq(other.state.people(), 2)
	watch_signals(other)
	host.leave()
	await _until(func() -> bool: return other.state.status == RoomState.Status.CLOSED)
	assert_eq(other.state.status, RoomState.Status.CLOSED)
	assert_eq(other.state.error, "closed")
	assert_signal_emitted_with_parameters(other, "ended", ["closed"])


func test_the_biggest_state_and_a_friends_input_pass_the_server_unchanged() -> void:
	if _skip():
		return
	var host: RoomClientScript = await _host()
	var friend: RoomClientScript = await _friend(host)
	var host_seen: Array[Dictionary] = _collect(host)
	var friend_seen: Array[Dictionary] = _collect(friend)
	var start: Dictionary = RoomProtocol.start(
		{"world": "canyon", "settings": {"match_seconds": 90.0}, "fighters": []}
	)
	var state_message: Dictionary = RoomSnapshot.encode(_snapshot(9, RoomSnapshot.MAX_SHOTS))
	state_message["type"] = "state"
	state_message["v"] = RoomProtocol.VERSION
	host.send(start)
	host.send(state_message)
	await _until(func() -> bool: return friend_seen.size() == 2)
	assert_eq(friend_seen.size(), 2)
	assert_eq(friend_seen[0], RoomProtocol.parse(JSON.stringify(start)))
	assert_eq(friend_seen[1], RoomProtocol.parse(JSON.stringify(state_message)))
	var decoded: Dictionary = RoomSnapshot.decode(friend_seen[1], 9)
	assert_false(decoded.is_empty())
	assert_eq(decoded["shots"].size(), RoomSnapshot.MAX_SHOTS)
	friend.send(RoomProtocol.input_super(Vector2(1.0, 0.0)))
	await _until(func() -> bool: return host_seen.size() == 1)
	assert_eq(host_seen[0]["slot"], 1.0)
	assert_eq(host_seen[0]["super"], [1.0, 0.0])
