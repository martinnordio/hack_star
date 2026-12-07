extends GutTest


func _locales(list: Array[String]) -> String:
	return Languages.from_locales(list)


func test_swiss_tags_give_swiss_german() -> void:
	assert_eq(_locales(["de-CH"]), "gsw")
	assert_eq(_locales(["de_CH"]), "gsw")
	assert_eq(_locales(["DE-ch"]), "gsw")
	assert_eq(_locales(["gsw"]), "gsw")
	assert_eq(_locales(["gsw-CH"]), "gsw")
	assert_eq(_locales(["gsw_CH"]), "gsw")


func test_other_tags_give_their_base_language() -> void:
	assert_eq(_locales(["de-DE"]), "de")
	assert_eq(_locales(["de"]), "de")
	assert_eq(_locales(["es-MX"]), "es")
	assert_eq(_locales(["it"]), "it")
	assert_eq(_locales(["en-GB"]), "en")


func test_an_unknown_tag_or_an_empty_list_gives_english() -> void:
	assert_eq(_locales(["fr"]), "en")
	assert_eq(_locales([]), "en")
	assert_eq(_locales([""]), "en")


func test_the_first_tag_the_game_speaks_wins() -> void:
	assert_eq(_locales(["fr", "it"]), "it")
	assert_eq(_locales(["fr", "de-CH", "it"]), "gsw")


func test_the_five_languages_have_their_own_names() -> void:
	assert_eq(Languages.IDS, ["en", "de", "gsw", "es", "it"])
	assert_eq(Languages.NAMES["gsw"], "Schwiizerdütsch")
	for id: String in Languages.IDS:
		assert_true(Languages.is_language(id))
		assert_true(Languages.NAMES.has(id))
	assert_false(Languages.is_language("fr"))
