extends GutTest
## The skin extras and the 18 skins of the six original fighters (spec 15 S14, D25): every new
## skin builds with an `Extra` part and its own colours, the older looks are unchanged, and every
## room skin key fits the server's 20 characters. Headless runs cannot take a screenshot, so
## parts, colours and materials are read instead.

const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")
const ORIGINALS: Array[String] = ["blaze", "rocko", "turbo", "frosty", "luna", "pixel"]
const OLD_SKINS: Array[String] = [
	"default", "lava", "phoenix", "crystal", "neon", "snow_king", "galaxy", "supernova", "glitch"
]
const MAX_SKIN_KEY: int = 20


func _model(fighter_id: String, skin_id: String) -> FighterModel:
	var model: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(model)
	model.setup(fighter_id, skin_id)
	return model


func _meshes(node: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for child: Node in node.get_children():
		if child is MeshInstance3D:
			found.append(child)
		found.append_array(_meshes(child))
	return found


func _distance(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func _new_skins() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for fighter_id: String in ORIGINALS:
		for skin: Dictionary in Fighters.get_fighter(fighter_id)["skins"]:
			if skin["id"] not in OLD_SKINS:
				result.append({"fighter": fighter_id, "skin": skin})
	return result


func test_every_new_skin_has_an_extra_part_and_the_older_looks_have_none() -> void:
	assert_eq(_new_skins().size(), 18)
	for entry: Dictionary in _new_skins():
		var model: FighterModel = _model(entry["fighter"], entry["skin"]["id"])
		var label: String = "%s %s" % [entry["fighter"], entry["skin"]["name"]]
		assert_eq(model.skin_id, entry["skin"]["id"], label)
		var extra: Node = model.find_child(SkinExtras.GROUP_NAME, true, false)
		assert_not_null(extra, "%s has an Extra part" % label)
		if extra != null:
			assert_gte(_meshes(extra).size(), 3, "%s: the Extra is a few shapes" % label)
	for fighter_id: String in ORIGINALS:
		for skin: Dictionary in Fighters.get_fighter(fighter_id)["skins"]:
			if skin["id"] in OLD_SKINS:
				var model: FighterModel = _model(fighter_id, skin["id"])
				assert_null(model.find_child(SkinExtras.GROUP_NAME, true, false), skin["name"])


func test_a_new_skin_differs_from_all_the_other_looks_of_its_fighter() -> void:
	for entry: Dictionary in _new_skins():
		var fighter_id: String = entry["fighter"]
		var main: Color = _model(fighter_id, entry["skin"]["id"]).main_color
		for other: Dictionary in Fighters.get_fighter(fighter_id)["skins"]:
			if other["id"] == entry["skin"]["id"]:
				continue
			var other_main: Color = _model(fighter_id, other["id"]).main_color
			assert_gt(
				_distance(main, other_main),
				0.1,
				"%s %s differs from %s" % [fighter_id, entry["skin"]["name"], other["name"]]
			)


func test_the_extras_of_the_skins_of_one_fighter_are_all_different() -> void:
	for fighter_id: String in ORIGINALS:
		var extras: Array[String] = []
		for skin: Dictionary in Fighters.get_fighter(fighter_id)["skins"]:
			var look: Dictionary = (
				OriginalSkins.merged(fighter_id, FighterModel.LOOKS[fighter_id])[skin["id"]]
			)
			if look.has("extra"):
				assert_false(look["extra"] in extras, "%s %s" % [fighter_id, skin["name"]])
				extras.append(look["extra"])
		assert_eq(extras.size(), 3, "%s: three new skins with an extra" % fighter_id)


func test_the_older_looks_are_unchanged() -> void:
	assert_eq(FighterModel.LOOKS["blaze"].keys(), ["default", "lava", "phoenix"])
	assert_eq(FighterModel.LOOKS["blaze"]["default"]["main"], Color("e8322b"))
	assert_eq(FighterModel.LOOKS["luna"]["galaxy"]["main"], Color("141a4a"))
	var merged: Dictionary = OriginalSkins.merged("blaze", FighterModel.LOOKS["blaze"])
	assert_eq(merged.size(), 6)
	assert_eq(FighterModel.LOOKS["blaze"].size(), 3, "the table of the model is not changed")
	assert_eq(OriginalSkins.merged("nobody", {}).size(), 0)


func test_an_extra_is_built_for_every_id_on_the_head_or_the_body() -> void:
	var model: FighterModel = _model("blaze", "default")
	assert_null(SkinExtras.add(model, "no_such_extra", {}), "an unknown id adds nothing")
	assert_eq(SkinExtras.ids().size(), 14)
	for extra_id: String in SkinExtras.ids():
		var built: FighterModel = _model("blaze", "default")
		var group: Node3D = SkinExtras.add(built, extra_id, {})
		assert_not_null(group, extra_id)
		assert_eq(group.name, SkinExtras.GROUP_NAME)
		assert_gt(_meshes(group).size(), 1, extra_id)
		var parent: Node3D = (
			built.get_head() if extra_id in SkinExtras.HEAD_EXTRAS else built.get_body()
		)
		assert_eq(group.get_parent(), parent, "%s moves with its %s" % [extra_id, parent.name])


func test_extras_use_the_shared_toon_materials_and_turn_see_through_with_the_fighter() -> void:
	var model: FighterModel = _model("turbo", "jungle")
	var extra: Node = model.find_child(SkinExtras.GROUP_NAME, true, false)
	for mesh: MeshInstance3D in _meshes(extra):
		assert_true(ToonMaterials.is_toon(mesh.material_override), mesh.name)
	model.set_see_through(true)
	for mesh: MeshInstance3D in _meshes(extra):
		assert_true(mesh.material_override is StandardMaterial3D, "%s fades" % mesh.name)
	model.set_see_through(false)
	for mesh: MeshInstance3D in _meshes(extra):
		assert_true(ToonMaterials.is_toon(mesh.material_override), "%s is solid again" % mesh.name)


func test_building_again_replaces_the_extra() -> void:
	var model: FighterModel = _model("rocko", "emerald")
	model.setup("rocko", "magma")
	assert_eq(model.find_children(SkinExtras.GROUP_NAME, "Node3D", true, false).size(), 1)
	model.setup("rocko", "default")
	assert_null(model.find_child(SkinExtras.GROUP_NAME, true, false))


func test_every_room_skin_key_fits_twenty_characters() -> void:
	for fighter_id: String in Fighters.ids():
		for skin: Dictionary in Fighters.get_fighter(fighter_id)["skins"]:
			var key: String = Fighters.skin_key(fighter_id, skin["id"])
			assert_lte(key.length(), MAX_SKIN_KEY, key)
