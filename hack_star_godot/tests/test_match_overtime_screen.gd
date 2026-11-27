extends GutTest
## The match HUD for the match options (spec 11, D12): the level and bots in the countdown, the
## "OVERTIME!" banner and the overtime timer. Headless tests cannot take screenshots, so the
## layout is checked at five sizes.

const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _arena: MatchArena


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	GameState.reset()


func _options(level: String, bots: int, countdown: int, seconds: float) -> void:
	GameState.match_settings.bot_level = level
	GameState.match_settings.bot_count = bots
	GameState.match_settings.countdown_seconds = countdown
	GameState.match_settings.match_seconds = seconds


func _open(level: String, bots: int, countdown: int, seconds: float) -> void:
	_options(level, bots, countdown, seconds)
	_arena = MATCH_SCENE.instantiate()
	_arena.read_player_input = false
	add_child_autofree(_arena)
	await wait_physics_frames(2)


func _label(label_name: String) -> Label:
	return _arena.get_node("Hud/MatchHud/%s" % label_name)


func _chip(chip_name: String) -> IconChip:
	return _arena.get_node("Hud/MatchHud/%s" % chip_name)


func test_the_countdown_shows_the_level_and_the_bots() -> void:
	await _open("hard", 3, 3, 120.0)
	assert_eq(_label("SettingsLabel").text, "Hard · 3 bots")
	assert_true(_label("SettingsLabel").visible)
	_arena.queue_free()
	await wait_process_frames(1)
	await _open("easy", 1, 3, 120.0)
	assert_eq(_label("SettingsLabel").text, "Easy · 1 bot")


func test_the_level_and_the_bots_are_hidden_at_the_fight() -> void:
	await _open("medium", 2, 0, 120.0)
	assert_eq(_arena.match_state.phase, Match.Phase.FIGHT)
	assert_false(_label("SettingsLabel").visible)


func test_the_banner_is_hidden_before_overtime() -> void:
	await _open("easy", 1, 0, 120.0)
	assert_false(_label("OvertimeBanner").visible)


func test_the_banner_shows_when_the_time_is_up_with_bots_in_and_goes_after_two_seconds() -> void:
	await _open("easy", 1, 0, 1.0)
	_arena.match_state.advance(1.0)
	await wait_physics_frames(2)
	assert_true(_arena.match_state.in_overtime)
	assert_true(_label("OvertimeBanner").visible)
	assert_eq(_label("OvertimeBanner").text, "OVERTIME!")
	_arena.match_state.advance(Match.OVERTIME_BANNER_SECONDS)
	await wait_physics_frames(2)
	assert_false(_label("OvertimeBanner").visible)
	assert_eq(_arena.match_state.phase, Match.Phase.FIGHT)


func test_the_timer_reads_one_minute_then_counts_down_and_turns_red() -> void:
	await _open("easy", 1, 0, 1.0)
	var timer: IconChip = _chip("TimerChip")
	assert_eq(timer.text, "0:01")
	_arena.match_state.advance(1.0)
	await wait_physics_frames(2)
	assert_eq(timer.text, "1:00")
	assert_eq(timer.text_color, Color.WHITE)
	_arena.match_state.advance(5.0)
	await wait_physics_frames(2)
	assert_eq(timer.text, "0:55")
	assert_eq(timer.text_color, Color.WHITE)
	_arena.match_state.advance(46.0)
	await wait_physics_frames(2)
	assert_eq(timer.text, "0:09")
	assert_eq(timer.text_color, Combat.COLOR_RED)


func _content_size(window_size: Vector2i) -> Vector2:
	var base: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	return Vector2(window_size) / UiScale.total(Vector2(window_size), base)


func _show_in_viewport(size: Vector2i) -> Array:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var root: MatchArena = MATCH_SCENE.instantiate()
	root.read_player_input = false
	viewport.add_child(root)
	await wait_physics_frames(2)
	return [viewport, root]


func _assert_fits(arena: MatchArena, shown: Control, visible_rect: Rect2, label: String) -> void:
	var rect: Rect2 = shown.get_global_rect()
	assert_true(visible_rect.encloses(rect), "%s %s %s is inside" % [label, shown.name, rect])
	for stick_path: String in ["Hud/TouchJoystick", "Hud/AimJoystick"]:
		var stick: Control = arena.get_node(stick_path)
		var clear: bool = not stick.get_global_rect().intersects(rect)
		assert_true(clear, "%s %s clear of %s" % [label, shown.name, stick.name])
	for chip_name: String in ["TimerChip", "FightersLeftChip"]:
		var chip: Control = arena.get_node("Hud/MatchHud/%s" % chip_name)
		var apart: bool = not chip.get_global_rect().intersects(rect)
		assert_true(apart, "%s %s apart from %s" % [label, shown.name, chip_name])


func test_the_level_line_fits_every_size_in_the_countdown() -> void:
	_options("medium", 5, 3, 120.0)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var arena: MatchArena = shown[1]
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var line: Label = arena.get_node("Hud/MatchHud/SettingsLabel")
		assert_true(line.visible, "%s line shown" % label)
		_assert_fits(arena, line, visible_rect, label)
		var countdown: Control = arena.get_node("Hud/MatchHud/CountdownLabel")
		assert_false(line.get_global_rect().intersects(countdown.get_global_rect()), label)
		shown[0].queue_free()


func test_the_banner_fits_every_size_in_overtime() -> void:
	_options("hard", 1, 0, 1.0)
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var shown: Array = await _show_in_viewport(size)
		var arena: MatchArena = shown[1]
		arena.match_state.advance(1.0)
		await wait_physics_frames(2)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size))
		var banner: Label = arena.get_node("Hud/MatchHud/OvertimeBanner")
		assert_true(banner.visible, "%s banner shown" % label)
		_assert_fits(arena, banner, visible_rect, label)
		shown[0].queue_free()
