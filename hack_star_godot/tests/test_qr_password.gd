extends GutTest
## The password of the QR page (spec 15 Step 15, D20; S13, S21): only `M6D2` shows the codes,
## every other text shows "Wrong password" with no code and no request for the list, the page asks
## again every time it is opened, and Enter, a click and a touch on OK work. Headless, so the
## layout is checked with rectangles, not a screenshot.

const QR_PAGE: PackedScene = preload("res://scenes/qr_page.tscn")
const TEST_SAVE: String = "user://test/qr_password.json"
const PASSWORD_PATH: String = "Margin/Column/Password"
const ROWS_PATH: String = "Margin/Column/Scroll/Content/Rows"
const LIST_BODY: String = (
	'[{"id": "infinite_credits", "code": "INFINITY", "name": "Unlimited credits"},'
	+ '{"id": "hypercharge", "code": "HYPERCHARGE", "name": "Hypercharge"},'
	+ '{"id": "unlock_all", "code": "OPENSESAME", "name": "Unlock everything"},'
	+ '{"id": "power22", "code": "POWER22", "name": "Power 22"},'
	+ '{"id": "creator", "code": "CREATOR", "name": "Creator"}]'
)
const MIN_BUTTON_HEIGHT: float = 44.0
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _list_requests: int = 0
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	Profile.locales_source = func() -> Array[String]: return ["en"]
	_list_requests = 0
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		_list_requests += 1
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


func _show_page() -> Control:
	var page: Control = autofree(QR_PAGE.instantiate())
	add_child(page)
	await wait_process_frames(2)
	return page


func _rows(page: Control) -> int:
	return page.get_node(ROWS_PATH).get_child_count()


func _wrong_text(page: Control) -> String:
	return page.get_node(PASSWORD_PATH + "/PasswordMessage").text


func test_the_page_starts_with_the_password_and_no_request_for_the_codes() -> void:
	var page: Control = await _show_page()
	assert_true(page.get_node(PASSWORD_PATH).visible)
	assert_false(page.get_node("Margin/Column/Scroll").visible)
	assert_true((page.get_node(PASSWORD_PATH + "/PasswordEdit") as LineEdit).secret, "masked")
	assert_eq(_list_requests, 0)
	assert_eq(_rows(page), 0)


func test_the_right_password_shows_the_five_codes() -> void:
	var page: Control = await _show_page()
	assert_true(page.submit_password("M6D2"))
	await wait_process_frames(2)
	assert_false(page.get_node(PASSWORD_PATH).visible)
	assert_true(page.get_node("Margin/Column/Scroll").visible)
	assert_eq(_rows(page), 5)
	assert_eq(_list_requests, 1)


func test_every_other_text_is_a_wrong_password_with_no_code_and_no_request() -> void:
	for wrong: String in ["m6d2", "M6D", "M6D2 ", " M6D2", "", "M6D3", "M6D22"]:
		var page: Control = await _show_page()
		assert_false(page.submit_password(wrong), "'%s' is refused" % wrong)
		await wait_process_frames(1)
		assert_eq(_wrong_text(page), "Wrong password", "'%s' says why" % wrong)
		assert_true(page.get_node(PASSWORD_PATH).visible)
		assert_eq(_rows(page), 0, "'%s' shows no code" % wrong)
	assert_eq(_list_requests, 0, "the list was never asked for")


func test_leaving_and_opening_the_page_asks_again() -> void:
	var first: Control = await _show_page()
	first.submit_password("M6D2")
	await wait_process_frames(2)
	assert_eq(_rows(first), 5)
	first.queue_free()
	await wait_process_frames(1)
	var second: Control = await _show_page()
	assert_true(second.get_node(PASSWORD_PATH).visible, "asked again")
	assert_eq(_rows(second), 0)


func test_the_text_is_the_accounts_language_and_follows_a_switch() -> void:
	var page: Control = await _show_page()
	page.submit_password("nope")
	var expected: Dictionary = {
		"en": "Wrong password",
		"de": "Falsches Passwort",
		"gsw": "Falschs Passwort",
		"es": "Contraseña incorrecta",
		"it": "Password sbagliata",
	}
	for id: String in expected:
		Profile.set_language(id)
		assert_eq(_wrong_text(page), expected[id], id)
		assert_eq(
			page.get_node(PASSWORD_PATH + "/PasswordEdit").placeholder_text,
			Strings.in_language(id, "qr.passwordLabel"),
			"%s placeholder" % id
		)


func test_the_password_is_exact_and_upper_case_only() -> void:
	assert_true(QrPassword.accepts("M6D2"))
	for wrong: String in ["m6d2", "M6d2", "M6D", "M6D2 ", "", "M6D3"]:
		assert_false(QrPassword.accepts(wrong), "'%s'" % wrong)


func test_enter_and_a_click_on_ok_check_the_password() -> void:
	var opened: Dictionary = await UiInput.open(self, QR_PAGE)
	var page: Control = opened["screen"]
	var edit: LineEdit = page.get_node(PASSWORD_PATH + "/PasswordEdit")
	assert_true(edit.has_focus(), "the field is ready for typing")
	edit.text = "wrong"
	edit.text_submitted.emit(edit.text)
	assert_eq(_wrong_text(page), "Wrong password")
	assert_eq(edit.text, "", "the field is cleared")
	edit.text = "M6D2"
	UiInput.click(opened["viewport"], page.get_node(PASSWORD_PATH + "/OkButton"))
	await wait_process_frames(2)
	assert_eq(_rows(page), 5, "OK with the right password")
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)


func test_a_touch_on_ok_checks_the_password() -> void:
	var opened: Dictionary = await UiInput.open(self, QR_PAGE)
	var page: Control = opened["screen"]
	page.get_node(PASSWORD_PATH + "/PasswordEdit").text = "M6D3"
	UiInput.touch(opened["viewport"], page.get_node(PASSWORD_PATH + "/OkButton"))
	assert_eq(_wrong_text(page), "Wrong password")
	page.get_node(PASSWORD_PATH + "/PasswordEdit").text = "M6D2"
	UiInput.touch(opened["viewport"], page.get_node(PASSWORD_PATH + "/OkButton"))
	await wait_process_frames(2)
	assert_eq(_rows(page), 5)
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)


func test_the_password_page_fits_every_size_in_every_language() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var viewport: SubViewport = SubViewport.new()
		viewport.size = size
		viewport.size_2d_override = Vector2i(_content_size(size).round())
		viewport.size_2d_override_stretch = true
		add_child_autofree(viewport)
		var page: Control = QR_PAGE.instantiate()
		viewport.add_child(page)
		await wait_process_frames(2)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		for id: String in Languages.IDS:
			Profile.set_language(id)
			page.submit_password("wrong")
			await wait_process_frames(1)
			var where: String = "%s %s" % [label, id]
			for part: String in ["Intro", "PasswordEdit", "PasswordMessage", "OkButton"]:
				var control: Control = page.get_node(PASSWORD_PATH + "/" + part)
				var rect: Rect2 = control.get_global_rect()
				assert_true(
					visible_rect.grow(0.5).encloses(rect),
					"%s %s %s is inside %s" % [where, part, rect, visible_rect]
				)
			var ok: Button = page.get_node(PASSWORD_PATH + "/OkButton")
			assert_gte(ok.size.y, MIN_BUTTON_HEIGHT, "%s OK is a big target" % where)
			var back: Control = page.get_node("Margin/Column/Header/BackButton")
			assert_true(visible_rect.grow(0.5).encloses(back.get_global_rect()), "%s Back" % where)
		Profile.set_language("en")
		viewport.queue_free()
		await wait_process_frames(1)
