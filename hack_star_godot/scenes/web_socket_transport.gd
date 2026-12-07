class_name WebSocketTransport
extends RoomTransport
## The real transport of a room (spec 14, D12): one `WebSocketPeer` to the room socket of the
## server. The server reads text only, so everything goes as text.

## Room messages are far smaller than the server's 64 KB limit; the buffers leave room for it.
const BUFFER_BYTES: int = 262144

var _peer: WebSocketPeer = null
var _received: Array[String] = []


func open(url: String) -> void:
	close()
	var peer: WebSocketPeer = WebSocketPeer.new()
	peer.inbound_buffer_size = BUFFER_BYTES
	peer.outbound_buffer_size = BUFFER_BYTES
	if peer.connect_to_url(url) != OK:
		return
	_peer = peer


func send_text(text: String) -> void:
	if state() == State.OPEN:
		_peer.send_text(text)


func poll() -> void:
	if _peer == null:
		return
	_peer.poll()
	while _peer.get_available_packet_count() > 0:
		_received.append(_peer.get_packet().get_string_from_utf8())


func take_messages() -> Array[String]:
	var taken: Array[String] = _received
	_received = []
	return taken


func state() -> State:
	if _peer == null:
		return State.CLOSED
	match _peer.get_ready_state():
		WebSocketPeer.STATE_CONNECTING:
			return State.CONNECTING
		WebSocketPeer.STATE_OPEN:
			return State.OPEN
	return State.CLOSED


func close() -> void:
	if _peer != null:
		_peer.close()
	_peer = null
	_received = []
