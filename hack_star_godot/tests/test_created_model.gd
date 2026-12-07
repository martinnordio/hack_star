extends GutTest
## The parametric 3D model of a created fighter (spec 15 Step 9, D16, D17; S8, S36): 5 types × 3
## heads × 3 bodies × 2 colours build from primitive meshes, the same on every device, from a look
## code or from the account's row. Headless runs cannot render, so the model is checked by its
## parts, names and colours.

const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")
const STAGE_SCENE: PackedScene = preload("res://scenes/ui/fighter_stage.tscn")
const COLOUR_PAIRS: Array[Array] = [[4, 2], [0, 6]]

var _model: FighterModel


func before_each() -> void:
	GameState.reset()
	_model = MODEL_SCENE.instantiate()
	add_child_autofree(_model)


func after_all() -> void:
	GameState.reset()


func _look(type: String, head: int, body: int, main: int = 4, second: int = 2) -> Dictionary:
	var look: Dictionary = CreatedFighters.default_look(type)
	look["head"] = head
	look["body"] = body
	look["main"] = CreatedFighters.COLORS[main]
	look["second"] = CreatedFighters.COLORS[second]
	return look


func _show(look: Dictionary) -> FighterModel:
	_model.setup("custom", CreatedFighters.look_code(look))
	return _model


func _meshes(model: FighterModel) -> Array[Node]:
	return model.find_children("*", "MeshInstance3D", true, false)


# What the model looks like as text: every mesh by path, size, place and colour.
func _signature(model: FighterModel) -> Array[String]:
	var result: Array[String] = []
	for mesh: MeshInstance3D in _meshes(model):
		var colour: String = ""
		var material: Material = mesh.material_override
		if material is ShaderMaterial:
			colour = (material as ShaderMaterial).get_shader_parameter("albedo").to_html()
		var place: String = "%s/%d" % [model.get_path_to(mesh.get_parent()), mesh.get_index()]
		var shape: String = "%s%s" % [mesh.mesh.get_class(), mesh.mesh.get_aabb().size]
		var line: String = "%s|%s|%s|%s|%s" % [place, shape, mesh.position, mesh.scale, colour]
		result.append(line)
	return result


func test_every_type_head_body_and_colour_builds_with_its_named_parts() -> void:
	var count: int = 0
	for colours: Array in COLOUR_PAIRS:
		for type: String in FighterTypes.IDS:
			for head: int in CreatedFighters.HEADS:
				for body: int in CreatedFighters.BODIES:
					var look: Dictionary = _look(type, head, body, int(colours[0]), int(colours[1]))
					var model: FighterModel = _show(look)
					var label: String = CreatedFighters.look_code(look)
					assert_eq(model.fighter_id, "custom", label)
					assert_eq(model.skin_id, label, label)
					var meshes: int = _meshes(model).size()
					assert_gte(meshes, 15, "%s has at least 15 meshes" % label)
					assert_lte(meshes, 70, "%s has at most 70 meshes" % label)
					for part_name: String in ["HeadShape", "BodyShape", "Accessory"]:
						assert_not_null(
							model.find_child(part_name, true, false), "%s %s" % [label, part_name]
						)
					count += 1
	assert_eq(count, 250, "5 types × 5 heads × 5 bodies × 2 colour pairs")


func test_the_same_look_built_twice_is_the_same_model() -> void:
	var look: Dictionary = _look("thrower", 2, 1)
	var first: Array[String] = _signature(_show(look))
	var other: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(other)
	other.setup("custom", CreatedFighters.look_code(look))
	var second: Array[String] = _signature(other)
	assert_eq(first.size(), second.size())
	assert_eq(first, second, "same parts, names, places and colours")


func test_the_main_colour_is_the_looks_main_colour() -> void:
	for index: int in CreatedFighters.COLORS.size():
		var model: FighterModel = _show(_look("tank", 0, 0, index, 0))
		assert_eq(model.main_color, Color(CreatedFighters.COLORS[index]))
	var body_mesh: MeshInstance3D = _model.find_child("BodyShape", true, false).get_child(0)
	var body_colour: Color = (body_mesh.material_override as ShaderMaterial).get_shader_parameter(
		"albedo"
	)
	assert_eq(body_colour, _model.main_color, "the body is the main colour")


func test_two_looks_that_differ_in_one_choice_differ_in_the_model() -> void:
	var base: Array[String] = _signature(_show(_look("tank", 0, 0)))
	var changed: Dictionary[String, Dictionary] = {
		"a head": _look("tank", 1, 0),
		"another head": _look("tank", 2, 0),
		"a body": _look("tank", 0, 1),
		"another body": _look("tank", 0, 2),
		"a type": _look("speedy", 0, 0),
		"the main colour": _look("tank", 0, 0, 5, 2),
		"the second colour": _look("tank", 0, 0, 4, 6),
	}
	for what: String in changed:
		assert_ne(_signature(_show(changed[what])), base, "%s changes the model" % what)
	assert_eq(_signature(_show(_look("tank", 0, 0))), base, "and back")


func test_the_five_types_have_five_different_accessories() -> void:
	var seen: Array[String] = []
	for type: String in FighterTypes.IDS:
		_show(_look(type, 0, 0))
		var accessory: Node = _model.find_child("Accessory", true, false)
		assert_gte(accessory.get_child_count(), 4, "%s has an accessory of its own" % type)
		var parts: String = str(
			accessory.get_children().map(
				func(n: Node) -> String: return "%s%s" % [n.position, n.scale]
			)
		)
		assert_false(seen.has(parts), "%s differs from the types before it" % type)
		seen.append(parts)


func test_the_look_code_and_the_row_give_the_same_model() -> void:
	var look: Dictionary = _look("sharpshooter", 1, 2, 6, 3)
	var entry: Dictionary = {"id": "custom", "name": "Zap", "look": look, "skins": [], "rev": 0}
	Fighters.use_created([entry])
	var from_code: Array[String] = _signature(_show(look))
	_model.setup("custom", Fighters.DEFAULT_SKIN)
	assert_eq(_model.skin_id, Fighters.DEFAULT_SKIN)
	assert_eq(_model.fighter_id, "custom")
	assert_eq(_signature(_model), from_code)
	assert_eq(_model.main_color, Color(look["main"]))


func test_a_friends_look_code_wins_over_the_own_row_with_the_same_id() -> void:
	var own: Dictionary = {
		"id": "custom", "name": "Own", "look": _look("tank", 0, 0), "skins": [], "rev": 0
	}
	Fighters.use_created([own])
	var friend: Dictionary = _look("spreader", 2, 2, 7, 1)
	_model.setup("custom", CreatedFighters.look_code(friend))
	assert_eq(_model.main_color, Color(CreatedFighters.COLORS[7]))
	assert_eq(_model.skin_id, CreatedFighters.look_code(friend))


func test_it_turns_see_through_in_a_bush_and_back() -> void:
	var model: FighterModel = _show(_look("speedy", 1, 1))
	var solid: Dictionary = {}
	for mesh: MeshInstance3D in _meshes(model):
		solid[mesh] = mesh.material_override
	model.set_see_through(true)
	for mesh: MeshInstance3D in _meshes(model):
		if mesh.name != "Shadow":
			assert_true(mesh.material_override is BaseMaterial3D, "%s is see-through" % mesh.name)
	model.set_see_through(false)
	for mesh: MeshInstance3D in _meshes(model):
		assert_eq(mesh.material_override, solid[mesh], "%s is solid again" % mesh.name)


func test_it_moves_like_the_other_fighters() -> void:
	var model: FighterModel = _show(_look("thrower", 0, 2))
	model.idle_enabled = false
	model.animate(0.0)
	var resting: Transform3D = model.get_body().transform
	model.animate(0.7)
	assert_ne(model.get_body().transform, resting, "it breathes and sways")
	model.running = true
	model.animate(0.1)
	assert_gt(model.get_rig().rotation.x, 0.1, "it leans forward when it runs")


func test_setup_again_replaces_the_previous_fighter() -> void:
	_show(_look("tank", 0, 0))
	_show(_look("spreader", 2, 2))
	assert_eq(_model.get_children().size(), 1, "one rig")
	assert_eq(_model.find_children("HeadShape", "", true, false).size(), 1, "one head")
	assert_eq(_model.find_children("Accessory", "", true, false).size(), 1, "one accessory")
	_model.setup("rocko")
	assert_eq(_model.fighter_id, "rocko")
	assert_null(_model.find_child("HeadShape", true, false), "the created parts are gone")
	_model.setup("custom-2", CreatedFighters.look_code(_look("tank", 1, 1)))
	assert_eq(_model.fighter_id, "custom-2")
	assert_null(_model.find_child("RockBlocks", true, false), "Rocko's parts are gone")


func test_a_skin_that_is_not_a_look_code_shows_the_row_or_blaze() -> void:
	var entry: Dictionary = {
		"id": "custom", "name": "Zap", "look": _look("tank", 2, 0, 6, 0), "skins": [], "rev": 0
	}
	_model.setup("custom", "zzz")
	assert_eq(_model.fighter_id, "blaze", "no row: the stand-in")
	assert_eq(_model.skin_id, Fighters.DEFAULT_SKIN)
	Fighters.use_created([entry])
	_model.setup("custom", "zzz")
	assert_eq(_model.fighter_id, "custom", "the row's look")
	assert_eq(_model.skin_id, Fighters.DEFAULT_SKIN)
	assert_eq(_model.main_color, Color(CreatedFighters.COLORS[6]))
	_model.setup("custom-3", "default")
	assert_eq(_model.fighter_id, "blaze", "another id with no row")


func test_a_look_code_this_version_cannot_draw_is_not_built() -> void:
	var long_code: String = "L00030%s%s" % [CreatedFighters.COLORS[4], CreatedFighters.COLORS[2]]
	assert_true(CreatedFighters.parse_look_code(long_code).is_empty(), "hands 3 does not exist")
	_model.setup("custom", long_code)
	assert_eq(_model.fighter_id, "blaze", "the stand-in, not an error")


func test_the_stage_and_the_pictures_accept_a_created_id_with_a_look_code() -> void:
	var look: Dictionary = _look("tank", 1, 1)
	var code: String = CreatedFighters.look_code(look)
	var stage: FighterStage = STAGE_SCENE.instantiate()
	stage.size = Vector2(300, 400)
	add_child_autofree(stage)
	stage.show_fighter("custom", code)
	assert_eq(stage.model.fighter_id, "custom")
	assert_eq(stage.model.skin_id, code)
	assert_eq(stage.rarity_color(), Rarity.color(CreatedFighters.RARITY), "Epic without a row")
	assert_eq(FighterPictures.key("custom", code), "custom/%s" % code)
	assert_null(FighterPictures.cached_skin("custom", code), "not rendered yet")
	var picture: ImageTexture = ImageTexture.new()
	GameState.pictures[FighterPictures.key("custom", code)] = picture
	assert_eq(FighterPictures.cached_skin("custom", code), picture)
	await FighterPictures.ensure_one(self, "custom", code)
	pass_test("a headless run renders nothing and does not fail")
