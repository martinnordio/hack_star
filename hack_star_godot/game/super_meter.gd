class_name SuperMeter
extends RefCounted
## The Super and Hypercharge rules of one fighter, without a scene. Each hit on an enemy fills
## the Super meter; a full meter can be spent on a Super; after `supers_per_hypercharge` Supers
## the next one is a Hypercharge, which boosts speed and damage for a few seconds. All the
## numbers come from the `MatchSettings` it is made with. The state is per match, never saved.

const BLUE: Color = Color(0.29, 0.66, 1.0)
const GOLD: Color = Color(1.0, 0.84, 0.2)
const MAGENTA: Color = Color(0.92, 0.28, 0.92)
const CYAN: Color = Color(0.25, 0.95, 1.0)
## Charges are rounded to 3 decimals; this much below 1 counts as full (1/3 + 1/3 + 1/3).
const FULL_TOLERANCE: float = 0.001

## The Super meter, 0 to 1.
var charge: float = 0.0
## The Hypercharge meter, 0 to 1: it fills with every Super.
var hyper_charge: float = 0.0
## Seconds of Hypercharge left; 0 when not hypercharged.
var hyper_left: float = 0.0
## False for a bot that never gets a Hypercharge (easy).
var can_hyper: bool = true
## True when every Super is a Hypercharge (the HYPERCHARGE hack).
var always_hyper: bool = false
## Times a hit charges (the HYPERCHARGE hack makes it 3).
var gain: float = 1.0

var _settings: MatchSettings


func _init(settings: MatchSettings = null) -> void:
	_settings = settings if settings != null else MatchSettings.new()


## The angles of a fan of `count` shots, `spread` radians apart, centred on 0.
static func fan_angles(count: int, spread: float) -> Array[float]:
	var angles: Array[float] = []
	for index: int in maxi(count, 0):
		angles.append((float(index) - float(count - 1) / 2.0) * spread)
	return angles


## The colour of the bar over a fighter: cyan while hypercharged, magenta when the next Super
## is a Hypercharge, gold when the Super is ready, blue while it charges.
static func bar_color(meter: SuperMeter) -> Color:
	if meter.is_hyper():
		return CYAN
	if meter.hyper_ready():
		return MAGENTA
	if meter.is_full():
		return GOLD
	return BLUE


## One hit on an enemy, whatever its damage, adds one share of the meter; a pellet of a fan passes
## its `share` of a hit (1 by default).
func register_hit(share: float = 1.0) -> void:
	charge = _filled(charge + gain * share / float(_settings.hits_to_super))


func is_full() -> bool:
	return charge >= 1.0 - FULL_TOLERANCE


## True when the next Super is a Hypercharge.
func hyper_ready() -> bool:
	if not can_hyper:
		return false
	return always_hyper or hyper_charge >= 1.0 - FULL_TOLERANCE


## Spends a full meter on a Super: `used` is false when it is not full, `hyper` when this
## Super is a Hypercharge.
func use() -> Dictionary:
	if not is_full():
		return {"used": false, "hyper": false}
	charge = 0.0
	var hyper: bool = hyper_ready()
	if hyper:
		hyper_charge = 0.0
		hyper_left = _settings.hypercharge_seconds
	elif can_hyper:
		hyper_charge = _filled(hyper_charge + 1.0 / float(_settings.supers_per_hypercharge))
	return {"used": true, "hyper": hyper}


## Counts the Hypercharge down.
func advance(delta: float) -> void:
	hyper_left = maxf(hyper_left - delta, 0.0)


func is_hyper() -> bool:
	return hyper_left > 0.0


## 1 plus the boost while hypercharged, else 1.
func speed_factor() -> float:
	return 1.0 + _settings.hypercharge_boost if is_hyper() else 1.0


func damage_factor() -> float:
	return 1.0 + _settings.hypercharge_boost if is_hyper() else 1.0


## Empties both meters and ends a Hypercharge (a knock-out).
func reset() -> void:
	charge = 0.0
	hyper_charge = 0.0
	hyper_left = 0.0


func _filled(value: float) -> float:
	var rounded: float = snappedf(value, 0.001)
	return 1.0 if rounded >= 1.0 - FULL_TOLERANCE else rounded
