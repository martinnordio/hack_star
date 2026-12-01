extends RefCounted
## The music block of the Settings, the About button and developer mode (spec 17 Step 12, D17,
## D24; area `music`) and the About panel (Step 13, D18). The MIT licence is kept as it is, the
## same legal English in every language.

const MIT_TEXT: String = (
	"© 2026 Martin Nordio and Mattia Nordio\n\n"
	+ "Permission is hereby granted, free of charge, to any person obtaining a copy of this "
	+ 'software and associated documentation files (the "Software"), to deal in the Software '
	+ "without restriction, including without limitation the rights to use, copy, modify, merge, "
	+ "publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons "
	+ "to whom the Software is furnished to do so, subject to the following conditions:\n\n"
	+ "The above copyright notice and this permission notice shall be included in all copies or "
	+ "substantial portions of the Software.\n\n"
	+ 'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, '
	+ "INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR "
	+ "PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE "
	+ "FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR "
	+ "OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER "
	+ "DEALINGS IN THE SOFTWARE."
)

const EN: Dictionary[String, String] = {
	"music.title": "Music",
	"music.on": "Music: on",
	"music.off": "Music: off",
	"music.track": "Track",
	"music.none": "There are no music tracks on this device.",
	"dev.mode": "Developer mode",
	"dev.codeIntro": "Enter the developer code",
	"dev.wrongCode": "Wrong code",
	"dev.page": "Developer page",
	"settings.about": "About",
	"about.title": "About",
	"about.version": "Version {version}",
	"about.music": "Music",
	"about.noMusic": "There are no music tracks on this device.",
	"about.tracksNote":
	(
		"The music tracks are used unchanged. "
		+ "They are not under the MIT licence of the game: each one has its own licence, linked above."
	),
	"about.licence": "Licence of the game (MIT)",
	"about.mit": MIT_TEXT,
}

const DE: Dictionary[String, String] = {
	"music.title": "Musik",
	"music.on": "Musik: an",
	"music.off": "Musik: aus",
	"music.track": "Lied",
	"music.none": "Auf diesem Gerät gibt es keine Musik.",
	"dev.mode": "Entwicklermodus",
	"dev.codeIntro": "Gib den Entwicklercode ein",
	"dev.wrongCode": "Falscher Code",
	"dev.page": "Entwicklerseite",
	"settings.about": "Über das Spiel",
	"about.title": "Über das Spiel",
	"about.version": "Version {version}",
	"about.music": "Musik",
	"about.noMusic": "Auf diesem Gerät gibt es keine Musik.",
	"about.tracksNote":
	(
		"Die Lieder werden unverändert verwendet. "
		+ "Sie stehen nicht unter der MIT-Lizenz des Spiels: "
		+ "Jedes hat seine eigene Lizenz, oben verlinkt."
	),
	"about.licence": "Lizenz des Spiels (MIT)",
	"about.mit": MIT_TEXT,
}

const GSW: Dictionary[String, String] = {
	"music.title": "Musig",
	"music.on": "Musig: ah",
	"music.off": "Musig: uus",
	"music.track": "Lied",
	"music.none": "Uf däm Gärät het s kei Musig.",
	"dev.mode": "Entwicklermodus",
	"dev.codeIntro": "Gib dr Entwicklercode y",
	"dev.wrongCode": "Falsche Code",
	"dev.page": "Entwicklerssite",
	"settings.about": "Über s Spiil",
	"about.title": "Über s Spiil",
	"about.version": "Version {version}",
	"about.music": "Musig",
	"about.noMusic": "Uf däm Gärät het s kei Musig.",
	"about.tracksNote":
	(
		"D Lieder wärde unveränderet bruucht. "
		+ "Si sind nöd under dr MIT-Lizänz vom Spiil: Jedes het sini eigeni Lizänz, obe verlinkt."
	),
	"about.licence": "Lizänz vom Spiil (MIT)",
	"about.mit": MIT_TEXT,
}

const ES: Dictionary[String, String] = {
	"music.title": "Música",
	"music.on": "Música: activada",
	"music.off": "Música: desactivada",
	"music.track": "Pista",
	"music.none": "No hay música en este dispositivo.",
	"dev.mode": "Modo desarrollador",
	"dev.codeIntro": "Introduce el código de desarrollador",
	"dev.wrongCode": "Código incorrecto",
	"dev.page": "Página de desarrollador",
	"settings.about": "Acerca de",
	"about.title": "Acerca de",
	"about.version": "Versión {version}",
	"about.music": "Música",
	"about.noMusic": "No hay música en este dispositivo.",
	"about.tracksNote":
	(
		"Las pistas se usan sin cambios. "
		+ "No están bajo la licencia MIT del juego: cada una tiene su propia licencia, enlazada arriba."
	),
	"about.licence": "Licencia del juego (MIT)",
	"about.mit": MIT_TEXT,
}

const IT: Dictionary[String, String] = {
	"music.title": "Musica",
	"music.on": "Musica: attiva",
	"music.off": "Musica: disattiva",
	"music.track": "Brano",
	"music.none": "Non c'è musica su questo dispositivo.",
	"dev.mode": "Modalità sviluppatore",
	"dev.codeIntro": "Inserisci il codice sviluppatore",
	"dev.wrongCode": "Codice errato",
	"dev.page": "Pagina sviluppatore",
	"settings.about": "Informazioni",
	"about.title": "Informazioni",
	"about.version": "Versione {version}",
	"about.music": "Musica",
	"about.noMusic": "Non c'è musica su questo dispositivo.",
	"about.tracksNote":
	(
		"I brani sono usati senza modifiche. "
		+ "Non sono sotto la licenza MIT del gioco: ognuno ha la sua licenza, collegata sopra."
	),
	"about.licence": "Licenza del gioco (MIT)",
	"about.mit": MIT_TEXT,
}
