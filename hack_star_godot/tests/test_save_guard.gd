extends GutTest
## The notice shown once per visit when saving is blocked (spec 17 S14, S15, D12).

const MIN_TARGET: float = 44.0
const MIN_FONT: int = 14
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _persist_calls: int = 0


func before_each() -> void:
	GameState.reset()
	SaveGuard.reset()


func after_each() -> void:
	SaveGuard.reset()
	Strings.use("en")
	GameState.reset()


func _content_size(window_size: Vector2i) -> Vector2:
	var base: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	return Vector2(window_size) / UiScale.total(Vector2(window_size), base)


func _count_persist() -> void:
	_persist_calls += 1


func test_the_notice_is_due_until_it_was_shown() -> void:
	assert_true(SaveGuard.notice_due(false))
	assert_false(SaveGuard.notice_due(true))


func test_the_first_failure_shows_the_notice_and_the_second_shows_nothing() -> void:
	assert_null(SaveGuard.notice)
	GameState.save_failed.emit()
	var first: PanelContainer = SaveGuard.notice
	assert_not_null(first)
	assert_true(first.visible)
	GameState.save_failed.emit()
	assert_eq(SaveGuard.notice, first, "no second notice")
	var layers: Array = SaveGuard.get_children().filter(
		func(n: Node) -> bool: return n is CanvasLayer and not n.is_queued_for_deletion()
	)
	assert_eq(layers.size(), 1)


func test_ok_hides_the_notice_and_a_later_failure_does_not_bring_it_back() -> void:
	GameState.save_failed.emit()
	var notice: PanelContainer = SaveGuard.notice
	var ok: Button = notice.find_child("OkButton", true, false)
	ok.pressed.emit()
	assert_false(notice.visible)
	GameState.save_failed.emit()
	assert_false(notice.visible)


func test_the_notice_is_a_layer_above_the_current_scene() -> void:
	GameState.save_failed.emit()
	assert_eq(SaveGuard.layer.layer, 100)
	assert_eq(SaveGuard.notice.get_parent(), SaveGuard.layer)


func test_a_failed_save_of_the_game_state_shows_it() -> void:
	GameState.save_path = "user://test/save_guard.json"
	GameState.store_override = SaveStore.new("user://test", false)
	GameState.save()
	assert_true(GameState.save_blocked)
	assert_not_null(SaveGuard.notice)
	GameState.reset()
	DirAccess.remove_absolute("user://test/save_guard.json")


func test_the_notice_has_the_translated_text_in_every_language() -> void:
	var seen: Array[String] = []
	for id: String in Languages.IDS:
		Strings.use(id)
		var panel: PanelContainer = SaveGuard.build_notice()
		add_child_autofree(panel)
		var text: Label = panel.find_child("Text", true, false)
		var ok: Button = panel.find_child("OkButton", true, false)
		assert_eq(text.text, Strings.in_language(id, "saving.blocked"))
		assert_eq(ok.text, Strings.in_language(id, "saving.ok"))
		assert_false(seen.has(text.text), "%s differs from the other languages" % id)
		seen.append(text.text)


func test_the_notice_fits_every_size() -> void:
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var viewport: SubViewport = SubViewport.new()
		viewport.size = size
		viewport.size_2d_override = Vector2i(_content_size(size).round())
		viewport.size_2d_override_stretch = true
		add_child_autofree(viewport)
		var panel: PanelContainer = SaveGuard.build_notice()
		viewport.add_child(panel)
		await wait_process_frames(2)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(1.0)
		var ok: Button = panel.find_child("OkButton", true, false)
		var text: Label = panel.find_child("Text", true, false)
		assert_true(
			visible_rect.encloses(panel.get_global_rect()),
			"%s: the notice %s is inside %s" % [label, panel.get_global_rect(), visible_rect]
		)
		assert_true(visible_rect.encloses(ok.get_global_rect()), "%s: OK is inside" % label)
		assert_gte(ok.get_global_rect().size.y, MIN_TARGET, "%s: OK is a touch target" % label)
		assert_gte(ok.get_global_rect().size.x, MIN_TARGET, "%s: OK is a touch target" % label)
		assert_gte(text.get_theme_font_size("font_size"), MIN_FONT, "%s: text size" % label)
		assert_true(visible_rect.encloses(text.get_global_rect()), "%s: the text is inside" % label)
		assert_gt(panel.get_global_rect().position.y, 0.0, "%s: at the bottom" % label)


func test_a_desktop_run_does_not_ask_the_browser() -> void:
	assert_false(OS.has_feature("web"))
	var guard: Node = load("res://scenes/autoload/save_guard.gd").new()
	guard.persist_request = _count_persist
	add_child_autofree(guard)
	assert_eq(_persist_calls, 0)
