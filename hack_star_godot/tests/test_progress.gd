extends GutTest


func test_starting_is_a_new_player_with_no_trophies() -> void:
	var progress: Dictionary = Progress.starting()
	assert_eq(progress["credits"], 500)
	assert_eq(progress["unlocked"], Fighters.start_unlocked())
	assert_eq(progress["selected_fighter"], "blaze")
	assert_eq(progress["owned_skins"], [] as Array[String])
	for fighter_id: String in Fighters.ids():
		assert_eq(progress["trophies"][fighter_id], 0, fighter_id)
		assert_eq(progress["power_levels"][fighter_id], 1, fighter_id)
		assert_eq(progress["selected_skins"][fighter_id], Fighters.DEFAULT_SKIN, fighter_id)
	assert_eq(progress["settings"], MatchSettings.new().chosen())


func test_starting_gives_each_call_its_own_data() -> void:
	var first: Dictionary = Progress.starting()
	first["unlocked"].append("luna")
	first["trophies"]["blaze"] = 9
	assert_false(Progress.starting()["unlocked"].has("luna"))
	assert_eq(Progress.starting()["trophies"]["blaze"], 0)


func test_sample_has_the_sample_trophies_and_power_levels() -> void:
	var progress: Dictionary = Progress.sample()
	assert_eq(progress["credits"], SampleProgress.CREDITS)
	assert_eq(progress["trophies"]["blaze"], 1240)
	assert_eq(progress["power_levels"]["blaze"], 7)
	assert_eq(progress["trophies"]["frosty"], 0)
	assert_eq(progress["unlocked"], Fighters.start_unlocked())
	for fighter_id: String in Fighters.ids():
		assert_true(progress["trophies"].has(fighter_id), fighter_id)
		assert_true(progress["power_levels"].has(fighter_id), fighter_id)


func _played() -> Dictionary:
	var progress: Dictionary = Progress.sample()
	progress["credits"] = 4321
	progress["unlocked"] = ["blaze", "rocko", "turbo", "luna"] as Array[String]
	progress["owned_skins"] = ["blaze:lava"] as Array[String]
	progress["selected_fighter"] = "luna"
	progress["selected_skins"]["blaze"] = "lava"
	progress["power_levels"]["luna"] = 9
	progress["settings"] = {"bot_level": "hard", "bot_count": 5}
	return progress


func test_reset_takes_everything_back_and_keeps_the_settings() -> void:
	var progress: Dictionary = _played()
	var reset: Dictionary = Progress.reset(progress)
	assert_eq(reset["credits"], 0)
	assert_eq(reset["unlocked"], Fighters.start_unlocked())
	assert_eq(reset["owned_skins"], [] as Array[String])
	assert_eq(reset["selected_fighter"], "blaze")
	for fighter_id: String in Fighters.ids():
		assert_eq(reset["trophies"][fighter_id], 0, fighter_id)
		assert_eq(reset["power_levels"][fighter_id], 1, fighter_id)
		assert_eq(reset["selected_skins"][fighter_id], Fighters.DEFAULT_SKIN, fighter_id)
	assert_eq(reset["settings"], {"bot_level": "hard", "bot_count": 5})
	assert_eq(progress["credits"], 4321, "the argument is not changed")


func test_reset_keeps_the_created_fighters_with_nothing_won() -> void:
	var progress: Dictionary = _played()
	progress["created"] = [{"id": "custom", "name": "Zed", "rev": 2}]
	progress["trophies"]["custom"] = 50
	progress["power_levels"]["custom"] = 6
	var reset: Dictionary = Progress.reset(progress)
	assert_eq(reset["created"], [{"id": "custom", "name": "Zed", "rev": 2}])
	assert_eq(reset["trophies"]["custom"], 0)
	assert_eq(reset["power_levels"]["custom"], 1)
	assert_eq(reset["selected_skins"]["custom"], Fighters.DEFAULT_SKIN)
	assert_false(Progress.reset(Progress.starting()).has("created"))


func test_merge_joins_the_unions_and_keeps_the_higher_numbers() -> void:
	var local: Dictionary = _played()
	var stored: Dictionary = Progress.sample()
	stored["unlocked"] = ["blaze", "rocko", "turbo", "frosty"] as Array[String]
	stored["owned_skins"] = ["rocko:crystal", "blaze:lava"] as Array[String]
	stored["trophies"]["rocko"] = 999
	stored["power_levels"]["luna"] = 3
	stored["power_levels"]["rocko"] = 8
	var merged: Dictionary = Progress.merge(local, stored, 500)
	assert_eq(merged["unlocked"], ["blaze", "rocko", "turbo", "luna", "frosty"] as Array[String])
	assert_eq(merged["owned_skins"], ["blaze:lava", "rocko:crystal"] as Array[String])
	assert_eq(merged["trophies"]["rocko"], 999)
	assert_eq(merged["trophies"]["blaze"], 1240)
	assert_eq(merged["power_levels"]["luna"], 9)
	assert_eq(merged["power_levels"]["rocko"], 8)


func test_merge_keeps_the_local_choices() -> void:
	var local: Dictionary = _played()
	var stored: Dictionary = Progress.sample()
	stored["selected_fighter"] = "rocko"
	stored["selected_skins"]["rocko"] = "crystal"
	stored["settings"] = {"bot_level": "easy", "bot_count": 1}
	var merged: Dictionary = Progress.merge(local, stored, 500)
	assert_eq(merged["selected_fighter"], "luna")
	assert_eq(merged["selected_skins"]["blaze"], "lava")
	assert_eq(merged["selected_skins"]["rocko"], Fighters.DEFAULT_SKIN)
	assert_eq(merged["settings"], {"bot_level": "hard", "bot_count": 5})


func test_merge_credits_follow_the_change_not_the_total() -> void:
	var local: Dictionary = {"credits": 700}
	var stored: Dictionary = {"credits": 300}
	# This tab earned 200 since it read 500; the other tab paid 200: 300 + 200.
	assert_eq(Progress.merge(local, stored, 500)["credits"], 500)
	# A payment in the store is not given back: this tab changed nothing.
	assert_eq(Progress.merge({"credits": 500}, stored, 500)["credits"], 300)
	# An earning here is added to the store's count.
	assert_eq(Progress.merge({"credits": 650}, {"credits": 500}, 500)["credits"], 650)


func test_merge_credits_never_go_below_zero() -> void:
	assert_eq(Progress.merge({"credits": 0}, {"credits": 100}, 500)["credits"], 0)
	assert_eq(Progress.merge({"credits": 0}, {"credits": 0}, 400)["credits"], 0)


func test_merge_without_stored_credits_keeps_the_local_ones() -> void:
	assert_eq(Progress.merge({"credits": 321}, {}, 500)["credits"], 321)


func test_merge_changes_neither_argument() -> void:
	var local: Dictionary = _played()
	var stored: Dictionary = Progress.sample()
	stored["unlocked"] = ["frosty"] as Array[String]
	var before_local: Dictionary = local.duplicate(true)
	var before_stored: Dictionary = stored.duplicate(true)
	Progress.merge(local, stored, 500)
	assert_eq(local, before_local)
	assert_eq(stored, before_stored)
