class_name ScreenHeader
extends HBoxContainer
## The header of a screen: the Back button, the title and an empty `Balance` that is as wide as
## the Back button, so the title is centred. A title that is too long for that (German or Italian
## on a phone) takes the Balance's room, so the header is never wider than the screen. The three
## children are named `BackButton`, `Title` and `Balance`.

var _fitting: bool = false

@onready var _back: Control = $BackButton
@onready var _title: Control = $Title
@onready var _balance: Control = $Balance


func _ready() -> void:
	_title.minimum_size_changed.connect(_fit)
	_back.minimum_size_changed.connect(_fit)
	get_viewport().size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	if _fitting:
		return
	_fitting = true
	var back_width: float = _back.get_combined_minimum_size().x
	var room: float = get_viewport_rect().size.x - _side_margins()
	room -= _title.get_combined_minimum_size().x + 2.0 * get_theme_constant("separation")
	# The Balance is as wide as the Back button when both fit next to the title, else it is gone.
	var balance_width: float = back_width if room >= 2.0 * back_width else 0.0
	if not is_equal_approx(_balance.custom_minimum_size.x, balance_width):
		_balance.custom_minimum_size.x = balance_width
	_fitting = false


# The room the screen's margin container leaves on the two sides.
func _side_margins() -> float:
	var parent: Node = get_parent()
	while parent != null:
		if parent is MarginContainer:
			var margin: MarginContainer = parent
			return (
				margin.get_theme_constant("margin_left") + margin.get_theme_constant("margin_right")
			)
		parent = parent.get_parent()
	return 0.0
