extends RefCounted
## Sir Clank (spec 13): a little knight in big armour. Steel-blue plates, a big round helmet with
## a dark visor, glowing eyes and a red plume, a shield on one arm and a sword in the other hand.
## The Dragon Knight skin (Legendary) has green and red armour, dragon horns and a halo, so the
## shared Legendary glow shows. Built from shapes with `FighterModel`'s building blocks, so the
## idle, run and attack animations and the see-through work as for every fighter. An original
## look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("5f86b8"),
		"plate": Color("9fb6d0"),
		"trim": Color("f2c744"),
		"plume": Color("d83a3a"),
		"dark": Color("1b2233"),
		"eyes": Color("7fe3ff"),
	},
	"dragon":
	{
		"main": Color("2e9a52"),
		"plate": Color("1d6b3a"),
		"trim": Color("e0a020"),
		"plume": Color("e8402a"),
		"dark": Color("10241a"),
		"eyes": Color("ffb030"),
		"horn": Color("f3e6c0"),
		"halo": Color("ffb030"),
	},
	"paladin":
	{
		"main": Color("f2f2f6"),
		"plate": Color("cfd6e0"),
		"trim": Color("ffd23f"),
		"plume": Color("2f6fe0"),
		"dark": Color("22304a"),
		"eyes": Color("ffe9a0"),
		"extra": "cape",
		"extra_color": Color("2f6fe0"),
		"extra_trim": Color("ffd23f"),
		"extra_r": 0.48,
		"extra_d": 0.33,
	},
	"dark_knight":
	{
		"main": Color("2a2a36"),
		"plate": Color("4a4a5c"),
		"trim": Color("8a2be2"),
		"plume": Color("7a1fd0"),
		"dark": Color("08080e"),
		"eyes": Color("ff3030"),
		"extra": "horns",
		"extra_color": Color("2a2a36"),
		"extra_trim": Color("ff3030"),
		"extra_at": Vector3(0.0, 2.2, 0.0),
		"extra_r": 0.56,
	},
	"royal":
	{
		"main": Color("6a1fa8"),
		"plate": Color("d4a017"),
		"trim": Color("ffe680"),
		"plume": Color("ffffff"),
		"dark": Color("2a0f3a"),
		"eyes": Color("ffe680"),
		"halo": Color("ffd23f"),
		"extra": "crown",
		"extra_color": Color("ffd23f"),
		"extra_trim": Color("e8322b"),
		"extra_at": Vector3(0.0, 2.25, 0.0),
		"extra_r": 0.5,
	},
}
## The named parts that make the knight recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Helmet", "Shield", "Sword"]
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HELMET_RADIUS: float = 0.56


static func build(model: FighterModel, look: Dictionary) -> void:
	_legs(model, look)
	_body(model, look)
	_shield(model, look)
	_sword(model, look)
	_helmet(model, look)
	if look.has("horn"):
		_horns(model, look)


static func _toon(color: Color) -> Material:
	return ToonMaterials.toon(color)


static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var plate: Material = _toon(look["plate"])
	var armour: Material = _toon(look["main"])
	for side: float in [-1.0, 1.0]:
		model.part(rig, FighterModel.box(0.26, 0.42, 0.28), plate, Vector3(side * 0.2, 0.28, 0.0))
		var boot_at: Vector3 = Vector3(side * 0.2, 0.08, 0.05)
		model.part(rig, FighterModel.box(0.32, 0.16, 0.42), armour, boot_at)


static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var torso: MeshInstance3D = model.part(
		body, FighterModel.box(0.95, 0.75, 0.65), _toon(look["main"]), Vector3(0.0, 0.85, 0.0)
	)
	torso.name = "Torso"
	var trim: Material = _toon(look["trim"])
	model.part(body, FighterModel.box(0.98, 0.1, 0.68), trim, Vector3(0.0, 0.52, 0.0))
	model.part(body, FighterModel.sphere(0.09), trim, Vector3(0.0, 0.9, 0.34))
	var plate: Material = _toon(look["plate"])
	for side: float in [-1.0, 1.0]:
		model.part(body, FighterModel.sphere(0.24), plate, Vector3(side * 0.58, 1.12, 0.0))


## The shield on the left arm, a plate with a round boss and a trim edge.
static func _shield(model: FighterModel, look: Dictionary) -> void:
	var shield: Node3D = model.group(model.get_body(), "Shield", Vector3(-0.68, 0.85, 0.28))
	model.part(
		shield, FighterModel.box(0.12, 0.7, 0.55), _toon(look["trim"]), Vector3(-0.68, 0.85, 0.28)
	)
	model.part(
		shield, FighterModel.box(0.14, 0.56, 0.42), _toon(look["plume"]), Vector3(-0.72, 0.85, 0.28)
	)
	model.part(shield, FighterModel.sphere(0.12), _toon(look["plate"]), Vector3(-0.8, 0.85, 0.28))


## The sword in the right hand, held up.
static func _sword(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	model.part(
		body,
		FighterModel.capsule(0.11, 0.5),
		_toon(look["plate"]),
		Vector3(0.55, 0.95, 0.1),
		Vector3(0.0, 0.0, -0.4)
	)
	model.part(body, FighterModel.sphere(0.12), _toon(look["dark"]), Vector3(0.68, 0.78, 0.15))
	var sword: Node3D = model.group(body, "Sword", Vector3(0.7, 0.8, 0.15))
	var steel: Material = ToonMaterials.toon(Color("e6edf5"))
	model.part(sword, FighterModel.box(0.09, 0.75, 0.03), steel, Vector3(0.7, 1.22, 0.15))
	model.part(sword, FighterModel.cone(0.07, 0.14, 4), steel, Vector3(0.7, 1.66, 0.15))
	model.part(
		sword, FighterModel.box(0.36, 0.07, 0.07), _toon(look["trim"]), Vector3(0.7, 0.84, 0.15)
	)
	model.part(
		sword, FighterModel.capsule(0.035, 0.2), _toon(look["dark"]), Vector3(0.7, 0.72, 0.15)
	)


## A big round helmet with a dark visor, glowing eyes and a plume on top.
static func _helmet(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var helmet: Node3D = model.group(head, "Helmet")
	model.part(helmet, FighterModel.sphere(HELMET_RADIUS), _toon(look["main"]), HEAD_AT)
	model.part(
		helmet, FighterModel.box(0.72, 0.22, 0.14), _toon(look["dark"]), Vector3(0.0, 1.66, 0.52)
	)
	model.part(
		helmet,
		FighterModel.torus(0.45, 0.57),
		_toon(look["trim"]),
		Vector3(0.0, 1.9, 0.0),
		Vector3(0.0, 0.0, 0.0)
	)
	model.eyes(head, 1.66, 0.62, look["eyes"])
	var plume: Node3D = model.group(head, "Plume")
	var red: Material = _toon(look["plume"])
	model.part(
		plume, FighterModel.cylinder(0.06, 0.1, 0.16), _toon(look["trim"]), Vector3(0.0, 2.22, 0.0)
	)
	model.part(
		plume,
		FighterModel.capsule(0.1, 0.5),
		red,
		Vector3(0.0, 2.45, -0.1),
		Vector3(-0.4, 0.0, 0.0)
	)
	model.flicker(
		model.part(
			plume,
			FighterModel.capsule(0.08, 0.4),
			red,
			Vector3(0.0, 2.38, -0.4),
			Vector3(-1.1, 0.0, 0.0)
		)
	)


## The Dragon Knight skin: two curved horns on the helmet and a spiked crest.
static func _horns(model: FighterModel, look: Dictionary) -> void:
	var horns: Node3D = model.group(model.get_head(), "Horns")
	var horn: Material = _toon(look["horn"])
	for side: float in [-1.0, 1.0]:
		var base_at: Vector3 = Vector3(side * 0.46, 2.0, 0.0)
		model.part(
			horns, FighterModel.cone(0.1, 0.36, 10), horn, base_at, Vector3(0.0, 0.0, -side * 0.9)
		)
		var tip_at: Vector3 = Vector3(side * 0.66, 2.22, 0.0)
		model.part(
			horns, FighterModel.cone(0.06, 0.26, 10), horn, tip_at, Vector3(0.0, 0.0, -side * 0.3)
		)
