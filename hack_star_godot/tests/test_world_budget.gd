extends GutTest
## The performance budget of every world and size (spec 18, Step 10, S23, S6 overtime, D17), the way
## `test_new_fighters_detail.gd` does it for the fighters: a headless run has no renderer, so what a
## world builds is counted and capped (meshes, MultiMesh instances, materials, colliders, shadow
## casters, nodes), first for Canyon Small as it is today (the baseline), then for all 39 builds;
## the worst match (nine fighters in a Large world) has a cap too, and overtime is proven in every
## world and size. A world is built alone (the node a `WorldBuilder`, a `Canyon` or a
## `GlimmerIsles` the arena would hold, on a bare floor and walls), which keeps 39 builds quick.
## Smoothness on a real iPad is the author's check at the Review.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const DETAIL: Script = preload("res://tests/test_new_fighters_detail.gd")
## Canyon Small, as measured today (printed by the first test): the world that plays
## smoothly now.
const BASELINE: Dictionary = {
	"meshes": 106, "instances": 434, "materials": 26, "colliders": 12, "shadows": 372, "nodes": 170
}
## What a Large world may be, compared with the Small of the same world.
const MAX_GROWTH: float = 2.5
## The absolute caps of any world and size: the measured worst case (Large Kata Jungle and
## Robot Workshop 190 meshes, Large Canyon 808 instances, Sky Islands Small 1016 instances and 875
## shadow casters because its props are baked MultiMeshes, 32 materials, 23 colliders, Large Canyon
## 271 nodes) with headroom.
const MAX_MESHES: int = 230
const MAX_INSTANCES: int = 1200
const MAX_MATERIALS: int = 40
const MAX_COLLIDERS: int = 40
const MAX_SHADOWS: int = 1050
const MAX_NODES: int = 330
## The worst match: nine new fighters (the detail test's cap) and a Large world; the measured
## matches (random bots, a Large world) stay under 920 nodes and 1050 shadow casters.
const MAX_MATCH_MESHES: int = DETAIL.MAX_MATCH_MESHES + MAX_MESHES
const MAX_MATCH_NODES: int = 1100
const MAX_MATCH_SHADOWS: int = 1300
const MATCH_BOTS: int = 8
## Cover is taller than this; ground, tiles and patches are flatter.
const COVER_HEIGHT: float = 0.3
const COVER_GROUNDS: Array[String] = ["bush_ground", "fern_ground"]

var _results: Dictionary = {}


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	ArenaLayout.use(Worlds.CANYON)
	GameState.reset()


## Builds `world_id` in `size_id` alone: the world node with a bare `Floor` and `Walls` as the
## arena's scene has them. Returns the parent of them all.
func _build(world_id: String, size_id: String) -> Node3D:
	ArenaLayout.use(world_id, size_id)
	var holder: Node3D = Node3D.new()
	var floor_body: StaticBody3D = StaticBody3D.new()
	floor_body.name = "Floor"
	holder.add_child(floor_body)
	var walls: Node3D = Node3D.new()
	walls.name = "Walls"
	holder.add_child(walls)
	var built: Node3D
	if world_id == Worlds.CANYON:
		var canyon: Canyon = Canyon.new()
		canyon.floor_body = floor_body
		canyon.walls = walls
		built = canyon
	elif world_id == Worlds.SKY_ISLANDS and size_id == WorldSizes.SMALL:
		var isles: GlimmerIsles = GlimmerIsles.new()
		isles.floor_body = floor_body
		isles.walls = walls
		built = isles
	else:
		var builder: WorldBuilder = WorldBuilder.new()
		builder.world_id = world_id
		builder.floor_body = floor_body
		builder.walls = walls
		built = builder
	built.name = "World"
	holder.add_child(built)
	add_child_autofree(holder)
	return holder


func _all(parent: Node, found: Array[Node] = []) -> Array[Node]:
	for child: Node in parent.get_children():
		found.append(child)
		_all(child, found)
	return found


func _add_material(seen: Dictionary, material: Material) -> void:
	while material != null:
		seen[material] = true
		material = material.next_pass


## What the subtree of `root` builds: meshes, MultiMesh instances, distinct materials, colliders,
## shadow casters (a mesh or a MultiMesh instance that casts a shadow) and nodes.
func _measure(root: Node) -> Dictionary:
	var seen: Dictionary = {}
	var result: Dictionary = {"meshes": 0, "instances": 0, "colliders": 0, "shadows": 0, "nodes": 1}
	for node: Node in _all(root):
		result["nodes"] += 1
		if node is StaticBody3D or node is CharacterBody3D:
			result["colliders"] += 1
		if node is MeshInstance3D:
			var mesh: MeshInstance3D = node
			result["meshes"] += 1
			_add_material(seen, mesh.material_override)
			if mesh.mesh != null:
				for surface: int in mesh.mesh.get_surface_count():
					_add_material(seen, mesh.mesh.surface_get_material(surface))
			if mesh.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and mesh.visible:
				result["shadows"] += 1
		elif node is MultiMeshInstance3D:
			var instances: MultiMeshInstance3D = node
			var count: int = instances.multimesh.instance_count
			result["instances"] += count
			_add_material(seen, instances.material_override)
			if instances.multimesh.mesh != null:
				for surface: int in instances.multimesh.mesh.get_surface_count():
					_add_material(seen, instances.multimesh.mesh.surface_get_material(surface))
			if instances.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				result["shadows"] += count
	result["materials"] = seen.size()
	return result


func _label(measured: Dictionary) -> String:
	return (
		"%d meshes · %d instances · %d materials · %d colliders · %d shadows · %d nodes"
		% [
			measured["meshes"],
			measured["instances"],
			measured["materials"],
			measured["colliders"],
			measured["shadows"],
			measured["nodes"]
		]
	)


## The measure of one build (kept for the other tests of the run).
func _measured(world_id: String, size_id: String) -> Dictionary:
	var key: String = "%s %s" % [world_id, size_id]
	if not _results.has(key):
		var holder: Node3D = _build(world_id, size_id)
		_results[key] = _measure(holder)
		holder.queue_free()
		await wait_process_frames(1)
	return _results[key]


func test_the_baseline_is_canyon_small_as_it_is_today() -> void:
	var baseline: Dictionary = await _measured(Worlds.CANYON, WorldSizes.SMALL)
	gut.p("Canyon Small today: %s" % _label(baseline))
	assert_eq(baseline, BASELINE, "BASELINE is Canyon Small")


func test_every_world_and_size_stays_under_the_caps() -> void:
	for built: Dictionary in Worlds.BUILT:
		var label: String = "%s %s" % [built["world"], built["size"]]
		var measured: Dictionary = await _measured(built["world"], built["size"])
		gut.p("%s: %s" % [label, _label(measured)])
		assert_lte(measured["meshes"], MAX_MESHES, "%s meshes" % label)
		assert_lte(measured["instances"], MAX_INSTANCES, "%s MultiMesh instances" % label)
		assert_lte(measured["materials"], MAX_MATERIALS, "%s materials" % label)
		assert_lte(measured["colliders"], MAX_COLLIDERS, "%s colliders" % label)
		assert_lte(measured["shadows"], MAX_SHADOWS, "%s shadow casters" % label)
		assert_lte(measured["nodes"], MAX_NODES, "%s nodes" % label)


## A Large world has at most `MAX_GROWTH` times the pieces (meshes and MultiMesh instances), shadow
## casters and colliders of its Small, and its meshes, instances and nodes too, except in Sky
## Islands, whose Small is the baked scene (few meshes and nodes, many instances).
func test_a_large_world_is_at_most_two_and_a_half_times_its_small() -> void:
	for world_id: String in Worlds.ids():
		var small: Dictionary = await _measured(world_id, WorldSizes.SMALL)
		var large: Dictionary = await _measured(world_id, WorldSizes.LARGE)
		small["pieces"] = small["meshes"] + small["instances"]
		large["pieces"] = large["meshes"] + large["instances"]
		var kinds: Array[String] = ["pieces", "shadows", "colliders"]
		if world_id != Worlds.SKY_ISLANDS:
			kinds.append_array(["meshes", "instances", "nodes"])
		for kind: String in kinds:
			assert_lte(
				float(large[kind]), MAX_GROWTH * float(small[kind]), "%s %s" % [world_id, kind]
			)


func test_no_world_makes_a_node_while_frames_run() -> void:
	for built: Dictionary in Worlds.BUILT:
		var holder: Node3D = _build(built["world"], built["size"])
		var before: int = _measure(holder)["nodes"]
		await wait_physics_frames(2)
		await wait_process_frames(2)
		assert_eq(_measure(holder)["nodes"], before, "%s" % [built])


## Every piece of cover of `root` that is still there after overtime: a ground patch of the
## cover (role `bush_ground` or `fern_ground`, directly in the world; props use the colour too)
## still in the scene, or a visible instance of a
## MultiMesh (read from its `transforms` metadata, as `CoverBreak` does) taller than
## `COVER_HEIGHT` that stands in `rects`. Decoration props are not cover.
func _cover_in(root: Node, rects: Array[Rect2]) -> Array[String]:
	var found: Array[String] = []
	var gone: Basis = Basis.from_scale(Vector3.ZERO)
	for node: Node in _all(root):
		if (
			node is MeshInstance3D
			and node.get_parent() == root.get_node("World")
			and node.get_meta("role", "") in COVER_GROUNDS
		):
			found.append(String(node.name))
		elif node is MultiMeshInstance3D and node.has_meta("transforms"):
			var instances: MultiMeshInstance3D = node
			var height: float = instances.multimesh.mesh.get_aabb().size.y
			var transforms: Array = instances.get_meta("transforms")
			for index: int in transforms.size():
				var at: Transform3D = transforms[index]
				var centre: Vector3 = instances.global_transform * at.origin
				if (
					at.basis != gone
					and height * at.basis.get_scale().y > COVER_HEIGHT
					and ArenaLayout.inside_any(Vector2(centre.x, centre.z), rects, 0.0)
				):
					found.append("%s %d" % [node.name, index])
	return found


func test_overtime_leaves_only_the_border_in_every_world_and_size() -> void:
	for built: Dictionary in Worlds.BUILT:
		var label: String = "%s %s" % [built["world"], built["size"]]
		var holder: Node3D = _build(built["world"], built["size"])
		var walls: Node3D = holder.get_node("Walls")
		var covered: int = walls.get_child_count() - ArenaLayout.border_count()
		assert_gt(covered, 0, "%s has cover" % label)
		var removed: Dictionary = ArenaLayout.remove_cover()
		var rects: Array[Rect2] = []
		rects.assign(removed["walls"])
		rects.append_array(removed["bushes"])
		assert_gt(_cover_in(holder, rects).size(), 0, "%s: the check sees the cover" % label)
		(holder.get_node("World") as Node3D).call("break_cover", removed, null)
		assert_eq(
			walls.get_child_count(), ArenaLayout.border_count(), "%s: only the border" % label
		)
		for body: Node in walls.get_children():
			assert_true(String(body.name).begins_with("Border"), "%s %s" % [label, body.name])
		assert_eq(ArenaLayout.walls().size(), ArenaLayout.border_count(), "%s: layout open" % label)
		assert_eq(_cover_in(holder, rects), [], "%s: no cover left standing" % label)
		holder.queue_free()
		await wait_process_frames(1)


func test_the_worst_match_of_nine_fighters_in_a_large_world_stays_under_the_cap() -> void:
	GameState.match_settings.bot_count = MATCH_BOTS
	GameState.match_settings.countdown_seconds = 0
	for world_id: String in Worlds.ids():
		GameState.world = world_id
		GameState.world_size = WorldSizes.LARGE
		var arena: MatchArena = MATCH_SCENE.instantiate()
		arena.read_player_input = false
		add_child_autofree(arena)
		await wait_physics_frames(2)
		assert_eq(arena.fighters.size(), MATCH_BOTS + 1, "%s: nine fighters" % world_id)
		var measured: Dictionary = _measure(arena)
		gut.p("match in %s Large: %s" % [world_id, _label(measured)])
		assert_lte(measured["meshes"], MAX_MATCH_MESHES, "%s match meshes" % world_id)
		assert_lte(measured["nodes"], MAX_MATCH_NODES, "%s match nodes" % world_id)
		assert_lte(measured["shadows"], MAX_MATCH_SHADOWS, "%s match shadow casters" % world_id)
		arena.queue_free()
		await wait_process_frames(2)
