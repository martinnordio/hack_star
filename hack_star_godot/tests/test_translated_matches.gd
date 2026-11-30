extends GutTest
## The match, the result screen, the Friends screen and the lobby in the five languages (spec 15
## Step 23, D4, S18, S19, S22): no English text is left in another language, the HUD texts and the
## toasts follow the language, a language switch rewrites the open screen at once, the rules'
## texts (places, room errors, the lineup) read `Strings`, and the long German texts fit the five
## sizes. Headless, so the layout is checked with rectangles, not a screenshot.

const RESULT: PackedScene = preload("res://scenes/result_screen.tscn")
const FRIENDS: PackedScene = preload("res://scenes/friends.tscn")
const LOBBY: PackedScene = preload("res://scenes/lobby.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const RoomClientScript = preload("res://scenes/autoload/room_client.gd")
const OTHER_LANGUAGES: Array[String] = ["de", "gsw", "es", "it"]
const RESULT_COLUMN: String = "Margin/Column/"
const FRIENDS_CONTENT: String = "Margin/Column/Scroll/Content/"
const LOBBY_MEMBERS: String = "Margin/Column/Scroll/Content/Members"
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _server: FakeRoomServer
var _others: Array[RoomClientScript] = []
var _factory: Callable


func before_all() -> void:
	_factory = RoomClient.transport_factory


func before_each() -> void:
	GameState.reset()
	_server = FakeRoomServer.new()
	_server.rng.seed = 7
	_others = []
	RoomClient.leave()
	RoomClient.start_room = ""
	RoomClient.transport_factory = func() -> RoomTransport: return _server.connect_client()


func after_each() -> void:
	for other: RoomClientScript in _others:
		other.leave()
		other.free()
	RoomClient.leave()
	RoomClient.start_room = ""
	RoomClient.transport_factory = _factory
	GameState.reset()


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _content_size(window_size: Vector2i) -> Vector2:
	return Vector2(window_size) / UiScale.total(Vector2(window_size), _base_size())


func _open(scene: PackedScene) -> Control:
	var screen: Control = scene.instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


func _open_sized(scene: PackedScene, size: Vector2i) -> Control:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var screen: Control = scene.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(3)
	return screen


func _assert_translated(screen: Node, language_id: String, where: String) -> void:
	var offenders: Array[String] = TextAudit.untranslated(screen, language_id)
	assert_eq(offenders, [], "%s in %s still has English text" % [where, language_id])


func _settle() -> void:
	for _round: int in 6:
		_server.poll()
		for other: RoomClientScript in _others:
			other.poll(0.0)
		await wait_process_frames(1)


func _member(fighter_id: String, power: int) -> Dictionary:
	return RoomProtocol.member_for(fighter_id, Fighters.DEFAULT_SKIN, power, false)


func _other(fighter_id: String, power: int, code: String = "") -> RoomClientScript:
	var other: RoomClientScript = RoomClientScript.new()
	other.transport_factory = func() -> RoomTransport: return _server.connect_client()
	if code.is_empty():
		other.create_room(_member(fighter_id, power))
	else:
		other.join_room(code, _member(fighter_id, power))
	_others.append(other)
	return other


# This device hosts a room with a friend in it.
func _host_with_friend() -> void:
	RoomClient.create_room(_member("blaze", 5))
	await _settle()
	_other("rocko", 7, RoomClient.state.code)
	await _settle()


# This device joins the room of another person.
func _join_as_friend() -> void:
	var host: RoomClientScript = _other("rocko", 7)
	await _settle()
	RoomClient.join_room(host.state.code, _member("blaze", 5))
	await _settle()


func _set_result(outcome: Match.Result, place: int, with_reward: bool) -> void:
	GameState.last_result = {
		"outcome": outcome,
		"place": place,
		"team_size": 1,
		"fighter": "blaze",
		"skin": "default",
		"credits": 100,
	}
	if with_reward:
		var before: int = Prestige.TROPHIES_PER_LEVEL - 10
		GameState.last_result["reward"] = Trophies.reward(before, outcome, GameState.match_settings)


func _rows() -> Array[String]:
	var rows: Array[String] = []
	var screen: Node = get_tree().root.find_child("LobbyScreen", true, false)
	for row: Node in screen.get_node(LOBBY_MEMBERS).get_children():
		(
			rows
			. append(
				(
					"%s|%s|%s"
					% [
						row.get_node("Line/Names/Who").text,
						row.get_node("Line/Names/Fighter").text,
						row.get_node("Line/Power").text,
					]
				)
			)
		)
	return rows


func test_no_english_text_is_left_on_the_result_screen_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		for outcome: Match.Result in [
			Match.Result.VICTORY, Match.Result.DEFEAT, Match.Result.TIME_UP
		]:
			_set_result(outcome, 3, true)
			GameState.last_result["team_size"] = 2 if outcome == Match.Result.DEFEAT else 1
			var screen: Control = await _open(RESULT)
			screen.finish_count()
			await wait_process_frames(2)
			assert_gt(
				TextAudit.collect(screen).size(), 5, "%s: the screen is audited" % language_id
			)
			_assert_translated(screen, language_id, "result %d" % outcome)
			screen.queue_free()
			await wait_process_frames(1)


func test_the_result_screen_says_its_texts_in_german_and_follows_a_switch() -> void:
	Profile.set_language("de")
	_set_result(Match.Result.DEFEAT, 3, true)
	var screen: Control = await _open(RESULT)
	screen.finish_count()
	assert_eq(screen.get_node(RESULT_COLUMN + "Heading").text, "Niederlage")
	assert_eq(screen.get_node(RESULT_COLUMN + "Line").text, "Du bist 3. geworden")
	assert_eq(screen.get_node(RESULT_COLUMN + "CreditsChip").text, "+100 C")
	var change: Label = screen.get_node(RESULT_COLUMN + "TrophyPanel/Trophies/ChangeLabel")
	assert_true(change.text.ends_with(" Trophäen"), change.text)
	Profile.set_language("it")
	assert_eq(screen.get_node(RESULT_COLUMN + "Heading").text, "Sconfitta")
	assert_eq(screen.get_node(RESULT_COLUMN + "Line").text, "Hai chiuso al 3° posto")
	assert_true(change.text.ends_with(" trofei"), change.text)
	assert_eq(screen.get_node(RESULT_COLUMN + "Body/Controls/PlayAgainButton").text, "Gioca ancora")
	assert_eq(screen.get_node(RESULT_COLUMN + "Body/Controls/HomeButton").text, "Home")
	Profile.set_language("en")
	assert_eq(screen.get_node(RESULT_COLUMN + "Heading").text, "Defeat")
	assert_eq(screen.get_node(RESULT_COLUMN + "Line").text, "You finished 3rd")
	assert_true(change.text.ends_with(" trophies"), change.text)


func test_a_new_prestige_and_a_victory_follow_the_language() -> void:
	Profile.set_language("es")
	_set_result(Match.Result.VICTORY, 1, true)
	var screen: Control = await _open(RESULT)
	screen.finish_count()
	await wait_process_frames(2)
	var celebration: Control = screen.get_node(RESULT_COLUMN + "TrophyPanel/Trophies/Celebration")
	assert_true(celebration.visible, "the Prestige is celebrated")
	var label: Label = celebration.get_node("PrestigeLabel")
	assert_eq(label.text, "¡PRESTIGE 1!")
	assert_eq(screen.get_node(RESULT_COLUMN + "Heading").text, "¡Victoria!")
	Profile.set_language("gsw")
	assert_eq(label.text, "PRESTIGE 1!")
	assert_eq(screen.get_node(RESULT_COLUMN + "Heading").text, "Gwunne!")
	assert_eq(screen.get_node(RESULT_COLUMN + "Line").text, "Du bisch als Letschte übrig!")


func test_no_english_text_is_left_on_the_friends_screen_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var screen: Control = await _open(FRIENDS)
		screen.join("ab")
		assert_gt(TextAudit.collect(screen).size(), 5, "%s: the screen is audited" % language_id)
		_assert_translated(screen, language_id, "friends with a message")
		screen.scanner.failed.emit(QrScanner.DENIED)
		_assert_translated(screen, language_id, "friends with a camera message")
		screen.queue_free()
		await wait_process_frames(1)


func test_the_friends_screen_and_its_messages_follow_the_language() -> void:
	var screen: Control = await _open(FRIENDS)
	var message: Label = screen.get_node(FRIENDS_CONTENT + "Message")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Friends")
	assert_eq(screen.get_node(FRIENDS_CONTENT + "CreateButton").text, "Create a room")
	screen.join("ab")
	assert_eq(message.text, "A room code has 4 letters")
	Profile.set_language("de")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Freunde")
	assert_eq(screen.get_node(FRIENDS_CONTENT + "CreateButton").text, "Raum erstellen")
	assert_eq(screen.get_node(FRIENDS_CONTENT + "CodeRow/CodeEdit").placeholder_text, "Raum-Code")
	assert_eq(message.text, "Ein Raum-Code hat 4 Buchstaben")
	screen.scanner.failed.emit(QrScanner.NEEDS_HTTPS)
	assert_eq(message.text, "Die Kamera braucht https:// — tippe den Code ein")
	Profile.set_language("gsw")
	assert_eq(message.text, "D Kamera brucht https:// — tipp dä Code ii")
	screen.join("ZZZZ")
	await _settle()
	assert_eq(message.text, Strings.in_language("gsw", "room.error.noRoom"))
	Profile.set_language("it")
	assert_eq(message.text, "Non esiste una stanza con questo codice")
	Profile.set_language("en")
	assert_eq(message.text, "No room with that code")


func test_no_english_text_is_left_in_the_lobby_in_the_other_languages() -> void:
	await _host_with_friend()
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var screen: Control = await _open(LOBBY)
		assert_gt(TextAudit.collect(screen).size(), 8, "%s: the screen is audited" % language_id)
		_assert_translated(screen, language_id, "host lobby")
		screen.queue_free()
		await wait_process_frames(1)
	RoomClient.leave()
	await _settle()
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var gone: Control = await _open(LOBBY)
		_assert_translated(gone, language_id, "lobby of a room that is gone")
		gone.queue_free()
		await wait_process_frames(1)


func test_a_host_in_english_and_a_friend_in_swiss_german_see_the_same_fighters() -> void:
	await _host_with_friend()
	var host_screen: Control = await _open(LOBBY)
	var host_rows: Array[String] = _rows()
	assert_eq(host_rows, ["You|Blaze|5", "Friend 1|Rocko|7"] as Array[String])
	assert_eq(
		host_screen.get_node("Margin/Column/Scroll/Content/CountLabel").text,
		"4 fighters: you, 1 friend and 2 bots"
	)
	host_screen.queue_free()
	await wait_process_frames(1)
	RoomClient.leave()
	for other: RoomClientScript in _others:
		other.leave()
	await _settle()
	Profile.set_language("gsw")
	await _join_as_friend()
	var friend_screen: Control = await _open(LOBBY)
	assert_eq(_rows(), ["Gaschtgeber|Rocko|7", "Du|Blaze|5"] as Array[String])
	assert_eq(
		friend_screen.get_node("Margin/Column/Footer/StatusLabel").text,
		"Warte, bis dä Gaschtgeber startet…"
	)
	Profile.set_language("en")
	assert_eq(_rows(), ["Host|Rocko|7", "You|Blaze|5"] as Array[String])
	assert_eq(
		friend_screen.get_node("Margin/Column/Footer/StatusLabel").text,
		"Waiting for the host to start…"
	)


func test_a_language_switch_rewrites_the_lobby() -> void:
	await _host_with_friend()
	var screen: Control = await _open(LOBBY)
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Room")
	assert_eq(screen.get_node("Margin/Column/Footer/StartButton").text, "Start")
	Profile.set_language("de")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Raum")
	assert_eq(_rows(), ["Du|Blaze|5", "Freund 1|Rocko|7"] as Array[String])
	assert_eq(
		screen.get_node("Margin/Column/Scroll/Content/CountLabel").text,
		"4 Kämpfer: du, 1 Freund und 2 Bots"
	)
	Profile.set_language("es")
	assert_eq(screen.get_node("Margin/Column/Footer/StartButton").text, "Empezar")
	assert_eq(_rows(), ["Tú|Blaze|5", "Amigo 1|Rocko|7"] as Array[String])


func test_a_lobby_that_lost_its_room_says_why_in_the_language() -> void:
	Profile.set_language("gsw")
	await _join_as_friend()
	var screen: Control = await _open(LOBBY)
	_others[0].leave()
	await _settle()
	var status: Label = screen.get_node("Margin/Column/Footer/StatusLabel")
	assert_eq(status.text, Strings.in_language("gsw", "room.error.closed"))
	assert_eq(screen.get_node("Margin/Column/Footer/HomeButton").text, "Start")
	Profile.set_language("it")
	assert_eq(status.text, "L'organizzatore è uscito, la stanza è chiusa")
	assert_eq(screen.get_node("Margin/Column/Footer/HomeButton").text, "Home")


func test_the_places_the_room_errors_and_the_lineup_follow_the_language() -> void:
	var places: Dictionary = {
		"en": ["1st", "2nd", "3rd", "4th", "11th", "21st"],
		"de": ["1.", "2.", "3.", "4.", "11.", "21."],
		"gsw": ["1.", "2.", "3.", "4.", "11.", "21."],
		"es": ["1.er", "2.º", "3.er", "4.º", "11.º", "21.er"],
		"it": ["1°", "2°", "3°", "4°", "11°", "21°"],
	}
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		var shown: Array[String] = []
		for n: int in [1, 2, 3, 4, 11, 21]:
			shown.append(Match.ordinal(n))
		assert_eq(shown, places[language_id], language_id)
		for reason: String in RoomProtocol.REASONS:
			var text: String = RoomProtocol.error_text(reason)
			assert_false(
				text.begins_with("room.error."), "%s %s has a text" % [language_id, reason]
			)
			assert_ne(text, RoomProtocol.error_text("nonsense"), "%s %s" % [language_id, reason])
	Profile.set_language("de")
	assert_eq(RoomProtocol.error_text("full"), "Der Raum ist voll")
	assert_eq(RoomMatch.lineup_text(1, 1), "2 Kämpfer: du und 1 Bot")
	assert_eq(RoomMatch.lineup_text(2, 3), "4 Kämpfer: du, 2 Freunde und 1 Bot")
	Profile.set_language("it")
	assert_eq(RoomMatch.lineup_text(1, 2), "3 combattenti: tu, 1 amico e 1 bot")
	Profile.set_language("en")
	assert_eq(RoomMatch.lineup_text(1, 2), "3 fighters: you, 1 friend and 1 bot")


func test_the_names_of_the_views_lights_and_colours_follow_the_language() -> void:
	var english: Array[String] = []
	for view_id: String in CameraViews.ids():
		english.append(CameraViews.view_name(view_id))
	assert_eq(english.size(), 8)
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var names: Array[String] = []
		for view_id: String in CameraViews.ids():
			names.append(CameraViews.view_name(view_id))
		for preset_id: String in LightPresets.ids():
			names.append(LightPresets.preset_name(preset_id))
		for variation_id: String in ColourVariations.ids():
			names.append(ColourVariations.variation_name(variation_id))
		for text: String in names:
			assert_false(text.begins_with("toasts."), "%s: %s has a text" % [language_id, text])
			assert_ne(text, "", language_id)
		assert_ne(names.slice(0, 8), english, "%s: the views are translated" % language_id)
		assert_ne(LightPresets.boost_text(true), LightPresets.boost_text(false), language_id)
	Profile.set_language("de")
	assert_eq(CameraViews.view_name(CameraViews.BEHIND), "Von hinten")
	assert_eq(LightPresets.preset_name(LightPresets.NEON_NIGHT), "Neonnacht")
	assert_eq(ColourVariations.title(ColourVariations.LAGOON), "Farben 3: Lagune")
	Profile.set_language("es")
	assert_eq(LightPresets.boost_text(true), "Saturación extra activada")
	assert_eq(CameraViews.view_name("unknown"), "Clásica", "an unknown view is Classic")


func test_the_match_hud_speaks_the_language() -> void:
	Profile.set_language("de")
	GameState.match_settings.bot_count = 2
	GameState.match_settings.countdown_seconds = 3
	GameState.match_settings.match_seconds = 5.0
	var arena: MatchArena = MATCH_SCENE.instantiate()
	arena.read_player_input = false
	add_child_autofree(arena)
	await wait_physics_frames(2)
	var hud: String = "Hud/MatchHud/"
	assert_eq(arena.get_node(hud + "CountdownLabel").text, "3")
	assert_eq(arena.get_node(hud + "SettingsLabel").text, "Leicht · 2 Bots")
	assert_gt(TextAudit.collect(arena).size(), 3)
	_assert_translated(arena, "de", "match countdown")
	arena.match_state.advance(3.1)
	await wait_physics_frames(2)
	assert_eq(arena.get_node(hud + "CountdownLabel").text, "KAMPF!")
	arena.match_state.advance(5.0)
	await wait_physics_frames(2)
	assert_eq(arena.get_node(hud + "OvertimeBanner").text, "VERLÄNGERUNG!")
	assert_true(arena.get_node(hud + "OvertimeBanner").visible)
	Profile.set_language("it")
	await wait_physics_frames(2)
	assert_eq(arena.get_node(hud + "OvertimeBanner").text, "SUPPLEMENTARI!")
	_assert_translated(arena, "it", "match overtime")


func test_the_hypercharge_toast_and_the_super_button_follow_the_language() -> void:
	var arena: Arena = ARENA_SCENE.instantiate()
	arena.read_player_input = false
	add_child_autofree(arena)
	await wait_physics_frames(2)
	var fighter: Fighter = arena.get_node("Fighter")
	var button: SuperButton = arena.get_node("Hud/SuperButton")
	assert_eq(button.text(), "SUPER")
	Profile.set_language("es")
	assert_eq(button.text(), "SÚPER")
	button.show_state(1.0, 1.0, true, false)
	assert_eq(button.text(), "HYPER")
	fighter.meter.always_hyper = true
	fighter.meter.charge = 1.0
	assert_true(arena.use_super(fighter, Vector2.UP))
	assert_eq(arena.toast().text(), "¡HYPERCHARGE!")
	Profile.set_language("de")
	button.show_state(0.0, 0.0, false, false)
	assert_eq(button.text(), "SUPER")
	assert_eq(Strings.in_language("it", "match.hypercharge"), "HYPERCHARGE!")


func test_the_result_screen_fits_every_size_in_german() -> void:
	Profile.set_language("de")
	_set_result(Match.Result.DEFEAT, 12, true)
	GameState.last_result["team_size"] = 2
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(RESULT, size)
		screen.finish_count()
		await wait_process_frames(2)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
		for control: Control in _text_controls(screen):
			var rect: Rect2 = control.get_global_rect()
			assert_true(
				visible_rect.encloses(rect), "%s: %s %s is outside" % [label, control.name, rect]
			)


func test_the_friends_screen_and_the_lobby_fit_every_size_in_german() -> void:
	Profile.set_language("de")
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
		var friends: Control = await _open_sized(FRIENDS, size)
		friends.join("ab")
		await wait_process_frames(1)
		_assert_fits_width(friends, visible_rect, "friends " + label)
		friends.queue_free()
		await wait_process_frames(1)
	await _host_with_friend()
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
		var lobby: Control = await _open_sized(LOBBY, size)
		_assert_fits_width(lobby, visible_rect, "lobby " + label)
		var scroll: ScrollContainer = lobby.get_node("Margin/Column/Scroll")
		assert_lte(
			scroll.get_node("Content").size.x, scroll.size.x + 0.5, "%s: no sideways scroll" % label
		)
		lobby.queue_free()
		await wait_process_frames(1)


func _assert_fits_width(screen: Control, visible_rect: Rect2, label: String) -> void:
	for control: Control in _text_controls(screen):
		var rect: Rect2 = control.get_global_rect()
		var inside: bool = rect.position.x >= visible_rect.position.x - 0.5
		inside = inside and rect.end.x <= visible_rect.end.x + 0.5
		assert_true(inside, "%s: %s %s is outside the width" % [label, control.name, rect])


# The shown labels and buttons of a screen.
func _text_controls(node: Node) -> Array[Control]:
	var shown: Array[Control] = []
	for child: Node in node.get_children():
		if child is Control:
			if not (child as Control).visible:
				continue
			if child is Label or child is Button:
				shown.append(child)
		if not child is Window:
			shown.append_array(_text_controls(child))
	return shown
