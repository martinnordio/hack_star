class_name RoomState
extends RefCounted
## What the lobby shows about the room: the code, this device's slot, the members, and why a room
## failed or ended (spec 14, D11). It follows the server's `room`, `error` and `closed` messages.
## Pure rules, no scene and no network.

enum Status { IDLE, CONNECTING, IN_ROOM, FAILED, CLOSED }

var status: Status = Status.IDLE
var code: String = ""
var slot: int = -1
var started: bool = false
## Each member as `RoomProtocol.member_from_wire` gives it (with its `slot`).
var members: Array[Dictionary] = []
## The server's reason, or `disconnected` / `closed`; empty while all is well.
var error: String = ""


## The device is opening its connection.
func begin_connecting() -> void:
	status = Status.CONNECTING


## Takes a `room`, `error` or `closed` message; anything else, and a broken `room`, is ignored.
## True when the message changed the state.
func apply(message: Dictionary) -> bool:
	match message.get("type"):
		"room":
			return _apply_room(message)
		"error":
			return _apply_error(message)
		"closed":
			if status == Status.IN_ROOM:
				status = Status.CLOSED
				error = "closed"
				return true
	return false


## The connection is gone: a room that had been entered is closed, else it failed.
func lose_connection() -> void:
	if status == Status.CLOSED or status == Status.FAILED:
		return
	status = Status.CLOSED if status == Status.IN_ROOM else Status.FAILED
	error = "disconnected"


func is_host() -> bool:
	return status == Status.IN_ROOM and slot == 0


## The members other than this device's player (0 to `RoomProtocol.MAX_FRIENDS`).
func friend_count() -> int:
	return maxi(members.size() - 1, 0)


## Everybody in the room, this device's player included.
func people() -> int:
	return members.size()


func _apply_room(message: Dictionary) -> bool:
	if status == Status.CLOSED or status == Status.FAILED:
		return false
	var new_code: Variant = message.get("code")
	var you: Variant = message.get("you")
	var seats: Variant = message.get("members")
	if not (new_code is String and (you is int or you is float) and seats is Array):
		return false
	var list: Array = seats
	if list.is_empty() or list.size() > RoomProtocol.MAX_MEMBERS:
		return false
	var new_members: Array[Dictionary] = []
	for seat: Variant in list:
		if not seat is Dictionary:
			return false
		new_members.append(RoomProtocol.member_from_wire(seat))
	var new_slot: int = RoomProtocol.whole(you, -1)
	if new_slot < 0 or new_slot >= RoomProtocol.MAX_MEMBERS:
		return false
	status = Status.IN_ROOM
	code = new_code
	slot = new_slot
	started = message.get("started") == true
	members = new_members
	error = ""
	return true


# A reason while in a room (a message that was too big) keeps the room; before it, it fails.
func _apply_error(message: Dictionary) -> bool:
	var reason: Variant = message.get("reason")
	if not reason is String:
		return false
	if status == Status.CLOSED or status == Status.FAILED:
		return false
	error = reason
	if status != Status.IN_ROOM:
		status = Status.FAILED
	return true
