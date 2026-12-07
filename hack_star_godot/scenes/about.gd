class_name AboutScreen
extends Control
## The About panel (spec 17 Step 13, D18; S23): the game's name and version, the credits of every
## shipped track, the note that the tracks are unchanged and not under the MIT licence, and the MIT
## licence with its copyright line. The credits are read from `Music.tracks_source`, so they match
## the tracks of the build. A link in the credits opens in the browser (`OS.shell_open`).

const NAME_SETTING: String = "application/config/name"

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _game_name: Label = $Margin/Column/Scroll/Rows/GameName
@onready var _version: Label = $Margin/Column/Scroll/Rows/Version
@onready var _music_heading: Label = $Margin/Column/Scroll/Rows/MusicHeading
@onready var _credits: RichTextLabel = $Margin/Column/Scroll/Rows/Credits
@onready var _no_music: Label = $Margin/Column/Scroll/Rows/NoMusic
@onready var _tracks_note: Label = $Margin/Column/Scroll/Rows/TracksNote
@onready var _licence_heading: Label = $Margin/Column/Scroll/Rows/LicenceHeading
@onready var _mit: Label = $Margin/Column/Scroll/Rows/MitText


func _ready() -> void:
	_credits.meta_clicked.connect(_on_link_clicked)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()


func _apply_texts() -> void:
	_title.text = Strings.t("about.title")
	_game_name.text = str(ProjectSettings.get_setting(NAME_SETTING))
	_version.text = Strings.t("about.version", {"version": AboutCredits.version()})
	_music_heading.text = Strings.t("about.music")
	var lines: Array[Dictionary] = AboutCredits.lines(Music.tracks_source.call())
	_credits.visible = not lines.is_empty()
	_credits.text = AboutCredits.bbcode(lines)
	_no_music.visible = lines.is_empty()
	_no_music.text = Strings.t("about.noMusic")
	_tracks_note.text = Strings.t("about.tracksNote")
	_licence_heading.text = Strings.t("about.licence")
	_mit.text = Strings.t("about.mit")


func _on_link_clicked(meta: Variant) -> void:
	var link: String = str(meta)
	if link.begins_with("https://") or link.begins_with("http://"):
		OS.shell_open(link)
