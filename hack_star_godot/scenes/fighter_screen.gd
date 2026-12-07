extends Control
## The fighter screen: the fighter in 3D on its pedestal in a frame, its rarity, trophies, power
## level and Prestige, and one button per skin with the fighter's picture in that skin that
## previews it; one that is not owned shows a lock and its price. **Select** makes an unlocked
## fighter and the previewed skin the home fighter; for a locked fighter it is disabled and
## **Unlock** (its price by rarity) takes its place beside it. While the previewed skin is not
## owned **Buy · N C** replaces **Select** (disabled with "Unlock <fighter> first" for a locked
## fighter); an unlocked fighter has **Upgrade** to the next power level.
## Health and damage show the counting power level with the fighter type's factors, and the
## type's name and what it does show under the rarity (spec 13). A created fighter (spec 15, 17) has
## no **Unlock**; its skin row has Default and the player's own skins ("Skin 1" …, all owned),
## **Make a skin** (until there are five) and **Change skin** (for a previewed own skin) open the
## creator in skin mode (`GameState.viewed_skin`); **Change** opens it for the fighter, and while
## an extra one waits for CREATOR it is disabled with a line that says when it is active again. The
## fighter comes from `GameState.viewed_fighter`. An animated
## picture fighter turns with a drag over it and shoots with a tap (spec 09, M9).

const SKIN_BUTTON: PackedScene = preload("res://scenes/ui/skin_button.tscn")
const CELEBRATION_COLOR: Color = Color(1.0, 0.85, 0.3)
## The chips are a little smaller than the theme's, so the details fit a phone held sideways.
const CHIP_FONT_SIZE: int = 26
const CHIP_ICON_SIZE: float = 30.0
## Below this height (in UI units) a wide screen is a phone held sideways.
const COMPACT_HEIGHT: float = 700.0

var _fighter_id: String = ""
var _skin_id: String = ""
var _type_id: String = ""
var _created: bool = false
var _celebration_key: String = ""
var _celebration: Celebration = Celebration.new()

@onready var _title: Label = $Margin/Column/Header/Title
@onready var _credits_chip: IconChip = $Margin/Column/Header/CreditsChip
@onready var _body: BoxContainer = $Margin/Column/Body
@onready var _stage: FighterStage = $Margin/Column/Body/StageFrame/FighterStage
@onready var _details: Control = $Margin/Column/Body/Details
@onready var _rarity_label: Label = $Margin/Column/Body/Details/RarityLabel
@onready var _type_label: Label = $Margin/Column/Body/Details/TypeLabel
@onready var _unlocked_label: Label = $Margin/Column/Body/StageFrame/UnlockedLabel
@onready var _trophies_chip: IconChip = $Margin/Column/Body/Details/Stats/TrophiesChip
@onready var _power_chip: IconChip = $Margin/Column/Body/Details/Stats/PowerChip
@onready var _health_chip: IconChip = $Margin/Column/Body/Details/Stats/HealthChip
@onready var _damage_chip: IconChip = $Margin/Column/Body/Details/Stats/DamageChip
@onready var _badge: PrestigeBadge = $Margin/Column/Body/Details/Stats/PrestigeBadge
@onready var _skin_row: Container = $Margin/Column/Body/Details/SkinScroll/SkinRow
@onready var _unlock_button: Button = $Margin/Column/Body/Details/UnlockButton
@onready var _upgrade_button: Button = $Margin/Column/Body/Details/UpgradeButton
@onready var _select_button: Button = $Margin/Column/Body/Details/SelectButton
@onready var _buy_skin_button: Button = $Margin/Column/Body/Details/BuySkinButton
@onready var _change_button: Button = $Margin/Column/Body/Details/SkinActions/ChangeButton
@onready var _inactive_label: Label = $Margin/Column/Body/Details/InactiveLabel
@onready var _skins_label: Label = $Margin/Column/Body/Details/SkinsLabel
@onready var _skin_actions: Container = $Margin/Column/Body/Details/SkinActions
@onready var _make_skin_button: Button = $Margin/Column/Body/Details/SkinActions/MakeSkinButton
@onready var _change_skin_button: Button = $Margin/Column/Body/Details/SkinActions/ChangeSkinButton
@onready var _margin: MarginContainer = $Margin
@onready var _column: VBoxContainer = $Margin/Column


func _ready() -> void:
	_fighter_id = GameState.viewed_fighter
	_skin_id = GameState.selected_skins[_fighter_id]
	_type_id = FighterTypes.of_fighter(_fighter_id)
	var fighter: Dictionary = Fighters.get_fighter(_fighter_id)
	_created = fighter.get("created", false)
	if _created and Fighters.has_skin(_fighter_id, GameState.viewed_skin):
		_skin_id = GameState.viewed_skin
	GameState.viewed_skin = ""
	_title.text = fighter["name"]
	_rarity_label.add_theme_color_override("font_color", Rarity.color(fighter["rarity"]))
	_show_type()
	_build_skin_buttons(fighter["skins"])
	_stage.interactive = true
	_stage.show_fighter(_fighter_id, _skin_id)
	_select_button.pressed.connect(_on_select_pressed)
	_buy_skin_button.pressed.connect(_on_buy_skin_pressed)
	_make_skin_button.pressed.connect(_on_skin_editor_pressed.bind(CreatedSkins.NEW))
	_change_skin_button.pressed.connect(_on_change_skin_pressed)
	_unlock_button.pressed.connect(_on_unlock_pressed)
	_upgrade_button.pressed.connect(_on_upgrade_pressed)
	_change_button.pressed.connect(_on_change_pressed)
	_unlock_button.icon = Icons.get_icon("coin")
	_upgrade_button.icon = Icons.get_icon("coin")
	for chip: IconChip in [_trophies_chip, _power_chip, _health_chip, _damage_chip]:
		chip.get_node("Row/Label").add_theme_font_size_override("font_size", CHIP_FONT_SIZE)
		chip.get_node("Row/Icon").custom_minimum_size = Vector2.ONE * CHIP_ICON_SIZE
	GameState.progress_changed.connect(_refresh)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	resized.connect(_arrange)
	_arrange()
	_show_skin_pictures()
	await FighterPictures.ensure_skins(self, _fighter_id)
	if is_inside_tree():
		_show_skin_pictures()


# What changes while the screen is open (a purchase, a hack, or progress from another tab): the
# credits, trophies and Prestige badge, the power, health and damage, and which buttons work.
func _refresh() -> void:
	_credits_chip.text = Hacks.credits_amount(GameState.credits, GameState.active_hacks)
	_trophies_chip.text = str(GameState.trophies[_fighter_id])
	_badge.show_for_trophies(GameState.trophies[_fighter_id])
	var level: int = GameState.power_of(_fighter_id)
	_power_chip.text = Hacks.power_amount(level, GameState.active_hacks)
	var stats: Dictionary = Economy.stats(level, _type_id)
	_health_chip.text = str(stats["health"])
	_damage_chip.text = str(stats["damage"])
	var unlocked: bool = GameState.is_unlocked(_fighter_id)
	_select_button.disabled = not unlocked
	_select_button.text = Strings.t("fighters.select" if unlocked else "fighters.locked")
	_select_button.icon = Icons.get_icon("check" if unlocked else "lock")
	_unlock_button.visible = not unlocked and not _created
	_upgrade_button.visible = unlocked
	_change_button.visible = _created
	_change_button.disabled = not unlocked
	_inactive_label.visible = _created and not unlocked
	if unlocked:
		_refresh_upgrade()
	elif not _created:
		_refresh_unlock()
	_refresh_skins()


# The lock and price of the skins not owned, and **Buy** in place of **Select** while the
# previewed skin is not owned (spec 10, D12).
func _refresh_skins() -> void:
	_refresh_skin_actions()
	for button: SkinButton in _skin_row.get_children():
		if GameState.owns_skin(_fighter_id, button.skin_id):
			button.set_lock("")
		else:
			var cost: int = GameState.skin_price(_fighter_id, button.skin_id)
			button.set_lock(Shop.price_text(cost, GameState.active_hacks))
	var owned: bool = GameState.owns_skin(_fighter_id, _skin_id)
	_select_button.visible = owned
	_buy_skin_button.visible = not owned
	if owned:
		return
	if not GameState.is_unlocked(_fighter_id):
		_buy_skin_button.disabled = true
		_buy_skin_button.text = Strings.t(
			"fighters.unlockFirst", {"name": Fighters.get_fighter(_fighter_id)["name"]}
		)
		_buy_skin_button.icon = Icons.get_icon("lock")
		return
	var cost: int = GameState.skin_price(_fighter_id, _skin_id)
	var result: Dictionary = Shop.try_buy(GameState.credits, cost, GameState.active_hacks)
	_buy_skin_button.disabled = not result["ok"]
	_buy_skin_button.text = Shop.buy_text(result, GameState.active_hacks)
	_buy_skin_button.icon = Icons.get_icon("coin")


func _refresh_unlock() -> void:
	var rarity: String = Fighters.get_fighter(_fighter_id)["rarity"]
	var result: Dictionary = Economy.try_unlock(
		GameState.credits, Economy.unlock_price(rarity), GameState.active_hacks
	)
	_unlock_button.disabled = not result["ok"]
	_unlock_button.text = _action_text("fighters.unlockPrice", result)


func _refresh_upgrade() -> void:
	var level: int = GameState.power_levels.get(_fighter_id, Economy.MIN_POWER)
	var result: Dictionary = Economy.try_upgrade(GameState.credits, level, GameState.active_hacks)
	_upgrade_button.disabled = not result["ok"]
	_upgrade_button.text = _action_text("fighters.upgradePrice", result)
	var maxed: bool = result["reason"] == Economy.REASON_MAX_POWER
	_upgrade_button.icon = Icons.get_icon("bolt" if maxed else "coin")


# "Unlock · 160 C", "Unlock · free" with unlimited credits, "Need 40 more C" when short, and
# "Max power" for an upgrade at the limit (`price_key` is the key of the text with the price).
func _action_text(price_key: String, result: Dictionary) -> String:
	if result["ok"]:
		var price: String = Shop.price_text(result["cost"], GameState.active_hacks)
		return Strings.t(price_key, {"price": price})
	if result["reason"] == Economy.REASON_MAX_POWER:
		return Strings.t("fighters.maxPower")
	return Strings.t("common.needMore", {"credits": result["missing"]})


# Wide: the fighter on the left, the details on the right. Tall: one column.
func _arrange() -> void:
	_body.vertical = size.x <= size.y
	_show_type()
	# A created fighter's screen has one more row of buttons; on a short wide screen the margins
	# shrink so it still fits.
	var tight: bool = _created and _is_compact()
	_margin.add_theme_constant_override("margin_top", 8 if tight else 24)
	_margin.add_theme_constant_override("margin_bottom", 8 if tight else 16)
	_column.add_theme_constant_override("separation", 6 if tight else 12)
	_refresh_skin_actions()


# A wide screen that is not tall: a phone held sideways.
func _is_compact() -> bool:
	return size.x > size.y and size.y < COMPACT_HEIGHT


# The type's name and what it does under the rarity; on a short wide screen (a phone held
# sideways) there is no room for the extra line, so the name joins the rarity's line instead.
func _show_type() -> void:
	var fighter: Dictionary = Fighters.get_fighter(_fighter_id)
	var compact: bool = size.x > size.y and size.y < COMPACT_HEIGHT
	_type_label.visible = not compact
	_type_label.text = "%s · %s" % [FighterTypes.name_of(_type_id), FighterTypes.about(_type_id)]
	_rarity_label.text = Rarity.display_name(fighter["rarity"])
	if compact:
		_rarity_label.text += " · %s" % FighterTypes.name_of(_type_id)


func _build_skin_buttons(skins: Array) -> void:
	var group: ButtonGroup = ButtonGroup.new()
	for skin: Dictionary in skins:
		var button: SkinButton = SKIN_BUTTON.instantiate()
		button.name = String(skin["id"]).capitalize().replace(" ", "")
		_skin_row.add_child(button)
		var shown: Dictionary = skin.duplicate()
		var own_name: String = _own_skin_name(skin["id"])
		if not own_name.is_empty():
			shown["name"] = own_name
		button.setup(shown, group)
		button.button_pressed = skin["id"] == _skin_id
		button.pressed.connect(_on_skin_pressed.bind(skin["id"]))


# "Skin N" in the current language for an own skin of a created fighter, else an empty text (the
# Default skin and the catalogue's skins keep their names).
func _own_skin_name(skin_id: String) -> String:
	if not _created or not CreatedSkins.is_skin_id(skin_id):
		return ""
	return Strings.t("creator.skin.n", {"n": skin_id.trim_prefix(CreatedSkins.ID_PREFIX)})


# **Make a skin** until the fighter has five, then a line says so; **Change skin** for the
# previewed own skin. Only a fighter that can be used is edited, like **Change**.
func _refresh_skin_actions() -> void:
	var editable: bool = _created and GameState.is_unlocked(_fighter_id)
	var own: int = Fighters.get_fighter(_fighter_id)["skins"].size() - 1
	var full: bool = own >= CreatedSkins.MAX_SKINS
	_make_skin_button.visible = editable and not full
	_change_skin_button.visible = editable and CreatedSkins.is_skin_id(_skin_id)
	_skin_actions.visible = (
		_make_skin_button.visible or _change_skin_button.visible or _change_button.visible
	)
	# The heading says why there is no **Make a skin**; a short wide screen has no room for it.
	var compact: bool = _created and _is_compact()
	_skins_label.visible = not compact
	var heading: String = "creator.skins" if _created else "fighters.skins"
	if editable and full:
		_skins_label.text = Strings.t("creator.skinLimit", {"max": CreatedSkins.MAX_SKINS})
	else:
		_skins_label.text = Strings.t(heading)


func _show_skin_pictures() -> void:
	for button: SkinButton in _skin_row.get_children():
		button.set_picture(FighterPictures.cached_skin(_fighter_id, button.skin_id))


func _on_skin_pressed(skin_id: String) -> void:
	_skin_id = skin_id
	_stage.show_fighter(_fighter_id, _skin_id)
	_refresh_skins()


func _on_select_pressed() -> void:
	if GameState.select(_fighter_id, _skin_id):
		Screens.go_home()


func _on_buy_skin_pressed() -> void:
	if GameState.buy_skin(_fighter_id, _skin_id)["ok"]:
		_celebrate("common.newSkin")


func _on_unlock_pressed() -> void:
	if GameState.unlock(_fighter_id)["ok"]:
		_celebrate("fighters.unlocked")


func _on_upgrade_pressed() -> void:
	GameState.upgrade(_fighter_id)


# Opens the creator in change mode (`GameState.viewed_fighter` is this fighter).
func _on_change_pressed() -> void:
	if GameState.is_unlocked(_fighter_id):
		GameState.viewed_skin = ""
		Screens.go_to(Screens.CREATOR)


# Opens the creator in skin mode: a new skin (`CreatedSkins.NEW`) or the skin `skin_id`.
func _on_skin_editor_pressed(skin_id: String) -> void:
	if GameState.is_unlocked(_fighter_id):
		GameState.viewed_skin = skin_id
		Screens.go_to(Screens.CREATOR)


func _on_change_skin_pressed() -> void:
	_on_skin_editor_pressed(_skin_id)


func _apply_texts() -> void:
	_change_button.text = Strings.t("creator.change")
	_make_skin_button.text = Strings.t("creator.makeSkin")
	_change_skin_button.text = Strings.t("creator.changeSkin")
	_inactive_label.text = Strings.t("creator.inactive")
	if not _celebration_key.is_empty():
		_unlocked_label.text = Strings.t(_celebration_key)
	_show_type()
	for button: SkinButton in _skin_row.get_children():
		var own_name: String = _own_skin_name(button.skin_id)
		if not own_name.is_empty():
			button.rename(own_name)
		button.update_texts()
	_refresh()


# "UNLOCKED!" or "NEW SKIN!" (the key of the text) pops with a burst of stars (the hack screen's
# celebration) and goes away again.
func _celebrate(key: String) -> void:
	_celebration_key = key
	_unlocked_label.text = Strings.t(key)
	_unlocked_label.visible = true
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_celebration.play(self, _unlocked_label, CELEBRATION_COLOR)
	await get_tree().create_timer(Celebration.SECONDS).timeout
	if is_inside_tree():
		_unlocked_label.visible = false
		_celebration_key = ""
