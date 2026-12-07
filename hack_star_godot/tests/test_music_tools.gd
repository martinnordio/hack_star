extends GutTest
## The music tools (spec 17 D2, D3; S26, S27, S37). Everything happens in a temporary folder under
## `user://test/music/` with tiny fake files; nothing touches `res://assets/music`.

const ROOT: String = "user://test/music/tools"

var _tools: MusicTools


func before_each() -> void:
	_remove_folder(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT.path_join("dev").path_join("files"))
	_tools = MusicTools.new()
	_tools.root = ROOT
	_tools.allowed_override = true
	_tools.stream_factory = func(bytes: PackedByteArray) -> AudioStream:
		return AudioStreamWAV.new() if bytes.size() > 0 else null


func after_each() -> void:
	_remove_folder(ROOT)


func _candidate(id: String, chosen: bool = false, licence: String = "CC0") -> Dictionary:
	return {
		"id": id,
		"title": "Title " + id,
		"author": "Author",
		"licence": licence,
		"source": "https://example.org/" + id,
		"file": id + ".mp3",
		"chosen": chosen,
	}


# Writes `candidates.json` and one fake file per candidate; the chosen ones are copied and listed
# in `tracks.json` too.
func _setup(candidates: Array) -> void:
	var shipped: Array = []
	for candidate: Dictionary in candidates:
		_write(_files().path_join(candidate["file"]), "fake " + candidate["id"])
		if candidate["chosen"]:
			_write(ROOT.path_join(candidate["file"]), "fake " + candidate["id"])
			var track: Dictionary = candidate.duplicate()
			track.erase("chosen")
			shipped.append(track)
	_write(_candidates_path(), JSON.stringify({"tracks": candidates}))
	_write(ROOT.path_join("tracks.json"), JSON.stringify(shipped))


func _many(count: int, chosen: int = 0) -> Array:
	var list: Array = []
	for index: int in count:
		list.append(_candidate("t%d" % index, index < chosen))
	return list


func _files() -> String:
	return ROOT.path_join("dev").path_join("files")


func _candidates_path() -> String:
	return ROOT.path_join("dev").path_join("candidates.json")


func _write(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)


func _read_json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _snapshot() -> Dictionary:
	var state: Dictionary = {}
	_collect(ROOT, state)
	return state


func _collect(folder: String, state: Dictionary) -> void:
	for sub: String in DirAccess.get_directories_at(folder):
		_collect(folder.path_join(sub), state)
	for file: String in DirAccess.get_files_at(folder):
		state[folder.path_join(file)] = FileAccess.get_file_as_string(folder.path_join(file))


func _remove_folder(folder: String) -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for sub: String in DirAccess.get_directories_at(folder):
		_remove_folder(folder.path_join(sub))
	for file: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)


func _chosen_ids(candidates: Array) -> Array:
	var ids: Array = []
	for candidate: Dictionary in candidates:
		if candidate["chosen"]:
			ids.append(candidate["id"])
	return ids


func test_when_the_tools_are_not_allowed_every_action_is_refused_and_no_file_changes() -> void:
	_setup([_candidate("a", true), _candidate("b")])
	var before: Dictionary = _snapshot()
	_tools.allowed_override = false
	var refused: Dictionary = {"ok": false, "reason": "tools"}
	assert_eq(_tools.list(), refused, "list")
	assert_eq(_tools.stream_for("a"), refused, "stream_for")
	assert_eq(_tools.choose("b"), refused, "choose")
	assert_eq(_tools.unchoose("a"), refused, "unchoose")
	assert_eq(_tools.delete("b"), refused, "delete")
	assert_eq(_snapshot(), before, "no file changed")


func test_the_real_rule_is_off_on_the_web_and_without_the_project_file() -> void:
	var real: MusicTools = MusicTools.new()
	real.root = ROOT
	assert_true(real.available(), "a desktop run from the project folder")
	real.web_override = true
	assert_false(real.available(), "the web")
	real.web_override = false
	real.project_file = "res://no_such_project.godot"
	assert_false(real.available(), "an export has no project.godot")
	assert_eq(real.choose("a"), {"ok": false, "reason": "tools"})


func test_list_shows_the_candidates_and_their_chosen_flags() -> void:
	_setup([_candidate("a", true), _candidate("b")])
	var result: Dictionary = _tools.list()
	assert_true(result["ok"])
	var candidates: Array = result["candidates"]
	assert_eq(candidates.size(), 2)
	assert_eq(candidates[0]["title"], "Title a")
	assert_eq(candidates[0]["chosen"], true)
	assert_eq(candidates[1]["chosen"], false)


func test_a_missing_folder_lists_nothing_and_breaks_nothing() -> void:
	_remove_folder(ROOT)
	var result: Dictionary = _tools.list()
	assert_true(result["ok"])
	assert_eq(result["candidates"], [])
	assert_eq(_tools.stream_for("a")["reason"], "unknown")
	assert_eq(_tools.choose("a")["reason"], "unknown")
	assert_eq(_tools.unchoose("a")["reason"], "unknown")
	assert_eq(_tools.delete("a")["reason"], "unknown")


func test_stream_for_builds_a_stream_from_the_file() -> void:
	_setup([_candidate("a")])
	var result: Dictionary = _tools.stream_for("a")
	assert_true(result["ok"])
	assert_true(result["stream"] is AudioStream)
	assert_eq(_tools.stream_for("zzz")["reason"], "unknown")
	DirAccess.remove_absolute(_files().path_join("a.mp3"))
	assert_eq(_tools.stream_for("a")["reason"], "missing")


func test_stream_for_refuses_bytes_that_are_no_music() -> void:
	_setup([_candidate("a")])
	_write(_files().path_join("a.mp3"), "")
	assert_eq(_tools.stream_for("a")["reason"], "decode")


func test_choose_copies_the_file_and_writes_tracks_json_without_chosen() -> void:
	_setup([_candidate("a"), _candidate("b")])
	var result: Dictionary = _tools.choose("b")
	assert_true(result["ok"])
	assert_true(FileAccess.file_exists(ROOT.path_join("b.mp3")), "the file was copied")
	assert_eq(FileAccess.get_file_as_string(ROOT.path_join("b.mp3")), "fake b")
	assert_true(FileAccess.file_exists(_files().path_join("b.mp3")), "the candidate file stays")
	var tracks: Array = _read_json(ROOT.path_join("tracks.json"))
	assert_eq(tracks.size(), 1)
	assert_eq(tracks[0]["id"], "b")
	assert_false(tracks[0].has("chosen"), "tracks.json has no chosen flag")
	assert_eq(_chosen_ids(_tools.list()["candidates"]), ["b"], "candidates.json has the choice")


func test_an_eleventh_choose_is_refused_and_copies_nothing() -> void:
	_setup(_many(12, MusicLibrary.MAX_CHOSEN))
	var before: Dictionary = _snapshot()
	var result: Dictionary = _tools.choose("t11")
	assert_false(result["ok"])
	assert_eq(result["reason"], "limit")
	assert_false(FileAccess.file_exists(ROOT.path_join("t11.mp3")), "no copy")
	assert_eq(_snapshot(), before, "no file changed")


func test_a_licence_that_is_not_allowed_is_refused_and_copies_nothing() -> void:
	_setup([_candidate("nc", false, "CC BY-NC 4.0")])
	var before: Dictionary = _snapshot()
	var result: Dictionary = _tools.choose("nc")
	assert_eq(result["reason"], "licence")
	assert_eq(_snapshot(), before, "no file changed")


func test_choose_without_the_candidate_file_is_refused() -> void:
	_setup([_candidate("a")])
	DirAccess.remove_absolute(_files().path_join("a.mp3"))
	assert_eq(_tools.choose("a")["reason"], "missing")
	assert_eq(_chosen_ids(_tools.list()["candidates"]), [])


func test_a_failed_write_leaves_the_lists_and_files_as_they_were() -> void:
	_setup([_candidate("a")])
	DirAccess.remove_absolute(ROOT.path_join("tracks.json"))
	DirAccess.make_dir_recursive_absolute(ROOT.path_join("tracks.json"))
	var before: Dictionary = _snapshot()
	var result: Dictionary = _tools.choose("a")
	assert_eq(result["reason"], "write")
	assert_eq(_snapshot(), before, "candidates.json unchanged, no copy left")
	assert_false(FileAccess.file_exists(ROOT.path_join("a.mp3")))


func test_unchoose_removes_the_copy_and_the_entry() -> void:
	_setup([_candidate("a", true), _candidate("b", true)])
	var result: Dictionary = _tools.unchoose("a")
	assert_true(result["ok"])
	assert_false(FileAccess.file_exists(ROOT.path_join("a.mp3")), "the copy is gone")
	assert_true(FileAccess.file_exists(ROOT.path_join("b.mp3")), "the other copy stays")
	assert_true(FileAccess.file_exists(_files().path_join("a.mp3")), "the candidate stays")
	var tracks: Array = _read_json(ROOT.path_join("tracks.json"))
	assert_eq(tracks.size(), 1)
	assert_eq(tracks[0]["id"], "b")
	assert_eq(_chosen_ids(_tools.list()["candidates"]), ["b"])


func test_delete_of_a_chosen_track_is_refused_and_the_file_stays() -> void:
	_setup([_candidate("a", true)])
	var before: Dictionary = _snapshot()
	var result: Dictionary = _tools.delete("a")
	assert_false(result["ok"])
	assert_eq(result["reason"], "chosen")
	assert_eq(_snapshot(), before)


func test_delete_of_an_unchosen_track_removes_the_entry_and_the_file() -> void:
	_setup([_candidate("a", true), _candidate("b")])
	var result: Dictionary = _tools.delete("b")
	assert_true(result["ok"])
	assert_false(FileAccess.file_exists(_files().path_join("b.mp3")), "the file is gone")
	assert_true(FileAccess.file_exists(_files().path_join("a.mp3")), "the other file stays")
	var ids: Array = []
	for candidate: Dictionary in _tools.list()["candidates"]:
		ids.append(candidate["id"])
	assert_eq(ids, ["a"])
	assert_eq(_read_json(ROOT.path_join("tracks.json")).size(), 1, "tracks.json is unchanged")


func test_a_track_with_a_bad_file_name_is_not_listed_and_cannot_be_used() -> void:
	var bad: Dictionary = _candidate("evil")
	bad["file"] = "..\\x.mp3"
	_setup([_candidate("a"), bad])
	_write(ROOT.path_join("x.mp3"), "outside")
	var candidates: Array = _tools.list()["candidates"]
	assert_eq(candidates.size(), 1, "the bad entry is left out")
	assert_eq(_tools.choose("evil")["reason"], "unknown")
	assert_eq(_tools.delete("evil")["reason"], "unknown")
	assert_eq(_tools.stream_for("evil")["reason"], "unknown")
	assert_true(FileAccess.file_exists(ROOT.path_join("x.mp3")), "nothing outside was touched")
