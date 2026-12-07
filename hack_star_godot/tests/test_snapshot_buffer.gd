extends GutTest
## Smooth motion from snapshots 50 ms apart (spec 14, D9).

const SPEED: float = 5.0
const FRAME: float = 1.0 / 60.0

var _buffer: SnapshotBuffer


func before_each() -> void:
	_buffer = SnapshotBuffer.new()


func _snapshot(
	seq: int, x: float, facing: float = 0.0, shots: Array[Dictionary] = []
) -> Dictionary:
	return {
		"seq": seq,
		"m": {"phase": 1, "elapsed": float(seq), "overtime": false, "result": 0, "place": 0},
		"fighters":
		[
			{
				"x": x,
				"z": 0.0,
				"facing": facing,
				"health": 3000 - seq,
				"out": false,
				"charge": 0.1 * seq,
				"hyper_charge": 0.0,
				"hyper_left": 0.0,
				"dash": false,
			},
		],
		"shots": shots,
	}


func _shot(id: int, x: float, travelled: float = 2.0) -> Dictionary:
	return {
		"id": id,
		"owner": 0,
		"x": x,
		"z": 1.0,
		"dx": 1.0,
		"dz": 0.0,
		"speed": 10.0,
		"range": 8.0,
		"size": 1.0,
		"travelled": travelled,
	}


func test_nothing_is_drawn_before_the_first_snapshot() -> void:
	assert_true(_buffer.is_empty())
	assert_true(_buffer.sample(1.0).is_empty())
	assert_true(_buffer.latest().is_empty())


func test_a_walk_at_20_snapshots_a_second_is_smooth_at_60_frames_a_second() -> void:
	var last_x: float = NAN
	var checked: int = 0
	for frame: int in 180:
		var now: float = frame * FRAME
		# a snapshot every third frame (50 ms) carrying the position at that moment
		if frame % 3 == 0:
			_buffer.push(_snapshot(frame / 3, SPEED * now), now)
		var x: float = _buffer.sample(now)["fighters"][0]["x"]
		if now >= 0.2:
			var step: float = x - last_x
			assert_gt(step, 0.0, "stopped in the middle of a walk at frame %d" % frame)
			assert_lt(step, 1.3 * SPEED * FRAME, "jumped at frame %d" % frame)
			checked += 1
		last_x = x
	assert_gt(checked, 100)


func test_the_fighter_is_drawn_in_the_past() -> void:
	_buffer.push(_snapshot(1, 0.0), 0.0)
	_buffer.push(_snapshot(2, 1.0), 0.05)
	_buffer.push(_snapshot(3, 2.0), 0.10)
	var x: float = _buffer.sample(0.125)["fighters"][0]["x"]
	assert_almost_eq(x, 0.5, 0.001)


func test_a_turn_from_3_to_minus_3_goes_the_short_way() -> void:
	_buffer.push(_snapshot(1, 0.0, 3.0), 0.0)
	_buffer.push(_snapshot(2, 0.0, -3.0), 0.05)
	var facing: float = _buffer.sample(0.125)["fighters"][0]["facing"]
	assert_gt(absf(facing), 3.0, "half way is near 3.14, not near 0")


func test_a_late_snapshot_makes_the_fighter_coast_for_a_short_time_and_then_stand() -> void:
	_buffer.push(_snapshot(1, 0.0), 0.0)
	_buffer.push(_snapshot(2, 1.0), 0.05)
	var now: float = 0.05 + SnapshotBuffer.DELAY_SECONDS
	assert_almost_eq(float(_buffer.sample(now)["fighters"][0]["x"]), 1.0, 0.001)
	var coasting: float = _buffer.sample(now + 0.1)["fighters"][0]["x"]
	assert_almost_eq(coasting, 1.0 + 20.0 * 0.1, 0.001)
	var most: float = 1.0 + 20.0 * SnapshotBuffer.MAX_EXTRAPOLATE_SECONDS
	assert_almost_eq(float(_buffer.sample(now + 0.25)["fighters"][0]["x"]), most, 0.001)
	assert_almost_eq(float(_buffer.sample(now + 1.0)["fighters"][0]["x"]), most, 0.001)
	assert_almost_eq(float(_buffer.sample(now + 5.0)["fighters"][0]["x"]), most, 0.001)


func test_one_snapshot_is_held_where_it_is() -> void:
	_buffer.push(_snapshot(1, 3.0), 0.0)
	assert_almost_eq(float(_buffer.sample(0.05)["fighters"][0]["x"]), 3.0, 0.001)
	assert_almost_eq(float(_buffer.sample(2.0)["fighters"][0]["x"]), 3.0, 0.001)


func test_an_old_or_repeated_seq_is_ignored() -> void:
	_buffer.push(_snapshot(5, 5.0), 0.0)
	_buffer.push(_snapshot(4, 99.0), 0.05)
	_buffer.push(_snapshot(5, 99.0), 0.06)
	assert_eq(_buffer.latest()["seq"], 5)
	assert_almost_eq(float(_buffer.sample(1.0)["fighters"][0]["x"]), 5.0, 0.001)


func test_only_the_newest_eight_snapshots_are_kept() -> void:
	for seq: int in 20:
		_buffer.push(_snapshot(seq, float(seq)), seq * 0.05)
	assert_eq(_buffer.latest()["seq"], 19)
	# a time older than all that is kept holds the oldest kept snapshot (seq 12)
	assert_almost_eq(float(_buffer.sample(0.0)["fighters"][0]["x"]), 12.0, 0.001)


func test_health_meters_and_the_match_are_the_newest_snapshots() -> void:
	_buffer.push(_snapshot(1, 0.0), 0.0)
	_buffer.push(_snapshot(2, 1.0), 0.05)
	_buffer.push(_snapshot(3, 2.0), 0.10)
	var drawn: Dictionary = _buffer.sample(0.125)
	assert_eq(drawn["fighters"][0]["health"], 3000 - 3)
	assert_almost_eq(float(drawn["fighters"][0]["charge"]), 0.3, 0.0001)
	assert_eq(drawn["m"]["elapsed"], 3.0)
	assert_eq(drawn["seq"], 3)


func test_a_shot_is_moved_along_its_direction_between_snapshots() -> void:
	_buffer.push(_snapshot(1, 0.0, 0.0, [_shot(7, 4.0)]), 1.0)
	var at_arrival: Dictionary = _buffer.sample(1.0 + SnapshotBuffer.DELAY_SECONDS)
	assert_almost_eq(float(at_arrival["shots"][0]["x"]), 4.0, 0.001)
	var later: Dictionary = _buffer.sample(1.0 + SnapshotBuffer.DELAY_SECONDS + 0.05)
	assert_almost_eq(float(later["shots"][0]["x"]), 4.5, 0.001)
	assert_almost_eq(float(later["shots"][0]["z"]), 1.0, 0.001)
	assert_eq(later["shots"][0]["id"], 7)


func test_a_new_shot_does_not_start_behind_its_muzzle_and_a_far_one_stops_at_its_range() -> void:
	_buffer.push(_snapshot(1, 0.0, 0.0, [_shot(7, 4.0, 0.5)]), 1.0)
	var early: Dictionary = _buffer.sample(1.0)
	assert_almost_eq(float(early["shots"][0]["x"]), 4.0 - 0.5, 0.001)
	_buffer.push(_snapshot(2, 0.0, 0.0, [_shot(7, 11.0, 7.5)]), 1.05)
	var late: Dictionary = _buffer.sample(1.05 + 5.0)
	assert_almost_eq(float(late["shots"][0]["x"]), 11.0 + 0.5, 0.001)


func test_a_shot_that_is_not_in_the_newest_snapshot_is_gone() -> void:
	_buffer.push(_snapshot(1, 0.0, 0.0, [_shot(7, 4.0), _shot(8, 6.0)]), 0.0)
	_buffer.push(_snapshot(2, 0.0, 0.0, [_shot(8, 7.0)]), 0.05)
	var drawn: Dictionary = _buffer.sample(0.15)
	assert_eq(drawn["shots"].size(), 1)
	assert_eq(drawn["shots"][0]["id"], 8)
