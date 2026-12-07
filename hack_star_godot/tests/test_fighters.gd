extends GutTest
## The catalogue of the 6 original fighters; the new shape fighters, the drawn fighters and the
## picture fighters after them are checked in `test_new_fighters.gd`, `test_drawn_fighter.gd` and
## `test_cutout_fighters.gd`, so adding or removing one changes nothing here (spec 09, A9, D30).

const EXPECTED: Array[Array] = [
	["blaze", "Blaze", "Rare"],
	["rocko", "Rocko", "Rare"],
	["turbo", "Turbo", "Super Rare"],
	["frosty", "Frosty", "Epic"],
	["luna", "Luna", "Mythic"],
	["pixel", "Pixel", "Legendary"],
]


## The fighters that are neither drawn by a child nor pictures, in catalogue order.
func _originals() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for fighter: Dictionary in Fighters.LIST:
		if _is_original(fighter):
			result.append(fighter)
	return result


func _is_original(fighter: Dictionary) -> bool:
	return (
		not fighter.get("drawn", false)
		and not fighter.get("cutout", false)
		and not fighter.get("shapes", false)
	)


func test_six_fighters_with_names_and_rarities() -> void:
	var originals: Array[Dictionary] = _originals()
	assert_eq(originals.size(), 6)
	for index: int in EXPECTED.size():
		var fighter: Dictionary = Fighters.LIST[index]
		assert_eq(fighter["id"], EXPECTED[index][0], "the six come first")
		assert_eq(fighter["name"], EXPECTED[index][1])
		assert_eq(fighter["rarity"], EXPECTED[index][2])
	for fighter: Dictionary in Fighters.LIST:
		assert_gte(Rarity.rank(fighter["rarity"]), 0, "%s has a known rarity" % fighter["name"])


func test_each_fighter_has_five_or_six_skins_with_one_default() -> void:
	var total: int = 0
	for fighter: Dictionary in _originals():
		var skins: Array = fighter["skins"]
		assert_between(skins.size(), 5, 6, "%s has 5-6 skins" % fighter["name"])
		total += skins.size()
		var defaults: int = 0
		for skin: Dictionary in skins:
			if skin["id"] == Fighters.DEFAULT_SKIN:
				defaults += 1
			else:
				assert_gte(Rarity.rank(skin["rarity"]), 0, "%s has a rarity" % skin["name"])
		assert_eq(defaults, 1, "%s has one Default skin" % fighter["name"])
	assert_eq(total, 32, "32 skins in all (14 of spec 10 and 18 of spec 15)")


func test_skin_names_and_rarities_of_the_spec() -> void:
	assert_eq(Fighters.get_skin("blaze", "lava")["rarity"], "Epic")
	assert_eq(Fighters.get_skin("blaze", "phoenix")["rarity"], "Legendary")
	assert_eq(Fighters.get_skin("turbo", "neon")["rarity"], "Mythic")
	assert_eq(Fighters.get_skin("frosty", "snow_king")["name"], "Snow King")
	assert_eq(Fighters.get_skin("pixel", "glitch")["rarity"], "Legendary")


func test_the_eighteen_new_skins_have_the_names_and_rarities_of_the_server() -> void:
	var expected: Array[Array] = [
		["blaze", "frost", "Frost", "Epic"],
		["blaze", "shadow", "Shadow", "Super Rare"],
		["blaze", "candy", "Candy", "Rare"],
		["rocko", "emerald", "Emerald", "Mythic"],
		["rocko", "magma", "Magma", "Epic"],
		["rocko", "snowman", "Snowman", "Rare"],
		["turbo", "golden", "Golden", "Legendary"],
		["turbo", "jungle", "Jungle", "Rare"],
		["turbo", "midnight", "Midnight", "Epic"],
		["frosty", "lava_yeti", "Lava Yeti", "Epic"],
		["frosty", "candy_floss", "Candy Floss", "Rare"],
		["frosty", "abominable", "Abominable", "Mythic"],
		["luna", "solar", "Solar", "Epic"],
		["luna", "neon_cat", "Neon Cat", "Super Rare"],
		["luna", "shadow_cat", "Shadow Cat", "Mythic"],
		["pixel", "retro", "Retro", "Rare"],
		["pixel", "gold_bot", "Gold Bot", "Legendary"],
		["pixel", "virus", "Virus", "Epic"],
	]
	for row: Array in expected:
		var skin: Dictionary = Fighters.get_skin(row[0], row[1])
		assert_eq(skin.get("name"), row[2], "%s:%s" % [row[0], row[1]])
		assert_eq(skin.get("rarity"), row[3], "%s:%s" % [row[0], row[1]])


func test_blaze_rocko_and_turbo_are_unlocked_at_the_start() -> void:
	var originals: Array[String] = []
	for fighter_id: String in Fighters.start_unlocked():
		var fighter: Dictionary = Fighters.get_fighter(fighter_id)
		if _is_original(fighter):
			originals.append(fighter_id)
	assert_eq(originals, ["blaze", "rocko", "turbo"])


func test_lookups_of_unknown_ids_are_empty() -> void:
	assert_eq(Fighters.ids().slice(0, 6), ["blaze", "rocko", "turbo", "frosty", "luna", "pixel"])
	assert_true(Fighters.get_fighter("nobody").is_empty())
	assert_false(Fighters.has_skin("blaze", "crystal"), "Crystal is Rocko's skin")
	assert_false(Fighters.has_skin("nobody", "default"))


func test_a_skin_key_joins_fighter_and_skin_with_a_colon() -> void:
	assert_eq(Fighters.skin_key("luna", "galaxy"), "luna:galaxy")
	for fighter_id: String in Fighters.ids():
		assert_false(":" in fighter_id, fighter_id)
