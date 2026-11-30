class_name CreatedModel
extends RefCounted
## The 3D model of a fighter a player designed (spec 15 D17, spec 17 D6): parametric, from the look
## `{"type", "main", "second", "head", "body", "hands", "legs", ...}` of `CreatedFighters` (colours
## `rrggbb`). Five head shapes (`HeadShape`: round, square, tall with ears, Antenna: a box with a
## visor band and an antenna, Cone: a rounded cone with two small horns), five body shapes
## (`BodyShape`: round, blocky, bell, Barrel: a wide cylinder with two bands, Robot: a boxy torso
## with a panel and rivets), three hands (0: the small dark hand of the body, 1: Fists, big
## blocks, 2: Claws, a palm with three small cones, drawn at the end of the arm of the body) and
## three legs (0: two legs with feet, 1: Springs, coils of rings, 2: Wheels, two wheels under short
## legs; both in the group `LegShape`), and the accessory of the type (`Accessory`: Tank armour
## plates, Sharpshooter scope, Speedy boots with a fin, Thrower ball bag, Spreader two small
## cannons). The main colour is the body and the accessory, the second one the head and the trim.
## Built with `FighterModel`'s building blocks and the shared `ToonMaterials`, so it is the same on
## every device and the idle, run, attack and see-through work as for every fighter. An original
## look; nothing imported (the first created fighter of the Svelte game had a flat picture). Part 0
## of each kind is what was drawn before the new parts, so no old fighter changes.

const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
const DARKEN: float = 0.35
## Where the hand of the right arm is for each body shape (the left one mirrors x).
const HAND_AT: Dictionary[int, Vector3] = {
	0: Vector3(0.58, 0.7, 0.03),
	1: Vector3(0.56, 0.6, 0.0),
	2: Vector3(0.56, 0.82, 0.02),
	3: Vector3(0.67, 0.71, 0.0),
	4: Vector3(0.55, 0.55, 0.0),
}


## The look a created fighter is drawn with: the one in the look code when the skin is one (a
## friend's fighter), else the look of the row's skin (`s1` …, spec 17 D10), else the account's row
## look (the default look and an unknown skin id). An empty dictionary for any other id and for a
## created id with neither (so `FighterModel.setup` falls back to Blaze).
static func look_for(fighter_id: String, skin_id: String) -> Dictionary:
	if not CreatedFighters.is_created_id(fighter_id):
		return {}
	var coded: Dictionary = CreatedFighters.parse_look_code(skin_id)
	if CreatedFighters.valid_look(coded):
		return coded
	var row_look: Variant = Fighters.get_fighter(fighter_id).get("look")
	if row_look is Dictionary and CreatedFighters.valid_look(row_look):
		var skin_look: Variant = Fighters.get_skin(fighter_id, skin_id).get("look")
		if skin_look is Dictionary and CreatedFighters.valid_look(skin_look):
			return skin_look
		return row_look
	return {}


## The colour a player sees most on this look.
static func main_color(look: Dictionary) -> Color:
	return Color(str(look.get("main", "ffffff")))


static func build(model: FighterModel, look: Dictionary) -> void:
	var main: Material = ToonMaterials.toon(main_color(look))
	var second: Material = ToonMaterials.toon(Color(str(look.get("second", "ffffff"))))
	var dark: Material = ToonMaterials.toon(main_color(look).darkened(DARKEN))
	_legs(model, int(look.get("legs", 0)), dark, second)
	var hands: int = int(look.get("hands", 0))
	_body(model, int(look.get("body", 0)), hands, main, dark, second)
	_head(model, int(look.get("head", 0)), main, second, dark)
	_accessory(model, str(look.get("type", "")), main, second)


static func _legs(model: FighterModel, shape: int, legs: Material, feet: Material) -> void:
	var rig: Node3D = model.get_rig()
	match shape:
		1:
			_springs(model, model.group(rig, "LegShape"), legs, feet)
		2:
			_wheels(model, model.group(rig, "LegShape"), legs, feet)
		_:
			for side: float in [-1.0, 1.0]:
				model.part(
					rig, FighterModel.capsule(0.13, 0.5), legs, Vector3(side * 0.17, 0.3, 0.0)
				)
				var foot_at: Vector3 = Vector3(side * 0.17, 0.1, 0.06)
				model.part(
					rig,
					FighterModel.sphere(0.15),
					feet,
					foot_at,
					Vector3.ZERO,
					Vector3(1.0, 0.7, 1.35)
				)


## Legs 1: a thin rod with four rings round it (a coil) on a round foot.
static func _springs(model: FighterModel, group: Node3D, rod: Material, coil: Material) -> void:
	for side: float in [-1.0, 1.0]:
		var x: float = side * 0.17
		model.part(group, FighterModel.cylinder(0.04, 0.04, 0.56), rod, Vector3(x, 0.3, 0.0))
		for ring: int in 4:
			var ring_at: Vector3 = Vector3(x, 0.12 + 0.12 * ring, 0.0)
			model.part(group, FighterModel.torus(0.07, 0.15), coil, ring_at)
		model.part(group, FighterModel.cylinder(0.17, 0.17, 0.06), coil, Vector3(x, 0.03, 0.0))


## Legs 2: a short leg on a wheel (a disc, a tyre and a hub) that faces the front.
static func _wheels(model: FighterModel, group: Node3D, leg: Material, wheel: Material) -> void:
	var face: Vector3 = Vector3(PI / 2.0, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		var x: float = side * 0.27
		model.part(group, FighterModel.capsule(0.1, 0.34), leg, Vector3(x, 0.42, 0.0))
		model.part(
			group, FighterModel.cylinder(0.18, 0.18, 0.12), wheel, Vector3(x, 0.22, 0.0), face
		)
		model.part(group, FighterModel.torus(0.17, 0.23), leg, Vector3(x, 0.22, 0.0), face)
		model.part(group, FighterModel.sphere(0.06), leg, Vector3(x, 0.22, 0.07))


static func _body(
	model: FighterModel, shape: int, hands: int, main: Material, dark: Material, trim: Material
) -> void:
	var parent: Node3D = model.get_body()
	var group: Node3D = model.group(parent, "BodyShape")
	match shape:
		1:
			model.part(group, FighterModel.box(0.86, 0.96, 0.58), main, Vector3(0.0, 0.85, 0.0))
			model.part(group, FighterModel.box(0.9, 0.12, 0.62), dark, Vector3(0.0, 0.5, 0.0))
			for side: float in [-1.0, 1.0]:
				var arm_at: Vector3 = Vector3(side * 0.56, 0.9, 0.0)
				model.part(group, FighterModel.box(0.18, 0.5, 0.18), main, arm_at)
				_hand(model, group, shape, hands, side, dark, trim)
		2:
			model.part(group, FighterModel.cylinder(0.28, 0.46, 1.0), main, Vector3(0.0, 0.8, 0.0))
			model.part(group, FighterModel.torus(0.26, 0.34), dark, Vector3(0.0, 1.2, 0.0))
			for side: float in [-1.0, 1.0]:
				var arm_turn: Vector3 = Vector3(0.0, 0.0, side * 0.7)
				model.part(
					group,
					FighterModel.capsule(0.09, 0.45),
					main,
					Vector3(side * 0.42, 1.0, 0.0),
					arm_turn
				)
				_hand(model, group, shape, hands, side, dark, trim)
		3:
			model.part(
				group, FighterModel.cylinder(0.46, 0.46, 0.92), main, Vector3(0.0, 0.85, 0.0)
			)
			for band_y: float in [0.6, 1.1]:
				model.part(group, FighterModel.torus(0.46, 0.52), dark, Vector3(0.0, band_y, 0.0))
			for side: float in [-1.0, 1.0]:
				var arm_turn: Vector3 = Vector3(0.0, 0.0, side * 0.3)
				model.part(
					group,
					FighterModel.capsule(0.09, 0.5),
					main,
					Vector3(side * 0.6, 0.95, 0.0),
					arm_turn
				)
				_hand(model, group, shape, hands, side, dark, trim)
		4:
			model.part(group, FighterModel.box(0.8, 0.9, 0.5), main, Vector3(0.0, 0.85, 0.0))
			model.part(group, FighterModel.box(0.42, 0.3, 0.05), dark, Vector3(0.0, 0.88, 0.27))
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				var rivet_at: Vector3 = Vector3(corner.x * 0.32, 0.85 + corner.y * 0.35, 0.26)
				model.part(group, FighterModel.sphere(0.035), trim, rivet_at)
			for side: float in [-1.0, 1.0]:
				var arm_at: Vector3 = Vector3(side * 0.55, 0.85, 0.0)
				model.part(group, FighterModel.cylinder(0.08, 0.08, 0.5), main, arm_at)
				_hand(model, group, shape, hands, side, dark, trim)
		_:
			model.part(group, FighterModel.capsule(0.36, 1.02), main, Vector3(0.0, 0.85, 0.0))
			for side: float in [-1.0, 1.0]:
				var arm_turn: Vector3 = Vector3(0.0, 0.0, side * 0.45)
				model.part(
					group,
					FighterModel.capsule(0.1, 0.5),
					main,
					Vector3(side * 0.47, 0.92, 0.0),
					arm_turn
				)
				_hand(model, group, shape, hands, side, dark, trim)


## The hand at the end of the arm of `shape`'s body: 0 the small dark hand (a block on the blocky
## and the robot body, else a ball), 1 a fist (a big block with a band), 2 claws (a palm, three
## cones).
static func _hand(
	model: FighterModel,
	group: Node3D,
	shape: int,
	hands: int,
	side: float,
	hand: Material,
	trim: Material
) -> void:
	var at: Vector3 = HAND_AT.get(shape, HAND_AT[0])
	at.x *= side
	var piece: MeshInstance3D
	match hands:
		1:
			piece = model.part(group, FighterModel.box(0.28, 0.26, 0.3), hand, at)
			piece.name = "Fist"
			var band: Vector3 = at + Vector3(0.0, 0.15, 0.0)
			model.part(group, FighterModel.torus(0.09, 0.15), trim, band).name = "FistBand"
		2:
			piece = model.part(group, FighterModel.sphere(0.1), hand, at)
			piece.name = "ClawPalm"
			for claw: int in [-1, 0, 1]:
				var claw_at: Vector3 = at + Vector3(claw * 0.07, -0.14, 0.0)
				var claw_turn: Vector3 = Vector3(0.0, 0.0, PI + claw * 0.3)
				model.part(group, FighterModel.cone(0.04, 0.22, 6), trim, claw_at, claw_turn).name = ("Claw")
		_:
			var mesh: Mesh = FighterModel.sphere(_hand_radius(shape))
			if shape == 1 or shape == 4:
				mesh = FighterModel.box(0.2, 0.2, 0.2)
			piece = model.part(group, mesh, hand, at)
			piece.name = "Hand"


static func _hand_radius(shape: int) -> float:
	match shape:
		2:
			return 0.11
		3, 4:
			return 0.13
		_:
			return 0.12


static func _head(
	model: FighterModel, shape: int, main: Material, second: Material, dark: Material
) -> void:
	var group: Node3D = model.group(model.get_head(), "HeadShape")
	var eyes_at: float = HEAD_AT.y
	var eyes_radius: float = HEAD_RADIUS
	match shape:
		1:
			model.part(group, FighterModel.box(0.9, 0.85, 0.9), second, HEAD_AT)
		2:
			model.part(group, FighterModel.cylinder(0.46, 0.46, 0.92), second, HEAD_AT)
			for side: float in [-1.0, 1.0]:
				var ear_at: Vector3 = Vector3(side * 0.42, 2.1, 0.0)
				model.part(
					group,
					FighterModel.sphere(0.16),
					second,
					ear_at,
					Vector3.ZERO,
					Vector3(1, 1.4, 0.6)
				)
		3:
			model.part(group, FighterModel.box(0.84, 0.74, 0.9), second, HEAD_AT)
			model.part(group, FighterModel.box(0.9, 0.2, 0.92), dark, HEAD_AT + Vector3(0, 0.04, 0))
			model.part(group, FighterModel.cylinder(0.025, 0.025, 0.3), dark, Vector3(0, 2.17, 0))
			model.part(group, FighterModel.sphere(0.07), main, Vector3(0.0, 2.34, 0.0))
		4:
			model.part(group, FighterModel.cylinder(0.25, 0.5, 0.95), second, HEAD_AT)
			var cap_at: Vector3 = HEAD_AT + Vector3(0.0, 0.475, 0.0)
			model.part(
				group, FighterModel.sphere(0.25), second, cap_at, Vector3.ZERO, Vector3(1, 0.45, 1)
			)
			for side: float in [-1.0, 1.0]:
				var horn_turn: Vector3 = Vector3(0.0, 0.0, -side * 0.35)
				var horn_at: Vector3 = Vector3(side * 0.17, 2.25, 0.0)
				model.part(group, FighterModel.cone(0.07, 0.3, 6), main, horn_at, horn_turn)
			eyes_at = 1.55
			eyes_radius = 0.4
		_:
			model.part(group, FighterModel.sphere(HEAD_RADIUS), second, HEAD_AT)
	model.eyes(group, eyes_at, eyes_radius)


static func _accessory(model: FighterModel, type: String, main: Material, second: Material) -> void:
	var group: Node3D = model.group(model.get_body(), "Accessory")
	match type:
		"tank":
			_armour(model, group, main, second)
		"sharpshooter":
			_scope(model, group, main, second)
		"speedy":
			_boots(model, group, main, second)
		"thrower":
			_bag(model, group, main, second)
		_:
			_cannons(model, group, main, second)


static func _armour(model: FighterModel, group: Node3D, main: Material, trim: Material) -> void:
	for side: float in [-1.0, 1.0]:
		var pad_at: Vector3 = Vector3(side * 0.5, 1.2, 0.0)
		model.part(group, FighterModel.sphere(0.24), main, pad_at, Vector3.ZERO, Vector3(1, 0.7, 1))
		model.part(group, FighterModel.box(0.3, 0.1, 0.34), trim, Vector3(side * 0.5, 1.12, 0.0))
	model.part(group, FighterModel.box(0.6, 0.55, 0.12), main, Vector3(0.0, 0.9, 0.34))
	model.part(group, FighterModel.torus(0.34, 0.4), trim, Vector3(0.0, 0.52, 0.0))


static func _scope(model: FighterModel, group: Node3D, main: Material, trim: Material) -> void:
	var turn: Vector3 = Vector3(PI / 2.0, 0.0, 0.0)
	model.part(group, FighterModel.cylinder(0.07, 0.07, 0.5), main, Vector3(0.3, 1.72, 0.55), turn)
	model.part(group, FighterModel.cylinder(0.11, 0.11, 0.1), trim, Vector3(0.3, 1.72, 0.84), turn)
	model.part(group, FighterModel.sphere(0.08), trim, Vector3(0.3, 1.72, 0.9))
	model.part(group, FighterModel.box(0.06, 0.16, 0.12), main, Vector3(0.3, 1.63, 0.45))
	model.part(group, FighterModel.box(0.5, 0.08, 0.1), trim, Vector3(0.0, 1.5, -0.4))


static func _boots(model: FighterModel, group: Node3D, main: Material, trim: Material) -> void:
	for side: float in [-1.0, 1.0]:
		var boot_at: Vector3 = Vector3(side * 0.17, 0.12, 0.08)
		model.part(group, FighterModel.box(0.3, 0.24, 0.46), main, boot_at)
		var wing_turn: Vector3 = Vector3(0.0, 0.0, side * 0.9)
		model.part(
			group, FighterModel.cone(0.07, 0.3, 6), trim, Vector3(side * 0.36, 0.3, 0.0), wing_turn
		)
	var fin_turn: Vector3 = Vector3(-2.3, 0.0, 0.0)
	model.part(group, FighterModel.cone(0.18, 0.7, 4), main, Vector3(0.0, 2.0, -0.55), fin_turn)
	model.part(group, FighterModel.box(0.5, 0.06, 0.06), trim, Vector3(0.0, 0.9, 0.36))


static func _bag(model: FighterModel, group: Node3D, main: Material, trim: Material) -> void:
	model.part(
		group,
		FighterModel.sphere(0.34),
		main,
		Vector3(0.0, 0.85, -0.42),
		Vector3.ZERO,
		Vector3(1, 1.1, 0.8)
	)
	model.part(group, FighterModel.torus(0.07, 0.14), trim, Vector3(0.0, 1.2, -0.42))
	model.part(
		group, FighterModel.torus(0.34, 0.4), trim, Vector3(0.0, 0.9, 0.0), Vector3(0.0, 0.0, 0.5)
	)
	for side: float in [-1.0, 1.0]:
		model.part(group, FighterModel.sphere(0.11), trim, Vector3(side * 0.2, 1.3, -0.42))
	model.part(group, FighterModel.sphere(0.14), trim, Vector3(0.66, 0.72, 0.1))


static func _cannons(model: FighterModel, group: Node3D, main: Material, trim: Material) -> void:
	var turn: Vector3 = Vector3(PI / 2.0, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		var cannon_at: Vector3 = Vector3(side * 0.52, 1.3, 0.25)
		model.part(group, FighterModel.cylinder(0.09, 0.09, 0.5), main, cannon_at, turn)
		var muzzle_at: Vector3 = Vector3(side * 0.52, 1.3, 0.52)
		model.part(group, FighterModel.torus(0.07, 0.13), trim, muzzle_at, turn)
		model.part(group, FighterModel.sphere(0.13), trim, Vector3(side * 0.52, 1.3, 0.0))
