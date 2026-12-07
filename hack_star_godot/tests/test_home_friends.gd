extends GutTest
## The home button **Play with friends** opens the Friends screen, and a game opened with a room
## code goes there instead of home (spec 14, D14).

const HOME: PackedScene = preload("res://scenes/home.tscn")
const BUTTON_PATH: String = "Margin/Column/TopBar/FriendsButton"

var _factory: Callable


func before_all() -> void:
	_factory = RoomClient.transport_factory


func before_each() -> void:
	GameState.reset()
	GameState.entrance_played = true


func after_each() -> void:
	RoomClient.leave()
	RoomClient.start_room = ""
	RoomClient.transport_factory = _factory
	GameState.start_code = ""


func test_the_friends_button_is_there_with_its_text_and_icon() -> void:
	var screen: Control = autofree(HOME.instantiate())
	add_child(screen)
	var button: Button = screen.get_node(BUTTON_PATH)
	assert_true(button.visible)
	assert_eq(button.tooltip_text, "Play with friends")
	assert_eq(button.text, "", "icon only, like the gear: the row is crowded on a phone")
	assert_not_null(button.icon)
	assert_gte(button.custom_minimum_size.x, 88.0)
	assert_gte(button.custom_minimum_size.y, 76.0)


func test_the_friends_button_opens_the_friends_screen_by_click_and_by_touch() -> void:
	for use_touch: bool in [false, true]:
		var opened: Dictionary = await UiInput.open(self, HOME)
		var button: Button = opened["screen"].get_node(BUTTON_PATH)
		assert_false(button.disabled)
		if use_touch:
			UiInput.touch(opened["viewport"], button)
		else:
			UiInput.click(opened["viewport"], button)
		var shown: Node = await UiInput.settle(self, opened)
		assert_eq(shown.scene_file_path, Screens.FRIENDS, "touch: %s" % use_touch)
		await UiInput.close(self, shown)


func test_a_game_opened_with_a_room_code_goes_to_the_friends_screen_not_the_hack_screen() -> void:
	RoomClient.transport_factory = func() -> RoomTransport: return RoomTransport.new()
	RoomClient.start_room = "ABCD"
	var opened: Dictionary = await UiInput.open(self, HOME)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.FRIENDS)
	assert_eq(RoomClient.start_room, "", "the Friends screen took the code")
	await UiInput.close(self, shown)


func test_a_hack_link_still_wins_over_no_room_code() -> void:
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": 404, "body": '{"detail": "Unknown code"}'}
	GameState.start_code = "NOPE"
	var opened: Dictionary = await UiInput.open(self, HOME)
	var shown: Node = await UiInput.settle(self, opened)
	HackServer.fake_responder = Callable()
	assert_eq(shown.scene_file_path, Screens.HACK)
	await UiInput.close(self, shown)
