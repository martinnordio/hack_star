extends GutTest
## The music rules (spec 17 D15, D16; S18, S22, S27, S33): licences, the track lists, the choice of
## the five tracks and when the music plays. Pure rules: no audio and no file.


func _track(id: String, licence: String = "CC0") -> Dictionary:
	return {
		"id": id,
		"title": "Title " + id,
		"author": "Author",
		"licence": licence,
		"source": "https://example.org/" + id,
		"file": id + ".mp3",
	}


func _candidate(id: String, chosen: bool = false, licence: String = "CC0") -> Dictionary:
	var candidate: Dictionary = _track(id, licence)
	candidate["chosen"] = chosen
	return candidate


func _candidates(count: int, chosen: int = 0) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for index: int in count:
		list.append(_candidate("t%d" % index, index < chosen))
	return list


func test_the_allowed_licences() -> void:
	for licence: String in ["CC0", "CC0 1.0", "CC BY 3.0", "CC BY 4.0", "Made for Hack star"]:
		assert_true(MusicLibrary.is_allowed_licence(licence), licence)


func test_the_refused_licences() -> void:
	var refused: Array[String] = [
		"CC BY", "CC BY-NC 4.0", "CC BY-SA 3.0", "CC BY-ND 4.0", "CC BY 5.0", "CC BY 3.0 extra", ""
	]
	for licence: String in refused:
		assert_false(MusicLibrary.is_allowed_licence(licence), "'%s'" % licence)


func test_the_licence_pages() -> void:
	var cc0: String = "https://creativecommons.org/publicdomain/zero/1.0/"
	assert_eq(MusicLibrary.licence_url("CC0"), cc0)
	assert_eq(MusicLibrary.licence_url("CC0 1.0"), cc0)
	assert_eq(MusicLibrary.licence_url("CC BY 3.0"), "https://creativecommons.org/licenses/by/3.0/")
	assert_eq(MusicLibrary.licence_url("CC BY 4.0"), "https://creativecommons.org/licenses/by/4.0/")
	assert_eq(MusicLibrary.licence_url("Made for Hack star"), "")
	assert_eq(MusicLibrary.licence_url("CC BY-NC 4.0"), "")
	assert_eq(MusicLibrary.licence_url(""), "")


func test_parse_tracks_keeps_a_good_track_and_its_credit() -> void:
	var good: Dictionary = _track("good", "CC BY 4.0")
	good["credit"] = "Music by Someone"
	good["extra"] = "left out"
	var tracks: Array[Dictionary] = MusicLibrary.parse_tracks([good, _track("plain")])
	assert_eq(tracks.size(), 2)
	assert_eq(tracks[0]["credit"], "Music by Someone")
	assert_false(tracks[0].has("extra"))
	assert_false(tracks[1].has("credit"))


func test_parse_tracks_leaves_out_what_is_wrong() -> void:
	var bad_file: Dictionary = _track("a")
	bad_file["file"] = "../a.mp3"
	var bad_id: Dictionary = _track("Bad Id")
	var missing: Dictionary = _track("b")
	missing.erase("author")
	var bad_source: Dictionary = _track("c")
	bad_source["source"] = "file:///etc/passwd"
	var bad_licence: Dictionary = _track("d", "CC BY-NC 4.0")
	var wrong_type: Dictionary = _track("e")
	wrong_type["title"] = 5
	var data: Array = [bad_file, bad_id, missing, bad_source, bad_licence, wrong_type, "x", null]
	data.append(_track("ok"))
	data.append(_track("ok"))
	var tracks: Array[Dictionary] = MusicLibrary.parse_tracks(data)
	assert_eq(tracks.size(), 1, "only the good one, once")
	assert_eq(tracks[0]["id"], "ok")
	assert_eq(MusicLibrary.parse_tracks("text").size(), 0)
	assert_eq(MusicLibrary.parse_tracks({"tracks": []}).size(), 0)


func test_parse_tracks_keeps_at_most_ten() -> void:
	var data: Array = []
	for index: int in 12:
		data.append(_track("t%d" % index))
	assert_eq(MusicLibrary.parse_tracks(data).size(), MusicLibrary.MAX_CHOSEN)


func test_parse_candidates_reads_chosen_and_keeps_bad_licences_listed() -> void:
	var data: Dictionary = {
		"tracks": [_candidate("a", true), _track("b"), _candidate("c", false, "CC BY-NC 4.0")]
	}
	var list: Array[Dictionary] = MusicLibrary.parse_candidates(data)
	assert_eq(list.size(), 3)
	assert_true(list[0]["chosen"])
	assert_false(list[1]["chosen"], "no flag is not chosen")
	assert_eq(list[2]["licence"], "CC BY-NC 4.0")
	assert_eq(MusicLibrary.parse_candidates([]).size(), 0)
	assert_eq(MusicLibrary.parse_candidates({"tracks": "x"}).size(), 0)


func test_parse_candidates_keeps_at_most_fifteen() -> void:
	var tracks: Array = []
	for index: int in 17:
		tracks.append(_candidate("t%d" % index))
	var list: Array[Dictionary] = MusicLibrary.parse_candidates({"tracks": tracks})
	assert_eq(list.size(), MusicLibrary.MAX_CANDIDATES)


func test_track_for_gives_the_chosen_the_first_or_nothing() -> void:
	var tracks: Array[Dictionary] = [_track("a"), _track("b")]
	assert_eq(MusicLibrary.track_for(tracks, "b")["id"], "b")
	assert_eq(MusicLibrary.track_for(tracks, "gone")["id"], "a", "the first when it is gone")
	assert_eq(MusicLibrary.track_for(tracks, "")["id"], "a")
	var none: Array[Dictionary] = []
	assert_eq(MusicLibrary.track_for(none, "a"), {})


func test_credit_line_names_the_credit_or_the_author() -> void:
	var track: Dictionary = _track("a", "CC BY 3.0")
	assert_eq(MusicLibrary.credit_line(track), "Title a — Author — CC BY 3.0")
	track["credit"] = "The exact credit"
	assert_eq(MusicLibrary.credit_line(track), "Title a — The exact credit — CC BY 3.0")


func test_choose_and_unchoose() -> void:
	var list: Array[Dictionary] = _candidates(3)
	var chosen: Dictionary = MusicLibrary.choose(list, "t1")
	assert_true(chosen["ok"])
	assert_true(chosen["tracks"][1]["chosen"])
	assert_false(list[1]["chosen"], "the list given is not changed")
	assert_true(MusicLibrary.choose(chosen["tracks"], "t1")["ok"], "twice is fine")
	var back: Dictionary = MusicLibrary.unchoose(chosen["tracks"], "t1")
	assert_true(back["ok"])
	assert_false(back["tracks"][1]["chosen"])


func test_choose_refuses_unknown_bad_licence_and_the_eleventh() -> void:
	var list: Array[Dictionary] = _candidates(12, 10)
	assert_eq(MusicLibrary.choose(list, "nope")["reason"], "unknown")
	assert_eq(MusicLibrary.choose(list, "t10")["reason"], "limit")
	list[10]["licence"] = "CC BY-SA 3.0"
	assert_eq(MusicLibrary.choose(list, "t10")["reason"], "licence")
	assert_false(MusicLibrary.choose(list, "t10")["ok"])
	assert_eq(MusicLibrary.unchoose(list, "nope")["reason"], "unknown")


func test_a_chosen_track_cannot_be_removed() -> void:
	var list: Array[Dictionary] = _candidates(3, 1)
	var refused: Dictionary = MusicLibrary.remove(list, "t0")
	assert_false(refused["ok"])
	assert_eq(refused["reason"], "chosen")
	assert_eq(refused["tracks"].size(), 3)
	var removed: Dictionary = MusicLibrary.remove(list, "t2")
	assert_true(removed["ok"])
	assert_eq(removed["tracks"].size(), 2)
	assert_eq(list.size(), 3, "the list given is not changed")
	assert_eq(MusicLibrary.remove(list, "nope")["reason"], "unknown")


func test_shipped_is_the_chosen_without_the_flag() -> void:
	var tracks: Array[Dictionary] = MusicLibrary.shipped(_candidates(4, 2))
	assert_eq(tracks.size(), 2)
	assert_false(tracks[0].has("chosen"))
	assert_eq(tracks[1]["id"], "t1")


func test_should_play_needs_all_four() -> void:
	for bits: int in 16:
		var on: bool = bits & 1 != 0
		var present: bool = bits & 2 != 0
		var in_match: bool = bits & 4 != 0
		var visible: bool = bits & 8 != 0
		assert_eq(
			MusicLibrary.should_play(on, present, in_match, visible),
			bits == 15,
			"on %s tracks %s match %s page %s" % [on, present, in_match, visible]
		)
