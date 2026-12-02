class_name BotMatchSim
extends RefCounted
## A whole bot-only match without a scene (spec 13, D14), to check that the fighter types are fair.
## It plays the rules of the game: `BotBrain` drives every fighter, the shots, Supers, dash and
## blast come from `Attacks` and `FighterTypes`, the health and damage from `Economy.stats`, the
## meter from `SuperMeter`, healing from `Combat.heal`, the cover and the start points from
## `ArenaLayout`, the numbers of the match from `MatchSettings` (overtime takes the cover out
## like the game). Only movement, the flight of a shot (`Ballistics`) and the contact of a dash
## exist twice, in a fixed step of 1/20 s. Fighters are circles of `BODY_RADIUS` metres; there is
## no countdown and no player: the winner is the last fighter standing. Deterministic for a seed.
## `tournament` plays many matches; `setup`, `step`, `fire` and `use_super` let a test play one
## move at a time.

## Seconds of one step.
const STEP_SECONDS: float = 0.05
## The radius of a fighter, as the collision capsule of `fighter.tscn`.
const BODY_RADIUS: float = 0.4
## The walking speed in m/s of a fighter without a type, as `Fighter.WALK_SPEED`.
const WALK_SPEED: float = 5.0
## A movement is cut in pieces of at most this length (metres), so a dash never skips a rock.
const MOVE_PIECE: float = 0.25
const TIME_TOLERANCE: float = 0.0001
const NO_WINNER: int = -1

## Every fighter of the match, in the order of `type_ids`.
var bodies: Array[Body] = []
## The shots in flight: `by` (index of the shooter), `pos`, `direction`, `speed`, `range`,
## `travelled`, `damage`, `through_walls`, `pierce`, `blast`, `charge` and `hit` (the indices
## it pierced).
var shots: Array[Dictionary] = []
## Seconds of fight so far.
var now: float = 0.0
## False: the bots do not think, so a test can place a shot or a Super by hand.
var bots_think: bool = true
## True once the match is over; `winner()` says who won.
var over: bool = false
## True once the time is up in the normal time and the cover is gone.
var in_overtime: bool = false
## The second in which a fighter first came within another's sight; -1 until it happens.
var first_contact: float = -1.0

var _settings: MatchSettings
var _level: Dictionary
var _world: String = Worlds.CANYON
var _size: String = WorldSizes.SMALL
var _frames: int = 0
var _winner: int = NO_WINNER


## Plays `matches` matches of one fighter of each of `type_ids` (the five types by default), the
## starts rotated by one fighter each match and every match with its own seed drawn from
## `seed_value`, in the canyon. Returns
## `{wins: {type id: matches won}, matches, decided, draws, average_seconds}`.
static func tournament(
	matches: int,
	seed_value: int,
	type_ids: Array[String] = FighterTypes.IDS,
	settings: MatchSettings = null
) -> Dictionary:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var wins: Dictionary = {}
	for type_id: String in type_ids:
		wins[type_id] = 0
	var decided: int = 0
	var total_seconds: float = 0.0
	ArenaLayout.use(Worlds.CANYON)
	for index: int in matches:
		var played: Dictionary = run_match(
			type_ids, rng.randi(), settings, starts_for(type_ids.size(), index)
		)
		total_seconds += float(played["seconds"])
		if played["winner"] != NO_WINNER:
			decided += 1
			wins[type_ids[played["winner"]]] += 1
	return {
		"wins": wins,
		"matches": matches,
		"decided": decided,
		"draws": matches - decided,
		"average_seconds": total_seconds / float(maxi(matches, 1)),
	}


## One whole match; `{winner, seconds, health, first_contact}`: the index in `type_ids` of the
## last fighter standing (-1 when the time is up), the seconds it took, every fighter's health at
## the end and the second a fighter first saw another (-1 never). `settings` null gives the
## default numbers with Hard bots; `positions` are the start points (`starts_for` by default).
## `world` and `size` choose the layout (the active one when `world` is empty). The active
## layout is as it was before when it returns.
static func run_match(
	type_ids: Array[String],
	match_seed: int,
	settings: MatchSettings = null,
	positions: Array[Vector2] = [],
	world: String = "",
	size: String = WorldSizes.SMALL
) -> Dictionary:
	var before_world: String = ArenaLayout.world()
	var before_size: String = ArenaLayout.size_id()
	if not world.is_empty():
		ArenaLayout.use(world, size)
	var sim: BotMatchSim = BotMatchSim.new()
	sim.setup(type_ids, match_seed, settings, positions)
	while not sim.step():
		pass
	sim.finish()
	if not world.is_empty():
		ArenaLayout.use(before_world, before_size)
	return sim.result()


## `matches` seeded matches of `type_ids` in one layout, the starts rotated each match: `{matches,
## decided, decided_in_time, average_contact, latest_contact, average_seconds}`: how many had a
## winner at all (overtime included), how many had one within `settings.match_seconds`, the
## average and the latest second of the first sighting (the match length when nobody ever saw
## another).
static func measure(
	type_ids: Array[String],
	matches: int,
	seed_value: int,
	settings: MatchSettings,
	world: String,
	size: String
) -> Dictionary:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var decided: int = 0
	var decided_in_time: int = 0
	var contact_total: float = 0.0
	var latest_contact: float = 0.0
	var seconds_total: float = 0.0
	var before_world: String = ArenaLayout.world()
	var before_size: String = ArenaLayout.size_id()
	ArenaLayout.use(world, size)
	for index: int in matches:
		var played: Dictionary = run_match(
			type_ids, rng.randi(), settings, starts_for(type_ids.size(), index)
		)
		var seconds: float = played["seconds"]
		var contact: float = played["first_contact"]
		contact_total += contact if contact >= 0.0 else seconds
		latest_contact = maxf(latest_contact, contact if contact >= 0.0 else seconds)
		seconds_total += seconds
		if played["winner"] != NO_WINNER:
			decided += 1
			if seconds <= settings.match_seconds + TIME_TOLERANCE:
				decided_in_time += 1
	ArenaLayout.use(before_world, before_size)
	return {
		"matches": matches,
		"decided": decided,
		"decided_in_time": decided_in_time,
		"average_contact": contact_total / float(maxi(matches, 1)),
		"latest_contact": latest_contact,
		"average_seconds": seconds_total / float(maxi(matches, 1)),
	}


## The start points of `count` fighters: the first `count` of `ArenaLayout.starts()`, each moved
## `rotation` places on.
static func starts_for(count: int, rotation: int = 0) -> Array[Vector2]:
	var starts: Array[Vector2] = []
	for index: int in count:
		starts.append(ArenaLayout.starts()[(index + rotation) % count])
	return starts


## Gets a match ready: one fighter per type id at its start point, with the health and damage of
## `settings.bot_power` and a brain seeded from `match_seed`.
func setup(
	type_ids: Array[String],
	match_seed: int,
	settings: MatchSettings = null,
	positions: Array[Vector2] = []
) -> void:
	_settings = settings if settings != null else _default_settings()
	_level = MatchSettings.level(_settings.bot_level)
	_world = ArenaLayout.world()
	_size = ArenaLayout.size_id()
	var starts: Array[Vector2] = (
		positions if not positions.is_empty() else starts_for(type_ids.size())
	)
	bodies.clear()
	shots.clear()
	now = 0.0
	over = false
	in_overtime = false
	first_contact = -1.0
	_frames = 0
	_winner = NO_WINNER
	for index: int in type_ids.size():
		bodies.append(_make_body(type_ids[index], starts[index], match_seed * 31 + index))


## One step of 1/20 s: the bots think and attack, the fighters heal and move, the shots fly. True
## when the match is over (one fighter left, or the time is up).
func step() -> bool:
	if over:
		return true
	_check_time()
	if over:
		return true
	_frames += 1
	now = float(_frames) * STEP_SECONDS
	if bots_think:
		for index: int in bodies.size():
			if bodies[index].alive:
				_drive(index)
	for index: int in bodies.size():
		_advance_body(index)
	_separate_bodies()
	_note_contact()
	advance_shots()
	_check_alive()
	return over


## Moves every shot one step.
func advance_shots() -> void:
	var flying: Array[Dictionary] = []
	for shot: Dictionary in shots:
		if not _fly(shot):
			flying.append(shot)
	shots = flying


## Fires the normal attack of fighter `index` towards `aim`, if its cool-down is over. Returns
## whether it fired.
func fire(index: int, aim: Vector2) -> bool:
	var body: Body = bodies[index]
	if (
		not body.alive
		or body.dash_left > 0.0
		or aim.is_zero_approx()
		or not Combat.can_fire(now, body.last_fire, body.cooldown)
	):
		return false
	body.last_fire = now
	body.last_action = now
	for attack: Dictionary in Attacks.normal(body.type_id, aim, body.shot_damage()):
		_launch(index, attack)
	return true


## Spends the full meter of fighter `index` on its type's Super towards `aim`. Returns whether it
## did.
func use_super(index: int, aim: Vector2) -> bool:
	var body: Body = bodies[index]
	if not body.alive or body.dash_left > 0.0 or aim.is_zero_approx():
		return false
	var used: Dictionary = body.meter.use()
	if not used["used"]:
		return false
	body.last_action = now
	if FighterTypes.numbers(body.type_id)["super"] == "dash":
		var dash: Dictionary = Attacks.dash(body.type_id, used["hyper"], body.shot_damage())
		body.dash_left = dash["seconds"]
		body.dash_direction = aim.normalized()
		body.dash_speed = dash["speed"]
		body.dash_damage = dash["damage"]
		body.dash_touched.clear()
		return true
	for attack: Dictionary in Attacks.super_shots(
		body.type_id, used["hyper"], aim, body.shot_damage(), _settings
	):
		_launch(index, attack)
	return true


## How many fighters are still standing.
func alive_count() -> int:
	var count: int = 0
	for body: Body in bodies:
		if body.alive:
			count += 1
	return count


## The index of the last fighter standing; -1 while there are several or when the time is up.
func winner() -> int:
	return _winner


## `{winner, seconds, health, first_contact}` of the match so far (see `run_match`).
func result() -> Dictionary:
	var health: Array[float] = []
	for body: Body in bodies:
		health.append(body.health)
	return {"winner": _winner, "seconds": now, "health": health, "first_contact": first_contact}


## Puts the active world's full layout back (overtime took the cover out).
func finish() -> void:
	ArenaLayout.use(_world, _size)


## Notes the second in which a fighter first stands within another's sight.
func _note_contact() -> void:
	if first_contact >= 0.0:
		return
	for seeing: int in bodies.size():
		for seen: int in bodies.size():
			if seeing == seen or not bodies[seeing].alive or not bodies[seen].alive:
				continue
			var at: Vector2 = bodies[seen].position
			if BotBrain.can_see(
				bodies[seeing].position,
				at,
				ArenaLayout.in_bush(at),
				float(_level["sight"]),
				_settings.bush_sight
			):
				first_contact = now
				return


func _default_settings() -> MatchSettings:
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = "hard"
	return settings


func _make_body(type_id: String, start: Vector2, brain_seed: int) -> Body:
	var numbers: Dictionary = FighterTypes.numbers(type_id)
	var stats: Dictionary = Economy.stats(_settings.bot_power, type_id)
	var body: Body = Body.new()
	body.type_id = type_id
	body.position = start
	body.max_health = float(stats["health"])
	body.health = body.max_health
	body.damage = stats["damage"]
	body.walk_speed = WALK_SPEED * float(numbers["speed"]) * float(_level["speed"])
	body.attack_range = numbers["attack"]["range"]
	body.super_reach = numbers["super_reach"]
	body.cooldown = Attacks.cooldown(type_id, Combat.COOLDOWN) * float(_level["cooldown"])
	body.meter = SuperMeter.new(_settings)
	body.meter.can_hyper = _level["hyper"]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = brain_seed
	body.brain = BotBrain.new(rng)
	body.brain.bush_sight = _settings.bush_sight
	return body


## The time rules of `Match`: the normal time ends in overtime (the cover goes) when more than one
## fighter is in and there is an overtime, else the match is a time's up; overtime ends the same.
func _check_time() -> void:
	if now < _settings.match_seconds - TIME_TOLERANCE:
		return
	if not in_overtime and _settings.overtime_seconds > 0.0 and alive_count() > 1:
		in_overtime = true
		if _settings.overtime_removes_cover:
			ArenaLayout.remove_cover()
	if not in_overtime:
		over = true
	elif now >= _settings.match_seconds + _settings.overtime_seconds - TIME_TOLERANCE:
		over = true


func _check_alive() -> void:
	if over or alive_count() > 1:
		return
	over = true
	for index: int in bodies.size():
		if bodies[index].alive:
			_winner = index


## What `MatchArena._drive_bot` does for a bot.
func _drive(index: int) -> void:
	var body: Body = bodies[index]
	var choice: Dictionary = body.brain.think(
		now, body.position, _opponents_of(index), _level, body.attack_range, body.super_reach
	)
	body.input_direction = choice["move"]
	var aim: Vector2 = choice["aim"]
	if choice["super"] and body.meter.is_full() and use_super(index, aim):
		return
	if aim != Combat.NO_SHOT:
		fire(index, aim)


func _opponents_of(index: int) -> Array[Dictionary]:
	var opponents: Array[Dictionary] = []
	for other: int in bodies.size():
		if other == index or not bodies[other].alive:
			continue
		var at: Vector2 = bodies[other].position
		opponents.append({"id": other, "at": at, "in_bush": ArenaLayout.in_bush(at)})
	return opponents


## Heals, then walks (or dashes) fighter `index`.
func _advance_body(index: int) -> void:
	var body: Body = bodies[index]
	if not body.alive:
		return
	body.meter.advance(STEP_SECONDS)
	if body.health < body.max_health:
		body.health = Combat.heal(
			body.health,
			body.max_health,
			now - body.last_action,
			STEP_SECONDS,
			_settings.heal_delay,
			_settings.heal_per_second
		)
	if body.dash_left > 0.0:
		_dash_step(index)
		return
	var speed: float = body.walk_speed * body.meter.speed_factor()
	_move(body, Movement.clamp_direction(body.input_direction) * speed * STEP_SECONDS)


func _dash_step(index: int) -> void:
	var body: Body = bodies[index]
	var seconds: float = minf(STEP_SECONDS, body.dash_left)
	_move(body, body.dash_direction * body.dash_speed * seconds)
	for other: int in bodies.size():
		if other == index or not bodies[other].alive or other in body.dash_touched:
			continue
		if Combat.dash_contact(body.position.distance_to(bodies[other].position)):
			body.dash_touched.append(other)
			_hit(other, body.dash_damage)
	body.dash_left -= seconds
	if body.dash_left <= TIME_TOLERANCE:
		body.dash_left = 0.0
		body.dash_touched.clear()


## Moves a body by `offset` in short pieces and pushes it out of walls and rocks.
func _move(body: Body, offset: Vector2) -> void:
	var pieces: int = maxi(ceili(offset.length() / MOVE_PIECE), 1)
	for piece: int in pieces:
		body.position = _out_of_walls(body.position + offset / float(pieces))


func _out_of_walls(point: Vector2) -> Vector2:
	for pass_index: int in 2:
		for wall: Rect2 in ArenaLayout.walls():
			point = _out_of_wall(point, wall)
	return point


func _out_of_wall(point: Vector2, wall: Rect2) -> Vector2:
	var closest: Vector2 = Vector2(
		clampf(point.x, wall.position.x, wall.end.x), clampf(point.y, wall.position.y, wall.end.y)
	)
	var gap: Vector2 = point - closest
	var distance: float = gap.length()
	if distance >= BODY_RADIUS:
		return point
	if distance > 0.0:
		return closest + gap / distance * BODY_RADIUS
	# The centre is inside the block: leave by the nearest side.
	var exits: Array[Vector2] = [
		Vector2(wall.position.x - BODY_RADIUS, point.y),
		Vector2(wall.end.x + BODY_RADIUS, point.y),
		Vector2(point.x, wall.position.y - BODY_RADIUS),
		Vector2(point.x, wall.end.y + BODY_RADIUS),
	]
	var best: Vector2 = exits[0]
	for candidate: Vector2 in exits:
		if candidate.distance_to(point) < best.distance_to(point):
			best = candidate
	return best


## Two walking fighters do not stand inside each other (a dashing one rushes through).
func _separate_bodies() -> void:
	for first: int in bodies.size():
		for second: int in range(first + 1, bodies.size()):
			var a: Body = bodies[first]
			var b: Body = bodies[second]
			if not a.alive or not b.alive or a.dash_left > 0.0 or b.dash_left > 0.0:
				continue
			var gap: Vector2 = b.position - a.position
			var distance: float = gap.length()
			if distance >= 2.0 * BODY_RADIUS or distance <= 0.0:
				continue
			var push: Vector2 = gap / distance * (BODY_RADIUS - distance / 2.0)
			a.position = _out_of_walls(a.position - push)
			b.position = _out_of_walls(b.position + push)


func _launch(index: int, attack: Dictionary) -> void:
	(
		shots
		. append(
			{
				"by": index,
				"pos": bodies[index].position,
				"direction": attack["direction"],
				"speed": attack["speed"],
				"range": attack["range"],
				"travelled": 0.0,
				"damage": attack["damage"],
				"through_walls": attack["through_walls"],
				"pierce": attack["pierce"],
				"blast": attack["blast"],
				"charge": attack["charge"],
				"hit": [],
			}
		)
	)


## Flies a shot one step as `Shot._physics_process` does. True when it has ended.
func _fly(shot: Dictionary) -> bool:
	var step_length: float = minf(
		float(shot["speed"]) * STEP_SECONDS, float(shot["range"]) - float(shot["travelled"])
	)
	var from: Vector2 = shot["pos"]
	var to: Vector2 = from + (shot["direction"] as Vector2) * step_length
	while true:
		var contact: Dictionary = _first_contact(shot, from, to)
		if contact.is_empty():
			break
		var at: Vector2 = from + (to - from) * float(contact["at"])
		var body: int = contact["body"]
		if body < 0:
			_blast(shot, at, body)
			return true
		_hit(body, shot["damage"])
		var shooter: Body = bodies[shot["by"]]
		if shooter.alive and float(shot["charge"]) > 0.0:
			shooter.meter.register_hit(shot["charge"])
		if not shot["pierce"]:
			_blast(shot, at, body)
			return true
		(shot["hit"] as Array).append(body)
		from = at
	shot["pos"] = to
	shot["travelled"] = float(shot["travelled"]) + step_length
	if float(shot["travelled"]) >= float(shot["range"]) - 0.001:
		_blast(shot, to, -1)
		return true
	return false


## The nearest thing the segment meets: `{at, body}` (`body` is -1 for a wall or rock), or empty.
func _first_contact(shot: Dictionary, from: Vector2, to: Vector2) -> Dictionary:
	var best: float = INF
	var body: int = -1
	if not shot["through_walls"]:
		for wall: Rect2 in ArenaLayout.walls():
			var at: float = Ballistics.segment_rect(from, to, wall)
			if at != Ballistics.NONE and at < best:
				best = at
	for index: int in bodies.size():
		if index == shot["by"] or not bodies[index].alive or index in shot["hit"]:
			continue
		var at: float = Ballistics.segment_circle(from, to, bodies[index].position, BODY_RADIUS)
		if at != Ballistics.NONE and at < best:
			best = at
			body = index
	return {} if best == INF else {"at": best, "body": body}


## Where a shot ends it hurts every other fighter within its blast, but the shooter and the one it
## hit directly.
func _blast(shot: Dictionary, at: Vector2, direct_hit: int) -> void:
	if float(shot["blast"]) <= 0.0:
		return
	var who: Array[int] = []
	var points: Array[Vector2] = []
	for index: int in bodies.size():
		if index == shot["by"] or index == direct_hit or not bodies[index].alive:
			continue
		who.append(index)
		points.append(bodies[index].position)
	for inside: int in Combat.in_blast(at, shot["blast"], points):
		_hit(who[inside], shot["damage"])


## `Fighter.hit`: takes health off, and at 0 the fighter is out.
func _hit(index: int, amount: int) -> void:
	var body: Body = bodies[index]
	if not body.alive:
		return
	body.health = maxf(body.health - float(amount), 0.0)
	body.last_action = now
	if body.health <= 0.0:
		body.alive = false
		body.dash_left = 0.0
		body.meter.reset()


## One fighter of the simulation.
class Body:
	extends RefCounted
	var type_id: String = ""
	var position: Vector2 = Vector2.ZERO
	var alive: bool = true
	var health: float = 0.0
	var max_health: float = 0.0
	var damage: int = 0
	var walk_speed: float = BotMatchSim.WALK_SPEED
	var attack_range: float = Combat.SHOT_RANGE
	var super_reach: float = Combat.SHOT_RANGE
	var cooldown: float = Combat.COOLDOWN
	var input_direction: Vector2 = Vector2.ZERO
	var last_fire: float = -INF
	var last_action: float = 0.0
	var dash_left: float = 0.0
	var dash_direction: Vector2 = Vector2.ZERO
	var dash_speed: float = 0.0
	var dash_damage: int = 0
	var dash_touched: Array[int] = []
	var meter: SuperMeter
	var brain: BotBrain

	func shot_damage() -> int:
		return roundi(damage * meter.damage_factor())
