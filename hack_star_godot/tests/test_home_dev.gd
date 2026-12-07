extends GutTest
## The developer page opens by its address (spec 17 Step 15, D20; S25): `Screens.start_dev` (set
## from `?dev` in the web export or `-- --dev` on the desktop) takes `Home` to the page once.

const HOME: PackedScene = preload("res://scenes/home.tscn")


func before_each() -> void:
	GameState.reset()
	GameState.entrance_played = true
	Screens.start_dev = false


func after_each() -> void:
	Screens.start_dev = false


func test_the_command_line_switch_is_dev() -> void:
	assert_true(Screens.wants_dev(PackedStringArray(["--dev"])))
	assert_true(Screens.wants_dev(PackedStringArray(["--other", "--dev"])))
	assert_false(Screens.wants_dev(PackedStringArray()))
	assert_false(Screens.wants_dev(PackedStringArray(["dev", "--device"])))


func test_a_game_opened_with_dev_goes_to_the_developer_page_and_clears_the_switch() -> void:
	Screens.start_dev = true
	var opened: Dictionary = await UiInput.open(self, HOME)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.DEV)
	assert_false(Screens.start_dev, "the switch is used once")
	assert_not_null(
		shown.get_node_or_null("DeveloperCode"), "no developer mode yet: the code first"
	)
	await UiInput.close(self, shown)


func test_without_dev_home_stays_home() -> void:
	var opened: Dictionary = await UiInput.open(self, HOME)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown, opened["screen"].get_parent(), "no screen change")
	await UiInput.close(self, shown)
