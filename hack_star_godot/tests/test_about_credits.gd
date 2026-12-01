extends GutTest
## The credit lines of the About panel (spec 17 Step 13, D18; S23): pure rules, fake tracks only.

const SOURCE: String = "https://example.org/song"


func _track(id: String, licence: String, credit: String = "") -> Dictionary:
	var track: Dictionary = {
		"id": id,
		"title": "Song " + id,
		"author": "Author " + id,
		"licence": licence,
		"source": SOURCE + "/" + id,
		"file": id + ".mp3",
	}
	if not credit.is_empty():
		track["credit"] = credit
	return track


func test_a_track_with_a_credit_shows_the_credit_and_not_the_author() -> void:
	var lines: Array[Dictionary] = AboutCredits.lines(
		[_track("one", "CC BY 4.0", "Jane Doe (jane.example)")]
	)
	assert_eq(lines.size(), 1)
	assert_eq(lines[0]["credit"], "Jane Doe (jane.example)")
	assert_eq(lines[0]["title"], "Song one")
	assert_eq(lines[0]["source"], SOURCE + "/one")
	assert_eq(lines[0]["licence"], "CC BY 4.0")
	assert_eq(lines[0]["licence_url"], "https://creativecommons.org/licenses/by/4.0/")


func test_a_track_without_a_credit_shows_its_author() -> void:
	var lines: Array[Dictionary] = AboutCredits.lines([_track("two", "CC BY 3.0")])
	assert_eq(lines[0]["credit"], "Author two")
	assert_eq(lines[0]["licence_url"], "https://creativecommons.org/licenses/by/3.0/")


func test_a_cc0_track_links_the_cc0_page() -> void:
	var lines: Array[Dictionary] = AboutCredits.lines([_track("zero", "CC0")])
	assert_eq(lines[0]["licence_url"], "https://creativecommons.org/publicdomain/zero/1.0/")


func test_a_track_made_for_the_game_has_no_licence_link() -> void:
	var lines: Array[Dictionary] = AboutCredits.lines([_track("own", "Made for Hack star")])
	assert_eq(lines.size(), 1)
	assert_eq(lines[0]["licence_url"], "")
	assert_false(AboutCredits.bbcode(lines).contains("[url=https://creativecommons"))


func test_a_bad_track_is_not_listed() -> void:
	var bad_licence: Dictionary = _track("nc", "CC BY-NC 4.0")
	var bad_file: Dictionary = _track("file", "CC0")
	bad_file["file"] = "..\\x.mp3"
	var no_source: Dictionary = _track("nosource", "CC0")
	no_source["source"] = "not a link"
	var lines: Array[Dictionary] = AboutCredits.lines(
		[bad_licence, bad_file, no_source, _track("good", "CC0")]
	)
	assert_eq(lines.size(), 1)
	assert_eq(lines[0]["title"], "Song good")
	assert_eq(AboutCredits.lines([]).size(), 0)


func test_the_bbcode_links_the_source_and_the_licence() -> void:
	var lines: Array[Dictionary] = AboutCredits.lines(
		[_track("one", "CC BY 4.0", "Jane Doe"), _track("two", "CC0")]
	)
	var code: String = AboutCredits.bbcode(lines)
	assert_true(code.contains("[url=%s/one]Song one[/url]" % SOURCE), code)
	assert_true(
		code.contains("[url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]"), code
	)
	assert_true(code.contains("Jane Doe"), code)
	assert_true(code.contains("[url=%s/two]Song two[/url]" % SOURCE), code)
	assert_true(
		code.contains("[url=https://creativecommons.org/publicdomain/zero/1.0/]CC0[/url]"), code
	)
	assert_eq(code.split("\n").size(), 2, "one line per track")
	assert_eq(AboutCredits.bbcode([] as Array[Dictionary]), "")


func test_a_bracket_in_a_text_cannot_open_a_tag() -> void:
	var track: Dictionary = _track("tricky", "CC0")
	track["title"] = "[b]Loud[/b]"
	var code: String = AboutCredits.bbcode(AboutCredits.lines([track]))
	assert_false(code.contains("[b]"), code)
	assert_true(code.contains("[lb]b]Loud"), code)


func test_the_version_is_the_one_of_the_project() -> void:
	assert_eq(AboutCredits.version(), "0.17.0")
	assert_eq(
		AboutCredits.version(), str(ProjectSettings.get_setting("application/config/version"))
	)
