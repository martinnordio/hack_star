extends GutTest
## The host's world and size in a room (spec 18, Step 18, S7, D15): the start message carries
## `world` and `size` and a version (1 for Canyon Small, 2 for the rest), a friend plays the
## host's world even when it is locked for it, a previous version joins only Canyon Small, and
## the lobby names the world.

const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const GUEST_SCENE: PackedScene = preload("res://scenes/guest_match.tscn")
const LOBBY: PackedScene = preload("res://scenes/lobby.tscn")
const WORLD_PATH: String = "Margin/Column/Scroll/Content/WorldLabel"
const TEST_SAVE: String = "user://test/room_worlds_save.json"
const SEED: int = 7
# The worlds a previous version knew (before the 13 worlds).
const OLD_WORLDS: Array[String] = ["canyon", "glimmer_isles"]

var _server: FakeRoomServer
var _host: RoomClientScript
var _saved_factory: Callable
var _previous: Node
var _placeholder: Node
var _root_size: Vector2i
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
	_saved_factory = RoomClient.transport_factory
	_server = FakeRoomServer.new()
	_server.rng.seed = SEED


func after_each() -> void:
	var tree: SceneTree = get_tree()
	if is_instance_valid(_placeholder):
		if _previous != null:
			tree.current_scene = _previous
			tree.root.size = _root_size
		_placeholder.queue_free()
		await wait_process_frames(1)
	_placeholder = null
	_previous = null
	if _host != null:
		_host.leave()
		_host.free()
		_host = null
	RoomClient.leave()
	RoomClient.transport_factory = _saved_factory
	GameState.reset()


func _person(fighter_id: String, power: int, slot: int) -> Dictionary:
	return {
		"fighter": fighter_id,
		"skin": Fighters.DEFAULT_SKIN,
		"power": power,
		"hyper": false,
		"slot": slot,
	}


func _plan(world: String, size: String, people: int = 2) -> Dictionary:
	var members: Array[Dictionary] = [_person("blaze", 5, 0), _person("rocko", 7, 1)]
	if people == 1:
		members = [_person("blaze", 5, 0)]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	return RoomMatch.plan_start(GameState.match_settings, members, world, size, Fighters.ids(), rng)


# A copy of the check a previous version made of a start message (spec 14, D5).
func _previous_version_accepts(start: Dictionary) -> bool:
	if RoomProtocol.whole(start.get("v"), -1) != 1:
		return false
	return start.get("world") is String and start["world"] in OLD_WORLDS


func _after_json(message: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(message))


func _pump(frames: int = 2) -> void:
	for _i: int in frames:
		_server.poll()
		RoomClient.poll(0.0)
		if _host != null:
			_host.poll(0.0)
		await wait_process_frames(1)


# A room with the test as the host (slot 0) and this device as the friend (slot 1, Rocko); the
# host's start message for this world and size is in `RoomClient.start_info`.
func _join_room(world: String, size: String) -> void:
	GameState.match_settings.bot_count = 3
	_host = RoomClientScript.new()
	_host.transport_factory = func() -> RoomTransport: return _server.connect_client()
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	_host.create_room(RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false))
	await _pump()
	RoomClient.join_room(
		_host.state.code, RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 7, false)
	)
	await _pump()
	RoomClient.start_info = _plan(world, size)
	_host.send(RoomClient.start_info)
	await _pump()


func _open_guest(world: String, size: String) -> GuestArena:
	await _join_room(world, size)
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	_placeholder = Node.new()
	tree.root.add_child(_placeholder)
	tree.current_scene = _placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: GuestArena = GUEST_SCENE.instantiate()
	arena.read_player_input = false
	_placeholder.add_child(arena)
	await wait_process_frames(2)
	return arena


func test_the_start_message_is_valid_for_all_39_worlds_and_sizes() -> void:
	var count: int = 0
	for world: String in Worlds.ids():
		for size: String in WorldSizes.ids():
			var plan: Dictionary = _plan(world, size)
			var label: String = "%s %s" % [world, size]
			assert_eq(plan["world"], world, label)
			assert_eq(plan["size"], size, label)
			assert_true(RoomMatch.is_valid(plan), label)
			assert_true(RoomMatch.is_valid(_after_json(plan)), label + " as received")
			var canyon_small: bool = world == Worlds.CANYON and size == WorldSizes.SMALL
			assert_eq(plan["v"], 1 if canyon_small else RoomProtocol.WORLDS_VERSION, label)
			assert_eq(_previous_version_accepts(plan), canyon_small, label + ": a previous version")
			assert_eq(RoomMatch.place_of(plan), {"world": world, "size": size}, label)
			count += 1
	assert_eq(count, 39)


func test_start_version_is_1_only_for_canyon_small() -> void:
	assert_eq(RoomProtocol.start_version(Worlds.CANYON, WorldSizes.SMALL), 1)
	assert_eq(RoomProtocol.start_version(Worlds.CANYON, WorldSizes.MEDIUM), 2)
	assert_eq(RoomProtocol.start_version(Worlds.SKY_ISLANDS, WorldSizes.SMALL), 2)
	assert_eq(RoomProtocol.WORLDS_VERSION, 2)
	assert_eq(RoomProtocol.VERSION, 1, "the state messages keep their version")


func test_a_start_of_the_previous_version_without_a_size_is_canyon_small() -> void:
	var old: Dictionary = _plan(Worlds.CANYON, WorldSizes.SMALL)
	old.erase("size")
	assert_true(RoomMatch.is_valid(old), "v 1, canyon, no size")
	assert_eq(RoomMatch.place_of(old), {"world": Worlds.CANYON, "size": WorldSizes.SMALL})


func test_a_start_with_an_unknown_size_or_a_missing_size_is_refused() -> void:
	var plan: Dictionary = _plan(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	var wrong: Dictionary = plan.duplicate(true)
	wrong["size"] = "huge"
	assert_false(RoomMatch.is_valid(wrong), "unknown size")
	wrong["size"] = 2
	assert_false(RoomMatch.is_valid(wrong), "a size that is not a text")
	wrong = plan.duplicate(true)
	wrong.erase("size")
	assert_false(RoomMatch.is_valid(wrong), "v 2 without a size")
	wrong = plan.duplicate(true)
	wrong["world"] = "moon"
	assert_false(RoomMatch.is_valid(wrong), "unknown world")
	wrong = plan.duplicate(true)
	wrong["v"] = 3
	assert_false(RoomMatch.is_valid(wrong), "a later version")


func test_version_1_is_canyon_small_only() -> void:
	var plan: Dictionary = _plan(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	plan["v"] = 1
	assert_false(RoomMatch.is_valid(plan), "another world as v 1")
	plan = _plan(Worlds.CANYON, WorldSizes.MEDIUM)
	plan["v"] = 1
	assert_false(RoomMatch.is_valid(plan), "Canyon Medium as v 1")
	assert_eq(RoomMatch.place_of(plan), {"world": Worlds.CANYON, "size": WorldSizes.SMALL})


func test_a_friend_with_nothing_unlocked_plays_a_locked_large_world() -> void:
	assert_false(GameState.worlds.is_unlocked(Worlds.PIRATE_COVE, WorldSizes.LARGE))
	var arena: GuestArena = await _open_guest(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	assert_eq(ArenaLayout.world(), Worlds.PIRATE_COVE)
	assert_eq(ArenaLayout.size_id(), WorldSizes.LARGE)
	assert_true(arena.has_node("World"), "the generic builder drew the host's world")
	assert_eq(arena.fighters.size(), 4)
	assert_eq(arena.fighters[1].position.z, ArenaLayout.team_starts(2)[1].y)
	arena.free()
	assert_eq(ArenaLayout.world(), Worlds.CANYON, "the friend's own choice is the layout again")
	assert_eq(ArenaLayout.size_id(), WorldSizes.SMALL)


func test_a_start_of_canyon_small_is_played_in_canyon_even_with_another_own_choice() -> void:
	GameState.worlds.coins = 1000
	GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	GameState.worlds.choose(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	GameState.world = Worlds.LAVA_FORGE
	var arena: GuestArena = await _open_guest(Worlds.CANYON, WorldSizes.SMALL)
	assert_eq(ArenaLayout.world(), Worlds.CANYON)
	assert_eq(ArenaLayout.size_id(), WorldSizes.SMALL)
	assert_false(arena.has_node("World"), "the own world's scenery was taken out")
	assert_true(arena.has_node("Canyon"))
	assert_true(arena.world() is Canyon)
	assert_eq(GameState.world, Worlds.LAVA_FORGE, "its own choice stays")


func test_the_hosts_world_replaces_the_friends_own_scenery() -> void:
	GameState.worlds.coins = 1000
	GameState.worlds.buy(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	GameState.worlds.choose(Worlds.LAVA_FORGE, WorldSizes.SMALL)
	GameState.world = Worlds.LAVA_FORGE
	var arena: GuestArena = await _open_guest(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	assert_eq(arena.get_node_or_null("World").world_id, Worlds.PIRATE_COVE)
	assert_false(arena.has_node("Canyon"))
	var count: int = 0
	for child: Node in arena.get_children():
		if child is WorldBuilder or child is Canyon or child is GlimmerIsles:
			count += 1
	assert_eq(count, 1, "one scenery only")


func test_the_friends_choice_and_wallet_are_unchanged_after_the_match() -> void:
	GameState.worlds.coins = 120
	GameState.worlds.choose(Worlds.JUNGLE_RUINS, WorldSizes.SMALL)
	var unlocked: Dictionary[String, int] = GameState.worlds.unlocked.duplicate()
	var arena: GuestArena = await _open_guest(Worlds.MOON_BASE, WorldSizes.MEDIUM)
	assert_eq(ArenaLayout.world(), Worlds.MOON_BASE)
	_host.leave()
	await _pump(3)
	assert_eq(arena.match_state.phase, Match.Phase.OVER, "the match ended")
	assert_eq(GameState.world, Worlds.JUNGLE_RUINS)
	assert_eq(GameState.world_size, WorldSizes.SMALL)
	assert_eq(GameState.worlds.world, Worlds.JUNGLE_RUINS)
	assert_eq(GameState.worlds.coins, 120)
	assert_eq(GameState.worlds.unlocked, unlocked)
	assert_false(GameState.worlds.is_unlocked(Worlds.MOON_BASE, WorldSizes.MEDIUM))
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE))
	assert_not_null(saved, "the save file is still readable")


func test_the_host_lobby_names_its_world_and_size() -> void:
	GameState.worlds.coins = 5000
	GameState.worlds.buy(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	GameState.worlds.choose(Worlds.PIRATE_COVE, WorldSizes.LARGE)
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	RoomClient.create_room(RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false))
	await _pump()
	var screen: Control = autofree(LOBBY.instantiate())
	add_child(screen)
	var label: Label = screen.get_node(WORLD_PATH)
	assert_true(label.visible)
	assert_eq(label.text, "World: Pirate Cove · Large")
	Profile.set_language("de")
	assert_eq(
		label.text,
		"Welt: %s · %s" % [Worlds.world_name("pirate_cove"), WorldSizes.size_name("large")]
	)
	Profile.set_language("en")


func test_the_friends_lobby_names_the_hosts_world_after_a_start() -> void:
	await _join_room(Worlds.MOON_BASE, WorldSizes.MEDIUM)
	RoomClient.start_info = {}
	RoomClient.pending_start = {}
	var screen: Control = autofree(LOBBY.instantiate())
	add_child(screen)
	assert_false(screen.get_node(WORLD_PATH).visible, "no start yet: the world is not known")
	var after: Control = autofree(LOBBY.instantiate())
	RoomClient.start_info = _plan(Worlds.MOON_BASE, WorldSizes.MEDIUM)
	add_child(after)
	var label: Label = after.get_node(WORLD_PATH)
	assert_true(label.visible)
	assert_eq(label.text, "World: Moon Base · Medium")


func test_the_start_the_host_sends_is_the_one_it_plays() -> void:
	GameState.worlds.coins = 5000
	GameState.worlds.buy(Worlds.SKY_ISLANDS, WorldSizes.MEDIUM)
	GameState.worlds.choose(Worlds.SKY_ISLANDS, WorldSizes.MEDIUM)
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	RoomClient.create_room(RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false))
	await _pump()
	var screen: Control = autofree(LOBBY.instantiate())
	var opened: Array[String] = []
	screen.go_to = func(path: String) -> Error:
		opened.append(path)
		return OK
	add_child(screen)
	screen.start_match()
	assert_eq(opened, [Screens.MATCH])
	assert_eq(RoomClient.start_info["world"], Worlds.SKY_ISLANDS)
	assert_eq(RoomClient.start_info["size"], WorldSizes.MEDIUM)
	assert_eq(RoomClient.start_info["v"], RoomProtocol.WORLDS_VERSION)
	assert_true(RoomMatch.is_valid(RoomClient.start_info))
