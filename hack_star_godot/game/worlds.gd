class_name Worlds
extends RefCounted
## The worlds a match or Training can be played in (spec 09, W1, W2, D9; spec 18, S2–S4, D2): 13
## worlds, three of them free in Small for every account (the canyon, Jungle Ruins and Neon
## Docks) and ten to buy with world coins. The sizes are `WorldSizes`. `BUILT` lists what the game
## can play now. `is_unlocked` follows the world-coin rules (`WorldCoins`); the old world choice
## still lists every built world until the worlds screen of Step 16 replaces it. All 13 worlds
## are built in the three sizes (39 entries).

const CANYON: String = "canyon"
const JUNGLE_RUINS: String = "jungle_ruins"
const NEON_DOCKS: String = "neon_docks"
const LAVA_FORGE: String = "lava_forge"
const SKY_ISLANDS: String = "sky_islands"
const CRYSTAL_CAVES: String = "crystal_caves"
const MINI_CITY: String = "mini_city"
const KATA_JUNGLE: String = "kata_jungle"
const CANDY_FACTORY: String = "candy_factory"
const ROBOT_WORKSHOP: String = "robot_workshop"
const PIRATE_COVE: String = "pirate_cove"
const MOON_BASE: String = "moon_base"
const DESERT_OASIS: String = "desert_oasis"
## In the order the world choice shows them (S4); the first is the default.
const LIST: Array[Dictionary] = [
	{"id": CANYON, "free": true},
	{"id": JUNGLE_RUINS, "free": true},
	{"id": NEON_DOCKS, "free": true},
	{"id": LAVA_FORGE, "free": false},
	{"id": SKY_ISLANDS, "free": false},
	{"id": CRYSTAL_CAVES, "free": false},
	{"id": MINI_CITY, "free": false},
	{"id": KATA_JUNGLE, "free": false},
	{"id": CANDY_FACTORY, "free": false},
	{"id": ROBOT_WORKSHOP, "free": false},
	{"id": PIRATE_COVE, "free": false},
	{"id": MOON_BASE, "free": false},
	{"id": DESERT_OASIS, "free": false},
]
## The worlds and sizes the game can play now (`{world, size}`).
const BUILT: Array[Dictionary] = [
	{"world": CANYON, "size": WorldSizes.SMALL},
	{"world": CANYON, "size": WorldSizes.MEDIUM},
	{"world": CANYON, "size": WorldSizes.LARGE},
	{"world": SKY_ISLANDS, "size": WorldSizes.SMALL},
	{"world": JUNGLE_RUINS, "size": WorldSizes.SMALL},
	{"world": JUNGLE_RUINS, "size": WorldSizes.MEDIUM},
	{"world": JUNGLE_RUINS, "size": WorldSizes.LARGE},
	{"world": NEON_DOCKS, "size": WorldSizes.SMALL},
	{"world": NEON_DOCKS, "size": WorldSizes.MEDIUM},
	{"world": NEON_DOCKS, "size": WorldSizes.LARGE},
	{"world": SKY_ISLANDS, "size": WorldSizes.MEDIUM},
	{"world": SKY_ISLANDS, "size": WorldSizes.LARGE},
	{"world": LAVA_FORGE, "size": WorldSizes.SMALL},
	{"world": LAVA_FORGE, "size": WorldSizes.MEDIUM},
	{"world": LAVA_FORGE, "size": WorldSizes.LARGE},
	{"world": CRYSTAL_CAVES, "size": WorldSizes.SMALL},
	{"world": CRYSTAL_CAVES, "size": WorldSizes.MEDIUM},
	{"world": CRYSTAL_CAVES, "size": WorldSizes.LARGE},
	{"world": MINI_CITY, "size": WorldSizes.SMALL},
	{"world": MINI_CITY, "size": WorldSizes.MEDIUM},
	{"world": MINI_CITY, "size": WorldSizes.LARGE},
	{"world": KATA_JUNGLE, "size": WorldSizes.SMALL},
	{"world": KATA_JUNGLE, "size": WorldSizes.MEDIUM},
	{"world": KATA_JUNGLE, "size": WorldSizes.LARGE},
	{"world": CANDY_FACTORY, "size": WorldSizes.SMALL},
	{"world": CANDY_FACTORY, "size": WorldSizes.MEDIUM},
	{"world": CANDY_FACTORY, "size": WorldSizes.LARGE},
	{"world": ROBOT_WORKSHOP, "size": WorldSizes.SMALL},
	{"world": ROBOT_WORKSHOP, "size": WorldSizes.MEDIUM},
	{"world": ROBOT_WORKSHOP, "size": WorldSizes.LARGE},
	{"world": PIRATE_COVE, "size": WorldSizes.SMALL},
	{"world": PIRATE_COVE, "size": WorldSizes.MEDIUM},
	{"world": PIRATE_COVE, "size": WorldSizes.LARGE},
	{"world": MOON_BASE, "size": WorldSizes.SMALL},
	{"world": MOON_BASE, "size": WorldSizes.MEDIUM},
	{"world": MOON_BASE, "size": WorldSizes.LARGE},
	{"world": DESERT_OASIS, "size": WorldSizes.SMALL},
	{"world": DESERT_OASIS, "size": WorldSizes.MEDIUM},
	{"world": DESERT_OASIS, "size": WorldSizes.LARGE},
]


## The ids of every world, in the order of `LIST`.
static func ids() -> Array[String]:
	var result: Array[String] = []
	for world: Dictionary in LIST:
		result.append(world["id"])
	return result


## The ids of the worlds that have at least one size built, in the order of `LIST`.
static func built_ids() -> Array[String]:
	var result: Array[String] = []
	for world_id: String in ids():
		if has_built_size(world_id):
			result.append(world_id)
	return result


## The world with this id (`{id, name, free}`, the name in the current language), or an empty
## dictionary for an unknown id.
static func get_world(world_id: String) -> Dictionary:
	for world: Dictionary in LIST:
		if world["id"] == world_id:
			var found: Dictionary = world.duplicate()
			found["name"] = world_name(world_id)
			return found
	return {}


## The name of the world in the current language (`worlds.name.<id>`).
static func world_name(world_id: String) -> String:
	return Strings.t("worlds.name." + world_id)


## True when the world is one of the three free ones (unlocked in Small for every account).
static func is_free(world_id: String) -> bool:
	for world: Dictionary in LIST:
		if world["id"] == world_id:
			return world["free"]
	return false


## True when the game can play this world in this size now.
static func is_built(world_id: String, size_id: String) -> bool:
	return BUILT.has({"world": world_id, "size": size_id})


## True when at least one size of the world is built.
static func has_built_size(world_id: String) -> bool:
	for built: Dictionary in BUILT:
		if built["world"] == world_id:
			return true
	return false


## True when the account has this world in this size (`WorldCoins.is_unlocked`): the free worlds
## in Small always, anything else only when bought. `unlocked` is what the account bought.
static func is_unlocked(
	world_id: String, size_id: String, unlocked: Dictionary[String, int]
) -> bool:
	return WorldCoins.is_unlocked(unlocked, world_id, size_id)
