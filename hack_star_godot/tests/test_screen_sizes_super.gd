extends GutTest
## The Super button fits desktop, iPad and phone sizes, in the arena and in the match, clear of
## the sticks and of the other HUD controls (spec 12, S7, D10).

const ARENA_SCENE: PackedScene = preload("res://scenes/arena.tscn")
const MATCH_SCENE: PackedScene = preload("res://scenes/match.tscn")
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}
## What the button stays clear of (paths under `Hud`).
const CLEAR_OF: Array[String] = [
	"TouchJoystick",
	"AimJoystick",
	"BackButton",
	"FpsLabel",
	"ControlsHint",
	"MatchHud/CountdownLabel",
	"MatchHud/TimerChip",
	"MatchHud/FightersLeftChip",
	"MatchHud/SettingsLabel",
	"MatchHud/OvertimeBanner",
]
## The least size of a touch target on the screen, in pixels.
const MIN_TOUCH_PIXELS: float = 44.0


func before_each() -> void:
	GameState.reset()
	GameState.match_settings.countdown_seconds = 3


func after_each() -> void:
	GameState.reset()


func _scale(window_size: Vector2i) -> float:
	var base: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	return UiScale.total(Vector2(window_size), base)


func _show_in_viewport(scene: PackedScene, size: Vector2i) -> Node:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i((Vector2(size) / _scale(size)).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var root: Node = scene.instantiate()
	root.read_player_input = false
	root.touch_controls = true
	viewport.add_child(root)
	await wait_process_frames(2)
	return root


func test_the_super_button_fits_and_is_clear_at_every_size() -> void:
	for scene: PackedScene in [ARENA_SCENE, MATCH_SCENE]:
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var arena: Node = await _show_in_viewport(scene, size)
			var visible_rect: Rect2 = Rect2(Vector2.ZERO, Vector2(size) / _scale(size))
			var button: Control = arena.get_node("Hud/SuperButton")
			var where: String = "%s %s" % [scene.resource_path.get_file(), label]
			var rect: Rect2 = button.get_global_rect()
			assert_true(button.visible, "%s: shown with touch controls" % where)
			assert_true(visible_rect.encloses(rect), "%s: button %s is inside" % [where, rect])
			for path: String in CLEAR_OF:
				var other: Control = arena.get_node_or_null("Hud/%s" % path)
				if other != null:
					assert_false(
						rect.intersects(other.get_global_rect()), "%s: clear of %s" % [where, path]
					)
			var on_screen: float = minf(rect.size.x, rect.size.y) * _scale(size)
			assert_true(
				on_screen >= MIN_TOUCH_PIXELS, "%s: %s px on the screen" % [where, on_screen]
			)
