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
	"marina": preload("res://scenes/shapes/marina_model.gd"),
	"drako": preload("res://scenes/shapes/drako_model.gd"),
	"spectra": preload("res://scenes/shapes/spectra_model.gd"),
	"mecha": preload("res://scenes/shapes/mecha_model.gd"),
	"zeus": preload("res://scenes/shapes/zeus_model.gd"),
}


static func has(fighter_id: String) -> bool:
	return MODELS.has(fighter_id)


## The looks of a fighter per skin id, like `FighterModel.LOOKS[fighter_id]`. A skin's table in the
## model file may name only what differs from the fighter's Default look (spec 15 D25): the rest is
## taken from the Default, so the 27 skins of Step 19 stay short.
static func looks(fighter_id: String) -> Dictionary:
	var model_script: Variant = MODELS[fighter_id]
	var table: Dictionary = model_script.LOOKS
	var base: Dictionary = table[Fighters.DEFAULT_SKIN]
	var result: Dictionary = {}
	for skin_id: String in table:
		var look: Dictionary = base.duplicate()
		look.merge(table[skin_id], true)
		result[skin_id] = look
	return result


## The names of the parts that make the fighter recognisable.
static func idea_parts(fighter_id: String) -> Array[String]:
	var model_script: Variant = MODELS[fighter_id]
	return model_script.IDEA_PARTS


## Builds the fighter's shapes into `model` (already cleared by `FighterModel.setup`).
static func build(fighter_id: String, model: FighterModel, look: Dictionary) -> void:
	var model_script: Variant = MODELS[fighter_id]
	model_script.build(model, look)


## Moves a fighter's own parts (wings, tail, hair, board…) on top of `FighterModel.animate`, when
## its file has a static `animate(model, time, state)` (spec 15 D22); `state` is as for
## `DrawnFighters.animate`. It only sets transforms of parts that `build` made: no allocation.
static func animate(
	fighter_id: String, model: FighterModel, time: float, state: Dictionary
) -> void:
	var model_script: Variant = MODELS.get(fighter_id)
	if model_script != null and (model_script as GDScript).has_method("animate"):
		model_script.animate(model, time, state)
