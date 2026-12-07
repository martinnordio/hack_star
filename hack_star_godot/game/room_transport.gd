class_name RoomTransport
extends RefCounted
## The small interface a room needs to talk to the server (spec 14, D12). This base class does
## nothing and is `CLOSED`; `WebSocketTransport` is the real one and `MemoryTransport` the one of
## the tests.

enum State { CONNECTING, OPEN, CLOSED }


## Starts connecting to `url`.
func open(_url: String) -> void:
	pass


## Sends a text. Dropped unless the transport is `OPEN`.
func send_text(_text: String) -> void:
	pass


## Reads what arrived on the connection; called every frame.
func poll() -> void:
	pass


## The texts received since the last call.
func take_messages() -> Array[String]:
	var none: Array[String] = []
	return none


func state() -> State:
	return State.CLOSED


func close() -> void:
	pass
