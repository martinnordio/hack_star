extends RefCounted
## Kira (spec 13): a ninja archer who never misses. A dark outfit, a hood with a mask and bright
## eyes, a red scarf with two tails, a bow in one hand and a quiver of arrows on the back. The
## Sakura skin (Legendary) is pink with petals and has a halo, so the shared Legendary glow shows.
## Built from shapes with `FighterModel`'s building blocks, so the idle, run and attack animations
## and the see-through work as for every fighter. An original look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("2b3a55"),
		"cloth": Color("1f2a40"),
		"skin": Color("f0c896"),
		"scarf": Color("e0312d"),
		"wood": Color("8a5a2b"),
		"string": Color("e8e4d8"),
		"dark": Color("14182a"),
	},
	"sakura":
	{
		"main": Color("f27aa8"),
		"cloth": Color("b8456f"),
		"skin": Color("f6d2b0"),
		"scarf": Color("fff4f8"),
		"wood": Color("7a3a2a"),
		"string": Color("fff4f8"),
		"dark": Color("3a1a2a"),
		"petal": Color("ffd6e6"),
		"halo": Color("ff9cc4"),
	},
	"storm":
	{
		"main": Color("5a7ad0"),
		"cloth": Color("2a3d8a"),
		"skin": Color("f0c896"),
		"scarf": Color("ffe14a"),
		"wood": Color("6a6a8a"),
		"string": Color("cfe8ff"),
		"dark": Color("10143a"),
		"extra": "halo_ring",
		"extra_color": Color("4fc3ff"),
		"extra_trim": Color("ffe14a"),
		"extra_glow": Color("4fc3ff"),
		"extra_at": Vector3(0.0, 2.2, 0.0),
	},
	"samurai":
	{
		"main": Color("8a1f1f"),
		"cloth": Color("5a1010"),
		"skin": Color("f0c896"),
		"scarf": Color("d4af37"),
		"wood": Color("2a1a10"),
		"string": Color("d4af37"),
		"dark": Color("1a0808"),
		"extra": "horns",
		"extra_color": Color("d4af37"),
		"extra_trim": Color("8a1f1f"),
		"extra_at": Vector3(0.0, 2.2, 0.0),
	},
	"ghost":
	{
		"main": Color("e8f0ff"),
		"cloth": Color("b8c4e0"),
		"skin": Color("e8eaf8"),
		"scarf": Color("9fb4ff"),
		"wood": Color("8a8ab8"),
		"string": Color("ffffff"),
		"dark": Color("3a3f5a"),
		"extra": "star_badge",
		"extra_color": Color("9fb4ff"),
		"extra_trim": Color("ffffff"),
	},
}
## The named parts that make the ninja recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Hood", "Scarf", "Bow"]
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
## Where the petals of the Sakura skin sit on the outfit (x, y, z) and how they are turned.
const PETAL_SPOTS: Array[Vector3] = [
	Vector3(-0.2, 0.62, 0.3),
	Vector3(0.18, 0.78, 0.3),
	Vector3(-0.05, 0.98, 0.27),
	Vector3(0.28, 0.55, 0.26),
	Vector3(-0.3, 0.9, 0.2),
	Vector3(0.0, 0.7, -0.33),
]


static func build(model: FighterModel, look: Dictionary) -> void:
	_legs(model, look)
	_body(model, look)
	_quiver(model, look)
	_bow(model, look)
	_head(model, look)
	_scarf(model, look)
	if look.has("petal"):
		_petals(model, look)


static func _toon(color: Color) -> Material:
	return ToonMaterials.toon(color)


static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var cloth: Material = _toon(look["cloth"])
	var wrap: Material = _toon(look["dark"])
	for side: float in [-1.0, 1.0]:
		model.part(rig, FighterModel.capsule(0.13, 0.55), cloth, Vector3(side * 0.17, 0.3, 0.0))
		var foot_at: Vector3 = Vector3(side * 0.18, 0.08, 0.07)
		model.part(
			rig, FighterModel.sphere(0.15), wrap, foot_at, Vector3.ZERO, Vector3(1.0, 0.6, 1.5)
		)
		model.part(
			rig, FighterModel.cylinder(0.14, 0.14, 0.08), wrap, Vector3(side * 0.17, 0.22, 0.0)
		)


static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var torso: MeshInstance3D = model.part(
		body, FighterModel.capsule(0.32, 0.9), _toon(look["main"]), Vector3(0.0, 0.85, 0.0)
	)
	torso.name = "Torso"
	model.part(
		body, FighterModel.cylinder(0.34, 0.34, 0.12), _toon(look["dark"]), Vector3(0.0, 0.62, 0.0)
	)
	var sleeve: Material = _toon(look["cloth"])
	var skin: Material = _toon(look["skin"])
	var glove: Material = _toon(look["dark"])
	model.part(
		body,
		FighterModel.capsule(0.1, 0.5),
		sleeve,
		Vector3(-0.45, 0.92, 0.0),
		Vector3(0.0, 0.0, -0.4)
	)
	model.part(body, FighterModel.sphere(0.11), glove, Vector3(-0.55, 0.7, 0.03))
	model.part(
		body,
		FighterModel.capsule(0.1, 0.5),
		sleeve,
		Vector3(0.5, 1.0, 0.12),
		Vector3(0.0, 0.0, -0.6)
	)
	model.part(body, FighterModel.sphere(0.11), skin, Vector3(0.68, 1.16, 0.2))


## The bow in the raised hand: a curved wooden body of three pieces and a thin string.
static func _bow(model: FighterModel, look: Dictionary) -> void:
	var bow: Node3D = model.group(model.get_body(), "Bow", Vector3(0.72, 1.16, 0.22))
	var wood: Material = _toon(look["wood"])
	var middle: Vector3 = Vector3(0.74, 1.16, 0.32)
	model.part(bow, FighterModel.capsule(0.04, 0.5), wood, middle)
	model.part(
		bow,
		FighterModel.capsule(0.035, 0.45),
		wood,
		Vector3(0.74, 1.5, 0.24),
		Vector3(0.45, 0.0, 0.0)
	)
	model.part(
		bow,
		FighterModel.capsule(0.035, 0.45),
		wood,
		Vector3(0.74, 0.82, 0.24),
		Vector3(-0.45, 0.0, 0.0)
	)
	var string: Material = ToonMaterials.toon(look["string"], Color.BLACK, 0.0, false)
	model.part(bow, FighterModel.cylinder(0.012, 0.012, 1.1), string, Vector3(0.74, 1.16, 0.1))


## Arrows with red feathers in a round quiver on the back.
static func _quiver(model: FighterModel, look: Dictionary) -> void:
	var quiver: Node3D = model.group(model.get_body(), "Quiver", Vector3(0.0, 1.0, -0.4))
	var tube_turn: Vector3 = Vector3(0.0, 0.0, 0.5)
	model.part(
		quiver,
		FighterModel.cylinder(0.12, 0.1, 0.6),
		_toon(look["wood"]),
		Vector3(0.0, 0.95, -0.42),
		tube_turn
	)
	var shaft: Material = _toon(look["string"])
	var feather: Material = _toon(look["scarf"])
	for offset: float in [-0.06, 0.0, 0.06]:
		var base: Vector3 = Vector3(0.12 + offset, 1.3 + offset, -0.42)
		model.part(quiver, FighterModel.cylinder(0.015, 0.015, 0.3), shaft, base, tube_turn)
		var tip: Vector3 = Vector3(base.x - 0.1, base.y + 0.12, -0.42)
		model.part(
			quiver, FighterModel.sphere(0.05), feather, tip, Vector3.ZERO, Vector3(1.0, 1.0, 0.4)
		)


static func _head(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var skin: Material = _toon(look["skin"])
	var cloth: Material = _toon(look["cloth"])
	var dark: Material = _toon(look["dark"])
	model.part(head, FighterModel.sphere(HEAD_RADIUS), skin, HEAD_AT)
	var hood: Node3D = model.group(head, "Hood")
	var hood_scale: Vector3 = Vector3(1.0, 1.0, 0.9)
	model.part(
		hood, FighterModel.sphere(0.54), cloth, Vector3(0.0, 1.68, -0.1), Vector3.ZERO, hood_scale
	)
	var point_at: Vector3 = Vector3(0.0, 2.18, -0.34)
	model.part(hood, FighterModel.cone(0.16, 0.32), cloth, point_at, Vector3(-0.8, 0.0, 0.0))
	model.part(hood, FighterModel.box(0.62, 0.22, 0.3), dark, Vector3(0.0, 1.46, 0.35))
	model.part(hood, FighterModel.box(0.7, 0.06, 0.1), dark, Vector3(0.0, 1.9, 0.38))
	model.eyes(head, 1.7, HEAD_RADIUS)


## A long scarf round the neck with two tails that flutter behind.
static func _scarf(model: FighterModel, look: Dictionary) -> void:
	var scarf: Node3D = model.group(model.get_body(), "Scarf")
	var red: Material = _toon(look["scarf"])
	model.part(scarf, FighterModel.torus(0.22, 0.36), red, Vector3(0.0, 1.22, 0.0))
	var long_turn: Vector3 = Vector3(-1.1, 0.0, 0.0)
	model.part(scarf, FighterModel.capsule(0.07, 0.6), red, Vector3(0.15, 1.1, -0.5), long_turn)
	var short_turn: Vector3 = Vector3(-1.3, 0.0, 0.0)
	model.flicker(
		model.part(
			scarf, FighterModel.capsule(0.06, 0.5), red, Vector3(-0.08, 1.02, -0.52), short_turn
		)
	)


## Petals on the outfit of the Sakura skin.
static func _petals(model: FighterModel, look: Dictionary) -> void:
	var petals: Node3D = model.group(model.get_body(), "Petals")
	var material: Material = _toon(look["petal"])
	for index: int in PETAL_SPOTS.size():
		var turn: Vector3 = Vector3(0.3 * index, 0.0, 0.6 * index)
		model.part(
			petals,
			FighterModel.sphere(0.07),
			material,
			PETAL_SPOTS[index],
			turn,
			Vector3(1.0, 0.4, 1.4)
		)
