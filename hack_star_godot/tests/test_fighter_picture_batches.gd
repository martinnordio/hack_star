extends GutTest
## `FighterPictures.batches`: the pictures of the Shop are rendered in rounds of `BATCH` stages
## (spec 15 D26), so many skins never put that many 3D views into one frame.


func _pairs(count: int) -> Array[PackedStringArray]:
	var pairs: Array[PackedStringArray] = []
	for index: int in count:
		pairs.append(PackedStringArray(["fighter%d" % index, "default"]))
	return pairs


func test_the_batch_is_twelve_stages() -> void:
	assert_eq(FighterPictures.BATCH, 12)


func test_57_pictures_are_cut_into_five_rounds_in_order() -> void:
	var rounds: Array[Array] = FighterPictures.batches(_pairs(57), FighterPictures.BATCH)
	assert_eq(rounds.size(), 5)
	for index: int in 4:
		assert_eq(rounds[index].size(), 12)
	assert_eq(rounds[4].size(), 9)
	assert_eq(rounds[0][0][0], "fighter0")
	assert_eq(rounds[1][0][0], "fighter12")
	assert_eq(rounds[4][8][0], "fighter56")


func test_an_exact_multiple_has_no_empty_round_and_nothing_gives_no_round() -> void:
	assert_eq(FighterPictures.batches(_pairs(24), 12).size(), 2)
	assert_eq(FighterPictures.batches(_pairs(12), 12).size(), 1)
	assert_eq(FighterPictures.batches(_pairs(1), 12).size(), 1)
	assert_eq(FighterPictures.batches(_pairs(0), 12).size(), 0)


func test_a_size_below_one_still_makes_progress() -> void:
	assert_eq(FighterPictures.batches(_pairs(3), 0).size(), 3)
	assert_eq(FighterPictures.batches(_pairs(3), -5).size(), 3)


func test_the_shop_and_the_fighter_screen_still_ask_for_their_pictures_headless() -> void:
	var host: Node = Node.new()
	add_child_autofree(host)
	await FighterPictures.ensure_shop(host)
	await FighterPictures.ensure_skins(host, "blaze")
	assert_eq(host.get_child_count(), 0, "a headless run draws nothing and leaves no stage")
