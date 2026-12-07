extends GutTest
## The worlds screen (spec 18 Step 16, D14; S1–S3, S11–S13, S22): 13 cards, the state and price
## of every size button, a purchase and its refusal, choosing (kept per account and after a
## reload, then home), the balance and the language.

const WORLDS_SCENE: PackedScene = preload("res://scenes/worlds_screen.tscn")
const TEST_SAVE: String = "user://test/worlds_screen.json"
const START: int = 1_800_000_000
const BALANCE: String = "Margin/Column/BalanceRow/WorldCoinsChip"
const MESSAGE: String = "Margin/Column/MessageLabel"
const GRID: String = "Margin/Column/Scroll/Content/Grid"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.reset()
	GameState.entrance_played = true
	GameState.clock = func() -> int: return START


func after_each() -> void:
	Profile.set_language("en")
	GameState.reset()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _open() -> Control:
	var screen: Control = autofree(WORLDS_SCENE.instantiate())
	add_child(screen)
	await wait_process_frames(2)
	return screen


func _card(screen: Control, world_id: String) -> WorldCard:
	return screen.get_node(GRID + "/" + world_id.to_pascal_case())


func _coins(amount: int) -> void:
	var code: Dictionary = WorldCoinCodes.CODES[0] if amount == 500 else WorldCoinCodes.CODES[5]
	assert_eq(int(code["coins"]), amount)
	GameState.worlds.redeem(code["code"], START)


func test_every_world_has_a_card_in_the_order_of_the_spec() -> void:
	var screen: Control = await _open()
	var grid: Node = screen.get_node(GRID)
	assert_eq(grid.get_child_count(), 13)
	var names: Array[String] = []
	for card: Node in grid.get_children():
		names.append(card.name)
	assert_eq(names.slice(0, 5), ["Canyon", "JungleRuins", "NeonDocks", "LavaForge", "SkyIslands"])
	assert_eq(names[12], "DesertOasis")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Choose a world")
	assert_eq(screen.get_node(BALANCE).text, "0")
	assert_false(screen.get_node(MESSAGE).visible, "no message at first")


func test_the_first_time_canyon_small_is_marked() -> void:
	var screen: Control = await _open()
	var canyon: WorldCard = _card(screen, Worlds.CANYON)
	assert_eq(canyon.state_of(WorldSizes.SMALL), WorldCard.STATE_SELECTED)
	assert_eq(canyon.size_button(WorldSizes.SMALL).theme_type_variation, &"GreenButton")
	assert_eq(canyon.size_button(WorldSizes.SMALL).icon, Icons.get_icon("check"))
	assert_eq(
		_card(screen, Worlds.JUNGLE_RUINS).state_of(WorldSizes.SMALL), WorldCard.STATE_UNLOCKED
	)
	assert_eq(_card(screen, Worlds.NEON_DOCKS).state_of(WorldSizes.SMALL), WorldCard.STATE_UNLOCKED)


func test_free_worlds_sell_their_next_size_for_250() -> void:
	var screen: Control = await _open()
	for world_id: String in [Worlds.CANYON, Worlds.JUNGLE_RUINS, Worlds.NEON_DOCKS]:
		var card: WorldCard = _card(screen, world_id)
		assert_eq(card.state_of(WorldSizes.MEDIUM), WorldCard.STATE_BUY, world_id)
		assert_eq(card.size_button(WorldSizes.MEDIUM).text, "Medium · 250", world_id)
		assert_eq(card.size_button(WorldSizes.MEDIUM).icon, Icons.get_icon("world_coin"))
		assert_eq(card.state_of(WorldSizes.LARGE), WorldCard.STATE_NEEDS, world_id)
		assert_true(card.size_button(WorldSizes.LARGE).disabled, "%s Large waits" % world_id)
		assert_eq(card.size_button(WorldSizes.LARGE).text, "Large · needs Medium")
		assert_eq(card.size_button(WorldSizes.LARGE).icon, Icons.get_icon("lock"))
		assert_false(card.get_node("Column/Title/Lock").visible, "%s is not locked" % world_id)


func test_a_locked_world_shows_the_package_prices() -> void:
	var screen: Control = await _open()
	var card: WorldCard = _card(screen, Worlds.LAVA_FORGE)
	assert_true(card.get_node("Column/Title/Lock").visible, "a locked world shows a lock")
	var prices: Dictionary = {
		WorldSizes.SMALL: "Small · 500",
		WorldSizes.MEDIUM: "Medium · 750",
		WorldSizes.LARGE: "Large · 1000",
	}
	for size_id: String in prices:
		assert_eq(card.state_of(size_id), WorldCard.STATE_BUY, size_id)
		assert_eq(card.size_button(size_id).text, prices[size_id])
		assert_false(card.size_button(size_id).disabled, "%s can be tried" % size_id)


func test_the_swatch_has_the_colours_of_the_world() -> void:
	assert_eq(WorldCard.swatch_colors(Worlds.CANYON), WorldCard.CANYON_SWATCH)
	var colors: Dictionary = WorldStyles.style(Worlds.MOON_BASE)["colors"]
	assert_eq(WorldCard.swatch_colors(Worlds.MOON_BASE)[0], colors["ground"])
	for world_id: String in Worlds.ids():
		assert_eq(WorldCard.swatch_colors(world_id).size(), WorldCard.SWATCH_ROLES.size(), world_id)


func test_buying_a_small_world_takes_the_coins_and_celebrates() -> void:
	_coins(500)
	var screen: Control = await _open()
	assert_eq(screen.get_node(BALANCE).text, "500")
	var card: WorldCard = _card(screen, Worlds.LAVA_FORGE)
	card.size_button(WorldSizes.SMALL).pressed.emit()
	assert_eq(GameState.worlds.coins, 0)
	assert_true(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	assert_false(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.MEDIUM))
	assert_eq(screen.get_node(BALANCE).text, "0", "the balance follows")
	assert_eq(card.state_of(WorldSizes.SMALL), WorldCard.STATE_UNLOCKED)
	assert_eq(card.size_button(WorldSizes.MEDIUM).text, "Medium · 250", "the next size costs 250")
	assert_eq(card.state_of(WorldSizes.LARGE), WorldCard.STATE_NEEDS)
	assert_false(card.get_node("Column/Title/Lock").visible, "the lock is gone")
	var message: Label = screen.get_node(MESSAGE)
	assert_true(message.visible)
	assert_eq(message.text, "Lava Forge · Small unlocked!")
	await wait_process_frames(2)
	assert_not_null(screen.get_node("Layer/Stars"), "the stars fly")
	assert_eq(GameState.world, Worlds.CANYON, "buying does not change the choice")


func test_too_few_coins_change_nothing_and_say_how_many_more() -> void:
	_coins(500)
	var screen: Control = await _open()
	var card: WorldCard = _card(screen, Worlds.LAVA_FORGE)
	card.size_button(WorldSizes.MEDIUM).pressed.emit()
	assert_eq(GameState.worlds.coins, 500, "nothing was paid")
	assert_false(GameState.worlds.is_unlocked(Worlds.LAVA_FORGE, WorldSizes.SMALL))
	assert_eq(card.state_of(WorldSizes.MEDIUM), WorldCard.STATE_BUY)
	assert_eq(screen.get_node(MESSAGE).text, "Need 250 more world coins")
	assert_eq(screen.get_node(BALANCE).text, "500")


func test_a_free_world_buys_its_bigger_sizes_one_by_one() -> void:
	_coins(1000)
	var screen: Control = await _open()
	var card: WorldCard = _card(screen, Worlds.JUNGLE_RUINS)
	card.size_button(WorldSizes.MEDIUM).pressed.emit()
	assert_eq(GameState.worlds.coins, 750)
	assert_eq(card.state_of(WorldSizes.LARGE), WorldCard.STATE_BUY)
	card.size_button(WorldSizes.LARGE).pressed.emit()
	assert_eq(GameState.worlds.coins, 500)
	assert_eq(card.state_of(WorldSizes.LARGE), WorldCard.STATE_UNLOCKED)
	assert_eq(screen.get_node(MESSAGE).text, "Jungle Ruins · Large unlocked!")


func test_a_size_that_waits_for_the_one_before_is_not_bought() -> void:
	_coins(1000)
	var screen: Control = await _open()
	var card: WorldCard = _card(screen, Worlds.NEON_DOCKS)
	card.size_button(WorldSizes.LARGE).pressed.emit()
	assert_eq(GameState.worlds.coins, 1000)
	assert_false(GameState.worlds.is_unlocked(Worlds.NEON_DOCKS, WorldSizes.LARGE))


func test_the_balance_follows_a_code_and_the_language_rewrites_everything() -> void:
	var screen: Control = await _open()
	var card: WorldCard = _card(screen, Worlds.LAVA_FORGE)
	card.size_button(WorldSizes.SMALL).pressed.emit()
	assert_eq(screen.get_node(MESSAGE).text, "Need 500 more world coins")
	_coins(500)
	assert_eq(screen.get_node(BALANCE).text, "500", "a code changes the balance at once")
	Profile.set_language("de")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Wähle eine Welt")
	assert_eq(screen.get_node(MESSAGE).text, "Noch 500 Weltmünzen nötig")
	assert_eq(card.get_node("Column/Title/NameLabel").text, "Lavaschmiede")
	assert_eq(card.size_button(WorldSizes.MEDIUM).text, "Mittel · 750")
	assert_eq(card.size_button(WorldSizes.SMALL).text, "Klein · 500")
	assert_eq(
		_card(screen, Worlds.CANYON).size_button(WorldSizes.LARGE).text, "Gross · zuerst Mittel"
	)


func test_every_text_is_translated_in_the_other_languages() -> void:
	_coins(500)
	var screen: Control = await _open()
	_card(screen, Worlds.LAVA_FORGE).size_button(WorldSizes.SMALL).pressed.emit()
	for language_id: String in ["de", "gsw", "es", "it"]:
		Profile.set_language(language_id)
		var offenders: Array[String] = TextAudit.untranslated(screen, language_id)
		assert_eq(offenders, [], "the worlds screen in %s still has English text" % language_id)


func test_choosing_an_unlocked_size_keeps_it_per_account_and_goes_home() -> void:
	var opened: Dictionary = await UiInput.open(self, WORLDS_SCENE)
	var screen: WorldsScreen = opened["screen"]
	var jungle: WorldCard = _card(screen, Worlds.JUNGLE_RUINS)
	UiInput.click(opened["viewport"], jungle.size_button(WorldSizes.SMALL))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.HOME, "the screen goes home")
	assert_eq(GameState.world, Worlds.JUNGLE_RUINS)
	assert_eq(GameState.world_size, WorldSizes.SMALL)
	await UiInput.close(self, shown)
	var first: String = Profile.current_id()
	GameState.reset()
	GameState.load_saved()
	assert_eq(GameState.world, Worlds.JUNGLE_RUINS, "kept after a reload")
	Profile.add_account("Second")
	assert_eq(GameState.world, Worlds.CANYON, "another account has its own choice")
	Profile.switch_to(first)
	assert_eq(GameState.world, Worlds.JUNGLE_RUINS)


func test_a_touch_chooses_too_and_the_chosen_size_is_marked() -> void:
	GameState.worlds.unlocked[Worlds.NEON_DOCKS] = 1
	var opened: Dictionary = await UiInput.open(self, WORLDS_SCENE)
	var screen: WorldsScreen = opened["screen"]
	var neon: WorldCard = _card(screen, Worlds.NEON_DOCKS)
	UiInput.touch(opened["viewport"], neon.size_button(WorldSizes.MEDIUM))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.HOME)
	assert_eq(GameState.world, Worlds.NEON_DOCKS)
	assert_eq(GameState.world_size, WorldSizes.MEDIUM)
	await UiInput.close(self, shown)
	var again: Control = await _open()
	assert_eq(_card(again, Worlds.NEON_DOCKS).state_of(WorldSizes.MEDIUM), WorldCard.STATE_SELECTED)
	assert_eq(_card(again, Worlds.NEON_DOCKS).state_of(WorldSizes.SMALL), WorldCard.STATE_UNLOCKED)
	assert_eq(_card(again, Worlds.CANYON).state_of(WorldSizes.SMALL), WorldCard.STATE_UNLOCKED)


func test_the_home_world_button_opens_the_worlds_screen() -> void:
	var opened: Dictionary = await UiInput.open(self, preload("res://scenes/home.tscn"))
	var home: Control = opened["screen"]
	assert_false(home.has_node("WorldChoice"), "the old popup is gone")
	var button: Button = home.get_node("Margin/Column/TopBar/WorldButton")
	UiInput.click(opened["viewport"], button)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.WORLDS)
	await UiInput.close(self, shown)
