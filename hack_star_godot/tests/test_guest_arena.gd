extends GutTest
## A friend's match (spec 14, Step 9, D3, D9, D15, D16, D17): the autoload `RoomClient` is the
## friend and the test is the host, which sends real `RoomSnapshot` messages through the model of
## the server. The match is `guest_match.tscn` (`GuestArena`); the clock of the arena is a fake one,
## so the smooth motion is tested with exact times.

const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const GUEST_SCENE: PackedScene = preload("res://scenes/guest_match.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const SEED: int = 7
const FRAME: float = 1.0 / 60.0
const TEST_SAVE: String = "user://test/guest_arena_save.json"

var _server: FakeRoomServer
var _host: RoomClientScript
# The `input` messages the host got from the friend, with the slot the server added.
var _inputs: Array[Dictionary] = []
var _saved_factory: Callable
var _previous: Node
var _placeholder: Node
var _root_size: Vector2i
var _now: Array[float] = [0.0]
var _seq: int = 0
var _player_save_path: String = ""
var _music_source: Callable
var _music_factory: Callable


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
	_inputs = []
	_now[0] = 0.0
	_seq = 0
	_music_source = Music.tracks_source
	_music_factory = Music.stream_factory


func after_each() -> void:
	await _leave_placeholder()
	Music.tracks_source = _music_source
	Music.stream_factory = _music_factory
	if _host != null:
		_host.leave()
		_host.free()
		_host = null
	RoomClient.leave()
	RoomClient.transport_factory = _saved_factory
	GameState.reset()


func _leave_placeholder() -> void:
	var tree: SceneTree = get_tree()
	if is_instance_valid(_placeholder):
		if _previous != null:
			tree.current_scene = _previous
			tree.root.size = _root_size
		_placeholder.queue_free()
		await wait_process_frames(1)
	_placeholder = null
	_previous = null


func _pump(frames: int = 2) -> void:
	for _i: int in frames:
		_server.poll()
		RoomClient.poll(0.0)
		if _host != null:
			_host.poll(0.0)
		await wait_process_frames(1)


func _person(fighter_id: String, power: int, slot: int) -> Dictionary:
	return {
		"fighter": fighter_id,
		"skin": Fighters.DEFAULT_SKIN,
		"power": power,
		"hyper": false,
		"slot": slot,
	}


# A room with the test as the host (slot 0) and this device as the friend (slot 1, Rocko), and
# the host's start message in `RoomClient.start_info`.
func _join_room() -> void:
	GameState.match_settings.bot_count = 3
	_host = RoomClientScript.new()
	_host.transport_factory = func() -> RoomTransport: return _server.connect_client()
	_host.message_received.connect(
		func(message: Dictionary) -> void:
			if message.get("type") == "input":
				_inputs.append(message)
	)
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	_host.create_room(RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false))
	await _pump()
	RoomClient.join_room(
		_host.state.code, RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 7, false)
	)
	await _pump()
	var members: Array[Dictionary] = [_person("blaze", 5, 0), _person("rocko", 7, 1)]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEED
	RoomClient.start_info = RoomMatch.plan_start(
		GameState.match_settings,
		members,
		GameState.world,
		GameState.world_size,
		Fighters.ids(),
		rng
	)
	_host.send(RoomClient.start_info)
	await _pump()


func _in_placeholder(scene: PackedScene) -> Node:
	var tree: SceneTree = get_tree()
	_previous = tree.current_scene
	_root_size = tree.root.size
	_placeholder = Node.new()
	tree.root.add_child(_placeholder)
	tree.current_scene = _placeholder
	tree.root.size = Vector2i(1280, 720)
	var scene_root: Node = scene.instantiate()
	return scene_root


## The friend's match, joined and running on the fake clock; a first snapshot (the fight) is in.
func _open(first_snapshot: bool = true) -> GuestArena:
	await _join_room()
	var arena: GuestArena = _in_placeholder(GUEST_SCENE)
	arena.clock = func() -> float: return _now[0]
	arena.read_player_input = false
	_placeholder.add_child(arena)
	await wait_process_frames(2)
	if first_snapshot:
		await _push(arena)
		await wait_process_frames(2)
	return arena


func _m(changes: Dictionary = {}) -> Dictionary:
	var m: Dictionary = {
		"phase": int(Match.Phase.FIGHT),
		"elapsed": 10.0,
		"overtime": false,
		"result": int(Match.Result.NONE),
		"place": 0,
		"alive": [1, 1, 1, 1],
	}
	m.merge(changes, true)
	return m


# One row per fighter at the fighter's place now with full health; `changes` (fighter index ->
# values) overrides.
func _rows(arena: GuestArena, changes: Dictionary = {}) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for index: int in arena.fighters.size():
		var fighter: Fighter = arena.fighters[index]
		var row: Dictionary = {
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
		row.merge(changes.get(index, {}), true)
		rows.append(row)
	return rows


func _shot(id: int, shooter: int, x: float, z: float) -> Dictionary:
	return {
		"id": id,
		"owner": shooter,
		"x": x,
		"z": z,
		"dx": 1.0,
		"dz": 0.0,
		"speed": 16.0,
		"range": 9.0,
		"size": 1.0,
		"travelled": 0.0,
	}


# The host sends one snapshot and the friend reads it.
func _push(
	arena: GuestArena, changes: Dictionary = {}, m: Dictionary = {}, shots: Array[Dictionary] = []
) -> void:
	_seq += 1
	var view: Dictionary = {
		"seq": _seq, "m": _m(m), "fighters": _rows(arena, changes), "shots": shots
	}
	_host.send(RoomSnapshot.encode(view))
	await _pump(1)


func _texts_of(arena: GuestArena, m: Dictionary) -> Dictionary:
	var reference: Match = Match.new(RoomMatch.settings_from(RoomClient.start_info), 4, 2)
	reference.restore(m)
	return {
		"countdown": reference.countdown_text(),
		"timer": reference.timer_text(),
		"banner": reference.overtime_banner_text(),
		"left": str(reference.fighters_left()),
		"red": reference.timer_red(),
		"arena": arena,
	}


func test_the_fighters_and_their_bars_come_from_the_start_message() -> void:
	var arena: GuestArena = await _open()
	assert_eq(arena.fighters.size(), 4)
	assert_eq(arena.fighters[1], arena._fighter, "its own fighter is the scene's")
	assert_eq(arena.fighters[0].name, "Host")
	assert_eq(arena.fighters[2].name, "Bot1")
	var rocko_stats: Dictionary = Economy.stats(7, FighterTypes.of_fighter("rocko"))
	assert_eq(arena.fighters[1].max_health, float(rocko_stats["health"]), "stats by power")
	assert_eq(arena.fighters[1].type_id, FighterTypes.of_fighter("rocko"))
	var colors: Array[Color] = []
	for fighter: Fighter in arena.fighters:
		assert_not_null(fighter.health_bar(), "a health bar")
		colors.append(fighter.health_bar().fixed_color)
	assert_eq(colors, [Combat.COLOR_GREEN, Combat.COLOR_GREEN, Combat.COLOR_RED, Combat.COLOR_RED])
	assert_eq(arena.fighters[0].team, arena.fighters[1].team, "the people are one team")
	assert_ne(arena.fighters[2].team, arena.fighters[0].team)
	assert_false(arena.fighters[0].is_physics_processing(), "nobody drives the host's fighter")
	assert_true(arena.fighters[1].is_physics_processing(), "the friend drives its own")
	assert_eq(arena.fighters[0].position.x, ArenaLayout.team_starts(2)[0].x)
	assert_eq(arena.fighters[1].position.z, ArenaLayout.team_starts(2)[1].y)


func test_a_snapshot_places_a_fighter_and_the_motion_is_smooth() -> void:
	var arena: GuestArena = await _open()
	var steps: Array[float] = []
	var seen: Array[float] = []
	var start_x: float = -6.0
	for frame: int in range(1, 41):
		_now[0] = frame * FRAME
		if frame % 3 == 0:
			await _push(arena, {0: {"x": start_x + 5.0 * _now[0], "z": 9.0}})
		else:
			await wait_process_frames(1)
		seen.append(arena.fighters[0].position.x)
	for index: int in range(1, seen.size()):
		steps.append(seen[index] - seen[index - 1])
	var checked: int = 0
	for index: int in range(20, steps.size()):
		assert_gt(steps[index], 0.0, "no stop in the middle of a walk (frame %d)" % index)
		assert_lt(steps[index], 1.3 * 5.0 * FRAME, "no jump (frame %d)" % index)
		checked += 1
	assert_gt(checked, 10)
	assert_almost_eq(seen[seen.size() - 1], start_x + 5.0 * (40.0 * FRAME - 0.1), 0.3)
	assert_eq(arena.fighters[0].position.z, 9.0, "the snapshot's place")


func test_a_lower_health_flashes_and_shows_a_number_and_out_knocks_out_once() -> void:
	var arena: GuestArena = await _open()
	var bot: Fighter = arena.fighters[3]
	var hurt: Array[int] = []
	var knocked: Array[int] = []
	bot.hurt.connect(func(amount: int) -> void: hurt.append(amount))
	bot.knocked_out_now.connect(func() -> void: knocked.append(1))
	var wounded: int = int(bot.max_health) - 700
	await _push(arena, {3: {"health": wounded}})
	await wait_process_frames(2)
	assert_eq(bot.health, float(wounded), "the host's health")
	assert_eq(hurt, [700] as Array[int], "a hit of 700")
	var numbers: int = 0
	for child: Node in bot.get_children():
		numbers += 1 if child is Label3D else 0
	assert_eq(numbers, 1, "a damage number")
	await _push(arena, {3: {"health": wounded}})
	assert_eq(hurt.size(), 1, "the same health is not a new hit")
	await _push(arena, {3: {"health": 0, "out": true}}, {"alive": [1, 1, 1, 0]})
	await _push(arena, {3: {"health": 0, "out": true}}, {"alive": [1, 1, 1, 0]})
	assert_true(bot.knocked_out)
	assert_eq(knocked.size(), 1, "knocked out once")


func test_a_shot_is_shown_for_its_id_and_goes_with_it() -> void:
	var arena: GuestArena = await _open()
	var shot_list: Array[Dictionary] = [_shot(5, 0, -4.0, 9.0)]
	await _push(arena, {}, {}, shot_list)
	await wait_process_frames(2)
	assert_true(arena._shot_nodes.has(5))
	var shot: Shot = arena._shot_nodes[5]
	assert_eq(shot.net_id, 5)
	assert_true(shot.display_only, "it has no damage")
	assert_eq(shot.get_parent(), arena.get_node("Shots"))
	await _push(arena, {}, {}, shot_list)
	assert_eq(arena.get_node("Shots").get_child_count(), 1, "one shot for one id")
	await _push(arena, {}, {}, [] as Array[Dictionary])
	await wait_process_frames(2)
	assert_false(arena._shot_nodes.has(5), "the shot is gone with its id")
	assert_true(not is_instance_valid(shot) or shot.is_queued_for_deletion())


func test_the_countdown_timer_banner_and_fighters_left_read_as_on_the_host() -> void:
	var arena: GuestArena = await _open(false)
	var states: Array[Dictionary] = [
		{"phase": int(Match.Phase.COUNTDOWN), "elapsed": 1.2},
		{"elapsed": 3.3},
		{"elapsed": 3.0 + 105.0},
		{"elapsed": 3.0 + 112.0, "alive": [1, 0, 1, 1]},
		{"elapsed": 3.0 + 121.0, "overtime": true},
	]
	for changes: Dictionary in states:
		await _push(arena, {}, changes)
		await wait_process_frames(2)
		var expected: Dictionary = _texts_of(arena, _m(changes))
		assert_eq(arena._countdown_label.text, expected["countdown"])
		assert_eq(arena._timer_chip.text, expected["timer"])
		assert_eq(arena._overtime_banner.text, expected["banner"])
		assert_eq(arena._overtime_banner.visible, not expected["banner"].is_empty())
		assert_eq(arena._fighters_left_chip.text, expected["left"])
		var red: bool = arena._timer_chip.text_color == Combat.COLOR_RED
		assert_eq(red, expected["red"])
	assert_eq(arena._overtime_banner.text, "OVERTIME!")
	assert_eq(arena._timer_chip.text, "0:59")
	assert_eq(arena._countdown_label.text, "", "no countdown any more")


func test_the_cover_breaks_once_when_overtime_starts() -> void:
	var arena: GuestArena = await _open()
	var walls: int = ArenaLayout.walls().size()
	assert_false(arena._cover_broken)
	await _push(arena, {}, {"overtime": true, "elapsed": 3.0 + 125.0})
	await wait_process_frames(2)
	assert_true(arena._cover_broken, "the walls and bushes are gone")
	assert_lt(ArenaLayout.walls().size(), walls)
	assert_true(ArenaLayout.bushes().is_empty())
	var after: int = ArenaLayout.walls().size()
	await _push(arena, {}, {"overtime": true, "elapsed": 3.0 + 126.0})
	await wait_process_frames(2)
	assert_eq(ArenaLayout.walls().size(), after, "only once")


func test_the_own_fighter_is_not_moved_by_snapshots_and_its_input_leaves() -> void:
	var arena: GuestArena = await _open()
	var own: Fighter = arena.fighters[1]
	var first: Vector3 = own.position
	await _push(arena, {1: {"x": first.x + 1.0, "z": first.z - 1.0}})
	await wait_process_frames(3)
	assert_eq(own.position, first, "a snapshot does not place the friend's own fighter")
	_inputs.clear()
	own.input_direction = Vector2.RIGHT
	await wait_physics_frames(20)
	await _pump(2)
	var moves: Array[Dictionary] = _inputs.filter(func(m: Dictionary) -> bool: return m.has("x"))
	assert_between(moves.size(), 4, 9, "a position about every 0.05 s")
	assert_eq(RoomProtocol.whole(moves[0]["slot"]), 1, "from the friend's slot")
	assert_gt(moves[moves.size() - 1]["x"], moves[0]["x"], "it walked")
	own.input_direction = Vector2.ZERO
	_inputs.clear()
	assert_true(arena.fire(Vector2.RIGHT), "the first press fires")
	assert_false(arena.fire(Vector2.RIGHT), "not within the cool-down")
	own.last_fire_seconds = -INF
	assert_true(arena.fire(Vector2.DOWN))
	await _pump(2)
	var fires: Array[Dictionary] = _inputs.filter(func(m: Dictionary) -> bool: return m.has("fire"))
	assert_eq(fires.size(), 2, "one fire message per press")
	assert_eq(fires[0]["fire"], [1.0, 0.0])
	_inputs.clear()
	assert_false(arena.use_super(own, Vector2.RIGHT), "an empty meter does nothing")
	await _push(arena, {1: {"charge": 1.0}})
	await wait_process_frames(2)
	assert_true(arena.use_super(own, Vector2.RIGHT), "a full meter sends the Super")
	await _pump(2)
	var supers: Array[Dictionary] = _inputs.filter(
		func(m: Dictionary) -> bool: return m.has("super")
	)
	assert_eq(supers.size(), 1)
	assert_eq(arena.get_node("Shots").get_child_count(), 0, "the host makes the shots")


func test_the_own_fighter_follows_the_host_only_while_it_dashes() -> void:
	var arena: GuestArena = await _open()
	var own: Fighter = arena.fighters[1]
	await _push(arena, {1: {"x": 3.0, "z": 4.0, "dash": true}})
	await wait_process_frames(3)
	assert_almost_eq(own.position.x, 3.0, 0.01, "the host's place while it dashes")
	assert_almost_eq(own.position.z, 4.0, 0.01)
	assert_false(arena.player_can_act(), "no walking or firing then")
	await _push(arena, {1: {"x": -5.0, "z": 4.0, "dash": false}})
	await wait_process_frames(3)
	assert_almost_eq(own.position.x, 3.0, 0.01, "not any more")
	assert_true(arena.player_can_act())


func test_the_result_is_stored_once_with_this_devices_rewards() -> void:
	var arena: GuestArena = await _open()
	var credits: int = GameState.credits
	var trophies: int = GameState.trophies["rocko"]
	var over: Dictionary = {
		"phase": int(Match.Phase.OVER),
		"result": int(Match.Result.VICTORY),
		"place": 1,
		"alive": [1, 1, 0, 0],
	}
	await _push(arena, {2: {"health": 0, "out": true}, 3: {"health": 0, "out": true}}, over)
	await wait_process_frames(3)
	var result: Dictionary = GameState.last_result
	assert_eq(result["outcome"], Match.Result.VICTORY)
	assert_eq(result["fighter"], "rocko", "the friend's own fighter")
	assert_eq(result["team_size"], 2)
	assert_true(result["room"])
	var gained: int = Economy.credits_for(Match.Result.VICTORY, GameState.match_settings)
	assert_eq(GameState.credits, credits + gained, "this device's credits")
	assert_gt(GameState.trophies["rocko"], trophies, "this device's trophies")
	assert_gt(arena._end_left, 0.0, "the wait before the result screen has begun")
	assert_lte(arena._end_left, GuestArena.END_WAIT_SECONDS)
	var after: int = GameState.credits
	await _push(arena, {}, over)
	await wait_process_frames(3)
	assert_eq(GameState.credits, after, "stored once")
	assert_eq(RoomClient.state.status, RoomState.Status.IN_ROOM, "the room stays for the lobby")


func test_the_music_plays_in_a_friends_match_and_stops_when_it_is_decided() -> void:
	var track: Dictionary = {
		"id": "first",
		"title": "First",
		"author": "Author",
		"licence": "CC0",
		"source": "https://example.org/first",
		"file": "first.mp3",
	}
	Music.tracks_source = func() -> Array: return [track]
	Music.stream_factory = func(_track: Dictionary) -> AudioStream: return AudioStreamWAV.new()
	var arena: GuestArena = await _open()
	assert_true(Music.is_playing(), "the friend's match started it")
	var over: Dictionary = {
		"phase": int(Match.Phase.OVER),
		"result": int(Match.Result.VICTORY),
		"place": 1,
		"alive": [1, 1, 0, 0],
	}
	await _push(arena, {2: {"health": 0, "out": true}, 3: {"health": 0, "out": true}}, over)
	await wait_process_frames(3)
	assert_false(Music.is_playing(), "stopped when the match was decided")


func test_the_music_stops_when_a_friend_leaves_the_match() -> void:
	var track: Dictionary = {
		"id": "first",
		"title": "First",
		"author": "Author",
		"licence": "CC0",
		"source": "https://example.org/first",
		"file": "first.mp3",
	}
	Music.tracks_source = func() -> Array: return [track]
	Music.stream_factory = func(_track: Dictionary) -> AudioStream: return AudioStreamWAV.new()
	var arena: GuestArena = await _open()
	assert_true(Music.is_playing())
	arena.get_parent().remove_child(arena)
	arena.free()
	assert_false(Music.is_playing(), "leaving stopped it")


func test_the_host_leaving_before_the_end_is_a_draw_with_the_draws_reward() -> void:
	var arena: GuestArena = await _open()
	var credits: int = GameState.credits
	_host.leave()
	await _pump(3)
	var result: Dictionary = GameState.last_result
	assert_eq(result["outcome"], Match.Result.TIME_UP, "a draw")
	assert_eq(result["place"], 0)
	assert_eq(result["fighter"], "rocko")
	assert_eq(
		GameState.credits,
		credits + Economy.credits_for(Match.Result.TIME_UP, GameState.match_settings)
	)
	assert_eq(arena.toast().text(), RoomProtocol.error_text("closed"))
	assert_eq(arena.match_state.phase, Match.Phase.OVER)


func test_a_snapshot_of_another_version_is_a_draw_and_leaves_the_room() -> void:
	var arena: GuestArena = await _open()
	var message: Dictionary = RoomSnapshot.encode(
		{"seq": 99, "m": _m(), "fighters": _rows(arena), "shots": []}
	)
	message["v"] = 2
	_host.send(message)
	await _pump(3)
	assert_eq(arena.toast().text(), RoomProtocol.error_text("version"))
	assert_eq(GameState.last_result["outcome"], Match.Result.TIME_UP)
	assert_eq(RoomClient.role, RoomClient.Role.NONE, "it left the room")


func test_back_sends_quit_and_gives_no_result() -> void:
	var arena: GuestArena = await _open()
	var credits: int = GameState.credits
	arena.get_parent().remove_child(arena)
	arena.free()
	await _pump(3)
	var quits: Array[Dictionary] = _inputs.filter(func(m: Dictionary) -> bool: return m.has("quit"))
	assert_eq(quits.size(), 1, "the host is told")
	assert_eq(RoomProtocol.whole(quits[0]["slot"]), 1)
	assert_eq(RoomClient.role, RoomClient.Role.NONE, "the friend left the room")
	assert_true(GameState.last_result.is_empty(), "no result")
	assert_eq(GameState.credits, credits, "no reward")


# The snapshots of a real host match with some hits, a shot in flight and the cover gone.
func _record_host_match() -> Dictionary:
	GameState.match_settings.bot_count = 3
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	RoomClient.create_room(RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false))
	await _recording_pump(null)
	var friend: RoomClientScript = RoomClientScript.new()
	friend.transport_factory = func() -> RoomTransport: return _server.connect_client()
	var snapshots: Array[Dictionary] = []
	friend.message_received.connect(
		func(message: Dictionary) -> void:
			if message.get("type") == "state":
				snapshots.append(message)
	)
	friend.join_room(
		RoomClient.state.code, RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 7, false)
	)
	await _recording_pump(friend)
	var members: Array[Dictionary] = [_person("blaze", 5, 0), _person("rocko", 7, 1)]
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
	var arena: MatchArena = _in_placeholder(MATCH_SCENE)
	arena.rng.seed = SEED
	arena.read_player_input = false
	_placeholder.add_child(arena)
	await wait_process_frames(2)
	arena.match_state.advance(GameState.match_settings.countdown_seconds + 0.5)
	await _recording_pump(friend, 4)
	arena.fighters[3].hit(300)
	arena.fire(Vector2.UP)
	await _recording_pump(friend, 10)
	arena.match_state.advance(GameState.match_settings.match_seconds)
	await _recording_pump(friend, 8)
	var recorded: Array[Dictionary] = snapshots.duplicate()
	# The host's match is gone before the friend's starts: the two are never in the tree together.
	arena.get_parent().remove_child(arena)
	arena.free()
	await _leave_placeholder()
	friend.leave()
	friend.free()
	RoomClient.leave()
	return {"plan": plan, "snapshots": recorded}


func _recording_pump(friend: RoomClientScript, frames: int = 3) -> void:
	for _i: int in frames:
		_server.poll()
		RoomClient.poll(0.0)
		if friend != null:
			friend.poll(0.0)
		await wait_physics_frames(1)


func test_the_snapshots_of_a_real_host_match_show_in_a_guest_arena() -> void:
	var recording: Dictionary = await _record_host_match()
	var snapshots: Array[Dictionary] = []
	snapshots.assign(recording["snapshots"])
	assert_gt(snapshots.size(), 10, "the host sent a stream")
	_server = FakeRoomServer.new()
	_server.rng.seed = SEED
	_host = RoomClientScript.new()
	_host.transport_factory = func() -> RoomTransport: return _server.connect_client()
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()
	_host.create_room(RoomProtocol.member_for("blaze", Fighters.DEFAULT_SKIN, 5, false))
	await _pump()
	RoomClient.join_room(
		_host.state.code, RoomProtocol.member_for("rocko", Fighters.DEFAULT_SKIN, 7, false)
	)
	await _pump()
	RoomClient.start_info = recording["plan"]
	var arena: GuestArena = _in_placeholder(GUEST_SCENE)
	arena.clock = func() -> float: return _now[0]
	arena.read_player_input = false
	_placeholder.add_child(arena)
	await wait_process_frames(2)
	var saw_shot: bool = false
	var hurt: bool = false
	for message: Dictionary in snapshots:
		_now[0] += 0.05
		_host.send(message)
		await _pump(1)
		await wait_process_frames(2)
		saw_shot = saw_shot or arena.get_node("Shots").get_child_count() > 0
		hurt = hurt or arena.fighters[3].health < arena.fighters[3].max_health
	assert_true(saw_shot, "the host's shot was shown")
	assert_true(hurt, "the hit bot's health dropped")
	assert_true(arena._cover_broken, "the cover went with overtime")
	assert_true(arena.match_state.in_overtime)
	assert_eq(arena.match_state.phase, Match.Phase.FIGHT)
