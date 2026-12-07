extends RefCounted
## The Fighters list, the fighter screen and its skin buttons (spec 15 D2, area `fighters`;
## Step 21). The names of the fighters and skins are never translated. The Svelte game's words are
## reused where they exist; the rest is written. Swiss German is written as Zurich German.

const EN: Dictionary[String, String] = {
	"fighters.title": "Fighters",
	"fighters.skins": "Skins",
	"fighters.unlocked": "UNLOCKED!",
	"fighters.select": "Select",
	"fighters.locked": "Locked",
	"fighters.unlockPrice": "Unlock · {price}",
	"fighters.upgradePrice": "Upgrade · {price}",
	"fighters.maxPower": "Max power",
	"fighters.buyPrice": "Buy · {price}",
	"fighters.unlockFirst": "Unlock {name} first",
	"fighters.prestige": "Prestige {level}",
}

const DE: Dictionary[String, String] = {
	"fighters.title": "Kämpfer",
	"fighters.skins": "Skins",
	"fighters.unlocked": "FREIGESCHALTET!",
	"fighters.select": "Wählen",
	"fighters.locked": "Gesperrt",
	"fighters.unlockPrice": "Freischalten · {price}",
	"fighters.upgradePrice": "Verbessern · {price}",
	"fighters.maxPower": "Max. Power",
	"fighters.buyPrice": "Kaufen · {price}",
	"fighters.unlockFirst": "Schalte zuerst {name} frei",
	"fighters.prestige": "Prestige {level}",
}

const GSW: Dictionary[String, String] = {
	"fighters.title": "Kämpfer",
	"fighters.skins": "Skins",
	"fighters.unlocked": "FREIGSCHALTET!",
	"fighters.select": "Wähl",
	"fighters.locked": "Gsperrt",
	"fighters.unlockPrice": "Freischalte · {price}",
	"fighters.upgradePrice": "Verbessere · {price}",
	"fighters.maxPower": "Max. Power",
	"fighters.buyPrice": "Chaufe · {price}",
	"fighters.unlockFirst": "Schalt zersch {name} frei",
	"fighters.prestige": "Prestige {level}",
}

const ES: Dictionary[String, String] = {
	"fighters.title": "Luchadores",
	"fighters.skins": "Skins",
	"fighters.unlocked": "¡DESBLOQUEADO!",
	"fighters.select": "Elegir",
	"fighters.locked": "Bloqueado",
	"fighters.unlockPrice": "Desbloquear · {price}",
	"fighters.upgradePrice": "Mejorar · {price}",
	"fighters.maxPower": "Poder máximo",
	"fighters.buyPrice": "Comprar · {price}",
	"fighters.unlockFirst": "Primero desbloquea a {name}",
	"fighters.prestige": "Prestige {level}",
}

const IT: Dictionary[String, String] = {
	"fighters.title": "Combattenti",
	"fighters.skins": "Skin",
	"fighters.unlocked": "SBLOCCATO!",
	"fighters.select": "Scegli",
	"fighters.locked": "Bloccato",
	"fighters.unlockPrice": "Sblocca · {price}",
	"fighters.upgradePrice": "Potenzia · {price}",
	"fighters.maxPower": "Potenza max",
	"fighters.buyPrice": "Compra · {price}",
	"fighters.unlockFirst": "Prima sblocca {name}",
	"fighters.prestige": "Prestige {level}",
}
