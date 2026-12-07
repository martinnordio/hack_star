class_name LegendarySparkles
extends RefCounted
## The rising sparkles of a Legendary skin (`FighterModel._legendary_glow`): `CPUParticles3D`,
## because GPU particles are limited on WebGL with the Compatibility renderer.


## The sparkles node; `material` is the additive material they are drawn with.
static func build(material: Material) -> CPUParticles3D:
	var particles: CPUParticles3D = CPUParticles3D.new()
	particles.name = "Sparkles"
	particles.position = Vector3(0.0, 1.1, 0.0)
	particles.amount = 24
	particles.lifetime = 1.6
	# Already sparkling in the first frame, also for still pictures.
	particles.preprocess = 1.6
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 1.1
	particles.direction = Vector3.UP
	particles.spread = 30.0
	particles.gravity = Vector3.ZERO
	particles.initial_velocity_min = 0.2
	particles.initial_velocity_max = 0.5
	var fade: Curve = Curve.new()
	fade.add_point(Vector2(0.0, 0.0))
	fade.add_point(Vector2(0.3, 1.0))
	fade.add_point(Vector2(1.0, 0.0))
	particles.scale_amount_curve = fade
	var mesh: SphereMesh = FighterModel.sphere(0.05)
	mesh.radial_segments = 6
	mesh.rings = 3
	particles.mesh = mesh
	particles.material_override = material
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return particles
