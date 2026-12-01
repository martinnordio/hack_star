extends GutTest
## The About screen (spec 17 Step 13, D18; S23, S29, S30): name and version, one credits entry per
## track of `Music.tracks_source` with its links, the tracks note and the MIT licence, in five
## languages and at five sizes. Fake tracks only. Headless, so the layout is checked by rectangles.

const ABOUT: PackedScene = preload("res://scenes/about.tscn")
const ROWS: String = "Margin/Column/Scroll/Rows/"
const MIN_FONT: int = 14
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _saved_source: Callable


func before_each() -> void:
	_saved_source = Music.tracks_source
	_use_tracks([_track("one", "CC BY 4.0", "Jane Doe"), _track("two", "CC0")])


func after_each() -> void:
	Music.tracks_source = _saved_source
	Strings.use("en")


func _track(id: String, licence: String, credit: String = "") -> Dictionary:
	var track: Dictionary = {
		"id": id,
		"title": "Song " + id,
		"author": "Author " + id,
		"licence": licence,
		"source": "https://example.org/" + id,
		"file": id + ".mp3",
	}
	if not credit.is_empty():
		track["credit"] = credit
	return track


func _use_tracks(list: Array) -> void:
	var tracks: Array[Dictionary] = []
	for track: Dictionary in list:
		tracks.append(track)
	Music.tracks_source = func() -> Array: return tracks


func _show() -> Control:
	var screen: Control = autofree(ABOUT.instantiate())
	add_child(screen)
	return screen


func _text(screen: Control, node_name: String) -> String:
	return (screen.get_node(ROWS + node_name) as Label).text


func _credits(screen: Control) -> RichTextLabel:
	return screen.get_node(ROWS + "Credits")


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _content_size(window_size: Vector2i) -> Vector2:
	return Vector2(window_size) / UiScale.total(Vector2(window_size), _base_size())


func _show_in_viewport(size: Vector2i) -> Array:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var screen: Control = ABOUT.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return [viewport, screen]


func test_it_shows_the_name_and_the_version_of_the_project() -> void:
	var screen: Control = _show()
	assert_eq(_text(screen, "GameName"), "Hack star")
	assert_eq(_text(screen, "GameName"), ProjectSettings.get_setting("application/config/name"))
	var version: String = str(ProjectSettings.get_setting("application/config/version"))
	assert_eq(_text(screen, "Version"), "Version " + version)
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "About")


func test_there_is_one_credits_entry_per_track_with_its_links() -> void:
	var credits: RichTextLabel = _credits(_show())
	assert_true(credits.visible)
	assert_true(credits.bbcode_enabled)
	assert_eq(credits.get_parsed_text().split("\n").size(), 2, "one line per track")
	assert_string_contains(credits.get_parsed_text(), "Song one")
	assert_string_contains(credits.get_parsed_text(), "Jane Doe")
	assert_string_contains(credits.get_parsed_text(), "Song two")
	assert_string_contains(credits.text, "[url=https://example.org/one]Song one[/url]")
	assert_string_contains(
		credits.text, "[url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]"
	)
	assert_string_contains(
		credits.text, "[url=https://creativecommons.org/publicdomain/zero/1.0/]CC0[/url]"
	)


func test_the_note_and_the_mit_licence_are_shown() -> void:
	var screen: Control = _show()
	assert_string_contains(_text(screen, "TracksNote"), "unchanged")
	assert_string_contains(_text(screen, "TracksNote"), "not under the MIT licence")
	var mit: String = _text(screen, "MitText")
	assert_true(mit.begins_with("© 2026 Martin Nordio and Mattia Nordio"), mit)
	assert_string_contains(mit, "Permission is hereby granted")
	assert_string_contains(mit, "WITHOUT WARRANTY OF ANY KIND")
	assert_eq(_text(screen, "LicenceHeading"), "Licence of the game (MIT)")


func test_with_no_tracks_it_says_so_and_still_shows_the_licence() -> void:
	_use_tracks([])
	var screen: Control = _show()
	assert_false(_credits(screen).visible)
	assert_true((screen.get_node(ROWS + "NoMusic") as Label).visible)
	assert_eq(_text(screen, "NoMusic"), Strings.t("about.noMusic"))
	assert_string_contains(_text(screen, "MitText"), "Permission is hereby granted")
	assert_string_contains(_text(screen, "TracksNote"), "unchanged")


func test_a_track_that_is_not_allowed_is_not_credited() -> void:
	_use_tracks([_track("nc", "CC BY-NC 4.0")])
	var screen: Control = _show()
	assert_false(_credits(screen).visible)
	assert_true((screen.get_node(ROWS + "NoMusic") as Label).visible)


func test_the_credits_follow_the_track_list() -> void:
	var first: String = _credits(_show()).get_parsed_text()
	_use_tracks([_track("other", "CC BY 3.0", "Someone Else")])
	var second: Control = _show()
	assert_ne(_credits(second).get_parsed_text(), first)
	assert_string_contains(_credits(second).get_parsed_text(), "Song other")
	assert_string_contains(_credits(second).get_parsed_text(), "Someone Else")
	assert_eq(_credits(second).get_parsed_text().split("\n").size(), 1)


func test_the_texts_follow_the_language() -> void:
	var screen: Control = _show()
	Profile.set_language("de")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Über das Spiel")
	assert_eq(_text(screen, "MusicHeading"), "Musik")
	assert_eq(_text(screen, "Version").split(" ")[0], "Version")
	assert_string_contains(_text(screen, "TracksNote"), "MIT-Lizenz")
	Profile.set_language("es")
	assert_eq(_text(screen, "MusicHeading"), "Música")
	assert_string_contains(_text(screen, "Version"), "Versión")
	assert_eq(_text(screen, "GameName"), "Hack star")
	assert_string_contains(_text(screen, "MitText"), "Permission is hereby granted")


func test_back_goes_home_by_click_and_by_touch() -> void:
	for use_touch: bool in [false, true]:
		var opened: Dictionary = await UiInput.open(self, ABOUT)
		var back: Control = opened["screen"].get_node("Margin/Column/Header/BackButton")
		if use_touch:
			UiInput.touch(opened["viewport"], back)
		else:
			UiInput.click(opened["viewport"], back)
		var shown: Node = await UiInput.settle(self, opened)
		assert_eq(shown.scene_file_path, Screens.HOME, "Back opens home (touch: %s)" % use_touch)
		await UiInput.close(self, shown)


func test_it_fits_every_size_in_every_language_and_the_scroll_reaches_the_end() -> void:
	_use_tracks(
		[
			_track(
				"long",
				"CC BY 4.0",
				"A very long credit that the source asks for " + "word ".repeat(40)
			),
			_track("two", "CC0"),
		]
	)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var screen: Control = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scroll: ScrollContainer = screen.get_node("Margin/Column/Scroll")
		var rows: Control = screen.get_node(ROWS.trim_suffix("/"))
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			var where: String = "%s %s" % [label, language_id]
			for node_name: String in [
				"GameName", "Version", "MusicHeading", "Credits", "TracksNote", "MitText"
			]:
				var control: Control = screen.get_node(ROWS + node_name)
				var box: Rect2 = control.get_global_rect()
				assert_gte(
					box.position.x, visible_rect.position.x - 0.5, "%s %s" % [where, node_name]
				)
				assert_lte(box.end.x, visible_rect.end.x + 0.5, "%s %s" % [where, node_name])
				var size_name: String = (
					"normal_font_size" if control is RichTextLabel else "font_size"
				)
				var font_size: int = control.get_theme_font_size(size_name)
				assert_gte(font_size, MIN_FONT, "%s %s text" % [where, node_name])
			assert_lte(rows.size.x, scroll.size.x + 0.5, "%s: no sideways scroll" % where)
		scroll.scroll_vertical = int(rows.size.y)
		await wait_process_frames(2)
		var last: Control = screen.get_node(ROWS + "MitText")
		assert_lte(
			last.get_global_rect().end.y,
			scroll.get_global_rect().end.y + 0.5,
			"%s: the scroll reaches the licence's end" % label
		)
		shown[0].queue_free()
