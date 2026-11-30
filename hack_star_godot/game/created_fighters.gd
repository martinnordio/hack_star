class_name CreatedFighters
extends RefCounted
## The rules of the fighters a player designs (spec 15 D12, D14; the Svelte `created.ts`). Pure:
## the created fighters are plain rows `{"id", "name", "look", "skins", "rev"}` in creation order
## (`look` = `{"type", "main", "second", "head", "body", "hands", "legs"}`, the colours `rrggbb`;
## five heads and bodies, three hands and legs since spec 17, part 0 being the older look),
## the hacks are the list of active hack ids. The first created fighter is free and always usable;
## every extra one needs the CREATOR hack (`Hacks.CREATOR`) and, like every change, costs
## `CHANGE_COST` credits (nothing with INFINITY). `try_create` and `try_change` return
## `{"ok", "reason", "cost", "missing", "credits", "id", "created"}`: the new list and credits on
## success, otherwise a reason (`name`, `look`, `limit`, `creator`, `unknown`, `inactive`,
## `credits` with the credits `missing`) and the list as it was.

const MAX_NAME: int = 12
const MAX_CREATED: int = 15
const CHANGE_COST: int = 500
const RARITY: String = "Epic"
## The first created fighter's id; the others are `custom-2` … `custom-15`.
const FIRST_ID: String = "custom"
const ID_PREFIX: String = "custom-"

## `rrggbb`, the eight colours of the Svelte game.
const COLORS: Array[String] = [
	"e8322b", "ff8a1a", "ffd23f", "39d353", "2fb5ff", "3a5bff", "b64dff", "ff5fa8"
]
## The parts of a look (spec 17 D5): part 0 is what every older created fighter has.
const HEADS: Array[int] = [0, 1, 2, 3, 4]
const BODIES: Array[int] = [0, 1, 2, 3, 4]
const HANDS: Array[int] = [0, 1, 2]
const LEGS: Array[int] = [0, 1, 2]

const MODE_CREATE: String = "create"
const MODE_CHANGE: String = "change"

const REASON_NAME: String = "name"
const REASON_LOOK: String = "look"
const REASON_LIMIT: String = "limit"
const REASON_CREATOR: String = "creator"
const REASON_UNKNOWN: String = "unknown"
const REASON_INACTIVE: String = "inactive"
const REASON_CREDITS: String = "credits"

const _SHORT_LENGTH: int = 16
const _LONG_LENGTH: int = 18
const _HEX: String = "0123456789abcdef"
const _DIGITS: String = "0123456789"
## The largest value of each digit of the look code: type, head, body, then hands and legs.
const _SHORT_LIMITS: Array[int] = [4, 2, 2]
const _LONG_LIMITS: Array[int] = [4, 4, 4, 2, 2]


## True for `custom` and `custom-2` … `custom-15`, the ids the server accepts.
static func is_created_id(fighter_id: String) -> bool:
	if fighter_id == FIRST_ID:
		return true
	if not fighter_id.begins_with(ID_PREFIX):
		return false
	var number: String = fighter_id.trim_prefix(ID_PREFIX)
	if number.is_empty() or number.length() > 2 or number.begins_with("0"):
		return false
	for character: String in number:
		if not _DIGITS.contains(character):
			return false
	return int(number) >= 2 and int(number) <= MAX_CREATED


## The id the next created fighter gets (`custom`, then the lowest free `custom-N`), or an empty
## string when all 15 exist.
static func next_id(created: Array[Dictionary]) -> String:
	var used: Array[String] = _ids(created)
	if not used.has(FIRST_ID):
		return FIRST_ID
	for number: int in range(2, MAX_CREATED + 1):
		var candidate: String = "%s%d" % [ID_PREFIX, number]
		if not used.has(candidate):
			return candidate
	return ""


## The look the creator starts with (the Svelte `defaultLook`).
static func default_look(type: String = "spreader") -> Dictionary:
	return {
		"type": type if FighterTypes.IDS.has(type) else "spreader",
		"main": COLORS[4],
		"second": COLORS[2],
		"head": HEADS[0],
		"body": BODIES[0],
		"hands": 0,
		"legs": 0,
	}


## The name without the spaces around it.
static func clean_name(name: String) -> String:
	return name.strip_edges()


## True when the look is one this version can draw: a known type, colours from `COLORS`, a head
## and a body from `HEADS` and `BODIES`, hands and legs from `HANDS` and `LEGS` (a look saved
## before spec 17 has none: they count as 0).
static func valid_look(look: Dictionary) -> bool:
	if not look.get("type") is String or not FighterTypes.IDS.has(look["type"]):
		return false
	for key: String in ["main", "second"]:
		if not look.get(key) is String or not COLORS.has(look[key]):
			return false
	return (
		HEADS.has(_whole(look.get("head")))
		and BODIES.has(_whole(look.get("body")))
		and HANDS.has(_part(look, "hands"))
		and LEGS.has(_part(look, "legs"))
	)


## The look as the skin id that travels to the friends: `L` + type, head and body (+ hands and
## legs) + the two colours, 16 characters, or 18 when hands, legs or a head or body above 2 are
## used. An empty string for a look that cannot be written.
static func look_code(look: Dictionary) -> String:
	var type: int = FighterTypes.IDS.find(look.get("type", ""))
	if type < 0:
		return ""
	var head: int = _whole(look.get("head"))
	var body: int = _whole(look.get("body"))
	var hands: int = _part(look, "hands")
	var legs: int = _part(look, "legs")
	var colours: String = "%s%s" % [look.get("main", ""), look.get("second", "")]
	var code: String
	if hands == 0 and legs == 0 and head <= 2 and body <= 2:
		code = "L%d%d%d%s" % [type, head, body, colours]
	else:
		code = "L%d%d%d%d%d%s" % [type, head, body, hands, legs, colours]
	return code if not parse_look_code(code).is_empty() else ""


## The look inside a 16- or 18-character look code, or an empty dictionary when it is not one
## (the same patterns as the server's `CREATED_LOOK`). The model draws only what `valid_look`
## accepts.
static func parse_look_code(code: String) -> Dictionary:
	if code.length() != _SHORT_LENGTH and code.length() != _LONG_LENGTH:
		return {}
	if not code.begins_with("L"):
		return {}
	var limits: Array[int] = _SHORT_LIMITS if code.length() == _SHORT_LENGTH else _LONG_LIMITS
	var numbers: Array[int] = []
	for index: int in limits.size():
		var digit: String = code[1 + index]
		if not _DIGITS.contains(digit) or int(digit) > limits[index]:
			return {}
		numbers.append(int(digit))
	var colours: String = code.substr(1 + limits.size()).to_lower()
	for character: String in colours:
		if not _HEX.contains(character):
			return {}
	return {
		"type": FighterTypes.IDS[numbers[0]],
		"main": colours.substr(0, 6),
		"second": colours.substr(6),
		"head": numbers[1],
		"body": numbers[2],
		"hands": numbers[3] if numbers.size() > 3 else 0,
		"legs": numbers[4] if numbers.size() > 4 else 0,
	}


## The type id inside a look code, or an empty string when it is not a look code.
static func type_of_look_code(code: String) -> String:
	return parse_look_code(code).get("type", "")


## The created fighters in a saved value (SaveData): only entries that pass the checks — an id of
## the server's pattern used once, a name of 1 to 12 characters, a look `valid_look` accepts, a
## `rev` of 0 or more — in saved order, at most `MAX_CREATED`. The skins are the ones
## `CreatedSkins.read` keeps (none for an older save).
static func read(saved: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not saved is Array:
		return result
	for entry: Variant in saved:
		if result.size() >= MAX_CREATED:
			break
		var checked: Dictionary = _read_entry(entry, result)
		if not checked.is_empty():
			result.append(checked)
	return result


## `stored` (another tab's created fighters) joined into `local` (this tab's) by id; for the same
## id the higher `rev` wins (this tab's on a tie); a fighter only in the store is added while there
## are fewer than `MAX_CREATED`. Neither argument is changed.
static func merge(local: Array, stored: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Variant in local:
		result.append(entry.duplicate(true))
	for entry: Variant in stored:
		var index: int = _ids(result).find(entry["id"])
		if index < 0:
			if result.size() < MAX_CREATED:
				result.append(entry.duplicate(true))
		elif int(entry.get("rev", 0)) > int(result[index].get("rev", 0)):
			result[index] = entry.duplicate(true)
	return result


## The catalogue row of a created fighter (D13): Epic, no idea, its type, the Default skin and its
## own skins (`{"id", "name", "rarity", "look"}` with the full look, spec 17 D8).
static func row(created_entry: Dictionary) -> Dictionary:
	var look: Dictionary = created_entry.get("look", {})
	var skins: Array[Dictionary] = [{"id": Fighters.DEFAULT_SKIN, "name": "Default", "rarity": ""}]
	for skin: Dictionary in created_entry.get("skins", []):
		(
			skins
			. append(
				{
					"id": skin["id"],
					"name": "Skin %s" % str(skin["id"]).trim_prefix(CreatedSkins.ID_PREFIX),
					"rarity": "",
					"look": CreatedSkins.look_of(created_entry, skin["id"]),
				}
			)
		)
	return {
		"id": created_entry.get("id", ""),
		"name": created_entry.get("name", ""),
		"rarity": RARITY,
		"idea": "",
		"type": look.get("type", ""),
		"unlocked": false,
		"created": true,
		"look": look.duplicate(),
		"skins": skins,
	}


## True when one more fighter can be created: none yet, or CREATOR is active, and fewer than 15.
static func can_add(created: Array[Dictionary], hacks: Array[String]) -> bool:
	return created.size() < MAX_CREATED and (created.is_empty() or Hacks.CREATOR in hacks)


## The "Create a fighter" card of the list shows exactly when `can_add` (S32, S33, S37).
static func show_create_card(created: Array[Dictionary], hacks: Array[String]) -> bool:
	return can_add(created, hacks)


## `change` for an existing created id, else `create`; the title, the button and `cost` follow it.
static func mode(created: Array[Dictionary], _hacks: Array[String], fighter_id: String) -> String:
	return MODE_CHANGE if _ids(created).has(fighter_id) else MODE_CREATE


## Whether the fighter can be selected, played and changed: the first created fighter always, an
## extra one only while CREATOR is active (S39, S40).
static func is_usable(fighter_id: String, created: Array[Dictionary], hacks: Array[String]) -> bool:
	var index: int = _ids(created).find(fighter_id)
	return index == 0 or (index > 0 and Hacks.CREATOR in hacks)


## The price in credits: the first creation 0, every change and every extra `CHANGE_COST`, always
## 0 with INFINITY. `fighter_id` is empty when creating.
static func cost(created: Array[Dictionary], fighter_id: String, hacks: Array[String]) -> int:
	if Hacks.INFINITE_CREDITS in hacks:
		return 0
	return 0 if fighter_id.is_empty() and created.is_empty() else CHANGE_COST


## Creates a fighter with this name and look, paying with `credits`.
static func try_create(
	created: Array[Dictionary], name: String, look: Dictionary, credits: int, hacks: Array[String]
) -> Dictionary:
	var checked: String = _check_input(name, look)
	if not checked.is_empty():
		return _refused(checked, created, credits, 0, 0)
	if created.size() >= MAX_CREATED:
		return _refused(REASON_LIMIT, created, credits, 0, 0)
	if not can_add(created, hacks):
		return _refused(REASON_CREATOR, created, credits, 0, 0)
	var price: int = cost(created, "", hacks)
	var missing: int = _missing(credits, price, hacks)
	if missing > 0:
		return _refused(REASON_CREDITS, created, credits, price, missing)
	var fighter_id: String = next_id(created)
	var changed: Array[Dictionary] = created.duplicate(true)
	(
		changed
		. append(
			{
				"id": fighter_id,
				"name": clean_name(name),
				"look": _clean_look(look),
				"skins": [],
				"rev": 0,
			}
		)
	)
	return _paid(changed, fighter_id, price, credits, hacks)


## Changes the name and look of a created fighter; its trophies, power level, skins and the rest
## stay, `rev` goes up by one. An extra fighter can only be changed while CREATOR is active.
static func try_change(
	created: Array[Dictionary],
	fighter_id: String,
	name: String,
	look: Dictionary,
	credits: int,
	hacks: Array[String]
) -> Dictionary:
	var checked: String = _check_input(name, look)
	if not checked.is_empty():
		return _refused(checked, created, credits, 0, 0)
	var index: int = _ids(created).find(fighter_id)
	if index < 0:
		return _refused(REASON_UNKNOWN, created, credits, 0, 0)
	if not is_usable(fighter_id, created, hacks):
		return _refused(REASON_INACTIVE, created, credits, 0, 0)
	var price: int = cost(created, fighter_id, hacks)
	var missing: int = _missing(credits, price, hacks)
	if missing > 0:
		return _refused(REASON_CREDITS, created, credits, price, missing)
	var changed: Array[Dictionary] = created.duplicate(true)
	changed[index]["name"] = clean_name(name)
	changed[index]["look"] = _clean_look(look)
	changed[index]["rev"] = int(changed[index].get("rev", 0)) + 1
	return _paid(changed, fighter_id, price, credits, hacks)


## The ids of the whole list in order (S31): the unlocked catalogue fighters, then the created
## ones in creation order, then the locked catalogue fighters.
static func list_order(
	catalogue_ids: Array[String],
	created: Array[Dictionary],
	unlocked: Array[String],
	hacks: Array[String]
) -> Array[String]:
	var result: Array[String] = []
	for fighter_id: String in catalogue_ids:
		if Hacks.is_fighter_unlocked(fighter_id, unlocked, hacks):
			result.append(fighter_id)
	result.append_array(_ids(created))
	for fighter_id: String in catalogue_ids:
		if not Hacks.is_fighter_unlocked(fighter_id, unlocked, hacks):
			result.append(fighter_id)
	return result


static func _ids(created: Array) -> Array[String]:
	var result: Array[String] = []
	for entry: Dictionary in created:
		result.append(str(entry.get("id", "")))
	return result


## The whole number in a value (a float from JSON counts when it has no fraction), else -1.
static func _whole(value: Variant) -> int:
	if value is int:
		return value
	if value is float and value == floorf(value):
		return int(value)
	return -1


## The part number of a look; a missing hands or legs (an older save) is 0.
static func _part(look: Dictionary, key: String) -> int:
	return _whole(look.get(key, 0))


static func _clean_look(look: Dictionary) -> Dictionary:
	return {
		"type": look["type"],
		"main": look["main"],
		"second": look["second"],
		"head": _whole(look["head"]),
		"body": _whole(look["body"]),
		"hands": _part(look, "hands"),
		"legs": _part(look, "legs"),
	}


## A saved entry as a created fighter, or an empty dictionary when it does not pass.
static func _read_entry(entry: Variant, read_so_far: Array[Dictionary]) -> Dictionary:
	if not entry is Dictionary:
		return {}
	var fighter_id: Variant = entry.get("id")
	var name: Variant = entry.get("name")
	var look: Variant = entry.get("look")
	if not fighter_id is String or not is_created_id(fighter_id):
		return {}
	if _ids(read_so_far).has(fighter_id):
		return {}
	if not name is String or not _check_input(name, look if look is Dictionary else {}).is_empty():
		return {}
	return {
		"id": fighter_id,
		"name": clean_name(name),
		"look": _clean_look(look),
		"skins": CreatedSkins.read(entry.get("skins")),
		"rev": maxi(_whole(entry.get("rev")), 0),
	}


## The reason a name and look are refused, or an empty string.
static func _check_input(name: String, look: Dictionary) -> String:
	var cleaned: String = clean_name(name)
	if cleaned.is_empty() or cleaned.length() > MAX_NAME:
		return REASON_NAME
	return "" if valid_look(look) else REASON_LOOK


static func _missing(credits: int, price: int, hacks: Array[String]) -> int:
	if Hacks.INFINITE_CREDITS in hacks:
		return 0
	return maxi(price - credits, 0)


static func _paid(
	created: Array[Dictionary], fighter_id: String, price: int, credits: int, hacks: Array[String]
) -> Dictionary:
	return {
		"ok": true,
		"reason": "",
		"cost": price,
		"missing": 0,
		"credits": Hacks.spend(credits, price, hacks),
		"id": fighter_id,
		"created": created,
	}


static func _refused(
	reason: String, created: Array[Dictionary], credits: int, price: int, missing: int
) -> Dictionary:
	return {
		"ok": false,
		"reason": reason,
		"cost": price,
		"missing": missing,
		"credits": credits,
		"id": "",
		"created": created,
	}
