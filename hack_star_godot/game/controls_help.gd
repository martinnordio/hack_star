class_name ControlsHelp
extends RefCounted
## The texts that say how to play (spec 16, D13): the start hint of Training and of a match, and
## the "How to play" section of the Info page. The words are in the area `help` of `Strings`
## (spec 15 Step 22); the numbers come from the rules, so the texts stay true when a rule changes.

## The languages that write nouns with a capital letter, so a type's short description is not put
## in lower case inside a sentence.
const CAPITAL_NOUNS: Array[String] = ["de", "gsw"]


## The start hint on a keyboard.
static func keyboard_hint() -> String:
	return Strings.t("help.keyboardHint")


## The start hint on a touch screen.
static func touch_hint() -> String:
	return Strings.t("help.touchHint")


## The line that sends the player to the Info page.
static func more_in_info() -> String:
	return Strings.t("help.moreInInfo")


## The sections of "How to play", each `{"title", "text"}`.
static func how_to_play() -> Array[Dictionary]:
	var overtime: String = str(int(MatchSettings.OVERTIME_SECONDS))
	var boost: int = roundi(MatchSettings.HYPERCHARGE_BOOST * 100.0)
	return [
		_section(
			"controls",
			{
				"range": int(Combat.SHOT_RANGE),
				"views": ", ".join(_view_names()),
				"lights": ", ".join(_light_names()),
				"colours": ", ".join(_colour_names()),
			}
		),
		_section(
			"match",
			{
				"bots": MatchSettings.BOT_COUNT,
				"max": MatchSettings.MAX_SETTINGS_BOTS,
				"seconds": int(MatchSettings.MATCH_SECONDS),
				"overtime": overtime,
				"heal": int(MatchSettings.HEAL_DELAY),
			}
		),
		_section(
			"training",
			{
				"dummies": ArenaLayout.dummies().size(),
				"respawn": int(Combat.RESPAWN_SECONDS),
			}
		),
		{"title": Strings.t("help.types.title"), "text": _types_text()},
		_section(
			"super",
			{
				"hits": MatchSettings.HITS_TO_SUPER,
				"shots": MatchSettings.SUPER_SHOTS,
				"ring": FighterTypes.SUPERS["shockwave"]["count"],
				"supers": MatchSettings.SUPERS_PER_HYPERCHARGE,
				"seconds": int(MatchSettings.HYPERCHARGE_SECONDS),
				"boost": boost,
				"hyperShots": MatchSettings.HYPER_SUPER_SHOTS,
				"hyperRing": FighterTypes.SUPERS["shockwave"]["hyper_count"],
				"dash": String.num(FighterTypes.SUPERS["dash"]["hyper_seconds"]),
			}
		),
		_section(
			"trophies",
			{
				"trophies": MatchSettings.TROPHIES_PER_WIN,
				"level": Prestige.TROPHIES_PER_LEVEL,
			}
		),
		_section(
			"credits",
			{
				"win": MatchSettings.CREDITS_PER_WIN,
				"defeat": MatchSettings.CREDITS_PER_DEFEAT,
				"rare": Economy.unlock_price("Rare"),
				"legendary": Economy.unlock_price("Legendary"),
				"upgrade": Economy.UPGRADE_COST_PER_LEVEL,
				"bonus": roundi(Economy.POWER_BONUS_PER_LEVEL * 100.0),
			}
		),
		_section(
			"shop",
			{
				"epic": Shop.price("Epic"),
				"mythic": Shop.price("Mythic"),
				"legendary": Shop.price("Legendary"),
				"discount": roundi(Shop.DAILY_DISCOUNT * 100.0),
			}
		),
		_section(
			"friends",
			{
				"length": RoomProtocol.CODE_LENGTH,
				"friends": RoomProtocol.MAX_FRIENDS,
			}
		),
		_section(
			"accounts",
			{"accounts": Accounts.MAX_ACCOUNTS},
		),
		_section(
			"creator",
			{
				"cost": CreatedFighters.CHANGE_COST,
				"max": CreatedFighters.MAX_CREATED,
				"skins": CreatedSkins.MAX_SKINS,
			},
		),
		_section("hack"),
	]


# A section: its title and its text with the rule numbers in `params`.
static func _section(id: String, params: Dictionary = {}) -> Dictionary:
	return {
		"title": Strings.t("help.%s.title" % id),
		"text": Strings.t("help.%s.text" % id, params),
	}


# One sentence for each fighter type: what it does, its range and its Super.
static func _types_text() -> String:
	var parts: PackedStringArray = [Strings.t("help.types.intro")]
	for type_id: String in FighterTypes.IDS:
		var numbers: Dictionary = FighterTypes.numbers(type_id)
		var about: String = FighterTypes.about(type_id)
		if not CAPITAL_NOUNS.has(Strings.language):
			about = about.to_lower()
		var super_name: String = Strings.t(
			"help.superName.%s" % String(numbers["super_name"]).to_lower()
		)
		(
			parts
			. append(
				(
					Strings
					. t(
						"help.types.line",
						{
							"name": FighterTypes.name_of(type_id),
							"about": about,
							"range": String.num(numbers["attack"]["range"]),
							"super": super_name,
						}
					)
				)
			)
		)
	return " ".join(parts)


# The camera views' names in the order of the keys 1 to 8.
static func _view_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for view_id: String in CameraViews.ids():
		names.append(CameraViews.view_name(view_id))
	return names


# The lighting presets' names in the order of `L`.
static func _light_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for preset_id: String in LightPresets.ids():
		names.append(LightPresets.preset_name(preset_id))
	return names


# The colour variations' names in the order of `C`.
static func _colour_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for variation_id: String in ColourVariations.ids():
		names.append(ColourVariations.variation_name(variation_id))
	return names
