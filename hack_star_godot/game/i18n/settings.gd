extends RefCounted
## The Settings screen's language and reset (spec 15 D2, area `settings`; Step 14). The bot-level
## and bot-count texts that exist are moved here in Step 20. The button words are `common.cancel`
## and `common.yesReset`; the language names are `Languages.NAMES`, never translated.

const EN: Dictionary[String, String] = {
	"settings.language": "Language",
	"settings.reset": "Reset coins and trophies",
	"settings.reset.confirm":
	(
		"Reset coins and trophies of {name}? "
		+ "Credits, trophies, fighters, power levels and skins go back to the start."
	),
	"settings.reset.done": "{name} is back at the start.",
}

const DE: Dictionary[String, String] = {
	"settings.language": "Sprache",
	"settings.reset": "Credits und Trophäen zurücksetzen",
	"settings.reset.confirm":
	(
		"Credits und Trophäen von {name} zurücksetzen? "
		+ "Credits, Trophäen, Kämpfer, Power-Stufen und Skins gehen zurück auf den Anfang."
	),
	"settings.reset.done": "{name} ist wieder am Anfang.",
}

const GSW: Dictionary[String, String] = {
	"settings.language": "Sprach",
	"settings.reset": "Credits und Trophäe zruggsetze",
	"settings.reset.confirm":
	(
		"Credits und Trophäe vo {name} zruggsetze? "
		+ "Credits, Trophäe, Kämpfer, Power-Stufe und Skins gönd zrugg uf Afang."
	),
	"settings.reset.done": "{name} isch wieder am Afang.",
}

const ES: Dictionary[String, String] = {
	"settings.language": "Idioma",
	"settings.reset": "Reiniciar créditos y trofeos",
	"settings.reset.confirm":
	(
		"¿Reiniciar los créditos y trofeos de {name}? "
		+ "Los créditos, trofeos, luchadores, niveles de poder y skins vuelven al principio."
	),
	"settings.reset.done": "{name} vuelve a empezar.",
}

const IT: Dictionary[String, String] = {
	"settings.language": "Lingua",
	"settings.reset": "Azzera crediti e trofei",
	"settings.reset.confirm":
	(
		"Azzerare crediti e trofei di {name}? "
		+ "Crediti, trofei, combattenti, livelli di potenza e skin tornano all'inizio."
	),
	"settings.reset.done": "{name} ricomincia da capo.",
}
