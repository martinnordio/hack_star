class_name RoomSnapshot
extends RefCounted
## The host's `state` message (spec 14, D7): `encode` makes it from plain dictionaries and
## `decode` checks and reads it back, on a friend's device. A snapshot as a dictionary is
## `{seq, m, fighters, shots}`: `m` is `Match.view_state()`; a fighter is `{x, z, facing, health,
## out, charge, hyper_charge, hyper_left, dash}` (`out` and `dash` are booleans, the health a
## whole number); a shot is `{id, owner, x, z, dx, dz, speed, range, size, travelled}`.
## Pure rules, no scene and no network.

## More shots than this make a snapshot wrong (a friend ignores it).
const MAX_SHOTS: int = 64
const FIGHTER_COLUMNS: int = 9
const SHOT_COLUMNS: int = 10
const _M_KEYS: Array[String] = ["phase", "elapsed", "overtime", "result", "place", "alive"]


## The `state` message for `view` (`{seq, m, fighters, shots}`). Positions and times are rounded
## to 2 decimals, the meters to 3.
static func encode(view: Dictionary) -> Dictionary:
	var match_view: Dictionary = view.get("m", {})
	var alive: Array[int] = []
	for flag: Variant in match_view.get("alive", []):
		alive.append(1 if flag else 0)
	var fighter_rows: Array = []
	for fighter: Dictionary in view.get("fighters", []):
		(
			fighter_rows
			. append(
				[
					_round(fighter.get("x", 0.0), 2),
					_round(fighter.get("z", 0.0), 2),
					_round(fighter.get("facing", 0.0), 2),
					roundi(float(fighter.get("health", 0))),
					1 if fighter.get("out", false) else 0,
					_round(fighter.get("charge", 0.0), 3),
					_round(fighter.get("hyper_charge", 0.0), 3),
					_round(fighter.get("hyper_left", 0.0), 2),
					1 if fighter.get("dash", false) else 0,
				]
			)
		)
	var shot_rows: Array = []
	for shot: Dictionary in view.get("shots", []):
		(
			shot_rows
			. append(
				[
					roundi(float(shot.get("id", 0))),
					roundi(float(shot.get("owner", 0))),
					_round(shot.get("x", 0.0), 2),
					_round(shot.get("z", 0.0), 2),
					_round(shot.get("dx", 0.0), 2),
					_round(shot.get("dz", 0.0), 2),
					_round(shot.get("speed", 0.0), 2),
					_round(shot.get("range", 0.0), 2),
					_round(shot.get("size", 1.0), 2),
					_round(shot.get("travelled", 0.0), 2),
				]
			)
		)
	return {
		"type": "state",
		"v": RoomProtocol.VERSION,
		"seq": roundi(float(view.get("seq", 0))),
		"m":
		{
			"phase": roundi(float(match_view.get("phase", 0))),
			"elapsed": _round(match_view.get("elapsed", 0.0), 2),
			"overtime": match_view.get("overtime", false) == true,
			"result": roundi(float(match_view.get("result", 0))),
			"place": roundi(float(match_view.get("place", 0))),
			"alive": alive,
		},
		"f": fighter_rows,
		"s": shot_rows,
	}


## The snapshot in `message`, or an empty dictionary when it is not valid: another version, a
## part missing, a row of the wrong length, a number of fighters other than `fighter_count`, a
## number that is not finite, a negative health or more than `MAX_SHOTS` shots.
static func decode(message: Dictionary, fighter_count: int) -> Dictionary:
	if message.get("type") != "state" or not _is_number(message.get("v")):
		return {}
	if RoomProtocol.whole(message["v"], -1) != RoomProtocol.VERSION:
		return {}
	if not _is_number(message.get("seq")):
		return {}
	var raw_shots: Variant = message.get("s")
	if not raw_shots is Array or (raw_shots as Array).size() > MAX_SHOTS:
		return {}
	var match_view: Dictionary = _decode_match(message.get("m"), fighter_count)
	var fighters: Array[Dictionary] = _decode_fighters(message.get("f"), fighter_count)
	var shots: Array[Dictionary] = _decode_shots(raw_shots)
	if match_view.is_empty() or fighters.size() != fighter_count:
		return {}
	if shots.size() != (raw_shots as Array).size():
		return {}
	return {
		"seq": RoomProtocol.whole(message["seq"]),
		"m": match_view,
		"fighters": fighters,
		"shots": shots,
	}


static func _decode_match(value: Variant, fighter_count: int) -> Dictionary:
	if not value is Dictionary:
		return {}
	var source: Dictionary = value
	for key: String in _M_KEYS:
		if not source.has(key):
			return {}
	for key: String in ["phase", "elapsed", "result", "place"]:
		if not _is_number(source[key]):
			return {}
	if not source["overtime"] is bool or not source["alive"] is Array:
		return {}
	var flags: Array = source["alive"]
	if flags.size() != fighter_count:
		return {}
	var alive: Array[int] = []
	for flag: Variant in flags:
		if not _is_number(flag):
			return {}
		alive.append(1 if RoomProtocol.whole(flag, 1) != 0 else 0)
	return {
		"phase": RoomProtocol.whole(source["phase"]),
		"elapsed": float(source["elapsed"]),
		"overtime": source["overtime"],
		"result": RoomProtocol.whole(source["result"]),
		"place": RoomProtocol.whole(source["place"]),
		"alive": alive,
	}


static func _decode_fighters(value: Variant, fighter_count: int) -> Array[Dictionary]:
	var fighters: Array[Dictionary] = []
	if not value is Array or (value as Array).size() != fighter_count:
		return fighters
	for row: Variant in value:
		if not _is_row(row, FIGHTER_COLUMNS) or float(row[3]) < 0.0:
			return [] as Array[Dictionary]
		(
			fighters
			. append(
				{
					"x": float(row[0]),
					"z": float(row[1]),
					"facing": float(row[2]),
					"health": RoomProtocol.whole(row[3]),
					"out": RoomProtocol.whole(row[4]) != 0,
					"charge": float(row[5]),
					"hyper_charge": float(row[6]),
					"hyper_left": float(row[7]),
					"dash": RoomProtocol.whole(row[8]) != 0,
				}
			)
		)
	return fighters


## The shots; stops at the first wrong row (the caller compares the sizes).
static func _decode_shots(value: Array) -> Array[Dictionary]:
	var shots: Array[Dictionary] = []
	for row: Variant in value:
		if not _is_row(row, SHOT_COLUMNS):
			return shots
		(
			shots
			. append(
				{
					"id": RoomProtocol.whole(row[0]),
					"owner": RoomProtocol.whole(row[1]),
					"x": float(row[2]),
					"z": float(row[3]),
					"dx": float(row[4]),
					"dz": float(row[5]),
					"speed": float(row[6]),
					"range": float(row[7]),
					"size": float(row[8]),
					"travelled": float(row[9]),
				}
			)
		)
	return shots


static func _is_row(row: Variant, columns: int) -> bool:
	if not row is Array or (row as Array).size() != columns:
		return false
	for value: Variant in row:
		if not _is_number(value):
			return false
	return true


static func _is_number(value: Variant) -> bool:
	return (value is int) or (value is float and is_finite(value))


static func _round(value: Variant, decimals: int) -> float:
	return snappedf(float(value), pow(10.0, -decimals))
