extends GutTest
## The developer page (spec 17 Step 15, D19, D20; S24–S28, S33, S37): the code prompt first when
## developer mode is off, the Music section with its rows and buttons, the reasons of refused
## actions, play and stop, the copied request, the read-only notice when the tools are not allowed,
## and the layout at the desktop sizes. The music tools work in a temporary folder under
## `user://test/music/` with tiny fake files; nothing touches `res://assets/music`.

const PAGE: PackedScene = preload("res://scenes/dev/dev_page.tscn")
const ROOT: String = "user://test/music/page"
const SECTION: String = "Margin/Column/Scroll/Rows/MusicSection"
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"desktop 1920x1080": Vector2i(1920, 1080),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _tools: MusicTools


func before_each() -> void:
	_remove_folder(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT.path_join("dev").path_join("files"))
	_tools = MusicTools.new()
	_tools.root = ROOT
	_tools.allowed_override = true
	_tools.stream_factory = func(bytes: PackedByteArray) -> AudioStream:
		return _stream() if bytes.size() > 0 else null
	GameState.reset()


func after_each() -> void:
	_remove_folder(ROOT)


func _stream() -> AudioStreamWAV:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.data = PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0])
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = 8
	return stream


func _candidate(id: String, chosen: bool = false, licence: String = "CC0") -> Dictionary:
	return {
		"id": id,
		"title": "Title " + id,
		"author": "Author " + id,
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


func _remove_folder(folder: String) -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for sub: String in DirAccess.get_directories_at(folder):
		_remove_folder(folder.path_join(sub))
	for file: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)


func _developer_on() -> void:
	GameState.device = DeviceSettings.with_developer(GameState.device, true)


func _page() -> DevPage:
	var page: DevPage = PAGE.instantiate()
	page.tools = _tools
	add_child_autofree(page)
	return page


func _section(page: DevPage) -> MusicSection:
	return page.get_node_or_null(SECTION)


func _row(section: MusicSection, id: String) -> MusicRow:
	return section.get_node("Rows/Row_%s" % id)


func _text(section: MusicSection, path: String) -> String:
	return (section.get_node(path) as Label).text


func _press(section: MusicSection, id: String, button_name: String) -> void:
	(_row(section, id).get_node("Column/Buttons/%s" % button_name) as Button).pressed.emit()


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _content_size(window_size: Vector2i) -> Vector2:
	return Vector2(window_size) / UiScale.total(Vector2(window_size), _base_size())


func test_it_asks_the_code_first_and_shows_the_music_after_the_right_one() -> void:
	_setup(_many(2))
	var page: DevPage = _page()
	var panel: DeveloperCode = page.get_node("DeveloperCode")
	assert_not_null(panel, "the code prompt is there")
	assert_null(_section(page), "no section before the code")
	assert_false(GameState.device["developer"])
	assert_true(panel.submit(QrPassword.PASSWORD))
	assert_not_null(_section(page))
	assert_true(GameState.device["developer"], "developer mode is on")
	assert_true(panel.is_queued_for_deletion(), "the prompt is gone")


func test_a_wrong_code_shows_a_message_and_no_section() -> void:
	_setup(_many(2))
	var page: DevPage = _page()
	var panel: DeveloperCode = page.get_node("DeveloperCode")
	for wrong: String in ["m6d2", " M6D2", ""]:
		assert_false(panel.submit(wrong), "'%s'" % wrong)
		assert_ne(panel.get_node("Layout/Middle/Panel/Column/Message").text, "", wrong)
	assert_null(_section(page))
	assert_false(GameState.device["developer"])


func test_with_developer_mode_on_it_opens_straight_to_the_music_section() -> void:
	_setup(_many(2))
	_developer_on()
	var page: DevPage = _page()
	assert_null(page.get_node_or_null("DeveloperCode"))
	var section: MusicSection = _section(page)
	assert_not_null(section)
	assert_eq(_text(section, "Heading"), "Music")
	assert_eq(_text(section, "Counts"), "Candidates 2/15 · Chosen 0/10")
	assert_false((section.get_node("Notice") as Label).visible)


func test_the_rows_show_title_author_source_licence_credit_and_the_chosen_mark() -> void:
	var asked: Dictionary = _candidate("t1", true, "CC BY 3.0")
	asked["credit"] = "Jane Doe, as the source asks"
	_setup([_candidate("t0"), asked, _candidate("t2", false, "Made for Hack star")])
	_developer_on()
	var section: MusicSection = _section(_page())
	var first: MusicRow = _row(section, "t0")
	assert_eq(first.get_node("Column/Head/TitleLabel").text, "Title t0")
	assert_eq(first.get_node("Column/AuthorLabel").text, "Author: Author t0")
	assert_eq(first.get_node("Column/CreditLabel").text, "Credit: Author t0")
	assert_eq(first.get_node("Column/Links/SourceLink").uri, "https://example.org/t0")
	assert_eq(
		first.get_node("Column/Links/LicenceLink").uri,
		"https://creativecommons.org/publicdomain/zero/1.0/"
	)
	assert_false(first.get_node("Column/Head/ChosenMark").visible)
	var second: MusicRow = _row(section, "t1")
	assert_true(second.get_node("Column/Head/ChosenMark").visible)
	assert_eq(second.get_node("Column/CreditLabel").text, "Credit: Jane Doe, as the source asks")
	assert_eq(second.get_node("Column/Links/LicenceLink").text, "CC BY 3.0")
	assert_eq(
		second.get_node("Column/Links/LicenceLink").uri,
		"https://creativecommons.org/licenses/by/3.0/"
	)
	assert_eq(_text(section, "Counts"), "Candidates 3/15 · Chosen 1/10")
	var project: MusicRow = _row(section, "t2")
	assert_not_null(project.get_node("Column/Links/LicenceLabel"), "no link for our own music")
	assert_null(project.get_node_or_null("Column/Links/LicenceLink"))


func test_choose_and_unchoose_change_the_files_and_the_counts() -> void:
	_setup(_many(2))
	_developer_on()
	var section: MusicSection = _section(_page())
	_press(section, "t0", "ChooseButton")
	assert_true(FileAccess.file_exists(ROOT.path_join("t0.mp3")), "the file was copied")
	assert_eq(_text(section, "Counts"), "Candidates 2/15 · Chosen 1/10")
	assert_true(_row(section, "t0").get_node("Column/Head/ChosenMark").visible)
	assert_eq(_row(section, "t0").get_node("Column/Buttons/ChooseButton").text, "Unchoose")
	_press(section, "t0", "ChooseButton")
	assert_false(FileAccess.file_exists(ROOT.path_join("t0.mp3")), "the copy was removed")
	assert_eq(_text(section, "Counts"), "Candidates 2/15 · Chosen 0/10")


func test_a_refused_choose_shows_the_reason_and_copies_nothing() -> void:
	var list: Array = _many(11, 10)
	list.append(_candidate("bad", false, "CC BY-NC 4.0"))
	_setup(list)
	_developer_on()
	var section: MusicSection = _section(_page())
	_press(section, "t10", "ChooseButton")
	assert_string_contains(_text(section, "Message"), "Ten tracks are already chosen")
	assert_false(FileAccess.file_exists(ROOT.path_join("t10.mp3")))
	_press(section, "bad", "ChooseButton")
	assert_string_contains(_text(section, "Message"), "licence is not allowed")
	assert_false(FileAccess.file_exists(ROOT.path_join("bad.mp3")))


func test_delete_is_disabled_for_a_chosen_track_and_asks_first_for_another() -> void:
	_setup(_many(3, 1))
	_developer_on()
	var section: MusicSection = _section(_page())
	assert_true(_row(section, "t0").get_node("Column/Buttons/DeleteButton").disabled)
	_press(section, "t1", "DeleteButton")
	assert_string_contains(_text(section, "Message"), "Press Delete again")
	assert_true(
		FileAccess.file_exists(_files().path_join("t1.mp3")), "the first press deletes nothing"
	)
	assert_eq(_row(section, "t1").get_node("Column/Buttons/DeleteButton").text, "Delete again?")
	_press(section, "t1", "DeleteButton")
	assert_false(FileAccess.file_exists(_files().path_join("t1.mp3")), "the second press deletes")
	assert_null(section.get_node_or_null("Rows/Row_t1"))
	assert_true(FileAccess.file_exists(_files().path_join("t2.mp3")), "the others stay")
	assert_eq(_text(section, "Counts"), "Candidates 2/15 · Chosen 1/10")


func test_play_starts_a_stream_one_at_a_time_and_stop_stops_it() -> void:
	_setup(_many(2))
	_developer_on()
	var section: MusicSection = _section(_page())
	var player: AudioStreamPlayer = section.get_node("Player")
	_press(section, "t0", "PlayButton")
	assert_eq(section.playing_id(), "t0")
	assert_not_null(player.stream)
	assert_eq(_row(section, "t0").get_node("Column/Buttons/PlayButton").text, "Stop")
	_press(section, "t1", "PlayButton")
	assert_eq(section.playing_id(), "t1", "one track at a time")
	assert_eq(_row(section, "t0").get_node("Column/Buttons/PlayButton").text, "Play")
	_press(section, "t1", "PlayButton")
	assert_eq(section.playing_id(), "")
	assert_null(player.stream)
	_press(section, "t0", "PlayButton")
	section.get_parent().remove_child(section)
	assert_eq(section.playing_id(), "", "closing the page stops it")
	section.free()


func test_copy_puts_the_request_on_the_clipboard() -> void:
	_setup(_many(2))
	_developer_on()
	var section: MusicSection = _section(_page())
	var copied: Array[String] = []
	section.clipboard_setter = func(text: String) -> void: copied.append(text)
	var request: TextEdit = section.get_node("RequestText")
	assert_false(request.editable)
	assert_eq(request.text, MusicRequest.text(_tools.list()["candidates"]))
	(section.get_node("CopyButton") as Button).pressed.emit()
	assert_eq(copied, [request.text])
	assert_string_contains(copied[0], "Title t0")


func test_where_the_tools_are_not_allowed_there_are_no_buttons_but_copy() -> void:
	_setup(_many(2))
	_tools.allowed_override = false
	_developer_on()
	var chosen: Array[Dictionary] = [_candidate("w0", true)]
	var saved: Callable = Music.tracks_source
	Music.tracks_source = func() -> Array: return chosen
	var section: MusicSection = _section(_page())
	Music.tracks_source = saved
	var notice: Label = section.get_node("Notice")
	assert_true(notice.visible)
	assert_eq(notice.text, MusicSection.NOTICE)
	assert_null(section.get_node_or_null("Rows/Row_t0"), "the files are not even listed")
	var row: MusicRow = _row(section, "w0")
	assert_not_null(row.get_node("Column/Links/SourceLink"), "the chosen tracks are shown")
	assert_null(row.get_node_or_null("Column/Buttons"), "no Play, Choose or Delete")
	assert_not_null(section.get_node("CopyButton"))
	assert_true(FileAccess.file_exists(_files().path_join("t0.mp3")), "nothing was touched")


func test_it_fits_the_desktop_sizes_and_the_others_and_scrolls_with_15_candidates() -> void:
	_setup(_many(15, 3))
	_developer_on()
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var viewport: SubViewport = SubViewport.new()
		viewport.size = size
		viewport.size_2d_override = Vector2i(_content_size(size).round())
		viewport.size_2d_override_stretch = true
		add_child_autofree(viewport)
		var page: DevPage = PAGE.instantiate()
		page.tools = _tools
		viewport.add_child(page)
		await wait_process_frames(3)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scroll: ScrollContainer = page.get_node("Margin/Column/Scroll")
		var rows: Control = page.get_node("Margin/Column/Scroll/Rows")
		var section: MusicSection = _section(page)
		assert_eq(section.get_node("Rows").get_child_count(), 15, label)
		assert_lte(rows.size.x, scroll.size.x + 0.5, "%s: no sideways scroll" % label)
		for node: Control in [section.get_node("Counts"), section.get_node("RequestText")]:
			var box: Rect2 = node.get_global_rect()
			assert_gte(box.position.x, visible_rect.position.x - 0.5, "%s %s" % [label, node.name])
			assert_lte(box.end.x, visible_rect.end.x + 0.5, "%s %s" % [label, node.name])
		for row: Control in section.get_node("Rows").get_children():
			var box: Rect2 = row.get_global_rect()
			assert_lte(box.end.x, visible_rect.end.x + 0.5, "%s %s" % [label, row.name])
		assert_gt(rows.size.y, scroll.size.y, "%s: 15 candidates need the scroll" % label)
		scroll.scroll_vertical = int(rows.size.y)
		await wait_process_frames(2)
		var last: Control = section.get_node("CopyButton")
		assert_lte(
			last.get_global_rect().end.y,
			scroll.get_global_rect().end.y + 0.5,
			"%s: the scroll reaches the end" % label
		)
		viewport.queue_free()
