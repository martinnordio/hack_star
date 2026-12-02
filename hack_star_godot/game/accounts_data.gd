class_name AccountsData
extends RefCounted
## The accounts file, save format 4 (spec 15 D6, D8, D9): `{"version": 4, "revision": n,
## "current": "<id>", "accounts": [{"id", "name", "language", "hacks": [{"id", "until"}],
## "progress": {...}}]}`. In the game a file is a *book*: `{"revision": int, "current": String,
## "accounts": Array[Dictionary]}`, the accounts as `Accounts.entry` makes them. Reading checks
## everything: an account needs a new non-empty id and a name that passes `Accounts.name_problem`
## (so at most 5, unique names, 1 to 16 characters) or it is left out; a language the game does
## not speak is English; the hacks and the progress pass the checks of `SaveData`. A missing,
## broken or other-version text gives a book with no accounts. The old store (`SaveData`, version
## 1 to 3) becomes the first account by `from_legacy` and is never changed.
## The optional top-level field `"device"` (spec 17 D11, `DeviceSettings`) holds what belongs to
## the device, not to an account: the music choice and developer mode. The version stays 4 (a
## new version would make an older build drop the whole file); a file without the field reads
## with the defaults, an older build ignores it.

const VERSION: int = 4


## A book from its parts; `device` is `DeviceSettings.defaults()` when empty.
static func book(
	accounts: Array[Dictionary], current: String = "", revision: int = 0, device: Dictionary = {}
) -> Dictionary:
	return {
		"revision": revision,
		"current": current,
		"accounts": accounts,
		"device": device if not device.is_empty() else DeviceSettings.defaults(),
	}


## The hacks of an account as `[{"id", "until"}]`.
static func hack_entries(hacks: Dictionary[String, int]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for hack_id: String in hacks:
		result.append({"id": hack_id, "until": hacks[hack_id]})
	return result


static func to_json(saved: Dictionary) -> String:
	var accounts: Array[Dictionary] = []
	for account: Dictionary in saved["accounts"]:
		(
			accounts
			. append(
				{
					"id": account["id"],
					"name": account["name"],
					"language": account["language"],
					"hacks": account["hacks"],
					"progress": account["progress"],
				}
			)
		)
	return (
		JSON
		. stringify(
			{
				"version": VERSION,
				"revision": saved.get("revision", 0),
				"current": saved.get("current", ""),
				"accounts": accounts,
				"device": saved.get("device", DeviceSettings.defaults()),
			}
		)
	)


## The book in `text`; `now` is the Unix time in seconds (for the hacks' end).
static func from_json(text: String, now: int) -> Dictionary:
	var json: JSON = JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return book([] as Array[Dictionary])
	var data: Dictionary = json.data
	if not data.get("version") is float or data["version"] != float(VERSION):
		return book([] as Array[Dictionary])
	var accounts: Array[Dictionary] = []
	var saved_accounts: Variant = data.get("accounts")
	if saved_accounts is Array:
		for saved: Variant in saved_accounts:
			if accounts.size() >= Accounts.MAX_ACCOUNTS:
				break
			var account: Dictionary = _read_account(saved, accounts, now)
			if not account.is_empty():
				accounts.append(account)
	var current: Variant = data.get("current")
	if not current is String or Accounts.index_of(accounts, current) < 0:
		current = accounts[0]["id"] if not accounts.is_empty() else ""
	return book(
		accounts, current, _revision(data.get("revision")), DeviceSettings.read(data.get("device"))
	)


## The old store's text (`SaveData`, version 1 to 3) as a book with one account, `a1` named
## "Player 1", with its hacks and progress and the given language (a progress with trophies gets
## the world fields of S20 from `SaveData.read_progress`). A missing, broken or newer text
## (nothing to keep) gives a book with no accounts, so the caller starts a new device.
static func from_legacy(text: String, now: int, language: String) -> Dictionary:
	var old: Dictionary = SaveData.from_json(text, now)
	if old["hacks"].is_empty() and old["progress"].is_empty():
		return book([] as Array[Dictionary])
	var first: Dictionary = (
		Accounts
		. entry(
			Accounts.FIRST_ID,
			Accounts.FIRST_NAME,
			language,
			old["progress"],
			hack_entries(old["hacks"]),
		)
	)
	return book([first] as Array[Dictionary], Accounts.FIRST_ID)


## `stored` (another tab's book) joined into `local` (this tab's), D9. Accounts only here stay;
## accounts only in the store join while there are at most 5 and their name is free; for the same
## id the progress is merged by `Progress.merge` (the current account's credits by their change
## since `credits_base`, the others' are the store's), the hacks are a union with the later end,
## and the name, the language and the local choices stay; the device block is the one with the
## higher `rev`, this tab's on a tie (`DeviceSettings.merge`). `current_id` is this tab's current
## account; `coins_base` is the world-coin count this tab last read or wrote (`WorldSave.merge`).
## Neither argument is changed.
static func merge(
	local: Dictionary,
	stored: Dictionary,
	credits_base: int,
	current_id: String,
	coins_base: int = -1
) -> Dictionary:
	var accounts: Array[Dictionary] = []
	for account: Dictionary in local["accounts"]:
		var merged: Dictionary = account.duplicate(true)
		var other: Dictionary = Accounts.find(stored["accounts"], account["id"])
		if not other.is_empty():
			var is_current: bool = account["id"] == current_id
			merged["progress"] = _merge_progress(
				account["progress"],
				other["progress"],
				credits_base if is_current else -1,
				coins_base if is_current else -1
			)
			merged["hacks"] = _merge_hacks(account["hacks"], other["hacks"])
		accounts.append(merged)
	for other: Dictionary in stored["accounts"]:
		if accounts.size() >= Accounts.MAX_ACCOUNTS:
			break
		if Accounts.index_of(accounts, other["id"]) >= 0:
			continue
		if not Accounts.name_problem(accounts, other["name"]).is_empty():
			continue
		accounts.append(other.duplicate(true))
	var current: String = current_id
	if Accounts.index_of(accounts, current) < 0:
		current = local.get("current", "")
	var revision: int = maxi(local.get("revision", 0), stored.get("revision", 0))
	var device: Dictionary = DeviceSettings.merge(
		local.get("device", DeviceSettings.defaults()),
		stored.get("device", DeviceSettings.defaults())
	)
	return book(accounts, current, revision, device)


# The account of a saved entry, or an empty dictionary when it does not pass.
static func _read_account(saved: Variant, accounts: Array[Dictionary], now: int) -> Dictionary:
	if not saved is Dictionary:
		return {}
	var id: Variant = saved.get("id")
	var name: Variant = saved.get("name")
	if not id is String or id.is_empty() or Accounts.index_of(accounts, id) >= 0:
		return {}
	if not name is String or not Accounts.name_problem(accounts, name).is_empty():
		return {}
	var language: Variant = saved.get("language")
	var hacks: Dictionary[String, int] = SaveData.read_timed_hacks(saved.get("hacks"), now)
	return (
		Accounts
		. entry(
			id,
			name.strip_edges(),
			language if language is String else "",
			SaveData.read_progress(saved.get("progress")),
			hack_entries(hacks),
		)
	)


# `credits_base` below 0 takes the store's credits as they are (an account this tab does not use);
# `coins_base` below 0 does the same for the world coins.
static func _merge_progress(
	local: Dictionary, stored: Dictionary, credits_base: int, coins_base: int
) -> Dictionary:
	var base: int = credits_base if credits_base >= 0 else local.get("credits", 0)
	return Progress.merge(local, stored, base, coins_base)


static func _merge_hacks(local: Array, stored: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Dictionary in local:
		result.append(entry.duplicate())
	for entry: Dictionary in stored:
		var index: int = -1
		for position: int in result.size():
			if result[position]["id"] == entry["id"]:
				index = position
		if index < 0:
			result.append(entry.duplicate())
		elif _ends_later(entry["until"], result[index]["until"]):
			result[index]["until"] = entry["until"]
	return result


# `Hacks.FOREVER` (0) is the latest end of all.
static func _ends_later(until: int, other: int) -> bool:
	if other == Hacks.FOREVER:
		return false
	return until == Hacks.FOREVER or until > other


static func _revision(value: Variant) -> int:
	if value is float and is_finite(value) and value >= 0.0 and value < 1e15:
		return int(value)
	return 0
