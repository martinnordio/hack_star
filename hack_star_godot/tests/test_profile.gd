extends GutTest
## `Profile`, the autoload of the accounts and the language (spec 15 Step 5, S1, S2, S3, S4, S6,
## S20, S23, D7, D11): up to 5 accounts, names refused with their reasons, a new account starting
## like a new player in the browser's language, switching, the reset of one account and the
## language of an account.

const TEST_SAVE: String = "user://test/profile.json"
const START: int = 1_764_000_000

var _now: int = START
var _player_save_path: String = ""
var _locales: Array[String] = ["en-US"]


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = START
	_locales = ["en-US"]
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return _locales


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	Profile.locales_source = Callable()
	GameState.save_path = _player_save_path
	GameState.reset()


# A new game state that reads the file, as a reload of the page does.
func _reload() -> void:
	GameState.reset()
	GameState.clock = func() -> int: return _now
	GameState.load_saved()


func _add(account_name: String) -> String:
	_now += 1
	var result: Dictionary = Profile.add_account(account_name)
	assert_true(result["ok"], "adding %s" % account_name)
	return result["id"]


func test_five_accounts_and_no_sixth() -> void:
	for account_name: String in ["Luca", "Sara", "Tom", "Eva"]:
		_add(account_name)
	assert_eq(Profile.account_names().size(), 5)
	var result: Dictionary = Profile.add_account("Max")
	assert_false(result["ok"])
	assert_eq(result["reason"], Accounts.REASON_FULL)
	assert_eq(Accounts.problem_text(result["reason"]), "You can have up to 5 accounts")
	assert_eq(Profile.account_names().size(), 5)
	assert_eq(Profile.current_name(), "Eva", "a refused add does not switch")


func test_names_are_checked() -> void:
	assert_eq(Profile.add_account("")["reason"], Accounts.REASON_EMPTY)
	assert_eq(Profile.add_account("   ")["reason"], Accounts.REASON_EMPTY)
	assert_eq(Profile.add_account("a".repeat(17))["reason"], Accounts.REASON_LONG)
	assert_eq(Profile.add_account("PLAYER 1")["reason"], Accounts.REASON_TAKEN)
	assert_eq(Profile.account_names(), ["Player 1"] as Array[String])
	assert_true(Profile.add_account("a".repeat(16))["ok"], "16 characters are allowed")
	assert_eq(Profile.account_names().size(), 2)


func test_rename_keeps_the_progress_and_checks_the_name() -> void:
	GameState.credits = 777
	GameState.trophies["blaze"] = 321
	var id: String = GameState.accounts[0]["id"]
	assert_true(Profile.rename_account(id, "  Mattia ")["ok"])
	assert_eq(Profile.current_name(), "Mattia")
	assert_eq(GameState.credits, 777)
	assert_eq(GameState.trophies["blaze"], 321)
	var luca: String = _add("Luca")
	assert_eq(Profile.rename_account(luca, "mattia")["reason"], Accounts.REASON_TAKEN)
	assert_eq(Profile.rename_account(luca, "")["reason"], Accounts.REASON_EMPTY)
	assert_eq(Profile.rename_account(luca, "b".repeat(17))["reason"], Accounts.REASON_LONG)
	assert_eq(Profile.rename_account("nobody", "Zoe")["reason"], Accounts.REASON_UNKNOWN)
	assert_true(Profile.rename_account(luca, "LUCA")["ok"], "its own name in other case")
	_reload()
	assert_eq(Profile.account_names(), ["Mattia", "LUCA"] as Array[String])
	GameState.current_account = id
	GameState.load_saved()
	assert_eq(GameState.credits, 777, "the rename kept the progress in the file")


func test_a_new_account_starts_like_a_new_player() -> void:
	GameState.credits = 9_999
	GameState.unlocked.append("pixel")
	var id: String = _add("Luca")
	assert_eq(GameState.current_account, id)
	assert_eq(Profile.current_name(), "Luca")
	assert_eq(GameState.credits, 500)
	for fighter_id: String in Fighters.ids():
		assert_eq(GameState.trophies[fighter_id], 0, "%s has no trophies" % fighter_id)
		assert_eq(GameState.power_of(fighter_id), 1)
	assert_eq(GameState.unlocked, Fighters.start_unlocked())
	assert_true(GameState.owned_skins.is_empty())
	assert_eq(GameState.selected_fighter, "blaze")


func test_the_new_account_speaks_the_browsers_language() -> void:
	_locales = ["de-CH", "en"]
	_add("Luca")
	assert_eq(GameState.language, "gsw")
	assert_eq(Strings.language, "gsw")
	_locales = ["fr-FR", "fr"]
	_add("Sara")
	assert_eq(GameState.language, "en", "French is not spoken: English")
	_locales = ["it-IT"]
	_add("Tom")
	assert_eq(GameState.language, "it")
	assert_eq(Strings.t("accounts.add"), "Aggiungi account")


func test_a_new_device_takes_the_browsers_language() -> void:
	_locales = ["es-MX"]
	GameState.reset()
	Profile._ready()
	assert_eq(GameState.language, "es")
	assert_eq(Strings.language, "es")
	assert_eq(GameState.accounts[0]["language"], "es")
	GameState.load_saved()
	assert_eq(GameState.language, "es", "no file: nothing replaces it")


func test_a_device_with_a_save_keeps_its_language() -> void:
	SaveFiles.write(TEST_SAVE, Progress.starting(), {}, 1, "de")
	_locales = ["es-MX"]
	GameState.reset()
	GameState.load_saved()
	Profile._ready()
	assert_eq(GameState.language, "de")


func test_switching_changes_everything_and_back() -> void:
	GameState.credits = 1_234
	GameState.trophies["blaze"] = 55
	GameState.unlocked.append("pixel")
	GameState.owned_skins.append("blaze:lava")
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	assert_true(Profile.set_language("de"))
	var first: String = GameState.current_account
	if first.is_empty():
		first = GameState.accounts[0]["id"]
	_locales = ["it"]
	var second: String = _add("Luca")
	assert_eq(GameState.credits, 500)
	assert_eq(GameState.trophies["blaze"], 0)
	assert_false(GameState.unlocked.has("pixel"))
	assert_false(GameState.owned_skins.has("blaze:lava"))
	assert_false(GameState.has_hack(Hacks.INFINITE_CREDITS), "INFINITY is on one account only")
	assert_eq(GameState.language, "it")
	GameState.credits = 42
	assert_true(Profile.switch_to(first))
	assert_eq(GameState.current_account, first)
	assert_eq(Profile.current_name(), "Player 1")
	assert_eq(GameState.credits, 1_234)
	assert_eq(GameState.trophies["blaze"], 55)
	assert_true(GameState.unlocked.has("pixel"))
	assert_true(GameState.owned_skins.has("blaze:lava"))
	assert_true(GameState.has_hack(Hacks.INFINITE_CREDITS))
	assert_eq(GameState.language, "de")
	assert_eq(Strings.language, "de")
	assert_true(Profile.switch_to(second))
	assert_eq(GameState.credits, 42, "the credits of that account were saved on the way out")
	assert_false(GameState.has_hack(Hacks.INFINITE_CREDITS))
	assert_eq(GameState.language, "it")


func test_switch_to_an_unknown_account_does_nothing() -> void:
	GameState.credits = 321
	watch_signals(Profile)
	assert_false(Profile.switch_to("nobody"))
	assert_eq(GameState.credits, 321)
	assert_signal_not_emitted(Profile, "account_changed")


func test_the_accounts_and_the_current_one_survive_a_reload() -> void:
	GameState.credits = 700
	var luca: String = _add("Luca")
	GameState.credits = 800
	GameState.trophies["rocko"] = 12
	_add("Sara")
	assert_true(Profile.switch_to(luca))
	_reload()
	assert_eq(Profile.account_names(), ["Player 1", "Luca", "Sara"] as Array[String])
	assert_eq(GameState.current_account, luca, "the account used last is the current one")
	assert_eq(GameState.credits, 800)
	assert_eq(GameState.trophies["rocko"], 12)
	assert_true(Profile.switch_to(GameState.accounts[0]["id"]))
	assert_eq(GameState.credits, 700)


func test_reset_changes_only_the_current_account() -> void:
	GameState.credits = 700
	var first: String = GameState.accounts[0]["id"]
	var second: String = _add("Luca")
	GameState.credits = 900
	GameState.trophies["blaze"] = 40
	GameState.unlocked.append("pixel")
	GameState.owned_skins.append("blaze:lava")
	GameState.selected_skins["blaze"] = "lava"
	GameState.match_settings.bot_level = "hard"
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	assert_true(Profile.set_language("de"))
	var settings: Dictionary = GameState.match_settings.chosen()
	Profile.reset_current()
	assert_eq(GameState.credits, 0)
	for fighter_id: String in Fighters.ids():
		assert_eq(GameState.trophies[fighter_id], 0)
		assert_eq(GameState.power_of(fighter_id), 1)
	assert_eq(GameState.unlocked, Fighters.start_unlocked())
	assert_true(GameState.owned_skins.is_empty())
	assert_eq(GameState.selected_skins["blaze"], Fighters.DEFAULT_SKIN)
	assert_eq(GameState.selected_fighter, "blaze")
	assert_eq(Profile.current_name(), "Luca")
	assert_eq(GameState.language, "de")
	assert_true(GameState.has_hack(Hacks.INFINITE_CREDITS))
	assert_eq(GameState.match_settings.chosen(), settings)
	_reload()
	assert_eq(GameState.current_account, second)
	assert_eq(GameState.credits, 0, "the reset is in the file")
	assert_eq(GameState.trophies["blaze"], 0)
	assert_true(Profile.switch_to(first))
	assert_eq(GameState.credits, 700, "the other account is as it was")


func test_reset_wins_over_a_stale_tab() -> void:
	GameState.credits = 700
	GameState.trophies["blaze"] = 40
	GameState.save()
	var other: Node = autofree(load("res://scenes/autoload/game_state.gd").new())
	other.reset()
	other.save_path = TEST_SAVE
	other.clock = GameState.clock
	other.load_saved()
	other.trophies["blaze"] = 90
	other.save()
	Profile.reset_current()
	assert_eq(GameState.trophies["blaze"], 0, "the union does not bring the trophies back")
	_reload()
	assert_eq(GameState.trophies["blaze"], 0)


func test_set_language_takes_only_a_known_one() -> void:
	watch_signals(Profile)
	assert_false(Profile.set_language("fr"))
	assert_false(Profile.set_language(""))
	assert_eq(GameState.language, "en")
	assert_signal_not_emitted(Profile, "language_changed")
	assert_true(Profile.set_language("gsw"))
	assert_eq(GameState.language, "gsw")
	assert_eq(Strings.language, "gsw")
	_reload()
	assert_eq(GameState.language, "gsw", "the language is saved with the account")
	assert_eq(Strings.language, "gsw")


func test_the_language_belongs_to_the_account() -> void:
	assert_true(Profile.set_language("es"))
	var first: String = GameState.accounts[0]["id"]
	_locales = ["en"]
	_add("Luca")
	assert_eq(GameState.language, "en")
	assert_true(Profile.set_language("it"))
	assert_true(Profile.switch_to(first))
	assert_eq(GameState.language, "es")


func test_the_signals_are_emitted_once_each() -> void:
	var progress_count: Array[int] = [0]
	GameState.progress_changed.connect(func() -> void: progress_count[0] += 1)
	watch_signals(Profile)
	var luca: String = _add("Luca")
	assert_signal_emit_count(Profile, "account_changed", 1)
	assert_eq(progress_count[0], 1)
	Profile.rename_account(luca, "Lu")
	assert_signal_emit_count(Profile, "account_changed", 2)
	Profile.switch_to(GameState.accounts[0]["id"])
	assert_signal_emit_count(Profile, "account_changed", 3)
	assert_eq(progress_count[0], 2)
	Profile.reset_current()
	assert_signal_emit_count(Profile, "account_changed", 4)
	assert_eq(progress_count[0], 3)
	assert_signal_emit_count(Profile, "language_changed", 0)
	Profile.set_language("de")
	Profile.set_language("de")
	assert_signal_emit_count(Profile, "language_changed", 1)
	assert_signal_emit_count(Profile, "account_changed", 4)


func test_browser_locales_use_the_system_without_a_source() -> void:
	Profile.locales_source = Callable()
	if not OS.has_feature("web"):
		assert_eq(Profile.browser_locales(), [OS.get_locale()] as Array[String])
