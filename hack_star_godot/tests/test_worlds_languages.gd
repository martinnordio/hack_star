extends GutTest
## The texts this spec added (spec 18, Step 20; S22, D13): every `worlds.*` key, the lobby's world
## line and the new version text exist in all five languages with the same `{parameters}`, are
## translated where they must be, and the world and size names reach the screens in each language.
## `test_strings.gd` checks every area's parity; this one checks what the worlds feature needs.

const AREA: GDScript = preload("res://game/i18n/worlds.gd")
## Keys outside the `worlds` area that this spec added or rewrote.
const OTHER_KEYS: Array[String] = ["lobby.world", "room.error.version"]
## A language must translate at least this many of the 13 world names (some are one word in
## several languages, as "Canyon").
const MIN_TRANSLATED_NAMES: int = 6

var _placeholder: RegEx = RegEx.create_from_string("\\{(\\w+)\\}")


func after_each() -> void:
	Strings.use("en")


func _keys() -> Array[String]:
	var keys: Array[String] = []
	for key: String in AREA.get_script_constant_map()["EN"]:
		keys.append(key)
	keys.append_array(OTHER_KEYS)
	return keys


func _placeholders(text: String) -> Array[String]:
	var found: Array[String] = []
	for hit: RegExMatch in _placeholder.search_all(text):
		if not found.has(hit.get_string(1)):
			found.append(hit.get_string(1))
	found.sort()
	return found


# A text with no words but its parameters and signs (a price or a "{world} · {size}" line).
func _is_format_only(text: String) -> bool:
	var letters: RegEx = RegEx.create_from_string("[^\\W\\d_]")
	return letters.search(_placeholder.sub(text, "", true)) == null


func test_every_key_exists_in_all_five_languages_with_the_same_parameters() -> void:
	assert_gt(_keys().size(), 30, "the worlds area is read")
	for key: String in _keys():
		assert_true(Strings.has_key(key), key + " is a key")
		var english: String = Strings.in_language("en", key)
		for language_id: String in Languages.IDS:
			var text: String = Strings.in_language(language_id, key)
			var where: String = "%s (%s)" % [key, language_id]
			assert_ne(text, key, where + " exists")
			assert_false(text.strip_edges().is_empty(), where + " is not empty")
			assert_eq(_placeholders(text), _placeholders(english), where + " parameters")


func test_texts_are_translated_and_not_the_english_text() -> void:
	for key: String in _keys():
		if key.begins_with("worlds.name."):
			continue
		var english: String = Strings.in_language("en", key)
		if _is_format_only(english):
			continue
		for language_id: String in Languages.IDS:
			if language_id == "en":
				continue
			assert_ne(
				Strings.in_language(language_id, key),
				english,
				"%s is translated in %s" % [key, language_id]
			)


func test_the_world_names_are_translated_where_they_have_a_word_to_translate() -> void:
	for language_id: String in Languages.IDS:
		if language_id == "en":
			continue
		var translated: int = 0
		for world_id: String in Worlds.ids():
			var key: String = "worlds.name." + world_id
			if Strings.in_language(language_id, key) != Strings.in_language("en", key):
				translated += 1
		assert_gte(translated, MIN_TRANSLATED_NAMES, "%s translates the names" % language_id)
	assert_eq(Strings.in_language("en", "worlds.name.pirate_cove"), "Pirate Cove", "S4's names")


func test_the_dates_and_the_prices_are_written_the_way_the_language_likes() -> void:
	var formats: Array[String] = []
	for language_id: String in Languages.IDS:
		var format: String = Strings.in_language(language_id, "worlds.dateFormat")
		assert_true(format.contains("{day}"), language_id)
		assert_true(format.contains("{month}"), language_id)
		assert_true(format.contains("{year}"), language_id)
		formats.append(format)
	assert_ne(formats[0], formats[1], "the English and the German dates differ")


func test_names_and_messages_follow_the_language() -> void:
	for language_id: String in Languages.IDS:
		Strings.use(language_id)
		for world_id: String in Worlds.ids():
			assert_eq(
				Worlds.world_name(world_id),
				Strings.in_language(language_id, "worlds.name." + world_id),
				"%s %s" % [language_id, world_id]
			)
		for size_id: String in WorldSizes.ids():
			assert_eq(
				WorldSizes.size_name(size_id),
				Strings.in_language(language_id, "worlds.size." + size_id),
				"%s %s" % [language_id, size_id]
			)
		var need: String = Strings.t("worlds.needMore", {"coins": 250})
		assert_true(need.contains("250"), "%s: the number is in the message" % language_id)
		assert_false(need.contains("{"), "%s: no parameter is left" % language_id)


func test_the_version_text_asks_to_update_in_every_language() -> void:
	var updates: Dictionary = {
		"en": "Update the game",
		"de": "Aktualisiere das Spiel",
		"gsw": "Aktualisier s Spiel",
		"es": "Actualiza el juego",
		"it": "Aggiorna il gioco",
	}
	for language_id: String in Languages.IDS:
		var text: String = Strings.in_language(language_id, "room.error.version")
		assert_true(text.ends_with(updates[language_id]), language_id)
