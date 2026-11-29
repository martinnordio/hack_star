class_name Teams
extends RefCounted
## Who is whose enemy in a match with friends (spec 14, D10). The people (the host and its
## friends, fighter indices 0 to `humans - 1`) are one team; every bot is its own team, so the
## bots still fight each other when the Settings say so. A bot that takes a friend's place keeps
## its index and so stays on the people's team. Pure rules.


## The team of a fighter: 0 for the people, the fighter's own index for a bot.
static func team_of(index: int, humans: int) -> int:
	return 0 if index < maxi(humans, 1) else index


static func same_team(a: int, b: int, humans: int) -> bool:
	return team_of(a, humans) == team_of(b, humans)


## The live fighter indices `index` may attack: nobody of its own team and never itself; one bot
## attacks another bot only when `bots_fight_each_other`. `alive[i]` is true for a fighter still in.
static func opponents(
	index: int, humans: int, alive: Array[bool], bots_fight_each_other: bool
) -> Array[int]:
	var found: Array[int] = []
	for other: int in alive.size():
		if other == index or not alive[other] or same_team(index, other, humans):
			continue
		if (
			not bots_fight_each_other
			and team_of(index, humans) != 0
			and team_of(other, humans) != 0
		):
			continue
		found.append(other)
	return found


## How many bots are still in.
static func enemies_left(alive: Array[bool], humans: int) -> int:
	var left: int = 0
	for index: int in range(maxi(humans, 1), alive.size()):
		if alive[index]:
			left += 1
	return left
