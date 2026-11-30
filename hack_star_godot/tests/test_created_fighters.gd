extends GutTest
## The rules of created fighters (spec 15 Step 6: S8, S11, S24, S25, S27, S29–S34, S37–S40).

const NONE: Array[String] = []
const CREATOR: Array[String] = [Hacks.CREATOR]
const INFINITY: Array[String] = [Hacks.INFINITE_CREDITS]
const BOTH: Array[String] = [Hacks.CREATOR, Hacks.INFINITE_CREDITS]
const SERVER_PATTERN: String = "^L[0-4](?:[0-2][0-2]|[0-4][0-4][0-2][0-2])[0-9a-fA-F]{12}$"


func _look(overrides: Dictionary = {}) -> Dictionary:
	var look: Dictionary = {
		"type": "thrower",
		"main": "e8322b",
		"second": "39d353",
		"head": 2,
		"body": 1,
		"hands": 0,
		"legs": 0,
	}
	look.merge(overrides, true)
	return look


func _made(count: int) -> Array[Dictionary]:
	var created: Array[Dictionary] = []
	for index: int in count:
		var result: Dictionary = CreatedFighters.try_create(
			created, "F%d" % index, _look(), 0, BOTH
		)
		created = result["created"]
	return created


func test_the_look_code_matches_the_svelte_examples() -> void:
	var look: Dictionary = _look()
	assert_eq(CreatedFighters.look_code(look), "L321e8322b39d353")
	var short: Dictionary = CreatedFighters.parse_look_code("L321e8322b39d353")
	assert_eq(short, look)
	var full: Dictionary = _look({"head": 4, "body": 3, "hands": 2, "legs": 1})
	assert_eq(CreatedFighters.look_code(full), "L34321e8322b39d353")
	assert_eq(CreatedFighters.parse_look_code("L34321e8322b39d353"), full)
	assert_eq(CreatedFighters.look_code(_look({"hands": 1})).length(), 18)
	assert_eq(CreatedFighters.look_code(look).length(), 16)
	assert_eq(CreatedFighters.parse_look_code("L35000e8322b39d353"), {}, "head 5")
	assert_eq(CreatedFighters.parse_look_code("L33030e8322b39d353"), {}, "hands 3")
	assert_eq(CreatedFighters.parse_look_code("default"), {})
	assert_eq(CreatedFighters.look_code(_look({"type": "nope"})), "")


func test_the_look_code_agrees_with_the_servers_pattern() -> void:
	var server: RegEx = RegEx.create_from_string(SERVER_PATTERN)
	var codes: Array[String] = [
		"L321e8322b39d353",
		"L34321e8322b39d353",
		"L5" + "00" + "e8322b39d353",
		"L3" + "30" + "e8322b39d353",
		"L3" + "00" + "e8322b39d35g",
		"L321E8322B39D353",
		"L3210e8322b39d353",
		"X321e8322b39d353",
		"L" + "3" + "55" + "00" + "e8322b39d353",
	]
	for code: String in codes:
		var matches: bool = server.search(code) != null
		assert_eq(not CreatedFighters.parse_look_code(code).is_empty(), matches, code)


func test_a_valid_look_is_one_this_version_can_draw() -> void:
	assert_true(CreatedFighters.valid_look(_look()))
	assert_true(CreatedFighters.valid_look(_look({"head": 2.0})), "a number read from JSON")
	for bad: Dictionary in [
		{"type": "basic"},
		{"main": "123456"},
		{"second": "E8322B"},
		{"head": 5},
		{"body": -1},
		{"hands": 3},
		{"legs": 3},
		{"hands": -1},
		{"head": 1.5},
	]:
		assert_false(CreatedFighters.valid_look(_look(bad)), str(bad))
	for good: Dictionary in [{"head": 3}, {"body": 4}, {"hands": 1}, {"legs": 2}]:
		assert_true(CreatedFighters.valid_look(_look(good)), str(good))
	assert_eq(CreatedFighters.COLORS.size(), 8)
	assert_gte(CreatedFighters.HEADS.size(), 3)
	assert_gte(CreatedFighters.BODIES.size(), 3)
	assert_true(CreatedFighters.valid_look(CreatedFighters.default_look("tank")))


func test_ids_and_the_next_id() -> void:
	assert_true(CreatedFighters.is_created_id("custom"))
	assert_true(CreatedFighters.is_created_id("custom-2"))
	assert_true(CreatedFighters.is_created_id("custom-15"))
	for bad: String in ["custom-1", "custom-16", "custom-02", "custom-", "custom2", "blaze", ""]:
		assert_false(CreatedFighters.is_created_id(bad), bad)
	var created: Array[Dictionary] = []
	assert_eq(CreatedFighters.next_id(created), "custom")
	created = _made(1)
	assert_eq(CreatedFighters.next_id(created), "custom-2")
	created = _made(3)
	created.remove_at(1)
	assert_eq(CreatedFighters.next_id(created), "custom-2", "the lowest free id")
	assert_eq(CreatedFighters.next_id(_made(15)), "")


func test_names_are_trimmed_and_checked() -> void:
	var created: Array[Dictionary] = []
	assert_eq(CreatedFighters.clean_name("  Zappy "), "Zappy")
	for bad: String in ["", "   ", "Thirteen char"]:
		var result: Dictionary = CreatedFighters.try_create(created, bad, _look(), 0, NONE)
		assert_false(result["ok"], bad)
		assert_eq(result["reason"], "name")
	var twelve: Dictionary = CreatedFighters.try_create(created, "Twelve chars", _look(), 0, NONE)
	assert_true(twelve["ok"])
	var padded: Dictionary = CreatedFighters.try_create(created, "  Zappy ", _look(), 0, NONE)
	assert_eq(padded["created"][0]["name"], "Zappy")
	var odd: Dictionary = CreatedFighters.try_create(created, "Zappy", _look({"head": 7}), 0, NONE)
	assert_eq(odd["reason"], "look")


func test_at_most_15_and_the_create_card_is_gone_at_15() -> void:
	var created: Array[Dictionary] = _made(14)
	assert_true(CreatedFighters.show_create_card(created, CREATOR))
	created = _made(15)
	assert_false(CreatedFighters.show_create_card(created, CREATOR))
	assert_false(CreatedFighters.can_add(created, CREATOR))
	var result: Dictionary = CreatedFighters.try_create(created, "Extra", _look(), 9999, CREATOR)
	assert_false(result["ok"])
	assert_eq(result["reason"], "limit")
	assert_eq(result["created"].size(), 15)


func test_the_first_is_free_an_extra_and_a_change_cost_500() -> void:
	var created: Array[Dictionary] = []
	var first: Dictionary = CreatedFighters.try_create(created, "Zappy", _look(), 0, NONE)
	assert_true(first["ok"])
	assert_eq(first["cost"], 0)
	assert_eq(first["credits"], 0)
	assert_eq(first["id"], "custom")
	assert_eq(first["created"][0]["rev"], 0)
	assert_eq(first["created"][0]["skins"], [])
	created = first["created"]
	assert_eq(CreatedFighters.cost(created, "", CREATOR), 500, "an extra")
	assert_eq(CreatedFighters.cost(created, "custom", NONE), 500, "a change")
	var extra: Dictionary = CreatedFighters.try_create(created, "Two", _look(), 700, CREATOR)
	assert_true(extra["ok"])
	assert_eq(extra["id"], "custom-2")
	assert_eq(extra["credits"], 200)
	assert_eq(extra["created"].size(), 2)
	var changed: Dictionary = CreatedFighters.try_change(
		created, "custom", "Zip", _look(), 500, NONE
	)
	assert_true(changed["ok"])
	assert_eq(changed["credits"], 0)


func test_infinity_makes_everything_free_even_with_0_credits() -> void:
	var created: Array[Dictionary] = _made(1)
	assert_eq(CreatedFighters.cost(created, "", INFINITY), 0)
	assert_eq(CreatedFighters.cost(created, "custom", INFINITY), 0)
	var changed: Dictionary = CreatedFighters.try_change(
		created, "custom", "Zip", _look(), 0, INFINITY
	)
	assert_true(changed["ok"])
	assert_eq(changed["cost"], 0)
	assert_eq(changed["missing"], 0)
	assert_eq(changed["credits"], 0)


func test_too_few_credits_says_how_many_are_missing_and_changes_nothing() -> void:
	var created: Array[Dictionary] = _made(1)
	var result: Dictionary = CreatedFighters.try_change(
		created, "custom", "Zip", _look(), 120, NONE
	)
	assert_false(result["ok"])
	assert_eq(result["reason"], "credits")
	assert_eq(result["missing"], 380)
	assert_eq(result["cost"], 500)
	assert_eq(result["credits"], 120)
	assert_eq(result["created"][0]["name"], "F0")
	var extra: Dictionary = CreatedFighters.try_create(created, "Two", _look(), 499, CREATOR)
	assert_eq(extra["reason"], "credits")
	assert_eq(extra["missing"], 1)
	assert_eq(extra["created"].size(), 1)


func test_an_extra_needs_creator() -> void:
	var created: Array[Dictionary] = _made(1)
	assert_false(CreatedFighters.can_add(created, NONE))
	assert_false(CreatedFighters.show_create_card(created, NONE))
	assert_true(CreatedFighters.can_add(created, CREATOR))
	var result: Dictionary = CreatedFighters.try_create(created, "Two", _look(), 9999, NONE)
	assert_false(result["ok"])
	assert_eq(result["reason"], "creator")
	assert_true(CreatedFighters.can_add([] as Array[Dictionary], NONE), "the first needs nothing")


func test_the_first_is_always_usable_and_an_extra_only_with_creator() -> void:
	var created: Array[Dictionary] = _made(2)
	assert_true(CreatedFighters.is_usable("custom", created, NONE))
	assert_false(CreatedFighters.is_usable("custom-2", created, NONE))
	assert_true(CreatedFighters.is_usable("custom", created, CREATOR))
	assert_true(CreatedFighters.is_usable("custom-2", created, CREATOR))
	assert_false(CreatedFighters.is_usable("custom-3", created, CREATOR), "not created")
	assert_false(CreatedFighters.is_usable("blaze", created, CREATOR))


func test_an_inactive_extra_cannot_be_changed_until_creator_is_back() -> void:
	var created: Array[Dictionary] = _made(2)
	var refused: Dictionary = CreatedFighters.try_change(
		created, "custom-2", "Zip", _look(), 900, NONE
	)
	assert_false(refused["ok"])
	assert_eq(refused["reason"], "inactive")
	var allowed: Dictionary = CreatedFighters.try_change(
		created, "custom-2", "Zip", _look(), 900, CREATOR
	)
	assert_true(allowed["ok"])
	var first: Dictionary = CreatedFighters.try_change(created, "custom", "Zip", _look(), 900, NONE)
	assert_true(first["ok"], "the first stays changeable without CREATOR")
	var unknown: Dictionary = CreatedFighters.try_change(
		created, "custom-9", "Zip", _look(), 900, CREATOR
	)
	assert_eq(unknown["reason"], "unknown")


func test_a_change_raises_rev_keeps_the_rest_and_never_looks_at_the_hacks() -> void:
	var created: Array[Dictionary] = _made(1)
	created[0]["skins"] = [{"id": "s1"}]
	var look: Dictionary = _look({"type": "tank", "main": "ff8a1a"})
	var changed: Dictionary = CreatedFighters.try_change(
		created, "custom", " Zip ", look, 500, NONE
	)
	var row: Dictionary = changed["created"][0]
	assert_eq(row["name"], "Zip")
	assert_eq(row["look"]["type"], "tank")
	assert_eq(row["look"]["main"], "ff8a1a")
	assert_eq(row["rev"], 1)
	assert_eq(row["skins"], [{"id": "s1"}])
	assert_eq(created[0]["rev"], 0, "the argument is not changed")
	var again: Dictionary = CreatedFighters.try_change(
		changed["created"], "custom", "Zap", look, 500, CREATOR
	)
	assert_eq(again["created"][0]["rev"], 2)
	assert_eq(again["created"][0]["look"], row["look"], "nothing of the hacks is stored")


func test_a_created_row_is_a_catalogue_row() -> void:
	var created: Array[Dictionary] = _made(1)
	var row: Dictionary = CreatedFighters.row(created[0])
	assert_eq(row["id"], "custom")
	assert_eq(row["name"], "F0")
	assert_eq(row["rarity"], "Epic")
	assert_eq(row["type"], "thrower")
	assert_eq(row["idea"], "")
	assert_true(row["created"])
	assert_false(row["unlocked"])
	assert_eq(row["skins"].size(), 1)
	assert_eq(row["skins"][0]["id"], Fighters.DEFAULT_SKIN)


func test_the_created_cards_come_after_the_last_unlocked_fighter() -> void:
	var created: Array[Dictionary] = _made(2)
	var catalogue: Array[String] = ["a", "b", "c", "d", "e"]
	var unlocked: Array[String] = ["a", "c", "d"]
	var order: Array[String] = CreatedFighters.list_order(catalogue, created, unlocked, NONE)
	assert_eq(order, ["a", "c", "d", "custom", "custom-2", "b", "e"] as Array[String])
	assert_eq(order[3], "custom", "with 3 unlocked fighters it is the 4th card")
	var all: Array[String] = [Hacks.UNLOCK_ALL]
	var open: Array[String] = CreatedFighters.list_order(catalogue, created, unlocked, all)
	assert_eq(open.size(), 7)
	assert_eq(open[5], "custom", "UNLOCK_ALL unlocks the whole catalogue")


func test_the_mode_never_disagrees_with_the_price() -> void:
	var none: Array[Dictionary] = []
	assert_eq(CreatedFighters.mode(none, NONE, ""), "create")
	assert_eq(CreatedFighters.cost(none, "", NONE), 0, "a free Create button")
	var created: Array[Dictionary] = _made(2)
	assert_eq(CreatedFighters.mode(created, CREATOR, ""), "create", "an extra")
	assert_eq(CreatedFighters.cost(created, "", CREATOR), 500)
	assert_eq(CreatedFighters.mode(created, CREATOR, "custom-2"), "change")
	assert_eq(CreatedFighters.cost(created, "custom-2", CREATOR), 500)
	assert_eq(CreatedFighters.mode(created, NONE, "custom-2"), "change")
	assert_eq(CreatedFighters.cost(created, "custom-2", INFINITY), 0)
