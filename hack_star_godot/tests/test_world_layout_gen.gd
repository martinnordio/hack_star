extends GutTest
## The layout checker and generator (spec 18, Step 2, D4, D5, S5, S6): `WorldLayoutCheck` finds
## every kind of problem, `WorldLayoutGen` makes valid, repeatable layouts of the right size and
## cover for three patterns, and `ArenaLayout.use_layout` makes one active.

const RECIPES: Dictionary = {
	"scatter":
	{
		"seed": 11,
		"pattern": "scatter",
		"rocks": 7,
		"bushes": 4,
		"rock_size": Vector2(3.0, 1.5),
		"decoration": ["crate", "rock", "bones"],
	},
	"lanes":
	{
		"seed": 22,
		"pattern": "lanes",
		"rocks": 6,
		"bushes": 4,
		"rock_size": Vector2(3.5, 1.5),
		"decoration": ["crate"],
	},
	"ring":
	{
		"seed": 33,
		"pattern": "ring",
		"rocks": 7,
		"bushes": 4,
		"rock_size": Vector2(3.0, 1.5),
		"decoration": ["rock", "skull"],
	},
}

var _layouts: Dictionary = {}


func before_all() -> void:
	for pattern: String in RECIPES:
		for size_id: String in WorldSizes.ids():
			_layouts[pattern + "/" + size_id] = WorldLayoutGen.generate(RECIPES[pattern], size_id)


func after_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func _canyon() -> Dictionary:
	var walls: Array[Rect2] = ArenaLayout.WALLS.duplicate()
	var bushes: Array[Rect2] = ArenaLayout.BUSHES.duplicate()
	var decoration: Array[Dictionary] = ArenaLayout.DECORATION.duplicate()
	var dummies: Array[Vector2] = ArenaLayout.DUMMIES.duplicate()
	var starts: Array[Vector2] = ArenaLayout.STARTS.duplicate()
	return {
		"size": ArenaLayout.SIZE,
		"walls": walls,
		"border_count": ArenaLayout.BORDER_COUNT,
		"bushes": bushes,
		"decoration": decoration,
		"dummies": dummies,
		"starts": starts,
	}


func _has_problem(layout: Dictionary, text: String) -> bool:
	for problem: String in WorldLayoutCheck.problems(layout):
		if problem.contains(text):
			return true
	return false


func test_real_layouts_have_no_problems_and_a_missing_key_is_named() -> void:
	assert_eq(WorldLayoutCheck.problems(_canyon()), [] as Array[String])
	var walls: Array[Rect2] = GlimmerIslesLayout.WALLS.duplicate()
	var bushes: Array[Rect2] = GlimmerIslesLayout.BUSHES.duplicate()
	var decoration: Array[Dictionary] = GlimmerIslesLayout.DECORATION.duplicate()
	var dummies: Array[Vector2] = GlimmerIslesLayout.DUMMIES.duplicate()
	var starts: Array[Vector2] = GlimmerIslesLayout.STARTS.duplicate()
	var sky: Dictionary = {
		"size": ArenaLayout.SIZE,
		"walls": walls,
		"border_count": GlimmerIslesLayout.BORDER_COUNT,
		"bushes": bushes,
		"decoration": decoration,
		"dummies": dummies,
		"starts": starts,
	}
	assert_eq(WorldLayoutCheck.problems(sky), [] as Array[String])
	var layout: Dictionary = _canyon()
	layout.erase("dummies")
	assert_true(_has_problem(layout, "missing dummies"), "a missing key is named")


func test_the_checker_finds_cover_outside_overlapping_or_touching() -> void:
	var outside: Dictionary = _canyon()
	var walls: Array[Rect2] = outside["walls"]
	walls.append(Rect2(8.0, 10.0, 3.0, 1.5))
	assert_true(_has_problem(outside, "outside the arena"), "a rock over the edge")
	var overlap: Dictionary = _canyon()
	walls = overlap["walls"]
	walls.append(Rect2(-5.5, 5.5, 3.0, 1.5))
	assert_true(_has_problem(overlap, "overlap"), "two rocks over each other")
	var touching: Dictionary = _canyon()
	var bushes: Array[Rect2] = touching["bushes"]
	bushes.append(Rect2(-6.5, 6.5, 3.0, 2.0))
	assert_true(_has_problem(touching, "touches wall"), "a bush against a rock")
	var twin: Dictionary = _canyon()
	bushes = twin["bushes"]
	bushes.append(Rect2(-8.0, 2.0, 3.0, 2.5))
	assert_true(_has_problem(twin, "bushes 0 and 4 overlap"), "two bushes over each other")


func test_the_checker_finds_starts_dummies_and_decoration_that_are_not_free() -> void:
	var layout: Dictionary = _canyon()
	var starts: Array[Vector2] = layout["starts"]
	starts[2] = Vector2(-5.0, 5.7)
	assert_true(_has_problem(layout, "start 2 is not free"), "a start in a rock")
	layout = _canyon()
	starts = layout["starts"]
	starts[3] = Vector2(-7.0, 2.5)
	assert_true(_has_problem(layout, "start 3 is in a bush"), "a start in a bush")
	layout = _canyon()
	starts = layout["starts"]
	starts[4] = Vector2(-3.0, 2.5)
	assert_true(_has_problem(layout, "closer than 4 m"), "two starts too near")
	layout = _canyon()
	var dummies: Array[Vector2] = layout["dummies"]
	dummies[0] = Vector2(0.0, 0.0)
	assert_true(_has_problem(layout, "dummy 0 is not free"), "a dummy in a rock")
	layout = _canyon()
	var decoration: Array[Dictionary] = layout["decoration"]
	decoration[0] = {"kind": "crate", "at": Vector2(0.0, 0.0)}
	assert_true(_has_problem(layout, "decoration 0 is not free"), "decoration in a rock")


func test_the_checker_finds_places_that_cannot_be_walked_to() -> void:
	var closed: Dictionary = _canyon()
	var walls: Array[Rect2] = closed["walls"]
	walls.append(Rect2(-9.0, 7.5, 3.5, 0.5))
	walls.append(Rect2(-5.5, 7.5, 0.5, 4.5))
	assert_true(_has_problem(closed, "bush 3 cannot be reached"), "a bush shut in")
	var split: Dictionary = _canyon()
	walls = split["walls"]
	walls.append(Rect2(-9.0, -1.0, 18.0, 0.5))
	assert_true(_has_problem(split, "cannot be reached"), "the arena cut in two")
	var blocked: Dictionary = _canyon()
	var starts: Array[Vector2] = blocked["starts"]
	starts[0] = Vector2(0.0, 12.0)
	assert_true(_has_problem(blocked, "player's start"), "the player's start in the border")


func test_ground_ratio_and_cover_count() -> void:
	assert_almost_eq(WorldLayoutCheck.ground_ratio(_canyon()), 1.0, 0.0001)
	assert_eq(WorldLayoutCheck.cover_count(_canyon()), 7 + 4, "7 rocks and 4 bushes")


func test_every_recipe_in_every_size_has_no_problems() -> void:
	for key: String in _layouts:
		assert_eq(WorldLayoutCheck.problems(_layouts[key]), [] as Array[String], key)


func test_the_same_recipe_and_size_give_the_same_layout() -> void:
	for pattern: String in RECIPES:
		for size_id: String in WorldSizes.ids():
			var again: Dictionary = WorldLayoutGen.generate(RECIPES[pattern], size_id)
			assert_eq(again, _layouts[pattern + "/" + size_id], pattern + "/" + size_id)


func test_another_seed_or_size_gives_another_layout() -> void:
	for pattern: String in RECIPES:
		var recipe: Dictionary = RECIPES[pattern].duplicate()
		recipe["seed"] = int(recipe["seed"]) + 1
		var other: Dictionary = WorldLayoutGen.generate(recipe, WorldSizes.SMALL)
		var own: Dictionary = _layouts[pattern + "/small"]
		assert_ne(other["walls"], own["walls"], pattern + " seed")
		assert_ne(_layouts[pattern + "/medium"]["walls"], own["walls"], pattern + " size")
	assert_ne(_layouts["scatter/small"]["walls"], _layouts["lanes/small"]["walls"], "patterns")
	assert_ne(_layouts["scatter/small"]["walls"], _layouts["ring/small"]["walls"], "patterns")
	assert_ne(_layouts["lanes/small"]["walls"], _layouts["ring/small"]["walls"], "patterns")


func test_sizes_have_the_ground_of_d3() -> void:
	for pattern: String in RECIPES:
		var small: Dictionary = _layouts[pattern + "/small"]
		assert_eq(small["size"], WorldSizes.size_of(WorldSizes.SMALL))
		assert_almost_eq(WorldLayoutCheck.ground_ratio(small), 1.0, 0.0001)
		var medium: Dictionary = _layouts[pattern + "/medium"]
		assert_eq(medium["size"], WorldSizes.size_of(WorldSizes.MEDIUM))
		assert_almost_eq(WorldLayoutCheck.ground_ratio(medium), 1.5, 0.06)
		var large: Dictionary = _layouts[pattern + "/large"]
		assert_eq(large["size"], WorldSizes.size_of(WorldSizes.LARGE))
		assert_almost_eq(WorldLayoutCheck.ground_ratio(large), 2.0, 0.06)


func test_cover_is_one_one_and_a_half_and_two_times_the_small_count() -> void:
	for pattern: String in RECIPES:
		var rocks: int = int(RECIPES[pattern]["rocks"])
		var bushes: int = int(RECIPES[pattern]["bushes"])
		var counts: Array[int] = []
		for size_id: String in WorldSizes.ids():
			var layout: Dictionary = _layouts[pattern + "/" + size_id]
			var share: float = WorldSizes.COVER_SHARE[size_id]
			var walls: Array[Rect2] = layout["walls"]
			var layout_bushes: Array[Rect2] = layout["bushes"]
			assert_eq(walls.size() - int(layout["border_count"]), ceili(rocks * share), pattern)
			assert_eq(layout_bushes.size(), ceili(bushes * share), pattern)
			counts.append(WorldLayoutCheck.cover_count(layout))
		assert_true(counts[0] < counts[1] and counts[1] < counts[2], pattern + " grows with size")


func test_nine_starts_and_three_dummies_in_every_size() -> void:
	for key: String in _layouts:
		var layout: Dictionary = _layouts[key]
		var starts: Array[Vector2] = layout["starts"]
		var dummies: Array[Vector2] = layout["dummies"]
		assert_eq(starts.size(), 9, key)
		assert_eq(dummies.size(), 3, key)
	assert_eq(WorldLayoutGen.starts_for(WorldSizes.SMALL), ArenaLayout.STARTS)
	assert_eq(WorldLayoutGen.dummies_for(WorldSizes.SMALL), ArenaLayout.DUMMIES)


func test_the_player_starts_at_the_bottom_and_starts_follow_the_size() -> void:
	for size_id: String in WorldSizes.ids():
		var starts: Array[Vector2] = WorldLayoutGen.starts_for(size_id)
		var bounds: Rect2 = Rect2(-WorldSizes.size_of(size_id) / 2.0, WorldSizes.size_of(size_id))
		for start: Vector2 in starts:
			assert_true(start.y <= starts[0].y + 0.001, size_id + ": the player's is bottom-most")
			assert_true(bounds.grow(-1.0).has_point(start), size_id + ": inside the border")
	assert_gt(WorldLayoutGen.starts_for(WorldSizes.LARGE)[1].y, -19.0)
	assert_lt(
		WorldLayoutGen.starts_for(WorldSizes.LARGE)[1].y, WorldLayoutGen.starts_for("small")[1].y
	)


func test_the_border_is_the_canyons_scaled() -> void:
	var canyon: Array[Rect2] = ArenaLayout.WALLS.slice(0, ArenaLayout.BORDER_COUNT)
	assert_eq(WorldLayoutGen.border(ArenaLayout.SIZE), canyon)
	var border: Array[Rect2] = WorldLayoutGen.border(WorldSizes.size_of(WorldSizes.LARGE))
	assert_eq(border.size(), 4)
	assert_eq(border[0], Rect2(-14.0, -19.0, 28.0, 1.0))
	assert_eq(border[3], Rect2(13.0, -18.0, 1.0, 36.0))


func test_an_unknown_size_gives_small_and_no_recipe_gives_only_the_border() -> void:
	var small: Dictionary = WorldLayoutGen.generate(RECIPES["scatter"], "huge")
	assert_eq(small, _layouts["scatter/small"])
	var empty: Dictionary = WorldLayoutGen.generate({}, WorldSizes.MEDIUM)
	assert_eq(WorldLayoutCheck.problems(empty), [] as Array[String])
	assert_eq(WorldLayoutCheck.cover_count(empty), 0)


func test_an_impossible_recipe_loses_pieces_but_stays_valid() -> void:
	var recipe: Dictionary = {"seed": 5, "pattern": "scatter", "rocks": 25, "bushes": 4}
	var layout: Dictionary = WorldLayoutGen.generate(recipe, WorldSizes.SMALL)
	assert_eq(WorldLayoutCheck.problems(layout), [] as Array[String])
	assert_lt(WorldLayoutCheck.cover_count(layout), 29, "fewer pieces than asked for")


func test_use_layout_makes_a_generated_layout_active() -> void:
	var layout: Dictionary = _layouts["lanes/large"]
	ArenaLayout.use_layout(Worlds.CANYON, WorldSizes.LARGE, layout)
	assert_eq(ArenaLayout.size_id(), WorldSizes.LARGE)
	assert_eq(ArenaLayout.size(), WorldSizes.size_of(WorldSizes.LARGE))
	assert_eq(ArenaLayout.walls(), layout["walls"])
	assert_eq(ArenaLayout.bushes(), layout["bushes"])
	assert_eq(ArenaLayout.decoration(), layout["decoration"])
	assert_eq(ArenaLayout.dummies(), layout["dummies"])
	assert_eq(ArenaLayout.starts(), layout["starts"])
	assert_eq(ArenaLayout.border_count(), 4)
	assert_eq(ArenaLayout.bounds(), Rect2(-14.0, -19.0, 28.0, 38.0))
	assert_true(ArenaLayout.is_free(ArenaLayout.start(), 0.4))
	ArenaLayout.use(Worlds.CANYON)
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS, "use puts the canyon back")
	assert_eq((layout["walls"] as Array[Rect2]).size(), 4 + 12, "the layout itself is not changed")


func test_use_layout_with_an_unknown_size_or_a_missing_key_gives_the_canyon() -> void:
	ArenaLayout.use_layout(Worlds.CANYON, "huge", _layouts["scatter/small"])
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS)
	var broken: Dictionary = _layouts["scatter/medium"].duplicate()
	broken.erase("starts")
	ArenaLayout.use_layout(Worlds.CANYON, WorldSizes.MEDIUM, broken)
	assert_eq(ArenaLayout.size_id(), WorldSizes.SMALL)
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS)


func test_remove_cover_leaves_only_the_border_and_frees_every_cover_centre() -> void:
	for key: String in _layouts:
		var layout: Dictionary = _layouts[key]
		var size_id: String = key.split("/")[1]
		ArenaLayout.use_layout(Worlds.CANYON, size_id, layout)
		var removed: Dictionary = ArenaLayout.remove_cover()
		assert_eq(ArenaLayout.walls().size(), 4, key)
		assert_eq(ArenaLayout.bushes().size(), 0, key)
		for wall: Rect2 in removed["walls"]:
			assert_true(ArenaLayout.is_free(wall.get_center(), 0.4), key + ": a rock centre")
		for bush: Rect2 in removed["bushes"]:
			assert_false(ArenaLayout.in_bush(bush.get_center()), key + ": a bush centre")
		assert_eq((layout["walls"] as Array[Rect2]).size() - 4, (removed["walls"] as Array).size())
