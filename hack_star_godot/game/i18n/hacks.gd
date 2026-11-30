extends RefCounted
## The hack names and descriptions and the QR page's password (spec 15 D2, D20, area `hacks`;
## Step 15). `hack.<id>.name` and `hack.<id>.description` are by hack id; the hack codes
## (`INFINITY`, `CREATOR`…) are never translated. CREATOR says it lets you create more fighters
## (S35), not that it unlocks the fighter you created. The texts are those of the Svelte game's
## dictionaries (`ui/src/lib/i18n/*.ts`).

const EN: Dictionary[String, String] = {
	"hack.infinite_credits.name": "Unlimited credits",
	"hack.infinite_credits.description": "Credits never run out.",
	"hack.unlock_all.name": "Unlock everything",
	"hack.unlock_all.description": "Every fighter and every skin is unlocked.",
	"hack.power22.name": "Power 22",
	"hack.power22.description": "Fighters can reach power level 22 instead of 11.",
	"hack.hypercharge.name": "Hypercharge",
	"hack.hypercharge.description":
	"Your Super charges 3 times faster and every Super is a Hypercharge.",
	"hack.creator.name": "Creator",
	"hack.creator.description": "Lets you create more fighters.",
	"qr.passwordIntro": "The QR codes are for parents. Type the password to show them.",
	"qr.passwordLabel": "Password",
	"qr.passwordShow": "Show the codes",
	"qr.wrongPassword": "Wrong password",
}

const DE: Dictionary[String, String] = {
	"hack.infinite_credits.name": "Unendlich Credits",
	"hack.infinite_credits.description": "Die Credits gehen nie aus.",
	"hack.unlock_all.name": "Alles freischalten",
	"hack.unlock_all.description": "Alle Kämpfer und alle Skins sind freigeschaltet.",
	"hack.power22.name": "Power 22",
	"hack.power22.description": "Kämpfer können Power-Stufe 22 statt 11 erreichen.",
	"hack.hypercharge.name": "Hypercharge",
	"hack.hypercharge.description":
	"Dein Super lädt 3-mal schneller und jeder Super ist ein Hypercharge.",
	"hack.creator.name": "Creator",
	"hack.creator.description": "Mit CREATOR kannst du weitere Kämpfer erstellen.",
	"qr.passwordIntro": "Die QR-Codes sind für Eltern. Gib das Passwort ein, um sie zu zeigen.",
	"qr.passwordLabel": "Passwort",
	"qr.passwordShow": "Codes zeigen",
	"qr.wrongPassword": "Falsches Passwort",
}

const GSW: Dictionary[String, String] = {
	"hack.infinite_credits.name": "Unändlich Credits",
	"hack.infinite_credits.description": "D Credits gönd nie us.",
	"hack.unlock_all.name": "Alles freischalte",
	"hack.unlock_all.description": "Alli Kämpfer und alli Skins sind freigschaltet.",
	"hack.power22.name": "Power 22",
	"hack.power22.description": "Kämpfer chönd Power-Stufe 22 statt 11 erreiche.",
	"hack.hypercharge.name": "Hypercharge",
	"hack.hypercharge.description":
	"Din Super ladt 3-mal schnäller und jede Super isch en Hypercharge.",
	"hack.creator.name": "Creator",
	"hack.creator.description": "Mit CREATOR chasch wiiteri Kämpfer mache.",
	"qr.passwordIntro": "D QR-Codes sind für d Eltere. Gib s Passwort ii, dänn gsehsch sie.",
	"qr.passwordLabel": "Passwort",
	"qr.passwordShow": "Codes zeige",
	"qr.wrongPassword": "Falschs Passwort",
}

const ES: Dictionary[String, String] = {
	"hack.infinite_credits.name": "Créditos infinitos",
	"hack.infinite_credits.description": "Los créditos no se acaban nunca.",
	"hack.unlock_all.name": "Desbloquear todo",
	"hack.unlock_all.description": "Todos los luchadores y todas las skins están desbloqueados.",
	"hack.power22.name": "Poder 22",
	"hack.power22.description": "Los luchadores pueden llegar al nivel de poder 22 en vez de 11.",
	"hack.hypercharge.name": "Hypercharge",
	"hack.hypercharge.description":
	"Tu Súper se carga 3 veces más rápido y cada Súper es un Hypercharge.",
	"hack.creator.name": "Creador",
	"hack.creator.description": "Te permite crear más luchadores.",
	"qr.passwordIntro": "Los códigos QR son para los padres. Escribe la contraseña para verlos.",
	"qr.passwordLabel": "Contraseña",
	"qr.passwordShow": "Mostrar los códigos",
	"qr.wrongPassword": "Contraseña incorrecta",
}

const IT: Dictionary[String, String] = {
	"hack.infinite_credits.name": "Crediti infiniti",
	"hack.infinite_credits.description": "I crediti non finiscono mai.",
	"hack.unlock_all.name": "Sblocca tutto",
	"hack.unlock_all.description": "Tutti i combattenti e tutte le skin sono sbloccati.",
	"hack.power22.name": "Potenza 22",
	"hack.power22.description":
	"I combattenti possono arrivare al livello di potenza 22 invece di 11.",
	"hack.hypercharge.name": "Hypercharge",
	"hack.hypercharge.description":
	"La tua Super si carica 3 volte più veloce e ogni Super è un Hypercharge.",
	"hack.creator.name": "Creatore",
	"hack.creator.description": "Ti permette di creare altri combattenti.",
	"qr.passwordIntro": "I codici QR sono per i genitori. Scrivi la password per vederli.",
	"qr.passwordLabel": "Password",
	"qr.passwordShow": "Mostra i codici",
	"qr.wrongPassword": "Password sbagliata",
}
