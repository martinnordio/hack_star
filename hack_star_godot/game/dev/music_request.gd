class_name MusicRequest
extends RefCounted
## The ready-to-copy request for the AI assistant that finds more candidate tracks (spec 17 D21;
## S21, S22, S28). English only (D19); the same candidates give the same text.


## The request, for the current `candidates` (as `MusicTools.list` gives them).
static func text(candidates: Array[Dictionary]) -> String:
	var free: int = MusicLibrary.MAX_CANDIDATES - candidates.size()
	var lines: Array[String] = [
		"Find more candidate music tracks for the game Hack star.",
		"",
		"Moods (styles only: no track may imitate a specific artist or song):",
		"- big-drum anthemic pop-rock",
		"- a funky dance groove",
		"- classic arcade or chiptune game music",
		"",
		"Licences (check them on the source page of each track):",
		"- made for the project, or CC0, or CC BY with its version (for example CC BY 3.0).",
		"- never a licence with NC (non-commercial), ND (no changes) or SA (share-alike).",
		"- no track may copy or sample an existing recording, melody or lyrics.",
		"",
		_amount_line(candidates.size(), free),
		"",
		"Tracks already listed (do not repeat them):",
	]
	lines.append_array(_titles(candidates))
	(
		lines
		. append_array(
			[
				"",
				"For each track, record:",
				"- title",
				"- author",
				"- source link (the page where the licence is shown)",
				"- licence with its version",
				"- the credit the source asks for, word for word (when it asks for one)",
				"- the .mp3 file, saved in assets/music/dev/files/",
			]
		)
	)
	return "\n".join(lines)


static func _amount_line(count: int, free: int) -> String:
	var all: String = "At most %d candidates in total." % MusicLibrary.MAX_CANDIDATES
	if free <= 0:
		return "%s There are %d now: the list is full, delete a track first." % [all, count]
	return "%s There are %d now, so up to %d more can be added." % [all, count, free]


static func _titles(candidates: Array[Dictionary]) -> Array[String]:
	var lines: Array[String] = []
	for candidate: Dictionary in candidates:
		lines.append("- %s (%s)" % [candidate["title"], candidate["author"]])
	if lines.is_empty():
		lines.append("- none yet")
	return lines
