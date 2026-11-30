extends GutTest
## Spectra, Mecha Max and Zeus Jr. (spec 15 S15, D21): the last three of the five new fighters.
## They come after Drako in the catalogue, are locked at the start, cost the price of their
## rarity, are built by the shape registry, can be chosen once unlocked and shown on the home
## screen.

const HOME: PackedScene = preload("res://scenes/home.tscn")
const TEST_SAVE: String = "user://test/spectra_mecha_zeus_save.json"
## id, name, rarity, type, idea.
const ROWS: Array[Array] = [
	["spectra", "Spectra", "Epic", "thrower", "Ghost magician who throws glowing cards"],
	["mecha", "Mecha Max", "Mythic", "tank", "Kid piloting a giant robot suit"],
	[
		"zeus",
		"Zeus Jr.",
		"Legendary",
		"sharpshooter",
		"Little thunder god who shoots lightning bolts"
	],
]

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()


func after_each() -> void:
	GameState.reset()


func test_their_rows_are_the_last_three_of_the_catalogue_and_locked() -> void:
	assert_eq(Fighters.ids().slice(17), ["spectra", "mecha", "zeus"])
	for row: Array in ROWS:
		var fighter: Dictionary = Fighters.get_fighter(row[0])
		assert_eq([fighter["name"], fighter["rarity"], fighter["type"]], [row[1], row[2], row[3]])
		assert_eq(Fighters.idea(row[0]), row[4])
		assert_false(fighter["unlocked"], row[0])
		assert_false(GameState.is_unlocked(row[0]), row[0])
		assert_eq(fighter["skins"].size(), 4, "a Default skin and three more")
		assert_true(ShapeFighters.has(row[0]), row[0])
		assert_eq(SampleProgress.TROPHIES[row[0]], 0)
		assert_eq(SampleProgress.POWER_LEVELS[row[0]], 1)
		assert_eq(FighterTypes.of_fighter(row[0]), row[3])
		assert_eq(RoomProtocol.member_for(row[0], "default", 3, false)["fighter"], row[0])


func test_each_costs_the_price_of_its_rarity_and_can_then_be_chosen() -> void:
	for row: Array in ROWS:
		var price: int = Economy.unlock_price(row[2])
		GameState.credits = price - 1
		assert_false(GameState.unlock(row[0])["ok"], "%s: one credit short" % row[0])
		assert_false(GameState.select(row[0], Fighters.DEFAULT_SKIN), "locked: not chosen")
		GameState.credits = price
		assert_true(GameState.unlock(row[0])["ok"], row[0])
		assert_eq(GameState.credits, 0)
		assert_true(GameState.select(row[0], Fighters.DEFAULT_SKIN))
		assert_eq(GameState.selected_fighter, row[0])


func test_the_home_screen_shows_each_of_them() -> void:
	for row: Array in ROWS:
		GameState.credits = Economy.unlock_price(row[2])
		GameState.unlock(row[0])
		GameState.select(row[0], Fighters.DEFAULT_SKIN)
		var screen: Control = autofree(HOME.instantiate())
		add_child(screen)
		var stage: FighterStage = screen.get_node("Margin/Column/Body/FighterStage")
		assert_eq(stage.model.fighter_id, row[0], "not the Blaze fallback")
		var name_label: Label = screen.get_node("Margin/Column/Body/Controls/NameRow/NameLabel")
		assert_eq(name_label.text, row[1])
