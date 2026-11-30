extends GutTest
## The parts of a created fighter's look (spec 17 Step 1: S1, S2, S12, S17): five heads and bodies,
## three hands and legs, the look codes of the old looks unchanged.

const NONE: Array[String] = []
const PARTS: Dictionary = {"head": 4, "body": 4, "hands": 2, "legs": 2}


func _look(overrides: Dictionary = {}) -> Dictionary:
	var look: Dictionary = {
		"type": "thrower",
		"main": "e8322b",
		"second": "39d353",
		"head": 2,
		"body": 1,
		"hands": 0,
		"legs": 0,
	}
	look.merge(overrides, true)
	return look


func test_every_part_in_range_is_valid_and_outside_it_is_not() -> void:
	for key: String in PARTS:
		for value: int in range(PARTS[key] + 1):
			assert_true(CreatedFighters.valid_look(_look({key: value})), "%s %d" % [key, value])
		for bad: int in [PARTS[key] + 1, -1]:
			assert_false(CreatedFighters.valid_look(_look({key: bad})), "%s %d" % [key, bad])
	assert_eq(CreatedFighters.HEADS.size(), 5)
	assert_eq(CreatedFighters.BODIES.size(), 5)
	assert_eq(CreatedFighters.HANDS.size(), 3)
	assert_eq(CreatedFighters.LEGS.size(), 3)


func test_an_old_look_keeps_its_16_character_code() -> void:
	for head: int in 3:
		for body: int in 3:
			var look: Dictionary = _look({"head": head, "body": body})
			assert_true(CreatedFighters.valid_look(look))
			var code: String = CreatedFighters.look_code(look)
			assert_eq(code.length(), 16, code)
			assert_eq(code, "L3%d%de8322b39d353" % [head, body])
			assert_eq(CreatedFighters.parse_look_code(code), look)


func test_a_new_part_gives_an_18_character_code_that_reads_back() -> void:
	for key: String in PARTS:
		for value: int in range(PARTS[key] + 1):
			var look: Dictionary = _look({key: value})
			var code: String = CreatedFighters.look_code(look)
			assert_false(code.is_empty(), "%s %d" % [key, value])
			var parsed: Dictionary = CreatedFighters.parse_look_code(code)
			assert_eq(parsed, look, "%s %d: only that part changed" % [key, value])
			var old: bool = look["head"] <= 2 and look["body"] <= 2 and look["hands"] == 0
			old = old and look["legs"] == 0
			assert_eq(code.length(), 16 if old else 18, code)
	var all: Dictionary = _look({"head": 3, "body": 4, "hands": 1, "legs": 2})
	assert_eq(CreatedFighters.look_code(all), "L33412e8322b39d353")
	assert_eq(CreatedFighters.parse_look_code("L33412e8322b39d353"), all)


func test_a_code_the_server_would_refuse_is_empty() -> void:
	assert_eq(CreatedFighters.parse_look_code("L35000e8322b39d353"), {}, "head 5")
	assert_eq(CreatedFighters.parse_look_code("L30500e8322b39d353"), {}, "body 5")
	assert_eq(CreatedFighters.parse_look_code("L30030e8322b39d353"), {}, "hands 3")
	assert_eq(CreatedFighters.parse_look_code("L30003e8322b39d353"), {}, "legs 3")
	assert_eq(CreatedFighters.look_code(_look({"head": 5})), "")


func test_create_and_change_keep_hands_and_legs() -> void:
	var look: Dictionary = _look({"head": 3, "body": 4, "hands": 2, "legs": 1})
	var made: Dictionary = CreatedFighters.try_create([], "Zappy", look, 0, NONE)
	assert_true(made["ok"])
	assert_eq(made["created"][0]["look"], look)
	var other: Dictionary = _look({"head": 1, "body": 0, "hands": 1, "legs": 2})
	var changed: Dictionary = CreatedFighters.try_change(
		made["created"], "custom", "Zappy", other, 500, NONE
	)
	assert_true(changed["ok"])
	assert_eq(changed["created"][0]["look"], other)


func test_a_saved_entry_is_read_with_its_parts() -> void:
	var saved: Array = [
		{"id": "custom", "name": "Zappy", "look": _look({"hands": 1, "legs": 2}), "rev": 0},
		{"id": "custom-2", "name": "Bad", "look": _look({"head": 7}), "rev": 0},
	]
	var read: Array[Dictionary] = CreatedFighters.read(saved)
	assert_eq(read.size(), 1)
	assert_eq(read[0]["look"]["hands"], 1)
	assert_eq(read[0]["look"]["legs"], 2)


func test_an_old_saved_entry_without_hands_and_legs_keeps_its_look() -> void:
	var old_look: Dictionary = _look({"head": 1})
	old_look.erase("hands")
	old_look.erase("legs")
	var read: Array[Dictionary] = CreatedFighters.read(
		[{"id": "custom", "name": "Old", "look": old_look, "rev": 3}]
	)
	assert_eq(read.size(), 1)
	assert_eq(read[0]["look"], _look({"head": 1}))
	assert_eq(read[0]["rev"], 3)
	assert_eq(CreatedFighters.look_code(read[0]["look"]).length(), 16)
