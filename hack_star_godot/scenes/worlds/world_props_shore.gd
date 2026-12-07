class_name WorldPropsShore
extends RefCounted
## The props and cover blocks of Pirate Cove, Moon Base and Desert Oasis (spec 18, Step 9, D6),
## next to the catalogue of `WorldProps` (which calls this file for these kinds). Each prop is
## two to five primitive meshes with colour roles of the world's style; a cover block has four.


## Builds the parts of the prop `kind` into `item` (a kind of these three worlds; any other adds
## nothing).
static func build(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"crate_stack", "anchor", "chest", "palm":
			_build_cove(item, kind, style)
		"crater", "antenna", "moonrock", "solar_panel", "habitat_module":
			_build_moon(item, kind, style)
		"cactus", "bones", "jar", "dune", "pool":
			_build_desert(item, kind, style)


## Draws a cover block of `size` into `body` for the block shapes of these worlds: `hull` (a ship's
## hull piece: a gold plank, a rail on top and a lantern port), `module` (a white habitat module
## with a dome on top and a lit window) and `sandstone` (a sandstone block with a carved band and
## a stepped top). Four meshes each, so the biggest worlds stay within the mesh budget.
static func block(body: StaticBody3D, size: Vector3, style: Dictionary) -> void:
	var along: bool = size.x >= size.z
	var reach: float = (size.x if along else size.z) / 2.0 - 0.5
	var at: Vector3 = Vector3(reach if along else 0.0, 0.0, 0.0 if along else reach)
	var top: float = size.y / 2.0
	WorldProps.part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
	match style["block_shape"]:
		"hull":
			var plank: Vector3 = Vector3(size.x + 0.06, 0.14, size.z + 0.06)
			WorldProps.part(
				body, "Plank", _box(plank), "accent_2", style, Vector3(0, -top * 0.2, 0)
			)
			var rail: Vector3 = Vector3(size.x + 0.14, 0.16, size.z + 0.14)
			WorldProps.part(body, "Top", _box(rail), "block_top", style, Vector3(0, top, 0))
			var port: Vector3 = Vector3(0.3, 0.3, size.z + 0.05)
			if not along:
				port = Vector3(size.x + 0.05, 0.3, 0.3)
			var port_at: Vector3 = Vector3(-at.x * 0.5, top * 0.3, -at.z * 0.5)
			WorldProps.part(body, "Port", _box(port), "accent_3", style, port_at, false)
		"module":
			var plate: Vector3 = Vector3(size.x + 0.1, 0.14, size.z + 0.1)
			WorldProps.part(body, "Top", _box(plate), "block_top", style, Vector3(0, top, 0))
			var radius: float = minf(size.x, size.z) * 0.42
			var dome_at: Vector3 = Vector3(0, top + radius * 0.4, 0)
			WorldProps.part(body, "Dome", _sphere(radius, 10, 4), "block", style, dome_at)
			var window: Vector3 = Vector3(size.x * 0.6, 0.26, size.z + 0.04)
			var window_at: Vector3 = Vector3(0, top * 0.25, 0)
			WorldProps.part(body, "Window", _box(window), "accent_3", style, window_at, false)
		"sandstone":
			var cap: Vector3 = Vector3(size.x + 0.1, 0.16, size.z + 0.1)
			WorldProps.part(body, "Top", _box(cap), "block_top", style, Vector3(0, top, 0))
			var band: Vector3 = Vector3(size.x + 0.04, 0.22, size.z + 0.04)
			WorldProps.part(
				body, "Carving", _box(band), "accent_1", style, Vector3(0, top * 0.1, 0)
			)
			var step: Vector3 = Vector3(size.x * 0.5, 0.4, size.z * 0.5)
			WorldProps.part(body, "Step", _box(step), "block_top", style, Vector3(0, top + 0.28, 0))


# Pirate Cove: a stack of crates, an anchor, a treasure chest and a palm.
static func _build_cove(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"crate_stack":
			var low: BoxMesh = _box(Vector3(0.9, 0.7, 0.9))
			WorldProps.part(item, "Low", low, "block", style, Vector3(0, 0.35, 0))
			var high: BoxMesh = _box(Vector3(0.65, 0.55, 0.65))
			WorldProps.part(item, "High", high, "block_top", style, Vector3(0.1, 0.97, 0.05))
			var strap: BoxMesh = _box(Vector3(0.96, 0.12, 0.96))
			WorldProps.part(item, "Strap", strap, "accent_2", style, Vector3(0, 0.35, 0))
		"anchor":
			var shaft: CylinderMesh = _cylinder(0.07, 0.07, 1.3, 6)
			WorldProps.part(item, "Shaft", shaft, "accent_1", style, Vector3(0, 0.75, 0))
			var stock: BoxMesh = _box(Vector3(0.7, 0.09, 0.09))
			WorldProps.part(item, "Stock", stock, "accent_1", style, Vector3(0, 1.25, 0))
			var arm: BoxMesh = _box(Vector3(0.8, 0.1, 0.1))
			WorldProps.part(item, "Arm", arm, "accent_1", style, Vector3(0, 0.15, 0))
			var rope: SphereMesh = _sphere(0.12, 6, 3)
			WorldProps.part(item, "Ring", rope, "block", style, Vector3(0, 1.45, 0))
		"chest":
			var body: BoxMesh = _box(Vector3(0.9, 0.45, 0.6))
			WorldProps.part(item, "Body", body, "block", style, Vector3(0, 0.225, 0))
			var lid: MeshInstance3D = WorldProps.part(
				item, "Lid", _cylinder(0.3, 0.3, 0.9, 8), "block_top", style, Vector3(0, 0.5, 0)
			)
			lid.rotation.z = PI / 2.0
			var band: BoxMesh = _box(Vector3(0.14, 0.5, 0.64))
			WorldProps.part(item, "Band", band, "accent_2", style, Vector3(0, 0.25, 0))
			var lock: SphereMesh = _sphere(0.1, 6, 3)
			WorldProps.part(item, "Lock", lock, "accent_2", style, Vector3(0, 0.42, 0.32), false)
		"palm":
			var trunk: CylinderMesh = _cylinder(0.1, 0.18, 1.9, 6)
			WorldProps.part(item, "Trunk", trunk, "scenery_alt", style, Vector3(0, 0.95, 0))
			var crown: CylinderMesh = _cylinder(0.75, 0.05, 0.35, 5)
			WorldProps.part(item, "Crown", crown, "plant", style, Vector3(0, 2.05, 0))
			var tuft: CylinderMesh = _cylinder(0.45, 0.0, 0.3, 5)
			WorldProps.part(item, "Tuft", tuft, "plant_alt", style, Vector3(0, 2.3, 0))
			var nut: SphereMesh = _sphere(0.1, 6, 3)
			WorldProps.part(item, "Nut", nut, "accent_1", style, Vector3(0.12, 1.88, 0.08))


# Moon Base: a crater, an antenna, a moon rock, a solar panel and a habitat module.
static func _build_moon(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"crater":
			var rim: CylinderMesh = _cylinder(0.95, 1.05, 0.12, 10)
			WorldProps.part(item, "Rim", rim, "scenery", style, Vector3(0, 0.06, 0), false)
			var pit: CylinderMesh = _cylinder(0.68, 0.68, 0.12, 10)
			WorldProps.part(item, "Pit", pit, "bush_ground", style, Vector3(0, 0.09, 0), false)
			var pebble: SphereMesh = _sphere(0.12, 6, 3)
			WorldProps.part(item, "Pebble", pebble, "scenery_alt", style, Vector3(0.5, 0.18, 0.3))
		"antenna":
			var base: BoxMesh = _box(Vector3(0.6, 0.2, 0.6))
			WorldProps.part(item, "Base", base, "block_top", style, Vector3(0, 0.1, 0))
			var mast: CylinderMesh = _cylinder(0.05, 0.07, 2.2, 6)
			WorldProps.part(item, "Mast", mast, "block", style, Vector3(0, 1.3, 0))
			var dish: MeshInstance3D = WorldProps.part(
				item, "Dish", _cylinder(0.5, 0.08, 0.16, 8), "block", style, Vector3(0, 2.2, 0)
			)
			dish.rotation.x = 0.9
			var beacon: SphereMesh = _sphere(0.1, 6, 3)
			WorldProps.part(item, "Beacon", beacon, "accent_1", style, Vector3(0, 2.45, 0), false)
		"moonrock":
			var rock: MeshInstance3D = WorldProps.part(
				item, "Rock", _sphere(0.5, 7, 3), "scenery", style, Vector3(0, 0.25, 0)
			)
			rock.scale.y = 0.6
			var chunk: SphereMesh = _sphere(0.22, 6, 3)
			WorldProps.part(item, "Chunk", chunk, "scenery_alt", style, Vector3(0.5, 0.12, 0.2))
		"solar_panel":
			var post: CylinderMesh = _cylinder(0.06, 0.08, 0.8, 6)
			WorldProps.part(item, "Post", post, "block_top", style, Vector3(0, 0.4, 0))
			var frame: MeshInstance3D = WorldProps.part(
				item, "Frame", _box(Vector3(1.3, 0.06, 0.8)), "block", style, Vector3(0, 0.9, 0)
			)
			frame.rotation.x = -0.5
			var panel: MeshInstance3D = WorldProps.part(
				item,
				"Panel",
				_box(Vector3(1.18, 0.05, 0.68)),
				"accent_2",
				style,
				Vector3(0, 0.93, 0.02)
			)
			panel.rotation.x = -0.5
		"habitat_module":
			var base: CylinderMesh = _cylinder(0.75, 0.8, 0.15, 10)
			WorldProps.part(item, "Base", base, "block_top", style, Vector3(0, 0.075, 0))
			var pod: CylinderMesh = _cylinder(0.62, 0.62, 0.7, 10)
			WorldProps.part(item, "Pod", pod, "block", style, Vector3(0, 0.5, 0))
			var dome: SphereMesh = _sphere(0.62, 10, 4)
			WorldProps.part(item, "Dome", dome, "block", style, Vector3(0, 0.85, 0))
			var window: BoxMesh = _box(Vector3(0.4, 0.2, 0.1))
			WorldProps.part(item, "Window", window, "accent_3", style, Vector3(0, 0.55, 0.6), false)


# Desert Oasis: a cactus, a heap of bones, a jar, a dune and a pool.
static func _build_desert(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"cactus":
			var trunk: CylinderMesh = _cylinder(0.16, 0.2, 1.3, 7)
			WorldProps.part(item, "Trunk", trunk, "plant", style, Vector3(0, 0.65, 0))
			var arm_low: CylinderMesh = _cylinder(0.09, 0.09, 0.5, 6)
			WorldProps.part(item, "ArmLow", arm_low, "plant", style, Vector3(0.28, 0.65, 0))
			var arm_high: CylinderMesh = _cylinder(0.09, 0.09, 0.4, 6)
			WorldProps.part(item, "ArmHigh", arm_high, "plant_alt", style, Vector3(-0.26, 0.85, 0))
			var flower: SphereMesh = _sphere(0.1, 6, 3)
			WorldProps.part(item, "Flower", flower, "accent_1", style, Vector3(0, 1.35, 0), false)
		"bones":
			var spine: MeshInstance3D = WorldProps.part(
				item, "Spine", _cylinder(0.05, 0.05, 1.2, 5), "accent_2", style, Vector3(0, 0.07, 0)
			)
			spine.rotation.z = PI / 2.0
			var rib: BoxMesh = _box(Vector3(0.07, 0.07, 0.6))
			WorldProps.part(item, "RibA", rib, "accent_2", style, Vector3(-0.2, 0.07, 0.1))
			WorldProps.part(item, "RibB", rib, "accent_2", style, Vector3(0.15, 0.07, -0.1))
			var skull: SphereMesh = _sphere(0.2, 7, 3)
			WorldProps.part(item, "Skull", skull, "accent_2", style, Vector3(0.7, 0.15, 0))
		"jar":
			var body: MeshInstance3D = WorldProps.part(
				item, "Body", _sphere(0.4, 9, 4), "accent_1", style, Vector3(0, 0.4, 0)
			)
			body.scale.y = 1.1
			var neck: CylinderMesh = _cylinder(0.14, 0.2, 0.3, 8)
			WorldProps.part(item, "Neck", neck, "accent_1", style, Vector3(0, 0.88, 0))
			var rim: CylinderMesh = _cylinder(0.2, 0.2, 0.08, 8)
			WorldProps.part(item, "Rim", rim, "accent_2", style, Vector3(0, 1.06, 0))
			var stripe: CylinderMesh = _cylinder(0.41, 0.41, 0.1, 9)
			WorldProps.part(item, "Stripe", stripe, "accent_2", style, Vector3(0, 0.45, 0))
		"dune":
			var mound: MeshInstance3D = WorldProps.part(
				item, "Mound", _sphere(1.1, 9, 4), "scenery", style, Vector3(0, 0.0, 0), false
			)
			mound.scale.y = 0.3
			var small: MeshInstance3D = WorldProps.part(
				item,
				"Small",
				_sphere(0.6, 8, 3),
				"scenery_alt",
				style,
				Vector3(0.9, 0.0, 0.3),
				false
			)
			small.scale.y = 0.3
		"pool":
			var rim: CylinderMesh = _cylinder(1.05, 1.1, 0.14, 12)
			WorldProps.part(item, "Rim", rim, "scenery_alt", style, Vector3(0, 0.07, 0))
			var water: CylinderMesh = _cylinder(0.88, 0.88, 0.14, 12)
			WorldProps.part(item, "Water", water, "accent_3", style, Vector3(0, 0.1, 0), false)
			var pad: CylinderMesh = _cylinder(0.2, 0.2, 0.04, 8)
			WorldProps.part(item, "Pad", pad, "plant", style, Vector3(0.3, 0.18, 0.2), false)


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
