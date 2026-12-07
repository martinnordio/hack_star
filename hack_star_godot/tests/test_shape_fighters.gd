extends GutTest
## The shape fighters of `ShapeFighters` (spec 13, D5): the looks of the new fighters, built from
## primitive meshes by their own files in `scenes/shapes/`. Every test runs for every fighter in
## the registry, so adding one needs no change here. The Default colours are compared with the 11
## other fighters of the catalogue (the new four are in `Fighters.LIST` since Step 3), a skin's with
## the other looks of its own fighter.

const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")


func _model(fighter_id: String, skin_id: String = Fighters.DEFAULT_SKIN) -> FighterModel:
	var model: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(model)
	model.setup(fighter_id, skin_id)
	return model


func _distance(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func test_every_look_of_every_shape_fighter_builds_from_many_parts() -> void:
	assert_gt(ShapeFighters.MODELS.size(), 0)
	for fighter_id: String in ShapeFighters.MODELS:
		var looks: Dictionary = ShapeFighters.looks(fighter_id)
		assert_true(looks.has(Fighters.DEFAULT_SKIN), "%s has a Default look" % fighter_id)
		var skins: Array = Fighters.get_fighter(fighter_id)["skins"]
		assert_eq(
			looks.size(), skins.size(), "%s: a look for every skin of the catalogue" % fighter_id
		)
		for skin_id: String in looks:
			var model: FighterModel = _model(fighter_id, skin_id)
			assert_eq(model.fighter_id, fighter_id, "not the Blaze fallback")
			assert_eq(model.skin_id, skin_id)
			assert_eq(model.main_color, looks[skin_id]["main"])
			var parts: Array[Node] = model.find_children("*", "MeshInstance3D", true, false)
			assert_gt(parts.size(), 15, "%s %s is built from many parts" % [fighter_id, skin_id])


func test_every_shape_fighter_has_the_parts_of_its_idea() -> void:
	for fighter_id: String in ShapeFighters.MODELS:
		assert_eq(ShapeFighters.idea_parts(fighter_id).size(), 3, fighter_id)
		for skin_id: String in ShapeFighters.looks(fighter_id):
			var model: FighterModel = _model(fighter_id, skin_id)
			for part_name: String in ShapeFighters.idea_parts(fighter_id):
				var part: Node = model.find_child(part_name, true, false)
				assert_not_null(part, "%s %s has %s" % [fighter_id, skin_id, part_name])


func test_a_skin_changes_the_main_colour() -> void:
	for fighter_id: String in ShapeFighters.MODELS:
		var looks: Dictionary = ShapeFighters.looks(fighter_id)
		var default_color: Color = looks[Fighters.DEFAULT_SKIN]["main"]
		for skin_id: String in looks:
			if skin_id == Fighters.DEFAULT_SKIN:
				continue
			assert_gt(
				_distance(looks[skin_id]["main"], default_color),
				0.1,
				"%s %s differs from its Default" % [fighter_id, skin_id]
			)


func test_no_main_colour_is_near_one_of_the_existing_fighters() -> void:
	var existing: Array[Color] = []
	for fighter_id: String in Fighters.ids():
		if not ShapeFighters.has(fighter_id):
			existing.append(_model(fighter_id).main_color)
	assert_eq(existing.size(), 11, "the 11 fighters of the catalogue that are not shape fighters")
	var defaults: Array[Color] = []
	for fighter_id: String in ShapeFighters.MODELS:
		var looks: Dictionary = ShapeFighters.looks(fighter_id)
		defaults.append(looks[Fighters.DEFAULT_SKIN]["main"])
		var mains: Array[Color] = []
		for skin_id: String in looks:
			mains.append(looks[skin_id]["main"])
		for first: int in mains.size():
			for second: int in range(first + 1, mains.size()):
				assert_gt(
					_distance(mains[first], mains[second]), 0.1, "%s's looks differ" % fighter_id
				)
	for color: Color in defaults:
		for other: Color in existing:
			assert_gt(_distance(color, other), 0.1, "%s is not near %s" % [color, other])
	for first: int in defaults.size():
		for second: int in range(first + 1, defaults.size()):
			assert_gt(_distance(defaults[first], defaults[second]), 0.1, "the new looks differ")


func test_setup_again_replaces_the_previous_fighter() -> void:
	var model: FighterModel = _model("coco")
	assert_not_null(model.find_child("Coconut", true, false))
	model.setup("sparky")
	assert_eq(model.fighter_id, "sparky")
	assert_null(model.find_child("Coconut", true, false), "Coco's parts are gone")
	assert_not_null(model.find_child("Bolt", true, false))
	assert_eq(model.get_children().size(), 1, "one rig")
	model.setup("rocko")
	assert_null(model.find_child("Bolt", true, false), "a fighter of FighterModel replaces it too")


func test_only_legendary_skins_glow() -> void:
	for fighter_id: String in ShapeFighters.MODELS:
		for skin_id: String in ShapeFighters.looks(fighter_id):
			var model: FighterModel = _model(fighter_id, skin_id)
			var glows: bool = Fighters.get_skin(fighter_id, skin_id)["rarity"] == "Legendary"
			var label: String = "%s %s" % [fighter_id, skin_id]
			assert_eq(model.find_child("LegendaryHalo", true, false) != null, glows, label)
			assert_eq(model.find_child("Sparkles", true, false) != null, glows, label)
			var has_halo: bool = ShapeFighters.looks(fighter_id)[skin_id].has("halo")
			assert_eq(has_halo, glows, "%s has a halo colour only if Legendary" % label)


func test_a_shape_fighter_turns_see_through_in_a_bush_and_back() -> void:
	for fighter_id: String in ShapeFighters.MODELS:
		var model: FighterModel = _model(fighter_id)
		var meshes: Array[Node] = model.find_children("*", "MeshInstance3D", true, false)
		var solid: Dictionary = {}
		for mesh: MeshInstance3D in meshes:
			solid[mesh] = mesh.material_override
		model.set_see_through(true)
		for mesh: MeshInstance3D in meshes:
			if mesh.name == "Shadow":
				continue
			var material: Material = mesh.material_override
			assert_true(
				material is BaseMaterial3D, "%s %s is see-through" % [fighter_id, mesh.name]
			)
			if material is BaseMaterial3D:
				var mode: BaseMaterial3D.Transparency = (material as BaseMaterial3D).transparency
				assert_eq(mode, BaseMaterial3D.TRANSPARENCY_ALPHA)
		model.set_see_through(false)
		for mesh: MeshInstance3D in meshes:
			assert_eq(mesh.material_override, solid[mesh], "%s is solid again" % mesh.name)


func test_shape_fighters_move_like_the_others() -> void:
	for fighter_id: String in ShapeFighters.MODELS:
		var model: FighterModel = _model(fighter_id)
		model.idle_enabled = false
		var body: Node3D = model.get_body()
		model.animate(0.0)
		var resting: Transform3D = body.transform
		model.animate(0.7)
		assert_ne(body.transform, resting, "%s breathes and sways" % fighter_id)
		model.running = true
		model.animate(0.1)
		assert_gt(model.get_rig().rotation.x, 0.1, "%s leans forward when it runs" % fighter_id)


func test_the_six_originals_keep_their_looks_table() -> void:
	assert_eq(FighterModel.LOOKS.keys(), ["blaze", "rocko", "turbo", "frosty", "luna", "pixel"])
	for fighter_id: String in ShapeFighters.MODELS:
		assert_false(FighterModel.LOOKS.has(fighter_id), "%s is not in LOOKS" % fighter_id)
