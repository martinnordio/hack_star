extends Node
## What the player has and has chosen while the game is open: trophies, power levels, unlocked
## fighters, credits, the chosen fighter and skin, and whether the entrance has played.
## It starts from `SampleProgress` and lays the saved progress over it (`load_saved`). These fields
## are the working copy of the *current account* (spec 15 D7): `accounts` is the book of every
## account of the device, the current one is refreshed from the fields at each `save()`; the book
## is saved as save format 4 (`AccountsData`) in one store (`SaveStore`), which the browser's tabs
## share; a newer save of another tab is merged per account on write and read when the game comes
## to the front (spec 16 D7, spec 15 D9).

## Emitted when the hacks or the chosen fighter changed on their own (a hack turned off), and
## when credits, unlocked fighters or power levels changed (`unlock`, `upgrade`, `earn_credits`).
signal progress_changed

## Emitted when a save could not be written (the browser blocks saving, spec 17 S15, D12);
## `SaveGuard` shows the notice.
signal save_failed

## The `reason` of a refused `unlock` / `upgrade` besides `Economy.REASON_CREDITS` and
## `Economy.REASON_MAX_POWER`.
const REASON_UNKNOWN: String = "unknown"
const REASON_UNLOCKED: String = "unlocked"
const REASON_LOCKED: String = "locked"
const REASON_OWNED: String = "owned"

## How often the game checks whether a hack has turned off.
const EXPIRY_CHECK_SECONDS: float = 30.0
## The old save file of the running game (`legacy_save_path`).
const LEGACY_SAVE_PATH: String = "user://hack_star_save.json"

var trophies: Dictionary[String, int] = {}
var power_levels: Dictionary[String, int] = {}
var unlocked: Array[String] = []
## The keys (`Fighters.skin_key`) of the bought non-default skins; what a hack unlocks is never in
## it (`owns_skin` adds that).
var owned_skins: Array[String] = []
var credits: int = 0
var selected_fighter: String = ""
var selected_skins: Dictionary[String, String] = {}
## The account's created fighters (`CreatedFighters` entries, in creation order); `Fighters`
## answers for them (`use_created`). They are usable by `CreatedFighters.is_usable`, never by
## `unlocked` or credits.
var created: Array[Dictionary] = []
## The fighter the fighter screen shows (set by the list before it opens the screen).
var viewed_fighter: String = ""
## The skin of a created fighter the creator screen works on (spec 17 D8): "" = the fighter itself,
## `CreatedSkins.NEW` = a skin not made yet, "s1" … = that skin. Not saved.
var viewed_skin: String = ""
var entrance_played: bool = false
## The arena's FPS label is shown (the info screen's play-test switch, spec 09 D8); kept while
## the game is open, not saved.
var show_fps: bool = false
## The world fields of the current account (spec 18, D9): world coins, paid trophy steps, bought
## worlds and sizes, used world-coin codes and the choice. Its `saver` saves and emits
## `progress_changed`.
var worlds: WorldAccount = WorldAccount.new(_save_worlds)
## The world of the next match and Training (`Worlds`, spec 09 W2); the account's choice, saved
## with its progress (`worlds.world`).
var world: String:
	get:
		return worlds.world
	set(value):
		worlds.world = value
## The size of that world (`WorldSizes`); the account's choice, saved with its progress.
var world_size: String:
	get:
		return worlds.world_size
	set(value):
		worlds.world_size = value
## The camera view of the next match and Training (`CameraViews`, spec 09 V6); kept while the
## game is open, not saved.
var camera_view: String = CameraViews.CLASSIC
## The lighting preset and the saturation boost of the next match and Training (`LightPresets`,
## spec 09 L6); kept while the game is open, not saved.
var light_preset: String = LightPresets.DEFAULT
var saturation_boost: bool = false
## The colour variation of the next match and Training (`ColourVariations`, spec 09 H1, H6);
## kept while the game is open, not saved.
var colour_variation: String = ColourVariations.DEFAULT
## The ids of the hacks that are on (see `Hacks`); kept in the save file.
var active_hacks: Array[String] = []
## When each active hack turns off: Unix time in seconds, `Hacks.FOREVER` for never.
var hack_until: Dictionary[String, int] = {}
## The Unix time in seconds (a test sets a fake clock).
var clock: Callable = Time.get_unix_time_from_system
## The local time zone's distance from UTC in minutes (+120 for UTC+2); the skin of the day
## changes at local midnight. A test sets it, as it sets `clock`.
var utc_offset_minutes: int = Time.get_time_zone_from_system()["bias"]
## Where the accounts are saved (save format 4); a test points it to a file under `user://test/`.
var save_path: String = "user://hack_star_accounts.json"
## The old single-progress save (format 1 to 3), read once when the accounts store is empty and
## never changed (S5). Empty means none: only the running game's first read sets it (`_ready`), so
## a developer's own old save never changes what a test sees.
var legacy_save_path: String = ""
## Whether the last `save()` could not be written (spec 17 D12).
var save_blocked: bool = false
## A test sets a store here to use it instead of the platform's (a failing one, for example);
## `reset()` clears it.
var store_override: SaveStore = null
## What belongs to the device, not to an account (`DeviceSettings`: the music choice and
## developer mode); saved in the accounts file, so it survives a switch or a reset of an account.
## Change it with `DeviceSettings.with_music` / `with_developer` and call `save()`.
var device: Dictionary = DeviceSettings.defaults()
## Every account of the device, `Accounts.entry` each; the current one is up to date after `save()`.
var accounts: Array[Dictionary] = []
## The id of the current account; empty after `reset()` until a save is loaded (the file's
## current account is then used) or an account is chosen.
var current_account: String = ""
## The current account's language (`Languages`); `Strings` speaks it.
var language: String = Languages.ENGLISH
## Accounts whose progress the next `save()` writes as this tab has it, without merging the
## stored one (a reset lowers things a union would bring back, D9).
var replace_on_save: Array[String] = []
## The fighter pictures of the list, rendered once per game start (see `FighterPictures`).
var pictures: Dictionary[String, Texture2D] = {}
## The code of a QR link the web game was opened with (`?hack=`, D9 of spec 05); the hack
## screen redeems it once and empties it.
var start_code: String = ""
## The numbers the next match reads at its start; the bot level and the number of bots are saved
## with the progress (`MatchSettings.chosen`), the rest is session only.
var match_settings: MatchSettings = MatchSettings.new()
## The end of the last match, `{outcome (Match.Result), place, fighter, skin, reward (the trophy
## change, see `Trophies.reward`), credits (the amount earned), world_coins (the world coins
## earned by crossing a 500-trophy step; absent when none)}`, or empty; session only, not saved.
var last_result: Dictionary = {}
# The revision of the save file this game last read or wrote.
var _revision: int = 0
# The credits this game last read or wrote: what `Progress.merge` measures its change from.
var _credits_base: int = 0
# The world coins this game last read or wrote: what `WorldSave.merge` measures its change from.
var _world_coins_base: int = 0
# The skin of the day picked for `_daily_pick_day` (`skin_of_the_day`); in memory only.
var _daily_pick: Dictionary = {}
var _daily_pick_day: int = 0
# Keeps the page's `visibilitychange` callback alive (web only).
var _visibility_callback: JavaScriptObject = null


func _ready() -> void:
	reset()
	# Only the game's first read may take the old save, so a later `load_saved` (and a test's)
	# never reads a developer's own old save.
	legacy_save_path = LEGACY_SAVE_PATH
	load_saved()
	legacy_save_path = ""
	var expiry_timer: Timer = Timer.new()
	expiry_timer.name = "ExpiryTimer"
	expiry_timer.wait_time = EXPIRY_CHECK_SECONDS
	expiry_timer.timeout.connect(expire_hacks)
	add_child(expiry_timer)
	expiry_timer.start()
	if OS.has_feature("web"):
		start_code = _take_start_code()
		_watch_page_visibility()


## Back to the sample progress of a fresh game start: one account, "Player 1", in English.
func reset() -> void:
	_clear_progress()
	viewed_fighter = selected_fighter
	viewed_skin = ""
	entrance_played = false
	show_fps = false
	world = Worlds.CANYON
	world_size = WorldSizes.SMALL
	camera_view = CameraViews.CLASSIC
	light_preset = LightPresets.DEFAULT
	saturation_boost = false
	colour_variation = ColourVariations.DEFAULT
	ArenaLayout.use(world, world_size)
	language = Languages.ENGLISH
	Strings.use(language)
	pictures = {}
	match_settings = MatchSettings.new()
	last_result = {}
	# In memory only, so a developer's own save file never changes what a test sees.
	active_hacks = []
	hack_until = {}
	accounts = [Accounts.entry(Accounts.FIRST_ID, Accounts.FIRST_NAME, language, Progress.sample())]
	current_account = ""
	replace_on_save = []
	save_blocked = false
	store_override = null
	device = DeviceSettings.defaults()
	_credits_base = credits
	_world_coins_base = worlds.coins
	clock = Time.get_unix_time_from_system
	utc_offset_minutes = Time.get_time_zone_from_system()["bias"]
	_daily_pick = {}
	_daily_pick_day = 0


func is_unlocked(fighter_id: String) -> bool:
	if CreatedFighters.is_created_id(fighter_id):
		return CreatedFighters.is_usable(fighter_id, created, active_hacks)
	return Hacks.is_fighter_unlocked(fighter_id, unlocked, active_hacks)


## Whether a skin is owned: the Default skin, a bought one, or any with the unlock-everything hack.
func owns_skin(fighter_id: String, skin_id: String) -> bool:
	return Hacks.is_skin_unlocked(fighter_id, skin_id, owned_skins, active_hacks)


## The skin of the day as `{fighter_id, skin_id}` (`Shop.skin_of_the_day` for the local day), or
## `{}` when every skin is owned. The day's pick is remembered in memory, so it stays the same
## all day, also after it is bought (spec 10 D7).
func skin_of_the_day() -> Dictionary:
	var day: int = Shop.day_number(_now(), utc_offset_minutes)
	if _daily_pick_day != day or _daily_pick.is_empty():
		_daily_pick = Shop.skin_of_the_day(owned_skins, active_hacks, day)
		_daily_pick_day = day
	return _daily_pick


## What a skin costs now: the daily price for the skin of the day, else `Shop.price`.
func skin_price(fighter_id: String, skin_id: String) -> int:
	var rarity: String = Fighters.get_skin(fighter_id, skin_id).get("rarity", "")
	var pick: Dictionary = skin_of_the_day()
	if not pick.is_empty() and pick["fighter_id"] == fighter_id and pick["skin_id"] == skin_id:
		return Shop.daily_price(rarity)
	return Shop.price(rarity)


## Buys a skin for `skin_price` (`Shop.try_buy`): takes the credits (none with the
## unlimited-credits hack), makes the skin owned, saves at once and emits `progress_changed`.
## Returns `{ok, reason, missing, cost}`; nothing changes when `ok` is false. Refused with
## `REASON_UNKNOWN`, `REASON_OWNED`, `REASON_LOCKED` (the fighter is locked) or
## `Economy.REASON_CREDITS`.
func buy_skin(fighter_id: String, skin_id: String) -> Dictionary:
	if not Fighters.has_skin(fighter_id, skin_id):
		return _refused(REASON_UNKNOWN)
	if owns_skin(fighter_id, skin_id):
		return _refused(REASON_OWNED)
	if not is_unlocked(fighter_id):
		return _refused(REASON_LOCKED)
	var result: Dictionary = Shop.try_buy(credits, skin_price(fighter_id, skin_id), active_hacks)
	if result["ok"]:
		credits = maxi(Hacks.spend(credits, result["cost"], active_hacks), 0)
		owned_skins.append(Fighters.skin_key(fighter_id, skin_id))
		save()
		progress_changed.emit()
	return result


## Chooses a fighter and one of its skins; false (nothing changes) for a locked fighter, a skin
## that fighter does not have or a skin that is not owned.
func select(fighter_id: String, skin_id: String) -> bool:
	if (
		not is_unlocked(fighter_id)
		or not Fighters.has_skin(fighter_id, skin_id)
		or not owns_skin(fighter_id, skin_id)
	):
		return false
	selected_fighter = fighter_id
	selected_skins[fighter_id] = skin_id
	save()
	return true


func has_hack(hack_id: String) -> bool:
	return hack_id in active_hacks


## Turns a hack on and saves; false (nothing changes) for an unknown id or a for-ever hack that
## is already on. A timed hack that is already on starts a new 3 days.
func activate_hack(hack_id: String) -> bool:
	if not Hacks.is_known(hack_id) or (has_hack(hack_id) and not Hacks.is_timed(hack_id)):
		return false
	if not has_hack(hack_id):
		active_hacks.append(hack_id)
	hack_until[hack_id] = Hacks.until_for(hack_id, _now())
	save()
	return true


## Turns off every hack whose time has passed, keeps the chosen fighter usable, saves and emits
## `progress_changed`. Returns true when a hack turned off.
func expire_hacks() -> bool:
	var current: int = _now()
	var expired: Array[String] = []
	for hack_id: String in active_hacks:
		if Hacks.is_expired(hack_until.get(hack_id, Hacks.FOREVER), current):
			expired.append(hack_id)
	if expired.is_empty():
		return false
	for hack_id: String in expired:
		active_hacks.erase(hack_id)
		hack_until.erase(hack_id)
	_keep_usable_selection()
	_keep_usable_skins()
	save()
	progress_changed.emit()
	return true


## Uses a code: a world-coin code (`WorldCoinCodes`, checked here, never by the server) adds its
## world coins once per 30 days and returns `{status: STATUS_WORLD_COINS, coins}` or
## `{status: STATUS_WAIT, until}` (nothing changes); any other text is checked with the server
## and, when it is right, its hack turns on. This lives here, not in a screen, so a code accepted
## while the screen is closed (Back) still counts.
func redeem_code(text: String) -> Dictionary:
	var used: Dictionary = worlds.redeem(text, _now())
	if used["status"] != WorldCoinCodes.STATUS_UNKNOWN:
		return used
	var result: Dictionary = await HackServer.redeem(text)
	if result["status"] == HackServer.STATUS_OK:
		activate_hack(result["id"])
	return result


## Turns all hacks off and saves; the normal rules are back.
func reset_hacks() -> void:
	active_hacks = []
	hack_until = {}
	_keep_usable_selection()
	_keep_usable_skins()
	save()
	progress_changed.emit()


# A fighter never wears a skin that is not owned (spec 10 D13): when OPENSESAME ends, a skin
# that was only worn under it is Default again; a bought skin stays.
func _keep_usable_skins() -> void:
	for fighter_id: String in selected_skins:
		if not owns_skin(fighter_id, selected_skins[fighter_id]):
			selected_skins[fighter_id] = Fighters.DEFAULT_SKIN


# A fighter that is locked again is never the chosen one: the sample fighter when it is
# unlocked, else the first unlocked fighter; the viewed fighter follows.
func _keep_usable_selection() -> void:
	if is_unlocked(selected_fighter):
		return
	var replacement: String = ""
	if is_unlocked(SampleProgress.SELECTED_FIGHTER):
		replacement = SampleProgress.SELECTED_FIGHTER
	else:
		for fighter_id: String in Fighters.ids():
			if is_unlocked(fighter_id):
				replacement = fighter_id
				break
	if replacement.is_empty():
		return
	if viewed_fighter == selected_fighter:
		viewed_fighter = replacement
	selected_fighter = replacement


## Lays the saved accounts over the sample progress and applies the current account (the one in
## `current_account` when it is in the book, else the file's): its hacks and its trophies, power
## levels, skins, unlocked fighters, credits, chosen fighter, match settings and language. When the
## accounts store is empty the old store (`legacy_save_path`) becomes the account "Player 1" (S5);
## it is left as it is. A missing, broken or newer file leaves the sample progress.
func load_saved() -> void:
	var book: Dictionary = AccountsData.from_json(_store().read(), _now())
	if book["accounts"].is_empty() and not legacy_save_path.is_empty():
		var locales: Array[String] = [OS.get_locale()]
		book = AccountsData.from_legacy(
			_legacy_store().read(), _now(), Languages.from_locales(locales)
		)
	if book["accounts"].is_empty():
		return
	accounts = book["accounts"]
	_revision = book["revision"]
	device = book["device"]
	if Accounts.index_of(accounts, current_account) < 0:
		current_account = book["current"]
	_apply_account(Accounts.find(accounts, current_account))
	_keep_usable_skins()
	expire_hacks()


## Reads the store again when another tab saved since this game last read or wrote it (spec 16,
## D7): the accounts and names of the other tabs are adopted, the stored hacks and progress of the
## current account replace this game's (the progress is laid over it), expired hacks turn off and
## `progress_changed` is emitted. The current account never changes. Returns true when something
## was read.
func sync_from_store() -> bool:
	var stored: Dictionary = AccountsData.from_json(_store().read(), _now())
	if stored["revision"] <= _revision or stored["accounts"].is_empty():
		return false
	var current: String = _current_id()
	var entry: Dictionary = Accounts.find(stored["accounts"], current)
	if entry.is_empty():
		return false
	accounts = stored["accounts"]
	device = DeviceSettings.merge(device, stored["device"])
	_revision = stored["revision"]
	language = entry["language"]
	Strings.use(language)
	var kept_world: String = world
	var kept_size: String = world_size
	_lay_over(entry)
	if worlds.is_unlocked(kept_world, kept_size):
		world = kept_world
		world_size = kept_size
	_credits_base = credits
	_world_coins_base = worlds.coins
	_keep_usable_selection()
	_keep_usable_skins()
	if not expire_hacks():
		progress_changed.emit()
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		sync_from_store()


# Calls `sync_from_store` when the page becomes visible again (another tab was in front).
func _watch_page_visibility() -> void:
	_visibility_callback = JavaScriptBridge.create_callback(_on_page_visibility)
	var page: JavaScriptObject = JavaScriptBridge.get_interface("document")
	if page != null:
		page.addEventListener("visibilitychange", _visibility_callback)


func _on_page_visibility(_args: Array) -> void:
	if _page_is_visible():
		sync_from_store()


func _page_is_visible() -> bool:
	return JavaScriptBridge.eval("document.visibilityState") == "visible"


func _store() -> SaveStore:
	if store_override != null:
		return store_override
	return SaveStore.for_this_platform(save_path, SaveStore.ACCOUNTS_KEY)


func _legacy_store() -> SaveStore:
	return SaveStore.for_this_platform(legacy_save_path)


# The id of the current account; the first account's while none is chosen (after `reset`).
func _current_id() -> String:
	if not current_account.is_empty():
		return current_account
	return accounts[0]["id"] if not accounts.is_empty() else Accounts.FIRST_ID


# The sample progress in the working fields (what `reset` and `_apply_account` start from).
func _clear_progress() -> void:
	trophies = SampleProgress.TROPHIES.duplicate()
	power_levels = SampleProgress.POWER_LEVELS.duplicate()
	unlocked = Fighters.start_unlocked()
	owned_skins = []
	credits = SampleProgress.CREDITS
	selected_fighter = SampleProgress.SELECTED_FIGHTER
	selected_skins = {}
	created = []
	Fighters.use_created(created)
	for fighter_id: String in Fighters.all_ids():
		selected_skins[fighter_id] = Fighters.DEFAULT_SKIN
	match_settings.apply_chosen(MatchSettings.new().chosen())
	worlds.load_fields(Progress.sample())


# The working fields become this account: the sample progress, then the account's own over it.
func _apply_account(entry: Dictionary) -> void:
	_clear_progress()
	viewed_fighter = selected_fighter
	current_account = entry["id"]
	language = entry["language"]
	Strings.use(language)
	_lay_over(entry)
	_credits_base = credits
	_world_coins_base = worlds.coins


# The working fields go into the current account's entry in the book.
func _fold() -> void:
	var progress: Dictionary = {
		"trophies": trophies,
		"power_levels": power_levels,
		"unlocked": unlocked,
		"owned_skins": owned_skins,
		"credits": credits,
		"selected_fighter": selected_fighter,
		"selected_skins": selected_skins,
		"settings": match_settings.chosen(),
		"created": created,
	}
	progress.merge(worlds.fields())
	var id: String = _current_id()
	var index: int = Accounts.index_of(accounts, id)
	var account_name: String = accounts[index]["name"] if index >= 0 else Accounts.FIRST_NAME
	var entry: Dictionary = Accounts.entry(
		id, account_name, language, progress, AccountsData.hack_entries(hack_until)
	)
	if index >= 0:
		accounts[index] = entry
	else:
		accounts.append(entry)


# The account's hacks replace this game's; its progress is laid over it.
func _lay_over(entry: Dictionary) -> void:
	hack_until = {}
	for hack: Dictionary in entry["hacks"]:
		hack_until[hack["id"]] = hack["until"]
	active_hacks.assign(hack_until.keys())
	var progress: Dictionary = entry["progress"]
	created = CreatedFighters.merge(progress.get("created", []), [])
	Fighters.use_created(created)
	trophies.merge(progress.get("trophies", {}), true)
	power_levels.merge(progress.get("power_levels", {}), true)
	selected_skins.merge(progress.get("selected_skins", {}), true)
	for created_entry: Dictionary in created:
		var created_id: String = created_entry["id"]
		trophies[created_id] = trophies.get(created_id, 0)
		power_levels[created_id] = power_levels.get(created_id, Economy.MIN_POWER)
		selected_skins[created_id] = selected_skins.get(created_id, Fighters.DEFAULT_SKIN)
	for fighter_id: String in progress.get("unlocked", []):
		if not fighter_id in unlocked:
			unlocked.append(fighter_id)
	for key: String in progress.get("owned_skins", []):
		if not key in owned_skins:
			owned_skins.append(key)
	credits = progress.get("credits", credits)
	worlds.load_fields(progress)
	match_settings.apply_chosen(progress.get("settings", {}))
	var chosen: String = progress.get("selected_fighter", "")
	if is_unlocked(chosen):
		if viewed_fighter == selected_fighter:
			viewed_fighter = chosen
		selected_fighter = chosen


## Writes the accounts to the store (save format 4). The working fields go into the current
## account first; when another tab saved since this game last read or wrote it, its save is merged
## in first per account (`AccountsData.merge`: unions, the higher numbers, credits by their
## change) and `progress_changed` is emitted. The accounts in `replace_on_save` are written as this
## game has them, then the list is empty.
func save() -> void:
	_fold()
	var id: String = _current_id()
	var merged: bool = false
	var stored: Dictionary = AccountsData.from_json(_store().read(), _now())
	if stored["revision"] > _revision and not stored["accounts"].is_empty():
		var local: Dictionary = AccountsData.book(accounts, id, _revision, device)
		var joined: Dictionary = AccountsData.merge(
			local, stored, _credits_base, id, _world_coins_base
		)
		accounts = joined["accounts"]
		device = joined["device"]
		for replaced: String in replace_on_save:
			var own: Dictionary = Accounts.find(local["accounts"], replaced)
			var index: int = Accounts.index_of(accounts, replaced)
			if index >= 0 and not own.is_empty():
				accounts[index] = own.duplicate(true)
		_revision = stored["revision"]
		_lay_over(Accounts.find(accounts, id))
		merged = true
	replace_on_save = []
	_revision += 1
	_credits_base = credits
	_world_coins_base = worlds.coins
	var written: bool = _store().write(
		AccountsData.to_json(AccountsData.book(accounts, id, _revision, device))
	)
	save_blocked = not written
	if not written:
		save_failed.emit()
	if merged:
		progress_changed.emit()


## Gives the fighter the trophies of a match result (`Trophies.reward` with the match
## settings), pays the world coins of every 500-step of total trophies newly reached (S9: the
## reward has `world_coins` then, absent when none), saves at once and returns the reward.
func award_trophies(fighter_id: String, outcome: Match.Result) -> Dictionary:
	var reward: Dictionary = Trophies.reward(trophies[fighter_id], outcome, match_settings)
	trophies[fighter_id] = reward["after"]
	var earned: int = worlds.earn_for(Trophies.total(trophies))
	if earned > 0:
		reward["world_coins"] = earned
	save()
	return reward


## The power level of a fighter that counts: the saved level, never above the limit of the
## active hacks (`Economy.power_of`). The saved level is not lowered.
func power_of(fighter_id: String) -> int:
	return Economy.power_of(power_levels.get(fighter_id, Economy.MIN_POWER), active_hacks)


## Buys a locked fighter for its rarity's price (`Economy.try_unlock`): takes the credits (none
## with the unlimited-credits hack), unlocks it, saves at once and emits `progress_changed`.
## Returns `{ok, reason, missing, cost}`; nothing changes when `ok` is false.
func unlock(fighter_id: String) -> Dictionary:
	if not fighter_id in Fighters.ids():
		return _refused(REASON_UNKNOWN)
	if is_unlocked(fighter_id):
		return _refused(REASON_UNLOCKED)
	var price: int = Economy.unlock_price(Fighters.get_fighter(fighter_id)["rarity"])
	var result: Dictionary = Economy.try_unlock(credits, price, active_hacks)
	if result["ok"]:
		credits = maxi(Hacks.spend(credits, result["cost"], active_hacks), 0)
		unlocked.append(fighter_id)
		save()
		progress_changed.emit()
	return result


## Raises an unlocked fighter by one power level (`Economy.try_upgrade` from the saved level):
## takes the credits (none with the unlimited-credits hack), saves at once and emits
## `progress_changed`. Returns `{ok, reason, missing, cost}`; nothing changes when `ok` is false.
func upgrade(fighter_id: String) -> Dictionary:
	if not fighter_id in Fighters.all_ids():
		return _refused(REASON_UNKNOWN)
	if not is_unlocked(fighter_id):
		return _refused(REASON_LOCKED)
	var level: int = power_levels.get(fighter_id, Economy.MIN_POWER)
	var result: Dictionary = Economy.try_upgrade(credits, level, active_hacks)
	if result["ok"]:
		credits = maxi(Hacks.spend(credits, result["cost"], active_hacks), 0)
		power_levels[fighter_id] = level + 1
		save()
		progress_changed.emit()
	return result


## Adds credits (a match result), never going below 0; saves at once and emits
## `progress_changed`. The credits grow also while the unlimited-credits hack hides them.
func earn_credits(amount: int) -> void:
	credits = maxi(credits + amount, 0)
	save()
	progress_changed.emit()


# The `saver` of `worlds`: a purchase, a redeemed code or a new choice is saved at once.
func _save_worlds() -> void:
	save()
	progress_changed.emit()


func _refused(reason: String) -> Dictionary:
	return {"ok": false, "cost": 0, "missing": 0, "reason": reason}


# The clock's time as whole Unix seconds.
func _now() -> int:
	return int(clock.call())


# Reads `?hack=` from the page address and removes it, so a reload does not redeem it again.
func _take_start_code() -> String:
	var address: Variant = JavaScriptBridge.eval("location.href")
	if not address is String:
		return ""
	var code: String = Hacks.code_from_address(address)
	if not code.is_empty():
		JavaScriptBridge.eval(
			(
				"(function () { var u = new URL(location.href); u.searchParams.delete('hack');"
				+ " history.replaceState(null, '', u.pathname + u.search + u.hash); })()"
			)
		)
	return code
