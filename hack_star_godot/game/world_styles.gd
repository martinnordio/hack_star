class_name WorldStyles
extends RefCounted
## The look of the worlds the generic `WorldBuilder` draws (spec 18, S4, D6): pure data, one
## style per world, and the rules that check it. A style is `{id, seed, colors, glow, border_shape,
## block_shape, plant_shape, ground_pattern, outside, props, decoration, corner_prop, light}`:
## `colors` has every role of `ROLES`; `glow` is the strength of the roles that glow; the shapes,
## the ground pattern and the outside scenery are names from the lists below; `props` are up to
## six prop kinds of the catalogue (`WorldProps`); `decoration` says which prop stands for each
## decoration kind of the world's recipe (`WorldRecipes`); `corner_prop` stands on the far
## corners of the border; `light` is the format of `WorldLighting.use_pack_light` (sky: top,
## horizon, ground below, ground at the horizon; ambient, sun, fog, glow). Canyon and Sky Islands in
## Small have their own scenes (Sky Islands has a style for Medium and Large only) (D2, D6).

## Every colour role of a style: the ground in two shades, the ground outside the arena, the
## border wall with its band and top, a cover block with its top, the ground of a bush patch, the
## two colours of the plants, three accents (props) and the two colours of the outside scenery.
const ROLES: Array[String] = [
	"ground",
	"ground_alt",
	"outside",
	"border",
	"border_band",
	"border_top",
	"block",
	"block_top",
	"bush_ground",
	"plant",
	"plant_alt",
	"accent_1",
	"accent_2",
	"accent_3",
	"scenery",
	"scenery_alt",
]
const BORDER_SHAPES: Array[String] = ["slab", "neon"]
const BLOCK_SHAPES: Array[String] = [
	"slab",
	"mossy",
	"container",
	"crystal",
	"forge",
	"stalagmite",
	"building",
	"bamboo",
	"candy",
	"machine",
	"hull",
	"module",
	"sandstone",
]
const PLANT_SHAPES: Array[String] = [
	"fern",
	"reed",
	"glow_fern",
	"ember",
	"crystal_bud",
	"tree",
	"bamboo",
	"jelly",
	"cable",
	"sprout",
	"palm",
]
const GROUND_PATTERNS: Array[String] = [
	"checker",
	"stripes",
	"plain",
	"rings",
	"streets",
	"planks",
	"conveyor",
	"plates",
	"speckle",
	"dunes",
]
const OUTSIDE_KINDS: Array[String] = [
	"boulders",
	"trees",
	"pylons",
	"crystals",
	"cones",
	"towers",
	"bamboo",
	"sweets",
	"tanks",
	"domes",
	"dunes",
]
const PROP_KINDS: Array[String] = [
	"pillar_stump",
	"statue_head",
	"vine_pot",
	"lantern_stone",
	"fern_tuft",
	"container",
	"barrel",
	"lamp",
	"cone",
	"crane_post",
	"crystal",
	"mushroom",
	"anvil",
	"lava_pool",
	"ember",
	"chimney",
	"brazier",
	"crystal_cluster",
	"stalagmite",
	"glow_moss",
	"bench",
	"hydrant",
	"street_sign",
	"street_lamp",
	"stone_lantern",
	"post",
	"banner",
	"bamboo",
	"lollipop",
	"gumdrop",
	"conveyor",
	"pipe",
	"gear",
	"crate",
	"cable_coil",
	"monitor",
	"crate_stack",
	"anchor",
	"chest",
	"palm",
	"crater",
	"antenna",
	"moonrock",
	"solar_panel",
	"habitat_module",
	"cactus",
	"bones",
	"jar",
	"dune",
	"pool",
]
const MAX_PROPS: int = 6
const LIGHT_KEYS: Array[String] = [
	"sky", "ambient", "ambient_energy", "sun", "sun_energy", "fog", "glow"
]
const KEYS: Array[String] = [
	"id",
	"seed",
	"colors",
	"glow",
	"border_shape",
	"block_shape",
	"plant_shape",
	"ground_pattern",
	"outside",
	"props",
	"decoration",
	"light",
]

## Jungle Ruins (free): an ancient temple swallowed by the jungle — mossy flagstones in rings,
## weathered stone walls with moss on top, fern patches, stone heads, lanterns and vine pots.
const JUNGLE_RUINS: Dictionary = {
	"id": Worlds.JUNGLE_RUINS,
	"seed": 77,
	"colors":
	{
		"ground": Color("4c7a45"),
		"ground_alt": Color("3a6a3c"),
		"outside": Color("2a5a30"),
		"border": Color("5a4636"),
		"border_band": Color("c2bf9c"),
		"border_top": Color("5f9a3a"),
		"block": Color("a39a82"),
		"block_top": Color("74b848"),
		"bush_ground": Color("86c64c"),
		"plant": Color("a8e050"),
		"plant_alt": Color("22994a"),
		"accent_1": Color("c4673a"),
		"accent_2": Color("e8c75a"),
		"accent_3": Color("5ff0d0"),
		"scenery": Color("2a8a3e"),
		"scenery_alt": Color("6b4a2a"),
	},
	"glow": {"accent_3": 0.8},
	"border_shape": "slab",
	"block_shape": "mossy",
	"plant_shape": "fern",
	"ground_pattern": "rings",
	"outside": "trees",
	"props": ["pillar_stump", "statue_head", "vine_pot", "lantern_stone", "fern_tuft"],
	"decoration":
	{
		"vine": "vine_pot",
		"idol": "statue_head",
		"mossrock": "pillar_stump",
		"fern": "fern_tuft",
	},
	"corner_prop": "lantern_stone",
	"light":
	{
		"sky": [Color("8fd3a8"), Color("e6f2b5"), Color("2f5a32"), Color("a8c98a")],
		"ambient": Color("b8e6c0"),
		"ambient_energy": 0.5,
		"sun": Color("fff1c0"),
		"sun_energy": 0.9,
		"fog": false,
		"glow": false,
	},
}

## Neon Docks (free): a night harbour — dark steel planks in stripes, steel walls with a glowing
## rail, rust-red shipping containers with glowing signs as cover, reed patches, barrels, lamps,
## cones and crane posts, harbour pylons beyond the walls; the glow is on.
const NEON_DOCKS: Dictionary = {
	"id": Worlds.NEON_DOCKS,
	"seed": 88,
	"colors":
	{
		"ground": Color("3b4a63"),
		"ground_alt": Color("2c394e"),
		"outside": Color("0b1426"),
		"border": Color("a8bccf"),
		"border_band": Color("23405c"),
		"border_top": Color("4ae8ff"),
		"block": Color("c0452c"),
		"block_top": Color("6e2a22"),
		"bush_ground": Color("14504a"),
		"plant": Color("3fe39a"),
		"plant_alt": Color("1f9f86"),
		"accent_1": Color("f08a2a"),
		"accent_2": Color("2fc4b6"),
		"accent_3": Color("ff3fb4"),
		"scenery": Color("55688a"),
		"scenery_alt": Color("2a3550"),
	},
	"glow": {"border_top": 0.7, "accent_3": 1.0, "plant": 0.25},
	"border_shape": "neon",
	"block_shape": "container",
	"plant_shape": "reed",
	"ground_pattern": "stripes",
	"outside": "pylons",
	"props": ["container", "barrel", "lamp", "cone", "crane_post"],
	"decoration":
	{
		"container": "container",
		"barrel": "barrel",
		"crate": "cone",
		"lamp": "lamp",
	},
	"corner_prop": "crane_post",
	"light":
	{
		"sky": [Color("050a1e"), Color("26356e"), Color("0a1020"), Color("1c2a4a")],
		"ambient": Color("7f95d8"),
		"ambient_energy": 0.55,
		"sun": Color("a8c4ff"),
		"sun_energy": 0.6,
		"fog": false,
		"glow": true,
	},
}

## Sky Islands in Medium and Large (Small is the baked scene): the Glimmer palette — violet
## ground, teal and gold accents, crystal-ridge blocks with glowing spikes, glow ferns, giant
## mushrooms and crystal clusters, crystal spires beyond the walls; the glow is on.
const SKY_ISLANDS: Dictionary = {
	"id": Worlds.SKY_ISLANDS,
	"seed": 99,
	"colors":
	{
		"ground": Color("a294dc"),
		"ground_alt": Color("8a78d0"),
		"outside": Color("140f38"),
		"border": Color("7b56dc"),
		"border_band": Color("4aa892"),
		"border_top": Color("5434b0"),
		"block": Color("5f46c0"),
		"block_top": Color("5fe8ff"),
		"bush_ground": Color("2c9c78"),
		"plant": Color("1fcf80"),
		"plant_alt": Color("4ff2a4"),
		"accent_1": Color("ff5cd6"),
		"accent_2": Color("e8c75a"),
		"accent_3": Color("4feaff"),
		"scenery": Color("6446c4"),
		"scenery_alt": Color("3d2a8c"),
	},
	"glow": {"block_top": 0.4, "accent_1": 0.5, "accent_3": 0.6, "plant_alt": 0.3},
	"border_shape": "slab",
	"block_shape": "crystal",
	"plant_shape": "glow_fern",
	"ground_pattern": "checker",
	"outside": "crystals",
	"props": ["crystal", "mushroom"],
	"decoration": {"crystal": "crystal", "mushroom": "mushroom"},
	"corner_prop": "crystal",
	"light":
	{
		"sky": [Color("1b1446"), Color("c77ad6"), Color("140f38"), Color("6a4fb8")],
		"ambient": Color("b8a8ff"),
		"ambient_energy": 0.5,
		"sun": Color("fff0ff"),
		"sun_energy": 0.8,
		"fog": false,
		"glow": true,
	},
}

## Lava Forge (bought): a forge in a volcano — black basalt in plain tiles whose gaps glow like
## cracks of lava, black walls with a glowing orange band, dark iron forge blocks with a hot
## plate and a chimney, ember patches, anvils, lava pools, chimneys and braziers; a warm light.
const LAVA_FORGE: Dictionary = {
	"id": Worlds.LAVA_FORGE,
	"seed": 111,
	"colors":
	{
		"ground": Color("32140f"),
		"ground_alt": Color("ff6a1a"),
		"outside": Color("0a0505"),
		"border": Color("040304"),
		"border_band": Color("ff6a1a"),
		"border_top": Color("3a3036"),
		"block": Color("2c2428"),
		"block_top": Color("e8501a"),
		"bush_ground": Color("3b1a10"),
		"plant": Color("ff9a2a"),
		"plant_alt": Color("ffd23a"),
		"accent_1": Color("ff4a1a"),
		"accent_2": Color("8a8a95"),
		"accent_3": Color("ffb02a"),
		"scenery": Color("1a1216"),
		"scenery_alt": Color("ff6a1a"),
	},
	"glow":
	{
		"ground_alt": 0.9,
		"border_band": 0.7,
		"block_top": 0.5,
		"accent_1": 0.8,
		"accent_3": 1.0,
		"plant": 0.5,
		"plant_alt": 0.7,
	},
	"border_shape": "slab",
	"block_shape": "forge",
	"plant_shape": "ember",
	"ground_pattern": "plain",
	"outside": "cones",
	"props": ["anvil", "lava_pool", "ember", "chimney", "brazier"],
	"decoration":
	{
		"anvil": "anvil",
		"ember": "ember",
		"slag": "lava_pool",
		"pipe": "chimney",
	},
	"corner_prop": "brazier",
	"light":
	{
		"sky": [Color("1a0606"), Color("7a2410"), Color("0e0404"), Color("4a1608")],
		"ambient": Color("ff9a6a"),
		"ambient_energy": 0.55,
		"sun": Color("ffb070"),
		"sun_energy": 0.8,
		"fog": false,
		"glow": true,
	},
}

## Crystal Caves (bought): a cave of deep blue stone — checkered blue floor, magenta walls with an
## ice-blue cap, stone blocks with tall ice-blue and magenta spires, crystal buds, crystal clusters,
## stalagmites and glowing moss; a dark ceiling-like sky with glow.
const CRYSTAL_CAVES: Dictionary = {
	"id": Worlds.CRYSTAL_CAVES,
	"seed": 122,
	"colors":
	{
		"ground": Color("0a1a73"),
		"ground_alt": Color("102a9c"),
		"outside": Color("04061e"),
		"border": Color("cc1a8c"),
		"border_band": Color("6a1a8c"),
		"border_top": Color("7fe8ff"),
		"block": Color("3b4cb8"),
		"block_top": Color("8fe0ff"),
		"bush_ground": Color("14305a"),
		"plant": Color("ff4fd2"),
		"plant_alt": Color("7fe8ff"),
		"accent_1": Color("ff4fd2"),
		"accent_2": Color("b8f0ff"),
		"accent_3": Color("5fd8ff"),
		"scenery": Color("1a2a7a"),
		"scenery_alt": Color("ff4fd2"),
	},
	"glow":
	{
		"border_top": 0.5,
		"block_top": 0.3,
		"plant": 0.5,
		"plant_alt": 0.4,
		"accent_1": 0.6,
		"accent_2": 0.4,
		"accent_3": 0.8,
	},
	"border_shape": "slab",
	"block_shape": "stalagmite",
	"plant_shape": "crystal_bud",
	"ground_pattern": "checker",
	"outside": "crystals",
	"props": ["crystal_cluster", "stalagmite", "glow_moss"],
	"decoration":
	{
		"crystal": "crystal_cluster",
		"stalagmite": "stalagmite",
		"glowmoss": "glow_moss",
	},
	"corner_prop": "crystal_cluster",
	"light":
	{
		"sky": [Color("02041a"), Color("1a1a5a"), Color("01020c"), Color("101050")],
		"ambient": Color("8a9cff"),
		"ambient_energy": 0.5,
		"sun": Color("b0c8ff"),
		"sun_energy": 0.55,
		"fog": false,
		"glow": true,
	},
}

## Mini City (bought): a toy town on a bright day — pavement with a street grid of asphalt, safety
## yellow walls, small brick buildings with lit windows as cover, trees in planters on the bush
## patches, benches, hydrants, signs and street lamps, a skyline beyond the walls.
const MINI_CITY: Dictionary = {
	"id": Worlds.MINI_CITY,
	"seed": 133,
	"colors":
	{
		"ground": Color("c4c8cc"),
		"ground_alt": Color("4a4d55"),
		"outside": Color("6f9e5a"),
		"border": Color("f0dc32"),
		"border_band": Color("2b2b30"),
		"border_top": Color("3a3a42"),
		"block": Color("c9573c"),
		"block_top": Color("5a5a66"),
		"bush_ground": Color("8a6a44"),
		"plant": Color("3fae4a"),
		"plant_alt": Color("7ed957"),
		"accent_1": Color("e84a4a"),
		"accent_2": Color("ffd84a"),
		"accent_3": Color("5ac8fa"),
		"scenery": Color("9aa6b8"),
		"scenery_alt": Color("c8d2e0"),
	},
	"glow": {"accent_2": 0.5, "accent_3": 0.3},
	"border_shape": "slab",
	"block_shape": "building",
	"plant_shape": "tree",
	"ground_pattern": "streets",
	"outside": "towers",
	"props": ["bench", "hydrant", "street_sign", "cone", "street_lamp"],
	"decoration":
	{
		"bin": "bench",
		"hydrant": "hydrant",
		"sign": "street_sign",
		"cone": "cone",
	},
	"corner_prop": "street_lamp",
	"light":
	{
		"sky": [Color("6ab8ff"), Color("d8f0ff"), Color("5a7a5a"), Color("bcd8e8")],
		"ambient": Color("e6f0ff"),
		"ambient_energy": 0.6,
		"sun": Color("fff4d8"),
		"sun_energy": 1.0,
		"fog": false,
		"glow": false,
	},
}

## Kata Jungle (bought, D19): a bamboo training ground — a pale wooden practice floor in planks,
## bamboo-green walls, wooden blocks bound with a rope and crowned with bamboo, grass patches with
## bamboo shoots, stone lanterns, practice posts, cloth banners and bamboo bundles; a bamboo grove
## beyond the walls.
const KATA_JUNGLE: Dictionary = {
	"id": Worlds.KATA_JUNGLE,
	"seed": 144,
	"colors":
	{
		"ground": Color("f6e6a0"),
		"ground_alt": Color("e8cf86"),
		"outside": Color("3f7d34"),
		"border": Color("6cc24a"),
		"border_band": Color("3e8a2a"),
		"border_top": Color("c8924a"),
		"block": Color("a8743c"),
		"block_top": Color("8fd46a"),
		"bush_ground": Color("4f9a3a"),
		"plant": Color("7fe05a"),
		"plant_alt": Color("2fa84a"),
		"accent_1": Color("d83a3a"),
		"accent_2": Color("f2c14a"),
		"accent_3": Color("ffb347"),
		"scenery": Color("5fc94a"),
		"scenery_alt": Color("a8a89c"),
	},
	"glow": {"accent_3": 0.9},
	"border_shape": "slab",
	"block_shape": "bamboo",
	"plant_shape": "bamboo",
	"ground_pattern": "planks",
	"outside": "bamboo",
	"props": ["stone_lantern", "post", "banner", "bamboo"],
	"decoration":
	{
		"lantern": "stone_lantern",
		"post": "post",
		"banner": "banner",
		"bamboo": "bamboo",
	},
	"corner_prop": "banner",
	"light":
	{
		"sky": [Color("8fd8ff"), Color("f0f8d8"), Color("4a8a3a"), Color("a8d890")],
		"ambient": Color("d8f0c8"),
		"ambient_energy": 0.55,
		"sun": Color("fff0c8"),
		"sun_energy": 0.95,
		"fog": false,
		"glow": false,
	},
}

## Candy Factory (bought): a sweet factory — a pink floor with diagonal conveyor stripes, white
## walls with a pink band and a mint cap, mint candy-cane pillars with pink stripes and a gumdrop
## on top, jelly patches on sugar, lollipops, gumdrops, conveyor belts and pipes, giant lollipops
## beyond the walls; a bright light.
const CANDY_FACTORY: Dictionary = {
	"id": Worlds.CANDY_FACTORY,
	"seed": 155,
	"colors":
	{
		"ground": Color("ff8fc0"),
		"ground_alt": Color("ffc4de"),
		"outside": Color("8fe8d0"),
		"border": Color("fffcf8"),
		"border_band": Color("ff6fa8"),
		"border_top": Color("7fe8c8"),
		"block": Color("9ff0d4"),
		"block_top": Color("ff6fa8"),
		"bush_ground": Color("ffe08a"),
		"plant": Color("ff4f6e"),
		"plant_alt": Color("6ae06a"),
		"accent_1": Color("ff4f88"),
		"accent_2": Color("8fe8ff"),
		"accent_3": Color("ffe14a"),
		"scenery": Color("ff7fb0"),
		"scenery_alt": Color("f0e8f4"),
	},
	"glow": {"accent_3": 0.5, "plant": 0.2},
	"border_shape": "slab",
	"block_shape": "candy",
	"plant_shape": "jelly",
	"ground_pattern": "conveyor",
	"outside": "sweets",
	"props": ["lollipop", "gumdrop", "conveyor", "pipe"],
	"decoration":
	{
		"lollipop": "lollipop",
		"gumdrop": "gumdrop",
		"barrel": "conveyor",
		"pipe": "pipe",
	},
	"corner_prop": "lollipop",
	"light":
	{
		"sky": [Color("7fd0ff"), Color("ffe8f4"), Color("f4a8c8"), Color("ffd0e4")],
		"ambient": Color("fff0f8"),
		"ambient_energy": 0.65,
		"sun": Color("fffbe8"),
		"sun_energy": 1.0,
		"fog": false,
		"glow": false,
	},
}

## Robot Workshop (bought): a robot factory floor — teal steel plates in big squares, blue machine
## casing walls with a hazard-yellow band, machine blocks with a hazard stripe, a lit panel and a
## vent, bundles of yellow and red cables on dark grates, gears, crates, cable coils, monitors and
## pipes, storage tanks beyond the walls; a blue-white light.
const ROBOT_WORKSHOP: Dictionary = {
	"id": Worlds.ROBOT_WORKSHOP,
	"seed": 166,
	"colors":
	{
		"ground": Color("4f8a8b"),
		"ground_alt": Color("3f7a7b"),
		"outside": Color("1c2a38"),
		"border": Color("1c88ff"),
		"border_band": Color("f2c200"),
		"border_top": Color("e8f0f8"),
		"block": Color("9aa8b8"),
		"block_top": Color("3b4452"),
		"bush_ground": Color("2a3a44"),
		"plant": Color("ffd21a"),
		"plant_alt": Color("ff4a3a"),
		"accent_1": Color("ff6a2a"),
		"accent_2": Color("f2c200"),
		"accent_3": Color("5fe8ff"),
		"scenery": Color("6a7f90"),
		"scenery_alt": Color("3a4a58"),
	},
	"glow": {"accent_3": 1.0, "plant": 0.2},
	"border_shape": "slab",
	"block_shape": "machine",
	"plant_shape": "cable",
	"ground_pattern": "plates",
	"outside": "tanks",
	"props": ["gear", "crate", "cable_coil", "monitor", "pipe"],
	"decoration":
	{
		"gear": "gear",
		"crate": "crate",
		"cable": "cable_coil",
		"monitor": "monitor",
	},
	"corner_prop": "pipe",
	"light":
	{
		"sky": [Color("a8d4ff"), Color("eef6ff"), Color("405868"), Color("9ab8d0")],
		"ambient": Color("d8ecff"),
		"ambient_energy": 0.6,
		"sun": Color("f4faff"),
		"sun_energy": 1.0,
		"fog": false,
		"glow": true,
	},
}

const STYLES: Dictionary[String, Dictionary] = {
	Worlds.JUNGLE_RUINS: JUNGLE_RUINS,
	Worlds.NEON_DOCKS: NEON_DOCKS,
	Worlds.LAVA_FORGE: LAVA_FORGE,
	Worlds.SKY_ISLANDS: SKY_ISLANDS,
	Worlds.CRYSTAL_CAVES: CRYSTAL_CAVES,
	Worlds.MINI_CITY: MINI_CITY,
	Worlds.KATA_JUNGLE: KATA_JUNGLE,
	Worlds.CANDY_FACTORY: CANDY_FACTORY,
	Worlds.ROBOT_WORKSHOP: ROBOT_WORKSHOP,
	Worlds.PIRATE_COVE: WorldStylesShore.PIRATE_COVE,
	Worlds.MOON_BASE: WorldStylesShore.MOON_BASE,
	Worlds.DESERT_OASIS: WorldStylesShore.DESERT_OASIS,
}


## The ids of the worlds that have a style, in the order of `Worlds.LIST`.
static func ids() -> Array[String]:
	var result: Array[String] = []
	for world_id: String in Worlds.ids():
		if STYLES.has(world_id):
			result.append(world_id)
	return result


## True when the world is drawn by the generic builder (it has a style).
static func has_style(world_id: String) -> bool:
	return STYLES.has(world_id)


## The style of a world (a copy; `{}` when it has none: Canyon and Sky Islands in Small have
## their own scenes).
static func style(world_id: String) -> Dictionary:
	if not STYLES.has(world_id):
		return {}
	return STYLES[world_id].duplicate(true)


## What a style lacks for the builder: a key, a colour role, a light key, a shape, a ground
## pattern or an outside kind that is not known, a prop that is not in the catalogue, a decoration
## kind of the world's recipe with no prop. Empty when the style is complete.
static func missing(world_style: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for key: String in KEYS:
		if not world_style.has(key):
			result.append(key)
	if not result.is_empty():
		return result
	var colors: Dictionary = world_style["colors"]
	for role: String in ROLES:
		if not colors.has(role):
			result.append("colors." + role)
	for role: String in world_style["glow"]:
		if not ROLES.has(role):
			result.append("glow." + role)
	var light: Dictionary = world_style["light"]
	for key: String in LIGHT_KEYS:
		if not light.has(key):
			result.append("light." + key)
	_check_name(result, "border_shape", world_style["border_shape"], BORDER_SHAPES)
	_check_name(result, "block_shape", world_style["block_shape"], BLOCK_SHAPES)
	_check_name(result, "plant_shape", world_style["plant_shape"], PLANT_SHAPES)
	_check_name(result, "ground_pattern", world_style["ground_pattern"], GROUND_PATTERNS)
	_check_name(result, "outside", world_style["outside"], OUTSIDE_KINDS)
	var props: Array = world_style["props"]
	if props.size() > MAX_PROPS:
		result.append("props: more than %d" % MAX_PROPS)
	for kind: String in props:
		_check_name(result, "props", kind, PROP_KINDS)
	if world_style.has("corner_prop") and not props.has(world_style["corner_prop"]):
		result.append("corner_prop: " + String(world_style["corner_prop"]))
	var decoration: Dictionary = world_style["decoration"]
	var kinds: Array = WorldRecipes.recipe(world_style["id"]).get("decoration", [])
	for kind: String in kinds:
		if not decoration.has(kind):
			result.append("decoration." + kind)
		elif not props.has(decoration[kind]):
			result.append("decoration.%s: %s" % [kind, decoration[kind]])
	return result


## The colour role of the ground tile in `column`, `row` of a `columns` × `rows` floor for a
## ground pattern: `checker` (alternate), `stripes` (alternate columns), `plain` (one shade),
## `rings` (square rings round the middle) and `streets` (a street one tile wide every fifth
## column and row, the other shade), `planks` (planks two tiles long, alternating by row),
## `conveyor` (diagonal bands two tiles wide), `plates` (big plates of 3 × 3 tiles in a checker),
## `speckle` (every fifth tile in a scattered order, like dust) and `dunes` (broad diagonal waves
## three tiles wide).
static func tile_role(pattern: String, column: int, row: int, columns: int, rows: int) -> String:
	var alternate: bool = false
	match pattern:
		"checker":
			alternate = (column + row) % 2 == 1
		"stripes":
			alternate = column % 2 == 1
		"streets":
			alternate = column % 5 == 2 or row % 5 == 2
		"planks":
			alternate = (floori(column / 2.0) + row) % 2 == 1
		"conveyor":
			alternate = (column + row) % 4 >= 2
		"plates":
			alternate = (floori(column / 3.0) + floori(row / 3.0)) % 2 == 1
		"speckle":
			alternate = (column * 7 + row * 13) % 5 == 0
		"dunes":
			alternate = floori((column + row / 2.0) / 3.0) % 2 == 1
		"rings":
			var ring: float = maxf(absf(column - (columns - 1) / 2.0), absf(row - (rows - 1) / 2.0))
			alternate = int(ring) % 2 == 1
	return "ground_alt" if alternate else "ground"


static func _check_name(
	result: Array[String], key: String, value: String, known: Array[String]
) -> void:
	if not known.has(value):
		result.append("%s: %s" % [key, value])
