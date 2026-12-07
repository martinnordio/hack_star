extends GutTest
## The worlds and their layouts (spec 09, W1, W4, W7, D9; spec 18, Step 1): `Worlds`,
## `ArenaLayout.use` and the Sky Islands layout, which keeps the canyon's rules.

const FIGHTER_RADIUS: float = 0.4
const DUMMY_RADIUS: float = 0.6
## The grid step (metres) of the walk from the start to every cover patch.
const WALK_STEP: float = 0.25


func after_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func test_thirteen_worlds_three_free_with_the_canyon_first() -> void:
	assert_eq(Worlds.ids().size(), 13)
	assert_eq(Worlds.ids()[0], Worlds.CANYON)
	assert_eq(Worlds.get_world(Worlds.SKY_ISLANDS)["name"], "Sky Islands")
	assert_eq(Worlds.get_world("moon"), {}, "an unknown world")
	assert_true(Worlds.has_built_size(Worlds.CANYON))
	assert_true(Worlds.has_built_size(Worlds.SKY_ISLANDS))
	assert_true(Worlds.has_built_size(Worlds.MOON_BASE), "every world is built")
	assert_false(Worlds.has_built_size("moon"))


func test_the_canyon_is_the_default_and_its_layout_is_unchanged() -> void:
	assert_eq(ArenaLayout.world(), Worlds.CANYON)
	assert_eq(ArenaLayout.size_id(), WorldSizes.SMALL)
	assert_eq(ArenaLayout.size(), ArenaLayout.SIZE)
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS)
	assert_eq(ArenaLayout.bushes(), ArenaLayout.BUSHES)
	assert_eq(ArenaLayout.starts(), ArenaLayout.STARTS)
	assert_eq(ArenaLayout.start(), ArenaLayout.START)
	assert_eq(ArenaLayout.dummies(), ArenaLayout.DUMMIES)
	assert_eq(ArenaLayout.decoration(), ArenaLayout.DECORATION)
	assert_eq(ArenaLayout.border_count(), ArenaLayout.BORDER_COUNT)
	ArenaLayout.use("moon")
	assert_eq(ArenaLayout.world(), Worlds.CANYON, "an unknown world gives the canyon")


func test_an_unknown_world_or_size_gives_the_canyon_in_small() -> void:
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	ArenaLayout.use("moon", WorldSizes.SMALL)
	assert_eq(ArenaLayout.world(), Worlds.CANYON, "a world that does not exist")
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	ArenaLayout.use(Worlds.PIRATE_COVE, "huge")
	assert_eq(ArenaLayout.world(), Worlds.CANYON, "a size that does not exist")
	assert_eq(ArenaLayout.size_id(), WorldSizes.SMALL)
	assert_eq(ArenaLayout.size(), ArenaLayout.SIZE)
	ArenaLayout.use(Worlds.CANYON, "huge")
	assert_eq(ArenaLayout.size_id(), WorldSizes.SMALL, "an unknown size")
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS)


func test_every_built_world_and_size_can_be_made_active() -> void:
	for built: Dictionary in Worlds.BUILT:
		ArenaLayout.use(built["world"], built["size"])
		assert_eq(ArenaLayout.world(), built["world"])
		assert_eq(ArenaLayout.size_id(), built["size"])
		assert_eq(ArenaLayout.size(), WorldSizes.size_of(built["size"]))
		assert_eq(ArenaLayout.bounds(), Rect2(-ArenaLayout.size() / 2.0, ArenaLayout.size()))


func test_game_state_reset_sets_the_active_layout_back_to_the_canyon() -> void:
	GameState.world = Worlds.SKY_ISLANDS
	GameState.world_size = WorldSizes.MEDIUM
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	GameState.reset()
	assert_eq(GameState.world, Worlds.CANYON)
	assert_eq(GameState.world_size, WorldSizes.SMALL)
	assert_eq(ArenaLayout.world(), Worlds.CANYON)
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS)


func test_sky_islands_becomes_the_active_layout() -> void:
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	assert_eq(ArenaLayout.world(), Worlds.SKY_ISLANDS)
	assert_eq(ArenaLayout.walls(), GlimmerIslesLayout.WALLS)
	assert_eq(ArenaLayout.bushes(), GlimmerIslesLayout.BUSHES)
	assert_eq(ArenaLayout.starts(), GlimmerIslesLayout.STARTS)
	assert_eq(ArenaLayout.dummies(), GlimmerIslesLayout.DUMMIES)
	assert_ne(ArenaLayout.walls(), ArenaLayout.WALLS, "its own walls")
	assert_eq(ArenaLayout.bounds(), Rect2(-ArenaLayout.SIZE / 2.0, ArenaLayout.SIZE), "as big")
	assert_eq(ArenaLayout.border_count(), 4)
	for index: int in ArenaLayout.border_count():
		assert_eq(ArenaLayout.walls()[index], ArenaLayout.WALLS[index], "the same border")


func test_sky_islands_walls_cover_and_decoration_fit() -> void:
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	var bounds: Rect2 = ArenaLayout.bounds()
	for wall: Rect2 in ArenaLayout.walls():
		assert_true(bounds.encloses(wall), "%s inside the arena" % wall)
	for bush: Rect2 in ArenaLayout.bushes():
		assert_true(bounds.encloses(bush), "%s inside the arena" % bush)
		for wall: Rect2 in ArenaLayout.walls():
			assert_false(bush.intersects(wall), "%s does not touch %s" % [bush, wall])
	for spot: Dictionary in ArenaLayout.decoration():
		assert_true(["crystal", "mushroom"].has(spot["kind"]), str(spot))
		assert_true(ArenaLayout.is_free(spot["at"], 0.5), "%s is free" % spot)
		assert_false(ArenaLayout.in_bush(spot["at"]), "%s is not in cover" % spot)
	assert_eq(ArenaLayout.dummies().size(), 3)
	for spot: Vector2 in ArenaLayout.dummies():
		assert_true(ArenaLayout.is_free(spot, DUMMY_RADIUS), "dummy at %s is free" % spot)


func test_sky_islands_starts_are_free_and_four_metres_apart() -> void:
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	var starts: Array[Vector2] = ArenaLayout.starts()
	assert_eq(starts.size(), ArenaLayout.STARTS.size(), "as many as the canyon's")
	assert_gt(ArenaLayout.start().y, 0.0, "the player starts towards the camera")
	for i: int in starts.size():
		assert_true(ArenaLayout.is_free(starts[i], FIGHTER_RADIUS), "start %s is free" % starts[i])
		assert_false(ArenaLayout.in_bush(starts[i]), "start %s is not in cover" % starts[i])
		for j: int in range(i + 1, starts.size()):
			var apart: float = starts[i].distance_to(starts[j])
			assert_gte(apart, 4.0, "%s and %s are 4 m apart" % [starts[i], starts[j]])


func test_every_sky_islands_cover_is_reachable_from_the_start() -> void:
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	var reached: Dictionary[Vector2i, bool] = _walkable_from(ArenaLayout.start())
	for bush: Rect2 in ArenaLayout.bushes():
		var cell: Vector2i = Vector2i((bush.get_center() / WALK_STEP).round())
		assert_true(reached.has(cell), "%s can be reached on foot" % bush)
	for start: Vector2 in ArenaLayout.starts():
		var cell: Vector2i = Vector2i((start / WALK_STEP).round())
		assert_true(reached.has(cell), "start %s can be reached on foot" % start)


func test_in_bush_reads_the_active_world() -> void:
	var fern: Vector2 = GlimmerIslesLayout.BUSHES[2].get_center()
	assert_false(ArenaLayout.in_bush(fern), "no cactus patch there in the canyon")
	ArenaLayout.use(Worlds.SKY_ISLANDS)
	assert_true(ArenaLayout.in_bush(fern), "a glow-fern patch in Sky Islands")
	assert_false(ArenaLayout.in_bush(ArenaLayout.BUSHES[0].get_center()), "the canyon's patch")


func test_team_starts_put_the_people_bottom_most_in_both_worlds() -> void:
	for world_id: String in Worlds.built_ids():
		ArenaLayout.use(world_id)
		var all: Array[Vector2] = ArenaLayout.starts()
		assert_eq(ArenaLayout.team_starts(1), all, "one person: the order as it is")
		for humans: int in [2, 3]:
			var ordered: Array[Vector2] = ArenaLayout.team_starts(humans)
			assert_eq(ordered.size(), all.size(), "%s: every point once" % world_id)
			for point: Vector2 in all:
				assert_eq(ordered.count(point), 1, "%s: %s used once" % [world_id, point])
			var lowest_person: float = INF
			for i: int in humans:
				lowest_person = minf(lowest_person, ordered[i].y)
			for i: int in range(humans, ordered.size()):
				assert_lte(ordered[i].y, lowest_person, "%s: a bot is not nearer" % world_id)


func test_team_starts_in_the_canyon_for_three_people() -> void:
	assert_eq(ArenaLayout.team_starts(1)[0], ArenaLayout.start())
	var starts: Array[Vector2] = ArenaLayout.team_starts(3)
	assert_eq(starts[0], Vector2(0.0, 9.5), "a tie in depth: the one nearer the middle")
	assert_eq(starts[1], Vector2(6.5, 9.5))
	assert_eq(starts[2], Vector2(-3.5, 2.5))
	assert_eq(ArenaLayout.team_starts(20).size(), ArenaLayout.STARTS.size(), "too many people")


# Every grid cell a fighter can reach from `from` without touching a wall.
func _walkable_from(from: Vector2) -> Dictionary[Vector2i, bool]:
	var start: Vector2i = Vector2i((from / WALK_STEP).round())
	var reached: Dictionary[Vector2i, bool] = {start: true}
	var open: Array[Vector2i] = [start]
	var steps: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for step: Vector2i in steps:
			var next: Vector2i = cell + step
			if (
				reached.has(next)
				or not ArenaLayout.is_free(Vector2(next) * WALK_STEP, FIGHTER_RADIUS)
			):
				continue
			reached[next] = true
			open.append(next)
	return reached
