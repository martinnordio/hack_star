class_name ArenaLayout
extends RefCounted
## The arena on the ground plane (x right, z towards the camera, as `Movement`): the border and
## the solid blocks, the patches that hide (bushes), the decoration, the dummy spots and the
## start points. Data and rules. The constants below are the canyon's Small layout (`Canyon`
## reads the active layout, not the constants); Sky Islands has its own (`GlimmerIslesLayout`).
## `use` sets the active world (spec 09, D9; spec 18, D3) in a size, and the functions and
## accessors (`walls()`, `bushes()`, `starts()`, `size()`, ...) read the active layout, so the
## rules are the same in every world. `use_layout` takes a generated layout (`WorldLayoutGen`) the
## same way. The active layout is static state: it stays after an arena
## closes, and `GameState.reset()` sets it back to the canyon in Small.

## Width (x) and depth (z) of the canyon's arena in metres, centred on the origin.
const SIZE: Vector2 = Vector2(20.0, 26.0)
## Solid blocks: the four border walls first, then the rocks inside.
const WALLS: Array[Rect2] = [
	Rect2(-10.0, -13.0, 20.0, 1.0),
	Rect2(-10.0, 12.0, 20.0, 1.0),
	Rect2(-10.0, -12.0, 1.0, 24.0),
	Rect2(9.0, -12.0, 1.0, 24.0),
	Rect2(-6.5, 5.0, 3.0, 1.5),
	Rect2(3.5, 5.0, 3.0, 1.5),
	Rect2(-1.5, -0.75, 3.0, 1.5),
	Rect2(-9.0, -5.0, 2.5, 2.0),
	Rect2(6.5, -5.0, 2.5, 2.0),
	Rect2(-5.0, -9.5, 3.0, 1.5),
	Rect2(2.0, -9.5, 3.0, 1.5),
]
## How many of `WALLS` are the border (the rest are rocks).
const BORDER_COUNT: int = 4
## Cactus patches: the fighter can walk in, and is partly hidden there.
const BUSHES: Array[Rect2] = [
	Rect2(-8.5, 1.5, 3.0, 2.5),
	Rect2(5.5, 1.5, 3.0, 2.5),
	Rect2(-1.5, -7.0, 3.0, 2.0),
	Rect2(-8.5, 8.5, 2.5, 3.0),
]
## Things to look at, without collision: `kind` is crate, skull, rock or bones.
const DECORATION: Array[Dictionary] = [
	{"kind": "crate", "at": Vector2(7.5, 10.5)},
	{"kind": "crate", "at": Vector2(8.0, 9.2)},
	{"kind": "skull", "at": Vector2(-3.0, 8.0)},
	{"kind": "bones", "at": Vector2(2.5, 8.5)},
	{"kind": "rock", "at": Vector2(1.2, 3.0)},
	{"kind": "skull", "at": Vector2(-8.0, 0.0)},
	{"kind": "bones", "at": Vector2(7.8, 0.0)},
	{"kind": "bones", "at": Vector2(-2.6, -5.5)},
	{"kind": "rock", "at": Vector2(-8.0, -8.0)},
	{"kind": "rock", "at": Vector2(8.0, -8.5)},
	{"kind": "skull", "at": Vector2(6.5, -10.8)},
	{"kind": "crate", "at": Vector2(-7.5, -10.8)},
]
## Where the three target dummies stand.
const DUMMIES: Array[Vector2] = [Vector2(-4.0, -2.5), Vector2(4.0, -2.5), Vector2(0.0, -9.0)]
## Where the fighter starts in the canyon, near the camera side.
const START: Vector2 = Vector2(0.0, 9.5)
## The start points of a match: the player's (`START`) first, then one per bot, spread over
## the canyon, free of rocks and bushes, at least 4 m apart.
const STARTS: Array[Vector2] = [
	START,
	Vector2(0.0, -10.5),
	Vector2(-7.5, -1.0),
	Vector2(7.5, -1.0),
	Vector2(-4.0, -5.5),
	Vector2(4.0, -5.5),
	Vector2(6.5, 9.5),
	Vector2(-3.5, 2.5),
	Vector2(3.5, 2.5),
]

static var _world: String = Worlds.CANYON
static var _size_id: String = WorldSizes.SMALL
static var _walls: Array[Rect2] = WALLS
static var _border_count: int = BORDER_COUNT
static var _bushes: Array[Rect2] = BUSHES
static var _decoration: Array[Dictionary] = DECORATION
static var _dummies: Array[Vector2] = DUMMIES
static var _starts: Array[Vector2] = STARTS


## Makes the layout of `world_id` in `size_id` the active one: the constants for the canyon and Sky
## Islands in Small, `WorldRecipes.layout` for every other built size. A world or size that the game
## cannot play yet (`Worlds.is_built`) gives the canyon in Small.
static func use(world_id: String, size_id: String = WorldSizes.SMALL) -> void:
	if world_id == Worlds.SKY_ISLANDS and size_id == WorldSizes.SMALL:
		_apply(
			world_id,
			size_id,
			GlimmerIslesLayout.WALLS,
			GlimmerIslesLayout.BORDER_COUNT,
			GlimmerIslesLayout.BUSHES,
			GlimmerIslesLayout.DECORATION,
			GlimmerIslesLayout.DUMMIES,
			GlimmerIslesLayout.STARTS
		)
		return
	if Worlds.is_built(world_id, size_id) and not _is_hand_built(world_id, size_id):
		use_layout(world_id, size_id, WorldRecipes.layout(world_id, size_id))
		return
	_apply(
		Worlds.CANYON, WorldSizes.SMALL, WALLS, BORDER_COUNT, BUSHES, DECORATION, DUMMIES, STARTS
	)


## Makes a generated layout (`WorldLayoutGen.generate`, the keys of `WorldLayoutCheck`) the
## active one for `world_id` in `size_id`. An unknown size or a layout with a key missing gives the
## canyon in Small. `remove_cover` works on it as on the constants.
static func use_layout(world_id: String, size_id: String, layout: Dictionary) -> void:
	for key: String in WorldLayoutCheck.KEYS:
		if not layout.has(key):
			use(Worlds.CANYON)
			return
	if not WorldSizes.is_size(size_id):
		use(Worlds.CANYON)
		return
	var walls: Array[Rect2] = (layout["walls"] as Array[Rect2]).duplicate()
	var bushes: Array[Rect2] = (layout["bushes"] as Array[Rect2]).duplicate()
	var decoration: Array[Dictionary] = (layout["decoration"] as Array[Dictionary]).duplicate()
	var dummies: Array[Vector2] = (layout["dummies"] as Array[Vector2]).duplicate()
	var starts: Array[Vector2] = (layout["starts"] as Array[Vector2]).duplicate()
	_apply(
		world_id, size_id, walls, int(layout["border_count"]), bushes, decoration, dummies, starts
	)


# The two layouts that are constants (the canyon in Small and Sky Islands in Small).
static func _is_hand_built(world_id: String, size_id: String) -> bool:
	if size_id != WorldSizes.SMALL:
		return false
	return world_id == Worlds.CANYON or world_id == Worlds.SKY_ISLANDS


static func _apply(
	world_id: String,
	size_id: String,
	walls: Array[Rect2],
	border_count: int,
	bushes: Array[Rect2],
	decoration: Array[Dictionary],
	dummies: Array[Vector2],
	starts: Array[Vector2]
) -> void:
	_world = world_id
	_size_id = size_id
	_walls = walls
	_border_count = border_count
	_bushes = bushes
	_decoration = decoration
	_dummies = dummies
	_starts = starts


## The id of the active world.
static func world() -> String:
	return _world


## The id of the active size (`WorldSizes`).
static func size_id() -> String:
	return _size_id


## Width (x) and depth (z) of the active arena in metres.
static func size() -> Vector2:
	return WorldSizes.size_of(_size_id)


## The solid blocks of the active layout, the border first.
static func walls() -> Array[Rect2]:
	return _walls


## How many of `walls()` are the border.
static func border_count() -> int:
	return _border_count


## The patches that hide a fighter.
static func bushes() -> Array[Rect2]:
	return _bushes


## The decoration spots (`{kind, at}`), without collision.
static func decoration() -> Array[Dictionary]:
	return _decoration


## Where the Training dummies stand.
static func dummies() -> Array[Vector2]:
	return _dummies


## The start points of a match, the player's first.
static func starts() -> Array[Vector2]:
	return _starts


## Where the player's fighter starts.
static func start() -> Vector2:
	return _starts[0]


## The start points of a match with `humans` people: the first `humans` are the bottom-most ones
## (towards the camera; ties by the smaller distance from the middle), then the others in their
## order, so every point is used once. For one person the first is `start()` as it is.
static func team_starts(humans: int) -> Array[Vector2]:
	var rest: Array[Vector2] = _starts.duplicate()
	if humans <= 1:
		return rest
	var ordered: Array[Vector2] = []
	for _person: int in mini(humans, rest.size()):
		var best: int = 0
		for i: int in range(1, rest.size()):
			if _more_bottom(rest[i], rest[best]):
				best = i
		ordered.append(rest[best])
		rest.remove_at(best)
	ordered.append_array(rest)
	return ordered


## The arena's whole area (the active size), border walls included.
static func bounds() -> Rect2:
	var arena: Vector2 = size()
	return Rect2(-arena / 2.0, arena)


## Takes the cover out of the active layout (overtime, spec 11 D10): only the border stays in
## `walls()` and `bushes()` is empty, so `is_free`, `in_bush` and the bots see the open arena. The
## constants are not touched (new arrays are assigned); `use` puts the full layout back. Returns
## what it removed as `{"walls": Array[Rect2], "bushes": Array[Rect2]}`, both empty the second time.
static func remove_cover() -> Dictionary:
	var removed_walls: Array[Rect2] = []
	var kept_walls: Array[Rect2] = []
	for index: int in _walls.size():
		if index < _border_count:
			kept_walls.append(_walls[index])
		else:
			removed_walls.append(_walls[index])
	var removed_bushes: Array[Rect2] = _bushes.duplicate()
	var no_bushes: Array[Rect2] = []
	_walls = kept_walls
	_bushes = no_bushes
	return {"walls": removed_walls, "bushes": removed_bushes}


## True when the point lies in one of `rects`, each grown by `margin` metres on every side.
static func inside_any(point: Vector2, rects: Array[Rect2], margin: float) -> bool:
	for rect: Rect2 in rects:
		if rect.grow(margin).has_point(point):
			return true
	return false


## True when the point lies in a patch that hides (`bushes()`).
static func in_bush(point: Vector2) -> bool:
	for bush: Rect2 in _bushes:
		if bush.has_point(point):
			return true
	return false


## True when `a` is nearer the camera than `b`, or as near and closer to the middle.
static func _more_bottom(a: Vector2, b: Vector2) -> bool:
	if not is_equal_approx(a.y, b.y):
		return a.y > b.y
	return a.length() < b.length() and not is_equal_approx(a.length(), b.length())


## True when a circle of `radius` around the point is inside the arena and touches no wall.
static func is_free(point: Vector2, radius: float) -> bool:
	if not bounds().grow(-radius).has_point(point):
		return false
	for wall: Rect2 in _walls:
		if wall.grow(radius).has_point(point):
			return false
	return true
