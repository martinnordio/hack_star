extends GutTest
## The help texts of "How to play" and the start hint (spec 16, D13).


func _all_text() -> String:
	var text: String = ""
	for section: Dictionary in ControlsHelp.how_to_play():
		text += "%s %s\n" % [section["title"], section["text"]]
	return text


func test_every_section_has_a_title_and_a_text() -> void:
	var sections: Array[Dictionary] = ControlsHelp.how_to_play()
	assert_eq(sections.size(), 13)
	var titles: Array[String] = []
	for section: Dictionary in sections:
		assert_false(String(section["title"]).is_empty())
		assert_false(String(section["text"]).is_empty(), section["title"])
		assert_false(titles.has(section["title"]), "titles are different")
		titles.append(section["title"])
	assert_eq(titles[0], "Controls", "the controls come first")


func test_accounts_and_creator_sections_come_before_the_hack_codes() -> void:
	var titles: Array[String] = []
	var texts: Dictionary[String, String] = {}
	for section: Dictionary in ControlsHelp.how_to_play():
		titles.append(section["title"])
		texts[section["title"]] = section["text"]
	assert_eq(titles.slice(-3), ["Accounts and languages", "Create a fighter", "Hack codes"])
	assert_true(
		texts["Accounts and languages"].contains("Up to %d players" % Accounts.MAX_ACCOUNTS)
	)
	assert_true(texts["Accounts and languages"].contains("Swiss German"))
	assert_true(texts["Create a fighter"].contains("CREATOR"))
	assert_true(texts["Create a fighter"].contains("%d C" % CreatedFighters.CHANGE_COST))
	assert_true(texts["Create a fighter"].contains("hands and legs"))
	assert_true(texts["Create a fighter"].contains("up to %d skins" % CreatedSkins.MAX_SKINS))
	assert_true(texts["Accounts and languages"].contains("Music switch"))
	assert_true(texts["Accounts and languages"].contains("About"))


func test_the_controls_name_the_keys_and_the_sticks() -> void:
	var controls: String = ControlsHelp.how_to_play()[0]["text"]
	for word: String in ["WASD", "arrow keys", "Space", "left stick", "right stick"]:
		assert_true(controls.contains(word), word)
	for hint: String in [ControlsHelp.keyboard_hint(), ControlsHelp.touch_hint()]:
		assert_false(hint.is_empty())
	assert_true(ControlsHelp.keyboard_hint().contains("WASD"))
	assert_true(ControlsHelp.keyboard_hint().contains("Space"))
	assert_true(
		ControlsHelp.keyboard_hint().contains("Super: E or right mouse button"), "the Super keys"
	)
	assert_true(ControlsHelp.keyboard_hint().contains("View: V or 1-8"), "the view keys (X8)")
	assert_true(controls.contains("V switches the camera view, 1 to 8"), "the view keys (X8)")
	for view_id: String in CameraViews.ids():
		assert_true(controls.contains(CameraViews.view_name(view_id)), view_id)
	assert_true(ControlsHelp.keyboard_hint().contains("light: L and K"), "the light keys (L3, L4)")
	assert_true(controls.contains("L switches the lighting"), "the light keys (L3)")
	assert_true(controls.contains("K a saturation boost"), "the boost key (L4)")
	for preset_id: String in LightPresets.ids():
		assert_true(controls.contains(LightPresets.preset_name(preset_id)), preset_id)
	assert_true(ControlsHelp.keyboard_hint().contains("colours: C"), "the colour key (H8)")
	assert_true(controls.contains("C switches the colours"), "the colour key (H8)")
	assert_true(controls.contains("in Canyon and in Sky Islands Small"), "the worlds with colours")
	for variation_id: String in ColourVariations.ids():
		assert_true(controls.contains(ColourVariations.variation_name(variation_id)), variation_id)
	assert_true(ControlsHelp.touch_hint().contains("stick"))
	assert_true(
		ControlsHelp.touch_hint().contains("Super: the button above it"), "the Super button"
	)


func test_the_numbers_match_the_rules() -> void:
	var text: String = _all_text()
	for number: int in [
		int(Combat.SHOT_RANGE),
		MatchSettings.BOT_COUNT,
		int(MatchSettings.MATCH_SECONDS),
		int(MatchSettings.HEAL_DELAY),
		ArenaLayout.DUMMIES.size(),
		int(Combat.RESPAWN_SECONDS),
		MatchSettings.TROPHIES_PER_WIN,
		Prestige.TROPHIES_PER_LEVEL,
	]:
		assert_true(text.contains(str(number)), "mentions %d" % number)
	assert_true(text.contains("+%d trophies" % MatchSettings.TROPHIES_PER_WIN))
	assert_true(text.contains("every %d trophies" % Prestige.TROPHIES_PER_LEVEL))


func test_the_match_text_names_overtime_and_the_settings() -> void:
	var text: String = ControlsHelp.how_to_play()[1]["text"]
	assert_eq(ControlsHelp.how_to_play()[1]["title"], "Match")
	assert_true(text.contains("Settings"))
	assert_true(text.contains("1 to %d" % MatchSettings.MAX_SETTINGS_BOTS))
	assert_true(text.contains("%d more seconds" % int(MatchSettings.OVERTIME_SECONDS)))
	assert_true(text.contains("break apart"))
	assert_true(text.contains("it is a draw"))


func test_the_credits_text_matches_the_economy() -> void:
	var text: String = _all_text()
	assert_true(text.contains("%d for a win" % MatchSettings.CREDITS_PER_WIN))
	assert_true(text.contains("%d for a defeat" % MatchSettings.CREDITS_PER_DEFEAT))
	assert_true(text.contains("%d credits for a Rare" % Economy.unlock_price("Rare")))
	assert_true(text.contains("%d for a Legendary" % Economy.unlock_price("Legendary")))
	assert_true(text.contains("%d credits times" % Economy.UPGRADE_COST_PER_LEVEL))
	assert_true(text.contains("adds 10% health and damage"))


func test_the_super_text_matches_the_settings() -> void:
	var titles: Array[String] = []
	var text: String = ""
	for section: Dictionary in ControlsHelp.how_to_play():
		titles.append(section["title"])
		if section["title"] == "Super and Hypercharge":
			text = section["text"]
	assert_true(titles.has("Super and Hypercharge"))
	assert_true(text.contains("%d hits fill it" % MatchSettings.HITS_TO_SUPER))
	assert_true(text.contains("%d big shots" % MatchSettings.SUPER_SHOTS))
	assert_true(text.contains("ring of %d shots" % FighterTypes.SUPERS["shockwave"]["count"]))
	assert_true(text.contains("the ring %d" % FighterTypes.SUPERS["shockwave"]["hyper_count"]))
	for super_word: String in ["blast", "shockwave", "beam", "bomb", "dash"]:
		assert_true(text.contains(super_word), super_word)
	assert_true(text.contains("After %d Supers" % MatchSettings.SUPERS_PER_HYPERCHARGE))
	assert_true(text.contains("for %d seconds" % int(MatchSettings.HYPERCHARGE_SECONDS)))
	assert_true(text.contains("%d%% faster" % roundi(MatchSettings.HYPERCHARGE_BOOST * 100.0)))
	assert_true(text.contains("%d%% more damage" % roundi(MatchSettings.HYPERCHARGE_BOOST * 100.0)))
	assert_true(text.contains("blast has %d shots" % MatchSettings.HYPER_SUPER_SHOTS))
	assert_true(text.contains("E or the right mouse button"))
	assert_true(_all_text().contains("HYPERCHARGE"), "the hack code is named")


func test_the_types_section_names_every_type_with_its_numbers() -> void:
	var titles: Array[String] = []
	var text: String = ""
	for section: Dictionary in ControlsHelp.how_to_play():
		titles.append(section["title"])
		if section["title"] == "Fighter types":
			text = section["text"]
	assert_true(titles.has("Fighter types"))
	assert_lt(titles.find("Fighter types"), titles.find("Super and Hypercharge"))
	for type_id: String in FighterTypes.IDS:
		var numbers: Dictionary = FighterTypes.numbers(type_id)
		assert_true(text.contains(FighterTypes.name_of(type_id)), type_id)
		assert_true(text.contains("Range %s metres" % String.num(numbers["attack"]["range"])))
		assert_true(text.contains("Super: %s" % numbers["super_name"]), type_id)


func test_the_friends_section_uses_the_room_numbers() -> void:
	var text: String = ""
	for section: Dictionary in ControlsHelp.how_to_play():
		if section["title"] == "Play with friends":
			text = section["text"]
	assert_false(text.is_empty())
	assert_true(text.contains("%d-letter code" % RoomProtocol.CODE_LENGTH))
	assert_true(text.contains("Up to %d friends" % RoomProtocol.MAX_FRIENDS))
	for word: String in ["QR code", "same Wi-Fi", "team", "bot takes", "draw", "own device"]:
		assert_true(text.contains(word), word)


func test_the_shop_text_matches_the_shop_rules() -> void:
	var text: String = _all_text()
	assert_true(text.contains("Shop"))
	assert_true(text.contains("%d for an Epic" % Shop.price("Epic")))
	assert_true(text.contains("%d for a Mythic" % Shop.price("Mythic")))
	assert_true(text.contains("%d for a Legendary skin" % Shop.price("Legendary")))
	assert_true(text.contains("Skin of the day, %d%% off" % roundi(Shop.DAILY_DISCOUNT * 100.0)))
	var titles: Array[String] = []
	for section: Dictionary in ControlsHelp.how_to_play():
		titles.append(section["title"])
	assert_true(titles.has("Shop"))
	assert_lt(titles.find("Credits and power"), titles.find("Shop"))


func test_every_language_has_every_section_with_the_numbers_of_the_rules() -> void:
	var english: Array[Dictionary] = ControlsHelp.how_to_play()
	for language_id: String in ["de", "gsw", "es", "it"]:
		Strings.use(language_id)
		var sections: Array[Dictionary] = ControlsHelp.how_to_play()
		assert_eq(sections.size(), english.size(), language_id)
		var text: String = _all_text()
		assert_false(text.contains("{"), "%s: every placeholder is filled" % language_id)
		assert_false(text.contains("help."), "%s: every key exists" % language_id)
		for index: int in sections.size():
			assert_ne(
				sections[index]["text"], english[index]["text"], "%s %d" % [language_id, index]
			)
		for number: int in [
			int(Combat.SHOT_RANGE),
			int(MatchSettings.MATCH_SECONDS),
			int(MatchSettings.OVERTIME_SECONDS),
			ArenaLayout.DUMMIES.size(),
			MatchSettings.TROPHIES_PER_WIN,
			Prestige.TROPHIES_PER_LEVEL,
			Economy.unlock_price("Legendary"),
			Shop.price("Legendary"),
			RoomProtocol.CODE_LENGTH,
			RoomProtocol.MAX_FRIENDS,
			Accounts.MAX_ACCOUNTS,
			CreatedFighters.CHANGE_COST,
			CreatedFighters.MAX_CREATED,
			CreatedSkins.MAX_SKINS,
			WorldCoins.STEP_REWARD,
			WorldCoins.STEP_TROPHIES,
			WorldCoinCodes.WAIT_DAYS,
			WorldCoins.PACKAGE_PRICES[1],
			WorldCoins.PACKAGE_PRICES[2],
		]:
			assert_true(text.contains(str(number)), "%s mentions %d" % [language_id, number])
	Strings.use("en")


func test_the_types_section_names_every_type_in_every_language() -> void:
	for language_id: String in ["de", "gsw", "es", "it"]:
		Strings.use(language_id)
		var text: String = ControlsHelp.how_to_play()[3]["text"]
		for type_id: String in FighterTypes.IDS:
			assert_true(
				text.contains(FighterTypes.name_of(type_id)), "%s %s" % [language_id, type_id]
			)
			var numbers: Dictionary = FighterTypes.numbers(type_id)
			assert_true(text.contains(String.num(numbers["attack"]["range"])), type_id)
		assert_false(text.contains("Range"), "%s: the sentence is translated" % language_id)
	Strings.use("de")
	assert_true(ControlsHelp.how_to_play()[3]["text"].contains("Kurze Reichweite"), "no lower case")
	Strings.use("en")


func test_the_worlds_section_matches_the_world_rules() -> void:
	var text: String = ""
	for section: Dictionary in ControlsHelp.how_to_play():
		if section["title"] == "Worlds and world coins":
			text = section["text"]
	assert_false(text.is_empty())
	assert_true(text.contains("3 of the 13 worlds are free in Small (Canyon, Jungle Ruins, Neon"))
	assert_true(text.contains("%d world coins each time" % WorldCoins.STEP_REWARD))
	assert_true(text.contains("next %d for the first time" % WorldCoins.STEP_TROPHIES))
	assert_true(text.contains("again after %d days" % WorldCoinCodes.WAIT_DAYS))
	assert_true(text.contains("costs %d world coins up to Small" % WorldCoins.PACKAGE_PRICES[0]))
	assert_true(text.contains("%d up to Medium" % WorldCoins.PACKAGE_PRICES[1]))
	assert_true(text.contains("%d up to Large" % WorldCoins.PACKAGE_PRICES[2]))
	assert_true(text.contains("you own costs %d" % WorldCoins.NEXT_SIZE_PRICE))
	assert_true(text.contains("about 1.5 times"))
	assert_true(text.contains("about 2 times"))
	assert_false(text.contains("{"), "every placeholder is filled")


func test_the_start_hints_follow_the_language() -> void:
	var english_keys: String = ControlsHelp.keyboard_hint()
	var english_touch: String = ControlsHelp.touch_hint()
	for language_id: String in ["de", "gsw", "es", "it"]:
		Strings.use(language_id)
		assert_ne(ControlsHelp.keyboard_hint(), english_keys, language_id)
		assert_ne(ControlsHelp.touch_hint(), english_touch, language_id)
		assert_ne(ControlsHelp.more_in_info(), "More in Info", language_id)
		assert_true(ControlsHelp.keyboard_hint().contains("WASD"), "the keys stay")
		assert_true(ControlsHelp.keyboard_hint().contains("\n"), "two or more lines")
	Strings.use("en")
