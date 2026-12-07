class_name Ballistics
extends RefCounted
## Where a straight line first meets a block or a body, on the ground plane (x, z) as `Combat`
## and `Movement`, without a scene (spec 13, D14). The bot-only simulation flies shots with it.
## A segment goes from `from` to `to`; the answer is how far along it the first contact is, from
## 0 (at `from`) to 1 (at `to`), or `NONE` when it does not touch.

## The answer when the segment touches nothing.
const NONE: float = -1.0


## The first contact of the segment with the rectangle (a segment that starts inside it touches at
## 0), or `NONE`.
static func segment_rect(from: Vector2, to: Vector2, rect: Rect2) -> float:
	var delta: Vector2 = to - from
	var entry: float = 0.0
	var leave: float = 1.0
	var low: Vector2 = rect.position
	var high: Vector2 = rect.end
	for axis: int in 2:
		if is_zero_approx(delta[axis]):
			if from[axis] < low[axis] or from[axis] > high[axis]:
				return NONE
			continue
		var near: float = (low[axis] - from[axis]) / delta[axis]
		var far: float = (high[axis] - from[axis]) / delta[axis]
		entry = maxf(entry, minf(near, far))
		leave = minf(leave, maxf(near, far))
		if entry > leave:
			return NONE
	return entry


## The first contact of the segment with the circle (a segment that starts inside it touches at
## 0), or `NONE`.
static func segment_circle(from: Vector2, to: Vector2, center: Vector2, radius: float) -> float:
	var delta: Vector2 = to - from
	var offset: Vector2 = from - center
	var c: float = offset.length_squared() - radius * radius
	if c <= 0.0:
		return 0.0
	var a: float = delta.length_squared()
	if is_zero_approx(a):
		return NONE
	var b: float = offset.dot(delta)
	var discriminant: float = b * b - a * c
	if discriminant < 0.0:
		return NONE
	var hit: float = (-b - sqrt(discriminant)) / a
	return hit if hit >= 0.0 and hit <= 1.0 else NONE
