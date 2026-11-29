class_name RoomHostDriver
extends Node
## The host's side of a room match (spec 14, D3, D8, D17): a child of the `MatchArena` of the
## host. It turns the friends' messages into commands (`RoomHost`), moves their fighters, fires
## their shots and Supers, lets a bot take a friend's place when the friend goes, and sends the
## state of the match to the friends as a snapshot (`RoomSnapshot`) every `SEND_EVERY` seconds
## and once more when the match is over. When the host leaves before the end, the last snapshot
## says the match is a draw and the room is left.

## Seconds between two snapshots (20 per second).
const SEND_EVERY: float = 0.05
# A frame time that adds up to a little under `SEND_EVERY` still sends.
const SEND_TOLERANCE: float = 0.001

var _arena: MatchArena
var _start: Dictionary
var _host: RoomHost
var _seq: int = 0
var _since_send: float = 0.0
var _final_sent: bool = false


func _init(arena: MatchArena, start: Dictionary) -> void:
	name = "RoomHostDriver"
	_arena = arena
	_start = start
	_host = RoomHost.new(start)


func _ready() -> void:
	RoomClient.message_received.connect(_on_message)
	RoomClient.ended.connect(_on_room_ended)


func _physics_process(delta: float) -> void:
	if _final_sent:
		return
	if _arena.match_state.phase == Match.Phase.OVER:
		_send_snapshot(false)
		_final_sent = true
		return
	_since_send += delta
	if _since_send + SEND_TOLERANCE >= SEND_EVERY:
		_since_send = 0.0
		_send_snapshot(false)


func _exit_tree() -> void:
	if RoomClient.message_received.is_connected(_on_message):
		RoomClient.message_received.disconnect(_on_message)
	if RoomClient.ended.is_connected(_on_room_ended):
		RoomClient.ended.disconnect(_on_room_ended)
	# A finished match leaves the room open (the lobby); leaving before the end is a draw.
	if not _final_sent and _arena.match_state != null:
		_send_snapshot(true)
		RoomClient.leave()


func _on_message(message: Dictionary) -> void:
	_apply(_host.receive(message, _now()))


# The connection is gone: every friend's fighter is taken over and the host plays on.
func _on_room_ended(_reason: String) -> void:
	var commands: Array[Dictionary] = []
	for index: int in range(1, RoomMatch.humans_of(_start)):
		var slot: Variant = _start["fighters"][index].get("slot")
		commands.append_array(_host.receive({"type": "left", "slot": slot}, _now()))
	_apply(commands)


func _apply(commands: Array[Dictionary]) -> void:
	for command: Dictionary in commands:
		var index: int = command["index"]
		var fighter: Fighter = _arena.fighters[index]
		match command["kind"]:
			"takeover":
				_arena.take_over(index)
			"move":
				_move(index, fighter, command)
			"fire":
				if _arena.player_can_act():
					_arena.fire_from(
						fighter, command["aim"], Attacks.cooldown(fighter.type_id, Combat.COOLDOWN)
					)
			"super":
				if _arena.player_can_act():
					_arena.use_super(fighter, command["aim"])


func _move(index: int, fighter: Fighter, command: Dictionary) -> void:
	if not _arena.player_can_act() or fighter.knocked_out:
		return
	if not _host.wants_position(index, fighter.is_dashing(), _now()):
		return
	fighter.position = Vector3(command["x"], fighter.position.y, command["z"])
	var yaw: float = command["facing"]
	fighter.rotation.y = yaw
	fighter.face(fighter.screen_direction(Vector2(-sin(yaw), -cos(yaw))))


# Sends the state of the match; `draw` makes it the last one of a host that leaves: a draw.
func _send_snapshot(draw: bool) -> void:
	var match_view: Dictionary = _arena.match_state.view_state()
	if draw:
		match_view["phase"] = int(Match.Phase.OVER)
		match_view["result"] = int(Match.Result.TIME_UP)
		match_view["place"] = 0
	var rows: Array[Dictionary] = []
	for fighter: Fighter in _arena.fighters:
		(
			rows
			. append(
				{
					"x": fighter.position.x,
					"z": fighter.position.z,
					"facing": fighter.rotation.y,
					"health": fighter.health,
					"out": fighter.knocked_out,
					"charge": fighter.meter.charge,
					"hyper_charge": fighter.meter.hyper_charge,
					"hyper_left": fighter.meter.hyper_left,
					"dash": fighter.is_dashing(),
				}
			)
		)
	_seq += 1
	var view: Dictionary = {
		"seq": _seq, "m": match_view, "fighters": rows, "shots": _arena.shots_view()
	}
	RoomClient.send(RoomSnapshot.encode(view))


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
