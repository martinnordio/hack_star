class_name AboutCredits
extends RefCounted
## The credits of the About panel (spec 17 Step 13, D18; S23): one line per shipped track, read
## from the same track list the music plays, so the credits always match the build. Pure.


## The credit lines of `tracks`: `{title, source, credit, licence, licence_url}`. A track that is
## not well formed or has a licence that is not allowed is left out (as `MusicLibrary` does).
## `credit` is the credit the source asks for, else the author; `licence_url` is the official
## Creative Commons page, empty for music made for the project.
static func lines(tracks: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for track: Dictionary in MusicLibrary.parse_tracks(tracks):
		var credit: String = track.get("credit", "")
		(
			result
			. append(
				{
					"title": track["title"],
					"source": track["source"],
					"credit": credit if not credit.is_empty() else track["author"],
					"licence": track["licence"],
					"licence_url": MusicLibrary.licence_url(track["licence"]),
				}
			)
		)
	return result


## The lines as BBCode for a `RichTextLabel`, one per line of text: the title linked to its source,
## the credit, and the licence linked to its page when it has one.
static func bbcode(credit_lines: Array[Dictionary]) -> String:
	var rows: Array[String] = []
	for line: Dictionary in credit_lines:
		var licence: String = _plain(line["licence"])
		if not line["licence_url"].is_empty():
			licence = _link(line["licence_url"], licence)
		rows.append(
			(
				"%s — %s — %s"
				% [_link(line["source"], _plain(line["title"])), _plain(line["credit"]), licence]
			)
		)
	return "\n".join(rows)


## The game's version, from `application/config/version`.
static func version() -> String:
	return str(ProjectSettings.get_setting("application/config/version", ""))


static func _link(url: String, text: String) -> String:
	return "[url=%s]%s[/url]" % [url.replace("]", "%5D").replace("[", "%5B"), text]


# A text that cannot open a BBCode tag.
static func _plain(text: String) -> String:
	return text.replace("[", "[lb]")
