class_name MatchArena
extends Arena
## A match (`match.tscn`, the arena of `Arena` in the chosen world, without dummies): the
## player's team (the player alone, or the host and its friends in a room, spec 14) and the bots
## at their start points (`ArenaLayout.team_starts`), each bot driven by a
## `BotBrain`, the flow of a
## `Match` (countdown, fight, knock-outs, timer, result) under `GameState.match_settings`.
## Nobody moves or fires before the fight or after it ends; then the player's fighter gets its
## trophies (saved at once), the result is stored in `GameState.last_result` and, after
## `END_WAIT_SECONDS`, the game goes on. The player's fighter and the bots play with the health and
## damage of their power level (the player's own, the bots' `bot_power`), and the credits of the
## result are added and saved with the trophies.

## How long the arena stays after the end, so the last knock-out is seen.
const END_WAIT_SECONDS: float = 1.5
const FIGHTER_SCENE: PackedScene = preload("res://scenes/fighter.tscn")

## The random numbers of this match (bot fighters, brains); tests seed it before `_ready`.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var match_state: Match
## Every fighter of the match; index 0 is the player, as in `Match`.
var fighters: Array[Fighter] = []

var _settings: MatchSettings
# The player's fighter and skin when the match starts; a hack turning off changes nothing here.
var _player_fighter: String = ""
var _player_skin: String = ""
var _level: Dictionary
# The bots' brains by fighter index (a friend has none until a bot takes its place).
var _brains: Dictionary[int, BotBrain] = {}
var _end_left: float = -1.0
# The `start` message of a room match this device hosts (empty without a room), and how many
# of the fighters are people (the host and its friends: indices 0 to `_humans - 1`).
var _room: Dictionary = {}
var _humans: int = 1

@onready var _bots: Node3D = $Bots
@onready var _countdown_label: Label = $Hud/MatchHud/CountdownLabel
@onready var _settings_label: Label = $Hud/MatchHud/SettingsLabel
@onready var _overtime_banner: Label = $Hud/MatchHud/OvertimeBanner
@onready var _timer_chip: IconChip = $Hud/MatchHud/TimerChip
@onready var _fighters_left_chip: IconChip = $Hud/MatchHud/FightersLeftChip


func _ready() -> void:
	_room = _room_start()
	_humans = RoomMatch.humans_of(_room) if not _room.is_empty() else 1
	super._ready()
	_player_fighter = GameState.selected_fighter
	_player_skin = GameState.selected_skins[GameState.selected_fighter]
	_settings = GameState.match_settings
	_level = MatchSettings.level(_settings.bot_level)
	_add_to_match(
		_fighter, Combat.COLOR_GREEN, Combat.COLOR_RED, GameState.power_of(_player_fighter)
	)
	for index: int in range(1, _humans):
		_add_friend(_room["fighters"][index])
	for entry: Dictionary in _bot_entries():
		_add_bot(entry)
	match_state = Match.new(_settings, fighters.size(), _humans)
	_update_hud()
	if not _room.is_empty():
		add_child(RoomHostDriver.new(self, _room))


## A bot takes the place of a friend's fighter (the friend left or lost the connection): the
## fighter keeps its place on the team, its health and its meter, and a `BotBrain` at the host's
## level plays it from now on (spec 14, D17).
func take_over(index: int) -> void:
	if index < 1 or index >= _humans or _brains.has(index):
		return
	var brain: BotBrain = BotBrain.new(rng)
	brain.bush_sight = _settings.bush_sight
	_brains[index] = brain


## The enemies' fighters: the bots (not the people).
func bots() -> Array[Fighter]:
	return fighters.slice(_humans)


func player_can_act() -> bool:
	return match_state != null and match_state.can_act()


## A quick tap aims at the nearest enemy still in the match.
func tap_targets() -> Array[Vector2]:
	var targets: Array[Vector2] = []
	for bot: Fighter in bots():
		if not bot.knocked_out:
			targets.append(Vector2(bot.position.x, bot.position.z))
	return targets


## One dictionary per shot in flight, for a friend's snapshot: `id`, `owner` (the shooter's index
## in `fighters`, -1 for none), the position on the ground (`x`, `z`), the direction (`dx`, `dz`),
## `speed`, `range`, `size` and the distance already flown (`travelled`).
func shots_view() -> Array[Dictionary]:
	var view: Array[Dictionary] = []
	for node: Node in _shots.get_children():
		var shot: Shot = node as Shot
		if shot == null or shot.is_queued_for_deletion():
			continue
		(
			view
			. append(
				{
					"id": shot.net_id,
					"owner": fighters.find(shot.shooter),
					"x": shot.global_position.x,
					"z": shot.global_position.z,
					"dx": shot.direction.x,
					"dz": shot.direction.z,
					"speed": shot.speed,
					"range": shot.max_range,
					"size": shot.size_scale,
					"travelled": shot.travelled,
				}
			)
		)
	return view


func _start_point() -> Vector2:
	return ArenaLayout.team_starts(_humans)[0]


func _physics_process(delta: float) -> void:
	match_state.advance(delta)
	if match_state.cover_gone():
		break_cover()
	super._physics_process(delta)
	_update_hud()
	var now: float = Time.get_ticks_msec() / 1000.0
	var acting: bool = match_state.can_act()
	for index: int in _brains:
		_drive_bot(index, now, acting)
	if acting:
		for fighter: Fighter in fighters:
			fighter.heal_step(now, delta, _settings.heal_delay, _settings.heal_per_second)
	if match_state.phase == Match.Phase.OVER:
		_store_result_when_over()
		_wait_for_the_end(delta)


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


## Adds a fighter with the health and damage of its power level and type (`Economy.stats`).
func _add_to_match(fighter: Fighter, bar_color: Color, number_color: Color, power: int) -> void:
	var stats: Dictionary = Economy.stats(power, fighter.type_id)
	fighter.max_health = float(stats["health"])
	fighter.damage = stats["damage"]
	fighter.health = fighter.max_health
	fighter.number_color = number_color
	fighter.team = Teams.team_of(fighters.size(), _humans)
	fighter.show_health_bar(bar_color)
	watch_knock_out(fighter)
	fighter.knocked_out_now.connect(_on_knocked_out.bind(fighters.size()))
	fighters.append(fighter)


## A friend's fighter from an entry of the start message: it is on the player's team with a green
## health bar. Its HYPERCHARGE hack (`hyper`) works on its fighter only (spec 14, D18).
func _add_friend(entry: Dictionary) -> void:
	var index: int = fighters.size()
	var friend: Fighter = FIGHTER_SCENE.instantiate()
	friend.name = "Friend%d" % index
	var start: Vector2 = _start_of(index)
	friend.position = Vector3(start.x, 0.0, start.y)
	friend.rotation.y = PI
	_bots.add_child(friend)
	friend.set_look(entry["fighter"], entry["skin"])
	friend.set_type(RoomProtocol.type_of(entry))
	_add_to_match(
		friend, Combat.COLOR_GREEN, Combat.COLOR_RED, RoomProtocol.whole(entry["power"], 1)
	)
	if entry.get("hyper") == true:
		friend.meter.gain = MatchSettings.HACK_CHARGE_GAIN
		friend.meter.always_hyper = true
	friend.show_super_bar()


## A bot's fighter from `{fighter, skin, power}`, driven by its own `BotBrain`.
func _add_bot(entry: Dictionary) -> void:
	var index: int = fighters.size()
	var bot: Fighter = FIGHTER_SCENE.instantiate()
	var start: Vector2 = _start_of(index)
	bot.name = "Bot%d" % (index - _humans + 1)
	bot.position = Vector3(start.x, 0.0, start.y)
	bot.rotation.y = PI
	_bots.add_child(bot)
	bot.set_look(entry["fighter"], entry["skin"])
	bot.set_type(FighterTypes.of_fighter(entry["fighter"]))
	bot.speed_per_second *= float(_level["speed"])
	_add_to_match(bot, Combat.COLOR_RED, Color.WHITE, entry["power"])
	# The player's hack never reaches a bot's meter; easy bots never get a Hypercharge.
	bot.meter.can_hyper = _level["hyper"]
	bot.show_super_bar()
	var brain: BotBrain = BotBrain.new(rng)
	brain.bush_sight = _settings.bush_sight
	_brains[index] = brain


func _start_of(index: int) -> Vector2:
	var starts: Array[Vector2] = ArenaLayout.team_starts(_humans)
	return starts[index % starts.size()]


## The start message when this device hosts a room match (and it is one a match can be made from);
## empty for a match alone.
func _room_start() -> Dictionary:
	if RoomClient.role != RoomClient.Role.HOST or not RoomMatch.is_valid(RoomClient.start_info):
		return {}
	return RoomClient.start_info


## The bots to add: the room's after its people, or a shuffle of the other fighters.
func _bot_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if not _room.is_empty():
		for index: int in range(_humans, _room["fighters"].size()):
			var entry: Dictionary = _room["fighters"][index]
			(
				entries
				. append(
					{
						"fighter": entry["fighter"],
						"skin": entry["skin"],
						"power": RoomProtocol.whole(entry["power"], _settings.bot_power),
					}
				)
			)
		return entries
	for fighter_id: String in _bot_fighter_ids():
		(
			entries
			. append(
				{
					"fighter": fighter_id,
					"skin": Fighters.DEFAULT_SKIN,
					"power": _settings.bot_power,
				}
			)
		)
	return entries


## The bots' fighters: a shuffle of all fighters but the player's, repeated when there are
## more bots than fighters.
func _bot_fighter_ids() -> Array[String]:
	var pool: Array[String] = Fighters.ids()
	pool.erase(_player_fighter)
	for i: int in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var kept: String = pool[i]
		pool[i] = pool[j]
		pool[j] = kept
	var ids: Array[String] = []
	for i: int in _settings.bot_count:
		ids.append(pool[i % pool.size()])
	return ids


func _drive_bot(index: int, now: float, acting: bool) -> void:
	var bot: Fighter = fighters[index]
	var at: Vector2 = Vector2(bot.position.x, bot.position.z)
	bot.model.set_see_through(ArenaLayout.in_bush(at))
	if not acting or bot.knocked_out:
		bot.input_direction = Vector2.ZERO
		return
	var choice: Dictionary = _brains[index].think(
		now,
		at,
		_opponents_of(index),
		_level,
		bot.attack_range(),
		float(FighterTypes.numbers(bot.type_id)["super_reach"])
	)
	bot.input_direction = choice["move"]
	var aim: Vector2 = choice["aim"]
	if choice["super"] and bot.meter.is_full() and use_super(bot, aim):
		return
	if aim != Combat.NO_SHOT:
		fire_from(
			bot, aim, Attacks.cooldown(bot.type_id, Combat.COOLDOWN) * float(_level["cooldown"])
		)


## The live fighters fighter `index` may attack (`Teams.opponents`): for a bot the people and,
## when bots fight each other, the other bots; for a person's fighter taken over, the bots.
func _opponents_of(index: int) -> Array[Dictionary]:
	var alive: Array[bool] = []
	for fighter: Fighter in fighters:
		alive.append(not fighter.knocked_out)
	var opponents: Array[Dictionary] = []
	for i: int in Teams.opponents(index, _humans, alive, _settings.bots_fight_each_other):
		var at: Vector2 = Vector2(fighters[i].position.x, fighters[i].position.z)
		opponents.append({"id": i, "at": at, "in_bush": ArenaLayout.in_bush(at)})
	return opponents


func _on_knocked_out(index: int) -> void:
	match_state.knock_out(index)
	_update_hud()
	_store_result_when_over()


## Once the match is over: stores the result and starts the wait before leaving.
func _store_result_when_over() -> void:
	if match_state.phase != Match.Phase.OVER or _end_left >= 0.0:
		return
	_end_left = END_WAIT_SECONDS
	Music.stop()
	for fighter: Fighter in fighters:
		fighter.invulnerable = true
	var fighter_id: String = _player_fighter
	MatchRewards.give(
		match_state.result,
		match_state.place,
		fighter_id,
		_player_skin,
		_settings,
		_humans,
		not _room.is_empty()
	)


func _wait_for_the_end(delta: float) -> void:
	if _end_left <= 0.0:
		return
	_end_left = maxf(_end_left - delta, 0.0)
	if _end_left == 0.0:
		Screens.go_to(Screens.RESULT)
