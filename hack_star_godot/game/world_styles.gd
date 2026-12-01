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
const BLOCK_SHAPES: Array[String] = ["slab", "mossy", "container", "crystal"]
const PLANT_SHAPES: Array[String] = ["fern", "reed", "glow_fern"]
const GROUND_PATTERNS: Array[String] = ["checker", "stripes", "plain", "rings"]
const OUTSIDE_KINDS: Array[String] = ["boulders", "trees", "pylons", "crystals"]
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

const STYLES: Dictionary[String, Dictionary] = {
	Worlds.JUNGLE_RUINS: JUNGLE_RUINS,
	Worlds.NEON_DOCKS: NEON_DOCKS,
	Worlds.SKY_ISLANDS: SKY_ISLANDS,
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
## ground pattern: `checker` (alternate), `stripes` (alternate columns), `plain` (one shade) and
## `rings` (square rings round the middle).
static func tile_role(pattern: String, column: int, row: int, columns: int, rows: int) -> String:
	var alternate: bool = false
	match pattern:
		"checker":
			alternate = (column + row) % 2 == 1
		"stripes":
			alternate = column % 2 == 1
		"rings":
			var ring: float = maxf(absf(column - (columns - 1) / 2.0), absf(row - (rows - 1) / 2.0))
			alternate = int(ring) % 2 == 1
	return "ground_alt" if alternate else "ground"


static func _check_name(
	result: Array[String], key: String, value: String, known: Array[String]
) -> void:
	if not known.has(value):
		result.append("%s: %s" % [key, value])
