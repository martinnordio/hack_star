class_name Vocabulary
extends RefCounted
## The words of the info page: each word the kids use, with a one-sentence meaning a parent
## understands (spec S9). The texts are in the area `vocab` of `Strings` (spec 15 Step 22, S19);
## the numbers in them come from the rules.

## The ids of the words, in the order of the page; the keys are `vocab.<id>.word` and
## `vocab.<id>.meaning`.
const IDS: Array[String] = [
	"fighter",
	"trophies",
	"prestige",
	"powerLevel",
	"rarity",
	"skin",
	"legendarySkin",
	"shop",
	"skinOfTheDay",
	"credits",
	"world",
	"worldCoins",
	"super",
	"gadget",
	"starPower",
	"hypercharge",
	"showdown",
	"gemGrab",
	"brawlBall",
	"bush",
	"main",
	"push",
	"camping",
	"tank",
	"sharpshooter",
	"thrower",
	"starrDrop",
	"brawlPass",
	"gg",
	"overtime",
	"hackCode",
	"room",
	"account",
	"reset",
	"createFighter",
	"creator",
	"music",
	"about",
]


## Every word with its meaning in the current language, each `{"word", "meaning"}`.
static func list() -> Array[Dictionary]:
	var words: Array[Dictionary] = []
	for id: String in IDS:
		(
			words
			. append(
				{
					"word": Strings.t("vocab.%s.word" % id),
					"meaning": Strings.t("vocab.%s.meaning" % id, _numbers()),
				}
			)
		)
	return words


# The numbers of the rules that the meanings name.
static func _numbers() -> Dictionary:
	return {
		"level": Prestige.TROPHIES_PER_LEVEL,
		"max": Hacks.NORMAL_MAX_POWER,
		"hackMax": Hacks.HACKED_MAX_POWER,
		"players": RoomProtocol.MAX_MEMBERS,
		"accounts": Accounts.MAX_ACCOUNTS,
		"cost": CreatedFighters.CHANGE_COST,
		"fighters": CreatedFighters.MAX_CREATED,
		"skins": CreatedSkins.MAX_SKINS,
		"worlds": Worlds.ids().size(),
		"reward": WorldCoins.STEP_REWARD,
		"step": WorldCoins.STEP_TROPHIES,
	}
