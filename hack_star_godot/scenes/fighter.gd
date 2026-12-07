class_name Fighter
extends CharacterBody3D
## A fighter that walks on the ground plane. The arena sets `input_direction` every physics
## frame from the keyboard and the touch joystick; tests may set it directly.
## A fighter can be hit: `hit(amount)` lowers `health` (a damage number rises, the health bar,
## when `show_health_bar` was called, follows), it heals after a quiet time (`heal_step`) and
## at 0 health it is knocked out: it spins and shrinks (a picture fighter tips over and fades),
## then is hidden with its collision off. A hit flashes a picture fighter white, and the input turns
## it to its back, front or side view (`face`).
## Every fighter has a `meter` (`SuperMeter`): while hypercharged it moves faster (`move_speed`),
## its shots hurt more (`shot_damage`) and it glows (`HyperGlow`); `show_super_bar` shows the
## meter in a bar over the fighter.

signal hurt(amount: int)
signal knocked_out_now

const BAR_Y: float = 2.3
## The Super bar sits this much under the health bar (metres).
const SUPER_BAR_GAP: float = 0.22
const GLOW_COLOR: Color = Color(1.0, 0.84, 0.2, 0.3)
const GLOW_RADIUS: float = 1.1
const GLOW_PULSE: float = 0.08
const GLOW_PULSE_PER_SECOND: float = 8.0
const NUMBER_Y: float = 2.6
## Over a picture fighter the bar sits this much over the top of its picture (metres).
const PICTURE_BAR_GAP: float = 0.3
const KNOCK_OUT_SECONDS: float = 0.5
const KNOCK_OUT_SPINS: float = 2.0
## The walking speed in m/s of a fighter without a type; a type's speed factor multiplies it.
const WALK_SPEED: float = 5.0
## While dashing the fighter collides with the world only, so it rushes through dummies.
const DASH_MASK: int = 1

static var _glow_material: StandardMaterial3D

@export var speed_per_second: float = WALK_SPEED
## The fighter counts as running above this speed (m/s).
@export var running_speed: float = 0.1
@export var max_health: float = MatchSettings.FIGHTER_HEALTH
## What one of this fighter's shots takes off a target (a match sets it from the power level).
@export var damage: int = Combat.DAMAGE

## Direction from the keyboard or the joystick, length at most 1.
var input_direction: Vector2 = Vector2.ZERO
var health: float = MatchSettings.FIGHTER_HEALTH
var knocked_out: bool = false
## Set when the match is over: the result is final, so hits do nothing any more.
var invulnerable: bool = false
## When the fighter was last hit or fired (seconds of the game clock); healing waits for it.
var last_action_seconds: float = 0.0
## When the fighter last fired (the arena's cool-down).
var last_fire_seconds: float = -INF
## The fighter's team in a match (`Teams`); -1 for none (Training, dummies): such a fighter has no
## allies. Shots, blasts and dashes pass an ally by (spec 14, D10).
var team: int = -1
## The colour of the damage numbers over this fighter.
var number_color: Color = Color.WHITE
## The Super and Hypercharge meter (made from the match settings when the fighter is ready).
var meter: SuperMeter = SuperMeter.new()
## The fighter's type (`FighterTypes`); "" (Basic) is the plain shot and the plain speed.
var type_id: String = FighterTypes.BASIC_ID
var _health_bar: HealthBar
var _super_bar: HealthBar
var _glow: MeshInstance3D
var _knock_out_left: float = 0.0
var _dash_left: float = 0.0
var _dash_direction: Vector2 = Vector2.ZERO
var _dash_speed: float = 0.0
var _dash_damage: int = 0
var _dash_touched: Array[Node] = []
var _walk_mask: int = 0

@onready var model: FighterModel = $Model
@onready var muzzle: Marker3D = $Muzzle
@onready var _collision: CollisionShape3D = $Collision


func _ready() -> void:
	add_to_group("fighters")
	meter = SuperMeter.new(GameState.match_settings)
	_glow = _make_glow()
	add_child(_glow)


## Gives the fighter a type (`FighterTypes`): its walking speed follows the type's speed factor.
## Call it before anything scales the speed (a bot's level).
func set_type(new_type_id: String) -> void:
	type_id = new_type_id
	speed_per_second = WALK_SPEED * float(FighterTypes.numbers(type_id)["speed"])


## How far this fighter's normal shot flies, in metres, from its type.
func attack_range() -> float:
	return FighterTypes.numbers(type_id)["attack"]["range"]


## Shows a fighter in a skin (the arena calls this with the player's choice).
func set_look(fighter_id: String, skin_id: String) -> void:
	model.setup(fighter_id, skin_id)


## Shows a health bar over the fighter in `color`.
func show_health_bar(color: Color) -> void:
	if _health_bar == null:
		_health_bar = HealthBar.new()
		_health_bar.name = "HealthBar"
		_health_bar.position = _bar_offset()
		add_child(_health_bar)
	_health_bar.fixed_color = color
	_health_bar.show_ratio(Combat.health_ratio(health, max_health))


func health_bar() -> HealthBar:
	return _health_bar


## Shows the Super meter in a bar over the fighter, under the health bar (or in its place when
## there is none, as in Training).
func show_super_bar() -> void:
	if _super_bar == null:
		_super_bar = HealthBar.new()
		_super_bar.name = "SuperBar"
		_super_bar.position = _super_bar_offset()
		add_child(_super_bar)
	_show_super()


func super_bar() -> HealthBar:
	return _super_bar


## What one of the fighter's shots takes off a target: `damage`, more while hypercharged.
func shot_damage() -> int:
	return roundi(damage * meter.damage_factor())


## The walking speed in m/s: `speed_per_second`, faster while hypercharged.
func move_speed() -> float:
	return speed_per_second * meter.speed_factor()


## Starts a dash (the Speedy Super): for `seconds` the fighter rushes along `direction` at `speed`
## metres a second, takes no input (and the arena lets it neither fire nor use a Super), is
## stopped only by walls and rocks, and hurts every other fighter and target it touches once for
## `damage`. Nothing happens when knocked out, already dashing or the direction is zero.
func start_dash(direction: Vector2, seconds: float, speed: float, damage: int) -> void:
	if knocked_out or is_dashing() or direction.is_zero_approx() or seconds <= 0.0:
		return
	_dash_direction = direction.normalized()
	_dash_left = seconds
	_dash_speed = speed
	_dash_damage = damage
	_dash_touched.clear()
	_walk_mask = collision_mask
	collision_mask = DASH_MASK
	input_direction = Vector2.ZERO


func is_dashing() -> bool:
	return _dash_left > 0.0


## True when `other` is on this fighter's team (never with team -1).
func is_ally_of(other: Object) -> bool:
	return team >= 0 and other is Fighter and (other as Fighter).team == team


func _physics_process(delta: float) -> void:
	meter.advance(delta)
	if knocked_out:
		return
	if is_dashing():
		_dash_step(delta)
		return
	velocity = Movement.velocity(input_direction, move_speed())
	move_and_slide()
	model.running = velocity.length() > running_speed
	if model.cutout_animator() != null:
		model.cutout_animator().walk_speed = velocity.length()
	if not input_direction.is_zero_approx():
		rotation.y = Movement.facing_yaw(input_direction)
		face(screen_direction(input_direction))


func _dash_step(delta: float) -> void:
	var step: float = minf(delta, _dash_left)
	var ground: Vector2 = _dash_direction * _dash_speed * step / delta
	velocity = Vector3(ground.x, 0.0, ground.y)
	move_and_slide()
	model.running = true
	_dash_hurt_touched()
	_dash_left -= step
	if _dash_left <= 0.0:
		_end_dash()


## Hurts, once each, the fighters and targets the dash touches now.
func _dash_hurt_touched() -> void:
	var here: Vector2 = Vector2(global_position.x, global_position.z)
	for group: String in ["fighters", "targets"]:
		for node: Node in get_tree().get_nodes_in_group(group):
			if node == self or node in _dash_touched or not node is Node3D or is_ally_of(node):
				continue
			var at: Vector3 = (node as Node3D).global_position
			if not Combat.dash_contact(here.distance_to(Vector2(at.x, at.z))):
				continue
			_dash_touched.append(node)
			if node.has_method("hit"):
				node.call("hit", _dash_damage)


func _end_dash() -> void:
	_dash_left = 0.0
	_dash_touched.clear()
	collision_mask = _walk_mask
	velocity = Vector3.ZERO


## Turns a picture fighter to the view of `direction` (input or aim on the screen: x is the
## screen's right, y its down): its back going up the screen, its front going down, its side going
## left or right (`CutoutAnimator`).
func face(direction: Vector2) -> void:
	model.face(direction)


## A direction on the ground (x, z) as the camera in use shows it on the screen (D50); as it is
## without a camera.
func screen_direction(world_direction: Vector2) -> Vector2:
	var camera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null:
		return world_direction
	return CameraViews.to_screen(world_direction, CameraViews.yaw_of(camera.global_transform))


func _process(delta: float) -> void:
	if _health_bar != null and model.get_cutout() != null:
		_health_bar.position = _bar_offset()
	_show_super()
	_pulse_glow()
	if _knock_out_left <= 0.0:
		return
	_knock_out_left = maxf(_knock_out_left - delta, 0.0)
	var progress: float = 1.0 - _knock_out_left / KNOCK_OUT_SECONDS
	if not model.knock_out_pose(progress):
		model.rotation.y += TAU * KNOCK_OUT_SPINS * delta / KNOCK_OUT_SECONDS
		model.scale = Vector3.ONE * (1.0 - progress)
	if _knock_out_left <= 0.0:
		visible = false


## Where the health bar sits (local to the fighter): `BAR_Y` over the feet, or over the top of a
## picture fighter's picture as the camera sees it (the picture turns to the camera, D21) — along
## the camera's up, so it stays over the picture in every view and anywhere on the screen.
func _bar_offset() -> Vector3:
	if model.get_cutout() == null:
		return Vector3(0.0, BAR_Y, 0.0)
	var camera: Transform3D = _camera_transform()
	return _local(model.picture_top(camera) + camera.basis.y.normalized() * PICTURE_BAR_GAP)


## Where the Super bar sits: just under the health bar's place, along the same up.
func _super_bar_offset() -> Vector3:
	if _health_bar == null:
		return _bar_offset()
	var up: Vector3 = Vector3.UP
	if model.get_cutout() != null:
		up = _camera_transform().basis.y.normalized()
	return _bar_offset() - _local(up) * SUPER_BAR_GAP


## The direction a damage number rises (local): up, or the camera's up over a picture fighter.
func _number_rise() -> Vector3:
	if model.get_cutout() == null:
		return Vector3.UP
	return _local(_camera_transform().basis.y.normalized())


func _camera_transform() -> Transform3D:
	var camera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	return camera.global_transform if camera != null else Transform3D.IDENTITY


## A world direction turned into the fighter's own frame (the fighter turns to its input).
func _local(direction: Vector3) -> Vector3:
	var turned: Basis = global_basis if is_inside_tree() else basis
	return turned.inverse() * direction


## Takes `amount` damage; ignored once knocked out or invulnerable. At 0 health the fighter is
## knocked out.
func hit(amount: int) -> void:
	if knocked_out or invulnerable:
		return
	health = maxf(health - amount, 0.0)
	last_action_seconds = _now()
	_show_health()
	_show_damage(amount)
	if health <= 0.0:
		knock_out()


## Takes the health and knock-out the host's snapshot says (a friend's device, spec 14, D3): a
## lower health flashes the fighter and shows a damage number, a higher one (healing) only moves
## the bar, and `out` knocks the fighter out once. Nothing is decided here.
func apply_remote(new_health: float, out: bool) -> void:
	if knocked_out:
		return
	var lost: float = health - new_health
	if lost != 0.0:
		health = maxf(new_health, 0.0)
		_show_health()
	if lost >= 1.0:
		_show_damage(roundi(lost))
	if out:
		knock_out()


## Marks the moment of a shot, so healing waits for a quiet time after it.
func note_action() -> void:
	last_action_seconds = _now()


## Heals for `delta` seconds once the fighter was quiet for `delay` (see `Combat.heal`).
func heal_step(
	now: float,
	delta: float,
	delay: float = MatchSettings.HEAL_DELAY,
	per_second: float = MatchSettings.HEAL_PER_SECOND
) -> void:
	if knocked_out or health >= max_health:
		return
	health = Combat.heal(health, max_health, now - last_action_seconds, delta, delay, per_second)
	_show_health()


func knock_out() -> void:
	if knocked_out:
		return
	knocked_out = true
	if is_dashing():
		_end_dash()
	health = 0.0
	_show_health()
	_collision.disabled = true
	velocity = Vector3.ZERO
	model.running = false
	if _health_bar != null:
		_health_bar.visible = false
	meter.reset()
	if _super_bar != null:
		_super_bar.visible = false
	if _glow != null:
		_glow.visible = false
	_knock_out_left = KNOCK_OUT_SECONDS
	knocked_out_now.emit()


func _show_damage(amount: int) -> void:
	model.flash()
	var rise: Vector3 = _number_rise()
	var number_at: Vector3 = _bar_offset() + rise * (NUMBER_Y - BAR_Y)
	DamageNumber.spawn(self, number_at, amount, number_color, rise)
	hurt.emit(amount)


func _show_health() -> void:
	if _health_bar != null:
		_health_bar.show_ratio(Combat.health_ratio(health, max_health))


## Keeps the Super bar at its place with the meter's colour; while hypercharged it shows the
## Hypercharge time left.
func _show_super() -> void:
	if _super_bar == null or knocked_out:
		return
	_super_bar.position = _super_bar_offset()
	_super_bar.fixed_color = SuperMeter.bar_color(meter)
	var ratio: float = meter.charge
	if meter.is_hyper():
		ratio = meter.hyper_left / maxf(GameState.match_settings.hypercharge_seconds, 0.001)
	_super_bar.show_ratio(clampf(ratio, 0.0, 1.0))


## The glow shows while hypercharged and pulses a little.
func _pulse_glow() -> void:
	if _glow == null:
		return
	_glow.visible = meter.is_hyper() and not knocked_out
	if _glow.visible:
		var wave: float = sin(Time.get_ticks_msec() / 1000.0 * GLOW_PULSE_PER_SECOND)
		_glow.scale = Vector3.ONE * (1.0 + GLOW_PULSE * wave)


static func _make_glow() -> MeshInstance3D:
	if _glow_material == null:
		_glow_material = StandardMaterial3D.new()
		_glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_glow_material.albedo_color = GLOW_COLOR
	var glow: MeshInstance3D = MeshInstance3D.new()
	glow.name = "HyperGlow"
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = GLOW_RADIUS
	sphere.height = GLOW_RADIUS * 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	glow.mesh = sphere
	glow.material_override = _glow_material
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.position = Vector3(0.0, 0.9, 0.0)
	glow.visible = false
	return glow


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
