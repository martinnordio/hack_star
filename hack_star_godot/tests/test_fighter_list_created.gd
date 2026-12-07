extends GutTest
## Created fighters in the fighter list (spec 15 Step 11, D13, D14, D18; S7 as replaced by S32, S10
## as replaced by S29, S26, S29, S31, S32, S33, S37, S39, S40): the place of their cards, the
## Create card, the lock of an extra that waits for CREATOR, and the five sizes. Headless, so the
## layout is checked with rectangles instead of a screenshot.

const LIST: PackedScene = preload("res://scenes/fighter_list.tscn")
const GRID_PATH: String = "Margin/Column/Scroll/Grid"
const TEST_SAVE: String = "user://test/fighter_list_created.json"
const START: int = 1_764_000_000
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _now: int = START
var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	_now = START
	GameState.clock = func() -> int: return _now
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _look(type: String = "thrower") -> Dictionary:
	return CreatedFighters.default_look(type)


func _create(fighter_name: String = "Zap", type: String = "thrower") -> String:
	var result: Dictionary = Profile.create_fighter(fighter_name, _look(type))
	assert_true(result["ok"], "created %s" % fighter_name)
	return result["id"]


func _show_list() -> Control:
	var screen: Control = autofree(LIST.instantiate())
	add_child(screen)
	return screen


func _grid(screen: Control) -> GridContainer:
	return screen.get_node(GRID_PATH)


func _card(screen: Control, fighter_id: String) -> FighterCard:
	return _grid(screen).get_node(fighter_id.capitalize())


func _create_card(screen: Control) -> CreateCard:
	return _grid(screen).get_node("CreateCard")


# The ids of the visible cards in order; "+" stands for the Create card.
func _order(screen: Control) -> Array[String]:
	var ids: Array[String] = []
	for child: Node in _grid(screen).get_children():
		if child is FighterCard:
			ids.append((child as FighterCard).fighter_id)
		elif child is CreateCard and (child as CreateCard).visible:
			ids.append("+")
	return ids


func _unlocked_catalogue_count() -> int:
	var count: int = 0
	for fighter_id: String in Fighters.ids():
		if GameState.is_unlocked(fighter_id):
			count += 1
	return count


func test_with_three_unlocked_fighters_the_created_card_is_the_fourth() -> void:
	GameState.unlocked.assign(["blaze", "rocko", "turbo"] as Array[String])
	var id: String = _create()
	var screen: Control = _show_list()
	var order: Array[String] = _order(screen)
	assert_eq(order[3], id, "right after the last unlocked fighter")
	assert_eq(order.slice(0, 3), ["blaze", "rocko", "turbo"] as Array[String])


func test_the_create_card_is_there_with_no_created_fighter_and_gone_with_one() -> void:
	var screen: Control = _show_list()
	assert_true(_create_card(screen).visible, "a new account sees it")
	assert_eq(_order(screen)[_unlocked_catalogue_count()], "+", "before the locked fighters")
	_create()
	await wait_process_frames(1)
	assert_false(_create_card(screen).visible, "one fighter without CREATOR is the limit (S32)")
	assert_does_not_have(_order(screen), "+")


func test_a_new_fighter_shows_at_once_without_a_reload() -> void:
	var screen: Control = _show_list()
	assert_false(_grid(screen).has_node("Custom"))
	var id: String = _create("Zap")
	await wait_process_frames(1)
	assert_eq(id, "custom")
	var card: FighterCard = _card(screen, id)
	assert_eq(card.get_node("Column/NameLabel").text, "Zap")
	assert_eq(card.get_node("Column/RarityLabel").text, "Epic")
	assert_eq(card.get_node("Column/TypeLabel").text, FighterTypes.name_of("thrower"))
	assert_eq(_order(screen)[_unlocked_catalogue_count()], id)


func test_creator_brings_the_create_card_back_and_15_fighters_remove_it() -> void:
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.activate_hack(Hacks.CREATOR)
	var screen: Control = _show_list()
	_create("One")
	await wait_process_frames(1)
	assert_true(_create_card(screen).visible, "with CREATOR the card stays (S33)")
	for n: int in range(2, CreatedFighters.MAX_CREATED + 1):
		_create("F%d" % n)
	await wait_process_frames(1)
	assert_eq(GameState.created.size(), 15)
	assert_false(_create_card(screen).visible, "at 15 it is gone (S37)")
	var order: Array[String] = _order(screen)
	assert_eq(
		order.slice(_unlocked_catalogue_count(), _unlocked_catalogue_count() + 3),
		["custom", "custom-2", "custom-3"] as Array[String],
		"the extras in creation order"
	)
	assert_eq(_card(screen, "custom-15").fighter_id, "custom-15")


func test_a_usable_created_card_has_no_lock_and_the_locked_fighters_still_have_one() -> void:
	_create()
	var screen: Control = _show_list()
	var card: FighterCard = _card(screen, "custom")
	assert_false(card.get_node("Column/Backdrop/LockIcon").visible, "no lock icon")
	assert_false(card.get_node("Column/LockChip").visible, "no lock chip")
	assert_eq(card.backdrop_color(), Rarity.color("Epic"))
	assert_false(card.is_picture_grey())
	var trophies: IconChip = card.get_node("Column/Stats/TrophiesChip")
	assert_eq(trophies.text, "0")
	GameState.trophies["custom"] = 1250
	GameState.progress_changed.emit()
	assert_true(card.get_node("Column/PrestigeBadge").visible, "Prestige works")
	for fighter_id: String in ["frosty", "luna", "pixel"]:
		assert_true(_card(screen, fighter_id).get_node("Column/LockChip").visible, fighter_id)


func test_creator_ending_makes_the_extra_inactive_and_the_first_stays() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	_create("One")
	_create("Two", "tank")
	var screen: Control = _show_list()
	assert_false(_card(screen, "custom-2").get_node("Column/LockChip").visible, "active now")
	_now += Hacks.TIMED_SECONDS + 1
	assert_true(GameState.expire_hacks())
	await wait_process_frames(1)
	var extra: FighterCard = _card(screen, "custom-2")
	assert_true(extra.get_node("Column/LockChip").visible, "the extra waits for CREATOR")
	assert_eq(extra.get_node("Column/LockChip").text, "Enter CREATOR to use it")
	assert_true(extra.get_node("Column/Backdrop/LockIcon").visible)
	assert_eq(extra.backdrop_color(), FighterCard.LOCKED_BACKDROP)
	assert_false(GameState.is_unlocked("custom-2"))
	assert_false(GameState.select("custom-2", Fighters.DEFAULT_SKIN), "not selectable")
	assert_eq(extra.get_node("Column/Stats/PowerChip").text, "1 / 11", "power stays")
	var first: FighterCard = _card(screen, "custom")
	assert_false(first.get_node("Column/LockChip").visible, "the first stays (S40)")
	assert_true(GameState.is_unlocked("custom"))
	assert_false(_create_card(screen).visible, "no Create card without CREATOR")
	GameState.activate_hack(Hacks.CREATOR)
	GameState.progress_changed.emit()
	await wait_process_frames(1)
	assert_false(_card(screen, "custom-2").get_node("Column/LockChip").visible, "back again")
	assert_true(_create_card(screen).visible, "and the Create card with it")


func test_an_inactive_card_says_so_in_the_other_languages() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	_create("One")
	_create("Two")
	_now += Hacks.TIMED_SECONDS + 1
	GameState.expire_hacks()
	var screen: Control = _show_list()
	var chip: IconChip = _card(screen, "custom-2").get_node("Column/LockChip")
	assert_eq(chip.text, Strings.in_language("en", "creator.enterCreator"))
	for language: String in ["de", "gsw", "es", "it"]:
		assert_ne(
			Strings.in_language(language, "creator.enterCreator"),
			Strings.in_language("en", "creator.enterCreator"),
			language
		)
	Profile.set_language("de")
	GameState.progress_changed.emit()
	assert_eq(chip.text, Strings.in_language("de", "creator.enterCreator"))
	Profile.set_language("en")


func test_clicking_the_create_card_opens_the_creator_in_create_mode() -> void:
	GameState.viewed_fighter = "blaze"
	var opened: Dictionary = await UiInput.open(self, LIST)
	var screen: Control = opened["screen"]
	var button: Control = _create_card(screen).get_node("OpenButton")
	(screen.get_node("Margin/Column/Scroll") as ScrollContainer).ensure_control_visible(
		_create_card(screen)
	)
	await wait_process_frames(2)
	UiInput.touch(opened["viewport"], button)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.CREATOR)
	assert_eq(GameState.viewed_fighter, "", "an empty fighter means create")
	await UiInput.close(self, shown)


func test_clicking_a_created_card_opens_its_fighter_screen() -> void:
	var id: String = _create()
	var opened: Dictionary = await UiInput.open(self, LIST)
	var screen: Control = opened["screen"]
	var card: FighterCard = _card(screen, id)
	(screen.get_node("Margin/Column/Scroll") as ScrollContainer).ensure_control_visible(card)
	await wait_process_frames(2)
	UiInput.click(opened["viewport"], card.get_node("OpenButton"))
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.FIGHTER)
	assert_eq(GameState.viewed_fighter, id)
	await UiInput.close(self, shown)


func test_a_changed_fighter_loses_its_cached_picture_and_the_card_follows() -> void:
	var id: String = _create()
	var texture: ImageTexture = ImageTexture.create_from_image(
		Image.create(4, 4, false, Image.FORMAT_RGBA8)
	)
	GameState.pictures[FighterPictures.key(id, "default")] = texture
	var screen: Control = _show_list()
	assert_eq(_card(screen, id).get_node("Column/Backdrop/Picture").texture, texture)
	GameState.credits = 600
	var look: Dictionary = _look("tank")
	assert_true(Profile.change_fighter(id, "Zap", look)["ok"])
	await wait_process_frames(2)
	assert_false(GameState.pictures.has(FighterPictures.key(id, "default")), "erased")
	assert_ne(_card(screen, id).get_node("Column/Backdrop/Picture").texture, texture)
	assert_eq(_card(screen, id).get_node("Column/TypeLabel").text, FighterTypes.name_of("tank"))


func test_it_fits_every_size_with_a_created_card_and_the_create_card() -> void:
	GameState.activate_hack(Hacks.CREATOR)
	_create("One")
	_create("Two")
	_now += Hacks.TIMED_SECONDS + 1
	GameState.expire_hacks()
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var viewport: SubViewport = SubViewport.new()
		viewport.size = size
		add_child_autofree(viewport)
		var screen: Control = LIST.instantiate()
		viewport.add_child(screen)
		await wait_process_frames(2)
		var scroll: ScrollContainer = screen.get_node("Margin/Column/Scroll")
		var area: Rect2 = scroll.get_global_rect()
		var cards: Array[Control] = [_card(screen, "custom"), _card(screen, "custom-2")]
		for card: Control in cards:
			var rect: Rect2 = card.get_global_rect()
			assert_gte(rect.position.x, area.position.x - 0.5, "%s %s left" % [label, card.name])
			assert_lte(rect.end.x, area.end.x + 0.5, "%s %s right" % [label, card.name])
			assert_gt(rect.size.y, 100.0, "%s %s has height" % [label, card.name])
		var chip: Control = _card(screen, "custom-2").get_node("Column/LockChip")
		assert_lte(
			chip.get_global_rect().end.x,
			_card(screen, "custom-2").get_global_rect().end.x + 0.5,
			"%s the lock sentence stays inside its card" % label
		)
		viewport.queue_free()
