extends GutTest
## The device block of the save (spec 17 D11, S18, S24): `DeviceSettings` and its place in the
## accounts file (`AccountsData`, version 4).

const NOW: int = 1_764_000_000


func test_the_defaults_are_music_on_no_track_developer_off() -> void:
	var device: Dictionary = DeviceSettings.defaults()
	assert_true(device["music"]["on"])
	assert_eq(device["music"]["track"], "")
	assert_false(device["developer"])
	assert_eq(device["rev"], 0)


func test_read_keeps_valid_fields() -> void:
	var saved: Dictionary = {
		"music": {"on": false, "track": "funked-up-2"}, "developer": true, "rev": 7.0
	}
	var device: Dictionary = DeviceSettings.read(saved)
	assert_false(device["music"]["on"])
	assert_eq(device["music"]["track"], "funked-up-2")
	assert_true(device["developer"])
	assert_eq(device["rev"], 7)


func test_read_of_a_value_that_is_no_dictionary_gives_the_defaults() -> void:
	for saved: Variant in [null, "text", 5, [1], true]:
		assert_eq(DeviceSettings.read(saved), DeviceSettings.defaults())


func test_a_wrong_field_is_the_default_of_that_field_only() -> void:
	var wrong_on: Dictionary = DeviceSettings.read(
		{"music": {"on": "yes", "track": "abc"}, "developer": true, "rev": 3}
	)
	assert_true(wrong_on["music"]["on"])
	assert_eq(wrong_on["music"]["track"], "abc")
	assert_true(wrong_on["developer"])
	assert_eq(wrong_on["rev"], 3)
	var wrong_developer: Dictionary = DeviceSettings.read(
		{"music": {"on": false, "track": "abc"}, "developer": 1, "rev": 3}
	)
	assert_false(wrong_developer["developer"])
	assert_false(wrong_developer["music"]["on"])
	var wrong_music: Dictionary = DeviceSettings.read({"music": 5, "developer": true, "rev": 3})
	assert_eq(wrong_music["music"], DeviceSettings.defaults()["music"])
	assert_true(wrong_music["developer"])


func test_a_bad_track_is_empty_and_the_rest_stays() -> void:
	for track: Variant in ["two words", "A", "a_b", "x".repeat(41), 5, null, "é"]:
		var device: Dictionary = DeviceSettings.read(
			{"music": {"on": false, "track": track}, "rev": 2}
		)
		assert_eq(device["music"]["track"], "", "track %s" % [track])
		assert_false(device["music"]["on"])
		assert_eq(device["rev"], 2)
	var longest: Dictionary = DeviceSettings.read({"music": {"track": "x".repeat(40)}})
	assert_eq(longest["music"]["track"].length(), 40)


func test_a_bad_rev_is_zero() -> void:
	for rev: Variant in [-1, -1.0, 2.5, "3", null, INF, 1e20]:
		var device: Dictionary = DeviceSettings.read({"developer": true, "rev": rev})
		assert_eq(device["rev"], 0, "rev %s" % [rev])
		assert_true(device["developer"])


func test_an_unknown_key_is_ignored() -> void:
	var device: Dictionary = DeviceSettings.read({"volume": 3, "rev": 1})
	assert_false(device.has("volume"))
	assert_eq(device["rev"], 1)


func test_with_music_changes_one_field_and_raises_rev() -> void:
	var start: Dictionary = DeviceSettings.with_developer(DeviceSettings.defaults(), true)
	var changed: Dictionary = DeviceSettings.with_music(start, false, "battle-theme-a")
	assert_false(changed["music"]["on"])
	assert_eq(changed["music"]["track"], "battle-theme-a")
	assert_true(changed["developer"])
	assert_eq(changed["rev"], 2)
	assert_eq(start["rev"], 1, "the argument is not changed")
	assert_true(start["music"]["on"])


func test_with_developer_changes_one_field_and_raises_rev() -> void:
	var start: Dictionary = DeviceSettings.with_music(DeviceSettings.defaults(), false, "abc")
	var changed: Dictionary = DeviceSettings.with_developer(start, true)
	assert_true(changed["developer"])
	assert_false(changed["music"]["on"])
	assert_eq(changed["music"]["track"], "abc")
	assert_eq(changed["rev"], 2)
	assert_false(start["developer"])


func test_merge_takes_the_higher_rev_and_this_tab_on_a_tie() -> void:
	var local: Dictionary = DeviceSettings.with_developer(DeviceSettings.defaults(), true)
	var newer: Dictionary = DeviceSettings.with_music(local, false, "abc")
	assert_eq(DeviceSettings.merge(local, newer), newer)
	assert_eq(DeviceSettings.merge(newer, local), newer)
	var tie: Dictionary = DeviceSettings.with_music(DeviceSettings.defaults(), false, "other")
	var same_rev: Dictionary = DeviceSettings.with_developer(DeviceSettings.defaults(), true)
	assert_eq(tie["rev"], same_rev["rev"])
	assert_eq(DeviceSettings.merge(tie, same_rev), tie)
	assert_eq(DeviceSettings.merge(same_rev, tie), same_rev)


func test_merge_does_not_change_its_arguments() -> void:
	var local: Dictionary = DeviceSettings.defaults()
	var stored: Dictionary = DeviceSettings.with_music(local, false, "abc")
	var joined: Dictionary = DeviceSettings.merge(local, stored)
	joined["music"]["on"] = true
	assert_false(stored["music"]["on"])


func test_a_book_without_device_reads_with_the_defaults_and_keeps_the_accounts() -> void:
	var text: String = (
		'{"version": 4, "revision": 3, "current": "a1", "accounts": [{"id": "a1", '
		+ '"name": "Mia", "language": "de", "hacks": [], "progress": {}}]}'
	)
	var book: Dictionary = AccountsData.from_json(text, NOW)
	assert_eq(book["device"], DeviceSettings.defaults())
	assert_eq(book["accounts"].size(), 1)
	assert_eq(book["accounts"][0]["name"], "Mia")
	assert_eq(book["accounts"][0]["language"], "de")
	assert_eq(book["revision"], 3)


func test_the_device_block_is_written_and_read_back_equal() -> void:
	var device: Dictionary = DeviceSettings.with_music(DeviceSettings.defaults(), false, "abc")
	device = DeviceSettings.with_developer(device, true)
	var account: Dictionary = Accounts.entry("a1", "Mia", "en", Progress.sample())
	var book: Dictionary = AccountsData.book([account] as Array[Dictionary], "a1", 4, device)
	var read: Dictionary = AccountsData.from_json(AccountsData.to_json(book), NOW)
	assert_eq(read["device"], device)
	assert_eq(JSON.parse_string(AccountsData.to_json(book))["version"], 4.0)


func test_a_broken_device_block_does_not_drop_the_accounts() -> void:
	var text: String = (
		'{"version": 4, "revision": 1, "current": "a1", "device": 5, "accounts": [{"id": "a1", '
		+ '"name": "Mia", "language": "en", "hacks": [], "progress": {}}]}'
	)
	var book: Dictionary = AccountsData.from_json(text, NOW)
	assert_eq(book["device"], DeviceSettings.defaults())
	assert_eq(book["accounts"].size(), 1)


func test_book_merge_joins_the_device_blocks() -> void:
	var account: Dictionary = Accounts.entry("a1", "Mia", "en", Progress.sample())
	var accounts: Array[Dictionary] = [account]
	var newer: Dictionary = DeviceSettings.with_developer(DeviceSettings.defaults(), true)
	var local: Dictionary = AccountsData.book(accounts, "a1", 1)
	var stored: Dictionary = AccountsData.book(accounts, "a1", 2, newer)
	assert_eq(AccountsData.merge(local, stored, 0, "a1")["device"], newer)
	assert_eq(AccountsData.merge(stored, local, 0, "a1")["device"], newer)


func test_a_legacy_save_gives_the_defaults() -> void:
	var text: String = '{"version": 2, "hacks": ["power22"], "progress": {}}'
	var book: Dictionary = AccountsData.from_legacy(text, NOW, "en")
	assert_eq(book["device"], DeviceSettings.defaults())
