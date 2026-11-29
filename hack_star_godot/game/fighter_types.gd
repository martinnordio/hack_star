class_name FighterTypes
extends RefCounted
## The five fighter types and their numbers (spec 13, D6, D11): Tank, Sharpshooter, Speedy,
## Thrower and Spreader. A type has factors on the power level's health and damage, on the
## walking speed and on the time between attacks, a normal attack (range in metres, shot speed in
## metres a second, size factor, shots in a fan, their spread in radians, the share of the damage
## one shot does, lobbed over walls, blast radius) and a Super (its kind, name and the distance
## within which bots use it). A fighter without a type is **Basic** (type id ""): every factor 1
## and the old plain shot. Pure, so a test can call it without a scene; the numbers are the knobs
## of the fairness test.

const BASIC_ID: String = ""
const IDS: Array[String] = ["tank", "sharpshooter", "speedy", "thrower", "spreader"]

const BASIC: Dictionary = {
	"id": BASIC_ID,
	"name": "Basic",
	"about": "A plain shot, no special skill",
	"health": 1.0,
	"damage": 1.0,
	"speed": 1.0,
	"reload": 1.0,
	"attack":
	{
		"range": 9.0,
		"shot_speed": 16.0,
		"size": 1.0,
		"count": 1,
		"spread": 0.0,
		"share": 1.0,
		"lob": false,
		"blast": 0.0,
	},
	"super": "blast",
	"super_name": "Blast",
	"super_reach": 9.0,
}

const TYPES: Dictionary = {
	"tank":
	{
		"id": "tank",
		"name": "Tank",
		"about": "Short range, a lot of health",
		"health": 1.45,
		"damage": 1.25,
		"speed": 0.95,
		"reload": 1.05,
		"attack":
		{
			"range": 5.5,
			"shot_speed": 15.0,
			"size": 1.4,
			"count": 1,
			"spread": 0.0,
			"share": 1.0,
			"lob": false,
			"blast": 0.0,
		},
		"super": "shockwave",
		"super_name": "Shockwave",
		"super_reach": 4.5,
	},
	"sharpshooter":
	{
		"id": "sharpshooter",
		"name": "Sharpshooter",
		"about": "Long range, but less health",
		"health": 0.65,
		"damage": 0.95,
		"speed": 1.0,
		"reload": 1.6,
		"attack":
		{
			"range": 11.5,
			"shot_speed": 22.0,
			"size": 0.8,
			"count": 1,
			"spread": 0.0,
			"share": 1.0,
			"lob": false,
			"blast": 0.0,
		},
		"super": "beam",
		"super_name": "Beam",
		"super_reach": 12.0,
	},
	"speedy":
	{
		"id": "speedy",
		"name": "Speedy",
		"about": "Fast on its feet, quick to attack",
		"health": 0.9,
		"damage": 0.8,
		"speed": 1.25,
		"reload": 0.8,
		"attack":
		{
			"range": 8.0,
			"shot_speed": 18.0,
			"size": 0.9,
			"count": 1,
			"spread": 0.0,
			"share": 1.0,
			"lob": false,
			"blast": 0.0,
		},
		"super": "dash",
		"super_name": "Dash",
		"super_reach": 6.0,
	},
	"thrower":
	{
		"id": "thrower",
		"name": "Thrower",
		"about": "Shots fly over walls and explode",
		"health": 0.75,
		"damage": 1.1,
		"speed": 0.95,
		"reload": 1.4,
		"attack":
		{
			"range": 9.0,
			"shot_speed": 11.0,
			"size": 1.2,
			"count": 1,
			"spread": 0.0,
			"share": 1.0,
			"lob": true,
			"blast": 1.4,
		},
		"super": "bomb",
		"super_name": "Bomb",
		"super_reach": 9.0,
	},
	"spreader":
	{
		"id": "spreader",
		"name": "Spreader",
		"about": "Several shots in a fan",
		"health": 1.0,
		"damage": 1.0,
		"speed": 1.0,
		"reload": 1.3,
		"attack":
		{
			"range": 7.5,
			"shot_speed": 16.0,
			"size": 1.0,
			"count": 3,
			"spread": 0.2,
			"share": 0.46,
			"lob": false,
			"blast": 0.0,
		},
		"super": "blast",
		"super_name": "Blast",
		"super_reach": 8.0,
	},
}

## The numbers of each Super kind; `hyper_*` ones count while the fighter is hypercharged.
## `damage` is a factor on the fighter's damage. The blast takes its numbers from `MatchSettings`.
const SUPERS: Dictionary = {
	"blast": {},
	"shockwave":
	{
		"count": 16,
		"hyper_count": 24,
		"range": 5.5,
		"hyper_range": 7.0,
		"speed": 14.0,
		"damage": 1.8,
	},
	"beam":
	{
		"range": 15.0,
		"speed": 30.0,
		"size": 0.6,
		"hyper_size": 0.9,
		"damage": 2.2,
	},
	"bomb":
	{
		"range": 10.0,
		"speed": 12.0,
		"blast": 3.0,
		"hyper_blast": 4.0,
		"damage": 2.2,
	},
	"dash":
	{
		"speed": 20.0,
		"seconds": 0.3,
		"hyper_seconds": 0.45,
		"damage": 2.2,
	},
}


## The type id of a fighter: the `"type"` of its catalogue row, else the type of the fighter it
## plays like, else `BASIC_ID` (also for an unknown fighter).
static func of_fighter(fighter_id: String) -> String:
	var fighter: Dictionary = Fighters.get_fighter(fighter_id)
	if fighter.has("type"):
		return fighter["type"]
	var model: String = fighter.get("plays_like", "")
	if model != "" and model != fighter_id:
		return of_fighter(model)
	return BASIC_ID


## The numbers of a type; those of Basic for "" or an unknown id.
static func numbers(type_id: String) -> Dictionary:
	return TYPES.get(type_id, BASIC)


## The shown name of a type ("Tank"); "Basic" for no type.
static func name_of(type_id: String) -> String:
	return numbers(type_id)["name"]


## One line of what a type does, for the fighter screen.
static func about(type_id: String) -> String:
	return numbers(type_id)["about"]
