extends GutTest
## The buttons of the fighter screen (spec 09, S2..S5, S7, D5, D8): Unlock and Upgrade with their
## prices, missing credits, free with unlimited credits, "Max power", the celebration and the
## health and damage of the counting power level.

const SCREEN: PackedScene = preload("res://scenes/fighter_screen.tscn")
const DETAILS: String = "Margin/Column/Body/Details"
const STATS: String = DETAILS + "/Stats"
const UNLOCKED_LABEL: String = "Margin/Column/Body/StageFrame/UnlockedLabel"
const SAVE_FILE: String = "user://test/fighter_screen_buying.json"
const LOCKED: String = "frosty"
const UNLOCKED: String = "blaze"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = SAVE_FILE
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.reset()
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


func _button(screen: Control, button_name: String) -> Button:
	return screen.get_node(DETAILS + "/" + button_name)


func _price(fighter_id: String) -> int:
	return Economy.unlock_price(Fighters.get_fighter(fighter_id)["rarity"])


func test_a_locked_fighter_shows_unlock_with_its_price_and_no_upgrade() -> void:
	GameState.credits = _price(LOCKED)
	var screen: Control = _show(LOCKED)
	var unlock: Button = _button(screen, "UnlockButton")
	assert_true(unlock.visible)
	assert_false(unlock.disabled)
	assert_eq(unlock.text, "Unlock · %d C" % _price(LOCKED))
	assert_false(_button(screen, "UpgradeButton").visible)
	assert_eq(_button(screen, "SelectButton").text, "Locked")


func test_unlock_is_disabled_and_says_how_many_credits_are_missing() -> void:
	GameState.credits = _price(LOCKED) - 40
	var unlock: Button = _button(_show(LOCKED), "UnlockButton")
	assert_true(unlock.disabled)
	assert_eq(unlock.text, "Need 40 more C")


func test_unlock_buys_celebrates_and_lets_the_fighter_be_selected() -> void:
	GameState.credits = _price(LOCKED) + 30
	var screen: Control = _show(LOCKED)
	_button(screen, "UnlockButton").pressed.emit()
	assert_eq(GameState.credits, 30)
	assert_true(GameState.is_unlocked(LOCKED))
	assert_false(_button(screen, "UnlockButton").visible)
	var select: Button = _button(screen, "SelectButton")
	assert_false(select.disabled)
	assert_eq(select.text, "Select")
	var label: Label = screen.get_node(UNLOCKED_LABEL)
	assert_true(label.visible)
	assert_eq(label.text, "UNLOCKED!")
	await wait_process_frames(2)
	assert_not_null(screen.get_node_or_null("Stars"), "the celebration plays")
	assert_eq(screen.get_node("Margin/Column/Header/CreditsChip").text, "30")
	await wait_seconds(Celebration.SECONDS + 0.3)
	assert_false(label.visible, "the celebration is over")


func test_a_refused_unlock_changes_nothing() -> void:
	GameState.credits = 10
	var screen: Control = _show(LOCKED)
	_button(screen, "UnlockButton").pressed.emit()
	assert_eq(GameState.credits, 10)
	assert_false(GameState.is_unlocked(LOCKED))
	assert_false(screen.get_node(UNLOCKED_LABEL).visible)


func test_unlock_is_free_with_unlimited_credits_and_the_credits_stay() -> void:
	GameState.active_hacks.append(Hacks.INFINITE_CREDITS)
	var screen: Control = _show(LOCKED)
	var unlock: Button = _button(screen, "UnlockButton")
	assert_eq(unlock.text, "Unlock · free")
	assert_false(unlock.disabled)
	unlock.pressed.emit()
	assert_true(GameState.is_unlocked(LOCKED))
	assert_eq(screen.get_node("Margin/Column/Header/CreditsChip").text, Hacks.UNLIMITED_TEXT)


func test_an_unlocked_fighter_shows_upgrade_with_its_cost_and_no_unlock() -> void:
	GameState.power_levels[UNLOCKED] = 7
	GameState.credits = 500
	var screen: Control = _show(UNLOCKED)
	var upgrade: Button = _button(screen, "UpgradeButton")
	assert_true(upgrade.visible)
	assert_false(upgrade.disabled)
	assert_eq(upgrade.text, "Upgrade · 140 C")
	assert_false(_button(screen, "UnlockButton").visible)


func test_upgrade_raises_the_power_and_updates_the_numbers() -> void:
	GameState.power_levels[UNLOCKED] = 7
	GameState.credits = 500
	var screen: Control = _show(UNLOCKED)
	assert_eq(screen.get_node(STATS + "/PowerChip").text, "7 / 11")
	assert_eq(screen.get_node(STATS + "/HealthChip").text, "5120")
	assert_eq(screen.get_node(STATS + "/DamageChip").text, "768")
	_button(screen, "UpgradeButton").pressed.emit()
	assert_eq(GameState.power_levels[UNLOCKED], 8)
	assert_eq(GameState.credits, 360)
	assert_eq(screen.get_node(STATS + "/PowerChip").text, "8 / 11")
	assert_eq(screen.get_node(STATS + "/HealthChip").text, "5440")
	assert_eq(screen.get_node(STATS + "/DamageChip").text, "816")
	assert_eq(_button(screen, "UpgradeButton").text, "Upgrade · 160 C")


func test_upgrade_is_disabled_and_says_how_many_credits_are_missing() -> void:
	GameState.power_levels[UNLOCKED] = 7
	GameState.credits = 100
	var upgrade: Button = _button(_show(UNLOCKED), "UpgradeButton")
	assert_true(upgrade.disabled)
	assert_eq(upgrade.text, "Need 40 more C")


func test_at_the_limit_the_button_says_max_power() -> void:
	GameState.power_levels[UNLOCKED] = Hacks.NORMAL_MAX_POWER
	GameState.credits = 5000
	var upgrade: Button = _button(_show(UNLOCKED), "UpgradeButton")
	assert_true(upgrade.disabled)
	assert_eq(upgrade.text, "Max power")


func test_power_22_moves_the_limit_and_the_stats_follow() -> void:
	GameState.power_levels[UNLOCKED] = Hacks.NORMAL_MAX_POWER
	GameState.credits = 5000
	var screen: Control = _show(UNLOCKED)
	assert_eq(screen.get_node(STATS + "/HealthChip").text, "6400")
	GameState.active_hacks.append(Hacks.POWER22)
	GameState.progress_changed.emit()
	assert_eq(_button(screen, "UpgradeButton").text, "Upgrade · 220 C")
	_button(screen, "UpgradeButton").pressed.emit()
	assert_eq(screen.get_node(STATS + "/PowerChip").text, "12 / 22")
	assert_eq(screen.get_node(STATS + "/HealthChip").text, "6720")


func test_upgrade_is_free_with_unlimited_credits() -> void:
	GameState.active_hacks.append(Hacks.INFINITE_CREDITS)
	GameState.power_levels[UNLOCKED] = 3
	var screen: Control = _show(UNLOCKED)
	assert_eq(_button(screen, "UpgradeButton").text, "Upgrade · free")
	_button(screen, "UpgradeButton").pressed.emit()
	assert_eq(GameState.power_levels[UNLOCKED], 4)
	assert_eq(screen.get_node("Margin/Column/Header/CreditsChip").text, Hacks.UNLIMITED_TEXT)


func test_a_level_above_the_limit_counts_as_the_limit() -> void:
	GameState.power_levels[UNLOCKED] = 15
	var screen: Control = _show(UNLOCKED)
	assert_eq(screen.get_node(STATS + "/PowerChip").text, "11 / 11")
	assert_eq(screen.get_node(STATS + "/HealthChip").text, "6400")
	assert_eq(_button(screen, "UpgradeButton").text, "Max power")


func test_the_screen_follows_credits_changed_elsewhere() -> void:
	GameState.power_levels[UNLOCKED] = 7
	GameState.credits = 100
	var screen: Control = _show(UNLOCKED)
	GameState.earn_credits(100)
	assert_eq(_button(screen, "UpgradeButton").text, "Upgrade · 140 C")
	assert_eq(screen.get_node("Margin/Column/Header/CreditsChip").text, "200")
