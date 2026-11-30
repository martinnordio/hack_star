extends GutTest
## A created fighter's skin in a room (spec 17 Step 5, D10; S17): the member on the wire carries the
## look code of the worn skin's full look, a friend reads it back with the same parts and colours
## and the fighter's name, and a friend on the previous version sees Blaze instead of an error.

const MODEL_SCENE: PackedScene = preload("res://scenes/fighter_model.tscn")


func before_each() -> void:
	GameState.reset()
	Fighters.use_created([] as Array[Dictionary])


func after_all() -> void:
	GameState.reset()
	Fighters.use_created([] as Array[Dictionary])


func _skin_look(overrides: Dictionary = {}) -> Dictionary:
	var look: Dictionary = {
		"main": "39d353", "second": "ff5fa8", "head": 3, "body": 4, "hands": 1, "legs": 2
	}
	look.merge(overrides, true)
	return look


func _use_fighter(skins: Array) -> Dictionary:
	var look: Dictionary = CreatedFighters.default_look("tank")
	var created: Array[Dictionary] = [
		{"id": "custom", "name": "Zap", "look": look, "skins": skins, "rev": 0}
	]
	Fighters.use_created(created)
	return look


func _with_skins() -> Dictionary:
	var created: Array[Dictionary] = [
		{
			"id": "custom",
			"name": "Zap",
			"look": CreatedFighters.default_look("tank"),
			"skins": [],
			"rev": 0
		}
	]
	for main: String in ["3a5bff", "39d353"]:
		created = CreatedSkins.try_add(created, "custom", _skin_look({"main": main}))["created"]
	Fighters.use_created(created)
	return created[0]


func test_the_member_carries_the_look_code_of_the_worn_skin() -> void:
	var entry: Dictionary = _with_skins()
	var member: Dictionary = RoomProtocol.member_for("custom", "s2", 9, true)
	var full: Dictionary = CreatedSkins.look_of(entry, "s2")
	assert_eq(full["type"], "tank")
	assert_eq(member["fighter"], "custom")
	assert_eq(member["skin"], CreatedFighters.look_code(full))
	assert_eq(String(member["skin"]).length(), 18, "new parts need the 18-character code")
	assert_eq(member["name"], "Zap")
	assert_eq(member["power"], 9)
	assert_true(member["hyper"])
	var other: Dictionary = RoomProtocol.member_for("custom", "s1", 9, true)
	assert_ne(other["skin"], member["skin"], "each skin has its own code")


func test_a_friend_reads_the_skin_back_with_the_same_parts_colours_and_name() -> void:
	var entry: Dictionary = _with_skins()
	var member: Dictionary = RoomProtocol.member_for("custom", "s2", 5, false)
	var wire: Dictionary = JSON.parse_string(JSON.stringify(RoomProtocol.create(member)))
	var back: Dictionary = RoomProtocol.member_from_wire(wire["member"])
	assert_eq(back["fighter"], "custom")
	assert_eq(back["name"], "Zap")
	assert_eq(back["skin"], member["skin"])
	assert_eq(RoomProtocol.type_of(back), "tank")
	var friend: FighterModel = MODEL_SCENE.instantiate()
	add_child_autofree(friend)
	Fighters.use_created([] as Array[Dictionary])
	friend.setup("custom", back["skin"])
	var look: Dictionary = CreatedFighters.parse_look_code(back["skin"])
	var expected: Dictionary = CreatedSkins.look_of(entry, "s2")
	for key: String in ["main", "second", "head", "body", "hands", "legs", "type"]:
		assert_eq(look[key], expected[key], key)
	assert_eq(friend.main_color, Color("39d353"))


func test_default_and_an_unknown_skin_send_the_fighters_own_look() -> void:
	var look: Dictionary = _use_fighter([])
	var own: String = CreatedFighters.look_code(look)
	assert_eq(RoomProtocol.member_for("custom", Fighters.DEFAULT_SKIN, 5, false)["skin"], own)
	assert_eq(RoomProtocol.member_for("custom", "s3", 5, false)["skin"], own)
	assert_eq(RoomProtocol.member_for("custom", "nonsense", 5, false)["skin"], own)
	assert_eq(RoomProtocol.member_for("custom", "s3", 5, false)["name"], "Zap")


func test_a_fighter_without_a_row_is_still_blaze() -> void:
	var member: Dictionary = RoomProtocol.member_for("custom", "s1", 5, false)
	assert_eq(member["fighter"], RoomProtocol.STAND_IN)
	assert_eq(member["skin"], Fighters.DEFAULT_SKIN)
	assert_false(member.has("name"))


func test_a_code_with_new_parts_is_valid_on_the_wire_and_checked_by_the_model() -> void:
	_with_skins()
	var code: String = RoomProtocol.member_for("custom", "s1", 5, false)["skin"]
	var parsed: Dictionary = CreatedFighters.parse_look_code(code)
	assert_false(parsed.is_empty(), "the wire accepts it")
	assert_true(CreatedFighters.valid_look(parsed), "the model draws it")
	var seat: Dictionary = {"fighter": "custom", "skin": code, "power": 5, "hyper": false}
	seat["name"] = "Zap"
	assert_eq(RoomProtocol.member_from_wire(seat)["fighter"], "custom")
