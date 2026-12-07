extends GutTest
## The developer code panel and its rule (spec 17 Step 12, D17; S24, S29, S30): the QR page's
## code, a wrong one shows a message and clears the field, Enter submits, Cancel closes, the texts
## are in five languages and the panel fits five sizes. Headless, so the layout is checked with
## rectangles.

const PANEL: PackedScene = preload("res://scenes/ui/developer_code.tscn")
const BASE: String = "Layout/Middle/Panel/Column/"
const MIN_TARGET: float = 44.0
const MIN_FONT: int = 14
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	Strings.use("en")
	GameState.reset()


func _show() -> DeveloperCode:
	var panel: DeveloperCode = autofree(PANEL.instantiate())
	add_child(panel)
	return panel


func _edit(panel: Control) -> LineEdit:
	return panel.get_node(BASE + "CodeEdit")


func _message(panel: Control) -> Label:
	return panel.get_node(BASE + "Message")


func _content_size(window_size: Vector2i) -> Vector2:
	var base: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	return Vector2(window_size) / UiScale.total(Vector2(window_size), base)


func test_the_developer_code_is_the_qr_pages_code() -> void:
	assert_true(DeveloperMode.accepts(QrPassword.PASSWORD))
	assert_true(DeveloperMode.accepts("M6D2"))
	for wrong: String in ["m6d2", " M6D2", "M6D2 ", "", "M6D", "M6D22"]:
		assert_false(DeveloperMode.accepts(wrong), "'%s'" % wrong)


func test_the_right_code_emits_accepted() -> void:
	var panel: DeveloperCode = _show()
	watch_signals(panel)
	_edit(panel).text = "M6D2"
	panel.get_node(BASE + "Buttons/OkButton").pressed.emit()
	assert_signal_emit_count(panel, "accepted", 1)
	assert_signal_not_emitted(panel, "cancelled")
	assert_eq(_message(panel).text, "")


func test_a_wrong_code_shows_the_message_clears_the_field_and_accepts_nothing() -> void:
	var panel: DeveloperCode = _show()
	watch_signals(panel)
	for wrong: String in ["m6d2", " M6D2", ""]:
		_edit(panel).text = wrong
		panel.get_node(BASE + "Buttons/OkButton").pressed.emit()
		assert_eq(_message(panel).text, "Wrong code", "'%s'" % wrong)
		assert_eq(_edit(panel).text, "", "the field is cleared")
	assert_signal_not_emitted(panel, "accepted")


func test_enter_submits_the_code() -> void:
	var panel: DeveloperCode = _show()
	watch_signals(panel)
	_edit(panel).text_submitted.emit("nope")
	assert_signal_not_emitted(panel, "accepted")
	_edit(panel).text_submitted.emit("M6D2")
	assert_signal_emit_count(panel, "accepted", 1)


func test_cancel_emits_cancelled_and_nothing_else() -> void:
	var panel: DeveloperCode = _show()
	watch_signals(panel)
	panel.get_node(BASE + "Buttons/CancelButton").pressed.emit()
	assert_signal_emit_count(panel, "cancelled", 1)
	assert_signal_not_emitted(panel, "accepted")


func test_the_field_hides_the_code_and_the_panel_covers_the_screen() -> void:
	var panel: DeveloperCode = _show()
	assert_true(_edit(panel).secret, "typed like the QR page's password")
	assert_eq((panel.get_node("Dim") as Control).mouse_filter, Control.MOUSE_FILTER_STOP)


func test_every_text_is_in_every_language() -> void:
	var panel: DeveloperCode = _show()
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		assert_eq(
			panel.get_node(BASE + "Intro").text,
			Strings.in_language(language_id, "dev.codeIntro"),
			language_id
		)
		assert_eq(
			panel.get_node(BASE + "Buttons/CancelButton").text,
			Strings.in_language(language_id, "common.cancel"),
			language_id
		)
		_edit(panel).text_submitted.emit("wrong")
		assert_eq(
			_message(panel).text, Strings.in_language(language_id, "dev.wrongCode"), language_id
		)
	Profile.set_language("de")
	assert_eq(_message(panel).text, "Falscher Code", "the message follows a language change")


func test_it_fits_every_size_in_every_language() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var viewport: SubViewport = SubViewport.new()
		viewport.size = size
		viewport.size_2d_override = Vector2i(_content_size(size).round())
		viewport.size_2d_override_stretch = true
		add_child_autofree(viewport)
		var panel: Control = PANEL.instantiate()
		viewport.add_child(panel)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var scale: float = UiScale.total(
			Vector2(size),
			Vector2(
				ProjectSettings.get_setting("display/window/size/viewport_width"),
				ProjectSettings.get_setting("display/window/size/viewport_height")
			)
		)
		for language_id: String in Languages.IDS:
			Profile.set_language(language_id)
			_edit(panel).text_submitted.emit("wrong")
			await wait_process_frames(2)
			var box: Rect2 = panel.get_node("Layout/Middle/Panel").get_global_rect()
			assert_true(
				visible_rect.grow(0.5).encloses(box), "%s %s panel %s" % [label, language_id, box]
			)
			for path: String in ["Buttons/CancelButton", "Buttons/OkButton", "CodeEdit"]:
				var control: Control = panel.get_node(BASE + path)
				var rect: Rect2 = control.get_global_rect()
				var where: String = "%s %s %s" % [label, language_id, path]
				assert_true(visible_rect.grow(0.5).encloses(rect), where)
				assert_gte(rect.size.y * scale, MIN_TARGET, where)
				if control is Button:
					assert_gte(control.get_theme_font_size("font_size"), MIN_FONT, where)
		viewport.queue_free()
