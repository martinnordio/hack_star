class_name WorldStylesShore
extends RefCounted
## The styles of Pirate Cove, Moon Base and Desert Oasis (spec 18, Step 9, S4, D6): the format and
## the rules are those of `WorldStyles`, which lists these three too (its file stays far from
## gdlint's 1000 lines).

## Pirate Cove (bought): a hidden cove at sunset — wooden planks, a red ship's-hull wall with a gold
## band, hull pieces as cover, reed patches on the sand, barrels, anchors, a treasure chest, palms
## and crate stacks, shallow turquoise water and rocks beyond the walls; a warm sunset light.
const PIRATE_COVE: Dictionary = {
	"id": Worlds.PIRATE_COVE,
	"seed": 177,
	"colors":
	{
		"ground": Color("9a5a2a"),
		"ground_alt": Color("8a4e22"),
		"outside": Color("3fbfc0"),
		"border": Color("a80404"),
		"border_band": Color("f2d27a"),
		"border_top": Color("5a2a14"),
		"block": Color("7a4a2a"),
		"block_top": Color("d8b070"),
		"bush_ground": Color("e6cf94"),
		"plant": Color("7fc84a"),
		"plant_alt": Color("d8d060"),
		"accent_1": Color("2a2a38"),
		"accent_2": Color("f2c030"),
		"accent_3": Color("ff7a3a"),
		"scenery": Color("5a5048"),
		"scenery_alt": Color("7a4a2a"),
	},
	"glow": {"accent_3": 0.9},
	"border_shape": "slab",
	"block_shape": "hull",
	"plant_shape": "reed",
	"ground_pattern": "planks",
	"outside": "boulders",
	"props": ["barrel", "anchor", "chest", "palm", "crate_stack"],
	"decoration":
	{
		"barrel": "barrel",
		"anchor": "anchor",
		"chest": "chest",
		"palm": "palm",
	},
	"corner_prop": "crate_stack",
	"light":
	{
		"sky": [Color("5a3a8a"), Color("ff9a5a"), Color("1a5a7a"), Color("ffb878")],
		"ambient": Color("ffc8a0"),
		"ambient_energy": 0.55,
		"sun": Color("ff9a50"),
		"sun_energy": 0.9,
		"fog": false,
		"glow": false,
	},
}

## Moon Base (bought): a grey-violet regolith floor with speckles, deep blue walls with a white
## band, white habitat modules with a dome as cover, bio sprouts on the garden patches, craters,
## antennas, moon rocks and solar panels, domes beyond the walls; a low light and a dark sky with
## glow.
const MOON_BASE: Dictionary = {
	"id": Worlds.MOON_BASE,
	"seed": 188,
	"colors":
	{
		"ground": Color("9c7888"),
		"ground_alt": Color("8a6a7a"),
		"outside": Color("3a3340"),
		"border": Color("0a10a8"),
		"border_band": Color("e8eef8"),
		"border_top": Color("c8d0e0"),
		"block": Color("e8eef4"),
		"block_top": Color("9aa6b8"),
		"bush_ground": Color("6a5a72"),
		"plant": Color("7fe8a0"),
		"plant_alt": Color("4fc8d8"),
		"accent_1": Color("ff5a3a"),
		"accent_2": Color("2a5fe0"),
		"accent_3": Color("5fe8ff"),
		"scenery": Color("7a6a84"),
		"scenery_alt": Color("5a4a66"),
	},
	"glow": {"accent_1": 0.8, "accent_3": 1.0, "plant": 0.3},
	"border_shape": "slab",
	"block_shape": "module",
	"plant_shape": "sprout",
	"ground_pattern": "speckle",
	"outside": "domes",
	"props": ["crater", "antenna", "crate", "moonrock", "solar_panel", "habitat_module"],
	"decoration":
	{
		"crater": "crater",
		"antenna": "antenna",
		"crate": "crate",
		"moonrock": "moonrock",
	},
	"corner_prop": "antenna",
	"light":
	{
		"sky": [Color("04040e"), Color("10143a"), Color("000000"), Color("1a1a3a")],
		"ambient": Color("9aa0d8"),
		"ambient_energy": 0.4,
		"sun": Color("f4f6ff"),
		"sun_energy": 1.0,
		"fog": false,
		"glow": true,
	},
}

## Desert Oasis (bought): golden dunes in broad bands (Canyon stays the orange one), turquoise
## tiled walls with a pale band, sandstone blocks with a carved band as cover, palms round a
## turquoise pool as the bush patches, cactuses, bones, jars, dunes and pools, sand hills beyond the
## walls; a bright light.
const DESERT_OASIS: Dictionary = {
	"id": Worlds.DESERT_OASIS,
	"seed": 199,
	"colors":
	{
		"ground": Color("f0d03c"),
		"ground_alt": Color("e8c868"),
		"outside": Color("e8d49a"),
		"border": Color("00f0a0"),
		"border_band": Color("f6f0d8"),
		"border_top": Color("c89a50"),
		"block": Color("c8905a"),
		"block_top": Color("e8c080"),
		"bush_ground": Color("2fc8c8"),
		"plant": Color("2faa4a"),
		"plant_alt": Color("7ad04a"),
		"accent_1": Color("c8503a"),
		"accent_2": Color("f2e8c8"),
		"accent_3": Color("30d8e0"),
		"scenery": Color("e8c474"),
		"scenery_alt": Color("c8a050"),
	},
	"glow": {"accent_3": 0.4},
	"border_shape": "slab",
	"block_shape": "sandstone",
	"plant_shape": "palm",
	"ground_pattern": "dunes",
	"outside": "dunes",
	"props": ["palm", "cactus", "bones", "jar", "dune", "pool"],
	"decoration":
	{
		"palm": "palm",
		"cactus": "cactus",
		"bones": "bones",
		"jar": "jar",
	},
	"corner_prop": "cactus",
	"light":
	{
		"sky": [Color("4aa8f0"), Color("bfe8ff"), Color("e8d49a"), Color("f6e8b8")],
		"ambient": Color("fff2d0"),
		"ambient_energy": 0.65,
		"sun": Color("fffae0"),
		"sun_energy": 1.1,
		"fog": false,
		"glow": false,
	},
}
