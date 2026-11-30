extends GutTest
## The 27 skins of Coco, Sparky, Sir Clank, Kira and the five new fighters (spec 15 S14, D25, Step
## 19): their ids, names and rarities as the server's `MORE_SKINS`, every skin builds with an
## `Extra` part and its own colours, the Legendary ones glow, and they are bought and worn like the
## others. Headless runs cannot take a screenshot, so parts, colours and materials are read.

const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")
const TEST_SAVE: String = "user://test/other_skins.json"
# 2025-11-14 16:00 UTC: the local day number 20406 is a multiple of the 57 skins of the Shop, so
# the skin of the day is Blaze Lava and no skin of these fighters has the daily price.
const START: int = 1_763_136_000
## fighter id: the skins the step adds, as [id, name, rarity] in catalogue order.
const NEW_SKINS: Dictionary = {
	"coco":
	[["astro", "Astro", "Epic"], ["king", "King", "Legendary"], ["banana", "Banana", "Rare"]],
	"sparky":
	[["ice_dog", "Ice Dog", "Epic"], ["hot_dog", "Hot Dog", "Rare"], ["cyber", "Cyber", "Mythic"]],
	"clank":
	[
		["paladin", "Paladin", "Epic"],
		["dark_knight", "Dark Knight", "Mythic"],
		["royal", "Royal", "Legendary"],
	],
	"kira":
	[["storm", "Storm", "Epic"], ["samurai", "Samurai", "Mythic"], ["ghost", "Ghost", "Rare"]],
	"marina":
	[
		["lava_surf", "Lava Surf", "Epic"],
		["tropical", "Tropical", "Rare"],
		["mermaid", "Mermaid", "Legendary"],
	],
	"drako":
	[
		["ice_dragon", "Ice Dragon", "Epic"],
		["gold_dragon", "Gold Dragon", "Legendary"],
		["shadow_dragon", "Shadow Dragon", "Mythic"],
	],
	"spectra":
	[
		["pumpkin", "Pumpkin", "Epic"],
		["snow_ghost", "Snow Ghost", "Rare"],
		["rainbow", "Rainbow", "Legendary"],
	],
	"mecha":
	[
		["red_mech", "Red Mech", "Rare"],
		["camo", "Camo", "Epic"],
		["golden_mech", "Golden Mech", "Legendary"],
	],
	"zeus":
	[
		["poseidon", "Poseidon", "Epic"],
		["hades", "Hades", "Mythic"],
		["sun_god", "Sun God", "Legendary"],
	],
}
const MAX_SKIN_KEY: int = 20

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	GameState.utc_offset_minutes = 0
	GameState.clock = func() -> int: return START


func after_all() -> void:
	Fighters.use_created([] as Array[Dictionary])
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _model(fighter_id: String, skin_id: String) -> FighterModel:
	var model: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(model)
	model.setup(fighter_id, skin_id)
	return model


func _meshes(node: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for child: Node in node.get_children():
		if child is MeshInstance3D:
			found.append(child)
		found.append_array(_meshes(child))
	return found


func _distance(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func test_the_nine_fighters_have_three_new_skins_with_the_servers_ids_names_and_rarities() -> void:
	assert_eq(NEW_SKINS.size(), 9)
	for fighter_id: String in NEW_SKINS:
		var skins: Array = Fighters.get_fighter(fighter_id)["skins"]
		var expected: Array = NEW_SKINS[fighter_id]
		var tail: Array = skins.slice(skins.size() - 3)
		for index: int in 3:
			assert_eq(tail[index]["id"], expected[index][0], fighter_id)
			assert_eq(tail[index]["name"], expected[index][1], fighter_id)
			assert_eq(tail[index]["rarity"], expected[index][2], fighter_id)
	assert_eq(Shop.skins().size(), 57)


func test_the_fighters_drawn_or_pictured_and_a_created_fighter_keep_one_skin() -> void:
	for fighter_id: String in ["beatbolt", "flarekid", "echo", "magmax", "beatbolt2"]:
		assert_eq(Fighters.get_fighter(fighter_id)["skins"].size(), 1, fighter_id)
	var entry: Dictionary = {
		"id": "custom", "name": "Zap", "look": CreatedFighters.default_look(), "skins": [], "rev": 0
	}
	Fighters.use_created([entry] as Array[Dictionary])
	assert_eq(Fighters.get_fighter("custom")["skins"].size(), 1, "a created fighter has no skins")
	Fighters.use_created([] as Array[Dictionary])


func test_every_new_skin_builds_with_an_extra_and_its_own_look() -> void:
	for fighter_id: String in NEW_SKINS:
		var extras: Array[String] = []
		var looks: Dictionary = ShapeFighters.looks(fighter_id)
		for entry: Array in NEW_SKINS[fighter_id]:
			var skin_id: String = entry[0]
			var label: String = "%s %s" % [fighter_id, entry[1]]
			var model: FighterModel = _model(fighter_id, skin_id)
			assert_eq(model.fighter_id, fighter_id, label)
			assert_eq(model.skin_id, skin_id, label)
			var extra: Node = model.find_child(SkinExtras.GROUP_NAME, true, false)
			assert_not_null(extra, "%s has an Extra part" % label)
			if extra != null:
				assert_gte(_meshes(extra).size(), 3, "%s: the Extra is a few shapes" % label)
			var extra_id: String = looks[skin_id]["extra"]
			assert_false(
				extra_id in extras, "%s: its extra differs from the other new ones" % label
			)
			extras.append(extra_id)
			for other_id: String in looks:
				if other_id != skin_id:
					var gap: float = _distance(model.main_color, looks[other_id]["main"])
					assert_gt(gap, 0.1, "%s differs from %s" % [label, other_id])
		assert_eq(extras.size(), 3, fighter_id)


func test_the_older_skins_of_the_four_older_fighters_are_unchanged() -> void:
	assert_eq(ShapeFighters.looks("coco")["pirate"]["bandana"], Color("c62828"))
	assert_eq(ShapeFighters.looks("sparky")["gold"]["main"], Color("c98a00"))
	assert_eq(ShapeFighters.looks("clank")["dragon"]["halo"], Color("ffb030"))
	assert_eq(ShapeFighters.looks("kira")["sakura"]["main"], Color("f27aa8"))
	for fighter_id: String in ["coco", "sparky", "clank", "kira"]:
		var older: Dictionary = ShapeFighters.looks(fighter_id)
		for skin_id: String in ["default", "pirate", "gold", "dragon", "sakura"]:
			if older.has(skin_id):
				var model: FighterModel = _model(fighter_id, skin_id)
				assert_null(model.find_child(SkinExtras.GROUP_NAME, true, false), skin_id)


func test_only_the_legendary_new_skins_have_a_halo() -> void:
	for fighter_id: String in NEW_SKINS:
		var looks: Dictionary = ShapeFighters.looks(fighter_id)
		for entry: Array in NEW_SKINS[fighter_id]:
			var legendary: bool = entry[2] == "Legendary"
			var label: String = "%s %s" % [fighter_id, entry[1]]
			assert_eq(looks[entry[0]].has("halo"), legendary, label)
			var model: FighterModel = _model(fighter_id, entry[0])
			assert_eq(model.find_child("LegendaryHalo", true, false) != null, legendary, label)


func test_every_room_skin_key_of_the_new_skins_fits_twenty_characters() -> void:
	for fighter_id: String in Fighters.ids():
		for skin: Dictionary in Fighters.get_fighter(fighter_id)["skins"]:
			var key: String = Fighters.skin_key(fighter_id, skin["id"])
			assert_lte(key.length(), MAX_SKIN_KEY, key)


func test_a_new_skin_is_bought_at_the_price_of_its_rarity_and_worn() -> void:
	GameState.credits = 3000
	var legendary: Dictionary = GameState.buy_skin("marina", "mermaid")
	assert_true(legendary["ok"])
	assert_eq(legendary["cost"], 1500)
	var rare: Dictionary = GameState.buy_skin("marina", "tropical")
	assert_eq(rare["cost"], 100)
	assert_eq(GameState.credits, 1400)
	assert_true(GameState.owns_skin("marina", "mermaid"))
	assert_true(GameState.select("marina", "mermaid"))
	assert_eq(GameState.selected_skins["marina"], "mermaid")
	GameState.reset()
	GameState.clock = func() -> int: return START
	GameState.load_saved()
	assert_true(GameState.owns_skin("marina", "mermaid"), "the new key is kept in the save")
	assert_eq(GameState.selected_skins["marina"], "mermaid")


func test_a_skin_of_a_locked_fighter_is_refused_until_the_fighter_is_unlocked() -> void:
	GameState.credits = 5000
	var refused: Dictionary = GameState.buy_skin("zeus", "poseidon")
	assert_false(refused["ok"])
	assert_eq(refused["reason"], GameState.REASON_LOCKED)
	assert_false(GameState.owns_skin("zeus", "poseidon"))
	assert_true(GameState.unlock("zeus")["ok"])
	assert_true(GameState.buy_skin("zeus", "poseidon")["ok"])
	assert_true(GameState.select("zeus", "poseidon"))
	assert_eq(GameState.buy_skin("zeus", "poseidon")["reason"], GameState.REASON_OWNED)
	assert_eq(GameState.buy_skin("zeus", "nobody")["reason"], GameState.REASON_UNKNOWN)


func test_the_skin_of_the_day_can_be_a_skin_of_the_new_fighters() -> void:
	var owned: Array[String] = []
	var none: Array[String] = []
	var all_skins: Array[Dictionary] = Shop.skins()
	for index: int in [30, 40, 56]:
		var pick: Dictionary = Shop.skin_of_the_day(owned, none, index)
		assert_eq(pick, all_skins[index])
	var last: Dictionary = Shop.skin_of_the_day(owned, none, 56)
	assert_eq(Fighters.skin_key(last["fighter_id"], last["skin_id"]), "zeus:sun_god")
	assert_eq(GameState.skin_of_the_day(), {"fighter_id": "blaze", "skin_id": "lava"})
