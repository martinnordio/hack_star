extends RefCounted
## Coco (spec 13): a cheeky monkey who throws coconuts. Brown fur, a tan face and belly, round
## ears and a curly tail, a coconut in the raised hand. The Pirate skin (Epic) adds a red bandana,
## an eye patch and a striped top. Built from shapes with `FighterModel`'s building blocks, so the
## idle, run and attack animations and the see-through work as for every fighter. An original
## look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("8a5a30"),
		"fur": Color("8a5a30"),
		"face": Color("f0c896"),
		"coconut": Color("5b3a1e"),
		"dark": Color("2a1a14"),
	},
	"pirate":
	{
		"main": Color("2d4a7a"),
		"fur": Color("7a4f2c"),
		"face": Color("f0c896"),
		"coconut": Color("5b3a1e"),
		"dark": Color("2a1a14"),
		"stripes": Color("f4f1e8"),
		"bandana": Color("c62828"),
	},
	"astro":
	{
		"main": Color("f0f4fa"),
		"fur": Color("c9ced6"),
		"face": Color("ffe9c9"),
		"coconut": Color("8aa0b8"),
		"dark": Color("1a2a40"),
		"extra": "antenna",
		"extra_color": Color("ffffff"),
		"extra_trim": Color("ff4040"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
	},
	"king":
	{
		"main": Color("f2c200"),
		"fur": Color("c07a1e"),
		"face": Color("ffe2a8"),
		"coconut": Color("f2c200"),
		"dark": Color("3a1a0a"),
		"halo": Color("ffd23f"),
		"extra": "crown",
		"extra_color": Color("ffd23f"),
		"extra_trim": Color("e8322b"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
		"extra_r": 0.42,
	},
	"banana":
	{
		"main": Color("fff176"),
		"fur": Color("f4d03f"),
		"face": Color("fff3b0"),
		"coconut": Color("7a9a1e"),
		"dark": Color("5a3a10"),
		"extra": "star_badge",
		"extra_color": Color("6b4a1e"),
		"extra_trim": Color("ffffff"),
	},
}
## The named parts that make the monkey recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Ears", "Tail", "Coconut"]
## Centre of the head.
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
## The curl of the tail: spheres from the back of the body up behind it.
const TAIL_POINTS: Array[Vector3] = [
	Vector3(0.0, 0.5, -0.3),
	Vector3(0.08, 0.45, -0.52),
	Vector3(0.2, 0.52, -0.68),
	Vector3(0.3, 0.72, -0.72),
	Vector3(0.3, 0.94, -0.62),
]


static func build(model: FighterModel, look: Dictionary) -> void:
	_legs(model, look)
	_body(model, look)
	_arms(model, look)
	_tail(model, look)
	_head(model, look)
	if look.has("bandana"):
		_pirate(model, look)


static func _toon(color: Color) -> Material:
	return ToonMaterials.toon(color)


static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var fur: Material = _toon(look["fur"])
	var face: Material = _toon(look["face"])
	for side: float in [-1.0, 1.0]:
		model.part(rig, FighterModel.capsule(0.13, 0.5), fur, Vector3(side * 0.17, 0.3, 0.0))
		var foot_at: Vector3 = Vector3(side * 0.19, 0.1, 0.07)
		model.part(
			rig, FighterModel.sphere(0.16), face, foot_at, Vector3.ZERO, Vector3(1.0, 0.7, 1.4)
		)


static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var shirt: bool = look.has("stripes")
	var torso: MeshInstance3D = model.part(
		body, FighterModel.capsule(0.34, 0.95), _toon(look["main"]), Vector3(0.0, 0.85, 0.0)
	)
	torso.name = "Torso"
	if shirt:
		var stripes: Node3D = model.group(body, "Stripes")
		for height: float in [0.62, 0.85, 1.08]:
			model.part(
				stripes,
				FighterModel.torus(0.31, 0.39),
				_toon(look["stripes"]),
				Vector3(0.0, height, 0.0)
			)
	else:
		var belly_at: Vector3 = Vector3(0.0, 0.8, 0.22)
		var belly_scale: Vector3 = Vector3(1.0, 1.25, 0.5)
		model.part(
			body, FighterModel.sphere(0.3), _toon(look["face"]), belly_at, Vector3.ZERO, belly_scale
		)


## The left arm hangs down; the right one is raised and holds the coconut.
static func _arms(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var sleeve: Material = _toon(look["main"] if look.has("stripes") else look["fur"])
	var fur: Material = _toon(look["fur"])
	var face: Material = _toon(look["face"])
	model.part(
		body,
		FighterModel.capsule(0.1, 0.5),
		sleeve,
		Vector3(-0.47, 0.92, 0.0),
		Vector3(0.0, 0.0, -0.45)
	)
	model.part(body, FighterModel.sphere(0.12), face, Vector3(-0.58, 0.7, 0.03))
	model.part(
		body, FighterModel.capsule(0.1, 0.5), fur, Vector3(0.65, 1.1, 0.08), Vector3(0.0, 0.0, -0.8)
	)
	model.part(body, FighterModel.sphere(0.13), face, Vector3(0.85, 1.3, 0.1))
	var coconut: Node3D = model.group(body, "Coconut", Vector3(0.95, 1.56, 0.1))
	var shell: Material = _toon(look["coconut"])
	model.part(coconut, FighterModel.sphere(0.21), shell, Vector3(0.95, 1.56, 0.1))
	var dark: Material = _toon(look["dark"])
	for spot: Vector2 in [Vector2(-0.06, 0.07), Vector2(0.06, 0.07), Vector2(0.0, -0.02)]:
		var spot_at: Vector3 = Vector3(0.95 + spot.x, 1.56 + spot.y, 0.3)
		model.part(coconut, FighterModel.sphere(0.035), dark, spot_at)


static func _tail(model: FighterModel, look: Dictionary) -> void:
	var tail: Node3D = model.group(model.get_body(), "Tail")
	var fur: Material = _toon(look["fur"])
	for index: int in TAIL_POINTS.size():
		var last: bool = index == TAIL_POINTS.size() - 1
		var material: Material = _toon(look["face"]) if last else fur
		var radius: float = 0.1 if last else 0.08
		model.part(tail, FighterModel.sphere(radius), material, TAIL_POINTS[index])


static func _head(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var fur: Material = _toon(look["fur"])
	var face: Material = _toon(look["face"])
	var dark: Material = _toon(look["dark"])
	model.part(head, FighterModel.sphere(HEAD_RADIUS), fur, HEAD_AT)
	var patch_scale: Vector3 = Vector3(0.8, 0.4, 0.5)
	model.part(
		head, FighterModel.sphere(0.4), face, Vector3(0.0, 1.5, 0.3), Vector3.ZERO, patch_scale
	)
	model.eyes(head, 1.74, HEAD_RADIUS)
	for side: float in [-1.0, 1.0]:
		model.part(head, FighterModel.sphere(0.03), dark, Vector3(side * 0.05, 1.52, 0.5))
	model.part(head, FighterModel.box(0.16, 0.03, 0.03), dark, Vector3(0.0, 1.42, 0.47))
	var ears: Node3D = model.group(head, "Ears")
	var flat: Vector3 = Vector3(1.0, 1.0, 0.5)
	for side: float in [-1.0, 1.0]:
		var ear_at: Vector3 = Vector3(side * 0.5, 1.78, -0.02)
		model.part(ears, FighterModel.sphere(0.2), fur, ear_at, Vector3.ZERO, flat)
		var inner_at: Vector3 = Vector3(side * 0.5, 1.78, 0.07)
		model.part(ears, FighterModel.sphere(0.13), face, inner_at, Vector3.ZERO, flat)


## The Pirate skin: a red bandana with a knot, an eye patch with its strap.
static func _pirate(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var red: Material = _toon(look["bandana"])
	var black: Material = _toon(look["dark"])
	var bandana: Node3D = model.group(head, "Bandana")
	var cap_scale: Vector3 = Vector3(1.02, 0.5, 1.02)
	model.part(
		bandana, FighterModel.sphere(0.52), red, Vector3(0.0, 1.98, -0.02), Vector3.ZERO, cap_scale
	)
	model.part(bandana, FighterModel.sphere(0.1), red, Vector3(0.36, 1.95, -0.4))
	for side: float in [0.0, 1.0]:
		var tail_at: Vector3 = Vector3(0.45 + side * 0.08, 1.82 - side * 0.12, -0.47)
		var tail_turn: Vector3 = Vector3(0.0, 0.0, -0.6 - side * 0.5)
		model.part(bandana, FighterModel.capsule(0.05, 0.3), red, tail_at, tail_turn)
	var patch: Node3D = model.group(head, "EyePatch")
	var patch_scale: Vector3 = Vector3(1.0, 1.0, 0.4)
	model.part(
		patch,
		FighterModel.sphere(0.13),
		black,
		Vector3(-0.17, 1.77, 0.5),
		Vector3.ZERO,
		patch_scale
	)
	model.part(
		patch, FighterModel.torus(0.48, 0.56), black, Vector3(0.0, 1.8, 0.0), Vector3(0.0, 0.0, 0.3)
	)
