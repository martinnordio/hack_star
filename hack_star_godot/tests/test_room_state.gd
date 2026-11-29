extends GutTest
## What the lobby knows about the room (spec 14, D11).


func _member(fighter: String, slot: int) -> Dictionary:
	return {"slot": slot, "fighter": fighter, "skin": "default", "power": 5, "hyper": false}


func _room(you: int, count: int) -> Dictionary:
	var seats: Array[Dictionary] = []
	for slot: int in count:
		seats.append(_member("blaze", slot))
	return {"type": "room", "code": "ABCD", "you": you, "started": false, "members": seats}


func test_a_new_state_is_idle_and_empty() -> void:
	var state: RoomState = RoomState.new()
	assert_eq(state.status, RoomState.Status.IDLE)
	assert_eq(state.code, "")
	assert_eq(state.people(), 0)
	assert_eq(state.friend_count(), 0)
	assert_false(state.is_host())


func test_a_room_message_fills_the_state() -> void:
	var state: RoomState = RoomState.new()
	state.begin_connecting()
	assert_eq(state.status, RoomState.Status.CONNECTING)
	state.apply(_room(0, 2))
	assert_eq(state.status, RoomState.Status.IN_ROOM)
	assert_eq(state.code, "ABCD")
	assert_eq(state.slot, 0)
	assert_true(state.is_host())
	assert_eq(state.people(), 2)
	assert_eq(state.friend_count(), 1)
	assert_false(state.started)
	assert_eq(state.members[1]["slot"], 1)


func test_a_friend_is_not_the_host() -> void:
	var state: RoomState = RoomState.new()
	state.apply(_room(2, 3))
	assert_eq(state.slot, 2)
	assert_false(state.is_host())
	assert_eq(state.friend_count(), 2)


func test_members_are_read_through_the_fighter_on_the_wire() -> void:
	var state: RoomState = RoomState.new()
	var message: Dictionary = _room(0, 2)
	var stand_in: Dictionary = RoomProtocol.member_for("flarekid", "default", 9, true)
	stand_in["slot"] = 1.0
	message["members"] = [_member("blaze", 0), stand_in]
	state.apply(message)
	assert_eq(state.members[1]["fighter"], "flarekid")
	assert_eq(state.members[1]["power"], 9)
	assert_true(state.members[1]["hyper"])
	assert_eq(state.members[1]["slot"], 1)


func test_a_new_room_message_replaces_the_members() -> void:
	var state: RoomState = RoomState.new()
	state.apply(_room(0, 3))
	state.apply(_room(0, 2))
	assert_eq(state.people(), 2)


func test_an_error_before_a_room_fails_with_its_reason() -> void:
	var state: RoomState = RoomState.new()
	state.begin_connecting()
	state.apply({"type": "error", "reason": "full"})
	assert_eq(state.status, RoomState.Status.FAILED)
	assert_eq(state.error, "full")


func test_an_error_in_a_room_keeps_the_room() -> void:
	var state: RoomState = RoomState.new()
	state.apply(_room(0, 1))
	state.apply({"type": "error", "reason": "too-big"})
	assert_eq(state.status, RoomState.Status.IN_ROOM)
	assert_eq(state.error, "too-big")
	state.apply(_room(0, 2))
	assert_eq(state.error, "", "a new room message clears it")


func test_closed_ends_a_room_and_nothing_revives_it() -> void:
	var state: RoomState = RoomState.new()
	state.apply(_room(1, 2))
	state.apply({"type": "closed"})
	assert_eq(state.status, RoomState.Status.CLOSED)
	assert_eq(state.error, "closed")
	assert_false(state.is_host())
	state.apply(_room(1, 2))
	assert_eq(state.status, RoomState.Status.CLOSED)


func test_a_lost_connection_closes_a_room_and_fails_a_join() -> void:
	var in_room: RoomState = RoomState.new()
	in_room.apply(_room(1, 2))
	in_room.lose_connection()
	assert_eq(in_room.status, RoomState.Status.CLOSED)
	assert_eq(in_room.error, "disconnected")
	var connecting: RoomState = RoomState.new()
	connecting.begin_connecting()
	connecting.lose_connection()
	assert_eq(connecting.status, RoomState.Status.FAILED)
	assert_eq(connecting.error, "disconnected")


func test_a_lost_connection_does_not_replace_an_earlier_reason() -> void:
	var state: RoomState = RoomState.new()
	state.begin_connecting()
	state.apply({"type": "error", "reason": "no-room"})
	state.lose_connection()
	assert_eq(state.error, "no-room")


func test_other_messages_and_broken_rooms_are_ignored() -> void:
	var state: RoomState = RoomState.new()
	state.apply({"type": "start"})
	state.apply({"type": "state"})
	state.apply({"type": "room", "code": 5, "you": 0, "members": []})
	state.apply({"type": "room", "code": "ABCD", "you": 0, "members": []})
	state.apply({"type": "room", "code": "ABCD", "you": "a", "members": [{}]})
	state.apply({"type": "room", "code": "ABCD", "you": 7, "members": [{}]})
	state.apply({"type": "room", "code": "ABCD", "you": 0, "members": [1]})
	state.apply({"type": "room", "code": "ABCD", "you": 0, "members": [{}, {}, {}, {}]})
	state.apply({"type": "error", "reason": 5})
	assert_eq(state.status, RoomState.Status.IDLE)
	assert_eq(state.people(), 0)
