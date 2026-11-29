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
]


func test_has_every_word_of_the_vocabulary() -> void:
	var words: Array[String] = []
	for entry: Dictionary in Vocabulary.LIST:
		words.append(entry["word"])
	assert_eq(words, WORDS)


func test_every_word_has_a_meaning() -> void:
	for entry: Dictionary in Vocabulary.LIST:
		assert_false(String(entry["meaning"]).strip_edges().is_empty(), entry["word"])


func test_credits_and_power_level_say_what_they_do_now() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.LIST:
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Credits"].contains("earn"))
	assert_true(meanings["Credits"].contains("unlock"))
	assert_true(meanings["Power level"].contains("health and damage"))
	assert_true(meanings["Power level"].contains("credits"))


func test_skin_shop_and_skin_of_the_day_say_how_skins_are_bought() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.LIST:
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Skin"].contains("bought in the Shop"))
	assert_true(meanings["Shop"].contains("skins"))
	assert_true(meanings["Shop"].contains("credits"))
	assert_true(meanings["Skin of the day"].contains("cheaper"))
	assert_true(meanings["Credits"].contains("skins"))


func test_super_and_hypercharge_say_what_they_do_and_name_the_code() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.LIST:
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Super"].contains("every type has its own"))
	for kind: String in ["blast", "shockwave", "beam", "bomb", "dash"]:
		assert_true(meanings["Super"].contains(kind), kind)
	assert_true(meanings["Hypercharge"].contains("HYPERCHARGE"))


func test_the_type_words_say_what_each_type_does() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.LIST:
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Tank"].contains("health"))
	assert_true(meanings["Sharpshooter"].contains("far"))
	assert_true(meanings["Thrower"].contains("over walls"))


func test_room_says_who_can_play_together() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.LIST:
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Room"].contains("up to %d players" % RoomProtocol.MAX_MEMBERS))
	assert_true(meanings["Room"].contains("same Wi-Fi"))
	assert_true(meanings["Room"].contains("code"))


func test_overtime_says_what_happens() -> void:
	var meanings: Dictionary[String, String] = {}
	for entry: Dictionary in Vocabulary.LIST:
		meanings[entry["word"]] = entry["meaning"]
	assert_true(meanings["Overtime"].contains("One more minute"))
	assert_true(meanings["Overtime"].contains("break apart"))
