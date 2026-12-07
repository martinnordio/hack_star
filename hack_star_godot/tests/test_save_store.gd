extends GutTest
## The save store and its key (spec 15 D6): the accounts live under their own web key and never
## see the old save, and the old key works as before.

const TEST_SAVE: String = "user://test/save_store.json"


## Web stores that share one `localStorage`.
class SharedStore:
	extends SaveStore

	var items: Dictionary

	func _init(file_path: String, shared: Dictionary, web_key: String = SaveStore.WEB_KEY) -> void:
		super(file_path, true, web_key)
		items = shared

	func _get_item(item_key: String) -> Variant:
		return items.get(item_key)

	func _set_item(item_key: String, text: String) -> bool:
		items[item_key] = text
		return true


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)


func test_two_keys_do_not_see_each_other() -> void:
	var items: Dictionary = {}
	var old: SharedStore = SharedStore.new(TEST_SAVE, items)
	var accounts: SharedStore = SharedStore.new(
		"user://test/save_store_accounts.json", items, SaveStore.ACCOUNTS_KEY
	)
	assert_true(old.write("old"))
	assert_eq(accounts.read(), "", "nothing under the accounts key yet")
	assert_true(accounts.write("accounts"))
	assert_eq(old.read(), "old")
	assert_eq(accounts.read(), "accounts")
	assert_eq_deep(items, {"hack_star_save": "old", "hack_star_accounts": "accounts"})


func test_the_old_key_is_the_default() -> void:
	assert_eq(SaveStore.WEB_KEY, "hack_star_save")
	assert_eq(SaveStore.ACCOUNTS_KEY, "hack_star_accounts")
	assert_eq(SaveStore.new(TEST_SAVE).key, SaveStore.WEB_KEY)
	assert_eq(SaveStore.new(TEST_SAVE, false, SaveStore.ACCOUNTS_KEY).key, "hack_star_accounts")
	assert_eq(SaveStore.for_this_platform(TEST_SAVE).key, SaveStore.WEB_KEY)
	assert_eq(
		SaveStore.for_this_platform(TEST_SAVE, SaveStore.ACCOUNTS_KEY).key, "hack_star_accounts"
	)


func test_the_accounts_store_copies_its_own_file_to_its_key() -> void:
	var items: Dictionary = {}
	var file: FileAccess = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_string("file")
	file.close()
	var accounts: SharedStore = SharedStore.new(TEST_SAVE, items, SaveStore.ACCOUNTS_KEY)
	assert_eq(accounts.read(), "file")
	assert_eq_deep(items, {"hack_star_accounts": "file"})
