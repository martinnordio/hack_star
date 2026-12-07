class_name WorldLayoutCheck
extends RefCounted
## Proves that a layout is playable (spec 18, D4, S5, S6). A layout is a dictionary
## `{size: Vector2, walls: Array[Rect2], border_count: int, bushes: Array[Rect2],
## decoration: Array[Dictionary], dummies: Array[Vector2], starts: Array[Vector2]}`, the same data
## as `ArenaLayout` holds for the active world, centred on the origin. `problems` lists what is
## wrong (empty when the layout is valid); it needs no scene, so tests and the generator call it.

const KEYS: Array[String] = [
	"size", "walls", "border_count", "bushes", "decoration", "dummies", "starts"
]
## A fighter's radius (metres) on its start point and when walking.
const START_RADIUS: float = 0.4
const DUMMY_RADIUS: float = 0.6
const DECORATION_RADIUS: float = 0.2
## Two start points are at least this far apart (metres).
const MIN_START_DISTANCE: float = 4.0
## The step of the grid the walk from the player's start is checked on.
const GRID_STEP: float = 0.25
const WALK_RADIUS: float = 0.4


## Everything wrong with the layout, one text each; empty when it is valid: everything inside the
## bounds, no overlapping walls, no bush touching a wall or another bush, starts, dummies and
## decoration free (starts also out of the bushes and 4 m apart), and one connected free space
## on a 0.25 m grid that reaches every start, dummy and bush from the player's start.
static func problems(layout: Dictionary) -> Array[String]:
	var found: Array[String] = []
	for key: String in KEYS:
		if not layout.has(key):
			found.append("missing " + key)
	if not found.is_empty():
		return found
	found.append_array(_cover_problems(layout))
	found.append_array(_point_problems(layout))
	found.append_array(_walk_problems(layout))
	return found


## The ground of the layout divided by the ground of Small.
static func ground_ratio(layout: Dictionary) -> float:
	var size: Vector2 = layout["size"]
	var small: Vector2 = WorldSizes.size_of(WorldSizes.SMALL)
	return (size.x * size.y) / (small.x * small.y)


## How many pieces of cover the layout has: the rocks (walls after the border) and the bushes.
static func cover_count(layout: Dictionary) -> int:
	var walls: Array[Rect2] = layout["walls"]
	var bushes: Array[Rect2] = layout["bushes"]
	return maxi(walls.size() - int(layout["border_count"]), 0) + bushes.size()


static func _bounds(layout: Dictionary) -> Rect2:
	var size: Vector2 = layout["size"]
	return Rect2(-size / 2.0, size)


static func _cover_problems(layout: Dictionary) -> Array[String]:
	var found: Array[String] = []
	var bounds: Rect2 = _bounds(layout)
	var walls: Array[Rect2] = layout["walls"]
	var bushes: Array[Rect2] = layout["bushes"]
	var border: int = layout["border_count"]
	if border < 0 or border > walls.size():
		found.append("border_count %d is out of range" % border)
	for i: int in walls.size():
		if not bounds.encloses(walls[i]):
			found.append("wall %d is outside the arena" % i)
		for j: int in range(i + 1, walls.size()):
			if walls[i].intersects(walls[j]):
				found.append("walls %d and %d overlap" % [i, j])
	for i: int in bushes.size():
		if not bounds.encloses(bushes[i]):
			found.append("bush %d is outside the arena" % i)
		for j: int in walls.size():
			if bushes[i].intersects(walls[j], true):
				found.append("bush %d touches wall %d" % [i, j])
		for j: int in range(i + 1, bushes.size()):
			if bushes[i].intersects(bushes[j]):
				found.append("bushes %d and %d overlap" % [i, j])
	return found


static func _point_problems(layout: Dictionary) -> Array[String]:
	var found: Array[String] = []
	var starts: Array[Vector2] = layout["starts"]
	var dummies: Array[Vector2] = layout["dummies"]
	var decoration: Array[Dictionary] = layout["decoration"]
	var bushes: Array[Rect2] = layout["bushes"]
	if starts.is_empty():
		found.append("no start points")
	for i: int in starts.size():
		if not _is_free(layout, starts[i], START_RADIUS):
			found.append("start %d is not free" % i)
		for bush: Rect2 in bushes:
			if bush.has_point(starts[i]):
				found.append("start %d is in a bush" % i)
		for j: int in range(i + 1, starts.size()):
			if starts[i].distance_to(starts[j]) < MIN_START_DISTANCE:
				found.append("starts %d and %d are closer than 4 m" % [i, j])
	for i: int in dummies.size():
		if not _is_free(layout, dummies[i], DUMMY_RADIUS):
			found.append("dummy %d is not free" % i)
	for i: int in decoration.size():
		if not _is_free(layout, decoration[i]["at"], DECORATION_RADIUS):
			found.append("decoration %d is not free" % i)
	return found


## True when a circle of `radius` around the point is inside the bounds and touches no wall.
static func _is_free(layout: Dictionary, point: Vector2, radius: float) -> bool:
	if not _bounds(layout).grow(-radius).has_point(point):
		return false
	var walls: Array[Rect2] = layout["walls"]
	for wall: Rect2 in walls:
		if wall.grow(radius).has_point(point):
			return false
	return true


static func _walk_problems(layout: Dictionary) -> Array[String]:
	var found: Array[String] = []
	var starts: Array[Vector2] = layout["starts"]
	if starts.is_empty():
		return found
	var bounds: Rect2 = _bounds(layout)
	var cols: int = int(round(bounds.size.x / GRID_STEP)) + 1
	var rows: int = int(round(bounds.size.y / GRID_STEP)) + 1
	var blocked: PackedByteArray = _blocked_cells(layout, cols, rows)
	var first: int = _cell_index(bounds, starts[0], cols, rows)
	if blocked[first] == 1:
		found.append("the player's start is not on free ground")
		return found
	var seen: PackedByteArray = _flood(blocked, cols, rows, first)
	for i: int in starts.size():
		if not _reached(seen, bounds, starts[i], cols, rows):
			found.append("start %d cannot be reached" % i)
	var dummies: Array[Vector2] = layout["dummies"]
	for i: int in dummies.size():
		if not _reached(seen, bounds, dummies[i], cols, rows):
			found.append("dummy %d cannot be reached" % i)
	var bushes: Array[Rect2] = layout["bushes"]
	for i: int in bushes.size():
		if not _bush_reached(seen, bounds, bushes[i], cols, rows):
			found.append("bush %d cannot be reached" % i)
	return found


## 1 for every grid point where a fighter cannot stand (a wall, or the edge of the arena).
static func _blocked_cells(layout: Dictionary, cols: int, rows: int) -> PackedByteArray:
	var bounds: Rect2 = _bounds(layout)
	var inner: Rect2 = bounds.grow(-WALK_RADIUS)
	var blocked: PackedByteArray = PackedByteArray()
	blocked.resize(cols * rows)
	for j: int in rows:
		for i: int in cols:
			if not inner.has_point(_cell_point(bounds, i, j)):
				blocked[j * cols + i] = 1
	var walls: Array[Rect2] = layout["walls"]
	for wall: Rect2 in walls:
		var grown: Rect2 = wall.grow(WALK_RADIUS)
		var first: Vector2i = _cell_floor(bounds, grown.position, cols, rows)
		var last: Vector2i = _cell_ceil(bounds, grown.end, cols, rows)
		for j: int in range(first.y, last.y + 1):
			for i: int in range(first.x, last.x + 1):
				if grown.has_point(_cell_point(bounds, i, j)):
					blocked[j * cols + i] = 1
	return blocked


## The grid points that can be walked to from the cell `from` (1 = reached), moving up, down, left
## and right.
@warning_ignore("integer_division")
static func _flood(blocked: PackedByteArray, cols: int, rows: int, from: int) -> PackedByteArray:
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(cols * rows)
	seen[from] = 1
	var stack: PackedInt32Array = PackedInt32Array([from])
	while not stack.is_empty():
		var index: int = stack[stack.size() - 1]
		stack.resize(stack.size() - 1)
		var column: int = index % cols
		var row: int = (index - column) / cols
		var next: Array[int] = []
		if column > 0:
			next.append(index - 1)
		if column < cols - 1:
			next.append(index + 1)
		if row > 0:
			next.append(index - cols)
		if row < rows - 1:
			next.append(index + cols)
		for other: int in next:
			if seen[other] == 0 and blocked[other] == 0:
				seen[other] = 1
				stack.append(other)
	return seen


## True when the cell of the point, or one next to it, was reached.
static func _reached(
	seen: PackedByteArray, bounds: Rect2, point: Vector2, cols: int, rows: int
) -> bool:
	var centre: Vector2i = _cell_round(bounds, point, cols, rows)
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var i: int = centre.x + dx
			var j: int = centre.y + dy
			if i >= 0 and i < cols and j >= 0 and j < rows and seen[j * cols + i] == 1:
				return true
	return false


## True when a grid point inside the bush was reached.
static func _bush_reached(
	seen: PackedByteArray, bounds: Rect2, bush: Rect2, cols: int, rows: int
) -> bool:
	var first: Vector2i = _cell_floor(bounds, bush.position, cols, rows)
	var last: Vector2i = _cell_ceil(bounds, bush.end, cols, rows)
	for j: int in range(first.y, last.y + 1):
		for i: int in range(first.x, last.x + 1):
			if bush.has_point(_cell_point(bounds, i, j)) and seen[j * cols + i] == 1:
				return true
	return false


static func _cell_point(bounds: Rect2, column: int, row: int) -> Vector2:
	return bounds.position + Vector2(column, row) * GRID_STEP


static func _cell_round(bounds: Rect2, point: Vector2, cols: int, rows: int) -> Vector2i:
	var cell: Vector2 = (point - bounds.position) / GRID_STEP
	return Vector2i(
		clampi(int(round(cell.x)), 0, cols - 1), clampi(int(round(cell.y)), 0, rows - 1)
	)


static func _cell_floor(bounds: Rect2, point: Vector2, cols: int, rows: int) -> Vector2i:
	var cell: Vector2 = (point - bounds.position) / GRID_STEP
	return Vector2i(
		clampi(int(floor(cell.x)), 0, cols - 1), clampi(int(floor(cell.y)), 0, rows - 1)
	)


static func _cell_ceil(bounds: Rect2, point: Vector2, cols: int, rows: int) -> Vector2i:
	var cell: Vector2 = (point - bounds.position) / GRID_STEP
	return Vector2i(clampi(int(ceil(cell.x)), 0, cols - 1), clampi(int(ceil(cell.y)), 0, rows - 1))


static func _cell_index(bounds: Rect2, point: Vector2, cols: int, rows: int) -> int:
	var cell: Vector2i = _cell_round(bounds, point, cols, rows)
	return cell.y * cols + cell.x
