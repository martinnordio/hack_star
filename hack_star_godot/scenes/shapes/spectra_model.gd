extends RefCounted
## Spectra (spec 15 D21, D22): a ghost magician who throws glowing cards. A shiny lavender ghost
## with a wavy tail instead of legs, a tall purple hat with a moon, stars and a gold band, a cape
## with a pink lining, a monocle and a curly moustache, a wand with a glowing star and six glowing
## playing cards that circle her. The cards, the cape, the hat and the ghost's tail move on their
## own in the idle (`animate`, called by `ShapeFighters.animate`); the ghost, the hat and the
## wand shine (`ToonMaterials.toon` with `shine`), the cards, the eyes and the stars glow. Built
## from shapes with `FighterModel`'s building blocks, so the run, the attack and the see-through
## work as for every fighter. An original look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("c2a4f5"),
		"ghost_dark": Color("8f6fd8"),
		"face": Color("efe4ff"),
		"cape": Color("3b1f7a"),
		"lining": Color("e0407f"),
		"hat": Color("2a1560"),
		"gold": Color("ffd23f"),
		"glove": Color("ffffff"),
		"ink": Color("1c1030"),
		"cheek": Color("ff8fb8"),
		"glow": Color("7ffcff"),
		"card": Color("fff6e0"),
		"card_red": Color("ff4f6d"),
		"card_blue": Color("4fb8ff"),
	},
	"pumpkin":
	{
		"main": Color("ff9a1f"),
		"ghost_dark": Color("d06a0a"),
		"face": Color("fff0d0"),
		"cape": Color("2a1a3a"),
		"lining": Color("ff6a1a"),
		"hat": Color("1a1a22"),
		"gold": Color("7fe05a"),
		"ink": Color("2a1a10"),
		"cheek": Color("ff6a3a"),
		"glow": Color("ffd23f"),
		"card": Color("ffe9b0"),
		"card_red": Color("ff6a1a"),
		"card_blue": Color("8a4fd8"),
		"extra": "scarf",
		"extra_color": Color("7fe05a"),
		"extra_trim": Color("2a1a3a"),
		"extra_r": 0.36,
	},
	"snow_ghost":
	{
		"main": Color("e6f6ff"),
		"ghost_dark": Color("9fc8e8"),
		"face": Color("ffffff"),
		"cape": Color("5a8ad0"),
		"lining": Color("ffffff"),
		"hat": Color("2a4a8a"),
		"gold": Color("c8f0ff"),
		"ink": Color("1a2a4a"),
		"cheek": Color("ffb8d0"),
		"glow": Color("bff4ff"),
		"card": Color("ffffff"),
		"card_red": Color("7fc8ff"),
		"card_blue": Color("3a7ad8"),
		"extra": "star_badge",
		"extra_color": Color("7fc8ff"),
		"extra_trim": Color("ffffff"),
		"extra_r": 0.36,
	},
	"rainbow":
	{
		"main": Color("4fe0a0"),
		"ghost_dark": Color("2ab880"),
		"face": Color("ffffff"),
		"cape": Color("ff4f6d"),
		"lining": Color("ffe14a"),
		"hat": Color("4f7bff"),
		"gold": Color("ffe14a"),
		"glow": Color("ffffff"),
		"card": Color("ffe14a"),
		"card_red": Color("ff4f6d"),
		"card_blue": Color("4f7bff"),
		"halo": Color("ff8fd8"),
		"extra": "wings",
		"extra_color": Color("ff4f6d"),
		"extra_trim": Color("4f7bff"),
		"extra_glow": Color("ffe14a"),
		"extra_r": 0.36,
	},
}
## The named parts that make the magician recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Hat", "Cape", "Cards"]
## The groups that move on their own in the idle (checked by `test_new_fighters_detail.gd`).
const MOVING: Array[String] = ["Cards", "Cape", "Hat", "Tail"]
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
const CARDS_AT: Vector3 = Vector3(0.0, 0.95, 0.0)
const CARDS_RADIUS: float = 1.0
const CARD_COUNT: int = 6
const TAIL_AT: Vector3 = Vector3(0.0, 0.5, 0.0)
const TAIL_PARTS: int = 7
const HEM_SCALLOPS: int = 6
const CAPE_AT: Vector3 = Vector3(0.0, 1.15, -0.33)
const HAT_AT: Vector3 = Vector3(0.0, 2.0, 0.0)
const HAND_AT: Vector3 = Vector3(0.82, 1.24, 0.07)
const SHINE: float = 0.6


static func build(model: FighterModel, look: Dictionary) -> void:
	_tail(model, look)
	_body(model, look)
	_arms(model, look)
	_wand(model, look)
	_cape(model, look)
	_cards(model, look)
	_head(model, look)
	_hat(model, look)


## Swings the tail, the cape and the hat and turns the cards; a running Spectra does it faster.
static func animate(model: FighterModel, time: float, state: Dictionary) -> void:
	var rush: float = 1.7 if state["running"] else 1.0
	var rig: Node3D = model.get_rig()
	var cards: Node3D = rig.get_node("Cards")
	cards.rotation.y = time * 0.9 * rush
	cards.position.y = CARDS_AT.y + sin(time * 2.4 * rush) * 0.06
	var tail: Node3D = rig.get_node("Tail")
	tail.rotation.y = sin(time * 2.0 * rush) * 0.3
	tail.rotation.x = sin(time * 1.5 * rush) * 0.1
	var cape: Node3D = model.get_body().get_node("Cape")
	cape.rotation.x = 0.08 + sin(time * 2.1 * rush) * 0.12
	var hat: Node3D = model.get_head().get_node("Hat")
	hat.rotation.z = sin(time * 1.6 * rush) * 0.1
	hat.rotation.x = sin(time * 2.3 * rush) * 0.05


static func _toon(color: Color, shine: float = 0.0) -> Material:
	return ToonMaterials.toon(color, Color.BLACK, 0.0, true, shine)


## A light: it glows in its own colour, shines and has no dark outline.
static func _light(color: Color, strength: float) -> Material:
	return ToonMaterials.toon(color, color, strength, false, SHINE)


## The ghost's lower body: a wavy tail of shiny spheres that thins out, in a scalloped hem.
static func _tail(model: FighterModel, look: Dictionary) -> void:
	var tail: Node3D = model.group(model.get_rig(), "Tail", TAIL_AT)
	var ghost: Material = _toon(look["main"], SHINE)
	var dark: Material = _toon(look["ghost_dark"], SHINE)
	for index: int in TAIL_PARTS:
		var part_at: Vector3 = Vector3(
			sin(index * 0.7) * 0.12, 0.48 - index * 0.06, -0.08 - index * 0.1
		)
		model.part(tail, FighterModel.sphere(0.3 - index * 0.035), ghost, part_at)
	for index: int in HEM_SCALLOPS:
		var angle: float = index / float(HEM_SCALLOPS) * TAU
		var hem_at: Vector3 = Vector3(cos(angle) * 0.33, 0.42, sin(angle) * 0.33)
		model.part(tail, FighterModel.sphere(0.12), dark, hem_at)


static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var torso: MeshInstance3D = model.part(
		body, FighterModel.capsule(0.36, 1.0), _toon(look["main"], SHINE), Vector3(0.0, 0.85, 0.0)
	)
	torso.name = "Torso"
	var gold: Material = _toon(look["gold"], SHINE)
	var tie: Material = _toon(look["lining"], SHINE)
	model.part(body, FighterModel.torus(0.2, 0.34), _toon(look["ghost_dark"]), Vector3(0, 1.24, 0))
	var side_turn: Vector3 = Vector3(0.0, 0.0, -PI / 2.0)
	for side: float in [-1.0, 1.0]:
		var tie_at: Vector3 = Vector3(side * 0.1, 1.17, 0.33)
		model.part(body, FighterModel.cone(0.1, 0.2), tie, tie_at, side_turn * side)
	model.part(body, FighterModel.sphere(0.06), tie, Vector3(0.0, 1.17, 0.35))
	for index: int in 3:
		var button_at: Vector3 = Vector3(0.0, 0.98 - index * 0.17, 0.36)
		model.part(body, FighterModel.sphere(0.045), gold, button_at)


## One arm hangs down, the other lifts the wand; white gloves with a cuff each.
static func _arms(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var sleeve: Material = _toon(look["main"], SHINE)
	var glove: Material = _toon(look["glove"])
	var cuff: Material = _toon(look["lining"])
	var down: Vector3 = Vector3(0.0, 0.0, -0.4)
	model.part(body, FighterModel.capsule(0.09, 0.5), sleeve, Vector3(-0.45, 0.98, 0.0), down)
	model.part(body, FighterModel.sphere(0.12), glove, Vector3(-0.56, 0.75, 0.03))
	model.part(body, FighterModel.cylinder(0.1, 0.1, 0.06), cuff, Vector3(-0.53, 0.8, 0.02), down)
	var out: Vector3 = Vector3(0.0, 0.0, -0.9)
	model.part(body, FighterModel.capsule(0.09, 0.5), sleeve, Vector3(0.6, 1.08, 0.05), out)
	model.part(body, FighterModel.sphere(0.12), glove, HAND_AT)
	model.part(body, FighterModel.cylinder(0.1, 0.1, 0.06), cuff, Vector3(0.76, 1.2, 0.06), out)


## A wand with gold ends and a glowing star at the tip: four rays and three sparkles.
static func _wand(model: FighterModel, look: Dictionary) -> void:
	var wand: Node3D = model.group(model.get_body(), "Wand", HAND_AT)
	var gold: Material = _toon(look["gold"], SHINE)
	var star: Material = _light(look["glow"], 0.9)
	var top: Vector3 = HAND_AT + Vector3(0.0, 0.5, 0.0)
	var shaft_at: Vector3 = HAND_AT + Vector3(0.0, 0.1, 0.0)
	model.part(wand, FighterModel.cylinder(0.025, 0.025, 0.8), _toon(look["ink"]), shaft_at)
	model.part(wand, FighterModel.sphere(0.04), gold, HAND_AT + Vector3(0.0, -0.3, 0.0))
	model.part(wand, FighterModel.sphere(0.04), gold, top - Vector3(0.0, 0.05, 0.0))
	model.part(wand, FighterModel.sphere(0.09), star, top + Vector3(0.0, 0.08, 0.0))
	for index: int in 4:
		var angle: float = index / 4.0 * TAU
		var ray_at: Vector3 = top + Vector3(cos(angle) * 0.15, 0.08 + sin(angle) * 0.15, 0.0)
		var ray_turn: Vector3 = Vector3(0.0, 0.0, angle - PI / 2.0)
		model.part(wand, FighterModel.cone(0.035, 0.12), star, ray_at, ray_turn)
	for index: int in 3:
		var spark_at: Vector3 = top + Vector3(0.2 + index * 0.1, 0.25 + index * 0.1, 0.05)
		model.part(wand, FighterModel.sphere(0.03), star, spark_at)


## A cape of five layered panels with a pink lining, a collar and a gold clasp; it sways.
static func _cape(model: FighterModel, look: Dictionary) -> void:
	var cape: Node3D = model.group(model.get_body(), "Cape", CAPE_AT)
	var cloth: Material = _toon(look["cape"], SHINE)
	var lining: Material = _toon(look["lining"], SHINE)
	for index: int in 5:
		var panel_at: Vector3 = CAPE_AT + Vector3(0.0, -0.2 * index, -0.03 * index)
		model.part(cape, FighterModel.box(0.7 + 0.08 * index, 0.24, 0.05), cloth, panel_at)
	for index: int in 5:
		var hem_at: Vector3 = CAPE_AT + Vector3((index - 2) * 0.17, -0.9, -0.13)
		model.part(cape, FighterModel.sphere(0.07), lining, hem_at)
	for side: float in [-1.0, 1.0]:
		var collar_at: Vector3 = Vector3(side * 0.28, 1.18, -0.2)
		model.part(cape, FighterModel.sphere(0.15), cloth, collar_at)
	model.part(cape, FighterModel.sphere(0.06), _toon(look["gold"], SHINE), Vector3(0, 1.17, 0.3))


## Six glowing cards that circle the ghost, each with a pip, and six small stars between them.
static func _cards(model: FighterModel, look: Dictionary) -> void:
	var cards: Node3D = model.group(model.get_rig(), "Cards", CARDS_AT)
	var faces: Array[Material] = [
		_light(look["card"], 0.5), _light(look["card_red"], 0.5), _light(look["card_blue"], 0.5)
	]
	var pip: Material = _toon(look["ink"])
	var star: Material = _light(look["gold"], 0.9)
	for index: int in CARD_COUNT:
		var angle: float = index / float(CARD_COUNT) * TAU
		var height: float = CARDS_AT.y + sin(index * 1.3) * 0.2
		var out: Vector3 = Vector3(cos(angle), 0.0, sin(angle))
		var card_at: Vector3 = Vector3(out.x * CARDS_RADIUS, height, out.z * CARDS_RADIUS)
		var card_turn: Vector3 = Vector3(0.12, PI / 2.0 - angle, 0.0)
		model.part(cards, FighterModel.box(0.26, 0.36, 0.02), faces[index % 3], card_at, card_turn)
		model.part(cards, FighterModel.sphere(0.045), pip, card_at + out * 0.025)
		var between: float = angle + PI / float(CARD_COUNT)
		var star_at: Vector3 = Vector3(
			cos(between) * CARDS_RADIUS, height + 0.15, sin(between) * CARDS_RADIUS
		)
		model.part(cards, FighterModel.sphere(0.04), star, star_at)


static func _head(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	model.part(head, FighterModel.sphere(HEAD_RADIUS), _toon(look["face"], SHINE), HEAD_AT)
	model.eyes(head, 1.7, HEAD_RADIUS, look["glow"])
	var blush: Material = ToonMaterials.toon(look["cheek"], Color.BLACK, 0.0, false)
	for side: float in [-1.0, 1.0]:
		var cheek_at: Vector3 = Vector3(side * 0.3, 1.54, 0.38)
		model.part(
			head, FighterModel.sphere(0.07), blush, cheek_at, Vector3.ZERO, Vector3(1, 0.6, 0.4)
		)
		var curl_at: Vector3 = Vector3(side * 0.12, 1.45, 0.46)
		var curl_turn: Vector3 = Vector3(0.0, 0.0, side * 0.5)
		model.part(
			head,
			FighterModel.sphere(0.07),
			_toon(look["ink"]),
			curl_at,
			curl_turn,
			Vector3(1.8, 0.5, 0.6)
		)
	model.part(
		head, FighterModel.box(0.12, 0.03, 0.03), _toon(look["ink"]), Vector3(0.0, 1.38, 0.47)
	)
	var monocle_at: Vector3 = Vector3(0.17, 1.7, 0.47)
	var monocle_turn: Vector3 = Vector3(PI / 2.0 - 0.2, 0.0, 0.0)
	model.part(
		head, FighterModel.torus(0.07, 0.11), _toon(look["gold"], SHINE), monocle_at, monocle_turn
	)


## A tall purple hat: a wide brim, a bent crown, a gold band and buckle, a moon, three stars and a
## glowing star on the tip. It tilts in the idle.
static func _hat(model: FighterModel, look: Dictionary) -> void:
	var hat: Node3D = model.group(model.get_head(), "Hat", HAT_AT)
	var cloth: Material = _toon(look["hat"], SHINE)
	var gold: Material = _toon(look["gold"], SHINE)
	var star: Material = _light(look["glow"], 0.9)
	model.part(hat, FighterModel.cylinder(0.64, 0.64, 0.06), cloth, HAT_AT)
	model.part(hat, FighterModel.cone(0.4, 0.8), cloth, HAT_AT + Vector3(0.0, 0.4, 0.0))
	var bent_at: Vector3 = HAT_AT + Vector3(0.0, 0.88, -0.1)
	model.part(hat, FighterModel.cone(0.14, 0.3), cloth, bent_at, Vector3(-0.6, 0.0, 0.0))
	model.part(hat, FighterModel.sphere(0.09), star, HAT_AT + Vector3(0.0, 1.0, -0.2))
	model.part(hat, FighterModel.torus(0.3, 0.44), gold, HAT_AT + Vector3(0.0, 0.1, 0.0))
	model.part(hat, FighterModel.box(0.14, 0.14, 0.04), gold, HAT_AT + Vector3(0.0, 0.1, 0.4))
	var moon_at: Vector3 = HAT_AT + Vector3(-0.1, 0.45, 0.28)
	model.part(hat, FighterModel.sphere(0.1), gold, moon_at)
	model.part(hat, FighterModel.sphere(0.09), cloth, moon_at + Vector3(0.05, 0.02, 0.04))
	for index: int in 3:
		var star_at: Vector3 = HAT_AT + Vector3(0.12 + index * 0.04, 0.3 + index * 0.17, 0.26)
		model.part(hat, FighterModel.sphere(0.035), star, star_at)
