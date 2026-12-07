class_name SnapshotBuffer
extends RefCounted
## What a friend's device draws from the host's snapshots (spec 14, D9): the last few snapshots
## are kept with the time they arrived, and every other fighter and shot is drawn a little in the
## past, between two snapshots, so the motion is smooth although snapshots come 20 times a
## second. Past the newest snapshot a fighter coasts for a short time, then stands. Pure rules,
## no scene.

## How far in the past the other fighters are drawn (two snapshots).
const DELAY_SECONDS: float = 0.1
## How long a fighter or shot goes on along its last movement when no snapshot comes.
const MAX_EXTRAPOLATE_SECONDS: float = 0.25
const KEEP: int = 8
const _MIN_GAP_SECONDS: float = 0.001

var _entries: Array[Dictionary] = []


## Keeps `snapshot` (from `RoomSnapshot.decode`) that arrived at `now` seconds. A snapshot that
## is not newer than the newest one is dropped.
func push(snapshot: Dictionary, now: float) -> void:
	var time: float = now
	if not _entries.is_empty():
		var newest: Dictionary = _entries.back()
		if int(snapshot.get("seq", 0)) <= int(newest["snap"].get("seq", 0)):
			return
		time = maxf(now, float(newest["time"]) + _MIN_GAP_SECONDS)
	_entries.append({"time": time, "snap": snapshot})
	while _entries.size() > KEEP:
		_entries.pop_front()


## What to draw at `now`: `{seq, m, fighters, shots}` like a snapshot, with the position and
## facing of every fighter and the position of every shot smoothed; the other values (health,
## meters, flags, `m`) are the newest snapshot's. Empty before the first snapshot.
func sample(now: float) -> Dictionary:
	if _entries.is_empty():
		return {}
	var target: float = now - DELAY_SECONDS
	var newest: Dictionary = _entries.back()
	var latest_snapshot: Dictionary = newest["snap"]
	var older: Dictionary = newest
	var newer: Dictionary = newest
	var blend: float = 0.0
	if target < float(_entries[0]["time"]):
		older = _entries[0]
		newer = _entries[0]
	elif target >= float(newest["time"]) or _entries.size() == 1:
		if _entries.size() > 1:
			older = _entries[_entries.size() - 2]
			var gap: float = float(newest["time"]) - float(older["time"])
			var ahead: float = minf(target - float(newest["time"]), MAX_EXTRAPOLATE_SECONDS)
			blend = 1.0 + maxf(ahead, 0.0) / gap
	else:
		for i: int in range(_entries.size() - 1):
			if float(_entries[i + 1]["time"]) > target:
				older = _entries[i]
				newer = _entries[i + 1]
				var span: float = float(newer["time"]) - float(older["time"])
				blend = (target - float(older["time"])) / span
				break
	var fighters: Array[Dictionary] = []
	var older_rows: Array = older["snap"]["fighters"]
	var newer_rows: Array = newer["snap"]["fighters"]
	for i: int in (latest_snapshot["fighters"] as Array).size():
		var row: Dictionary = (latest_snapshot["fighters"][i] as Dictionary).duplicate()
		if i < older_rows.size() and i < newer_rows.size():
			var from: Dictionary = older_rows[i]
			var to: Dictionary = newer_rows[i]
			row["x"] = lerpf(from["x"], to["x"], blend)
			row["z"] = lerpf(from["z"], to["z"], blend)
			row["facing"] = lerp_angle(from["facing"], to["facing"], clampf(blend, 0.0, 1.0))
		fighters.append(row)
	return {
		"seq": latest_snapshot["seq"],
		"m": latest_snapshot["m"],
		"fighters": fighters,
		"shots": _shots_at(latest_snapshot, target - float(newest["time"])),
	}


## The newest snapshot, or an empty dictionary.
func latest() -> Dictionary:
	if _entries.is_empty():
		return {}
	return _entries.back()["snap"]


func is_empty() -> bool:
	return _entries.is_empty()


## Only the shots of the newest snapshot, moved along their direction by `offset` seconds (not
## before they were fired, not past their range, not more than `MAX_EXTRAPOLATE_SECONDS` ahead).
func _shots_at(snapshot: Dictionary, offset: float) -> Array[Dictionary]:
	var shots: Array[Dictionary] = []
	for source: Dictionary in snapshot["shots"]:
		var shot: Dictionary = source.duplicate()
		var speed: float = float(source["speed"])
		if speed > 0.0:
			var travelled: float = float(source["travelled"])
			var latest_offset: float = (maxf(float(source["range"]) - travelled, 0.0)) / speed
			var seconds: float = clampf(
				offset, -travelled / speed, minf(MAX_EXTRAPOLATE_SECONDS, latest_offset)
			)
			shot["x"] = float(source["x"]) + float(source["dx"]) * speed * seconds
			shot["z"] = float(source["z"]) + float(source["dz"]) * speed * seconds
		shots.append(shot)
	return shots
