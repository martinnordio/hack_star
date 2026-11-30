extends GutTest
## The shine of the toon material (spec 15 D22): `ToonMaterials.toon(..., shine)` and the
## `shine_strength` of `toon.gdshader`. Without a shine the material, its cache key and its shader
## parameters are what they were before, so no existing fighter, prop or arena changes.

const BASE: Color = Color("3355aa")


func _shine_of(material: ShaderMaterial) -> float:
	var value: Variant = material.get_shader_parameter("shine_strength")
	return 0.0 if value == null else float(value)


func test_the_shader_has_a_shine_strength_that_is_off_by_default() -> void:
	var names: Array[String] = []
	for uniform: Dictionary in ToonMaterials.TOON_SHADER.get_shader_uniform_list():
		names.append(uniform["name"])
	assert_has(names, "shine_strength")
	assert_true(ToonMaterials.TOON_SHADER.code.contains("uniform float shine_strength = 0.0"))


func test_a_material_without_shine_is_the_one_it_always_was() -> void:
	var plain: ShaderMaterial = ToonMaterials.toon(BASE)
	assert_same(ToonMaterials.toon(BASE, Color.BLACK, 0.0, true, 0.0), plain, "the same material")
	assert_eq(_shine_of(plain), 0.0)
	var old_key: String = "%s/%s/%s/%s" % [BASE.to_html(), Color.BLACK.to_html(), 0.0, true]
	assert_true(ToonMaterials._toons.has(old_key), "the cache key has not changed")
	assert_same(ToonMaterials._toons[old_key], plain)
	assert_same(plain.next_pass, ToonMaterials.outline())


func test_a_shiny_material_differs_and_keeps_the_colour_and_the_outline() -> void:
	var plain: ShaderMaterial = ToonMaterials.toon(BASE)
	var shiny: ShaderMaterial = ToonMaterials.toon(BASE, Color.BLACK, 0.0, true, 0.6)
	assert_ne(shiny, plain)
	assert_eq(_shine_of(shiny), 0.6)
	assert_eq(shiny.get_shader_parameter("albedo"), BASE)
	assert_same(shiny.next_pass, ToonMaterials.outline(), "the one shared outline pass")
	assert_eq(_shine_of(plain), 0.0, "the plain one is not changed by the shiny one")


func test_shiny_materials_are_shared_by_colour_glow_and_strength() -> void:
	var first: ShaderMaterial = ToonMaterials.toon(BASE, Color.BLACK, 0.0, true, 0.6)
	assert_same(ToonMaterials.toon(BASE, Color.BLACK, 0.0, true, 0.6), first)
	assert_ne(ToonMaterials.toon(BASE, Color.BLACK, 0.0, true, 0.3), first, "another strength")
	var glowing: ShaderMaterial = ToonMaterials.toon(BASE, Color.CYAN, 0.5, false, 0.6)
	assert_same(ToonMaterials.toon(BASE, Color.CYAN, 0.5, false, 0.6), glowing)
	assert_null(glowing.next_pass, "a light has no outline")
	assert_eq(glowing.get_shader_parameter("emission_energy"), 0.5)
	assert_eq(_shine_of(glowing), 0.6)


func test_a_shiny_material_is_still_a_toon_material_and_fades_in_a_bush() -> void:
	var shiny: ShaderMaterial = ToonMaterials.toon(BASE, Color.BLACK, 0.0, true, 0.6)
	assert_true(ToonMaterials.is_toon(shiny))
	var faded: Material = ToonMaterials.see_through(shiny)
	assert_true(faded is BaseMaterial3D)
	assert_eq((faded as BaseMaterial3D).transparency, BaseMaterial3D.TRANSPARENCY_ALPHA)
