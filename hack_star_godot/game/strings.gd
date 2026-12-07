class_name Strings
extends RefCounted
## Every text the player sees, in the five languages (spec 15 D2, S18, S19). The texts are in
## `game/i18n/<area>.gd`: one script per area with the dictionaries `EN`, `DE`, `GSW`, `ES` and
## `IT`, registered in `AREAS`. `t` reads the table of the current language (`use`), falls back
## to English and then to the key; `{name}` is replaced by the parameter of that name and stays as
## it is when there is none. A plural is two keys, `key.one` and `key.other` (`count`).

const AREAS: Array[GDScript] = [
	preload("res://game/i18n/common.gd"),
	preload("res://game/i18n/accounts.gd"),
	preload("res://game/i18n/creator.gd"),
	preload("res://game/i18n/settings.gd"),
	preload("res://game/i18n/hacks.gd"),
	preload("res://game/i18n/home.gd"),
	preload("res://game/i18n/qr.gd"),
	preload("res://game/i18n/types.gd"),
	preload("res://game/i18n/fighters.gd"),
	preload("res://game/i18n/shop.gd"),
	preload("res://game/i18n/info.gd"),
	preload("res://game/i18n/help.gd"),
	preload("res://game/i18n/vocab.gd"),
	preload("res://game/i18n/match.gd"),
	preload("res://game/i18n/friends.gd"),
	preload("res://game/i18n/toasts.gd"),
	preload("res://game/i18n/saving.gd"),
	preload("res://game/i18n/music.gd"),
	preload("res://game/i18n/worlds.gd"),
]
## The constant of an area script that holds each language's dictionary.
const TABLE_CONSTANTS: Dictionary[String, String] = {
	"en": "EN",
	"de": "DE",
	"gsw": "GSW",
	"es": "ES",
	"it": "IT",
}

## The language `t` reads; `GameState` sets it with the current account's language.
static var language: String = Languages.ENGLISH
# language id -> {key: text}, every area merged; built on first use.
static var _tables: Dictionary = {}


## Makes `language_id` the language of `t` and `count` (an unknown id gives English).
static func use(language_id: String) -> void:
	language = language_id if Languages.is_language(language_id) else Languages.ENGLISH


## The text of `key` in the current language.
static func t(key: String, params: Dictionary = {}) -> String:
	return in_language(language, key, params)


## The text of `key` in `language_id`: English when that language has none, else the key itself.
static func in_language(language_id: String, key: String, params: Dictionary = {}) -> String:
	var text: String = key
	var table: Dictionary = _table(language_id)
	if table.has(key):
		text = table[key]
	elif _table(Languages.ENGLISH).has(key):
		text = _table(Languages.ENGLISH)[key]
	for param: Variant in params:
		text = text.replace("{%s}" % param, str(params[param]))
	return text


## The text of `key.one` for 1 and of `key.other` for any other number; `{count}` is `n`.
static func count(key: String, n: int, params: Dictionary = {}) -> String:
	var all_params: Dictionary = params.duplicate()
	all_params["count"] = n
	return t(key + (".one" if n == 1 else ".other"), all_params)


## Whether English has this key.
static func has_key(key: String) -> bool:
	return _table(Languages.ENGLISH).has(key)


## Every key of the English table.
static func all_keys() -> Array[String]:
	var keys: Array[String] = []
	keys.assign(_table(Languages.ENGLISH).keys())
	return keys


static func _table(language_id: String) -> Dictionary:
	if _tables.is_empty():
		for id: String in Languages.IDS:
			var merged: Dictionary = {}
			for area: GDScript in AREAS:
				merged.merge(area.get_script_constant_map()[TABLE_CONSTANTS[id]])
			_tables[id] = merged
	return _tables.get(language_id, {})
