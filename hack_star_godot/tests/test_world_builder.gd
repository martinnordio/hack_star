extends GutTest
## The generic world builder (spec 18, Step 5, S4, S5, S6, D6, D7), proven with Jungle Ruins in
## three sizes: one body per wall, the floor, plants only on bush patches, props off the start
## points, shared materials, overtime `break_cover`, a match and the Training arena start in it, and
## `C` changes nothing. Headless tests cannot render, so the look is checked by structure.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const WORLD: String = Worlds.JUNGLE_RUINS
## What a built world may hold at most: the measured Large Jungle Ruins (163 meshes, 237 nodes,
## 459 MultiMesh instances, walls included) with a little room.
const MAX_MESHES: int = 200
const MAX_NODES: int = 300
const MAX_MULTIMESH_INSTANCES: int = 600
## The worlds the builder draws in more than one size.
const WORLDS: Array[String] = [
	Worlds.JUNGLE_RUINS,
	Worlds.NEON_DOCKS,
	Worlds.SKY_ISLANDS,
	Worlds.LAVA_FORGE,
	Worlds.CRYSTAL_CAVES,
	Worlds.MINI_CITY,
	Worlds.KATA_JUNGLE,
	Worlds.CANDY_FACTORY,
	Worlds.ROBOT_WORKSHOP,
	Worlds.PIRATE_COVE,
	Worlds.MOON_BASE,
	Worlds.DESERT_OASIS,
]


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	GameState.reset()


## Every world and size the generic builder draws (Sky Islands in Small is the baked scene).
func _cases() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for built: Dictionary in Worlds.BUILT:
		var baked: bool = built["world"] == Worlds.SKY_ISLANDS and built["size"] == WorldSizes.SMALL
		if WorldStyles.has_style(built["world"]) and not baked:
			result.append(built)
	return result


## The sizes of a world the builder draws, smallest first.
func _sizes(world_id: String) -> Array[String]:
	var result: Array[String] = []
	for built: Dictionary in _cases():
		if built["world"] == world_id:
			result.append(built["size"])
	return result


func _case_arena(built: Dictionary) -> Arena:
	return _arena(built["size"], ARENA_SCENE, false, built["world"])


func _arena(
	size_id: String,
	scene: PackedScene = ARENA_SCENE,
	training: bool = false,
	world_id: String = WORLD
) -> Arena:
	GameState.world = world_id
	GameState.world_size = size_id
	var arena: Arena = scene.instantiate()
	arena.read_player_input = false
	arena.training = training
	add_child_autofree(arena)
	return arena


func _meshes(parent: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	for child: Node in parent.get_children():
		if child is MeshInstance3D:
			result.append(child)
		result.append_array(_meshes(child))
	return result


func _nodes(parent: Node) -> int:
	var count: int = 1
	for child: Node in parent.get_children():
		count += _nodes(child)
	return count


func _instances(parent: Node, node_name: String) -> int:
	return (parent.get_node(node_name) as MultiMeshInstance3D).multimesh.instance_count


func _visible_transforms(instances: MultiMeshInstance3D) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for at: Transform3D in instances.get_meta("transforms"):
		if at.basis != Basis.from_scale(Vector3.ZERO):
			result.append(Vector2(at.origin.x, at.origin.z))
	return result


func _count(parent: Node, prefix: String) -> int:
	var count: int = 0
	for child: Node in parent.get_children():
		if String(child.name).begins_with(prefix):
			count += 1
	return count


func test_the_world_replaces_the_canyon_and_is_found_by_the_arena() -> void:
	for built: Dictionary in _cases():
		var arena: Arena = _case_arena(built)
		assert_false(arena.has_node("Canyon"), "%s" % [built])
		assert_true(arena.world() is WorldBuilder, "%s" % [built])
		assert_eq(arena.world().name, &"World")
		assert_eq(ArenaLayout.world(), built["world"])
		assert_eq(ArenaLayout.size_id(), built["size"])


func test_one_body_per_wall_and_a_floor_of_the_size_at_every_size() -> void:
	for built: Dictionary in _cases():
		var size_id: String = "%s %s" % [built["world"], built["size"]]
		var arena: Arena = _case_arena(built)
		var world: Node3D = arena.world()
		var size: Vector2 = WorldSizes.size_of(built["size"])
		var walls: Node = arena.get_node("Walls")
		assert_eq(walls.get_child_count(), ArenaLayout.walls().size(), size_id)
		assert_eq(_count(walls, "Border"), ArenaLayout.border_count(), size_id)
		for index: int in ArenaLayout.walls().size():
			var body: StaticBody3D = walls.get_child(index)
			var rect: Rect2 = ArenaLayout.walls()[index]
			assert_eq(Vector2(body.position.x, body.position.z), rect.get_center(), "%d" % index)
			var shape: BoxShape3D = (body.get_node("Collision") as CollisionShape3D).shape
			assert_eq(
				Vector2(shape.size.x, shape.size.z), rect.size, "%s wall %d" % [size_id, index]
			)
			assert_gt(_meshes(body).size(), 1, "%s wall %d is drawn" % [size_id, index])
		var box: BoxShape3D = (arena.get_node("Floor/Collision") as CollisionShape3D).shape
		assert_eq(box.size, Vector3(size.x, WorldBuilder.FLOOR_THICKNESS, size.y), size_id)
		assert_eq(_instances(world, "GroundTiles"), int(size.x / 2.0) * int(size.y / 2.0), size_id)
		assert_eq(_count(world, "BushGround"), ArenaLayout.bushes().size(), size_id)
		assert_eq(world.get_node("Decoration").get_child_count(), ArenaLayout.decoration().size())
		assert_eq(world.get_node("Corners").get_child_count(), 2, "two lanterns on the far corners")
		var outside: PlaneMesh = (world.get_node("Outside") as MeshInstance3D).mesh
		assert_gte(outside.size.x, 90.0, "%s outside plane" % size_id)


func test_a_bigger_world_has_more_cover_plants_and_scenery() -> void:
	for world_id: String in WORLDS:
		var sizes: Array[String] = _sizes(world_id)
		var first: Node3D = _arena(sizes[0], ARENA_SCENE, false, world_id).world()
		var scenery: String = (
			WorldProps.outside_parts(WorldStyles.style(world_id)["outside"])[0]["name"]
		)
		for size_id: String in sizes.slice(1):
			var bigger: Node3D = _arena(size_id, ARENA_SCENE, false, world_id).world()
			var label: String = "%s %s" % [world_id, size_id]
			assert_gt(_instances(bigger, "Plants"), _instances(first, "Plants"), label)
			assert_gt(_instances(bigger, scenery), _instances(first, scenery), label)
			assert_gt(_instances(bigger, "GroundTiles"), _instances(first, "GroundTiles"), label)
	var jungle: Node3D = _arena(WorldSizes.LARGE).world()
	assert_eq(_instances(jungle, "OutsideTrunks"), _instances(jungle, "OutsideCrowns"))


func test_plants_stand_only_on_bush_patches() -> void:
	for built: Dictionary in _cases():
		var size_id: String = "%s %s" % [built["world"], built["size"]]
		var world: Node3D = _case_arena(built).world()
		var plants: Array[Vector2] = _visible_transforms(world.get_node("Plants"))
		assert_eq(_instances(world, "Plants"), plants.size())
		assert_gt(plants.size(), 0, size_id)
		for at: Vector2 in plants:
			assert_true(
				ArenaLayout.inside_any(at, ArenaLayout.bushes(), 0.0), "%s %s" % [size_id, at]
			)


func test_nothing_is_drawn_on_a_start_point_or_a_dummy() -> void:
	for built: Dictionary in _cases():
		var size_id: String = "%s %s" % [built["world"], built["size"]]
		var world: Node3D = _case_arena(built).world()
		var spots: Array[Vector2] = []
		spots.append_array(ArenaLayout.starts())
		spots.append_array(ArenaLayout.dummies())
		var drawn: Array[Node3D] = []
		for holder: String in ["Decoration", "Corners"]:
			for item: Node in world.get_node(holder).get_children():
				drawn.append(item)
		assert_eq(drawn.size(), ArenaLayout.decoration().size() + 2)
		for item: Node3D in drawn:
			var at: Vector2 = Vector2(item.position.x, item.position.z)
			for spot: Vector2 in spots:
				assert_gt(at.distance_to(spot), 0.8, "%s %s near %s" % [size_id, item.name, spot])
		for at: Vector2 in _visible_transforms(world.get_node("Plants")):
			for spot: Vector2 in spots:
				assert_gt(at.distance_to(spot), 0.4, "%s plant near %s" % [size_id, spot])
		for rect: Rect2 in ArenaLayout.walls().slice(ArenaLayout.border_count()):
			for spot: Vector2 in spots:
				assert_false(rect.grow(0.4).has_point(spot), "%s block on %s" % [size_id, spot])


func test_the_decoration_and_props_are_made_of_two_to_five_meshes() -> void:
	var holder: Node3D = Node3D.new()
	add_child_autofree(holder)
	for kind: String in WorldStyles.PROP_KINDS:
		var item: Node3D = WorldProps.build(kind, WorldStyles.style(WORLD), holder)
		var count: int = _meshes(item).size()
		assert_between(count, 2, 5, kind)
		for mesh: MeshInstance3D in _meshes(item):
			assert_not_null(mesh.material_override, "%s %s has a material" % [kind, mesh.name])
			assert_true(WorldStyles.ROLES.has(mesh.get_meta("role")), "%s %s" % [kind, mesh.name])
	for built: Dictionary in _cases():
		var style: Dictionary = WorldStyles.style(built["world"])
		var world: Node3D = _case_arena(built).world()
		for index: int in ArenaLayout.decoration().size():
			var kind: String = ArenaLayout.decoration()[index]["kind"]
			var prop: String = style["decoration"][kind]
			var item: Node3D = world.get_node("Decoration").get_child(index)
			var expected: int = WorldProps.build(prop, style, holder).get_child_count()
			assert_eq(item.get_child_count(), expected, "%s %s" % [built, kind])


func test_the_materials_are_shared_by_role() -> void:
	for world_id: String in WORLDS:
		_check_shared_materials(_arena(WorldSizes.LARGE, ARENA_SCENE, false, world_id).world())


func _check_shared_materials(world: Node3D) -> void:
	var by_role: Dictionary = {}
	for mesh: MeshInstance3D in _meshes(world):
		var key: String = (
			"%s/%s" % [mesh.get_meta("role"), mesh.material_override.next_pass != null]
		)
		if by_role.has(key):
			assert_same(mesh.material_override, by_role[key], "%s %s" % [key, mesh.name])
		by_role[key] = mesh.material_override
	for mesh: MeshInstance3D in _meshes(world):
		assert_true(
			ToonMaterials.is_toon(mesh.material_override), "%s is a toon material" % mesh.name
		)
	assert_gt(by_role.size(), 6, "many colour roles are in use")


func test_the_budget_of_every_size() -> void:
	var meshes: Dictionary = {}
	for built: Dictionary in _cases():
		var label: String = "%s %s" % [built["world"], built["size"]]
		var world: Node3D = _case_arena(built).world()
		var multi: int = 0
		for child: Node in world.get_children():
			if child is MultiMeshInstance3D:
				multi += (child as MultiMeshInstance3D).multimesh.instance_count
		var walls: Node = world.get_parent().get_node("Walls")
		var count: int = _meshes(world).size() + _meshes(walls).size()
		meshes[label] = count
		assert_lt(count, MAX_MESHES, "%s meshes" % label)
		assert_lt(_nodes(world) + _nodes(walls), MAX_NODES, "%s nodes" % label)
		assert_lt(multi, MAX_MULTIMESH_INSTANCES, "%s instances" % label)
	for world_id: String in WORLDS:
		var sizes: Array[String] = _sizes(world_id)
		var smallest: int = meshes["%s %s" % [world_id, sizes[0]]]
		var largest: int = meshes["%s %s" % [world_id, sizes[-1]]]
		assert_gt(largest, smallest, "%s: a Large world has more pieces" % world_id)


func test_the_world_lights_the_arena_with_its_own_light() -> void:
	GameState.light_preset = LightPresets.CLASSIC
	for world_id: String in WORLDS:
		var arena: Arena = _arena(_sizes(world_id)[0], ARENA_SCENE, false, world_id)
		var light: Dictionary = WorldStyles.style(world_id)["light"]
		var environment: Environment = (
			(arena.get_node("WorldEnvironment") as WorldEnvironment).environment
		)
		assert_eq(environment.ambient_light_color, light["ambient"], world_id)
		assert_eq((arena.get_node("Sun") as DirectionalLight3D).light_color, light["sun"], world_id)
		assert_eq(environment.glow_enabled, light["glow"], world_id)


func test_overtime_breaks_every_rock_and_hides_what_stood_on_the_cover() -> void:
	for built: Dictionary in _cases():
		var size_id: String = "%s %s" % [built["world"], built["size"]]
		var arena: Arena = _case_arena(built)
		var world: WorldBuilder = arena.world()
		var walls: Node = arena.get_node("Walls")
		var rocks: int = ArenaLayout.walls().size() - ArenaLayout.border_count()
		assert_gt(_count(walls, "Rock"), 0)
		var visible_plants: int = _visible_transforms(world.get_node("Plants")).size()
		var covered: Array[Rect2] = []
		covered.assign(ArenaLayout.walls().slice(ArenaLayout.border_count()))
		covered.append_array(ArenaLayout.bushes())
		var on_cover: Array[bool] = []
		for item: Node3D in world.get_node("Decoration").get_children():
			var at: Vector2 = Vector2(item.position.x, item.position.z)
			on_cover.append(ArenaLayout.inside_any(at, covered, 0.2))
		arena.break_cover()
		assert_eq(
			walls.get_child_count(), ArenaLayout.border_count(), "%s: only the border" % size_id
		)
		assert_eq(_count(walls, "Rock"), 0, "%s: %d rocks freed" % [size_id, rocks])
		assert_eq(_count(world, "BushGround"), 0, "%s: bush ground gone" % size_id)
		assert_eq(
			_visible_transforms(world.get_node("Plants")).size(), 0, "%s: plants hidden" % size_id
		)
		assert_gt(visible_plants, 0)
		assert_eq(world.get_node("Decoration").get_child_count(), ArenaLayout.decoration().size())
		for index: int in on_cover.size():
			var item: Node3D = world.get_node("Decoration").get_child(index)
			assert_eq(
				item.visible, not on_cover[index], "%s shown unless it stood on cover" % item.name
			)
		assert_eq(world.get_node("Corners").get_child_count(), 2, "the corners stay")
		assert_true(world.get_node("Outside").is_inside_tree(), "the outside stays")
		assert_eq(ArenaLayout.walls().size(), ArenaLayout.border_count(), "the layout is open")
		await wait_physics_frames(2)


func test_a_second_break_cover_does_nothing() -> void:
	for world_id: String in WORLDS:
		var arena: Arena = _arena(WorldSizes.MEDIUM, ARENA_SCENE, false, world_id)
		var world: WorldBuilder = arena.world()
		var removed: Dictionary = ArenaLayout.remove_cover()
		world.break_cover(removed, arena.get_node("Effects"))
		var children: int = world.get_child_count()
		var plants: Array[Vector2] = _visible_transforms(world.get_node("Plants"))
		world.break_cover(removed, arena.get_node("Effects"))
		arena.break_cover()
		arena.break_cover()
		assert_eq(world.get_child_count(), children, world_id)
		assert_eq(_visible_transforms(world.get_node("Plants")), plants, world_id)
		assert_eq(arena.get_node("Walls").get_child_count(), ArenaLayout.border_count(), world_id)


func test_break_cover_hides_a_prop_on_a_removed_rect() -> void:
	var arena: Arena = _arena(WorldSizes.SMALL)
	var world: WorldBuilder = arena.world()
	var item: Node3D = world.get_node("Decoration").get_child(0)
	var at: Vector2 = Vector2(item.position.x, item.position.z)
	world.break_cover({"walls": [Rect2(at - Vector2.ONE, Vector2(2, 2))], "bushes": []}, null)
	assert_false(item.visible)
	assert_true(world.get_node("Decoration").get_child(1).visible)


func test_a_match_and_the_training_arena_start_in_the_world() -> void:
	var played: Arena = _arena(WorldSizes.LARGE, MATCH_SCENE)
	assert_true(played.world() is WorldBuilder)
	var start: Vector2 = ArenaLayout.start()
	assert_eq(
		Vector2(played.get_node("Fighter").position.x, played.get_node("Fighter").position.z), start
	)
	var training: Arena = _arena(WorldSizes.SMALL, ARENA_SCENE, true)
	assert_true(training.world() is WorldBuilder)
	assert_eq(training.get_node("Dummies").get_child_count(), ArenaLayout.dummies().size())
	for index: int in ArenaLayout.dummies().size():
		var dummy: Node3D = training.get_node("Dummies").get_child(index)
		assert_eq(Vector2(dummy.position.x, dummy.position.z), ArenaLayout.dummies()[index])


func test_c_changes_nothing_in_a_world_without_variations() -> void:
	for built: Dictionary in _cases():
		var arena: Arena = _case_arena(built)
		var world: WorldBuilder = arena.world()
		assert_false(world.has_method("apply_variation"), "%s" % [built])
		var before: String = GameState.colour_variation
		var material: Material = (world.get_node("Outside") as MeshInstance3D).material_override
		arena.set_colour_variation(ColourVariations.next(before))
		assert_eq(GameState.colour_variation, before, "the choice is not changed")
		assert_same((world.get_node("Outside") as MeshInstance3D).material_override, material)


func test_each_world_draws_its_own_cover_shape() -> void:
	var marks: Dictionary = {
		Worlds.LAVA_FORGE: "Chimney",
		Worlds.CRYSTAL_CAVES: "SpireA",
		Worlds.MINI_CITY: "Windows",
		Worlds.KATA_JUNGLE: "StalkA",
		Worlds.CANDY_FACTORY: "Gumdrop",
		Worlds.ROBOT_WORKSHOP: "Hazard",
		Worlds.PIRATE_COVE: "Port",
		Worlds.MOON_BASE: "Dome",
		Worlds.DESERT_OASIS: "Carving",
	}
	for world_id: String in marks:
		var walls: Node = _arena(WorldSizes.SMALL, ARENA_SCENE, false, world_id).get_node("Walls")
		var rock: Node = walls.get_child(ArenaLayout.border_count())
		assert_true(rock.has_node(String(marks[world_id])), "%s: %s" % [world_id, marks[world_id]])


func test_the_canyon_and_sky_islands_still_have_their_own_scenes() -> void:
	GameState.world = Worlds.CANYON
	GameState.world_size = WorldSizes.MEDIUM
	var canyon: Arena = ARENA_SCENE.instantiate()
	add_child_autofree(canyon)
	assert_true(canyon.world() is Canyon)
	GameState.world = Worlds.SKY_ISLANDS
	GameState.world_size = WorldSizes.SMALL
	var isles: Arena = ARENA_SCENE.instantiate()
	add_child_autofree(isles)
	assert_true(isles.world() is GlimmerIsles)
	assert_true(isles.world().has_method("apply_variation"), "Sky Islands Small has its variations")
	GameState.world_size = WorldSizes.MEDIUM
	var bigger: Arena = ARENA_SCENE.instantiate()
	add_child_autofree(bigger)
	assert_true(bigger.world() is WorldBuilder, "Sky Islands Medium is drawn by the builder")
	assert_false(bigger.has_node("GlimmerIsles"))
