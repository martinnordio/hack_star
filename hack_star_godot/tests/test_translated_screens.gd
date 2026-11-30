extends GutTest
## Home, Settings, the hack screen and the QR page in the five languages (spec 15 Step 20, D4,
## S18, S19): no English text is left in another language, a language switch rewrites the open
## screen at once, the texts the rules return follow the language, and the long German or Italian
## texts fit the five sizes. Headless, so the layout is checked with rectangles, not a screenshot.

const HOME: PackedScene = preload("res://scenes/home.tscn")
const SETTINGS: PackedScene = preload("res://scenes/settings.tscn")
const HACK_SCREEN: PackedScene = preload("res://scenes/hack_screen.tscn")
const QR_PAGE: PackedScene = preload("res://scenes/qr_page.tscn")
const INFO: PackedScene = preload("res://scenes/info.tscn")
const INFO_ROWS: String = "Margin/Column/Scroll/Rows"
const TEST_SAVE: String = "user://test/translated_screens.json"
const START: int = 1_764_000_000
const OTHER_LANGUAGES: Array[String] = ["de", "gsw", "es", "it"]
const HACK_MESSAGE: String = "Margin/Column/Scroll/Content/Message"
const HACK_ROWS: String = "Margin/Column/Scroll/Content/ActiveList"
const QR_ROWS: String = "Margin/Column/Scroll/Content/Rows"
const LIST_BODY: String = (
	'[{"id": "infinite_credits", "code": "INFINITY", "name": "Unlimited credits"},'
	+ '{"id": "hypercharge", "code": "HYPERCHARGE", "name": "Hypercharge"},'
	+ '{"id": "unlock_all", "code": "OPENSESAME", "name": "Unlock everything"},'
	+ '{"id": "power22", "code": "POWER22", "name": "Power 22"},'
	+ '{"id": "creator", "code": "CREATOR", "name": "Creator"}]'
)
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	GameState.entrance_played = true
	GameState.clock = func() -> int: return START
	Profile.locales_source = func() -> Array[String]: return ["en"]
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": 200, "body": LIST_BODY}


func after_each() -> void:
	HackServer.fake_responder = Callable()
	GameState.reset()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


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


# A viewport of the window `size` with the screen in it, as on a real device.
func _open_sized(scene: PackedScene, size: Vector2i) -> Control:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var screen: Control = scene.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return screen


func _hack_with_two_hacks_and_a_message() -> Control:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.activate_hack(Hacks.CREATOR)
	var screen: Control = await _open(HACK_SCREEN)
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": 404, "body": '{"detail": "Unknown code"}'}
	await screen.submit("NOPE")
	return screen


func _qr_with_codes() -> Control:
	var page: Control = await _open(QR_PAGE)
	page.submit_password("M6D2")
	await wait_process_frames(3)
	return page


func _assert_translated(screen: Control, language_id: String, where: String) -> void:
	var offenders: Array[String] = TextAudit.untranslated(screen, language_id)
	assert_eq(offenders, [], "%s in %s still has English text" % [where, language_id])


func test_no_english_text_is_left_on_the_home_screen_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var home: Control = await _open(HOME)
		home.get_node("WorldChoice").open()
		var texts: Array[String] = TextAudit.collect(home)
		assert_true(
			texts.size() >= 8, "%s: the buttons and the world choice are audited" % language_id
		)
		_assert_translated(home, language_id, "home")
		assert_eq(
			home.get_node("SkipHint").text, Strings.in_language(language_id, "home.tapToSkip")
		)
		home.queue_free()
		await wait_process_frames(1)


func test_no_english_text_is_left_on_settings_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var settings: Control = await _open(SETTINGS)
		var texts: Array[String] = TextAudit.collect(settings)
		assert_true(
			texts.size() >= 12, "%s: headings, levels and buttons are audited" % language_id
		)
		_assert_translated(settings, language_id, "settings")
		settings.queue_free()
		await wait_process_frames(1)


func test_no_english_text_is_left_on_the_hack_screen_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var screen: Control = await _hack_with_two_hacks_and_a_message()
		var texts: Array[String] = TextAudit.collect(screen)
		assert_true(texts.size() >= 10, "%s: the screen is audited" % language_id)
		assert_eq(
			screen.get_node(HACK_MESSAGE).text,
			Strings.in_language(language_id, "hackScreen.unknownCode"),
			"the message is in %s" % language_id
		)
		_assert_translated(screen, language_id, "hack screen")
		screen.queue_free()
		GameState.reset()
		await wait_process_frames(1)


func test_no_english_text_is_left_on_the_qr_page_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var page: Control = await _open(QR_PAGE)
		_assert_translated(page, language_id, "QR password")
		page.submit_password("M6D2")
		await wait_process_frames(3)
		assert_eq(page.get_node(QR_ROWS).get_child_count(), 5)
		var texts: Array[String] = TextAudit.collect(page)
		assert_true(texts.size() >= 15, "%s: the codes' texts are audited" % language_id)
		_assert_translated(page, language_id, "QR codes")
		page.queue_free()
		await wait_process_frames(1)


func test_a_language_switch_rewrites_home_and_settings_at_once() -> void:
	var home: Control = await _open(HOME)
	var play: Button = home.get_node("Margin/Column/Body/Controls/PlayButton")
	assert_eq(play.text, "Play")
	Profile.set_language("de")
	assert_eq(play.text, "Spielen")
	assert_eq(home.get_node("Margin/Column/Body/Controls/MoreRow/FightersButton").text, "Kämpfer")
	assert_eq(
		home.get_node("Margin/Column/TopBar/FriendsButton").tooltip_text, "Mit Freunden spielen"
	)
	assert_eq(home.get_node("WorldChoice/Panel/Column/Title").text, "Wähle eine Welt")
	var settings: Control = await _open(SETTINGS)
	assert_eq(settings.get_node("Margin/Column/Header/Title").text, "Einstellungen")
	assert_eq(settings.get_node("Margin/Column/ChoiceLabel").text, "Leicht · 3 Bots")
	Profile.set_language("gsw")
	assert_eq(settings.get_node("Margin/Column/Header/Title").text, "Iistellige")
	assert_eq(
		settings.get_node("Margin/Column/ContentScroll/Rows/LevelRow/HardButton").text, "Schwär"
	)
	assert_eq(settings.get_node("Margin/Column/ChoiceLabel").text, "Liicht · 3 Bots")
	Profile.set_language("en")
	assert_eq(play.text, "Play")
	assert_eq(settings.get_node("Margin/Column/ChoiceLabel").text, "Easy · 3 bots")


func test_a_language_switch_rewrites_the_hack_screen_and_its_message() -> void:
	var screen: Control = await _hack_with_two_hacks_and_a_message()
	assert_eq(screen.get_node(HACK_MESSAGE).text, "Unknown code")
	assert_eq(_row_titles(screen), ["Unlimited credits · 3 days left", "Creator · 3 days left"])
	Profile.set_language("es")
	assert_eq(screen.get_node(HACK_MESSAGE).text, "Código desconocido")
	assert_eq(
		_row_titles(screen), ["Créditos infinitos · 3 días restantes", "Creador · 3 días restantes"]
	)
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Hack")
	var dialog: ConfirmationDialog = screen.get_node("ConfirmDialog")
	assert_eq(dialog.ok_button_text, "Apagar")
	Profile.set_language("gsw")
	assert_eq(screen.get_node(HACK_MESSAGE).text, "Unbekannte Code")
	assert_eq(_row_titles(screen)[1], "Creator · 3 Täg no übrig")


func test_a_language_switch_rewrites_the_qr_page_and_its_codes() -> void:
	var page: Control = await _qr_with_codes()
	var message: Label = page.get_node("Margin/Column/Scroll/Content/Message")
	assert_true(message.text.begins_with("Scan a code"))
	var save: Button = page.get_node(QR_ROWS + "/INFINITY/Column/SaveButton")
	assert_eq(save.text, "Save image")
	Profile.set_language("it")
	assert_eq(save.text, "Salva immagine")
	assert_true(message.text.begins_with("Scansiona un codice"))
	assert_eq(page.get_node("Margin/Column/Header/Title").text, "Codici QR")
	assert_eq(page.get_node(QR_ROWS + "/CREATOR/Column/Name").text, "Creatore")


func test_the_rule_texts_follow_the_language() -> void:
	var texts: Dictionary = {}
	for language_id: String in Languages.IDS:
		Strings.use(language_id)
		texts[language_id] = [
			Hacks.time_left_text(START + 2 * 86400 + 5 * 3600, START),
			Hacks.time_left_text(Hacks.FOREVER, START),
			Hacks.time_left_text(START + 60, START),
			GameState.match_settings.summary(),
		]
	Strings.use("en")
	var english: Array = ["2 days 5 hours left", "Lasts for ever", "Less than 1 hour left"]
	english.append("Easy · 3 bots")
	assert_eq(texts["en"], english)
	assert_eq(texts["de"][0], "2 Tage 5 Stunden übrig")
	assert_eq(texts["gsw"][0], "2 Täg 5 Stunde no übrig")
	assert_eq(texts["es"][0], "2 días 5 horas restantes")
	assert_eq(texts["it"][0], "2 giorni 5 ore rimanenti")
	for language_id: String in Languages.IDS:
		assert_ne(texts[language_id][1], "", language_id)
		assert_eq(
			texts[language_id][3],
			(
				Strings
				. in_language(
					language_id,
					"settings.choice",
					{
						"level": Strings.in_language(language_id, "settings.level.easy"),
						"bots": Strings.in_language(language_id, "common.bots.other", {"count": 3}),
					}
				)
			),
			language_id
		)
	var hard: MatchSettings = MatchSettings.new()
	hard.bot_level = "hard"
	hard.bot_count = 1
	Strings.use("it")
	assert_eq(hard.summary(), "Difficile · 1 bot")
	Strings.use("de")
	assert_eq(hard.summary(), "Schwer · 1 Bot")
	Strings.use("en")


func test_home_fits_every_size_in_every_language() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var home: Control = await _open_sized(HOME, size)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			home.get_node("WorldChoice").open()
			await wait_process_frames(1)
			_assert_fits(home, size, "home %s %s" % [label, language_id], true)
			home.get_node("WorldChoice").hide()
		Profile.set_language("en")


func test_settings_fits_every_size_in_every_language() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var settings: Control = await _open_sized(SETTINGS, size)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			_assert_fits(settings, size, "settings %s %s" % [label, language_id], true)
		Profile.set_language("en")


func test_the_hack_screen_fits_every_size_in_every_language() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.activate_hack(Hacks.CREATOR)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(HACK_SCREEN, size)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			_assert_fits(screen, size, "hack %s %s" % [label, language_id], true)
		Profile.set_language("en")


func test_the_qr_page_fits_every_size_in_every_language() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var page: Control = await _open_sized(QR_PAGE, size)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			page.submit_password("wrong")
			await wait_process_frames(2)
			_assert_fits(page, size, "QR password %s %s" % [label, language_id], true)
		page.submit_password("M6D2")
		await wait_process_frames(3)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			_assert_fits(page, size, "QR codes %s %s" % [label, language_id], false)
		Profile.set_language("en")


func test_no_english_text_is_left_on_the_info_page_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var info: Control = await _open(INFO)
		var texts: Array[String] = TextAudit.collect(info)
		assert_gt(texts.size(), 70, "%s: the sections and the words are audited" % language_id)
		_assert_translated(info, language_id, "info")
		info.queue_free()
		await wait_process_frames(1)


func test_a_language_switch_rewrites_the_open_info_page() -> void:
	var info: Control = await _open(INFO)
	var rows: Node = info.get_node(INFO_ROWS)
	var count: int = rows.get_child_count()
	assert_eq((rows.get_child(0) as Label).text, "How to play")
	assert_eq(info.get_node("Margin/Column/FpsSwitch").text, "Show FPS (play-test)")
	Profile.set_language("de")
	assert_eq(rows.get_child_count(), count, "the old rows are gone")
	assert_eq((rows.get_child(0) as Label).text, "So wird gespielt")
	assert_eq(rows.get_child(1).get_node("Word").text, "Steuerung")
	assert_true(rows.get_child(1).get_node("Meaning").text.begins_with("Tastatur: "))
	assert_eq(info.get_node("Margin/Column/FpsSwitch").text, "FPS anzeigen (Spieltest)")
	var first_word: int = ControlsHelp.how_to_play().size() + 2
	assert_eq(rows.get_child(first_word).get_node("Word").text, "Brawler / Kämpfer")
	Profile.set_language("it")
	assert_eq((rows.get_child(0) as Label).text, "Come si gioca")
	assert_eq(rows.get_child(1).get_node("Word").text, "Comandi")
	Profile.set_language("en")
	assert_eq(rows.get_child(1).get_node("Word").text, "Controls")
	assert_eq(rows.get_child_count(), count)


func test_the_numbers_on_the_info_page_stay_those_of_the_rules_in_every_language() -> void:
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		var info: Control = await _open(INFO)
		var text: String = " ".join(TextAudit.collect(info))
		assert_false(text.contains("{"), "%s: every placeholder is filled" % language_id)
		for number: int in [
			int(Combat.SHOT_RANGE),
			MatchSettings.TROPHIES_PER_WIN,
			Economy.unlock_price("Legendary"),
			RoomProtocol.CODE_LENGTH,
			Prestige.TROPHIES_PER_LEVEL,
		]:
			assert_true(text.contains(str(number)), "%s mentions %d" % [language_id, number])
		info.queue_free()
		await wait_process_frames(1)


func test_the_info_page_fits_and_scrolls_at_every_size_in_every_language() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var info: Control = await _open_sized(INFO, size)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			await wait_process_frames(2)
			_assert_fits(info, size, "info %s %s" % [label, language_id], true)
			var scroll: ScrollContainer = info.get_node("Margin/Column/Scroll")
			var rows: Control = scroll.get_node("Rows")
			assert_lte(
				rows.size.x, scroll.size.x + 0.5, "%s %s: no sideways scroll" % [label, language_id]
			)
			assert_gt(
				scroll.get_v_scroll_bar().max_value,
				scroll.size.y,
				"%s %s: the long page scrolls" % [label, language_id]
			)
		Profile.set_language("en")


func _row_titles(screen: Control) -> Array[String]:
	var titles: Array[String] = []
	for row: Control in screen.get_node(HACK_ROWS).get_children():
		titles.append((row.get_node("Title") as Label).text)
	return titles


# Every label, button and field that shows is inside the screen sideways, and (when `vertical`)
# also top to bottom unless it sits in a scrolling list.
func _assert_fits(screen: Control, size: Vector2i, where: String, vertical: bool) -> void:
	var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
	var checked: int = 0
	for control: Control in _shown_controls(screen):
		if not (control is Label or control is Button or control is LineEdit):
			continue
		checked += 1
		var rect: Rect2 = control.get_global_rect()
		var inside: bool = rect.position.x >= visible_rect.position.x
		inside = inside and rect.end.x <= visible_rect.end.x
		if vertical and not _in_scroll(control, screen):
			inside = inside and rect.position.y >= visible_rect.position.y
			inside = inside and rect.end.y <= visible_rect.end.y
		assert_true(inside, "%s: %s %s is inside %s" % [where, control.name, rect, visible_rect])
	assert_gt(checked, 3, "%s: controls were checked" % where)


func _shown_controls(node: Node) -> Array[Control]:
	var shown: Array[Control] = []
	for child: Node in node.get_children():
		if child is Control:
			if not (child as Control).visible:
				continue
			shown.append(child)
		if not child is Window:
			shown.append_array(_shown_controls(child))
	return shown


func _in_scroll(control: Control, root: Node) -> bool:
	var parent: Node = control.get_parent()
	while parent != null and parent != root:
		if parent is ScrollContainer:
			return true
		parent = parent.get_parent()
	return false
