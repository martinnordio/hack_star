class_name LobbyScreen
extends Control
## The lobby of a room (spec 14, D14, D16, D20): the code in big letters and its QR code, one row
## per person in the room, and for the host the Settings summary and **Start**. A friend waits
## for the host's `start` message and opens the friend's match; when the room is over the screen
## says why and has a **Home** button. After a match the same screen is the way back to a new one.
## A line names the room's world and size (spec 18, D15): the host's choice, which every friend
## plays even when it is locked for them.

const MESSAGE_COLOR: Color = Color(0.94, 0.95, 1.0)
const ERROR_COLOR: Color = Color(1.0, 0.55, 0.5)
const POWER_COLOR: Color = Color(1.0, 0.6, 0.15)
const CHIP: PackedScene = preload("res://scenes/ui/icon_chip.tscn")
const PICTURE_SIZE: Vector2 = Vector2(96.0, 120.0)
## The reason shown when the room is gone and the server gave none (`RoomProtocol.error_text`).
const NOT_IN_ROOM: String = "not-in-room"

## How a screen is opened; a test replaces it to stay on this screen.
var go_to: Callable = Screens.go_to
## Decides which fighters the bots get; a test seeds it.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _shown_code: String = ""
var _reason: String = ""
var _pictures: Dictionary[int, TextureRect] = {}

@onready var _back_button: Button = $Margin/Column/Header/BackButton
@onready var _title: Label = $Margin/Column/Header/Title
@onready var _scroll: ScrollContainer = $Margin/Column/Scroll
@onready var _code_label: Label = $Margin/Column/Scroll/Content/CodeLabel
@onready var _qr_picture: TextureRect = $Margin/Column/Scroll/Content/QrPicture
@onready var _qr_hint: Label = $Margin/Column/Scroll/Content/QrHint
@onready var _address_label: Label = $Margin/Column/Scroll/Content/AddressLabel
@onready var _members: VBoxContainer = $Margin/Column/Scroll/Content/Members
@onready var _settings_label: Label = $Margin/Column/Scroll/Content/SettingsLabel
@onready var _count_label: Label = $Margin/Column/Scroll/Content/CountLabel
@onready var _world_label: Label = $Margin/Column/Scroll/Content/WorldLabel
@onready var _status_label: Label = $Margin/Column/Footer/StatusLabel
@onready var _start_button: Button = $Margin/Column/Footer/StartButton
@onready var _home_button: Button = $Margin/Column/Footer/HomeButton


func _ready() -> void:
	_start_button.icon = Icons.get_icon("play")
	_home_button.icon = Icons.get_icon("home")
	_start_button.pressed.connect(start_match)
	_home_button.pressed.connect(_on_home_pressed)
	_back_button.pressed.connect(_on_back_pressed)
	_address_label.text = QrPage.game_address()
	RoomClient.room_changed.connect(_refresh)
	RoomClient.message_received.connect(_on_message)
	Profile.language_changed.connect(_apply_texts)
	_apply_texts()
	# The host may have started a new match while this friend was still on the result screen.
	var waiting: Dictionary = RoomClient.pending_start
	if not waiting.is_empty() and RoomClient.state.status == RoomState.Status.IN_ROOM:
		_enter_guest(waiting)


func _exit_tree() -> void:
	if RoomClient.room_changed.is_connected(_refresh):
		RoomClient.room_changed.disconnect(_refresh)
	if RoomClient.message_received.is_connected(_on_message):
		RoomClient.message_received.disconnect(_on_message)


## The host starts the match for everyone in the room: the start message goes to the friends and
## this device opens its own match. Friends are optional, so it is always possible.
func start_match() -> void:
	var state: RoomState = RoomClient.state
	if RoomClient.role != RoomClient.Role.HOST or state.status != RoomState.Status.IN_ROOM:
		return
	var start: Dictionary = RoomMatch.plan_start(
		GameState.match_settings,
		state.members,
		GameState.world,
		GameState.world_size,
		Fighters.ids(),
		rng
	)
	RoomClient.start_info = start
	RoomClient.send(start)
	go_to.call(Screens.MATCH)


# Back leaves the room (the Back button itself goes home).
func _on_back_pressed() -> void:
	RoomClient.leave()


func _on_home_pressed() -> void:
	RoomClient.leave()
	go_to.call(Screens.HOME)


func _on_message(message: Dictionary) -> void:
	if message.get("type") == "start" and RoomClient.role == RoomClient.Role.FRIEND:
		_enter_guest(message)


# A friend gets the host's start: a good one opens the match in the host's world and size (the
# friend's own choice is not touched), a bad one (another version of the game) leaves the room.
func _enter_guest(start: Dictionary) -> void:
	RoomClient.pending_start = {}
	if not RoomMatch.is_valid(start):
		RoomClient.leave()
		_reason = "version"
		_refresh()
		return
	RoomClient.start_info = start
	go_to.call(Screens.GUEST)


# Writes every text of this screen in the current language (D4).
func _apply_texts() -> void:
	_title.text = Strings.t("lobby.title")
	_qr_hint.text = Strings.t("lobby.qrHint")
	_start_button.text = Strings.t("lobby.start")
	_home_button.text = Strings.t("match.home")
	_refresh()


func _refresh() -> void:
	var state: RoomState = RoomClient.state
	var in_room: bool = state.status == RoomState.Status.IN_ROOM
	var host: bool = in_room and RoomClient.role == RoomClient.Role.HOST
	_scroll.visible = in_room
	_start_button.visible = host
	_home_button.visible = not in_room
	_settings_label.visible = host
	_count_label.visible = host
	_status_label.visible = not host
	if not in_room:
		var reason: String = _reason if not _reason.is_empty() else state.error
		_status_label.text = RoomProtocol.error_text(NOT_IN_ROOM if reason.is_empty() else reason)
		_status_label.add_theme_color_override("font_color", ERROR_COLOR)
		return
	_status_label.text = Strings.t("lobby.waiting")
	_status_label.add_theme_color_override("font_color", MESSAGE_COLOR)
	_code_label.text = state.code
	if state.code != _shown_code:
		_shown_code = state.code
		_qr_picture.texture = QrImage.texture_for(RoomLink.link(QrPage.game_address(), state.code))
	_rebuild_members()
	_show_world(host)
	if host:
		var settings: MatchSettings = GameState.match_settings
		_settings_label.text = settings.summary()
		_count_label.text = RoomMatch.lineup_text(settings.bot_count, state.people())


# The world line: the host's own choice for the host; for a friend the world of the host's
# newest start, which it knows after the first match (nothing before).
func _show_world(host: bool) -> void:
	var place: Dictionary = {}
	if host:
		place = {"world": GameState.world, "size": GameState.world_size}
	else:
		for info: Dictionary in [RoomClient.pending_start, RoomClient.start_info]:
			if RoomMatch.is_valid(info):
				place = RoomMatch.place_of(info)
				break
	_world_label.visible = not place.is_empty()
	if not place.is_empty():
		_world_label.text = Strings.t(
			"lobby.world",
			{
				"world": Worlds.world_name(place["world"]),
				"size": WorldSizes.size_name(place["size"])
			}
		)


func _rebuild_members() -> void:
	for child: Node in _members.get_children():
		_members.remove_child(child)
		child.free()
	_pictures.clear()
	for member: Dictionary in RoomClient.state.members:
		_members.add_child(_member_row(member))
	_load_pictures()


func _member_row(member: Dictionary) -> Control:
	var slot: int = member["slot"]
	var fighter_id: String = member["fighter"]
	var row: PanelContainer = PanelContainer.new()
	row.name = "Member%d" % slot
	row.theme_type_variation = &"CardPanel"
	var line: HBoxContainer = HBoxContainer.new()
	line.name = "Line"
	line.add_theme_constant_override("separation", 16)
	row.add_child(line)
	var picture: TextureRect = TextureRect.new()
	picture.name = "Picture"
	picture.texture = FighterPictures.cached_skin(fighter_id, member["skin"])
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = PICTURE_SIZE
	line.add_child(picture)
	_pictures[slot] = picture
	var names: VBoxContainer = VBoxContainer.new()
	names.name = "Names"
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(names)
	var who: Label = Label.new()
	who.name = "Who"
	who.text = _who_text(slot)
	who.theme_type_variation = &"SubheadingLabel"
	names.add_child(who)
	var fighter: Label = Label.new()
	fighter.name = "Fighter"
	fighter.text = RoomProtocol.display_name(member)
	names.add_child(fighter)
	var power: IconChip = CHIP.instantiate()
	power.name = "Power"
	power.icon_name = "bolt"
	power.icon_color = POWER_COLOR
	power.text = str(member["power"])
	power.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(power)
	return row


func _who_text(slot: int) -> String:
	if slot == RoomClient.state.slot:
		return Strings.t("lobby.you")
	if slot == 0:
		return Strings.t("lobby.host")
	return Strings.t("lobby.friend", {"n": slot})


# Renders the pictures the cache does not have yet (none in a run without a renderer).
func _load_pictures() -> void:
	for member: Dictionary in RoomClient.state.members:
		if CreatedFighters.is_created_id(member["fighter"]):
			await FighterPictures.ensure_one(self, member["fighter"], member["skin"])
		else:
			await FighterPictures.ensure_skins(self, member["fighter"])
		if not is_inside_tree():
			return
	for member: Dictionary in RoomClient.state.members:
		var picture: TextureRect = _pictures.get(member["slot"])
		if picture != null and is_instance_valid(picture):
			picture.texture = FighterPictures.cached_skin(member["fighter"], member["skin"])
