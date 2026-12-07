extends GutTest
## The world-coin codes and the 30-day rule (spec 18, Step 12; S14, S15, S17, D11):
## `WorldCoinCodes`, pure.

const DAY: int = 86400
const START: int = 1_800_000_000
# The server's hack codes (`server/`): a world-coin code must never equal one of them.
const SERVER_CODES: Array[String] = ["INFINITY", "OPENSESAME", "POWER22", "HYPERCHARGE", "CREATOR"]
const ALPHABET: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"


func after_each() -> void:
	Strings.use("en")


func _codes() -> Array[String]:
	var list: Array[String] = []
	for entry: Dictionary in WorldCoinCodes.CODES:
		list.append(entry["code"])
	return list


func _first_code() -> String:
	return WorldCoinCodes.CODES[0]["code"]


func test_there_are_ten_codes_five_of_500_and_five_of_1000() -> void:
	assert_eq(WorldCoinCodes.CODES.size(), 10)
	var of_500: int = 0
	var of_1000: int = 0
	for entry: Dictionary in WorldCoinCodes.CODES:
		if entry["coins"] == 500:
			of_500 += 1
		elif entry["coins"] == 1000:
			of_1000 += 1
	assert_eq(of_500, 5)
	assert_eq(of_1000, 5)
	assert_eq(WorldCoinCodes.WAIT_DAYS, 30)


func test_the_codes_are_unique_eight_characters_of_the_alphabet() -> void:
	var seen: Dictionary = {}
	for code: String in _codes():
		assert_eq(code.length(), 8, code)
		for character: String in code:
			assert_true(ALPHABET.contains(character), "%s has %s" % [code, character])
		assert_false(seen.has(code), "%s is twice in the list" % code)
		seen[code] = true


func test_no_code_is_a_server_code_or_derived_from_another() -> void:
	var codes: Array[String] = _codes()
	for code: String in codes:
		assert_false(SERVER_CODES.has(code), code)
		for server: String in SERVER_CODES:
			assert_false(code.contains(server), "%s contains %s" % [code, server])
	for i: int in codes.size():
		for j: int in range(i + 1, codes.size()):
			for start: int in range(0, 5):
				var piece: String = codes[i].substr(start, 4)
				assert_false(
					codes[j].contains(piece), "%s and %s share %s" % [codes[i], codes[j], piece]
				)


func test_a_code_is_found_by_case_spaces_and_inside_a_link() -> void:
	var code: String = _first_code()
	assert_eq(WorldCoinCodes.find(code)["code"], code)
	assert_eq(WorldCoinCodes.find("  %s  " % code.to_lower())["code"], code)
	assert_eq(WorldCoinCodes.find("https://example.org/game/?hack=%s" % code)["code"], code)
	assert_eq(
		WorldCoinCodes.find("https://example.org/?x=1&hack=%s#top" % code.to_lower())["code"], code
	)
	assert_true(WorldCoinCodes.find("INFINITY").is_empty())
	assert_true(WorldCoinCodes.find("").is_empty())
	assert_true(WorldCoinCodes.find("https://example.org/?hack=NOPE").is_empty())


func test_the_first_use_gives_the_coins_and_records_the_time() -> void:
	var used: Dictionary = {}
	var result: Dictionary = WorldCoinCodes.try_use(_first_code(), used, START)
	assert_eq(result["status"], WorldCoinCodes.STATUS_WORLD_COINS)
	assert_eq(result["coins"], 500)
	assert_eq(result["used_codes"], {_first_code(): START})
	assert_eq(used, {}, "the argument is not changed")
	var big: Dictionary = WorldCoinCodes.try_use(
		WorldCoinCodes.CODES[9]["code"].to_lower(), {}, START
	)
	assert_eq(big["coins"], 1000)


func test_a_second_use_before_30_days_is_refused_with_the_date() -> void:
	var used: Dictionary = {_first_code(): START}
	var just_before: int = START + 30 * DAY - 3600
	var result: Dictionary = WorldCoinCodes.try_use(_first_code(), used, just_before)
	assert_eq(result["status"], WorldCoinCodes.STATUS_WAIT)
	assert_eq(result["coins"], 0)
	assert_eq(result["until"], START + 30 * DAY)
	assert_eq(result["until"], WorldCoinCodes.again_at(START))
	assert_eq(result["used_codes"], used, "a refusal changes nothing")


func test_exactly_30_days_later_the_code_works_again() -> void:
	var used: Dictionary = {_first_code(): START}
	var result: Dictionary = WorldCoinCodes.try_use(_first_code(), used, START + 30 * DAY)
	assert_eq(result["status"], WorldCoinCodes.STATUS_WORLD_COINS)
	assert_eq(result["used_codes"][_first_code()], START + 30 * DAY, "the new time is kept")


func test_another_account_and_a_reset_have_their_own_30_days() -> void:
	var mine: Dictionary = WorldCoinCodes.try_use(_first_code(), {}, START)["used_codes"]
	var theirs: Dictionary = {}
	assert_eq(
		WorldCoinCodes.try_use(_first_code(), theirs, START + DAY)["status"],
		WorldCoinCodes.STATUS_WORLD_COINS
	)
	assert_eq(
		WorldCoinCodes.try_use(_first_code(), mine, START + DAY)["status"],
		WorldCoinCodes.STATUS_WAIT
	)
	assert_eq(
		WorldCoinCodes.try_use(_first_code(), {}, START + DAY)["status"],
		WorldCoinCodes.STATUS_WORLD_COINS,
		"after a reset ({}) every code works at once"
	)


func test_an_unknown_text_is_not_a_world_coin_code() -> void:
	var result: Dictionary = WorldCoinCodes.try_use("INFINITY", {}, START)
	assert_eq(result["status"], WorldCoinCodes.STATUS_UNKNOWN)
	assert_eq(result["coins"], 0)
	assert_eq(result["used_codes"], {})


func test_entries_list_only_used_codes_with_their_dates() -> void:
	var second: String = WorldCoinCodes.CODES[1]["code"]
	var used: Dictionary = {second: START, _first_code(): START - 40 * DAY}
	var list: Array[Dictionary] = WorldCoinCodes.entries(used, START + DAY)
	assert_eq(list.size(), 2)
	assert_eq(list[0]["code"], _first_code(), "in the order of the list")
	assert_eq(list[0]["used_at"], START - 40 * DAY)
	assert_eq(list[0]["again_at"], START - 10 * DAY)
	assert_true(list[0]["ready"])
	assert_eq(list[1]["code"], second)
	assert_eq(list[1]["again_at"], START + 30 * DAY)
	assert_false(list[1]["ready"])
	assert_eq(list[1]["coins"], 500)
	assert_true(WorldCoinCodes.entries({}, START).is_empty())
	assert_true(WorldCoinCodes.entries({"ZZZZZZZZ": START}, START).is_empty(), "unknown dropped")


func test_the_date_text_is_in_each_language_and_follows_the_offset() -> void:
	var expected: Dictionary = {
		"en": "03/15/2027",
		"de": "15.03.2027",
		"gsw": "15.03.2027",
		"es": "15/03/2027",
		"it": "15/03/2027",
	}
	var noon: int = int(Time.get_unix_time_from_datetime_string("2027-03-15T12:00:00"))
	for id: String in Languages.IDS:
		Strings.use(id)
		assert_eq(WorldCoinCodes.date_text(noon, 0), expected[id], id)
	Strings.use("de")
	assert_eq(WorldCoinCodes.date_text(noon, 13 * 60), "16.03.2027", "UTC+13 is the next day")
	assert_eq(WorldCoinCodes.date_text(noon, -13 * 60), "14.03.2027", "UTC-13 is the day before")


func test_amounts_days_and_list_are_read_only_from_the_one_file() -> void:
	var table: Array[Dictionary] = [{"code": "TESTCODE", "coins": 77}]
	assert_eq(WorldCoinCodes.find("testcode", table)["coins"], 77)
	assert_true(WorldCoinCodes.find(_first_code(), table).is_empty())
	var result: Dictionary = WorldCoinCodes.try_use("TESTCODE", {}, START, table, 2)
	assert_eq(result["coins"], 77)
	var again: Dictionary = WorldCoinCodes.try_use(
		"TESTCODE", result["used_codes"], START + 2 * DAY - 1, table, 2
	)
	assert_eq(again["status"], WorldCoinCodes.STATUS_WAIT)
	assert_eq(again["until"], START + 2 * DAY)
	assert_eq(
		(
			WorldCoinCodes
			. try_use("TESTCODE", result["used_codes"], START + 2 * DAY, table, 2)["status"]
		),
		WorldCoinCodes.STATUS_WORLD_COINS
	)
	assert_eq(
		WorldCoinCodes.entries(result["used_codes"], START, table, 2)[0]["again_at"],
		START + 2 * DAY
	)
	for script_path: String in [
		"res://game/hacks.gd", "res://game/world_coins.gd", "res://game/game_state.gd"
	]:
		var source: String = FileAccess.get_file_as_string(script_path)
		for code: String in _codes():
			assert_false(source.contains(code), "%s names %s" % [script_path, code])
