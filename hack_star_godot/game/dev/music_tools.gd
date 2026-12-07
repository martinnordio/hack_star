class_name MusicTools
extends RefCounted
## The file part of the developer page's music tools (spec 17 D2, D3; S26, S27, S37). It lists,
## plays, chooses, unchooses and deletes the candidate tracks in the git-ignored `assets/music/`
## folder, and only on the developer's own computer: a web game, an exported game and every other
## device get `{"ok": false, "reason": "tools"}` from every action. English only (D19).
## Layout of `root`: `tracks.json` (the chosen tracks, read by the game), `<file>.mp3` (copies of
## the chosen tracks), `dev/candidates.json` and `dev/files/<file>.mp3` (the candidates).

const DEFAULT_ROOT: String = "res://assets/music"

## The music folder; a test gives a folder under `user://test/music/`.
var root: String = DEFAULT_ROOT
## A test variable: `true` or `false` replaces `available()`; null keeps the real rule.
var allowed_override: Variant = null
## A test variable: `true` or `false` replaces `OS.has_feature("web")`; null keeps the real one.
var web_override: Variant = null
## A file that exists only when the game runs from the project folder.
var project_file: String = "res://project.godot"
## Builds a stream from the bytes of an `.mp3` (null when they are no music); a test replaces it.
var stream_factory: Callable = _mp3_stream


## Whether the tools work: a desktop run from the project folder, not the web and not an export.
func available() -> bool:
	if allowed_override != null:
		return allowed_override == true
	var web: bool = OS.has_feature("web") if web_override == null else web_override == true
	return not web and FileAccess.file_exists(project_file)


## `{ok, reason, candidates}`: the candidates with their `chosen` flag; none for a missing folder.
func list() -> Dictionary:
	if not available():
		return _refused("tools")
	return _done(_read_candidates())


## `{ok, reason, stream}`: a looping stream of candidate `id`, from the bytes of its file; the
## reason is `unknown`, `missing` (no file) or `decode` (the bytes are no music).
func stream_for(id: String) -> Dictionary:
	if not available():
		return _refused("tools")
	var track: Dictionary = _find(_read_candidates(), id)
	if track.is_empty():
		return _refused("unknown")
	var path: String = _files_folder().path_join(track["file"])
	if not FileAccess.file_exists(path):
		return _refused("missing")
	var stream: Variant = stream_factory.call(FileAccess.get_file_as_bytes(path))
	if not stream is AudioStream:
		return _refused("decode")
	return {"ok": true, "reason": "", "stream": stream}


## Chooses candidate `id`: copies its file next to `tracks.json` and rewrites both lists. The
## reasons are those of `MusicLibrary.choose` (`unknown`, `licence`, `limit`), `missing` (no
## file) and `write` (nothing is changed then).
func choose(id: String) -> Dictionary:
	if not available():
		return _refused("tools")
	var before: Array[Dictionary] = _read_candidates()
	var result: Dictionary = MusicLibrary.choose(before, id)
	if not result["ok"]:
		return _refused(result["reason"])
	var file: String = _find(before, id)["file"]
	var reason: String = _install(file, result["tracks"], before)
	if not reason.is_empty():
		return _refused(reason)
	return _done(result["tracks"])


## Unchooses candidate `id`: rewrites both lists, then deletes the copy of its file. The reasons
## are `unknown` and `write`.
func unchoose(id: String) -> Dictionary:
	if not available():
		return _refused("tools")
	var before: Array[Dictionary] = _read_candidates()
	var result: Dictionary = MusicLibrary.unchoose(before, id)
	if not result["ok"]:
		return _refused(result["reason"])
	if not _write_lists(result["tracks"], before):
		return _refused("write")
	var file: String = _find(before, id)["file"]
	if not _is_chosen_file(result["tracks"], file):
		DirAccess.remove_absolute(root.path_join(file))
	return _done(result["tracks"])


## Deletes candidate `id`: removes it from `candidates.json`, then deletes its file. The reasons
## are `unknown`, `chosen` (a chosen track is unchosen first, S27) and `write`.
func delete(id: String) -> Dictionary:
	if not available():
		return _refused("tools")
	var before: Array[Dictionary] = _read_candidates()
	var result: Dictionary = MusicLibrary.remove(before, id)
	if not result["ok"]:
		return _refused(result["reason"])
	if not _write_json(_candidates_path(), {"tracks": result["tracks"]}):
		return _refused("write")
	var file: String = _find(before, id)["file"]
	if _find_file(result["tracks"], file).is_empty():
		DirAccess.remove_absolute(_files_folder().path_join(file))
	return _done(result["tracks"])


# Copies `file` next to `tracks.json` and writes the lists: "" when it worked, else the reason; a
# failure leaves the lists and the files as they were.
func _install(file: String, tracks: Array[Dictionary], previous: Array[Dictionary]) -> String:
	var source: String = _files_folder().path_join(file)
	var target: String = root.path_join(file)
	if not FileAccess.file_exists(source):
		return "missing"
	var is_new: bool = not FileAccess.file_exists(target)
	if DirAccess.make_dir_recursive_absolute(root) != OK:
		return "write"
	if DirAccess.copy_absolute(source, target) != OK:
		return "write"
	if _write_lists(tracks, previous):
		return ""
	if is_new:
		DirAccess.remove_absolute(target)
	return "write"


func _mp3_stream(bytes: PackedByteArray) -> AudioStream:
	var stream: AudioStreamMP3 = AudioStreamMP3.new()
	stream.data = bytes
	stream.loop = true
	return stream if stream.data.size() > 0 else null


func _files_folder() -> String:
	return root.path_join("dev").path_join("files")


func _candidates_path() -> String:
	return root.path_join("dev").path_join("candidates.json")


func _tracks_path() -> String:
	return root.path_join("tracks.json")


func _read_candidates() -> Array[Dictionary]:
	if not FileAccess.file_exists(_candidates_path()):
		return []
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(_candidates_path())) != OK:
		return []
	return MusicLibrary.parse_candidates(json.data)


# `tracks.json` first, then `candidates.json`; when the second fails the first goes back.
func _write_lists(candidates: Array[Dictionary], previous: Array[Dictionary]) -> bool:
	if not _write_json(_tracks_path(), MusicLibrary.shipped(candidates)):
		return false
	if _write_json(_candidates_path(), {"tracks": candidates}):
		return true
	_write_json(_tracks_path(), MusicLibrary.shipped(previous))
	return false


func _write_json(path: String, data: Variant) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t") + "\n")
	return file.get_error() == OK


func _find(candidates: Array[Dictionary], id: String) -> Dictionary:
	for candidate: Dictionary in candidates:
		if candidate["id"] == id:
			return candidate
	return {}


func _find_file(candidates: Array[Dictionary], file: String) -> Dictionary:
	for candidate: Dictionary in candidates:
		if candidate["file"] == file:
			return candidate
	return {}


func _is_chosen_file(candidates: Array[Dictionary], file: String) -> bool:
	for candidate: Dictionary in candidates:
		if candidate["chosen"] and candidate["file"] == file:
			return true
	return false


func _done(candidates: Array[Dictionary]) -> Dictionary:
	return {"ok": true, "reason": "", "candidates": candidates}


func _refused(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}
