class_name WorldLooks
extends RefCounted
## The materials of a world drawn by `WorldBuilder` (spec 18, D6): a colour role of the world's
## style (`WorldStyles`) becomes a cel-shaded toon material (`ToonMaterials`), with the dark outline
## or without, and with a glow where the style says a role glows. Cached per world, so every piece
## of a world shares its materials and the draw state stays small on an iPad.

static var _cache: Dictionary[String, ShaderMaterial] = {}


## The colour of a role of the style.
static func color(style: Dictionary, role: String) -> Color:
	return style["colors"][role]


## The material of a role of the style, outlined or not; the same object every time.
static func material(style: Dictionary, role: String, outlined: bool = true) -> ShaderMaterial:
	var key: String = "%s/%s/%s" % [style["id"], role, outlined]
	if not _cache.has(key):
		var base: Color = color(style, role)
		var strength: float = float(style["glow"].get(role, 0.0))
		var glow: Color = base if strength > 0.0 else Color.BLACK
		_cache[key] = ToonMaterials.toon(base, glow, strength, outlined)
	return _cache[key]


## The material of MultiMesh pieces coloured per instance (`set_instance_color`).
static func instanced(outlined: bool = true) -> ShaderMaterial:
	return ToonMaterials.instanced(outlined)
