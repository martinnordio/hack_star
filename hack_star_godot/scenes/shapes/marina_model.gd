extends RefCounted
## Marina (spec 15 D21, D22): a surfer girl who rides her own wave and splashes water. She stands
## on a board on a small curling wave, in a shiny teal wetsuit, with goggles pushed up, a flower in
## her hair, a shell necklace and a ponytail. The wave, the board, the splash drops and the
## ponytail move on their own in the idle (`animate`, called by `ShapeFighters.animate`); the
## suit, the board, the water and the goggles are shiny (`ToonMaterials.toon` with `shine`), the
## drops and the lenses glow. Built from shapes with `FighterModel`'s building blocks, so the run,
## the attack and the see-through work as for every fighter. An original look; nothing imported.

const LOOKS: Dictionary = {
	"default":
	{
		"main": Color("1bb39a"),
		"suit_dark": Color("0e6f66"),
		"skin": Color("f2c19a"),
		"hair": Color("f2a93b"),
		"board": Color("ff6f91"),
		"stripe": Color("fff1d6"),
		"wave": Color("2f8fe0"),
		"wave_light": Color("8fd3ff"),
		"foam": Color("ffffff"),
		"drop": Color("bff0ff"),
		"flower": Color("ff4f8b"),
		"flower_core": Color("ffd84a"),
		"goggle": Color("ffd84a"),
		"lens": Color("5fe0ff"),
	},
	"lava_surf":
	{
		"main": Color("ff5a1f"),
		"suit_dark": Color("8a1f0a"),
		"hair": Color("2a1a14"),
		"board": Color("ffd23f"),
		"wave": Color("ff7a1a"),
		"wave_light": Color("ffd23f"),
		"foam": Color("fff0c0"),
		"drop": Color("ffb347"),
		"flower": Color("ffd23f"),
		"flower_core": Color("ff4f1f"),
		"goggle": Color("2a2a2a"),
		"lens": Color("ff9a3a"),
		"extra": "wings",
		"extra_color": Color("ffd23f"),
		"extra_trim": Color("ff5a1f"),
		"extra_glow": Color("ff7a1a"),
		"extra_at": Vector3(0.0, 0.9, 0.0),
		"extra_r": 0.3,
		"extra_d": 0.3,
	},
	"tropical":
	{
		"main": Color("ff4fa8"),
		"suit_dark": Color("b81f6f"),
		"hair": Color("6a3a1a"),
		"board": Color("7fe05a"),
		"stripe": Color("ffffff"),
		"wave": Color("2fd0c0"),
		"wave_light": Color("b8fff0"),
		"drop": Color("e0fff8"),
		"flower": Color("ffd23f"),
		"flower_core": Color("ff6f00"),
		"goggle": Color("7fe05a"),
		"lens": Color("ffe14a"),
		"extra": "shades",
		"extra_color": Color("1a1a2a"),
		"extra_trim": Color("ff4fa8"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
	},
	"mermaid":
	{
		"main": Color("6a3fd8"),
		"suit_dark": Color("3a1f8a"),
		"skin": Color("f2d0b0"),
		"hair": Color("3ff0d0"),
		"board": Color("ff8ad0"),
		"wave": Color("3a5fe0"),
		"wave_light": Color("b8d8ff"),
		"drop": Color("e0f0ff"),
		"flower": Color("ff8ad0"),
		"flower_core": Color("ffffff"),
		"goggle": Color("ffd0f0"),
		"lens": Color("ff9af0"),
		"halo": Color("ff8ad0"),
		"extra": "crown",
		"extra_color": Color("ffd23f"),
		"extra_trim": Color("3ff0d0"),
		"extra_at": Vector3(0.0, 2.15, 0.0),
		"extra_r": 0.42,
	},
}
## The named parts that make the surfer recognisable (checked by `test_shape_fighters.gd`).
const IDEA_PARTS: Array[String] = ["Board", "Wave", "Splash"]
## The groups that move on their own in the idle (checked by `test_new_fighters_detail.gd`).
const MOVING: Array[String] = ["Wave", "Board", "Splash", "Ponytail"]
const HEAD_AT: Vector3 = Vector3(0.0, 1.65, 0.0)
const HEAD_RADIUS: float = 0.5
const BOARD_AT: Vector3 = Vector3(0.0, 0.1, 0.0)
const WAVE_AT: Vector3 = Vector3(0.0, 0.1, 0.0)
const SPLASH_AT: Vector3 = Vector3(0.0, 0.3, 0.0)
const PONYTAIL_AT: Vector3 = Vector3(0.0, 1.95, -0.42)
const CREST_PARTS: int = 8
const SPLASH_DROPS: int = 12
const PONYTAIL_PARTS: int = 7
const NECKLACE_SHELLS: int = 6
const SHINE: float = 0.6


static func build(model: FighterModel, look: Dictionary) -> void:
	_board(model, look)
	_wave(model, look)
	_splash(model, look)
	_legs(model, look)
	_body(model, look)
	_head(model, look)
	_ponytail(model, look)


## Moves the wave, the board, the splash drops and the ponytail; a running Marina rides faster.
static func animate(model: FighterModel, time: float, state: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var rush: float = 1.7 if state["running"] else 1.0
	var wave: Node3D = rig.get_node("Wave")
	wave.rotation.y = sin(time * 1.3 * rush) * 0.12
	wave.position.y = WAVE_AT.y + sin(time * 2.2 * rush) * 0.03
	var board: Node3D = rig.get_node("Board")
	board.rotation.x = sin(time * 1.7 * rush) * 0.05
	board.rotation.z = sin(time * 1.1 * rush + 1.0) * 0.04
	var splash: Node3D = rig.get_node("Splash")
	splash.rotation.y = time * 0.9 * rush
	splash.position.y = SPLASH_AT.y + sin(time * 3.0 * rush) * 0.05
	var ponytail: Node3D = model.get_head().get_node("Ponytail")
	ponytail.rotation.x = sin(time * 2.4 * rush) * 0.18
	ponytail.rotation.z = sin(time * 1.9 * rush) * 0.12


static func _toon(color: Color, shine: float = 0.0) -> Material:
	return ToonMaterials.toon(color, Color.BLACK, 0.0, true, shine)


## A light: it glows in its own colour, shines and has no dark outline.
static func _light(color: Color, strength: float) -> Material:
	return ToonMaterials.toon(color, color, strength, false, SHINE)


## The surfboard under her feet: a long rounded deck with two stripes, a wax ring and a fin.
static func _board(model: FighterModel, look: Dictionary) -> void:
	var board: Node3D = model.group(model.get_rig(), "Board", BOARD_AT)
	var deck_turn: Vector3 = Vector3(PI / 2.0, 0.0, 0.0)
	var deck_flat: Vector3 = Vector3(1.0, 1.0, 0.35)
	model.part(
		board,
		FighterModel.capsule(0.27, 1.7),
		_toon(look["board"], SHINE),
		BOARD_AT,
		deck_turn,
		deck_flat
	)
	var stripe: Material = _toon(look["stripe"])
	for side: float in [-1.0, 1.0]:
		var stripe_at: Vector3 = BOARD_AT + Vector3(side * 0.11, 0.1, 0.0)
		model.part(board, FighterModel.box(0.06, 0.02, 1.2), stripe, stripe_at)
	var wax_at: Vector3 = BOARD_AT + Vector3(0.0, 0.1, 0.45)
	model.part(board, FighterModel.torus(0.07, 0.13), stripe, wax_at)
	var fin_at: Vector3 = BOARD_AT + Vector3(0.0, 0.0, -0.7)
	model.part(
		board, FighterModel.cone(0.07, 0.26), _toon(look["suit_dark"]), fin_at, Vector3(-0.5, 0, 0)
	)


## The wave she rides: a blue base, a curling crest behind her with foam on the lip and bubbles
## round the base.
static func _wave(model: FighterModel, look: Dictionary) -> void:
	var wave: Node3D = model.group(model.get_rig(), "Wave", WAVE_AT)
	var water: Material = _toon(look["wave"], SHINE)
	var light: Material = _toon(look["wave_light"], SHINE)
	var foam: Material = _toon(look["foam"])
	model.part(wave, FighterModel.cylinder(0.95, 1.05, 0.12), water, Vector3(0.0, 0.04, 0.0))
	for index: int in CREST_PARTS:
		var t: float = index / float(CREST_PARTS - 1)
		var crest_at: Vector3 = Vector3((t - 0.5) * 1.9, 0.16 + sin(t * PI) * 0.34, -0.6 - t * 0.0)
		var radius: float = 0.2 + sin(t * PI) * 0.06
		model.part(wave, FighterModel.sphere(radius), light if index % 2 == 0 else water, crest_at)
	for index: int in 4:
		var t: float = (index + 1.5) / 6.0
		var lip_at: Vector3 = Vector3((t - 0.5) * 1.9, 0.5 + sin(t * PI) * 0.2, -0.62)
		model.part(wave, FighterModel.sphere(0.1), foam, lip_at)
	for index: int in 6:
		var angle: float = index / 6.0 * TAU + 0.3
		var bubble_at: Vector3 = Vector3(cos(angle) * 0.95, 0.1, sin(angle) * 0.95)
		model.part(wave, FighterModel.sphere(0.06 + 0.02 * (index % 2)), foam, bubble_at)


## Drops of water that circle her: they glow and shine.
static func _splash(model: FighterModel, look: Dictionary) -> void:
	var splash: Node3D = model.group(model.get_rig(), "Splash", SPLASH_AT)
	var drop: Material = _light(look["drop"], 0.5)
	for index: int in SPLASH_DROPS:
		var angle: float = index / float(SPLASH_DROPS) * TAU
		var height: float = 0.25 + 0.55 * (index % 3) * 0.5 + 0.15
		var drop_at: Vector3 = Vector3(cos(angle) * 1.05, height, sin(angle) * 1.05)
		model.part(splash, FighterModel.sphere(0.05 + 0.02 * (index % 3)), drop, drop_at)


static func _legs(model: FighterModel, look: Dictionary) -> void:
	var rig: Node3D = model.get_rig()
	var suit: Material = _toon(look["main"], SHINE)
	var skin: Material = _toon(look["skin"])
	var band: Material = _toon(look["suit_dark"])
	var pad: Material = _toon(look["board"], SHINE)
	for side: float in [-1.0, 1.0]:
		model.part(rig, FighterModel.capsule(0.12, 0.55), skin, Vector3(side * 0.17, 0.42, 0.0))
		var foot_at: Vector3 = Vector3(side * 0.18, 0.2, 0.07)
		model.part(
			rig, FighterModel.sphere(0.14), skin, foot_at, Vector3.ZERO, Vector3(1, 0.6, 1.4)
		)
		model.part(rig, FighterModel.sphere(0.1), pad, Vector3(side * 0.17, 0.46, 0.1))
		model.part(
			rig, FighterModel.cylinder(0.13, 0.13, 0.08), band, Vector3(side * 0.17, 0.3, 0.0)
		)
	model.part(rig, FighterModel.cylinder(0.34, 0.3, 0.25), suit, Vector3(0.0, 0.68, 0.0))


static func _body(model: FighterModel, look: Dictionary) -> void:
	var body: Node3D = model.get_body()
	var torso: MeshInstance3D = model.part(
		body, FighterModel.capsule(0.3, 0.9), _toon(look["main"], SHINE), Vector3(0.0, 0.92, 0.0)
	)
	torso.name = "Torso"
	var dark: Material = _toon(look["suit_dark"])
	var stripe: Material = _toon(look["stripe"])
	model.part(body, FighterModel.torus(0.2, 0.34), dark, Vector3(0.0, 1.3, 0.0))
	for height: float in [0.85, 1.05]:
		model.part(body, FighterModel.torus(0.27, 0.35), stripe, Vector3(0.0, height, 0.0))
	model.part(
		body, FighterModel.cylinder(0.33, 0.33, 0.07), _toon(look["board"]), Vector3(0, 0.62, 0)
	)
	var shell: Material = _toon(look["stripe"], SHINE)
	for index: int in NECKLACE_SHELLS:
		var angle: float = (index / float(NECKLACE_SHELLS - 1) - 0.5) * PI * 0.9
		var shell_at: Vector3 = Vector3(
			sin(angle) * 0.27, 1.22 - cos(angle) * 0.06, cos(angle) * 0.27
		)
		model.part(body, FighterModel.sphere(0.04), shell, shell_at)
	model.part(
		body,
		FighterModel.sphere(0.07),
		shell,
		Vector3(0.0, 1.14, 0.31),
		Vector3.ZERO,
		Vector3(1, 1.3, 0.6)
	)
	var skin: Material = _toon(look["skin"])
	var wrist: Material = _toon(look["board"])
	var down: Vector3 = Vector3(0.0, 0.0, -0.4)
	model.part(body, FighterModel.capsule(0.09, 0.5), skin, Vector3(-0.45, 0.98, 0.0), down)
	model.part(body, FighterModel.sphere(0.11), skin, Vector3(-0.56, 0.75, 0.03))
	model.part(body, FighterModel.cylinder(0.1, 0.1, 0.06), wrist, Vector3(-0.53, 0.8, 0.02), down)
	var out: Vector3 = Vector3(0.0, 0.0, -0.9)
	model.part(body, FighterModel.capsule(0.09, 0.5), skin, Vector3(0.6, 1.08, 0.05), out)
	model.part(body, FighterModel.sphere(0.11), skin, Vector3(0.82, 1.24, 0.07))
	model.part(body, FighterModel.cylinder(0.1, 0.1, 0.06), wrist, Vector3(0.76, 1.2, 0.06), out)


static func _head(model: FighterModel, look: Dictionary) -> void:
	var head: Node3D = model.get_head()
	var skin: Material = _toon(look["skin"])
	var hair: Material = _toon(look["hair"], SHINE)
	model.part(head, FighterModel.sphere(HEAD_RADIUS), skin, HEAD_AT)
	var cap_at: Vector3 = Vector3(0.0, 1.82, -0.08)
	model.part(head, FighterModel.sphere(0.54), hair, cap_at, Vector3.ZERO, Vector3(1.0, 0.8, 1.0))
	for side: float in [-1.0, 0.0, 1.0]:
		var bang_at: Vector3 = Vector3(side * 0.24, 1.9, 0.36 - absf(side) * 0.06)
		model.part(head, FighterModel.sphere(0.13), hair, bang_at)
	for side: float in [-1.0, 1.0]:
		var lock_at: Vector3 = Vector3(side * 0.47, 1.52, 0.02)
		model.part(
			head, FighterModel.sphere(0.12), hair, lock_at, Vector3.ZERO, Vector3(0.8, 2.0, 0.8)
		)
	model.eyes(head, 1.7, HEAD_RADIUS)
	var blush: Material = ToonMaterials.toon(look["flower"], Color.BLACK, 0.0, false)
	for side: float in [-1.0, 1.0]:
		model.part(
			head,
			FighterModel.sphere(0.07),
			blush,
			Vector3(side * 0.28, 1.55, 0.4),
			Vector3.ZERO,
			Vector3(1, 0.6, 0.4)
		)
	model.part(
		head, FighterModel.box(0.14, 0.03, 0.03), _toon(look["suit_dark"]), Vector3(0.0, 1.44, 0.47)
	)
	_goggles(model, look)
	_flower(model, look)


## Goggles pushed up on the hair: two shiny frames, two glowing lenses and a bridge.
static func _goggles(model: FighterModel, look: Dictionary) -> void:
	var goggles: Node3D = model.group(model.get_head(), "Goggles", Vector3(0.0, 2.02, 0.3))
	var frame: Material = _toon(look["goggle"], SHINE)
	var lens: Material = _light(look["lens"], 0.4)
	var face_up: Vector3 = Vector3(PI / 2.0 - 0.45, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		var lens_at: Vector3 = Vector3(side * 0.17, 2.02, 0.3)
		model.part(goggles, FighterModel.torus(0.09, 0.14), frame, lens_at, face_up)
		model.part(goggles, FighterModel.cylinder(0.09, 0.09, 0.03), lens, lens_at, face_up)
	model.part(goggles, FighterModel.box(0.1, 0.04, 0.04), frame, Vector3(0.0, 2.02, 0.3))


## A flower behind the ear: five petals round a core.
static func _flower(model: FighterModel, look: Dictionary) -> void:
	var flower: Node3D = model.group(model.get_head(), "Flower", Vector3(0.38, 1.95, 0.05))
	var petal: Material = _toon(look["flower"], SHINE)
	for index: int in 5:
		var angle: float = index / 5.0 * TAU
		var petal_at: Vector3 = Vector3(0.38 + cos(angle) * 0.1, 1.95 + sin(angle) * 0.1, 0.1)
		model.part(flower, FighterModel.sphere(0.07), petal, petal_at)
	model.part(
		flower, FighterModel.sphere(0.06), _toon(look["flower_core"]), Vector3(0.38, 1.95, 0.14)
	)


## A ponytail of seven shiny spheres from a tie at the back of the head; it swings in the idle.
static func _ponytail(model: FighterModel, look: Dictionary) -> void:
	var tail: Node3D = model.group(model.get_head(), "Ponytail", PONYTAIL_AT)
	var hair: Material = _toon(look["hair"], SHINE)
	model.part(tail, FighterModel.sphere(0.08), _toon(look["board"]), PONYTAIL_AT)
	for index: int in PONYTAIL_PARTS:
		var tail_at: Vector3 = Vector3(
			sin(index * 0.5) * 0.05, 1.9 - index * 0.17, -0.45 - sin(index * 0.45) * 0.25
		)
		model.part(tail, FighterModel.sphere(0.13 - index * 0.012), hair, tail_at)
