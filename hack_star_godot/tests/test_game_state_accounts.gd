extends GutTest
## `GameState` works on the accounts (spec 15 Step 4, S3 — the state, S4, S5, S28, D6, D7, D9):
## the old save becomes "Player 1", a version 4 book reloads with every account, and two game
## states on one file (two tabs) merge per account.

const GAME_STATE: GDScript = preload("res://scenes/autoload/game_state.gd")
const TEST_SAVE: String = "user://test/game_state_accounts.json"
const LEGACY_SAVE: String = "user://test/game_state_accounts_legacy.json"
const START: int = 1_764_000_000

var _now: int = START
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	DirAccess.remove_absolute(LEGACY_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	DirAccess.remove_absolute(LEGACY_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _open_tab() -> Node:
	var tab: Node = autofree(GAME_STATE.new())
	tab.reset()
	tab.save_path = TEST_SAVE
	tab.clock = func() -> int: return _now
	tab.load_saved()
	return tab


# A progress of a new account with these changes.
func _progress(changes: Dictionary) -> Dictionary:
	var progress: Dictionary = Progress.starting()
	progress.merge(changes, true)
	return progress


func _write_three_accounts(current: String) -> void:
	var hacks: Array[Dictionary] = [
		{"id": "infinite_credits", "until": START + Hacks.TIMED_SECONDS}
	]
	var accounts: Array[Dictionary] = [
		Accounts.entry("a1", "Mattia", "de", _progress({"credits": 111}), []),
		(
			Accounts
			. entry(
				"a2",
				"Luca",
				"it",
				_progress(
					{
						"credits": 222,
						"unlocked": ["blaze", "rocko", "turbo", "marina", "pixel"],
						"owned_skins": ["blaze:lava"],
					}
				),
				hacks
			)
		),
		Accounts.entry("a3", "Nora", "es", _progress({"credits": 333}), []),
	]
	SaveFiles.write_book(TEST_SAVE, AccountsData.book(accounts, current, 4))


func test_a_first_start_with_only_an_old_save_makes_it_player_1() -> void:
	var hacks: Dictionary[String, int] = {"power22": Hacks.FOREVER}
	var progress: Dictionary = {
		"credits": 321,
		"trophies": {"blaze": 1300},
		"unlocked": ["blaze", "rocko", "turbo", "pixel"],
		"selected_fighter": "rocko",
	}
	var old_text: String = SaveData.to_json(hacks, progress, 3)
	var file: FileAccess = FileAccess.open(LEGACY_SAVE, FileAccess.WRITE)
	file.store_string(old_text)
	file.close()
	GameState.legacy_save_path = LEGACY_SAVE
	GameState.load_saved()
	assert_eq(GameState.accounts.size(), 1)
	assert_eq(GameState.accounts[0]["name"], "Player 1")
	assert_eq(GameState.current_account, "a1")
	assert_eq(GameState.credits, 321)
	assert_eq(GameState.trophies["blaze"], 1300)
	assert_true(GameState.unlocked.has("pixel"))
	assert_eq(GameState.selected_fighter, "rocko")
	assert_true(GameState.has_hack("power22"))
	var locales: Array[String] = [OS.get_locale()]
	assert_eq(GameState.language, Languages.from_locales(locales))
	assert_false(FileAccess.file_exists(TEST_SAVE), "loading writes nothing")
	GameState.save()
	assert_true(FileAccess.file_exists(TEST_SAVE), "the next save writes version 4")
	assert_eq(FileAccess.get_file_as_string(LEGACY_SAVE), old_text, "the old save is as it was")
	GameState.legacy_save_path = ""
	GameState.reset()
	GameState.load_saved()
	assert_eq(GameState.credits, 321, "read from the new store")
	assert_true(GameState.has_hack("power22"))


func test_the_accounts_store_wins_over_the_old_save() -> void:
	_write_three_accounts("a1")
	var file: FileAccess = FileAccess.open(LEGACY_SAVE, FileAccess.WRITE)
	file.store_string('{"version": 3, "revision": 1, "hacks": [], "progress": {"credits": 5}}')
	file.close()
	GameState.legacy_save_path = LEGACY_SAVE
	GameState.load_saved()
	assert_eq(GameState.accounts.size(), 3)
	assert_eq(GameState.credits, 111)


func test_a_version_4_save_comes_back_with_every_account_and_the_current_one() -> void:
	_write_three_accounts("a2")
	GameState.load_saved()
	assert_eq(GameState.accounts.size(), 3)
	assert_eq(GameState.current_account, "a2")
	assert_eq(GameState.credits, 222)
	assert_eq(GameState.language, "it")
	assert_eq(Strings.language, "it")
	assert_true(GameState.has_hack("infinite_credits"))
	assert_true(GameState.owns_skin("blaze", "lava"))
	GameState.save()
	var book: Dictionary = SaveFiles.read_book(TEST_SAVE, _now)
	assert_eq(book["current"], "a2")
	assert_eq(book["accounts"].size(), 3)
	assert_eq(Accounts.find(book["accounts"], "a1")["progress"]["credits"], 111)
	assert_eq(Accounts.find(book["accounts"], "a3")["progress"]["credits"], 333)


func test_two_accounts_do_not_share_progress() -> void:
	_write_three_accounts("a1")
	GameState.load_saved()
	assert_eq(GameState.credits, 111)
	assert_false(GameState.unlocked.has("pixel"))
	assert_false(GameState.has_hack("infinite_credits"))
	GameState.credits = 150
	GameState.trophies["blaze"] = 1400
	GameState.save()
	GameState.current_account = "a2"
	GameState.load_saved()
	assert_eq(GameState.credits, 222)
	assert_eq(GameState.trophies["blaze"], 0, "a new account has no trophies")
	assert_true(GameState.unlocked.has("pixel"))
	assert_true(GameState.owns_skin("blaze", "lava"))
	assert_true(GameState.has_hack("infinite_credits"))
	assert_eq(GameState.language, "it")
	GameState.current_account = "a1"
	GameState.load_saved()
	assert_eq(GameState.credits, 150)
	assert_eq(GameState.trophies["blaze"], 1400)
	assert_false(GameState.owns_skin("blaze", "lava"))
	assert_false(GameState.has_hack("infinite_credits"))
	assert_eq(GameState.language, "de")


func test_a_current_account_that_is_set_wins_over_the_files_current() -> void:
	_write_three_accounts("a1")
	GameState.current_account = "a3"
	GameState.load_saved()
	assert_eq(GameState.credits, 333)
	assert_eq(GameState.current_account, "a3")
	GameState.current_account = "gone"
	GameState.load_saved()
	assert_eq(GameState.current_account, "a1", "an account that is not in the book is ignored")


func test_another_tabs_new_account_appears_after_sync_from_store() -> void:
	var first: Node = _open_tab()
	first.save()
	var second: Node = _open_tab()
	var added: Dictionary = Accounts.add(second.accounts, "Mia", "en", _now)
	second.accounts = added["accounts"]
	second.save()
	assert_eq(first.accounts.size(), 1)
	watch_signals(first)
	assert_true(first.sync_from_store())
	assert_eq(first.accounts.size(), 2)
	assert_eq(first.accounts[1]["name"], "Mia")
	assert_signal_emitted(first, "progress_changed")


func test_a_save_keeps_the_accounts_another_tab_added() -> void:
	var first: Node = _open_tab()
	first.save()
	var second: Node = _open_tab()
	second.accounts = Accounts.add(second.accounts, "Mia", "en", _now)["accounts"]
	second.save()
	first.award_trophies("blaze", Match.Result.VICTORY)
	var book: Dictionary = SaveFiles.read_book(TEST_SAVE, _now)
	assert_eq(book["accounts"].size(), 2)
	assert_eq(first.accounts.size(), 2)


func test_credits_paid_here_are_not_given_back_by_an_unsynced_game() -> void:
	var first: Node = _open_tab()
	first.save()
	var second: Node = _open_tab()
	first.credits = 0
	first.save()
	second.earn_credits(100)
	assert_eq(second.credits, 100, "the payment stays, the earning is added")
	assert_eq(SaveFiles.read(TEST_SAVE, _now)["progress"]["credits"], 100)


func test_earnings_in_two_games_add_up_and_credits_never_go_below_0() -> void:
	var first: Node = _open_tab()
	first.save()
	var second: Node = _open_tab()
	first.earn_credits(40)
	second.earn_credits(60)
	var start: int = SampleProgress.CREDITS
	assert_eq(second.credits, start + 100)
	first.credits = 0
	first.save()
	second.credits = 0
	second.save()
	assert_eq(SaveFiles.read(TEST_SAVE, _now)["progress"]["credits"], 0)


func test_replace_on_save_writes_this_games_progress_without_the_union() -> void:
	var first: Node = _open_tab()
	first.save()
	var second: Node = _open_tab()
	second.unlocked.append("pixel")
	second.trophies["blaze"] = 2000
	second.save()
	first.unlocked = Fighters.start_unlocked()
	first.trophies["blaze"] = 0
	first.credits = 0
	var replaced: Array[String] = ["a1"]
	first.replace_on_save = replaced
	first.save()
	var progress: Dictionary = SaveFiles.read(TEST_SAVE, _now)["progress"]
	assert_false(progress["unlocked"].has("pixel"))
	assert_eq(progress["trophies"]["blaze"], 0)
	assert_eq(progress["credits"], 0)
	assert_true(first.replace_on_save.is_empty())
	assert_false(first.unlocked.has("pixel"))


func test_a_save_does_not_change_the_language_or_the_fighters_in_use() -> void:
	Strings.use("es")
	var ids: Array[String] = Fighters.ids()
	GameState.save()
	assert_eq(Strings.language, "es")
	assert_eq(Fighters.ids(), ids)
	Strings.use("en")
