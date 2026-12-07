extends GutTest
## The Fighters list, the fighter screen and the Shop in the five languages (spec 15 Step 21, D4,
## S18, S19): no English text is left in another language, the names of fighters and skins stay
## the same, the ideas, rarities and types follow the language, a language switch rewrites the open
## screen at once, and the long German texts fit the five sizes. Headless, so the layout is
## checked with rectangles, not a screenshot.

const LIST: PackedScene = preload("res://scenes/fighter_list.tscn")
const FIGHTER: PackedScene = preload("res://scenes/fighter_screen.tscn")
const SHOP: PackedScene = preload("res://scenes/shop.tscn")
const TEST_SAVE: String = "user://test/translated_fighters.json"
const START: int = 1_764_000_000
const OTHER_LANGUAGES: Array[String] = ["de", "gsw", "es", "it"]
const DETAILS: String = "Margin/Column/Body/Details/"
const SKIN_ROW: String = DETAILS + "SkinScroll/SkinRow/"
const SIZES: Dictionary = {
	"desktop 1280x720": Vector2i(1280, 720),
	"iPad landscape 1180x820": Vector2i(1180, 820),
	"iPad portrait 820x1180": Vector2i(820, 1180),
	"phone portrait 390x844": Vector2i(390, 844),
	"phone landscape 844x390": Vector2i(844, 390),
}

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	GameState.entrance_played = true
	GameState.clock = func() -> int: return START
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_each() -> void:
	GameState.reset()


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _base_size() -> Vector2:
	return Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)


func _content_size(window_size: Vector2i) -> Vector2:
	return Vector2(window_size) / UiScale.total(Vector2(window_size), _base_size())


func _open(scene: PackedScene) -> Control:
	var screen: Control = scene.instantiate()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


# A viewport of the window `size` with the screen in it, as on a real device.
func _open_sized(scene: PackedScene, size: Vector2i) -> Control:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.size_2d_override = Vector2i(_content_size(size).round())
	viewport.size_2d_override_stretch = true
	add_child_autofree(viewport)
	var screen: Control = scene.instantiate()
	viewport.add_child(screen)
	await wait_process_frames(2)
	return screen


func _fighter_screen(fighter_id: String) -> Control:
	GameState.viewed_fighter = fighter_id
	return await _open(FIGHTER)


func _assert_translated(screen: Control, language_id: String, where: String) -> void:
	var offenders: Array[String] = TextAudit.untranslated(screen, language_id)
	assert_eq(offenders, [], "%s in %s still has English text" % [where, language_id])


func _create_fighter() -> String:
	var result: Dictionary = Profile.create_fighter("Zap", CreatedFighters.default_look("thrower"))
	assert_true(result["ok"])
	return result["id"]


func test_no_english_text_is_left_in_the_fighters_list_in_the_other_languages() -> void:
	_create_fighter()
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var screen: Control = await _open(LIST)
		var texts: Array[String] = TextAudit.collect(screen)
		assert_gt(texts.size(), 60, "%s: the cards are audited" % language_id)
		_assert_translated(screen, language_id, "fighters list")
		screen.queue_free()
		await wait_process_frames(1)


func test_no_english_text_is_left_on_the_fighter_screens_in_the_other_languages() -> void:
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var unlocked: Control = await _fighter_screen("blaze")
		unlocked.get_node(SKIN_ROW + "Lava").pressed.emit()
		await wait_process_frames(1)
		assert_true(unlocked.get_node(DETAILS + "BuySkinButton").visible, "a skin to buy")
		assert_gt(TextAudit.collect(unlocked).size(), 12, "%s: the screen is audited" % language_id)
		_assert_translated(unlocked, language_id, "fighter screen with Buy")
		unlocked.get_node(SKIN_ROW + "Default").pressed.emit()
		await wait_process_frames(1)
		_assert_translated(unlocked, language_id, "fighter screen with Select")
		unlocked.queue_free()
		var locked: Control = await _fighter_screen("pixel")
		assert_true(locked.get_node(DETAILS + "UnlockButton").visible, "an Unlock button")
		locked.get_node(SKIN_ROW + "Glitch").pressed.emit()
		await wait_process_frames(1)
		_assert_translated(locked, language_id, "locked fighter screen")
		locked.queue_free()
		await wait_process_frames(1)


func test_no_english_text_is_left_in_the_shop_in_the_other_languages() -> void:
	GameState.credits = 150
	GameState.unlocked.erase("luna")
	for language_id: String in OTHER_LANGUAGES:
		Profile.set_language(language_id)
		var screen: Control = await _open(SHOP)
		var texts: Array[String] = TextAudit.collect(screen)
		assert_gt(texts.size(), 100, "%s: the cards are audited" % language_id)
		_assert_translated(screen, language_id, "shop")
		screen.queue_free()
		await wait_process_frames(1)


func test_the_celebrations_and_the_prestige_badge_are_translated() -> void:
	GameState.credits = 5000
	GameState.trophies["blaze"] = 1000
	Profile.set_language("es")
	var screen: Control = await _fighter_screen("blaze")
	screen.get_node(SKIN_ROW + "Lava").pressed.emit()
	await wait_process_frames(1)
	screen.get_node(DETAILS + "BuySkinButton").pressed.emit()
	await wait_process_frames(2)
	var label: Label = screen.get_node("Margin/Column/Body/StageFrame/UnlockedLabel")
	assert_true(label.visible)
	assert_eq(label.text, "¡SKIN NUEVA!")
	Profile.set_language("it")
	assert_eq(label.text, "NUOVA SKIN!", "an open celebration follows the language")
	assert_eq(screen.get_node(DETAILS + "Stats/PrestigeBadge/Label").text, "Prestige 1")
	var shop: Control = await _open(SHOP)
	var card: ShopCard = shop.get_node("Margin/Column/Scroll/Content/DailyBox").get_child(0)
	card.buy_button().pressed.emit()
	await wait_process_frames(2)
	assert_eq(shop.get_node("Celebration/Center/Panel/Column/NewSkinLabel").text, "NUOVA SKIN!")
	Profile.set_language("de")
	assert_eq(shop.get_node("Celebration/Center/Panel/Column/NewSkinLabel").text, "NEUER SKIN!")
	assert_eq(shop.get_node("Celebration/Center/Panel/Column/Buttons/WearButton").text, "Anziehen")


func test_names_of_fighters_and_skins_are_the_same_in_every_language() -> void:
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		var screen: Control = await _open(LIST)
		var cards: int = 0
		for child: Node in screen.get_node("Margin/Column/Scroll/Grid").get_children():
			if child is FighterCard:
				var card: FighterCard = child
				cards += 1
				assert_eq(
					card.get_node("Column/NameLabel").text,
					Fighters.get_fighter(card.fighter_id)["name"],
					"%s in %s" % [card.fighter_id, language_id]
				)
		assert_eq(cards, Fighters.ids().size())
		screen.queue_free()
		var detail: Control = await _fighter_screen("blaze")
		assert_eq(detail.get_node("Margin/Column/Header/Title").text, "Blaze")
		assert_true(detail.get_node(SKIN_ROW + "Lava").text.begins_with("Lava\n"), language_id)
		assert_true(detail.get_node(SKIN_ROW + "Default").text.begins_with("Default"), language_id)
		detail.queue_free()
		var shop: Control = await _open(SHOP)
		var names: Array[String] = []
		for card: ShopCard in _shop_cards(shop):
			names.append(card.get_node("Column/SkinLabel").text)
		for skin: Dictionary in Shop.skins():
			assert_true(
				names.has(Fighters.get_skin(skin["fighter_id"], skin["skin_id"])["name"]),
				"%s %s in %s" % [skin["fighter_id"], skin["skin_id"], language_id]
			)
		shop.queue_free()
		await wait_process_frames(1)


func test_every_idea_exists_in_every_language_and_differs_from_the_english_one() -> void:
	assert_eq(Fighters.ids().size(), 20)
	for fighter_id: String in Fighters.ids():
		var english: String = Strings.in_language("en", "fighter.%s.idea" % fighter_id)
		assert_ne(english, "fighter.%s.idea" % fighter_id, fighter_id)
		for language_id: String in OTHER_LANGUAGES:
			var idea: String = Strings.in_language(language_id, "fighter.%s.idea" % fighter_id)
			assert_ne(idea, english, "%s in %s" % [fighter_id, language_id])
	Profile.set_language("en")
	assert_eq(Fighters.idea("blaze"), "Girl with fire powers")
	Profile.set_language("de")
	assert_eq(Fighters.idea("blaze"), "Mädchen mit Feuerkräften")
	Profile.set_language("gsw")
	assert_eq(Fighters.idea("blaze"), "Meitli mit Füürchräft")
	assert_eq(Fighters.idea("unknown"), "")


func test_the_idea_of_a_created_fighter_names_its_type_in_the_language() -> void:
	var id: String = _create_fighter()
	assert_eq(Fighters.idea(id), "A fighter you designed: Thrower")
	Profile.set_language("de")
	assert_eq(Fighters.idea(id), "Ein Kämpfer, den du entworfen hast: Werfer")
	Profile.set_language("it")
	assert_eq(Fighters.idea(id), "Un combattente che hai creato: Lanciatore")


func test_rarities_and_types_follow_the_language() -> void:
	var expected: Dictionary = {
		"en": ["Rare", "Super Rare", "Epic", "Mythic", "Legendary"],
		"de": ["Selten", "Superselten", "Episch", "Mythisch", "Legendär"],
		"gsw": ["Sälte", "Supersälte", "Episch", "Mythisch", "Legendär"],
		"es": ["Raro", "Superraro", "Épico", "Mítico", "Legendario"],
		"it": ["Raro", "Super raro", "Epico", "Mitico", "Leggendario"],
	}
	for language_id: String in Languages.IDS:
		Profile.set_language(language_id)
		var names: Array[String] = []
		for rarity: String in Rarity.NAMES:
			names.append(Rarity.display_name(rarity))
		assert_eq(names, expected[language_id], language_id)
		for type_id: String in FighterTypes.IDS + [FighterTypes.BASIC_ID]:
			assert_ne(FighterTypes.name_of(type_id), "", "%s %s" % [type_id, language_id])
			assert_false(FighterTypes.about(type_id).begins_with("type."), type_id)
	assert_eq(Rarity.display_name(""), "", "the Default skin has no rarity")
	Profile.set_language("de")
	assert_eq(FighterTypes.name_of("sharpshooter"), "Scharfschütze")
	assert_eq(FighterTypes.name_of(FighterTypes.BASIC_ID), "Normal")
	Profile.set_language("it")
	assert_eq(FighterTypes.about("tank"), "Corto raggio, tanta salute")
	assert_eq(Shop.price_text(300, []), "300 C")
	assert_eq(Shop.price_text(300, [Hacks.INFINITE_CREDITS]), "gratis")
	var short: Dictionary = Shop.try_buy(10, 300, [])
	assert_eq(Shop.buy_text(short, []), "Ti mancano 290 C")
	assert_eq(Shop.buy_text(Shop.try_buy(500, 300, []), []), "Compra · 300 C")


func test_a_language_switch_rewrites_the_fighters_list() -> void:
	var screen: Control = await _open(LIST)
	var blaze: FighterCard = screen.get_node("Margin/Column/Scroll/Grid/Blaze")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Fighters")
	assert_eq(blaze.get_node("Column/RarityLabel").text, "Rare")
	assert_eq(blaze.get_node("Column/TypeLabel").text, "Spreader")
	Profile.set_language("de")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Kämpfer")
	assert_eq(blaze.get_node("Column/RarityLabel").text, "Selten")
	assert_eq(blaze.get_node("Column/TypeLabel").text, "Streuer")
	var pixel: FighterCard = screen.get_node("Margin/Column/Scroll/Grid/Pixel")
	assert_eq(pixel.get_node("Column/LockChip").text, "%d C" % _pixel_price())
	GameState.activate_hack(Hacks.INFINITE_CREDITS)
	GameState.progress_changed.emit()
	assert_eq(pixel.get_node("Column/LockChip").text, "gratis")
	Profile.set_language("es")
	assert_eq(pixel.get_node("Column/LockChip").text, "gratis")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Luchadores")
	Profile.set_language("en")
	assert_eq(blaze.get_node("Column/TypeLabel").text, "Spreader")


func _pixel_price() -> int:
	return Economy.unlock_price(Fighters.get_fighter("pixel")["rarity"])


func test_a_language_switch_rewrites_the_fighter_screen() -> void:
	var screen: Control = await _fighter_screen("blaze")
	assert_eq(screen.get_node(DETAILS + "SelectButton").text, "Select")
	assert_eq(screen.get_node(DETAILS + "SkinsLabel").text, "Skins")
	assert_eq(screen.get_node(DETAILS + "RarityLabel").text, "Rare")
	assert_eq(screen.get_node(DETAILS + "TypeLabel").text, "Spreader · Several shots in a fan")
	assert_true(screen.get_node(SKIN_ROW + "Lava").text.contains("\nEpic\n"))
	Profile.set_language("de")
	assert_eq(screen.get_node(DETAILS + "SelectButton").text, "Wählen")
	assert_eq(screen.get_node(DETAILS + "SkinsLabel").text, "Skins")
	assert_eq(screen.get_node(DETAILS + "RarityLabel").text, "Selten")
	assert_eq(screen.get_node(DETAILS + "TypeLabel").text, "Streuer · Mehrere Schüsse im Fächer")
	assert_true(screen.get_node(SKIN_ROW + "Lava").text.contains("\nEpisch\n"))
	assert_true(screen.get_node(SKIN_ROW + "Lava").text.begins_with("Lava\n"))
	screen.get_node(SKIN_ROW + "Lava").pressed.emit()
	assert_true(screen.get_node(DETAILS + "BuySkinButton").text.begins_with("Kaufen · "))
	Profile.set_language("gsw")
	assert_true(screen.get_node(DETAILS + "BuySkinButton").text.begins_with("Chaufe · "))
	assert_true(screen.get_node(DETAILS + "UpgradeButton").text.begins_with("Verbessere · "))
	Profile.set_language("en")
	assert_true(screen.get_node(DETAILS + "BuySkinButton").text.begins_with("Buy · "))
	assert_true(screen.get_node(DETAILS + "UpgradeButton").text.begins_with("Upgrade · "))


func test_a_language_switch_rewrites_a_locked_fighter_screen() -> void:
	GameState.credits = 5000
	var screen: Control = await _fighter_screen("pixel")
	assert_eq(screen.get_node(DETAILS + "SelectButton").text, "Locked")
	assert_true(screen.get_node(DETAILS + "UnlockButton").text.begins_with("Unlock · "))
	screen.get_node(SKIN_ROW + "Glitch").pressed.emit()
	assert_eq(screen.get_node(DETAILS + "BuySkinButton").text, "Unlock Pixel first")
	Profile.set_language("it")
	assert_eq(screen.get_node(DETAILS + "SelectButton").text, "Bloccato")
	assert_true(screen.get_node(DETAILS + "UnlockButton").text.begins_with("Sblocca · "))
	assert_eq(screen.get_node(DETAILS + "BuySkinButton").text, "Prima sblocca Pixel")
	Profile.set_language("es")
	assert_eq(screen.get_node(DETAILS + "BuySkinButton").text, "Primero desbloquea a Pixel")


func test_a_language_switch_rewrites_the_shop() -> void:
	var screen: Control = await _open(SHOP)
	var daily: ShopCard = screen.get_node("Margin/Column/Scroll/Content/DailyBox").get_child(0)
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Shop")
	assert_eq(daily.get_node("Column/Ribbon").text, "SKIN OF THE DAY")
	assert_true(daily.discount_text().begins_with("30% off · was "))
	var skin: Dictionary = Fighters.get_skin(daily.fighter_id, daily.skin_id)
	assert_eq(daily.get_node("Column/RarityLabel").text, Rarity.display_name(skin["rarity"]))
	Profile.set_language("de")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Shop")
	assert_eq(daily.get_node("Column/Ribbon").text, "SKIN DES TAGES")
	assert_true(daily.discount_text().begins_with("30 % billiger · vorher "))
	assert_eq(daily.get_node("Column/RarityLabel").text, Rarity.display_name(skin["rarity"]))
	Profile.set_language("it")
	assert_eq(screen.get_node("Margin/Column/Header/Title").text, "Negozio")
	assert_eq(daily.get_node("Column/Ribbon").text, "SKIN DEL GIORNO")
	assert_true(daily.discount_text().begins_with("sconto 30% · prima "))
	assert_eq(daily.get_node("Column/SkinLabel").text, skin["name"])
	var blaze_lava: ShopCard = null
	for card: ShopCard in _shop_cards(screen):
		if card.fighter_id == "blaze" and card.skin_id == "lava":
			blaze_lava = card
	GameState.credits = 0
	GameState.progress_changed.emit()
	assert_true(blaze_lava.status_text().begins_with("Ti mancano "), "the Buy button follows too")
	Profile.set_language("en")
	assert_true(blaze_lava.status_text().begins_with("Need "))


func test_the_fighters_list_fits_every_size_in_german() -> void:
	_create_fighter()
	Profile.set_language("de")
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(LIST, size)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
		for path: String in ["BackButton", "Title"]:
			_assert_inside(screen.get_node("Margin/Column/Header/" + path), visible_rect, label)
		var scroll: ScrollContainer = screen.get_node("Margin/Column/Scroll")
		var grid: GridContainer = scroll.get_node("Grid")
		assert_lte(grid.size.x, scroll.size.x + 0.5, "%s: the grid fits the width" % label)
		for card: Node in grid.get_children():
			if card is Control and (card as Control).visible:
				var rect: Rect2 = (card as Control).get_global_rect()
				var inside: bool = rect.position.x >= -0.5 and rect.end.x <= visible_rect.end.x
				assert_true(inside, "%s: card %s %s fits the width" % [label, card.name, rect])


func test_the_fighter_screens_fit_every_size_in_german() -> void:
	Profile.set_language("de")
	for fighter_id: String in ["blaze", "pixel"]:
		GameState.viewed_fighter = fighter_id
		for label: String in SIZES:
			var size: Vector2i = SIZES[label]
			var screen: Control = await _open_sized(FIGHTER, size)
			var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
			var skin: String = "Lava" if fighter_id == "blaze" else "Glitch"
			for state: String in ["owned", "to buy"]:
				if state == "to buy":
					screen.get_node(SKIN_ROW + skin).pressed.emit()
					await wait_process_frames(2)
				for control: Control in _text_controls(screen):
					if _in_scroll(control, screen):
						continue
					var rect: Rect2 = control.get_global_rect()
					var inside: bool = rect.position.x >= visible_rect.position.x
					inside = inside and rect.end.x <= visible_rect.end.x
					inside = inside and rect.position.y >= visible_rect.position.y
					inside = inside and rect.end.y <= visible_rect.end.y
					assert_true(
						inside, "%s %s %s: %s %s" % [fighter_id, state, label, control.name, rect]
					)


func test_the_shop_fits_every_size_in_german() -> void:
	Profile.set_language("de")
	GameState.credits = 5000
	for label: String in SIZES:
		var size: Vector2i = SIZES[label]
		var screen: Control = await _open_sized(SHOP, size)
		var visible_rect: Rect2 = Rect2(Vector2.ZERO, _content_size(size)).grow(0.5)
		for path: String in ["BackButton", "Title", "CreditsChip"]:
			_assert_inside(screen.get_node("Margin/Column/Header/" + path), visible_rect, label)
		var scroll: ScrollContainer = screen.get_node("Margin/Column/Scroll")
		var content: Control = scroll.get_node("Content")
		assert_lte(content.size.x, scroll.size.x + 0.5, "%s: the content fits the width" % label)
		var cards: Array[Node] = content.get_node("Grid").get_children()
		cards.append_array(content.get_node("DailyBox").get_children())
		assert_eq(cards.size(), Shop.skins().size())
		for card: Control in cards:
			var rect: Rect2 = card.get_global_rect()
			var inside: bool = rect.position.x >= -0.5 and rect.end.x <= visible_rect.end.x
			assert_true(inside, "%s: card %s %s fits the width" % [label, card.name, rect])
		var first: ShopCard = content.get_node("Grid").get_child(0)
		first.buy_button().pressed.emit()
		await wait_process_frames(2)
		var panel: Control = screen.get_node("Celebration/Center/Panel")
		assert_true(visible_rect.encloses(panel.get_global_rect()), "%s: the panel fits" % label)


func _shop_cards(shop: Control) -> Array[ShopCard]:
	var cards: Array[ShopCard] = []
	for path: String in [
		"Margin/Column/Scroll/Content/Grid", "Margin/Column/Scroll/Content/DailyBox"
	]:
		for child: Node in shop.get_node(path).get_children():
			cards.append(child)
	return cards


func _assert_inside(control: Control, visible_rect: Rect2, label: String) -> void:
	var rect: Rect2 = control.get_global_rect()
	assert_true(visible_rect.encloses(rect), "%s %s %s is outside" % [label, control.name, rect])


# The shown labels, buttons and chips of a screen.
func _text_controls(node: Node) -> Array[Control]:
	var shown: Array[Control] = []
	for child: Node in node.get_children():
		if child is Control:
			if not (child as Control).visible:
				continue
			if child is Label or child is Button:
				shown.append(child)
		if not child is Window:
			shown.append_array(_text_controls(child))
	return shown


func _in_scroll(control: Control, root: Node) -> bool:
	var parent: Node = control.get_parent()
	while parent != null and parent != root:
		if parent is ScrollContainer:
			return true
		parent = parent.get_parent()
	return false
