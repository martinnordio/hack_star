extends GutTest
## The five fighter types and their numbers (spec 13, S3, D6).

const NUMBER_KEYS: Array[String] = ["health", "damage", "speed", "reload"]
const TEN: Dictionary = {
	"blaze": "spreader",
	"rocko": "tank",
	"turbo": "speedy",
	"frosty": "thrower",
	"luna": "sharpshooter",
	"pixel": "spreader",
	"coco": "thrower",
	"sparky": "speedy",
	"clank": "tank",
	"kira": "sharpshooter",
	"marina": "speedy",
	"drako": "spreader",
	"spectra": "thrower",
	"mecha": "tank",
	"zeus": "sharpshooter",
}
## The extra fighters take the type of the fighter they play like.
const EXTRAS: Dictionary = {
	"beatbolt": "sharpshooter",
	"flarekid": "spreader",
	"echo": "sharpshooter",
	"magmax": "tank",
	"beatbolt2": "sharpshooter",
}


func test_there_are_five_types_with_names_and_one_line_each() -> void:
	assert_eq(FighterTypes.IDS.size(), 5)
	for type_id: String in FighterTypes.IDS:
		assert_eq(FighterTypes.numbers(type_id)["id"], type_id)
		assert_ne(FighterTypes.name_of(type_id), "", type_id)
		assert_ne(FighterTypes.about(type_id), "", type_id)
	assert_eq(FighterTypes.name_of("tank"), "Tank")
	assert_eq(FighterTypes.name_of("sharpshooter"), "Sharpshooter")
	assert_eq(FighterTypes.name_of("speedy"), "Speedy")
	assert_eq(FighterTypes.name_of("thrower"), "Thrower")
	assert_eq(FighterTypes.name_of("spreader"), "Spreader")


func test_a_tank_has_more_health_and_a_short_range() -> void:
	var tank: Dictionary = FighterTypes.numbers("tank")
	assert_gt(tank["health"], 1.0)
	assert_lt(tank["attack"]["range"], FighterTypes.numbers("")["attack"]["range"])
	for other: String in FighterTypes.IDS:
		assert_gte(tank["health"], FighterTypes.numbers(other)["health"], other)
		assert_lte(tank["attack"]["range"], FighterTypes.numbers(other)["attack"]["range"], other)


func test_a_sharpshooter_has_the_longest_range_and_less_health() -> void:
	var sharp: Dictionary = FighterTypes.numbers("sharpshooter")
	assert_lt(sharp["health"], 1.0)
	for other: String in FighterTypes.IDS:
		assert_gte(sharp["attack"]["range"], FighterTypes.numbers(other)["attack"]["range"], other)


func test_a_speedy_is_the_fastest() -> void:
	var speedy: Dictionary = FighterTypes.numbers("speedy")
	assert_eq(speedy["speed"], 1.25)
	for other: String in FighterTypes.IDS:
		assert_gte(speedy["speed"], FighterTypes.numbers(other)["speed"], other)


func test_a_thrower_lobs_with_a_blast_and_a_spreader_fires_three() -> void:
	var thrower: Dictionary = FighterTypes.numbers("thrower")["attack"]
	assert_true(thrower["lob"])
	assert_gt(thrower["blast"], 0.0)
	var spreader: Dictionary = FighterTypes.numbers("spreader")["attack"]
	assert_eq(spreader["count"], 3)
	assert_gt(spreader["spread"], 0.0)
	for other: String in ["tank", "sharpshooter", "speedy", "spreader"]:
		assert_false(FighterTypes.numbers(other)["attack"]["lob"], other)
		assert_eq(FighterTypes.numbers(other)["attack"]["blast"], 0.0, other)
	for other: String in ["tank", "sharpshooter", "speedy", "thrower"]:
		assert_eq(FighterTypes.numbers(other)["attack"]["count"], 1, other)


func test_every_type_has_its_own_super() -> void:
	var kinds: Array[String] = []
	for type_id: String in FighterTypes.IDS:
		var numbers: Dictionary = FighterTypes.numbers(type_id)
		assert_true(FighterTypes.SUPERS.has(numbers["super"]), type_id)
		assert_gt(numbers["super_reach"], 0.0, type_id)
		assert_ne(numbers["super_name"], "", type_id)
		kinds.append(numbers["super"])
	kinds.sort()
	assert_eq(kinds, ["beam", "blast", "bomb", "dash", "shockwave"])


func test_the_ten_fighters_have_their_own_type() -> void:
	for fighter_id: String in TEN:
		assert_eq(Fighters.get_fighter(fighter_id)["type"], TEN[fighter_id], fighter_id)
		assert_eq(FighterTypes.of_fighter(fighter_id), TEN[fighter_id], fighter_id)


func test_the_extra_fighters_take_the_type_of_the_fighter_they_play_like() -> void:
	for fighter_id: String in EXTRAS:
		var model: String = Fighters.get_fighter(fighter_id)["plays_like"]
		assert_eq(FighterTypes.of_fighter(fighter_id), EXTRAS[fighter_id], fighter_id)
		assert_eq(FighterTypes.of_fighter(fighter_id), FighterTypes.of_fighter(model), fighter_id)


func test_all_20_catalogue_entries_have_one_of_the_five_types() -> void:
	assert_eq(Fighters.ids().size(), 20)
	for fighter_id: String in Fighters.ids():
		assert_has(FighterTypes.IDS, FighterTypes.of_fighter(fighter_id), fighter_id)


func test_an_unknown_fighter_or_type_is_basic_with_every_factor_1() -> void:
	assert_eq(FighterTypes.of_fighter("nobody"), "")
	assert_eq(FighterTypes.of_fighter(""), "")
	for type_id: String in ["", "nobody"]:
		var numbers: Dictionary = FighterTypes.numbers(type_id)
		for key: String in NUMBER_KEYS:
			assert_eq(numbers[key], 1.0, "%s %s" % [type_id, key])
		assert_eq(numbers["attack"]["range"], Combat.SHOT_RANGE)
		assert_eq(numbers["attack"]["count"], 1)
		assert_false(numbers["attack"]["lob"])
		assert_eq(FighterTypes.name_of(type_id), "Basic")
