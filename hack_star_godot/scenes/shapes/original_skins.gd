class_name OriginalSkins
extends RefCounted
## The colour tables of the 18 skins that the six original fighters got in spec 15 (Blaze, Rocko,
## Turbo, Frosty, Luna and Pixel, three each; ids, names and rarities as the server's
## `MORE_SKINS`, rows in `Fighters.LIST`). They live here and not in `FighterModel.LOOKS` to keep
## that file within gdlint's length; `FighterModel.setup` adds them to the Default and the older
## skins. Each look has the keys of its fighter's older looks plus an `extra` part for
## `SkinExtras` (and its `extra_*` placement and colours); a Legendary skin has a `halo` colour.

const LOOKS: Dictionary = {
	"blaze":
	{
		"frost":
		{
			"main": Color("5ec8ff"),
			"glow": Color("3a9bff"),
			"legs": Color("2a4b8a"),
			"hair": Color("9fe8ff"),
			"tip": Color("ffffff"),
			"skin": Color("ffe0cc"),
			"shoes": Color("ffffff"),
			"extra": "headband",
			"extra_color": Color("ffffff"),
			"extra_trim": Color("7fd6ff"),
			"extra_at": Vector3(0.0, 2.12, 0.0),
		},
		"shadow":
		{
			"main": Color("4a2a7a"),
			"glow": Color("6a1fff"),
			"legs": Color("1c1030"),
			"hair": Color("9d4dff"),
			"tip": Color("e6c8ff"),
			"skin": Color("c9b0d8"),
			"shoes": Color("111111"),
			"extra": "shades",
			"extra_color": Color("111118"),
			"extra_trim": Color("9d4dff"),
			"extra_at": Vector3(0.0, 2.12, 0.0),
		},
		"candy":
		{
			"main": Color("ff8ac8"),
			"legs": Color("7fe0ff"),
			"hair": Color("ff4fa8"),
			"tip": Color("ffe14a"),
			"skin": Color("ffd2a8"),
			"shoes": Color("ffffff"),
			"extra": "flower",
			"extra_color": Color("ffffff"),
			"extra_trim": Color("ffd23f"),
			"extra_at": Vector3(0.0, 2.12, 0.0),
		},
	},
	"rocko":
	{
		"emerald":
		{
			"main": Color("2fbf6a"),
			"glow": Color("00ff88"),
			"dark": Color("1a7a45"),
			"moss": Color("d8ffe0"),
			"eyes": Color("ffee55"),
			"extra": "crown",
			"extra_color": Color("ffd23f"),
			"extra_trim": Color("00ff88"),
			"extra_at": Vector3(0.0, 1.98, 0.0),
			"extra_r": 0.45,
		},
		"magma":
		{
			"main": Color("5a2a1e"),
			"glow": Color("ff4a00"),
			"dark": Color("2a1410"),
			"moss": Color("ff9a1a"),
			"eyes": Color("ffe14a"),
			"extra": "horns",
			"extra_color": Color("ff6a1a"),
			"extra_trim": Color("2a1410"),
			"extra_glow": Color("ff4400"),
			"extra_at": Vector3(0.0, 2.0, 0.0),
			"extra_r": 0.45,
		},
		"snowman":
		{
			"main": Color("f4f8ff"),
			"dark": Color("c8d8e8"),
			"moss": Color("2a2a3a"),
			"eyes": Color("1b1b1b"),
			"extra": "scarf",
			"extra_color": Color("cc2b2b"),
			"extra_trim": Color("ffffff"),
			"extra_at": Vector3(0.0, 0.62, 0.0),
			"extra_r": 0.75,
			"extra_d": 0.42,
		},
	},
	"turbo":
	{
		"golden":
		{
			"main": Color("f2b81c"),
			"glow": Color("ffb000"),
			"legs": Color("5a3a0a"),
			"skin": Color("e9b48a"),
			"shoes": Color("fff0b0"),
			"helmet": Color("fff3a0"),
			"visor": Color("5a3a0a"),
			"stripe": Color("ffffff"),
			"halo": Color("ffcf33"),
			"extra": "wings",
			"extra_color": Color("fff3c4"),
			"extra_trim": Color("ffd23f"),
		},
		"jungle":
		{
			"main": Color("2f9e44"),
			"legs": Color("1f4d2a"),
			"skin": Color("e9b48a"),
			"shoes": Color("5a3a1a"),
			"helmet": Color("8a5a2a"),
			"visor": Color("143a1f"),
			"stripe": Color("ffd23f"),
			"extra": "backpack",
			"extra_color": Color("8a5a2a"),
			"extra_trim": Color("ffd23f"),
		},
		"midnight":
		{
			"main": Color("1a1a6a"),
			"glow": Color("2a2aff"),
			"legs": Color("0d0d3a"),
			"skin": Color("e9b48a"),
			"shoes": Color("7f7fff"),
			"helmet": Color("c0c0ff"),
			"visor": Color("ffd23f"),
			"stripe": Color("9fa8ff"),
			"extra": "cape",
			"extra_color": Color("4a1a8a"),
			"extra_trim": Color("ffd23f"),
		},
	},
	"frosty":
	{
		"lava_yeti":
		{
			"main": Color("ff6a2a"),
			"glow": Color("ff3300"),
			"face": Color("ffb070"),
			"horn": Color("3a1a1a"),
			"nose": Color("1a0f0f"),
			"extra": "horns",
			"extra_color": Color("2a1414"),
			"extra_trim": Color("ff4a00"),
			"extra_glow": Color("ff3300"),
			"extra_at": Vector3(0.0, 2.2, 0.0),
			"extra_r": 0.52,
		},
		"candy_floss":
		{
			"main": Color("ffb3e6"),
			"face": Color("c8f0ff"),
			"horn": Color("ff7fd0"),
			"nose": Color("ff4fa8"),
			"extra": "ribbon",
			"extra_color": Color("7fd6ff"),
			"extra_trim": Color("ffffff"),
			"extra_at": Vector3(0.0, 0.95, 0.0),
			"extra_r": 0.7,
			"extra_d": 0.66,
		},
		"abominable":
		{
			"main": Color("4a5a6e"),
			"glow": Color("6a8cff"),
			"face": Color("1c2430"),
			"horn": Color("8fa0b8"),
			"nose": Color("ff2a2a"),
			"extra": "eye_patch",
			"extra_color": Color("111111"),
			"extra_trim": Color("6a8cff"),
			"extra_at": Vector3(0.0, 2.24, 0.0),
			"extra_r": 0.52,
		},
	},
	"luna":
	{
		"solar":
		{
			"main": Color("ff9a1a"),
			"glow": Color("ff7a00"),
			"fur": Color("e8c070"),
			"inner": Color("ff5a1a"),
			"accent": Color("fff3a0"),
			"metal": Color("ffe9b0"),
			"extra": "halo_ring",
			"extra_color": Color("ffd23f"),
			"extra_trim": Color("ffffff"),
			"extra_glow": Color("ffb000"),
			"extra_at": Vector3(0.0, 2.3, 0.0),
		},
		"neon_cat":
		{
			"main": Color("12e6a8"),
			"glow": Color("00ffaa"),
			"fur": Color("3a3a4e"),
			"inner": Color("ff2bd6"),
			"accent": Color("ff2bd6"),
			"metal": Color("00e5ff"),
			"extra": "shades",
			"extra_color": Color("111118"),
			"extra_trim": Color("ff2bd6"),
			"extra_at": Vector3(0.0, 2.15, 0.0),
		},
		"shadow_cat":
		{
			"main": Color("3c1a4a"),
			"glow": Color("6a1fff"),
			"fur": Color("222228"),
			"inner": Color("e0a0ff"),
			"accent": Color("b84dff"),
			"metal": Color("7a7a90"),
			"extra": "cape",
			"extra_color": Color("1a0f2a"),
			"extra_trim": Color("b84dff"),
		},
	},
	"pixel":
	{
		"retro":
		{
			"main": Color("d9b27c"),
			"trim": Color("8a5a2a"),
			"screen": Color("1a2a1a"),
			"pixels": Color("7dff7d"),
			"extra": "backpack",
			"extra_color": Color("8a5a2a"),
			"extra_trim": Color("ffd23f"),
			"extra_r": 0.3,
			"extra_d": 0.28,
		},
		"gold_bot":
		{
			"main": Color("ffc933"),
			"glow": Color("ffb000"),
			"trim": Color("ff8a1a"),
			"screen": Color("1a0f00"),
			"pixels": Color("ffe14a"),
			"halo": Color("ffcf33"),
			"extra": "crown",
			"extra_color": Color("ffe9a0"),
			"extra_trim": Color("e8322b"),
			"extra_at": Vector3(0.0, 2.03, 0.0),
			"extra_r": 0.55,
		},
		"virus":
		{
			"main": Color("3a8a2a"),
			"glow": Color("22cc00"),
			"trim": Color("6a2aff"),
			"screen": Color("0b0d1a"),
			"pixels": Color("ff2a2a"),
			"extra": "horns",
			"extra_color": Color("6a2aff"),
			"extra_trim": Color("ff2a2a"),
			"extra_at": Vector3(0.0, 2.03, 0.0),
			"extra_r": 0.6,
		},
	},
}


## The looks of an original fighter: its older looks `base` (`FighterModel.LOOKS`) and then the
## new skins; `base` itself is not changed.
static func merged(fighter_id: String, base: Dictionary) -> Dictionary:
	var result: Dictionary = base.duplicate()
	result.merge(LOOKS.get(fighter_id, {}))
	return result
