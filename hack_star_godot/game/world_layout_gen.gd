class_name WorldLayoutGen
extends RefCounted
## Makes the layout of a world in a size from a recipe (spec 18, D4, D5): a pure, seeded
## generator, so every device (and every friend in a room) gets the same layout from just the
## recipe and the size id. A recipe is `{seed: int, pattern: String, rocks: int, bushes: int,
## rock_size: Vector2, decoration: Array}`: `rocks` and `bushes` are the counts in Small (a bigger
## size has `WorldSizes.COVER_SHARE` times as many, rounded up), `rock_size` is the long and the
## short side of a rock in metres, `decoration` the kinds of the decoration spots. The border is
## the canyon's, scaled; the start points and dummy spots are the canyon's, scaled per axis and
## snapped to 0.5 m. Everything is placed on a 0.5 m grid. A draw that `WorldLayoutCheck` finds
## invalid is redrawn with the next sub-seed; after `MAX_ATTEMPTS` the last draw loses pieces
## until it is valid.

## The shapes the rocks are laid in (`pattern` of a recipe).
const PATTERN_SCATTER: String = "scatter"
const PATTERN_LANES: String = "lanes"
const PATTERN_RING: String = "ring"
const PATTERN_CROSS: String = "cross"
const PATTERN_PILLARS: String = "pillars"
const PATTERN_GRID: String = "grid"
const PATTERN_DIAGONALS: String = "diagonals"
const PATTERN_ISLANDS: String = "islands"
const PATTERNS: Array[String] = [
	PATTERN_SCATTER,
	PATTERN_LANES,
	PATTERN_RING,
	PATTERN_CROSS,
	PATTERN_PILLARS,
	PATTERN_GRID,
	PATTERN_DIAGONALS,
	PATTERN_ISLANDS,
]
## How far (metres) the rocks of an island lie from its middle.
const ISLAND_RADIUS: Vector2 = Vector2(3.0, 2.6)
## How many rocks make an island.
const ISLAND_ROCKS: int = 3
## The grid (metres) every piece is placed on.
const UNIT: float = 0.5
const BORDER_THICKNESS: float = 1.0
## The free way (metres) between two rocks; a rock may stand against the border, as in the canyon.
const ROCK_GAP: float = 1.6
## The border is the first four walls.
const BORDER_COUNT: int = 4
## How far (metres) a bush keeps from the rocks, the border and other bushes.
const BUSH_GAP: float = 0.5
## Cover keeps this far (metres) from a start point and a dummy spot.
const START_CLEAR: float = 2.0
const DUMMY_CLEAR: float = 1.5
## A bush keeps this far from a start point and a dummy spot.
const BUSH_CLEAR: float = 1.0
## The decoration spots of Small, and how far a spot keeps from walls, points and other spots.
const DECORATION_COUNT: int = 12
const DECORATION_CLEAR: float = 1.0
const MAX_ATTEMPTS: int = 50
const TRIES_PER_PIECE: int = 150
const DEFAULT_ROCK_SIZE: Vector2 = Vector2(3.0, 1.5)
const DEFAULT_KIND: String = "rock"
## Seed mixing: a prime for the recipe seed, the size and the attempt.
const SEED_PRIME: int = 1000003
const SIZE_PRIME: int = 7919
const ATTEMPT_PRIME: int = 104729


## The layout of the recipe in `size_id` (Small for an unknown id), as `WorldLayoutCheck` takes it.
## The same recipe and size always give the same layout.
static func generate(recipe: Dictionary, size_id: String) -> Dictionary:
	var size_key: String = size_id if WorldSizes.is_size(size_id) else WorldSizes.SMALL
	var share: float = WorldSizes.COVER_SHARE[size_key]
	var target: int = (
		ceili(int(recipe.get("rocks", 0)) * share) + ceili(int(recipe.get("bushes", 0)) * share)
	)
	var layout: Dictionary = {}
	for attempt: int in MAX_ATTEMPTS:
		layout = _attempt(recipe, size_key, attempt)
		if WorldLayoutCheck.cover_count(layout) == target:
			if WorldLayoutCheck.problems(layout).is_empty():
				return layout
	return _drop_until_valid(layout)


## The four border walls of an arena of this size: top, bottom, left, right (as the canyon's).
static func border(size: Vector2) -> Array[Rect2]:
	var half: Vector2 = size / 2.0
	var thick: float = BORDER_THICKNESS
	var walls: Array[Rect2] = [
		Rect2(-half.x, -half.y, size.x, thick),
		Rect2(-half.x, half.y - thick, size.x, thick),
		Rect2(-half.x, -half.y + thick, thick, size.y - 2.0 * thick),
		Rect2(half.x - thick, -half.y + thick, thick, size.y - 2.0 * thick),
	]
	return walls


## The start points of a match in this size: the canyon's, scaled per axis and snapped to 0.5 m.
static func starts_for(size_id: String) -> Array[Vector2]:
	return _scaled(ArenaLayout.STARTS, WorldSizes.size_of(size_id))


## The dummy spots in this size: the canyon's, scaled per axis and snapped to 0.5 m.
static func dummies_for(size_id: String) -> Array[Vector2]:
	return _scaled(ArenaLayout.DUMMIES, WorldSizes.size_of(size_id))


static func _scaled(points: Array[Vector2], size: Vector2) -> Array[Vector2]:
	var factor: Vector2 = size / WorldSizes.size_of(WorldSizes.SMALL)
	var scaled: Array[Vector2] = []
	for point: Vector2 in points:
		scaled.append((point * factor).snappedf(UNIT))
	return scaled


static func _attempt(recipe: Dictionary, size_id: String, attempt: int) -> Dictionary:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = (
		int(recipe.get("seed", 0)) * SEED_PRIME
		+ WorldSizes.index_of(size_id) * SIZE_PRIME
		+ attempt * ATTEMPT_PRIME
	)
	var size: Vector2 = WorldSizes.size_of(size_id)
	var share: float = WorldSizes.COVER_SHARE[size_id]
	var starts: Array[Vector2] = starts_for(size_id)
	var dummies: Array[Vector2] = dummies_for(size_id)
	var walls: Array[Rect2] = border(size)
	var inner: Rect2 = Rect2(-size / 2.0, size).grow(-BORDER_THICKNESS)
	var border_count: int = BORDER_COUNT
	_place_rocks(
		recipe, ceili(int(recipe.get("rocks", 0)) * share), walls, inner, rng, starts, dummies
	)
	var bushes: Array[Rect2] = _place_bushes(
		ceili(int(recipe.get("bushes", 0)) * share), walls, inner, rng, starts, dummies
	)
	var decoration: Array[Dictionary] = _place_decoration(
		recipe, ceili(DECORATION_COUNT * share), walls, inner, rng, starts, dummies
	)
	return {
		"size": size,
		"walls": walls,
		"border_count": border_count,
		"bushes": bushes,
		"decoration": decoration,
		"dummies": dummies,
		"starts": starts,
	}


## Takes pieces off the end (bushes first, then rocks) until the layout is valid.
static func _drop_until_valid(layout: Dictionary) -> Dictionary:
	var walls: Array[Rect2] = layout["walls"]
	var bushes: Array[Rect2] = layout["bushes"]
	while not WorldLayoutCheck.problems(layout).is_empty():
		if not bushes.is_empty():
			bushes.pop_back()
		elif walls.size() > int(layout["border_count"]):
			walls.pop_back()
		else:
			break
	return layout


static func _place_rocks(
	recipe: Dictionary,
	count: int,
	walls: Array[Rect2],
	inner: Rect2,
	rng: RandomNumberGenerator,
	starts: Array[Vector2],
	dummies: Array[Vector2]
) -> void:
	var pattern: String = String(recipe.get("pattern", PATTERN_SCATTER))
	var base: Vector2 = recipe.get("rock_size", DEFAULT_ROCK_SIZE)
	for index: int in count:
		for attempt: int in TRIES_PER_PIECE:
			var rock: Rect2 = _rock_candidate(pattern, base, index, count, attempt, inner, rng)
			if _rock_fits(rock, walls, inner, starts, dummies):
				walls.append(rock)
				break


## One try for rock number `index` of `count`, in the shape of the pattern.
static func _rock_candidate(
	pattern: String,
	base: Vector2,
	index: int,
	count: int,
	attempt: int,
	inner: Rect2,
	rng: RandomNumberGenerator
) -> Rect2:
	var long_side: float = maxf(base.x + UNIT * rng.randi_range(-1, 1), 1.0)
	var short_side: float = maxf(base.y + UNIT * rng.randi_range(0, 1), 1.0)
	var upright: bool = rng.randi_range(0, 1) == 1
	var size: Vector2 = (
		Vector2(short_side, long_side) if upright else Vector2(long_side, short_side)
	)
	match pattern:
		PATTERN_LANES:
			return _lane_rock(index, attempt, inner, rng, Vector2(long_side, short_side))
		PATTERN_RING:
			return _ring_rock(index, count, attempt, inner, rng, Vector2(long_side, short_side))
		PATTERN_CROSS:
			return _cross_rock(index, count, attempt, inner, rng, Vector2(long_side, short_side))
		PATTERN_PILLARS:
			var pillar: Vector2 = Vector2(short_side, short_side)
			return _grid_rock(index, count, attempt, inner, rng, pillar, true)
		PATTERN_GRID:
			return _grid_rock(index, count, attempt, inner, rng, size, false)
		PATTERN_DIAGONALS:
			return _diagonal_rock(index, count, attempt, inner, rng, Vector2(long_side, short_side))
		PATTERN_ISLANDS:
			return _island_rock(index, count, attempt, inner, rng, size)
	return _placed(size, _random_point(inner, size, rng))


## A horizontal rock in the lane `index` modulo the lanes (about one lane per 6 m of depth); after
## 40 tries a free lane is picked at random.
static func _lane_rock(
	index: int, attempt: int, inner: Rect2, rng: RandomNumberGenerator, size: Vector2
) -> Rect2:
	var lanes: int = maxi(3, int(inner.size.y / 6.0))
	var lane: int = index % lanes if attempt < 40 else rng.randi_range(0, lanes - 1)
	var middle: float = inner.position.y + inner.size.y * float(lane + 1) / float(lanes + 1)
	var wobble: float = UNIT * rng.randi_range(-1, 1) * (1 + mini(floori(attempt / 20.0), 3))
	var at_x: float = _random_point(inner, size, rng).x
	return _placed(size, Vector2(at_x, snappedf(middle + wobble - size.y / 2.0, UNIT)))


## A rock on an ellipse round the middle, turned along the ring; each try moves it a little.
static func _ring_rock(
	index: int, count: int, attempt: int, inner: Rect2, rng: RandomNumberGenerator, size: Vector2
) -> Rect2:
	var slot: float = TAU / float(maxi(count, 1))
	var spread: float = rng.randf_range(-0.4, 0.4) * float(1 + mini(floori(attempt / 15.0), 2))
	var angle: float = slot * (float(index) + spread)
	var radius: Vector2 = (
		inner.size
		* (0.32 + rng.randf_range(-1.0, 1.0) * 0.04 * float(1 + mini(floori(attempt / 10.0), 4)))
	)
	var along: Vector2 = Vector2(-sin(angle) * radius.x, cos(angle) * radius.y)
	var turned: Vector2 = size if absf(along.x) >= absf(along.y) else Vector2(size.y, size.x)
	var centre: Vector2 = Vector2(cos(angle) * radius.x, sin(angle) * radius.y)
	return _placed(turned, (centre - turned / 2.0).snappedf(UNIT))


## Rocks along a plus: even numbers lie across (horizontal), odd ones along (vertical), on both
## sides of an open middle.
@warning_ignore("integer_division")
static func _cross_rock(
	index: int, count: int, attempt: int, inner: Rect2, rng: RandomNumberGenerator, size: Vector2
) -> Rect2:
	var slots: int = maxi(ceili(count / 2.0), 1)
	var along: float = _off_middle((float(index / 2) + 0.5) / float(slots) * 2.0 - 1.0, 0.25)
	var centre: Vector2 = inner.get_center()
	if index % 2 == 0:
		return _near(centre + Vector2(along * inner.size.x * 0.42, 0.0), size, attempt, inner, rng)
	var upright: Vector2 = Vector2(size.y, size.x)
	return _near(centre + Vector2(0.0, along * inner.size.y * 0.42), upright, attempt, inner, rng)


## Rocks in rows and columns over the whole ground; with `stagger` every second row is moved by
## half a cell (pillars), otherwise the blocks stand in straight rows (city blocks).
@warning_ignore("integer_division")
static func _grid_rock(
	index: int,
	count: int,
	attempt: int,
	inner: Rect2,
	rng: RandomNumberGenerator,
	size: Vector2,
	stagger: bool
) -> Rect2:
	var cols: int = maxi(2, roundi(sqrt(float(count) * inner.size.x / inner.size.y)))
	var rows: int = maxi(ceili(float(count) / float(cols)), 1)
	var cell: Vector2 = inner.size / Vector2(cols, rows)
	var row: int = index / cols
	var shift: float = cell.x * 0.25 if stagger and row % 2 == 1 else 0.0
	var centre: Vector2 = (
		inner.position + Vector2((index % cols + 0.5) * cell.x + shift, (row + 0.5) * cell.y)
	)
	return _near(centre, size, attempt, inner, rng)


## Short rocks like steps along the two diagonals of the arena, an open middle where they cross.
@warning_ignore("integer_division")
static func _diagonal_rock(
	index: int, count: int, attempt: int, inner: Rect2, rng: RandomNumberGenerator, size: Vector2
) -> Rect2:
	var slots: int = maxi(ceili(count / 2.0), 1)
	var step: int = index / 2
	var along: float = _off_middle((float(step) + 0.5) / float(slots) * 2.0 - 1.0, 0.2)
	var mirror: float = 1.0 if index % 2 == 0 else -1.0
	var reach: Vector2 = inner.size * 0.42 * along
	var turned: Vector2 = size if step % 2 == 0 else Vector2(size.y, size.x)
	return _near(
		inner.get_center() + Vector2(reach.x * mirror, reach.y), turned, attempt, inner, rng
	)


## Groups of `ISLAND_ROCKS` rocks round the middle of an island; the islands are spread over the
## ground along a spiral.
@warning_ignore("integer_division")
static func _island_rock(
	index: int, count: int, attempt: int, inner: Rect2, rng: RandomNumberGenerator, size: Vector2
) -> Rect2:
	var islands: int = maxi(ceili(float(count) / float(ISLAND_ROCKS)), 1)
	var island: int = index / ISLAND_ROCKS
	var angle: float = float(island) * 2.4 + 0.6
	var share: float = sqrt((float(island) + 0.5) / float(islands)) * 0.42
	var middle: Vector2 = inner.get_center() + Vector2(cos(angle), sin(angle)) * inner.size * share
	var around: float = TAU * float(index % ISLAND_ROCKS) / float(ISLAND_ROCKS) + float(island)
	var anchor: Vector2 = middle + Vector2(cos(around), sin(around)) * ISLAND_RADIUS
	return _near(anchor, size, attempt, inner, rng)


## Pushes a position in -1..1 away from 0: the sign stays, the size runs from `hole` to 1.
static func _off_middle(position: float, hole: float) -> float:
	return signf(position) * (hole + (1.0 - hole) * absf(position))


## A rock of `size` centred near `anchor`; each try may lie further away (up to 6.5 m), so a rock
## whose place is taken or too near a start point finds another close by. Kept inside `inner`.
static func _near(
	anchor: Vector2, size: Vector2, attempt: int, inner: Rect2, rng: RandomNumberGenerator
) -> Rect2:
	var reach: float = UNIT * float(1 + mini(floori(attempt / 8.0), 12))
	var jitter: Vector2 = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0))
	var centre: Vector2 = anchor + jitter * reach
	var corner: Vector2 = (centre - size / 2.0).snappedf(UNIT)
	corner.x = clampf(corner.x, inner.position.x, maxf(inner.end.x - size.x, inner.position.x))
	corner.y = clampf(corner.y, inner.position.y, maxf(inner.end.y - size.y, inner.position.y))
	return Rect2(corner, size)


## A rock of `size` at `at`, kept inside `inner` and on the grid.
static func _placed(size: Vector2, at: Vector2) -> Rect2:
	return Rect2(at.snappedf(UNIT), size)


## A random corner for a piece of `size` that fits inside `inner`, on the 0.5 m grid.
static func _random_point(inner: Rect2, size: Vector2, rng: RandomNumberGenerator) -> Vector2:
	var steps_x: int = maxi(int((inner.size.x - size.x) / UNIT), 0)
	var steps_y: int = maxi(int((inner.size.y - size.y) / UNIT), 0)
	return inner.position + Vector2(rng.randi_range(0, steps_x), rng.randi_range(0, steps_y)) * UNIT


static func _rock_fits(
	rock: Rect2, walls: Array[Rect2], inner: Rect2, starts: Array[Vector2], dummies: Array[Vector2]
) -> bool:
	if not inner.encloses(rock):
		return false
	for index: int in range(BORDER_COUNT, walls.size()):
		if rock.grow(ROCK_GAP).intersects(walls[index], true):
			return false
	return not (_near_any(rock, starts, START_CLEAR) or _near_any(rock, dummies, DUMMY_CLEAR))


static func _near_any(rect: Rect2, points: Array[Vector2], margin: float) -> bool:
	for point: Vector2 in points:
		if rect.grow(margin).has_point(point):
			return true
	return false


static func _place_bushes(
	count: int,
	walls: Array[Rect2],
	inner: Rect2,
	rng: RandomNumberGenerator,
	starts: Array[Vector2],
	dummies: Array[Vector2]
) -> Array[Rect2]:
	var bushes: Array[Rect2] = []
	for _index: int in count:
		for _attempt_number: int in TRIES_PER_PIECE:
			var size: Vector2 = Vector2(
				2.5 + UNIT * rng.randi_range(0, 1), 2.0 + UNIT * rng.randi_range(0, 2)
			)
			var bush: Rect2 = Rect2(_random_point(inner, size, rng), size)
			if _bush_fits(bush, walls, bushes, starts, dummies):
				bushes.append(bush)
				break
	return bushes


static func _bush_fits(
	bush: Rect2,
	walls: Array[Rect2],
	bushes: Array[Rect2],
	starts: Array[Vector2],
	dummies: Array[Vector2]
) -> bool:
	var grown: Rect2 = bush.grow(BUSH_GAP)
	for wall: Rect2 in walls:
		if grown.intersects(wall, true):
			return false
	for other: Rect2 in bushes:
		if grown.intersects(other, true):
			return false
	return not (_near_any(bush, starts, BUSH_CLEAR) or _near_any(bush, dummies, BUSH_CLEAR))


static func _place_decoration(
	recipe: Dictionary,
	count: int,
	walls: Array[Rect2],
	inner: Rect2,
	rng: RandomNumberGenerator,
	starts: Array[Vector2],
	dummies: Array[Vector2]
) -> Array[Dictionary]:
	var kinds: Array = recipe.get("decoration", [DEFAULT_KIND])
	if kinds.is_empty():
		kinds = [DEFAULT_KIND]
	var spots: Array[Dictionary] = []
	for _index: int in count:
		var kind: String = String(kinds[rng.randi_range(0, kinds.size() - 1)])
		for _attempt_number: int in TRIES_PER_PIECE:
			var at: Vector2 = _random_point(inner, Vector2.ZERO, rng)
			if _decoration_fits(at, walls, spots, starts, dummies):
				spots.append({"kind": kind, "at": at})
				break
	return spots


static func _decoration_fits(
	at: Vector2,
	walls: Array[Rect2],
	spots: Array[Dictionary],
	starts: Array[Vector2],
	dummies: Array[Vector2]
) -> bool:
	for wall: Rect2 in walls:
		if wall.grow(DECORATION_CLEAR).has_point(at):
			return false
	for point: Vector2 in starts + dummies:
		if point.distance_to(at) < DECORATION_CLEAR:
			return false
	for spot: Dictionary in spots:
		var other: Vector2 = spot["at"]
		if other.distance_to(at) < DECORATION_CLEAR:
			return false
	return true
