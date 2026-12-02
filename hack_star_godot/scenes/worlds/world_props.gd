class_name WorldProps
extends RefCounted
## The shapes of the worlds drawn by `WorldBuilder` (spec 18, D6): the props of the shared
## catalogue (each two to five primitive meshes with colour roles of the world's style), the
## border walls and cover blocks, the plant mesh and the outside scenery. Own art from primitive
## meshes in the cartoon look of the fighters; nothing is imported. A mesh is a `MeshInstance3D`
## with the `role` metadata of its colour role.

const SEGMENTS: int = 8
## Outside scenery: the transform of one instance is lifted by `lift` times its scale.
const OUTSIDE_PARTS: Dictionary[String, Array] = {
	"boulders": [{"name": "OutsideBoulders", "role": "scenery", "lift": 0.0}],
	"trees":
	[
		{"name": "OutsideTrunks", "role": "scenery_alt", "lift": 1.0},
		{"name": "OutsideCrowns", "role": "scenery", "lift": 2.6},
	],
	"pylons": [{"name": "OutsidePylons", "role": "scenery", "lift": 2.0}],
	"crystals": [{"name": "OutsideCrystals", "role": "scenery", "lift": 1.5}],
	"cones": [{"name": "OutsideCones", "role": "scenery", "lift": 1.2}],
	"towers": [{"name": "OutsideTowers", "role": "scenery", "lift": 2.0}],
	"bamboo": [{"name": "OutsideBamboo", "role": "scenery", "lift": 2.5}],
	"sweets":
	[
		{"name": "OutsideSticks", "role": "scenery_alt", "lift": 1.5},
		{"name": "OutsideSweets", "role": "scenery", "lift": 3.2},
	],
	"tanks": [{"name": "OutsideTanks", "role": "scenery", "lift": 1.5}],
	"domes": [{"name": "OutsideDomes", "role": "scenery", "lift": 0.0}],
	"dunes": [{"name": "OutsideDunes", "role": "scenery", "lift": -0.6}],
}
## How tall a plant is: the instance is lifted by half of it so it stands on the ground.
const PLANT_HEIGHT: float = 0.7


## Builds the prop `kind` as a `Node3D` named after it, a child of `parent`, standing on the
## ground at its origin. An unknown kind gives an empty node.
static func build(kind: String, style: Dictionary, parent: Node3D) -> Node3D:
	var item: Node3D = Node3D.new()
	item.name = kind.to_pascal_case()
	parent.add_child(item)
	match kind:
		"pillar_stump":
			part(item, "Base", _cylinder(0.5, 0.55, 0.6), "block", style, Vector3(0, 0.3, 0))
			part(item, "Moss", _cylinder(0.52, 0.5, 0.14), "block_top", style, Vector3(0, 0.64, 0))
			var chip: MeshInstance3D = part(
				item, "Chip", _box(Vector3(0.3, 0.3, 0.3)), "block", style, Vector3(0.6, 0.15, 0.2)
			)
			chip.rotation.y = 0.6
		"statue_head":
			part(item, "Plinth", _box(Vector3(0.8, 0.3, 0.8)), "block", style, Vector3(0, 0.15, 0))
			part(item, "Head", _sphere(0.38), "border", style, Vector3(0, 0.68, 0))
			part(
				item,
				"Brow",
				_box(Vector3(0.52, 0.1, 0.3)),
				"border_band",
				style,
				Vector3(0, 0.82, 0.22)
			)
			for x: float in [-0.14, 0.14]:
				var eye: MeshInstance3D = part(
					item,
					"Eye",
					_box(Vector3(0.1, 0.08, 0.06)),
					"accent_3",
					style,
					Vector3(x, 0.72, 0.36),
					false
				)
				eye.rotation.z = -signf(x) * 0.15
		"vine_pot":
			part(item, "Pot", _cylinder(0.32, 0.22, 0.5), "accent_1", style, Vector3(0, 0.25, 0))
			var leaf: MeshInstance3D = part(
				item, "LeafA", _cylinder(0.0, 0.2, 0.7), "plant", style, Vector3(0, 0.8, 0)
			)
			leaf.rotation.z = 0.2
			var other: MeshInstance3D = part(
				item,
				"LeafB",
				_cylinder(0.0, 0.16, 0.55),
				"plant_alt",
				style,
				Vector3(0.12, 0.7, 0.1)
			)
			other.rotation.z = -0.45
		"lantern_stone":
			part(item, "Base", _box(Vector3(0.5, 0.25, 0.5)), "block", style, Vector3(0, 0.125, 0))
			part(item, "Post", _box(Vector3(0.24, 0.7, 0.24)), "border", style, Vector3(0, 0.6, 0))
			part(
				item,
				"Light",
				_box(Vector3(0.4, 0.34, 0.4)),
				"accent_3",
				style,
				Vector3(0, 1.12, 0),
				false
			)
			part(item, "Cap", _cylinder(0.0, 0.42, 0.26), "block_top", style, Vector3(0, 1.42, 0))
		"fern_tuft":
			for index: int in 3:
				var role: String = "plant" if index != 1 else "plant_alt"
				var frond: MeshInstance3D = part(
					item,
					"Frond%d" % index,
					_cylinder(0.0, 0.18, 0.8),
					role,
					style,
					Vector3(0.1 * (index - 1), 0.4, 0.0)
				)
				frond.rotation = Vector3(0.0, index * 2.1, (index - 1) * 0.5)
		"container":
			part(item, "Body", _box(Vector3(1.5, 0.9, 0.8)), "accent_1", style, Vector3(0, 0.45, 0))
			part(
				item,
				"Lid",
				_box(Vector3(1.56, 0.08, 0.86)),
				"border_band",
				style,
				Vector3(0, 0.94, 0)
			)
			part(
				item,
				"Door",
				_box(Vector3(0.06, 0.62, 0.62)),
				"accent_2",
				style,
				Vector3(0.76, 0.45, 0)
			)
		"barrel":
			part(item, "Body", _cylinder(0.3, 0.3, 0.8), "accent_2", style, Vector3(0, 0.4, 0))
			part(item, "Band", _cylinder(0.33, 0.33, 0.1), "border_band", style, Vector3(0, 0.4, 0))
			part(item, "Lid", _cylinder(0.27, 0.27, 0.06), "block_top", style, Vector3(0, 0.82, 0))
		"lamp":
			part(item, "Base", _cylinder(0.2, 0.26, 0.2), "block", style, Vector3(0, 0.1, 0))
			part(item, "Post", _cylinder(0.07, 0.09, 1.9), "border", style, Vector3(0, 1.15, 0))
			part(
				item, "Arm", _box(Vector3(0.5, 0.07, 0.07)), "border", style, Vector3(0.2, 2.08, 0)
			)
			part(item, "Bulb", _sphere(0.17), "accent_3", style, Vector3(0.4, 2.0, 0), false)
		"cone":
			part(item, "Base", _box(Vector3(0.5, 0.06, 0.5)), "block", style, Vector3(0, 0.03, 0))
			part(item, "Cone", _cylinder(0.04, 0.2, 0.6), "accent_1", style, Vector3(0, 0.36, 0))
			part(
				item,
				"Stripe",
				_cylinder(0.11, 0.14, 0.09),
				"border_band",
				style,
				Vector3(0, 0.36, 0)
			)
		"crane_post":
			part(item, "Base", _box(Vector3(0.7, 0.3, 0.7)), "block", style, Vector3(0, 0.15, 0))
			part(item, "Mast", _box(Vector3(0.22, 2.6, 0.22)), "border", style, Vector3(0, 1.5, 0))
			part(
				item, "Jib", _box(Vector3(1.4, 0.16, 0.16)), "accent_2", style, Vector3(0.5, 2.7, 0)
			)
			part(item, "Light", _sphere(0.14), "accent_3", style, Vector3(-0.2, 2.9, 0), false)
		"crystal":
			part(item, "Core", _cylinder(0.0, 0.3, 1.2, 5), "accent_3", style, Vector3(0, 0.6, 0))
			var side: MeshInstance3D = part(
				item, "Side", _cylinder(0.0, 0.2, 0.8, 5), "accent_1", style, Vector3(0.3, 0.4, 0.1)
			)
			side.rotation.z = -0.35
			part(item, "Base", _cylinder(0.4, 0.46, 0.14, 6), "block", style, Vector3(0, 0.07, 0))
		"mushroom":
			part(item, "Stem", _cylinder(0.12, 0.16, 0.6), "border_band", style, Vector3(0, 0.3, 0))
			part(item, "Cap", _sphere(0.42, 10, 4), "accent_1", style, Vector3(0, 0.66, 0))
			part(item, "Spot", _sphere(0.1, 6, 3), "accent_2", style, Vector3(0.1, 1.0, 0.1), false)
		_:
			_build_more(item, kind, style)
	return item


## Adds a mesh to `parent` coloured by the colour role `role` of the style (the role is kept in
## the `role` metadata).
static func part(
	parent: Node,
	node_name: String,
	mesh: Mesh,
	role: String,
	style: Dictionary,
	at: Vector3,
	outlined: bool = true
) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = WorldLooks.material(style, role, outlined)
	instance.set_meta("role", role)
	instance.position = at
	parent.add_child(instance, true)
	return instance


## Draws a border wall of `size` into `body` in the style's `border_shape`: a block, a band
## round its foot and a cap on top; `neon` adds a glowing strip along the wall.
static func border(body: StaticBody3D, size: Vector3, style: Dictionary) -> void:
	_slab(body, size, style, "border", "border_top")
	if style["border_shape"] == "neon":
		var strip: Vector3 = Vector3(size.x + 0.04, 0.12, size.z + 0.04)
		part(body, "Strip", _box(strip), "accent_3", style, Vector3(0.0, size.y * 0.2, 0.0), false)


## Draws a cover block of `size` into `body` in the style's `block_shape`: `slab` is a block with
## a band and a cap, `mossy` a block with a thick, wide cap of moss and a drip of moss down one
## long side, `container` a shipping container with a lid and a glowing sign strip, `crystal` a
## block with a glowing cap and two crystal spikes, `forge` a dark block with a glowing seam, a
## hot plate on top and a chimney, `stalagmite` a stone block with two tall glowing spires,
## `building` a small building with a roof, a row of lit windows and an awning; `bamboo`, `candy`
## and `machine` are drawn by `WorldPropsToys`, `hull`, `module` and `sandstone` by
## `WorldPropsShore`.
static func block(body: StaticBody3D, size: Vector3, style: Dictionary) -> void:
	match style["block_shape"]:
		"mossy":
			_mossy(body, size, style)
		"container":
			part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
			var lid: Vector3 = Vector3(size.x + 0.1, 0.1, size.z + 0.1)
			part(body, "Top", _box(lid), "block_top", style, Vector3(0.0, size.y / 2.0, 0.0))
			var sign_size: Vector3 = Vector3(size.x * 0.8, 0.14, size.z + 0.04)
			var sign_at: Vector3 = Vector3(0.0, size.y * 0.25, 0.0)
			part(body, "Sign", _box(sign_size), "accent_3", style, sign_at, false)
		"crystal":
			part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
			var cap: Vector3 = Vector3(size.x + 0.1, 0.2, size.z + 0.1)
			part(body, "Top", _box(cap), "block_top", style, Vector3(0.0, size.y / 2.0, 0.0))
			var spike: CylinderMesh = _cylinder(0.0, 0.28, 0.9, 5)
			var along: float = size.x / 2.0 - 0.5 if size.x >= size.z else 0.0
			var depth: float = 0.0 if size.x >= size.z else size.z / 2.0 - 0.5
			var high: float = size.y / 2.0 + 0.55
			part(body, "SpikeA", spike, "block_top", style, Vector3(-along, high, -depth), false)
			part(body, "SpikeB", spike, "block_top", style, Vector3(along, high, depth), false)
		"forge":
			part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
			var plate: Vector3 = Vector3(size.x + 0.16, 0.2, size.z + 0.16)
			part(body, "Top", _box(plate), "block_top", style, Vector3(0.0, size.y / 2.0, 0.0))
			var seam: Vector3 = Vector3(size.x * 0.8, 0.12, size.z + 0.04)
			part(
				body,
				"Seam",
				_box(seam),
				"accent_3",
				style,
				Vector3(0.0, -size.y * 0.15, 0.0),
				false
			)
			var stack_at: float = size.x / 2.0 - 0.5 if size.x >= size.z else 0.0
			var stack_depth: float = 0.0 if size.x >= size.z else size.z / 2.0 - 0.5
			var stack_height: float = size.y / 2.0 + 0.5
			part(
				body,
				"Chimney",
				_box(Vector3(0.45, 0.8, 0.45)),
				"block",
				style,
				Vector3(stack_at, stack_height, stack_depth)
			)
		"stalagmite":
			part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
			var rock_cap: Vector3 = Vector3(size.x + 0.1, 0.16, size.z + 0.1)
			part(body, "Top", _box(rock_cap), "block_top", style, Vector3(0.0, size.y / 2.0, 0.0))
			var tall: float = size.y / 2.0 + 0.75
			var ice: CylinderMesh = _cylinder(0.0, 0.34, 1.5, 6)
			var pink: CylinderMesh = _cylinder(0.0, 0.24, 1.0, 6)
			var reach: float = size.x / 2.0 - 0.6 if size.x >= size.z else 0.0
			var back: float = 0.0 if size.x >= size.z else size.z / 2.0 - 0.6
			part(body, "SpireA", ice, "accent_3", style, Vector3(-reach, tall, -back), false)
			part(body, "SpireB", pink, "accent_1", style, Vector3(reach, tall - 0.25, back), false)
		"building":
			part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
			var roof: Vector3 = Vector3(size.x + 0.2, 0.3, size.z + 0.2)
			part(body, "Roof", _box(roof), "block_top", style, Vector3(0.0, size.y / 2.0, 0.0))
			var windows: Vector3 = Vector3(size.x * 0.7, 0.3, size.z + 0.04)
			part(
				body,
				"Windows",
				_box(windows),
				"accent_2",
				style,
				Vector3(0.0, size.y * 0.15, 0.0),
				false
			)
			var awning: Vector3 = Vector3(size.x * 0.5, 0.14, size.z + 0.12)
			part(body, "Awning", _box(awning), "accent_1", style, Vector3(0.0, -size.y * 0.2, 0.0))
		"bamboo", "candy", "machine":
			WorldPropsToys.block(body, size, style)
		"hull", "module", "sandstone":
			WorldPropsShore.block(body, size, style)
		_:
			_slab(body, size, style, "block", "block_top")


## The mesh of one plant of a `plant_shape`, centred on its own middle (it stands `PLANT_HEIGHT`
## / 2 above the ground).
static func plant_mesh(shape: String) -> Mesh:
	match shape:
		"fern":
			return _cylinder(0.0, 0.34, PLANT_HEIGHT, 6)
		"reed":
			return _cylinder(0.05, 0.12, PLANT_HEIGHT, 5)
		"glow_fern":
			return _cylinder(0.0, 0.26, PLANT_HEIGHT, 4)
		"ember":
			return _cylinder(0.0, 0.14, PLANT_HEIGHT, 4)
		"crystal_bud":
			return _cylinder(0.08, 0.17, PLANT_HEIGHT, 6)
		"tree":
			return _sphere(PLANT_HEIGHT / 2.0, 6, 3)
		"bamboo":
			return _cylinder(0.09, 0.11, PLANT_HEIGHT, 6)
		"jelly":
			return _cylinder(0.2, 0.34, PLANT_HEIGHT, 8)
		"cable":
			return _cylinder(0.05, 0.05, PLANT_HEIGHT, 4)
		"sprout":
			return _cylinder(0.16, 0.06, PLANT_HEIGHT, 8)
		"palm":
			return _cylinder(0.32, 0.05, PLANT_HEIGHT, 5)
	return _cylinder(0.0, 0.3, PLANT_HEIGHT, 6)


## The meshes of the outside scenery of a kind: a list of `{name, mesh, role, lift}`, one
## MultiMesh each (a unit-sized mesh; the instance scale makes it big).
static func outside_parts(kind: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry: Dictionary in OUTSIDE_PARTS.get(kind, OUTSIDE_PARTS["boulders"]):
		var found: Dictionary = entry.duplicate()
		found["mesh"] = _outside_mesh(String(entry["name"]))
		result.append(found)
	return result


static func _build_more(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"anvil", "lava_pool", "ember", "chimney", "brazier":
			_build_forge(item, kind, style)
		"crystal_cluster", "stalagmite", "glow_moss":
			_build_cave(item, kind, style)
		"bench", "hydrant", "street_sign", "street_lamp":
			_build_city(item, kind, style)
		"crate_stack", "anchor", "chest", "palm", "crater", "antenna", "moonrock", "solar_panel":
			WorldPropsShore.build(item, kind, style)
		"habitat_module", "cactus", "bones", "jar", "dune", "pool":
			WorldPropsShore.build(item, kind, style)
		_:
			WorldPropsToys.build(item, kind, style)


# Lava Forge: an anvil, a pool of lava, a heap of embers, a chimney and a brazier.
static func _build_forge(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"anvil":
			part(item, "Foot", _box(Vector3(0.64, 0.2, 0.4)), "block", style, Vector3(0, 0.1, 0))
			part(item, "Waist", _box(Vector3(0.3, 0.26, 0.28)), "block", style, Vector3(0, 0.33, 0))
			part(
				item, "Face", _box(Vector3(0.84, 0.2, 0.36)), "accent_2", style, Vector3(0, 0.56, 0)
			)
			var horn: MeshInstance3D = part(
				item, "Horn", _cylinder(0.02, 0.14, 0.4), "accent_2", style, Vector3(0.6, 0.56, 0)
			)
			horn.rotation.z = -PI / 2.0
		"lava_pool":
			part(item, "Rim", _cylinder(0.9, 0.96, 0.12), "block", style, Vector3(0, 0.06, 0))
			part(
				item,
				"Lava",
				_cylinder(0.78, 0.78, 0.06),
				"accent_1",
				style,
				Vector3(0, 0.13, 0),
				false
			)
			part(
				item,
				"Bubble",
				_sphere(0.14, 8, 4),
				"accent_3",
				style,
				Vector3(0.2, 0.16, 0.1),
				false
			)
		"ember":
			part(item, "Coals", _cylinder(0.3, 0.4, 0.2, 6), "block", style, Vector3(0, 0.1, 0))
			part(
				item,
				"Glow",
				_cylinder(0.22, 0.3, 0.08, 6),
				"accent_3",
				style,
				Vector3(0, 0.22, 0),
				false
			)
			part(
				item,
				"Flame",
				_cylinder(0.0, 0.14, 0.5, 4),
				"accent_1",
				style,
				Vector3(0, 0.5, 0),
				false
			)
		"chimney":
			part(item, "Base", _box(Vector3(0.7, 0.4, 0.7)), "block", style, Vector3(0, 0.2, 0))
			part(item, "Stack", _cylinder(0.22, 0.28, 1.6), "block", style, Vector3(0, 1.2, 0))
			part(
				item,
				"Rim",
				_cylinder(0.3, 0.3, 0.1),
				"border_band",
				style,
				Vector3(0, 2.05, 0),
				false
			)
			part(
				item,
				"Fire",
				_cylinder(0.18, 0.18, 0.04),
				"accent_3",
				style,
				Vector3(0, 2.1, 0),
				false
			)
		"brazier":
			part(item, "Leg", _cylinder(0.08, 0.12, 0.7), "block", style, Vector3(0, 0.35, 0))
			part(item, "Bowl", _cylinder(0.4, 0.22, 0.25), "border_top", style, Vector3(0, 0.8, 0))
			part(
				item,
				"Fire",
				_cylinder(0.0, 0.22, 0.6, 5),
				"accent_3",
				style,
				Vector3(0, 1.2, 0),
				false
			)


# Crystal Caves: a cluster of crystals, a stalagmite and a patch of glowing moss.
static func _build_cave(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"crystal_cluster":
			part(item, "Base", _cylinder(0.5, 0.55, 0.12, 6), "block", style, Vector3(0, 0.06, 0))
			part(
				item,
				"Big",
				_cylinder(0.0, 0.3, 1.4, 5),
				"accent_3",
				style,
				Vector3(0, 0.7, 0),
				false
			)
			var mid: MeshInstance3D = part(
				item,
				"Mid",
				_cylinder(0.0, 0.22, 1.0, 5),
				"accent_1",
				style,
				Vector3(0.35, 0.5, 0.1),
				false
			)
			mid.rotation.z = -0.3
			var small: MeshInstance3D = part(
				item,
				"Small",
				_cylinder(0.0, 0.16, 0.7, 5),
				"block_top",
				style,
				Vector3(-0.3, 0.35, -0.1)
			)
			small.rotation.z = 0.35
		"stalagmite":
			part(item, "Spire", _cylinder(0.0, 0.4, 1.4, 6), "block", style, Vector3(0, 0.7, 0))
			part(
				item,
				"Tip",
				_cylinder(0.0, 0.14, 0.45, 6),
				"accent_3",
				style,
				Vector3(0, 1.2, 0),
				false
			)
			part(
				item, "Small", _cylinder(0.0, 0.25, 0.8, 6), "block", style, Vector3(0.5, 0.4, 0.2)
			)
		"glow_moss":
			part(
				item,
				"Patch",
				_cylinder(0.5, 0.55, 0.06, 8),
				"bush_ground",
				style,
				Vector3(0, 0.03, 0)
			)
			part(
				item,
				"TuftA",
				_cylinder(0.0, 0.14, 0.4, 5),
				"accent_3",
				style,
				Vector3(-0.15, 0.22, 0),
				false
			)
			part(
				item,
				"TuftB",
				_cylinder(0.0, 0.12, 0.3, 5),
				"accent_2",
				style,
				Vector3(0.2, 0.18, 0.1),
				false
			)


# Mini City: a bench, a fire hydrant, a street sign and a street lamp.
static func _build_city(item: Node3D, kind: String, style: Dictionary) -> void:
	match kind:
		"bench":
			part(
				item,
				"Seat",
				_box(Vector3(1.2, 0.1, 0.4)),
				"bush_ground",
				style,
				Vector3(0, 0.34, 0)
			)
			part(
				item,
				"Back",
				_box(Vector3(1.2, 0.36, 0.08)),
				"bush_ground",
				style,
				Vector3(0, 0.6, -0.18)
			)
			for x: float in [-0.5, 0.5]:
				part(
					item,
					"Leg",
					_box(Vector3(0.08, 0.3, 0.34)),
					"border_top",
					style,
					Vector3(x, 0.15, 0)
				)
		"hydrant":
			part(item, "Body", _cylinder(0.16, 0.2, 0.6), "accent_1", style, Vector3(0, 0.3, 0))
			part(item, "Cap", _sphere(0.17, 8, 3), "accent_1", style, Vector3(0, 0.62, 0))
			part(
				item,
				"Nozzle",
				_box(Vector3(0.44, 0.1, 0.1)),
				"accent_2",
				style,
				Vector3(0, 0.38, 0)
			)
		"street_sign":
			part(item, "Post", _cylinder(0.04, 0.05, 1.5), "border_top", style, Vector3(0, 0.75, 0))
			part(
				item,
				"Board",
				_box(Vector3(0.6, 0.4, 0.05)),
				"accent_3",
				style,
				Vector3(0, 1.4, 0),
				false
			)
			part(
				item,
				"Stripe",
				_box(Vector3(0.44, 0.08, 0.06)),
				"scenery_alt",
				style,
				Vector3(0, 1.4, 0)
			)
		"street_lamp":
			part(item, "Base", _cylinder(0.2, 0.25, 0.2), "border_band", style, Vector3(0, 0.1, 0))
			part(item, "Post", _cylinder(0.06, 0.09, 2.4), "border_top", style, Vector3(0, 1.4, 0))
			part(
				item,
				"Arm",
				_box(Vector3(0.5, 0.07, 0.07)),
				"border_top",
				style,
				Vector3(0.2, 2.58, 0)
			)
			part(item, "Bulb", _sphere(0.18), "accent_2", style, Vector3(0.4, 2.5, 0), false)


static func _mossy(body: StaticBody3D, size: Vector3, style: Dictionary) -> void:
	part(body, "Mesh", _box(size), "block", style, Vector3.ZERO)
	var cap: Vector3 = Vector3(size.x + 0.2, 0.34, size.z + 0.2)
	part(body, "Top", _box(cap), "block_top", style, Vector3(0.0, size.y / 2.0, 0.0))
	var across: bool = size.x >= size.z
	var drip: Vector3 = Vector3(size.x * 0.5, size.y * 0.55, 0.08)
	var at: Vector3 = Vector3(0.0, size.y * 0.1, size.z / 2.0 + 0.02)
	if not across:
		drip = Vector3(0.08, size.y * 0.55, size.z * 0.5)
		at = Vector3(size.x / 2.0 + 0.02, size.y * 0.1, 0.0)
	part(body, "Drip", _box(drip), "block_top", style, at)


static func _outside_mesh(part_name: String) -> Mesh:
	match part_name:
		"OutsideTrunks":
			return _cylinder(0.14, 0.2, 2.0, 6)
		"OutsideCrowns":
			return _sphere(0.9, 7, 4)
		"OutsidePylons":
			return _cylinder(0.1, 0.18, 4.0, 6)
		"OutsideCrystals":
			return _cylinder(0.0, 0.6, 3.0, 5)
		"OutsideCones":
			return _cylinder(0.12, 1.0, 2.4, 7)
		"OutsideTowers":
			return _box(Vector3(1.2, 4.0, 1.2))
		"OutsideBamboo":
			return _cylinder(0.12, 0.16, 5.0, 6)
		"OutsideSticks":
			return _cylinder(0.07, 0.07, 3.0, 5)
		"OutsideSweets":
			return _sphere(0.9, 8, 4)
		"OutsideTanks":
			return _cylinder(0.7, 0.7, 3.0, 8)
		"OutsideDomes":
			return _sphere(1.2, 8, 3)
		"OutsideDunes":
			return _sphere(1.8, 8, 3)
	return _sphere(0.5, 7, 3)


static func _slab(
	body: StaticBody3D, size: Vector3, style: Dictionary, wall_role: String, top_role: String
) -> void:
	part(body, "Mesh", _box(size), wall_role, style, Vector3.ZERO)
	var band: Vector3 = size + Vector3(0.08, 0.0, 0.08)
	band.y = size.y * 0.16
	part(body, "Band", _box(band), "border_band", style, Vector3(0.0, -size.y * 0.12, 0.0))
	var cap: Vector3 = Vector3(size.x + 0.14, 0.2, size.z + 0.14)
	part(body, "Top", _box(cap), top_role, style, Vector3(0.0, size.y / 2.0, 0.0))


static func _box(size: Vector3) -> BoxMesh:
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	return box


static func _cylinder(
	top_radius: float, bottom_radius: float, height: float, segments: int = SEGMENTS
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
