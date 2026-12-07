extends GutTest
## Cover that breaks apart in overtime (spec 11, S6, D10, D11): `ArenaLayout.remove_cover`, the
## debris effect, `CoverBreak` and the canyon's `break_cover`.

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const FIGHTER_RADIUS: float = 0.4
const CACTUS_NODES: Array[String] = [
	"CactusTrunks", "CactusArms", "CactusFlowers", "CactusBlossoms"
]
# The margins `Canyon` and `GlimmerIsles` hide the instances with: rocks, then bushes.
const MARGINS: Dictionary = {
	Worlds.CANYON: [Canyon.BOULDER_MARGIN, Canyon.CACTUS_MARGIN],
	Worlds.SKY_ISLANDS: [GlimmerIsles.CRYSTAL_MARGIN, GlimmerIsles.FERN_MARGIN],
}
const GLIMMER_RIDGE_PARTS: Array[String] = ["crystal_cluster"]
const GLIMMER_PATCH_PARTS: Array[String] = ["glow_fern", "small_mushroom"]

var _arena: Node3D
var _canyon: Canyon
var _isles: GlimmerIsles
var _effects: ArenaEffects


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	GameState.reset()


func _build_canyon() -> void:
	_arena = ARENA_SCENE.instantiate()
	add_child_autofree(_arena)
	_canyon = _arena.get_node_or_null("Canyon")
	_effects = _arena.get_node("Effects")


func _build_glimmer() -> void:
	GameState.world = Worlds.SKY_ISLANDS
	_build_canyon()
	_isles = _arena.get_node("GlimmerIsles")


# Instances of the baked parts of these kinds that are still visible inside `rects`.
func _baked_inside(kinds: Array[String], rects: Array[Rect2], margin: float) -> int:
	var count: int = 0
	for child: Node in _isles.get_node("Baked").get_children():
		if child.get_meta("kind") in kinds:
			count += _visible_inside(child, rects, margin)
	return count


func _baked_sizes() -> Array[int]:
	var sizes: Array[int] = []
	for child: Node in _isles.get_node("Baked").get_children():
		var instances: MultiMeshInstance3D = child
		assert_eq(
			instances.multimesh.instance_count,
			(instances.get_meta("transforms") as Array).size(),
			"%s keeps its instances" % child.name
		)
		sizes.append(instances.multimesh.instance_count)
	return sizes


func _rects(removed: Dictionary, key: String) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	rects.assign(removed[key])
	return rects


func _bodies(walls: Node) -> Array[String]:
	var found: Array[String] = []
	for child: Node in walls.get_children():
		if child is StaticBody3D:
			found.append(String(child.name))
	return found


func _visible_inside(node: MultiMeshInstance3D, rects: Array[Rect2], margin: float) -> int:
	var count: int = 0
	var transforms: Array = node.get_meta("transforms")
	for at: Transform3D in transforms:
		var ground: Vector2 = Vector2(at.origin.x, at.origin.z)
		if at.basis != Basis.from_scale(Vector3.ZERO):
			if ArenaLayout.inside_any(ground, rects, margin):
				count += 1
	return count


func test_remove_cover_keeps_only_the_border_in_both_worlds() -> void:
	for world_id: String in Worlds.built_ids():
		ArenaLayout.use(world_id)
		var all: Array[Rect2] = ArenaLayout.walls().duplicate()
		var bushes: Array[Rect2] = ArenaLayout.bushes().duplicate()
		var removed: Dictionary = ArenaLayout.remove_cover()
		assert_eq(ArenaLayout.walls().size(), 4, "%s: the border is left" % world_id)
		assert_eq(ArenaLayout.walls(), all.slice(0, ArenaLayout.border_count()), world_id)
		assert_eq(ArenaLayout.bushes().size(), 0, "%s: no bushes" % world_id)
		assert_eq(_rects(removed, "walls"), all.slice(ArenaLayout.border_count()), world_id)
		assert_eq(_rects(removed, "bushes"), bushes, "%s: the bushes are returned" % world_id)


func test_the_arena_is_open_after_remove_cover() -> void:
	var rock: Rect2 = ArenaLayout.WALLS[ArenaLayout.BORDER_COUNT]
	var bush: Rect2 = ArenaLayout.BUSHES[0]
	assert_false(ArenaLayout.is_free(rock.get_center(), FIGHTER_RADIUS), "a rock blocks")
	assert_true(ArenaLayout.in_bush(bush.get_center()), "a bush hides")
	ArenaLayout.remove_cover()
	assert_true(ArenaLayout.is_free(rock.get_center(), FIGHTER_RADIUS), "free in a former rock")
	assert_false(ArenaLayout.in_bush(bush.get_center()), "not in a former bush")
	assert_false(ArenaLayout.is_free(Vector2(-9.5, 0.0), FIGHTER_RADIUS), "the border still blocks")
	assert_eq(ArenaLayout.WALLS.size(), 11, "the constants are not touched")
	assert_eq(ArenaLayout.BUSHES.size(), 4, "the constants are not touched")


func test_a_second_remove_cover_removes_nothing() -> void:
	ArenaLayout.remove_cover()
	var again: Dictionary = ArenaLayout.remove_cover()
	assert_eq(_rects(again, "walls").size(), 0)
	assert_eq(_rects(again, "bushes").size(), 0)
	assert_eq(ArenaLayout.walls().size(), 4)


func test_use_and_game_state_reset_bring_the_full_layout_back() -> void:
	ArenaLayout.remove_cover()
	ArenaLayout.use(Worlds.CANYON)
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS)
	assert_eq(ArenaLayout.bushes(), ArenaLayout.BUSHES)
	ArenaLayout.remove_cover()
	GameState.reset()
	assert_eq(ArenaLayout.walls(), ArenaLayout.WALLS)
	assert_eq(ArenaLayout.bushes(), ArenaLayout.BUSHES)


func test_inside_any_grows_the_rects_by_the_margin() -> void:
	var rects: Array[Rect2] = [Rect2(0.0, 0.0, 2.0, 2.0)]
	assert_true(ArenaLayout.inside_any(Vector2(1.0, 1.0), rects, 0.0))
	assert_false(ArenaLayout.inside_any(Vector2(2.3, 1.0), rects, 0.0))
	assert_true(ArenaLayout.inside_any(Vector2(2.3, 1.0), rects, 0.4))
	assert_false(ArenaLayout.inside_any(Vector2(1.0, 1.0), [] as Array[Rect2], 1.0))


func test_decoration_and_border_are_never_inside_a_removed_rect() -> void:
	# The two hand-built scenes; a prop of `WorldBuilder` may stand on a patch and is hidden with it
	# (`test_world_builder.gd`).
	for world_id: String in MARGINS:
		ArenaLayout.use(world_id)
		var border: Array[Rect2] = ArenaLayout.walls().slice(0, ArenaLayout.border_count())
		var decoration: Array[Dictionary] = ArenaLayout.decoration()
		var starts: Array[Vector2] = ArenaLayout.starts()
		var removed: Dictionary = ArenaLayout.remove_cover()
		var rocks: Array[Rect2] = _rects(removed, "walls")
		var bushes: Array[Rect2] = _rects(removed, "bushes")
		var margins: Array = MARGINS[world_id]
		for spot: Dictionary in decoration:
			var at: Vector2 = spot["at"]
			assert_false(ArenaLayout.inside_any(at, rocks, margins[0]), "%s %s" % [world_id, at])
			assert_false(ArenaLayout.inside_any(at, bushes, margins[1]), "%s %s" % [world_id, at])
		for rect: Rect2 in border:
			var at: Vector2 = rect.get_center()
			assert_false(ArenaLayout.inside_any(at, rocks, margins[0]), "%s border" % world_id)
			assert_false(ArenaLayout.inside_any(at, bushes, margins[1]), "%s border" % world_id)
		assert_eq(starts.size(), ArenaLayout.starts().size(), "the starts are not touched")


func test_the_debris_effect_is_a_pool_of_twelve_that_never_grows() -> void:
	_build_canyon()
	assert_eq(ArenaEffects.POOL_SIZES[ArenaEffects.DEBRIS], 12)
	assert_eq(_effects.pool(ArenaEffects.DEBRIS).size(), 12)
	var count: int = _effects.get_child_count()
	for _i: int in 11:
		_effects.play(ArenaEffects.DEBRIS, Vector3.ZERO, Color.WHITE)
	assert_eq(_effects.get_child_count(), count, "no new nodes")
	var playing: int = 0
	for particles: CPUParticles3D in _effects.pool(ArenaEffects.DEBRIS):
		if particles.emitting:
			playing += 1
	assert_eq(playing, 11, "11 bursts at the same time")


func test_cover_break_frees_only_the_blocks_that_are_not_the_border() -> void:
	var walls: Node3D = Node3D.new()
	add_child_autofree(walls)
	for node_name: String in ["Border0", "Rock4", "Rock5"]:
		var body: StaticBody3D = StaticBody3D.new()
		body.name = node_name
		body.position = Vector3(1.0, 0.0, 2.0)
		walls.add_child(body)
	assert_eq(
		CoverBreak.free_bodies(walls), [Vector2(1.0, 2.0), Vector2(1.0, 2.0)] as Array[Vector2]
	)
	assert_eq(_bodies(walls), ["Border0"] as Array[String], "the rocks left the tree at once")
	await wait_physics_frames(2)


func test_cover_break_hides_the_instances_inside_the_rects_only() -> void:
	var transforms: Array[Transform3D] = [
		Transform3D(Basis.IDENTITY, Vector3(1.0, 0.5, 1.0)),
		Transform3D(Basis.IDENTITY, Vector3(2.2, 0.0, 1.0)),
		Transform3D(Basis.IDENTITY, Vector3(5.0, 0.0, 5.0)),
	]
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = BoxMesh.new()
	multimesh.instance_count = 3
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = multimesh
	node.set_meta("transforms", transforms)
	add_child_autofree(node)
	var rects: Array[Rect2] = [Rect2(0.0, 0.0, 2.0, 2.0)]
	assert_eq(CoverBreak.hide_inside(node, rects, 0.0), 1, "only the one inside")
	assert_eq(CoverBreak.hide_inside(node, rects, 0.3), 1, "the one in the margin")
	assert_eq(CoverBreak.hide_inside(node, rects, 0.3), 0, "nothing left to hide")
	var after: Array = node.get_meta("transforms")
	assert_eq(after[0].basis, Basis.from_scale(Vector3.ZERO), "hidden")
	assert_eq(after[0].origin, Vector3(1.0, 0.5, 1.0), "stays put")
	assert_eq(after[1].basis, Basis.from_scale(Vector3.ZERO), "hidden")
	assert_eq(after[2].basis, Basis.IDENTITY, "far away: unchanged")


func test_the_canyon_breaks_its_rocks_and_bush_patches() -> void:
	_build_canyon()
	var walls: Node = _arena.get_node("Walls")
	assert_eq(_bodies(walls).size(), 11, "four border walls and seven rocks")
	var grounds: int = 0
	for child: Node in _canyon.get_children():
		if String(child.name).begins_with("BushGround"):
			grounds += 1
	assert_eq(grounds, 4, "a ground patch per bush")
	var boulders: MultiMeshInstance3D = _canyon.get_node("Boulders")
	var border: Array[Rect2] = ArenaLayout.walls().slice(0, 4)
	var border_boulders: int = _visible_inside(boulders, border, 0.3)
	assert_gt(border_boulders, 0, "boulders stand on the border")
	var removed: Dictionary = ArenaLayout.remove_cover()
	_canyon.break_cover(removed, _effects)
	var names: Array[String] = _bodies(walls)
	assert_eq(names.size(), 4, "only the border is left")
	for node_name: String in names:
		assert_true(node_name.begins_with("Border"), node_name)
	grounds = 0
	for child: Node in _canyon.get_children():
		if String(child.name).begins_with("BushGround") and not child.is_queued_for_deletion():
			grounds += 1
	assert_eq(grounds, 0, "no ground patch")
	assert_eq(_visible_inside(boulders, _rects(removed, "walls"), 0.2), 0, "no boulder on a rock")
	for node_name: String in CACTUS_NODES:
		var node: MultiMeshInstance3D = _canyon.get_node(node_name)
		assert_eq(_visible_inside(node, _rects(removed, "bushes"), 0.0), 0, node_name)
	assert_eq(_visible_inside(boulders, border, 0.3), border_boulders, "the border boulders stay")
	var playing: int = 0
	for particles: CPUParticles3D in _effects.pool(ArenaEffects.DEBRIS):
		if particles.emitting:
			playing += 1
	assert_eq(playing, 11, "a debris burst for each rock and bush")
	await wait_physics_frames(2)


func test_the_canyon_can_change_its_colours_after_breaking() -> void:
	_build_canyon()
	_canyon.break_cover(ArenaLayout.remove_cover(), _effects)
	await wait_physics_frames(2)
	for variation: String in ColourVariations.ids():
		_arena.set_colour_variation(variation)
	assert_eq(GameState.colour_variation, ColourVariations.GLOW_NIGHT, "went through them all")
	_canyon.break_cover({"walls": [], "bushes": []}, null)
	assert_eq(_bodies(_arena.get_node("Walls")).size(), 4, "a second break changes nothing")


func test_glimmer_isles_breaks_its_ridges_and_fern_patches() -> void:
	_build_glimmer()
	var walls: Node = _arena.get_node("Walls")
	assert_eq(_bodies(walls).size(), 11, "four border walls and seven ridges")
	var ridges: Array[Rect2] = ArenaLayout.walls().slice(4)
	var patches: Array[Rect2] = ArenaLayout.bushes().duplicate()
	assert_gt(_baked_inside(GLIMMER_RIDGE_PARTS, ridges, GlimmerIsles.CRYSTAL_MARGIN), 0)
	assert_gt(_baked_inside(GLIMMER_PATCH_PARTS, patches, GlimmerIsles.FERN_MARGIN), 0)
	var sizes: Array[int] = _baked_sizes()
	var removed: Dictionary = ArenaLayout.remove_cover()
	_isles.break_cover(removed, _effects)
	var names: Array[String] = _bodies(walls)
	assert_eq(names.size(), 4, "only the border is left")
	for node_name: String in names:
		assert_true(node_name.begins_with("Border"), node_name)
	var grounds: int = 0
	for child: Node in _isles.get_children():
		if String(child.name).begins_with("FernGround") and not child.is_queued_for_deletion():
			grounds += 1
	assert_eq(grounds, 0, "no fern ground")
	var crystals: int = _baked_inside(
		GLIMMER_RIDGE_PARTS, _rects(removed, "walls"), GlimmerIsles.CRYSTAL_MARGIN
	)
	assert_eq(crystals, 0, "no crystal on a ridge")
	var plants: int = _baked_inside(
		GLIMMER_PATCH_PARTS, _rects(removed, "bushes"), GlimmerIsles.FERN_MARGIN
	)
	assert_eq(plants, 0, "no fern or small mushroom in a patch")
	assert_eq(_baked_sizes(), sizes, "the baked parts keep their instance counts")
	var playing: int = 0
	for particles: CPUParticles3D in _effects.pool(ArenaEffects.DEBRIS):
		if particles.emitting:
			playing += 1
	assert_eq(playing, 12, "a debris burst for each ridge and patch")
	await wait_physics_frames(2)


func test_glimmer_isles_keeps_its_decoration_and_border_crystals() -> void:
	_build_glimmer()
	var border: Array[Rect2] = ArenaLayout.walls().slice(0, 4)
	var all_kinds: Array[String] = ["crystal_cluster", "small_mushroom"]
	var before: int = _baked_inside(all_kinds, border, 0.3)
	var spots: Array[Rect2] = []
	for spot: Dictionary in GlimmerIslesLayout.DECORATION:
		var at: Vector2 = spot["at"]
		spots.append(Rect2(at - Vector2(0.05, 0.05), Vector2(0.1, 0.1)))
	var decoration: int = _baked_inside(all_kinds, spots, 0.0)
	assert_gt(decoration, 0, "decoration stands in the world")
	_isles.break_cover(ArenaLayout.remove_cover(), _effects)
	assert_eq(_baked_inside(all_kinds, spots, 0.0), decoration, "the decoration stays")
	assert_eq(_baked_inside(all_kinds, border, 0.3), before, "the border crystals stay")
	await wait_physics_frames(2)


func test_glimmer_isles_can_change_its_colours_after_breaking() -> void:
	_build_glimmer()
	_isles.break_cover(ArenaLayout.remove_cover(), _effects)
	await wait_physics_frames(2)
	for variation: String in ColourVariations.ids():
		_arena.set_colour_variation(variation)
	assert_eq(GameState.colour_variation, ColourVariations.GLOW_NIGHT, "went through them all")
	_isles.apply_variation(GlimmerLooks.DEFAULT)
	_isles.break_cover({"walls": [], "bushes": []}, null)
	assert_eq(_bodies(_arena.get_node("Walls")).size(), 4, "a second break changes nothing")
