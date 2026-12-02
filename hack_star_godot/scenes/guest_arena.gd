class_name GuestArena
extends Arena
## A friend's match (`guest_match.tscn`, spec 14, D3, D9, D15, D16, D17): the same arena and HUD
## as the host's `MatchArena`, but nothing is decided here. The fighters come from the host's
## `start` message (`RoomClient.start_info`); the host's snapshots (`RoomSnapshot`) go into a
## `SnapshotBuffer`, and every frame the other fighters and the shots are drawn from it, the
## health, meters and knock-outs are the host's, and a `Match` that `restore`s the host's `m` makes
## the same countdown, timer, overtime banner and fighters-left texts as on the host. The friend's
## own fighter is the scene's `Fighter`: it walks at once with the local input and sends its place
## every `SEND_EVERY` seconds, its fire and Super presses leave as messages (the host decides what
## they do), and it follows the host's position only while the snapshot says it dashes.
## When the match is over its result is given to this device's own player (`MatchRewards`); the
## host leaving or the connection going before the end is a draw for this device.

## How long the arena stays after the end, so the last knock-out is seen.
const END_WAIT_SECONDS: float = MatchArena.END_WAIT_SECONDS
## Seconds between two position messages.
const SEND_EVERY: float = RoomHostDriver.SEND_EVERY
# A frame time that adds up to a little under `SEND_EVERY` still sends.
const SEND_TOLERANCE: float = 0.001
const FIGHTER_SCENE: PackedScene = preload("res://scenes/fighter.tscn")

## The friend's own copy of the match flow, `restore`d from the snapshots.
var match_state: Match
## Every fighter of the match, in the order of the start message; the friend's own is `$Fighter`.
var fighters: Array[Fighter] = []
## The seconds the snapshots are timed and drawn by; a test replaces it.
var clock: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0

var _start: Dictionary = {}
var _settings: MatchSettings
var _humans: int = 1
var _own_index: int = 1
var _buffer: SnapshotBuffer = SnapshotBuffer.new()
# The shots shown, by the host's id (null for one whose shooter is not known).
var _shot_nodes: Dictionary[int, Shot] = {}
var _dashing: bool = false
var _since_send: float = 0.0
var _end_left: float = -1.0

@onready var _bots: Node3D = $Bots
@onready var _countdown_label: Label = $Hud/MatchHud/CountdownLabel
@onready var _settings_label: Label = $Hud/MatchHud/SettingsLabel
@onready var _overtime_banner: Label = $Hud/MatchHud/OvertimeBanner
@onready var _timer_chip: IconChip = $Hud/MatchHud/TimerChip
@onready var _fighters_left_chip: IconChip = $Hud/MatchHud/FightersLeftChip


func _ready() -> void:
	_load_start()
	super._ready()
	if _start.is_empty():
		RoomClient.leave()
		Screens.go_home.call_deferred()
		return
	_settings = RoomMatch.settings_from(_start)
	var level: Dictionary = MatchSettings.level(_settings.bot_level)
	var entries: Array = _start["fighters"]
	for index: int in entries.size():
		_add_fighter(index, entries[index], level)
	match_state = Match.new(_settings, fighters.size(), _humans)
	_super_button.segments = _settings.supers_per_hypercharge
	_update_hud()
	RoomClient.message_received.connect(_on_message)
	RoomClient.ended.connect(_on_room_ended)


func _exit_tree() -> void:
	super._exit_tree()
	if RoomClient.message_received.is_connected(_on_message):
		RoomClient.message_received.disconnect(_on_message)
	if RoomClient.ended.is_connected(_on_room_ended):
		RoomClient.ended.disconnect(_on_room_ended)
	# Back before the end: the host's fighter gets a bot, this device leaves with no result.
	if match_state != null and _end_left < 0.0:
		RoomClient.send(RoomProtocol.input_quit())
		RoomClient.leave()


## The friend may act in the fight, while its fighter is in the match and not dashing (the
## host moves it then).
func player_can_act() -> bool:
	return (
		match_state != null and match_state.can_act() and not _fighter.knocked_out and not _dashing
	)


## A quick tap aims at the nearest enemy still in the match: the bots, not the team.
func tap_targets() -> Array[Vector2]:
	var targets: Array[Vector2] = []
	for index: int in range(_humans, fighters.size()):
		var bot: Fighter = fighters[index]
		if not bot.knocked_out:
			targets.append(Vector2(bot.position.x, bot.position.z))
	return targets


## A press of fire: the fighter turns, plays its shoot animation and flash at once and the aim
## is sent to the host, which makes the shot. True when it was sent (the type's cool-down).
func fire(direction: Vector2) -> bool:
	if not player_can_act() or direction.is_zero_approx():
		return false
	var now: float = Time.get_ticks_msec() / 1000.0
	var cooldown: float = Attacks.cooldown(_fighter.type_id, Combat.COOLDOWN)
	if not Combat.can_fire(now, _fighter.last_fire_seconds, cooldown):
		return false
	_fighter.last_fire_seconds = now
	_show_own_shot(direction)
	RoomClient.send(RoomProtocol.input_fire(direction))
	return true


## A press of the Super: sent to the host when the meter (the host's) is full.
func use_super(fighter: Fighter, direction: Vector2) -> bool:
	if fighter != _fighter or not player_can_act() or direction.is_zero_approx():
		return false
	if not _fighter.meter.is_full():
		return false
	_show_own_shot(direction)
	RoomClient.send(RoomProtocol.input_super(direction))
	return true


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if match_state == null:
		return
	_since_send += delta
	if _since_send + SEND_TOLERANCE < SEND_EVERY:
		return
	_since_send = 0.0
	if player_can_act():
		RoomClient.send(
			RoomProtocol.input_move(_fighter.position.x, _fighter.position.z, _fighter.rotation.y)
		)


func _process(delta: float) -> void:
	super._process(delta)
	if match_state == null:
		return
	_show_snapshot(delta)
	_update_hud()
	_finish_if_over()
	_wait_for_the_end(delta)


func _start_point() -> Vector2:
	if _start.is_empty():
		return super._start_point()
	return ArenaLayout.team_starts(_humans)[_own_index]


# The host's world and size from the start message, even when they are locked for this friend;
# the friend's own choice stays as it is (spec 18, D15).
func _chosen_world() -> Dictionary:
	var info: Dictionary = RoomClient.start_info
	if RoomClient.role != RoomClient.Role.FRIEND or not RoomMatch.is_valid(info):
		return super._chosen_world()
	return RoomMatch.place_of(info)


# Reads the start message of the room this device joined; empty when it is not one to play.
func _load_start() -> void:
	var info: Dictionary = RoomClient.start_info
	if RoomClient.role != RoomClient.Role.FRIEND or not RoomMatch.is_valid(info):
		return
	var index: int = RoomMatch.index_of_slot(info, RoomClient.state.slot)
	if index < 1:
		return
	_start = info
	_own_index = index
	_humans = RoomMatch.humans_of(info)


# Adds fighter `index` of the start message: the scene's own `Fighter` for this device's player,
# a fighter nobody drives for the others.
func _add_fighter(index: int, entry: Dictionary, level: Dictionary) -> void:
	var fighter: Fighter = _fighter
	if index != _own_index:
		fighter = FIGHTER_SCENE.instantiate()
		var start: Vector2 = _start_of(index)
		fighter.name = _name_of(index)
		fighter.position = Vector3(start.x, 0.0, start.y)
		fighter.rotation.y = PI
		_bots.add_child(fighter)
		fighter.set_physics_process(false)
	fighter.set_look(entry["fighter"], entry["skin"])
	fighter.set_type(RoomProtocol.type_of(entry))
	var person: bool = index < _humans
	var stats: Dictionary = Economy.stats(RoomProtocol.whole(entry["power"], 1), fighter.type_id)
	fighter.max_health = float(stats["health"])
	fighter.damage = stats["damage"]
	fighter.health = fighter.max_health
	fighter.number_color = Combat.COLOR_RED if person else Color.WHITE
	fighter.team = Teams.team_of(index, _humans)
	fighter.show_health_bar(Combat.COLOR_GREEN if person else Combat.COLOR_RED)
	watch_knock_out(fighter)
	if person:
		fighter.meter.always_hyper = entry.get("hyper") == true
	else:
		fighter.meter.can_hyper = level["hyper"]
	fighter.show_super_bar()
	fighters.append(fighter)


func _name_of(index: int) -> String:
	if index >= _humans:
		return "Bot%d" % (index - _humans + 1)
	return "Host" if index == 0 else "Friend%d" % index


func _start_of(index: int) -> Vector2:
	var starts: Array[Vector2] = ArenaLayout.team_starts(_humans)
	return starts[index % starts.size()]


func _on_message(message: Dictionary) -> void:
	if message.get("type") != "state" or _end_left >= 0.0:
		return
	if RoomProtocol.whole(message.get("v"), -1) != RoomProtocol.VERSION:
		_toast.show_text(RoomProtocol.error_text("version"))
		RoomClient.leave()
		_end_as_draw()
		return
	var snapshot: Dictionary = RoomSnapshot.decode(message, fighters.size())
	if not snapshot.is_empty():
		_buffer.push(snapshot, float(clock.call()))


# The room is over before the match is: the host left or the connection was lost. A match the
# host had already finished keeps its result; any other is a draw for this device.
func _on_room_ended(reason: String) -> void:
	if _end_left >= 0.0:
		return
	if not _buffer.is_empty():
		match_state.restore(_buffer.latest()["m"])
	if match_state.phase == Match.Phase.OVER:
		_finish_if_over()
		return
	_toast.show_text(RoomProtocol.error_text(reason))
	_end_as_draw()


func _end_as_draw() -> void:
	match_state.phase = Match.Phase.OVER
	match_state.result = Match.Result.TIME_UP
	match_state.place = 0
	_finish_if_over()


# Draws what the buffer holds at this moment: the match, the fighters and the shots.
func _show_snapshot(delta: float) -> void:
	var view: Dictionary = _buffer.sample(float(clock.call()))
	if view.is_empty():
		return
	if _end_left < 0.0:
		match_state.restore(view["m"])
	if match_state.cover_gone():
		break_cover()
	var rows: Array = view["fighters"]
	for index: int in fighters.size():
		_show_fighter(index, rows[index], delta)
	_show_shots(view["shots"])


func _show_fighter(index: int, row: Dictionary, delta: float) -> void:
	var fighter: Fighter = fighters[index]
	fighter.apply_remote(row["health"], row["out"])
	if not fighter.knocked_out:
		fighter.meter.charge = row["charge"]
		fighter.meter.hyper_charge = row["hyper_charge"]
		fighter.meter.hyper_left = row["hyper_left"]
	if index == _own_index:
		_follow_the_host_while_dashing(row)
		return
	if fighter.knocked_out:
		return
	var target: Vector3 = Vector3(row["x"], fighter.position.y, row["z"])
	var moved: Vector2 = Vector2(target.x - fighter.position.x, target.z - fighter.position.z)
	fighter.position = target
	fighter.rotation.y = row["facing"]
	var yaw: float = fighter.rotation.y
	fighter.face(fighter.screen_direction(Vector2(-sin(yaw), -cos(yaw))))
	var speed: float = moved.length() / maxf(delta, 0.001)
	fighter.model.running = speed > fighter.running_speed
	if fighter.model.cutout_animator() != null:
		fighter.model.cutout_animator().walk_speed = speed
	fighter.model.set_see_through(ArenaLayout.in_bush(Vector2(target.x, target.z)))


# The friend's fighter is its own, except while the host's snapshot says it dashes: then the
# host's newest position counts.
func _follow_the_host_while_dashing(row: Dictionary) -> void:
	_dashing = row["dash"] and not _fighter.knocked_out
	if not _dashing:
		return
	var newest: Dictionary = _buffer.latest()["fighters"][_own_index]
	_fighter.position = Vector3(newest["x"], _fighter.position.y, newest["z"])
	_fighter.model.running = true


# Shows a display-only `Shot` for each id the host has and nobody here has seen, places the
# others and frees the ones that are gone.
func _show_shots(shots: Array) -> void:
	var present: Dictionary[int, bool] = {}
	for source: Dictionary in shots:
		var id: int = source["id"]
		present[id] = true
		if not _shot_nodes.has(id):
			_shot_nodes[id] = _spawn_shot(source)
		var shot: Shot = _shot_nodes[id]
		if is_instance_valid(shot):
			shot.global_position = Vector3(source["x"], shot.global_position.y, source["z"])
	for id: int in _shot_nodes.keys():
		if present.has(id):
			continue
		var gone: Shot = _shot_nodes[id]
		_shot_nodes.erase(id)
		if is_instance_valid(gone):
			gone.ended.emit(gone.global_position, false)
			gone.queue_free()


func _spawn_shot(source: Dictionary) -> Shot:
	var shooter_index: int = source["owner"]
	if shooter_index < 0 or shooter_index >= fighters.size():
		return null
	var aim: Vector2 = Vector2(source["dx"], source["dz"])
	var shot: Shot = Shot.new()
	shot.max_range = source["range"]
	shot.speed = source["speed"]
	shot.size_scale = source["size"]
	shot.display_only = true
	_launch_shot(fighters[shooter_index], shot, aim, 0)
	shot.net_id = source["id"]
	shot.travelled = source["travelled"]
	# `_show_shots` places it from the snapshots, so it does not fly on its own.
	shot.set_physics_process(false)
	if shooter_index != _own_index and not aim.is_zero_approx():
		_aim_fighter(fighters[shooter_index], aim)
		_effects.play(
			ArenaEffects.FLASH,
			fighters[shooter_index].muzzle.global_position,
			Color(1.0, 0.95, 0.7)
		)
	return shot


# The friend's own fighter at a press: it turns and plays its shoot animation and flash at once.
func _show_own_shot(direction: Vector2) -> void:
	_aim_fighter(_fighter, direction)
	_effects.play(ArenaEffects.FLASH, _fighter.muzzle.global_position, Color(1.0, 0.95, 0.7))


func _update_hud() -> void:
	var countdown: String = match_state.countdown_text()
	_countdown_label.text = countdown
	_countdown_label.visible = not countdown.is_empty()
	_settings_label.text = _settings.summary()
	_settings_label.visible = match_state.phase == Match.Phase.COUNTDOWN
	var banner: String = match_state.overtime_banner_text()
	_overtime_banner.text = banner
	_overtime_banner.visible = not banner.is_empty()
	_timer_chip.text = match_state.timer_text()
	_timer_chip.text_color = Combat.COLOR_RED if match_state.timer_red() else Color.WHITE
	_fighters_left_chip.text = str(match_state.fighters_left())


# Once the match is over: the rewards of this device's own player, once, and the wait before
# leaving.
func _finish_if_over() -> void:
	if match_state.phase != Match.Phase.OVER or _end_left >= 0.0:
		return
	_end_left = END_WAIT_SECONDS
	Music.stop()
	var entry: Dictionary = _start["fighters"][_own_index]
	MatchRewards.give(
		match_state.result,
		match_state.place,
		entry["fighter"],
		entry["skin"],
		GameState.match_settings,
		_humans,
		true
	)


func _wait_for_the_end(delta: float) -> void:
	if _end_left <= 0.0:
		return
	_end_left = maxf(_end_left - delta, 0.0)
	if _end_left == 0.0:
		Screens.go_to(Screens.RESULT)
