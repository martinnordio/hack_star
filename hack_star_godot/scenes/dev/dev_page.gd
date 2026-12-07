class_name DevPage
extends Control
## The developer page (spec 17 D19, S25): English only, dark, with its own scrolling background
## and one section per topic in `SECTIONS` (**Music** now; spec 2 adds Graphics). It opens by
## `?dev` / `-- --dev` and from Settings in developer mode. With developer mode off it first asks
## the developer code (the shared `DeveloperCode` panel) and then turns developer mode on; Cancel
## goes home. Nothing of it is player-visible, so it is exempt from the no-hard-text test.

const DEVELOPER_CODE: PackedScene = preload("res://scenes/ui/developer_code.tscn")
## The sections by title, each a script of a control that builds itself in `_ready`.
const SECTIONS: Dictionary[String, GDScript] = {
	"Music": preload("res://scenes/dev/music_section.gd"),
}

## The music tools of the Music section; a test replaces it before the page enters the tree.
var tools: MusicTools = MusicTools.new()

var _code_panel: DeveloperCode = null

@onready var _back: Button = $Margin/Column/Header/BackButton
@onready var _rows: VBoxContainer = $Margin/Column/Scroll/Rows


func _ready() -> void:
	_back.pressed.connect(Screens.go_home)
	if GameState.device["developer"]:
		_show_sections()
	else:
		_ask_code()


func _ask_code() -> void:
	_code_panel = DEVELOPER_CODE.instantiate()
	_code_panel.accepted.connect(_on_code_accepted)
	_code_panel.cancelled.connect(Screens.go_home)
	add_child(_code_panel)


func _on_code_accepted() -> void:
	_code_panel.queue_free()
	_code_panel = null
	GameState.device = DeviceSettings.with_developer(GameState.device, true)
	GameState.save()
	_show_sections()


func _show_sections() -> void:
	for title: String in SECTIONS:
		var section: Control = SECTIONS[title].new()
		section.name = "%sSection" % title
		section.set("tools", tools)
		section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_rows.add_child(section)
