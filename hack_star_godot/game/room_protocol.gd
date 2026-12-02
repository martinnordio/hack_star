class_name RoomProtocol
extends RefCounted
## The messages of a room, as the server (`server/src/hack_star_server/rooms.py`) understands
## them (spec 14, D2, D4, D5): builders for what a device sends, `parse` for what it receives,
## the fighter on the wire and the texts of the errors. Pure rules, no scene and no network.

const CODE_LENGTH: int = 4
## No I or O: easy to read and type (the same letters as the server).
const LETTERS: String = "ABCDEFGHJKLMNPQRSTUVWXYZ"
const MAX_FRIENDS: int = 2
const MAX_MEMBERS: int = 3
const MAX_MESSAGE: int = 65536
## The version of the host's `start` and `state` messages (D5).
const VERSION: int = 1
## The version of a `start` message for any world but Canyon Small (spec 18, D15): a previous
## version checks `v == 1`, so it refuses such a room with the version text.
const WORLDS_VERSION: int = 2
const MIN_POWER: int = 1
const MAX_POWER: int = 22
const MAX_FIGHTER_LENGTH: int = 20
## The fighter ids the server accepts (its `Member` check).
const SERVER_FIGHTERS: Array[String] = [
	"blaze",
	"rocko",
	"turbo",
	"frosty",
	"luna",
	"pixel",
	"coco",
	"sparky",
	"clank",
	"kira",
	"marina",
	"drako",
	"spectra",
	"mecha",
	"zeus",
]
## The fighter sent for one the server does not know; the real one travels in `skin`.
const STAND_IN: String = "blaze"
## Every reason the server can send, and the two the client adds.
const REASONS: Array[String] = [
	"no-room",
	"full",
	"started",
	"bad-member",
	"too-many-rooms",
	"too-big",
	"bad-message",
	"not-in-room",
	"disconnected",
	"closed",
	"version",
]
const _SEPARATOR: String = ":"


## The first message of the host: a new room.
static func create(member: Dictionary) -> Dictionary:
	return {"type": "create", "member": _wire_member(member)}


## The first message of a friend: join the room with this code (any case).
static func join(code: String, member: Dictionary) -> Dictionary:
	return {"type": "join", "code": code, "member": _wire_member(member)}


## The host's start message: `info` (`RoomMatch.plan_start`) with its type and its version
## (`start_version` of its `world` and `size`).
static func start(info: Dictionary) -> Dictionary:
	var message: Dictionary = info.duplicate()
	message["type"] = "start"
	message["v"] = start_version(
		str(info.get("world", Worlds.CANYON)), str(info.get("size", WorldSizes.SMALL))
	)
	return message


## The version of a `start` message for this world and size: 1 for Canyon Small, which a previous
## version understands, else `WORLDS_VERSION`.
static func start_version(world: String, size: String) -> int:
	if world == Worlds.CANYON and size == WorldSizes.SMALL:
		return VERSION
	return WORLDS_VERSION


## The host's message to go back to the lobby after a match.
static func lobby() -> Dictionary:
	return {"type": "lobby"}


## A friend's position, sent every 0.05 s while the fight is on (D8).
static func input_move(x: float, z: float, facing: float) -> Dictionary:
	return {
		"type": "input",
		"x": snappedf(x, 0.01),
		"z": snappedf(z, 0.01),
		"facing": snappedf(facing, 0.01)
	}


## A friend's fire press, as a direction on the ground.
static func input_fire(aim: Vector2) -> Dictionary:
	return {"type": "input", "fire": [snappedf(aim.x, 0.001), snappedf(aim.y, 0.001)]}


## A friend's Super press, as a direction on the ground.
static func input_super(aim: Vector2) -> Dictionary:
	return {"type": "input", "super": [snappedf(aim.x, 0.001), snappedf(aim.y, 0.001)]}


## A friend leaves the match.
static func input_quit() -> Dictionary:
	return {"type": "input", "quit": true}


## What a received text says: a dictionary with a text `type`, or an empty dictionary for broken
## JSON, a list, a number, no type or a text over `MAX_MESSAGE`.
static func parse(text: String) -> Dictionary:
	if text.length() > MAX_MESSAGE:
		return {}
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return {}
	var data: Variant = json.data
	if not data is Dictionary:
		return {}
	var message: Dictionary = data
	if not message.get("type") is String:
		return {}
	return message


## A JSON number as a whole number: numbers arrive as floats; anything else (a text, a
## boolean, infinity) gives `fallback`.
static func whole(value: Variant, fallback: int = 0) -> int:
	if value is int:
		return value
	if value is float and is_finite(value):
		return roundi(value)
	return fallback


## The member the server gets for a player: the fighter, skin, power (1 to 22) and Hypercharge
## hack (D4). A fighter the server does not know travels as `STAND_IN` with `"<fighter>:<skin>"`
## as its skin; an unknown fighter or skin becomes Blaze or the Default skin. A created fighter
## (D16) travels as its own id with its look code as the skin and its `name`.
static func member_for(fighter_id: String, skin_id: String, power: int, hyper: bool) -> Dictionary:
	if CreatedFighters.is_created_id(fighter_id):
		return _created_member(fighter_id, skin_id, power, hyper)
	var fighter: String = fighter_id
	if Fighters.get_fighter(fighter).is_empty():
		fighter = STAND_IN
	var skin: String = skin_id
	if not Fighters.has_skin(fighter, skin):
		skin = Fighters.DEFAULT_SKIN
	var on_wire_fighter: String = fighter
	var on_wire_skin: String = skin
	if fighter not in SERVER_FIGHTERS:
		on_wire_fighter = STAND_IN
		on_wire_skin = Fighters.skin_key(fighter, skin)
	return {
		"fighter": on_wire_fighter,
		"skin": on_wire_skin,
		"power": clampi(power, MIN_POWER, MAX_POWER),
		"hyper": hyper,
	}


## A seat of a `room` message (or a member) back to the real fighter: `fighter`, `skin`, `power`
## and `hyper`, and the `slot` when it has one. A created fighter (D16) keeps its id, its look
## code as the skin and its `name`; one with a bad look code or name is Blaze. Anything unknown is
## Blaze with the Default skin.
static func member_from_wire(seat: Dictionary) -> Dictionary:
	var fighter: String = str(seat.get("fighter", ""))
	var skin: String = str(seat.get("skin", ""))
	var name: String = ""
	if CreatedFighters.is_created_id(fighter):
		name = member_name(seat.get("name"))
		if name.is_empty() or CreatedFighters.type_of_look_code(skin).is_empty():
			fighter = STAND_IN
			skin = Fighters.DEFAULT_SKIN
			name = ""
	else:
		var separator: int = skin.find(_SEPARATOR)
		if separator >= 0:
			fighter = skin.substr(0, separator)
			skin = skin.substr(separator + 1)
		if Fighters.get_fighter(fighter).is_empty():
			fighter = STAND_IN
			skin = Fighters.DEFAULT_SKIN
		elif not Fighters.has_skin(fighter, skin):
			skin = Fighters.DEFAULT_SKIN
	var member: Dictionary = {
		"fighter": fighter,
		"skin": skin,
		"power": clampi(whole(seat.get("power"), MIN_POWER), MIN_POWER, MAX_POWER),
		"hyper": seat.get("hyper") == true,
	}
	if not name.is_empty():
		member["name"] = name
	if seat.has("slot"):
		member["slot"] = whole(seat["slot"])
	return member


## The name of a created fighter on the wire: the text without the spaces around it when it has
## 1 to 12 characters, else an empty string.
static func member_name(value: Variant) -> String:
	if not value is String:
		return ""
	var name: String = CreatedFighters.clean_name(value)
	return name if name.length() >= 1 and name.length() <= CreatedFighters.MAX_NAME else ""


## What the screens call a member's fighter: a created fighter's own name, else the catalogue name.
static func display_name(member: Dictionary) -> String:
	var name: String = member_name(member.get("name"))
	if not name.is_empty() and CreatedFighters.is_created_id(str(member.get("fighter", ""))):
		return name
	return str(Fighters.get_fighter(str(member.get("fighter", ""))).get("name", ""))


## The type id of a fighter of a member or a `start` entry. A created fighter's type is the type
## digit of its look code (a friend's `custom` is not this device's `custom`).
static func type_of(entry: Dictionary) -> String:
	var fighter: String = str(entry.get("fighter", ""))
	if CreatedFighters.is_created_id(fighter):
		var type: String = CreatedFighters.type_of_look_code(str(entry.get("skin", "")))
		if not type.is_empty():
			return type
	return FighterTypes.of_fighter(fighter)


## The words for the reason of an error (or of a lost room), for the screen.
static func error_text(reason: String) -> String:
	match reason:
		"no-room":
			return Strings.t("room.error.noRoom")
		"full":
			return Strings.t("room.error.full")
		"started":
			return Strings.t("room.error.started")
		"bad-member":
			return Strings.t("room.error.badMember")
		"too-many-rooms":
			return Strings.t("room.error.tooManyRooms")
		"too-big", "bad-message":
			return Strings.t("room.error.badMessage")
		"not-in-room":
			return Strings.t("room.error.notInRoom")
		"disconnected":
			return Strings.t("room.error.disconnected")
		"closed":
			return Strings.t("room.error.closed")
		"version":
			return Strings.t("room.error.version")
	return Strings.t("room.error.other")


## The member as it is sent: the four fields the server knows, and `name` for a created fighter.
static func _wire_member(member: Dictionary) -> Dictionary:
	var wire: Dictionary = {
		"fighter": member.get("fighter", STAND_IN),
		"skin": member.get("skin", Fighters.DEFAULT_SKIN),
		"power": member.get("power", MIN_POWER),
		"hyper": member.get("hyper", false),
	}
	var name: String = member_name(member.get("name"))
	if not name.is_empty():
		wire["name"] = name
	return wire


# A created fighter of this device as a member: its own id, the look code of the worn skin's full
# look (its own look for Default or an unknown skin) as the skin, and its name. One the registry
# does not have (or cannot write) is Blaze.
static func _created_member(
	fighter_id: String, skin_id: String, power: int, hyper: bool
) -> Dictionary:
	var row: Dictionary = Fighters.get_fighter(fighter_id)
	var code: String = CreatedFighters.look_code(CreatedSkins.look_of(row, skin_id))
	var name: String = member_name(row.get("name"))
	var member: Dictionary = {
		"fighter": STAND_IN,
		"skin": Fighters.DEFAULT_SKIN,
		"power": clampi(power, MIN_POWER, MAX_POWER),
		"hyper": hyper,
	}
	if not code.is_empty() and not name.is_empty():
		member["fighter"] = fighter_id
		member["skin"] = code
		member["name"] = name
	return member
