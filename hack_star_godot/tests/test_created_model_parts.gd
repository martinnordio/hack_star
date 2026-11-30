extends GutTest
## The new parts of a created fighter's 3D model (spec 17 Step 2, D6; S1, S3, S4, S12): heads 3
## and 4, bodies 3 and 4, hands 0–2 and legs 0–2 build from primitive meshes with the named
## groups, every old look is drawn exactly as before the step, and the new parts stay in the mesh
## budget of the other fighters. Headless runs cannot render, so the model is checked by its parts
## and places.

const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")
## The ceilings of `test_new_fighters_detail.gd` (three times the largest of the ten fighters).
const MAX_MESHES: int = 114
const MAX_MATERIALS: int = 24
const NEW_HEADS: Array[int] = [3, 4]
const NEW_BODIES: Array[int] = [3, 4]
const NEW_HANDS: Array[int] = [1, 2]
const NEW_LEGS: Array[int] = [1, 2]
## Measured on the build before this Step: the mesh count and the box (size at 1 mm) of a Tank with
## each old head (0–2) and old body (0–2) and the colours 4 and 2, the key being "head,body".
const OLD_LOOKS: Dictionary[String, String] = {
	"0,0": "23|1.500,2.155,1.500",
	"0,1": "24|1.500,2.155,1.500",
	"0,2": "24|1.500,2.155,1.500",
	"1,0": "23|1.500,2.080,1.500",
	"1,1": "24|1.500,2.080,1.500",
	"1,2": "24|1.500,2.080,1.500",
	"2,0": "25|1.500,2.329,1.500",
	"2,1": "26|1.500,2.329,1.500",
	"2,2": "26|1.500,2.329,1.500",
}
## The hash of the signatures of all 5 types × 3 heads × 3 bodies measured on the old build.
const OLD_HASH: int = 915108256

var _model: FighterModel


func before_each() -> void:
	GameState.reset()
	_model = MODEL_SCENE.instantiate()
	add_child_autofree(_model)
	_model.idle_enabled = false


func after_all() -> void:
	GameState.reset()


func _look(type: String, head: int, body: int, hands: int = 0, legs: int = 0) -> Dictionary:
	var look: Dictionary = CreatedFighters.default_look(type)
	look["head"] = head
	look["body"] = body
	look["hands"] = hands
	look["legs"] = legs
	look["main"] = CreatedFighters.COLORS[4]
	look["second"] = CreatedFighters.COLORS[2]
	return look


func _show(look: Dictionary) -> FighterModel:
	_model.setup("custom", CreatedFighters.look_code(look))
	_model.animate(0.0)
	return _model


func _meshes(model: FighterModel) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		found.append(node)
	return found


func _materials(model: FighterModel) -> int:
	var seen: Dictionary = {}
	for mesh: MeshInstance3D in _meshes(model):
		if mesh.material_override != null:
			seen[mesh.material_override] = true
	return seen.size()


func _box(model: FighterModel) -> String:
	var box: AABB = AABB()
	var first: bool = true
	for mesh: MeshInstance3D in _meshes(model):
		var to_model: Transform3D = model.global_transform.affine_inverse() * mesh.global_transform
		var inside: AABB = to_model * mesh.get_aabb()
		box = inside if first else box.merge(inside)
		first = false
	return "%.3f,%.3f,%.3f" % [box.size.x, box.size.y, box.size.z]


func _signature(model: FighterModel) -> Array[String]:
	var result: Array[String] = []
	for mesh: MeshInstance3D in _meshes(model):
		var colour: String = ""
		if mesh.material_override is ShaderMaterial:
			var shader: ShaderMaterial = mesh.material_override
			colour = (shader.get_shader_parameter("albedo") as Color).to_html()
		var place: String = "%s/%d" % [model.get_path_to(mesh.get_parent()), mesh.get_index()]
		var shape: String = "%s%s" % [mesh.mesh.get_class(), mesh.mesh.get_aabb().size]
		result.append("%s|%s|%s|%s|%s" % [place, shape, mesh.position, mesh.scale, colour])
	return result


func _named(model: FighterModel, prefix: String) -> int:
	return model.find_children("%s*" % prefix, "MeshInstance3D", true, false).size()


func _group_meshes(model: FighterModel, group_name: String) -> int:
	var group: Node = model.find_child(group_name, true, false)
	if group == null:
		return 0
	return group.find_children("*", "MeshInstance3D", true, false).size()


func _all_looks() -> Array[Dictionary]:
	var looks: Array[Dictionary] = []
	for type: String in FighterTypes.IDS:
		for head: int in CreatedFighters.HEADS:
			for body: int in CreatedFighters.BODIES:
				for hands: int in CreatedFighters.HANDS:
					for legs: int in CreatedFighters.LEGS:
						looks.append(_look(type, head, body, hands, legs))
	return looks


func _one_new_part_looks() -> Array[Dictionary]:
	var looks: Array[Dictionary] = []
	for type: String in FighterTypes.IDS:
		for head: int in NEW_HEADS:
			looks.append(_look(type, head, 0))
		for body: int in NEW_BODIES:
			looks.append(_look(type, 0, body))
		for hands: int in NEW_HANDS:
			looks.append(_look(type, 0, 0, hands))
		for legs: int in NEW_LEGS:
			looks.append(_look(type, 0, 0, 0, legs))
	return looks


func test_every_combination_of_the_parts_builds_with_its_named_groups() -> void:
	var count: int = 0
	for look: Dictionary in _all_looks():
		var model: FighterModel = _show(look)
		var label: String = CreatedFighters.look_code(look)
		assert_eq(model.fighter_id, "custom", label)
		for group_name: String in ["HeadShape", "BodyShape", "Accessory"]:
			assert_not_null(
				model.find_child(group_name, true, false), "%s %s" % [label, group_name]
			)
		count += 1
	assert_eq(count, 5 * 5 * 5 * 3 * 3, "every type × head × body × hands × legs")


func test_an_old_look_is_drawn_exactly_as_before() -> void:
	for key: String in OLD_LOOKS:
		var parts: PackedStringArray = key.split(",")
		var model: FighterModel = _show(_look("tank", int(parts[0]), int(parts[1])))
		assert_eq("%d|%s" % [_meshes(model).size(), _box(model)], OLD_LOOKS[key], key)
	var all: Array[String] = []
	for type: String in FighterTypes.IDS:
		for head: int in 3:
			for body: int in 3:
				all.append_array(_signature(_show(_look(type, head, body))))
	assert_eq(str(all).hash(), OLD_HASH, "45 old looks: same parts, places and colours")


func test_each_new_part_changes_the_look_and_adds_meshes() -> void:
	var base: FighterModel = _show(_look("tank", 0, 0))
	var base_signature: Array[String] = _signature(base)
	var base_head: int = _group_meshes(base, "HeadShape")
	var base_body: int = _group_meshes(base, "BodyShape")
	var base_meshes: int = _meshes(base).size()
	for head: int in NEW_HEADS:
		var model: FighterModel = _show(_look("tank", head, 0))
		assert_ne(_signature(model), base_signature, "head %d differs" % head)
		assert_gt(_group_meshes(model, "HeadShape"), base_head, "head %d adds meshes" % head)
	for body: int in NEW_BODIES:
		var model: FighterModel = _show(_look("tank", 0, body))
		assert_ne(_signature(model), base_signature, "body %d differs" % body)
		assert_gt(_group_meshes(model, "BodyShape"), base_body, "body %d adds meshes" % body)
	for hands: int in NEW_HANDS:
		var model: FighterModel = _show(_look("tank", 0, 0, hands))
		assert_ne(_signature(model), base_signature, "hands %d differ" % hands)
		assert_gt(_meshes(model).size(), base_meshes, "hands %d add meshes" % hands)
	for legs: int in NEW_LEGS:
		var model: FighterModel = _show(_look("tank", 0, 0, 0, legs))
		assert_ne(_signature(model), base_signature, "legs %d differ" % legs)
		assert_gt(_meshes(model).size(), base_meshes, "legs %d add meshes" % legs)


func test_two_new_parts_of_a_kind_differ_from_each_other() -> void:
	var seen: Dictionary = {}
	for head: int in CreatedFighters.HEADS:
		seen[str(_signature(_show(_look("tank", head, 0))))] = head
	assert_eq(seen.size(), 5, "five different heads")
	seen.clear()
	for body: int in CreatedFighters.BODIES:
		seen[str(_signature(_show(_look("tank", 0, body))))] = body
	assert_eq(seen.size(), 5, "five different bodies")
	seen.clear()
	for hands: int in CreatedFighters.HANDS:
		seen[str(_signature(_show(_look("tank", 0, 0, hands))))] = hands
	assert_eq(seen.size(), 3, "three different hands")
	seen.clear()
	for legs: int in CreatedFighters.LEGS:
		seen[str(_signature(_show(_look("tank", 0, 0, 0, legs))))] = legs
	assert_eq(seen.size(), 3, "three different legs")


func test_hands_one_and_two_replace_the_hand_spheres_on_every_body() -> void:
	for body: int in CreatedFighters.BODIES:
		assert_eq(_named(_show(_look("tank", 0, body, 0)), "Hand"), 2, "body %d: two hands" % body)
		for hands: int in NEW_HANDS:
			var model: FighterModel = _show(_look("tank", 0, body, hands))
			assert_eq(_named(model, "Hand"), 0, "body %d hands %d: no hand spheres" % [body, hands])
			var kind: String = "Fist" if hands == 1 else "Claw"
			assert_gte(_named(model, kind), 2, "body %d: %s on both arms" % [body, kind])
			for piece: Node in model.find_children("%s*" % kind, "MeshInstance3D", true, false):
				var at: Vector3 = (piece as MeshInstance3D).global_position
				assert_gt(absf(at.x), 0.4, "%s is at the end of an arm" % kind)
				assert_lt(at.y, 1.1, "%s hangs below the shoulder" % kind)


func test_legs_one_and_two_replace_the_two_legs_and_feet() -> void:
	var old: FighterModel = _show(_look("tank", 0, 0))
	assert_eq(_group_meshes(old, "LegShape"), 0, "legs 0 have no group of their own")
	var old_meshes: int = _meshes(old).size()
	for legs: int in NEW_LEGS:
		var model: FighterModel = _show(_look("tank", 0, 0, 0, legs))
		assert_gt(
			_group_meshes(model, "LegShape"), 4, "legs %d: more than two legs and feet" % legs
		)
		var low: float = INF
		for mesh: MeshInstance3D in model.find_child("LegShape", true, false).get_children():
			low = minf(low, (mesh.global_transform * mesh.get_aabb()).position.y)
		assert_almost_eq(low, 0.0, 0.1, "legs %d stand on the ground" % legs)
		assert_eq(
			_meshes(model).size() - _group_meshes(model, "LegShape"),
			old_meshes - 4,
			"the rest of the model is the same without the old legs"
		)


func test_the_models_stay_inside_the_budget_of_the_other_fighters() -> void:
	var most_meshes: int = 0
	var most_materials: int = 0
	for look: Dictionary in _all_looks():
		var model: FighterModel = _show(look)
		most_meshes = maxi(most_meshes, _meshes(model).size())
		most_materials = maxi(most_materials, _materials(model))
	gut.p(
		"most meshes %d (ceiling %d), most materials %d" % [most_meshes, MAX_MESHES, most_materials]
	)
	assert_lte(most_meshes, MAX_MESHES, "meshes")
	assert_lte(most_materials, MAX_MATERIALS, "materials")


func test_the_model_stays_in_the_height_of_a_fighter() -> void:
	for look: Dictionary in _one_new_part_looks():
		var model: FighterModel = _show(look)
		var parts: PackedStringArray = _box(model).split(",")
		assert_lt(float(parts[1]), 2.8, "%s is not taller than the tallest" % look)
		assert_lt(float(parts[0]), 2.6, "%s is not wider than the widest" % look)


func test_it_moves_and_turns_see_through_with_every_new_part() -> void:
	for look: Dictionary in _one_new_part_looks():
		var label: String = CreatedFighters.look_code(look)
		var model: FighterModel = _show(look)
		var resting: Transform3D = model.get_body().transform
		model.animate(0.7)
		assert_ne(model.get_body().transform, resting, "%s idles" % label)
		model.running = true
		model.animate(0.1)
		assert_gt(model.get_rig().rotation.x, 0.1, "%s leans when it runs" % label)
		model.running = false
		model.play_attack()
		model.animate(0.2)
		assert_gt(model.attack_left, -1.0, "%s attacks" % label)
		var solid: Dictionary = {}
		for mesh: MeshInstance3D in _meshes(model):
			solid[mesh] = mesh.material_override
		model.set_see_through(true)
		for mesh: MeshInstance3D in _meshes(model):
			if mesh.name != "Shadow":
				assert_true(mesh.material_override is BaseMaterial3D, "%s %s" % [label, mesh.name])
		model.set_see_through(false)
		for mesh: MeshInstance3D in _meshes(model):
			assert_eq(mesh.material_override, solid[mesh], "%s solid again" % label)


func test_animating_allocates_no_nodes_with_the_new_parts() -> void:
	var model: FighterModel = _show(_look("tank", 4, 4, 2, 1))
	model.animate(0.0)
	var parts: int = model.find_children("*", "Node3D", true, false).size()
	for step: int in 60:
		model.animate(step / 60.0)
	assert_eq(model.find_children("*", "Node3D", true, false).size(), parts)
