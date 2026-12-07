class_name Languages
extends RefCounted
## The five languages of the game and the rule that picks one from the browser's or the system's
## language list (spec 15 D3, S18, S20; the Svelte `languages.ts`).

const ENGLISH: String = "en"
const IDS: Array[String] = ["en", "de", "gsw", "es", "it"]
## Each language's name in its own language; never translated.
const NAMES: Dictionary[String, String] = {
	"en": "English",
	"de": "Deutsch",
	"gsw": "Schwiizerdütsch",
	"es": "Español",
	"it": "Italiano",
}


static func is_language(id: String) -> bool:
	return IDS.has(id)


## The first language tag of the list that the game speaks. `gsw`, `gsw-*` and `de-CH` (also
## written `de_CH`) are Swiss German, `es-MX` is Spanish, nothing found is English.
static func from_locales(locales: Array[String]) -> String:
	for locale: String in locales:
		var tag: String = locale.to_lower().replace("_", "-")
		if tag == "gsw" or tag.begins_with("gsw-") or tag == "de-ch":
			return "gsw"
		var base: String = tag.get_slice("-", 0)
		if is_language(base):
			return base
	return ENGLISH
