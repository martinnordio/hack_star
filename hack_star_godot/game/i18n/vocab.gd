extends RefCounted
## The words of the Info page's vocabulary (spec 15 D2, area `vocab`; Step 22): `vocab.<id>.word`
## and `vocab.<id>.meaning` for each of the words, in the order of `Vocabulary.IDS`. `{level}`,
## `{max}`, `{hackMax}` and `{players}` are the numbers of the rules. The Svelte game's words are
## reused where the English is the same; the rest is written; Swiss German is Zurich German.

const EN: Dictionary[String, String] = {
	"vocab.fighter.word": "Brawler / fighter",
	"vocab.fighter.meaning": "A character you play with.",
	"vocab.trophies.word": "Trophies",
	"vocab.trophies.meaning":
	"Points a fighter wins in matches; they show how good you are with it.",
	"vocab.prestige.word": "Prestige",
	"vocab.prestige.meaning":
	"A level a fighter reaches at every {level} trophies, shown as a badge with a number.",
	"vocab.powerLevel.word": "Power level",
	"vocab.powerLevel.meaning":
	(
		"How strong a fighter is (1 to {max}; up to {hackMax} in Hack star with a hack code). "
		+ "Each level adds health and damage; you buy the next level with credits."
	),
	"vocab.rarity.word": "Rarity",
	"vocab.rarity.meaning":
	"How rare a fighter or skin is: Rare, Super Rare, Epic, Mythic, Legendary.",
	"vocab.skin.word": "Skin",
	"vocab.skin.meaning":
	(
		"A different look (costume) for a fighter; it does not make it stronger. "
		+ "The Default skin is free, the other skins are bought in the Shop. A fighter you "
		+ "created can have up to {skins} skins of your own, free."
	),
	"vocab.legendarySkin.word": "Legendary skin",
	"vocab.legendarySkin.meaning": "The rarest and most special-looking skins.",
	"vocab.shop.word": "Shop",
	"vocab.shop.meaning": "The place on the home screen where you buy skins with credits.",
	"vocab.skinOfTheDay.word": "Skin of the day",
	"vocab.skinOfTheDay.meaning":
	"One skin in the Shop that is cheaper for one day; it changes every day.",
	"vocab.credits.word": "Credits",
	"vocab.credits.meaning":
	"Money you earn in matches to unlock fighters, raise their power level and buy skins.",
	"vocab.world.word": "World",
	"vocab.world.meaning":
	(
		"The place where a match is played. Hack star has {worlds} worlds, each in Small, "
		+ "Medium and Large; you choose one before Play, Training or a room."
	),
	"vocab.worldCoins.word": "World coins",
	"vocab.worldCoins.meaning":
	(
		"A second kind of money: you get {reward} for every {step} trophies, or from special "
		+ "hack codes, and spend them to unlock worlds and bigger sizes."
	),
	"vocab.super.word": "Super",
	"vocab.super.meaning":
	(
		"A special attack that charges up by hitting enemies. In Hack star every type has "
		+ "its own: a blast of big shots, a shockwave ring, a beam, a bomb or a dash."
	),
	"vocab.gadget.word": "Gadget",
	"vocab.gadget.meaning": "A small extra ability you can use a few times per match.",
	"vocab.starPower.word": "Star Power",
	"vocab.starPower.meaning": "A passive bonus a fighter gets at a high power level.",
	"vocab.hypercharge.word": "Hypercharge",
	"vocab.hypercharge.meaning":
	(
		"A boosted Super that makes the fighter extra strong for a short time. "
		+ "In Hack star the code HYPERCHARGE makes every Super a Hypercharge."
	),
	"vocab.showdown.word": "Showdown",
	"vocab.showdown.meaning": "Mode where the last fighter standing wins.",
	"vocab.gemGrab.word": "Gem Grab",
	"vocab.gemGrab.meaning": "Team mode: collect and hold 10 gems to win.",
	"vocab.brawlBall.word": "Brawl Ball",
	"vocab.brawlBall.meaning": "Team mode: score two goals, like football.",
	"vocab.bush.word": "Bush",
	"vocab.bush.meaning": "Tall grass where fighters hide.",
	"vocab.main.word": "Main",
	"vocab.main.meaning": "The fighter a kid plays the most.",
	"vocab.push.word": "Push / pushing",
	"vocab.push.meaning": "Playing a lot to win trophies with one fighter.",
	"vocab.camping.word": "Camping",
	"vocab.camping.meaning": "Hiding (often in a bush) and waiting for others.",
	"vocab.tank.word": "Tank",
	"vocab.tank.meaning": "A fighter type with a lot of health that fights at a short range.",
	"vocab.sharpshooter.word": "Sharpshooter",
	"vocab.sharpshooter.meaning": "A fighter type that shoots from far away but has less health.",
	"vocab.thrower.word": "Thrower",
	"vocab.thrower.meaning":
	"A fighter type whose shots fly over walls and explode where they land.",
	"vocab.starrDrop.word": "Starr Drop",
	"vocab.starrDrop.meaning": "A surprise reward box.",
	"vocab.brawlPass.word": "Brawl Pass",
	"vocab.brawlPass.meaning": "Season pass with rewards for playing.",
	"vocab.gg.word": "GG",
	"vocab.gg.meaning": '"Good game", said at the end of a match.',
	"vocab.overtime.word": "Overtime",
	"vocab.overtime.meaning":
	(
		"One more minute when the time is up and more than one fighter is left; "
		+ "the walls and bushes break apart."
	),
	"vocab.hackCode.word": "Hack code",
	"vocab.hackCode.meaning": "Hack star only: a secret code (typed or QR) that gives extras.",
	"vocab.room.word": "Room",
	"vocab.room.meaning":
	(
		"A place on the game's server where up to {players} players on the same Wi-Fi play one "
		+ "match together; one player makes it and the others join with its code."
	),
	"vocab.account.word": "Account",
	"vocab.account.meaning":
	(
		"Your own player on this device: up to {accounts} accounts share it, each with its own "
		+ "trophies, credits, fighters, hack codes and language."
	),
	"vocab.reset.word": "Reset",
	"vocab.reset.meaning":
	(
		"Puts an account back to the start (Settings): no credits and no trophies, only the "
		+ "first fighters. Its name, language, hack codes and created fighters stay."
	),
	"vocab.createFighter.word": "Create a fighter",
	"vocab.createFighter.meaning":
	(
		"You design your own fighter: its name, type, colours, head and body. The first one is "
		+ "free; changing it later costs {cost} C."
	),
	"vocab.creator.word": "CREATOR",
	"vocab.creator.meaning":
	(
		"Hack star only: a hack code that lets you create more than one fighter, up to "
		+ "{fighters}; each extra fighter costs {cost} C."
	),
	"vocab.music.word": "Music",
	"vocab.music.meaning":
	(
		"The tune that plays during a match. In Settings you turn it on or off and choose a "
		+ "track. A device with no music tracks stays silent."
	),
	"vocab.about.word": "About",
	"vocab.about.meaning":
	(
		"A page in Settings with the game's version, the credits of the music (author and "
		+ "licence) and the MIT licence of the game."
	),
}

const DE: Dictionary[String, String] = {
	"vocab.fighter.word": "Brawler / Kämpfer",
	"vocab.fighter.meaning": "Eine Figur, mit der du spielst.",
	"vocab.trophies.word": "Trophäen",
	"vocab.trophies.meaning":
	"Punkte, die ein Kämpfer in Matches gewinnt; sie zeigen, wie gut du mit ihm bist.",
	"vocab.prestige.word": "Prestige",
	"vocab.prestige.meaning":
	"Eine Stufe, die ein Kämpfer alle {level} Trophäen erreicht, als Abzeichen mit einer Zahl.",
	"vocab.powerLevel.word": "Power-Stufe",
	"vocab.powerLevel.meaning":
	(
		"Wie stark ein Kämpfer ist (1 bis {max}; in Hack star mit einem Hack-Code bis "
		+ "{hackMax}). Jede Stufe gibt mehr Leben und Schaden; die nächste Stufe kaufst du "
		+ "mit Credits."
	),
	"vocab.rarity.word": "Seltenheit",
	"vocab.rarity.meaning":
	"Wie selten ein Kämpfer oder Skin ist: Selten, Superselten, Episch, Mythisch, Legendär.",
	"vocab.skin.word": "Skin",
	"vocab.skin.meaning":
	(
		"Ein anderes Aussehen (Kostüm) für einen Kämpfer; er wird davon nicht stärker. "
		+ "Der Skin „Default“ ist gratis, die anderen Skins kaufst du im Shop. Ein selbst "
		+ "erstellter Kämpfer kann bis zu {skins} eigene Skins haben, gratis."
	),
	"vocab.legendarySkin.word": "Legendärer Skin",
	"vocab.legendarySkin.meaning": "Die seltensten Skins, die besonders toll aussehen.",
	"vocab.shop.word": "Shop",
	"vocab.shop.meaning": "Der Ort auf dem Startbildschirm, wo du Skins mit Credits kaufst.",
	"vocab.skinOfTheDay.word": "Skin des Tages",
	"vocab.skinOfTheDay.meaning":
	"Ein Skin im Shop, der einen Tag lang billiger ist; er wechselt jeden Tag.",
	"vocab.credits.word": "Credits",
	"vocab.credits.meaning":
	(
		"Geld, das du in Matches verdienst, um Kämpfer freizuschalten, ihre Power-Stufe "
		+ "zu erhöhen und Skins zu kaufen."
	),
	"vocab.world.word": "Welt",
	"vocab.world.meaning":
	(
		"Der Ort, an dem ein Match gespielt wird. Hack star hat {worlds} Welten, jede in "
		+ "Klein, Mittel und Gross; du wählst eine vor Spielen, Training oder einem Raum."
	),
	"vocab.worldCoins.word": "Weltmünzen",
	"vocab.worldCoins.meaning":
	(
		"Eine zweite Art Geld: Du bekommst {reward} für alle {step} Trophäen oder von "
		+ "besonderen Hack-Codes und gibst sie aus, um Welten und grössere Grössen "
		+ "freizuschalten."
	),
	"vocab.super.word": "Super",
	"vocab.super.meaning":
	(
		"Ein Spezialangriff, der sich auflädt, wenn du Gegner triffst. In Hack star hat "
		+ "jeder Typ seinen eigenen: eine Salve großer Schüsse, einen Schockwellen-Ring, "
		+ "einen Strahl, eine Bombe oder einen Sprint."
	),
	"vocab.gadget.word": "Gadget",
	"vocab.gadget.meaning":
	"Eine kleine Zusatzfähigkeit, die du ein paar Mal pro Match benutzen kannst.",
	"vocab.starPower.word": "Star Power",
	"vocab.starPower.meaning": "Ein passiver Bonus, den ein Kämpfer bei hoher Power-Stufe bekommt.",
	"vocab.hypercharge.word": "Hypercharge",
	"vocab.hypercharge.meaning":
	(
		"Ein verstärkter Super, der den Kämpfer kurze Zeit extra stark macht. In Hack star "
		+ "macht der Code HYPERCHARGE jeden Super zu einem Hypercharge."
	),
	"vocab.showdown.word": "Showdown",
	"vocab.showdown.meaning": "Modus, in dem der Letzte gewinnt, der noch steht.",
	"vocab.gemGrab.word": "Gem Grab",
	"vocab.gemGrab.meaning": "Team-Modus: Sammle und halte 10 Edelsteine, um zu gewinnen.",
	"vocab.brawlBall.word": "Brawl Ball",
	"vocab.brawlBall.meaning": "Team-Modus: Schieße zwei Tore, wie beim Fußball.",
	"vocab.bush.word": "Busch",
	"vocab.bush.meaning": "Hohes Gras, in dem sich Kämpfer verstecken.",
	"vocab.main.word": "Main",
	"vocab.main.meaning": "Der Kämpfer, den ein Kind am meisten spielt.",
	"vocab.push.word": "Push / pushen",
	"vocab.push.meaning": "Viel spielen, um mit einem Kämpfer Trophäen zu sammeln.",
	"vocab.camping.word": "Campen",
	"vocab.camping.meaning": "Sich verstecken (oft in einem Busch) und auf andere warten.",
	"vocab.tank.word": "Tank",
	"vocab.tank.meaning": "Ein Kämpfertyp mit viel Leben, der auf kurze Distanz kämpft.",
	"vocab.sharpshooter.word": "Scharfschütze",
	"vocab.sharpshooter.meaning":
	"Ein Kämpfertyp, der von weit weg schießt, aber weniger Leben hat.",
	"vocab.thrower.word": "Werfer",
	"vocab.thrower.meaning":
	"Ein Kämpfertyp, dessen Schüsse über Mauern fliegen und dort explodieren, wo sie landen.",
	"vocab.starrDrop.word": "Starr Drop",
	"vocab.starrDrop.meaning": "Eine Überraschungs-Belohnungsbox.",
	"vocab.brawlPass.word": "Brawl Pass",
	"vocab.brawlPass.meaning": "Saison-Pass mit Belohnungen fürs Spielen.",
	"vocab.gg.word": "GG",
	"vocab.gg.meaning": "„Good game“ (gutes Spiel), sagt man am Ende eines Matches.",
	"vocab.overtime.word": "Verlängerung",
	"vocab.overtime.meaning":
	(
		"Eine Extra-Minute, wenn die Zeit um ist und noch mehr als ein Kämpfer übrig ist; "
		+ "Mauern und Büsche gehen kaputt."
	),
	"vocab.hackCode.word": "Hack-Code",
	"vocab.hackCode.meaning":
	"Nur in Hack star: ein geheimer Code (getippt oder per QR), der dir Extras gibt.",
	"vocab.room.word": "Raum",
	"vocab.room.meaning":
	(
		"Ein Ort auf dem Server des Spiels, wo bis zu {players} Spieler im selben WLAN "
		+ "zusammen ein Match spielen; einer erstellt ihn, die anderen treten mit seinem "
		+ "Code bei."
	),
	"vocab.account.word": "Konto",
	"vocab.account.meaning":
	(
		"Dein eigener Spieler auf diesem Gerät: bis zu {accounts} Konten teilen es sich, jedes "
		+ "mit eigenen Trophäen, Credits, Kämpfern, Hack-Codes und eigener Sprache."
	),
	"vocab.reset.word": "Zurücksetzen",
	"vocab.reset.meaning":
	(
		"Setzt ein Konto auf den Anfang zurück (Einstellungen): keine Credits und keine "
		+ "Trophäen, nur die ersten Kämpfer. Name, Sprache, Hack-Codes und erstellte Kämpfer "
		+ "bleiben."
	),
	"vocab.createFighter.word": "Kämpfer erstellen",
	"vocab.createFighter.meaning":
	(
		"Du entwirfst deinen eigenen Kämpfer: Name, Typ, Farben, Kopf und Körper. Der erste ist "
		+ "gratis; ihn später zu ändern kostet {cost} C."
	),
	"vocab.creator.word": "CREATOR",
	"vocab.creator.meaning":
	(
		"Nur in Hack star: ein Hack-Code, mit dem du mehr als einen Kämpfer erstellen kannst, "
		+ "bis zu {fighters}; jeder weitere Kämpfer kostet {cost} C."
	),
	"vocab.music.word": "Musik",
	"vocab.music.meaning":
	(
		"Die Melodie, die während eines Matches läuft. In den Einstellungen schaltest du sie "
		+ "ein oder aus und wählst ein Lied. Ein Gerät ohne Musiklieder bleibt still."
	),
	"vocab.about.word": "Über das Spiel",
	"vocab.about.meaning":
	(
		"Eine Seite in den Einstellungen mit der Version des Spiels, den Angaben zur Musik "
		+ "(Urheber und Lizenz) und der MIT-Lizenz des Spiels."
	),
}

const GSW: Dictionary[String, String] = {
	"vocab.fighter.word": "Brawler / Kämpfer",
	"vocab.fighter.meaning": "E Figur, wo du mit ihre spielsch.",
	"vocab.trophies.word": "Trophäe",
	"vocab.trophies.meaning":
	"Pünkt, wo en Kämpfer i Matches gwünnt; sie zeiged, wie guet du mit ihm bisch.",
	"vocab.prestige.word": "Prestige",
	"vocab.prestige.meaning":
	"E Stufe, wo en Kämpfer all {level} Trophäe erreicht, als Abzeiche mit ere Zahl.",
	"vocab.powerLevel.word": "Power-Stufe",
	"vocab.powerLevel.meaning":
	(
		"Wie starch en Kämpfer isch (1 bis {max}; in Hack star mit eme Hack-Code bis "
		+ "{hackMax}). Jedi Stufe git meh Läbe und Schade; di nächscht Stufe chaufsch mit "
		+ "Credits."
	),
	"vocab.rarity.word": "Sältenheit",
	"vocab.rarity.meaning":
	"Wie sälte en Kämpfer oder Skin isch: Sälte, Supersälte, Episch, Mythisch, Legendär.",
	"vocab.skin.word": "Skin",
	"vocab.skin.meaning":
	(
		"Es anders Usgseh (Kostüm) für en Kämpfer; er wird dävo nöd stärcher. "
		+ "De Skin „Default“ isch gratis, di andere Skins chaufsch im Shop. En sälber "
		+ "erstellte Kämpfer cha bis zu {skins} eigeni Skins ha, gratis."
	),
	"vocab.legendarySkin.word": "Legendäre Skin",
	"vocab.legendarySkin.meaning": "D sältenschte Skins, wo bsunders cool usgsehnd.",
	"vocab.shop.word": "Shop",
	"vocab.shop.meaning": "De Ort uf em Startbildschirm, wo du Skins mit Credits chaufsch.",
	"vocab.skinOfTheDay.word": "Skin vom Tag",
	"vocab.skinOfTheDay.meaning":
	"En Skin im Shop, wo en Tag lang billiger isch; er wächslet jede Tag.",
	"vocab.credits.word": "Credits",
	"vocab.credits.meaning":
	(
		"Gäld, wo du i Matches verdiensch, zum Kämpfer freischalte, ihri Power-Stufe "
		+ "erhöhe und Skins chaufe."
	),
	"vocab.world.word": "Wält",
	"vocab.world.meaning":
	(
		"Dr Ort, wo es Match gspilt wird. Hack star het {worlds} Wälte, jedi i Chli, Mittel "
		+ "und Gross; du wählsch eini vor em Spile, em Training oder emene Ruum."
	),
	"vocab.worldCoins.word": "Wältmünze",
	"vocab.worldCoins.meaning":
	(
		"E zweiti Art Gäld: Du überchunnsch {reward} für alli {step} Trophäe oder vo "
		+ "bsundrige Hack-Code und gisch si uus, zum Wälte und grösseri Grössine "
		+ "freischalte."
	),
	"vocab.super.word": "Super",
	"vocab.super.meaning":
	(
		"En Spezialaagriff, wo sich uflädt, wänn du Gägner triffsch. In Hack star het "
		+ "jede Typ sin eigete: e Salve vo grosse Schüss, en Schockwälle-Ring, en Strahl, "
		+ "e Bombe oder en Sprint."
	),
	"vocab.gadget.word": "Gadget",
	"vocab.gadget.meaning": "E chlini Zuesatzfähigkeit, wo du es paar Mal pro Match chasch bruche.",
	"vocab.starPower.word": "Star Power",
	"vocab.starPower.meaning":
	"En passive Bonus, wo en Kämpfer bi ere höche Power-Stufe überchunnt.",
	"vocab.hypercharge.word": "Hypercharge",
	"vocab.hypercharge.meaning":
	(
		"En verstärkte Super, wo dä Kämpfer churzi Ziit extra starch macht. In Hack star "
		+ "macht de Code HYPERCHARGE jede Super zunemene Hypercharge."
	),
	"vocab.showdown.word": "Showdown",
	"vocab.showdown.meaning": "Modus, wo dä Letscht gwünnt, wo na staat.",
	"vocab.gemGrab.word": "Gem Grab",
	"vocab.gemGrab.meaning": "Team-Modus: Sammle und halt 10 Edelsteine, zum gwünne.",
	"vocab.brawlBall.word": "Brawl Ball",
	"vocab.brawlBall.meaning": "Team-Modus: Schüss zwei Tor, wie bim Fuessball.",
	"vocab.bush.word": "Busch",
	"vocab.bush.meaning": "Höchs Gras, wo sich Kämpfer drin verstecked.",
	"vocab.main.word": "Main",
	"vocab.main.meaning": "Dä Kämpfer, wo es Chind am meischte spielt.",
	"vocab.push.word": "Push / pushe",
	"vocab.push.meaning": "Vill spiele, zum mit eim Kämpfer Trophäe sammle.",
	"vocab.camping.word": "Campe",
	"vocab.camping.meaning": "Sich verstecke (oft imene Busch) und uf anderi warte.",
	"vocab.tank.word": "Tank",
	"vocab.tank.meaning": "En Kämpfertyp mit vill Läbe, wo uf churzi Distanz kämpft.",
	"vocab.sharpshooter.word": "Scharfschütz",
	"vocab.sharpshooter.meaning": "En Kämpfertyp, wo vo wiit wäg schüsst, aber weniger Läbe het.",
	"vocab.thrower.word": "Wärfer",
	"vocab.thrower.meaning":
	"En Kämpfertyp, wo sini Schüss über Muure flüüged und det explodiered, wo sie landet.",
	"vocab.starrDrop.word": "Starr Drop",
	"vocab.starrDrop.meaning": "E Überraschigs-Belohnigsbox.",
	"vocab.brawlPass.word": "Brawl Pass",
	"vocab.brawlPass.meaning": "Saison-Pass mit Belohnige fürs Spiele.",
	"vocab.gg.word": "GG",
	"vocab.gg.meaning": "„Good game“ (guets Spiel), seit mer am Schluss vomene Match.",
	"vocab.overtime.word": "Verlängerig",
	"vocab.overtime.meaning":
	(
		"E Extra-Minute, wänn d Ziit dure isch und na meh als ei Kämpfer übrig isch; "
		+ "Muure und Büsch gönd kaputt."
	),
	"vocab.hackCode.word": "Hack-Code",
	"vocab.hackCode.meaning":
	"Nur in Hack star: en gheime Code (tippt oder per QR), wo dir Extras git.",
	"vocab.room.word": "Raum",
	"vocab.room.meaning":
	(
		"En Ort uf em Server vom Spiel, wo bis zu {players} Spieler im gliiche WLAN zäme es "
		+ "Match spieled; eine macht en, di andere träted mit sim Code bi."
	),
	"vocab.account.word": "Konto",
	"vocab.account.meaning":
	(
		"Din eigete Spieler uf dem Gerät: bis zu {accounts} Konte teiled sich s, jedes mit "
		+ "eigene Trophäe, Credits, Kämpfer, Hack-Code und eigeter Sprach."
	),
	"vocab.reset.word": "Zruggsetze",
	"vocab.reset.meaning":
	(
		"Setzt es Konto zrugg uf de Aafang (Iistellige): kei Credits und kei Trophäe, nume die "
		+ "erschte Kämpfer. Name, Sprach, Hack-Code und erstellti Kämpfer blibed."
	),
	"vocab.createFighter.word": "Kämpfer mache",
	"vocab.createFighter.meaning":
	(
		"Du entwirfsch dä eigete Kämpfer: Name, Typ, Farbe, Chopf und Körper. De erscht isch "
		+ "gratis; en spöter z ändere choschtet {cost} C."
	),
	"vocab.creator.word": "CREATOR",
	"vocab.creator.meaning":
	(
		"Nume i Hack star: en Hack-Code, womit du meh als eine Kämpfer chasch mache, bis zu "
		+ "{fighters}; jede witeri Kämpfer choschtet {cost} C."
	),
	"vocab.music.word": "Musig",
	"vocab.music.meaning":
	(
		"D Melodie, wo während emene Match laufet. I de Iistellige schaltisch si ii oder us "
		+ "und wählsch es Lied. Es Gerät ohni Musigliedli blibt still."
	),
	"vocab.about.word": "Über s Spiil",
	"vocab.about.meaning":
	(
		"Ä Siite i de Iistellige mit de Version vom Spiil, de Aagabe zur Musig (Urheber und "
		+ "Lizenz) und de MIT-Lizenz vom Spiil."
	),
}

const ES: Dictionary[String, String] = {
	"vocab.fighter.word": "Brawler / luchador",
	"vocab.fighter.meaning": "Un personaje con el que juegas.",
	"vocab.trophies.word": "Trofeos",
	"vocab.trophies.meaning":
	"Puntos que gana un luchador en las partidas; muestran lo bien que juegas con él.",
	"vocab.prestige.word": "Prestige",
	"vocab.prestige.meaning":
	(
		"Prestigio: un nivel que alcanza un luchador cada {level} trofeos, que se ve como "
		+ "una insignia con un número."
	),
	"vocab.powerLevel.word": "Nivel de poder",
	"vocab.powerLevel.meaning":
	(
		"Lo fuerte que es un luchador (de 1 a {max}; hasta {hackMax} en Hack star con un "
		+ "código hack). Cada nivel añade vida y daño; el siguiente nivel se compra con "
		+ "créditos."
	),
	"vocab.rarity.word": "Rareza",
	"vocab.rarity.meaning":
	"Lo raro que es un luchador o una skin: Raro, Superraro, Épico, Mítico, Legendario.",
	"vocab.skin.word": "Skin",
	"vocab.skin.meaning":
	(
		"Un aspecto distinto (un disfraz) para un luchador; no lo hace más fuerte. "
		+ "La skin Default es gratis, las otras skins se compran en la Tienda. Un luchador "
		+ "que creas tú puede tener hasta {skins} skins propias, gratis."
	),
	"vocab.legendarySkin.word": "Skin legendaria",
	"vocab.legendarySkin.meaning": "Las skins más raras y con el aspecto más especial.",
	"vocab.shop.word": "Tienda",
	"vocab.shop.meaning": "El sitio de la pantalla de inicio donde compras skins con créditos.",
	"vocab.skinOfTheDay.word": "Skin del día",
	"vocab.skinOfTheDay.meaning":
	"Una skin de la Tienda que es más barata durante un día; cambia cada día.",
	"vocab.credits.word": "Créditos",
	"vocab.credits.meaning":
	(
		"Dinero que ganas en las partidas para desbloquear luchadores, subir su nivel de "
		+ "poder y comprar skins."
	),
	"vocab.world.word": "Mundo",
	"vocab.world.meaning":
	(
		"El lugar donde se juega una partida. Hack star tiene {worlds} mundos, cada uno en "
		+ "Pequeño, Mediano y Grande; eliges uno antes de Jugar, Entrenar o una sala."
	),
	"vocab.worldCoins.word": "Monedas de mundo",
	"vocab.worldCoins.meaning":
	(
		"Un segundo tipo de dinero: recibes {reward} por cada {step} trofeos, o de códigos "
		+ "hack especiales, y las gastas para desbloquear mundos y tamaños más grandes."
	),
	"vocab.super.word": "Súper",
	"vocab.super.meaning":
	(
		"Un ataque especial que se carga cuando golpeas a los enemigos. En Hack star cada "
		+ "tipo tiene el suyo: una ráfaga de tiros grandes, un anillo de onda de choque, "
		+ "un rayo, una bomba o un acelerón."
	),
	"vocab.gadget.word": "Gadget",
	"vocab.gadget.meaning":
	"Una pequeña habilidad extra que puedes usar unas pocas veces por partida.",
	"vocab.starPower.word": "Star Power",
	"vocab.starPower.meaning":
	"Una bonificación pasiva que recibe un luchador con un nivel de poder alto.",
	"vocab.hypercharge.word": "Hypercharge",
	"vocab.hypercharge.meaning":
	(
		"Un Súper potenciado que hace al luchador más fuerte durante un rato. En Hack star "
		+ "el código HYPERCHARGE hace que cada Súper sea un Hypercharge."
	),
	"vocab.showdown.word": "Showdown",
	"vocab.showdown.meaning": "Modo en el que gana el último luchador en pie.",
	"vocab.gemGrab.word": "Gem Grab",
	"vocab.gemGrab.meaning": "Modo por equipos: recoge y conserva 10 gemas para ganar.",
	"vocab.brawlBall.word": "Brawl Ball",
	"vocab.brawlBall.meaning": "Modo por equipos: marca dos goles, como en el fútbol.",
	"vocab.bush.word": "Arbusto",
	"vocab.bush.meaning": "Hierba alta donde se esconden los luchadores.",
	"vocab.main.word": "Main",
	"vocab.main.meaning": "El luchador con el que más juega un niño.",
	"vocab.push.word": "Push / pushear",
	"vocab.push.meaning": "Jugar mucho para ganar trofeos con un luchador.",
	"vocab.camping.word": "Campear",
	"vocab.camping.meaning": "Esconderse (a menudo en un arbusto) y esperar a los demás.",
	"vocab.tank.word": "Tanque",
	"vocab.tank.meaning": "Un tipo de luchador con mucha vida que lucha de cerca.",
	"vocab.sharpshooter.word": "Francotirador",
	"vocab.sharpshooter.meaning":
	"Un tipo de luchador que dispara desde muy lejos pero tiene menos vida.",
	"vocab.thrower.word": "Lanzador",
	"vocab.thrower.meaning":
	"Un tipo de luchador cuyos tiros vuelan por encima de los muros y explotan donde caen.",
	"vocab.starrDrop.word": "Starr Drop",
	"vocab.starrDrop.meaning": "Una caja de recompensa sorpresa.",
	"vocab.brawlPass.word": "Brawl Pass",
	"vocab.brawlPass.meaning": "Pase de temporada con recompensas por jugar.",
	"vocab.gg.word": "GG",
	"vocab.gg.meaning": "«Good game» (buena partida), se dice al final de una partida.",
	"vocab.overtime.word": "Prórroga",
	"vocab.overtime.meaning":
	(
		"Un minuto más cuando se acaba el tiempo y queda más de un luchador; los muros y "
		+ "los arbustos se rompen."
	),
	"vocab.hackCode.word": "Código hack",
	"vocab.hackCode.meaning":
	"Solo en Hack star: un código secreto (escrito o en QR) que te da extras.",
	"vocab.room.word": "Sala",
	"vocab.room.meaning":
	(
		"Un sitio en el servidor del juego donde hasta {players} jugadores con la misma "
		+ "wifi juegan una partida juntos; uno la crea y los demás se unen con su código."
	),
	"vocab.account.word": "Cuenta",
	"vocab.account.meaning":
	(
		"Tu propio jugador en este dispositivo: hasta {accounts} cuentas lo comparten, cada "
		+ "una con sus trofeos, créditos, luchadores, códigos hack e idioma."
	),
	"vocab.reset.word": "Reiniciar",
	"vocab.reset.meaning":
	(
		"Devuelve una cuenta al principio (Ajustes): sin créditos ni trofeos, solo los primeros "
		+ "luchadores. Su nombre, idioma, códigos hack y luchadores creados se quedan."
	),
	"vocab.createFighter.word": "Crear un luchador",
	"vocab.createFighter.meaning":
	(
		"Diseñas tu propio luchador: nombre, tipo, colores, cabeza y cuerpo. El primero es "
		+ "gratis; cambiarlo después cuesta {cost} C."
	),
	"vocab.creator.word": "CREATOR",
	"vocab.creator.meaning":
	(
		"Solo en Hack star: un código hack que te deja crear más de un luchador, hasta "
		+ "{fighters}; cada luchador extra cuesta {cost} C."
	),
	"vocab.music.word": "Música",
	"vocab.music.meaning":
	(
		"La melodía que suena durante una partida. En Ajustes la activas o la desactivas y "
		+ "eliges una pista. Un dispositivo sin pistas de música se queda en silencio."
	),
	"vocab.about.word": "Acerca de",
	"vocab.about.meaning":
	(
		"Una página en Ajustes con la versión del juego, los créditos de la música (autor y "
		+ "licencia) y la licencia MIT del juego."
	),
}

const IT: Dictionary[String, String] = {
	"vocab.fighter.word": "Brawler / combattente",
	"vocab.fighter.meaning": "Un personaggio con cui giochi.",
	"vocab.trophies.word": "Trofei",
	"vocab.trophies.meaning":
	"Punti che un combattente vince nelle partite; mostrano quanto sei bravo con lui.",
	"vocab.prestige.word": "Prestige",
	"vocab.prestige.meaning":
	(
		"Prestigio: un livello che un combattente raggiunge ogni {level} trofei, mostrato "
		+ "come un distintivo con un numero."
	),
	"vocab.powerLevel.word": "Livello di potenza",
	"vocab.powerLevel.meaning":
	(
		"Quanto è forte un combattente (da 1 a {max}; fino a {hackMax} in Hack star con un "
		+ "codice hack). Ogni livello aggiunge salute e danno; il livello successivo si "
		+ "compra con i crediti."
	),
	"vocab.rarity.word": "Rarità",
	"vocab.rarity.meaning":
	"Quanto è raro un combattente o una skin: Raro, Super raro, Epico, Mitico, Leggendario.",
	"vocab.skin.word": "Skin",
	"vocab.skin.meaning":
	(
		"Un aspetto diverso (un costume) per un combattente; non lo rende più forte. "
		+ "La skin Default è gratis, le altre skin si comprano nel Negozio. Un combattente "
		+ "che crei tu può avere fino a {skins} skin tue, gratis."
	),
	"vocab.legendarySkin.word": "Skin leggendaria",
	"vocab.legendarySkin.meaning": "Le skin più rare e con l'aspetto più speciale.",
	"vocab.shop.word": "Negozio",
	"vocab.shop.meaning": "Il posto nella schermata home dove compri le skin con i crediti.",
	"vocab.skinOfTheDay.word": "Skin del giorno",
	"vocab.skinOfTheDay.meaning":
	"Una skin del Negozio che costa meno per un giorno; cambia ogni giorno.",
	"vocab.credits.word": "Crediti",
	"vocab.credits.meaning":
	(
		"Soldi che guadagni nelle partite per sbloccare i combattenti, alzare il loro "
		+ "livello di potenza e comprare skin."
	),
	"vocab.world.word": "Mondo",
	"vocab.world.meaning":
	(
		"Il posto dove si gioca una partita. Hack star ha {worlds} mondi, ognuno in "
		+ "Piccolo, Media e Grande; ne scegli uno prima di Gioca, Allenamento o una stanza."
	),
	"vocab.worldCoins.word": "Monete mondo",
	"vocab.worldCoins.meaning":
	(
		"Un secondo tipo di soldi: ne ricevi {reward} ogni {step} trofei, o da speciali "
		+ "codici hack, e li spendi per sbloccare mondi e dimensioni più grandi."
	),
	"vocab.super.word": "Super",
	"vocab.super.meaning":
	(
		"Un attacco speciale che si carica colpendo i nemici. In Hack star ogni tipo ha la "
		+ "sua: una raffica di grossi colpi, un anello d'urto, un raggio, una bomba o uno "
		+ "scatto."
	),
	"vocab.gadget.word": "Gadget",
	"vocab.gadget.meaning": "Una piccola abilità extra che puoi usare alcune volte per partita.",
	"vocab.starPower.word": "Star Power",
	"vocab.starPower.meaning":
	"Un bonus passivo che un combattente ottiene a un livello di potenza alto.",
	"vocab.hypercharge.word": "Hypercharge",
	"vocab.hypercharge.meaning":
	(
		"Una Super potenziata che rende il combattente più forte per poco tempo. In Hack "
		+ "star il codice HYPERCHARGE rende ogni Super un Hypercharge."
	),
	"vocab.showdown.word": "Showdown",
	"vocab.showdown.meaning": "Modalità in cui vince l'ultimo combattente rimasto in piedi.",
	"vocab.gemGrab.word": "Gem Grab",
	"vocab.gemGrab.meaning": "Modalità a squadre: raccogli e tieni 10 gemme per vincere.",
	"vocab.brawlBall.word": "Brawl Ball",
	"vocab.brawlBall.meaning": "Modalità a squadre: segna due gol, come nel calcio.",
	"vocab.bush.word": "Cespuglio",
	"vocab.bush.meaning": "Erba alta dove si nascondono i combattenti.",
	"vocab.main.word": "Main",
	"vocab.main.meaning": "Il combattente con cui un bambino gioca di più.",
	"vocab.push.word": "Push / pushare",
	"vocab.push.meaning": "Giocare tanto per vincere trofei con un combattente.",
	"vocab.camping.word": "Camperare",
	"vocab.camping.meaning": "Nascondersi (spesso in un cespuglio) e aspettare gli altri.",
	"vocab.tank.word": "Tank",
	"vocab.tank.meaning": "Un tipo di combattente con tanta salute che combatte da vicino.",
	"vocab.sharpshooter.word": "Cecchino",
	"vocab.sharpshooter.meaning":
	"Un tipo di combattente che spara da molto lontano ma ha meno salute.",
	"vocab.thrower.word": "Lanciatore",
	"vocab.thrower.meaning":
	"Un tipo di combattente i cui colpi volano sopra i muri ed esplodono dove cadono.",
	"vocab.starrDrop.word": "Starr Drop",
	"vocab.starrDrop.meaning": "Una scatola premio a sorpresa.",
	"vocab.brawlPass.word": "Brawl Pass",
	"vocab.brawlPass.meaning": "Pass stagionale con premi per giocare.",
	"vocab.gg.word": "GG",
	"vocab.gg.meaning": "«Good game» (bella partita), si dice alla fine di una partita.",
	"vocab.overtime.word": "Supplementari",
	"vocab.overtime.meaning":
	(
		"Un minuto in più quando il tempo finisce e resta più di un combattente; i muri e "
		+ "i cespugli si rompono."
	),
	"vocab.hackCode.word": "Codice hack",
	"vocab.hackCode.meaning":
	"Solo in Hack star: un codice segreto (scritto o QR) che ti dà degli extra.",
	"vocab.room.word": "Stanza",
	"vocab.room.meaning":
	(
		"Un posto sul server del gioco dove fino a {players} giocatori sullo stesso Wi-Fi "
		+ "giocano una partita insieme; uno la crea e gli altri entrano con il suo codice."
	),
	"vocab.account.word": "Account",
	"vocab.account.meaning":
	(
		"Il tuo giocatore su questo dispositivo: fino a {accounts} account lo condividono, "
		+ "ognuno con i suoi trofei, crediti, combattenti, codici hack e la sua lingua."
	),
	"vocab.reset.word": "Azzera",
	"vocab.reset.meaning":
	(
		"Riporta un account all'inizio (Impostazioni): niente crediti e niente trofei, solo i "
		+ "primi combattenti. Nome, lingua, codici hack e combattenti creati restano."
	),
	"vocab.createFighter.word": "Crea un combattente",
	"vocab.createFighter.meaning":
	(
		"Disegni il tuo combattente: nome, tipo, colori, testa e corpo. Il primo è gratis; "
		+ "cambiarlo dopo costa {cost} C."
	),
	"vocab.creator.word": "CREATOR",
	"vocab.creator.meaning":
	(
		"Solo in Hack star: un codice hack che ti fa creare più di un combattente, fino a "
		+ "{fighters}; ogni combattente in più costa {cost} C."
	),
	"vocab.music.word": "Musica",
	"vocab.music.meaning":
	(
		"La melodia che suona durante una partita. In Impostazioni la attivi o la disattivi e "
		+ "scegli un brano. Un dispositivo senza brani musicali resta in silenzio."
	),
	"vocab.about.word": "Informazioni",
	"vocab.about.meaning":
	(
		"Una pagina in Impostazioni con la versione del gioco, i crediti della musica (autore "
		+ "e licenza) e la licenza MIT del gioco."
	),
}
