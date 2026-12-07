extends RefCounted
## Sparky (spec 13): a robot dog full of electricity. Yellow plating with electric-blue lights,
## a visor with glowing eyes, a boxy snout, two antenna ears and a lightning-bolt tail that
## flickers. The Gold skin (Mythic) has gold plating with a glow. Built from shapes with
## `FighterModel`'s building blocks, so the idle, run and attack animations and the see-through
## work as for every fighter. An original look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("ffd21f"),
		"accent": Color("2fa8ff"),
		"frame": Color("3b4660"),
		"snout": Color("cfd6e0"),
		"dark": Color("1a1d2a"),
	},
	"gold":
	{
		"main": Color("c98a00"),
		"accent": Color("fff0a0"),
		"frame": Color("6b4a12"),
		"snout": Color("f5d36a"),
		"dark": Color("2a1d0a"),
		"glow": Color("ffb000"),
	},
	"ice_dog":
	{
		"main": Color("8fd8ff"),
		"accent": Color("ffffff"),
		"frame": Color("3a6a9a"),
		"snout": Color("e6f6ff"),
		"dark": Color("10243a"),
		"glow": Color("5fc8ff"),
		"extra": "scarf",
		"extra_color": Color("3a8ae0"),
		"extra_trim": Color("ffffff"),
		"extra_d": 0.3,
	},
	"hot_dog":
	{
		"main": Color("ff6a2a"),
		"accent": Color("ffd23f"),
		"frame": Color("7a2a1a"),
		"snout": Color("ffd9b0"),
		"dark": Color("2a0f0a"),
		"extra": "ribbon",
		"extra_color": Color("ffe14a"),
		"extra_trim": Color("ff2a2a"),
		"extra_d": 0.3,
	},
	"cyber":
	{
		"main": Color("7a2aff"),
		"accent": Color("3dffb0"),
		"frame": Color("1a1030"),
		"snout": Color("8a7ab8"),
		"dark": Color("0a0618"),
		"glow": Color("9d4dff"),
		"extra": "wings",
		"extra_color": Color("3dffb0"),
		"extra_trim": Color("7a2aff"),
		"extra_glow": Color("3dffb0"),
		"extra_d": 0.3,
	},
}
## The named parts that make the robot dog recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Snout", "Tail", "Bolt"]
## Where the bolt's zigzag pieces sit behind the body and how each one is turned (around z).
const BOLT_PIECES: Array[Vector4] = [
	Vector4(0.04, 0.8, -0.5, 0.6),
	Vector4(0.0, 1.05, -0.5, -0.6),
	Vector4(0.04, 1.3, -0.5, 0.6),
]


static func build(model: FighterModel, look: Dictionary) -> void:
	_legs(model, look)
	_body(model, look)
	_head(model, look)
	_tail(model, look)


static func _plating(look: Dictionary) -> Material:
	return ToonMaterials.toon(look["main"], look.get("glow", Color.BLACK), 0.35)


static func _light(look: Dictionary) -> Material:
	return ToonMaterials.toon(look["accent"], look["accent"], 1.0, false)


static func _toon(color: Color) -> Material:
	return ToonMaterials.toon(color)


static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var frame: Material = _toon(look["frame"])
	var plating: Material = _plating(look)
	for side: float in [-1.0, 1.0]:
		model.part(rig, FighterModel.box(0.22, 0.4, 0.26), frame, Vector3(side * 0.2, 0.24, 0.0))
		model.part(rig, FighterModel.box(0.28, 0.12, 0.4), plating, Vector3(side * 0.2, 0.07, 0.06))


static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var frame: Material = _toon(look["frame"])
	var torso: MeshInstance3D = model.part(
		body, FighterModel.box(0.8, 0.7, 0.6), _plating(look), Vector3(0.0, 0.85, 0.0)
	)
	torso.name = "Torso"
	model.part(body, FighterModel.box(0.5, 0.35, 0.05), frame, Vector3(0.0, 0.88, 0.31))
	model.part(body, FighterModel.box(0.3, 0.14, 0.05), _light(look), Vector3(0.0, 0.88, 0.34))
	for side: float in [-1.0, 1.0]:
		var arm_at: Vector3 = Vector3(side * 0.52, 0.84, 0.0)
		model.part(
			body,
			FighterModel.cylinder(0.08, 0.08, 0.45),
			frame,
			arm_at,
			Vector3(0.0, 0.0, side * 0.3)
		)
		model.part(body, FighterModel.sphere(0.11), _light(look), Vector3(side * 0.6, 0.6, 0.03))


static func _head(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var frame: Material = _toon(look["frame"])
	var dark: Material = _toon(look["dark"])
	model.part(head, FighterModel.box(1.0, 0.75, 0.8), _plating(look), Vector3(0.0, 1.65, 0.0))
	model.part(head, FighterModel.box(0.82, 0.34, 0.04), dark, Vector3(0.0, 1.72, 0.405))
	model.eyes(head, 1.72, 0.5, look["accent"])
	var snout: Node3D = model.group(head, "Snout")
	model.part(
		snout, FighterModel.box(0.42, 0.26, 0.3), _toon(look["snout"]), Vector3(0.0, 1.5, 0.5)
	)
	model.part(snout, FighterModel.sphere(0.07), dark, Vector3(0.0, 1.56, 0.66))
	var ears: Node3D = model.group(head, "Antennas")
	for side: float in [-1.0, 1.0]:
		var stalk_at: Vector3 = Vector3(side * 0.32, 2.2, 0.0)
		var stalk_turn: Vector3 = Vector3(0.0, 0.0, -side * 0.35)
		model.part(ears, FighterModel.cylinder(0.03, 0.03, 0.4), frame, stalk_at, stalk_turn)
		var tip_at: Vector3 = Vector3(side * 0.4, 2.42, 0.0)
		model.flicker(model.part(ears, FighterModel.sphere(0.07), _light(look), tip_at))


## A short stub and a lightning bolt that flickers.
static func _tail(model: FighterModel, look: Dictionary) -> void:
	var tail: Node3D = model.group(model.get_body(), "Tail")
	var frame: Material = _toon(look["frame"])
	var stub_turn: Vector3 = Vector3(1.0, 0.0, 0.0)
	model.part(
		tail, FighterModel.cylinder(0.06, 0.06, 0.2), frame, Vector3(0.0, 0.65, -0.4), stub_turn
	)
	var bolt: Node3D = model.group(tail, "Bolt", Vector3(0.0, 1.05, -0.5))
	for piece: Vector4 in BOLT_PIECES:
		var piece_at: Vector3 = Vector3(piece.x, piece.y, piece.z)
		model.part(
			bolt,
			FighterModel.box(0.1, 0.34, 0.08),
			_light(look),
			piece_at,
			Vector3(0.0, 0.0, piece.w)
		)
	model.flicker(bolt)
