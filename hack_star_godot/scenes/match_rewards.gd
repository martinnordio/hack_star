class_name MatchRewards
extends RefCounted
## What a device gives its own player when a match is over (spec 14, D16): the trophies of the
## result, the credits (both saved through `GameState`) and `GameState.last_result` for the result
## screen. The host's match, a friend's match and a match alone all use it, each with its own
## fighter and settings; nothing here is ever sent over the network.


## Gives the rewards and returns what `GameState.last_result` now holds: `outcome`, `place`,
## `fighter`, `skin`, `reward`, `credits`, `world_coins` (the amount earned, absent when none),
## `team_size` (the people in the match) and `room` (true in a room).
static func give(
	result: Match.Result,
	place: int,
	fighter_id: String,
	skin_id: String,
	settings: MatchSettings,
	team_size: int = 1,
	in_room: bool = false
) -> Dictionary:
	var reward: Dictionary = GameState.award_trophies(fighter_id, result)
	var credits: int = Economy.credits_for(result, settings)
	GameState.earn_credits(credits)
	GameState.last_result = {
		"outcome": result,
		"place": place,
		"fighter": fighter_id,
		"skin": skin_id,
		"reward": reward,
		"credits": credits,
		"team_size": team_size,
		"room": in_room,
	}
	if reward.has("world_coins"):
		GameState.last_result["world_coins"] = reward["world_coins"]
	return GameState.last_result
