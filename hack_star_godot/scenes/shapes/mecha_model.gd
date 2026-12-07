extends RefCounted
## Mecha Max (spec 15 D21, D22): a kid piloting a giant robot suit. A chunky lime-green robot
## with thick legs, a wide chest with glowing lights, big arms with fists, two shoulder guns, an
## antenna and back thrusters; the kid sits in an open cockpit on top (a hoop cage with a rim, two
## joysticks and a helmet). The arms, the antenna, the chest lights and the cockpit kid move on
## their own in the idle (`animate`, called by `ShapeFighters.animate`); the armour shines
## (`ToonMaterials.toon` with `shine`), the lights, the gun tips and the thrusters glow. Built from
## shapes with `FighterModel`'s building blocks, so the run, the attack and the see-through work as
## for every fighter. An original look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("b5c42e"),
		"armor_dark": Color("6f7d1c"),
		"steel": Color("55606b"),
		"steel_light": Color("a9b4bf"),
		"trim": Color("ffb300"),
		"skin": Color("f2c19a"),
		"helmet": Color("e8322b"),
		"stripe": Color("fff1d6"),
		"light": Color("4ff0ff"),
		"light_warm": Color("ff7a1a"),
		"cheek": Color("ff8fb8"),
	},
	"red_mech":
	{
		"main": Color("e8322b"),
		"armor_dark": Color("8a1a14"),
		"steel": Color("3a3f4a"),
		"steel_light": Color("9aa4b0"),
		"helmet": Color("2a6fe0"),
		"light": Color("ffe14a"),
		"light_warm": Color("ff7a1a"),
		"extra": "scarf",
		"extra_color": Color("ffd23f"),
		"extra_trim": Color("e8322b"),
		"extra_at": Vector3(0.0, 1.0, 0.0),
		"extra_r": 0.5,
		"extra_d": 0.45,
	},
	"camo":
	{
		"main": Color("4a6a2a"),
		"armor_dark": Color("2a3a18"),
		"steel": Color("3a3f2a"),
		"steel_light": Color("8a9a6a"),
		"trim": Color("c8a850"),
		"helmet": Color("5a4a2a"),
		"stripe": Color("d8d0a0"),
		"light": Color("9aff6a"),
		"light_warm": Color("ffb040"),
		"extra": "headband",
		"extra_color": Color("6a8a3a"),
		"extra_trim": Color("d8d0a0"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
	},
	"golden_mech":
	{
		"main": Color("f2b01e"),
		"armor_dark": Color("b87a0a"),
		"steel": Color("c8a850"),
		"steel_light": Color("fff0b0"),
		"trim": Color("ff4a1a"),
		"helmet": Color("ffd23f"),
		"stripe": Color("8a5a10"),
		"light": Color("fff3a0"),
		"light_warm": Color("ffb000"),
		"halo": Color("ffd23f"),
		"extra": "crown",
		"extra_color": Color("e8322b"),
		"extra_trim": Color("ffd23f"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
		"extra_r": 0.45,
	},
}
## The named parts that make the robot recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Cockpit", "Arms", "Guns"]
## The groups that move on their own in the idle (checked by `test_new_fighters_detail.gd`).
const MOVING: Array[String] = ["ArmLeft", "ArmRight", "Antenna", "Lights", "Kid"]
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
const SHOULDER_AT: Vector3 = Vector3(0.72, 1.3, 0.0)
const LIGHTS_AT: Vector3 = Vector3(0.0, 1.05, 0.42)
const ANTENNA_AT: Vector3 = Vector3(-0.38, 1.3, -0.3)
const SHINE: float = 0.6


static func build(model: FighterModel, look: Dictionary) -> void:
	_legs(model, look)
	_torso(model, look)
	_lights(model, look)
	_thrusters(model, look)
	_arms(model, look)
	_guns(model, look)
	_cockpit(model, look)
	_antenna(model, look)
	_kid(model, look)


## Swings the arms, sways the antenna, pulses the lights and turns the kid's head; a running
## Mecha Max does it faster.
static func animate(model: FighterModel, time: float, state: Dictionary) -> void:
	var rush: float = 1.7 if state["running"] else 1.0
	var arms: Node3D = model.get_body().get_node("Arms")
	var left: Node3D = arms.get_node("ArmLeft")
	var right: Node3D = arms.get_node("ArmRight")
	left.rotation.x = sin(time * 1.6 * rush) * 0.28
	right.rotation.x = -sin(time * 1.6 * rush + 0.6) * 0.28
	var antenna: Node3D = model.get_body().get_node("Antenna")
	antenna.rotation.z = sin(time * 3.1 * rush) * 0.18
	antenna.rotation.x = sin(time * 2.3 * rush) * 0.1
	var lights: Node3D = model.get_body().get_node("Lights")
	lights.scale = Vector3.ONE * (1.0 + sin(time * 5.0 * rush) * 0.18)
	var kid: Node3D = model.get_head().get_node("Kid")
	kid.rotation.y = sin(time * 1.4 * rush) * 0.3
	kid.rotation.z = sin(time * 2.0 * rush) * 0.06


static func _toon(color: Color, shine: float = 0.0) -> Material:
	return ToonMaterials.toon(color, Color.BLACK, 0.0, true, shine)


## A light: it glows in its own colour, shines and has no dark outline.
static func _light(color: Color, strength: float) -> Material:
	return ToonMaterials.toon(color, color, strength, false, SHINE)


## Two thick legs: a foot with two toes, an ankle ring, a shin, a piston, a knee and a thigh.
static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var armor: Material = _toon(look["main"], SHINE)
	var steel: Material = _toon(look["steel"], SHINE)
	var dark: Material = _toon(look["armor_dark"])
	for side: float in [-1.0, 1.0]:
		var x: float = side * 0.3
		model.part(rig, FighterModel.box(0.42, 0.14, 0.62), dark, Vector3(x, 0.08, 0.08))
		for toe: float in [-1.0, 1.0]:
			var toe_at: Vector3 = Vector3(x + toe * 0.12, 0.1, 0.42)
			model.part(rig, FighterModel.sphere(0.1), steel, toe_at)
		model.part(rig, FighterModel.torus(0.14, 0.24), steel, Vector3(x, 0.17, 0.0))
		model.part(rig, FighterModel.cylinder(0.17, 0.2, 0.4), armor, Vector3(x, 0.38, 0.0))
		model.part(rig, FighterModel.cylinder(0.04, 0.04, 0.4), steel, Vector3(x, 0.4, 0.2))
		model.part(rig, FighterModel.sphere(0.18), steel, Vector3(x, 0.6, 0.0))
		model.part(rig, FighterModel.box(0.34, 0.3, 0.36), armor, Vector3(x, 0.78, 0.0))
	model.part(rig, FighterModel.box(1.0, 0.16, 0.56), dark, Vector3(0.0, 0.94, 0.0))


## A wide chest with a plate and four rivets, vents and a belt at the back and a gold star.
static func _torso(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var armor: Material = _toon(look["main"], SHINE)
	var steel: Material = _toon(look["steel"], SHINE)
	var torso: MeshInstance3D = model.part(
		body, FighterModel.box(1.05, 0.7, 0.75), armor, Vector3(0.0, 1.08, 0.0)
	)
	torso.name = "Torso"
	model.part(body, FighterModel.box(0.7, 0.42, 0.1), steel, Vector3(0.0, 1.08, 0.4))
	model.part(body, FighterModel.box(1.08, 0.08, 0.78), _toon(look["trim"]), Vector3(0, 0.78, 0))
	var rivet: Material = _toon(look["steel_light"], SHINE)
	for side: float in [-1.0, 1.0]:
		for height: float in [0.93, 1.23]:
			model.part(body, FighterModel.sphere(0.035), rivet, Vector3(side * 0.3, height, 0.46))
	var vent: Material = _toon(look["armor_dark"])
	for index: int in 4:
		model.part(
			body, FighterModel.box(0.6, 0.04, 0.04), vent, Vector3(0.0, 0.95 + index * 0.1, -0.39)
		)
	var star: Material = _light(look["trim"], 0.6)
	model.part(body, FighterModel.sphere(0.07), star, Vector3(-0.38, 1.08, 0.46))


## Six glowing lights on the chest plate (two rows of three); they pulse in the idle.
static func _lights(model: FighterModel, look: Dictionary) -> void:
	var lights: Node3D = model.group(model.get_body(), "Lights", LIGHTS_AT)
	var cool: Material = _light(look["light"], 0.9)
	var warm: Material = _light(look["light_warm"], 0.9)
	for row: int in 2:
		for column: int in 3:
			var light_at: Vector3 = LIGHTS_AT + Vector3((column - 1) * 0.16, 0.08 - row * 0.16, 0.0)
			model.part(lights, FighterModel.sphere(0.05), warm if row == 1 else cool, light_at)


## Two back thrusters, each with a glowing flame.
static func _thrusters(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var steel: Material = _toon(look["steel"], SHINE)
	var flame: Material = _light(look["light_warm"], 0.9)
	for side: float in [-1.0, 1.0]:
		var thruster_at: Vector3 = Vector3(side * 0.3, 1.15, -0.5)
		model.part(body, FighterModel.cylinder(0.1, 0.14, 0.4), steel, thruster_at)
		var flame_at: Vector3 = Vector3(side * 0.3, 0.84, -0.5)
		model.part(body, FighterModel.cone(0.08, 0.28), flame, flame_at, Vector3(PI, 0.0, 0.0))


## The two big arms, a group each at the shoulder: a shoulder pad with a stripe, an upper arm, an
## elbow, a forearm and a fist with three knuckles.
static func _arms(model: FighterModel, look: Dictionary) -> void:
	var arms: Node3D = model.group(model.get_body(), "Arms")
	var armor: Material = _toon(look["main"], SHINE)
	var steel: Material = _toon(look["steel"], SHINE)
	var dark: Material = _toon(look["armor_dark"], SHINE)
	for side: float in [-1.0, 1.0]:
		var shoulder: Vector3 = Vector3(side * SHOULDER_AT.x, SHOULDER_AT.y, 0.0)
		var arm: Node3D = model.group(arms, "ArmLeft" if side < 0.0 else "ArmRight", shoulder)
		model.part(arm, FighterModel.sphere(0.27), armor, shoulder)
		model.part(
			arm,
			FighterModel.torus(0.2, 0.3),
			_toon(look["trim"]),
			shoulder,
			Vector3(0, 0, PI / 2.0)
		)
		model.part(
			arm, FighterModel.cylinder(0.15, 0.15, 0.4), steel, shoulder + Vector3(0, -0.35, 0)
		)
		model.part(arm, FighterModel.sphere(0.16), dark, shoulder + Vector3(0.0, -0.58, 0.0))
		model.part(arm, FighterModel.box(0.3, 0.4, 0.3), armor, shoulder + Vector3(0.0, -0.8, 0.0))
		var fist_at: Vector3 = shoulder + Vector3(0.0, -1.1, 0.04)
		model.part(arm, FighterModel.sphere(0.2), steel, fist_at)
		for knuckle: int in 3:
			var knuckle_at: Vector3 = fist_at + Vector3((knuckle - 1) * 0.1, -0.08, 0.17)
			model.part(arm, FighterModel.sphere(0.05), dark, knuckle_at)


## Two guns on the shoulders: a base, a long barrel, a muzzle ring and a glowing tip.
static func _guns(model: FighterModel, look: Dictionary) -> void:
	var guns: Node3D = model.group(model.get_body(), "Guns")
	var steel: Material = _toon(look["steel"], SHINE)
	var barrel_turn: Vector3 = Vector3(PI / 2.0, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		var x: float = side * SHOULDER_AT.x
		model.part(guns, FighterModel.box(0.2, 0.14, 0.3), steel, Vector3(x, 1.62, 0.0))
		model.part(
			guns, FighterModel.cylinder(0.06, 0.06, 0.6), steel, Vector3(x, 1.68, 0.3), barrel_turn
		)
		model.part(
			guns,
			FighterModel.torus(0.05, 0.09),
			_toon(look["trim"]),
			Vector3(x, 1.68, 0.56),
			barrel_turn
		)
		model.part(
			guns, FighterModel.sphere(0.05), _light(look["light_warm"], 0.9), Vector3(x, 1.68, 0.62)
		)


## An open cockpit on top of the robot: a rim, two hoops round the kid's head, two joysticks with
## the kid's hands on them and four lights on the rim.
static func _cockpit(model: FighterModel, look: Dictionary) -> void:
	var cockpit: Node3D = model.group(model.get_body(), "Cockpit", Vector3(0.0, 1.32, 0.0))
	var steel: Material = _toon(look["steel"], SHINE)
	var skin: Material = _toon(look["skin"])
	model.part(cockpit, FighterModel.torus(0.5, 0.64), steel, Vector3(0.0, 1.34, 0.0))
	var front: Vector3 = Vector3(PI / 2.0, 0.0, 0.0)
	var side_hoop: Vector3 = Vector3(PI / 2.0, PI / 2.0, 0.0)
	model.part(cockpit, FighterModel.torus(0.6, 0.66), steel, HEAD_AT, front)
	model.part(cockpit, FighterModel.torus(0.6, 0.66), steel, HEAD_AT, side_hoop)
	for side: float in [-1.0, 1.0]:
		var stick_at: Vector3 = Vector3(side * 0.28, 1.42, 0.42)
		model.part(cockpit, FighterModel.cylinder(0.03, 0.03, 0.2), steel, stick_at)
		model.part(cockpit, FighterModel.sphere(0.07), skin, stick_at + Vector3(0.0, 0.12, 0.0))
	var rim: Material = _light(look["light"], 0.8)
	for index: int in 4:
		var angle: float = (index + 0.5) / 4.0 * TAU
		var rim_at: Vector3 = Vector3(cos(angle) * 0.6, 1.36, sin(angle) * 0.6)
		model.part(cockpit, FighterModel.sphere(0.04), rim, rim_at)


## An antenna on the back of the cockpit with two springs and a glowing ball; it sways.
static func _antenna(model: FighterModel, look: Dictionary) -> void:
	var antenna: Node3D = model.group(model.get_body(), "Antenna", ANTENNA_AT)
	var steel: Material = _toon(look["steel_light"], SHINE)
	model.part(
		antenna, FighterModel.cylinder(0.02, 0.025, 0.8), steel, ANTENNA_AT + Vector3(0, 0.4, 0)
	)
	for height: float in [0.2, 0.45]:
		model.part(
			antenna,
			FighterModel.torus(0.03, 0.07),
			_toon(look["trim"]),
			ANTENNA_AT + Vector3(0, height, 0)
		)
	var ball: Material = _light(look["light_warm"], 1.0)
	model.part(antenna, FighterModel.sphere(0.07), ball, ANTENNA_AT + Vector3(0.0, 0.84, 0.0))


## The kid: a head with a red helmet, a stripe, a visor, ear flaps, cheeks and a grin. It turns in
## the idle.
static func _kid(model: FighterModel, look: Dictionary) -> void:
	var kid: Node3D = model.group(model.get_head(), "Kid", HEAD_AT)
	var skin: Material = _toon(look["skin"])
	var helmet: Material = _toon(look["helmet"], SHINE)
	model.part(kid, FighterModel.sphere(HEAD_RADIUS), skin, HEAD_AT)
	model.eyes(kid, 1.65, HEAD_RADIUS)
	var cap_at: Vector3 = Vector3(0.0, 1.82, -0.04)
	model.part(
		kid, FighterModel.sphere(0.54), helmet, cap_at, Vector3.ZERO, Vector3(1.0, 0.75, 1.0)
	)
	model.part(
		kid, FighterModel.box(0.12, 0.04, 0.9), _toon(look["stripe"]), Vector3(0.0, 2.1, -0.02)
	)
	model.part(kid, FighterModel.box(0.5, 0.05, 0.22), helmet, Vector3(0.0, 1.98, 0.48))
	for side: float in [-1.0, 1.0]:
		var flap_at: Vector3 = Vector3(side * 0.5, 1.62, 0.0)
		model.part(
			kid, FighterModel.sphere(0.13), helmet, flap_at, Vector3.ZERO, Vector3(0.5, 1.2, 1.0)
		)
		var cheek: Material = ToonMaterials.toon(look["cheek"], Color.BLACK, 0.0, false)
		var cheek_at: Vector3 = Vector3(side * 0.3, 1.5, 0.4)
		model.part(
			kid, FighterModel.sphere(0.07), cheek, cheek_at, Vector3.ZERO, Vector3(1, 0.6, 0.4)
		)
	model.part(
		kid, FighterModel.box(0.2, 0.04, 0.03), _toon(look["helmet"]), Vector3(0.0, 1.42, 0.48)
	)
