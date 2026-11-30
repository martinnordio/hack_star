extends GutTest
## The skins on the fighter screen (spec 10, S5, S7, D12): a lock and the price on the skins not
## owned, the try-on that still changes the 3D fighter, and **Buy · N C** in place of **Select**.

const SCREEN: PackedScene = preload("res://scenes/fighter_screen.tscn")
const BODY: String = "Margin/Column/Body"
const DETAILS: String = BODY + "/Details"
const UNLOCKED_LABEL: String = BODY + "/StageFrame/UnlockedLabel"
const SAVE_FILE: String = "user://test/fighter_screen_skins.json"
# 2025-11-14 16:00 UTC: the skin of the day is Blaze Lava (210 C instead of 300): the local day
# number 20406 is a multiple of the 57 skins of the Shop.
const START: int = 1_763_136_000

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = SAVE_FILE
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.reset()
	GameState.utc_offset_minutes = 0
	GameState.clock = func() -> int: return START
	GameState.entrance_played = true


func after_all() -> void:
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _show(fighter_id: String) -> Control:
	GameState.viewed_fighter = fighter_id
	var screen: Control = autofree(SCREEN.instantiate())
	add_child(screen)
	return screen


func _skin(screen: Control, skin_name: String) -> SkinButton:
	return screen.get_node(DETAILS + "/SkinScroll/SkinRow/" + skin_name)


func _select(screen: Control) -> Button:
	return screen.get_node(DETAILS + "/SelectButton")


func _buy(screen: Control) -> Button:
	return screen.get_node(DETAILS + "/BuySkinButton")


func _try_on(screen: Control, skin_name: String) -> void:
	_skin(screen, skin_name).pressed.emit()


func test_skins_not_owned_show_a_lock_and_their_price() -> void:
	var screen: Control = _show("blaze")
	assert_false(_skin(screen, "Default").is_locked())
	assert_eq(_skin(screen, "Default").text, "Default")
	assert_true(_skin(screen, "Lava").is_locked())
	assert_true(_skin(screen, "Phoenix").is_locked())
	assert_eq(_skin(screen, "Phoenix").text, "Phoenix\nLegendary\n1500 C")


func test_the_skin_of_the_day_shows_its_daily_price() -> void:
	var screen: Control = _show("blaze")
	assert_eq(GameState.skin_of_the_day()["skin_id"], "lava")
	assert_eq(_skin(screen, "Lava").text, "Lava\nEpic\n210 C")
	GameState.credits = 210
	GameState.progress_changed.emit()
	_try_on(screen, "Lava")
	assert_eq(_buy(screen).text, "Buy · 210 C")


func test_an_owned_skin_has_no_lock_and_the_price_goes_when_bought() -> void:
	GameState.owned_skins.append(Fighters.skin_key("blaze", "phoenix"))
	var screen: Control = _show("blaze")
	assert_false(_skin(screen, "Phoenix").is_locked())
	assert_eq(_skin(screen, "Phoenix").text, "Phoenix\nLegendary")
	assert_true(_skin(screen, "Lava").is_locked())
	GameState.credits = 500
	_try_on(screen, "Lava")
	_buy(screen).pressed.emit()
	assert_false(_skin(screen, "Lava").is_locked())
	assert_eq(_skin(screen, "Lava").text, "Lava\nEpic")


func test_trying_on_a_skin_not_owned_still_changes_the_3d_fighter() -> void:
	var screen: Control = _show("blaze")
	var stage: FighterStage = screen.get_node(BODY + "/StageFrame/FighterStage")
	_try_on(screen, "Phoenix")
	assert_eq(stage.model.skin_id, "phoenix")
	assert_eq(GameState.selected_skins["blaze"], "default", "trying on chooses nothing")


func test_select_is_replaced_by_buy_while_the_previewed_skin_is_not_owned() -> void:
	var screen: Control = _show("blaze")
	assert_true(_select(screen).visible)
	assert_false(_buy(screen).visible)
	_try_on(screen, "Lava")
	assert_false(_select(screen).visible)
	assert_true(_buy(screen).visible)
	_try_on(screen, "Default")
	assert_true(_select(screen).visible)
	assert_false(_buy(screen).visible)


func test_buy_says_its_price_when_the_credits_are_enough() -> void:
	GameState.credits = 1500
	var screen: Control = _show("blaze")
	_try_on(screen, "Phoenix")
	assert_eq(_buy(screen).text, "Buy · 1500 C")
	assert_false(_buy(screen).disabled)


func test_buy_is_disabled_and_says_how_many_credits_are_missing() -> void:
	GameState.credits = 1000
	var screen: Control = _show("blaze")
	_try_on(screen, "Phoenix")
	assert_true(_buy(screen).disabled)
	assert_eq(_buy(screen).text, "Need 500 more C")
	_buy(screen).pressed.emit()
	assert_false(GameState.owns_skin("blaze", "phoenix"))
	assert_eq(GameState.credits, 1000)
	assert_false(screen.get_node(UNLOCKED_LABEL).visible, "no celebration for a refused buy")


func test_infinity_makes_buying_free_and_the_credits_stay() -> void:
	GameState.credits = 5
	GameState.active_hacks.append(Hacks.INFINITE_CREDITS)
	var screen: Control = _show("blaze")
	assert_eq(_skin(screen, "Phoenix").text, "Phoenix\nLegendary\nfree")
	_try_on(screen, "Phoenix")
	assert_eq(_buy(screen).text, "Buy · free")
	assert_false(_buy(screen).disabled)
	_buy(screen).pressed.emit()
	assert_true(GameState.owns_skin("blaze", "phoenix"))
	assert_eq(GameState.credits, 5)


func test_buying_celebrates_and_select_then_works_for_the_skin() -> void:
	GameState.credits = 500
	var screen: Control = _show("blaze")
	_try_on(screen, "Lava")
	_buy(screen).pressed.emit()
	assert_eq(GameState.credits, 290)
	assert_true(GameState.owns_skin("blaze", "lava"))
	var label: Label = screen.get_node(UNLOCKED_LABEL)
	assert_true(label.visible)
	assert_eq(label.text, "NEW SKIN!")
	assert_false(_buy(screen).visible)
	assert_true(_select(screen).visible)
	assert_false(_select(screen).disabled)
	assert_eq(screen.get_node("Margin/Column/Header/CreditsChip").text, "290")
	await wait_process_frames(2)
	assert_not_null(screen.get_node_or_null("Stars"), "the celebration plays")
	assert_true(GameState.select("blaze", "lava"))
	await wait_seconds(Celebration.SECONDS + 0.3)
	assert_false(label.visible, "the celebration is over")


func test_the_skin_of_a_locked_fighter_cannot_be_bought_until_the_fighter_is_unlocked() -> void:
	GameState.credits = 5000
	var screen: Control = _show("frosty")
	_try_on(screen, "SnowKing")
	var buy: Button = _buy(screen)
	assert_true(buy.visible)
	assert_true(buy.disabled)
	assert_eq(buy.text, "Unlock Frosty first")
	assert_true(screen.get_node(DETAILS + "/UnlockButton").visible, "Unlock stays beside it")
	buy.pressed.emit()
	assert_false(GameState.owns_skin("frosty", "snow_king"))
	assert_eq(GameState.credits, 5000)
	assert_true(_skin(screen, "SnowKing").is_locked())
	GameState.unlocked.append("frosty")
	GameState.progress_changed.emit()
	assert_false(buy.disabled)
	assert_eq(buy.text, "Buy · 1500 C")


func test_the_screen_follows_a_hack_that_unlocks_every_skin() -> void:
	var screen: Control = _show("blaze")
	_try_on(screen, "Phoenix")
	assert_true(_buy(screen).visible)
	GameState.active_hacks.append(Hacks.UNLOCK_ALL)
	GameState.progress_changed.emit()
	assert_false(_buy(screen).visible)
	assert_true(_select(screen).visible)
	assert_false(_skin(screen, "Phoenix").is_locked())
