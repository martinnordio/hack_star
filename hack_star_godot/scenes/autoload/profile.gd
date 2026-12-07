extends Node
## The account operations of the device (spec 15 D7, D4; S1, S2, S3, S6, S20, S23): adding,
## renaming and switching accounts, resetting the current one, choosing its language and creating or
## changing its created fighters (Step 8). The
## accounts themselves are in `GameState.accounts`; the rules are in `Accounts` and `Progress`.
## Every operation saves at once and tells the screens through the signals.

## The current account changed, was renamed or was added (the screens show its name again).
signal account_changed
## The language of the game changed (a screen calls its `_apply_texts`).
signal language_changed
## A created fighter was made or changed by this player (the fighter list and screens show it).
signal created_changed(id: String)

## A test sets it to give the browser's language list: `func() -> Array[String]`.
var locales_source: Callable = Callable()


func _ready() -> void:
	# A device with no save is a new one: the first account speaks the browser's language (S20).
	if GameState.current_account.is_empty() and not GameState.accounts.is_empty():
		var language: String = Languages.from_locales(browser_locales())
		GameState.language = language
		Strings.use(language)
		GameState.accounts[0]["language"] = language


## The language tags of the browser (`navigator.languages` in the web export), else of the
## system.
func browser_locales() -> Array[String]:
	var locales: Array[String] = []
	if locales_source.is_valid():
		locales.assign(locales_source.call())
	elif OS.has_feature("web"):
		var joined: Variant = JavaScriptBridge.eval(
			"(navigator.languages || [navigator.language]).join(',')"
		)
		if joined is String:
			locales.assign((joined as String).split(",", false))
	if locales.is_empty() and not locales_source.is_valid():
		locales.append(OS.get_locale())
	return locales


## The id of the current account; the first account's while none is chosen (after a reset).
func current_id() -> String:
	if not GameState.current_account.is_empty():
		return GameState.current_account
	return GameState.accounts[0]["id"] if not GameState.accounts.is_empty() else Accounts.FIRST_ID


## The name of the current account.
func current_name() -> String:
	return Accounts.find(GameState.accounts, current_id()).get("name", Accounts.FIRST_NAME)


## The names of the accounts, in the order of the book.
func account_names() -> Array[String]:
	var names: Array[String] = []
	for account: Dictionary in GameState.accounts:
		names.append(account["name"])
	return names


## Adds an account that starts like a new player, in the browser's language, and makes it the
## current one. Returns `{"ok", "reason", "id"}`; the reason of a refusal is `Accounts.REASON_*`.
func add_account(account_name: String) -> Dictionary:
	GameState.save()
	var language: String = Languages.from_locales(browser_locales())
	var result: Dictionary = Accounts.add(
		GameState.accounts, account_name, language, int(GameState.clock.call())
	)
	if not result["ok"]:
		return {"ok": false, "reason": result["reason"], "id": ""}
	GameState.accounts = result["accounts"]
	switch_to(result["id"])
	return {"ok": true, "reason": "", "id": result["id"]}


## Changes an account's name (same rules as `add_account`). Returns `{"ok", "reason", "id"}`.
func rename_account(id: String, account_name: String) -> Dictionary:
	GameState.save()
	var result: Dictionary = Accounts.rename(GameState.accounts, id, account_name)
	if not result["ok"]:
		return {"ok": false, "reason": result["reason"], "id": id}
	GameState.accounts = result["accounts"]
	GameState.save()
	account_changed.emit()
	return {"ok": true, "reason": "", "id": id}


## Makes the account the current one: saves this one, loads that one (its progress, hacks and
## language) and saves which one is current. False for an id that is not an account.
func switch_to(id: String) -> bool:
	if Accounts.index_of(GameState.accounts, id) < 0:
		return false
	GameState.save()
	var language_before: String = GameState.language
	GameState.current_account = id
	GameState.load_saved()
	GameState.save()
	GameState.progress_changed.emit()
	account_changed.emit()
	if GameState.language != language_before:
		language_changed.emit()
	return true


## Puts the current account back to the start (S6, D11): 0 credits, 0 trophies, the start
## fighters, power level 1 and the Default skins. Its name, language, hacks and settings stay;
## other accounts are not touched.
func reset_current() -> void:
	GameState.save()
	var id: String = current_id()
	var fresh: Dictionary = Progress.reset(Accounts.find(GameState.accounts, id)["progress"])
	GameState.trophies.assign(fresh["trophies"])
	GameState.power_levels.assign(fresh["power_levels"])
	GameState.unlocked.assign(fresh["unlocked"])
	GameState.owned_skins.assign(fresh["owned_skins"])
	GameState.credits = fresh["credits"]
	GameState.worlds.load_fields(WorldSave.fields_of(fresh))
	GameState.selected_fighter = fresh["selected_fighter"]
	GameState.selected_skins.assign(fresh["selected_skins"])
	GameState.created.assign(fresh["created"])
	Fighters.use_created(GameState.created)
	GameState.viewed_fighter = GameState.selected_fighter
	GameState.replace_on_save.append(id)
	GameState.save()
	GameState.progress_changed.emit()
	account_changed.emit()


## Creates a fighter with this name and look (D14; S9 as replaced by S32, S25, S29, S33, S34, S37):
## the first is free, an extra needs CREATOR and costs 500 C (nothing with INFINITY). The new
## fighter is usable at once, saved, and shown without a reload. Returns
## `{"ok", "reason", "cost", "missing", "id"}`; nothing changes when `ok` is false.
func create_fighter(fighter_name: String, look: Dictionary) -> Dictionary:
	# A save first brings in the fighters another tab made, so two tabs never use the same id.
	GameState.save()
	var result: Dictionary = CreatedFighters.try_create(
		GameState.created, fighter_name, look, GameState.credits, GameState.active_hacks
	)
	if result["ok"]:
		var id: String = result["id"]
		GameState.trophies[id] = 0
		GameState.power_levels[id] = Economy.MIN_POWER
		GameState.selected_skins[id] = Fighters.DEFAULT_SKIN
	return _finish(result)


## Changes the name and look of a created fighter (S24, S30): 500 C, nothing with INFINITY; its
## trophies, power level and chosen skin stay. Returns `{"ok", "reason", "cost", "missing", "id"}`;
## nothing changes when `ok` is false.
func change_fighter(id: String, fighter_name: String, look: Dictionary) -> Dictionary:
	GameState.save()
	var result: Dictionary = CreatedFighters.try_change(
		GameState.created, id, fighter_name, look, GameState.credits, GameState.active_hacks
	)
	return _finish(result)


## Adds a skin with this look (parts and colours) to a created fighter (spec 17 D7; S5, S6, S7):
## free, the lowest free id (`s1` …), at most five; it is not worn (choosing is `GameState.select`).
## Returns `{"ok", "reason", "id"}`; nothing changes when `ok` is false.
func add_skin(fighter_id: String, look: Dictionary) -> Dictionary:
	GameState.save()
	return _finish_skin(CreatedSkins.try_add(GameState.created, fighter_id, look), fighter_id)


## Changes the look of the skin `skin_id` of a created fighter (free). Returns `{"ok", "reason",
## "id"}`; nothing changes when `ok` is false.
func change_skin(fighter_id: String, skin_id: String, look: Dictionary) -> Dictionary:
	GameState.save()
	return _finish_skin(
		CreatedSkins.try_change(GameState.created, fighter_id, skin_id, look), fighter_id
	)


## Deletes the skin `skin_id` of a created fighter; when it was worn the default look is worn
## again (S6). Returns `{"ok", "reason", "id"}`; nothing changes when `ok` is false.
func delete_skin(fighter_id: String, skin_id: String) -> Dictionary:
	GameState.save()
	var result: Dictionary = CreatedSkins.try_delete(GameState.created, fighter_id, skin_id)
	if result["ok"] and GameState.selected_skins.get(fighter_id) == skin_id:
		GameState.selected_skins[fighter_id] = Fighters.DEFAULT_SKIN
	return _finish_skin(result, fighter_id)


## Makes `language` the current account's language. Only one of `Languages.IDS` is taken; returns
## false for any other. `language_changed` is emitted when the language is a different one.
func set_language(language: String) -> bool:
	if not Languages.is_language(language):
		return false
	if language == GameState.language:
		return true
	GameState.language = language
	Strings.use(language)
	GameState.save()
	language_changed.emit()
	return true


# Takes a successful `CreatedFighters.try_*` result into the game: the new list and credits, the
# fighter's picture erased, saved, the screens told. A refusal changes and emits nothing.
func _finish(result: Dictionary) -> Dictionary:
	var answer: Dictionary = {
		"ok": result["ok"],
		"reason": result["reason"],
		"cost": result["cost"],
		"missing": result["missing"],
		"id": result["id"],
	}
	if not result["ok"]:
		return answer
	var id: String = result["id"]
	GameState.created.assign(result["created"])
	GameState.credits = maxi(result["credits"], 0)
	_publish_created(id)
	return answer


# Takes a successful `CreatedSkins.try_*` result of the fighter `fighter_id` into the game. The
# answer's `id` is the skin's id; a refusal changes and emits nothing.
func _finish_skin(result: Dictionary, fighter_id: String) -> Dictionary:
	var answer: Dictionary = {"ok": result["ok"], "reason": result["reason"], "id": result["id"]}
	if result["ok"]:
		GameState.created.assign(result["created"])
		_publish_created(fighter_id)
	return answer


# The created list changed: the registry, the fighter's cached pictures, the save and the screens.
func _publish_created(id: String) -> void:
	Fighters.use_created(GameState.created)
	for picture_key: String in GameState.pictures.keys():
		if picture_key.begins_with(id + "/"):
			GameState.pictures.erase(picture_key)
	GameState.save()
	GameState.progress_changed.emit()
	created_changed.emit(id)
