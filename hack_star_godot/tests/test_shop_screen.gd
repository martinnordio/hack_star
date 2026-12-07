extends GutTest
## The Shop screen (spec 10, S3, S4, S5, S6, D8, D9): one card per skin, the skin of the day alone
## and first, the texts of every state, the gold glow of Legendary skins, Buy, and Back. Headless
## runs cannot take a screenshot: the layout is in `test_screen_sizes.gd`.

const SCENE: PackedScene = preload("res://scenes/shop.tscn")
const SAVE_FILE: String = "user://test/shop_screen.json"
const DAILY_BOX: String = "Margin/Column/Scroll/Content/DailyBox"
const GRID: String = "Margin/Column/Scroll/Content/Grid"
const CREDITS_CHIP: String = "Margin/Column/Header/CreditsChip"
# 2025-11-14 16:00 UTC: with no time zone offset the skin of the day is Blaze Lava (Epic): the local
# day number 20406 is a multiple of the 57 skins of the Shop.
const START: int = 1_763_136_000
const LEGENDARY: Array[String] = [
	"blaze:phoenix",
	"turbo:golden",
	"frosty:snow_king",
	"luna:supernova",
	"pixel:glitch",
	"pixel:gold_bot",
	"clank:dragon",
	"kira:sakura",
	"coco:king",
	"clank:royal",
	"marina:mermaid",
	"drako:gold_dragon",
	"spectra:rainbow",
	"mecha:golden_mech",
	"zeus:sun_god",
]

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	GameState.save_path = SAVE_FILE
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.reset()
	GameState.utc_offset_minutes = 0
	GameState.clock = func() -> int: return START
	GameState.entrance_played = true


func after_all() -> void:
	DirAccess.remove_absolute(SAVE_FILE)
	GameState.save_path = _player_save_path
	GameState.reset()


func _show() -> Control:
	var screen: Control = autofree(SCENE.instantiate())
	add_child(screen)
	return screen


func _card(screen: Control, key: String) -> ShopCard:
	var names: PackedStringArray = key.split(":")
	var card_name: String = ("%s %s" % [names[0], names[1]]).capitalize().replace(" ", "")
	return screen.find_child(card_name, true, false)


func _all_cards(screen: Control) -> Array[ShopCard]:
	var cards: Array[ShopCard] = []
	for box: String in [DAILY_BOX, GRID]:
		for child: Node in screen.get_node(box).get_children():
			cards.append(child as ShopCard)
	return cards


func test_there_is_one_card_for_each_of_the_fifty_seven_skins_and_none_twice() -> void:
	var screen: Control = _show()
	var keys: Array[String] = []
	for card: ShopCard in _all_cards(screen):
		keys.append(Fighters.skin_key(card.fighter_id, card.skin_id))
	assert_eq(keys.size(), 57)
	for skin: Dictionary in Shop.skins():
		var key: String = Fighters.skin_key(skin["fighter_id"], skin["skin_id"])
		assert_eq(keys.count(key), 1, key)


func test_the_skin_of_the_day_is_alone_and_first_with_its_ribbon_and_discount() -> void:
	GameState.credits = 1000
	var screen: Control = _show()
	var daily_box: Node = screen.get_node(DAILY_BOX)
	assert_eq(daily_box.get_child_count(), 1)
	var daily: ShopCard = daily_box.get_child(0)
	assert_eq(Fighters.skin_key(daily.fighter_id, daily.skin_id), "blaze:lava")
	assert_true(daily.has_ribbon())
	assert_eq(daily.discount_text(), "30% off · was 300 C")
	assert_eq(daily.status_text(), "Buy · 210 C")
	assert_eq(screen.get_node(GRID).get_child_count(), 56)
	for card: ShopCard in screen.get_node(GRID).get_children():
		assert_false(card.has_ribbon())
		assert_eq(card.discount_text(), "")
	assert_eq(screen.get_node(GRID).get_child(0).skin_id, "phoenix", "catalogue order")


func test_a_card_shows_the_names_the_rarity_and_its_price() -> void:
	GameState.credits = 1000
	var card: ShopCard = _card(_show(), "rocko:crystal")
	assert_eq(card.get_node("Column/SkinLabel").text, "Crystal")
	assert_eq(card.get_node("Column/FighterLabel").text, "Rocko")
	assert_eq(card.get_node("Column/RarityLabel").text, "Epic")
	assert_eq(card.backdrop_color(), Rarity.color("Epic"))
	assert_eq(card.status_text(), "Buy · 300 C")
	assert_false(card.buy_button().disabled)


func test_the_texts_of_every_state() -> void:
	GameState.credits = 100
	GameState.owned_skins.append("turbo:neon")
	var screen: Control = _show()
	var short: ShopCard = _card(screen, "rocko:crystal")
	assert_eq(short.status_text(), "Need 200 more C")
	assert_true(short.buy_button().disabled)
	var owned: ShopCard = _card(screen, "turbo:neon")
	assert_eq(owned.status_text(), "Owned")
	assert_false(owned.buy_button().visible)
	var locked: ShopCard = _card(screen, "frosty:snow_king")
	assert_eq(locked.status_text(), "Unlock Frosty first")
	assert_false(locked.buy_button().visible)
	GameState.active_hacks.append(Hacks.INFINITE_CREDITS)
	GameState.progress_changed.emit()
	assert_eq(short.status_text(), "Buy · free")
	assert_false(short.buy_button().disabled)


func test_with_unlock_all_every_skin_is_owned_and_no_skin_of_the_day_shows() -> void:
	GameState.active_hacks.append(Hacks.UNLOCK_ALL)
	var screen: Control = _show()
	assert_false(screen.get_node(DAILY_BOX).visible)
	for card: ShopCard in _all_cards(screen):
		assert_eq(card.status_text(), "Owned")


func test_only_legendary_cards_glow() -> void:
	var screen: Control = _show()
	for card: ShopCard in _all_cards(screen):
		var key: String = Fighters.skin_key(card.fighter_id, card.skin_id)
		assert_eq(card.has_glow(), key in LEGENDARY, key)
	var style: StyleBoxFlat = _card(screen, "blaze:phoenix").get_theme_stylebox("panel")
	assert_eq(style.border_color, Rarity.LEGENDARY_GOLD)


func test_buy_takes_the_price_and_the_card_turns_to_owned() -> void:
	GameState.credits = 1000
	var screen: Control = _show()
	var card: ShopCard = _card(screen, "rocko:crystal")
	card.buy_button().pressed.emit()
	assert_eq(GameState.credits, 700)
	assert_true(GameState.owns_skin("rocko", "crystal"))
	assert_eq(card.status_text(), "Owned")
	assert_eq(screen.get_node(CREDITS_CHIP).text, "700")
	assert_eq(_card(screen, "turbo:neon").status_text(), "Buy · 600 C")


func test_buying_the_skin_of_the_day_pays_the_daily_price_and_it_stays_first() -> void:
	GameState.credits = 1000
	var screen: Control = _show()
	var daily: ShopCard = screen.get_node(DAILY_BOX).get_child(0)
	daily.buy_button().pressed.emit()
	assert_eq(GameState.credits, 790)
	assert_eq(daily.status_text(), "Owned")
	assert_eq(daily.discount_text(), "")
	assert_eq(screen.get_node(DAILY_BOX).get_child(0), daily, "no other skin takes its place")
	assert_eq(screen.get_node(CREDITS_CHIP).text, "790")


func test_a_new_skin_is_bought_in_the_shop_and_turns_to_owned() -> void:
	GameState.credits = 1000
	var screen: Control = _show()
	var card: ShopCard = _card(screen, "blaze:candy")
	assert_eq(card.status_text(), "Buy · 100 C")
	card.buy_button().pressed.emit()
	assert_eq(GameState.credits, 900)
	assert_true(GameState.owns_skin("blaze", "candy"))
	assert_eq(card.status_text(), "Owned")


func test_a_refused_buy_changes_nothing() -> void:
	GameState.credits = 10
	var screen: Control = _show()
	var card: ShopCard = _card(screen, "rocko:crystal")
	card.buy_button().pressed.emit()
	assert_eq(GameState.credits, 10)
	assert_false(GameState.owns_skin("rocko", "crystal"))
	assert_eq(card.status_text(), "Need 290 more C")


func test_the_screen_follows_credits_earned_elsewhere() -> void:
	GameState.credits = 0
	var screen: Control = _show()
	var card: ShopCard = _card(screen, "rocko:crystal")
	assert_eq(card.status_text(), "Need 300 more C")
	GameState.earn_credits(300)
	assert_eq(card.status_text(), "Buy · 300 C")
	assert_eq(screen.get_node(CREDITS_CHIP).text, "300")


func test_back_goes_home() -> void:
	var opened: Dictionary = await UiInput.open(self, SCENE)
	var button: Button = opened["screen"].get_node("Margin/Column/Header/BackButton")
	UiInput.click(opened["viewport"], button)
	var shown: Node = await UiInput.settle(self, opened)
	assert_eq(shown.scene_file_path, Screens.HOME)
	await UiInput.close(self, shown)
