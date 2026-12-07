extends GutTest
## The hack screen and the world-coin codes (spec 18, Step 15; S14–S16, S22, D11, D12): typed,
## scanned and start-link codes, the refusal with its date, the list of used codes.

const HACK_SCREEN: PackedScene = preload("res://scenes/hack_screen.tscn")
const TEST_SAVE: String = "user://test/hack_screen_worlds_save.json"
const CONTENT: String = "Margin/Column/Scroll/Content/"
const EDIT_PATH: String = CONTENT + "CodeRow/CodeEdit"
const MESSAGE_PATH: String = CONTENT + "Message"
const LIST_PATH: String = CONTENT + "WorldList"
const START: int = 1_800_000_000
const DAY: int = 86400
# 30 days after START: 14 February 2027, 08:00 UTC.
const DATES: Dictionary = {
	"en": "02/14/2027",
	"de": "14.02.2027",
	"gsw": "14.02.2027",
	"es": "14/02/2027",
	"it": "14/02/2027",
}

var _player_save_path: String = ""
var _now: int = START
var _server_calls: int = 0


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	_now = START
	_server_calls = 0
	GameState.clock = func() -> int: return _now
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		_server_calls += 1
		return {"status": 404, "body": '{"detail": "Unknown code"}'}


func after_each() -> void:
	HackServer.fake_responder = Callable()
	GameState.start_code = ""
	Profile.set_language("en")


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _open() -> Control:
	var screen: Control = autofree(HACK_SCREEN.instantiate())
	screen.utc_offset_minutes = 0
	add_child(screen)
	return screen


func _code(index: int) -> String:
	return WorldCoinCodes.CODES[index]["code"]


func _rows(screen: Control) -> Array[Array]:
	var rows: Array[Array] = []
	for row: Control in screen.get_node(LIST_PATH).get_children():
		var description: Label = row.get_node_or_null("Description")
		rows.append([row.name, (row.get_node("Title") as Label).text, description])
	return rows


func test_a_typed_a_scanned_and_a_start_link_code_give_the_same_result() -> void:
	var link: String = Hacks.link("http://localhost:8060/", _code(0))
	for way: String in ["typed", "scanned", "link"]:
		GameState.reset()
		var screen: Control = _open()
		match way:
			"typed":
				await screen.submit(" " + _code(0).to_lower() + " ")
			"scanned":
				screen.scanner.scanned.emit(link)
				await wait_process_frames(2)
			"link":
				screen.queue_free()
				GameState.start_code = _code(0)
				screen = _open()
				await wait_process_frames(2)
		assert_eq(GameState.worlds.coins, 500, way)
		assert_eq(screen.get_node(MESSAGE_PATH).text, "+500 world coins!", way)
		assert_eq(screen.get_node(EDIT_PATH).text, "", way)
		assert_not_null(screen.get_node_or_null("Stars"), "%s: the celebration plays" % way)
		screen.queue_free()
		await wait_process_frames(1)
	assert_eq(_server_calls, 0, "the server is never asked about a world-coin code")


func test_a_1000_code_gives_1000_coins() -> void:
	var screen: Control = _open()
	await screen.submit(_code(5))
	assert_eq(GameState.worlds.coins, 1000)
	assert_eq(screen.get_node(MESSAGE_PATH).text, "+1000 world coins!")


func test_a_second_use_is_refused_with_the_date_it_works_again() -> void:
	var screen: Control = _open()
	await screen.submit(_code(0))
	_now = START + DAY
	await screen.submit(_code(0))
	assert_eq(
		screen.get_node(MESSAGE_PATH).text, "Already used. This code works again on 02/14/2027."
	)
	assert_eq(GameState.worlds.coins, 500, "nothing was paid again")
	_now = START + 30 * DAY
	await screen.submit(_code(0))
	assert_eq(GameState.worlds.coins, 1000, "30 days later it works again")


func test_the_refusal_is_written_in_every_language_and_follows_a_switch() -> void:
	var screen: Control = _open()
	await screen.submit(_code(0))
	await screen.submit(_code(0))
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		var expected: String = Strings.in_language(
			language_id, "worlds.codeWait", {"date": DATES[language_id]}
		)
		assert_eq(screen.get_node(MESSAGE_PATH).text, expected, language_id)
		assert_true(expected.contains(DATES[language_id]), language_id)


func test_the_list_of_used_codes_has_the_amount_and_when_it_works_again() -> void:
	var screen: Control = _open()
	assert_eq(_rows(screen).size(), 1)
	assert_eq(_rows(screen)[0][1], "No world-coin code used yet")
	await screen.submit(_code(0))
	await screen.submit(_code(5))
	var rows: Array[Array] = _rows(screen)
	assert_eq(rows.size(), 2)
	assert_eq(rows[0][0], "Row_" + _code(0))
	assert_eq(rows[0][1], "%s · 500 world coins" % _code(0))
	assert_eq((rows[0][2] as Label).text, "Works again on 02/14/2027")
	assert_eq(rows[1][1], "%s · 1000 world coins" % _code(5))
	_now = START + 30 * DAY
	GameState.progress_changed.emit()
	rows = _rows(screen)
	assert_eq((rows[0][2] as Label).text, "Ready again")
	Profile.set_language("de")
	assert_eq(_rows(screen)[0][1], "%s · 500 Weltmünzen" % _code(0))
	assert_eq((_rows(screen)[0][2] as Label).text, "Wieder bereit")
	assert_eq(screen.get_node(CONTENT + "WorldTitle").text, "Benutzte Weltmünzen-Codes")


func test_the_list_follows_the_account_and_a_reset() -> void:
	var screen: Control = _open()
	GameState.worlds.redeem(_code(1), _now)
	assert_eq(_rows(screen)[0][0], "Row_" + _code(1), "a code used elsewhere shows at once")
	Profile.reset_current()
	assert_eq(_rows(screen)[0][1], "No world-coin code used yet", "a reset forgets the codes")
	await screen.submit(_code(1))
	assert_eq(GameState.worlds.coins, 500, "after a reset the code works at once")


func test_a_code_the_game_does_not_know_still_goes_to_the_server() -> void:
	var screen: Control = _open()
	await screen.submit("NOPE")
	assert_eq(_server_calls, 1)
	assert_eq(screen.get_node(MESSAGE_PATH).text, "Unknown code")
	assert_eq(GameState.worlds.coins, 0)
