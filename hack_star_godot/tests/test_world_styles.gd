extends GutTest
## The styles of the worlds drawn by `WorldBuilder` (spec 18, Step 5, S4, D6): every built style is
## complete, `missing` finds what is lacking, the ground patterns, and the palettes of the built
## worlds are visibly different from each other and from Canyon's and Sky Islands'.


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	GameState.reset()


func _distance(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func test_every_style_is_complete() -> void:
	assert_gt(WorldStyles.ids().size(), 0)
	for world_id: String in WorldStyles.ids():
		var style: Dictionary = WorldStyles.style(world_id)
		assert_eq(style["id"], world_id)
		assert_eq(WorldStyles.missing(style), [] as Array[String], world_id)
		assert_lte((style["props"] as Array).size(), WorldStyles.MAX_PROPS, world_id)


func test_every_built_world_has_a_scene_or_a_style() -> void:
	for built: Dictionary in Worlds.BUILT:
		var hand_built: bool = (
			built["world"] == Worlds.CANYON
			or (built["world"] == Worlds.SKY_ISLANDS and built["size"] == WorldSizes.SMALL)
		)
		assert_true(hand_built or WorldStyles.has_style(built["world"]), "%s" % [built])


func test_missing_finds_each_kind_of_lack() -> void:
	var good: Dictionary = WorldStyles.style(Worlds.JUNGLE_RUINS)
	var no_key: Dictionary = good.duplicate(true)
	no_key.erase("props")
	assert_eq(WorldStyles.missing(no_key), ["props"] as Array[String])
	var no_role: Dictionary = good.duplicate(true)
	no_role["colors"].erase("accent_2")
	assert_eq(WorldStyles.missing(no_role), ["colors.accent_2"] as Array[String])
	var no_light: Dictionary = good.duplicate(true)
	no_light["light"].erase("sun")
	assert_eq(WorldStyles.missing(no_light), ["light.sun"] as Array[String])
	var bad_shape: Dictionary = good.duplicate(true)
	bad_shape["block_shape"] = "pyramid"
	bad_shape["ground_pattern"] = "waves"
	assert_eq(WorldStyles.missing(bad_shape).size(), 2)
	var bad_prop: Dictionary = good.duplicate(true)
	bad_prop["props"] = ["unicorn"]
	assert_gt(WorldStyles.missing(bad_prop).size(), 0, "a prop outside the catalogue")
	var unmapped: Dictionary = good.duplicate(true)
	unmapped["decoration"].erase("vine")
	assert_eq(WorldStyles.missing(unmapped), ["decoration.vine"] as Array[String])


func test_the_ground_patterns() -> void:
	assert_eq(WorldStyles.tile_role("plain", 3, 4, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("checker", 0, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("checker", 1, 0, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("checker", 1, 1, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("stripes", 1, 5, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("stripes", 2, 5, 10, 13), "ground")
	# Rings: the middle tiles (ring 0) are one shade, the next ring the other.
	assert_eq(WorldStyles.tile_role("rings", 4, 6, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("rings", 3, 6, 10, 13), "ground_alt")
	# Streets: one tile wide, every fifth column and row.
	assert_eq(WorldStyles.tile_role("streets", 0, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("streets", 2, 0, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("streets", 0, 7, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("streets", 7, 7, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("streets", 3, 4, 10, 13), "ground")
	# Planks: two tiles long, the next row the other shade.
	assert_eq(WorldStyles.tile_role("planks", 0, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("planks", 1, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("planks", 2, 0, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("planks", 0, 1, 10, 13), "ground_alt")
	# Conveyor: diagonal bands two tiles wide.
	assert_eq(WorldStyles.tile_role("conveyor", 0, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("conveyor", 1, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("conveyor", 2, 0, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("conveyor", 1, 2, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("conveyor", 3, 3, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("conveyor", 4, 4, 10, 13), "ground")
	# Plates: 3 × 3 tiles in a checker.
	assert_eq(WorldStyles.tile_role("plates", 2, 2, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("plates", 3, 2, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("plates", 3, 3, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("plates", 0, 3, 10, 13), "ground_alt")
	# Speckle: every fifth tile, scattered.
	assert_eq(WorldStyles.tile_role("speckle", 0, 0, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("speckle", 1, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("speckle", 1, 1, 10, 13), "ground_alt")
	# Dunes: broad diagonal waves, three tiles wide.
	assert_eq(WorldStyles.tile_role("dunes", 0, 0, 10, 13), "ground")
	assert_eq(WorldStyles.tile_role("dunes", 3, 0, 10, 13), "ground_alt")
	assert_eq(WorldStyles.tile_role("dunes", 0, 6, 10, 13), "ground_alt")
	assert_eq(
		WorldStyles.tile_role("rings", 0, 0, 10, 13), WorldStyles.tile_role("rings", 9, 12, 10, 13)
	)


func test_the_palettes_are_visibly_different() -> void:
	var canyon_ground: Color = CanyonLooks.color("sand", ColourVariations.ORIGINAL)
	var canyon_wall: Color = CanyonLooks.color("rock", ColourVariations.ORIGINAL)
	var sky_ground: Color = GlimmerLooks.color("ground")
	var sky_wall: Color = GlimmerLooks.color("border")
	# The limit is set from how far Canyon and Sky Islands are from each other.
	var ground_limit: float = _distance(canyon_ground, sky_ground) / 2.0
	var wall_limit: float = _distance(canyon_wall, sky_wall) / 2.0
	assert_gt(ground_limit, 0.1, "the measured distance is a real one")
	var palettes: Array[Dictionary] = [
		{"id": "canyon", "ground": canyon_ground, "wall": canyon_wall},
		{"id": "sky_islands", "ground": sky_ground, "wall": sky_wall},
	]
	for world_id: String in WorldStyles.ids():
		var style: Dictionary = WorldStyles.style(world_id)
		(
			palettes
			. append(
				{
					"id": world_id,
					"ground": WorldLooks.color(style, "ground"),
					"wall": WorldLooks.color(style, "border"),
				}
			)
		)
	for first: int in palettes.size():
		for second: int in range(first + 1, palettes.size()):
			var a: Dictionary = palettes[first]
			var b: Dictionary = palettes[second]
			var label: String = "%s and %s" % [a["id"], b["id"]]
			if a["id"] == b["id"]:
				continue  # Sky Islands in Medium and Large is Sky Islands in Small, in the same palette
			assert_gt(_distance(a["ground"], b["ground"]), ground_limit, "ground of " + label)
			assert_gt(_distance(a["wall"], b["wall"]), wall_limit, "wall of " + label)


func test_no_two_worlds_share_the_same_block_plant_and_ground_shapes() -> void:
	var seen: Dictionary = {}
	for world_id: String in WorldStyles.ids():
		var style: Dictionary = WorldStyles.style(world_id)
		var key: String = (
			"%s/%s/%s" % [style["block_shape"], style["plant_shape"], style["ground_pattern"]]
		)
		assert_false(seen.has(key), "%s and %s look alike (%s)" % [world_id, seen.get(key), key])
		seen[key] = world_id


func test_the_looks_share_one_material_per_role_and_world() -> void:
	var style: Dictionary = WorldStyles.style(Worlds.JUNGLE_RUINS)
	assert_same(WorldLooks.material(style, "block"), WorldLooks.material(style, "block"))
	assert_not_same(WorldLooks.material(style, "block"), WorldLooks.material(style, "block", false))
	assert_not_same(WorldLooks.material(style, "block"), WorldLooks.material(style, "border"))
	assert_eq(
		WorldLooks.material(style, "block").get_shader_parameter("albedo"),
		WorldLooks.color(style, "block")
	)
	assert_eq(WorldLooks.material(style, "block").next_pass, ToonMaterials.outline(), "outlined")
	assert_null(WorldLooks.material(style, "ground", false).next_pass, "the ground has no outline")
	assert_gt(
		float(WorldLooks.material(style, "accent_3").get_shader_parameter("emission_energy")), 0.0
	)
	assert_eq(
		float(WorldLooks.material(style, "block").get_shader_parameter("emission_energy")), 0.0
	)
