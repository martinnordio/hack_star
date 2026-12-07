extends GutTest
## The hack names and descriptions (spec 15 Step 15, D5, D20; S35, S38): every hack has a name and
## a description in the five languages, CREATOR says it lets you create more fighters, the hack
## screen lists name, time left and description, CREATOR typed or scanned lasts 3 days and
## starts 3 new days when entered again, and the QR page rows show the same texts.

const HACK_SCREEN: PackedScene = preload("res://scenes/hack_screen.tscn")
const QR_PAGE: PackedScene = preload("res://scenes/qr_page.tscn")
const TEST_SAVE: String = "user://test/hack_descriptions.json"
const LIST_PATH: String = "Margin/Column/Scroll/Content/ActiveList"
const CREATOR_BODY: String = '{"id": "creator", "code": "CREATOR", "name": "Creator"}'
const LIST_BODY: String = (
	'[{"id": "infinite_credits", "code": "INFINITY", "name": "Unlimited credits"},'
	+ '{"id": "hypercharge", "code": "HYPERCHARGE", "name": "Hypercharge"},'
	+ '{"id": "unlock_all", "code": "OPENSESAME", "name": "Unlock everything"},'
	+ '{"id": "power22", "code": "POWER22", "name": "Power 22"},'
	+ '{"id": "creator", "code": "CREATOR", "name": "Unlocks the fighter you created."}]'
)
const START: int = 1_764_000_000
## What CREATOR's description says in each language, and a word it must not have (S35).
const CREATOR_SAYS: Dictionary = {
	"en": "create more fighters",
	"de": "weitere Kämpfer erstellen",
	"gsw": "wiiteri Kämpfer mache",
	"es": "crear más luchadores",
	"it": "creare altri combattenti",
}
const NOT_UNLOCKING: Array[String] = ["unlock", "freischalt", "desbloque", "sblocc", "fighter you"]

var _player_save_path: String = ""
var _now: int = START


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return ["en"]
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": 200, "body": CREATOR_BODY}


func after_each() -> void:
	HackServer.fake_responder = Callable()
	GameState.start_code = ""


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _show_screen() -> Control:
	var screen: Control = autofree(HACK_SCREEN.instantiate())
	add_child(screen)
	return screen


func _rows(screen: Control) -> Array[Control]:
	var rows: Array[Control] = []
	for row: Node in screen.get_node(LIST_PATH).get_children():
		rows.append(row)
	return rows


func test_every_hack_has_a_name_and_a_description_in_all_five_languages() -> void:
	for id: String in Hacks.ids():
		for language: String in Languages.IDS:
			Strings.use(language)
			assert_ne(Hacks.display_name(id), id, "%s name in %s" % [id, language])
			assert_gt(Hacks.description(id).length(), 10, "%s description in %s" % [id, language])
	Strings.use("en")
	assert_eq(Hacks.display_name("nope"), "nope", "an unknown id shows itself")
	assert_eq(Hacks.description("nope"), "")


func test_creator_says_it_lets_you_create_more_fighters_in_every_language() -> void:
	for language: String in CREATOR_SAYS:
		Strings.use(language)
		var text: String = Hacks.description(Hacks.CREATOR)
		assert_string_contains(text, CREATOR_SAYS[language])
		for word: String in NOT_UNLOCKING:
			assert_false(text.to_lower().contains(word), "%s: no '%s'" % [language, word])
	Strings.use("en")


func test_creator_typed_is_listed_with_3_days_and_its_description() -> void:
	var screen: Control = _show_screen()
	await screen.submit("creator")
	assert_true(GameState.has_hack(Hacks.CREATOR))
	var rows: Array[Control] = _rows(screen)
	assert_eq(rows.size(), 1)
	assert_eq((rows[0].get_node("Title") as Label).text, "Creator · 3 days left")
	assert_eq((rows[0].get_node("Description") as Label).text, "Lets you create more fighters.")


func test_creator_scanned_is_accepted_like_a_typed_code() -> void:
	var screen: Control = _show_screen()
	screen.scanner.scanned.emit("http://localhost:8060/?hack=CREATOR")
	await wait_process_frames(3)
	assert_true(GameState.has_hack(Hacks.CREATOR))
	assert_eq((_rows(screen)[0].get_node("Title") as Label).text, "Creator · 3 days left")


func test_entering_creator_again_while_active_starts_3_new_days() -> void:
	var screen: Control = _show_screen()
	await screen.submit("CREATOR")
	_now += 2 * Hacks.DAY_SECONDS
	await screen.submit("CREATOR")
	assert_eq(GameState.hack_until[Hacks.CREATOR], _now + Hacks.TIMED_SECONDS)
	assert_eq((_rows(screen)[0].get_node("Title") as Label).text, "Creator · 3 days left")


func test_the_hack_list_changes_language_at_once() -> void:
	var screen: Control = _show_screen()
	await screen.submit("CREATOR")
	Profile.set_language("de")
	var row: Control = _rows(screen)[0]
	assert_string_contains((row.get_node("Title") as Label).text, "Creator")
	assert_eq(
		(row.get_node("Description") as Label).text,
		"Mit CREATOR kannst du weitere Kämpfer erstellen."
	)
	Profile.set_language("en")


func test_the_qr_page_lists_five_codes_with_the_game_texts_not_the_servers() -> void:
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": 200, "body": LIST_BODY}
	var page: Control = autofree(QR_PAGE.instantiate())
	add_child(page)
	page.submit_password(QrPassword.PASSWORD)
	await wait_process_frames(2)
	var rows: Node = page.get_node("Margin/Column/Scroll/Content/Rows")
	assert_eq(rows.get_child_count(), 5)
	var creator: Node = rows.get_node("CREATOR/Column")
	assert_eq((creator.get_node("Name") as Label).text, "Creator")
	assert_eq((creator.get_node("Description") as Label).text, "Lets you create more fighters.")
	for row: Node in rows.get_children():
		assert_false(
			(row.get_node("Column/Description") as Label).text.is_empty(), "%s has one" % row.name
		)
	Profile.set_language("es")
	assert_eq((creator.get_node("Name") as Label).text, "Creador")
	assert_eq((creator.get_node("Description") as Label).text, "Te permite crear más luchadores.")
	Profile.set_language("en")
