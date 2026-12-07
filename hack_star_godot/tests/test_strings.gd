extends GutTest

var _placeholder: RegEx = RegEx.create_from_string("\\{(\\w+)\\}")


func after_each() -> void:
	Strings.use("en")


func _tables(area: GDScript) -> Dictionary:
	return area.get_script_constant_map()


func _placeholders(text: String) -> Array[String]:
	var found: Array[String] = []
	for hit: RegExMatch in _placeholder.search_all(text):
		var name: String = hit.get_string(1)
		if not found.has(name):
			found.append(name)
	found.sort()
	return found


func test_every_area_has_all_five_languages_with_the_same_keys() -> void:
	assert_gt(Strings.AREAS.size(), 0)
	for area: GDScript in Strings.AREAS:
		var tables: Dictionary = _tables(area)
		var english: Dictionary = tables["EN"]
		for id: String in Languages.IDS:
			var constant: String = Strings.TABLE_CONSTANTS[id]
			assert_true(tables.has(constant), "%s has %s" % [area.resource_path, constant])
			var keys: Array = tables[constant].keys()
			keys.sort()
			var english_keys: Array = english.keys()
			english_keys.sort()
			assert_eq(keys, english_keys, "%s %s: same keys as English" % [area.resource_path, id])


func test_no_text_is_empty_or_broken_and_placeholders_match_english() -> void:
	var broken: String = String.chr(0xFFFD)
	for area: GDScript in Strings.AREAS:
		var tables: Dictionary = _tables(area)
		var english: Dictionary = tables["EN"]
		for id: String in Languages.IDS:
			var table: Dictionary = tables[Strings.TABLE_CONSTANTS[id]]
			for key: String in table:
				var text: String = table[key]
				var where: String = "%s %s %s" % [area.resource_path, id, key]
				assert_false(text.strip_edges().is_empty(), where + " is empty")
				assert_false(text.contains(broken), where + " has U+FFFD")
				assert_eq(_placeholders(text), _placeholders(english[key]), where + " placeholders")


func test_a_key_is_in_one_area_only() -> void:
	var seen: Dictionary = {}
	for area: GDScript in Strings.AREAS:
		for key: String in _tables(area)["EN"]:
			assert_false(seen.has(key), "%s is in two areas" % key)
			seen[key] = true


func test_every_character_is_in_the_default_font_and_the_display_font() -> void:
	var theme: Theme = load("res://scenes/ui/hack_star_theme.tres")
	var default_font: Font = (
		theme.default_font if theme.has_default_font() else ThemeDB.fallback_font
	)
	var display_font: Font = load("res://assets/fonts/LilitaOne-Regular.ttf")
	assert_not_null(default_font)
	assert_not_null(display_font)
	for area: GDScript in Strings.AREAS:
		for id: String in Languages.IDS:
			var table: Dictionary = _tables(area)[Strings.TABLE_CONSTANTS[id]]
			for key: String in table:
				for character: String in table[key] as String:
					if character == "\n":
						continue
					var code: int = character.unicode_at(0)
					assert_true(
						default_font.has_char(code),
						"default font lacks %s (%s %s)" % [character, id, key]
					)
					assert_true(
						display_font.has_char(code),
						"display font lacks %s (%s %s)" % [character, id, key]
					)
	for id: String in Languages.IDS:
		for character: String in Languages.NAMES[id] as String:
			assert_true(
				default_font.has_char(character.unicode_at(0)), "default font lacks %s" % character
			)
			assert_true(
				display_font.has_char(character.unicode_at(0)), "display font lacks %s" % character
			)


func test_t_reads_the_current_language_and_use_changes_it() -> void:
	assert_eq(Strings.language, "en")
	assert_eq(Strings.t("common.back"), "Back")
	Strings.use("de")
	assert_eq(Strings.t("common.back"), "Zurück")
	Strings.use("gsw")
	assert_eq(Strings.t("common.back"), "Zrugg")
	Strings.use("it")
	assert_eq(Strings.t("common.back"), "Indietro")
	assert_eq(Strings.in_language("es", "common.back"), "Atrás")


func test_an_unknown_language_gives_english() -> void:
	Strings.use("fr")
	assert_eq(Strings.language, "en")
	assert_eq(Strings.in_language("fr", "common.back"), "Back")


func test_an_unknown_key_gives_the_key_and_has_key_says_no() -> void:
	assert_eq(Strings.t("no.such.key"), "no.such.key")
	assert_false(Strings.has_key("no.such.key"))
	assert_true(Strings.has_key("common.back"))
	assert_true(Strings.all_keys().has("common.back"))


func test_a_missing_translation_falls_back_to_english() -> void:
	var english: Dictionary = Strings._table("en")
	english["test.only_english"] = "Only English"
	assert_eq(Strings.in_language("de", "test.only_english"), "Only English")
	english.erase("test.only_english")


func test_placeholders_are_replaced_and_unknown_ones_stay() -> void:
	assert_eq(Strings.t("common.needMore", {"credits": 40}), "Need 40 more C")
	assert_eq(Strings.t("common.needMore"), "Need {credits} more C")
	assert_eq(Strings.t("common.needMore", {"other": 1}), "Need {credits} more C")
	Strings.use("de")
	assert_eq(Strings.t("common.needMore", {"credits": 40}), "Dir fehlen 40 C")


func test_count_picks_one_or_other() -> void:
	assert_eq(Strings.count("common.bots", 1), "1 bot")
	assert_eq(Strings.count("common.bots", 0), "0 bots")
	assert_eq(Strings.count("common.bots", 3), "3 bots")
	Strings.use("de")
	assert_eq(Strings.count("common.bots", 1), "1 Bot")
	assert_eq(Strings.count("common.bots", 2), "2 Bots")


func test_game_state_reset_puts_english_back() -> void:
	Strings.use("it")
	GameState.reset()
	assert_eq(Strings.language, "en")
