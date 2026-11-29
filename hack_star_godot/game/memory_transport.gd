class_name MemoryTransport
extends RoomTransport
## Two linked ends in memory for tests (spec 14, D12): what one end sends the other takes, and
## closing one end closes the other. An end with no partner stays `CONNECTING`.

## The address the end was asked to open (to check which server a room talks to).
var url: String = ""

var _state: State = State.CONNECTING
# Weak, so two ends that are no longer used are freed instead of keeping each other alive.
var _partner: WeakRef = null
var _inbox: Array[String] = []


## Two linked ends. They are `OPEN` at once, or `CONNECTING` until `finish_opening()`.
static func pair(connecting: bool = false) -> Array[MemoryTransport]:
	var first: MemoryTransport = MemoryTransport.new()
	var second: MemoryTransport = MemoryTransport.new()
	first._partner = weakref(second)
	second._partner = weakref(first)
	if not connecting:
		first._state = State.OPEN
		second._state = State.OPEN
	var ends: Array[MemoryTransport] = [first, second]
	return ends


## Both ends become `OPEN` (the connection got through).
func finish_opening() -> void:
	var other: MemoryTransport = _peer()
	if _state == State.CONNECTING and other != null:
		_state = State.OPEN
		other._state = State.OPEN


func open(address: String) -> void:
	url = address


func send_text(text: String) -> void:
	var other: MemoryTransport = _peer()
	if _state != State.OPEN or other == null:
		return
	other._inbox.append(text)


func take_messages() -> Array[String]:
	var texts: Array[String] = _inbox.duplicate()
	_inbox.clear()
	return texts


func state() -> State:
	return _state


func close() -> void:
	_state = State.CLOSED
	var other: MemoryTransport = _peer()
	if other != null:
		other._state = State.CLOSED


func _peer() -> MemoryTransport:
	if _partner == null:
		return null
	return _partner.get_ref() as MemoryTransport
