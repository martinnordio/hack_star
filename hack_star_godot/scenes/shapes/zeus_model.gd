extends RefCounted
## Zeus Jr. (spec 15 D21, D22): a little thunder god who shoots lightning bolts. A chibi god on a
## cloud with a blue toga and a gold sash, a white curly beard and hair with a gold laurel, a
## spear with a glowing lightning-bolt tip, a flowing cape, three small lightning bolts that circle
## him and a ring of sparks. The clouds, the bolts, the cape and the sparks move on their own in
## the idle (`animate`, called by `ShapeFighters.animate`); the toga, the gold, the hair and the
## cloud shine (`ToonMaterials.toon` with `shine`), the bolts, the sparks and the spear tip glow.
## The Default look is the Legendary fighter's own; only a Legendary *skin* has the halo. Built
## from shapes with `FighterModel`'s building blocks, so the run, the attack and the see-through
## work as for every fighter. An original look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("3d3df0"),
		"toga_dark": Color("2323a8"),
		"gold": Color("ffc83a"),
		"skin": Color("e8b07a"),
		"hair": Color("f4f4ff"),
		"cape": Color("e6ecff"),
		"cloud": Color("e6eefc"),
		"cloud_dark": Color("b9c8e6"),
		"sandal": Color("7a4a2a"),
		"bolt": Color("ffe14a"),
		"glow": Color("fff3a0"),
	},
	"poseidon":
	{
		"main": Color("1fb8c8"),
		"toga_dark": Color("0e7a8a"),
		"gold": Color("5fe0d0"),
		"hair": Color("8ae0ff"),
		"cape": Color("2f8fe0"),
		"cloud": Color("b8f0ff"),
		"cloud_dark": Color("5fb8d8"),
		"sandal": Color("3a6a7a"),
		"bolt": Color("7fe8ff"),
		"glow": Color("bff8ff"),
		"extra": "crown",
		"extra_color": Color("5fe0d0"),
		"extra_trim": Color("ffffff"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
		"extra_r": 0.45,
	},
	"hades":
	{
		"main": Color("3a1a5a"),
		"toga_dark": Color("1c0a30"),
		"gold": Color("9d4dff"),
		"skin": Color("c0a0a8"),
		"hair": Color("2a2a4a"),
		"cape": Color("6a0f2a"),
		"cloud": Color("5a4a7a"),
		"cloud_dark": Color("2a1a3a"),
		"sandal": Color("1a1a1a"),
		"bolt": Color("5aff6a"),
		"glow": Color("8aff9a"),
		"extra": "horns",
		"extra_color": Color("1c0a30"),
		"extra_trim": Color("5aff6a"),
		"extra_glow": Color("5aff6a"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
	},
	"sun_god":
	{
		"main": Color("ffb000"),
		"toga_dark": Color("e07a00"),
		"gold": Color("fff0a0"),
		"hair": Color("ffd23f"),
		"cape": Color("fff4c0"),
		"cloud": Color("ffe9a0"),
		"cloud_dark": Color("ffc040"),
		"sandal": Color("a86a2a"),
		"bolt": Color("ffffff"),
		"glow": Color("ffe680"),
		"halo": Color("ffd23f"),
		"extra": "halo_ring",
		"extra_color": Color("ffd23f"),
		"extra_trim": Color("ffffff"),
		"extra_glow": Color("ffd23f"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
	},
}
## The named parts that make the little god recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Spear", "Clouds", "Bolts"]
## The groups that move on their own in the idle (checked by `test_new_fighters_detail.gd`).
const MOVING: Array[String] = ["Clouds", "Bolts", "Cape", "Sparks"]
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
const CLOUDS_AT: Vector3 = Vector3(0.0, 0.12, 0.0)
const BOLTS_AT: Vector3 = Vector3(0.0, 1.0, 0.0)
const SPARKS_AT: Vector3 = Vector3(0.0, 1.2, 0.0)
const CAPE_AT: Vector3 = Vector3(0.0, 1.15, -0.33)
const HAND_AT: Vector3 = Vector3(0.78, 1.0, 0.1)
const BOLT_COUNT: int = 3
const SPARK_COUNT: int = 8
const SHINE: float = 0.6


static func build(model: FighterModel, look: Dictionary) -> void:
	_clouds(model, look)
	_legs(model, look)
	_body(model, look)
	_arms(model, look)
	_spear(model, look)
	_cape(model, look)
	_bolts(model, look)
	_sparks(model, look)
	_head(model, look)


## Drifts the clouds, circles the bolts and the sparks and flutters the cape; a running Zeus Jr.
## does it faster.
static func animate(model: FighterModel, time: float, state: Dictionary) -> void:
	var rush: float = 1.7 if state["running"] else 1.0
	var rig: Node3D = model.get_rig()
	var clouds: Node3D = rig.get_node("Clouds")
	clouds.rotation.y = sin(time * 0.8 * rush) * 0.4
	clouds.position.y = CLOUDS_AT.y + sin(time * 2.0 * rush) * 0.03
	var bolts: Node3D = rig.get_node("Bolts")
	bolts.rotation.y = time * 1.1 * rush
	bolts.position.y = BOLTS_AT.y + sin(time * 2.7 * rush) * 0.07
	var sparks: Node3D = rig.get_node("Sparks")
	sparks.rotation.y = -time * 1.6 * rush
	sparks.scale = Vector3.ONE * (1.0 + sin(time * 4.0 * rush) * 0.12)
	var cape: Node3D = model.get_body().get_node("Cape")
	cape.rotation.x = 0.1 + sin(time * 2.2 * rush) * 0.14
	cape.rotation.z = sin(time * 1.4 * rush) * 0.06


static func _toon(color: Color, shine: float = 0.0) -> Material:
	return ToonMaterials.toon(color, Color.BLACK, 0.0, true, shine)


## A light: it glows in its own colour, shines and has no dark outline.
static func _light(color: Color, strength: float) -> Material:
	return ToonMaterials.toon(color, color, strength, false, SHINE)


## A lightning bolt of three slanted boxes (a zigzag) with its top at `top`; `size` scales it.
static func _bolt(
	model: FighterModel, parent: Node3D, top: Vector3, size: float, material: Material
) -> void:
	var upper: Vector3 = top + Vector3(0.02, -0.12, 0.0) * size
	var middle: Vector3 = top + Vector3(-0.04, -0.27, 0.0) * size
	var lower: Vector3 = top + Vector3(0.0, -0.43, 0.0) * size
	model.part(
		parent,
		FighterModel.box(0.07 * size, 0.28 * size, 0.04),
		material,
		upper,
		Vector3(0, 0, 0.4)
	)
	model.part(parent, FighterModel.box(0.14 * size, 0.07 * size, 0.04), material, middle)
	model.part(
		parent, FighterModel.box(0.07 * size, 0.3 * size, 0.04), material, lower, Vector3(0, 0, 0.4)
	)


## The cloud he stands on: a ring of puffs, a bigger puff in the middle and small ones on top.
static func _clouds(model: FighterModel, look: Dictionary) -> void:
	var clouds: Node3D = model.group(model.get_rig(), "Clouds", CLOUDS_AT)
	var white: Material = _toon(look["cloud"], SHINE)
	var grey: Material = _toon(look["cloud_dark"])
	for index: int in 8:
		var angle: float = index / 8.0 * TAU
		var radius: float = 0.2 + 0.05 * (index % 3)
		var puff_at: Vector3 = Vector3(
			cos(angle) * 0.62, 0.1 + 0.04 * (index % 2), sin(angle) * 0.62
		)
		model.part(clouds, FighterModel.sphere(radius), white if index % 2 == 0 else grey, puff_at)
	model.part(
		clouds,
		FighterModel.sphere(0.42),
		white,
		CLOUDS_AT + Vector3(0.0, 0.02, 0.0),
		Vector3.ZERO,
		Vector3(1, 0.5, 1)
	)
	for index: int in 4:
		var angle: float = index / 4.0 * TAU + 0.4
		var top_at: Vector3 = Vector3(cos(angle) * 0.4, 0.18, sin(angle) * 0.4)
		model.part(clouds, FighterModel.sphere(0.15), white, top_at)


static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var skin: Material = _toon(look["skin"])
	var sandal: Material = _toon(look["sandal"])
	var gold: Material = _toon(look["gold"], SHINE)
	for side: float in [-1.0, 1.0]:
		model.part(rig, FighterModel.capsule(0.12, 0.5), skin, Vector3(side * 0.17, 0.38, 0.0))
		var foot_at: Vector3 = Vector3(side * 0.17, 0.2, 0.06)
		model.part(
			rig, FighterModel.sphere(0.14), sandal, foot_at, Vector3.ZERO, Vector3(1, 0.5, 1.5)
		)
		model.part(rig, FighterModel.torus(0.1, 0.15), gold, Vector3(side * 0.17, 0.3, 0.0))


## A blue toga with a pleated skirt, a gold hem and belt, a gold sash across the chest, a brooch
## and a star on the chest.
static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var toga: Material = _toon(look["main"], SHINE)
	var gold: Material = _toon(look["gold"], SHINE)
	var torso: MeshInstance3D = model.part(
		body, FighterModel.capsule(0.36, 1.0), toga, Vector3(0.0, 0.85, 0.0)
	)
	torso.name = "Torso"
	model.part(body, FighterModel.cylinder(0.36, 0.44, 0.3), toga, Vector3(0.0, 0.58, 0.0))
	model.part(body, FighterModel.torus(0.36, 0.46), gold, Vector3(0.0, 0.45, 0.0))
	model.part(body, FighterModel.torus(0.29, 0.39), gold, Vector3(0.0, 0.7, 0.0))
	var sash_turn: Vector3 = Vector3(0.0, 0.0, 0.65)
	model.part(body, FighterModel.capsule(0.06, 0.9), gold, Vector3(0.0, 0.98, 0.3), sash_turn)
	model.part(body, FighterModel.sphere(0.07), gold, Vector3(-0.28, 1.2, 0.2))
	var star: Material = _light(look["glow"], 0.7)
	model.part(body, FighterModel.sphere(0.06), star, Vector3(0.14, 0.88, 0.38))
	for side: float in [-1.0, 1.0]:
		var drape_at: Vector3 = Vector3(side * 0.34, 1.22, 0.0)
		model.part(body, FighterModel.sphere(0.16), toga, drape_at)


static func _arms(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var skin: Material = _toon(look["skin"])
	var down: Vector3 = Vector3(0.0, 0.0, -0.4)
	model.part(body, FighterModel.capsule(0.09, 0.5), skin, Vector3(-0.47, 0.98, 0.0), down)
	model.part(body, FighterModel.sphere(0.12), skin, Vector3(-0.58, 0.75, 0.03))
	var raised: Vector3 = Vector3(0.0, 0.0, 0.5)
	model.part(body, FighterModel.capsule(0.09, 0.5), skin, Vector3(0.58, 1.08, 0.06), raised)
	model.part(body, FighterModel.sphere(0.12), skin, HAND_AT + Vector3(0.0, 0.0, 0.0))
	model.part(
		body,
		FighterModel.torus(0.07, 0.13),
		_toon(look["gold"], SHINE),
		Vector3(0.64, 1.1, 0.06),
		raised
	)


## A long spear held up in the right hand: a shaft with gold ends and a big glowing lightning
## bolt as the tip.
static func _spear(model: FighterModel, look: Dictionary) -> void:
	var spear: Node3D = model.group(model.get_body(), "Spear", HAND_AT)
	var gold: Material = _toon(look["gold"], SHINE)
	var bolt: Material = _light(look["bolt"], 1.0)
	model.part(
		spear,
		FighterModel.cylinder(0.03, 0.03, 1.8),
		_toon(look["sandal"], SHINE),
		HAND_AT + Vector3(0, 0.55, 0)
	)
	model.part(spear, FighterModel.sphere(0.05), gold, HAND_AT + Vector3(0.0, -0.35, 0.0))
	model.part(spear, FighterModel.torus(0.03, 0.07), gold, HAND_AT + Vector3(0.0, 0.55, 0.0))
	_bolt(model, spear, HAND_AT + Vector3(0.0, 1.8, 0.0), 1.6, bolt)
	model.part(
		spear,
		FighterModel.sphere(0.06),
		_light(look["glow"], 1.0),
		HAND_AT + Vector3(0.0, 1.85, 0.0)
	)


## A white cape in four panels with a gold edge; it flutters.
static func _cape(model: FighterModel, look: Dictionary) -> void:
	var cape: Node3D = model.group(model.get_body(), "Cape", CAPE_AT)
	var cloth: Material = _toon(look["cape"], SHINE)
	for index: int in 4:
		var panel_at: Vector3 = CAPE_AT + Vector3(0.0, -0.22 * index, -0.03 * index)
		model.part(cape, FighterModel.box(0.7 + 0.1 * index, 0.26, 0.05), cloth, panel_at)
	var gold: Material = _toon(look["gold"], SHINE)
	model.part(cape, FighterModel.box(1.0, 0.05, 0.06), gold, CAPE_AT + Vector3(0.0, -0.74, -0.1))
	model.part(cape, FighterModel.box(0.8, 0.05, 0.06), gold, CAPE_AT + Vector3(0.0, 0.1, 0.0))


## Three small glowing lightning bolts that circle him.
static func _bolts(model: FighterModel, look: Dictionary) -> void:
	var bolts: Node3D = model.group(model.get_rig(), "Bolts", BOLTS_AT)
	var bolt: Material = _light(look["bolt"], 1.0)
	var glow: Material = _light(look["glow"], 0.9)
	for index: int in BOLT_COUNT:
		var angle: float = index / float(BOLT_COUNT) * TAU
		var top: Vector3 = Vector3(
			cos(angle) * 1.05, BOLTS_AT.y + 0.25 + 0.1 * index, sin(angle) * 1.05
		)
		_bolt(model, bolts, top, 1.0, bolt)
		model.part(bolts, FighterModel.sphere(0.05), glow, top + Vector3(0.0, 0.05, 0.0))


## A ring of small glowing sparks at different heights.
static func _sparks(model: FighterModel, look: Dictionary) -> void:
	var sparks: Node3D = model.group(model.get_rig(), "Sparks", SPARKS_AT)
	var spark: Material = _light(look["glow"], 0.9)
	for index: int in SPARK_COUNT:
		var angle: float = index / float(SPARK_COUNT) * TAU + 0.3
		var radius: float = 1.15 + 0.1 * (index % 2)
		var spark_at: Vector3 = Vector3(
			cos(angle) * radius, SPARKS_AT.y - 0.5 + 0.18 * (index % 5), sin(angle) * radius
		)
		model.part(sparks, FighterModel.sphere(0.035 + 0.01 * (index % 3)), spark, spark_at)


## A skin head with bushy white hair, curly beard and moustache, thick brows, a gold laurel and a
## small nose.
static func _head(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var hair: Material = _toon(look["hair"], SHINE)
	var ink: Material = _toon(Color("1c1030"))
	model.part(head, FighterModel.sphere(HEAD_RADIUS), _toon(look["skin"]), HEAD_AT)
	model.eyes(head, 1.72, HEAD_RADIUS)
	for index: int in 5:
		var angle: float = (index / 4.0 - 0.5) * PI * 1.2
		var hair_at: Vector3 = Vector3(
			sin(angle) * 0.42, 1.95 + cos(angle) * 0.1, -0.12 - cos(angle) * 0.1
		)
		model.part(head, FighterModel.sphere(0.17), hair, hair_at)
	var beard: Node3D = model.group(head, "Beard", Vector3(0.0, 1.35, 0.38))
	for index: int in 5:
		var spread: float = (index - 2) * 0.13
		var beard_at: Vector3 = Vector3(
			spread, 1.36 - absf(spread) * 0.25 - 0.04 * (index % 2), 0.38
		)
		model.part(beard, FighterModel.sphere(0.12), hair, beard_at)
	for side: float in [-1.0, 1.0]:
		var moustache_at: Vector3 = Vector3(side * 0.1, 1.5, 0.46)
		model.part(
			head,
			FighterModel.sphere(0.07),
			hair,
			moustache_at,
			Vector3.ZERO,
			Vector3(1.6, 0.7, 0.8)
		)
		var brow_at: Vector3 = Vector3(side * 0.17, 1.92, 0.42)
		model.part(
			head, FighterModel.box(0.2, 0.06, 0.06), hair, brow_at, Vector3(0, 0, side * -0.25)
		)
	model.part(head, FighterModel.sphere(0.05), _toon(look["skin"]), Vector3(0.0, 1.6, 0.5))
	model.part(head, FighterModel.box(0.1, 0.025, 0.03), ink, Vector3(0.0, 1.43, 0.47))
	var gold: Material = _toon(look["gold"], SHINE)
	for index: int in 7:
		var angle: float = (index / 6.0 - 0.5) * PI * 1.5
		var leaf_at: Vector3 = Vector3(sin(angle) * 0.5, 2.08, cos(angle) * 0.2 - 0.02)
		model.part(
			head, FighterModel.sphere(0.07), gold, leaf_at, Vector3.ZERO, Vector3(1.4, 0.6, 0.8)
		)
