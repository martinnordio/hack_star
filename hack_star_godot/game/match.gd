class_name Match
extends RefCounted
## The flow of one match without a scene: countdown, fight, knock-outs, timer and result.
## Fighter 0 is the player.

enum Phase { COUNTDOWN, FIGHT, OVER }
enum Result { NONE, VICTORY, DEFEAT, TIME_UP }

## How long "FIGHT!" stays on screen after the countdown.
const FIGHT_TEXT_SECONDS: float = 0.7
const RED_TIMER_SECONDS: float = 10.0
## How long the "OVERTIME!" banner stays on screen.
const OVERTIME_BANNER_SECONDS: float = 2.0
## The most `restore` takes for the elapsed time (a state from the network is not trusted).
const MAX_ELAPSED_SECONDS: float = 3600.0

var phase: Phase = Phase.COUNTDOWN
var result: Result = Result.NONE
## The player's place: the fighters still in when it is knocked out + 1; 1 when it never was
## (a victory, or time up).
var place: int = 0
## True from the end of the normal time while more than one fighter is still in.
var in_overtime: bool = false
## Fighter indices in the order they were knocked out.
var knock_out_order: Array[int] = []

## How many fighters are people: indices 0 to `humans - 1` are one team (spec 14, D10).
var humans: int = 1

var _settings: MatchSettings
var _alive: Array[bool] = []
var _elapsed: float = 0.0


func _init(settings: MatchSettings, fighter_count: int, people: int = 1) -> void:
	_settings = settings
	humans = clampi(people, 1, maxi(fighter_count, 1))
	for i: int in fighter_count:
		_alive.append(true)


func advance(delta: float) -> void:
	if phase == Phase.OVER:
		return
	_elapsed += delta
	if phase == Phase.COUNTDOWN and _elapsed >= _settings.countdown_seconds:
		phase = Phase.FIGHT
	if phase != Phase.FIGHT:
		return
	var fight: float = _fight_seconds()
	if (
		not in_overtime
		and fight >= _settings.match_seconds
		and _settings.overtime_seconds > 0.0
		and fighters_left() > 1
	):
		in_overtime = true
	if not in_overtime and fight >= _settings.match_seconds:
		_time_up()
	elif in_overtime and fight >= _total_seconds():
		_time_up()


func countdown_text() -> String:
	if phase == Phase.COUNTDOWN:
		return str(ceili(_settings.countdown_seconds - _elapsed))
	if phase == Phase.FIGHT and _fight_seconds() < FIGHT_TEXT_SECONDS:
		return Strings.t("match.fight")
	return ""


## Fighters move and shoot only while the fight is on.
func can_act() -> bool:
	return phase == Phase.FIGHT


## True once the walls and bushes are gone (from the start of overtime, if the setting says so).
func cover_gone() -> bool:
	return in_overtime and _settings.overtime_removes_cover


## "OVERTIME!" for the first seconds of overtime, otherwise "".
func overtime_banner_text() -> String:
	if phase == Phase.FIGHT and in_overtime:
		if _fight_seconds() - _settings.match_seconds < OVERTIME_BANNER_SECONDS:
			return Strings.t("match.overtime")
	return ""


## The seconds left of the fight; in overtime, of the overtime minute.
func seconds_left() -> float:
	if phase == Phase.COUNTDOWN:
		return _settings.match_seconds
	var total: float = _total_seconds() if in_overtime else _settings.match_seconds
	return maxf(total - _fight_seconds(), 0.0)


## Minutes and seconds, rounded up: "2:00", then "1:59".
func timer_text() -> String:
	var seconds: int = ceili(seconds_left())
	return "%d:%02d" % [floori(seconds / 60.0), seconds % 60]


func timer_red() -> bool:
	return phase == Phase.FIGHT and ceilf(seconds_left()) <= RED_TIMER_SECONDS


func is_alive(index: int) -> bool:
	return _alive[index]


func fighters_left() -> int:
	return _alive.count(true)


## Records a knock-out and ends the match when every person is out (a defeat) or no bot is left
## (a victory). With one person that is "the player is out" or "only the player is left".
func knock_out(index: int) -> void:
	if phase == Phase.OVER or not _alive[index]:
		return
	_alive[index] = false
	knock_out_order.append(index)
	var enemies: int = Teams.enemies_left(_alive, humans)
	if index < humans and not _people_left():
		_finish(Result.DEFEAT, enemies + 1)
	elif enemies == 0 and _people_left():
		_finish(Result.VICTORY, 1)


## The state a friend copies (`restore`): plain values, a fighter's flag as 0 or 1.
func view_state() -> Dictionary:
	var alive: Array[int] = []
	for flag: bool in _alive:
		alive.append(1 if flag else 0)
	return {
		"phase": int(phase),
		"elapsed": _elapsed,
		"overtime": in_overtime,
		"result": int(result),
		"place": place,
		"alive": alive,
	}


## Takes a state from `view_state`: each value is checked and clamped, and one that is missing
## or not valid is left as it is; a list of the wrong length is ignored.
func restore(state: Dictionary) -> void:
	var phase_value: int = _whole(state.get("phase"), -1)
	if phase_value >= 0 and phase_value <= int(Phase.OVER):
		phase = phase_value as Phase
	var result_value: int = _whole(state.get("result"), -1)
	if result_value >= 0 and result_value <= int(Result.TIME_UP):
		result = result_value as Result
	var elapsed_value: Variant = state.get("elapsed")
	if (elapsed_value is float or elapsed_value is int) and is_finite(float(elapsed_value)):
		_elapsed = clampf(float(elapsed_value), 0.0, MAX_ELAPSED_SECONDS)
	if state.get("overtime") is bool:
		in_overtime = state["overtime"]
	var place_value: int = _whole(state.get("place"), -1)
	if place_value >= 0:
		place = mini(place_value, _alive.size())
	var flags: Variant = state.get("alive")
	if flags is Array and (flags as Array).size() == _alive.size():
		for i: int in _alive.size():
			_alive[i] = _whole(flags[i], 1) != 0


## In English 1 -> "1st", 2 -> "2nd", 3 -> "3rd", 4 -> "4th", 11 -> "11th", 21 -> "21st"; the other
## languages write the number with their own mark (`match.ordinal.*`).
static func ordinal(n: int) -> String:
	var suffix: String = "th"
	if n % 100 < 11 or n % 100 > 13:
		match n % 10:
			1:
				suffix = "st"
			2:
				suffix = "nd"
			3:
				suffix = "rd"
	return Strings.t("match.ordinal." + suffix, {"n": n})


func _people_left() -> bool:
	for index: int in humans:
		if _alive[index]:
			return true
	return false


## `value` as a whole number when it is a finite number (JSON numbers arrive as floats).
func _whole(value: Variant, fallback: int) -> int:
	if (value is float or value is int) and is_finite(float(value)):
		return roundi(float(value))
	return fallback


func _fight_seconds() -> float:
	return _elapsed - _settings.countdown_seconds


func _total_seconds() -> float:
	return _settings.match_seconds + _settings.overtime_seconds


func _time_up() -> void:
	if _settings.time_up_result == MatchSettings.TIME_UP_DEFEAT:
		_finish(Result.DEFEAT, 1)
	else:
		_finish(Result.TIME_UP, 0)


func _finish(final_result: Result, final_place: int) -> void:
	phase = Phase.OVER
	result = final_result
	place = final_place
