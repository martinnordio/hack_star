class_name Hacks
extends RefCounted
## The hack rules: what each hack changes, computed from the list of active hack ids. Pure, so
## a test can call it without a scene. A hack never changes trophies, unlocks or power levels;
## it can charge the Super faster and make every Super a Hypercharge (`HYPERCHARGE`).
## Turning all hacks off brings the normal rules back.

const INFINITE_CREDITS: String = "infinite_credits"
const UNLOCK_ALL: String = "unlock_all"
const POWER22: String = "power22"
const HYPERCHARGE: String = "hypercharge"
## Lets the account create more fighters (`CreatedFighters`); it unlocks nothing itself.
const CREATOR: String = "creator"

const NORMAL_MAX_POWER: int = 11
const HACKED_MAX_POWER: int = 22
const UNLIMITED_TEXT: String = "∞"
const CODE_PARAMETER: String = "hack"

## How long a hack lasts, in seconds; the same numbers as the server's `duration_seconds`
## (`server/src/hack_star_server/hacks.py`, 72 h or none) — keep the two equal.
const DAY_SECONDS: int = 86400
const HOUR_SECONDS: int = 3600
const TIMED_SECONDS: int = 3 * DAY_SECONDS
## The `until` of a hack that never turns off.
const FOREVER: int = 0


## The ids of the hacks the game knows.
static func ids() -> Array[String]:
	return [INFINITE_CREDITS, UNLOCK_ALL, POWER22, HYPERCHARGE, CREATOR]


static func is_known(hack_id: String) -> bool:
	return hack_id in ids()


## The name shown in the list of active hacks and on the QR page, in the current language
## (`hack.<id>.name`, D5); an id the game does not know shows the id.
static func display_name(hack_id: String) -> String:
	var key: String = "hack.%s.name" % hack_id
	return Strings.t(key) if Strings.has_key(key) else hack_id


## What the hack does, in the current language (`hack.<id>.description`); empty for an id the
## game does not know. The server's own text is never shown (S35).
static func description(hack_id: String) -> String:
	var key: String = "hack.%s.description" % hack_id
	return Strings.t(key) if Strings.has_key(key) else ""


## How long a hack stays on after it is entered: `TIMED_SECONDS` for a 3-day hack, `FOREVER`
## for a hack that never turns off. A new hack is one or the other by its entry here.
static func duration_seconds(hack_id: String) -> int:
	match hack_id:
		INFINITE_CREDITS, UNLOCK_ALL, HYPERCHARGE, CREATOR:
			return TIMED_SECONDS
	return FOREVER


static func is_timed(hack_id: String) -> bool:
	return duration_seconds(hack_id) != FOREVER


## The Unix time (seconds) a hack entered at `now` turns off, or `FOREVER`.
static func until_for(hack_id: String, now: int) -> int:
	if not is_timed(hack_id):
		return FOREVER
	return now + duration_seconds(hack_id)


static func is_expired(until: int, now: int) -> bool:
	return until != FOREVER and until <= now


## "Lasts for ever", "2 days 5 hours left", "1 day left", "5 hours left" or "Less than 1 hour
## left" (in the current language); whole hours, rounded down.
@warning_ignore("integer_division")
static func time_left_text(until: int, now: int) -> String:
	if until == FOREVER:
		return Strings.t("hackScreen.time.forever")
	var hours: int = maxi(until - now, 0) / HOUR_SECONDS
	var days: int = hours / 24
	hours %= 24
	if days == 0 and hours == 0:
		return Strings.t("hackScreen.time.lessThanHour")
	var parts: PackedStringArray = []
	if days > 0:
		parts.append(Strings.count("hackScreen.time.day", days))
	if hours > 0:
		parts.append(Strings.count("hackScreen.time.hour", hours))
	return Strings.t("hackScreen.time.left", {"time": " ".join(parts)})


## A typed code as the server expects it: no surrounding spaces, upper case.
static func normalize_code(text: String) -> String:
	return text.strip_edges().to_upper()


## The code inside a scanned text: a plain code, or a link with `?hack=<CODE>`.
static func code_from_scan(text: String) -> String:
	var scanned: String = text.strip_edges()
	var query_start: int = scanned.find("?")
	if query_start < 0:
		return normalize_code(scanned)
	var query: String = scanned.substr(query_start + 1)
	var fragment_start: int = query.find("#")
	if fragment_start >= 0:
		query = query.substr(0, fragment_start)
	for pair: String in query.split("&"):
		var parts: PackedStringArray = pair.split("=", true, 1)
		if parts.size() == 2 and parts[0] == CODE_PARAMETER:
			return normalize_code(parts[1].uri_decode())
	return ""


## The code in the game's own address (`?hack=<CODE>`), or an empty string.
static func code_from_address(address: String) -> String:
	if address.find("?") < 0:
		return ""
	return code_from_scan(address)


## The text of a hack's QR code: the game's address with the code (D9 of spec 05).
static func link(game_address: String, code: String) -> String:
	return "%s?%s=%s" % [game_address, CODE_PARAMETER, normalize_code(code).uri_encode()]


## The credits next to the coin icon: "321", or the unlimited sign with the hack.
static func credits_amount(credits: int, hacks: Array[String]) -> String:
	return UNLIMITED_TEXT if INFINITE_CREDITS in hacks else str(credits)


## The credits after paying a price: unchanged with the unlimited-credits hack.
static func spend(credits: int, price: int, hacks: Array[String]) -> int:
	if INFINITE_CREDITS in hacks:
		return credits
	return credits - price


static func is_fighter_unlocked(
	fighter_id: String, unlocked: Array[String], hacks: Array[String]
) -> bool:
	return UNLOCK_ALL in hacks or fighter_id in unlocked


## A skin is owned when it is the Default skin, with the unlock-everything hack, when its key
## (`Fighters.skin_key`) is in the list of bought skins, or when it is a skin of a created fighter
## the player made (never bought, spec 17 D9). The hack is never written into the list.
static func is_skin_unlocked(
	fighter_id: String, skin_id: String, owned: Array[String], hacks: Array[String]
) -> bool:
	return (
		skin_id == Fighters.DEFAULT_SKIN
		or UNLOCK_ALL in hacks
		or Fighters.skin_key(fighter_id, skin_id) in owned
		or (Fighters.is_created(fighter_id) and Fighters.has_skin(fighter_id, skin_id))
	)


static func max_power(hacks: Array[String]) -> int:
	return HACKED_MAX_POWER if POWER22 in hacks else NORMAL_MAX_POWER


## How fast the player's Super charges: `MatchSettings.HACK_CHARGE_GAIN` times with the
## HYPERCHARGE hack, else 1.0.
static func super_charge_gain(hacks: Array[String]) -> float:
	return MatchSettings.HACK_CHARGE_GAIN if HYPERCHARGE in hacks else 1.0


## True with the HYPERCHARGE hack: every Super of the player is a Hypercharge.
static func always_hypercharge(hacks: Array[String]) -> bool:
	return HYPERCHARGE in hacks


## "7 / 11" (next to a power icon), or "7 / 22" with the 22-levels hack. A saved level above the
## limit counts as the limit: level 15 without the hack shows "11 / 11".
static func power_amount(level: int, hacks: Array[String]) -> String:
	return "%d / %d" % [mini(level, max_power(hacks)), max_power(hacks)]
