extends RefCounted
## The texts of "How to play" and of the start hint of Training and of a match (spec 15 D2,
## area `help`; Step 22). `ControlsHelp` fills the `{…}` placeholders with the numbers of the
## rules, so a text stays true when a rule changes. The names of the camera views, the light
## presets and the colour variations are added by the rule scripts that own them (Step 23). The
## Svelte game's words are reused where they exist; Swiss German is written as Zurich German.

const EN: Dictionary[String, String] = {
	"help.keyboardHint":
	(
		"Move: WASD or arrow keys\nShoot: Space\nSuper: E or right mouse button\n"
		+ "View: V or 1-8, light: L and K, colours: C"
	),
	"help.touchHint": "Move: left stick, shoot: right stick\nSuper: the button above it",
	"help.moreInInfo": "More in Info",
	"help.controls.title": "Controls",
	"help.controls.text":
	(
		"Keyboard: move with WASD or the arrow keys and shoot with Space (hold it to keep "
		+ "firing). Touch: move with the left stick; drag the right stick and let go to "
		+ "shoot that way, or tap it to shoot at the nearest target. Space and a tap fire "
		+ "at the nearest target in range ({range} metres), or straight ahead. "
		+ "V switches the camera view, 1 to 8 choose one ({views}). "
		+ "L switches the lighting ({lights}), K a saturation boost. "
		+ "C switches the colours ({colours}) in {canyon} and in {sky} {small}; the other worlds "
		+ "keep their one look. "
		+ "Back goes home."
	),
	"help.match.title": "Match",
	"help.match.text":
	(
		"You fight {bots} bots; Settings on the home screen chooses their level and how "
		+ "many (1 to {max}). The last fighter standing wins. When the {seconds} seconds are "
		+ "over with more than one fighter left, the match goes on for {overtime} more "
		+ "seconds (overtime) and the rocks and bushes break apart, so nobody can "
		+ "hide. If more than one fighter is still in when overtime ends, it is a "
		+ "draw. Stop shooting and stay unhit for {heal} seconds and your health comes "
		+ "back."
	),
	"help.training.title": "Training",
	"help.training.text":
	"Practise on {dummies} dummies. A broken dummy comes back after {respawn} seconds.",
	"help.worlds.title": "Worlds and world coins",
	"help.worlds.text":
	(
		"Tap the world button on the home screen to choose a world and a size before Play, "
		+ "Training or a friends' room. {free} of the {count} worlds are free in Small ({names}); "
		+ "the other worlds and every Medium and Large size are unlocked with world coins. "
		+ "Medium has about {medium} times the ground of Small, Large about {large} times, "
		+ "with more cover. You get {reward} world coins each time your trophies reach the "
		+ "next {step} for the first time, and special world-coin hack codes give more (each "
		+ "can be used again after {days} days). A locked world costs {smallPrice} world coins "
		+ "up to Small, {mediumPrice} up to Medium and {largePrice} up to Large; the next "
		+ "size of a world you own costs {next}. In a room everyone plays in the host's world, "
		+ "even if it is locked for them."
	),
	"help.types.title": "Fighter types",
	"help.types.intro": "Every fighter has a type that says how it attacks.",
	"help.types.line": "{name}: {about}. Range {range} metres, Super: {super}.",
	"help.superName.blast": "Blast",
	"help.superName.shockwave": "Shockwave",
	"help.superName.beam": "Beam",
	"help.superName.dash": "Dash",
	"help.superName.bomb": "Bomb",
	"help.super.title": "Super and Hypercharge",
	"help.super.text":
	(
		"Every shot that hits an enemy charges your Super; {hits} hits fill it. Press E or "
		+ "the right mouse button (on a touch screen, the Super button above the right "
		+ "stick) to fire your Super. Every type has its own: the Spreader's blast of "
		+ "{shots} big shots, the Tank's shockwave ring of {ring} shots, the Sharpshooter's "
		+ "beam that goes through everyone, the Thrower's bomb that explodes where it lands "
		+ "and the Speedy's dash that hurts what it touches. The shots fly farther, go "
		+ "through walls and do more damage. After {supers} Supers the next one is a "
		+ "Hypercharge: for {seconds} seconds you glow, move {boost}% faster, do {boost}% "
		+ "more damage and the blast has {hyperShots} shots (the ring {hyperRing}, the dash "
		+ "lasts {dash} seconds). Bots charge and use Supers too, and it works in Training."
	),
	"help.trophies.title": "Trophies and Prestige",
	"help.trophies.text":
	(
		"A win gives your fighter +{trophies} trophies. At every {level} trophies it "
		+ "reaches a new Prestige."
	),
	"help.credits.title": "Credits and power",
	"help.credits.text":
	(
		"A match gives credits: {win} for a win, {defeat} for a defeat or when the time is "
		+ "up. Open a fighter on the Fighters screen to unlock it ({rare} credits for a "
		+ "Rare, {legendary} for a Legendary) or to raise its power level ({upgrade} "
		+ "credits times the level you have). Each level adds {bonus}% health and damage."
	),
	"help.shop.title": "Shop",
	"help.shop.text":
	(
		"Open Shop on the home screen to buy skins with credits: {epic} for an Epic, "
		+ "{mythic} for a Mythic and {legendary} for a Legendary skin. Every day one skin "
		+ "is the Skin of the day, {discount}% off, shown first. A skin of a locked fighter "
		+ "can be bought once you unlock the fighter. On the Fighters screen you can try "
		+ "on a skin before you buy it."
	),
	"help.friends.title": "Play with friends",
	"help.friends.text":
	(
		"Open Play with friends on the home screen and create a room: you get a "
		+ "{length}-letter code and a QR code. Up to {friends} friends on the same Wi-Fi "
		+ "join by typing the code or scanning the QR code. Choose the bots in Settings "
		+ "first; you start the match. Your friends are on your team against the "
		+ "bots, and shots do not hurt teammates. If a friend leaves, a bot takes "
		+ "their fighter and the match goes on; if you leave, the match ends in a "
		+ "draw for the others. Everyone keeps their own trophies and credits on "
		+ "their own device."
	),
	"help.accounts.title": "Accounts and languages",
	"help.accounts.text":
	(
		"Up to {accounts} players can share one device. Tap your name at the top of the home "
		+ "screen to switch to another account or to add one; each account has its own "
		+ "trophies, credits, fighters, hack codes and language. In Settings you choose the "
		+ "language (English, German, Swiss German, Spanish or Italian) and can reset the "
		+ "account's coins and trophies; its name, language and hack codes stay. Settings "
		+ "also has the Music switch and the choice of track for the matches, and About, "
		+ "which credits the music."
	),
	"help.creator.title": "Create a fighter",
	"help.creator.text":
	(
		"Open Fighters and tap Create a fighter: pick a name, a type, two colours, a head, "
		+ "a body, hands and legs. Your first fighter is free and ready to play; Change on its "
		+ "screen costs {cost} C. Under Skins you can make up to {skins} skins of your own "
		+ "for it, free. To create more than one you need the hack code CREATOR: each extra fighter "
		+ "then costs {cost} C, up to {max} in all, and the extras wait again when the code ends."
	),
	"help.hack.title": "Hack codes",
	"help.hack.text":
	(
		"Open Hack on the home screen. Type a code, or scan its QR code in the browser "
		+ "version. The code HYPERCHARGE makes every Super a Hypercharge and charges it "
		+ "faster."
	),
}

const DE: Dictionary[String, String] = {
	"help.keyboardHint":
	(
		"Bewegen: WASD oder Pfeiltasten\nSchießen: Leertaste\nSuper: E oder rechte Maustaste\n"
		+ "Ansicht: V oder 1-8, Licht: L und K, Farben: C"
	),
	"help.touchHint": "Bewegen: linker Stick, schießen: rechter Stick\nSuper: der Knopf darüber",
	"help.moreInInfo": "Mehr in Info",
	"help.controls.title": "Steuerung",
	"help.controls.text":
	(
		"Tastatur: Bewege dich mit WASD oder den Pfeiltasten und schieße mit der Leertaste "
		+ "(gedrückt halten für Dauerfeuer). Touch: Bewege dich mit dem linken Stick; zieh "
		+ "den rechten Stick und lass los, um in diese Richtung zu schießen, oder tippe "
		+ "darauf, um auf das nächste Ziel zu schießen. Leertaste und Tippen schießen auf "
		+ "das nächste Ziel in Reichweite ({range} Meter) oder geradeaus. "
		+ "V wechselt die Kameraansicht, 1 bis 8 wählen eine aus ({views}). "
		+ "L wechselt die Beleuchtung ({lights}), K macht die Farben kräftiger. "
		+ "C wechselt die Farben ({colours}) in {canyon} und in {sky} ({small}); die anderen "
		+ "Welten behalten ihr einziges Aussehen. "
		+ "Zurück geht zum Start."
	),
	"help.match.title": "Match",
	"help.match.text":
	(
		"Du kämpfst gegen {bots} Bots; in den Einstellungen auf dem Startbildschirm wählst "
		+ "du ihre Stufe und wie viele es sind (1 bis {max}). Wer als Letzter übrig bleibt, "
		+ "gewinnt. Sind die {seconds} Sekunden um und ist noch mehr als ein Kämpfer übrig, "
		+ "geht das Match noch {overtime} Sekunden weiter (Verlängerung) und die Felsen "
		+ "und Büsche gehen kaputt, damit sich niemand verstecken kann. Ist nach der "
		+ "Verlängerung noch mehr als ein Kämpfer dabei, ist es ein Unentschieden. Hör auf "
		+ "zu schießen und werde {heal} Sekunden lang nicht getroffen, dann kommt dein "
		+ "Leben zurück."
	),
	"help.training.title": "Training",
	"help.training.text":
	"Übe an {dummies} Dummys. Ein kaputter Dummy kommt nach {respawn} Sekunden zurück.",
	"help.worlds.title": "Welten und Weltmünzen",
	"help.worlds.text":
	(
		"Tippe auf dem Startbildschirm auf den Welt-Knopf, um vor Spielen, Training oder "
		+ "einem Freunde-Raum eine Welt und eine Grösse zu wählen. {free} der {count} Welten "
		+ "sind in Klein gratis ({names}); die anderen Welten und jede mittlere und grosse "
		+ "Grösse schaltest du mit Weltmünzen frei. Mittel hat etwa {medium}-mal so viel "
		+ "Boden wie Klein, Gross etwa {large}-mal, mit mehr Deckung. Du bekommst {reward} "
		+ "Weltmünzen, wenn deine Trophäen zum ersten Mal die nächsten {step} erreichen, "
		+ "und besondere Weltmünzen-Hack-Codes geben mehr (jeder kann nach {days} Tagen "
		+ "wieder benutzt werden). Eine gesperrte Welt kostet {smallPrice} Weltmünzen bis Klein, "
		+ "{mediumPrice} bis Mittel und {largePrice} bis Gross; die nächste Grösse einer "
		+ "Welt, die du hast, kostet {next}. In einem Raum spielen alle in der Welt des "
		+ "Gastgebers, auch wenn sie für sie gesperrt ist."
	),
	"help.types.title": "Kämpfertypen",
	"help.types.intro": "Jeder Kämpfer hat einen Typ, der sagt, wie er angreift.",
	"help.types.line": "{name}: {about}. Reichweite {range} Meter, Super: {super}.",
	"help.superName.blast": "Salve",
	"help.superName.shockwave": "Schockwelle",
	"help.superName.beam": "Strahl",
	"help.superName.dash": "Sprint",
	"help.superName.bomb": "Bombe",
	"help.super.title": "Super und Hypercharge",
	"help.super.text":
	(
		"Jeder Schuss, der einen Gegner trifft, lädt deinen Super auf; {hits} Treffer "
		+ "füllen ihn. Drücke E oder die rechte Maustaste (auf einem Touchscreen den "
		+ "Super-Knopf über dem rechten Stick), um deinen Super zu feuern. Jeder Typ hat "
		+ "seinen eigenen: die Salve des Streuers mit {shots} großen Schüssen, der "
		+ "Schockwellen-Ring des Tanks mit {ring} Schüssen, der Strahl des Scharfschützen, "
		+ "der durch alle hindurchgeht, die Bombe des Werfers, die dort explodiert, wo "
		+ "sie landet, und der Sprint des Flitzers, der wehtut, was er berührt. Die "
		+ "Schüsse fliegen weiter, gehen durch Mauern und machen mehr Schaden. Nach "
		+ "{supers} Supers ist der nächste ein Hypercharge: {seconds} Sekunden lang "
		+ "leuchtest du, bist {boost} % schneller, machst {boost} % mehr Schaden und die "
		+ "Salve hat {hyperShots} Schüsse (der Ring {hyperRing}, der Sprint dauert {dash} "
		+ "Sekunden). Auch Bots laden Supers auf und benutzen sie, und es funktioniert "
		+ "im Training."
	),
	"help.trophies.title": "Trophäen und Prestige",
	"help.trophies.text":
	(
		"Ein Sieg gibt deinem Kämpfer +{trophies} Trophäen. Bei jeweils {level} Trophäen "
		+ "erreicht er ein neues Prestige."
	),
	"help.credits.title": "Credits und Power",
	"help.credits.text":
	(
		"Ein Match gibt Credits: {win} für einen Sieg, {defeat} für eine Niederlage oder "
		+ "wenn die Zeit um ist. Öffne einen Kämpfer auf dem Kämpfer-Bildschirm, um ihn "
		+ "freizuschalten ({rare} Credits für einen Seltenen, {legendary} für einen "
		+ "Legendären) oder um seine Power-Stufe zu erhöhen ({upgrade} Credits mal die "
		+ "Stufe, die du hast). Jede Stufe gibt {bonus} % mehr Leben und Schaden."
	),
	"help.shop.title": "Shop",
	"help.shop.text":
	(
		"Öffne den Shop auf dem Startbildschirm, um Skins mit Credits zu kaufen: {epic} "
		+ "für einen Epischen, {mythic} für einen Mythischen und {legendary} für einen "
		+ "Legendären Skin. Jeden Tag ist ein Skin der Skin des Tages, {discount} % "
		+ "billiger, und wird zuerst gezeigt. Einen Skin eines gesperrten Kämpfers kannst "
		+ "du kaufen, sobald du den Kämpfer freischaltest. Auf dem Kämpfer-Bildschirm "
		+ "kannst du einen Skin anprobieren, bevor du ihn kaufst."
	),
	"help.friends.title": "Mit Freunden spielen",
	"help.friends.text":
	(
		"Öffne „Mit Freunden spielen“ auf dem Startbildschirm und erstelle einen Raum: "
		+ "Du bekommst einen Code mit {length} Buchstaben und einen QR-Code. Bis zu "
		+ "{friends} Freunde im selben WLAN treten bei, indem sie den Code tippen oder den "
		+ "QR-Code scannen. Wähle zuerst die Bots in den Einstellungen; du startest das "
		+ "Match. Deine Freunde sind in deinem Team gegen die Bots, und Schüsse tun "
		+ "Teamkollegen nicht weh. Verlässt ein Freund den Raum, übernimmt ein Bot seinen "
		+ "Kämpfer und das Match geht weiter; verlässt du ihn, endet das Match für die "
		+ "anderen unentschieden. Alle behalten ihre eigenen Trophäen und Credits auf "
		+ "ihrem eigenen Gerät."
	),
	"help.accounts.title": "Konten und Sprachen",
	"help.accounts.text":
	(
		"Bis zu {accounts} Spieler können sich ein Gerät teilen. Tippe oben auf dem "
		+ "Startbildschirm auf deinen Namen, um zu einem anderen Konto zu wechseln oder eins "
		+ "hinzuzufügen; jedes Konto hat eigene Trophäen, Credits, Kämpfer, Hack-Codes und eine "
		+ "eigene Sprache. In den Einstellungen wählst du die Sprache (Englisch, Deutsch, "
		+ "Schweizerdeutsch, Spanisch oder Italienisch) und kannst die Credits und Trophäen "
		+ "des Kontos zurücksetzen; Name, Sprache und Hack-Codes bleiben. Die Einstellungen "
		+ "haben auch den Musik-Schalter und die Wahl des Liedes für die Matches sowie Über "
		+ "das Spiel mit den Angaben zur Musik."
	),
	"help.creator.title": "Kämpfer erstellen",
	"help.creator.text":
	(
		"Öffne Kämpfer und tippe auf Kämpfer erstellen: wähle einen Namen, einen Typ, zwei "
		+ "Farben, einen Kopf, einen Körper, Hände und Beine. Dein erster Kämpfer ist gratis "
		+ "und sofort spielbar; Ändern auf seinem Bildschirm kostet {cost} C. Unter Skins "
		+ "kannst du bis zu {skins} eigene Skins dafür erstellen, gratis. Für mehr als einen brauchst "
		+ "du den Hack-Code CREATOR: jeder weitere Kämpfer kostet dann {cost} C, insgesamt bis "
		+ "zu {max}, und die weiteren warten wieder, wenn der Code endet."
	),
	"help.hack.title": "Hack-Codes",
	"help.hack.text":
	(
		"Öffne Hack auf dem Startbildschirm. Tippe einen Code oder scanne seinen QR-Code "
		+ "in der Browser-Version. Der Code HYPERCHARGE macht jeden Super zu einem "
		+ "Hypercharge und lädt ihn schneller auf."
	),
}

const GSW: Dictionary[String, String] = {
	"help.keyboardHint":
	(
		"Bewege: WASD oder Pfiiltaschte\nSchüsse: Leertaschte\nSuper: E oder rächti Muustaschte\n"
		+ "Aasicht: V oder 1-8, Liecht: L und K, Farbe: C"
	),
	"help.touchHint": "Bewege: linke Stick, schüsse: rächte Stick\nSuper: de Chnopf drüber",
	"help.moreInInfo": "Meh i Info",
	"help.controls.title": "Steuerig",
	"help.controls.text":
	(
		"Tastatur: Beweg di mit WASD oder de Pfiiltaschte und schüss mit de Leertaschte "
		+ "(gedrückt haa für Duurfüür). Touch: Beweg di mit em linke Stick; zieh de rächt "
		+ "Stick und looss los, zum i die Richtig z schüsse, oder tipp druf, zum uf s "
		+ "nächscht Ziel z schüsse. Leertaschte und Tippe schüssed uf s nächscht Ziel i de "
		+ "Reichwiiti ({range} Meter) oder grad us. "
		+ "V wächslet d Kameraasicht, 1 bis 8 wähled eini us ({views}). "
		+ "L wächslet s Liecht ({lights}), K macht d Farbe chräftiger. "
		+ "C wächslet d Farbe ({colours}) i {canyon} und i de {sky} ({small}); di andere "
		+ "Wälte händ nume ihres einte Uusgseh. "
		+ "Zrugg gaht zum Start."
	),
	"help.match.title": "Match",
	"help.match.text":
	(
		"Du kämpfsch gäge {bots} Bots; i de Iistellige uf em Startbildschirm wählsch du "
		+ "ihri Stufe und wie vill es sind (1 bis {max}). Wer als Letschte übrig blibt, "
		+ "gwünnt. Sind d {seconds} Sekunde um und isch no meh als ei Kämpfer übrig, gaht "
		+ "s Match na {overtime} Sekunde wiiter (Verlängerig) und d Felse und Büsch gönd "
		+ "kaputt, dass sich niemer cha verstecke. Isch nach de Verlängerig na meh als ei "
		+ "Kämpfer debii, isch es es Unentschiede. Hör uf schüsse und wirsch {heal} Sekunde "
		+ "lang nöd träffe, denn chunnt dis Läbe zrugg."
	),
	"help.training.title": "Training",
	"help.training.text":
	"Üebe a {dummies} Dummys. En kaputte Dummy chunnt nach {respawn} Sekunde zrugg.",
	"help.worlds.title": "Wälte und Wältmünze",
	"help.worlds.text":
	(
		"Tipp ufem Startbildschirm uf de Wält-Chnopf, zum vor em Spile, em Training oder "
		+ "emene Fründe-Ruum en Wält und e Grössi uuszwähle. {free} vo de {count} Wälte sind "
		+ "i Chli gratis ({names}); di andere Wälte und jedi mittlere und grossi Grössi "
		+ "schaltisch mit Wältmünze frei. Mittel het öppe {medium}-mal so vil Bode wie Chli, "
		+ "Gross öppe {large}-mal, mit meh Deckig. Du überchunnsch {reward} Wältmünze, wänn "
		+ "dini Trophäe zum erschte Mal di nächste {step} erreiched, und bsundrigi "
		+ "Wältmünze-Hack-Code gänd meh (jede cha nach {days} Täg wieder bruucht werde). "
		+ "Ä gsperrti Wält choschtet {smallPrice} Wältmünze bis Chli, {mediumPrice} bis Mittel und "
		+ "{largePrice} bis Gross; die nächst Grössi vomene Wält, wo du hesch, choschtet "
		+ "{next}. I emene Ruum spiled alli i de Wält vom Gaschtgäber, au wänn si für si "
		+ "gsperrt isch."
	),
	"help.types.title": "Kämpfertype",
	"help.types.intro": "Jede Kämpfer het en Typ, wo seit, wie er aagriift.",
	"help.types.line": "{name}: {about}. Reichwiiti {range} Meter, Super: {super}.",
	"help.superName.blast": "Salve",
	"help.superName.shockwave": "Schockwälle",
	"help.superName.beam": "Strahl",
	"help.superName.dash": "Sprint",
	"help.superName.bomb": "Bombe",
	"help.super.title": "Super und Hypercharge",
	"help.super.text":
	(
		"Jede Schuss, wo en Gägner trifft, ladt din Super uf; {hits} Treffer fülled en. "
		+ "Drück E oder die rächt Muustaschte (uf emene Touchscreen de Super-Chnopf überem "
		+ "rächte Stick), zum din Super z füüre. Jede Typ het sin eigete: d Salve vom "
		+ "Streuer mit {shots} grosse Schüss, de Schockwälle-Ring vom Tank mit {ring} "
		+ "Schüss, de Strahl vom Scharfschütz, wo dur alli düregaht, d Bombe vom Wärfer, "
		+ "wo det explodiert, wo sie landet, und de Sprint vom Flitzer, wo weh tuet, was "
		+ "er berüehrt. D Schüss flüüged wiiter, gönd dur Muure und mached meh Schade. "
		+ "Nach {supers} Supers isch de nächscht en Hypercharge: {seconds} Sekunde lang "
		+ "lüüchtisch du, bisch {boost} % schnäller, machsch {boost} % meh Schade und d "
		+ "Salve het {hyperShots} Schüss (de Ring {hyperRing}, de Sprint duuret {dash} "
		+ "Sekunde). Au d Bots lädet Supers uf und bruched sie, und es gaht im Training."
	),
	"help.trophies.title": "Trophäe und Prestige",
	"help.trophies.text":
	(
		"En Sieg git dim Kämpfer +{trophies} Trophäe. Bi all {level} Trophäe erreicht er "
		+ "es nöis Prestige."
	),
	"help.credits.title": "Credits und Power",
	"help.credits.text":
	(
		"Es Match git Credits: {win} für en Sieg, {defeat} für e Niederlag oder wänn d "
		+ "Ziit um isch. Öffne en Kämpfer uf em Kämpfer-Bildschirm, zum en freizschalte "
		+ "({rare} Credits für en Sältene, {legendary} für en Legendäre) oder zum sini "
		+ "Power-Stufe z erhöhe ({upgrade} Credits mal d Stufe, wo du hesch). Jedi Stufe "
		+ "git {bonus} % meh Läbe und Schade."
	),
	"help.shop.title": "Shop",
	"help.shop.text":
	(
		"Öffne de Shop uf em Startbildschirm, zum Skins mit Credits chaufe: {epic} für en "
		+ "Epische, {mythic} für en Mythische und {legendary} für en Legendäre Skin. Jede "
		+ "Tag isch en Skin de Skin vom Tag, {discount} % billiger, und wird zerscht zeigt. "
		+ "En Skin vomene gsperrte Kämpfer chasch chaufe, sobald du de Kämpfer "
		+ "freischaltisch. Uf em Kämpfer-Bildschirm chasch en Skin aaprobiere, bevor du "
		+ "en chaufsch."
	),
	"help.friends.title": "Mit Fründe spiele",
	"help.friends.text":
	(
		"Öffne „Mit Fründe spiele“ uf em Startbildschirm und mach en Raum: Du überchunnsch "
		+ "en Code mit {length} Buechstabe und en QR-Code. Bis zu {friends} Fründe im "
		+ "gliiche WLAN träted bi, indem sie de Code tipped oder de QR-Code scanned. Wähl "
		+ "zerscht d Bots i de Iistellige; du startisch s Match. Dini Fründe sind i dim "
		+ "Team gäge d Bots, und Schüss tüend Teamkollege nöd weh. Wänn en Fründ de Raum "
		+ "verlaht, überimmt en Bot sin Kämpfer und s Match gaht wiiter; wänn du gasch, "
		+ "ändet s Match für di andere unentschiede. Alli bhaltet ihri eigete Trophäe und "
		+ "Credits uf ihrem eigete Grät."
	),
	"help.accounts.title": "Konte und Sprache",
	"help.accounts.text":
	(
		"Bis zu {accounts} Spieler chönd sich es Gerät teile. Tipp obe uf em Startbildschirm "
		+ "uf dä Name, zum zunere andere Konto wächsle oder eis dezuetue; jedes Konto het "
		+ "eigeni Trophäe, Credits, Kämpfer, Hack-Code und e eigeti Sprach. I de Iistellige "
		+ "wählsch d Sprach us (Änglisch, Dütsch, Schwiizerdütsch, Spanisch oder Italiänisch) "
		+ "und chasch d Credits und Trophäe vom Konto zruggsetze; Name, Sprach und Hack-Code "
		+ "blibed. D Iistellige händ au dä Musig-Schalter und d Wahl vom Lied für d Matches "
		+ "und Über s Spiil mit de Aagabe zur Musig."
	),
	"help.creator.title": "Kämpfer mache",
	"help.creator.text":
	(
		"Öffne Kämpfer und tipp uf Kämpfer mache: wähl en Name, en Typ, zwei Farbe, en Chopf, "
		+ "en Körper, Händ und Bei. Din erschte Kämpfer isch gratis und grad spielbar; Ändere "
		+ "uf sim Bildschirm choschtet {cost} C. Under Skins chasch bis zu {skins} eigeni Skins "
		+ "defür mache, gratis. Für meh als eine bruchsch de Hack-Code CREATOR: jede "
		+ "witeri Kämpfer choschtet denn {cost} C, insgesamt bis zu {max}, und die witere "
		+ "wartet wieder, wenn de Code ufhört."
	),
	"help.hack.title": "Hack-Code",
	"help.hack.text":
	(
		"Öffne Hack uf em Startbildschirm. Tipp en Code oder scan sin QR-Code i de "
		+ "Browser-Version. De Code HYPERCHARGE macht jede Super zunemene Hypercharge und "
		+ "ladt en schnäller uf."
	),
}

const ES: Dictionary[String, String] = {
	"help.keyboardHint":
	(
		"Mover: WASD o flechas\nDisparar: Espacio\nSúper: E o botón derecho del ratón\n"
		+ "Vista: V o 1-8, luz: L y K, colores: C"
	),
	"help.touchHint":
	"Mover: palanca izquierda, disparar: palanca derecha\nSúper: el botón encima de ella",
	"help.moreInInfo": "Más en Info",
	"help.controls.title": "Controles",
	"help.controls.text":
	(
		"Teclado: muévete con WASD o las flechas y dispara con la barra espaciadora "
		+ "(mantenla pulsada para seguir disparando). Táctil: muévete con la palanca "
		+ "izquierda; arrastra la palanca derecha y suéltala para disparar en esa "
		+ "dirección, o tócala para disparar al objetivo más cercano. La barra espaciadora "
		+ "y un toque disparan al objetivo más cercano a tu alcance ({range} metros) o "
		+ "hacia delante. V cambia la vista de la cámara, 1 a 8 eligen una ({views}). "
		+ "L cambia la iluminación ({lights}), K da más saturación. "
		+ "C cambia los colores ({colours}) en {canyon} y en {sky} ({small}); los demás mundos "
		+ "mantienen su único aspecto. "
		+ "Atrás vuelve al inicio."
	),
	"help.match.title": "Partida",
	"help.match.text":
	(
		"Luchas contra {bots} bots; en Ajustes, en la pantalla de inicio, eliges su nivel "
		+ "y cuántos son (de 1 a {max}). Gana el último luchador en pie. Cuando pasan los "
		+ "{seconds} segundos y queda más de un luchador, la partida sigue {overtime} "
		+ "segundos más (prórroga) y las rocas y los arbustos se rompen, así que nadie "
		+ "puede esconderse. Si al acabar la prórroga sigue en juego más de un luchador, "
		+ "es un empate. Deja de disparar y no recibas golpes durante {heal} segundos y "
		+ "recuperarás la vida."
	),
	"help.training.title": "Entrenamiento",
	"help.training.text":
	"Practica con {dummies} muñecos. Un muñeco roto vuelve después de {respawn} segundos.",
	"help.worlds.title": "Mundos y monedas de mundo",
	"help.worlds.text":
	(
		"Toca el botón de mundo en la pantalla de inicio para elegir un mundo y un tamaño "
		+ "antes de Jugar, Entrenar o una sala de amigos. {free} de los {count} mundos son "
		+ "gratis en Pequeño ({names}); los demás mundos y cada tamaño Mediano y Grande se "
		+ "desbloquean con monedas de mundo. Mediano tiene unas {medium} veces el suelo de "
		+ "Pequeño y Grande unas {large} veces, con más cobertura. Recibes {reward} monedas "
		+ "de mundo cada vez que tus trofeos llegan por primera vez a los siguientes {step}, "
		+ "y unos códigos hack especiales de monedas de mundo dan más (cada uno se puede "
		+ "usar de nuevo después de {days} días). Un mundo bloqueado cuesta {smallPrice} monedas "
		+ "de mundo hasta Pequeño, {mediumPrice} hasta Mediano y {largePrice} hasta Grande; "
		+ "el siguiente tamaño de un mundo que tienes cuesta {next}. En una sala todos "
		+ "juegan en el mundo del anfitrión, aunque lo tengan bloqueado."
	),
	"help.types.title": "Tipos de luchador",
	"help.types.intro": "Cada luchador tiene un tipo que dice cómo ataca.",
	"help.types.line": "{name}: {about}. Alcance {range} metros, Súper: {super}.",
	"help.superName.blast": "Ráfaga",
	"help.superName.shockwave": "Onda de choque",
	"help.superName.beam": "Rayo",
	"help.superName.dash": "Acelerón",
	"help.superName.bomb": "Bomba",
	"help.super.title": "Súper e Hypercharge",
	"help.super.text":
	(
		"Cada disparo que alcanza a un enemigo carga tu Súper; {hits} impactos lo llenan. "
		+ "Pulsa E o el botón derecho del ratón (en una pantalla táctil, el botón Súper "
		+ "encima de la palanca derecha) para lanzar tu Súper. Cada tipo tiene el suyo: la "
		+ "ráfaga del Dispersor de {shots} tiros grandes, el anillo de onda de choque del "
		+ "Tanque de {ring} tiros, el rayo del Francotirador que atraviesa a todos, la "
		+ "bomba del Lanzador que explota donde cae y el acelerón del Veloz que hace daño "
		+ "a lo que toca. Los tiros llegan más lejos, atraviesan los muros y hacen más "
		+ "daño. Después de {supers} Súper, el siguiente es un Hypercharge: durante "
		+ "{seconds} segundos brillas, te mueves un {boost} % más rápido, haces un {boost} "
		+ "% más de daño y la ráfaga tiene {hyperShots} tiros (el anillo {hyperRing}, el "
		+ "acelerón dura {dash} segundos). Los bots también cargan y usan Súper, y "
		+ "funciona al entrenar."
	),
	"help.trophies.title": "Trofeos y Prestige",
	"help.trophies.text":
	(
		"Una victoria da a tu luchador +{trophies} trofeos. Cada {level} trofeos alcanza "
		+ "un nuevo Prestige."
	),
	"help.credits.title": "Créditos y poder",
	"help.credits.text":
	(
		"Una partida da créditos: {win} por una victoria, {defeat} por una derrota o "
		+ "cuando se acaba el tiempo. Abre un luchador en la pantalla de Luchadores para "
		+ "desbloquearlo ({rare} créditos por uno Raro, {legendary} por uno Legendario) o "
		+ "para subir su nivel de poder ({upgrade} créditos por el nivel que tienes). "
		+ "Cada nivel añade un {bonus} % de vida y de daño."
	),
	"help.shop.title": "Tienda",
	"help.shop.text":
	(
		"Abre la Tienda en la pantalla de inicio para comprar skins con créditos: {epic} "
		+ "por una Épica, {mythic} por una Mítica y {legendary} por una skin Legendaria. "
		+ "Cada día una skin es la Skin del día, con un {discount} % de descuento, y se "
		+ "muestra la primera. Una skin de un luchador bloqueado se puede comprar cuando "
		+ "desbloqueas al luchador. En la pantalla de Luchadores puedes probarte una skin "
		+ "antes de comprarla."
	),
	"help.friends.title": "Jugar con amigos",
	"help.friends.text":
	(
		"Abre «Jugar con amigos» en la pantalla de inicio y crea una sala: obtienes un "
		+ "código de {length} letras y un código QR. Hasta {friends} amigos con la misma "
		+ "wifi se unen escribiendo el código o escaneando el código QR. Elige antes los "
		+ "bots en Ajustes; tú empiezas la partida. Tus amigos están en tu equipo contra "
		+ "los bots y los tiros no hacen daño a los compañeros. Si un amigo se va, un bot "
		+ "toma su luchador y la partida sigue; si te vas tú, la partida acaba en empate "
		+ "para los demás. Cada uno conserva sus propios trofeos y créditos en su propio "
		+ "dispositivo."
	),
	"help.accounts.title": "Cuentas e idiomas",
	"help.accounts.text":
	(
		"Hasta {accounts} jugadores pueden compartir un dispositivo. Toca tu nombre arriba en "
		+ "la pantalla de inicio para cambiar de cuenta o añadir una; cada cuenta tiene sus "
		+ "propios trofeos, créditos, luchadores, códigos hack e idioma. En Ajustes eliges el "
		+ "idioma (inglés, alemán, suizo alemán, español o italiano) y puedes reiniciar los "
		+ "créditos y trofeos de la cuenta; su nombre, idioma y códigos hack se quedan. Ajustes "
		+ "también tiene el interruptor de Música y la elección de la pista para las partidas, "
		+ "y Acerca de, con los créditos de la música."
	),
	"help.creator.title": "Crear un luchador",
	"help.creator.text":
	(
		"Abre Luchadores y toca Crear un luchador: elige un nombre, un tipo, dos colores, una "
		+ "cabeza, un cuerpo, manos y piernas. Tu primer luchador es gratis y se puede usar "
		+ "enseguida; Cambiar en su pantalla cuesta {cost} C. En Skins puedes hacerle hasta "
		+ "{skins} skins propias, gratis. Para crear más de uno necesitas el código hack "
		+ "CREATOR: cada luchador extra cuesta entonces {cost} C, hasta {max} en total, y los "
		+ "extras vuelven a esperar cuando el código termina."
	),
	"help.hack.title": "Códigos hack",
	"help.hack.text":
	(
		"Abre Hack en la pantalla de inicio. Escribe un código o escanea su código QR en "
		+ "la versión del navegador. El código HYPERCHARGE hace que cada Súper sea un "
		+ "Hypercharge y lo carga más rápido."
	),
}

const IT: Dictionary[String, String] = {
	"help.keyboardHint":
	(
		"Muoviti: WASD o frecce\nSpara: Spazio\nSuper: E o tasto destro del mouse\n"
		+ "Vista: V o 1-8, luce: L e K, colori: C"
	),
	"help.touchHint": "Muoviti: stick sinistro, spara: stick destro\nSuper: il pulsante sopra",
	"help.moreInInfo": "Altro in Info",
	"help.controls.title": "Comandi",
	"help.controls.text":
	(
		"Tastiera: muoviti con WASD o le frecce e spara con la barra spaziatrice (tienila "
		+ "premuta per continuare a sparare). Touch: muoviti con lo stick sinistro; "
		+ "trascina lo stick destro e rilascia per sparare in quella direzione, oppure "
		+ "toccalo per sparare al bersaglio più vicino. La barra spaziatrice e un tocco "
		+ "sparano al bersaglio più vicino a portata ({range} metri) o dritto davanti a "
		+ "te. V cambia la visuale della camera, da 1 a 8 ne scelgono una ({views}). "
		+ "L cambia l'illuminazione ({lights}), K aumenta la saturazione. "
		+ "C cambia i colori ({colours}) in {canyon} e in {sky} ({small}); gli altri mondi "
		+ "mantengono il loro unico aspetto. "
		+ "Indietro torna alla home."
	),
	"help.match.title": "Partita",
	"help.match.text":
	(
		"Combatti contro {bots} bot; in Impostazioni, nella schermata home, scegli il loro "
		+ "livello e quanti sono (da 1 a {max}). Vince l'ultimo combattente rimasto. "
		+ "Quando i {seconds} secondi sono finiti e resta più di un combattente, la "
		+ "partita continua per altri {overtime} secondi (supplementari) e le rocce e i "
		+ "cespugli si rompono, così nessuno può nascondersi. Se alla fine dei "
		+ "supplementari è ancora in gioco più di un combattente, è un pareggio. Smetti di "
		+ "sparare e non farti colpire per {heal} secondi e la tua salute torna."
	),
	"help.training.title": "Allenamento",
	"help.training.text":
	"Fai pratica su {dummies} manichini. Un manichino rotto torna dopo {respawn} secondi.",
	"help.worlds.title": "Mondi e monete mondo",
	"help.worlds.text":
	(
		"Tocca il pulsante del mondo nella schermata home per scegliere un mondo e una "
		+ "dimensione prima di Gioca, Allenamento o una stanza con amici. {free} dei {count} "
		+ "mondi sono gratis in Piccolo ({names}); gli altri mondi e ogni dimensione Media e "
		+ "Grande si sbloccano con le monete mondo. Media ha circa {medium} volte il terreno "
		+ "di Piccolo e Grande circa {large} volte, con più ripari. Ricevi {reward} monete "
		+ "mondo ogni volta che i tuoi trofei raggiungono per la prima volta i successivi "
		+ "{step}, e speciali codici hack di monete mondo ne danno di più (ognuno si può "
		+ "usare di nuovo dopo {days} giorni). Un mondo bloccato costa {smallPrice} monete mondo "
		+ "fino a Piccolo, {mediumPrice} fino a Media e {largePrice} fino a Grande; la "
		+ "dimensione successiva di un mondo che hai costa {next}. In una stanza tutti "
		+ "giocano nel mondo dell'ospitante, anche se per loro è bloccato."
	),
	"help.types.title": "Tipi di combattente",
	"help.types.intro": "Ogni combattente ha un tipo che dice come attacca.",
	"help.types.line": "{name}: {about}. Raggio {range} metri, Super: {super}.",
	"help.superName.blast": "Raffica",
	"help.superName.shockwave": "Onda d'urto",
	"help.superName.beam": "Raggio",
	"help.superName.dash": "Scatto",
	"help.superName.bomb": "Bomba",
	"help.super.title": "Super e Hypercharge",
	"help.super.text":
	(
		"Ogni colpo che raggiunge un nemico carica la tua Super; {hits} colpi la "
		+ "riempiono. Premi E o il tasto destro del mouse (su uno schermo touch, il "
		+ "pulsante Super sopra lo stick destro) per lanciare la tua Super. Ogni tipo ha "
		+ "la sua: la raffica del Ventaglio con {shots} grossi colpi, l'anello d'urto del "
		+ "Tank con {ring} colpi, il raggio del Cecchino che attraversa tutti, la bomba "
		+ "del Lanciatore che esplode dove cade e lo scatto del Velocista che fa male a "
		+ "ciò che tocca. I colpi volano più lontano, attraversano i muri e fanno più "
		+ "danno. Dopo {supers} Super la successiva è un Hypercharge: per {seconds} "
		+ "secondi brilli, ti muovi del {boost}% più veloce, fai il {boost}% di danno in "
		+ "più e la raffica ha {hyperShots} colpi (l'anello {hyperRing}, lo scatto dura "
		+ "{dash} secondi). Anche i bot caricano e usano le Super, e funziona "
		+ "nell'Allenamento."
	),
	"help.trophies.title": "Trofei e Prestige",
	"help.trophies.text":
	(
		"Una vittoria dà al tuo combattente +{trophies} trofei. Ogni {level} trofei "
		+ "raggiunge un nuovo Prestige."
	),
	"help.credits.title": "Crediti e potenza",
	"help.credits.text":
	(
		"Una partita dà crediti: {win} per una vittoria, {defeat} per una sconfitta o "
		+ "quando il tempo è finito. Apri un combattente nella schermata Combattenti per "
		+ "sbloccarlo ({rare} crediti per un Raro, {legendary} per un Leggendario) o per "
		+ "alzare il suo livello di potenza ({upgrade} crediti per il livello che hai). "
		+ "Ogni livello aggiunge il {bonus}% di salute e di danno."
	),
	"help.shop.title": "Negozio",
	"help.shop.text":
	(
		"Apri il Negozio nella schermata home per comprare skin con i crediti: {epic} per "
		+ "una Epica, {mythic} per una Mitica e {legendary} per una skin Leggendaria. "
		+ "Ogni giorno una skin è la Skin del giorno, con lo sconto del {discount}%, e "
		+ "viene mostrata per prima. La skin di un combattente bloccato si può comprare "
		+ "dopo aver sbloccato il combattente. Nella schermata Combattenti puoi provare "
		+ "una skin prima di comprarla."
	),
	"help.friends.title": "Gioca con gli amici",
	"help.friends.text":
	(
		"Apri «Gioca con gli amici» nella schermata home e crea una stanza: ricevi un "
		+ "codice di {length} lettere e un codice QR. Fino a {friends} amici sullo stesso "
		+ "Wi-Fi entrano scrivendo il codice o scansionando il codice QR. Scegli prima i "
		+ "bot in Impostazioni; la partita la avvii tu. I tuoi amici sono nella tua "
		+ "squadra contro i bot e i colpi non fanno male ai compagni. Se un amico se ne "
		+ "va, un bot prende il suo combattente e la partita continua; se te ne vai tu, la "
		+ "partita finisce in pareggio per gli altri. Ognuno tiene i propri trofei e "
		+ "crediti sul proprio dispositivo."
	),
	"help.accounts.title": "Account e lingue",
	"help.accounts.text":
	(
		"Fino a {accounts} giocatori possono condividere un dispositivo. Tocca il tuo nome in "
		+ "alto nella schermata home per passare a un altro account o aggiungerne uno; ogni "
		+ "account ha i suoi trofei, crediti, combattenti, codici hack e la sua lingua. In "
		+ "Impostazioni scegli la lingua (inglese, tedesco, svizzero tedesco, spagnolo o "
		+ "italiano) e puoi azzerare i crediti e i trofei dell'account; nome, lingua e codici "
		+ "hack restano. Impostazioni ha anche l'interruttore Musica e la scelta del brano per "
		+ "le partite, e Informazioni, con i crediti della musica."
	),
	"help.creator.title": "Crea un combattente",
	"help.creator.text":
	(
		"Apri Combattenti e tocca Crea un combattente: scegli un nome, un tipo, due colori, "
		+ "una testa, un corpo, mani e gambe. Il tuo primo combattente è gratis e subito pronto "
		+ "a giocare; Cambia nella sua schermata costa {cost} C. In Skin puoi fargli fino a "
		+ "{skins} skin tue, gratis. Per crearne più di uno serve il codice "
		+ "hack CREATOR: ogni combattente in più costa allora {cost} C, fino a {max} in tutto, "
		+ "e gli extra restano di nuovo in attesa quando il codice finisce."
	),
	"help.hack.title": "Codici hack",
	"help.hack.text":
	(
		"Apri Hack nella schermata home. Scrivi un codice o scansiona il suo codice QR "
		+ "nella versione per browser. Il codice HYPERCHARGE rende ogni Super un "
		+ "Hypercharge e lo carica più velocemente."
	),
}
