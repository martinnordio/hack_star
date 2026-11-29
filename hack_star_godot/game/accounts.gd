class_name Accounts
extends RefCounted
## The accounts of a device as plain data (spec 15 D8, D10; the Svelte `accounts.ts`): up to 5,
## each `{"id", "name", "language", "hacks": [{"id", "until"}], "progress": {...}}`. The names are
## trimmed, 1 to 16 characters and unique ignoring upper and lower case. `add` and `rename` return
## `{"ok": bool, "reason": String, "accounts": Array[Dictionary], "id": String}`: the new list on
## success, the reason (`empty`, `long`, `taken`, `full`, `unknown`) otherwise; the argument is
## never changed.

const MAX_ACCOUNTS: int = 5
const MAX_NAME: int = 16
## The name of the first account of a device (S5).
const FIRST_NAME: String = "Player 1"
const FIRST_ID: String = "a1"

const REASON_EMPTY: String = "empty"
const REASON_LONG: String = "long"
const REASON_TAKEN: String = "taken"
const REASON_FULL: String = "full"
const REASON_UNKNOWN: String = "unknown"


## One account's entry.
static func entry(
	id: String, name: String, language: String, progress: Dictionary, hacks: Array[Dictionary] = []
) -> Dictionary:
	return {
		"id": id,
		"name": name,
		"language": language if Languages.is_language(language) else Languages.ENGLISH,
		"hacks": hacks.duplicate(true),
		"progress": progress.duplicate(true),
	}


## The index of the account with this id, or -1.
static func index_of(accounts: Array[Dictionary], id: String) -> int:
	for index: int in accounts.size():
		if accounts[index]["id"] == id:
			return index
	return -1


## The account with this id, or an empty dictionary.
static func find(accounts: Array[Dictionary], id: String) -> Dictionary:
	var index: int = index_of(accounts, id)
	return accounts[index] if index >= 0 else {}


## Why `name` cannot be the name of an account, or "" when it can. `except_id` is the account
## that is being renamed (its own name is not taken).
static func name_problem(
	accounts: Array[Dictionary], name: String, except_id: String = ""
) -> String:
	var trimmed: String = name.strip_edges()
	if trimmed.is_empty():
		return REASON_EMPTY
	if trimmed.length() > MAX_NAME:
		return REASON_LONG
	var lower: String = trimmed.to_lower()
	for account: Dictionary in accounts:
		if account["id"] != except_id and String(account["name"]).to_lower() == lower:
			return REASON_TAKEN
	return ""


## The id of a new account: `a1` for the first, else `a<now>` (Unix seconds), with `-2`, `-3` …
## added when that is taken.
static func new_id(accounts: Array[Dictionary], now: int) -> String:
	if accounts.is_empty():
		return FIRST_ID
	var id: String = "a%d" % now
	var counter: int = 2
	while index_of(accounts, id) >= 0:
		id = "a%d-%d" % [now, counter]
		counter += 1
	return id


## The list with a new account at the end, which starts like a new player (`Progress.starting`).
## The sixth account is refused with `full`.
static func add(
	accounts: Array[Dictionary], name: String, language: String, now: int
) -> Dictionary:
	if accounts.size() >= MAX_ACCOUNTS:
		return _refused(accounts, REASON_FULL)
	var problem: String = name_problem(accounts, name)
	if not problem.is_empty():
		return _refused(accounts, problem)
	var id: String = new_id(accounts, now)
	var result: Array[Dictionary] = accounts.duplicate(true)
	result.append(entry(id, name.strip_edges(), language, Progress.starting()))
	return {"ok": true, "reason": "", "accounts": result, "id": id}


## The list with the account's name changed (same rules as `add`'s name).
static func rename(accounts: Array[Dictionary], id: String, name: String) -> Dictionary:
	var index: int = index_of(accounts, id)
	if index < 0:
		return _refused(accounts, REASON_UNKNOWN)
	var problem: String = name_problem(accounts, name, id)
	if not problem.is_empty():
		return _refused(accounts, problem)
	var result: Array[Dictionary] = accounts.duplicate(true)
	result[index]["name"] = name.strip_edges()
	return {"ok": true, "reason": "", "accounts": result, "id": id}


## The message for a refusal, in the current language.
static func problem_text(reason: String) -> String:
	var limit: int = MAX_ACCOUNTS if reason == REASON_FULL else MAX_NAME
	return Strings.t("accounts.problem." + reason, {"max": limit})


static func _refused(accounts: Array[Dictionary], reason: String) -> Dictionary:
	return {"ok": false, "reason": reason, "accounts": accounts.duplicate(true), "id": ""}
