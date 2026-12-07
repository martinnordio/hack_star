extends Control
## The result screen after a match (spec 07, D10): Victory, Defeat with the place, or Time's up,
## the player's fighter, the credits of the match ("+100 C" with the coin icon, hidden without a
## `credits` key), **Play again** and **Home**. It reads `GameState.last_result`; with no
## result it goes home. The trophy part shows the reward of the match
## (`last_result["reward"]`): the change, the count and the bar count up; a new Prestige is
## celebrated.

## Content height below which the fighter is hidden so the trophy part and the buttons fit.
const SHORT_HEIGHT: float = 700.0
## Seconds the count takes.
const COUNT_SECONDS: float = 1.0
const VICTORY_COLOR: Color = Color(1.0, 0.84, 0.2)
const DEFEAT_COLOR: Color = Color(1.0, 0.5, 0.5)
const GAIN_COLOR: Color = Color(0.45, 0.95, 0.5)
const LOSS_COLOR: Color = Color(1.0, 0.5, 0.5)

var _reward: Dictionary = {}
var _count_tween: Tween
var _celebrated: bool = false
# The trophies the count shows now.
var _shown: int = 0

@onready var _heading: Label = $Margin/Column/Heading
@onready var _line: Label = $Margin/Column/Line
@onready var _credits_chip: IconChip = $Margin/Column/CreditsChip
@onready var _world_coins_chip: IconChip = $Margin/Column/WorldCoinsChip
@onready var _body: BoxContainer = $Margin/Column/Body
@onready var _stage: FighterStage = $Margin/Column/Body/FighterStage
@onready var _trophy_panel: Control = $Margin/Column/TrophyPanel
@onready var _trophy_icon: TextureRect = $Margin/Column/TrophyPanel/TrophyIcon
@onready var _change_label: Label = $Margin/Column/TrophyPanel/Trophies/ChangeLabel
@onready var _count_label: Label = $Margin/Column/TrophyPanel/Trophies/CountLabel
@onready var _bar: ProgressBar = $Margin/Column/TrophyPanel/Trophies/PrestigeBar
@onready var _celebration: Control = $Margin/Column/TrophyPanel/Trophies/Celebration
@onready var _prestige_label: Label = $Margin/Column/TrophyPanel/Trophies/Celebration/PrestigeLabel
@onready var _badge: PrestigeBadge = $Margin/Column/TrophyPanel/Trophies/Celebration/PrestigeBadge
@onready var _burst: CPUParticles2D = $Margin/Column/TrophyPanel/Trophies/Celebration/Burst
@onready var _controls: Control = $Margin/Column/Body/Controls
@onready var _play_again_button: Button = $Margin/Column/Body/Controls/PlayAgainButton
@onready var _home_button: Button = $Margin/Column/Body/Controls/HomeButton


func _ready() -> void:
	var result: Dictionary = GameState.last_result
	if result.is_empty():
		Screens.go_home.call_deferred()
		return
	_play_again_button.icon = Icons.get_icon("play")
	_home_button.icon = Icons.get_icon("home")
	_trophy_icon.texture = Icons.get_icon("trophy")
	_trophy_icon.modulate = Rarity.LEGENDARY_GOLD
	_play_again_button.pressed.connect(_on_play_again_pressed)
	_home_button.pressed.connect(_on_home_pressed)
	resized.connect(_arrange)
	_arrange()
	_show_result(result)
	Profile.language_changed.connect(_apply_texts)


# Wide: the fighter on the left, the buttons on the right. Tall: one column.
func _arrange() -> void:
	var wide: bool = size.x > size.y
	_body.vertical = not wide
	_controls.size_flags_vertical = Control.SIZE_EXPAND_FILL if wide else Control.SIZE_FILL
	var short: bool = size.y < SHORT_HEIGHT
	_stage.visible = not short
	_heading.add_theme_font_size_override("font_size", 56 if short else 96)
	_play_again_button.custom_minimum_size.y = 72.0 if short else 120.0
	_play_again_button.add_theme_font_size_override("font_size", 40 if short else 60)
	_home_button.custom_minimum_size.y = 64.0 if short else 80.0


func _show_result(result: Dictionary) -> void:
	match result["outcome"]:
		Match.Result.VICTORY:
			_heading.add_theme_color_override("font_color", VICTORY_COLOR)
		Match.Result.DEFEAT:
			_heading.add_theme_color_override("font_color", DEFEAT_COLOR)
	_stage.show_fighter(result["fighter"], result["skin"])
	_credits_chip.visible = result.has("credits")
	_world_coins_chip.visible = int(result.get("world_coins", 0)) > 0
	_show_trophies(result.get("reward", {}))
	_apply_texts()


# Writes every text of this screen in the current language (also when the language changes).
func _apply_texts() -> void:
	var result: Dictionary = GameState.last_result
	if result.is_empty():
		return
	var team: bool = result.get("team_size", 1) > 1
	match result["outcome"]:
		Match.Result.VICTORY:
			_heading.text = Strings.t("match.victory")
			_line.text = Strings.t("match.teamWon" if team else "match.youWon")
		Match.Result.DEFEAT:
			_heading.text = Strings.t("match.defeat")
			_line.text = Strings.t(
				"match.teamFinished" if team else "match.youFinished",
				{"place": Match.ordinal(result["place"])}
			)
		_:
			_heading.text = Strings.t("match.timeUp")
			_line.text = Strings.t("match.draw")
	_credits_chip.text = Strings.t("match.credits", {"credits": result.get("credits", 0)})
	_world_coins_chip.text = Strings.t(
		"worlds.resultCoins", {"coins": int(result.get("world_coins", 0))}
	)
	_play_again_button.text = Strings.t("match.playAgain")
	_home_button.text = Strings.t("match.home")
	if not _reward.is_empty():
		_prestige_label.text = Strings.t("match.prestige", {"level": _reward["prestige_after"]})
		_write_change()


func _show_trophies(reward: Dictionary) -> void:
	_trophy_panel.visible = not reward.is_empty()
	if reward.is_empty():
		return
	_reward = reward
	var after: int = reward["after"]
	_bar.min_value = Prestige.floor_of(after)
	_bar.max_value = Prestige.next_at(after)
	_badge.show_for_trophies(after)
	_apply_count(0.0)
	_count_tween = create_tween()
	_count_tween.tween_method(_apply_count, 0.0, 1.0, COUNT_SECONDS)


## Jumps the count to its end (the tests; no input calls it).
func finish_count() -> void:
	if _reward.is_empty():
		return
	if _count_tween != null:
		_count_tween.kill()
	_apply_count(1.0)


# Shows the count at `progress` (0 to 1) between the old and the new trophies.
func _apply_count(progress: float) -> void:
	var before: int = _reward["before"]
	var after: int = _reward["after"]
	_shown = roundi(lerpf(before, after, progress))
	var shown: int = _shown
	_write_change()
	var change_color: Color = Color.WHITE
	if shown > before:
		change_color = GAIN_COLOR
	elif shown < before:
		change_color = LOSS_COLOR
	_change_label.add_theme_color_override("font_color", change_color)
	_count_label.text = "%d / %d" % [shown, Prestige.next_at(after)]
	_bar.value = shown
	if not _celebrated and _reward["prestige_after"] > _reward["prestige_before"]:
		if shown >= Prestige.floor_of(after):
			_celebrate()


func _write_change() -> void:
	_change_label.text = Strings.t(
		"match.trophies", {"change": "%+d" % (_shown - int(_reward["before"]))}
	)


func _celebrate() -> void:
	_celebrated = true
	_celebration.visible = true
	await get_tree().process_frame
	_celebration.pivot_offset = _celebration.size / 2.0
	_celebration.scale = Vector2.ONE * 0.6
	var pop: Tween = create_tween()
	pop.tween_property(_celebration, "scale", Vector2.ONE * 1.1, 0.25)
	pop.tween_property(_celebration, "scale", Vector2.ONE, 0.15)
	_burst.color = Rarity.LEGENDARY_GOLD
	_burst.position = _celebration.size / 2.0
	_burst.restart()


func _on_play_again_pressed() -> void:
	if not GameState.last_result.get("room", false):
		Screens.go_to(Screens.MATCH)
		return
	# A room match: back to the lobby; the host tells the friends, who wait there.
	if RoomClient.role == RoomClient.Role.HOST:
		RoomClient.send(RoomProtocol.lobby())
	Screens.go_to(Screens.LOBBY)


func _on_home_pressed() -> void:
	if GameState.last_result.get("room", false):
		RoomClient.leave()
	Screens.go_home()
