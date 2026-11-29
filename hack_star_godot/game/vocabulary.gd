class_name Vocabulary
extends RefCounted
## The words of the info page: each word the kids use, with a one-sentence meaning a parent
## understands (spec S9). English only until spec 15 adds translations.

const LIST: Array[Dictionary] = [
	{"word": "Brawler / fighter", "meaning": "A character you play with."},
	{
		"word": "Trophies",
		"meaning": "Points a fighter wins in matches; they show how good you are with it.",
	},
	{
		"word": "Prestige",
		"meaning":
		"A level a fighter reaches at every 1000 trophies, shown as a badge with a number.",
	},
	{
		"word": "Power level",
		"meaning":
		(
			"How strong a fighter is (1 to 11; up to 22 in Hack star with a hack code). "
			+ "Each level adds health and damage; you buy the next level with credits."
		),
	},
	{
		"word": "Rarity",
		"meaning": "How rare a fighter or skin is: Rare, Super Rare, Epic, Mythic, Legendary.",
	},
	{
		"word": "Skin",
		"meaning":
		(
			"A different look (costume) for a fighter; it does not make it stronger. "
			+ "The Default skin is free, the other skins are bought in the Shop."
		),
	},
	{
		"word": "Legendary skin",
		"meaning": "The rarest and most special-looking skins.",
	},
	{
		"word": "Shop",
		"meaning": "The place on the home screen where you buy skins with credits.",
	},
	{
		"word": "Skin of the day",
		"meaning": "One skin in the Shop that is cheaper for one day; it changes every day.",
	},
	{
		"word": "Credits",
		"meaning":
		"Money you earn in matches to unlock fighters, raise their power level and buy skins.",
	},
	{
		"word": "Super",
		"meaning":
		(
			"A special attack that charges up by hitting enemies. In Hack star every type has "
			+ "its own: a blast of big shots, a shockwave ring, a beam, a bomb or a dash."
		),
	},
	{
		"word": "Gadget",
		"meaning": "A small extra ability you can use a few times per match.",
	},
	{
		"word": "Star Power",
		"meaning": "A passive bonus a fighter gets at a high power level.",
	},
	{
		"word": "Hypercharge",
		"meaning":
		(
			"A boosted Super that makes the fighter extra strong for a short time. "
			+ "In Hack star the code HYPERCHARGE makes every Super a Hypercharge."
		),
	},
	{
		"word": "Showdown",
		"meaning": "Mode where the last fighter standing wins.",
	},
	{
		"word": "Gem Grab",
		"meaning": "Team mode: collect and hold 10 gems to win.",
	},
	{
		"word": "Brawl Ball",
		"meaning": "Team mode: score two goals, like football.",
	},
	{"word": "Bush", "meaning": "Tall grass where fighters hide."},
	{
		"word": "Main",
		"meaning": "The fighter a kid plays the most.",
	},
	{
		"word": "Push / pushing",
		"meaning": "Playing a lot to win trophies with one fighter.",
	},
	{
		"word": "Camping",
		"meaning": "Hiding (often in a bush) and waiting for others.",
	},
	{
		"word": "Tank",
		"meaning": "A fighter type with a lot of health that fights at a short range.",
	},
	{
		"word": "Sharpshooter",
		"meaning": "A fighter type that shoots from far away but has less health.",
	},
	{
		"word": "Thrower",
		"meaning": "A fighter type whose shots fly over walls and explode where they land.",
	},
	{
		"word": "Starr Drop",
		"meaning": "A surprise reward box.",
	},
	{
		"word": "Brawl Pass",
		"meaning": "Season pass with rewards for playing.",
	},
	{
		"word": "GG",
		"meaning": '"Good game", said at the end of a match.',
	},
	{
		"word": "Overtime",
		"meaning":
		(
			"One more minute when the time is up and more than one fighter is left; "
			+ "the walls and bushes break apart."
		),
	},
	{
		"word": "Hack code",
		"meaning": "Hack star only: a secret code (typed or QR) that gives extras.",
	},
	{
		"word": "Room",
		"meaning":
		(
			"A place on the game's server where up to 3 players on the same Wi-Fi play one "
			+ "match together; one player makes it and the others join with its code."
		),
	},
]
