class_name ControlsHelp
extends RefCounted
## The texts that say how to play (spec 16, D13): the start hint of Training and of a match, and
## the "How to play" section of the Info page. The numbers come from the rules, so the texts
## stay true when a rule changes. English only (spec 16, S23).

const KEYBOARD_HINT: String = (
	"Move: WASD or arrow keys\nShoot: Space\nSuper: E or right mouse button\n"
	+ "View: V or 1-8, light: L and K, colours: C"
)
const TOUCH_HINT: String = "Move: left stick, shoot: right stick\nSuper: the button above it"
const MORE_IN_INFO: String = "More in Info"


## The sections of "How to play", each `{"title", "text"}`.
static func how_to_play() -> Array[Dictionary]:
	return [
		{
			"title": "Controls",
			"text":
			(
				(
					"Keyboard: move with WASD or the arrow keys and shoot with Space (hold it to keep "
					+ "firing). Touch: move with the left stick; drag the right stick and let go to "
					+ "shoot that way, or tap it to shoot at the nearest target. Space and a tap fire "
					+ "at the nearest target in range (%d metres), or straight ahead. "
					+ "V switches the camera view, 1 to 8 choose one (%s). "
					+ "L switches the lighting (%s), K a saturation boost. "
					+ "C switches the colours (%s). "
					+ "Back goes home."
				)
				% [
					int(Combat.SHOT_RANGE),
					", ".join(_view_names()),
					", ".join(_light_names()),
					", ".join(_colour_names()),
				]
			),
		},
		{
			"title": "Match",
			"text":
			(
				(
					"You fight %d bots; Settings on the home screen chooses their level and how "
					+ "many (1 to %d). The last fighter standing wins. When the %d seconds are "
					+ "over with more than one fighter left, the match goes on for %d more "
					+ "seconds (overtime) and the rocks and bushes break apart, so nobody can "
					+ "hide. If more than one fighter is still in when overtime ends, it is a "
					+ "draw. Stop shooting and stay unhit for %d seconds and your health comes "
					+ "back."
				)
				% [
					MatchSettings.BOT_COUNT,
					MatchSettings.MAX_SETTINGS_BOTS,
					int(MatchSettings.MATCH_SECONDS),
					int(MatchSettings.OVERTIME_SECONDS),
					int(MatchSettings.HEAL_DELAY),
				]
			),
		},
		{
			"title": "Training",
			"text":
			(
				"Practise on %d dummies. A broken dummy comes back after %d seconds."
				% [ArenaLayout.dummies().size(), int(Combat.RESPAWN_SECONDS)]
			),
		},
		{"title": "Fighter types", "text": _types_text()},
		{
			"title": "Super and Hypercharge",
			"text":
			(
				(
					"Every shot that hits an enemy charges your Super; %d hits fill it. Press E or "
					+ "the right mouse button (on a touch screen, the Super button above the right "
					+ "stick) to fire your Super. Every type has its own: the Spreader's blast of "
					+ "%d big shots, the Tank's shockwave ring of %d shots, the Sharpshooter's beam "
					+ "that goes through everyone, the Thrower's bomb that explodes where it lands "
					+ "and the Speedy's dash that hurts what it touches. The shots fly farther, go "
					+ "through walls and do more damage. After %d Supers the next one is a "
					+ "Hypercharge: for %d seconds you glow, move %d%% faster, do %d%% more damage "
					+ "and the blast has %d shots (the ring %d, the dash lasts %s seconds). Bots "
					+ "charge and use Supers too, and it works in Training."
				)
				% [
					MatchSettings.HITS_TO_SUPER,
					MatchSettings.SUPER_SHOTS,
					FighterTypes.SUPERS["shockwave"]["count"],
					MatchSettings.SUPERS_PER_HYPERCHARGE,
					int(MatchSettings.HYPERCHARGE_SECONDS),
					roundi(MatchSettings.HYPERCHARGE_BOOST * 100.0),
					roundi(MatchSettings.HYPERCHARGE_BOOST * 100.0),
					MatchSettings.HYPER_SUPER_SHOTS,
					FighterTypes.SUPERS["shockwave"]["hyper_count"],
					String.num(FighterTypes.SUPERS["dash"]["hyper_seconds"]),
				]
			),
		},
		{
			"title": "Trophies and Prestige",
			"text":
			(
				(
					"A win gives your fighter +%d trophies. At every %d trophies it reaches a new "
					+ "Prestige."
				)
				% [MatchSettings.TROPHIES_PER_WIN, Prestige.TROPHIES_PER_LEVEL]
			),
		},
		{
			"title": "Credits and power",
			"text":
			(
				(
					"A match gives credits: %d for a win, %d for a defeat or when the time is up. "
					+ "Open a fighter on the Fighters screen to unlock it (%d credits for a Rare, "
					+ "%d for a Legendary) or to raise its power level (%d credits times the level "
					+ "you have). Each level adds %d%% health and damage."
				)
				% [
					MatchSettings.CREDITS_PER_WIN,
					MatchSettings.CREDITS_PER_DEFEAT,
					Economy.unlock_price("Rare"),
					Economy.unlock_price("Legendary"),
					Economy.UPGRADE_COST_PER_LEVEL,
					roundi(Economy.POWER_BONUS_PER_LEVEL * 100.0),
				]
			),
		},
		{
			"title": "Shop",
			"text":
			(
				(
					"Open Shop on the home screen to buy skins with credits: %d for an Epic, %d for "
					+ "a Mythic and %d for a Legendary skin. Every day one skin is the Skin of the "
					+ "day, %d%% off, shown first. A skin of a locked fighter can be bought once you "
					+ "unlock the fighter. On the Fighters screen you can try on a skin before you "
					+ "buy it."
				)
				% [
					Shop.price("Epic"),
					Shop.price("Mythic"),
					Shop.price("Legendary"),
					roundi(Shop.DAILY_DISCOUNT * 100.0),
				]
			),
		},
		{
			"title": "Play with friends",
			"text":
			(
				(
					"Open Play with friends on the home screen and create a room: you get a "
					+ "%d-letter code and a QR code. Up to %d friends on the same Wi-Fi join by "
					+ "typing the code or scanning the QR code. Choose the bots in Settings "
					+ "first; you start the match. Your friends are on your team against the "
					+ "bots, and shots do not hurt teammates. If a friend leaves, a bot takes "
					+ "their fighter and the match goes on; if you leave, the match ends in a "
					+ "draw for the others. Everyone keeps their own trophies and credits on "
					+ "their own device."
				)
				% [RoomProtocol.CODE_LENGTH, RoomProtocol.MAX_FRIENDS]
			),
		},
		{
			"title": "Hack codes",
			"text":
			(
				"Open Hack on the home screen. Type a code, or scan its QR code in the browser "
				+ "version. The code HYPERCHARGE makes every Super a Hypercharge and charges it "
				+ "faster."
			),
		},
	]


# One sentence for each fighter type: what it does, its range and its Super.
static func _types_text() -> String:
	var parts: PackedStringArray = ["Every fighter has a type that says how it attacks."]
	for type_id: String in FighterTypes.IDS:
		var numbers: Dictionary = FighterTypes.numbers(type_id)
		(
			parts
			. append(
				(
					"%s: %s. Range %s metres, Super: %s."
					% [
						FighterTypes.name_of(type_id),
						FighterTypes.about(type_id).to_lower(),
						String.num(numbers["attack"]["range"]),
						numbers["super_name"],
					]
				)
			)
		)
	return " ".join(parts)


# The camera views' names in the order of the keys 1 to 8.
static func _view_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for view_id: String in CameraViews.ids():
		names.append(CameraViews.view_name(view_id))
	return names


# The lighting presets' names in the order of `L`.
static func _light_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for preset_id: String in LightPresets.ids():
		names.append(LightPresets.preset_name(preset_id))
	return names


# The colour variations' names in the order of `C`.
static func _colour_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for variation_id: String in ColourVariations.ids():
		names.append(ColourVariations.variation_name(variation_id))
	return names
