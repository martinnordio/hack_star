class_name Fighters
extends RefCounted
## The catalogue: the 6 original fighters of Hack star with their rarity, their skins and who is
## unlocked at the start, then the 4 new fighters Coco, Sparky, Sir Clank and Kira
## (`"shapes": true`, locked at the start, a Default skin and one more; their look is in
## `scenes/shapes/`, spec 13 D5), so the first ten rows are the ten fighters; then the fighters
## drawn by children (`"drawn": true`, one Default skin,
## rarity and numbers copied from the fighter they play like, `"plays_like"`; their look is in
## `scenes/drawn/`, spec 09 D14), then the picture fighters (`"cutout": true`, one Default skin,
## the start numbers of the fighter they play like, their own rarity; shown as the author's
## pictures through `scenes/cutout/`, spec 09 D20, D21). Skins of rarity "" are the Default look.
## The five new fighters of spec 15 (Marina, Drako, …) come last, `"shapes": true` too, with
## their own type; Marina is unlocked at the start. The server's extra skins (`MORE_SKINS`, spec 15
## D25) follow each fighter's older skins; their looks are in `scenes/shapes/`.
## The ten fighters have a `"type"` (`FighterTypes`); the others take the type of the fighter they
## play like.
## The fighters a player designed (`CreatedFighters`, spec 15 D13) are not in `LIST`: the current
## account's are stored with `use_created`, and `get_fighter`, `get_skin` and `has_skin` answer for
## them too. `ids()` is the **catalogue only** (bots, the Shop and the start progress use it);
## `all_ids()` is the catalogue and then the created ones.

const DEFAULT_SKIN: String = "default"
const LIST: Array[Dictionary] = [
	{
		"id": "blaze",
		"name": "Blaze",
		"rarity": "Rare",
		"idea": "Girl with fire powers",
		"type": "spreader",
		"unlocked": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "lava", "name": "Lava", "rarity": "Epic"},
			{"id": "phoenix", "name": "Phoenix", "rarity": "Legendary"},
			{"id": "frost", "name": "Frost", "rarity": "Epic"},
			{"id": "shadow", "name": "Shadow", "rarity": "Super Rare"},
			{"id": "candy", "name": "Candy", "rarity": "Rare"},
		],
	},
	{
		"id": "rocko",
		"name": "Rocko",
		"rarity": "Rare",
		"idea": "Friendly rock golem, a tank",
		"type": "tank",
		"unlocked": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "crystal", "name": "Crystal", "rarity": "Epic"},
			{"id": "emerald", "name": "Emerald", "rarity": "Mythic"},
			{"id": "magma", "name": "Magma", "rarity": "Epic"},
			{"id": "snowman", "name": "Snowman", "rarity": "Rare"},
		],
	},
	{
		"id": "turbo",
		"name": "Turbo",
		"rarity": "Super Rare",
		"idea": "Fast racing kid with a helmet",
		"type": "speedy",
		"unlocked": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "neon", "name": "Neon", "rarity": "Mythic"},
			{"id": "golden", "name": "Golden", "rarity": "Legendary"},
			{"id": "jungle", "name": "Jungle", "rarity": "Rare"},
			{"id": "midnight", "name": "Midnight", "rarity": "Epic"},
		],
	},
	{
		"id": "frosty",
		"name": "Frosty",
		"rarity": "Epic",
		"idea": "Small ice yeti",
		"type": "thrower",
		"unlocked": false,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "snow_king", "name": "Snow King", "rarity": "Legendary"},
			{"id": "lava_yeti", "name": "Lava Yeti", "rarity": "Epic"},
			{"id": "candy_floss", "name": "Candy Floss", "rarity": "Rare"},
			{"id": "abominable", "name": "Abominable", "rarity": "Mythic"},
		],
	},
	{
		"id": "luna",
		"name": "Luna",
		"rarity": "Mythic",
		"idea": "Space cat with a ray gun",
		"type": "sharpshooter",
		"unlocked": false,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "galaxy", "name": "Galaxy", "rarity": "Mythic"},
			{"id": "supernova", "name": "Supernova", "rarity": "Legendary"},
			{"id": "solar", "name": "Solar", "rarity": "Epic"},
			{"id": "neon_cat", "name": "Neon Cat", "rarity": "Super Rare"},
			{"id": "shadow_cat", "name": "Shadow Cat", "rarity": "Mythic"},
		],
	},
	{
		"id": "pixel",
		"name": "Pixel",
		"rarity": "Legendary",
		"idea": "Hacker robot, the face of Hack star",
		"type": "spreader",
		"unlocked": false,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "glitch", "name": "Glitch", "rarity": "Legendary"},
			{"id": "retro", "name": "Retro", "rarity": "Rare"},
			{"id": "gold_bot", "name": "Gold Bot", "rarity": "Legendary"},
			{"id": "virus", "name": "Virus", "rarity": "Epic"},
		],
	},
	{
		"id": "coco",
		"name": "Coco",
		"rarity": "Rare",
		"idea": "Cheeky monkey who throws coconuts",
		"type": "thrower",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "pirate", "name": "Pirate", "rarity": "Epic"},
			{"id": "astro", "name": "Astro", "rarity": "Epic"},
			{"id": "king", "name": "King", "rarity": "Legendary"},
			{"id": "banana", "name": "Banana", "rarity": "Rare"},
		],
	},
	{
		"id": "sparky",
		"name": "Sparky",
		"rarity": "Super Rare",
		"idea": "Robot dog full of electricity",
		"type": "speedy",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "gold", "name": "Gold", "rarity": "Mythic"},
			{"id": "ice_dog", "name": "Ice Dog", "rarity": "Epic"},
			{"id": "hot_dog", "name": "Hot Dog", "rarity": "Rare"},
			{"id": "cyber", "name": "Cyber", "rarity": "Mythic"},
		],
	},
	{
		"id": "clank",
		"name": "Sir Clank",
		"rarity": "Epic",
		"idea": "Little knight in big armour",
		"type": "tank",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "dragon", "name": "Dragon Knight", "rarity": "Legendary"},
			{"id": "paladin", "name": "Paladin", "rarity": "Epic"},
			{"id": "dark_knight", "name": "Dark Knight", "rarity": "Mythic"},
			{"id": "royal", "name": "Royal", "rarity": "Legendary"},
		],
	},
	{
		"id": "kira",
		"name": "Kira",
		"rarity": "Legendary",
		"idea": "Ninja archer who never misses",
		"type": "sharpshooter",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "sakura", "name": "Sakura", "rarity": "Legendary"},
			{"id": "storm", "name": "Storm", "rarity": "Epic"},
			{"id": "samurai", "name": "Samurai", "rarity": "Mythic"},
			{"id": "ghost", "name": "Ghost", "rarity": "Rare"},
		],
	},
	{
		"id": "beatbolt",
		"name": "Beatbolt",
		"rarity": "Mythic",
		"idea": "Mattia's drawing: kid with big headphones and an arm cannon",
		"unlocked": true,
		"drawn": true,
		"plays_like": "luna",
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
		],
	},
	{
		"id": "flarekid",
		"name": "Flarekid",
		"rarity": "Legendary",
		"idea": "The hero upgrade of Blaze: a kid whose hood is a flame",
		"unlocked": true,
		"cutout": true,
		"plays_like": "blaze",
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
		],
	},
	{
		"id": "echo",
		"name": "Echo",
		"rarity": "Mythic",
		"idea": "Mattia's drawing: a sound-powered hero with a sound blaster",
		"unlocked": true,
		"cutout": true,
		"plays_like": "luna",
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
		],
	},
	{
		"id": "magmax",
		"name": "MagMax",
		"rarity": "Epic",
		"idea": "The author's hero: a masked brawler with flame hair and lava-rock fists",
		"unlocked": true,
		"cutout": true,
		"plays_like": "rocko",
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
		],
	},
	{
		"id": "beatbolt2",
		"name": "Beatbolt2",
		"rarity": "Mythic",
		"idea": "A 3D Echo built from shapes, after Mattia's drawing and Echo's pictures",
		"unlocked": true,
		"drawn": true,
		"plays_like": "luna",
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
		],
	},
	{
		"id": "marina",
		"name": "Marina",
		"rarity": "Rare",
		"idea": "Surfer girl who rides her own wave and splashes water",
		"type": "speedy",
		"unlocked": true,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "lava_surf", "name": "Lava Surf", "rarity": "Epic"},
			{"id": "tropical", "name": "Tropical", "rarity": "Rare"},
			{"id": "mermaid", "name": "Mermaid", "rarity": "Legendary"},
		],
	},
	{
		"id": "drako",
		"name": "Drako",
		"rarity": "Epic",
		"idea": "Baby dragon with shiny scales who breathes fire waves",
		"type": "spreader",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "ice_dragon", "name": "Ice Dragon", "rarity": "Epic"},
			{"id": "gold_dragon", "name": "Gold Dragon", "rarity": "Legendary"},
			{"id": "shadow_dragon", "name": "Shadow Dragon", "rarity": "Mythic"},
		],
	},
	{
		"id": "spectra",
		"name": "Spectra",
		"rarity": "Epic",
		"idea": "Ghost magician who throws glowing cards",
		"type": "thrower",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "pumpkin", "name": "Pumpkin", "rarity": "Epic"},
			{"id": "snow_ghost", "name": "Snow Ghost", "rarity": "Rare"},
			{"id": "rainbow", "name": "Rainbow", "rarity": "Legendary"},
		],
	},
	{
		"id": "mecha",
		"name": "Mecha Max",
		"rarity": "Mythic",
		"idea": "Kid piloting a giant robot suit",
		"type": "tank",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "red_mech", "name": "Red Mech", "rarity": "Rare"},
			{"id": "camo", "name": "Camo", "rarity": "Epic"},
			{"id": "golden_mech", "name": "Golden Mech", "rarity": "Legendary"},
		],
	},
	{
		"id": "zeus",
		"name": "Zeus Jr.",
		"rarity": "Legendary",
		"idea": "Little thunder god who shoots lightning bolts",
		"type": "sharpshooter",
		"unlocked": false,
		"shapes": true,
		"skins":
		[
			{"id": "default", "name": "Default", "rarity": ""},
			{"id": "poseidon", "name": "Poseidon", "rarity": "Epic"},
			{"id": "hades", "name": "Hades", "rarity": "Mythic"},
			{"id": "sun_god", "name": "Sun God", "rarity": "Legendary"},
		],
	},
]

# The catalogue rows (`CreatedFighters.row`) of the current account's created fighters.
static var _created: Array[Dictionary] = []


## Stores the current account's created fighters (`CreatedFighters` entries, in creation order);
## `GameState` calls it whenever the list changes.
static func use_created(rows: Array[Dictionary]) -> void:
	var result: Array[Dictionary] = []
	for entry: Dictionary in rows:
		result.append(CreatedFighters.row(entry))
	_created = result


## True when the id is one of the stored created fighters.
static func is_created(fighter_id: String) -> bool:
	for fighter: Dictionary in _created:
		if fighter["id"] == fighter_id:
			return true
	return false


## The ids of the catalogue fighters, in catalogue order (no created fighters, see `all_ids`).
static func ids() -> Array[String]:
	var result: Array[String] = []
	for fighter: Dictionary in LIST:
		result.append(fighter["id"])
	return result


## The ids of the catalogue fighters, then the created fighters in creation order.
static func all_ids() -> Array[String]:
	var result: Array[String] = ids()
	for fighter: Dictionary in _created:
		result.append(fighter["id"])
	return result


## The fighter with this id (a created fighter too), or an empty dictionary for an unknown id.
static func get_fighter(fighter_id: String) -> Dictionary:
	for fighter: Dictionary in LIST:
		if fighter["id"] == fighter_id:
			return fighter
	for fighter: Dictionary in _created:
		if fighter["id"] == fighter_id:
			return fighter
	return {}


## The skin of a fighter, or an empty dictionary when the fighter or the skin is unknown.
static func get_skin(fighter_id: String, skin_id: String) -> Dictionary:
	var skins: Array = get_fighter(fighter_id).get("skins", [])
	for skin: Dictionary in skins:
		if skin["id"] == skin_id:
			return skin
	return {}


static func has_skin(fighter_id: String, skin_id: String) -> bool:
	return not get_skin(fighter_id, skin_id).is_empty()


## The key of a skin in the list of owned skins: "<fighter_id>:<skin_id>" (the ids have no colon).
static func skin_key(fighter_id: String, skin_id: String) -> String:
	return "%s:%s" % [fighter_id, skin_id]


## The ids of the fighters that are unlocked at the start of the game.
static func start_unlocked() -> Array[String]:
	var result: Array[String] = []
	for fighter: Dictionary in LIST:
		if fighter["unlocked"]:
			result.append(fighter["id"])
	return result
