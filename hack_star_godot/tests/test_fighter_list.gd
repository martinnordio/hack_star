extends GutTest

const LIST: PackedScene = preload("res://scenes/fighter_list.tscn")
const GRID_PATH: String = "Margin/Column/Scroll/Grid"


func before_each() -> void:
	GameState.reset()


func _show_list() -> Control:
	var screen: Control = autofree(LIST.instantiate())
	add_child(screen)
	return screen


func _card(screen: Control, fighter_id: String) -> FighterCard:
	return screen.get_node(GRID_PATH).get_node(fighter_id.capitalize())


func test_has_a_card_per_fighter_in_list_order() -> void:
	var screen: Control = _show_list()
	var ids: Array[String] = []
	for card: Node in screen.get_node(GRID_PATH).get_children():
		if card is FighterCard:
			ids.append(card.fighter_id)
	var order: Array[String] = CreatedFighters.list_order(
		Fighters.ids(), GameState.created, GameState.unlocked, GameState.active_hacks
	)
	assert_eq(ids, order, "the unlocked fighters come before the locked ones")
	assert_eq(ids.size(), Fighters.ids().size())
	var extra: int = DrawnFighters.MODELS.size() + CutoutFighters.FIGHTERS.size()
	assert_eq(ids.size(), 15 + extra, "the ten, the five new ones, the drawn and the picture ones")


func test_card_shows_name_rarity_trophies_and_power() -> void:
	var card: FighterCard = _card(_show_list(), "blaze")
	assert_eq(card.get_node("Column/NameLabel").text, "Blaze")
	assert_eq(card.get_node("Column/RarityLabel").text, "Rare")
	var trophies: IconChip = card.get_node("Column/Stats/TrophiesChip")
	assert_eq([trophies.icon_name, trophies.text], ["trophy", "1240"])
	var power: IconChip = card.get_node("Column/Stats/PowerChip")
	assert_eq([power.icon_name, power.text], ["bolt", "7 / 11"])


func test_rarity_is_shown_in_its_colour() -> void:
	var label: Label = _card(_show_list(), "pixel").get_node("Column/RarityLabel")
	assert_eq(label.get_theme_color("font_color"), Rarity.color("Legendary"))


func test_locked_cards_show_the_unlock_price_in_the_lock_chip() -> void:
	var screen: Control = _show_list()
	for fighter_id: String in ["frosty", "luna", "pixel"]:
		var price: int = Economy.unlock_price(Fighters.get_fighter(fighter_id)["rarity"])
		var chip: IconChip = _card(screen, fighter_id).get_node("Column/LockChip")
		assert_eq(chip.text, "%d C" % price, "%s price" % fighter_id)
	assert_eq(_card(screen, "pixel").get_node("Column/LockChip").text, "3800 C")


func test_the_price_follows_the_unlimited_credits_hack_and_a_purchase() -> void:
	var screen: Control = _show_list()
	GameState.active_hacks.append(Hacks.INFINITE_CREDITS)
	GameState.progress_changed.emit()
	assert_eq(_card(screen, "pixel").get_node("Column/LockChip").text, "free")
	GameState.active_hacks.clear()
	GameState.unlocked.append("luna")
	GameState.progress_changed.emit()
	assert_false(_card(screen, "luna").get_node("Column/LockChip").visible)


func test_blaze_shows_prestige_1_and_the_others_no_badge() -> void:
	var screen: Control = _show_list()
	var badge: PrestigeBadge = _card(screen, "blaze").get_node("Column/PrestigeBadge")
	assert_true(badge.visible)
	assert_eq(badge.get_node("Label").text, "Prestige 1")
	for fighter_id: String in ["rocko", "turbo", "frosty", "luna", "pixel"]:
		var other: PrestigeBadge = _card(screen, fighter_id).get_node("Column/PrestigeBadge")
		assert_false(other.visible, "%s has no badge" % fighter_id)


func test_locked_fighters_are_grey_with_a_lock_icon() -> void:
	var screen: Control = _show_list()
	for fighter_id: String in ["frosty", "luna", "pixel"]:
		var card: FighterCard = _card(screen, fighter_id)
		var lock_icon: TextureRect = card.get_node("Column/Backdrop/LockIcon")
		assert_true(lock_icon.visible, "%s shows the lock icon" % fighter_id)
		assert_eq(lock_icon.texture, Icons.get_icon("lock"))
		assert_true(card.get_node("Column/LockChip").visible, "%s shows the lock chip" % fighter_id)
		assert_eq(card.backdrop_color(), FighterCard.LOCKED_BACKDROP, "%s grey" % fighter_id)
		assert_true(card.is_picture_grey(), "%s picture is grey" % fighter_id)
	for fighter_id: String in ["blaze", "rocko", "turbo"]:
		var card: FighterCard = _card(screen, fighter_id)
		assert_false(card.get_node("Column/Backdrop/LockIcon").visible, "%s: no lock" % fighter_id)
		assert_false(card.get_node("Column/LockChip").visible, "%s: no lock chip" % fighter_id)
		var rarity: String = Fighters.get_fighter(fighter_id)["rarity"]
		assert_eq(card.backdrop_color(), Rarity.color(rarity), "%s backdrop" % fighter_id)
		assert_false(card.is_picture_grey(), "%s picture in colour" % fighter_id)


func test_cached_pictures_are_used_without_rendering_again() -> void:
	var texture: ImageTexture = ImageTexture.create_from_image(
		Image.create(4, 4, false, Image.FORMAT_RGBA8)
	)
	for fighter_id: String in Fighters.ids():
		GameState.pictures[FighterPictures.key(fighter_id, "default")] = texture
	var screen: Control = _show_list()
	assert_eq(_card(screen, "luna").get_node("Column/Backdrop/Picture").texture, texture)
	assert_eq(screen.get_children().size(), 2, "no off-screen stage was added")


func test_columns_follow_the_width() -> void:
	var holder: Control = autofree(Control.new())
	add_child(holder)
	var screen: Control = LIST.instantiate()
	holder.add_child(screen)
	var grid: GridContainer = screen.get_node(GRID_PATH)
	holder.size = Vector2(1280, 720)
	await wait_process_frames(2)
	assert_eq(grid.columns, 4)
	holder.size = Vector2(500, 900)
	await wait_process_frames(2)
	assert_eq(grid.columns, 1)


## The card's button, with the list scrolled so that the whole card is in view.
func _scrolled_to(screen: Control, fighter_id: String) -> Control:
	var card: FighterCard = _card(screen, fighter_id)
	(screen.get_node("Margin/Column/Scroll") as ScrollContainer).ensure_control_visible(card)
	await wait_process_frames(2)
	return card.get_node("OpenButton")


func test_back_goes_home_by_click_and_by_touch() -> void:
	for use_touch: bool in [false, true]:
		var opened: Dictionary = await UiInput.open(self, LIST)
		var back: Control = opened["screen"].get_node("Margin/Column/Header/BackButton")
		if use_touch:
			UiInput.touch(opened["viewport"], back)
		else:
			UiInput.click(opened["viewport"], back)
		var shown: Node = await UiInput.settle(self, opened)
		assert_eq(shown.scene_file_path, Screens.HOME, "Back opens home (touch: %s)" % use_touch)
		await UiInput.close(self, shown)


func test_clicking_a_card_opens_its_fighter_screen() -> void:
	var opened: Dictionary = await UiInput.open(self, LIST)
	var card_button: Control = await _scrolled_to(opened["screen"], "turbo")
	UiInput.click(opened["viewport"], card_button)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.FIGHTER)
	assert_eq(GameState.viewed_fighter, "turbo")
	await UiInput.close(self, shown)


func test_touching_a_locked_card_opens_its_fighter_screen_too() -> void:
	var opened: Dictionary = await UiInput.open(self, LIST)
	var card_button: Control = await _scrolled_to(opened["screen"], "pixel")
	UiInput.touch(opened["viewport"], card_button)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.FIGHTER, "a locked card can be opened too")
	assert_eq(GameState.viewed_fighter, "pixel")
	await UiInput.close(self, shown)
