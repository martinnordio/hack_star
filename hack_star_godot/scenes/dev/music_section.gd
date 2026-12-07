class_name MusicSection
extends VBoxContainer
## The Music section of the developer page (spec 17 D19; S20, S26, S27, S28, S33, S37): the counts,
## one `MusicRow` per candidate track, a message line for the reason of a refused action and the
## ready-to-copy request for the AI assistant. Play / Stop uses the section's own player (one
## track at a time, stopped when the page closes); Choose / Unchoose and Delete go through
## `MusicTools`, which refuse everywhere but the desktop run from the project folder; there the
## rows have no buttons and a notice says so. English only (D19).

const TITLE: String = "Music"
const NOTICE: String = (
	"Music tools work only in the desktop run from the project folder" + " on your computer."
)
const REASONS: Dictionary[String, String] = {
	"tools": NOTICE,
	"unknown": "That track is not in the list any more.",
	"licence":
	"Its licence is not allowed: only CC0, CC BY with its version or made for the project.",
	"limit": "Ten tracks are already chosen. Unchoose one first.",
	"chosen": "A chosen track cannot be deleted. Unchoose it first.",
	"missing": "The file of that track is missing.",
	"decode": "The file of that track is not music Godot can play.",
	"write": "The files could not be written. Nothing was changed.",
}
const ERROR_COLOR: Color = Color(1.0, 0.55, 0.5)
const REQUEST_HEIGHT: float = 240.0
const TOUCH_HEIGHT: float = 44.0

## The tools of the section; the page (or a test) sets it before the section enters the tree.
var tools: MusicTools = MusicTools.new()
## Puts text on the clipboard; a test replaces it (the headless display has none).
var clipboard_setter: Callable = DisplayServer.clipboard_set

var _candidates: Array[Dictionary] = []
var _can_act: bool = false
var _playing: String = ""
var _confirming: String = ""

var _notice: Label
var _counts: Label
var _message: Label
var _rows: VBoxContainer
var _request: TextEdit
var _player: AudioStreamPlayer


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	add_child(_label("Heading", TITLE, &"HeadingLabel"))
	_notice = _label("Notice", NOTICE, &"")
	_notice.add_theme_color_override("font_color", ERROR_COLOR)
	add_child(_notice)
	_counts = _label("Counts", "", &"SubheadingLabel")
	add_child(_counts)
	_message = _label("Message", "", &"")
	_message.add_theme_color_override("font_color", ERROR_COLOR)
	add_child(_message)
	_rows = VBoxContainer.new()
	_rows.name = "Rows"
	_rows.add_theme_constant_override("separation", 12)
	add_child(_rows)
	add_child(_label("RequestHeading", "Request for the AI assistant to find more tracks", &""))
	_request = TextEdit.new()
	_request.name = "RequestText"
	_request.editable = false
	_request.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_request.custom_minimum_size = Vector2(0.0, REQUEST_HEIGHT)
	add_child(_request)
	var copy: Button = Button.new()
	copy.name = "CopyButton"
	copy.text = "Copy the request"
	copy.custom_minimum_size = Vector2(0.0, TOUCH_HEIGHT)
	copy.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	copy.pressed.connect(_on_copy_pressed)
	add_child(copy)
	_player = AudioStreamPlayer.new()
	_player.name = "Player"
	add_child(_player)
	_reload()


func _exit_tree() -> void:
	stop_playing()


## The id of the candidate that plays now, "" when none.
func playing_id() -> String:
	return _playing


## Stops the candidate that plays (the page closes, or another one starts).
func stop_playing() -> void:
	_playing = ""
	if _player != null:
		_player.stop()
		_player.stream = null


# Reads the list again: the candidates when the tools work, else the chosen tracks the game plays,
# read-only.
func _reload() -> void:
	var result: Dictionary = tools.list()
	_can_act = result["ok"]
	_candidates = result["candidates"] if _can_act else _shipped_tracks()
	if not _candidates.any(func(track: Dictionary) -> bool: return track["id"] == _playing):
		stop_playing()
	_render()


func _shipped_tracks() -> Array[Dictionary]:
	var tracks: Array[Dictionary] = []
	var given: Variant = Music.tracks_source.call()
	if given is Array:
		for track: Variant in given:
			if track is Dictionary:
				var shipped: Dictionary = track.duplicate()
				shipped["chosen"] = true
				tracks.append(shipped)
	return tracks


func _render() -> void:
	# The old rows leave at the end of the frame (one of them may be emitting its signal now), so
	# they get another name first and the new rows keep theirs.
	for row: Node in _rows.get_children():
		row.name = "Removed"
		row.queue_free()
	for track: Dictionary in _candidates:
		var row: MusicRow = MusicRow.new()
		row.setup(track, _can_act, track["id"] == _playing, track["id"] == _confirming)
		row.play_pressed.connect(_on_play_pressed)
		row.choose_pressed.connect(_on_choose_pressed)
		row.delete_pressed.connect(_on_delete_pressed)
		_rows.add_child(row)
	var chosen: int = _candidates.filter(func(t: Dictionary) -> bool: return t["chosen"]).size()
	_counts.text = (
		"Candidates %d/%d · Chosen %d/%d"
		% [_candidates.size(), MusicLibrary.MAX_CANDIDATES, chosen, MusicLibrary.MAX_CHOSEN]
	)
	_notice.visible = not _can_act
	_request.text = MusicRequest.text(_candidates)


func _on_play_pressed(id: String) -> void:
	_confirming = ""
	if _playing == id:
		stop_playing()
		_message.text = ""
		_render()
		return
	var result: Dictionary = tools.stream_for(id)
	if not result["ok"]:
		_show_reason(result["reason"])
		return
	stop_playing()
	_player.stream = result["stream"]
	_player.play()
	_playing = id
	_message.text = ""
	_render()


func _on_choose_pressed(id: String) -> void:
	_confirming = ""
	var chosen: bool = _candidates.any(
		func(track: Dictionary) -> bool: return track["id"] == id and track["chosen"]
	)
	var result: Dictionary = tools.unchoose(id) if chosen else tools.choose(id)
	if not result["ok"]:
		_show_reason(result["reason"])
		return
	_message.text = ""
	Music.refresh()
	_reload()


# The first press asks, the second press of the same row deletes.
func _on_delete_pressed(id: String) -> void:
	if _confirming != id:
		_confirming = id
		_message.text = "Press Delete again to remove this track and its file from the project."
		_render()
		return
	_confirming = ""
	var result: Dictionary = tools.delete(id)
	if not result["ok"]:
		_show_reason(result["reason"])
		return
	_message.text = ""
	_reload()


func _on_copy_pressed() -> void:
	clipboard_setter.call(_request.text)
	_message.text = ""


func _show_reason(reason: String) -> void:
	_message.text = REASONS.get(reason, "That did not work (%s)." % reason)
	_render()


static func _label(node_name: String, text: String, variation: StringName) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if variation != &"":
		label.theme_type_variation = variation
	return label
