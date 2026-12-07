class_name WorldCoinCodes
extends RefCounted
## The world-coin hack codes (spec 18, S14, S15, S17, D11): the amounts, the waiting time and the
## list of codes live in this file only, and the rules read them from here. A code works once per
## account and again `WAIT_DAYS` days after it was used. Pure functions: the used codes
## (`{CODE: used-at Unix seconds}`) and the time are arguments. The codes are checked in the game,
## never by the server.

## The ten codes: five of 500 world coins and five of 1000.
const CODES: Array[Dictionary] = [
	{"code": "7NDDADRT", "coins": 500},
	{"code": "ETM894YZ", "coins": 500},
	{"code": "4S9R4AGX", "coins": 500},
	{"code": "W8TCG99D", "coins": 500},
	{"code": "PSLZU52Z", "coins": 500},
	{"code": "258E5NGN", "coins": 1000},
	{"code": "ZKM8W67L", "coins": 1000},
	{"code": "TRQYTC8N", "coins": 1000},
	{"code": "8YCX7556", "coins": 1000},
	{"code": "KCHC2K8M", "coins": 1000},
]
## Days a used code is refused before it works again.
const WAIT_DAYS: int = 30

## `try_use` statuses (D12): the code paid, the code is refused until a date, the text is no code.
const STATUS_WORLD_COINS: String = "world_coins"
const STATUS_WAIT: String = "wait"
const STATUS_UNKNOWN: String = ""


## The entry `{code, coins}` of a typed code or a scanned text (also a `?hack=` link), or `{}`.
static func find(text: String, table: Array[Dictionary] = CODES) -> Dictionary:
	var code: String = Hacks.code_from_scan(text)
	for entry: Dictionary in table:
		if entry["code"] == code:
			return entry
	return {}


## Uses a code at `now`: `{status, coins, until, used_codes}`. `world_coins` gives the coins and
## records `now` in a copy of `used_codes`; `wait` gives the time the code works again in `until`
## and changes nothing; an unknown text gives `unknown` and no coins.
static func try_use(
	text: String,
	used_codes: Dictionary,
	now: int,
	table: Array[Dictionary] = CODES,
	wait_days: int = WAIT_DAYS
) -> Dictionary:
	var entry: Dictionary = find(text, table)
	var result: Dictionary = {
		"status": STATUS_UNKNOWN, "coins": 0, "until": 0, "used_codes": used_codes.duplicate()
	}
	if entry.is_empty():
		return result
	var code: String = entry["code"]
	if used_codes.has(code):
		var until: int = again_at(int(used_codes[code]), wait_days)
		if now < until:
			result["status"] = STATUS_WAIT
			result["until"] = until
			return result
	result["status"] = STATUS_WORLD_COINS
	result["coins"] = int(entry["coins"])
	result["used_codes"][code] = now
	return result


## The Unix time a code used at `used_at` works again.
static func again_at(used_at: int, wait_days: int = WAIT_DAYS) -> int:
	return used_at + wait_days * Hacks.DAY_SECONDS


## The used codes for the hack screen, in the order of the list: `{code, coins, used_at,
## again_at, ready}`. A code never used is not listed.
static func entries(
	used_codes: Dictionary, now: int, table: Array[Dictionary] = CODES, wait_days: int = WAIT_DAYS
) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for entry: Dictionary in table:
		var code: String = entry["code"]
		if not used_codes.has(code):
			continue
		var used_at: int = int(used_codes[code])
		var again: int = again_at(used_at, wait_days)
		(
			list
			. append(
				{
					"code": code,
					"coins": int(entry["coins"]),
					"used_at": used_at,
					"again_at": again,
					"ready": now >= again,
				}
			)
		)
	return list


## A date as the current language writes it (`worlds.dateFormat`), in the time zone that is
## `utc_offset_minutes` from UTC.
static func date_text(unix: int, utc_offset_minutes: int) -> String:
	var date: Dictionary = Time.get_datetime_dict_from_unix_time(unix + utc_offset_minutes * 60)
	return (
		Strings
		. t(
			"worlds.dateFormat",
			{
				"day": "%02d" % int(date["day"]),
				"month": "%02d" % int(date["month"]),
				"year": "%04d" % int(date["year"]),
			}
		)
	)
