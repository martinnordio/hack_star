extends GutTest
## Created fighters in rooms (spec 15 Step 12, D16; S12, S22, S36): the member on the wire (the
## created id, the look code as the skin, the name), the checks of the model of the server and of
## the start message, and the arenas that draw a friend's created fighter from its look code.

const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const GUEST_SCENE: PackedScene = preload("res://scenes/guest_match.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")
const TEST_SAVE: String = "user://test/room_created_save.json"
const SEED: int = 7

var _server: FakeRoomServer
var _clients: Array[RoomClientScript] = []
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
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_saved_factory = RoomClient.transport_factory
	_server = FakeRoomServer.new()
	_server.rng.seed = SEED
	_clients = []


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
	for client: RoomClientScript in _clients:
		client.leave()
		client.free()
	RoomClient.leave()
	RoomClient.transport_factory = _saved_factory
	GameState.reset()


func _look(type: String = "thrower", main: int = 4, head: int = 0) -> Dictionary:
	var look: Dictionary = CreatedFighters.default_look(type)
	look["main"] = CreatedFighters.COLORS[main]
	look["head"] = head
	return look


func _use_row(fighter_id: String, fighter_name: String, look: Dictionary) -> void:
	var row: Dictionary = {
		"id": fighter_id, "name": fighter_name, "look": look, "skins": [], "rev": 0
	}
	Fighters.use_created([row])


# A member as the server sends it back: a seat of a `room` message.
func _seat(fighter_id: String, skin: String, fighter_name: Variant = null) -> Dictionary:
	var seat: Dictionary = {"fighter": fighter_id, "skin": skin, "power": 5, "hyper": false}
	if fighter_name != null:
		seat["name"] = fighter_name
	return seat


func _client() -> RoomClientScript:
	var client: RoomClientScript = RoomClientScript.new()
	client.transport_factory = func() -> RoomTransport: return _server.connect_client()
	_clients.append(client)
	return client


func _pump(frames: int = 4) -> void:
	for _i: int in frames:
		_server.poll()
		RoomClient.poll(0.0)
		for client: RoomClientScript in _clients:
			client.poll(0.0)
		await wait_process_frames(1)


# The member a hand-made client sends (no registry row needed).
func _created_member(fighter_id: String, look: Dictionary, fighter_name: String) -> Dictionary:
	return {
		"fighter": fighter_id,
		"skin": CreatedFighters.look_code(look),
		"power": 5,
		"hyper": false,
		"name": fighter_name,
	}


func _signature(model: FighterModel) -> Array[String]:
	var result: Array[String] = []
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var colour: String = ""
		if mesh.material_override is ShaderMaterial:
			var material: ShaderMaterial = mesh.material_override
			colour = material.get_shader_parameter("albedo").to_html()
		var place: String = "%s/%d" % [model.get_path_to(mesh.get_parent()), mesh.get_index()]
		result.append("%s|%s|%s|%s" % [place, mesh.mesh.get_aabb().size, mesh.position, colour])
	return result


func _reference_signature(look: Dictionary) -> Array[String]:
	var model: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(model)
	model.setup("custom", CreatedFighters.look_code(look))
	return _signature(model)


func _in_placeholder(scene: PackedScene) -> Node:
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	_placeholder = Node.new()
	tree.root.add_child(_placeholder)
	tree.current_scene = _placeholder
	tree.root.size = Vector2i(1280, 720)
	return scene.instantiate()


func test_a_created_member_round_trips_for_the_first_and_the_last_id() -> void:
	for fighter_id: String in ["custom", "custom-15"]:
		var look: Dictionary = _look("tank", 2, 1)
		_use_row(fighter_id, "Zap", look)
		var member: Dictionary = RoomProtocol.member_for(fighter_id, Fighters.DEFAULT_SKIN, 9, true)
		assert_eq(member["fighter"], fighter_id)
		assert_eq(member["skin"], CreatedFighters.look_code(look), "the look code is the skin")
		assert_eq(member["name"], "Zap")
		assert_eq(member["power"], 9)
		assert_true(member["hyper"])
		var wire: Dictionary = JSON.parse_string(JSON.stringify(RoomProtocol.create(member)))
		assert_eq(wire["member"]["name"], "Zap", "the name is sent")
		var back: Dictionary = RoomProtocol.member_from_wire(wire["member"])
		assert_eq(back["fighter"], fighter_id)
		assert_eq(back["skin"], member["skin"])
		assert_eq(back["name"], "Zap")
		assert_eq(back["power"], 9)


func test_a_catalogue_fighter_has_no_name_on_the_wire() -> void:
	var member: Dictionary = RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 5, false)
	assert_false(member.has("name"))
	assert_false(RoomProtocol.create(member)["member"].has("name"))
	var seat: Dictionary = _seat("rocko", Fighters.DEFAULT_SKIN, "Sneaky")
	assert_false(RoomProtocol.member_from_wire(seat).has("name"), "a name of a catalogue fighter")


func test_a_created_id_without_a_row_is_blaze() -> void:
	var member: Dictionary = RoomProtocol.member_for("custom", Fighters.DEFAULT_SKIN, 5, false)
	assert_eq(member["fighter"], RoomProtocol.STAND_IN)
	assert_eq(member["skin"], Fighters.DEFAULT_SKIN)
	assert_false(member.has("name"))


func test_a_bad_look_code_or_name_on_the_wire_is_blaze() -> void:
	var code: String = CreatedFighters.look_code(_look())
	var bad: Array[Dictionary] = [
		_seat("custom", "L9" + code.substr(2), "Zap"),
		_seat("custom", "default", "Zap"),
		_seat("custom", code.substr(0, 10), "Zap"),
		_seat("custom", code),
		_seat("custom", code, ""),
		_seat("custom", code, "   "),
		_seat("custom", code, "Thirteen char"),
		_seat("custom", code, 12),
		_seat("custom-16", code, "Zap"),
	]
	for seat: Dictionary in bad:
		var member: Dictionary = RoomProtocol.member_from_wire(seat)
		assert_eq(member["fighter"], RoomProtocol.STAND_IN, str(seat))
		assert_eq(member["skin"], Fighters.DEFAULT_SKIN, str(seat))
		assert_false(member.has("name"), str(seat))


func test_a_name_is_trimmed_and_twelve_characters_pass() -> void:
	var code: String = CreatedFighters.look_code(_look())
	assert_eq(RoomProtocol.member_from_wire(_seat("custom", code, "  Zap  "))["name"], "Zap")
	var twelve: String = "ABCDEFGHIJKL"
	assert_eq(RoomProtocol.member_from_wire(_seat("custom-2", code, twelve))["name"], twelve)


func test_the_screens_name_and_type_come_from_the_member() -> void:
	_use_row("custom", "Mine", _look("tank"))
	var friend: Dictionary = {
		"fighter": "custom",
		"skin": CreatedFighters.look_code(_look("sharpshooter")),
		"name": "Theirs",
	}
	assert_eq(RoomProtocol.display_name(friend), "Theirs", "not the name of this device's custom")
	assert_eq(RoomProtocol.type_of(friend), "sharpshooter", "not the type of this device's custom")
	assert_eq(RoomProtocol.display_name({"fighter": "rocko"}), "Rocko")
	assert_eq(RoomProtocol.type_of({"fighter": "rocko"}), FighterTypes.of_fighter("rocko"))


func test_the_server_accepts_a_created_member_and_rejects_a_wrong_one() -> void:
	var good: RoomClientScript = _client()
	good.create_room(_created_member("custom", _look(), "Zap"))
	var no_name: RoomClientScript = _client()
	var member: Dictionary = _created_member("custom", _look(), "Zap")
	member.erase("name")
	no_name.create_room(member)
	var long_name: RoomClientScript = _client()
	long_name.create_room(_created_member("custom", _look(), "Thirteen char"))
	var bad_look: RoomClientScript = _client()
	member = _created_member("custom", _look(), "Zap")
	member["skin"] = "Lxyz"
	bad_look.create_room(member)
	var wrong_id: RoomClientScript = _client()
	wrong_id.create_room(_created_member("custom-16", _look(), "Zap"))
	var named_catalogue: RoomClientScript = _client()
	member = RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 5, false)
	member["name"] = "Rocky"
	named_catalogue.create_room(member)
	await _pump()
	assert_eq(good.state.status, RoomState.Status.IN_ROOM)
	assert_eq(good.state.members[0]["name"], "Zap", "the room says the name back")
	for refused: RoomClientScript in [no_name, long_name, bad_look, wrong_id, named_catalogue]:
		assert_eq(refused.state.status, RoomState.Status.FAILED)
		assert_eq(refused.state.error, "bad-member")


func test_a_start_with_two_created_fighters_is_valid_and_a_bad_look_is_not() -> void:
	var members: Array[Dictionary] = [
		RoomProtocol.member_from_wire(_seat("custom", CreatedFighters.look_code(_look()), "Zap")),
		RoomProtocol.member_from_wire(
			_seat("custom-3", CreatedFighters.look_code(_look("tank", 1, 2)), "Boom")
		),
	]
	members[0]["slot"] = 0
	members[1]["slot"] = 1
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	var start: Dictionary = RoomMatch.plan_start(
		GameState.match_settings,
		members,
		GameState.world,
		GameState.world_size,
		Fighters.ids(),
		rng
	)
	assert_true(RoomMatch.is_valid(start))
	assert_eq(start["fighters"][0]["name"], "Zap")
	assert_eq(start["fighters"][1]["name"], "Boom")
	assert_false(start["fighters"][2].has("name"), "a bot is a catalogue fighter")
	var wire: Dictionary = JSON.parse_string(JSON.stringify(start))
	assert_true(RoomMatch.is_valid(wire), "after JSON")
	var broken: Dictionary = wire.duplicate(true)
	broken["fighters"][1]["skin"] = "L9999"
	assert_false(RoomMatch.is_valid(broken), "a bad look code")
	broken = wire.duplicate(true)
	broken["fighters"][0].erase("name")
	assert_false(RoomMatch.is_valid(broken), "a missing name")
	broken = wire.duplicate(true)
	broken["fighters"][0]["name"] = "Thirteen char"
	assert_false(RoomMatch.is_valid(broken), "a 13-character name")
	broken = wire.duplicate(true)
	broken["fighters"][0]["fighter"] = "custom-16"
	assert_false(RoomMatch.is_valid(broken), "an id the server does not have")


func test_the_lobby_shows_a_friends_created_name() -> void:
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	GameState.save_path = TEST_SAVE
	Profile.create_fighter("Mine", _look("tank"))
	GameState.select("custom", Fighters.DEFAULT_SKIN)
	RoomClient.create_room(RoomProtocol.member_for("custom", Fighters.DEFAULT_SKIN, 5, false))
	await _pump()
	var friend: RoomClientScript = _client()
	friend.join_room(
		RoomClient.state.code, _created_member("custom", _look("sharpshooter"), "Theirs")
	)
	await _pump()
	var screen: Control = autofree(preload("res://scenes/lobby.tscn").instantiate())
	screen.go_to = func(_path: String) -> Error: return OK
	add_child(screen)
	await wait_process_frames(2)
	var rows: Node = screen.get_node("Margin/Column/Scroll/Content/Members")
	assert_eq(rows.get_child_count(), 2)
	assert_eq(rows.get_child(0).get_node("Line/Names/Fighter").text, "Mine")
	assert_eq(rows.get_child(1).get_node("Line/Names/Fighter").text, "Theirs")


# A room where the test is the host (slot 0, a created `custom` with look A) and this device is
# the friend (slot 1, its own `custom` with look B); the start message is in `RoomClient`.
func _join_as_friend(look_a: Dictionary, look_b: Dictionary) -> RoomClientScript:
	GameState.match_settings.bot_count = 3
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	Profile.create_fighter("Mine", look_b)
	GameState.select("custom", Fighters.DEFAULT_SKIN)
	var host: RoomClientScript = _client()
	host.create_room(_created_member("custom", look_a, "Hosty"))
	await _pump()
	RoomClient.join_room(
		host.state.code, RoomProtocol.member_for("custom", Fighters.DEFAULT_SKIN, 7, false)
	)
	await _pump()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	RoomClient.start_info = RoomMatch.plan_start(
		GameState.match_settings,
		RoomClient.state.members,
		GameState.world,
		GameState.world_size,
		Fighters.ids(),
		rng
	)
	host.send(RoomClient.start_info)
	await _pump()
	return host


func _open_guest() -> GuestArena:
	var arena: GuestArena = _in_placeholder(GUEST_SCENE)
	arena.read_player_input = false
	_placeholder.add_child(arena)
	await wait_process_frames(2)
	return arena


func test_two_devices_with_the_same_id_both_show_their_own_look_in_the_guest_match() -> void:
	var look_a: Dictionary = _look("sharpshooter", 0, 1)
	var look_b: Dictionary = _look("tank", 6, 2)
	await _join_as_friend(look_a, look_b)
	var arena: GuestArena = await _open_guest()
	assert_eq(arena.fighters.size(), 4)
	var host_fighter: Fighter = arena.fighters[0]
	var own: Fighter = arena.fighters[1]
	assert_eq(host_fighter.model.fighter_id, "custom")
	assert_eq(host_fighter.model.skin_id, CreatedFighters.look_code(look_a))
	assert_eq(own.model.skin_id, CreatedFighters.look_code(look_b))
	var host_signature: Array[String] = _signature(host_fighter.model)
	assert_eq(host_signature, _reference_signature(look_a), "the host's model, on every device")
	assert_eq(_signature(own.model), _reference_signature(look_b), "this device's own model")
	assert_ne(host_signature, _signature(own.model), "the same id, two looks")
	assert_gte(host_signature.size(), 15, "a real model, not the stand-in")
	assert_eq(host_fighter.type_id, "sharpshooter", "the host's type from its look code")
	assert_eq(own.type_id, "tank")


func test_a_friend_in_swiss_german_finishes_the_match_with_its_created_fighter() -> void:
	await _join_as_friend(_look("thrower", 1), _look("tank", 6, 1))
	Strings.use("gsw")
	var arena: GuestArena = await _open_guest()
	var trophies: int = GameState.trophies["custom"]
	var over: Dictionary = {
		"phase": int(Match.Phase.OVER),
		"result": int(Match.Result.VICTORY),
		"place": 1,
		"alive": [1, 1, 0, 0],
	}
	var rows: Array[Dictionary] = []
	for fighter: Fighter in arena.fighters:
		(
			rows
			. append(
				{
					"x": fighter.position.x,
					"z": fighter.position.z,
					"facing": PI,
					"health": int(fighter.max_health),
					"out": false,
					"charge": 0.0,
					"hyper_charge": 0.0,
					"hyper_left": 0.0,
					"dash": false,
				}
			)
		)
	var snapshot: Dictionary = {"seq": 1, "m": over, "fighters": rows, "shots": []}
	var host: RoomClientScript = _clients[0]
	host.send(RoomSnapshot.encode(snapshot))
	await _pump()
	await wait_process_frames(3)
	var result: Dictionary = GameState.last_result
	assert_eq(result["outcome"], Match.Result.VICTORY)
	assert_eq(result["fighter"], "custom")
	assert_eq(result["skin"], CreatedFighters.look_code(_look("tank", 6, 1)))
	assert_gt(GameState.trophies["custom"], trophies, "the trophies go to this device's fighter")


func test_the_host_match_draws_a_friends_created_fighter_from_its_look_code() -> void:
	GameState.match_settings.bot_count = 1
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	Profile.create_fighter("Mine", _look("tank", 6))
	GameState.select("custom", Fighters.DEFAULT_SKIN)
	RoomClient.create_room(RoomProtocol.member_for("custom", Fighters.DEFAULT_SKIN, 5, false))
	await _pump()
	var look_friend: Dictionary = _look("sharpshooter", 0, 2)
	var friend: RoomClientScript = _client()
	friend.join_room(RoomClient.state.code, _created_member("custom", look_friend, "Theirs"))
	await _pump()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	RoomClient.start_info = RoomMatch.plan_start(
		GameState.match_settings,
		RoomClient.state.members,
		GameState.world,
		GameState.world_size,
		Fighters.ids(),
		rng
	)
	RoomClient.send(RoomClient.start_info)
	var arena: MatchArena = _in_placeholder(MATCH_SCENE)
	arena.rng.seed = SEED
	arena.read_player_input = false
	_placeholder.add_child(arena)
	await wait_process_frames(2)
	assert_eq(arena.fighters.size(), 3)
	assert_eq(arena.fighters[1].model.skin_id, CreatedFighters.look_code(look_friend))
	assert_eq(_signature(arena.fighters[1].model), _reference_signature(look_friend))
	assert_eq(arena.fighters[1].type_id, "sharpshooter", "the friend's type, not this device's")
	assert_eq(arena.fighters[0].type_id, "tank")
	assert_ne(_signature(arena.fighters[0].model), _signature(arena.fighters[1].model))
