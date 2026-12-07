extends GutTest

var _settings: MatchSettings
var _meter: SuperMeter


func before_each() -> void:
	_settings = MatchSettings.new()
	_meter = SuperMeter.new(_settings)


func _hits(count: int) -> void:
	for _i: int in count:
		_meter.register_hit()


func _fill_and_use() -> Dictionary:
	_hits(_settings.hits_to_super)
	return _meter.use()


func test_a_new_meter_is_empty() -> void:
	assert_eq(_meter.charge, 0.0)
	assert_eq(_meter.hyper_charge, 0.0)
	assert_false(_meter.is_full())
	assert_false(_meter.is_hyper())
	assert_false(_meter.hyper_ready())


func test_a_hit_with_a_share_fills_that_share_of_a_hit() -> void:
	_meter.register_hit(0.5)
	assert_almost_eq(_meter.charge, 0.1, 0.001)
	_meter.register_hit()
	assert_almost_eq(_meter.charge, 0.3, 0.001)
	_meter.gain = 3.0
	_meter.register_hit(0.5)
	assert_almost_eq(_meter.charge, 0.6, 0.001)


func test_five_hits_fill_it() -> void:
	_hits(4)
	assert_almost_eq(_meter.charge, 0.8, 0.0001)
	assert_false(_meter.is_full())
	_hits(1)
	assert_eq(_meter.charge, 1.0)
	assert_true(_meter.is_full())


func test_a_hit_never_goes_above_one() -> void:
	_hits(9)
	assert_eq(_meter.charge, 1.0)


func test_three_hits_fill_it_without_rounding_trouble() -> void:
	_settings.hits_to_super = 3
	_hits(3)
	assert_true(_meter.is_full())
	assert_eq(_meter.charge, 1.0)


func test_using_needs_a_full_meter() -> void:
	_hits(4)
	var result: Dictionary = _meter.use()
	assert_false(result["used"])
	assert_false(result["hyper"])
	assert_almost_eq(_meter.charge, 0.8, 0.0001)


func test_using_empties_the_meter() -> void:
	var result: Dictionary = _fill_and_use()
	assert_true(result["used"])
	assert_false(result["hyper"])
	assert_eq(_meter.charge, 0.0)


func test_gain_3_fills_it_in_two_hits() -> void:
	_meter.gain = 3.0
	_hits(1)
	assert_almost_eq(_meter.charge, 0.6, 0.0001)
	_hits(1)
	assert_true(_meter.is_full())


func test_two_supers_fill_the_hypercharge_and_the_third_is_one() -> void:
	_fill_and_use()
	assert_almost_eq(_meter.hyper_charge, 0.5, 0.0001)
	assert_false(_meter.hyper_ready())
	_fill_and_use()
	assert_eq(_meter.hyper_charge, 1.0)
	assert_true(_meter.hyper_ready())
	assert_false(_meter.is_hyper())
	var third: Dictionary = _fill_and_use()
	assert_true(third["hyper"])
	assert_eq(_meter.hyper_charge, 0.0)
	assert_eq(_meter.hyper_left, 5.0)
	assert_true(_meter.is_hyper())
	assert_false(_meter.hyper_ready())


func test_advance_ends_the_hypercharge_after_five_seconds() -> void:
	_fill_and_use()
	_fill_and_use()
	_fill_and_use()
	_meter.advance(4.9)
	assert_true(_meter.is_hyper())
	_meter.advance(0.2)
	assert_false(_meter.is_hyper())
	assert_eq(_meter.hyper_left, 0.0)


func test_speed_and_damage_are_boosted_only_while_hypercharged() -> void:
	assert_eq(_meter.speed_factor(), 1.0)
	assert_eq(_meter.damage_factor(), 1.0)
	_meter.always_hyper = true
	_fill_and_use()
	assert_eq(_meter.speed_factor(), 1.25)
	assert_eq(_meter.damage_factor(), 1.25)
	_meter.advance(6.0)
	assert_eq(_meter.speed_factor(), 1.0)
	assert_eq(_meter.damage_factor(), 1.0)


func test_always_hyper_makes_every_super_a_hypercharge() -> void:
	_meter.always_hyper = true
	assert_true(_meter.hyper_ready())
	assert_true(_fill_and_use()["hyper"])
	_meter.advance(6.0)
	assert_true(_fill_and_use()["hyper"])


func test_without_can_hyper_the_hypercharge_never_fills() -> void:
	_meter.can_hyper = false
	for _i: int in 4:
		assert_false(_fill_and_use()["hyper"])
	assert_eq(_meter.hyper_charge, 0.0)
	assert_false(_meter.hyper_ready())
	_meter.always_hyper = true
	assert_false(_meter.hyper_ready())


func test_changed_settings_are_used() -> void:
	_settings.hits_to_super = 2
	_settings.hypercharge_seconds = 1.0
	_settings.supers_per_hypercharge = 1
	_hits(1)
	assert_false(_meter.is_full())
	_hits(1)
	assert_true(_meter.is_full())
	_meter.use()
	assert_true(_meter.hyper_ready())
	_hits(2)
	assert_true(_meter.use()["hyper"])
	assert_eq(_meter.hyper_left, 1.0)
	_meter.advance(1.1)
	assert_false(_meter.is_hyper())


func test_a_different_boost_is_used() -> void:
	_settings.hypercharge_boost = 0.5
	_meter.always_hyper = true
	_fill_and_use()
	assert_eq(_meter.speed_factor(), 1.5)


func test_fan_of_5_is_centred_and_even() -> void:
	var angles: Array[float] = SuperMeter.fan_angles(5, 0.14)
	assert_eq(angles.size(), 5)
	assert_almost_eq(angles[0], -0.28, 0.0001)
	assert_almost_eq(angles[1], -0.14, 0.0001)
	assert_almost_eq(angles[2], 0.0, 0.0001)
	assert_almost_eq(angles[4], 0.28, 0.0001)


func test_fan_of_7_is_centred_and_a_single_shot_straight() -> void:
	var angles: Array[float] = SuperMeter.fan_angles(7, 0.14)
	assert_eq(angles.size(), 7)
	assert_almost_eq(angles[0], -0.42, 0.0001)
	assert_almost_eq(angles[3], 0.0, 0.0001)
	assert_almost_eq(angles[6], 0.42, 0.0001)
	assert_eq(SuperMeter.fan_angles(1, 0.14), [0.0] as Array[float])


func test_bar_color_in_the_four_states() -> void:
	assert_eq(SuperMeter.bar_color(_meter), SuperMeter.BLUE)
	_hits(5)
	assert_eq(SuperMeter.bar_color(_meter), SuperMeter.GOLD)
	_meter.use()
	_hits(5)
	_meter.use()
	assert_eq(SuperMeter.bar_color(_meter), SuperMeter.MAGENTA)
	_hits(5)
	_meter.use()
	assert_eq(SuperMeter.bar_color(_meter), SuperMeter.CYAN)


func test_reset_empties_everything() -> void:
	_fill_and_use()
	_fill_and_use()
	_fill_and_use()
	_hits(2)
	_meter.reset()
	assert_eq(_meter.charge, 0.0)
	assert_eq(_meter.hyper_charge, 0.0)
	assert_eq(_meter.hyper_left, 0.0)
	assert_false(_meter.is_hyper())
