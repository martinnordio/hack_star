extends GutTest
## The canyon in Small, Medium and Large (spec 18, Step 4, S2, S5, S6): the scenery is built from
## the active layout at every size, Small stays as it was, Overview fits a Large arena at the five
## screen sizes and overtime breaks the cover of a bigger arena.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const SCREENS: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
const CACTUS_NODES: Array[String] = [
	"CactusTrunks", "CactusArms", "CactusFlowers", "CactusBlossoms"
]


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	GameState.reset()


func _arena(size_id: String) -> Arena:
	GameState.world = Worlds.CANYON
	GameState.world_size = size_id
	var arena: Arena = ARENA_SCENE.instantiate()
	arena.read_player_input = false
	add_child_autofree(arena)
	return arena


func _count(parent: Node, prefix: String) -> int:
	var count: int = 0
	for child: Node in parent.get_children():
		if String(child.name).begins_with(prefix):
			count += 1
	return count


func _instances(parent: Node, node_name: String) -> int:
	return (parent.get_node(node_name) as MultiMeshInstance3D).multimesh.instance_count


func test_the_canyon_is_built_from_the_layout_at_all_three_sizes() -> void:
	for size_id: String in WorldSizes.ids():
		var arena: Arena = _arena(size_id)
		var canyon: Canyon = arena.get_node("Canyon")
		var size: Vector2 = WorldSizes.size_of(size_id)
		assert_eq(ArenaLayout.size_id(), size_id, "the arena uses the size")
		assert_eq(arena.get_node("Walls").get_child_count(), ArenaLayout.walls().size(), size_id)
		var box: BoxShape3D = (arena.get_node("Floor/Collision") as CollisionShape3D).shape
		assert_eq(box.size, Vector3(size.x, Canyon.FLOOR_THICKNESS, size.y), "%s floor" % size_id)
		assert_eq(_instances(canyon, "SandTiles"), int(size.x / 2.0) * int(size.y / 2.0), size_id)
		assert_eq(_count(canyon, "BushGround"), ArenaLayout.bushes().size(), "%s bushes" % size_id)
		assert_eq(canyon.get_node("Decoration").get_child_count(), ArenaLayout.decoration().size())
		assert_eq(Arena.near_wall_z(), size.y / 2.0 - 1.0, "%s near wall" % size_id)
		for index: int in ArenaLayout.walls().size():
			var body: StaticBody3D = arena.get_node("Walls").get_child(index)
			var rect: Rect2 = ArenaLayout.walls()[index]
			assert_eq(Vector2(body.position.x, body.position.z), rect.get_center(), "%d" % index)


func test_small_is_as_it_was() -> void:
	var arena: Arena = _arena(WorldSizes.SMALL)
	var canyon: Canyon = arena.get_node("Canyon")
	assert_eq(arena.get_node("Walls").get_child_count(), 11, "four border walls and seven rocks")
	assert_eq(_instances(canyon, "SandTiles"), 130)
	assert_eq(_count(canyon, "BushGround"), 4)
	assert_eq((canyon.get_node("Outside") as MeshInstance3D).mesh.get_aabb().size.x, 90.0)
	assert_eq(canyon.get_node("Decor/Flags").get_child_count(), 9, "three flags on three walls")


func test_a_bigger_canyon_has_more_cover_scenery_and_a_wider_outside() -> void:
	var small: Canyon = _arena(WorldSizes.SMALL).get_node("Canyon")
	var small_cacti: int = _instances(small, "CactusTrunks")
	var small_outside: float = (small.get_node("Outside") as MeshInstance3D).mesh.get_aabb().size.x
	var small_boulders: int = _instances(small, "Boulders")
	for size_id: String in [WorldSizes.MEDIUM, WorldSizes.LARGE]:
		var canyon: Canyon = _arena(size_id).get_node("Canyon")
		var outside: float = (canyon.get_node("Outside") as MeshInstance3D).mesh.get_aabb().size.x
		assert_gt(outside, small_outside, "%s outside plane" % size_id)
		assert_gt(_instances(canyon, "Boulders"), small_boulders, "%s boulders" % size_id)
		assert_gt(_instances(canyon, "CactusTrunks"), small_cacti, "%s cacti" % size_id)
		var flags: Node = canyon.get_node("Decor/Flags")
		assert_gt(flags.get_child_count(), 9, "%s flags" % size_id)
		var inside: Rect2 = ArenaLayout.bounds()
		for flag: Node3D in flags.get_children():
			var at: Vector2 = Vector2(flag.position.x, flag.position.z)
			assert_false(inside.grow(-1.0).has_point(at), "%s on the border" % flag.name)
			assert_true(inside.grow(0.01).has_point(at), "%s on the border" % flag.name)


func test_the_birds_circle_wider_over_a_bigger_canyon() -> void:
	var small: Canyon = _arena(WorldSizes.SMALL).get_node("Canyon")
	var large: Canyon = _arena(WorldSizes.LARGE).get_node("Canyon")
	var far_small: float = 0.0
	var far_large: float = 0.0
	for bird: Node3D in (small.get_node("Decor") as CanyonDecor).birds():
		far_small = maxf(far_small, Vector2(bird.position.x, bird.position.z).length())
	for bird: Node3D in (large.get_node("Decor") as CanyonDecor).birds():
		far_large = maxf(far_large, Vector2(bird.position.x, bird.position.z).length())
	assert_gt(far_large, far_small)


func _show_in_viewport(size: Vector2i) -> Arena:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	var base: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	var content: Vector2 = Vector2(size) / UiScale.total(Vector2(size), base)
	viewport.size_2d_override = Vector2i(content.round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	GameState.world = Worlds.CANYON
	GameState.world_size = WorldSizes.LARGE
	var arena: Arena = ARENA_SCENE.instantiate()
	arena.read_player_input = false
	viewport.add_child(arena)
	await wait_process_frames(2)
	return arena


func test_a_large_arena_fits_overview_at_the_five_screen_sizes() -> void:
	for label: String in SCREENS:
		var arena: Arena = await _show_in_viewport(SCREENS[label])
		var camera: Camera3D = arena.get_node("Camera")
		var view: Vector2 = arena.get_viewport().get_visible_rect().size
		camera.global_transform = arena.view_pose(CameraViews.OVERVIEW)
		var center: Vector2 = ArenaLayout.bounds().get_center()
		var distance: float = camera.global_position.distance_to(Vector3(center.x, 0.0, center.y))
		assert_lt(distance, Arena.CAMERA_MAX_DISTANCE, "%s: within the camera's reach" % label)
		var bounds: Rect2 = ArenaLayout.bounds()
		for x: float in [bounds.position.x, bounds.end.x]:
			for z: float in [bounds.position.y, bounds.end.y]:
				for height: float in [0.0, Canyon.WALL_HEIGHT + Arena.WALL_CAP_HEIGHT]:
					var corner: Vector2 = camera.unproject_position(Vector3(x, height, z))
					assert_true(
						Rect2(Vector2.ZERO, view).has_point(corner), "%s: %s" % [label, corner]
					)
		arena.get_parent().queue_free()


func test_the_overview_of_a_larger_arena_is_farther_than_the_small_one() -> void:
	var distances: Array[float] = []
	for size_id: String in WorldSizes.ids():
		var arena: Arena = _arena(size_id)
		await wait_process_frames(2)
		var camera: Camera3D = arena.get_node("Camera")
		camera.global_transform = arena.view_pose(CameraViews.OVERVIEW)
		distances.append(camera.global_position.length())
	assert_gt(distances[1], distances[0], "Medium is farther than Small")
	assert_gt(distances[2], distances[1], "Large is farther than Medium")


func test_break_cover_on_a_large_canyon_frees_every_rock_and_hides_the_cacti() -> void:
	var arena: Arena = _arena(WorldSizes.LARGE)
	var canyon: Canyon = arena.get_node("Canyon")
	var walls: Node = arena.get_node("Walls")
	var effects: ArenaEffects = arena.get_node("Effects")
	assert_gt(walls.get_child_count(), 4 + 7, "more rocks than Small")
	var removed: Dictionary = ArenaLayout.remove_cover()
	var bushes: Array[Rect2] = []
	bushes.assign(removed["bushes"])
	var rocks: Array[Rect2] = []
	rocks.assign(removed["walls"])
	assert_gt(rocks.size(), 7)
	canyon.break_cover(removed, effects)
	var left: Array[String] = []
	for child: Node in walls.get_children():
		if child is StaticBody3D:
			left.append(String(child.name))
	assert_eq(left.size(), ArenaLayout.border_count(), "only the border is left")
	for rock: Rect2 in rocks:
		assert_true(ArenaLayout.is_free(rock.get_center(), 0.4), "free where a rock stood")
	for node_name: String in CACTUS_NODES:
		var node: MultiMeshInstance3D = canyon.get_node(node_name)
		for at: Transform3D in node.get_meta("transforms"):
			if at.basis != Basis.from_scale(Vector3.ZERO):
				var ground: Vector2 = Vector2(at.origin.x, at.origin.z)
				assert_false(ArenaLayout.inside_any(ground, bushes, 0.0), node_name)
	await wait_physics_frames(2)
