extends GutTest
## The request text for the AI assistant (spec 17 D21; S21, S22, S28).


func _candidate(id: String) -> Dictionary:
	return {
		"id": id,
		"title": "Title " + id,
		"author": "Author " + id,
		"licence": "CC0",
		"source": "https://example.org/" + id,
		"file": id + ".mp3",
		"chosen": false,
	}


func _many(count: int) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for index: int in count:
		list.append(_candidate("t%d" % index))
	return list


func test_it_names_the_three_moods_and_forbids_imitation() -> void:
	var text: String = MusicRequest.text(_many(0))
	assert_string_contains(text, "big-drum anthemic pop-rock")
	assert_string_contains(text, "funky dance groove")
	assert_string_contains(text, "arcade or chiptune")
	assert_string_contains(text, "no track may imitate a specific artist or song")


func test_it_names_the_allowed_licences_and_the_excluded_ones() -> void:
	var text: String = MusicRequest.text(_many(0))
	assert_string_contains(text, "made for the project")
	assert_string_contains(text, "CC0")
	assert_string_contains(text, "CC BY with its version")
	assert_string_contains(text, "NC")
	assert_string_contains(text, "ND")
	assert_string_contains(text, "SA")
	assert_string_contains(text, "copy or sample")


func test_it_says_the_limit_and_how_many_are_still_free() -> void:
	assert_string_contains(MusicRequest.text(_many(4)), "At most 15 candidates in total")
	assert_string_contains(MusicRequest.text(_many(4)), "There are 4 now, so up to 11 more")
	assert_string_contains(MusicRequest.text(_many(0)), "up to 15 more")
	assert_string_contains(MusicRequest.text(_many(15)), "the list is full")


func test_it_lists_the_existing_titles() -> void:
	var text: String = MusicRequest.text(_many(2))
	assert_string_contains(text, "- Title t0 (Author t0)")
	assert_string_contains(text, "- Title t1 (Author t1)")
	assert_string_contains(MusicRequest.text(_many(0)), "none yet")


func test_it_lists_the_fields_to_record() -> void:
	var text: String = MusicRequest.text(_many(1))
	for field: String in ["title", "author", "source link", "licence with its version", "credit"]:
		assert_string_contains(text, field)


func test_the_same_candidates_give_the_same_text() -> void:
	assert_eq(MusicRequest.text(_many(3)), MusicRequest.text(_many(3)))
