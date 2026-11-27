extends GutTest

const FIGHTER_SCENE: PackedScene = preload("res://scenes/fighter.tscn")

var _saved: MatchSettings
var _fighter: Fighter


func before_each() -> void:
	_saved = GameState.match_settings
	GameState.match_settings = MatchSettings.new()
	_fighter = _add_fighter()


func after_each() -> void:
	GameState.match_settings = _saved


func _add_fighter() -> Fighter:
	var fighter: Fighter = FIGHTER_SCENE.instantiate()
	add_child_autofree(fighter)
	return fighter


## Fills the meter and spends it as a Hypercharge Super.
func _hypercharge(fighter: Fighter) -> void:
	fighter.meter.always_hyper = true
	fighter.meter.charge = 1.0
	fighter.meter.use()


func _fill_width(bar: HealthBar) -> float:
	return ((bar.get_node("Fill") as MeshInstance3D).mesh as QuadMesh).size.x


func _fill_color(bar: HealthBar) -> Color:
	var fill: MeshInstance3D = bar.get_node("Fill")
	return (fill.material_override as StandardMaterial3D).albedo_color


func test_a_new_fighter_has_an_empty_meter_and_normal_numbers() -> void:
	assert_eq(_fighter.meter.charge, 0.0, "empty")
	assert_false(_fighter.meter.is_hyper())
	assert_eq(_fighter.shot_damage(), _fighter.damage)
	assert_eq(_fighter.move_speed(), 5.0)


func test_the_damage_is_25_percent_more_while_hypercharged() -> void:
	_hypercharge(_fighter)
	assert_eq(_fighter.shot_damage(), roundi(_fighter.damage * 1.25))


func test_the_speed_is_5_and_6_25_when_hypercharged() -> void:
	_fighter.input_direction = Vector2.RIGHT
	await wait_physics_frames(2)
	assert_almost_eq(_fighter.velocity.length(), 5.0, 0.01, "normal")
	_hypercharge(_fighter)
	await wait_physics_frames(2)
	assert_almost_eq(_fighter.velocity.length(), 6.25, 0.01, "hypercharged")


func test_the_hypercharge_ends_after_its_seconds() -> void:
	GameState.match_settings.hypercharge_seconds = 0.2
	var fighter: Fighter = _add_fighter()
	_hypercharge(fighter)
	assert_true(fighter.meter.is_hyper())
	await wait_seconds(0.5)
	assert_false(fighter.meter.is_hyper(), "over")
	assert_eq(fighter.shot_damage(), fighter.damage)


func test_the_glow_shows_only_while_hypercharged() -> void:
	var glow: MeshInstance3D = _fighter.get_node("HyperGlow")
	await wait_physics_frames(2)
	assert_false(glow.visible, "not at first")
	_hypercharge(_fighter)
	await wait_process_frames(2)
	assert_true(glow.visible, "while hypercharged")
	_fighter.meter.hyper_left = 0.0
	await wait_process_frames(2)
	assert_false(glow.visible, "after")


func test_a_picture_fighter_glows_too() -> void:
	_fighter.set_look("flarekid", Fighters.DEFAULT_SKIN)
	assert_not_null(_fighter.model.get_cutout(), "a picture fighter")
	var glow: MeshInstance3D = _fighter.get_node("HyperGlow")
	_hypercharge(_fighter)
	await wait_process_frames(2)
	assert_true(glow.visible)


func test_the_bar_follows_the_charge_and_the_state_colour() -> void:
	_fighter.show_health_bar(Combat.COLOR_GREEN)
	_fighter.show_super_bar()
	var bar: HealthBar = _fighter.super_bar()
	assert_eq(bar.name, "SuperBar")
	assert_lt(bar.position.y, _fighter.health_bar().position.y, "under the health bar")
	var full: float = HealthBar.WIDTH
	_fighter.meter.register_hit()
	await wait_process_frames(2)
	assert_almost_eq(_fill_width(bar), full * 0.2, 0.001, "one hit of five")
	assert_eq(_fill_color(bar), SuperMeter.BLUE)
	_fighter.meter.charge = 1.0
	await wait_process_frames(2)
	assert_eq(_fill_color(bar), SuperMeter.GOLD, "ready")
	_fighter.meter.use()
	_fighter.meter.charge = 1.0
	_fighter.meter.hyper_charge = 1.0
	await wait_process_frames(2)
	assert_eq(_fill_color(bar), SuperMeter.MAGENTA, "the next Super is a Hypercharge")
	_fighter.meter.use()
	await wait_process_frames(2)
	assert_eq(_fill_color(bar), SuperMeter.CYAN, "hypercharged")


func test_the_bar_shows_in_training_without_a_health_bar() -> void:
	_fighter.show_super_bar()
	var bar: HealthBar = _fighter.super_bar()
	assert_null(_fighter.health_bar())
	assert_eq(bar.position, Vector3(0.0, Fighter.BAR_Y, 0.0), "in the health bar's place")
	_fighter.meter.charge = 0.6
	await wait_process_frames(2)
	assert_almost_eq(_fill_width(bar), HealthBar.WIDTH * 0.6, 0.001)


func test_the_bar_follows_a_picture_fighters_offset() -> void:
	_fighter.set_look("flarekid", Fighters.DEFAULT_SKIN)
	_fighter.show_health_bar(Combat.COLOR_GREEN)
	_fighter.show_super_bar()
	await wait_process_frames(2)
	var health: Vector3 = _fighter.health_bar().position
	assert_ne(_fighter.super_bar().position, health, "just under the health bar")
	assert_almost_eq(
		_fighter.super_bar().position.distance_to(health), Fighter.SUPER_BAR_GAP, 0.001
	)


func test_a_knocked_out_fighter_loses_hypercharge_glow_and_bar() -> void:
	_fighter.show_super_bar()
	_hypercharge(_fighter)
	await wait_process_frames(2)
	_fighter.knock_out()
	await wait_process_frames(2)
	assert_false(_fighter.meter.is_hyper(), "no Hypercharge")
	assert_eq(_fighter.meter.charge, 0.0)
	assert_eq(_fighter.meter.hyper_charge, 0.0)
	assert_false(_fighter.get_node("HyperGlow").visible, "no glow")
	assert_false(_fighter.super_bar().visible, "no bar")
	assert_eq(_fighter.shot_damage(), _fighter.damage)
