extends GutTest
## World coins on the result screen (spec 18, Step 17; S9, S22): a chip "+250 world coins" shown
## only when the match crossed a 500-trophy step, once (the next result shows none), in the five
## languages.

const RESULT_SCENE: PackedScene = preload("res://scenes/result_screen.tscn")
const CHIP: String = "Margin/Column/WorldCoinsChip"
const CREDITS_CHIP: String = "Margin/Column/CreditsChip"
const TEST_SAVE: String = "user://test/result_worlds.json"
const TEXTS: Dictionary = {
	"en": "+250 world coins",
	"de": "+250 Weltmünzen",
	"gsw": "+250 Wältmünze",
	"es": "+250 monedas de mundo",
	"it": "+250 monete mondo",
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
	for fighter_id: String in GameState.trophies:
		GameState.trophies[fighter_id] = 0
	GameState.trophies["blaze"] = 495
	GameState.worlds.steps_paid = 0


func after_each() -> void:
	Profile.set_language("en")


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _play_result() -> Control:
	var settings: MatchSettings = MatchSettings.new()
	MatchRewards.give(Match.Result.VICTORY, 1, "blaze", "default", settings)
	var screen: Control = RESULT_SCENE.instantiate()
	add_child_autofree(screen)
	return screen


func test_crossing_500_shows_the_chip_with_the_coin_icon() -> void:
	var screen: Control = _play_result()
	var chip: IconChip = screen.get_node(CHIP)
	assert_true(chip.is_visible_in_tree())
	assert_eq(chip.text, "+250 world coins")
	assert_eq(chip.icon_name, "world_coin")
	assert_true(screen.get_node(CREDITS_CHIP).is_visible_in_tree(), "the credits chip stays")


func test_a_result_without_a_new_step_hides_the_chip() -> void:
	GameState.trophies["blaze"] = 100
	var screen: Control = _play_result()
	assert_false(GameState.last_result.has("world_coins"))
	assert_false((screen.get_node(CHIP) as Control).visible)


func test_the_step_shows_once_and_the_next_result_shows_none() -> void:
	assert_true(_play_result().get_node(CHIP).visible)
	assert_eq(GameState.worlds.coins, 250)
	var next: Control = _play_result()
	assert_false(GameState.last_result.has("world_coins"))
	assert_false((next.get_node(CHIP) as Control).visible)
	assert_eq(GameState.worlds.coins, 250, "nothing is paid twice")


func test_a_zero_amount_is_not_shown() -> void:
	GameState.last_result = {
		"outcome": Match.Result.VICTORY,
		"place": 1,
		"fighter": "blaze",
		"skin": "default",
		"world_coins": 0,
	}
	var screen: Control = RESULT_SCENE.instantiate()
	add_child_autofree(screen)
	assert_false((screen.get_node(CHIP) as Control).visible)


func test_the_chip_text_follows_the_language() -> void:
	var screen: Control = _play_result()
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		assert_eq(screen.get_node(CHIP).text, TEXTS[language_id], language_id)
