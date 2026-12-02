extends GutTest
## The 13 worlds and the three sizes (spec 18, Step 1; S2, S4, S5, S22): `WorldSizes`, `Worlds`
## and their names in the five languages.

const FREE: Array[String] = ["canyon", "jungle_ruins", "neon_docks"]
const ENGLISH_NAMES: Array[String] = [
	"Canyon",
	"Jungle Ruins",
	"Neon Docks",
	"Lava Forge",
	"Sky Islands",
	"Crystal Caves",
	"Mini City",
	"Kata Jungle",
	"Candy Factory",
	"Robot Workshop",
	"Pirate Cove",
	"Moon Base",
	"Desert Oasis",
]


func after_each() -> void:
	Strings.use("en")


func test_three_sizes_small_medium_large() -> void:
	assert_eq(WorldSizes.ids(), ["small", "medium", "large"])
	assert_eq(WorldSizes.size_of("small"), ArenaLayout.SIZE, "Small is today's arena")
	for size_id: String in WorldSizes.ids():
		assert_true(WorldSizes.is_size(size_id))
		assert_eq(WorldSizes.index_of(size_id), WorldSizes.ids().find(size_id))
	assert_false(WorldSizes.is_size("huge"))
	assert_eq(WorldSizes.index_of("huge"), -1)
	assert_eq(WorldSizes.size_of("huge"), ArenaLayout.SIZE, "Small for an unknown size")


func test_the_ground_grows_about_one_and_a_half_and_two_times() -> void:
	assert_almost_eq(WorldSizes.ground_ratio("small"), 1.0, 0.0001)
	assert_almost_eq(WorldSizes.ground_ratio("medium"), 1.5, 0.06)
	assert_almost_eq(WorldSizes.ground_ratio("large"), 2.0, 0.06)
	assert_almost_eq(WorldSizes.COVER_SHARE["small"], 1.0, 0.0001)
	assert_almost_eq(WorldSizes.COVER_SHARE["medium"], 1.5, 0.0001)
	assert_almost_eq(WorldSizes.COVER_SHARE["large"], 2.0, 0.0001)


func test_every_size_is_whole_tiles() -> void:
	for size_id: String in WorldSizes.ids():
		var size: Vector2 = WorldSizes.size_of(size_id)
		assert_eq(fposmod(size.x, Canyon.TILE_SIZE), 0.0, "%s width" % size_id)
		assert_eq(fposmod(size.y, Canyon.TILE_SIZE), 0.0, "%s depth" % size_id)


func test_thirteen_worlds_three_free_in_s4_order() -> void:
	var ids: Array[String] = Worlds.ids()
	assert_eq(ids.size(), 13)
	assert_eq(ids.slice(0, 3), FREE)
	var free: Array[String] = []
	for world_id: String in ids:
		if Worlds.is_free(world_id):
			free.append(world_id)
	assert_eq(free, FREE)
	assert_false(Worlds.is_free(Worlds.SKY_ISLANDS))
	assert_false(Worlds.is_free("moon"))
	for index: int in ids.size():
		assert_eq(Worlds.world_name(ids[index]), ENGLISH_NAMES[index])


func test_every_world_is_built_in_every_size() -> void:
	for size_id: String in WorldSizes.ids():
		assert_true(Worlds.is_built(Worlds.CANYON, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.JUNGLE_RUINS, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.NEON_DOCKS, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.SKY_ISLANDS, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.LAVA_FORGE, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.CRYSTAL_CAVES, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.MINI_CITY, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.KATA_JUNGLE, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.CANDY_FACTORY, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.ROBOT_WORKSHOP, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.PIRATE_COVE, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.MOON_BASE, size_id), size_id)
		assert_true(Worlds.is_built(Worlds.DESERT_OASIS, size_id), size_id)
	assert_false(Worlds.is_built("moon", WorldSizes.SMALL))
	assert_false(Worlds.is_built(Worlds.PIRATE_COVE, "huge"))
	assert_eq(Worlds.built_ids(), Worlds.ids(), "every world is built")
	assert_eq(Worlds.BUILT.size(), 39, "13 worlds in 3 sizes")
	for world_id: String in Worlds.ids():
		assert_false(WorldRecipes.recipe(world_id).is_empty(), "%s has a recipe" % world_id)
		assert_false(Strings.t("worlds.name." + world_id).begins_with("worlds."), world_id)
		var hand_built: bool = world_id == Worlds.CANYON or world_id == Worlds.SKY_ISLANDS
		assert_true(hand_built or WorldStyles.has_style(world_id), "%s has a style" % world_id)
		for size_id: String in WorldSizes.ids():
			assert_true(Worlds.BUILT.has({"world": world_id, "size": size_id}), world_id)
	assert_eq(WorldStyles.ids().size(), 12, "every world but Canyon has a style")
	for built: Dictionary in Worlds.BUILT:
		assert_true(Worlds.ids().has(built["world"]))
		assert_true(WorldSizes.is_size(built["size"]))


func test_names_exist_in_all_five_languages() -> void:
	for language: String in Languages.IDS:
		for world_id: String in Worlds.ids():
			var key: String = "worlds.name." + world_id
			assert_true(Strings.in_language(language, key) != key, "%s %s" % [language, key])
		for size_id: String in WorldSizes.ids():
			var key: String = "worlds.size." + size_id
			assert_true(Strings.in_language(language, key) != key, "%s %s" % [language, key])


func test_names_follow_the_language() -> void:
	assert_eq(WorldSizes.size_name("medium"), "Medium")
	Strings.use("de")
	assert_eq(Worlds.world_name(Worlds.SKY_ISLANDS), "Himmelsinseln")
	assert_eq(WorldSizes.size_name("large"), "Gross")
	Strings.use("es")
	assert_eq(Worlds.get_world(Worlds.CANYON)["name"], "Cañón")
	Strings.use("it")
	assert_eq(WorldSizes.size_name("small"), "Piccolo")
