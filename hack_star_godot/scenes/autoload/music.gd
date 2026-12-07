extends Node
## The music of the matches (spec 17 D14; S18, S19). One looping `AudioStreamPlayer` plays the
## track the device chose (`GameState.device`) while a match runs: `Arena` calls `start()` when it
## begins and `stop()` when it ends or is left (`MatchArena` and `GuestArena` also stop it when the
## match is decided). It pauses while the page is hidden. With music off, without tracks or when a
## file cannot be read the game is silent; nothing here raises an error. The tracks are the
## git-ignored `assets/music/tracks.json` of the developer's computer (spec 17 D3).

const TRACKS_PATH: String = "res://assets/music/tracks.json"
const FOLDER: String = "res://assets/music/"
const VOLUME_DB: float = -6.0

## What gives the track list (`Array[Dictionary]`, see `MusicLibrary`); a test replaces it. By
## default it reads `TRACKS_PATH`; an absent or broken file gives an empty list.
var tracks_source: Callable = _read_tracks
## What makes the stream of a track (`func(track: Dictionary) -> AudioStream`, null for none); a
## test replaces it. By default the imported file, else the raw file of a desktop run.
var stream_factory: Callable = _load_stream
## Whether the page is shown (always true outside the web export).
var page_visible: bool = true

var _player: AudioStreamPlayer
var _in_match: bool = false
var _track: Dictionary = {}
var _visibility_callback: JavaScriptObject = null


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.name = "Player"
	_player.bus = &"Master"
	_player.volume_db = VOLUME_DB
	_player.finished.connect(_on_finished)
	add_child(_player)
	if OS.has_feature("web"):
		_watch_page_visibility()


## A match begins: plays the chosen track when music is on and there are tracks.
func start() -> void:
	_in_match = true
	_apply()


## The match is over or left: the music stops.
func stop() -> void:
	_in_match = false
	_apply()


## Whether a track is playing now: a match is running, music is on, a track was loaded and the
## page is shown (a hidden page pauses it).
func is_playing() -> bool:
	return not _track.is_empty() and page_visible


## The track that is wanted now (`{}` for none), also while the page is hidden.
func current_track() -> Dictionary:
	return _track


## The page was hidden or shown: a wanted track pauses or goes on.
func set_page_visible(visible: bool) -> void:
	page_visible = visible
	_apply()


## After a change of the music choice: while a match runs, the right track plays or the music
## stops; outside a match nothing starts.
func refresh() -> void:
	_apply()


# Brings the player in line with the rules: nothing outside a match, else the chosen track.
func _apply() -> void:
	if _player == null:
		return
	var tracks: Array[Dictionary] = []
	if _in_match:
		tracks = _tracks()
	var device: Dictionary = GameState.device
	var wanted: bool = MusicLibrary.should_play(
		device["music"]["on"], not tracks.is_empty(), _in_match, true
	)
	if not wanted:
		_silence()
		return
	var track: Dictionary = MusicLibrary.track_for(tracks, device["music"]["track"])
	if _track.get("id") != track["id"] or _player.stream == null:
		_silence()
		var stream: AudioStream = _stream_of(track)
		if stream == null:
			return
		_player.stream = stream
		_track = track
		_player.play()
	_player.stream_paused = not page_visible


func _silence() -> void:
	_player.stop()
	_player.stream = null
	_player.stream_paused = false
	_track = {}


func _tracks() -> Array[Dictionary]:
	var tracks: Array[Dictionary] = []
	var given: Variant = tracks_source.call()
	if given is Array:
		for track: Variant in given:
			if track is Dictionary:
				tracks.append(track)
	return tracks


func _stream_of(track: Dictionary) -> AudioStream:
	var stream: Variant = stream_factory.call(track)
	return stream if stream is AudioStream else null


# The track ended on its own (a stream that does not loop): plays it again while it is wanted.
func _on_finished() -> void:
	if not _track.is_empty() and page_visible and _in_match:
		_player.play()


func _read_tracks() -> Array[Dictionary]:
	if not FileAccess.file_exists(TRACKS_PATH):
		return []
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(TRACKS_PATH)) != OK:
		return []
	return MusicLibrary.parse_tracks(json.data)


func _load_stream(track: Dictionary) -> AudioStream:
	var path: String = FOLDER + track["file"]
	if ResourceLoader.exists(path):
		var imported: Variant = load(path)
		if imported is AudioStream:
			return imported
	if OS.has_feature("web") or not FileAccess.file_exists(path):
		return null
	var stream: AudioStreamMP3 = AudioStreamMP3.new()
	stream.data = FileAccess.get_file_as_bytes(path)
	stream.loop = true
	return stream if stream.data.size() > 0 else null


# Calls `set_page_visible` when the page is hidden or shown (web only).
func _watch_page_visibility() -> void:
	_visibility_callback = JavaScriptBridge.create_callback(_on_page_visibility)
	var page: JavaScriptObject = JavaScriptBridge.get_interface("document")
	if page != null:
		page.addEventListener("visibilitychange", _visibility_callback)


func _on_page_visibility(_args: Array) -> void:
	set_page_visible(JavaScriptBridge.eval("document.visibilityState") == "visible")
