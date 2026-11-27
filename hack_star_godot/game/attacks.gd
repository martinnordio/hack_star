class_name Attacks
extends RefCounted
## The shots of every fighter type, without a scene (spec 13, D7, D11). A shot is a plain
## dictionary: `direction` (unit Vector2 on the ground plane), `damage` (int), `range` and
## `speed` (metres, metres a second), `size` (factor on the look of the shot), `through_walls`,
## `pierce` (goes on after a hit), `blast` (radius in metres of the explosion where it ends, 0 for
## none) and `charge` (the share of a hit that fills the shooter's Super meter: 1 for one shot,
## `share` for a pellet, 0 for a Super shot). The scene only turns each dictionary into a `Shot`.
## A fighter without a type (Basic) gets the old plain shot.


## The shots of one normal attack towards `aim`: one shot, a fan of `count` (the damage split by
## `share`) or a lobbed shot that flies over walls and explodes where it ends.
static func normal(type_id: String, aim: Vector2, damage: int) -> Array[Dictionary]:
	var attack: Dictionary = FighterTypes.numbers(type_id)["attack"]
	var count: int = attack["count"]
	var hit_damage: int = roundi(float(damage) * float(attack["share"])) if count > 1 else damage
	var shots: Array[Dictionary] = []
	for angle: float in SuperMeter.fan_angles(count, attack["spread"]):
		shots.append(
			_shot(
				aim.rotated(angle),
				hit_damage,
				attack["range"],
				attack["shot_speed"],
				attack["size"],
				attack["lob"],
				false,
				attack["blast"],
				attack["share"] if count > 1 else 1.0
			)
		)
	return shots


## Seconds between two normal attacks of the type: `base` times its reload factor.
static func cooldown(type_id: String, base: float) -> float:
	return base * float(FighterTypes.numbers(type_id)["reload"])


## The shots of the type's Super towards `aim` (`damage` is the fighter's normal shot damage,
## `hyper` is true for a Hypercharge). The Speedy type's dash has no shots, see `dash`.
static func super_shots(
	type_id: String, hyper: bool, aim: Vector2, damage: int, settings: MatchSettings
) -> Array[Dictionary]:
	var kind: String = FighterTypes.numbers(type_id)["super"]
	var numbers: Dictionary = FighterTypes.SUPERS[kind]
	var shots: Array[Dictionary] = []
	match kind:
		"blast":
			var count: int = settings.hyper_super_shots if hyper else settings.super_shots
			var hit_damage: int = roundi(float(damage) * settings.super_damage)
			for angle: float in SuperMeter.fan_angles(count, settings.super_spread):
				shots.append(
					_shot(
						aim.rotated(angle),
						hit_damage,
						Combat.SHOT_RANGE * settings.super_range_factor,
						Combat.SHOT_SPEED,
						settings.super_shot_size,
						true,
						false,
						0.0,
						0.0
					)
				)
		"shockwave":
			var count: int = numbers["hyper_count"] if hyper else numbers["count"]
			var reach: float = numbers["hyper_range"] if hyper else numbers["range"]
			var hit_damage: int = roundi(float(damage) * float(numbers["damage"]))
			for index: int in count:
				var angle: float = TAU * float(index) / float(count)
				shots.append(
					_shot(
						aim.rotated(angle),
						hit_damage,
						reach,
						numbers["speed"],
						1.0,
						true,
						false,
						0.0,
						0.0
					)
				)
		"beam":
			shots.append(
				_shot(
					aim,
					roundi(float(damage) * float(numbers["damage"])),
					numbers["range"],
					numbers["speed"],
					numbers["hyper_size"] if hyper else numbers["size"],
					true,
					true,
					0.0,
					0.0
				)
			)
		"bomb":
			shots.append(
				_shot(
					aim,
					roundi(float(damage) * float(numbers["damage"])),
					numbers["range"],
					numbers["speed"],
					settings.super_shot_size,
					true,
					false,
					numbers["hyper_blast"] if hyper else numbers["blast"],
					0.0
				)
			)
	return shots


## The dash of the Speedy type's Super: `{seconds, speed, damage}` (damage to each fighter it
## touches, from the fighter's normal shot `damage`); empty for the other types.
static func dash(type_id: String, hyper: bool, damage: int) -> Dictionary:
	var kind: String = FighterTypes.numbers(type_id)["super"]
	if kind != "dash":
		return {}
	var numbers: Dictionary = FighterTypes.SUPERS[kind]
	return {
		"seconds": numbers["hyper_seconds"] if hyper else numbers["seconds"],
		"speed": numbers["speed"],
		"damage": roundi(float(damage) * float(numbers["damage"])),
	}


static func _shot(
	direction: Vector2,
	damage: int,
	shot_range: float,
	speed: float,
	size: float,
	through_walls: bool,
	pierce: bool,
	blast: float,
	charge: float
) -> Dictionary:
	return {
		"direction": direction,
		"damage": damage,
		"range": shot_range,
		"speed": speed,
		"size": size,
		"through_walls": through_walls,
		"pierce": pierce,
		"blast": blast,
		"charge": charge,
	}
