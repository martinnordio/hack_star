extends GutTest

const WORDS: Array[String] = [
	"Brawler / fighter",
	"Trophies",
	"Prestige",
	"Power level",
	"Rarity",
	"Skin",
	"Legendary skin",
	"Shop",
	"Skin of the day",
	"Credits",
	"World",
	"World coins",
	"Super",
	"Gadget",
	"Star Power",
	"Hypercharge",
	"Showdown",
	"Gem Grab",
	"Brawl Ball",
	"Bush",
	"Main",
	"Push / pushing",
	"Camping",
	"Tank",
	"Sharpshooter",
	"Thrower",
	"Starr Drop",
	"Brawl Pass",
	"GG",
	"Overtime",
	"Hack code",
	"Room",
	"Account",
	"Reset",
	"Create a fighter",
	"CREATOR",
	"Music",
	"About",
]


func test_has_every_word_of_the_vocabulary() -> void:
	var words: Array[String] = []
	for entry: Dictionary in Vocabulary.list():
		words.append(entry["word"])
	assert_eq(words, WORDS)


func test_every_word_has_a_meaning() -> void:
	for entry: Dictionary in Vocabulary.list():
		assert_false(String(entry["meaning"]).strip_edges().is_empty(), entry["word"])


func test_every_word_has_a_word_and_a_meaning_in_every_language() -> void:
	assert_eq(Vocabulary.IDS.size(), WORDS.size())
	for language_id: String in Languages.IDS:
		for id: String in Vocabulary.IDS:
			for part: String in ["word", "meaning"]:
				var key: String = "vocab.%s.%s" % [id, part]
				var text: String = Strings.in_language(language_id, key)
				assert_ne(text, key, "%s has %s" % [language_id, key])
				assert_false(text.strip_edges().is_empty(), "%s %s" % [language_id, key])
				if language_id != "en" and part == "meaning":
					assert_ne(text, Strings.in_language("en", key), "%s %s" % [language_id, key])


func test_the_numbers_in_the_meanings_come_from_the_rules() -> void:
	for language_id: String in Languages.IDS:
		Strings.use(language_id)
		var all_meanings: String = ""
		for entry: Dictionary in Vocabulary.list():
			var meaning: String = entry["meaning"]
			assert_false(
				meaning.contains("{"), "%s %s: placeholders" % [language_id, entry["word"]]
			)
			all_meanings += meaning + " "
		for number: int in [
			Prestige.TROPHIES_PER_LEVEL,
			Hacks.NORMAL_MAX_POWER,
			Hacks.HACKED_MAX_POWER,
			RoomProtocol.MAX_MEMBERS,
			Accounts.MAX_ACCOUNTS,
			CreatedFighters.CHANGE_COST,
			CreatedFighters.MAX_CREATED,
			CreatedSkins.MAX_SKINS,
			Worlds.ids().size(),
			WorldCoins.STEP_REWARD,
			WorldCoins.STEP_TROPHIES,
		]:
			assert_true(
				all_meanings.contains(str(number)), "%s mentions %d" % [language_id, number]
			)
	Strings.use("en")


func test_the_account_and_creator_words_say_what_they_do() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Account"].contains("up to %d accounts" % Accounts.MAX_ACCOUNTS))
	assert_true(meanings["Reset"].contains("no credits and no trophies"))
	assert_true(meanings["Reset"].contains("hack codes"))
	assert_true(meanings["Create a fighter"].contains("%d C" % CreatedFighters.CHANGE_COST))
	assert_true(meanings["CREATOR"].contains("up to %d" % CreatedFighters.MAX_CREATED))


func test_the_words_follow_the_language() -> void:
	Strings.use("de")
	assert_eq(Vocabulary.list()[1]["word"], "Trophäen")
	Strings.use("it")
	assert_eq(Vocabulary.list()[1]["word"], "Trofei")
	Strings.use("en")
	assert_eq(Vocabulary.list()[1]["word"], "Trophies")


func test_credits_and_power_level_say_what_they_do_now() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Credits"].contains("earn"))
	assert_true(meanings["Credits"].contains("unlock"))
	assert_true(meanings["Power level"].contains("health and damage"))
	assert_true(meanings["Power level"].contains("credits"))


func test_skin_shop_and_skin_of_the_day_say_how_skins_are_bought() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Skin"].contains("bought in the Shop"))
	assert_true(meanings["Shop"].contains("skins"))
	assert_true(meanings["Shop"].contains("credits"))
	assert_true(meanings["Skin of the day"].contains("cheaper"))
	assert_true(meanings["Credits"].contains("skins"))


func test_skin_music_and_about_say_what_they_are() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Skin"].contains("up to %d skins of your own" % CreatedSkins.MAX_SKINS))
	assert_true(meanings["Music"].contains("Settings"))
	assert_true(meanings["About"].contains("credits of the music"))
	assert_true(meanings["About"].contains("MIT"))


func test_super_and_hypercharge_say_what_they_do_and_name_the_code() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Super"].contains("every type has its own"))
	for kind: String in ["blast", "shockwave", "beam", "bomb", "dash"]:
		assert_true(meanings["Super"].contains(kind), kind)
	assert_true(meanings["Hypercharge"].contains("HYPERCHARGE"))


func test_the_type_words_say_what_each_type_does() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Tank"].contains("health"))
	assert_true(meanings["Sharpshooter"].contains("far"))
	assert_true(meanings["Thrower"].contains("over walls"))


func test_room_says_who_can_play_together() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Room"].contains("up to %d players" % RoomProtocol.MAX_MEMBERS))
	assert_true(meanings["Room"].contains("same Wi-Fi"))
	assert_true(meanings["Room"].contains("code"))


func test_world_and_world_coins_say_what_they_are() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["World"].contains("%d worlds" % Worlds.ids().size()))
	assert_true(meanings["World"].contains("Small, Medium and Large"))
	assert_true(
		meanings["World coins"].contains(
			"%d for every %d trophies" % [WorldCoins.STEP_REWARD, WorldCoins.STEP_TROPHIES]
		)
	)
	assert_true(meanings["World coins"].contains("unlock worlds"))


func test_overtime_says_what_happens() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.list():
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Overtime"].contains("One more minute"))
	assert_true(meanings["Overtime"].contains("break apart"))
