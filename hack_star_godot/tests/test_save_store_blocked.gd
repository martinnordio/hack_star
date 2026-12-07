extends GutTest
## A save the browser refuses (spec 17 S15, D12): the store says so, `GameState.save()` keeps it and
## emits `save_failed`.

const TEST_SAVE: String = "user://test/save_store_blocked.json"

var _player_save_path: String = ""


## A web store whose item cannot be written (private browsing, a full quota).
class BlockedStore:
	extends SaveStore

	var attempts: int = 0

	func _init(file_path: String) -> void:
		super(file_path, true, SaveStore.ACCOUNTS_KEY)

	func _get_item(_item_key: String) -> Variant:
		return null

	func _set_item(_item_key: String, _text: String) -> bool:
		attempts += 1
		return false


## A web store that works.
class WorkingStore:
	extends SaveStore

	var items: Dictionary = {}

	func _init(file_path: String) -> void:
		super(file_path, true, SaveStore.ACCOUNTS_KEY)

	func _get_item(item_key: String) -> Variant:
		return items.get(item_key)

	func _set_item(item_key: String, text: String) -> bool:
		items[item_key] = text
		return true


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.reset()
	GameState.save_path = TEST_SAVE
	SaveGuard.reset()


func after_each() -> void:
	SaveGuard.reset()
	GameState.reset()
	GameState.save_path = _player_save_path


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)


func test_a_store_that_cannot_write_says_so() -> void:
	var store: BlockedStore = BlockedStore.new(TEST_SAVE)
	assert_false(store.write("text"))
	assert_eq(store.attempts, 1)


func test_a_working_store_says_so() -> void:
	assert_true(WorkingStore.new(TEST_SAVE).write("text"))


func test_a_file_store_still_writes_in_a_desktop_run() -> void:
	var store: SaveStore = SaveStore.new(TEST_SAVE)
	assert_true(store.write("text"))
	assert_eq(store.read(), "text")


func test_a_blocked_save_sets_save_blocked_and_emits_save_failed() -> void:
	GameState.store_override = BlockedStore.new(TEST_SAVE)
	watch_signals(GameState)
	GameState.save()
	assert_true(GameState.save_blocked)
	assert_signal_emit_count(GameState, "save_failed", 1)
	GameState.save()
	assert_signal_emit_count(GameState, "save_failed", 2, "once per save")


func test_a_working_save_emits_nothing_and_clears_save_blocked() -> void:
	GameState.store_override = BlockedStore.new(TEST_SAVE)
	GameState.save()
	assert_true(GameState.save_blocked)
	GameState.store_override = WorkingStore.new(TEST_SAVE)
	watch_signals(GameState)
	GameState.save()
	assert_false(GameState.save_blocked)
	assert_signal_not_emitted(GameState, "save_failed")


func test_a_normal_save_is_not_blocked() -> void:
	watch_signals(GameState)
	GameState.save()
	assert_false(GameState.save_blocked)
	assert_signal_not_emitted(GameState, "save_failed")
	assert_true(FileAccess.file_exists(TEST_SAVE))


func test_reset_forgets_the_blocked_state_and_the_test_store() -> void:
	GameState.store_override = BlockedStore.new(TEST_SAVE)
	GameState.save()
	GameState.reset()
	assert_false(GameState.save_blocked)
	assert_null(GameState.store_override)
