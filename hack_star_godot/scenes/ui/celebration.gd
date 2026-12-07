class_name Celebration
extends RefCounted
## The short celebration of a good result (a hack code, an unlocked fighter): the label pops
## and a burst of stars flies out of it. Both are over within two seconds (spec 09, S7 and D7).

## The celebration is over after this many seconds.
const SECONDS: float = 1.8
const STAR_COUNT: int = 40
const STAR_TEXTURE_SIZE: int = 32

static var _star_texture: ImageTexture

var _pop: Tween
var _stars: CPUParticles2D


## Pops `label` and bursts stars from its centre; the stars are a child of `host` named "Stars".
func play(host: Control, label: Label, color: Color) -> void:
	if _pop != null:
		_pop.kill()
	label.pivot_offset = label.size / 2.0
	_pop = host.create_tween()
	(
		_pop
		. tween_property(label, "scale", Vector2.ONE, 0.5)
		. from(Vector2.ONE * 0.4)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)
	if _stars != null:
		_stars.queue_free()
	_stars = _build_stars(color)
	host.add_child(_stars)
	_stars.global_position = label.get_global_rect().get_center()
	_stars.restart()


func _build_stars(color: Color) -> CPUParticles2D:
	var stars: CPUParticles2D = CPUParticles2D.new()
	stars.name = "Stars"
	stars.emitting = false
	stars.one_shot = true
	stars.explosiveness = 1.0
	stars.amount = STAR_COUNT
	stars.lifetime = SECONDS
	stars.texture = _make_star_texture()
	stars.direction = Vector2.UP
	stars.spread = 180.0
	stars.initial_velocity_min = 250.0
	stars.initial_velocity_max = 650.0
	stars.gravity = Vector2(0.0, 700.0)
	stars.damping_min = 40.0
	stars.damping_max = 120.0
	stars.angular_velocity_min = -240.0
	stars.angular_velocity_max = 240.0
	stars.scale_amount_min = 0.6
	stars.scale_amount_max = 1.6
	var fade: Curve = Curve.new()
	fade.add_point(Vector2(0.0, 1.0))
	fade.add_point(Vector2(1.0, 0.0))
	stars.scale_amount_curve = fade
	var colors: Gradient = Gradient.new()
	colors.set_color(0, color)
	colors.set_color(1, Color(1.0, 1.0, 1.0))
	stars.color_initial_ramp = colors
	stars.z_index = 10
	return stars


# A five-pointed star drawn pixel by pixel, once; no asset.
static func _make_star_texture() -> ImageTexture:
	if _star_texture != null:
		return _star_texture
	var outline: PackedVector2Array = PackedVector2Array()
	var middle: float = STAR_TEXTURE_SIZE / 2.0
	for index: int in 10:
		var radius: float = middle if index % 2 == 0 else middle * 0.45
		var angle: float = -PI / 2.0 + index * PI / 5.0
		outline.append(Vector2(middle, middle) + Vector2(cos(angle), sin(angle)) * radius)
	var image: Image = Image.create(STAR_TEXTURE_SIZE, STAR_TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
	for y: int in STAR_TEXTURE_SIZE:
		for x: int in STAR_TEXTURE_SIZE:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), outline):
				image.set_pixel(x, y, Color.WHITE)
	_star_texture = ImageTexture.create_from_image(image)
	return _star_texture
