extends GutTest
## The layouts of all 13 worlds in all 3 sizes (spec 18, Step 3, S4–S6, D3–D5): every one of the 39
## is valid, has the planned size and cover (1 ×, 1.5 ×, 2 × the Small recipe), starts and dummies
## as in the canyon (scaled), and overtime takes the cover out. The eight patterns are all used.

var _layouts: Dictionary = {}


func before_all() -> void:
	for world_id: String in Worlds.ids():
		for size_id: String in WorldSizes.ids():
			_layouts[_key(world_id, size_id)] = WorldRecipes.layout(world_id, size_id)


func after_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func _key(world_id: String, size_id: String) -> String:
	return world_id + "/" + size_id


func test_there_are_39_layouts_and_every_one_is_valid() -> void:
	assert_eq(_layouts.size(), 39)
	for key: String in _layouts:
		assert_eq(WorldLayoutCheck.problems(_layouts[key]), [] as Array[String], key)


func test_every_recipe_names_a_known_pattern_and_the_eight_patterns_are_all_used() -> void:
	var used: Array[String] = []
	for world_id: String in Worlds.ids():
		var recipe: Dictionary = WorldRecipes.recipe(world_id)
		var pattern: String = recipe["pattern"]
		assert_true(WorldLayoutGen.PATTERNS.has(pattern), world_id)
		if not used.has(pattern):
			used.append(pattern)
	assert_eq(used.size(), WorldLayoutGen.PATTERNS.size())
	assert_eq(WorldLayoutGen.PATTERNS.size(), 8)
	assert_eq(WorldRecipes.recipe("nowhere"), {})


func test_sizes_have_the_planned_ground() -> void:
	for key: String in _layouts:
		var layout: Dictionary = _layouts[key]
		var ratio: float = WorldLayoutCheck.ground_ratio(layout)
		var size_id: String = key.split("/")[1]
		assert_eq(layout["size"], WorldSizes.size_of(size_id), key)
		match size_id:
			WorldSizes.SMALL:
				assert_eq(ratio, 1.0, key)
			WorldSizes.MEDIUM:
				assert_almost_eq(ratio, 1.5, 0.06, key)
			_:
				assert_almost_eq(ratio, 2.0, 0.06, key)


func test_every_size_has_the_planned_cover_and_it_grows() -> void:
	for world_id: String in Worlds.ids():
		var recipe: Dictionary = WorldRecipes.recipe(world_id)
		var counts: Array[int] = []
		for size_id: String in WorldSizes.ids():
			var layout: Dictionary = _layouts[_key(world_id, size_id)]
			var share: float = WorldSizes.COVER_SHARE[size_id]
			var walls: Array[Rect2] = layout["walls"]
			var bushes: Array[Rect2] = layout["bushes"]
			var key: String = _key(world_id, size_id)
			assert_eq(
				walls.size() - int(layout["border_count"]), ceili(recipe["rocks"] * share), key
			)
			assert_eq(bushes.size(), ceili(recipe["bushes"] * share), key)
			counts.append(WorldLayoutCheck.cover_count(layout))
		assert_lt(counts[0], counts[1], world_id)
		assert_lt(counts[1], counts[2], world_id)
		assert_almost_eq(float(counts[1]) / counts[0], 1.5, 0.2, world_id + " medium cover")
		assert_almost_eq(float(counts[2]) / counts[0], 2.0, 0.2, world_id + " large cover")


func test_the_hand_built_small_layouts_have_the_recipe_counts() -> void:
	assert_eq(WorldRecipes.layout(Worlds.CANYON, "small")["walls"], ArenaLayout.WALLS)
	assert_eq(WorldRecipes.layout(Worlds.CANYON, "small")["bushes"], ArenaLayout.BUSHES)
	assert_eq(WorldRecipes.layout(Worlds.SKY_ISLANDS, "small")["walls"], GlimmerIslesLayout.WALLS)
	assert_eq(WorldRecipes.layout(Worlds.SKY_ISLANDS, "small")["bushes"], GlimmerIslesLayout.BUSHES)
	for world_id: String in [Worlds.CANYON, Worlds.SKY_ISLANDS]:
		var recipe: Dictionary = WorldRecipes.recipe(world_id)
		var small: Dictionary = _layouts[_key(world_id, "small")]
		var walls: Array[Rect2] = small["walls"]
		var bushes: Array[Rect2] = small["bushes"]
		assert_eq(walls.size() - 4, recipe["rocks"], world_id)
		assert_eq(bushes.size(), recipe["bushes"], world_id)


func test_the_small_layouts_of_the_13_worlds_are_all_different() -> void:
	var ids: Array[String] = Worlds.ids()
	for i: int in ids.size():
		for j: int in range(i + 1, ids.size()):
			var a: Dictionary = _layouts[_key(ids[i], "small")]
			var b: Dictionary = _layouts[_key(ids[j], "small")]
			var same: bool = a["walls"] == b["walls"] and a["bushes"] == b["bushes"]
			assert_false(same, ids[i] + " and " + ids[j] + " differ")


func test_a_second_call_gives_the_same_layout() -> void:
	for world_id: String in Worlds.ids():
		for size_id: String in WorldSizes.ids():
			var again: Dictionary = WorldRecipes.layout(world_id, size_id)
			assert_eq(again, _layouts[_key(world_id, size_id)], _key(world_id, size_id))


func test_an_unknown_world_or_size_gives_the_canyon_in_small() -> void:
	var canyon: Dictionary = _layouts["canyon/small"]
	assert_eq(WorldRecipes.layout("nowhere", "large"), canyon)
	assert_eq(WorldRecipes.layout(Worlds.MOON_BASE, "huge"), canyon)


func test_starts_dummies_and_decoration_are_free_and_the_player_starts_at_the_bottom() -> void:
	for key: String in _layouts:
		var layout: Dictionary = _layouts[key]
		var starts: Array[Vector2] = layout["starts"]
		var dummies: Array[Vector2] = layout["dummies"]
		assert_eq(starts.size(), 9, key)
		assert_eq(dummies.size(), 3, key)
		ArenaLayout.use_layout(Worlds.CANYON, key.split("/")[1], layout)
		for i: int in starts.size():
			assert_true(ArenaLayout.is_free(starts[i], 0.4), key + ": start free")
			assert_false(ArenaLayout.in_bush(starts[i]), key + ": start out of the bushes")
			if key != "sky_islands/small":
				assert_true(starts[i].y <= starts[0].y + 0.001, key + ": the player's is lowest")
			for j: int in range(i + 1, starts.size()):
				assert_gte(starts[i].distance_to(starts[j]), 4.0, key + ": starts 4 m apart")
		for dummy: Vector2 in dummies:
			assert_true(ArenaLayout.is_free(dummy, 0.6), key + ": dummy free")
		for spot: Dictionary in layout["decoration"]:
			assert_true(ArenaLayout.is_free(spot["at"], 0.2), key + ": decoration free")


func test_every_start_dummy_and_bush_can_be_reached() -> void:
	for key: String in _layouts:
		var unreachable: Array[String] = []
		for problem: String in WorldLayoutCheck.problems(_layouts[key]):
			if problem.contains("reached"):
				unreachable.append(problem)
		assert_eq(unreachable, [] as Array[String], key)


func test_overtime_leaves_only_the_border_and_frees_every_cover_centre() -> void:
	for key: String in _layouts:
		var layout: Dictionary = _layouts[key]
		ArenaLayout.use_layout(Worlds.CANYON, key.split("/")[1], layout)
		var removed: Dictionary = ArenaLayout.remove_cover()
		assert_eq(ArenaLayout.walls().size(), int(layout["border_count"]), key)
		assert_eq(ArenaLayout.bushes().size(), 0, key)
		for wall: Rect2 in removed["walls"]:
			assert_true(ArenaLayout.is_free(wall.get_center(), 0.4), key + ": a rock centre")
		for bush: Rect2 in removed["bushes"]:
			assert_false(ArenaLayout.in_bush(bush.get_center()), key + ": a bush centre")


func test_team_starts_use_every_point_once_for_one_to_three_people() -> void:
	for key: String in _layouts:
		var layout: Dictionary = _layouts[key]
		ArenaLayout.use_layout(Worlds.CANYON, key.split("/")[1], layout)
		var starts: Array[Vector2] = layout["starts"]
		for humans: int in range(1, 4):
			var team: Array[Vector2] = ArenaLayout.team_starts(humans)
			assert_eq(team.size(), starts.size(), key)
			for point: Vector2 in starts:
				assert_eq(team.count(point), 1, key + ": " + str(humans) + " people")
			if humans == 1:
				assert_eq(team[0], starts[0], key)
