extends GutTest
## `Ballistics`: where a segment first meets a rectangle or a circle (spec 13, D14).


func test_a_segment_through_a_rectangle_meets_its_near_side() -> void:
	var rect: Rect2 = Rect2(2.0, -1.0, 2.0, 2.0)
	assert_almost_eq(Ballistics.segment_rect(Vector2.ZERO, Vector2(10.0, 0.0), rect), 0.2, 0.0001)
	assert_almost_eq(Ballistics.segment_rect(Vector2(10.0, 0.0), Vector2.ZERO, rect), 0.6, 0.0001)


func test_a_segment_that_stops_short_or_passes_beside_misses() -> void:
	var rect: Rect2 = Rect2(2.0, -1.0, 2.0, 2.0)
	assert_eq(Ballistics.segment_rect(Vector2.ZERO, Vector2(1.5, 0.0), rect), Ballistics.NONE)
	assert_eq(Ballistics.segment_rect(Vector2(0.0, 2.0), Vector2(10.0, 2.0), rect), Ballistics.NONE)
	assert_eq(Ballistics.segment_rect(Vector2(3.0, 5.0), Vector2(3.0, 2.0), rect), Ballistics.NONE)


func test_a_slanted_segment_clips_a_corner_or_misses_it() -> void:
	var rect: Rect2 = Rect2(0.0, 0.0, 2.0, 2.0)
	assert_gt(Ballistics.segment_rect(Vector2(-1.0, 1.0), Vector2(1.0, 3.0), rect), Ballistics.NONE)
	assert_eq(Ballistics.segment_rect(Vector2(-1.0, 3.0), Vector2(3.0, 3.5), rect), Ballistics.NONE)
	assert_eq(Ballistics.segment_rect(Vector2(-2.0, 1.0), Vector2(1.0, 4.0), rect), Ballistics.NONE)


func test_a_segment_that_starts_inside_a_rectangle_touches_at_zero() -> void:
	var rect: Rect2 = Rect2(0.0, 0.0, 2.0, 2.0)
	assert_eq(Ballistics.segment_rect(Vector2(1.0, 1.0), Vector2(5.0, 1.0), rect), 0.0)


func test_a_segment_at_a_circle_meets_its_near_edge() -> void:
	var at: float = Ballistics.segment_circle(
		Vector2.ZERO, Vector2(10.0, 0.0), Vector2(5.0, 0.0), 1.0
	)
	assert_almost_eq(at, 0.4, 0.0001)
	var back: float = Ballistics.segment_circle(
		Vector2(10.0, 0.0), Vector2.ZERO, Vector2(5.0, 0.0), 1.0
	)
	assert_almost_eq(back, 0.4, 0.0001)


func test_a_segment_that_passes_or_stops_short_of_a_circle_misses() -> void:
	var center: Vector2 = Vector2(5.0, 0.0)
	assert_eq(
		Ballistics.segment_circle(Vector2(0.0, 2.0), Vector2(10.0, 2.0), center, 1.0),
		Ballistics.NONE
	)
	assert_eq(
		Ballistics.segment_circle(Vector2.ZERO, Vector2(3.0, 0.0), center, 1.0), Ballistics.NONE
	)
	assert_eq(
		Ballistics.segment_circle(Vector2.ZERO, Vector2(-3.0, 0.0), center, 1.0), Ballistics.NONE
	)


func test_a_grazing_segment_touches_a_circle_and_one_that_starts_inside_touches_at_zero() -> void:
	var center: Vector2 = Vector2(5.0, 0.0)
	assert_almost_eq(
		Ballistics.segment_circle(Vector2(0.0, 1.0), Vector2(10.0, 1.0), center, 1.0), 0.5, 0.0001
	)
	assert_eq(Ballistics.segment_circle(Vector2(5.5, 0.0), Vector2(9.0, 0.0), center, 1.0), 0.0)
	assert_eq(Ballistics.segment_circle(Vector2.ZERO, Vector2.ZERO, center, 1.0), Ballistics.NONE)
