extends GutTest
## The accounts file, save format 4, and the migration of the old save (spec 15 S4, S5, D6, D9).

const NOW: int = 1_764_000_000
const LATER: int = NOW + 3600
const PROGRESS: Dictionary = {
	"credits": 120,
	"selected_fighter": "luna",
	"unlocked": ["blaze", "luna"],
	"owned_skins": [],
}


func _account(id: String, name: String, language: String = "en") -> Dictionary:
	return Accounts.entry(id, name, language, PROGRESS)


func _accounts(list: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for account: Dictionary in list:
		result.append(account)
	return result


func _file(accounts: Array, current: String = "a1", version: int = 4) -> String:
	return JSON.stringify(
		{"version": version, "revision": 3, "current": current, "accounts": accounts}
	)


func _raw(id: Variant, name: Variant, language: Variant = "en") -> Dictionary:
	return {"id": id, "name": name, "language": language, "hacks": [], "progress": PROGRESS}


func _names(book: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for account: Dictionary in book["accounts"]:
		result.append(account["name"])
	return result


func test_a_book_with_3_accounts_round_trips() -> void:
	var mia: Dictionary = Accounts.entry(
		"a1",
		"Mia",
		"de",
		PROGRESS,
		[{"id": "infinite_credits", "until": LATER}] as Array[Dictionary]
	)
	var accounts: Array[Dictionary] = _accounts(
		[mia, _account("a1764000001", "Leo", "gsw"), _account("a1764000002", "Zoe", "it")]
	)
	var text: String = AccountsData.to_json(AccountsData.book(accounts, "a1764000001", 7))
	assert_eq(JSON.parse_string(text)["version"], 4.0)
	var loaded: Dictionary = AccountsData.from_json(text, NOW)
	assert_eq(loaded["revision"], 7)
	assert_eq(loaded["current"], "a1764000001")
	assert_eq_deep(loaded["accounts"], accounts)


func test_a_missing_or_unknown_current_account_is_the_first() -> void:
	var accounts: Array = [_raw("a1", "Mia"), _raw("a2", "Leo")]
	assert_eq(AccountsData.from_json(_file(accounts, "a2"), NOW)["current"], "a2")
	assert_eq(AccountsData.from_json(_file(accounts, "zzz"), NOW)["current"], "a1")
	assert_eq(AccountsData.from_json(_file([], "a1"), NOW)["current"], "")


func test_an_old_version_3_file_becomes_player_1_with_everything() -> void:
	var text: String = (
		JSON
		. stringify(
			{
				"version": 3,
				"revision": 5,
				"hacks":
				[{"id": "infinite_credits", "until": LATER}, {"id": "power22", "until": 0}],
				"progress":
				{"credits": 77, "selected_fighter": "blaze", "selected_skins": {"blaze": "lava"}},
			}
		)
	)
	var book: Dictionary = AccountsData.from_legacy(text, NOW, "de")
	assert_eq(book["current"], "a1")
	assert_eq(book["accounts"].size(), 1)
	var first: Dictionary = book["accounts"][0]
	assert_eq(first["id"], "a1")
	assert_eq(first["name"], "Player 1")
	assert_eq(first["language"], "de")
	assert_eq_deep(
		first["hacks"], [{"id": "infinite_credits", "until": LATER}, {"id": "power22", "until": 0}]
	)
	assert_eq(first["progress"]["credits"], 77)
	assert_eq(first["progress"]["owned_skins"], ["blaze:lava"], "the skins migration of spec 10")


func test_old_version_2_and_1_files_give_their_hacks_and_progress() -> void:
	var v2: String = JSON.stringify(
		{"version": 2, "hacks": ["power22"], "progress": {"credits": 9}}
	)
	var first: Dictionary = AccountsData.from_legacy(v2, NOW, "en")["accounts"][0]
	assert_eq_deep(first["hacks"], [{"id": "power22", "until": 0}])
	assert_eq(first["progress"]["credits"], 9)
	var v1: String = JSON.stringify({"version": 1, "hacks": ["unlock_all"]})
	first = AccountsData.from_legacy(v1, NOW, "en")["accounts"][0]
	assert_eq_deep(first["hacks"], [{"id": "unlock_all", "until": NOW + Hacks.TIMED_SECONDS}])
	assert_true(first["progress"].is_empty(), "the game fills the sample progress")


func test_a_missing_broken_or_newer_old_file_gives_no_account() -> void:
	for text: String in [
		"", "{not json", "[]", '{"version": 4, "hacks": [], "progress": {"credits": 1}}'
	]:
		var book: Dictionary = AccountsData.from_legacy(text, NOW, "en")
		assert_true(book["accounts"].is_empty(), text)
		assert_eq(book["current"], "")


func test_reading_the_old_text_does_not_change_it() -> void:
	var text: String = SaveData.to_json({"power22": 0}, PROGRESS, 4)
	var copy: String = text
	AccountsData.from_legacy(text, NOW, "en")
	assert_eq(text, copy)
	assert_eq(SaveData.from_json(text, NOW)["revision"], 4)


func test_a_broken_other_version_or_unusable_file_gives_no_accounts() -> void:
	var one: Array = [_raw("a1", "Mia")]
	for text: String in ["", "{not json", "[]", _file(one, "a1", 5), _file(one, "a1", 3)]:
		assert_true(AccountsData.from_json(text, NOW)["accounts"].is_empty(), text)
	var no_version: String = JSON.stringify({"revision": 1, "accounts": one})
	assert_true(AccountsData.from_json(no_version, NOW)["accounts"].is_empty())
	assert_true(
		AccountsData.from_json('{"version": 4, "accounts": "x"}', NOW)["accounts"].is_empty()
	)


func test_only_the_first_5_accounts_are_read() -> void:
	var six: Array = []
	for index: int in 6:
		six.append(_raw("a%d" % (index + 1), "P%d" % index))
	var book: Dictionary = AccountsData.from_json(_file(six), NOW)
	assert_eq(_names(book), ["P0", "P1", "P2", "P3", "P4"])


func test_duplicate_names_ids_and_bad_names_are_left_out() -> void:
	var accounts: Array = [
		_raw("a1", "Mia"),
		_raw("a2", "mia"),
		_raw("a1", "Other"),
		_raw("a3", "  Leo  "),
		_raw("a4", ""),
		_raw("a5", "x".repeat(17)),
		_raw("", "NoId"),
		_raw(7, "Number"),
		_raw("a6", 3),
		"Zoe",
	]
	var book: Dictionary = AccountsData.from_json(_file(accounts), NOW)
	assert_eq(_names(book), ["Mia", "Leo"], "names are trimmed")


func test_an_unknown_language_is_english() -> void:
	var accounts: Array = [_raw("a1", "Mia", "fr"), _raw("a2", "Leo", 5), _raw("a3", "Zoe", "gsw")]
	var languages: Array[String] = []
	for account: Dictionary in AccountsData.from_json(_file(accounts), NOW)["accounts"]:
		languages.append(account["language"])
	assert_eq(languages, ["en", "en", "gsw"])


func test_the_progress_and_hacks_of_an_account_are_checked() -> void:
	var account: Dictionary = _raw("a1", "Mia")
	account["progress"] = {"credits": -4, "unlocked": ["blaze", "nobody"], "trophies": "many"}
	account["hacks"] = [{"id": "nope", "until": LATER}, {"id": "power22", "until": 0}]
	var loaded: Dictionary = AccountsData.from_json(_file([account]), NOW)["accounts"][0]
	assert_false(loaded["progress"].has("credits"))
	assert_eq(loaded["progress"]["unlocked"], ["blaze"])
	assert_false(loaded["progress"].has("trophies"))
	assert_eq_deep(loaded["hacks"], [{"id": "power22", "until": 0}])


func test_merge_adds_an_account_made_in_the_other_tab() -> void:
	var local: Dictionary = AccountsData.book(_accounts([_account("a1", "Mia")]), "a1", 2)
	var stored: Dictionary = AccountsData.book(
		_accounts([_account("a1", "Mia"), _account("a9", "Leo")]), "a9", 4
	)
	var merged: Dictionary = AccountsData.merge(local, stored, 120, "a1")
	assert_eq(_names(merged), ["Mia", "Leo"])
	assert_eq(merged["current"], "a1", "this tab keeps its account")
	assert_eq(merged["revision"], 4)
	assert_eq(local["accounts"].size(), 1, "the arguments are not changed")


func test_merge_keeps_an_account_that_only_this_tab_has() -> void:
	var local: Dictionary = AccountsData.book(
		_accounts([_account("a1", "Mia"), _account("a8", "Zoe")]), "a8", 1
	)
	var stored: Dictionary = AccountsData.book(_accounts([_account("a1", "Mia")]), "a1", 2)
	assert_eq(_names(AccountsData.merge(local, stored, 120, "a8")), ["Mia", "Zoe"])


func test_merge_joins_the_progress_hacks_and_keeps_the_local_choices() -> void:
	var here: Dictionary = Accounts.entry(
		"a1",
		"Mia",
		"de",
		{
			"credits": 150,
			"unlocked": ["blaze"],
			"trophies": {"blaze": 10},
			"selected_fighter": "blaze"
		},
		[{"id": "infinite_credits", "until": LATER}] as Array[Dictionary]
	)
	var there: Dictionary = Accounts.entry(
		"a1",
		"Renamed",
		"es",
		{
			"credits": 100,
			"unlocked": ["luna"],
			"trophies": {"blaze": 30},
			"selected_fighter": "luna"
		},
		(
			[{"id": "infinite_credits", "until": LATER + 60}, {"id": "power22", "until": 0}]
			as Array[Dictionary]
		)
	)
	var local: Dictionary = AccountsData.book(_accounts([here]), "a1", 1)
	var stored: Dictionary = AccountsData.book(_accounts([there]), "a1", 2)
	var merged: Dictionary = AccountsData.merge(local, stored, 120, "a1")["accounts"][0]
	assert_eq(merged["name"], "Mia")
	assert_eq(merged["language"], "de")
	assert_eq(merged["progress"]["selected_fighter"], "blaze")
	assert_eq(merged["progress"]["unlocked"], ["blaze", "luna"])
	assert_eq(merged["progress"]["trophies"]["blaze"], 30)
	assert_eq(merged["progress"]["credits"], 130, "100 in the store + the 30 earned here")
	assert_eq_deep(
		merged["hacks"],
		[{"id": "infinite_credits", "until": LATER + 60}, {"id": "power22", "until": 0}]
	)


func test_merge_takes_the_store_credits_of_an_account_this_tab_does_not_use() -> void:
	var local: Dictionary = AccountsData.book(
		_accounts([Accounts.entry("a1", "Mia", "en", {"credits": 500}), _account("a2", "Leo")]),
		"a2",
		1
	)
	var stored: Dictionary = AccountsData.book(
		_accounts([Accounts.entry("a1", "Mia", "en", {"credits": 50}), _account("a2", "Leo")]),
		"a2",
		2
	)
	var merged: Dictionary = AccountsData.merge(local, stored, 999, "a2")
	assert_eq(merged["accounts"][0]["progress"]["credits"], 50)


func test_merge_never_gives_the_6th_account_or_a_taken_name() -> void:
	var local_accounts: Array[Dictionary] = []
	for index: int in 4:
		local_accounts.append(_account("a%d" % (index + 1), "P%d" % index))
	var local: Dictionary = AccountsData.book(local_accounts, "a1", 1)
	var stored_accounts: Array[Dictionary] = local_accounts.duplicate()
	stored_accounts.append(_account("b1", "p0"))
	stored_accounts.append(_account("b2", "New"))
	stored_accounts.append(_account("b3", "Late"))
	var stored: Dictionary = AccountsData.book(stored_accounts, "a1", 2)
	var merged: Dictionary = AccountsData.merge(local, stored, 120, "a1")
	assert_eq(_names(merged), ["P0", "P1", "P2", "P3", "New"])
