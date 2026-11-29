class_name RoomLink
extends RefCounted
## The code of a room and how it travels: typed, scanned, in the game's address (`?room=CODE`)
## and in the address of the room socket (spec 14, D14, D19). Pure rules.

const CODE_PARAMETER: String = "room"
const SOCKET_PATH: String = "/rooms"


## A typed code, a plain scanned code or a link with `?room=CODE`: upper case, letters only, at
## most `RoomProtocol.CODE_LENGTH`. A link without the parameter gives an empty code.
static func normalize(text: String) -> String:
	var scanned: String = text.strip_edges()
	var query_start: int = scanned.find("?")
	if query_start < 0:
		return _letters(scanned)
	var query: String = scanned.substr(query_start + 1)
	var fragment_start: int = query.find("#")
	if fragment_start >= 0:
		query = query.substr(0, fragment_start)
	for pair: String in query.split("&"):
		var parts: PackedStringArray = pair.split("=", true, 1)
		if parts.size() == 2 and parts[0] == CODE_PARAMETER:
			return _letters(parts[1].uri_decode())
	return ""


## True for a code of exactly `RoomProtocol.CODE_LENGTH` upper-case letters.
static func is_complete(code: String) -> bool:
	return code.length() == RoomProtocol.CODE_LENGTH and _letters(code) == code


## The text of a room's QR code: the game's address with the code.
static func link(address: String, code: String) -> String:
	return "%s?%s=%s" % [address, CODE_PARAMETER, normalize(code).uri_encode()]


## The code in the game's own address (`?room=<CODE>`), or an empty string.
static func code_from_address(address: String) -> String:
	if address.find("?") < 0:
		return ""
	return normalize(address)


## The address of the room socket for the server's HTTP address: `http://x/api` gives
## `ws://x/api/rooms` and `https://` gives `wss://`.
static func socket_url(base_url: String) -> String:
	var base: String = base_url.strip_edges().rstrip("/")
	if base.begins_with("https://"):
		base = "wss://" + base.substr("https://".length())
	elif base.begins_with("http://"):
		base = "ws://" + base.substr("http://".length())
	elif not base.begins_with("ws://") and not base.begins_with("wss://"):
		base = "ws://" + base
	return base + SOCKET_PATH


static func _letters(text: String) -> String:
	var result: String = ""
	for character: String in text.to_upper():
		if character >= "A" and character <= "Z":
			result += character
		if result.length() == RoomProtocol.CODE_LENGTH:
			break
	return result
