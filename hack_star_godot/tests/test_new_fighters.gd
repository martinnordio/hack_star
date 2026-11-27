extends GutTest
## The four new fighters in the catalogue (spec 13, S1, S2, S6, S7, D2..D4): Coco, Sparky, Sir
## Clank and Kira come right after the six, locked at the start, with their skins; they are bought
## with credits, `OPENSESAME` opens them, an old save loads with them locked, and bots can play
## them.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/new_fighters_save.json"
## id, name, rarity, the skin id and the skin's rarity.
const NEW: Array[Array] = [
	["coco", "Coco", "Rare", "pirate", "Epic"],
	["sparky", "Sparky", "Super Rare", "gold", "Mythic"],
	["clank", "Sir Clank", "Epic", "dragon", "Legendary"],
	["kira", "Kira", "Legendary", "sakura", "Legendary"],
]
const SIX: Array[String] = ["blaze", "rocko", "turbo", "frosty", "luna", "pixel"]

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


## Loads a save file with this content as a new game start would.
func _load_save(data: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	GameState.load_saved()


func _price(fighter_id: String) -> int:
	return Economy.unlock_price(Fighters.get_fighter(fighter_id)["rarity"])


func test_the_first_ten_are_the_six_and_the_four_new_ones() -> void:
	var ids: Array[String] = Fighters.ids()
	assert_eq(ids.slice(0, 6), SIX)
	assert_eq(ids.size(), 15, "the ten and the five extra fighters")
	for index: int in NEW.size():
		var expected: Array = NEW[index]
		var fighter: Dictionary = Fighters.LIST[6 + index]
		assert_eq(fighter["id"], expected[0], "the new four come right after Pixel")
		assert_eq([fighter["name"], fighter["rarity"]], [expected[1], expected[2]])
		assert_true(fighter["shapes"], "built by the shape registry")
		assert_true(ShapeFighters.has(expected[0]))
		assert_false(fighter.has("drawn") or fighter.has("cutout"), expected[0])
	for fighter_id: String in Fighters.ids().slice(10):
		assert_false(
			Fighters.get_fighter(fighter_id).has("shapes"), "%s: an extra one" % fighter_id
		)


func test_each_has_a_default_and_one_epic_mythic_or_legendary_skin() -> void:
	for expected: Array in NEW:
		var fighter: Dictionary = Fighters.get_fighter(expected[0])
		assert_eq(fighter["skins"].size(), 2, expected[0])
		assert_eq(fighter["skins"][0], {"id": "default", "name": "Default", "rarity": ""})
		var skin: Dictionary = Fighters.get_skin(expected[0], expected[3])
		assert_eq(skin["rarity"], expected[4], "%s has its skin" % expected[0])
		assert_true(skin["rarity"] in ["Epic", "Mythic", "Legendary"], expected[0])
		var keys: Array[String] = []
		for entry: Dictionary in Shop.skins():
			keys.append(Fighters.skin_key(entry["fighter_id"], entry["skin_id"]))
		assert_true(Fighters.skin_key(expected[0], expected[3]) in keys, "sold in the Shop")


func test_all_four_start_locked_with_no_trophies_and_power_one() -> void:
	for expected: Array in NEW:
		var fighter_id: String = expected[0]
		assert_false(Fighters.get_fighter(fighter_id)["unlocked"], fighter_id)
		assert_false(fighter_id in Fighters.start_unlocked())
		assert_false(GameState.is_unlocked(fighter_id), fighter_id)
		assert_eq(GameState.trophies[fighter_id], 0)
		assert_eq(GameState.power_levels[fighter_id], 1)
		assert_eq(SampleProgress.TROPHIES[fighter_id], 0)
		assert_eq(SampleProgress.POWER_LEVELS[fighter_id], 1)
		assert_eq(GameState.selected_skins[fighter_id], Fighters.DEFAULT_SKIN)


func test_each_costs_the_unlock_price_of_its_rarity() -> void:
	var prices: Array[int] = [160, 430, 925, 3800]
	for index: int in NEW.size():
		assert_eq(_price(NEW[index][0]), prices[index], NEW[index][0])


func test_a_purchase_unlocks_one_and_takes_its_price() -> void:
	for expected: Array in NEW:
		GameState.reset()
		var fighter_id: String = expected[0]
		GameState.credits = _price(fighter_id) + 7
		var result: Dictionary = GameState.unlock(fighter_id)
		assert_true(result["ok"], fighter_id)
		assert_true(GameState.is_unlocked(fighter_id))
		assert_eq(GameState.credits, 7)
		assert_true(GameState.select(fighter_id, Fighters.DEFAULT_SKIN), "it can be chosen")
		assert_false(GameState.unlock(fighter_id)["ok"], "not twice")
	GameState.reset()
	GameState.credits = _price("coco") - 1
	assert_false(GameState.unlock("coco")["ok"], "one credit short")
	assert_false(GameState.is_unlocked("coco"))


func test_opensesame_unlocks_the_four_and_their_skins_and_resetting_locks_them_again() -> void:
	assert_true(GameState.activate_hack(Hacks.UNLOCK_ALL))
	for expected: Array in NEW:
		assert_true(GameState.is_unlocked(expected[0]), expected[0])
		assert_true(GameState.owns_skin(expected[0], expected[3]), "%s skin" % expected[0])
	assert_true(GameState.select("kira", "sakura"), "a skin of the hack can be worn")
	GameState.reset_hacks()
	for expected: Array in NEW:
		assert_false(GameState.is_unlocked(expected[0]), expected[0])
		assert_false(GameState.owns_skin(expected[0], expected[3]))
	assert_ne(GameState.selected_fighter, "kira", "a locked fighter is never the chosen one")


func test_a_version_3_file_from_before_this_spec_loads_with_the_four_locked() -> void:
	var progress: Dictionary = {
		"credits": 777,
		"selected_fighter": "rocko",
		"unlocked": ["blaze", "rocko", "turbo", "luna"],
		"trophies": {"blaze": 1300, "rocko": 50},
		"power_levels": {"blaze": 9, "rocko": 5},
		"owned_skins": ["rocko:crystal"],
		"selected_skins": {"rocko": "crystal"},
	}
	_load_save({"version": 3, "revision": 4, "hacks": [], "progress": progress})
	assert_eq(GameState.credits, 777, "the rest of the file is kept")
	assert_eq(GameState.selected_fighter, "rocko")
	assert_true(GameState.is_unlocked("luna"))
	assert_eq(GameState.trophies["blaze"], 1300)
	assert_eq(GameState.power_levels["rocko"], 5)
	assert_eq(GameState.selected_skins["rocko"], "crystal")
	for expected: Array in NEW:
		var fighter_id: String = expected[0]
		assert_false(GameState.is_unlocked(fighter_id), "%s is locked" % fighter_id)
		assert_eq(GameState.trophies[fighter_id], 0)
		assert_eq(GameState.power_levels[fighter_id], 1)
		assert_eq(GameState.selected_skins[fighter_id], Fighters.DEFAULT_SKIN)
		assert_false(GameState.owns_skin(fighter_id, expected[3]))


func test_a_file_that_unlocked_and_chose_a_new_fighter_round_trips() -> void:
	GameState.credits = _price("sparky") + 10
	assert_true(GameState.unlock("sparky")["ok"])
	GameState.owned_skins.append(Fighters.skin_key("sparky", "gold"))
	assert_true(GameState.select("sparky", "gold"))
	GameState.trophies["sparky"] = 33
	GameState.power_levels["sparky"] = 3
	GameState.save()
	GameState.reset()
	assert_false(GameState.is_unlocked("sparky"), "a new game starts with it locked")
	GameState.load_saved()
	assert_true(GameState.is_unlocked("sparky"))
	assert_eq(GameState.selected_fighter, "sparky")
	assert_eq(GameState.selected_skins["sparky"], "gold")
	assert_eq(GameState.trophies["sparky"], 33)
	assert_eq(GameState.power_levels["sparky"], 3)
	assert_eq(GameState.credits, 10)
	assert_false(GameState.is_unlocked("coco"), "the others stay locked")


func test_every_fighter_can_appear_among_the_bots_of_a_match() -> void:
	var seen: Dictionary = {}
	for player: String in ["blaze", "kira"]:
		for seed_value: int in range(1, 41):
			var arena: MatchArena = autofree(MATCH_SCENE.instantiate())
			arena._player_fighter = player
			arena._settings = MatchSettings.new()
			arena.rng.seed = seed_value
			var bot_ids: Array[String] = arena._bot_fighter_ids()
			assert_eq(bot_ids.size(), arena._settings.bot_count)
			assert_false(player in bot_ids, "the player's fighter is not a bot")
			for fighter_id: String in bot_ids:
				seen[fighter_id] = true
	var all_ids: Array[String] = Fighters.ids()
	all_ids.sort()
	var seen_ids: Array[String] = []
	for fighter_id: String in seen:
		seen_ids.append(fighter_id)
	seen_ids.sort()
	assert_eq(seen_ids, all_ids, "over the seeded matches the pool covers all 15")
