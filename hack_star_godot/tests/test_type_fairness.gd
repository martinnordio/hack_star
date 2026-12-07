extends GutTest
## S5 (spec 13, D14): in bot-only matches of one fighter of each type at the same power level, no
## type wins clearly more often than the others. The numbers to tune are in `FighterTypes`; the
## limits, the seed and the number of matches stay as they are.

const MATCHES: int = 100
const SEED: int = 7
const MIN_DECIDED_SHARE: float = 0.75
const MIN_WIN_SHARE: float = 0.10
const MAX_WIN_SHARE: float = 0.30


func before_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func after_each() -> void:
	ArenaLayout.use(Worlds.CANYON)


func test_every_type_wins_between_10_and_30_percent_of_the_decided_matches() -> void:
	var started: int = Time.get_ticks_msec()
	var played: Dictionary = BotMatchSim.tournament(MATCHES, SEED)
	var seconds: float = float(Time.get_ticks_msec() - started) / 1000.0
	var decided: int = played["decided"]
	var shares: Dictionary = {}
	for type_id: String in FighterTypes.IDS:
		shares[type_id] = float(played["wins"][type_id]) / float(maxi(decided, 1))
	var report: String = (
		"wins %s of %d decided matches, shares %s, %d draws, matches last %.1f s on average, took %.1f s"
		% [played["wins"], decided, shares, played["draws"], played["average_seconds"], seconds]
	)
	gut.p(report)
	assert_gte(
		float(decided) / float(MATCHES),
		MIN_DECIDED_SHARE,
		"at least 75%% of the matches have a winner: %s" % report
	)
	for type_id: String in FighterTypes.IDS:
		assert_between(
			shares[type_id], MIN_WIN_SHARE, MAX_WIN_SHARE, "%s wins 10-30%%: %s" % [type_id, report]
		)


func test_the_layout_is_the_full_canyon_afterwards() -> void:
	BotMatchSim.tournament(2, SEED)
	assert_eq(ArenaLayout.walls().size(), ArenaLayout.WALLS.size())
	assert_eq(ArenaLayout.bushes().size(), ArenaLayout.BUSHES.size())
