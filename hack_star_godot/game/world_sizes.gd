class_name WorldSizes
extends RefCounted
## The three sizes every world comes in (spec 18, S5, D3): Small is today's arena, Medium has about
## 1.5 times its ground and Large about 2 times, with as much more cover. The tile size of 2 m
## divides every side, so the ground tiles and the border walls stay on the grid. The ids are
## saved and sent in rooms.

const SMALL: String = "small"
const MEDIUM: String = "medium"
const LARGE: String = "large"
## In the order of the sizes, the smallest first.
const IDS: Array[String] = [SMALL, MEDIUM, LARGE]
## Width (x) and depth (z) of the arena in metres of each size, centred on the origin.
const SIZES: Dictionary[String, Vector2] = {
	SMALL: Vector2(20.0, 26.0),
	MEDIUM: Vector2(24.0, 32.0),
	LARGE: Vector2(28.0, 38.0),
}
## How much cover (rocks and bush patches) a size has, as a share of the Small count (rounded up).
const COVER_SHARE: Dictionary[String, float] = {SMALL: 1.0, MEDIUM: 1.5, LARGE: 2.0}


## The ids of the sizes, the smallest first.
static func ids() -> Array[String]:
	return IDS.duplicate()


## True when `size_id` is one of the three sizes.
static func is_size(size_id: String) -> bool:
	return SIZES.has(size_id)


## Where the size stands in `ids()` (0 Small, 1 Medium, 2 Large), or -1 for an unknown id.
static func index_of(size_id: String) -> int:
	return IDS.find(size_id)


## The width and depth of the arena of this size; Small for an unknown id.
static func size_of(size_id: String) -> Vector2:
	return SIZES.get(size_id, SIZES[SMALL])


## The ground of this size divided by the ground of Small.
static func ground_ratio(size_id: String) -> float:
	var size: Vector2 = size_of(size_id)
	return (size.x * size.y) / (SIZES[SMALL].x * SIZES[SMALL].y)


## The name of the size in the current language (`worlds.size.<id>`).
static func size_name(size_id: String) -> String:
	return Strings.t("worlds.size." + size_id)
