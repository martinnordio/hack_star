extends GutTest
## The shots of every fighter type without a scene (spec 13, D7, D11).

var _settings: MatchSettings


func before_each() -> void:
	_settings = MatchSettings.new()


func _angle(shot: Dictionary) -> float:
	return (shot["direction"] as Vector2).angle()


func test_the_basic_type_gives_the_old_plain_shot() -> void:
	var shots: Array[Dictionary] = Attacks.normal("", Vector2.RIGHT, Combat.DAMAGE)
	assert_eq(shots.size(), 1)
	var shot: Dictionary = shots[0]
	assert_eq(shot["direction"], Vector2.RIGHT)
	assert_eq(shot["damage"], Combat.DAMAGE)
	assert_eq(shot["range"], Combat.SHOT_RANGE)
	assert_eq(shot["speed"], Combat.SHOT_SPEED)
	assert_eq(shot["size"], 1.0)
	assert_false(shot["through_walls"])
	assert_false(shot["pierce"])
	assert_eq(shot["blast"], 0.0)
	assert_eq(shot["charge"], 1.0)


func test_an_unknown_type_is_basic() -> void:
	assert_eq(Attacks.normal("nope", Vector2.UP, 100), Attacks.normal("", Vector2.UP, 100))
	assert_eq(Attacks.cooldown("nope", Combat.COOLDOWN), Combat.COOLDOWN)


func test_a_tank_fires_one_big_short_shot() -> void:
	var shots: Array[Dictionary] = Attacks.normal("tank", Vector2.RIGHT, 480)
	assert_eq(shots.size(), 1)
	assert_eq(shots[0]["range"], 5.5)
	assert_gt(shots[0]["size"], 1.0)
	assert_eq(shots[0]["damage"], 480)


func test_a_sharpshooter_shot_is_long_and_fast() -> void:
	var shot: Dictionary = Attacks.normal("sharpshooter", Vector2.RIGHT, 480)[0]
	assert_eq(shot["range"], FighterTypes.numbers("sharpshooter")["attack"]["range"])
	assert_eq(shot["speed"], 22.0)
	assert_gt(shot["range"], Combat.SHOT_RANGE)


func test_a_speedy_shot_is_one_plain_kind_shot() -> void:
	var shots: Array[Dictionary] = Attacks.normal("speedy", Vector2.RIGHT, 480)
	assert_eq(shots.size(), 1)
	assert_eq(shots[0]["range"], 8.0)
	assert_false(shots[0]["through_walls"])


func test_a_thrower_lobs_a_shot_over_walls_with_a_blast() -> void:
	var shots: Array[Dictionary] = Attacks.normal("thrower", Vector2.RIGHT, 480)
	assert_eq(shots.size(), 1)
	assert_true(shots[0]["through_walls"])
	assert_false(shots[0]["pierce"])
	assert_eq(shots[0]["blast"], 1.4)
	assert_eq(shots[0]["speed"], 11.0)
	assert_eq(shots[0]["damage"], 480)


func test_a_spreader_fires_a_fan_of_three_with_the_damage_split() -> void:
	var shots: Array[Dictionary] = Attacks.normal("spreader", Vector2.RIGHT, 1000)
	assert_eq(shots.size(), 3)
	assert_almost_eq(_angle(shots[0]), -0.2, 0.0001)
	assert_almost_eq(_angle(shots[1]), 0.0, 0.0001)
	assert_almost_eq(_angle(shots[2]), 0.2, 0.0001)
	for shot: Dictionary in shots:
		assert_eq(shot["damage"], 460)
		assert_eq(shot["range"], 7.5)
		assert_eq(shot["charge"], 0.46)


func test_a_fan_turns_with_the_aim() -> void:
	var shots: Array[Dictionary] = Attacks.normal("spreader", Vector2.UP, 480)
	assert_almost_eq(_angle(shots[1]), Vector2.UP.angle(), 0.0001)
	assert_almost_eq((shots[0]["direction"] as Vector2).length(), 1.0, 0.0001)


func test_the_cooldown_is_the_base_times_the_reload() -> void:
	assert_almost_eq(Attacks.cooldown("tank", 0.35), 0.35 * 1.05, 0.0001)
	assert_almost_eq(Attacks.cooldown("speedy", 0.35), 0.35 * 0.8, 0.0001)
	assert_almost_eq(
		Attacks.cooldown("thrower", 1.0), FighterTypes.numbers("thrower")["reload"], 0.0001
	)


func test_the_blast_super_is_the_fan_of_the_match_settings() -> void:
	for type_id: String in ["", "spreader"]:
		var shots: Array[Dictionary] = Attacks.super_shots(
			type_id, false, Vector2.RIGHT, 480, _settings
		)
		assert_eq(shots.size(), MatchSettings.SUPER_SHOTS)
		for shot: Dictionary in shots:
			assert_eq(shot["damage"], roundi(480 * MatchSettings.SUPER_DAMAGE))
			assert_almost_eq(
				shot["range"], Combat.SHOT_RANGE * MatchSettings.SUPER_RANGE_FACTOR, 0.001
			)
			assert_eq(shot["size"], MatchSettings.SUPER_SHOT_SIZE)
			assert_true(shot["through_walls"])
			assert_eq(shot["charge"], 0.0)
		assert_almost_eq(_angle(shots[2]), 0.0, 0.0001)
		assert_almost_eq(_angle(shots[4]), 2.0 * MatchSettings.SUPER_SPREAD, 0.0001)


func test_a_hypercharged_blast_has_more_shots() -> void:
	var shots: Array[Dictionary] = Attacks.super_shots(
		"spreader", true, Vector2.RIGHT, 480, _settings
	)
	assert_eq(shots.size(), MatchSettings.HYPER_SUPER_SHOTS)


func test_the_shockwave_is_a_ring_of_16_and_24_shots() -> void:
	var shots: Array[Dictionary] = Attacks.super_shots("tank", false, Vector2.RIGHT, 480, _settings)
	assert_eq(shots.size(), 16)
	assert_almost_eq(_angle(shots[0]), 0.0, 0.0001)
	assert_almost_eq(absf(_angle(shots[8])), PI, 0.0001)
	assert_eq(shots[0]["range"], 5.5)
	assert_eq(shots[0]["speed"], 14.0)
	assert_eq(shots[0]["damage"], roundi(480 * FighterTypes.SUPERS["shockwave"]["damage"]))
	assert_true(shots[0]["through_walls"])
	var hyper: Array[Dictionary] = Attacks.super_shots("tank", true, Vector2.RIGHT, 480, _settings)
	assert_eq(hyper.size(), 24)
	assert_eq(hyper[0]["range"], 7.0)
	var angles: Dictionary = {}
	for shot: Dictionary in hyper:
		angles[snappedf(_angle(shot), 0.001)] = true
	assert_eq(angles.size(), 24, "every direction is different")


func test_the_beam_is_one_piercing_shot() -> void:
	var shots: Array[Dictionary] = Attacks.super_shots(
		"sharpshooter", false, Vector2.LEFT, 480, _settings
	)
	assert_eq(shots.size(), 1)
	var beam: Dictionary = shots[0]
	assert_eq(beam["direction"], Vector2.LEFT)
	assert_true(beam["pierce"])
	assert_true(beam["through_walls"])
	assert_eq(beam["range"], 15.0)
	assert_eq(beam["speed"], 30.0)
	assert_eq(beam["size"], 0.6)
	assert_eq(beam["damage"], roundi(480 * FighterTypes.SUPERS["beam"]["damage"]))
	assert_eq(beam["charge"], 0.0)
	var hyper: Array[Dictionary] = Attacks.super_shots(
		"sharpshooter", true, Vector2.LEFT, 480, _settings
	)
	assert_eq(hyper[0]["size"], 0.9)


func test_the_bomb_is_one_big_lobbed_shot_with_a_blast_of_3_and_4() -> void:
	var bomb: Dictionary = Attacks.super_shots("thrower", false, Vector2.UP, 480, _settings)[0]
	assert_eq(bomb["blast"], 3.0)
	assert_eq(bomb["range"], 10.0)
	assert_eq(bomb["speed"], 12.0)
	assert_eq(bomb["damage"], roundi(480 * 2.2))
	assert_true(bomb["through_walls"])
	assert_false(bomb["pierce"])
	assert_eq(Attacks.super_shots("thrower", true, Vector2.UP, 480, _settings)[0]["blast"], 4.0)


func test_the_speedy_super_has_no_shots_but_a_dash() -> void:
	assert_eq(Attacks.super_shots("speedy", false, Vector2.RIGHT, 480, _settings).size(), 0)
	var dash: Dictionary = Attacks.dash("speedy", false, 480)
	assert_eq(dash["seconds"], 0.3)
	assert_eq(dash["speed"], 20.0)
	assert_eq(dash["damage"], roundi(480 * 2.2))
	assert_eq(Attacks.dash("speedy", true, 480)["seconds"], 0.45)


func test_only_the_speedy_type_dashes() -> void:
	for type_id: String in ["", "tank", "sharpshooter", "thrower", "spreader"]:
		assert_true(Attacks.dash(type_id, false, 480).is_empty(), type_id)


func test_every_type_has_a_super() -> void:
	for type_id: String in FighterTypes.IDS:
		var shots: Array[Dictionary] = Attacks.super_shots(
			type_id, false, Vector2.RIGHT, 480, _settings
		)
		assert_eq(shots.is_empty(), type_id == "speedy", type_id)
