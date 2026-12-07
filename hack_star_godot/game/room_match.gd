class_name RoomMatch
extends RefCounted
## Starting a match in a room (spec 14, D6): how many fighters, the host's `start` message and
## the checks a friend's device makes before it believes one. Pure rules, no scene.

const MIN_FIGHTERS: int = 2
const MAX_FIGHTERS: int = 9
const MAX_SLOT: int = 2


## The number of fighters of a room match: the bots the Settings ask for plus the host, but never
## fewer than one bot more than the people (S3).
static func fighter_count(bot_count: int, people: int) -> int:
	return maxi(bot_count + 1, people + 1)


## The line the lobby shows, for example "4 fighters: you, 2 friends and 1 bot".
static func lineup_text(bot_count: int, people: int) -> String:
	var count: int = fighter_count(bot_count, people)
	var bots: int = count - people
	var friends: int = people - 1
	var who: String = Strings.t("lobby.lineup.you")
	if friends > 0:
		who = Strings.t(
			"lobby.lineup.withFriends",
			{"you": who, "friends": Strings.count("lobby.friends", friends)}
		)
	return Strings.t(
		"lobby.lineup", {"count": count, "who": who, "bots": Strings.count("common.bots", bots)}
	)


## The host's `start` message. `members` are the people (`RoomProtocol.member_from_wire` with a
## `slot`), in any order; they are sorted by slot. The bots' fighters are a shuffle of
## `fighter_ids` without the people's, repeated when short; they have the host's `bot_power`, the
## Default skin and no Hypercharge. `rng` decides the shuffle. `world` and `size` are the host's
## choice (spec 18, D15): every device plays them.
static func plan_start(
	settings: MatchSettings,
	members: Array[Dictionary],
	world: String,
	size: String,
	fighter_ids: Array[String],
	rng: RandomNumberGenerator
) -> Dictionary:
	var people: Array[Dictionary] = members.duplicate()
	people.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["slot"] < b["slot"])
	var fighters: Array[Dictionary] = []
	var taken: Array[String] = []
	for member: Dictionary in people:
		taken.append(member["fighter"])
		var entry: Dictionary = {
			"fighter": member["fighter"],
			"skin": member["skin"],
			"power": member["power"],
			"hyper": member["hyper"],
			"slot": member["slot"],
		}
		if member.has("name"):
			entry["name"] = member["name"]
		fighters.append(entry)
	var pool: Array[String] = fighter_ids.duplicate()
	for fighter_id: String in taken:
		pool.erase(fighter_id)
	if pool.is_empty():
		pool = fighter_ids.duplicate()
	for i: int in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var kept: String = pool[i]
		pool[i] = pool[j]
		pool[j] = kept
	var bots: int = fighter_count(settings.bot_count, people.size()) - people.size()
	for i: int in bots:
		(
			fighters
			. append(
				{
					"fighter": pool[i % pool.size()],
					"skin": Fighters.DEFAULT_SKIN,
					"power": settings.bot_power,
					"hyper": false,
				}
			)
		)
	return (
		RoomProtocol
		. start(
			{
				"world": world,
				"size": size,
				"settings":
				{
					"match_seconds": settings.match_seconds,
					"overtime_seconds": settings.overtime_seconds,
					"overtime_removes_cover": settings.overtime_removes_cover,
					"countdown_seconds": settings.countdown_seconds,
					"time_up_result": settings.time_up_result,
					"bot_level": settings.bot_level,
					"supers_per_hypercharge": settings.supers_per_hypercharge,
				},
				"fighters": fighters,
			}
		)
	)


## How many people (fighters with a slot) the start message has.
static func humans_of(start: Dictionary) -> int:
	var people: int = 0
	for entry: Variant in _fighters_of(start):
		if entry is Dictionary and entry.has("slot"):
			people += 1
	return people


## The fighter index of the person in this slot, or -1 when nobody has it.
static func index_of_slot(start: Dictionary, slot: int) -> int:
	var fighters: Array = _fighters_of(start)
	for index: int in fighters.size():
		var entry: Variant = fighters[index]
		if (
			entry is Dictionary
			and entry.has("slot")
			and RoomProtocol.whole(entry["slot"], -1) == slot
		):
			return index
	return -1


## True when a friend can believe this start message: the version, a known world and size, 2 to 9
## known fighters, the people (at most 3, distinct slots from the host's 0 up) first and at least
## one bot after them. Version 1 is Canyon Small only (the size absent or `small`); version 2 has
## a known world and a known size (spec 18, D15).
static func is_valid(start: Dictionary) -> bool:
	if not _is_known_place(start):
		return false
	if not start.get("settings") is Dictionary or not start.get("fighters") is Array:
		return false
	var fighters: Array = start["fighters"]
	if fighters.size() < MIN_FIGHTERS or fighters.size() > MAX_FIGHTERS:
		return false
	var people: int = 0
	var last_slot: int = -1
	for index: int in fighters.size():
		var entry: Variant = fighters[index]
		if not entry is Dictionary or not _known_fighter(entry):
			return false
		if not entry.has("slot"):
			continue
		var slot: int = RoomProtocol.whole(entry["slot"], -1)
		# The people come first, with growing slots from the host's 0 up.
		if index != people or slot <= last_slot or slot > MAX_SLOT or (index == 0 and slot != 0):
			return false
		last_slot = slot
		people += 1
	return people >= 1 and people < fighters.size()


## A new `MatchSettings` for a friend's match, from the host's numbers; the player's own
## `GameState.match_settings` is never touched. The bots are the fighters after the people.
static func settings_from(start: Dictionary) -> MatchSettings:
	var settings: MatchSettings = MatchSettings.new()
	var sent: Dictionary = start.get("settings", {}) if start.get("settings") is Dictionary else {}
	settings.match_seconds = _number(sent, "match_seconds", settings.match_seconds)
	settings.overtime_seconds = _number(sent, "overtime_seconds", settings.overtime_seconds)
	if sent.get("overtime_removes_cover") is bool:
		settings.overtime_removes_cover = sent["overtime_removes_cover"]
	settings.countdown_seconds = RoomProtocol.whole(
		sent.get("countdown_seconds"), settings.countdown_seconds
	)
	if sent.get("time_up_result") in [MatchSettings.TIME_UP_DRAW, MatchSettings.TIME_UP_DEFEAT]:
		settings.time_up_result = sent["time_up_result"]
	if sent.get("bot_level") is String and MatchSettings.LEVELS.has(sent["bot_level"]):
		settings.bot_level = sent["bot_level"]
	settings.supers_per_hypercharge = RoomProtocol.whole(
		sent.get("supers_per_hypercharge"), settings.supers_per_hypercharge
	)
	var fighters: Array = _fighters_of(start)
	settings.bot_count = fighters.size() - humans_of(start)
	for entry: Variant in fighters:
		if entry is Dictionary and not entry.has("slot"):
			settings.bot_power = RoomProtocol.whole(entry.get("power"), settings.bot_power)
			break
	return settings


## The world and size of a start message (the size is Small when it has none), or `Canyon` and
## `Small` for one that is not valid.
static func place_of(start: Dictionary) -> Dictionary:
	if is_valid(start):
		return {"world": start["world"], "size": str(start.get("size", WorldSizes.SMALL))}
	return {"world": Worlds.CANYON, "size": WorldSizes.SMALL}


static func _is_known_place(start: Dictionary) -> bool:
	if not start.get("world") is String:
		return false
	var world: String = start["world"]
	match RoomProtocol.whole(start.get("v"), -1):
		RoomProtocol.VERSION:
			var size: Variant = start.get("size", WorldSizes.SMALL)
			return world == Worlds.CANYON and size is String and size == WorldSizes.SMALL
		RoomProtocol.WORLDS_VERSION:
			var size: Variant = start.get("size")
			return size is String and Worlds.is_built(world, size)
	return false


static func _fighters_of(start: Dictionary) -> Array:
	var fighters: Variant = start.get("fighters")
	return fighters if fighters is Array else []


static func _known_fighter(entry: Dictionary) -> bool:
	var fighter: Variant = entry.get("fighter")
	var skin: Variant = entry.get("skin")
	if not fighter is String or not skin is String:
		return false
	if CreatedFighters.is_created_id(fighter):
		return (
			not CreatedFighters.type_of_look_code(skin).is_empty()
			and not RoomProtocol.member_name(entry.get("name")).is_empty()
			and (entry.get("power") is int or entry.get("power") is float)
		)
	if not Fighters.has_skin(fighter, skin):
		return false
	return entry.get("power") is int or entry.get("power") is float


static func _number(source: Dictionary, key: String, fallback: float) -> float:
	var value: Variant = source.get(key)
	if (value is int or value is float) and is_finite(value):
		return float(value)
	return fallback
