class_name Shot
extends Node3D
## A shot: a glowing ball that flies straight at `Combat.SHOT_SPEED`. Every physics frame it
## casts a ray from where it is to where it will be, so it never misses a thin wall; it stops
## at the first wall, rock or target, or after `Combat.SHOT_RANGE`. A target with `hit` takes
## the shot's `damage` (`Combat.DAMAGE` unless the shooter's differs). Then it emits `ended` and
## frees itself. A picture fighter's shot shows its projectile picture instead of the ball
## (spec 09, D38); only the look changes.
## A Super shot sets its own numbers before `launch`: `max_range`, `through_walls` (the ray
## ignores walls and rocks and stops only at fighters and targets) and `size_scale`; a fighter
## type's shot also sets `speed`, `pierce` (the ray goes on after a hit, each body is hit once) and
## `blast_radius` (where the shot ends it hurts every other fighter and target within the radius
## once, `blast_by` excepted). The defaults give the normal shot exactly as it always was.
## `hit_target` says what the shot hit.

signal ended(end_position: Vector3, hit_something: bool)
## A target with `hit` was hit; emitted after its damage and before `ended`.
signal hit_target(target: Object)

## Physics layers the shot stops at: world (1), fighters (2) and targets (3).
const COLLISION_MASK: int = 0b111
## The same without the world layer, for a shot that goes through walls and rocks.
const THROUGH_WALLS_MASK: int = 0b110
const RADIUS: float = 0.22
const CORE_RADIUS: float = 0.12
const HALO_RADIUS: float = 0.36
const TAIL_LENGTH: float = 1.1
## A projectile picture's length along the flight, in metres (its height from its aspect).
const PICTURE_LENGTH: float = 1.0
const PICTURE_SHADER: Shader = preload("res://scenes/toon/projectile.gdshader")

## Meshes and materials are shared by all shots (per colour), so firing creates no new ones.
static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}

## Unit direction on the ground plane (y = 0).
var direction: Vector3 = Vector3.FORWARD
var travelled: float = 0.0
## What the shot takes off the target it hits.
var damage: int = Combat.DAMAGE
## How far the shot flies, in metres.
var max_range: float = Combat.SHOT_RANGE
## True: walls and rocks do not stop the shot.
var through_walls: bool = false
## The whole shot's size, times the normal one.
var size_scale: float = 1.0
## How fast the shot flies, in metres a second.
var speed: float = Combat.SHOT_SPEED
## True: after a hit the shot flies on and hits the next body.
var pierce: bool = false
## Radius in metres of the explosion where the shot ends; 0 for none.
var blast_radius: float = 0.0
## The shooter, who the explosion does not hurt.
var blast_by: Object = null
## The shooter's team (`Fighter.team`): the shot flies through a fighter of this team. -1 for none.
var team: int = -1
## The number a friend's device knows the shot by (set by the arena; 0 for none).
var net_id: int = 0
## The fighter that fired the shot (null for none).
var shooter: Fighter = null
## True for a shot a friend only shows: it flies its `max_range` at its `speed` along its
## direction with no rays and no damage, and ends as usual.
var display_only: bool = false
var _done: bool = false
## Where the first ray starts: behind the muzzle, so a wall or target the muzzle is already
## inside of is still hit (a ray does not report a shape it starts in).
var _ray_from: Vector3 = Vector3.ZERO
## The body that fired the shot: its rays never hit it.
var _exclude: Array[RID] = []


## Sets where the shot starts, where it flies and its colour; call before adding it to a scene.
## `cast_from` (default `from`) is where the first ray starts, e.g. the fighter's centre.
## The `shooter` is never hit by its own shot. With a `picture` the shot shows it, turned along
## the flight, instead of the ball. The shot takes `hit_damage` off what it hits.
func launch(
	from: Vector3,
	toward: Vector3,
	color: Color,
	cast_from: Vector3 = Vector3.INF,
	shooter: CollisionObject3D = null,
	picture: Texture2D = null,
	hit_damage: int = Combat.DAMAGE
) -> void:
	position = from
	damage = hit_damage
	_ray_from = from if cast_from == Vector3.INF else cast_from
	if shooter != null:
		_exclude = [shooter.get_rid()]
	direction = Vector3(toward.x, 0.0, toward.z).normalized()
	scale = Vector3.ONE * size_scale
	if picture != null:
		_build_picture(picture)
	else:
		_build(color)


func _physics_process(delta: float) -> void:
	if _done:
		return
	if display_only:
		_fly_display(delta)
		return
	var step: float = minf(speed * delta, max_range - travelled)
	var to: Vector3 = global_position + direction * step
	var mask: int = THROUGH_WALLS_MASK if through_walls else COLLISION_MASK
	var hit_something: bool = false
	while true:
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			_ray_from, to, mask
		)
		query.exclude = _exclude
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			break
		var collider: Object = hit["collider"]
		if _is_ally(collider):
			_exclude.append((collider as CollisionObject3D).get_rid())
			_ray_from = hit["position"]
			continue
		hit_something = true
		global_position = hit["position"]
		if collider.has_method("hit"):
			collider.call("hit", damage)
			hit_target.emit(collider)
		if not pierce or not collider.has_method("hit"):
			_blast(collider)
			_end(true)
			return
		_exclude.append((collider as CollisionObject3D).get_rid())
		_ray_from = global_position
	global_position = to
	_ray_from = to
	travelled += step
	if travelled >= max_range - 0.001:
		_blast(null)
		_end(hit_something)


func _end(hit_something: bool) -> void:
	_done = true
	ended.emit(global_position, hit_something)
	queue_free()


## A shown shot just flies on; it ends at the end of its range.
func _fly_display(delta: float) -> void:
	var step: float = minf(speed * delta, max_range - travelled)
	global_position += direction * step
	travelled += step
	if travelled >= max_range - 0.001:
		_end(false)


func _is_ally(body: Object) -> bool:
	return team >= 0 and body is Fighter and (body as Fighter).team == team


## The explosion where the shot ends: every fighter and target within `blast_radius`, but the
## shooter and the body the shot hit directly (it already took its damage), takes the damage once.
func _blast(direct_hit: Object) -> void:
	if blast_radius <= 0.0:
		return
	var center: Vector2 = Vector2(global_position.x, global_position.z)
	var bodies: Array[Node3D] = []
	var points: Array[Vector2] = []
	for group: String in ["fighters", "targets"]:
		for node: Node in get_tree().get_nodes_in_group(group):
			if node == blast_by or node == direct_hit or not node is Node3D or _is_ally(node):
				continue
			bodies.append(node)
			points.append(Vector2(node.global_position.x, node.global_position.z))
	for index: int in Combat.in_blast(center, blast_radius, points):
		if bodies[index].has_method("hit"):
			bodies[index].call("hit", damage)


## A white-hot core in a ball of the fighter's colour, a see-through halo and a tail behind.
func _build(color: Color) -> void:
	var glow: Color = color.lightened(0.1)
	_part("Halo", _sphere(HALO_RADIUS), _material(glow, 0.4))
	_part("Ball", _sphere(RADIUS), _material(glow, 1.0))
	_part("Core", _sphere(CORE_RADIUS), _material(Color(1.0, 1.0, 0.92), 1.0))
	var tail: MeshInstance3D = _part("Tail", _tail(), _material(glow, 0.55))
	# The cone's tip points backwards, away from the flight direction.
	tail.basis = Basis.looking_at(direction) * Basis(Vector3.RIGHT, PI / 2.0)
	tail.position = -direction * TAIL_LENGTH / 2.0


## The projectile picture on a quad whose x axis is the flight (the shader faces it to the
## camera and turns it along the flight on the screen).
func _build_picture(picture: Texture2D) -> void:
	var part: MeshInstance3D = _part("Picture", _picture_quad(picture), _picture_material(picture))
	part.basis = Basis(Vector3.UP, atan2(-direction.z, direction.x))
	# The shader moves the quad off its mesh's box (faced to the camera, lifted towards it).
	part.extra_cull_margin = PICTURE_LENGTH


func _part(part_name: String, mesh: Mesh, material: Material) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part


static func _sphere(radius: float) -> SphereMesh:
	var key: String = "sphere %.2f" % radius
	if not _meshes.has(key):
		var sphere: SphereMesh = SphereMesh.new()
		sphere.radius = radius
		sphere.height = radius * 2.0
		sphere.radial_segments = 12
		sphere.rings = 6
		_meshes[key] = sphere
	return _meshes[key]


static func _tail() -> CylinderMesh:
	if not _meshes.has("tail"):
		var cone: CylinderMesh = CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = RADIUS * 0.9
		cone.height = TAIL_LENGTH
		cone.radial_segments = 10
		cone.rings = 1
		_meshes["tail"] = cone
	return _meshes["tail"]


static func _picture_quad(picture: Texture2D) -> QuadMesh:
	var key: String = "picture %d" % picture.get_rid().get_id()
	if not _meshes.has(key):
		var quad: QuadMesh = QuadMesh.new()
		var aspect: float = float(picture.get_height()) / picture.get_width()
		quad.size = Vector2(PICTURE_LENGTH, PICTURE_LENGTH * aspect)
		_meshes[key] = quad
	return _meshes[key]


static func _picture_material(picture: Texture2D) -> ShaderMaterial:
	var key: String = "picture %d" % picture.get_rid().get_id()
	if not _materials.has(key):
		var material: ShaderMaterial = ShaderMaterial.new()
		material.shader = PICTURE_SHADER
		material.set_shader_parameter("picture", picture)
		_materials[key] = material
	return _materials[key]


## Unshaded, so it glows in its own colour in sun and shade.
static func _material(color: Color, alpha: float) -> StandardMaterial3D:
	var key: String = "%s %.2f" % [color.to_html(), alpha]
	if not _materials.has(key):
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(color, alpha)
		if alpha < 1.0:
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materials[key] = material
	return _materials[key]
