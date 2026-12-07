extends RefCounted
## Drako (spec 15 D21, D22): a baby dragon with shiny scales who breathes fire waves. Green scales
## with a cream belly, two big wings with fingers and a membrane, a long tail with spikes and a
## spade tip, horns, cheek frills and a small flame at the mouth. The wings, the tail and the
## flame move on their own in the idle (`animate`, called by `ShapeFighters.animate`); the scales
## shine (`ToonMaterials.toon` with `shine`), the flame glows. Built from shapes with
## `FighterModel`'s building blocks, so the run, the attack and the see-through work as for every
## fighter. An original look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("6fd13a"),
		"scale_dark": Color("3d8f2a"),
		"scale_light": Color("b6f06a"),
		"belly": Color("f4e2a8"),
		"belly_dark": Color("d9b86a"),
		"horn": Color("f4efe0"),
		"wing": Color("d9402e"),
		"dark": Color("1c2a1a"),
		"flame": Color("ff7a1a"),
		"flame_core": Color("ffd23f"),
	},
	"ice_dragon":
	{
		"main": Color("5ac8f2"),
		"scale_dark": Color("2a7ab8"),
		"scale_light": Color("c8f0ff"),
		"belly": Color("eaf8ff"),
		"belly_dark": Color("b8dcf0"),
		"horn": Color("ffffff"),
		"wing": Color("7fa8ff"),
		"dark": Color("10263a"),
		"flame": Color("7fe0ff"),
		"flame_core": Color("ffffff"),
		"extra": "scarf",
		"extra_color": Color("ff6f91"),
		"extra_trim": Color("ffffff"),
		"extra_r": 0.36,
		"extra_d": 0.4,
	},
	"gold_dragon":
	{
		"main": Color("f2b01e"),
		"scale_dark": Color("b87a0a"),
		"scale_light": Color("ffe680"),
		"belly": Color("fff3c0"),
		"belly_dark": Color("e0b040"),
		"horn": Color("6a3a10"),
		"wing": Color("e8a010"),
		"dark": Color("3a2a0a"),
		"flame": Color("ff4a1a"),
		"flame_core": Color("fff0a0"),
		"halo": Color("ffd23f"),
		"extra": "crown",
		"extra_color": Color("e8322b"),
		"extra_trim": Color("ffd23f"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
		"extra_r": 0.42,
	},
	"shadow_dragon":
	{
		"main": Color("3a2a5a"),
		"scale_dark": Color("1a1030"),
		"scale_light": Color("7a5ad8"),
		"belly": Color("6a5a8a"),
		"belly_dark": Color("3a2a5a"),
		"horn": Color("c8c0e0"),
		"wing": Color("4a1f6a"),
		"dark": Color("0a0612"),
		"flame": Color("9d4dff"),
		"flame_core": Color("ffffff"),
		"extra": "halo_ring",
		"extra_color": Color("9d4dff"),
		"extra_trim": Color("ffffff"),
		"extra_glow": Color("9d4dff"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
	},
}
## The named parts that make the dragon recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Wings", "Tail", "Horns"]
## The groups that move on their own in the idle (checked by `test_new_fighters_detail.gd`).
const MOVING: Array[String] = ["WingLeft", "WingRight", "Tail", "Flame"]
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
const TAIL_AT: Vector3 = Vector3(0.0, 0.5, -0.3)
const FLAME_AT: Vector3 = Vector3(0.0, 1.45, 0.78)
## Where a wing joins the back (x is mirrored) and the finger bones: angle above the horizontal
## and length.
const SHOULDER: Vector3 = Vector3(0.25, 1.15, -0.4)
const FINGER_ANGLES: Array[float] = [0.9, 0.45, 0.0, -0.45]
const FINGER_LENGTHS: Array[float] = [0.55, 0.8, 0.75, 0.6]
const TAIL_PARTS: int = 8
const SHINE: float = 0.6


static func build(model: FighterModel, look: Dictionary) -> void:
	_legs(model, look)
	_body(model, look)
	_arms(model, look)
	_spikes(model, look)
	_wings(model, look)
	_tail(model, look)
	_head(model, look)
	_horns(model, look)
	_flame(model, look)


## Flaps the wings, swings the tail and flickers the flame; a running Drako does it faster.
static func animate(model: FighterModel, time: float, state: Dictionary) -> void:
	var rush: float = 1.7 if state["running"] else 1.0
	var body: Node3D = model.get_body()
	var wings: Node3D = body.get_node("Wings")
	var flap: float = sin(time * 3.2 * rush) * 0.35
	(wings.get_node("WingLeft") as Node3D).rotation.z = -flap
	(wings.get_node("WingRight") as Node3D).rotation.z = flap
	var tail: Node3D = model.get_rig().get_node("Tail")
	tail.rotation.y = sin(time * 1.8 * rush) * 0.3
	tail.rotation.x = sin(time * 2.6 * rush) * 0.08
	var flame: Node3D = model.get_head().get_node("Flame")
	flame.scale = Vector3.ONE * (1.0 + sin(time * 7.0 * rush) * 0.2)
	flame.rotation.z = sin(time * 9.0 * rush) * 0.1


static func _toon(color: Color, shine: float = 0.0) -> Material:
	return ToonMaterials.toon(color, Color.BLACK, 0.0, true, shine)


## A light: it glows in its own colour, shines and has no dark outline.
static func _light(color: Color, strength: float) -> Material:
	return ToonMaterials.toon(color, color, strength, false, SHINE)


static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var scales: Material = _toon(look["scale_dark"], SHINE)
	var claw: Material = _toon(look["horn"])
	var foot_scale: Vector3 = Vector3(1.0, 0.6, 1.5)
	for side: float in [-1.0, 1.0]:
		model.part(rig, FighterModel.capsule(0.14, 0.5), scales, Vector3(side * 0.2, 0.32, 0.0))
		var foot_at: Vector3 = Vector3(side * 0.2, 0.1, 0.1)
		model.part(rig, FighterModel.sphere(0.17), scales, foot_at, Vector3.ZERO, foot_scale)
		for toe: float in [-1.0, 0.0, 1.0]:
			var claw_at: Vector3 = Vector3(side * 0.2 + toe * 0.07, 0.08, 0.3)
			model.part(rig, FighterModel.cone(0.04, 0.12), claw, claw_at, Vector3(PI / 2.0, 0, 0))


static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var torso: MeshInstance3D = model.part(
		body, FighterModel.capsule(0.36, 0.95), _toon(look["main"], SHINE), Vector3(0.0, 0.85, 0.0)
	)
	torso.name = "Torso"
	var belly_scale: Vector3 = Vector3(1.0, 1.3, 0.5)
	var belly_at: Vector3 = Vector3(0.0, 0.8, 0.26)
	model.part(
		body, FighterModel.sphere(0.3), _toon(look["belly"]), belly_at, Vector3.ZERO, belly_scale
	)
	var band: Material = _toon(look["belly_dark"])
	for index: int in 4:
		var band_at: Vector3 = Vector3(0.0, 0.55 + index * 0.13, 0.33)
		model.part(body, FighterModel.box(0.4 - index * 0.04, 0.04, 0.06), band, band_at)
	var gem: Material = _toon(look["scale_light"], SHINE)
	for side: float in [-1.0, 1.0]:
		for index: int in 3:
			var gem_at: Vector3 = Vector3(side * 0.33, 0.6 + index * 0.25, 0.14)
			model.part(body, FighterModel.sphere(0.06), gem, gem_at)


static func _arms(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var scales: Material = _toon(look["main"], SHINE)
	var claw: Material = _toon(look["horn"])
	for side: float in [-1.0, 1.0]:
		var arm_turn: Vector3 = Vector3(0.0, 0.0, side * -0.5)
		model.part(
			body,
			FighterModel.capsule(0.09, 0.45),
			scales,
			Vector3(side * 0.46, 0.9, 0.05),
			arm_turn
		)
		model.part(body, FighterModel.sphere(0.11), scales, Vector3(side * 0.58, 0.7, 0.08))
		for toe: float in [-1.0, 1.0]:
			var claw_at: Vector3 = Vector3(side * 0.58 + toe * 0.05, 0.62, 0.15)
			model.part(body, FighterModel.cone(0.025, 0.1), claw, claw_at, Vector3(PI, 0.0, 0.0))


## A ridge of spikes down the back.
static func _spikes(model: FighterModel, look: Dictionary) -> void:
	var spikes: Node3D = model.group(model.get_body(), "Spikes")
	var spike: Material = _toon(look["scale_dark"], SHINE)
	for index: int in 5:
		var spike_at: Vector3 = Vector3(0.0, 0.55 + index * 0.2, -0.38)
		model.part(
			spikes,
			FighterModel.cone(0.07, 0.2),
			spike,
			spike_at,
			Vector3(-PI / 2.0 - 0.3, 0.0, 0.0)
		)


## Two wings: a group each, joined at the shoulders, with finger bones and a membrane between
## them (they flap in the idle).
static func _wings(model: FighterModel, look: Dictionary) -> void:
	var wings: Node3D = model.group(model.get_body(), "Wings")
	var bone: Material = _toon(look["scale_dark"], SHINE)
	var membrane: Material = _toon(look["wing"], SHINE)
	var claw: Material = _toon(look["horn"])
	for side: float in [-1.0, 1.0]:
		var shoulder: Vector3 = Vector3(side * SHOULDER.x, SHOULDER.y, SHOULDER.z)
		var wing: Node3D = model.group(wings, "WingLeft" if side < 0.0 else "WingRight", shoulder)
		for index: int in FINGER_ANGLES.size():
			var angle: float = FINGER_ANGLES[index]
			var length: float = FINGER_LENGTHS[index]
			var direction: Vector3 = Vector3(side * cos(angle), sin(angle), 0.0)
			var turn: Vector3 = Vector3(0.0, 0.0, side * (angle - PI / 2.0))
			model.part(
				wing,
				FighterModel.capsule(0.03, length),
				bone,
				shoulder + direction * length * 0.5,
				turn
			)
		for index: int in 3:
			var angle: float = (FINGER_ANGLES[index] + FINGER_ANGLES[index + 1]) * 0.5
			var panel_at: Vector3 = shoulder + Vector3(side * cos(angle), sin(angle), 0.0) * 0.42
			model.part(
				wing,
				FighterModel.sphere(0.2),
				membrane,
				panel_at,
				Vector3.ZERO,
				Vector3(1.2, 1.0, 0.12)
			)
		var tip: Vector3 = Vector3(side * cos(FINGER_ANGLES[0]), sin(FINGER_ANGLES[0]), 0.0)
		var tip_turn: Vector3 = Vector3(0.0, 0.0, side * (FINGER_ANGLES[0] - PI / 2.0))
		model.part(
			wing, FighterModel.cone(0.04, 0.14), claw, shoulder + tip * FINGER_LENGTHS[0], tip_turn
		)


## A long tail of shiny spheres that curls up, with four spikes and a spade tip.
static func _tail(model: FighterModel, look: Dictionary) -> void:
	var tail: Node3D = model.group(model.get_rig(), "Tail", TAIL_AT)
	var scales: Material = _toon(look["main"], SHINE)
	var spike: Material = _toon(look["scale_dark"], SHINE)
	for index: int in TAIL_PARTS:
		var part_at: Vector3 = Vector3(0.0, 0.45 + sin(index * 0.5) * 0.14, -0.3 - index * 0.17)
		model.part(tail, FighterModel.sphere(0.2 - index * 0.016), scales, part_at)
		if index % 2 == 1 and index < TAIL_PARTS - 1:
			var spike_at: Vector3 = part_at + Vector3(0.0, 0.2 - index * 0.012, 0.0)
			model.part(tail, FighterModel.cone(0.05, 0.14), spike, spike_at)
	var end_at: Vector3 = Vector3(0.0, 0.62, -0.3 - TAIL_PARTS * 0.17)
	var spade: Vector3 = Vector3(PI / 2.0, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		var spade_at: Vector3 = end_at + Vector3(side * 0.07, 0.0, 0.0)
		model.part(tail, FighterModel.cone(0.1, 0.26), spike, spade_at, spade * -1.0)
	var rest: Vector3 = Vector3(0.0, 0.45, -0.3 - (TAIL_PARTS - 1) * 0.17 - 0.1)
	model.part(tail, FighterModel.cone(0.04, 0.12), spike, rest + Vector3(0.0, 0.17, 0.0))


static func _head(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var scales: Material = _toon(look["main"], SHINE)
	var dark: Material = _toon(look["dark"])
	model.part(head, FighterModel.sphere(HEAD_RADIUS), scales, HEAD_AT)
	var snout_at: Vector3 = Vector3(0.0, 1.54, 0.4)
	model.part(
		head,
		FighterModel.sphere(0.3),
		_toon(look["scale_light"], SHINE),
		snout_at,
		Vector3.ZERO,
		Vector3(1.0, 0.75, 1.0)
	)
	for side: float in [-1.0, 1.0]:
		model.part(head, FighterModel.sphere(0.04), dark, Vector3(side * 0.1, 1.6, 0.68))
		var brow_turn: Vector3 = Vector3(0.0, 0.0, side * -0.3)
		model.part(
			head,
			FighterModel.box(0.2, 0.05, 0.06),
			dark,
			Vector3(side * 0.18, 1.98, 0.4),
			brow_turn
		)
		var frill_at: Vector3 = Vector3(side * 0.52, 1.55, -0.05)
		model.part(
			head,
			FighterModel.cone(0.1, 0.26),
			_toon(look["wing"]),
			frill_at,
			Vector3(0.0, 0.0, side * -1.4)
		)
	model.eyes(head, 1.72, HEAD_RADIUS, Color("ffd23f"))
	var tooth: Material = _toon(look["horn"])
	for index: int in 4:
		var tooth_at: Vector3 = Vector3(-0.15 + index * 0.1, 1.4, 0.6)
		model.part(head, FighterModel.cone(0.025, 0.08), tooth, tooth_at, Vector3(PI, 0.0, 0.0))
	var crest: Material = _toon(look["scale_dark"], SHINE)
	for index: int in 3:
		var crest_at: Vector3 = Vector3(0.0, 2.12 - index * 0.04, 0.1 - index * 0.2)
		model.part(
			head, FighterModel.cone(0.07, 0.2), crest, crest_at, Vector3(-0.3 * index, 0.0, 0.0)
		)


## Two big horns, two small ones and a ring at the base of each big one.
static func _horns(model: FighterModel, look: Dictionary) -> void:
	var horns: Node3D = model.group(model.get_head(), "Horns")
	var horn: Material = _toon(look["horn"], SHINE)
	for side: float in [-1.0, 1.0]:
		var big_at: Vector3 = Vector3(side * 0.28, 2.15, -0.05)
		model.part(
			horns, FighterModel.cone(0.1, 0.42), horn, big_at, Vector3(-0.3, 0.0, side * -0.4)
		)
		var small_at: Vector3 = Vector3(side * 0.44, 1.95, -0.05)
		model.part(
			horns, FighterModel.cone(0.06, 0.25), horn, small_at, Vector3(0.0, 0.0, side * -0.9)
		)
		var ring_at: Vector3 = Vector3(side * 0.24, 2.02, -0.04)
		model.part(horns, FighterModel.torus(0.08, 0.14), _toon(look["scale_dark"]), ring_at)


## A small fire wave in front of the mouth: five glowing flames in a fan and three sparks.
static func _flame(model: FighterModel, look: Dictionary) -> void:
	var flame: Node3D = model.group(model.get_head(), "Flame", FLAME_AT)
	var fire: Material = _light(look["flame"], 0.8)
	var core: Material = _light(look["flame_core"], 1.0)
	for index: int in 5:
		var spread: float = (index - 2) * 0.12
		var flame_at: Vector3 = FLAME_AT + Vector3(spread * 1.4, 0.0, 0.18 + absf(spread) * -0.3)
		var turn: Vector3 = Vector3(PI / 2.0, 0.0, spread * -2.0)
		model.part(
			flame,
			FighterModel.cone(0.07 + 0.02 * (2 - absi(index - 2)), 0.36),
			fire,
			flame_at,
			turn
		)
	for index: int in 3:
		var spark_at: Vector3 = FLAME_AT + Vector3((index - 1) * 0.09, 0.05, 0.05 + index * 0.05)
		model.part(flame, FighterModel.sphere(0.05), core, spark_at)
