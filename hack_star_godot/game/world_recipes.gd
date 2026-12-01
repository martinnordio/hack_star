class_name WorldRecipes
extends RefCounted
## The layout recipes of the worlds (spec 18, S4, S5, D4): one recipe per world for
## `WorldLayoutGen.generate`, so every world has its own layout and a bigger size has more cover
## (`rocks` and `bushes` are the counts in Small; Medium has 1.5 times and Large 2 times, rounded
## up). The Small layouts of Canyon and Sky Islands stay the hand-built constants (`ArenaLayout`,
## `GlimmerIslesLayout`), so their recipes only make Medium and Large and give the same counts as
## the constants. This is the one place to change a world's layout. Pure data and rules.

const RECIPES: Dictionary[String, Dictionary] = {
	Worlds.CANYON:
	{
		"seed": 101,
		"pattern": "scatter",
		"rocks": 7,
		"bushes": 4,
		"rock_size": Vector2(3.0, 1.5),
		"decoration": ["crate", "skull", "rock", "bones"],
	},
	Worlds.JUNGLE_RUINS:
	{
		"seed": 202,
		"pattern": "pillars",
		"rocks": 8,
		"bushes": 5,
		"rock_size": Vector2(2.0, 2.0),
		"decoration": ["vine", "idol", "mossrock", "fern"],
	},
	Worlds.NEON_DOCKS:
	{
		"seed": 303,
		"pattern": "lanes",
		"rocks": 6,
		"bushes": 4,
		"rock_size": Vector2(4.0, 1.5),
		"decoration": ["container", "barrel", "crate", "lamp"],
	},
	Worlds.LAVA_FORGE:
	{
		"seed": 404,
		"pattern": "ring",
		"rocks": 6,
		"bushes": 4,
		"rock_size": Vector2(3.5, 2.0),
		"decoration": ["anvil", "ember", "slag", "pipe"],
	},
	Worlds.SKY_ISLANDS:
	{
		"seed": 505,
		"pattern": "islands",
		"rocks": 7,
		"bushes": 5,
		"rock_size": Vector2(2.5, 1.5),
		"decoration": ["crystal", "mushroom"],
	},
	Worlds.CRYSTAL_CAVES:
	{
		"seed": 606,
		"pattern": "scatter",
		"rocks": 8,
		"bushes": 4,
		"rock_size": Vector2(2.5, 1.5),
		"decoration": ["crystal", "stalagmite", "glowmoss"],
	},
	Worlds.MINI_CITY:
	{
		"seed": 707,
		"pattern": "grid",
		"rocks": 8,
		"bushes": 3,
		"rock_size": Vector2(3.5, 2.5),
		"decoration": ["bin", "hydrant", "sign", "cone"],
	},
	Worlds.KATA_JUNGLE:
	{
		"seed": 808,
		"pattern": "diagonals",
		"rocks": 8,
		"bushes": 4,
		"rock_size": Vector2(2.5, 1.5),
		"decoration": ["lantern", "post", "banner", "bamboo"],
	},
	Worlds.CANDY_FACTORY:
	{
		"seed": 909,
		"pattern": "ring",
		"rocks": 8,
		"bushes": 4,
		"rock_size": Vector2(2.5, 2.0),
		"decoration": ["lollipop", "gumdrop", "barrel", "pipe"],
	},
	Worlds.ROBOT_WORKSHOP:
	{
		"seed": 1010,
		"pattern": "cross",
		"rocks": 8,
		"bushes": 4,
		"rock_size": Vector2(3.0, 1.5),
		"decoration": ["gear", "crate", "cable", "monitor"],
	},
	Worlds.PIRATE_COVE:
	{
		"seed": 1111,
		"pattern": "islands",
		"rocks": 9,
		"bushes": 4,
		"rock_size": Vector2(2.5, 1.5),
		"decoration": ["barrel", "anchor", "chest", "palm"],
	},
	Worlds.MOON_BASE:
	{
		"seed": 1212,
		"pattern": "scatter",
		"rocks": 7,
		"bushes": 3,
		"rock_size": Vector2(3.0, 2.0),
		"decoration": ["crater", "antenna", "crate", "moonrock"],
	},
	Worlds.DESERT_OASIS:
	{
		"seed": 1313,
		"pattern": "ring",
		"rocks": 7,
		"bushes": 5,
		"rock_size": Vector2(3.0, 1.5),
		"decoration": ["palm", "cactus", "bones", "jar"],
	},
}


## The recipe of a world (a copy; `{}` for an unknown id). Canyon and Sky Islands have one too,
## used for their Medium and Large.
static func recipe(world_id: String) -> Dictionary:
	if not RECIPES.has(world_id):
		return {}
	return RECIPES[world_id].duplicate(true)


## The layout of a world in a size, as `WorldLayoutCheck` takes it: the hand-built constants for
## Canyon and Sky Islands in Small, the generated layout for every other world and size. An
## unknown world or size gives the canyon in Small.
static func layout(world_id: String, size_id: String) -> Dictionary:
	if not RECIPES.has(world_id) or not WorldSizes.is_size(size_id):
		return _canyon_small()
	if size_id == WorldSizes.SMALL and world_id == Worlds.CANYON:
		return _canyon_small()
	if size_id == WorldSizes.SMALL and world_id == Worlds.SKY_ISLANDS:
		return _sky_islands_small()
	return WorldLayoutGen.generate(RECIPES[world_id], size_id)


static func _canyon_small() -> Dictionary:
	return {
		"size": ArenaLayout.SIZE,
		"walls": ArenaLayout.WALLS.duplicate(),
		"border_count": ArenaLayout.BORDER_COUNT,
		"bushes": ArenaLayout.BUSHES.duplicate(),
		"decoration": ArenaLayout.DECORATION.duplicate(),
		"dummies": ArenaLayout.DUMMIES.duplicate(),
		"starts": ArenaLayout.STARTS.duplicate(),
	}


static func _sky_islands_small() -> Dictionary:
	return {
		"size": WorldSizes.size_of(WorldSizes.SMALL),
		"walls": GlimmerIslesLayout.WALLS.duplicate(),
		"border_count": GlimmerIslesLayout.BORDER_COUNT,
		"bushes": GlimmerIslesLayout.BUSHES.duplicate(),
		"decoration": GlimmerIslesLayout.DECORATION.duplicate(),
		"dummies": GlimmerIslesLayout.DUMMIES.duplicate(),
		"starts": GlimmerIslesLayout.STARTS.duplicate(),
	}
