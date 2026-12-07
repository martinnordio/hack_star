extends Node
## The one way from screen to screen: every screen has a constant here and every Back goes home.
## A later spec adds its screen as one more constant.

const HOME: String = "res://scenes/home.tscn"
const ARENA: String = "res://scenes/arena.tscn"
const FIGHTERS: String = "res://scenes/fighter_list.tscn"
const FIGHTER: String = "res://scenes/fighter_screen.tscn"
const INFO: String = "res://scenes/info.tscn"
const HACK: String = "res://scenes/hack_screen.tscn"
const QR: String = "res://scenes/qr_page.tscn"
const MATCH: String = "res://scenes/match.tscn"
const RESULT: String = "res://scenes/result_screen.tscn"
const SHOP: String = "res://scenes/shop.tscn"
const SETTINGS: String = "res://scenes/settings.tscn"
const FRIENDS: String = "res://scenes/friends.tscn"
const LOBBY: String = "res://scenes/lobby.tscn"
const GUEST: String = "res://scenes/guest_match.tscn"
const CREATOR: String = "res://scenes/creator.tscn"
const WORLDS: String = "res://scenes/worlds_screen.tscn"
const ABOUT: String = "res://scenes/about.tscn"
const DEV: String = "res://scenes/dev/dev_page.tscn"
## The command-line switch of the desktop run that opens the developer page (`-- --dev`).
const DEV_ARGUMENT: String = "--dev"

## True when the game was opened with `?dev` (web) or `-- --dev` (desktop): `Home` then goes to
## the developer page and clears it (spec 17 D20, S25).
var start_dev: bool = false


func _ready() -> void:
	if OS.has_feature("web"):
		start_dev = _take_dev_parameter()
	else:
		start_dev = wants_dev(OS.get_cmdline_user_args())


## Whether the user arguments of a desktop run ask for the developer page.
static func wants_dev(arguments: PackedStringArray) -> bool:
	return arguments.has(DEV_ARGUMENT)


func go_to(path: String) -> Error:
	return get_tree().change_scene_to_file(path)


func go_home() -> Error:
	return go_to(HOME)


# Reads `?dev` from the page address and removes it, like `?hack=` and `?room=`, so a reload does
# not open the page again.
func _take_dev_parameter() -> bool:
	var asked: Variant = JavaScriptBridge.eval("new URL(location.href).searchParams.has('dev')")
	if asked != true:
		return false
	JavaScriptBridge.eval(
		(
			"(function () { var u = new URL(location.href); u.searchParams.delete('dev');"
			+ " history.replaceState(null, '', u.pathname + u.search + u.hash); })()"
		)
	)
	return true
