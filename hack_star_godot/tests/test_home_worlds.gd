extends GutTest
## World coins on the home screen (spec 18, Step 17; S8, S22): a chip with the balance next to
## the credits (always the number, also with the infinite-credits hack), the world button names
## the chosen world and size in the five languages, both follow `progress_changed` and the
## language (the five-size fit is in `test_screen_sizes_worlds.gd`).

const HOME: PackedScene = preload("res://scenes/home.tscn")
const BAR: String = "Margin/Column/TopBar/"
const TEST_SAVE: String = "user://test/home_worlds.json"
const BUTTON_TEXT: Dictionary = {
	"en": "Sky Islands · Small",
	"de": "Himmelsinseln · Klein",
	"gsw": "Himmelsinsle · Chli",
	"es": "Islas del Cielo · Pequeño",
	"it": "Isole nel Cielo · Piccolo",
}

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
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_each() -> void:
	Profile.set_language("en")


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _show_home() -> Control:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	add_child_autofree(viewport)
	var screen: Control = HOME.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return screen


func test_a_new_account_shows_zero_world_coins_next_to_the_credits() -> void:
	var screen: Control = await _show_home()
	var chip: IconChip = screen.get_node(BAR + "WorldCoinsChip")
	assert_eq(chip.text, "0")
	assert_eq(chip.icon_name, "world_coin")
	assert_true(chip.is_visible_in_tree())
	var credits: Control = screen.get_node(BAR + "CreditsChip")
	assert_eq(chip.get_index() + 1, credits.get_index(), "right before the credits")


func test_the_chip_shows_the_balance_and_follows_it() -> void:
	GameState.worlds.coins = 750
	var screen: Control = await _show_home()
	assert_eq(screen.get_node(BAR + "WorldCoinsChip").text, "750")
	GameState.worlds.coins = 1_250
	GameState.save()
	GameState.progress_changed.emit()
	assert_eq(screen.get_node(BAR + "WorldCoinsChip").text, "1250")


func test_the_chip_is_the_number_with_the_infinite_credits_hack_and_the_credits_are_not() -> void:
	GameState.worlds.coins = 500
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	var screen: Control = await _show_home()
	assert_eq(screen.get_node(BAR + "WorldCoinsChip").text, "500")
	assert_eq(screen.get_node(BAR + "CreditsChip").text, Hacks.UNLIMITED_TEXT)


func test_the_chip_follows_the_account() -> void:
	GameState.worlds.coins = 500
	GameState.save()
	var screen: Control = await _show_home()
	assert_true(Profile.add_account("Mattia")["ok"])
	assert_eq(screen.get_node(BAR + "WorldCoinsChip").text, "0")


func test_the_world_button_names_the_world_and_size() -> void:
	var screen: Control = await _show_home()
	assert_eq(screen.get_node(BAR + "WorldButton").text, "Canyon · Small")
	GameState.world = Worlds.NEON_DOCKS
	GameState.world_size = WorldSizes.MEDIUM
	GameState.progress_changed.emit()
	assert_eq(screen.get_node(BAR + "WorldButton").text, "Neon Docks · Medium")


func test_the_world_button_text_is_in_five_languages() -> void:
	GameState.world = Worlds.SKY_ISLANDS
	GameState.world_size = WorldSizes.SMALL
	var screen: Control = await _show_home()
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		assert_eq(screen.get_node(BAR + "WorldButton").text, BUTTON_TEXT[language_id], language_id)
