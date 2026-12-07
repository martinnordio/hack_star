extends GutTest
## The QR page and the world-coin codes (spec 18, Step 15; S18, D11): the ten codes with their
## amounts show after the password without the server, then the server's hack rows follow.

const QR_PAGE: PackedScene = preload("res://scenes/qr_page.tscn")
const SAVE_FOLDER: String = "user://test"
const WORLD_ROWS_PATH: String = "Margin/Column/Scroll/Content/WorldRows"
const ROWS_PATH: String = "Margin/Column/Scroll/Content/Rows"
const MESSAGE_PATH: String = "Margin/Column/Scroll/Content/Message"
const LIST_BODY: String = (
	'[{"id": "infinite_credits", "code": "INFINITY", "name": "Unlimited credits"},'
	+ '{"id": "creator", "code": "CREATOR", "name": "Creator"}]'
)


func after_each() -> void:
	HackServer.fake_responder = Callable()
	Profile.set_language("en")
	for entry: Dictionary in WorldCoinCodes.CODES:
		DirAccess.remove_absolute(SAVE_FOLDER.path_join("hack-%s.png" % entry["code"].to_lower()))


func _answer(status: int, body: String) -> void:
	HackServer.fake_responder = func(_method: String, _url: String, _sent: String) -> Dictionary:
		return {"status": status, "body": body}


func _open_page() -> Control:
	var page: Control = autofree(QR_PAGE.instantiate())
	page.save_folder = SAVE_FOLDER
	add_child(page)
	return page


func test_the_ten_codes_show_at_once_after_the_password_with_their_amounts() -> void:
	_answer(200, LIST_BODY)
	var page: Control = _open_page()
	assert_eq(page.get_node(WORLD_ROWS_PATH).get_child_count(), 0, "none before the password")
	page.submit_password(QrPassword.PASSWORD)
	var rows: Node = page.get_node(WORLD_ROWS_PATH)
	assert_eq(rows.get_child_count(), 10, "no waiting for the server")
	for entry: Dictionary in WorldCoinCodes.CODES:
		var row: Node = rows.get_node(entry["code"])
		assert_eq(row.get_node("Column/Name").text, "%d world coins" % entry["coins"])
		assert_eq(row.get_node("Column/Code").text, entry["code"])
		var picture: TextureRect = row.get_node("Column/Picture")
		var link: String = Hacks.link(QrPage.game_address(), entry["code"])
		var side: int = (QrCode.size_for_version(QrCode.version_for(link)) + 8) * 8
		assert_eq(picture.texture.get_size(), Vector2(side, side))
		assert_gte(picture.custom_minimum_size.x, 300.0, "large enough to scan")
		assert_false(row.get_node("Column/Description").visible)
	await wait_process_frames(2)
	assert_eq(page.get_node(ROWS_PATH).get_child_count(), 2, "the server's rows follow")


func test_a_wrong_password_shows_no_world_coin_code() -> void:
	var page: Control = _open_page()
	assert_false(page.submit_password("wrong"))
	assert_eq(page.get_node(WORLD_ROWS_PATH).get_child_count(), 0)


func test_without_the_server_the_world_coin_rows_and_the_message_show() -> void:
	_answer(0, "")
	var page: Control = _open_page()
	page.submit_password(QrPassword.PASSWORD)
	await wait_process_frames(2)
	assert_eq(page.get_node(WORLD_ROWS_PATH).get_child_count(), 10)
	assert_eq(page.get_node(ROWS_PATH).get_child_count(), 0)
	assert_eq(page.get_node(MESSAGE_PATH).text, "Can't reach the hack server. Try again later.")


func test_save_image_of_a_world_coin_code_writes_its_qr_png() -> void:
	_answer(0, "")
	var page: Control = _open_page()
	page.submit_password(QrPassword.PASSWORD)
	var code: String = WorldCoinCodes.CODES[5]["code"]
	var save: Button = page.get_node(WORLD_ROWS_PATH + "/%s/Column/SaveButton" % code)
	save.pressed.emit()
	var path: String = SAVE_FOLDER.path_join("hack-%s.png" % code.to_lower())
	assert_true(FileAccess.file_exists(path), "the PNG is written")
	var saved: Image = Image.load_from_file(path)
	var expected: Image = QrImage.image_for(Hacks.link(QrPage.game_address(), code))
	assert_eq(saved.get_data(), expected.get_data())
	var note: Label = page.get_node(WORLD_ROWS_PATH + "/%s/Column/Saved" % code)
	assert_true(note.visible)
	assert_string_contains(note.text, "hack-%s.png" % code.to_lower())


func test_the_world_coin_rows_follow_the_language() -> void:
	_answer(0, "")
	var page: Control = _open_page()
	page.submit_password(QrPassword.PASSWORD)
	var code: String = WorldCoinCodes.CODES[0]["code"]
	var name: Label = page.get_node(WORLD_ROWS_PATH + "/%s/Column/Name" % code)
	var title: Label = page.get_node("Margin/Column/Scroll/Content/WorldTitle")
	assert_eq(title.text, "World-coin codes")
	Profile.set_language("de")
	assert_eq(name.text, "500 Weltmünzen")
	assert_eq(title.text, "Weltmünzen-Codes")
	Profile.set_language("it")
	assert_eq(name.text, "500 monete mondo")
