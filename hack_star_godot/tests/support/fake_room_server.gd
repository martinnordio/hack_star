class_name FakeRoomServer
extends RefCounted
## A model of the room server (`server/src/hack_star_server/rooms.py`) on `MemoryTransport` ends,
## so a test can run a host and two friends without a network (spec 14, D13). `poll()` handles what
## the clients sent and notices closed connections; the tests call it between the clients' polls.

const MAX_ROOMS: int = 100

var rooms: Dictionary = {}
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _connections: Array[Dictionary] = []


## A new connection: returns the client's end (the server keeps the other).
func connect_client(connecting: bool = false) -> MemoryTransport:
	var ends: Array[MemoryTransport] = MemoryTransport.pair(connecting)
	_connections.append({"transport": ends[0], "room": null, "seat": null})
	return ends[1]


## Handles every received message and every closed connection.
func poll() -> void:
	for connection: Dictionary in _connections.duplicate():
		var transport: MemoryTransport = connection["transport"]
		for text: String in transport.take_messages():
			_handle(connection, text)
		if transport.state() == RoomTransport.State.CLOSED:
			_leave(connection)
			_connections.erase(connection)


func room_count() -> int:
	return rooms.size()


func _handle(connection: Dictionary, text: String) -> void:
	var transport: MemoryTransport = connection["transport"]
	if text.length() > RoomProtocol.MAX_MESSAGE:
		_error(transport, "too-big")
		return
	var json: JSON = JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		_error(transport, "bad-message")
		return
	var message: Dictionary = json.data
	var kind: Variant = message.get("type")
	var room: Variant = connection["room"]
	var seat: Variant = connection["seat"]
	if room == null:
		_enter(connection, kind, message)
	elif seat["slot"] == 0:
		_from_host(room, kind, text)
	else:
		_from_friend(room, seat, kind, message)


func _enter(connection: Dictionary, kind: Variant, message: Dictionary) -> void:
	var transport: MemoryTransport = connection["transport"]
	var member: Dictionary = _valid_member(message.get("member"))
	if member.is_empty():
		_error(transport, "bad-member")
		return
	var room: Dictionary
	var slot: int = 0
	if kind == "create":
		if rooms.size() >= MAX_ROOMS:
			_error(transport, "too-many-rooms")
			return
		room = {"code": _new_code(), "seats": [], "started": false}
		rooms[room["code"]] = room
	elif kind == "join":
		var code: String = str(message.get("code", "")).strip_edges().to_upper()
		if not rooms.has(code):
			_error(transport, "no-room")
			return
		room = rooms[code]
		var seats: Array = room["seats"]
		if seats.size() >= RoomProtocol.MAX_MEMBERS:
			_error(transport, "full")
			return
		if room["started"]:
			_error(transport, "started")
			return
		slot = _first_free_slot(seats)
	else:
		_error(transport, "not-in-room")
		return
	var seat: Dictionary = {"slot": slot, "transport": transport, "member": member}
	var all_seats: Array = room["seats"]
	all_seats.append(seat)
	all_seats.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["slot"] < b["slot"])
	connection["room"] = room
	connection["seat"] = seat
	_announce(room)


func _from_host(room: Dictionary, kind: Variant, text: String) -> void:
	if kind == "start":
		room["started"] = true
		_to_friends(room, text)
	elif kind == "state":
		_to_friends(room, text)
	elif kind == "lobby":
		room["started"] = false
		_to_friends(room, text)
		_announce(room)


func _from_friend(room: Dictionary, seat: Dictionary, kind: Variant, message: Dictionary) -> void:
	if kind == "input" and room["started"] and not (room["seats"] as Array).is_empty():
		var forwarded: Dictionary = message.duplicate()
		forwarded["slot"] = seat["slot"]
		var host: Dictionary = (room["seats"] as Array)[0]
		_send(host["transport"], forwarded)


func _leave(connection: Dictionary) -> void:
	var room: Variant = connection["room"]
	var seat: Variant = connection["seat"]
	if room == null or not (room["seats"] as Array).has(seat):
		return
	var seats: Array = room["seats"]
	seats.erase(seat)
	if seat["slot"] == 0:
		rooms.erase(room["code"])
		for other: Dictionary in seats:
			_send(other["transport"], {"type": "closed"})
		seats.clear()
		return
	var host: Dictionary = seats[0]
	_send(host["transport"], {"type": "left", "slot": seat["slot"]})
	_announce(room)


func _announce(room: Dictionary) -> void:
	var members: Array[Dictionary] = []
	for seat: Dictionary in room["seats"]:
		var entry: Dictionary = (seat["member"] as Dictionary).duplicate()
		entry["slot"] = seat["slot"]
		members.append(entry)
	for seat: Dictionary in room["seats"]:
		_send(
			seat["transport"],
			{
				"type": "room",
				"code": room["code"],
				"you": seat["slot"],
				"started": room["started"],
				"members": members,
			}
		)


func _to_friends(room: Dictionary, text: String) -> void:
	var seats: Array = room["seats"]
	for index: int in range(1, seats.size()):
		var friend: Dictionary = seats[index]
		(friend["transport"] as MemoryTransport).send_text(text)


func _send(transport: MemoryTransport, message: Dictionary) -> void:
	transport.send_text(JSON.stringify(message))


func _error(transport: MemoryTransport, reason: String) -> void:
	_send(transport, {"type": "error", "reason": reason})


func _new_code() -> String:
	var code: String = ""
	while code.is_empty() or rooms.has(code):
		code = ""
		for _letter: int in RoomProtocol.CODE_LENGTH:
			code += RoomProtocol.LETTERS[rng.randi_range(0, RoomProtocol.LETTERS.length() - 1)]
	return code


func _first_free_slot(seats: Array) -> int:
	for slot: int in RoomProtocol.MAX_MEMBERS:
		var taken: bool = false
		for seat: Dictionary in seats:
			if seat["slot"] == slot:
				taken = true
		if not taken:
			return slot
	return -1


# The server's `Member` check: a known fighter, a skin of at most 20 characters, a power of 1 to 22
# and a boolean `hyper`; empty when something is wrong.
func _valid_member(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {}
	var data: Dictionary = value
	var fighter: Variant = data.get("fighter")
	var skin: Variant = data.get("skin")
	var power: Variant = data.get("power")
	var hyper: Variant = data.get("hyper", false)
	if not (fighter is String and skin is String and hyper is bool):
		return {}
	var too_long: bool = (
		(fighter as String).length() > RoomProtocol.MAX_FIGHTER_LENGTH
		or (skin as String).length() > RoomProtocol.MAX_FIGHTER_LENGTH
	)
	var whole_power: bool = power is int or (power is float and power == floorf(power))
	var created: bool = CreatedFighters.is_created_id(fighter)
	var known: bool = fighter in RoomProtocol.SERVER_FIGHTERS or created
	var in_range: bool = (
		whole_power and power >= RoomProtocol.MIN_POWER and power <= RoomProtocol.MAX_POWER
	)
	if too_long or not known or not in_range:
		return {}
	var result: Dictionary = {"fighter": fighter, "skin": skin, "power": int(power), "hyper": hyper}
	var name: Variant = data.get("name")
	if not created:
		return result if name == null else {}
	if not _created_name_and_look(name, skin):
		return {}
	result["name"] = name
	return result


# A created fighter needs its look code and a name of 1 to 12 characters. The look is the
# server's `CREATED_LOOK`: "L", a type 0-4, head and body 0-2 (or four digits 0-4 then 0-2),
# then twelve hex digits.
func _created_name_and_look(name: Variant, skin: String) -> bool:
	if not name is String or (name as String).length() > CreatedFighters.MAX_NAME:
		return false
	if (name as String).strip_edges().is_empty():
		return false
	return not CreatedFighters.type_of_look_code(skin).is_empty()
