extends GutTest
## The music player (spec 17 D14; S18, S19): the `Music` autoload with a fake track list and a
## tiny generated stream, so no test needs a music file or audio that plays (headless Godot runs
## the dummy audio driver). The arenas start and stop it.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")

var _saved_source: Callable
var _saved_factory: Callable
var _previous: Node
var _root_size: Vector2i


func before_each() -> void:
	GameState.reset()
	_saved_source = Music.tracks_source
	_saved_factory = Music.stream_factory
	Music.stream_factory = _tiny_stream


func after_each() -> void:
	Music.tracks_source = _saved_source
	Music.stream_factory = _saved_factory
	Music.page_visible = true
	Music.stop()
	GameState.reset()


func _tiny_stream(_track: Dictionary) -> AudioStream:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.data = PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0])
	return stream


func _track(id: String) -> Dictionary:
	return {
		"id": id,
		"title": "Title " + id,
		"author": "Author",
		"licence": "CC0",
		"source": "https://example.org/" + id,
		"file": id + ".mp3",
	}


func _use_tracks(ids: Array[String]) -> void:
	var tracks: Array[Dictionary] = []
	for id: String in ids:
		tracks.append(_track(id))
	Music.tracks_source = func() -> Array: return tracks


func _choose(on: bool, track: String) -> void:
	GameState.device = DeviceSettings.with_music(GameState.device, on, track)


func test_with_music_on_a_start_plays_the_first_track_and_a_stop_ends_it() -> void:
	_use_tracks(["first", "second"])
	assert_false(Music.is_playing(), "nothing before a match")
	Music.start()
	assert_true(Music.is_playing())
	assert_eq(Music.current_track()["id"], "first", "no choice yet: the first track")
	Music.stop()
	assert_false(Music.is_playing())
	assert_true(Music.current_track().is_empty())


func test_the_chosen_track_plays_and_a_gone_one_gives_the_first() -> void:
	_use_tracks(["first", "second"])
	_choose(true, "second")
	Music.start()
	assert_eq(Music.current_track()["id"], "second")
	Music.stop()
	_choose(true, "removed")
	Music.start()
	assert_eq(Music.current_track()["id"], "first")


func test_with_music_off_nothing_plays() -> void:
	_use_tracks(["first"])
	_choose(false, "")
	Music.start()
	assert_false(Music.is_playing())
	assert_true(Music.current_track().is_empty())


func test_with_no_tracks_or_no_stream_the_game_is_silent_without_an_error() -> void:
	_use_tracks([])
	Music.start()
	assert_false(Music.is_playing())
	Music.stop()
	_use_tracks(["first"])
	Music.stream_factory = func(_track: Dictionary) -> AudioStream: return null
	Music.start()
	assert_false(Music.is_playing(), "a file that cannot be read is silent")
	Music.stop()
	Music.tracks_source = func() -> Array: return ["not a track", 5]
	Music.start()
	assert_false(Music.is_playing(), "a broken list is silent")


func test_a_hidden_page_pauses_and_a_shown_one_goes_on_only_during_a_match() -> void:
	_use_tracks(["first"])
	Music.start()
	Music.set_page_visible(false)
	assert_false(Music.is_playing(), "paused while the tab is hidden")
	assert_eq(Music.current_track()["id"], "first", "the track is still wanted")
	Music.set_page_visible(true)
	assert_true(Music.is_playing(), "goes on when the tab is shown")
	Music.stop()
	Music.set_page_visible(false)
	Music.set_page_visible(true)
	assert_false(Music.is_playing(), "nothing starts after the match ended")


func test_refresh_follows_the_settings_during_a_match_and_starts_nothing_outside_one() -> void:
	_use_tracks(["first", "second"])
	_choose(true, "")
	Music.refresh()
	assert_false(Music.is_playing(), "outside a match nothing starts")
	Music.start()
	_choose(true, "second")
	Music.refresh()
	assert_eq(Music.current_track()["id"], "second", "the new choice plays")
	_choose(false, "second")
	Music.refresh()
	assert_false(Music.is_playing(), "turned off: it stops")
	_choose(true, "second")
	Music.refresh()
	assert_true(Music.is_playing(), "turned on in the match: it plays again")


func test_training_starts_the_music_and_leaving_stops_it() -> void:
	_use_tracks(["first"])
	var arena: Arena = ARENA_SCENE.instantiate()
	add_child(arena)
	await wait_process_frames(1)
	assert_true(Music.is_playing(), "the training arena started it")
	arena.free()
	assert_false(Music.is_playing(), "leaving stopped it")


func test_training_with_music_off_is_silent() -> void:
	_use_tracks(["first"])
	_choose(false, "")
	var arena: Arena = ARENA_SCENE.instantiate()
	add_child_autofree(arena)
	await wait_process_frames(1)
	assert_false(Music.is_playing())


func test_a_match_plays_until_it_is_decided_before_the_result_screen() -> void:
	_use_tracks(["first"])
	GameState.match_settings.bot_count = 1
	GameState.match_settings.countdown_seconds = 0
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	tree.current_scene = placeholder
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.read_player_input = false
	placeholder.add_child(arena)
	await wait_process_frames(2)
	assert_true(Music.is_playing(), "the match started it")
	var bot: Fighter = arena.bots()[0]
	bot.hit(int(bot.health))
	assert_false(Music.is_playing(), "stopped when the match was decided")
	assert_ne(tree.current_scene.scene_file_path, Screens.RESULT, "before the result screen")
	tree.current_scene = _previous
	tree.root.size = _root_size
	placeholder.queue_free()
	await wait_process_frames(1)


func test_leaving_a_match_before_the_end_stops_the_music() -> void:
	_use_tracks(["first"])
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.read_player_input = false
	add_child(arena)
	await wait_process_frames(2)
	assert_true(Music.is_playing())
	arena.free()
	assert_false(Music.is_playing())
