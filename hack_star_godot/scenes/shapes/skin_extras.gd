class_name SkinExtras
extends RefCounted
## The part that makes a skin look different from the fighter's other skins (spec 15 D25): a
## look with `"extra": "<id>"` gets that part after the fighter is built (`FighterModel.setup`),
## for every kind of fighter. It is a group named `Extra` of a few primitive shapes in the shared
## toon materials, under the head (head extras) or the body (body extras), so it moves with them.
##
## The look places it with three optional keys: `extra_at` (head extras: the top of the head;
## body extras: the centre of the body), `extra_r` (the half width of the head or the body) and
## `extra_d` (body extras: how far the front or back of the body is from its centre), and colours
## it with `extra_color`, `extra_trim` and `extra_glow`.

const GROUP_NAME: String = "Extra"
const HEAD_EXTRAS: Array[String] = [
	"crown", "headband", "shades", "horns", "antenna", "flower", "halo_ring", "eye_patch"
]
const BODY_EXTRAS: Array[String] = ["wings", "cape", "scarf", "backpack", "star_badge", "ribbon"]
const DEFAULT_HEAD_TOP: Vector3 = Vector3(0.0, 2.12, 0.0)
const DEFAULT_BODY_CENTRE: Vector3 = Vector3(0.0, 0.85, 0.0)
const DEFAULT_HEAD_R: float = 0.5
const DEFAULT_BODY_R: float = 0.4
const DEFAULT_BODY_D: float = 0.36
const DEFAULT_COLOR: Color = Color("ffd23f")
const GLOW_STRENGTH: float = 0.7


## Every extra there is, head extras first.
static func ids() -> Array[String]:
	return HEAD_EXTRAS + BODY_EXTRAS


## Adds the extra `extra_id` to the built `model` and returns its `Extra` group; null (and nothing
## added) for an id that is not one of `ids()`.
static func add(model: FighterModel, extra_id: String, look: Dictionary) -> Node3D:
	var on_head: bool = extra_id in HEAD_EXTRAS
	if not on_head and extra_id not in BODY_EXTRAS:
		return null
	var anchor: Vector3 = look.get("extra_at", DEFAULT_HEAD_TOP if on_head else DEFAULT_BODY_CENTRE)
	var size: float = look.get("extra_r", DEFAULT_HEAD_R if on_head else DEFAULT_BODY_R)
	var depth: float = look.get("extra_d", DEFAULT_BODY_D)
	var glow: Color = look.get("extra_glow", Color.BLACK)
	var main: ShaderMaterial = ToonMaterials.toon(
		look.get("extra_color", DEFAULT_COLOR), glow, GLOW_STRENGTH
	)
	var trim: ShaderMaterial = ToonMaterials.toon(look.get("extra_trim", Color.WHITE), glow, 0.0)
	var parent: Node3D = model.get_head() if on_head else model.get_body()
	var group: Node3D = model.group(parent, GROUP_NAME)
	var shape: Dictionary = {
		"model": model,
		"group": group,
		"at": anchor,
		"r": size,
		"d": depth,
		"main": main,
		"trim": trim,
	}
	match extra_id:
		"crown":
			_crown(shape)
		"headband":
			_headband(shape)
		"shades":
			_shades(shape)
		"horns":
			_horns(shape)
		"antenna":
			_antenna(shape)
		"flower":
			_flower(shape)
		"halo_ring":
			_halo_ring(shape)
		"eye_patch":
			_eye_patch(shape)
		"wings":
			_wings(shape)
		"cape":
			_cape(shape)
		"scarf":
			_scarf(shape)
		"backpack":
			_backpack(shape)
		"star_badge":
			_star_badge(shape)
		_:
			_ribbon(shape)
	return group


## Adds one mesh to the extra's group at `offset` from the anchor.
static func _put(
	shape: Dictionary,
	mesh: Mesh,
	material: Material,
	offset: Vector3,
	turn: Vector3 = Vector3.ZERO,
	stretch: Vector3 = Vector3.ONE
) -> MeshInstance3D:
	var model: FighterModel = shape["model"]
	var at: Vector3 = (shape["at"] as Vector3) + offset
	return model.part(shape["group"], mesh, material, at, turn, stretch)


## A band of gold with five points and a gem on the front.
static func _crown(shape: Dictionary) -> void:
	var r: float = shape["r"]
	_put(
		shape,
		FighterModel.cylinder(r * 0.62, r * 0.66, r * 0.36),
		shape["main"],
		Vector3(0.0, r * 0.08, 0.0)
	)
	for index: int in 5:
		var angle: float = index / 5.0 * TAU
		var at: Vector3 = Vector3(sin(angle) * r * 0.55, r * 0.42, cos(angle) * r * 0.55)
		_put(shape, FighterModel.cone(r * 0.14, r * 0.4, 4), shape["main"], at)
	_put(shape, FighterModel.sphere(r * 0.12), shape["trim"], Vector3(0.0, r * 0.08, r * 0.66))


## A band around the head with a knot and two tails at the back.
static func _headband(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var band_y: float = -r * 0.45
	_put(shape, FighterModel.torus(r * 0.83, r * 0.93), shape["main"], Vector3(0.0, band_y, 0.0))
	_put(shape, FighterModel.sphere(r * 0.13), shape["trim"], Vector3(0.0, band_y, -r * 0.88))
	for side: float in [-1.0, 1.0]:
		var tail_at: Vector3 = Vector3(side * r * 0.12, band_y - r * 0.2, -r * 0.95)
		var tail_turn: Vector3 = Vector3(0.3, 0.0, side * 0.3)
		_put(shape, FighterModel.box(r * 0.1, r * 0.5, r * 0.04), shape["main"], tail_at, tail_turn)


## Two dark lenses on the eyes with a bridge and an arm to each side.
static func _shades(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var eye_y: float = -r * 0.95
	var lens_z: float = sqrt(r * r - pow(r * 0.34, 2.0)) + r * 0.04
	for side: float in [-1.0, 1.0]:
		var lens_at: Vector3 = Vector3(side * r * 0.34, eye_y, lens_z)
		_put(shape, FighterModel.box(r * 0.46, r * 0.28, r * 0.08), shape["main"], lens_at)
		var glint_at: Vector3 = Vector3(
			side * r * 0.34 - r * 0.08, eye_y + r * 0.05, lens_z + r * 0.05
		)
		_put(shape, FighterModel.box(r * 0.12, r * 0.06, r * 0.03), shape["trim"], glint_at)
		var arm_at: Vector3 = Vector3(side * r * 0.9, eye_y, r * 0.3)
		_put(shape, FighterModel.box(r * 0.05, r * 0.05, r * 0.85), shape["main"], arm_at)
	_put(
		shape,
		FighterModel.box(r * 0.22, r * 0.06, r * 0.06),
		shape["main"],
		Vector3(0.0, eye_y, lens_z)
	)


## Two horns on top of the head, bent outwards, on round bases.
static func _horns(shape: Dictionary) -> void:
	var r: float = shape["r"]
	for side: float in [-1.0, 1.0]:
		var horn_at: Vector3 = Vector3(side * r * 0.55, r * 0.1, 0.0)
		var horn_turn: Vector3 = Vector3(0.0, 0.0, -side * 0.45)
		_put(shape, FighterModel.cone(r * 0.2, r * 0.85, 8), shape["main"], horn_at, horn_turn)
		_put(
			shape,
			FighterModel.sphere(r * 0.17),
			shape["trim"],
			Vector3(side * r * 0.45, -r * 0.1, 0.0)
		)


## A thin rod on top of the head with a glowing ball.
static func _antenna(shape: Dictionary) -> void:
	var r: float = shape["r"]
	_put(
		shape,
		FighterModel.cylinder(r * 0.05, r * 0.05, r * 0.7),
		shape["main"],
		Vector3(0.0, r * 0.35, 0.0)
	)
	_put(shape, FighterModel.sphere(r * 0.16), shape["trim"], Vector3(0.0, r * 0.8, 0.0))
	_put(shape, FighterModel.sphere(r * 0.1), shape["main"], Vector3(0.0, 0.02, 0.0))


## Five petals round a centre, above the right ear.
static func _flower(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var centre: Vector3 = Vector3(r * 0.78, -r * 0.35, r * 0.3)
	for index: int in 5:
		var angle: float = index / 5.0 * TAU
		var petal_at: Vector3 = centre + Vector3(cos(angle) * r * 0.2, sin(angle) * r * 0.2, 0.0)
		_put(
			shape,
			FighterModel.sphere(r * 0.14),
			shape["main"],
			petal_at,
			Vector3.ZERO,
			Vector3(1.0, 1.0, 0.6)
		)
	_put(shape, FighterModel.sphere(r * 0.11), shape["trim"], centre + Vector3(0.0, 0.0, r * 0.05))


## A glowing ring floating above the head with three sparks.
static func _halo_ring(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var ring_at: Vector3 = Vector3(0.0, r * 0.55, 0.0)
	_put(
		shape,
		FighterModel.torus(r * 0.46, r * 0.6),
		shape["main"],
		ring_at,
		Vector3(0.15, 0.0, 0.0)
	)
	for index: int in 3:
		var angle: float = index / 3.0 * TAU + 0.5
		var spark_at: Vector3 = (
			ring_at + Vector3(sin(angle) * r * 0.75, r * 0.15, cos(angle) * r * 0.75)
		)
		_put(shape, FighterModel.sphere(r * 0.06), shape["trim"], spark_at)


## A patch on the right eye with a strap round the head.
static func _eye_patch(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var eye_y: float = -r * 0.95
	var patch_z: float = sqrt(r * r - pow(r * 0.34, 2.0)) + r * 0.03
	var patch_at: Vector3 = Vector3(r * 0.34, eye_y, patch_z)
	_put(
		shape,
		FighterModel.sphere(r * 0.24),
		shape["main"],
		patch_at,
		Vector3.ZERO,
		Vector3(1.0, 1.1, 0.4)
	)
	_put(
		shape, FighterModel.sphere(r * 0.06), shape["trim"], patch_at + Vector3(0.0, 0.0, r * 0.08)
	)
	_put(
		shape,
		FighterModel.torus(r * 0.97, r * 1.03),
		shape["main"],
		Vector3(0.0, eye_y + r * 0.1, 0.0),
		Vector3(0.0, 0.0, 0.3)
	)


## Two layered wings behind the shoulders.
static func _wings(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var unit: float = r / DEFAULT_BODY_R
	var back_z: float = -shape["d"] - 0.04
	for side: float in [-1.0, 1.0]:
		var wing_at: Vector3 = Vector3(side * 0.62 * unit, 0.4 * unit, back_z)
		var wing_turn: Vector3 = Vector3(0.3, 0.0, -side * 1.0)
		var flat: Vector3 = Vector3(1.0, 1.0, 0.3)
		var wing: CylinderMesh = FighterModel.cone(0.35 * unit, 1.3 * unit, 4)
		_put(shape, wing, shape["main"], wing_at, wing_turn, flat)
		var under_at: Vector3 = wing_at + Vector3(side * 0.12 * unit, -0.1 * unit, -0.03)
		var under: CylinderMesh = FighterModel.cone(0.24 * unit, 0.95 * unit, 4)
		_put(shape, under, shape["trim"], under_at, wing_turn, flat)


## A cape hanging from the shoulders with a clasp on each side and a hem.
static func _cape(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var back_z: float = -shape["d"] - 0.05
	var panel_at: Vector3 = Vector3(0.0, -r * 0.1, back_z)
	_put(
		shape,
		FighterModel.box(r * 1.9, r * 2.5, 0.06),
		shape["main"],
		panel_at,
		Vector3(0.12, 0.0, 0.0)
	)
	var hem_at: Vector3 = Vector3(0.0, -r * 1.3, back_z - 0.13)
	_put(
		shape,
		FighterModel.box(r * 1.9, r * 0.2, 0.07),
		shape["trim"],
		hem_at,
		Vector3(0.12, 0.0, 0.0)
	)
	for side: float in [-1.0, 1.0]:
		_put(
			shape,
			FighterModel.sphere(r * 0.17),
			shape["trim"],
			Vector3(side * r * 0.85, r * 0.95, -shape["d"] * 0.5)
		)


## A thick scarf round the neck with a tail hanging down the front.
static func _scarf(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var neck: Vector3 = Vector3(0.0, r * 1.1, 0.0)
	_put(shape, FighterModel.torus(r * 0.55, r * 1.0), shape["main"], neck)
	var tail_at: Vector3 = Vector3(r * 0.4, r * 0.3, shape["d"] + 0.04)
	_put(
		shape,
		FighterModel.box(r * 0.4, r * 1.3, 0.06),
		shape["main"],
		tail_at,
		Vector3(-0.1, 0.0, 0.1)
	)
	_put(
		shape,
		FighterModel.box(r * 0.42, r * 0.16, 0.07),
		shape["trim"],
		tail_at + Vector3(0.0, -r * 0.45, 0.01),
		Vector3(-0.1, 0.0, 0.1)
	)


## A box on the back with a pocket and a small lamp.
static func _backpack(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var back_z: float = -shape["d"] - 0.12
	_put(
		shape,
		FighterModel.box(r * 1.2, r * 1.5, 0.24),
		shape["main"],
		Vector3(0.0, r * 0.1, back_z)
	)
	_put(
		shape,
		FighterModel.box(r * 0.9, r * 0.5, 0.1),
		shape["trim"],
		Vector3(0.0, -r * 0.2, back_z - 0.15)
	)
	_put(shape, FighterModel.sphere(r * 0.12), shape["trim"], Vector3(0.0, r * 0.95, back_z))


## A star of five crossed bars on the chest.
static func _star_badge(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var badge_at: Vector3 = Vector3(r * 0.45, r * 0.35, shape["d"] + 0.03)
	for index: int in 5:
		var turn: Vector3 = Vector3(0.0, 0.0, index / 5.0 * PI)
		_put(shape, FighterModel.box(r * 0.14, r * 0.7, 0.04), shape["main"], badge_at, turn)
	_put(shape, FighterModel.sphere(r * 0.12), shape["trim"], badge_at + Vector3(0.0, 0.0, 0.03))


## A bow at the lower back with two loops and two tails.
static func _ribbon(shape: Dictionary) -> void:
	var r: float = shape["r"]
	var knot: Vector3 = Vector3(0.0, -r * 0.3, -shape["d"] - 0.05)
	_put(shape, FighterModel.sphere(r * 0.13), shape["trim"], knot)
	for side: float in [-1.0, 1.0]:
		var loop_at: Vector3 = knot + Vector3(side * r * 0.3, r * 0.1, 0.0)
		_put(
			shape,
			FighterModel.sphere(r * 0.2),
			shape["main"],
			loop_at,
			Vector3.ZERO,
			Vector3(1.3, 0.8, 0.5)
		)
		var tail_at: Vector3 = knot + Vector3(side * r * 0.15, -r * 0.45, -0.02)
		_put(
			shape,
			FighterModel.box(r * 0.14, r * 0.7, 0.04),
			shape["main"],
			tail_at,
			Vector3(0.0, 0.0, side * 0.25)
		)
