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
## Both scenes come in later Steps of spec 17 (About in 13, the developer page in 15).
const ABOUT: String = "res://scenes/about.tscn"
const DEV: String = "res://scenes/dev/dev_page.tscn"


func go_to(path: String) -> Error:
	return get_tree().change_scene_to_file(path)


func go_home() -> Error:
	return go_to(HOME)
