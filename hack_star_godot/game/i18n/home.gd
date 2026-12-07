extends RefCounted
## The home screen's texts and the world choice's title (spec 15 D2, area `home`; Step 20). The
## names of the worlds are in the area `worlds`; the names of the fighters are never translated.
## The words "Hack", "Info" and "Shop" are the Svelte game's in every language where they are the
## same.

const EN: Dictionary[String, String] = {
	"home.play": "Play",
	"home.training": "Training",
	"home.fighters": "Fighters",
	"home.shop": "Shop",
	"home.info": "Info",
	"home.hack": "Hack",
	"home.settings": "Settings",
	"home.friends": "Play with friends",
	"home.tapToSkip": "Tap to skip",
	"home.chooseWorld": "Choose a world",
}

const DE: Dictionary[String, String] = {
	"home.play": "Spielen",
	"home.training": "Training",
	"home.fighters": "Kämpfer",
	"home.shop": "Shop",
	"home.info": "Info",
	"home.hack": "Hack",
	"home.settings": "Einstellungen",
	"home.friends": "Mit Freunden spielen",
	"home.tapToSkip": "Tippen zum Überspringen",
	"home.chooseWorld": "Wähle eine Welt",
}

const GSW: Dictionary[String, String] = {
	"home.play": "Spiele",
	"home.training": "Training",
	"home.fighters": "Kämpfer",
	"home.shop": "Shop",
	"home.info": "Info",
	"home.hack": "Hack",
	"home.settings": "Iistellige",
	"home.friends": "Mit Fründe spiele",
	"home.tapToSkip": "Tippe zum Überspringe",
	"home.chooseWorld": "Wähl e Wält",
}

const ES: Dictionary[String, String] = {
	"home.play": "Jugar",
	"home.training": "Entrenar",
	"home.fighters": "Luchadores",
	"home.shop": "Tienda",
	"home.info": "Info",
	"home.hack": "Hack",
	"home.settings": "Ajustes",
	"home.friends": "Jugar con amigos",
	"home.tapToSkip": "Toca para saltar",
	"home.chooseWorld": "Elige un mundo",
}

const IT: Dictionary[String, String] = {
	"home.play": "Gioca",
	"home.training": "Allenamento",
	"home.fighters": "Combattenti",
	"home.shop": "Negozio",
	"home.info": "Info",
	"home.hack": "Hack",
	"home.settings": "Impostazioni",
	"home.friends": "Gioca con gli amici",
	"home.tapToSkip": "Tocca per saltare",
	"home.chooseWorld": "Scegli un mondo",
}
