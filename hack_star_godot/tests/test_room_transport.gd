extends GutTest
## The two ends of the in-memory transport and the base transport (spec 14, D12).


func test_what_one_end_sends_the_other_takes() -> void:
	var ends: Array[MemoryTransport] = MemoryTransport.pair()
	ends[0].send_text("one")
	ends[0].send_text("two")
	ends[1].send_text("back")
	assert_eq(ends[1].take_messages(), ["one", "two"] as Array[String])
	assert_eq(ends[0].take_messages(), ["back"] as Array[String])


func test_taking_messages_empties_the_inbox() -> void:
	var ends: Array[MemoryTransport] = MemoryTransport.pair()
	ends[0].send_text("one")
	ends[1].take_messages()
	assert_eq(ends[1].take_messages().size(), 0)


func test_the_ends_are_open_at_once_or_after_finish_opening() -> void:
	var open_ends: Array[MemoryTransport] = MemoryTransport.pair()
	assert_eq(open_ends[0].state(), RoomTransport.State.OPEN)
	assert_eq(open_ends[1].state(), RoomTransport.State.OPEN)
	var waiting: Array[MemoryTransport] = MemoryTransport.pair(true)
	assert_eq(waiting[0].state(), RoomTransport.State.CONNECTING)
	waiting[1].send_text("too early")
	assert_eq(waiting[0].take_messages().size(), 0, "a text sent before it is open is dropped")
	waiting[0].finish_opening()
	assert_eq(waiting[0].state(), RoomTransport.State.OPEN)
	assert_eq(waiting[1].state(), RoomTransport.State.OPEN)


func test_closing_one_end_closes_the_other_and_drops_later_texts() -> void:
	var ends: Array[MemoryTransport] = MemoryTransport.pair()
	ends[0].send_text("before")
	ends[0].close()
	assert_eq(ends[0].state(), RoomTransport.State.CLOSED)
	assert_eq(ends[1].state(), RoomTransport.State.CLOSED)
	ends[1].send_text("after")
	ends[0].send_text("after too")
	assert_eq(ends[1].take_messages(), ["before"] as Array[String], "what came before is kept")
	assert_eq(ends[0].take_messages().size(), 0)


func test_an_end_with_no_partner_never_opens_and_remembers_its_address() -> void:
	var alone: MemoryTransport = MemoryTransport.new()
	alone.open("ws://example/api/rooms")
	alone.send_text("lost")
	assert_eq(alone.state(), RoomTransport.State.CONNECTING)
	assert_eq(alone.url, "ws://example/api/rooms")
	assert_eq(alone.take_messages().size(), 0)


func test_the_base_transport_does_nothing_and_is_closed() -> void:
	var base: RoomTransport = RoomTransport.new()
	base.open("ws://example")
	base.send_text("lost")
	base.poll()
	assert_eq(base.state(), RoomTransport.State.CLOSED)
	assert_eq(base.take_messages().size(), 0)
