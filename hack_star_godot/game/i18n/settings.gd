extends RefCounted
## The Settings screen's texts (spec 15 D2, area `settings`; Steps 14 and 20): the title, the bot
## level and count, the language and the reset. The button words are `common.cancel` and
## `common.yesReset`; the bot count is `common.bots`; the language names are `Languages.NAMES`,
## never translated.

const EN: Dictionary[String, String] = {
	"settings.language": "Language",
	"settings.reset": "Reset coins and trophies",
	"settings.reset.confirm":
	(
		"Reset coins and trophies of {name}? "
		+ "Credits, trophies, fighters, power levels and skins go back to the start."
	),
	"settings.reset.done": "{name} is back at the start.",
	"settings.title": "Settings",
	"settings.botLevel": "Bot level",
	"settings.botCount": "Number of bots",
	"settings.level.easy": "Easy",
	"settings.level.medium": "Medium",
	"settings.level.hard": "Hard",
	"settings.choice": "{level} · {bots}",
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
	"settings.title": "Einstellungen",
	"settings.botLevel": "Bot-Stufe",
	"settings.botCount": "Anzahl Bots",
	"settings.level.easy": "Leicht",
	"settings.level.medium": "Mittel",
	"settings.level.hard": "Schwer",
	"settings.choice": "{level} · {bots}",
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
	"settings.title": "Iistellige",
	"settings.botLevel": "Bot-Stufe",
	"settings.botCount": "Aazahl Bots",
	"settings.level.easy": "Liicht",
	"settings.level.medium": "Mittel",
	"settings.level.hard": "Schwär",
	"settings.choice": "{level} · {bots}",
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
	"settings.title": "Ajustes",
	"settings.botLevel": "Nivel de los bots",
	"settings.botCount": "Número de bots",
	"settings.level.easy": "Fácil",
	"settings.level.medium": "Normal",
	"settings.level.hard": "Difícil",
	"settings.choice": "{level} · {bots}",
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
	"settings.title": "Impostazioni",
	"settings.botLevel": "Livello dei bot",
	"settings.botCount": "Numero di bot",
	"settings.level.easy": "Facile",
	"settings.level.medium": "Medio",
	"settings.level.hard": "Difficile",
	"settings.choice": "{level} · {bots}",
}
