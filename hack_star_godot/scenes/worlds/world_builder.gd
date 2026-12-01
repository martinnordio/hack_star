class_name WorldBuilder
extends Node3D
## Any world with a style (`WorldStyles`), drawn from the active `ArenaLayout` at `_ready` (spec
## 18, D6): the floor and its collision (into `floor_body`), ground tiles by the style's pattern,
## the outside scenery, the border and the cover blocks (one `StaticBody3D` each, into `walls`),
## the plants on the bush patches and the decoration props. It is built like `Canyon` and has the
## same `break_cover`; it has no `apply_variation`, so the colour variations do not change it (D7).
## The many small pieces (tiles, outside scenery, plants) are MultiMeshes with the `transforms`
## metadata, as in `Canyon`; every colour comes from the style through `WorldLooks`.

const TILE_SIZE: float = 2.0
const FLOOR_THICKNESS: float = 0.2
const OUTSIDE_SIZE: float = 90.0
const OUTSIDE_COUNT: int = 40
const PLANT_SPACING: float = 0.85
## How far (metres) around a removed bush patch plants are hidden, and around a removed rock a
## prop.
const PLANT_MARGIN: float = 0.45
const PROP_MARGIN: float = 0.2
## Corner props stand this far in from the corner of the arena, on top of the border.
const CORNER_INSET: float = 0.5
const CAP_HEIGHT: float = 0.1

@export var floor_body: StaticBody3D
@export var walls: Node3D

## The id of the world to build (`WorldStyles`).
var world_id: String = Worlds.JUNGLE_RUINS

var _style: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ground_patches: Array[MeshInstance3D] = []
var _broken: bool = false


func _ready() -> void:
	_style = WorldStyles.style(world_id)
	_rng.seed = int(_style["seed"])
	_build_light()
	_build_floor()
	_build_walls()
	_build_outside()
	_build_plants()
	_build_decoration()


## The world's style (a copy).
func style() -> Dictionary:
	return _style.duplicate(true)


## Breaks the cover apart (overtime, spec 11 D11): `removed` is what `ArenaLayout.remove_cover()`
## returned. The cover blocks and the bush patches' ground go, the plants on the patches and any
## prop on a removed rect are hidden, and `effects` plays a debris burst at each piece in the
## colours of the style. The border, the outside scenery and the other props stay. Does nothing
## the second time.
func break_cover(removed: Dictionary, effects: ArenaEffects) -> void:
	if _broken:
		return
	_broken = true
	var rocks: Array[Rect2] = []
	rocks.assign(removed.get("walls", []))
	var bushes: Array[Rect2] = []
	bushes.assign(removed.get("bushes", []))
	CoverBreak.free_bodies(walls)
	_ground_patches = CoverBreak.free_role(_ground_patches, "bush_ground")
	CoverBreak.hide_inside(get_node("Plants"), bushes, PLANT_MARGIN)
	var covered: Array[Rect2] = rocks.duplicate()
	covered.append_array(bushes)
	for item: Node3D in get_node("Decoration").get_children():
		var at: Vector2 = Vector2(item.position.x, item.position.z)
		if ArenaLayout.inside_any(at, covered, PROP_MARGIN):
			item.visible = false
	if effects == null:
		return
	for rock: Rect2 in rocks:
		var at: Vector2 = rock.get_center()
		var color: Color = WorldLooks.color(_style, "block")
		effects.play(ArenaEffects.DEBRIS, Vector3(at.x, Canyon.ROCK_HEIGHT / 2.0, at.y), color)
	for bush: Rect2 in bushes:
		var at: Vector2 = bush.get_center()
		var color: Color = WorldLooks.color(_style, "plant")
		effects.play(ArenaEffects.DEBRIS, Vector3(at.x, 0.5, at.y), color)


func _build_light() -> void:
	var arena: Node = get_parent()
	if arena == null:
		return
	WorldLighting.use_pack_light(
		arena.get_node_or_null("WorldEnvironment"), arena.get_node_or_null("Sun"), _style["light"]
	)


func _build_floor() -> void:
	var size: Vector2 = ArenaLayout.size()
	floor_body.position = Vector3(0.0, -FLOOR_THICKNESS / 2.0, 0.0)
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "Collision"
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(size.x, FLOOR_THICKNESS, size.y)
	shape.shape = box
	floor_body.add_child(shape)
	var floor_mesh: BoxMesh = BoxMesh.new()
	floor_mesh.size = box.size
	WorldProps.part(floor_body, "Mesh", floor_mesh, "ground_alt", _style, Vector3.ZERO, false)
	var outside: PlaneMesh = PlaneMesh.new()
	outside.size = Vector2(OUTSIDE_SIZE, OUTSIDE_SIZE) + size - WorldSizes.size_of(WorldSizes.SMALL)
	WorldProps.part(self, "Outside", outside, "outside", _style, Vector3(0.0, -0.15, 0.0), false)
	_build_tiles(size)
	for bush: Rect2 in ArenaLayout.bushes():
		var patch: PlaneMesh = PlaneMesh.new()
		patch.size = bush.size + Vector2(0.4, 0.4)
		var at: Vector2 = bush.get_center()
		var ground: MeshInstance3D = WorldProps.part(
			self, "BushGround", patch, "bush_ground", _style, Vector3(at.x, 0.02, at.y), false
		)
		ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ground_patches.append(ground)


# Ground tiles in two shades by the style's pattern, each a little different.
func _build_tiles(size: Vector2) -> void:
	var tile: PlaneMesh = PlaneMesh.new()
	tile.size = Vector2.ONE * TILE_SIZE * 0.94
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	var columns: int = int(size.x / TILE_SIZE)
	var rows: int = int(size.y / TILE_SIZE)
	for column: int in columns:
		for row: int in rows:
			var x: float = -size.x / 2.0 + (column + 0.5) * TILE_SIZE
			var z: float = -size.y / 2.0 + (row + 0.5) * TILE_SIZE
			transforms.append(Transform3D(Basis.IDENTITY, Vector3(x, 0.01, z)))
			var role: String = WorldStyles.tile_role(
				_style["ground_pattern"], column, row, columns, rows
			)
			colors.append(WorldLooks.color(_style, role).lightened(_rng.randf_range(0.0, 0.06)))
	var tiles: MultiMeshInstance3D = _multimesh(
		"GroundTiles", tile, WorldLooks.instanced(false), transforms, colors
	)
	tiles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_walls() -> void:
	var all_walls: Array[Rect2] = ArenaLayout.walls()
	for index: int in all_walls.size():
		var rect: Rect2 = all_walls[index]
		var is_border: bool = index < ArenaLayout.border_count()
		var height: float = Canyon.wall_height(index)
		var body: StaticBody3D = StaticBody3D.new()
		body.name = "Border%d" % index if is_border else "Rock%d" % index
		var center: Vector2 = rect.get_center()
		body.position = Vector3(center.x, height / 2.0, center.y)
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.name = "Collision"
		var box: BoxShape3D = BoxShape3D.new()
		box.size = Vector3(rect.size.x, height, rect.size.y)
		shape.shape = box
		body.add_child(shape)
		if is_border:
			WorldProps.border(body, box.size, _style)
		else:
			WorldProps.block(body, box.size, _style)
		walls.add_child(body)


# Scenery just outside the arena, so the world goes on beyond the walls: 40 pieces round a Small
# arena, more round a bigger one (in proportion to its border).
func _build_outside() -> void:
	var half: Vector2 = ArenaLayout.size() / 2.0
	var small: Vector2 = WorldSizes.size_of(WorldSizes.SMALL)
	var count: int = roundi(OUTSIDE_COUNT * (half.x + half.y) / ((small.x + small.y) / 2.0))
	var spots: Array[Vector3] = []
	var scales: Array[float] = []
	for step: int in count:
		var along: float = _rng.randf_range(-1.0, 1.0)
		var out: float = _rng.randf_range(0.8, 5.0)
		var at: Vector2
		match step % 4:
			0:
				at = Vector2(along * (half.x + 4.0), -half.y - out)
			1:
				at = Vector2(along * (half.x + 4.0), half.y + out + 1.0)
			2:
				at = Vector2(-half.x - out, along * half.y)
			_:
				at = Vector2(half.x + out, along * half.y)
		spots.append(Vector3(at.x, 0.0, at.y))
		scales.append(_rng.randf_range(0.8, 1.7))
	for entry: Dictionary in WorldProps.outside_parts(_style["outside"]):
		var transforms: Array[Transform3D] = []
		var colors: Array[Color] = []
		for index: int in count:
			var turn: Basis = Basis(Vector3.UP, index * 1.7).scaled(Vector3.ONE * scales[index])
			var at: Vector3 = spots[index] + Vector3(0.0, float(entry["lift"]) * scales[index], 0.0)
			transforms.append(Transform3D(turn, at))
			var shade: float = float(index % 5) * 0.03
			colors.append(WorldLooks.color(_style, entry["role"]).lightened(shade))
		_multimesh(entry["name"], entry["mesh"], WorldLooks.instanced(), transforms, colors)


# Plants on a jittered grid over every bush patch.
func _build_plants() -> void:
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	for bush: Rect2 in ArenaLayout.bushes():
		var columns: int = maxi(1, roundi(bush.size.x / PLANT_SPACING))
		var rows: int = maxi(1, roundi(bush.size.y / PLANT_SPACING))
		var cell: Vector2 = bush.size / Vector2(columns, rows)
		for column: int in columns:
			for row: int in rows:
				var at: Vector2 = bush.position + cell * Vector2(column + 0.5, row + 0.5)
				at += Vector2(_rng.randf_range(-0.15, 0.15), _rng.randf_range(-0.15, 0.15))
				var tall: float = _rng.randf_range(0.85, 1.2)
				var turn: Basis = Basis(Vector3.UP, _rng.randf_range(0.0, TAU))
				var lifted: Vector3 = Vector3(at.x, WorldProps.PLANT_HEIGHT * tall / 2.0, at.y)
				transforms.append(Transform3D(turn.scaled(Vector3(1.0, tall, 1.0)), lifted))
				var mix: float = _rng.randf()
				var from: Color = WorldLooks.color(_style, "plant")
				colors.append(from.lerp(WorldLooks.color(_style, "plant_alt"), mix))
	_multimesh(
		"Plants",
		WorldProps.plant_mesh(_style["plant_shape"]),
		WorldLooks.instanced(),
		transforms,
		colors
	)


func _build_decoration() -> void:
	var holder: Node3D = Node3D.new()
	holder.name = "Decoration"
	add_child(holder)
	var props: Array = _style["props"]
	var spots: Array[Dictionary] = ArenaLayout.decoration()
	for index: int in spots.size():
		var spot: Dictionary = spots[index]
		var at: Vector2 = spot["at"]
		var prop: String = _style["decoration"].get(spot["kind"], props[index % props.size()])
		var item: Node3D = WorldProps.build(prop, _style, holder)
		item.name = "%s%d" % [String(spot["kind"]).to_pascal_case(), index]
		item.position = Vector3(at.x, 0.0, at.y)
		item.rotation.y = index * 1.3
	if not _style.has("corner_prop"):
		return
	var corners: Node3D = Node3D.new()
	corners.name = "Corners"
	add_child(corners)
	var half: Vector2 = ArenaLayout.size() / 2.0 - Vector2.ONE * CORNER_INSET
	for side: float in [-1.0, 1.0]:
		var corner: Node3D = WorldProps.build(_style["corner_prop"], _style, corners)
		corner.name = "Corner%d" % int(side > 0.0)
		corner.position = Vector3(side * half.x, Canyon.WALL_HEIGHT + CAP_HEIGHT, -half.y)


func _multimesh(
	node_name: String,
	mesh: Mesh,
	material: Material,
	transforms: Array[Transform3D],
	colors: Array[Color]
) -> MultiMeshInstance3D:
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for index: int in transforms.size():
		multimesh.set_instance_transform(index, transforms[index])
		multimesh.set_instance_color(index, colors[index])
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multimesh
	instance.set_meta("transforms", transforms.duplicate())
	instance.material_override = material
	add_child(instance)
	return instance
