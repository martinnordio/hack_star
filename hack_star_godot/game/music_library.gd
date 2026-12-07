class_name MusicLibrary
extends RefCounted
## The rules of the music (spec 17 D15, D16; S18–S22, S27, S33). Pure, so a test can call it
## without audio or files. A track is `{id, title, author, licence, source, file}` and, when the
## source asks for an exact credit, `credit`; a candidate of the developer page also has `chosen`.
## Only CC0, CC BY with its version and music made for the project are allowed; this is a format
## check, the team reads the licence on the source page (S22).

## How many tracks the game can ship.
const MAX_CHOSEN: int = 10
## How many candidate tracks the developer page lists.
const MAX_CANDIDATES: int = 15
const LICENCE_PROJECT: String = "Made for Hack star"

static var _file_pattern: RegEx = _compile("^[\\w-]+\\.mp3$")
static var _id_pattern: RegEx = _compile("^[a-z0-9-]{1,40}$")
static var _cc0_pattern: RegEx = _compile("(?i)^CC0(?: 1\\.0)?$")
static var _by_pattern: RegEx = _compile("(?i)^CC BY ([1-4])\\.0$")


## Whether `licence` is one the game may use: CC0, CC BY 1.0–4.0 or made for the project; never
## NC, ND or SA.
static func is_allowed_licence(licence: String) -> bool:
	var text: String = licence.strip_edges()
	return (
		_cc0_pattern.search(text) != null
		or _by_pattern.search(text) != null
		or text.nocasecmp_to(LICENCE_PROJECT) == 0
	)


## The official page of `licence`, linked in the credits; empty for music made for the project
## and for a licence that is not allowed.
static func licence_url(licence: String) -> String:
	var text: String = licence.strip_edges()
	if _cc0_pattern.search(text) != null:
		return "https://creativecommons.org/publicdomain/zero/1.0/"
	var by: RegExMatch = _by_pattern.search(text)
	if by != null:
		return "https://creativecommons.org/licenses/by/%s.0/" % by.get_string(1)
	return ""


## The tracks of `tracks.json` (`data`: its parsed content) that are well formed and have an
## allowed licence, at most `MAX_CHOSEN`, each id once; anything else is left out.
static func parse_tracks(data: Variant) -> Array[Dictionary]:
	var tracks: Array[Dictionary] = []
	if not data is Array:
		return tracks
	for entry: Variant in data:
		var track: Dictionary = _track_of(entry)
		if track.is_empty() or not is_allowed_licence(track["licence"]):
			continue
		if _index_of(tracks, track["id"]) >= 0 or tracks.size() >= MAX_CHOSEN:
			continue
		tracks.append(track)
	return tracks


## The candidates of `candidates.json` (`data`: its parsed content, `{"tracks": [...]}`): the well
## formed ones with `chosen` (false when missing), at most `MAX_CANDIDATES`, each id once. A
## licence that is not allowed stays in the list (it can be seen and deleted; `choose` refuses it).
static func parse_candidates(data: Variant) -> Array[Dictionary]:
	var candidates: Array[Dictionary] = []
	if not data is Dictionary or not data.get("tracks") is Array:
		return candidates
	for entry: Variant in data["tracks"]:
		var track: Dictionary = _track_of(entry)
		if track.is_empty() or _index_of(candidates, track["id"]) >= 0:
			continue
		if candidates.size() >= MAX_CANDIDATES:
			break
		track["chosen"] = entry.get("chosen") == true
		candidates.append(track)
	return candidates


## The track to play: the one with id `id`, the first when it is gone, `{}` for an empty list.
static func track_for(tracks: Array[Dictionary], id: String) -> Dictionary:
	var index: int = _index_of(tracks, id)
	if index >= 0:
		return tracks[index]
	return tracks[0] if not tracks.is_empty() else {}


## One credit line: the title and the credit the source asks for (else the author) and the licence.
static func credit_line(track: Dictionary) -> String:
	var credit: String = track.get("credit", "")
	var by: String = credit if not credit.is_empty() else track["author"]
	return "%s — %s — %s" % [track["title"], by, track["licence"]]


## `candidates` with track `id` chosen: `{ok, reason, tracks}`; the reason is `unknown`,
## `licence` (not allowed, S22) or `limit` (already `MAX_CHOSEN` chosen). Choosing a chosen track
## changes nothing. `candidates` itself is not changed.
static func choose(candidates: Array[Dictionary], id: String) -> Dictionary:
	var index: int = _index_of(candidates, id)
	if index < 0:
		return _refused("unknown", candidates)
	if candidates[index]["chosen"]:
		return _changed(candidates)
	if not is_allowed_licence(candidates[index]["licence"]):
		return _refused("licence", candidates)
	if _chosen_count(candidates) >= MAX_CHOSEN:
		return _refused("limit", candidates)
	return _changed(_with_chosen(candidates, index, true))


## `candidates` with track `id` not chosen: `{ok, reason, tracks}`; the reason is `unknown`.
static func unchoose(candidates: Array[Dictionary], id: String) -> Dictionary:
	var index: int = _index_of(candidates, id)
	if index < 0:
		return _refused("unknown", candidates)
	return _changed(_with_chosen(candidates, index, false))


## `candidates` without track `id`: `{ok, reason, tracks}`; the reason is `unknown` or `chosen`
## (a chosen track cannot be deleted until it is unchosen, S27).
static func remove(candidates: Array[Dictionary], id: String) -> Dictionary:
	var index: int = _index_of(candidates, id)
	if index < 0:
		return _refused("unknown", candidates)
	if candidates[index]["chosen"]:
		return _refused("chosen", candidates)
	var kept: Array[Dictionary] = candidates.duplicate(true)
	kept.remove_at(index)
	return _changed(kept)


## The tracks the game ships: the chosen candidates, without `chosen`.
static func shipped(candidates: Array[Dictionary]) -> Array[Dictionary]:
	var tracks: Array[Dictionary] = []
	for candidate: Dictionary in candidates:
		if candidate["chosen"]:
			var track: Dictionary = candidate.duplicate(true)
			track.erase("chosen")
			tracks.append(track)
	return tracks


## Whether music plays now: it is on, there are tracks, a match is running and the page is shown.
static func should_play(on: bool, tracks_present: bool, in_match: bool, page_visible: bool) -> bool:
	return on and tracks_present and in_match and page_visible


static func _compile(pattern: String) -> RegEx:
	var regex: RegEx = RegEx.new()
	regex.compile(pattern)
	return regex


# A copy of `entry` with only the known fields when it is a well-formed track, else `{}`.
static func _track_of(entry: Variant) -> Dictionary:
	if not entry is Dictionary:
		return {}
	for key: String in ["id", "title", "author", "licence", "source", "file"]:
		if not entry.get(key) is String:
			return {}
	if _id_pattern.search(entry["id"]) == null or _file_pattern.search(entry["file"]) == null:
		return {}
	if entry["title"].is_empty() or not _is_web_link(entry["source"]):
		return {}
	var track: Dictionary = {}
	for key: String in ["id", "title", "author", "licence", "source", "file"]:
		track[key] = entry[key]
	if entry.get("credit") is String and not entry["credit"].is_empty():
		track["credit"] = entry["credit"]
	return track


static func _is_web_link(text: String) -> bool:
	return text.begins_with("https://") or text.begins_with("http://")


static func _index_of(tracks: Array[Dictionary], id: String) -> int:
	for index: int in tracks.size():
		if tracks[index]["id"] == id:
			return index
	return -1


static func _chosen_count(candidates: Array[Dictionary]) -> int:
	var count: int = 0
	for candidate: Dictionary in candidates:
		if candidate["chosen"]:
			count += 1
	return count


static func _with_chosen(
	candidates: Array[Dictionary], index: int, chosen: bool
) -> Array[Dictionary]:
	var changed: Array[Dictionary] = candidates.duplicate(true)
	changed[index]["chosen"] = chosen
	return changed


static func _changed(tracks: Array[Dictionary]) -> Dictionary:
	return {"ok": true, "reason": "", "tracks": tracks}


static func _refused(reason: String, tracks: Array[Dictionary]) -> Dictionary:
	return {"ok": false, "reason": reason, "tracks": tracks}
