extends GutTest
## The detail and the budget of the five new fighters (spec 15 S16, S17, D22–D24): the
## side-by-side list that stands in for a gallery page (headless runs have no renderer), so for
## each new fighter it prints and checks its parts, its shiny or glowing parts, its moving parts
## and its materials against the largest of the ten fighters of spec 13, and the budget that
## keeps a match smooth on an iPad: meshes and materials per fighter, meshes in the worst match
## (nine new fighters), no node made while animating, and whole matches with the new fighters
## (the simulation of the rules and a built `MatchArena`). Smoothness on a real iPad is the
## author's check at the Review.

const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const TEST_SAVE: String = "user://test/new_fighters_detail_save.json"
const NEW_IDS: Array[String] = ["marina", "drako", "spectra", "mecha", "zeus"]
## The most meshes of the ten fighters of spec 13 (Kira, measured by `_largest_today`): the
## ceiling of a new fighter is three times it (D24).
const MAX_MESHES: int = 114
const MAX_MATERIALS: int = 24
## The worst match: `RoomMatch.MAX_FIGHTERS` fighters, all of them new.
const MAX_MATCH_MESHES: int = RoomMatch.MAX_FIGHTERS * MAX_MESHES
const MATCH_BOTS: int = 8
const MIN_SHINY_PARTS: int = 4
const MIN_MOVING_PARTS: int = 3
const NOT_MOVING: Array[String] = ["Rig", "Body", "Head"]

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()


func before_each() -> void:
	GameState.save_path = TEST_SAVE
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()


func _model(fighter_id: String) -> FighterModel:
	var model: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(model)
	model.setup(fighter_id)
	model.idle_enabled = false
	return model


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


func _is_shiny(material: Material) -> bool:
	if not (material is ShaderMaterial):
		return false
	var shader: ShaderMaterial = material
	var shine: Variant = shader.get_shader_parameter("shine_strength")
	var glow: Variant = shader.get_shader_parameter("emission_energy")
	return (shine != null and float(shine) > 0.0) or (glow != null and float(glow) > 0.0)


func _shiny_parts(model: FighterModel) -> int:
	var count: int = 0
	for mesh: MeshInstance3D in _meshes(model):
		if _is_shiny(mesh.material_override):
			count += 1
	return count


func _moving(fighter_id: String) -> Array[String]:
	var script: Variant = ShapeFighters.MODELS[fighter_id]
	return script.MOVING


func _largest_today() -> int:
	var largest: int = 0
	for fighter_id: String in Fighters.ids().slice(0, 10):
		largest = maxi(largest, _meshes(_model(fighter_id)).size())
	return largest


func _moves(model: FighterModel, group_name: String) -> bool:
	var group: Node3D = model.find_child(group_name, true, false)
	if group == null:
		return false
	model.animate(0.4)
	var first: Transform3D = group.transform
	model.animate(1.3)
	return group.transform != first


func test_the_list_prints_every_new_fighter_next_to_the_largest_of_today() -> void:
	var largest: int = _largest_today()
	gut.p("largest of today: %d meshes (3 x = %d)" % [largest, 3 * largest])
	assert_eq(MAX_MESHES, 3 * largest, "MAX_MESHES is three times the largest of the ten")
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		var meshes: int = _meshes(model).size()
		var moving: int = 0
		for group_name: String in _moving(fighter_id):
			moving += 1 if _moves(model, group_name) else 0
		gut.p(
			(
				"%s: %d meshes (%.1f x), %d shiny or glowing, %d moving groups, %d materials"
				% [
					fighter_id,
					meshes,
					meshes / float(largest),
					_shiny_parts(model),
					moving,
					_materials(model)
				]
			)
		)
		assert_gte(meshes, 2 * largest, "%s has at least twice the parts" % fighter_id)


func test_each_has_shiny_or_glowing_parts() -> void:
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		assert_gte(_shiny_parts(model), MIN_SHINY_PARTS, "%s shines or glows" % fighter_id)


func test_each_has_three_parts_that_move_on_their_own_in_the_idle() -> void:
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		var names: Array[String] = _moving(fighter_id)
		assert_gte(names.size(), MIN_MOVING_PARTS, fighter_id)
		for group_name: String in names:
			assert_false(
				group_name in NOT_MOVING, "%s: %s is not the whole body" % [fighter_id, group_name]
			)
			assert_true(_moves(model, group_name), "%s: %s moves" % [fighter_id, group_name])


func test_a_running_fighter_moves_the_parts_too() -> void:
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		model.running = true
		for group_name: String in _moving(fighter_id):
			assert_true(
				_moves(model, group_name), "%s: %s moves when running" % [fighter_id, group_name]
			)


func test_each_has_the_parts_of_its_idea() -> void:
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		for part_name: String in ShapeFighters.idea_parts(fighter_id):
			var part: Node = model.find_child(part_name, true, false)
			assert_not_null(part, "%s has %s" % [fighter_id, part_name])
			if part != null:
				assert_gt(
					part.find_children("*", "MeshInstance3D", true, false).size(), 0, part_name
				)


func test_the_budget_of_meshes_and_materials_per_fighter() -> void:
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		assert_lte(_meshes(model).size(), MAX_MESHES, "%s meshes" % fighter_id)
		assert_lte(_materials(model), MAX_MATERIALS, "%s materials" % fighter_id)


func test_animating_allocates_no_nodes() -> void:
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		model.animate(0.0)
		var nodes: float = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		var parts: int = model.find_children("*", "Node3D", true, false).size()
		for step: int in 120:
			model.animate(step / 60.0)
		model.running = true
		model.play_attack()
		for step: int in 60:
			model.animate(step / 60.0)
		assert_eq(Performance.get_monitor(Performance.OBJECT_NODE_COUNT), nodes, fighter_id)
		assert_eq(model.find_children("*", "Node3D", true, false).size(), parts, fighter_id)


func test_each_turns_see_through_in_a_bush_and_back() -> void:
	for fighter_id: String in NEW_IDS:
		var model: FighterModel = _model(fighter_id)
		var solid: Dictionary = {}
		for mesh: MeshInstance3D in _meshes(model):
			solid[mesh] = mesh.material_override
		model.set_see_through(true)
		for mesh: MeshInstance3D in _meshes(model):
			if mesh.name != "Shadow":
				assert_true(
					mesh.material_override is BaseMaterial3D, "%s %s" % [fighter_id, mesh.name]
				)
		model.set_see_through(false)
		for mesh: MeshInstance3D in _meshes(model):
			assert_eq(mesh.material_override, solid[mesh], "%s is solid again" % mesh.name)


func test_the_worst_match_of_nine_new_fighters_stays_within_the_mesh_budget() -> void:
	var total: int = 0
	for index: int in RoomMatch.MAX_FIGHTERS:
		total += _meshes(_model(NEW_IDS[index % NEW_IDS.size()])).size()
	gut.p("worst match: %d meshes in all (ceiling %d)" % [total, MAX_MATCH_MESHES])
	assert_lte(total, MAX_MATCH_MESHES, "nine new fighters in one scene")
	var today: int = _largest_today() * RoomMatch.MAX_FIGHTERS
	assert_lte(total, 3 * today, "at most three times a match of the largest of today")


func test_a_simulated_match_with_the_type_of_every_new_fighter_runs_to_the_end() -> void:
	var types: Array[String] = []
	for fighter_id: String in NEW_IDS:
		types.append(FighterTypes.of_fighter(fighter_id))
	assert_eq(types.size(), 5)
	var settings: MatchSettings = MatchSettings.new()
	settings.bot_level = "hard"
	settings.match_seconds = 20.0
	settings.overtime_seconds = 5.0
	var played: Dictionary = BotMatchSim.run_match(types, 5, settings)
	assert_lte(float(played["seconds"]), 25.0 + BotMatchSim.STEP_SECONDS, "it ends")
	assert_eq((played["health"] as Array).size(), types.size())
	ArenaLayout.use(Worlds.CANYON)


## The seeds whose bots, together, include every new fighter (the player is Blaze).
func _seeds_with_every_new_fighter() -> Array[int]:
	var seeds: Array[int] = []
	var missing: Array[String] = NEW_IDS.duplicate()
	for seed_value: int in range(1, 80):
		var arena: MatchArena = autofree(MATCH_SCENE.instantiate())
		arena._player_fighter = "blaze"
		arena._settings = MatchSettings.new()
		arena._settings.bot_count = MATCH_BOTS
		arena.rng.seed = seed_value
		var gained: bool = false
		for fighter_id: String in arena._bot_fighter_ids():
			if fighter_id in missing:
				missing.erase(fighter_id)
				gained = true
		if gained:
			seeds.append(seed_value)
		if missing.is_empty():
			break
	return seeds


func test_a_built_match_with_every_new_fighter_among_the_bots_runs_to_the_end() -> void:
	var seeds: Array[int] = _seeds_with_every_new_fighter()
	assert_gt(seeds.size(), 0)
	GameState.match_settings.bot_count = MATCH_BOTS
	GameState.match_settings.countdown_seconds = 0
	GameState.match_settings.match_seconds = 1.0
	GameState.match_settings.overtime_seconds = 0.0
	var seen: Dictionary = {}
	for seed_value: int in seeds:
		var arena: MatchArena = MATCH_SCENE.instantiate()
		arena.rng.seed = seed_value
		arena.read_player_input = false
		add_child_autofree(arena)
		await wait_physics_frames(2)
		assert_eq(arena.fighters.size(), MATCH_BOTS + 1, "the player and eight bots")
		for bot: Fighter in arena.bots():
			seen[bot.model.fighter_id] = true
		var frames: int = 0
		while arena.match_state.phase != Match.Phase.OVER and frames < 400:
			await wait_physics_frames(1)
			frames += 1
		assert_eq(arena.match_state.phase, Match.Phase.OVER, "seed %d runs to the end" % seed_value)
		arena.queue_free()
		await wait_process_frames(2)
	for fighter_id: String in NEW_IDS:
		assert_true(seen.has(fighter_id), "%s played among the bots" % fighter_id)
