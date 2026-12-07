extends GutTest
## The host's match in a room (spec 14, Step 8, D3, D8, D17): the host's `RoomClient` (the
## autoload) and two friends (instances of the script) talk through the model of the server; the
## test plays the friends. The match is the host's `MatchArena` with `RoomHostDriver`.

const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const SEED: int = 7
## A free line along the south of the canyon: no rock, no border wall between x = -8.5 and 8.5.
const LINE_Z: float = 9.5
const FRIENDS: Array[Array] = [["rocko", 7, false], ["turbo", 9, true]]

var _server: FakeRoomServer
var _friends: Array[RoomClientScript] = []
var _seen: Array[Array] = []
var _saved_factory: Callable
var _previous: Node
var _placeholder: Node
var _root_size: Vector2i


func before_each() -> void:
	GameState.reset()
	_saved_factory = RoomClient.transport_factory
	_server = FakeRoomServer.new()
	_server.rng.seed = SEED
	_friends = []
	_seen = []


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
	for friend: RoomClientScript in _friends:
		friend.leave()
		friend.free()
	RoomClient.leave()
	RoomClient.transport_factory = _saved_factory
	GameState.reset()


func _pump(frames: int = 4) -> void:
	for _i: int in frames:
		_server.poll()
		RoomClient.poll(0.0)
		for friend: RoomClientScript in _friends:
			friend.poll(0.0)
		await wait_physics_frames(1)


func _join(fighter_id: String, power: int, hyper: bool) -> void:
	var friend: RoomClientScript = RoomClientScript.new()
	friend.transport_factory = func() -> RoomTransport: return _server.connect_client()
	var seen: Array = []
	friend.message_received.connect(
		func(message: Dictionary) -> void:
			seen.append({"message": message, "frame": Engine.get_physics_frames()})
	)
	_friends.append(friend)
	_seen.append(seen)
	friend.join_room(
		RoomClient.state.code,
		RoomProtocol.member_for(fighter_id, Fighters.DEFAULT_SKIN, power, hyper)
	)
	await _pump()


## The host (the autoload) creates a room, the two friends join, the host starts and opens the
## match, already in the fight. Bots do not move unless a test asks (`_brains` of the bot erased).
func _open(keep_bot_brain: bool = false) -> MatchArena:
	GameState.match_settings.bot_count = 1
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	RoomClient.create_room(
		RoomProtocol.member_for(GameState.selected_fighter, Fighters.DEFAULT_SKIN, 5, false)
	)
	await _pump()
	var members: Array[Dictionary] = [_person(GameState.selected_fighter, 5, false, 0)]
	for index: int in FRIENDS.size():
		var entry: Array = FRIENDS[index]
		await _join(entry[0], entry[1], entry[2])
		members.append(_person(entry[0], entry[1], entry[2], index + 1))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	var plan: Dictionary = RoomMatch.plan_start(
		GameState.match_settings,
		members,
		GameState.world,
		GameState.world_size,
		Fighters.ids(),
		rng
	)
	RoomClient.start_info = plan
	RoomClient.send(plan)
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	var placeholder: Node = Node.new()
	tree.root.add_child(placeholder)
	_placeholder = placeholder
	tree.current_scene = placeholder
	tree.root.size = Vector2i(1280, 720)
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.rng.seed = SEED
	arena.read_player_input = false
	placeholder.add_child(arena)
	await wait_process_frames(2)
	if not keep_bot_brain:
		arena._brains.erase(3)
	arena.match_state.advance(GameState.match_settings.countdown_seconds + 0.5)
	await _pump()
	return arena


func _person(fighter_id: String, power: int, hyper: bool, slot: int) -> Dictionary:
	return {
		"fighter": fighter_id,
		"skin": Fighters.DEFAULT_SKIN,
		"power": power,
		"hyper": hyper,
		"slot": slot,
	}


func _place(fighter: Fighter, x: float, z: float = LINE_Z) -> void:
	fighter.position = Vector3(x, 0.0, z)


## The snapshots friend `friend_index` got, decoded for the 4 fighters of the match.
func _snapshots(friend_index: int) -> Array[Dictionary]:
	var snapshots: Array[Dictionary] = []
	for entry: Dictionary in _seen[friend_index]:
		var message: Dictionary = entry["message"]
		if message.get("type") == "state":
			var snapshot: Dictionary = RoomSnapshot.decode(message, 4)
			assert_false(snapshot.is_empty(), "every snapshot decodes")
			snapshot["frame"] = entry["frame"]
			snapshots.append(snapshot)
	return snapshots


func _latest(friend_index: int) -> Dictionary:
	var snapshots: Array[Dictionary] = _snapshots(friend_index)
	return snapshots[snapshots.size() - 1] if not snapshots.is_empty() else {}


func test_a_friends_move_places_its_fighter() -> void:
	var arena: MatchArena = await _open()
	_friends[0].send(RoomProtocol.input_move(-3.0, 8.0, 1.0))
	await _pump()
	var friend: Fighter = arena.fighters[1]
	assert_almost_eq(friend.position.x, -3.0, 0.01)
	assert_almost_eq(friend.position.z, 8.0, 0.01)
	assert_almost_eq(friend.rotation.y, 1.0, 0.01)
	_friends[0].send(RoomProtocol.input_move(500.0, -500.0, 0.0))
	await _pump()
	var bounds: Rect2 = ArenaLayout.bounds().grow(2.0)
	assert_true(bounds.has_point(Vector2(friend.position.x, friend.position.z)), "kept inside")
	assert_gt(friend.position.x, 5.0, "brought to the edge, not left at 500")


func test_a_friends_fire_hurts_the_bot_and_spares_the_host() -> void:
	var arena: MatchArena = await _open()
	var host: Fighter = arena.fighters[0]
	var bot: Fighter = arena.fighters[3]
	_friends[0].send(RoomProtocol.input_move(-8.0, LINE_Z, 0.0))
	await _pump()
	_place(host, -5.5)
	_place(bot, -2.0)
	_friends[0].send(RoomProtocol.input_fire(Vector2.RIGHT))
	await _pump()
	var shots: Array[Dictionary] = arena.shots_view()
	assert_gt(shots.size(), 0, "the host made the friend's shot")
	assert_eq(shots[0]["owner"], 1, "it is the friend's")
	await wait_until(func() -> bool: return bot.health < bot.max_health, 2.0)
	assert_lt(bot.health, bot.max_health, "the bot is hurt")
	assert_lte(bot.max_health - bot.health, float(arena.fighters[1].shot_damage()))
	assert_eq(host.health, host.max_health, "the shot passed the host")


func test_a_friends_super_needs_a_full_meter() -> void:
	var arena: MatchArena = await _open()
	var friend: Fighter = arena.fighters[1]
	_friends[0].send(RoomProtocol.input_move(-8.0, LINE_Z, 0.0))
	_friends[0].send(RoomProtocol.input_super(Vector2.RIGHT))
	await _pump()
	assert_eq(arena.shots_view().size(), 0, "an empty meter does nothing")
	friend.meter.charge = 1.0
	_friends[0].send(RoomProtocol.input_super(Vector2.RIGHT))
	await _pump()
	assert_gt(arena.shots_view().size(), 0, "a full meter fires the Super")
	assert_eq(friend.meter.charge, 0.0, "and is spent")


func test_a_dashing_friend_is_not_pulled_back_by_its_old_position() -> void:
	var arena: MatchArena = await _open()
	var turbo: Fighter = arena.fighters[2]
	_friends[1].send(RoomProtocol.input_move(-8.0, LINE_Z, 0.0))
	await _pump()
	turbo.meter.charge = 1.0
	_friends[1].send(RoomProtocol.input_super(Vector2.RIGHT))
	await _pump(2)
	assert_true(turbo.is_dashing(), "the Speedy dash")
	var before: float = turbo.position.x
	_friends[1].send(RoomProtocol.input_move(-8.0, LINE_Z, 0.0))
	await _pump(2)
	assert_gt(turbo.position.x, before, "the host's position counts while it dashes")
	assert_gt(turbo.position.x, -7.5, "it was not set back to the friend's position")


func test_snapshots_come_every_fifty_milliseconds_with_every_fighter() -> void:
	var arena: MatchArena = await _open()
	arena.fighters[3].hit(30)
	_friends[0].send(RoomProtocol.input_move(-8.0, LINE_Z, 0.0))
	_friends[0].send(RoomProtocol.input_fire(Vector2.RIGHT))
	await _pump(40)
	var snapshots: Array[Dictionary] = _snapshots(0)
	assert_gt(snapshots.size(), 6, "a steady stream")
	var gaps: Array[float] = []
	for index: int in range(1, snapshots.size()):
		gaps.append(
			(
				float(snapshots[index]["frame"] - snapshots[index - 1]["frame"])
				/ float(Engine.physics_ticks_per_second)
			)
		)
		assert_gt(snapshots[index]["seq"], snapshots[index - 1]["seq"], "in order")
	var total: float = 0.0
	for gap: float in gaps:
		total += gap
	assert_almost_eq(total / float(gaps.size()), RoomHostDriver.SEND_EVERY, 0.02)
	var latest: Dictionary = _latest(0)
	assert_eq(latest["fighters"].size(), 4, "a row for each fighter")
	assert_eq(latest["m"]["phase"], int(Match.Phase.FIGHT), "the phase")
	assert_almost_eq(float(latest["fighters"][1]["x"]), -8.0, 0.05, "the friend's place")
	assert_lt(
		latest["fighters"][3]["health"], int(arena.fighters[3].max_health), "the hurt bot's health"
	)
	var with_shot: bool = false
	for snapshot: Dictionary in snapshots:
		for shot: Dictionary in snapshot["shots"]:
			assert_eq(shot["owner"], 1)
			assert_gt(shot["id"], 0)
			with_shot = true
	assert_true(with_shot, "the friend's shot is in a snapshot")
	assert_eq(_friends[1].state.slot, 2)
	assert_eq(_snapshots(1).size(), snapshots.size(), "both friends get the same stream")


func test_a_friend_who_quits_is_taken_over_by_a_bot_that_fights_the_bot() -> void:
	var arena: MatchArena = await _open(true)
	assert_false(arena._brains.has(1))
	_friends[0].send(RoomProtocol.input_quit())
	await _pump()
	assert_true(arena._brains.has(1), "a bot plays the fighter")
	assert_false(arena._brains.has(2), "the other friend is still a person")
	var ids: Array[int] = []
	for enemy: Dictionary in arena._opponents_of(1):
		ids.append(enemy["id"])
	assert_eq(ids, [3] as Array[int], "the bot, not the host")
	_place(arena.fighters[1], -8.0)
	_place(arena.fighters[3], -4.0)
	_place(arena.fighters[0], 8.0, -8.0)
	await wait_until(func() -> bool: return arena.fighters[1].last_fire_seconds > -INF, 3.0)
	assert_gt(arena.fighters[1].last_fire_seconds, -INF, "it fires at the enemy")
	assert_eq(arena.fighters[0].health, arena.fighters[0].max_health, "the host is not hurt")
	_friends[0].send(RoomProtocol.input_move(0.0, 0.0, 0.0))
	await _pump()
	assert_ne(arena.fighters[1].position.x, 0.0, "a friend that went no longer places it")


func test_a_friend_whose_connection_closes_is_taken_over() -> void:
	var arena: MatchArena = await _open()
	_friends[1].leave()
	await _pump()
	assert_true(arena._brains.has(2), "the server's `left` gives a takeover")
	assert_false(arena._brains.has(1))
	assert_eq(arena.match_state.phase, Match.Phase.FIGHT, "the match goes on")


func test_all_friends_gone_leaves_a_normal_match() -> void:
	var arena: MatchArena = await _open()
	_friends[0].send(RoomProtocol.input_quit())
	_friends[1].send(RoomProtocol.input_quit())
	await _pump()
	assert_true(arena._brains.has(1) and arena._brains.has(2))
	await wait_physics_frames(10)
	assert_eq(arena.match_state.phase, Match.Phase.FIGHT, "the match goes on")
	assert_eq(arena.match_state.result, Match.Result.NONE)
	RoomClient.ended.emit("disconnected")
	assert_true(arena._brains.has(1) and arena._brains.has(2), "a lost room changes nothing")
	arena.bots()[0].knock_out()
	assert_eq(GameState.last_result["outcome"], Match.Result.VICTORY, "the team can still win")


func test_the_hosts_back_sends_a_draw_and_the_room_closes_for_the_friends() -> void:
	var arena: MatchArena = await _open()
	await _pump(4)
	arena.get_parent().remove_child(arena)
	arena.free()
	await _pump(4)
	var last: Dictionary = _latest(0)
	assert_eq(last["m"]["phase"], int(Match.Phase.OVER))
	assert_eq(last["m"]["result"], int(Match.Result.TIME_UP), "a draw")
	assert_eq(last["m"]["place"], 0)
	for friend: RoomClientScript in _friends:
		assert_eq(friend.state.status, RoomState.Status.CLOSED, "the room is gone")
	assert_eq(RoomClient.role, RoomClient.Role.NONE, "the host left the room")


func test_a_finished_match_sends_its_result_and_keeps_the_room_open() -> void:
	var arena: MatchArena = await _open()
	arena.bots()[0].knock_out()
	await _pump(4)
	assert_eq(_latest(0)["m"]["result"], int(Match.Result.VICTORY), "the team won")
	var count: int = _snapshots(0).size()
	await _pump(10)
	assert_eq(_snapshots(0).size(), count, "no more snapshots after the end")
	arena.get_parent().remove_child(arena)
	arena.free()
	await _pump(4)
	assert_eq(RoomClient.state.status, RoomState.Status.IN_ROOM, "the lobby needs the room")
	assert_eq(_friends[0].state.status, RoomState.Status.IN_ROOM)


func test_the_hypercharge_flag_of_a_friend_fills_only_its_meter_faster() -> void:
	var arena: MatchArena = await _open()
	for fighter: Fighter in arena.fighters:
		fighter.meter.register_hit()
	await _pump(6)
	var rows: Array = _latest(0)["fighters"]
	assert_gt(rows[2]["charge"], rows[1]["charge"], "the hack fills turbo's meter faster")
	assert_eq(rows[1]["charge"], rows[0]["charge"], "nobody else gets it")
	assert_eq(rows[0]["charge"], rows[3]["charge"])


func test_a_hurt_fighter_shows_a_lower_health_in_the_next_snapshot() -> void:
	var arena: MatchArena = await _open()
	await _pump(4)
	var before: int = _latest(1)["fighters"][2]["health"]
	arena.fighters[2].hit(25)
	await _pump(6)
	assert_lt(_latest(1)["fighters"][2]["health"], before)
	arena.fighters[1].knock_out()
	await _pump(6)
	assert_true(_latest(1)["fighters"][1]["out"], "a knock-out is `out`")
