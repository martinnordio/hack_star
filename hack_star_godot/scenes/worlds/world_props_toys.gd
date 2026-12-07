class_name WorldPropsToys
extends RefCounted
## The props and cover blocks of Kata Jungle, Candy Factory and Robot Workshop (spec 18, Step 8,
## D6, D19), next to the catalogue of `WorldProps` (which calls this file for these kinds). Each
## prop is two to five primitive meshes with colour roles of the world's style; a cover block has
## four.


## Builds the parts of the prop `kind` into `item` (a kind of these three worlds; any other adds
## nothing).
static func build(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"stone_lantern", "post", "banner", "bamboo":
			_build_kata(item, kind, style)
		"lollipop", "gumdrop", "conveyor", "pipe":
			_build_candy(item, kind, style)
		"gear", "crate", "cable_coil", "monitor":
			_build_robot(item, kind, style)


## Draws a cover block of `size` into `body` for the block shapes of these worlds: `bamboo` (a
## wooden block with a rope round it and two bamboo stalks), `candy` (a pillar with two
## stripes and a gumdrop on top) and `machine` (a steel machine with a hazard stripe, a lit panel
## and a vent). Four meshes each, so the biggest worlds stay within the mesh budget.
static func block(body: StaticBody3D, size: Vector3, style: Dictionary) -> void:
	var along: bool = size.x >= size.z
	var reach: float = (size.x if along else size.z) / 2.0 - 0.5
	var at: Vector3 = Vector3(reach if along else 0.0, 0.0, 0.0 if along else reach)
	var top: float = size.y / 2.0
	WorldProps.part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
	match style["block_shape"]:
		"bamboo":
			var cord: Vector3 = Vector3(size.x + 0.06, 0.16, size.z + 0.06)
			WorldProps.part(
				body, "Cord", _box(cord), "accent_2", style, Vector3(0, -size.y * 0.2, 0)
			)
			var stalk: CylinderMesh = _cylinder(0.08, 0.1, 1.2, 6)
			var high: Vector3 = Vector3(0, top + 0.6, 0)
			WorldProps.part(body, "StalkA", stalk, "plant", style, high - at)
			WorldProps.part(body, "StalkB", stalk, "plant_alt", style, high + at)
		"candy":
			var stripe: Vector3 = Vector3(size.x + 0.08, 0.2, size.z + 0.08)
			for sign_y: float in [-1.0, 1.0]:
				var piece: String = "StripeLow" if sign_y < 0.0 else "StripeHigh"
				var stripe_at: Vector3 = Vector3(0, sign_y * size.y * 0.22, 0)
				WorldProps.part(body, piece, _box(stripe), "accent_1", style, stripe_at)
			var radius: float = minf(size.x, size.z) * 0.4
			var gumdrop: SphereMesh = _sphere(radius, 10, 4)
			var gumdrop_at: Vector3 = Vector3(0, top + radius * 0.6, 0)
			WorldProps.part(body, "Gumdrop", gumdrop, "block_top", style, gumdrop_at)
		"machine":
			var hazard: Vector3 = Vector3(size.x + 0.06, 0.22, size.z + 0.06)
			var hazard_at: Vector3 = Vector3(0, -size.y * 0.32, 0)
			WorldProps.part(body, "Hazard", _box(hazard), "accent_2", style, hazard_at)
			var panel: Vector3 = Vector3(size.x * 0.4, 0.28, size.z + 0.04)
			var panel_at: Vector3 = Vector3(-at.x * 0.5, size.y * 0.1, 0)
			WorldProps.part(body, "Panel", _box(panel), "accent_3", style, panel_at, false)
			var vent_at: Vector3 = Vector3(0, top + 0.3, 0) + at
			WorldProps.part(body, "Vent", _cylinder(0.25, 0.3, 0.45), "border_top", style, vent_at)


# Kata Jungle: a stone lantern, a practice post, a cloth banner and a bundle of bamboo.
static func _build_kata(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"stone_lantern":
			var foot: CylinderMesh = _cylinder(0.3, 0.34, 0.2, 6)
			WorldProps.part(item, "Foot", foot, "scenery_alt", style, Vector3(0, 0.1, 0))
			var shaft: CylinderMesh = _cylinder(0.1, 0.12, 0.6, 6)
			WorldProps.part(item, "Shaft", shaft, "scenery_alt", style, Vector3(0, 0.5, 0))
			var light: BoxMesh = _box(Vector3(0.34, 0.3, 0.34))
			WorldProps.part(item, "Light", light, "accent_3", style, Vector3(0, 0.95, 0), false)
			var roof: CylinderMesh = _cylinder(0.0, 0.5, 0.28, 6)
			WorldProps.part(item, "Roof", roof, "scenery_alt", style, Vector3(0, 1.24, 0))
		"post":
			var base: CylinderMesh = _cylinder(0.35, 0.4, 0.15)
			WorldProps.part(item, "Base", base, "scenery_alt", style, Vector3(0, 0.075, 0))
			var pole: CylinderMesh = _cylinder(0.12, 0.14, 1.5)
			WorldProps.part(item, "Pole", pole, "block", style, Vector3(0, 0.9, 0))
			var wrap: CylinderMesh = _cylinder(0.2, 0.2, 0.5)
			WorldProps.part(item, "Wrap", wrap, "accent_2", style, Vector3(0, 1.0, 0))
			var peg: BoxMesh = _box(Vector3(0.6, 0.08, 0.08))
			WorldProps.part(item, "Peg", peg, "block", style, Vector3(0, 1.4, 0))
		"banner":
			var mast: CylinderMesh = _cylinder(0.05, 0.06, 2.4, 6)
			WorldProps.part(item, "Pole", mast, "block", style, Vector3(0, 1.2, 0))
			var bar: BoxMesh = _box(Vector3(0.7, 0.06, 0.06))
			WorldProps.part(item, "Bar", bar, "block", style, Vector3(0, 2.3, 0))
			var cloth: BoxMesh = _box(Vector3(0.5, 1.0, 0.03))
			WorldProps.part(item, "Cloth", cloth, "accent_1", style, Vector3(0, 1.75, 0))
			var mark: BoxMesh = _box(Vector3(0.5, 0.12, 0.04))
			WorldProps.part(item, "Mark", mark, "accent_2", style, Vector3(0, 1.5, 0))
		"bamboo":
			var stone: CylinderMesh = _cylinder(0.3, 0.34, 0.12)
			WorldProps.part(item, "Base", stone, "scenery_alt", style, Vector3(0, 0.06, 0))
			var tall: CylinderMesh = _cylinder(0.07, 0.09, 1.7, 6)
			WorldProps.part(item, "StalkA", tall, "plant", style, Vector3(0, 0.9, 0))
			var middle: CylinderMesh = _cylinder(0.06, 0.08, 1.3, 6)
			WorldProps.part(item, "StalkB", middle, "plant_alt", style, Vector3(0.16, 0.7, 0.08))
			var short: CylinderMesh = _cylinder(0.06, 0.08, 1.0, 6)
			WorldProps.part(item, "StalkC", short, "plant", style, Vector3(-0.14, 0.55, -0.1))


# Candy Factory: a lollipop, a gumdrop, a conveyor belt and a pipe (the pipe is also Robot
# Workshop's).
static func _build_candy(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"lollipop":
			var base: CylinderMesh = _cylinder(0.2, 0.25, 0.1)
			WorldProps.part(item, "Base", base, "block", style, Vector3(0, 0.05, 0))
			var stick: CylinderMesh = _cylinder(0.04, 0.04, 1.1, 5)
			WorldProps.part(item, "Stick", stick, "scenery_alt", style, Vector3(0, 0.6, 0))
			var disc: MeshInstance3D = WorldProps.part(
				item, "Disc", _cylinder(0.4, 0.4, 0.1, 12), "accent_1", style, Vector3(0, 1.4, 0)
			)
			disc.rotation.x = PI / 2.0
			var swirl: MeshInstance3D = WorldProps.part(
				item,
				"Swirl",
				_cylinder(0.25, 0.25, 0.12, 12),
				"accent_2",
				style,
				Vector3(0, 1.4, 0),
				false
			)
			swirl.rotation.x = PI / 2.0
		"gumdrop":
			var plate: CylinderMesh = _cylinder(0.42, 0.42, 0.05)
			WorldProps.part(item, "Plate", plate, "accent_2", style, Vector3(0, 0.025, 0))
			var body: MeshInstance3D = WorldProps.part(
				item, "Body", _sphere(0.4, 10, 4), "accent_1", style, Vector3(0, 0.3, 0)
			)
			body.scale.y = 0.8
			var shine: SphereMesh = _sphere(0.08, 6, 3)
			WorldProps.part(
				item, "Shine", shine, "accent_3", style, Vector3(0.15, 0.5, 0.15), false
			)
		"conveyor":
			var frame: BoxMesh = _box(Vector3(1.6, 0.3, 0.7))
			WorldProps.part(item, "Frame", frame, "block", style, Vector3(0, 0.15, 0))
			var belt: BoxMesh = _box(Vector3(1.5, 0.08, 0.5))
			WorldProps.part(item, "Belt", belt, "border_band", style, Vector3(0, 0.33, 0))
			for x: float in [-0.75, 0.75]:
				var roller: MeshInstance3D = WorldProps.part(
					item,
					"Roller",
					_cylinder(0.18, 0.18, 0.55),
					"accent_2",
					style,
					Vector3(x, 0.3, 0)
				)
				roller.rotation.x = PI / 2.0
			var sweet: SphereMesh = _sphere(0.16, 8, 4)
			WorldProps.part(item, "Sweet", sweet, "accent_3", style, Vector3(0.2, 0.5, 0), false)
		"pipe":
			var flange: CylinderMesh = _cylinder(0.3, 0.3, 0.1)
			WorldProps.part(item, "Flange", flange, "block", style, Vector3(0, 0.05, 0))
			var stem: CylinderMesh = _cylinder(0.16, 0.16, 1.4)
			WorldProps.part(item, "Stem", stem, "accent_2", style, Vector3(0, 0.8, 0))
			var band: CylinderMesh = _cylinder(0.2, 0.2, 0.12)
			WorldProps.part(item, "Band", band, "accent_1", style, Vector3(0, 0.5, 0))
			var elbow: SphereMesh = _sphere(0.2, 8, 4)
			WorldProps.part(item, "Elbow", elbow, "accent_2", style, Vector3(0, 1.5, 0))


# Robot Workshop: a gear, a crate, a coil of cable and a monitor.
static func _build_robot(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"gear":
			var stand: BoxMesh = _box(Vector3(0.3, 0.2, 0.3))
			WorldProps.part(item, "Stand", stand, "block_top", style, Vector3(0, 0.1, 0))
			var wheel: MeshInstance3D = WorldProps.part(
				item, "Wheel", _cylinder(0.62, 0.62, 0.2, 12), "block", style, Vector3(0, 0.7, 0)
			)
			wheel.rotation.x = PI / 2.0
			var hub: MeshInstance3D = WorldProps.part(
				item, "Hub", _cylinder(0.22, 0.22, 0.26), "accent_2", style, Vector3(0, 0.7, 0)
			)
			hub.rotation.x = PI / 2.0
			var tooth: BoxMesh = _box(Vector3(0.22, 0.22, 0.2))
			WorldProps.part(item, "ToothTop", tooth, "block", style, Vector3(0, 1.4, 0))
			WorldProps.part(item, "ToothSide", tooth, "block", style, Vector3(0.7, 0.7, 0))
		"crate":
			var crate: BoxMesh = _box(Vector3(0.8, 0.7, 0.8))
			WorldProps.part(item, "Body", crate, "block", style, Vector3(0, 0.35, 0))
			var lid: BoxMesh = _box(Vector3(0.86, 0.1, 0.86))
			WorldProps.part(item, "Lid", lid, "block_top", style, Vector3(0, 0.75, 0))
			var strap: BoxMesh = _box(Vector3(0.86, 0.72, 0.14))
			WorldProps.part(item, "Strap", strap, "accent_2", style, Vector3(0, 0.36, 0))
		"cable_coil":
			var spool: CylinderMesh = _cylinder(0.4, 0.4, 0.1, 10)
			WorldProps.part(item, "SpoolLow", spool, "block_top", style, Vector3(0, 0.05, 0))
			var coil: CylinderMesh = _cylinder(0.3, 0.3, 0.4, 10)
			WorldProps.part(item, "Coil", coil, "plant", style, Vector3(0, 0.3, 0))
			WorldProps.part(item, "SpoolHigh", spool, "block_top", style, Vector3(0, 0.55, 0))
			var plug: BoxMesh = _box(Vector3(0.2, 0.14, 0.14))
			WorldProps.part(item, "Plug", plug, "plant_alt", style, Vector3(0.45, 0.1, 0.2))
		"monitor":
			var foot: CylinderMesh = _cylinder(0.2, 0.3, 0.15)
			WorldProps.part(item, "Foot", foot, "block_top", style, Vector3(0, 0.075, 0))
			var neck: BoxMesh = _box(Vector3(0.12, 0.5, 0.12))
			WorldProps.part(item, "Neck", neck, "block_top", style, Vector3(0, 0.4, 0))
			var frame: BoxMesh = _box(Vector3(0.9, 0.6, 0.1))
			WorldProps.part(item, "Frame", frame, "block_top", style, Vector3(0, 0.95, 0))
			var screen: BoxMesh = _box(Vector3(0.76, 0.46, 0.04))
			WorldProps.part(
				item, "Screen", screen, "accent_3", style, Vector3(0, 0.95, 0.06), false
			)


static func _box(size: Vector3) -> BoxMesh:
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	return box


static func _cylinder(
	top_radius: float, bottom_radius: float, height: float, segments: int = 8
) -> CylinderMesh:
	var cylinder: CylinderMesh = CylinderMesh.new()
	cylinder.top_radius = top_radius
	cylinder.bottom_radius = bottom_radius
	cylinder.height = height
	cylinder.radial_segments = segments
	cylinder.rings = 1
	return cylinder


static func _sphere(radius: float, segments: int = 10, rings: int = 5) -> SphereMesh:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = segments
	sphere.rings = rings
	return sphere
