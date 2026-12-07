extends GutTest
## The Music block of the Settings (spec 17 Step 12, D17; S18, S29, S30): the switch (on the first
## time) and one button per shipped track, saved at once in the device block and shared by every
## account, the About button, and the layout at five sizes in five languages. Fake tracks only: no
## test reads a music file. Headless, so the layout is checked with rectangles.

const SETTINGS: PackedScene = preload("res://scenes/settings.tscn")
const TEST_SAVE: String = "user://test/settings_music.json"
const ROWS: String = "Margin/Column/ContentScroll/Rows/"
const MIN_TARGET: float = 44.0
const MIN_FONT: int = 14
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _player_save_path: String = ""
var _saved_source: Callable
var _saved_factory: Callable


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	GameState.entrance_played = true
	GameState.clock = func() -> int: return 1_764_000_000
	_saved_source = Music.tracks_source
	_saved_factory = Music.stream_factory
	Music.stream_factory = _tiny_stream
	_use_tracks(["first-song", "second-song", "third-song"])


func after_each() -> void:
	Music.tracks_source = _saved_source
	Music.stream_factory = _saved_factory
	Music.stop()
	Strings.use("en")


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _tiny_stream(_track: Dictionary) -> AudioStream:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.data = PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0])
	return stream


func _use_tracks(ids: Array[String]) -> void:
	var tracks: Array[Dictionary] = []
	for id: String in ids:
		(
			tracks
			. append(
				{
					"id": id,
					"title": "Title " + id,
					"author": "Author",
					"licence": "CC0",
					"source": "https://example.org/" + id,
					"file": id + ".mp3",
				}
			)
		)
	Music.tracks_source = func() -> Array: return tracks


func _show() -> Control:
	var screen: Control = autofree(SETTINGS.instantiate())
	add_child(screen)
	return screen


func _switch(screen: Control) -> Button:
	return screen.get_node(ROWS + "MusicSwitch")


func _track(screen: Control, id: String) -> Button:
	return screen.get_node(ROWS + "MusicTracksRow/Track_" + id)


func _pressed_tracks(screen: Control) -> Array[String]:
	var pressed: Array[String] = []
	for button: Button in screen.get_node(ROWS + "MusicTracksRow").get_children():
		if button.button_pressed:
			pressed.append(button.name)
	return pressed


# What a new game would read from the file: a fresh state, loaded from the save.
func _reload() -> void:
	GameState.reset()
	GameState.load_saved()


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
	var screen: Control = SETTINGS.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return [viewport, screen]


func test_music_is_on_the_first_time_and_the_switch_shows_it() -> void:
	var screen: Control = _show()
	assert_true(GameState.device["music"]["on"])
	assert_true(_switch(screen).button_pressed)
	assert_eq(_switch(screen).text, "Music: on")
	assert_eq(screen.get_node(ROWS + "MusicHeading").text, "Music")


func test_a_tap_on_the_switch_turns_music_off_and_it_is_in_the_save_file() -> void:
	var screen: Control = _show()
	_switch(screen).pressed.emit()
	assert_false(GameState.device["music"]["on"])
	assert_false(_switch(screen).button_pressed)
	assert_eq(_switch(screen).text, "Music: off")
	_reload()
	assert_false(GameState.device["music"]["on"], "kept after a restart")
	var again: Control = _show()
	assert_false(_switch(again).button_pressed, "the switch shows the saved choice")
	_switch(again).pressed.emit()
	_reload()
	assert_true(GameState.device["music"]["on"], "and back on")


func test_the_choice_is_the_same_after_switching_account() -> void:
	var first: String = Profile.current_id()
	var other: String = Profile.add_account("Luca")["id"]
	var screen: Control = _show()
	_switch(screen).pressed.emit()
	_track(screen, "second-song").pressed.emit()
	Profile.switch_to(first)
	assert_false(_switch(screen).button_pressed, "music off for every account")
	assert_eq(_pressed_tracks(screen), ["Track_second-song"])
	Profile.switch_to(other)
	assert_false(GameState.device["music"]["on"])
	assert_eq(GameState.device["music"]["track"], "second-song")
	_reload()
	assert_eq(GameState.device["music"], {"on": false, "track": "second-song"})


func test_there_is_a_button_for_each_track_and_the_first_is_chosen_at_first() -> void:
	var screen: Control = _show()
	var row: Node = screen.get_node(ROWS + "MusicTracksRow")
	assert_eq(row.get_child_count(), 3)
	assert_eq(_track(screen, "second-song").text, "Title second-song")
	assert_eq(_pressed_tracks(screen), ["Track_first-song"], "no choice yet: the first")
	assert_eq(GameState.device["music"]["track"], "", "nothing is saved until a tap")
	assert_true(row.visible)
	assert_false(screen.get_node(ROWS + "MusicNone").visible)


func test_a_track_button_saves_the_track_and_music_plays_it_in_the_next_match() -> void:
	var screen: Control = _show()
	_track(screen, "third-song").pressed.emit()
	assert_eq(_pressed_tracks(screen), ["Track_third-song"])
	_reload()
	assert_eq(GameState.device["music"]["track"], "third-song", "saved at once")
	assert_false(Music.is_playing(), "nothing plays outside a match")
	Music.start()
	assert_eq(Music.current_track()["id"], "third-song")
	assert_true(Music.is_playing())
	Music.stop()


func test_a_gone_track_shows_the_first_one_chosen() -> void:
	GameState.device = DeviceSettings.with_music(GameState.device, true, "removed-track")
	var screen: Control = _show()
	assert_eq(_pressed_tracks(screen), ["Track_first-song"])


func test_with_no_track_the_block_says_so_and_the_switch_still_saves() -> void:
	_use_tracks([])
	var screen: Control = _show()
	var none: Label = screen.get_node(ROWS + "MusicNone")
	assert_true(none.visible)
	assert_eq(none.text, "There are no music tracks on this device.")
	assert_false(screen.get_node(ROWS + "MusicTracksRow").visible)
	assert_false(screen.get_node(ROWS + "MusicTrackHeading").visible)
	_switch(screen).pressed.emit()
	_reload()
	assert_false(GameState.device["music"]["on"])


func test_another_tab_changing_the_music_shows_on_the_open_screen() -> void:
	var screen: Control = _show()
	GameState.device = DeviceSettings.with_music(GameState.device, false, "second-song")
	GameState.progress_changed.emit()
	assert_false(_switch(screen).button_pressed)
	assert_eq(_pressed_tracks(screen), ["Track_second-song"])


func test_turning_music_off_stops_a_running_track() -> void:
	var screen: Control = _show()
	Music.start()
	assert_true(Music.is_playing())
	_switch(screen).pressed.emit()
	assert_false(Music.is_playing(), "the running track follows the switch")
	Music.stop()


func test_the_about_button_is_there_and_leads_to_the_about_screen() -> void:
	var screen: Control = _show()
	var about: Button = screen.get_node(ROWS + "AboutButton")
	assert_eq(about.text, "About")
	assert_eq(about.pressed.get_connections().size(), 1)
	assert_true(Screens.ABOUT.ends_with("/about.tscn"))
	assert_true(Screens.DEV.ends_with("/dev_page.tscn"))


func test_every_text_of_the_block_follows_the_language() -> void:
	var screen: Control = _show()
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		assert_eq(
			screen.get_node(ROWS + "MusicHeading").text,
			Strings.in_language(language_id, "music.title"),
			language_id
		)
		assert_eq(_switch(screen).text, Strings.in_language(language_id, "music.on"), language_id)
		assert_eq(
			screen.get_node(ROWS + "AboutButton").text,
			Strings.in_language(language_id, "settings.about"),
			language_id
		)
		assert_eq(
			screen.get_node(ROWS + "MusicTrackHeading").text,
			Strings.in_language(language_id, "music.track"),
			language_id
		)
	assert_eq(_switch(screen).text, "Musica: attiva")
	_switch(screen).pressed.emit()
	assert_eq(_switch(screen).text, "Musica: disattiva")


func test_the_new_rows_fit_every_size_in_every_language_and_the_scroll_reaches_the_end() -> void:
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var screen: Control = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scale: float = UiScale.total(Vector2(size), _base_size())
		var scroll: ScrollContainer = screen.get_node("Margin/Column/ContentScroll")
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			var controls: Array[Button] = [
				_switch(screen),
				screen.get_node(ROWS + "AboutButton"),
				screen.get_node(ROWS + "DeveloperSwitch"),
				screen.get_node(ROWS + "DeveloperPageButton"),
				screen.get_node(ROWS + "ResetButton"),
			]
			for button: Button in screen.get_node(ROWS + "MusicTracksRow").get_children():
				controls.append(button)
			for button: Button in controls:
				var where: String = "%s %s %s" % [label, language_id, button.name]
				var box: Rect2 = button.get_global_rect()
				assert_gte(box.position.x, visible_rect.position.x - 0.5, where)
				assert_lte(box.end.x, visible_rect.end.x + 0.5, where)
				assert_gte(box.size.y * scale, MIN_TARGET, where)
				assert_gte(button.get_theme_font_size("font_size"), MIN_FONT, where)
			var rows: Control = screen.get_node(ROWS.trim_suffix("/"))
			assert_lte(
				rows.size.x, scroll.size.x + 0.5, "%s %s: no sideways scroll" % [label, language_id]
			)
		scroll.scroll_vertical = int(screen.get_node(ROWS.trim_suffix("/")).size.y)
		await wait_process_frames(2)
		var last: Button = screen.get_node(ROWS + "ResetButton")
		assert_lte(
			last.get_global_rect().end.y,
			scroll.get_global_rect().end.y + 0.5,
			"%s: the scroll reaches the last button" % label
		)
		shown[0].queue_free()
