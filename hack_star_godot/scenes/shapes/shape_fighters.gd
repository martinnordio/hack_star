class_name ShapeFighters
extends RefCounted
## The fighters built from primitive shapes that are not one of the six originals of
## `FighterModel` (spec 13): one row per fighter, its look in its own file
## `scenes/shapes/<id>_model.gd` (a `LOOKS` table per skin, the `IDEA_PARTS` that make the idea
## recognisable and a static `build(model: FighterModel, look: Dictionary)` that adds shapes to the
## model's rig, body and head). It is the same shape as `DrawnFighters`; `FighterModel.setup` asks
## here after `DrawnFighters` and `CutoutFighters`, and gives a look with a `halo` colour the
## shared Legendary glow. Removing a fighter = its file, its row here, its entry in
## `Fighters.LIST` and its `SampleProgress` numbers.

const MODELS: Dictionary[String, GDScript] = {
	"coco": preload("res://scenes/shapes/coco_model.gd"),
	"sparky": preload("res://scenes/shapes/sparky_model.gd"),
	"clank": preload("res://scenes/shapes/clank_model.gd"),
	"kira": preload("res://scenes/shapes/kira_model.gd"),
}


static func has(fighter_id: String) -> bool:
	return MODELS.has(fighter_id)


## The looks of a fighter per skin id, like `FighterModel.LOOKS[fighter_id]`.
static func looks(fighter_id: String) -> Dictionary:
	var model_script: Variant = MODELS[fighter_id]
	return model_script.LOOKS


## The names of the parts that make the fighter recognisable.
static func idea_parts(fighter_id: String) -> Array[String]:
	var model_script: Variant = MODELS[fighter_id]
	return model_script.IDEA_PARTS


## Builds the fighter's shapes into `model` (already cleared by `FighterModel.setup`).
static func build(fighter_id: String, model: FighterModel, look: Dictionary) -> void:
	var model_script: Variant = MODELS[fighter_id]
	model_script.build(model, look)
