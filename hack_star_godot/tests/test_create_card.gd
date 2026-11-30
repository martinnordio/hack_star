extends GutTest
## The "Create a fighter" card of the fighter list (`scenes/ui/create_card.tscn`, spec 15 Step 11,
## D18; S7, S32, S33): its title follows the language and pressing it by mouse or touch emits
## `opened`.

const CARD: PackedScene = preload("res://scenes/ui/create_card.tscn")
const TEST_SAVE: String = "user://test/create_card.json"

var _player_save_path: String = ""


func before_all() -> void:
	_player_save_path = GameState.save_path


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(TEST_SAVE.get_base_dir())
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = TEST_SAVE
	GameState.legacy_save_path = ""
	GameState.reset()
	Profile.locales_source = func() -> Array[String]: return ["en"]


func after_all() -> void:
	DirAccess.remove_absolute(TEST_SAVE)
	GameState.save_path = _player_save_path
	GameState.reset()
	Profile.locales_source = Callable()


func _show_card() -> CreateCard:
	var holder: Control = autofree(Control.new())
	holder.size = Vector2(320, 400)
	add_child(holder)
	var card: CreateCard = CARD.instantiate()
	holder.add_child(card)
	return card


func test_it_says_create_a_fighter() -> void:
	var card: CreateCard = _show_card()
	assert_eq((card.get_node("Column/TitleLabel") as Label).text, "Create a fighter")
	assert_eq((card.get_node("Column/Backdrop/Plus") as Label).text, "+")


func test_its_text_follows_the_language() -> void:
	var card: CreateCard = _show_card()
	var label: Label = card.get_node("Column/TitleLabel")
	var english: String = label.text
	for language: String in ["de", "gsw", "es", "it"]:
		Profile.set_language(language)
		assert_ne(label.text, english, "%s differs from English" % language)
		assert_eq(label.text, Strings.in_language(language, "creator.title"))
	Profile.set_language("en")
	assert_eq(label.text, english)


func test_a_click_and_a_touch_open_it() -> void:
	var opened: Dictionary = await UiInput.open(self, CARD)
	var card: CreateCard = opened["screen"]
	watch_signals(card)
	var button: Control = card.get_node("OpenButton")
	UiInput.click(opened["viewport"], button)
	assert_signal_emit_count(card, "opened", 1, "a click")
	UiInput.touch(opened["viewport"], button)
	assert_signal_emit_count(card, "opened", 2, "a touch")
	var shown: Node = await UiInput.settle(self, opened)
	await UiInput.close(self, shown)
