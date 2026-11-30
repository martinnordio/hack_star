extends GutTest
## The home screen shows the right account after every change of account, in this tab or another
## (spec 17 Step 8, S8, S9, S13): a rename made in another tab, a switch to an account with a
## created fighter wearing a skin, a new account, and the panel closing after a rename.

const HOME: PackedScene = preload("res://scenes/home.tscn")
const TEST_SAVE: String = "user://test/home_account_sync.json"
const START: int = 1_764_000_000
const BUTTON_PATH: String = "%AccountButton"
const PANEL_PATH: String = "AccountsPanel"
const STAGE: String = "Margin/Column/Body/FighterStage"
const NAME_LABEL: String = "Margin/Column/Body/Controls/NameRow/NameLabel"
const CREDITS: String = "Margin/Column/TopBar/CreditsChip"
const TROPHIES: String = "Margin/Column/TopBar/TrophiesChip"

var _now: int = START
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	GameState.entrance_played = true
	_now = START
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _show_home() -> Control:
	var screen: Control = autofree(HOME.instantiate())
	add_child(screen)
	await wait_process_frames(2)
	return screen


# Player 1 has a created fighter wearing a skin, 777 credits and 321 trophies; the second account,
# "Luca", starts new and is the current one. Returns the id of Player 1.
func _two_accounts() -> String:
	Profile.create_fighter("Zap", CreatedFighters.default_look("tank"))
	var skin: Dictionary = {
		"main": "ff5fa8", "second": "39d353", "head": 3, "body": 4, "hands": 1, "legs": 2
	}
	Profile.add_skin("custom", skin)
	GameState.select("custom", "s1")
	GameState.credits = 777
	GameState.trophies["blaze"] = 321
	var first: String = Profile.current_id()
	_now += 1
	assert_true(Profile.add_account("Luca")["ok"])
	return first


func test_a_rename_in_another_tab_shows_the_new_name_and_tooltip() -> void:
	GameState.save()
	var screen: Control = await _show_home()
	assert_eq(screen.get_node(BUTTON_PATH).text, "Player 1")
	var book: Dictionary = SaveFiles.read_book(TEST_SAVE, START)
	book["accounts"][0]["name"] = "Sara"
	book["revision"] += 3
	SaveFiles.write_book(TEST_SAVE, book)
	assert_true(GameState.sync_from_store())
	assert_eq(screen.get_node(BUTTON_PATH).text, "Sara")
	assert_eq(screen.get_node(BUTTON_PATH).tooltip_text, "Account Sara, change account")


func test_another_tabs_new_account_is_in_the_panel_of_the_open_home_screen() -> void:
	GameState.save()
	var screen: Control = await _show_home()
	var book: Dictionary = SaveFiles.read_book(TEST_SAVE, START)
	var added: Dictionary = Accounts.add(book["accounts"], "Nora", "en", START)
	book["accounts"] = added["accounts"]
	book["revision"] += 1
	SaveFiles.write_book(TEST_SAVE, book)
	assert_true(GameState.sync_from_store())
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	assert_true(panel.has_node("Panel/Column/Scroll/Accounts/Row_%s" % added["id"]))
	assert_eq(screen.get_node(BUTTON_PATH).text, "Player 1", "the current account is the same")


func test_a_switch_shows_the_credits_trophies_fighter_and_worn_skin_of_the_other_account() -> void:
	var first: String = _two_accounts()
	var screen: Control = await _show_home()
	assert_eq(screen.get_node(NAME_LABEL).text, "Blaze")
	assert_eq(screen.get_node(CREDITS).text, "500")
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	panel.choose(first)
	await wait_process_frames(1)
	assert_eq(screen.get_node(BUTTON_PATH).text, "Player 1")
	assert_eq(screen.get_node(CREDITS).text, "777")
	assert_eq(screen.get_node(TROPHIES).text, str(Trophies.total(GameState.trophies)))
	assert_eq(screen.get_node(NAME_LABEL).text, "Zap")
	var model: FighterModel = (screen.get_node(STAGE) as FighterStage).model
	assert_eq(model.fighter_id, "custom")
	assert_eq(model.skin_id, "s1")
	assert_eq(model.main_color, Color("ff5fa8"))


func test_a_switch_back_shows_the_default_look_of_the_account_without_a_skin() -> void:
	var first: String = _two_accounts()
	var luca: String = Profile.current_id()
	var screen: Control = await _show_home()
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	panel.choose(first)
	panel.open()
	panel.choose(luca)
	await wait_process_frames(1)
	assert_eq(screen.get_node(BUTTON_PATH).text, "Luca")
	assert_eq(screen.get_node(NAME_LABEL).text, "Blaze")
	assert_eq((screen.get_node(STAGE) as FighterStage).model.fighter_id, "blaze")
	assert_eq((screen.get_node(STAGE) as FighterStage).model.skin_id, Fighters.DEFAULT_SKIN)


func test_a_new_account_shows_its_name_and_fighter_at_once() -> void:
	Profile.create_fighter("Zap", CreatedFighters.default_look("tank"))
	GameState.select("custom", Fighters.DEFAULT_SKIN)
	var screen: Control = await _show_home()
	assert_eq(screen.get_node(NAME_LABEL).text, "Zap")
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	(panel.get_node("Panel/Column/AddButton") as Button).pressed.emit()
	panel.get_node("Panel/Column/Form/NameEdit").text = "Sara"
	(panel.get_node("Panel/Column/Form/Buttons/OkButton") as Button).pressed.emit()
	assert_eq(screen.get_node(BUTTON_PATH).text, "Sara")
	assert_eq(screen.get_node(NAME_LABEL).text, "Blaze")
	assert_eq(screen.get_node(CREDITS).text, "500")


func test_closing_the_panel_after_a_rename_leaves_the_new_name_shown() -> void:
	var screen: Control = await _show_home()
	var panel: AccountsPanel = screen.get_node(PANEL_PATH)
	panel.open()
	var id: String = Profile.current_id()
	panel.get_node("Panel/Column/Scroll/Accounts/Row_%s/Rename" % id).pressed.emit()
	panel.get_node("Panel/Column/Form/NameEdit").text = "Mattia"
	(panel.get_node("Panel/Column/Form/Buttons/OkButton") as Button).pressed.emit()
	panel.close()
	await wait_process_frames(1)
	assert_false(panel.visible)
	assert_eq(screen.get_node(BUTTON_PATH).text, "Mattia")
	assert_eq(screen.get_node(BUTTON_PATH).tooltip_text, "Account Mattia, change account")
