class_name SaveFiles
extends RefCounted
## Save files for the tests (spec 15 D27): a version 4 file with one account, and the reading of
## the current account back in the shape `SaveData.from_json` has (`hacks`, `progress`,
## `revision`), so a test that looked at the old save only changes the call.


## Writes a version 4 file with one account "Player 1" (`a1`). `hacks` is `{id: until}`.
static func write(
	path: String,
	progress: Dictionary = {},
	hacks: Dictionary = {},
	revision: int = 1,
	language: String = "en"
) -> void:
	var typed: Dictionary[String, int] = {}
	for hack_id: String in hacks:
		typed[hack_id] = hacks[hack_id]
	var account: Dictionary = Accounts.entry(
		Accounts.FIRST_ID, Accounts.FIRST_NAME, language, progress, AccountsData.hack_entries(typed)
	)
	write_book(path, AccountsData.book([account] as Array[Dictionary], account["id"], revision))


## Writes a version 4 file with this book.
static func write_book(path: String, book: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(AccountsData.to_json(book))
	file.close()


## The book in the file at `path` (no accounts when it is missing).
static func read_book(path: String, now: int) -> Dictionary:
	return AccountsData.from_json(FileAccess.get_file_as_string(path), now)


## The current account of the file at `path` as `{"hacks": {id: until}, "progress", "revision"}`;
## the hacks and progress are empty when there is no such account.
static func read(path: String, now: int) -> Dictionary:
	var book: Dictionary = read_book(path, now)
	var account: Dictionary = Accounts.find(book["accounts"], book["current"])
	var hacks: Dictionary[String, int] = {}
	for hack: Dictionary in account.get("hacks", []):
		hacks[hack["id"]] = hack["until"]
	return {"hacks": hacks, "progress": account.get("progress", {}), "revision": book["revision"]}
