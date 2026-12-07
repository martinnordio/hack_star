extends GutTest


func after_each() -> void:
	Strings.use("en")


func _two() -> Array[Dictionary]:
	var accounts: Array[Dictionary] = []
	accounts.append(Accounts.entry("a1", "Mia", "en", Progress.sample()))
	accounts.append(Accounts.entry("a100", "Leo", "de", Progress.starting()))
	return accounts


func _full() -> Array[Dictionary]:
	var accounts: Array[Dictionary] = []
	for index: int in Accounts.MAX_ACCOUNTS:
		accounts.append(Accounts.entry("a%d" % (index + 1), "P%d" % index, "en", {}))
	return accounts


func test_names_are_trimmed_and_checked() -> void:
	var accounts: Array[Dictionary] = _two()
	assert_eq(Accounts.name_problem(accounts, "Zoe"), "")
	assert_eq(Accounts.name_problem(accounts, "  Zoe  "), "")
	assert_eq(Accounts.name_problem(accounts, ""), "empty")
	assert_eq(Accounts.name_problem(accounts, "   "), "empty")
	assert_eq(Accounts.name_problem(accounts, "x".repeat(16)), "")
	assert_eq(Accounts.name_problem(accounts, "x".repeat(17)), "long")


func test_a_name_is_taken_ignoring_case() -> void:
	var accounts: Array[Dictionary] = _two()
	assert_eq(Accounts.name_problem(accounts, "mia"), "taken")
	assert_eq(Accounts.name_problem(accounts, " LEO "), "taken")
	assert_eq(Accounts.name_problem(accounts, "Mia", "a1"), "", "its own name is not taken")
	assert_eq(Accounts.name_problem(accounts, "Leo", "a1"), "taken")


func test_add_puts_a_new_player_last_and_does_not_change_the_list() -> void:
	var accounts: Array[Dictionary] = _two()
	var result: Dictionary = Accounts.add(accounts, "  Zoe ", "es", 1700000000)
	assert_true(result["ok"])
	assert_eq(result["id"], "a1700000000")
	var list: Array[Dictionary] = result["accounts"]
	assert_eq(list.size(), 3)
	assert_eq(list[2]["name"], "Zoe")
	assert_eq(list[2]["language"], "es")
	assert_eq(list[2]["progress"], Progress.starting())
	assert_eq(list[2]["hacks"], [])
	assert_eq(accounts.size(), 2)


func test_add_refuses_a_bad_name_and_adds_nothing() -> void:
	var accounts: Array[Dictionary] = _two()
	for case: Array in [["", "empty"], ["x".repeat(17), "long"], ["mia", "taken"]]:
		var result: Dictionary = Accounts.add(accounts, case[0], "en", 5)
		assert_false(result["ok"], case[0])
		assert_eq(result["reason"], case[1])
		assert_eq(result["accounts"].size(), 2)


func test_the_sixth_account_is_refused_with_the_message() -> void:
	var accounts: Array[Dictionary] = _full()
	var result: Dictionary = Accounts.add(accounts, "Sixth", "en", 5)
	assert_false(result["ok"])
	assert_eq(result["reason"], "full")
	assert_eq(result["accounts"].size(), 5)
	assert_eq(Accounts.problem_text(result["reason"]), "You can have up to 5 accounts")
	assert_eq(Accounts.add(accounts, "", "en", 5)["reason"], "full", "full comes first")


func test_the_account_ids() -> void:
	assert_eq(Accounts.new_id([] as Array[Dictionary], 1700000000), "a1")
	var accounts: Array[Dictionary] = _two()
	assert_eq(Accounts.new_id(accounts, 1700000000), "a1700000000")
	accounts.append(Accounts.entry("a1700000000", "Zoe", "en", {}))
	assert_eq(Accounts.new_id(accounts, 1700000000), "a1700000000-2")
	accounts.append(Accounts.entry("a1700000000-2", "Max", "en", {}))
	assert_eq(Accounts.new_id(accounts, 1700000000), "a1700000000-3")


func test_rename_changes_only_that_account() -> void:
	var accounts: Array[Dictionary] = _two()
	var result: Dictionary = Accounts.rename(accounts, "a100", "  Lea ")
	assert_true(result["ok"])
	assert_eq(result["accounts"][1]["name"], "Lea")
	assert_eq(result["accounts"][1]["progress"], accounts[1]["progress"])
	assert_eq(result["accounts"][0]["name"], "Mia")
	assert_eq(accounts[1]["name"], "Leo", "the argument is not changed")


func test_rename_follows_the_name_rules() -> void:
	var accounts: Array[Dictionary] = _two()
	assert_true(Accounts.rename(accounts, "a1", "Mia")["ok"], "to its own name")
	assert_true(Accounts.rename(accounts, "a1", "MIA")["ok"], "to its own name in other case")
	assert_eq(Accounts.rename(accounts, "a1", "leo")["reason"], "taken")
	assert_eq(Accounts.rename(accounts, "a1", "")["reason"], "empty")
	assert_eq(Accounts.rename(accounts, "a1", "x".repeat(17))["reason"], "long")
	assert_eq(Accounts.rename(accounts, "zzz", "Zoe")["reason"], "unknown")
	assert_eq(Accounts.rename(_full(), "a1", "Zoe")["ok"], true, "a full list can still rename")


func test_find_keeps_the_order_of_the_accounts() -> void:
	var accounts: Array[Dictionary] = _two()
	assert_eq(Accounts.find(accounts, "a100")["name"], "Leo")
	assert_eq(Accounts.find(accounts, "nope"), {})
	assert_eq(Accounts.index_of(accounts, "a1"), 0)
	assert_eq(Accounts.index_of(accounts, "a100"), 1)
	assert_eq(Accounts.index_of(accounts, "nope"), -1)


func test_entry_keeps_a_copy_and_a_known_language() -> void:
	var progress: Dictionary = Progress.starting()
	var made: Dictionary = Accounts.entry("a1", "Mia", "xx", progress)
	assert_eq(made["language"], "en")
	progress["credits"] = 1
	assert_eq(made["progress"]["credits"], 500)


func test_the_problem_texts_exist_in_all_five_languages() -> void:
	var expected: Dictionary = {
		"en": ["Type a name", "A name has at most 16 characters", "That name is already used"],
		"de":
		["Gib einen Namen ein", "Ein Name hat höchstens 16 Zeichen", "Diesen Namen gibt es schon"],
		"gsw": ["Gib en Name ii", "En Name het höchschtens 16 Zeiche", "Dä Name gits scho"],
		"es":
		["Escribe un nombre", "Un nombre tiene como máximo 16 caracteres", "Ese nombre ya existe"],
		"it": ["Scrivi un nome", "Un nome ha al massimo 16 caratteri", "Questo nome è già usato"],
	}
	for language: String in Languages.IDS:
		Strings.use(language)
		var texts: Array = expected[language]
		assert_eq(Accounts.problem_text("empty"), texts[0], language)
		assert_eq(Accounts.problem_text("long"), texts[1], language)
		assert_eq(Accounts.problem_text("taken"), texts[2], language)
		assert_string_contains(Accounts.problem_text("full"), "5", language)
		assert_false(Accounts.problem_text("full").contains("{"), language)
		for key: String in ["title", "add", "rename", "name", "change"]:
			assert_true(Strings.has_key("accounts." + key), key)
			assert_ne(Strings.t("accounts." + key, {"name": "Mia"}), "accounts." + key, language)
	Strings.use("en")
	assert_eq(Strings.t("accounts.change", {"name": "Mia"}), "Account Mia, change account")
