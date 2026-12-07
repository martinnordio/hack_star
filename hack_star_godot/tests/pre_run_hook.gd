extends GutHookScript
## Runs once before all tests: they save to their own file, never the player's, and start from
## the sample progress. It also cleans up between the test scripts, so that what one script
## leaves behind (a scene still in the tree, a window size, a replaced callable, a pressed
## action, a room connection) cannot change the result of the next one (spec 15 Step 24).

const RUN_SAVE: String = "user://test/run_save.json"

var _tree: SceneTree
var _kept: Array[Node] = []
var _scene: Node
var _root_size: Vector2i
var _transport_factory: Callable
var _music_tracks_source: Callable
var _music_stream_factory: Callable
var _last_script: String = ""


func run() -> void:
	GameState.save_path = RUN_SAVE
	DirAccess.make_dir_recursive_absolute(RUN_SAVE.get_base_dir())
	DirAccess.remove_absolute(RUN_SAVE)
	GameState.reset()
	_tree = Engine.get_main_loop() as SceneTree
	_kept.assign(_tree.root.get_children())
	_scene = _tree.current_scene
	_root_size = _tree.root.size
	_transport_factory = RoomClient.transport_factory
	# No test reads the real music folder (it is absent on a clean checkout): no tracks by default.
	Music.tracks_source = func() -> Array: return []
	_music_tracks_source = Music.tracks_source
	_music_stream_factory = Music.stream_factory
	gut.start_script.connect(_on_script_boundary)
	gut.end_script.connect(_on_script_boundary)


# Called before and after every test script: puts the shared state back to the start of the run.
func _on_script_boundary(script: Variant = null) -> void:
	if _tree.root.size != _root_size:
		_tree.root.size = _root_size
	_free_leftover_nodes()
	if script != null:
		_last_script = str(script.get_filename_and_inner())
	if _tree.current_scene != _scene and (_scene == null or is_instance_valid(_scene)):
		_tree.current_scene = _scene
	Engine.time_scale = 1.0
	for action: StringName in InputMap.get_actions():
		Input.action_release(action)
	RoomClient.leave()
	RoomClient.transport_factory = _transport_factory
	RoomClient.start_room = ""
	Screens.start_dev = false
	Music.tracks_source = _music_tracks_source
	Music.stream_factory = _music_stream_factory
	Music.page_visible = true
	Music.stop()
	HackServer.fake_responder = Callable()
	Profile.locales_source = Callable()
	GameState.save_path = RUN_SAVE
	DirAccess.remove_absolute(RUN_SAVE)
	GameState.legacy_save_path = ""
	GameState.reset()


# A scene that a test added to the root and did not free stays in the `fighters` group and keeps
# shooting, so the next script would count it.
func _free_leftover_nodes() -> void:
	for node: Node in _tree.root.get_children():
		if _kept.has(node) or node.is_queued_for_deletion():
			continue
		print("[hook] leftover node freed after %s: %s" % [_last_script, node.name])
		_tree.root.remove_child(node)
		node.queue_free()
