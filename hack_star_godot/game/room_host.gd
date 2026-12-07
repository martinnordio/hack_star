class_name RoomHost
extends RefCounted
## What the host does with a friend's message (spec 14, D8, D17): turns `input` and `left`
## messages into commands for the match scene. It checks every number, keeps positions inside the
## arena, and lets a friend's fighter be taken over by a bot once (when the friend quits or goes).
## Pure rules, no scene.

## A friend's position is not taken while its fighter dashes and for this long after, so the old
## position does not pull it back.
const AFTER_DASH_SECONDS: float = 0.3

var _start: Dictionary
var _humans: int
var _taken_over: Array[int] = []
var _last_dash: Dictionary = {}


## `start` is the host's start message (`RoomMatch.plan_start`).
func _init(start: Dictionary) -> void:
	_start = start
	_humans = RoomMatch.humans_of(start)


## The commands for one message from the server: `{kind: "move", index, x, z, facing}`,
## `{kind: "fire", index, aim}`, `{kind: "super", index, aim}` or `{kind: "takeover", index}`.
## Messages from the host's own slot or a bot's, with numbers that are not finite, or from a
## fighter already taken over give nothing.
func receive(message: Dictionary, _now: float) -> Array[Dictionary]:
	var commands: Array[Dictionary] = []
	var type: Variant = message.get("type")
	if type != "input" and type != "left":
		return commands
	var slot: Variant = message.get("slot")
	if not slot is int and not (slot is float and is_finite(slot)):
		return commands
	var index: int = RoomMatch.index_of_slot(_start, RoomProtocol.whole(slot, -1))
	if index < 1 or not is_remote(index):
		return commands
	if type == "left" or message.get("quit") == true:
		_taken_over.append(index)
		commands.append({"kind": "takeover", "index": index})
		return commands
	if _is_number(message.get("x")) and _is_number(message.get("z")):
		var bounds: Rect2 = ArenaLayout.bounds()
		(
			commands
			. append(
				{
					"kind": "move",
					"index": index,
					"x": clampf(float(message["x"]), bounds.position.x, bounds.end.x),
					"z": clampf(float(message["z"]), bounds.position.y, bounds.end.y),
					"facing":
					float(message["facing"]) if _is_number(message.get("facing")) else 0.0,
				}
			)
		)
	for kind: String in ["fire", "super"]:
		var aim: Variant = _aim_of(message.get(kind))
		if aim is Vector2:
			commands.append({"kind": kind, "index": index, "aim": aim})
	return commands


## True for a friend's fighter until a bot has taken it over.
func is_remote(index: int) -> bool:
	return index >= 1 and index < _humans and index not in _taken_over


## False while the fighter dashes and for `AFTER_DASH_SECONDS` after: then the host's position
## counts, not the friend's.
func wants_position(index: int, dashing: bool, now: float) -> bool:
	if dashing:
		_last_dash[index] = now
		return false
	return now - float(_last_dash.get(index, -INF)) >= AFTER_DASH_SECONDS


static func _is_number(value: Variant) -> bool:
	return (value is int) or (value is float and is_finite(value))


## A ground direction `[dx, dz]` as a vector; null when it is not two finite numbers or is zero.
static func _aim_of(value: Variant) -> Variant:
	if not value is Array or value.size() != 2:
		return null
	if not _is_number(value[0]) or not _is_number(value[1]):
		return null
	var aim: Vector2 = Vector2(float(value[0]), float(value[1]))
	return aim if aim.length_squared() > 0.0 else null
