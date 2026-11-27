class_name MatchSettings
extends RefCounted
## The numbers of a match, in one place. Every field starts at its constant; a test (or a later
## options screen) changes the instance in `GameState.match_settings` before the match starts.

const MATCH_SECONDS: float = 120.0
## One more stretch when the time is up with more than one fighter in; 0 switches it off.
const OVERTIME_SECONDS: float = 60.0
const OVERTIME_REMOVES_COVER: bool = true
const MIN_BOTS: int = 1
const MAX_BOTS: int = 8
## The most bots the Settings screen offers (`bot_count` itself still clamps to `MAX_BOTS`).
const MAX_SETTINGS_BOTS: int = 5
const BOT_COUNT: int = 3
const BOT_LEVEL: String = "easy"
const TIME_UP_DRAW: String = "draw"
const TIME_UP_DEFEAT: String = "defeat"
const COUNTDOWN_SECONDS: int = 3
const FIGHTER_HEALTH: int = 3200
const HEAL_DELAY: float = 3.0
const HEAL_PER_SECOND: float = 0.13
const BUSH_SIGHT: float = 2.5
const TROPHIES_PER_WIN: int = 10
const TROPHIES_PER_DEFEAT: int = 0
const CREDITS_PER_WIN: int = 100
const CREDITS_PER_DEFEAT: int = 20
const CREDITS_PER_TIME_UP: int = 20
const MIN_POWER: int = 1
const MAX_POWER: int = 22
const BOT_POWER: int = 5

## Per level: `reaction` seconds before a bot answers a new target, `aim_error` radians of
## the aim, `cooldown` and `speed` factors against the player, `sight` in metres.
const LEVELS: Dictionary[String, Dictionary] = {
	"easy": {"reaction": 0.6, "aim_error": 0.35, "cooldown": 2.4, "speed": 0.75, "sight": 8.0},
	"medium": {"reaction": 0.35, "aim_error": 0.2, "cooldown": 1.6, "speed": 0.9, "sight": 10.0},
	"hard": {"reaction": 0.15, "aim_error": 0.08, "cooldown": 1.15, "speed": 1.0, "sight": 12.0},
}

var match_seconds: float = MATCH_SECONDS
var overtime_seconds: float = OVERTIME_SECONDS:
	set(value):
		overtime_seconds = maxf(value, 0.0)
var overtime_removes_cover: bool = OVERTIME_REMOVES_COVER
var bot_count: int = BOT_COUNT:
	set(value):
		bot_count = clampi(value, MIN_BOTS, MAX_BOTS)
var bot_level: String = BOT_LEVEL
var time_up_result: String = TIME_UP_DRAW
var bots_fight_each_other: bool = true
var countdown_seconds: int = COUNTDOWN_SECONDS
var heal_delay: float = HEAL_DELAY
var heal_per_second: float = HEAL_PER_SECOND
var bush_sight: float = BUSH_SIGHT
var trophies_per_win: int = TROPHIES_PER_WIN:
	set(value):
		trophies_per_win = maxi(value, 0)
var trophies_per_defeat: int = TROPHIES_PER_DEFEAT:
	set(value):
		trophies_per_defeat = mini(value, 0)
var credits_per_win: int = CREDITS_PER_WIN:
	set(value):
		credits_per_win = maxi(value, 0)
var credits_per_defeat: int = CREDITS_PER_DEFEAT:
	set(value):
		credits_per_defeat = maxi(value, 0)
var credits_per_time_up: int = CREDITS_PER_TIME_UP:
	set(value):
		credits_per_time_up = maxi(value, 0)
var bot_power: int = BOT_POWER:
	set(value):
		bot_power = clampi(value, MIN_POWER, MAX_POWER)


## The numbers of a level; an unknown name gives "easy".
static func level(level_name: String) -> Dictionary:
	return LEVELS.get(level_name, LEVELS[BOT_LEVEL])


## The level names in the order the Settings screen shows them: easy, medium, hard.
static func level_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(LEVELS.keys())
	return ids


## The choice as a short text, for example "Hard · 3 bots" or "Easy · 1 bot".
func summary() -> String:
	var noun: String = "bot" if bot_count == 1 else "bots"
	return "%s · %d %s" % [bot_level.capitalize(), bot_count, noun]


## The part of the settings that is saved on the device.
func chosen() -> Dictionary:
	return {"bot_level": bot_level, "bot_count": bot_count}


## Takes a saved choice: only the keys present with a known level or a whole count from
## `MIN_BOTS` to `MAX_SETTINGS_BOTS`; anything else is ignored.
func apply_chosen(saved: Dictionary) -> void:
	var saved_level: Variant = saved.get("bot_level")
	if saved_level is String and LEVELS.has(saved_level):
		bot_level = saved_level
	var saved_count: Variant = saved.get("bot_count")
	if saved_count is int and saved_count >= MIN_BOTS and saved_count <= MAX_SETTINGS_BOTS:
		bot_count = saved_count
