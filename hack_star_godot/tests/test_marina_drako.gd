extends GutTest
## Marina and Drako (spec 15 S15, D21): the first two of the five new fighters. Marina is a Rare
## speedy fighter unlocked at the start (also in a new account and after a reset), Drako an Epic
## spreader that costs 925; both come after Beatbolt2 in the catalogue, are built by the shape
## registry, can be chosen, shown on the home screen and played in a match with their type's
## attack and Super.

const HOME: PackedScene = preload("res://scenes/home.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const IDS: Array[String] = ["marina", "drako"]

var _previous: Node
var _placeholder: Node


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	if _placeholder != null:
		get_tree().current_scene = _previous
		_placeholder.queue_free()
		_placeholder = null
		_previous = null
		await wait_process_frames(1)
	GameState.reset()


func test_their_rows_are_the_last_two_of_the_catalogue() -> void:
	assert_eq(Fighters.ids().slice(15, 17), IDS)
	var marina: Dictionary = Fighters.get_fighter("marina")
	assert_eq([marina["name"], marina["rarity"], marina["type"]], ["Marina", "Rare", "speedy"])
	assert_eq(Fighters.idea("marina"), "Surfer girl who rides her own wave and splashes water")
	assert_true(marina["unlocked"])
	var drako: Dictionary = Fighters.get_fighter("drako")
	assert_eq([drako["name"], drako["rarity"], drako["type"]], ["Drako", "Epic", "spreader"])
	assert_eq(Fighters.idea("drako"), "Baby dragon with shiny scales who breathes fire waves")
	assert_false(drako["unlocked"])
	for fighter_id: String in IDS:
		assert_true(ShapeFighters.has(fighter_id), fighter_id)
		assert_eq(
			Fighters.get_fighter(fighter_id)["skins"].size(), 4, "a Default skin and three more"
		)
		assert_eq(SampleProgress.TROPHIES[fighter_id], 0)
		assert_eq(SampleProgress.POWER_LEVELS[fighter_id], 1)
		assert_eq(FighterTypes.of_fighter(fighter_id), Fighters.get_fighter(fighter_id)["type"])
		assert_eq(RoomProtocol.member_for(fighter_id, "default", 3, false)["fighter"], fighter_id)


func test_marina_is_unlocked_in_a_new_account_and_after_a_reset_and_drako_is_not() -> void:
	assert_true("marina" in Fighters.start_unlocked())
	assert_false("drako" in Fighters.start_unlocked())
	assert_true("marina" in Progress.starting()["unlocked"])
	assert_true(GameState.is_unlocked("marina"))
	assert_false(GameState.is_unlocked("drako"))
	GameState.credits = Economy.unlock_price("Epic")
	assert_true(GameState.unlock("drako")["ok"])
	Profile.reset_current()
	assert_true(GameState.is_unlocked("marina"), "kept at the start after a reset")
	assert_false(GameState.is_unlocked("drako"), "locked again after a reset")
	assert_eq(GameState.unlocked, Fighters.start_unlocked())


func test_drako_costs_925_and_can_then_be_chosen() -> void:
	assert_eq(Economy.unlock_price("Epic"), 925)
	GameState.credits = 924
	assert_false(GameState.unlock("drako")["ok"], "one credit short")
	assert_false(GameState.select("drako", Fighters.DEFAULT_SKIN), "locked: it cannot be chosen")
	GameState.credits = 925
	assert_true(GameState.unlock("drako")["ok"])
	assert_eq(GameState.credits, 0)
	assert_true(GameState.select("drako", Fighters.DEFAULT_SKIN))
	assert_eq(GameState.selected_fighter, "drako")
	assert_true(GameState.select("marina", Fighters.DEFAULT_SKIN))
	assert_eq(GameState.selected_fighter, "marina")


func test_the_home_screen_shows_each_of_them() -> void:
	GameState.credits = 925
	GameState.unlock("drako")
	for fighter_id: String in IDS:
		GameState.select(fighter_id, Fighters.DEFAULT_SKIN)
		var screen: Control = autofree(HOME.instantiate())
		add_child(screen)
		var stage: FighterStage = screen.get_node("Margin/Column/Body/FighterStage")
		assert_eq(stage.model.fighter_id, fighter_id, "not the Blaze fallback")
		var name_label: Label = screen.get_node("Margin/Column/Body/Controls/NameRow/NameLabel")
		assert_eq(name_label.text, Fighters.get_fighter(fighter_id)["name"])


func test_each_plays_a_match_with_the_attack_and_super_of_its_type() -> void:
	GameState.credits = 925
	GameState.unlock("drako")
	for fighter_id: String in IDS:
		GameState.select(fighter_id, Fighters.DEFAULT_SKIN)
		GameState.match_settings.countdown_seconds = 0
		_previous = get_tree().current_scene
		_placeholder = Node.new()
		get_tree().root.add_child(_placeholder)
		get_tree().current_scene = _placeholder
		var arena: MatchArena = MATCH_SCENE.instantiate()
		arena.read_player_input = false
		_placeholder.add_child(arena)
		await wait_process_frames(2)
		var player: Fighter = arena.get_node("Fighter")
		assert_eq(player.model.fighter_id, fighter_id)
		var type_id: String = Fighters.get_fighter(fighter_id)["type"]
		assert_eq(player.type_id, type_id)
		var numbers: Dictionary = FighterTypes.numbers(type_id)
		assert_true(FighterTypes.SUPERS.has(numbers["super"]), "has the Super of its type")
		assert_eq(player.attack_range(), numbers["attack"]["range"], "the range of its type")
		assert_eq(arena.fighters.size(), MatchSettings.BOT_COUNT + 1, "against the bots")
		assert_true(arena.fire(Vector2.UP), "shoots")
		get_tree().current_scene = _previous
		_placeholder.queue_free()
		_placeholder = null
		await wait_process_frames(1)
