# Architecture of the Godot game

> How `hack_star_godot/` is organised: where screens, game rules, 3D models, saved progress,
> rooms, the server connection and tests live, and where the parts that are not built yet go.
> Read it before you work on a spec and keep it up to date in the spec that changes it. Parts
> that later specs build are marked *planned — spec NN* (the numbers of the
> [ordered list](../.specs/features/README.md)). The Python + Svelte game of the rest of the
> repository has [its own document](../../docs/architecture.md) with the same sections.

## Layout

Godot 4.7.2, GDScript only, Compatibility renderer, web export without threads (see the
[README](../README.md)).

| Path | What |
|------|------|
| `project.godot` | The project: main scene `scenes/home.tscn`, 1280×720 base size, stretch mode `canvas_items` with aspect `expand`, the input actions `move_left/right/up/down` (WASD and arrow keys), `shoot` (Space) and `super` (E and the right mouse button), and the arena's view, light and colour keys |
| `scenes/` | Screens and objects: each `.tscn` with the script of the same name; `scenes/toon/` the shaders (toon, outline, cut-out, projectile, flag, flowing water) and `ToonMaterials`; `scenes/cutout/` the picture fighters (`CutoutFighters`, `CutoutAnimator`, `CutoutMotion`, `CutoutShowcase`); `scenes/drawn/` the drawn fighters (Beatbolt and Beatbolt2); `scenes/shapes/` the shape fighters (`ShapeFighters`, `coco_model.gd`, `sparky_model.gd`, `clank_model.gd`, `kira_model.gd`; spec 13 — and, spec 15, `marina_model.gd`, `drako_model.gd`, `spectra_model.gd`, `mecha_model.gd`, `zeus_model.gd`, `created_model.gd` for the fighters players create, `skin_extras.gd` the extra parts of skins and `original_skins.gd` the colour tables of the six originals' new skins); `scenes/worlds/glimmer_isles/` Glimmer Isles with its colour roles (`GlimmerLooks`); `scenes/canyon_looks.gd` the canyon's colour roles (`CanyonLooks`); `scenes/glimmer_isles/` the author's Glimmer Isles palette pack (spec 09 P1, D44: `glimmer_palette.gd` — `GlimmerPalette`, 66 colours —, `glimmer_isles_environment.tres`, `glimmer_isles_lighting.tscn`, 11 materials in `materials/`, its README; the palette picture, `.gpl`, `.hex`, `.json`, the README and the UI theme `glimmer_isles_ui_theme.tres` are kept but not exported, and the theme is not used) |
| `characters/` | The author's deliveries of the picture fighters (spec 09, C2, M2): `blaze2/` (Flarekid), `echo/` (Echo) and `magmax2/` (MagMax), each a card picture and `gameplay/` with 12 frames (`frames/`), their `SpriteFrames` (`*_frames.tres`) and a projectile picture (exported); the hero picture, the README, the preview sheet and the delivered example scripts and scenes stay in the folder but are not used and not exported. `magmax/` (the author's older MagMax) is untracked, ignored by git and kept out of the export (D43) |
| `scenes/ui/` | Shared UI parts: the theme (`hack_star_theme.tres`), the Back button, the fighter stage and pictures, the fighter card and skin button, the shop card (`ShopCard`), the Prestige badge, and `Celebration` (`celebration.gd`: the label pop and burst of stars of a hack code and of an unlocked fighter) |
| `scenes/autoload/` | The autoloads of `project.godot`: `Screens` (the way from screen to screen), `GameState` (the flat working copy of the current account: what the player has and has chosen, with the progress and the active hacks; it holds the book of all accounts and saves it), `Profile` (spec 15: the account operations — `add_account`, `rename_account`, `switch_to`, `reset_current`, `set_language`, `create_fighter`, `change_fighter`, `browser_locales` — and the signals `account_changed`, `language_changed` and `created_changed`; registered after `GameState`), `HackServer` (the calls to the server, see *Server, hack codes and rooms*), `RoomClient` (the connection to a room, spec 14: the transport, the `RoomState`, the signals `room_changed`, `message_received` and `ended`, `create_room`, `join_room`, `send` and `leave`, and the plain variables `role`, `start_info`, `pending_start` and `start_room` that cross from screen to screen) and `UiScaler` (the content scale factor of the window, see *Minimum sizes* below), and, since spec 17, `SaveGuard` (`save_guard.gd`: in the web export it asks the browser once to keep the data, `navigator.storage.persist()`, and on `GameState.save_failed` shows **once per visit** a small notice with an **OK** button on its own `CanvasLayer`, layer 100, above every screen and the arena; the pure rule is `SaveGuard.notice_due(shown)`) and `Music` (`music.gd`: one looping `AudioStreamPlayer`, −6 dB; `start()` plays the chosen track while music is on, `stop()` stops it, both do nothing without tracks; `Arena` calls them in `_ready` and `_exit_tree`, so Training, a match against bots and a room play it, and `MatchArena` and `GuestArena` stop it when the match is over; it pauses while the browser tab is hidden, `set_page_visible`; `tracks_source` reads the local list and `refresh()` re-reads it; never an error: no tracks, no sound) |
| `scenes/dev/` and `game/dev/` | The developer page (`dev_page.tscn`, `music_section.gd`, `music_row.gd`) and its music tools (`MusicTools`, `MusicRequest`): English only and outside `Strings`; `test_no_hardcoded_text.gd` skips the two folders and `test_dev_folders.gd` lists their files, checks that no `Strings` area is under them and that only `screens.gd`, `settings.gd` and `home.gd` mention the page |
| `game/` | Game rules: plain scripts without scene access (the fighters' types, attacks, shot paths and the bot-only simulation are `FighterTypes`, `Attacks`, `Ballistics` and `BotMatchSim`; the rooms are `RoomProtocol`, `RoomLink`, `Teams`, `RoomMatch`, `RoomHost`, `RoomSnapshot`, `SnapshotBuffer`, `RoomState`, `RoomTransport` and `MemoryTransport`; the accounts, created fighters, QR password and languages are `Accounts`, `Progress`, `AccountsData`, `CreatedFighters`, `QrPassword`, `Languages` and `Strings`, with the texts in `game/i18n/<area>.gd`; see *Game rules*) |
| `tests/` | GUT tests, `test_<name>.gd`; `tests/pre_run_hook.gd` (the test save file and the clean-up between scripts, see *Tests and checks*); `tests/support/` the `FakeRoomServer` (a GDScript model of the server's rooms on `MemoryTransport`, spec 14), `save_files.gd` (writes and reads a version 4 save with accounts, spec 15) and `text_audit.gd` (the visible texts of a screen, spec 15); `tests/e2e/` the room tests against the real Python server (`e2e_*.gd`, not picked up by `test.ps1`) |
| `tools/` | PowerShell scripts: `check_tools.ps1`, `test.ps1`, `lint.ps1`, `export_web.ps1`, `test_rooms_e2e.ps1` (the room tests against the real server, spec 14), `serve_web.ps1` (the local setup, with `serve_web.py` and `make_cert.py`), `bake_world.ps1` (with `bake_world.gd`: bakes Glimmer Isles from its ProtonScatter scene), `godot.ps1` (finds Godot), the pinned versions in `versions.json` |
| `web/` | Browser scripts that `export_web.ps1` copies into `build/web/`: `qr_scanner.js` (the camera and the scan, own work), `jsQR.js` (the QR decoder, unmodified) and its `jsQR-LICENSE.txt` |
| `addons/gut/` | GUT 9.7.1, the test tool (excluded from the export) |
| `addons/proton_scatter/` | ProtonScatter 4.2.0 without its `demos/` and `tests/`, the editor tool that places the Glimmer Isles props (excluded from the export; the game uses only its baked result) |
| `docs/` | This document; [drawing_to_fighter.md](drawing_to_fighter.md) (a drawing → a fighter, Claude alone; a picture fighter → a fighter of shapes, as Beatbolt2) and [drawing_tools.md](drawing_tools.md) (the recommended tools workflow); `screenshots/beatbolt2/` Beatbolt2's comparison sheets with Echo (spec 09 E4, D54; `screenshots/.gdignore` keeps them out of the import and the export) |
| `export_presets.cfg` | The web export (single-threaded) |
| `LICENSES.md` | The licence of every asset and third-party part |
| `build/` | The web export, created by the tools, git-ignored |
| `.specs/` | The specs of this game |
| `assets/` | `fonts/` (Lilita One with `OFL.txt`) and `icons/` (14 Kenney *Game Icons* with `License.txt`), spec 09; every file with its licence in `LICENSES.md`; music is never in the repository: the git-ignored `assets/music/` holds each developer's own tracks (spec 17, S36; [README](../README.md#music-and-the-developer-page)) |

## Screens (`scenes/`)

A screen is a scene with a script of the same name. A screen reads the input and calls the
rules of `game/`; it holds no rules itself. A screen opens the next one with `Screens.go_to(path)`, with the path from the constants of
`Screens` (see *UI foundation*); every Back goes home.

| Scene | Script | What |
|-------|--------|------|
| `home.tscn` | `home.gd` | The home screen (main scene): total trophies and credits, the world coins next to the credits (`WorldCoinsChip`, always the number, also with the unlimited-credits hack), the title "Hack star", the chosen fighter and skin in a `FighterStage`, its name and Prestige badge (`ui/prestige_badge.tscn`, only from 1000 trophies), **Play** (opens the match, `match.tscn`), **Training** (opens the arena, `arena.tscn`), **Fighters** (opens `fighter_list.tscn`), **Info** (opens `info.tscn`), **Hack** (opens `hack_screen.tscn`) and **Shop** (the `coin` icon; opens `shop.tscn`), **Play with friends** (`FriendsButton` in `MoreRow`, the `fighters` icon; opens `friends.tscn`, spec 14; a game opened with `?room=CODE` also goes there, see the Friends row) and **Settings** (`SettingsButton`, an icon-only gear: the drawn `settings` icon, tooltip "Settings"; opens `settings.tscn`, spec 11; a text button there made the home overflow on a phone in landscape); the buttons of `MoreRow` (an `HFlowContainer`) wrap and have a minimum width of 200 (the gear 88), and in the top bar the world button (`WorldButton`, world icon and "Canyon · Small", the current world and size, in the language; on a tall screen it moves with the account button to their own row, and a long text is clipped to the room left) that opens `worlds_screen.tscn` (`WorldsScreen`: a card per world with three size buttons, the current choice green with a tick; a choice sets `GameState.world` and `world_size`, saved per account and used by **Play** and **Training**; spec 18 D14). Wide screens put the fighter left and the buttons right; tall screens use one column. At each game start (`GameState.entrance_played`) it first plays the entrance (`ENTRANCE_SECONDS` = 2.4: the fighter drops in with a bounce, a light burst and `CPUParticles3D` sparkles, the title pops in); a click, a touch or a key skips it |
| `arena.tscn` | `arena.gd` (`Arena`) | The 3D arena (**Training**): the chosen world and size (`_chosen_world()`: the player's own choice, `GameState.world` and `world_size`, and in a friend's match the host's; when the scene is instantiated, `Arena` calls `ArenaLayout.use(world, size)` and builds the scenery on the same `Floor` and `Walls`: `Canyon` (`canyon.gd`, built in code from `ArenaLayout`, in every size), `GlimmerIsles` (`worlds/glimmer_isles/glimmer_isles.gd`, built from the active layout: Sky Islands in Small) or a `WorldBuilder` (a node named `World`: every other world, and Sky Islands in Medium and Large; spec 18, D6); an inherited scene gets the instantiation once per level, so a later level that chooses another place first takes the earlier scenery out; spec 09 D9), one fighter (`Fighter`, with its `FighterModel`), three target dummies (`@export var training`, true here), the shots, the effects, a following camera (it never looks so far south that the camera-side wall and the ground behind it take more than `NEAR_WALL_SHARE`, 8 %, of the screen height; spec 09 G11) and the HUD: **Back** (top-left, returns to the home screen), the touch joystick (left), the aim stick `AimJoystick` (right, drag or tap to fire), the FPS label (top-right, hidden unless the info screen's **Show FPS (play-test)** switch sets `GameState.show_fps`, kept while the game is open) and `ControlsHint` (the start hint from `ControlsHelp` on a dark rounded backing with an info icon, shown at once and faded out after `HINT_SECONDS` + `HINT_FADE_SECONDS`, `mouse_filter` ignore; above the sticks on a touch screen, where it names the sticks and the Super button and `Arena.touch_controls` says so; two lines per control, not one line with a separator). Space (`shoot`, held) fires too (see *Input*). **Fighter types** (spec 13, D10): `_ready` calls `Fighter.set_type` for the player (`FighterTypes.of_fighter(GameState.selected_fighter)`) and sets the Training damage (`Combat.DAMAGE` × the type's `damage`); `fire_from` turns each dictionary of `Attacks.normal` into a `Shot` (the fan of the Spreader, the lobbed shot of the Thrower; each shot charges the meter by its `charge`), the cooldown is `Attacks.cooldown`, and the aim help (nearest target, aim line) uses `Fighter.attack_range()`. **Super and Hypercharge** (spec 12): the player's `Fighter.meter` (a `SuperMeter`) is charged by the hits of normal shots (`Shot.hit_target`), `Arena.use_super(fighter, direction)` fires the fighter's type's Super (spec 13, D11: one `Shot` per dictionary of `Attacks.super_shots` — the Spreader's blast is still a fan of `SuperMeter.fan_angles` shots, 5 or 7 in a Hypercharge, each with `max_range` `SHOT_RANGE × 1.3`, `through_walls` and `size_scale` 2, damage `shot_damage() × SUPER_DAMAGE`; the Tank's shockwave ring, the Sharpshooter's piercing beam and the Thrower's bomb use the numbers of `FighterTypes.SUPERS`; the Speedy's dash calls `Fighter.start_dash` with `Attacks.dash`; `fire_from` and `use_super` refuse while dashing; Super shots never charge), the `super` action (E, right mouse button) and `Hud/SuperButton` (`ui/super_button.tscn`, touch only) call it, and the player's bar `SuperBar` shows over the fighter (also in Training); a Hypercharge Super shows "HYPERCHARGE!" in the `HudToast` and a bigger burst; the player's meter reads the `HYPERCHARGE` hack once in `_ready` (`Hacks.super_charge_gain`, `Hacks.always_hypercharge`). **Views, light and colours** (spec 09, D25, D27, D48, D50, D51): `V` and `1`–`8` switch the camera between the eight rigs of `CameraViews` (`Arena.set_view`, `view_pose`: Classic as described below, Close nearer with its own near-wall limit, Behind low behind the fighter, Overview fitted to the whole arena, Low at head height behind the fighter, Side from the east (yaw 90°), Diagonal from the south-east corner (yaw 45°, fitted to a 10 × 10 m box), Cinematic behind and above swinging ±25° over 14 s; a 0.3 s blend that turns the short way round), kept in `GameState.camera_view`; `Arena.camera_yaw()` reads the camera's yaw from its transform every frame and `Arena.to_world()` / `to_screen()` turn a direction between the screen and the ground (see *Input*); `L` and `K` switch the lighting preset and the saturation boost (`set_light_preset`, `set_saturation_boost`) through the arena's `WorldLighting` child, kept in `GameState.light_preset` and `GameState.saturation_boost`; `C` switches the colour variation (`set_colour_variation`: the world's `apply_variation(id)` repaints its built meshes and MultiMeshes by role and re-lights itself, then the preset and boost are applied again — no rebuild, no collider moved), kept in `GameState.colour_variation`; a `HudToast` (top centre) names the view, the preset, the boost or the variation ("Colours 2: Glimmer") |
| `match.tscn` | `match_arena.gd` (`MatchArena`) | The match (**Play**), an inheriting scene of `arena.tscn` with the same chosen world and size, player, camera, sticks, Back and FPS label, `training = false` (no dummies). `MatchArena` adds the bots (`GameState.match_settings.bot_count` of them, one `Fighter` each at the next of `ArenaLayout.STARTS`, driven by a `BotBrain` each at `bot_level`; both are the player's choice from the Settings screen; the player's `Fighter` gets its type and then its `max_health` and `damage` from `Economy.stats(GameState.power_of(player), type_id)`, read at the start with the fighter, and each bot's type is set before the level's speed factor and its numbers come from `Economy.stats(settings.bot_power, type_id)`; bots pick from all 20 catalogue fighters (`_bot_fighter_ids`, never a created fighter), `BotBrain.think` gets each bot's `attack_range()` and its type's `super_reach`, and a bot's cooldown is `Attacks.cooldown(type, Combat.COOLDOWN) × level.cooldown`), the `Match` flow (countdown lock, fight, **overtime**, knock-outs, the end) and the match HUD: `Hud/MatchHud` with `CountdownLabel` (centre), `SettingsLabel` (under the countdown number, `MatchSettings.summary()`, for example "Hard · 3 bots", shown during the countdown only), `OvertimeBanner` (big, orange, centred, "OVERTIME!" while `Match.overtime_banner_text()` is not empty), `TimerChip` (top-centre, an `IconChip` with the clock, red text in the last 10 s of the fight and of overtime) and `FightersLeftChip` (top-right, the fighters icon and the number; the FPS label goes under it). **Overtime** (spec 11): `_physics_process` polls `Match`; when `match_state.cover_gone()` first becomes true it calls `break_cover()` once: `ArenaLayout.remove_cover()` and then `break_cover(removed, effects)` of the world (`Canyon`, `GlimmerIsles` or `WorldBuilder`), and `_exit_tree` calls `ArenaLayout.use(GameState.world, GameState.world_size)` so the player's own layout is back for the next arena. A tap on the right stick or Space fires at the nearest live bot. **Bots and Supers** (spec 12): each bot's `Fighter.meter` has `can_hyper = level["hyper"]` (Easy never gets a Hypercharge) and its own Super bar (`show_super_bar()`); `_drive_bot` calls `use_super(bot, aim)` when `BotBrain.think` says `"super"` and the meter is full; the player's `HYPERCHARGE` hack never reaches a bot. The `ControlsHint` sits over the countdown without covering the countdown label, the timer, "Fighters left" or **Back** (checked at the five sizes). When the match is over it makes every fighter invulnerable and stores `GameState.last_result` at once (with the trophies: `GameState.award_trophies(fighter, result)` gives the player's fighter `Trophies.reward` and saves; the reward is kept in `last_result["reward"]`; `GameState.earn_credits(Economy.credits_for(result, settings))` adds the credits of the result, saves, and they are kept in `last_result["credits"]`; the world coins a crossed 500-trophy step paid (`GameState.worlds.earn_for`, spec 18) are kept in `last_result["world_coins"]`; the fighter and skin are read at the start, `_player_fighter` and `_player_skin`, so a hack turning off during the match changes nothing), and 1.5 s later goes to the result screen. **A team and a room** (spec 14, D3, D10, D16): `Match.new(settings, count, people)` has `people` persons on one team (`Teams`); `MatchArena` builds a room match when the `RoomClient` is the host and `start_info` is valid (`RoomMatch`): the player's start is `ArenaLayout.team_starts(people)[0]` (`_start_point()`), the friends' fighters are added to the `Bots` node as `Friend<index>` (green health bar, a friend's `hyper` hack only on that fighter), every `Fighter` gets its `team` (`Teams.team_of`; shots, blasts and dashes pass teammates) and the bots' opponents come from `Teams.opponents`; the rewards go through `MatchRewards.give` (`scenes/match_rewards.gd`, shared with the friend's match: `award_trophies`, `earn_credits` and `last_result` with the extra keys `team_size` and `room`). The node `RoomHostDriver` (`room_host_driver.gd`, created only for a room match) is the host's side of the network: it takes the friends' `input` through `RoomHost` (position, kept inside the arena, fire and Super presses; a `left` or `quit` makes a bot take the fighter over, `take_over`), sends the `state` snapshot every `SEND_EVERY` (0.05 s) and once at the end, and when the host leaves before the end sends a last snapshot with the result TIME_UP (a draw) before it leaves the room |
| `friends.tscn` | `friends_screen.gd` (`FriendsScreen`) | The Friends screen (**Play with friends** on home, `Screens.FRIENDS`; Back goes home; spec 14, D14): **Create a room** (one tap), a code field of 4 letters with **Join** and **Scan** (`QrScanner`), and a message line with the server's errors in words (`RoomProtocol.error_text`). A friend's `member` is built from the chosen fighter, skin, `GameState.power_of` and the `HYPERCHARGE` hack (`RoomProtocol.member_for`). A `?room=CODE` address is read once by `RoomClient._ready` (`RoomLink.code_from_address`, then `history.replaceState`) into `RoomClient.start_room`, and this screen joins at once. A created or joined room opens `Screens.LOBBY`; a `go_to` Callable is replaceable for tests |
| `lobby.tscn` | `lobby.gd` (`LobbyScreen`) | The lobby (`Screens.LOBBY`; spec 14, D14): the code in big letters, the QR code (`QrImage.texture_for(RoomLink.link(QrPage.game_address(), code))`, nearest filter) with a hint, one row per member (the fighter's picture, "You" / "Host" / "Friend n", the fighter name, the power chip) following `RoomClient.room_changed`, the host's Settings summary and `RoomMatch.lineup_text` ("4 fighters: you, 2 friends and 1 bot"). The host's **Start** (always possible) makes `RoomMatch.plan_start` from the members, `GameState.match_settings`, `GameState.world` and `GameState.world_size`, puts it in `RoomClient.start_info`, sends it and opens `Screens.MATCH`; a world line ("World: Pirate Cove · Large", `WorldLabel`) names the host's choice (a friend sees the world of the host's newest start once it knows one); a friend waits ("Waiting for the host to start…") and on a valid `start` (`RoomMatch.is_valid`) opens `Screens.GUEST` in the host's world and size (`GuestArena._chosen_world()`; the friend's own saved choice is never written, even when the world is locked for it) (a `start` that arrived while the friend was on its result screen waits in `RoomClient.pending_start`); an invalid one shows "This room is from another version of the game. Update the game" and leaves; `closed` or a lost connection shows the reason and **Home**. Back leaves the room (`RoomClient.leave()`) |
| `guest_match.tscn` | `guest_arena.gd` (`GuestArena`) | The friend's match (`Screens.GUEST`; spec 14, D3, D9, D15): an inheriting scene of `match.tscn` (the HUD nodes) whose script extends `Arena`, not `MatchArena`, so none of the match flow runs. Only the friend's own fighter (`$Fighter`) is simulated (walking, at once); it sends `input` every 0.05 s (position, facing) and the presses of fire and Super (ground directions). Every other fighter, every shot and the match state come from the host's snapshots, drawn each frame from `SnapshotBuffer.sample` (0.1 s behind, a little extrapolation, then hold); the friend's own `Match` takes `Match.restore` from each snapshot's `m`, so the countdown, the timer, the overtime banner and "Fighters left" are the host's functions, and `Arena.break_cover` runs when `cover_gone()` first becomes true. Shots are display-only `Shot`s placed from the snapshots; a hit is seen as lower health (`Fighter.apply_remote`: flash and damage number). The rewards use this device's own settings and save (`MatchRewards.give`). Back (before the end) sends `quit` and leaves; a wrong version, `closed` or a lost connection before the end shows a draw |
| `result_screen.tscn` | `result_screen.gd` | The result (after a match; no result → home): the heading "Victory!", "Defeat" or "Time's up!" and its line ("You are the last one standing!", "You finished 3rd", "It's a draw"), the player's fighter and skin in a `FighterStage`, the credits chip (`CreditsChip`: "+100 C" with the coin icon, from `last_result["credits"]`, hidden when there is no such key), the world-coins chip (`WorldCoinsChip`: "+250 world coins" with the world-coin icon, from `last_result["world_coins"]`, shown only when it is above 0), the trophy part (`TrophyPanel`, from `last_result["reward"]`, shown only when there is a reward): the change ("+10 trophies", or "+0 trophies"), the count "trophies / next Prestige" and a bar from the last Prestige to the next one, counting up from the old total over 1 s (`COUNT_SECONDS`; only the tests jump to the end, with `finish_count()`); a new Prestige in the match gives a celebration (`Celebration`: "PRESTIGE n!", the `PrestigeBadge` and a short burst), once the count reaches it. **Play again** (opens `match.tscn`) and **Home**. In a room match (`last_result["team_size"]` above 1) the lines are the team's ("Your team is the last one standing!", "Your team finished 2nd"), and with `last_result["room"]` true **Play again** goes to `Screens.LOBBY` (the host sends `lobby` first, so everyone can start another match; spec 14, D16) and **Home** leaves the room. Wide screens put the fighter left, tall screens use one column |
| `shot.gd` | `shot.gd` (`Shot`) | A shot of the arena: a glowing sphere — or, for a picture fighter, its projectile picture (`launch(…, picture)`: one quad with `scenes/toon/projectile.gdshader`, facing the camera and turned along the flight, spec 09 M6) — that flies at `Combat.SHOT_SPEED` and stops at the first wall, rock, fighter or dummy (ray casts, D8, D6: the shooter's own RID is excluded) and takes `damage` off what it hits (`launch(…, hit_damage)`, `Combat.DAMAGE` by default; `Arena.fire_from` passes the shooter's `Fighter.damage`), or after its `max_range` (`SHOT_RANGE` by default); `through_walls` (spec 12 D6: the ray's mask is `THROUGH_WALLS_MASK`, 0b110, fighters and targets only, so rocks and walls are ignored), `size_scale` (the whole shot node is scaled) and `max_range` are public variables set before `launch` (a Super shot uses all three; a normal shot keeps the defaults); spec 13 D9 adds `speed` (replaces `Combat.SHOT_SPEED` in the step), `pierce` (the ray goes on after each fighter or dummy it hits, once each: the beam) and `blast_radius` / `blast_by` (at its end the shot hurts every other fighter and dummy within the radius once, by `Combat.in_blast`, the shooter excepted: the lobbed shot and the bomb), all defaulting to the old shot; `hit_target(target)` is emitted when the ray hits a collider that has `hit`, right after the damage and before `ended`, so the arena can charge the shooter; it emits `ended` and frees itself |
| `health_bar.gd` | `health_bar.gd` (`HealthBar`) | The health bar above a fighter or a dummy: two billboard quads; `show_ratio(ratio)` sets the fill and the colour (`Combat.health_color`), or `fixed_color` when set (green for the player and red for bots in a match, D7) |
| `damage_number.gd` | `damage_number.gd` (`DamageNumber`) | The rising damage number, `DamageNumber.spawn(parent, at, amount, color)`; white for hits on bots, red for hits on the player, the dummies' colour in Training (D7) |
| `target_dummy.tscn` | `target_dummy.gd` (`TargetDummy`) | A straw dummy (a `StaticBody3D` on the targets layer): health bar (`HealthBar`), damage number (`DamageNumber`), flash on a hit; it breaks apart at 0 and comes back after `respawn_seconds` |
| `arena_effects.gd` | `arena_effects.gd` (`ArenaEffects`) | Small pools of one-shot `CPUParticles3D` in the arena: dust, muzzle flash, hit sparks, the bigger `KNOCKOUT` puff of a knocked-out fighter and the `DEBRIS` burst (spec 11: 12 larger chips thrown up and falling, where a rock or a bush of the arena breaks apart in overtime; the pool of 12 is the most pieces any world has), restarted by `play(kind, position, color)` |
| `fighter_model.tscn` | `fighter_model.gd` (`FighterModel`) | The fighter's 3D figure with its skins, the idle, run and attack animations and the see-through in a bush (see *3D models*) |
| `world_lighting.gd` | `world_lighting.gd` (`WorldLighting`) | The arena's lighting (spec 09, D27): `setup(world_environment, sun)` remembers the world's own light after the world is built; `apply(preset_id, boost)` puts a `LightPresets` preset on a fresh copy of that environment (the scene's shared `Environment` is never changed), the sun and a new sky gradient — keeping `LightPresets.WORLD_SHARE` of the world's own sun, ambient and sky colours —, the colour balance (`adjustment_*`, off when it would change nothing) and glow where the preset has it; where the world is lit by the pack as delivered (Glimmer Isles in Glimmer, the base sky is the pack's `.tres` sky) a preset with `pack_sky` (Bright day) keeps that sky instead of its own (spec 09 D58); Classic brings the world's own light back, without fog (D59) |
| `canyon_decor.gd` | `canyon_decor.gd` (`CanyonDecor`) | The canyon's moving decoration (spec 09, D26), the child `Decor` of `Canyon`: waving flags on the high border walls (`toon/flag.gdshader`), circling birds and a turquoise stream outside the east wall (`toon/flowing_water.gdshader`); no collider |
| `worlds/world_builder.gd` | `world_builder.gd` (`WorldBuilder`) | Any world with a style (`WorldStyles`), built in code from the active `ArenaLayout` (spec 18, D6): the floor and its collision, ground tiles by the style's pattern, the outside scenery, the border and the cover blocks (one `StaticBody3D` each, in the arena's `Walls`), the plants on the bush patches and the decoration props; the many small pieces are MultiMeshes. It has `break_cover` like `Canyon` (overtime) and no `apply_variation`, so `C` does nothing there (D7). Its parts: `world_props.gd` (`WorldProps`, with `world_props_toys.gd` and `world_props_shore.gd`: the shared catalogue of props, the border walls, cover blocks, plants and outside scenery, each of a few primitive meshes) and `world_looks.gd` (`WorldLooks`: a colour role of the style becomes a cached cel-shaded toon material, so a world shares its materials; `tests/test_world_budget.gd` caps what every world and size builds, for an iPad, D17) |
| `worlds/glimmer_isles/glimmer_decor.gd` | `glimmer_decor.gd` (`GlimmerDecor`) | Glimmer Isles' moving decoration (spec 09, D26), the child `Decor` of `GlimmerIsles`: fireflies (`CPUParticles3D`, at most 64), the baked crystals' glow pulsing (on its own copy of the crystal material, so the shared `ToonMaterials` entry stays as it is), waterfalls under the floating islands and the islands turning and bobbing; no collider |
| `fighter_list.tscn` | `fighter_list.gd` | The fighter list (**Fighters** on home; Back goes home): a scrolling grid, columns follow the width, of `ui/fighter_card.tscn` cards on `MenuBackground` — picture on a backdrop in the rarity's colour, name, rarity in its colour, the type's name (`TypeLabel`, `FighterTypes.name_of`), Prestige badge, trophies and power level as `IconChip`s; a locked fighter has a grey backdrop, a grey picture (`ui/fighter_picture.gdshader`) with a lock icon and a lock chip that shows its unlock price (`Economy.unlock_price`: "160 C", "free" with unlimited credits). A card opens the fighter screen |
| `fighter_screen.tscn` | `fighter_screen.gd` | The fighter screen (opened from a card; the fighter comes from `GameState.viewed_fighter`): on `MenuBackground`: the fighter in a `FighterStage` on its pedestal inside a frame (`StageFrame`, theme `StageFramePanel`), name, rarity, the type (`TypeLabel` beside the rarity and one line of what the type does, `FighterTypes.about`; on a phone held sideways the type joins the rarity's line, `COMPACT_HEIGHT`), the credits next to the coin (`CreditsChip`), trophies, the counting power level (`GameState.power_of`), health and damage (`Economy.stats(level, type_id)`, so they follow the type) as `IconChip`s, Prestige badge and one `ui/skin_button.tscn` per skin; the stage is `interactive`: a drag over an animated fighter turns it, a tap makes it shoot (spec 09 M9) (the fighter's picture in that skin, its name and rarity, framed in the rarity's colour — Legendary in the thicker gold frame); choosing a skin previews it (try on); a skin that is not owned (`GameState.owns_skin`) shows a lock and its price as a third line (`SkinButton.set_lock`, `Shop.price_text`: "300 C", "free" with unlimited credits, the daily price for the skin of the day); **Select** (`GameState.select`, green with a tick) makes the fighter and previewed skin the home fighter and goes home, and **Buy · 300 C** (`BuySkinButton`, `GameState.buy_skin`) takes its place while the previewed skin is not owned: "Buy · free" with unlimited credits, disabled "Need N more C" when short, and for a locked fighter disabled "Unlock <fighter> first"; after buying, "NEW SKIN!" pops with a burst of stars (`Celebration`) and **Select** works at once (spec 10 D12); for a locked fighter **Select** is disabled and reads "Locked" with a lock, and **Unlock · 160 C** (`UnlockButton`, `GameState.unlock`) takes its place beside it: disabled with "Need 40 more C" when the credits are short, "Unlock · free" with unlimited credits, and after buying an "UNLOCKED!" label pops with a burst of stars (`Celebration`), then **Select** works. An unlocked fighter has **Upgrade · 20 C** (`UpgradeButton`, `GameState.upgrade`): "Need N more C" when short, "Max power" at the limit (11, or 22 with the power-22 hack). The screen follows `GameState.progress_changed`, so a purchase, a hack or another tab changes the credits, the chips and the buttons at once. Back goes home |
| `shop.tscn` | `shop.gd` | The Shop (**Shop** on home, `Screens.SHOP`; Back goes home; spec 10): on `MenuBackground` a header with Back, the title and the credits chip (`Hacks.credits_amount`), then the skin of the day alone and first in a `ui/shop_card.tscn` (`ShopCard`) with a gold ribbon ("SKIN OF THE DAY", "30% off · was 300 C"), then a scrolling grid of the other cards (the columns follow the width). A card has the skin's picture on a backdrop in the rarity's colour (`FighterPictures.ensure_shop` renders the pictures once, cached in `GameState.pictures`), the skin name, the fighter name, the rarity, and one of: "Owned" with a tick, "Unlock <fighter> first" with a lock, or **Buy · 300 C** ("Buy · free" with unlimited credits, disabled "Need N more C"); a Legendary card glows (a gold border and a soft gold shadow on its own `StyleBoxFlat`). **Buy** calls `GameState.buy_skin` and shows the "NEW SKIN!" celebration (`Celebration` pop, skin and fighter name, **Wear it** = `GameState.select`, **Later**; a tap beside it closes it); a layer below the header, so the credits chip and Back stay free. The texts and states come from `Shop`, `Hacks` and `GameState`; the screen follows `progress_changed` |
| `settings.tscn` | `settings.gd` (`SettingsScreen`) | The Settings screen (the gear on home, `Screens.SETTINGS`; Back goes home; spec 11): on `MenuBackground`, laid out like the Info page (Back, title, a scrolling column): two rows of toggle buttons in a `ButtonGroup` each (`HFlowContainer`s `LevelRow`: **Easy · Medium · Hard**, and `CountRow`: **1 · 2 · 3 · 4 · 5**, 72 px high) and a `ChoiceLabel` with `MatchSettings.summary()`. A tap sets `GameState.match_settings.bot_level` / `bot_count` and calls `GameState.save()` at once (no Save button; no new `GameState` method); the buttons follow `GameState.progress_changed` (another tab). Checked at the five sizes (`tests/test_settings_screen_sizes.gd`) |
| `info.tscn` | `info.gd` | The info page (**Info** on home; Back goes home): a title (a `ScreenHeader`) and a scrolling list, rebuilt in `_apply_texts()` on `Profile.language_changed` (spec 15 Step 22), above the **Show FPS (play-test)** switch. It starts with the "How to play" heading and one section per entry of `ControlsHelp.how_to_play()` (Controls, Match, Training, Fighter types, Super and Hypercharge, Trophies and Prestige, Credits and power, Shop, Play with friends, Hack codes; the numbers come from the rules), then one row per word of `Vocabulary.list()`, the word in the `WordLabel` style (bold) and its meaning wrapped |
| `fighter.tscn` | `fighter.gd` (`Fighter`) | A `CharacterBody3D` that walks on the ground plane; the arena sets its `input_direction` every physics frame. It has `max_health` and `health` (`MatchSettings.FIGHTER_HEALTH`, 3200, the number of power 1 until a match sets the power level's), `damage` (`Combat.DAMAGE`, 480, until a match sets the power level's; a shot of this fighter takes off this much), `hit(amount)` (ignored when knocked out or `invulnerable`, which the match sets on every fighter when it is over; emits `hurt`), `heal_step(now, delta)` (`Combat.heal`), `note_action()` (the last hit or shot, for the healing delay), `knock_out()` (spins and shrinks for 0.5 s, then hidden with its collision off; emits `knocked_out_now`) and its own health bar (`show_health_bar(color)`). Only the match's fighters have health; the player in Training shows no bar. **Super** (spec 12 D7): `meter` (a `SuperMeter` made in `_ready` from `GameState.match_settings`, advanced every physics frame, reset by `knock_out()`), `shot_damage()` (`damage` × the meter's damage factor), `move_speed()` (`speed_per_second` × its speed factor, what `Movement.velocity` gets), `show_super_bar()` / `super_bar()` (a second `HealthBar`, `SuperBar`, in `SuperMeter.bar_color`, under the health bar or in its place in Training; while hypercharged it shows the Hypercharge time left) and a pulsing `HyperGlow` (translucent unshaded gold sphere, visible while hypercharged). **Types** (spec 13, D10, D11): `type_id` (`FighterTypes.BASIC_ID`, `""`, until set), `set_type(type_id)` (sets `speed_per_second` to `WALK_SPEED` 5.0 × the type's `speed`), `attack_range()` (the type's range, used by the aim help, the aim line and the bots) and the **dash** of the Speedy Super: `start_dash(direction, seconds, speed, damage)` and `is_dashing()` (the fighter moves along `direction` at `speed`, collides with the world only — `DASH_MASK` 1, so walls and rocks stop it but fighters and dummies do not —, takes no input, cannot fire or use a Super, and hurts each other fighter or dummy once when `Combat.dash_contact` says it touches; a knock-out ends it); every `Fighter` is in the group `fighters` |
| `super_button.tscn` | `super_button.gd` (`SuperButton`, in `scenes/ui/`) | The Super button (spec 12 D10), a 96 × 96 px `Control` in `Hud` above `AimJoystick` (so the match has it too), visible only with `Arena.touch_controls`: drawn in code (disc, charge ring — gold and pulsing when full —, an outer Hypercharge ring with one segment per Super of `supers_per_hypercharge`, and the word "SUPER" / "HYPER"); `show_state(charge, hyper_charge, hyper_ready, hyper_active)` is fed by `Arena._process`; it takes its own screen touches (and a left click) in `_input`, so a thumb can press it while the other finger holds a stick, and emits `pressed`; the arena calls `use_super` with the aim stick's direction when it is held past `Combat.AIM_DEAD_ZONE`, else the auto-aim (`tests/test_super_button.gd`, `tests/test_screen_sizes_super.gd`) |
| `target_dummy.tscn` | `target_dummy.gd` (`TargetDummy`) | A straw dummy (a `StaticBody3D` on the targets layer): health bar (`HealthBar`), damage number (`DamageNumber`), flash on a hit; it breaks apart at 0 and comes back after `respawn_seconds` |
| `touch_joystick.tscn` | `touch_joystick.gd` (`TouchJoystick`) | On-screen joystick, visible only on a touch screen; its `direction` has length ≤ 1 |
| `hack_screen.tscn` | `hack_screen.gd` | The hack screen (**Hack** on home; Back goes home): a code field with **Use code** and **Scan QR code** (`QrScanner`; the button is disabled and `ScanHint` says "Camera scanning works in the browser version — type the code here" where `QrScanner.can_scan()` is false, i.e. outside the web export); the server checks every code through `HackServer`; the messages "<name> unlocked!" (with a short celebration, `Celebration`), "Unknown code" and "Can't reach the hack server"; the list of active hacks with the time left of each ("Unlimited credits · 2 days 5 hours left", "Power 22 · Lasts for ever"), or "No hacks active" (the time left is refreshed on `progress_changed` and every 60 s while the screen is open); **Turn all hacks off** (with a confirmation); **QR codes** opens `qr_page.tscn`. A code from a `?hack=` link is redeemed once when the game opens |
| `qr_page.tscn` | `qr_page.gd` (`QrPage`) | The QR codes (**QR codes** on the hack screen; Back goes home): one card per hack code from `GET /api/hacks`, with a large QR code of the game's address and `?hack=<CODE>` (`QrImage`) and **Save image** (a download in the browser, else a PNG in `user://`); since spec 15 the page first shows the **password panel** (`Password`: `Intro`, a masked `PasswordEdit`, `PasswordMessage`, `OkButton`; Enter and OK call `submit_password`) and `HackServer.list_hacks` is called only after `QrPassword.accepts` said yes — a wrong text shows "Wrong password", clears the field and sends no request, and nothing is remembered, so the page asks again each time; the rows show the game's own name, code and description of each hack (area `hacks`) |
| `creator.tscn` | `creator_screen.gd` (`CreatorScreen`, `Screens.CREATOR`; spec 15) | Create a fighter and change one: Back, the title, a live `FighterStage` preview of the look, the name (`LineEdit`, 12), five type buttons, two rows of eight colour swatches (main and second), five heads, five bodies, three hands and three legs (spec 17), the price chip and **Create** / **Save changes**. The mode comes from `GameState.viewed_fighter` through `CreatedFighters.mode` (empty = create, a created id = change); `check()` runs `CreatedFighters.try_create` / `try_change` without doing anything, so the title, the chip, the button text ("Need N more C"), the name problem and the CREATOR / limit / inactive notices come from one result. **Create** and **Save** call `Profile.create_fighter` / `change_fighter` and open the Fighters list; the screen follows `progress_changed` and `Profile.language_changed` (`_apply_texts`); every control is 76 px tall (a phone's 0.6 scale still gives 44 px) |
| `ui/create_card.tscn` | `create_card.gd` (`CreateCard`; spec 15) | The **Create a fighter** card of the Fighters list (a plus sign and the title, a button over it, the signal `opened`; it opens `Screens.CREATOR` with an empty `viewed_fighter`) |
| `ui/accounts_panel.tscn` | `accounts_panel.gd` (`AccountsPanel`; spec 15) | The accounts popup that home's `AccountButton` opens (a popup over home): one row per account (`Row_<id>` with `Switch` and `Rename`; the current one green with a tick; a tap switches through `Profile.switch_to` and closes), the pencil and **Add account** open an in-panel name form (`NameEdit` 16, Cancel / OK, Enter submits) whose refusals show `Accounts.problem_text`; at 5 accounts **Add account** shows "You can have up to 5 accounts" and no form; no delete; a tap beside the panel or Escape closes it; public `open`, `close`, `choose`, `submit` |
| `about.tscn` | `about.gd` | The About panel (**About** in Settings, `Screens.ABOUT`; Back goes to Settings; spec 17, D18): on `MenuBackground` a header with Back and the title, a scrolling column with the name and version (`application/config/version`, read at run time), the Music credits in a `RichTextLabel` with BBCode links (the title to its source, the licence to its Creative Commons page; `meta_clicked` → `OS.shell_open`; `about.noMusic` when there are none), the note that the tracks are unchanged and not under the MIT licence, and the MIT licence with "© 2026 Martin Nordio and Mattia Nordio" (the same English legal text in the five languages). The credits are read from `Music.tracks_source` through `AboutCredits.lines`, so they always match the tracks in the build |
| `dev/dev_page.tscn` | `dev_page.gd` (`Screens.DEV`; spec 17, D19, D20) | The developer page: its own dark scrolling background, one section per topic from the `SECTIONS` list (Music now; spec 2 adds Graphics). It asks for the developer code first when developer mode is off (the shared `DeveloperCode` panel) and then turns developer mode on. The Music section (`music_section.gd`, `music_row.gd`): `Candidates n/15 · Chosen n/10`, one row per candidate (title, author, the source and the licence as links, the credit the source asks for, a **Chosen** mark, **Play/Stop**, **Choose/Unchoose**, **Delete**, disabled for a chosen track) and the request text with **Copy**. With `MusicTools` not available (web export, or a game not run from the project folder) there are no Play, Choose or Delete buttons and a notice says so. It opens from **Developer page** in Settings (developer mode only), from `/?dev` in the web export and from `godot --path hack_star_godot -- --dev` (`Screens.start_dev`, read by `Home._ready` like `start_code`); English only, desktop-first |
| `ui/developer_code.tscn` | `developer_code.gd` (`DeveloperCode`; spec 17, D17) | The shared code prompt of Settings' **Developer mode** and of the developer page: a dimmed overlay (the dim stops the mouse) with a secret `LineEdit`, **OK**, **Cancel** and a message; `DeveloperMode.accepts` checks the code (the QR page's); signals `accepted` and `cancelled` |
| `ui/screen_header.gd` | `ScreenHeader` (spec 15) | The header of Settings, the hack screen, the QR page, the list, Info, Friends and the lobby: the Balance is as wide as the Back button and gives its room up when the title would not fit, so a German or Italian title is never wider than a phone |

**Accounts, created fighters and languages on the older screens (spec 15).** *Home*: the top bar has
`AccountButton` (`%AccountButton`: the account's name and the `person` icon, tooltip "Change
account"); it opens the `AccountsPanel`, sits in the top bar on a wide screen and moves
(`reparent`) into `AccountRow` under it on a tall one, clips a long name to the room left, and
follows `Profile.account_changed`, `progress_changed` and `language_changed`. *Fighter list*: the
cards follow `CreatedFighters.list_order` — the unlocked catalogue fighters, then the created ones
in creation order, then the locked ones —, the Create card (shown by `show_create_card`: none yet,
or CREATOR active and fewer than 15) sits right after the created cards, an inactive extra
(CREATOR ended) has the locked look and "Enter CREATOR to use it", and the list follows
`progress_changed` and `Profile.created_changed`, so a new fighter shows at once. *Fighter screen*:
a created fighter has no skin row and no **Unlock**; **Change** (`ChangeButton`) opens the creator
in change mode and is disabled for an inactive extra; the skin row is a horizontal `SkinScroll`
(six skins no longer wrap into two rows and push **Select** away). *Settings*: the language row
(`Language_<id>` toggle buttons named by `Languages.NAMES`; a tap calls `Profile.set_language`) and
**Reset coins and trophies** (`ResetButton`: a `ConfirmationDialog` with the account's name,
Confirm calls `Profile.reset_current` and shows `ResetMessage`). *Hack screen*: its active list
rows are `Row_<id>` boxes with `Title` ("name · time left") and `Description`. Every screen with
text has `_apply_texts()` (called in `_ready` and on `Profile.language_changed`) and no text
literal (`tests/test_no_hardcoded_text.gd`). A friend's created fighter shows in the lobby and the
match as `RoomProtocol.display_name(member)` with a picture rendered from its look code
(`FighterPictures.ensure_one`). The Shop renders its 57 pictures in batches of
`FighterPictures.BATCH` 12 stages (`batches(pairs, size)`, pure).

**Parts, skins, music and saving on the older screens (spec 17).** *Creator*: rows for five heads, five bodies, **Hands** (Round, Fists, Claws) and **Legs** (Feet, Springs, Wheels) beside the type and the colours (the five heads and bodies, three hands and three legs are the class comment of `creator_screen.gd`); a new look with part 0 everywhere is the look it always was. The creator has a **skin mode** (`viewed_skin` = `CreatedSkins.NEW` for a skin not made yet, or the id `s1`…`s5`): the same rows and preview, a free **Save skin**, **Delete skin** after a question (the worn skin goes back to Default), and `creator.skinLimit` when a sixth skin arrives from another tab. *Fighter screen*: a created fighter's skin row shows Default and its own skins ("Skin 1"…"Skin 5", named in the current language by `SkinButton.rename`), and the `SkinActions` row holds `ChangeButton`, `MakeSkinButton` and `ChangeSkinButton` (the row hides itself when empty); the skins are never bought. *Settings*: below the language row the **Music** block — `MusicHeading`, `MusicSwitch` (on/off), `MusicTrackHeading`, `MusicTracksRow` (one toggle button per shipped track, `MusicNone` when there is none; the buttons are rebuilt when the ids of `Music.tracks_source` change), then `AboutButton`, `DeveloperSwitch` (turning it on opens `DeveloperCode`) and `DeveloperPageButton` (hidden unless developer mode), all before `ResetButton`; a tap sets the value from the stored one (`DeviceSettings.with_music` / `with_developer`), calls `GameState.save()` and `Music.refresh()`. *Saving*: every change is saved at once, `SaveGuard`'s notice layer sits above the current scene, and `SaveStore` reports a blocked `localStorage` (see *Saved progress*).

**Camera and screen sizes (S2, S11, D5).** The arena camera looks down at 55° from behind and
above (3D, seen from above at an angle). It follows the fighter: its look-at point moves towards
the fighter (1 m ahead) with exponential smoothing (`Movement.follow`, rate 6/s), and its
distance is set on every `size_changed` of the viewport so that a box of ±7 m (x) and ±5 m (z)
around the fighter fits the screen, landscape or portrait. There is no clamping at the arena's
edges. The UI uses anchors and containers, not fixed pixel positions, so it fits a desktop, an
iPad and a phone; `tests/test_screen_sizes.gd` checks this in sub-viewports of five sizes
(desktop, iPad and phone, landscape and portrait) with the project's own content scale (`canvas_items`, `expand`), as a player sees it.

**Input (S3, D7).** Keyboard through the input actions of `project.godot`; touch through
`TouchJoystick` (`InputEventScreenTouch` and `InputEventScreenDrag`); buttons work with the
mouse and with a touch (Godot emulates the mouse from touch). Space is the `shoot` action (physical
Space): the arena fires while it is held (`Arena._process`), at `_aim_direction()`, the nearest
target in range (in a match the bots still in the match, in Training the dummies still standing),
else straight ahead; the cool-down of `Combat.COOLDOWN` keeps the normal rate. The mouse does not
shoot (spec 16, D11, D12): there is no `_unhandled_input` for it and no ground-point aim, and a
click on **Back** or a touch on a stick never fires. The **`super` action** (spec 12 D9: physical
E and the right mouse button) is handled in `Arena._unhandled_input` and calls
`Arena.use_super(fighter, _aim_direction())` when `player_can_act()` — the same auto-aim as Space,
so the mouse still has no cursor aim and the right button only Supers; a click a control takes
(**Back**, a stick) is not unhandled; Godot's canvas stops the browser's context menu over the
game. The Super button on a touch screen is described in its row above. The right stick is a second `TouchJoystick` (`Hud/AimJoystick`)
whose `released(direction, held_seconds)` goes to `Combat.release_aim`: a drag past the dead
zone fires that way, a quick tap fires at the nearest dummy in range (else straight ahead; in a match, the nearest bot).
The arena's other keys (spec 09): `view_next` (V), `view_1`–`view_8` (1–8 and the number pad's
1–8), `light_next` (L), `saturation_boost` (K) and `colour_next` (C), read in
`Arena._unhandled_input`, also during the countdown; no other action uses these keys
(`test_camera_views.gd`, `test_more_views.gd`, `test_light_presets.gd`,
`test_colour_variations.gd`). Touch has no button for them yet (V6, H8). **Screen-relative
controls** (spec 09 X3, X4, D50): the keys, the left stick and the aim stick give a direction on
the screen; `Arena` turns it by the camera's yaw into the ground (`to_world`) before `Movement`,
and `Arena.fire_from` turns the shot back to the screen (`to_screen`) for `Fighter.face()` and
`FighterModel.play_shoot()`; `Fighter.screen_direction()` does the same for the bots' walking.
So W is up the screen and the picture fighters show their back going up the screen in every view,
also while a camera turns; with yaw 0 (Classic, Close, Behind, Overview, Low) every number is as
before.

## Game rules (`game/`)

Pure scripts: `extends RefCounted`, a `class_name`, static functions, static types, no
`get_node`, no `Input`, no `Engine`. They take values and return values, so a test calls them
without a scene.

| Script | What |
|--------|------|
| `movement.gd` (`Movement`) | Input direction to velocity on the ground plane (`clamp_direction`, `velocity`, `step`), joystick direction (`joystick_direction`), facing (`facing_yaw`), the camera's smoothing towards the fighter (`follow`) |
| `controls_help.gd` (`ControlsHelp`) | The texts that say how to play (spec 16, D13; five languages since spec 15 Step 22, area `help` of `Strings`, `{…}` placeholders filled with the numbers of the rules): `keyboard_hint()` and `touch_hint()` (the start hint of Training and a match), `more_in_info()`, and `how_to_play()` (the sections of the Info page, each `{title, text}`: Controls (`C` names Canyon and Sky Islands in Small, the two worlds with colour tables), Match (the bots and how to choose them in Settings, overtime and a draw), Training, Fighter types (the five types with range and Super, numbers read from `FighterTypes`), Worlds and world coins (spec 18, S25: the 13 worlds, the free ones, the sizes, earning, the package and next-size prices and the 30 days, numbers read from `Worlds`, `WorldSizes`, `WorldCoins` and `WorldCoinCodes`; the codes themselves are never in a text), Super and Hypercharge (the numbers read from `MatchSettings` and `FighterTypes`, the Supers by type, and the code `HYPERCHARGE`), Trophies and Prestige, Credits and power, Shop, Play with friends — the code, the QR code, the team and leaving, with `RoomProtocol.CODE_LENGTH` and `MAX_FRIENDS`; spec 14 —, Accounts and languages (`Accounts.MAX_ACCOUNTS`, the language and the reset; since spec 17 also the Music switch, the track and About in Settings) and Create a fighter (`CreatedFighters.CHANGE_COST` and `MAX_CREATED`, the CREATOR code; since spec 17 the hands and legs and `CreatedSkins.MAX_SKINS` skins) — both spec 15 Step 24, thirteen sections in all with the Worlds one —, Hack codes); the numbers (shot range, bots, bots in Settings, match length, overtime length, heal delay, respawn, trophies, Prestige size, credits per result, prices, upgrade cost, 10 % per level, skin prices and the daily discount) come from the rules, so the texts stay true (`tests/test_controls_help.gd`) |
| `combat.gd` (`Combat`) | The combat rules (D3 of specs 06 and 07): the numbers (`SHOT_SPEED` 16 m/s, `SHOT_RANGE` 9 m, `COOLDOWN` 0.35 s, `DAMAGE` 480, `DUMMY_HEALTH` 2400, `RESPAWN_SECONDS` 5, `AIM_DEAD_ZONE` 0.3, `TAP_SECONDS` 0.25), `can_fire(now, last_fire, cooldown)` (bots pass `COOLDOWN × level.cooldown`), `take_damage`, `is_broken`, `health_ratio(health, max_health)` and `health_color` (green, yellow below half, red below a quarter), `heal(health, max_health, quiet_seconds, delta, delay, per_second)` (no healing before the delay, never above full), `in_blast(center, radius, points)` (the indices of the points within a blast's radius, spec 13), `dash_contact(distance)` (true within `DASH_CONTACT_DISTANCE`, 1 m, of a dash), `release_aim` (a drag or a tap, or no shot) and `nearest_target`; there is no ground-point (mouse) aim any more (spec 16, D12) |
| `arena_layout.gd` (`ArenaLayout`) | The canyon as data (D2): the size 20 × 26 m (`SIZE`), the border and the rock blocks (`WALLS`), the cactus patches (`BUSHES`), the decoration spots without collision (`DECORATION`), the three dummy spots (`DUMMIES`), the start point (`START`, near the camera side) and the nine match start points (`STARTS`: the first is `START`, the others spread over the canyon, free of walls and bushes, at least 4 m apart); `in_bush(point)` and `is_free(point, radius)` (the spots lie clear of walls, `tests/test_arena_layout.gd`). Per world (spec 09 D9): these constants are the canyon's layout; `use(world_id, size_id)` makes the layout of a world in a size active (`WorldRecipes.layout`: the canyon's constants and `GlimmerIslesLayout` in Small, a generated layout for every other world and size, spec 18; an unknown id or size gives Canyon Small; `use_layout` takes a layout it is given), and `in_bush`, `is_free` and the accessors `world()`, `size_id()`, `size()`, `walls()`, `border_count()`, `bushes()`, `decoration()`, `dummies()`, `starts()`, `start()` read the active one, so `Arena`, `MatchArena`, `BotBrain` and `ControlsHelp` work the same in every world and size. The active layout is static state: it stays after an arena closes, and `GameState.reset()` sets it back to the canyon with `GameState.world`. **Overtime** (spec 11, D10): `remove_cover()` takes the cover out of the active layout — only the border (the first `border_count()` walls) stays in `walls()` and `bushes()` is emptied (new arrays are assigned, the constants stay untouched) — and returns `{"walls", "bushes"}`, what it removed (empty the second time); `in_bush`, `is_free` and the bots read the active layout, so nobody is "in a bush" any more and bots stop steering around rocks; `inside_any(point, rects, margin)` is the shared point-in-rects test; `use` puts the full layout back (every arena calls it at `_ready`, `MatchArena._exit_tree` too) |
| `worlds.gd` (`Worlds`) | The 13 worlds (spec 09 W1, D9; spec 18 S2–S4): `LIST` (`canyon` first, the default; ids `jungle_ruins`, `neon_docks`, `lava_forge`, `sky_islands` …, `free` for the first three), `BUILT` (the `{world, size}` the game can play so far), `ids()`, `built_ids()`, `get_world(id)`, `world_name(id)` (`Strings`), `is_free(id)`, `is_built(id, size)`, `is_unlocked(id, size, unlocked)` (asks `WorldCoins`; what an account may play), `BUILT` lists every world in every size now |
| `world_coins.gd` (`WorldCoins`) | The rules of world coins (spec 18, S9–S13, D10), pure; no hacks list is an argument, so credits and hacks have no effect (S10): `STEP_TROPHIES` 500, `STEP_REWARD` 250, `PACKAGE_PRICES` 500 / 750 / 1000 (a locked world bought up to Small / Medium / Large), `NEXT_SIZE_PRICE` 250, `steps_to_pay(total, steps_paid)` (each step pays once), `legacy_coins(total)` (an old save, once), `highest(unlocked, world)`, `is_unlocked`, `price(...)` and `try_buy(coins, unlocked, world, size)` → `{ok, reason, cost, missing, coins, unlocked}` with the reasons `coins`, `owned`, `needs_previous` and `unknown`; `unlocked` is `{world_id: highest bought size index}`, the free worlds are implied at Small |
| `world_coin_codes.gd` (`WorldCoinCodes`) | The world-coin hack codes (spec 18, S14–S18, D11), the one file that holds them: `CODES` (ten `{code, coins}`: five of 500 and five of 1000; the codes are 8 characters of the room alphabet and are printed on the password-protected QR page), `WAIT_DAYS` 30, `find(text)` (a typed or scanned text, also a `?hack=` link), `try_use(text, used_codes, now)` → `{status, coins, until, used_codes}` (`world_coins`, `wait` or unknown), `again_at`, `entries` (the QR page's list) and `date_text(unix, offset)` (the day a code works again, in the language's format). Checked in the game, never by the server |
| `world_account.gd` (`WorldAccount`) | The world fields of the current account while the game is open (spec 18, D9): `GameState.worlds` holds one with `coins`, `steps_paid`, `unlocked`, `used_codes`, `world` and `world_size`, and the methods `earn_for(total_trophies)` (the caller saves), `buy`, `redeem(code, now)`, `choose` (these call the `saver`, which saves and emits `progress_changed`), `is_unlocked`, `fields` and `load_fields` (the format of `WorldSave`) |
| `world_save.gd` (`WorldSave`) | The world fields of an account's progress (spec 18, S19–S21, D8, D18): `FIELDS` (`world_coins`, `steps_paid`, `unlocked_worlds`, `world`, `world_size`, `used_codes`), `starting()`, `reset()`, `fields_of`, `read(saved, total_trophies)` (checks every field; an older save gets `legacy_coins` once) and `merge(local, stored, coins_base)` (coins by their change, the higher steps and sizes, the later used-at dates; the choice stays local) |
| `world_recipes.gd` (`WorldRecipes`) | One layout recipe per world (spec 18, S4, S5, D4): `recipe(id)` (`seed`, `pattern`, `rocks`, `bushes`, `rock_size`, `decoration`) and `layout(id, size)` (the hand-built constants for Canyon and Sky Islands in Small, a generated one for every other world and size); the one place to change a world's layout |
| `world_layout_gen.gd` (`WorldLayoutGen`) | The seeded layout generator (spec 18, D4, D5): `generate(recipe, size_id)` places rocks in a pattern (`scatter`, `lanes`, `ring`, `cross`, `pillars`, `grid`, `diagonals`, `islands`), bushes and decoration on a 0.5 m grid, and redraws with the next sub-seed until `WorldLayoutCheck` is satisfied; every device (and every friend in a room) gets the same layout from the ids, so a layout is never sent. `border`, `starts_for`, `dummies_for` |
| `world_layout_check.gd` (`WorldLayoutCheck`) | Proves a layout is playable (spec 18, D4): `problems(layout)` (inside the bounds, no overlaps, starts 4 m apart and free, one connected free space that reaches every start, dummy and bush), `ground_ratio` and `cover_count`; `tests/test_world_layouts_all.gd` proves all 39 layouts |
| `world_styles.gd` (`WorldStyles`), `world_styles_shore.gd` | The look of the worlds the generic `WorldBuilder` draws (spec 18, S4, D6), pure data: one style per world (`colors` by role, `glow`, border, block and plant shapes, ground pattern, outside scenery, up to 6 prop kinds, decoration, corner prop, light); `style(id)`, `has_style`, `missing` (checks a style), `tile_role`; the file `world_styles_shore.gd` holds Pirate Cove, Moon Base and Desert Oasis |
| `world_sizes.gd` (`WorldSizes`) | The three sizes (spec 18 D3): `small` 20 × 26, `medium` 24 × 32, `large` 28 × 38 m, `COVER_SHARE`, `ids()`, `size_of(id)`, `ground_ratio(id)`, `size_name(id)`; `ArenaLayout.use(world, size)` sets the active one, `ArenaLayout.size()` reads it |
| `camera_views.gd` (`CameraViews`) | The camera views (spec 09 V1, X1, D25, D50, D51), in `V`'s order: `classic`, `close`, `behind`, `overview`, `low`, `side`, `diagonal`, `cinematic`, each with its name, pitch and distance numbers and `yaw_degrees` (Cinematic also its swing) (`LIST`, `ids()`, `get_view(id)`, `next(id)`, `view_name(id)`, `view_yaw_degrees(view, seconds)`); `yaw_of(transform)` (a camera's yaw), `to_world(screen, yaw)` and `to_screen(world, yaw)` turn a direction between the screen and the ground; `Arena` places the camera from them |
| `colour_variations.gd` (`ColourVariations`) | The colour variations (spec 09 H1, D48), in `C`'s order: `original` "Original", `glimmer` "Glimmer" (the default, `DEFAULT`), `lagoon` "Lagoon", `glow_night` "Glow night" (`LIST`, `ids()`, `has()`, `next()`, `number()`, `variation_name()`, `title()` → "Colours 2: Glimmer"); `GlimmerLooks` and `CanyonLooks` hold each variation's colours |
| `light_presets.gd` (`LightPresets`) | The lighting presets (spec 09 L3–L6, D27), in `L`'s order: `bright_day` (the default, `DEFAULT`), `golden_sunset`, `neon_night`, `candy_pop` and `classic` (the world's own light), each with its name, the sun's colour, energy and height, the ambient light, the sky's colours, the colour balance, `glow` and `pack_sky` (Bright day: the pack's sky over the pack's light, D58) (`LIST`, `ids()`, `get_preset(id)`, `next(id)`, `preset_name(id)`, `is_world_own(id)`); `K`'s boost (`BOOST_SATURATION` 1.3, `saturation(id, boost)`, `boost_text`) and `WORLD_SHARE`; `WorldLighting` applies them |
| `glimmer_isles_layout.gd` (`GlimmerIslesLayout`) | The layout of Glimmer Isles as data: the canyon's size and border, its own crystal ridges (`WALLS`), glow-fern patches (`BUSHES`, they hide like the cactus patches), decoration spots (crystal, mushroom), three dummy spots and nine start points (free, at least 4 m apart; `tests/test_world_layouts.gd`) |
| `match_settings.gd` (`MatchSettings`) | The settings of a match in one place (D2 of spec 07): `match_seconds` 120, `bot_count` 3 (1–8, clamped), `bot_level` "easy", `time_up_result` "draw" (or "defeat"), `bots_fight_each_other`, `countdown_seconds` 3, `heal_delay` 3 s, `heal_per_second` 0.13, `bush_sight` 2.5 m, `trophies_per_win` 10 and `trophies_per_defeat` 0 (spec 08; the win number is never negative, the defeat number is never above 0, so it may be negative), `credits_per_win` 100, `credits_per_defeat` 20 and `credits_per_time_up` 20 (never negative) and `bot_power` 5 (1–22, the bots' power level; unlock-and-upgrade spec), and `LEVELS` (easy, medium, hard: reaction, aim error, cool-down and speed factors, sight; `level(name)`, an unknown name gives easy). **Overtime and options** (spec 11, D2, D6–D8): `overtime_seconds` (constant `OVERTIME_SECONDS` 60; never negative; `0` switches overtime off) and `overtime_removes_cover` (constant `OVERTIME_REMOVES_COVER`, true); `MAX_SETTINGS_BOTS` 5 (the most bots the Settings screen offers; `bot_count` itself still clamps to 1–8); `level_ids()` (easy, medium, hard in the Settings screen's order); `summary()` ("Hard · 3 bots", "Easy · 1 bot"); `chosen()` → `{bot_level, bot_count}`, the part that is saved, and `apply_chosen(saved)`, which takes only a known level and a whole count from 1 to 5 and ignores anything else. A fighter's health is not a setting: it comes from `Economy.stats` (the constant `FIGHTER_HEALTH` 3200 is only the default of a `Fighter` before a match sets its health). `GameState.match_settings` holds the instance the next match reads at its start; the Settings screen changes its `bot_level` and `bot_count`, and `chosen()` / `apply_chosen` save and restore those two (see *Saved progress*); the rest is not saved. Harder bots give no extra rewards (`bot_power` stays 5 at every level). **Super and Hypercharge numbers** (spec 12 D4, S8): `HITS_TO_SUPER` 5, `SUPERS_PER_HYPERCHARGE` 2, `HYPERCHARGE_SECONDS` 5.0, `HYPERCHARGE_BOOST` 0.25 (speed and damage), `SUPER_SHOTS` 5, `HYPER_SUPER_SHOTS` 7, `SUPER_DAMAGE` 1.2, `SUPER_RANGE_FACTOR` 1.3, `SUPER_SPREAD` 0.14 rad, `SUPER_SHOT_SIZE` 2.0 and `HACK_CHARGE_GAIN` 3.0, each with an instance field (`hits_to_super`, …) whose setter keeps it sane (at least 1 hit, 1 shot, a time never negative), and `LEVELS` has `"hyper"` (Easy `false`, Medium and Hard `true`); none of it is saved |
| `economy.gd` (`Economy`) | The credit rules (unlock-and-upgrade spec, D2–D5), pure: `UNLOCK_PRICES` (Rare 160, Super Rare 430, Epic 925, Mythic 1900, Legendary 3800; `unlock_price(rarity)`), `UPGRADE_COST_PER_LEVEL` 20 (`upgrade_cost(level)` = 20 × the level), `POWER_BONUS_PER_LEVEL` 0.1 and `stats(level, type_id = "")` → `{health, damage}` from `BASE_HEALTH` 3200 and `BASE_DAMAGE` 480 times the type's `health` and `damage` factors (`FighterTypes`; no type: power 11 is 6400 and 960, power 22 is 9920 and 1488); `credits_for(outcome, settings)` (the credits of a match result, from `MatchSettings`); `power_of(saved_level, hacks)` (the level that counts: the saved one but never above `Hacks.max_power`; the saved level is never lowered); `try_unlock(credits, price, hacks)` and `try_upgrade(credits, level, hacks)` → `{ok, cost, missing, reason}` (`REASON_CREDITS`, `REASON_MAX_POWER`), free with unlimited credits. `GameState` does the buying with them |
| `trophies.gd` (`Trophies`) | The trophies of a match result (spec 08, D1): `change_for(outcome, settings)` (`trophies_per_win` for a victory, `trophies_per_defeat` for a defeat, 0 for a time-up that is a draw); `reward(before, outcome, settings)` gives `{before, after, change, prestige_before, prestige_after}`, where `after` is never below the last Prestige floor of `before` (a defeat cannot lose a Prestige) |
| `match.gd` (`Match`) | The match flow (D4 of spec 07), no scene: `Match.new(settings, fighter_count)` (fighter 0 is the player); `advance(delta)`; the phases `COUNTDOWN`, `FIGHT` and `OVER`; `countdown_text()` ("3", "2", "1", then "FIGHT!"), `can_act()`, `seconds_left()`, `timer_text()` and `timer_red()` (last 10 s); **overtime** (spec 11, D3, D4): when the fight time reaches `match_seconds` with more than one fighter in and `overtime_seconds > 0`, `in_overtime` becomes true and the match goes on (the phase is still `FIGHT`); `seconds_left`, `timer_text` ("1:00" at its start) and `timer_red` then count the `overtime_seconds` and the match ends with the time-up result when `match_seconds + overtime_seconds` is reached (also in one big `advance`); `cover_gone()` (overtime has started and `overtime_removes_cover` is on) and `overtime_banner_text()` ("OVERTIME!" for `OVERTIME_BANNER_SECONDS` 2.0 from its start, else ""); the scene only polls them. `knock_out(index)` (records `knock_out_order`, ends the match on the player or on the last bot); `fighters_left()`, `is_alive(index)`; the `result` (`VICTORY`, `DEFEAT`, `TIME_UP`) and `place` (fighters left + 1 at the player's knock-out, else 1: a victory, or time up — also a draw after overtime, which is the same result: 0 trophies, 20 credits); `ordinal(n)` ("3rd"). **Teams and a room** (spec 14, D10, D15): `Match.new(settings, fighter_count, people = 1)` — with more than one person the result is the team's (a defeat when every person is out, with the place `enemies left + 1`; a victory when no bot is left), `view_state()` (`{phase, elapsed, overtime, result, place, alive}` as plain values, what a snapshot's `m` holds) and `restore(state)` (a friend's `Match` takes the host's state, checked, so the countdown text, timer, overtime banner and `cover_gone()` are the same functions everywhere); `ArenaLayout.team_starts(people)` puts the bottom-most start points first for the team |
| `bot_brain.gd` (`BotBrain`) | One bot's decisions (D5 of spec 07), pure, with a `RandomNumberGenerator` the tests seed: `can_see(from, at, in_bush, sight, bush_sight)` (a fighter in a bush is seen only within 2.5 m; walls do not block sight); `think(now, me, opponents, level, attack_range = Combat.SHOT_RANGE, super_reach = -1.0)` returns `{move, aim, super}`: the nearest visible opponent, a reaction delay for a new target, closing in beyond 0.65 of the fighter's attack range, backing off under `min(3, 0.4 × range)` or sidestepping, an aim turned by a random error within `aim_error`, wandering to a free point of `ArenaLayout` when nobody is seen, and `super` (spec 12 D11, spec 13 D12: true when it has a target within `super_reach` — the range when negative — and its reaction is over, i.e. when it would also shoot; `MatchArena` fires the Super only if the bot's meter is full); the defaults give the old behaviour |
| `super_meter.gd` (`SuperMeter`) | The Super and Hypercharge rules of one fighter (spec 12 D5), pure, one instance per fighter, numbers from the `MatchSettings` it is given: `charge` and `hyper_charge` (0–1), `hyper_left` (seconds), `can_hyper` (false for Easy bots), `always_hyper` and `gain` (the `HYPERCHARGE` hack); `register_hit(share = 1.0)` (one hit is one share of `gain / hits_to_super`, whatever its damage; a Spreader's pellet registers its `share`), `is_full()`, `hyper_ready()`, `use()` → `{used, hyper}` (needs a full charge; a Hypercharge Super starts `hyper_left`, any other fills the Hypercharge meter by 1 / `supers_per_hypercharge`), `advance(delta)`, `is_hyper()`, `speed_factor()` / `damage_factor()` (1.25 while hypercharged), `reset()`, and the statics `fan_angles(count, spread)` (the angles of a blast, centred on 0) and `bar_color(meter)` (blue charging, gold full, magenta when the next Super is a Hypercharge, cyan while hypercharged); state is per match and never saved |
| `accounts.gd` (`Accounts`) | The accounts of a device (spec 15, D8, D10), pure: `MAX_ACCOUNTS` 5, `MAX_NAME` 16, `FIRST_NAME` "Player 1", `FIRST_ID` `a1`; `entry(id, name, language, progress)`, `find`, `index_of`, `name_problem` (`empty`, `long`, `taken` ignoring case; an account's own name is not "taken"), `new_id` (`a1`, then `a<unix seconds>`, with `-2`, `-3` when taken), `add` (the sixth gives `full`), `rename` (results are `{ok, reason, accounts, id}`) and `problem_text(reason)` (from the area `accounts`). Accounts cannot be deleted |
| `progress.gd` (`Progress`) | The progress of one account as a dictionary (trophies, power levels, unlocked, owned skins, credits, chosen fighter and skins, settings, created fighters; spec 15, D8, D9, D11): `starting()` (a new account: 500 credits, the start fighters, 0 trophies, power 1, Default skins), `sample()` (the sample progress of a device with no save), `reset(progress)` (0 credits, 0 trophies and power 1 for every fighter, created ones included, only the start fighters, no bought skins, Default skins, the sample fighter chosen; **kept:** `settings` and `created`) and `merge(local, stored, credits_base)` (unions of unlocked and owned skins, the higher trophies and power levels, created fighters by id, **credits by their change**: `max(0, stored + local − credits_base)`; the chosen fighter, skins and settings stay local) |
| `accounts_data.gd` (`AccountsData`) | The accounts save, **format version 4** (spec 15, D6): `to_json` / `from_json` (`{"version": 4, "revision", "current", "accounts": [{id, name, language, hacks, progress}]}`; an account needs an id and a name that passes `Accounts.name_problem`, so at most 5 and unique; an unknown language gives `en`; a newer or broken file gives no accounts), `from_legacy` (the old store read with `SaveData`: `a1` "Player 1" with everything it had), `book`, `hack_entries` and `merge` (the stored book into this tab's: accounts only in the store join, progress by `Progress.merge` with `credits_base` for the current account only, hacks unioned with the later end; the name, language and choices stay this tab's) |
| `created_fighters.gd` (`CreatedFighters`) | The fighters players create (spec 15, D12, D14, D15), pure: `MAX_NAME` 12, `MAX_CREATED` 15, `CHANGE_COST` 500, `COLORS` (eight), `HEADS` and `BODIES` (0–4 since spec 17), `HANDS` and `LEGS` (0–2; part 0 is the drawing every created fighter had before, so no old fighter changes), the ids `custom`, `custom-2` … `custom-15` (`is_created_id`, `next_id`), `default_look`, `clean_name`, `valid_look` (every part in its range; spec 17 D5), `look_code` / `parse_look_code` (`L<type><head><body><main><second>`, 16 characters while hands and legs are 0 and head and body are at most 2 — every old fighter keeps its code —, else the 18-character form with hands and legs; a previous version refuses a code with new parts and shows Blaze), `type_of_look_code`, `read` (it calls `CreatedSkins.read`) and `merge` (by id, the higher `rev`), `row` (with the skins as extra catalogue skins), `can_add`, `show_create_card`, `mode`, `is_usable` (the first created fighter always, an extra only while CREATOR is active), `cost`, `try_create` / `try_change` (`{ok, reason, cost, missing, credits, id, created}`; reasons `name`, `look`, `limit`, `creator`, `inactive`, `credits`, `unknown`) and `list_order` (the unlocked fighters, the created ones, then the locked ones) |
| `created_skins.gd` (`CreatedSkins`) | The skins of created fighters (spec 17, D7–D9), pure: `MAX_SKINS` 5, `NEW` (the `GameState.viewed_skin` value of a skin not made yet), `next_id` (the lowest free `s1`…`s5`), `valid_look`, `read(saved)` (up to five `{id, look}` entries with an id used once and a valid look; the rest is left out), `look_of(entry, skin_id)` (the entry's look with the skin's parts and colours and the fighter's type; the fighter's own look for `default` or an unknown id) and `try_add` / `try_change` / `try_delete` over the created list (`{ok, reason, id, created}`; reasons `unknown`, `look`, `limit`). A skin is only colours and parts — no type and no name — and is free; making, changing or deleting one raises the entry's `rev`. `Hacks.is_skin_unlocked` accepts a created fighter's own skins, so they are never "bought" and a worn one is never turned back to Default; deleting the worn skin puts `default` back. In a room the seat carries the look code of the worn skin's full look (`RoomProtocol.member_for`), so friends see the same parts and colours |
| `device_settings.gd` (`DeviceSettings`) | The settings of the device, not of an account (spec 17, D11), pure: `defaults()` (music on, no track chosen, developer mode off), `read(saved)` (each field checked, a wrong value gives that field's default, a file without the block gives the defaults — **music is on the first time**), `merge(local, stored)` (the higher `rev` wins, this tab's on a tie) and `with_music` / `with_developer` (each raises `rev`). It is the optional top-level field `"device"` of the save, still **format 4** (an older build ignores the field); `GameState.device` holds it, `save()` writes it, an account switch and a reset keep it (`reset()` puts the defaults back) |
| `music_library.gd` (`MusicLibrary`) | The music rules (spec 17, D15, D16), pure and ported from the previous implementation: `MAX_CHOSEN` 10, `MAX_CANDIDATES` 15, `is_allowed_licence` (CC0, CC BY 1.0–4.0 with its version, "Made for Hack star"; never NC, ND or SA), `licence_url`, `parse_tracks` / `parse_candidates`, `track_for(tracks, id)` (the chosen one, the first if it is gone, none for an empty list), `credit_line`, `choose` / `unchoose` / `remove` (a chosen track cannot be deleted; at most ten chosen; a licence that is not allowed is refused), `shipped(candidates)` and `should_play(on, tracks_present, in_match, page_visible)`. It is a format check, not a licence review |
| `about_credits.gd` (`AboutCredits`) | The lines of the About panel (spec 17, D18): `lines(tracks)` → `{title, source, credit_or_author, licence, licence_url}` for each track of the local list, so the credits always match the tracks in the build |
| `developer_mode.gd` (`DeveloperMode`) | `accepts(text)` for the developer code (spec 17, D17): it calls `QrPassword.accepts`, so there is one code and one place |
| `dev/music_tools.gd` (`MusicTools`), `dev/music_request.gd` (`MusicRequest`) | The developer page's music tools (spec 17, D2, D19, D21; English only, outside `Strings`): `MusicTools.available()` is true only when the game is not the web export **and** `res://project.godot` exists (a run from the project folder); every action — list, play, choose, unchoose, delete — answers `{"ok": false, "reason": "tools"}` otherwise; it reads and writes `assets/music/dev/candidates.json`, `assets/music/tracks.json` and the files under `assets/music/`; `root` and `allowed_override` let a test use a temporary folder. `MusicRequest.text(candidates)` is the ready-to-copy request for the AI assistant (moods, licences, at most 15 candidates and the number still free, the titles to avoid, the details to record) |
| `qr_password.gd` (`QrPassword`) | The password of the QR page (spec 15, D20): `PASSWORD` `M6D2` and `accepts(text)` (exact and case-sensitive, the text is not trimmed). It keeps children from printing the codes; it is not security (the codes are in the public source) |
| `languages.gd` (`Languages`), `strings.gd` (`Strings`) | The five languages and the texts (spec 15, D2, D3): `Languages.IDS` (`en`, `de`, `gsw`, `es`, `it`), `NAMES` (shown in their own language), `is_language`, `from_locales(list)` (the first tag the game speaks; `gsw`, `gsw-*` and `de-CH` / `de_CH` are Swiss German; else English); `Strings.use(language)` sets the table `Strings.t(key, params)` reads (a static), `t` falls back to English and then to the key and fills `{name}` placeholders, `count(key, n, params)` picks `key.one` or `key.other`, `in_language`, `has_key`, `all_keys`, `AREAS` (see *Languages*) |
| `i18n/<area>.gd` | The texts, one file per area with the five dictionaries `EN`, `DE`, `GSW`, `ES`, `IT`: `common`, `accounts`, `creator`, `hacks`, `home`, `settings`, `qr`, `types`, `fighters`, `shop`, `info`, `help`, `vocab`, `match`, `friends`, `toasts`, `saving`, `music` |
| `fighters.gd` (`Fighters`) | The catalogue of **20 fighters** (spec 15 added Marina, Drako, Spectra, Mecha Max and Zeus Jr. at the end of `LIST`, so the indexes the tests use stay) with **57 skins** (the ids, names and rarities of the Svelte server): the six first ones (Blaze, Rocko, Turbo, Frosty, Luna, Pixel), the four **shape** fighters right after Pixel (`shapes`, spec 13: Coco, Sparky, Sir Clank and Kira, locked at the start), the drawn ones (`drawn`, spec 09: Beatbolt and Beatbolt2), the picture fighters (`cutout`: Flarekid, Echo and MagMax, spec 09 C1, M1) and the five newer shape fighters (`marina`, `drako`, `spectra`, `mecha`, `zeus`; only Marina is unlocked at the start) with id, name, rarity, skins (id, name, rarity) and the start unlocks (`ids`, `get_fighter`, `get_skin`, `start_unlocked`; the ideas are in the area `types` of `Strings`, `Fighters.idea(id)`). The **fifteen** with a type (the six originals, the four shape fighters and the five newer ones) have a `"type"` (`FighterTypes`); the five drawn or picture fighters have `plays_like` and take the type of the fighter they play like (`FighterTypes.of_fighter` follows it) and keep only the Default skin. **Created fighters** (spec 15, D13): `use_created(rows)` stores the current account's rows (a static, like `ArenaLayout.use`; `GameState` calls it whenever they change and `reset()` empties it), `get_fighter`, `get_skin` and `has_skin` also answer for a created id (rarity Epic, one Default skin, `created: true`, `look`), `is_created(id)` and `all_ids()` (the catalogue plus the created ones) exist, and `ids()` stays the **catalogue only** (bots, the Shop and the old tests do not change). `skin_key(fighter_id, skin_id)` is the key `"<fighter_id>:<skin_id>"` of a skin in the owned list (spec 10 D3) |
| `fighter_types.gd` (`FighterTypes`) | The five fighter types and their numbers (spec 13, D6, D11), pure: `IDS` (`tank`, `sharpshooter`, `speedy`, `thrower`, `spreader`), `TYPES` and `BASIC` (no type, id `""`: every factor 1 and the old plain shot), each with `name`, `about` (one line for the fighter screen), the factors `health`, `damage`, `speed` and `reload`, the normal `attack` (`range`, `shot_speed`, `size`, `count`, `spread`, `share`, `lob`, `blast`) and the Super (`super` kind, `super_name`, `super_reach` for the bots); `SUPERS` has the numbers of each Super kind (`blast`, `shockwave`, `beam`, `bomb`, `dash`; the blast keeps its numbers in `MatchSettings`); `of_fighter(fighter_id)`, `numbers(type_id)`, `name_of`, `about`. These constants are the knobs of the fairness test (`tests/test_type_fairness.gd`) |
| `attacks.gd` (`Attacks`) | What a fighter's attacks are made of (spec 13, D7, D11), pure: every shot is a dictionary `{direction, damage, range, speed, size, through_walls, pierce, blast, charge}`; `normal(type_id, aim, damage)` (one shot, a fan of 3 with the damage split by `share`, or a lobbed shot with a blast), `cooldown(type_id, base)` (`base × reload`), `super_shots(type_id, hyper, aim, damage, settings)` (blast, shockwave ring, beam, bomb) and `dash(type_id, hyper, damage)` → `{seconds, speed, damage}`; the scenes only turn the dictionaries into `Shot`s, and `BotMatchSim` uses the same ones |
| `ballistics.gd` (`Ballistics`) | Where a segment first meets a rectangle (`segment_rect`) or a circle (`segment_circle`), as a fraction of the segment or `NONE`; pure, used by `BotMatchSim` for shots and dashes (spec 13, D14) |
| `bot_match_sim.gd` (`BotMatchSim`) | A whole bot-only match without a scene (spec 13, D14): fixed steps of 1/20 s with `BotBrain`, `Attacks`, `FighterTypes`, `Economy.stats`, `SuperMeter`, `Combat.heal`, the cover and its bush hiding, overtime that removes the cover (`ArenaLayout.use` restores it) and its own movement, shot flight, blast and dash; `run_match(type_ids, seed, settings, positions, world, size)` → `{winner, seconds, health, first_contact}` (the index of the last fighter standing, `NO_WINNER` when time is up; the world and size choose the layout and the active one is put back; `first_contact` is the second a fighter first stood in another's sight), `measure(type_ids, matches, seed, settings, world, size)` → matches decided (overtime included and in the normal time) and the average and latest first sighting (spec 18, D16: bots reach each other in all 39 layouts, so `BotBrain` has no search rule; `tests/test_bot_worlds.gd`) and `tournament(matches, seed)` → wins per type, matches decided and the average length; the same rules as the scene game, so the fairness test (S5: 100 matches of one fighter of each type at power 5, Hard bots, seed 7, every type 10 %–30 % of the decided matches; about 4 s headless) says something about the game |
| `shop.gd` (`Shop`) | The skins shop rules (spec 10, D2), pure: `PRICES` (Rare 100, Super Rare 200, Epic 300, Mythic 600, Legendary 1500; `price(rarity)`), `DAILY_DISCOUNT` 0.3 (`daily_price(rarity)` = `roundi(price × 0.7)`: 210, 420, 1050), `skins()` (every non-default skin in catalogue order as `{fighter_id, skin_id}`), `day_number(unix_seconds, utc_offset_minutes)` (the local day), `skin_of_the_day(owned, hacks, day)` (among the skins not owned, hacks counted, number `day` mod their count; `{}` when none is left), `try_buy(credits, skin_price, hacks)` → `{ok, cost, missing, reason}` (calls `Economy.try_unlock`, free with unlimited credits) and the texts `price_text` ("300 C", "free") and `buy_text` ("Buy · 300 C", "Buy · free", "Need N more C") the Shop and the fighter screen share. These are not match numbers, so they are not in `MatchSettings` |
| `rarity.gd` (`Rarity`) | The five rarities in order (`NAMES`), their colours (`COLORS`, Legendary gold `LEGENDARY_GOLD`), `rank` and `color` |
| `prestige.gd` (`Prestige`) | `level(trophies)`: 0 below 1000, then one level per 1000 trophies; `floor_of(trophies)` (the trophies of the last Prestige, 0 below 1000) and `next_at(trophies)` (the trophies of the next one) |
| `sample_progress.gd` (`SampleProgress`) | The sample progress every game starts with (trophies, power levels, 500 credits); the start unlocks are `Fighters.start_unlocked()`, and `GameState.reset()` sets the Default skins. Play changes it: matches earn credits and trophies, and the fighter screen unlocks and upgrades |
| `vocabulary.gd` (`Vocabulary`) | The 38 words of the info page with their one-sentence meanings (`IDS` and `list()`, the texts in the area `vocab` of `Strings` in five languages since spec 15 Step 22, the numbers from the rules; "World" and "World coins" are spec 18 (the number of worlds, 250 coins for every 500 trophies); the words "Account", "Reset", "Create a fighter" and "CREATOR" are spec 15 Step 24 — up to 5 accounts, what a reset keeps, the 500 C change and the 15 fighters of CREATOR —; "Room" since spec 14: a place on the server where up to 3 players on the same Wi-Fi play one match together; "Credits" and "Power level" say what credits earn and buy and what a level changes, "Skin" says that skins are bought in the Shop, "Shop" and "Skin of the day" are there since spec 10, "Overtime" since spec 11, "Super" and "Hypercharge" say what they do in Hack star and name the code `HYPERCHARGE` since spec 12, and since spec 13 "Super" says every type has its own and "Tank", "Sharpshooter" and "Thrower" are the fighter types) |
| `hacks.gd` (`Hacks`) | The hack rules (specs 05, 12, 15 and 16): the ids `infinite_credits`, `unlock_all`, `power22`, `hypercharge` and `creator` (spec 15: `CREATOR`, a timed 3-day hack; it unlocks nothing, it only lets `CreatedFighters` create and use more than one fighter) and their names and descriptions (`ids`, `is_known`, `display_name`, `description`: the keys `hack.<id>.name` / `.description` of the area `hacks`, the server's text is never shown); how long each lasts (`duration_seconds`: `infinite_credits`, `unlock_all` and `hypercharge` 3 days, `power22` for ever; the same numbers as the server's `duration_seconds`), the end time of a hack entered now (`until_for`, `is_expired`) and the time left text (`time_left_text`: "2 days 5 hours left", "Lasts for ever"); a typed or scanned code (`normalize_code`, `code_from_scan`, `code_from_address`); the QR link of a code (`link`); the effects: `credits_amount` (the number next to the coin, or ∞) and `spend` (unlimited credits), `is_fighter_unlocked` (unlock everything), `is_skin_unlocked(fighter_id, skin_id, owned, hacks)` (a skin is owned when it is the Default skin, unlock everything is on, or its key is in the owned list; the hack is never written into the list, spec 10 D3), `max_power` and `power_amount` (power 22; `power_amount` shows the counting level, `min(level, max)`, so a level 15 shows "11 / 11" once power 22 is off), `super_charge_gain(hacks)` (`MatchSettings.HACK_CHARGE_GAIN`, 3.0, with `hypercharge`, else 1.0) and `always_hypercharge(hacks)`. A hack changes no trophies, unlocks or power levels by itself: `Economy`, `Shop` and `GameState` use `spend`, `max_power`, `is_fighter_unlocked` and `is_skin_unlocked` when a player buys; `Arena` reads the two Super effects once when it starts |
| `save_data.gd` (`SaveData`) | The **old** save file's JSON (before accounts; still the reader of every account's progress and of the old store), `{"version": 3, "revision": n, "hacks": [{"id", "until"}], "progress": {...}}` (`to_json`, `from_json`; `VERSION` 3; spec 16 D1; `read_progress(saved, known_ids)` and `read_timed_hacks` are public since spec 15 and `AccountsData` calls them, `read_progress` also reads `created` and counts the created ids): a version 2 file gives its progress and its hacks (3 days from now), a version 1 file its hacks and an empty progress, and a for-ever hack has `until` 0; a missing, broken or newer file gives no hacks and an empty progress. Every field is checked and the ones that fail are left out (unknown fighters, hacks and skins, wrong types, numbers out of range), so the game fills them from the sample progress. The progress has an optional `owned_skins` (the keys of the bought non-default skins, checked: known fighter and skin, not Default, once each; spec 10 D4); a progress without it gets its chosen skins as owned (`settings`, spec 11 D6: `{"bot_level", "bot_count"}`, the Settings screen's choice; an optional field too, `VERSION` stays 3; it is checked field by field — a known level, a whole count from 1 to `MatchSettings.MAX_SETTINGS_BOTS` — and a wrong or missing one is left out, so the default, Easy and 3 bots, stays) |
| `save_store.gd` (`SaveStore`) | Where the save text lives (spec 16, D6; spec 15 D6): a file (`user://hack_star_accounts.json` for the accounts, `user://hack_star_save.json` for the old save) on the desktop and in the tests; the page's `localStorage` in the web export (key `hack_star_accounts`, `SaveStore.ACCOUNTS_KEY`; the old save's key is `hack_star_save`, `WEB_KEY`), shared by the browser's tabs of one address (`read`, `write`; `for_this_platform(path, key)`; a one-time copy of an old `user://` file on the web) |
| `qr_code.gd` (`QrCode`) | A QR code encoder (ISO/IEC 18004, byte mode, level M, versions 1–10): a text in, a matrix of booleans out; the quiet zone is added by `QrImage` |
| `room_protocol.gd` (`RoomProtocol`) | The room messages as the server reads them (spec 14, D2, D4, D5; the model is `server/src/hack_star_server/rooms.py`): `create`, `join`, `start` (with `VERSION` 1), `lobby`, `input_move`, `input_fire`, `input_super` and `input_quit` build the client's messages, `parse(text)` reads a server's one (`room`, `left`, `closed`, `error` or a relayed `start`, `state` and `lobby`); the constants `CODE_LENGTH` 4, `LETTERS`, `MAX_FRIENDS` 2, `MAX_MEMBERS` 3, `MAX_MESSAGE` 65536, `MIN_POWER`, `MAX_POWER` 22 and `SERVER_FIGHTERS` (the 15 ids the server knows); `member_for(fighter, skin, power, hyper)` and `member_from_wire` (the five Godot fighters the server does not know are sent as the stand-in `blaze` with `"<fighter>:<skin>"` as the skin; **a created fighter** (spec 15, D16) is sent as its own id `custom` … `custom-15` with its look code as the skin and its `name`, which the unchanged server accepts, and a created id with no valid look code or name is the Blaze stand-in; `member_name`, `display_name(member)` and `type_of(entry)` give a friend's created fighter its name and the type in its look code) and `error_text(reason)` (the server's errors in words) |
| `room_link.gd` (`RoomLink`) | The room's code and addresses (spec 14, D19): `normalize` / `is_complete` (4 letters, any case), `link(address, code)` (the game's address with `?room=CODE`, what the QR code holds), `code_from_address` and `socket_url(base_url)` (`ws(s)://` + the page's address + `/rooms`); nothing but the given address is in them |
| `teams.gd` (`Teams`) | Who is on whose side (spec 14, D10): the people are team 0 (the first `humans` indices), every bot its own team; `team_of`, `same_team`, `opponents` (the targets of a bot or a shot) and `enemies_left` |
| `room_match.gd` (`RoomMatch`) | The start of a room match and the friend's checks (spec 14, D6): `fighter_count(bot_count, people)` = `max(bot_count + 1, people + 1)` (at least one bot), `lineup_text` ("4 fighters: you, 2 friends and 1 bot"), `plan_start(settings, members, world, size, fighter_ids, rng)` (the whole `start` message with `world` and `size`: the people sorted by slot, then the bots, a shuffle of the fighters nobody plays with the host's `bot_power`), `is_valid` (spec 18, D15: `v` 1 is Canyon Small, the size absent or `small`; `v` 2 a built world and size, the size required), `place_of` (the world and size of a start), `humans_of`, `index_of_slot` and `settings_from` (a separate `MatchSettings` for the friend; the friend's own settings never change) |
| `room_host.gd` (`RoomHost`) | What the host does with a friend's message (spec 14, D8, D17): `receive(message, now)` turns a server message into commands (`move`, `fire`, `super`, `takeover`), checks every number, and ignores the host's own slot, bots and a fighter a bot already took over; a position is taken as sent (the scene keeps it inside the arena) except while that fighter dashes and `AFTER_DASH_SECONDS` after (`wants_position`), and `quit` and `left` give a `takeover`; the cool-down and the full meter are decided by the match's own `fire_from` and `use_super`, so a friend cannot fire faster than the rules |
| `room_snapshot.gd` (`RoomSnapshot`) | The host's `state` message (spec 14, D7): `encode(view)` and `decode(message, fighter_count)`; `m` is `Match.view_state()`, `f` one row per fighter (x, z, facing, health, out, charge, hyper charge, hyper left, dash), `s` one row per shot (id, owner, x, z, dx, dz, speed, range, size, travelled), numbers rounded to 2 decimals, at most `MAX_SHOTS` 64 shots; the worst case (9 fighters, 64 shots) is under 8 KB, far below the server's 64 KB |
| `snapshot_buffer.gd` (`SnapshotBuffer`) | The friend's smooth motion (spec 14, D9): keeps the last `KEEP` 8 snapshots and `sample(now)` gives the others' positions and shots `DELAY_SECONDS` (0.1 s) in the past, linearly between two snapshots (the facing by `lerp_angle`), past the newest for at most `MAX_EXTRAPOLATE_SECONDS` (0.25 s), then held; a snapshot with a lower `seq` is dropped |
| `room_state.gd` (`RoomState`) | What the lobby shows (spec 14): `status`, the `code`, your `slot`, `started`, the `members` and the last `error`; `apply(message)` returns whether the message changed it; `begin_connecting()` and `lose_connection()` |
| `room_transport.gd` (`RoomTransport`), `memory_transport.gd` (`MemoryTransport`) | The small interface a room needs (spec 14, D12): `open(url)`, `send_text`, `poll`, `take_messages`, `state` (`CONNECTING`, `OPEN`, `CLOSED`) and `close`; `MemoryTransport.pair()` is two linked in-memory ends for tests. The production one, `WebSocketTransport` (`scenes/web_socket_transport.gd`, on `WebSocketPeer`, text only), is a scene-side script |

Later specs add their rules here, one script per rule, with a test next to it in `tests/`.
The rules of the
Svelte game in `ui/src/lib/game/` are the model, translated to GDScript.

## UI foundation (S12)

Every screen uses the same parts, so a later spec reuses them and does not build its own:

- **Theme:** `scenes/ui/hack_star_theme.tres` is the project's default theme (`gui/theme/custom`
  in `project.godot`). It holds the colours, the font sizes (label 28, subheading 40, heading
  56, button 36), the button styles (rounded, a minimum height for a thumb) and the panel
  styles. The variations are `BigButton` (the **Play** button), `HeadingLabel`,
  `SubheadingLabel`, `CardPanel`, `BadgePanel`, `BadgeLabel`, `WordLabel`,
  `SkinButton` and `LegendarySkinButton` (the gold frame). Screens set no colours or font sizes of
  their own, except the title's size. Colours that code needs (the rarity colours, Legendary
  gold) are the constants of `Rarity`. Since spec 09 every menu screen (home, fighter list and
  screen, result, info, hack, QR codes) stands on `scenes/ui/menu_background.tscn`
  (`MenuBackground`, a gradient with light rays) instead of the plain panel of spec 04; the scrolling
  content of info, hack and QR codes sits on the dark rounded `ContentScroll` panel; Back shows
  the back arrow, and the result, hack and fighter screen buttons have their own colours and
  icons (`Icons`).
- **Font, icons, buttons and chips (spec 09):** the display font **Lilita One**
  (`assets/fonts/`, OFL) with a dark outline is set in the theme on every button, `HeadingLabel`,
  `SubheadingLabel`, `HudLabel`, `NumberLabel` and `BadgeLabel` (the title, headings, buttons and
  numbers; a drop shadow on headings and the HUD); plain `Label` (body text) keeps Godot's
  default font. Button variations `PlayButton` (large yellow), `GreenButton`, `BlueButton`,
  `PinkButton` and the base purple `Button` have a dark border and a bottom
  edge, a lighter hover, a darker pressed state 3 px lower and a white focus ring — the theme alone
  shows a press and a hover in the same frame. `Icons` (`scenes/ui/icons.gd`) names every icon
  (`Icons.get_icon("trophy")`): 11 of Kenney's *Game Icons* (`assets/icons/`, CC0) and coin, bolt,
  clock, world and eye drawn in code. `scenes/ui/icon_chip.tscn` (`IconChip`) is a dark rounded
  backing with a tinted icon and a number (trophies, credits, power, timer, fighters left).
  `scenes/worlds_screen.tscn` (`WorldsScreen`, `Screens.WORLDS`; spec 18) is opened by the world
  button on home: a scrolling grid of `WorldCard`s (`scenes/ui/world_card.gd`, built in code,
  one per world: colour strip, name, lock, three size buttons that are selected, unlocked,
  buyable with their world-coin price or waiting for the size before) under the Back button and
  the world-coin balance; a size button chooses (`GameState.worlds.choose`, saved per account,
  then home) or buys (`GameState.worlds.buy`, a celebration or "Need N more world coins"). The info screen's
  **Show FPS (play-test)** switch sets `GameState.show_fps` (not saved).
- **Screens:** the autoload `Screens` (`scenes/autoload/screens.gd`) has one constant per screen
  path (`HOME`, `ARENA`, `MATCH`, `RESULT`, `FIGHTERS`, `FIGHTER`, `INFO`, `SHOP`, `SETTINGS`, `FRIENDS`, `LOBBY`, `GUEST`, and the hack screens),
  `go_to(path)` and `go_home()`. There is no scene stack: every Back goes home.
- **Back:** `scenes/ui/back_button.tscn` (`BackButton`) is top-left on every screen except home
  and calls `Screens.go_home()`.
- **Session state:** the autoload `GameState` (`scenes/autoload/game_state.gd`) holds trophies,
  power levels, unlocked fighters, `owned_skins` (the keys of the bought skins, `Fighters.skin_key`; `owns_skin(fighter_id, skin_id)` applies `Hacks.is_skin_unlocked` with the active hacks), credits, the selected fighter and skins, `viewed_fighter`,
  `entrance_played`, the active hacks (`active_hacks`) and when each turns off (`hack_until`: Unix
  seconds, `Hacks.FOREVER` for ever; `clock`, a Callable a test replaces for the time), the save
  `revision` this game last read or wrote, the cached `pictures`, the `start_code`
  of a `?hack=` link, `match_settings` (a `MatchSettings`, read at the start of
    each match; its `bot_level` and `bot_count` are the Settings choice and are saved, spec 11) and     `last_result` (`{outcome, place, fighter, skin, reward, credits}` of the last match, plus `team_size` and `room` since spec 14, 
    session only, set at its end; `reward` is the `Trophies.reward` dictionary, `credits` the amount earned). It starts from `SampleProgress` at every game start; `load_saved()` lays the saved
  progress and hacks over it, and the progress is saved with `save()` (see *Saved progress*).
  `award_trophies(fighter_id, outcome)` gives a fighter the trophies of a match and saves at
    once. **Buying (unlock-and-upgrade spec, D4, D5):** `unlock(fighter_id)` and `upgrade(fighter_id)`
    return `{ok, reason, missing, cost}` (the `Economy.try_*` answer, plus the reasons `unknown`,
    `unlocked` and `locked` for a call that makes no sense; a refused call changes nothing); they
    spend with `Hacks.spend` (free, credits unchanged, with unlimited credits), change `unlocked` or
    `power_levels`, save at once and emit `progress_changed`. `earn_credits(amount)` adds credits
    (never below 0; with unlimited credits the saved credits still grow behind the ∞), saves and
    emits `progress_changed`. `power_of(fighter_id)` is the level that counts, `Economy.power_of`
    of the saved level and the active hacks. **Skins (spec 10, D5–D7, D13):** `buy_skin(fighter_id,
    skin_id)` returns `{ok, reason, missing, cost}` like `unlock` (the reasons `unknown`, `owned`,
    `locked` — the fighter is locked — and the credits reason; a refused call changes nothing); it
    charges `skin_price` (the daily price for the skin of the day, else `Shop.price`) with
    `Hacks.spend`, appends the key to `owned_skins`, saves at once and emits `progress_changed`.
    `skin_of_the_day()` is `Shop.skin_of_the_day` for the local day (`Shop.day_number` of the clock
    and `utc_offset_minutes`, which a test sets) and keeps the day's pick in memory (not saved), so
    it stays the same all day also after it is bought. `_keep_usable_skins()` (like
    `_keep_usable_selection`) gives a fighter its Default skin again when its chosen skin is not
    owned, after `expire_hacks`, `reset_hacks`, `sync_from_store` and `load_saved`. `select(fighter_id, skin_id)`
  refuses a locked fighter, an unknown skin or a skin that is not owned. `activate_hack(id)` and `reset_hacks()` save at
  once; `redeem_code(text)` checks a code with `HackServer` and activates the hack, so a code
  accepted after Back still counts. `activate_hack` of a timed hack that is on starts a new 3 days.
  `expire_hacks()` turns off the hacks whose time has passed, `sync_from_store()` reads another
  tab's newer save, and `progress_changed` tells the screens that the hacks, the chosen fighter, the
    credits, the unlocked fighters or the power levels changed (a purchase, credits earned, a hack
    turning off, another tab's save; see *Saved progress*).
- **Server:** the autoload `HackServer` (`scenes/autoload/hack_server.gd`) has `redeem(code)` and
  `list_hacks()`, both `await`-able, on `HTTPRequest` with a timeout of 8 s. Each returns a
  `Dictionary` whose `status` is `ok`, `unknown` or `no_server` (see *Server, hack codes and
  rooms*). Tests replace the transport with `HackServer.fake_responder`.
- **Camera and QR codes:** `scenes/ui/qr_scanner.gd` (`QrScanner`) opens the back camera of the
  browser through `web/qr_scanner.js` and reports `scanned`, or `failed` with `not_web`,
  `no_camera`, `denied`, `needs_https` or `cancelled`; outside the browser it only reports
  `not_web`; `QrScanner.can_scan()` is true only in the web export (`OS.has_feature("web")`), so the
  scan button and its hint follow it. `scenes/ui/qr_image.gd` (`QrImage`) draws a `QrCode` as a black-on-white image with
  a quiet zone of 4 modules, 8 px per module.
- **Fighter in 3D:** `scenes/ui/fighter_stage.tscn` (`FighterStage`) shows one `FighterModel` in
  a sub-viewport with its own camera and lights; it keeps the fighter in view on a wide or a tall
  stage. **Reveal** (spec 09, C3, D23): a stage with a pedestal (home, the fighter screen, the
  result) plays `reveal()` whenever `show_fighter` shows another fighter or skin — the rig grows
  from 0.3 to its size with a small overshoot in `REVEAL_SECONDS` (0.45 s, on its own clock that
  moves at most 1/30 s per frame), a one-shot `CPUParticles3D` burst of 24 sparks and a soft
  halo quad behind the fighter in its rarity colour (`rarity_color()`) that flares and settles;
  home's entrance hides it while the fighter falls (`hide_reveal()`) and plays it without the pop
  at the landing; `finish_reveal()` ends it settled. The off-screen pictures build no reveal.
  **Showcase** (spec 09 M8, D39): after the reveal an animated picture fighter on a pedestal plays
  the 7 s timeline of `CutoutShowcase` (`scenes/cutout/cutout_showcase.gd`, static: `at(time)`
  gives the view, mirror, walk or shoot of the moment — idle front, a turn through the ring front,
  side, back, other side, walk steps on the spot, a side shot, idle); `step_showcase` applies it
  each frame, and the shot sends a `ShowcaseShot` (the projectile picture flying 1.5 m and fading)
  and a `ShotSparks` burst in the main colour. With `interactive` (the fighter screen) a press
  and drag turns the figure one view of the ring per 80 px and a press and release within 0.25 s
  and 10 px shoots, with the mouse and touch (emulated mouse events ignored); the loop starts again
  3 s after the last input.
  `scenes/ui/fighter_pictures.gd` (`FighterPictures`) renders each fighter once per game
  start into `GameState.pictures`, for the cards of the list (`ensure`), and each skin of the
  fighter on the fighter screen once (`ensure_skins`) for its skin buttons; a picture fighter's
  card picture is the author's `_card.png` itself, never rendered.
- **Toast:** `scenes/ui/hud_toast.gd` (`HudToast`, spec 09 V3, L5, D25) — a short message at the
  top centre of the arena's HUD on the dark `ChipPanel` backing (under the match's timer chip),
  shown `SHOW_SECONDS` (1.5 s) and faded, ignoring the mouse; the arena uses it for the camera
  view, the lighting preset and the saturation boost (`Arena.toast()`).
- **Small parts:** `scenes/ui/prestige_badge.tscn` (`PrestigeBadge`, hidden below 1000
  trophies), `scenes/ui/fighter_card.tscn` (`FighterCard`), `scenes/ui/skin_button.tscn`
  (`SkinButton`, with a lock and a price line for a skin that is not owned), `scenes/ui/shop_card.tscn`
  (`ShopCard`, spec 10: a skin of the Shop with its states and the Legendary glow). **Living cards** (spec 09 M10, D40): the `FighterCard` of an unlocked animated
  fighter builds a `FigureBox` with an outlined `Figure` (front frames,
  `scenes/ui/card_figure.gdshader`) and an oval shadow at the bottom right of its picture — 1.2 s
  idle with breathing, 1.6 s the front walk with a hop — and a `Sweep` over the picture
  (`scenes/ui/card_sweep.gdshader`, a band in the rarity colour every 4 s, each card later than
  the one before); it moves only while `is_on_screen()` (inside the list's visible part); a locked
  card stays grey without figure and sweep.

Screen sizes: the layouts use anchors and containers; `tests/test_screen_sizes.gd` checks every
screen at the five sizes.

**Minimum sizes (spec 04, D13):** the stretch of the 1280-wide base shrinks the layout to 0.30
on a phone in portrait. `game/ui_scale.gd` (`UiScale`) gives a content scale factor that keeps
the total scale at 0.6 or more, the autoload `UiScaler` sets it on the window when it opens or
is resized, and the layouts fit the smaller content area. On the screen every button is then at
least 44 px tall and every text at least 14 px; `test_screen_sizes.gd` checks both at the five
sizes.

## 3D models

There are no imported models (the only files are the font and the icons of the *UI
foundation*, and since spec 09 the picture fighters' pictures in `characters/`). **Toon look** (spec 09, D5): `scenes/toon/toon.gdshader` shades every part in
three clear bands (lit, mid, shadow) with a thin light rim, colour and glow as uniforms;
`scenes/toon/outline.gdshader` is its `next_pass`, an inverted hull (`cull_front`, unshaded, dark
navy) grown by a few millimetres and then by about 3 px on screen, so the outline keeps its width
on a 150 px card and in the arena. `ToonMaterials` (`scenes/toon/toon_materials.gd`) caches one
material per colour, glow and outline choice, shared by the fighters, the canyon, Glimmer Isles and the worlds of `WorldBuilder` (through `WorldLooks`)
(also on `MultiMeshInstance3D`s), and makes the transparent see-through copies;
`ToonMaterials.from_material(material, outlined)` (spec 09 D46) makes the shared toon material of
one of the palette pack's materials — its colour, and its emission at a quarter of the pack's
energy (`PACK_GLOW_SHARE`) as the glow. The canyon (sand floor, rock walls, cacti,
decoration), the dummies, the shots and the effects are built in code from Godot's primitive
meshes (box, cylinder, sphere, capsule) and plain materials: the canyon by `Canyon` from
`ArenaLayout` at `_ready` (a `MultiMeshInstance3D` for the sand tiles, the shared cel-shaded
`ToonMaterials` with the dark outline on walls, boulders, cacti and props — spec 09 —, a
sun with shadows), the dummies by `TargetDummy`, the shots by `Shot`, the dust, flash and sparks
by `ArenaEffects` (`CPUParticles3D`, no `GPUParticles3D`). Glimmer Isles (spec 09 W, D13; it is the world **Sky Islands** in Small since spec 18) has its
own props, built the same way: `GlimmerProp` (`scenes/worlds/glimmer_isles/props/glimmer_prop.gd`,
`@tool`) builds a crystal cluster, glow fern, small mushroom, giant mushroom or floating island
chunk as soon as its `kind` is set, each part a direct `MeshInstance3D` without scale; the five
`props/<kind>.tscn` are what ProtonScatter places in `scatter_source.tscn` (one `ProtonScatter`
per kind with fixed seeds: crystals on a grid inside every crystal-ridge rectangle, crystals on the
north, west and east border, ferns and small mushrooms on a grid inside every fern patch, one prop
per decoration spot, giant mushrooms on the rim and island chunks around and below; negative boxes
around the start points). The source scene is an editor file only: the game never loads it and the
export leaves it out. `tools/bake_world.ps1` runs `tools/bake_world.gd` (headless): it rebuilds
every scatter on the main thread with its seed, reads the places from each scatter's transform
list and writes `baked.tscn` — one plain `MultiMeshInstance3D` per prop part, without any script
or addon reference, the places and the part's colours as metadata (a headless run has no renderer
to keep MultiMesh transforms). `GlimmerIsles` (`scenes/worlds/glimmer_isles/glimmer_isles.gd`)
builds the tiled teal-lavender ground with a path of glowing stones, the violet rock border, low
rock plinths under the crystal ridges, the fern-patch ground, the island's rim and rocky
underside, a starry-violet gradient sky (`ProceduralSkyMaterial`) and lavender ambient light, and
loads `baked.tscn` (`load_baked`: fills each MultiMesh and puts the shared `ToonMaterials` on it).
**Overtime** (spec 11): `Canyon.break_cover(removed, effects)` and `GlimmerIsles.break_cover(removed, effects)` take what `ArenaLayout.remove_cover()` returned and break the world's cover apart with `CoverBreak` (`scenes/cover_break.gd`, static helpers): `free_bodies(walls)` frees every non-border `StaticBody3D` of `Walls` (the names that start with `Border` stay; their collision and mesh go together, and shots use physics rays, so they pass at once) and returns their centres, `hide_inside(instances, rects, margin)` sets every MultiMesh instance whose ground position lies inside a removed rect to zero scale (the canyon's stacked `Boulders` and cacti `CactusTrunks`, `CactusArms`, `CactusFlowers`, `CactusBlossoms`; Glimmer's baked crystal clusters, glow ferns and small mushrooms in `Baked`; it works on the node's `transforms` metadata, which a headless MultiMesh cannot be read back for, and writes the result back to the metadata and the MultiMesh, so the bake and the lists the worlds keep need no change), and `free_role(painted, role)` frees the meshes of one colour role (the ground patches) and returns the `_painted` list without them and without any freed one, so the colour switch (`C`) after overtime touches no freed node. The ground patches (`BushGround`, `FernGround`) are freed, a `DEBRIS` burst plays at the centre of each removed rect in the colour of that cover (`CanyonLooks` / `GlimmerLooks`), and the decoration spots (no collision) and the border stay.
**Colour roles and variations** (spec 09 P2–P6, H1–H4, D45–D49): no world surface has its colour
in the code that builds it. `GlimmerLooks` (`scenes/worlds/glimmer_isles/glimmer_looks.gd`,
static) has, per colour variation (`ColourVariations`), a table role → look (`albedo`, `glow`,
`glow_strength`, `jitter`, or a pack material by name) for the world's surfaces (`ground`,
`path`, `border`, `plinth`, `lagoon`, …), every prop part (`part_role(kind, part_index)`: a baked
MultiMesh finds its role from its `kind` and `part_index`, so `baked.tscn` was not re-baked) and
the decor; and per variation its own light (`light()`: the pack's environment with the
variation's sky, ambient and sun, or Original's gradient). **Original** is the look before the
palette, value for value (tests pin it); **Glimmer** uses only `GlimmerPalette` colours and the
pack's materials, with a lagoon (`flowing_water.gdshader`, the water material's colour) 14 m
under the island; **Lagoon** and **Glow night** likewise. `CanyonLooks` (`scenes/canyon_looks.gd`)
is the canyon's table with the same API (Original = Glimmer = the canyon before; Lagoon and Glow
night from the palette). `GlimmerIsles`, `GlimmerProp`, `GlimmerDecor`, `Canyon` and
`CanyonDecor` keep the role of every mesh they colour (and each MultiMesh instance's colour
recipe), so `apply_variation(id)` repaints a built world in place. The pack's light:
`WorldLighting.use_pack_light` copies `glimmer_isles_lighting.tscn`'s environment (never the
`.tres` itself) and its sun into the arena, the fill light folded into the ambient light (the toon
bands do not show an omni light); `WorldLighting.remember` / `restore` start every switch from the
arena's own light, and in **Classic** a world's own glow and colour balance stay as built (never
fog: Classic is the look before the palette, D59); Bright day shows the pack's sky in Glimmer (D58).
The fighter is `fighter.tscn` with its
`FighterModel` on the `Model` node (the same figure as in the fighter screen). Fighters are built the same way by
`FighterModel` (`scenes/fighter_model.tscn` + `.gd`): the six fighters with their own shapes and
idea parts (named nodes, e.g. Luna's `RayGun`), and the 14 skins in `FighterModel.LOOKS`. The four
Legendary skins add a halo and sparkles (`LegendaryGlow`). The idle animation (breathing, sway,
flicker) can be switched off for still pictures. `FighterModel` also has the run and attack
animations (D6): `running` switches the idle to a run (a bounce, a forward lean, a faster head
bob) and `play_attack()` runs a 0.25 s recoil on top of it (`attack_left`). In a bush
(`set_see_through`, D11) the fighter's materials are swapped for alpha copies (alpha 0.45); the
Compatibility renderer does not show `GeometryInstance3D.transparency`, as the screenshots
showed. Like the Svelte game's `ui/src/lib/models/`, but in code.

**Drawn fighters** (spec 09 A, D14): a fighter drawn by a child is an entry in `Fighters.LIST`
with `"drawn": true` (unlocked, one `default` skin, rarity and `SampleProgress` numbers copied
from the fighter it plays like, named in `"plays_like"`) and a look file
`scenes/drawn/<id>_model.gd` (`LOOKS` per skin, the `IDEA_PARTS` that make the drawing
recognisable and a static `build(model, look)`), registered in `DrawnFighters`
(`scenes/drawn/drawn_fighters.gd`).
`FighterModel.setup` asks `DrawnFighters` first; the look file builds onto the model's rig, body
and head (`get_rig`, `get_body`, `get_head`) with `FighterModel`'s public building blocks
(`part`, `group`, `eyes`, `flicker`, `sphere`, `capsule`, `cone`, `cylinder`, `box`, `torus`)
and `ToonMaterials`, so the idle, run and attack animations and the see-through work unchanged.
The first is **Beatbolt** (`beatbolt_model.gd`, Mattia's drawing). **Beatbolt2**
(`beatbolt2_model.gd`, spec 09 E, D53) is Echo rebuilt from shapes: parts placed by pixels of
Echo's front frame (`_px`), colours sampled from the frames, the named idea parts `SpikyHair`,
`MagentaLock`, `Headphones`, `ShoulderPads`, `ArmCannon` and `NeonSoles`; the legs and the free
arm are groups that turn at the hips and the shoulder. A look file may have a static
`animate(model, time, state)`: `DrawnFighters.animate` calls it and `FighterModel.animate` forwards
one call to it at its end, after the shapes' idle, run and recoil (`state`: `running`, `attack`) —
Beatbolt2's stride and his cannon raised for a shot. After building, `_merge` joins the parts of
one material in each group into one `ArrayMesh` (normals by the inverse transpose) and only the
outlined parts cast a shadow, so his 99 shapes draw as 42 meshes (four of him within L8, E7).
Adding or removing one touches
only these places; the tests check every drawn fighter without naming it. The workflow:
[drawing_to_fighter.md](drawing_to_fighter.md) (also how Beatbolt2 was made from Echo's
pictures); a workflow with image and 3D tools (Google Flow →
Meshy → Claude, a GLB with a skeleton, its fit limits and credits) is recommended in
[drawing_tools.md](drawing_tools.md) — no generated model is in the game yet.

**Shape fighters** (spec 13, D5): **Coco**, **Sparky**, **Sir Clank** and **Kira** are rows 7–10 of
`Fighters.LIST` with `"shapes": true` (locked at the start, Default plus one Epic, Mythic or
Legendary skin, a `"type"` of their own) and a look file `scenes/shapes/<id>_model.gd` (`LOOKS` per
skin, `IDEA_PARTS` and a static `build(model, look)`, the same shape as a drawn fighter's), registered
in `ShapeFighters` (`scenes/shapes/shape_fighters.gd`). `FighterModel.setup` asks it after
`DrawnFighters` and `CutoutFighters`; a look with a `halo` colour gets the shared Legendary glow. They
are built from primitive meshes with `ToonMaterials`, original ideas with no imported file.

**Picture fighters** (spec 09 C and M, D21, D36–D38): **Flarekid**, **Echo** and **MagMax** are
rows in `Fighters.LIST` with `"cutout": true` (unlocked, one `default` skin, playing like Blaze,
Luna and Rocko) and rows in the frame table `CutoutFighters` (`scenes/cutout/cutout_fighters.gd`):
the card picture (preloaded), the paths of the delivered `SpriteFrames` (`*_frames.tres`: `idle_`,
`walk_`, `shoot_` × `down` = front, `up` = back, `side` = looking right) and of the projectile
picture — both **loaded on first use** (`sprite_frames()`, `frame()`, `projectile()`) and kept in
a static cache (`is_loaded()`), so only the fighters in use are in memory —, the figure's height
(`figure_height`), the frames' feet point and top (`feet`, `top`; `picture_size()` sizes the quad
to the frame's aspect), the main colour and per view the shoot frame's `muzzle`. `FighterModel.setup`
asks `CutoutFighters` after `DrawnFighters`; `CutoutFighters.build` puts one `QuadMesh` into the
model's body with a `ShaderMaterial` of `scenes/toon/cutout.gdshader`: the quad turns to the
camera in the vertex shader and shrinks around its feet with part of the camera's foreshortening
(`FORESHORTEN`), alpha-blended and unshaded, with a dark outline found from the picture's alpha at
`ToonMaterials.OUTLINE_PIXELS` screen pixels, and the uniforms `flash` (white), `fade` (see-through
and knock-out), `flip` (mirror), `tip` (knock-out) and `saturation`; the rig's shadow becomes a
soft round blob. **In play** `CutoutAnimator` (`scenes/cutout/cutout_animator.gd`, owned by
`FighterModel`, reached with `cutout_animator()`) chooses the frame: `view_for(direction)` gives
`side` when the screen direction is mostly left or right (mirrored for left), else `up` (the back)
going up the screen and `down` (the front) going down; `face()` keeps the last view while the
fighter stands (the front at the start); walking plays the view's walk loop (walk 1, idle, walk 2,
idle) at `clamp(8 · speed / 5, 6, 10)` frames a second with a 0.05 m hop; `play_shoot(direction)`
shows the shot's view's shoot frame for `SHOOT_SECONDS` (0.25 s); it also sets the material's
frame and mirror, the hit flash and the knock-out. `Fighter.face(direction)` hands it the input
(and the aim), `Arena.fire_from` calls `model.play_shoot(direction)` for the player and the bots.
The directions are on the screen: `Arena.to_screen` and `Fighter.screen_direction` turn them by
the camera's yaw (spec 09 D50), so up on the screen shows the back in all eight views, also the
turned ones (`test_more_views.gd`; the four views that look north in
`test_up_on_the_screen_shows_the_back_in_the_four_views_that_look_north`). `CutoutMotion`
(`scenes/cutout/cutout_motion.gd`, static) adds what is not a frame: `pose(time)` — breathing and
bob standing —, the muzzle star at the shoot frame's muzzle (`build_muzzle_flash`,
`place_muzzle_flash`), the white flash and the tip-and-fade knock-out. The health bar and the
damage numbers over a picture fighter follow the figure's top on screen
(`CutoutFighters.top_offset`: along the camera's up, so they stay over the picture in every
view). Their **shots** are their projectile pictures (`Shot.launch(…, picture)`, *Screens*). How
they work and how to add one from a delivery:
[Picture fighters](drawing_to_fighter.md#picture-fighters-flarekid-echo-magmax).
**Brighter worlds** (spec 09 L1, L2, D26): the palettes of `Canyon`, `GlimmerIsles` and
`GlimmerProp` are warmer and more saturated (the floors stay the least saturated surfaces), and
each world has moving decoration without colliders — `CanyonDecor` and `GlimmerDecor` (see
*Screens*), the canyon's cactus blossoms as one more `MultiMeshInstance3D`. The light on top is a
`LightPresets` preset applied by `WorldLighting`.

**Created, newer and shiny fighters (spec 15).** *The created fighter's model* (D17): `CreatedModel`
(`scenes/shapes/created_model.gd`, `build(model, look)`) builds a fighter from its look in the
shape-fighter style out of `FighterModel`'s blocks and the shared `ToonMaterials`: 3 head shapes
(round, square, tall with ears: group `HeadShape`) × 3 body shapes (round, blocky, bell:
`BodyShape`) × the accessory of each of the 5 types (`Accessory`: Tank plates, Sharpshooter scope,
Speedy boots with a fin, Thrower ball bag, Spreader two small cannons) × two colours (main = body
and accessory, second = head and trim); 90 combinations of 15–70 meshes, original designs, nothing
imported. It is not in `ShapeFighters.MODELS`: `FighterModel.setup` asks
`CreatedFighters.is_created_id` first, and `CreatedModel.look_for(id, skin)` takes the look from the
skin when it is a look code (a friend's fighter, the lobby picture) and from the account's row when
the skin is `default` (the player's own) or one of the row's own skin ids (`s1`…`s5`, spec 17), so both give the same model; since spec 17 the model draws heads 3–4 (Antenna, Cone), bodies 3–4 (Barrel, Robot), hands 1–2 (Fists, Claws) and legs 1–2 (Springs, Wheels) from the same blocks, part 0 of each kind is what was drawn before, and only a look code that a version refuses falls back to Blaze. *Shine* (D22): `toon.gdshader` has a
`shine_strength` uniform (a small hard-edged highlight, off at 0) and `ToonMaterials.toon(…,
shine)` an optional last parameter (0 = the same key and material as before). *Idle hook*:
`ShapeFighters.animate(fighter_id, model, time, state)` is called by `FighterModel.animate` and
calls the optional `animate` of a model file (like `DrawnFighters.animate`); each new model has a
constant `MOVING` (the groups that turn, bob or scale on their own: Marina's `Board`, `Wave`,
`Splash`, `Ponytail`; Drako's `WingLeft`, `WingRight`, `Tail`, `Flame`; Spectra's `Cards`, `Cape`,
`Hat`, `Tail`; Mecha Max's `ArmLeft`, `ArmRight`, `Antenna`, `Lights`, `Kid`; Zeus Jr.'s `Clouds`,
`Bolts`, `Cape`, `Sparks`). *The five new fighters* (D21): `marina_model.gd`, `drako_model.gd`,
`spectra_model.gd`, `mecha_model.gd` and `zeus_model.gd`, in `ShapeFighters.MODELS`. *Skins* (D25):
`SkinExtras` (`scenes/shapes/skin_extras.gd`) is one shared builder of 14 extra parts (crown,
headband, shades, horns, antenna, flower, halo ring, eye patch on the head; wings, cape, scarf,
backpack, star badge, ribbon on the body), each a group `Extra` of 3–8 toon shapes; a look with
`"extra": "<id>"` (placed by `extra_at`, `extra_r`, `extra_d`, coloured by `extra_color`,
`extra_trim`, `extra_glow`) gets it, and `FighterModel.setup` adds it after the fighter is built for
every kind of fighter, so the six `_build_*` functions did not change. The colour tables of the six
originals' new skins are in `OriginalSkins` (`FighterModel.gd` is at 997 of gdlint's 1000 lines) and
`ShapeFighters.looks()` lays a new skin's table over the fighter's Default look (a skin names only
what differs). Legendary skins have a `halo`. The five drawn or picture fighters keep Default only.
*Comparison list* (D23; printed by `tests/test_new_fighters_detail.gd`, headless runs cannot take
screenshots, so the author compares the fighters by eye in the game):

| Fighter | Meshes | × the largest older fighter (38) | Shiny or glowing parts | Moving groups | Materials |
|---------|--------|----------|--------|--------|--------|
| Marina | 99 | 2.6 | 56 | 4 | 20 |
| Drako | 99 | 2.6 | 65 | 4 | 16 |
| Spectra | 92 | 2.4 | 70 | 4 | 20 |
| Mecha Max | 96 | 2.5 | 68 | 5 | 20 |
| Zeus Jr. | 97 | 2.6 | 75 | 4 | 18 |

The budget (D24, S17): at least 2 × the largest older fighter's meshes (S16) and at most 3 × (114, `MAX_MESHES`) per
new fighter, at most 24 distinct materials, no node allocated while `animate` runs, and the worst
match — 9 fighters (`RoomMatch.MAX_FIGHTERS`) all new — at most 1026 meshes in all (869 measured). A
match with every new type also runs in `BotMatchSim`. Smoothness on a real iPad is the author's
check at Review. `FighterPictures` renders the Shop's 57 pictures in batches of 12 stages
(`BATCH`, `batches(pairs, size)`) so a phone is not asked for 57 off-screen stages in one frame.

If a later spec imports art, it goes to `assets/` with its licence written in
[LICENSES.md](../LICENSES.md) (the packs of the Python + Svelte game, Quaternius and Kenney,
are CC0). No Supercell art, names or logos are used (S7).

## Physics layers (D13)

The layers are named in `project.godot`: 1 `world` (floor, walls, rocks), 2 `fighter`, 3
`targets` (the dummies). The fighter is on layer 2 and its mask is world + targets (5), so it
cannot walk through a wall, a rock or a dummy; fighters do not block each other. A shot
(`Shot.COLLISION_MASK`, world + fighter + targets, 7) casts a ray from its last to its next
position every physics frame, so a thin wall is never missed at 16 m/s (D8); it hits fighters
too, and `Shot.launch` takes the shooter, whose RID is excluded from every ray, so a fighter never
hits itself (spec 07, D6). A Super shot (spec 12 D6) leaves out the world layer (`Shot.THROUGH_WALLS_MASK`, 0b110: fighters and targets only), so rocks and walls do not stop it, but it still stops at the first fighter or dummy it hits. The dummies are on layer 3 and do not look for anything (mask 0).

## Saved progress (*done: specs 05, 08 and 16, buying in Unlock and Upgrade, owned skins in spec 10, the Settings choice in spec 11, accounts, created fighters and the language in spec 15, and world coins, bought worlds and the world choice in spec 18*)

**Accounts, version 4 (spec 15, D6–D11).** Up to five accounts share one device, and the save is
one JSON text with all of them, `{"version": 4, "revision": n, "current": "<id>", "accounts":
[{"id", "name", "language", "hacks": [{"id", "until"}], "progress": {...}}]}` (`AccountsData`).
It lives under its own key, so the old store is never touched: the page's `localStorage` item
`hack_star_accounts` in the web export, the file `user://hack_star_accounts.json`
(`GameState.save_path`) elsewhere. **Migration (S5):** when there is no accounts save, `GameState`
reads the old store (`hack_star_save` / `GameState.legacy_save_path`, format version 1–3, below)
with the unchanged `SaveData` once, makes it the account `a1` "Player 1" with the browser's
language and writes version 4 at the next save; the old item or file is never changed or deleted, so
an older build that is still open keeps its own save. A device with no save at all starts as
Player 1 with the sample progress. The ids are `a1` and then `a<unix seconds>`. Accounts are checked
when read (at most 5, unique non-empty names of at most 16 characters ignoring case, a known
language or English, hacks and progress with the checks below); a newer or broken file gives no
accounts and the old store is read instead. The progress of an account is the dictionary below
plus `created`, its created fighters (`{"id", "name", "look": {"type", "main", "second", "head",
"body", "hands", "legs"}, "skins": [], "rev": n}`, ids `custom` … `custom-15`; `CreatedFighters.read`
checks every row; trophies, power level and chosen skin of a created fighter are in the ordinary
fields under its id). The hacks belong to the account that entered them.
**`GameState` stays the flat working copy of the current account** (`trophies`, `credits`, … and
the public variables `accounts`, `current_account`, `language`, `created`, `legacy_save_path`,
`replace_on_save`; private `_fold`, `_apply_account`, `_clear_progress`; it keeps 20 public
methods): `save()` folds the working fields into the current account's entry. The **account
operations are in the autoload `Profile`** (`add_account`, `rename_account`, `switch_to` — save,
load, save again so the file's `current` is the new one; it emits `progress_changed`,
`account_changed` and, when the language differs, `language_changed` —, `reset_current`,
`set_language`, `create_fighter`, `change_fighter`; the last two call `GameState.save()` first, so
another tab's fighters and payments are merged in before the rule runs). **Reset (S6, D11)** puts
the current account back to the start with `Progress.reset` (0 credits, 0 trophies, power 1, only
the start fighters, no bought skins, Default skins, Blaze chosen) and keeps the name, the language,
the hacks, the Settings choice and the created fighters (0 trophies, power 1); it puts the account
id into `GameState.replace_on_save`, so the next `save()` writes this tab's progress of that
account **without merging** (a union would bring back what the reset took away) and empties the
list; other accounts are never touched. **Across tabs (D9)**: `save()` merges the stored book when
its revision is newer: accounts only in the store join (while there are at most 5), the progress of
an account by `Progress.merge` (unions of `unlocked` and `owned_skins`, the higher trophies and
power levels, created fighters by id with the higher `rev`, hacks unioned with the later end),
while the name, the language, the chosen fighter and skins and the Settings choice stay this tab's;
**credits are merged by their change**, `max(0, stored + (credits − credits_base))`, where
`credits_base` is the credit count this tab last read or wrote (private to `GameState`), so a
payment for a created fighter in one tab is not given back by another and earnings in both tabs add
up. `sync_from_store()` adopts the accounts and names of other tabs and lays the stored progress and
hacks over the current account, but never switches this tab's account. Known limits: a name or
language changed in a tab that has not synced is overwritten by an unsynced tab, and two tabs that
add an account in the same second get the same id and one is merged into the other. The rest of
this section describes the progress fields and the old format that is still read.

**World fields (spec 18, S19–S21, D8, D9, D18).** Save format 4 keeps its version number: each
account's progress has six optional fields, written and checked by `WorldSave` — `world_coins`
(whole number ≥ 0), `steps_paid` (the **highest** 500-trophy step already paid, so a step pays once
even when the total falls and rises again), `unlocked_worlds` (`{world_id: highest bought size
index 0–2}`, only what was bought: the three free worlds are implied at Small), `world` and
`world_size` (the choice) and `used_codes` (`{CODE: used-at Unix seconds}`). An older build ignores
them and an older save without them still reads: a missing field gives the start (0 coins, only the
free worlds, Canyon Small, no code used), and the coins for the steps the saved trophies had
already reached are given **once** (`WorldSave.read`, `legacy_coins`). Unknown worlds, sizes out
of range, wrong types and negative numbers are dropped, and a chosen world or size that is not
unlocked becomes Canyon Small. They live in `GameState.worlds` (`WorldAccount`; `GameState` is at
gdlint's limit of 20 public methods, so it has no new method for them): `GameState.save()` writes
`worlds.fields()` into the account's progress and `_lay_over` reads them back with `load_fields`;
`GameState.award_trophies` calls `worlds.earn_for` before it saves and `GameState.redeem_code`
tries `WorldCoinCodes.find` first, so a world-coin code works with the server down and only an
unknown code goes to `HackServer`. **Across tabs** `WorldSave.merge` takes the coins by their change
(`stored + local − coins_base`, never below 0, like the credits), the higher paid steps and
unlocked sizes and the later used-at dates; the choice stays this tab's. A **reset** puts the
fields back to `WorldSave.reset()` (no coins, no bought world, Canyon Small, every code usable
again). Credits and hacks never touch these fields (S10).

The old save file is one JSON text, `{"version": 3, "revision": n, "hacks": [{"id", "until"}, ...],
"progress": {...}}` (spec 16, D1; version 2 of spec 08 and version 1 of spec 05 are migrated).
`until` is the Unix time in seconds when a hack turns off, `0` (`Hacks.FOREVER`) for a hack that
never does; `revision` counts the saves of all tabs. The progress: `trophies` and `power_levels`
per fighter, `unlocked` fighters, `credits`, `selected_fighter` and `selected_skins` per fighter, and
`owned_skins` (spec 10, D4: the keys `"<fighter_id>:<skin_id>"` of the bought non-default skins; an
optional field, so the version stays 3 and an older build only ignores it; a progress without it —
every file from before spec 10 — gets the skins it had chosen as owned, once, in `SaveData`).
`settings` (spec 11, D6, D7) is the Settings choice, `{"bot_level": String, "bot_count": int}`; it is
optional too (the version stays 3, an older build ignores it, an old file gives Easy and 3 bots) and
every field is checked when read. `GameState.save()` writes it from `MatchSettings.chosen()` and
`_lay_over` (load and `sync_from_store`) applies it with `MatchSettings.apply_chosen`; `GameState`
has no new public method for it (gdlint's limit of 20).
It is read and written by **the autoload `GameState`** only (`save_path`, `load_saved`, `save`,
`sync_from_store`), so no screen touches the store; the format is in `AccountsData` (and `SaveData` for the progress fields and the old format) and the place is in
`SaveStore`. `SaveStore` (`game/save_store.gd`) has two places. On the desktop and in the tests it
is the file `user://hack_star_accounts.json` (`save_path`; on Windows it is in
`%APPDATA%\Godot\app_userdata\Hack star\`). In the web export it is the page's `localStorage`
under the key `hack_star_accounts` (`SaveStore.ACCOUNTS_KEY`; the old save's key is `hack_star_save`, `SaveStore.WEB_KEY`): every tab of the same address reads and
writes the same item, where Godot's `user://` on the web would be a copy made when each tab
started. A web start with no `localStorage` item copies an old `user://` file into it once and
leaves that file. Nothing is shared between devices or browsers, and there is no login. **Rooms (spec 14, D16, D18):** every device saves only its own player's result, with its own settings, through `MatchRewards.give` (`award_trophies` and `earn_credits`); trophies, credits, hacks and unlocked fighters are never sent over the network, a friend's win never changes the host's save, and nothing about a room (the code, the members, the match) is saved.

**Versions:** a version 3 file gives its hacks with their end times; a version 2 file (spec 08)
gives its progress and its hacks, and each of its hacks gets 3 days from the first start of this
version (`until_for`), so codes active when this version first opens get their 3 days from that
moment; a version 1 file gives its hacks the same way and the sample progress. A newer or broken
file gives no hacks and the sample progress rather than a wrong one. Every field is checked when
it is read (known ids, whole numbers, values in range, `until` not further than the duration
from now); a wrong one is left out and the sample progress fills it.

**Across tabs, hacks (D6, D7; the per-account merge, the credits rule and the reset are described under *Accounts, version 4* above):** `GameState.save()` first reads the store; a stored revision newer than
the one this game last read or wrote is merged in (`AccountsData.merge`): hacks are the union with the later
end (expired ones left out), `unlocked` and `owned_skins` are the union, trophies and power levels are the higher per
fighter; credits are merged by their change, and the chosen fighter and skins and the Settings choice stay this tab's. Then it writes with `revision` + 1
and emits `progress_changed` when a merge happened. `sync_from_store()` lays a newer stored save
over the tab (`_lay_over`), keeps the chosen fighter usable and turns expired hacks off; it runs
when the game gets the focus (`NOTIFICATION_APPLICATION_FOCUS_IN`) and, on the web, when the page
becomes `visible` (`visibilitychange`), so a tab that comes back to the front shows the others'
changes without reloading. Screens that show hacks, the chosen fighter, the trophies or the power
levels connect to `progress_changed`. **Known limitation (spec 16, D9):** because hacks merge as a
union, a hack turned off in one tab can return when another tab that has not synced saves; there
is no per-hack removal marker.

**Skins of created fighters and the device block (spec 17, D7, D11, D12).** A created entry's `skins` is now a list of up to five `{"id": "s1".."s5", "look": {main, second, head, body, hands, legs}}` (no type, no name; `CreatedSkins.read`); making, changing or deleting a skin raises the entry's `rev`, so tabs merge the list with the entry (the higher `rev` wins). The save has an optional top-level **`"device": {"music": {"on": true, "track": ""}, "developer": false, "rev": 0}`** (`DeviceSettings`), still **version 4** (an older build ignores it and drops it at its next save): it belongs to the device, not to an account, so a switch or a reset of an account keeps it, a save without it gives music on and developer mode off, and two tabs keep the block with the higher `rev`. **Blocked saves:** `SaveStore._set_item` writes through a small JavaScript helper (`window.hackStarSave`, a `try` around `localStorage.setItem`) and returns false when the browser refuses (private browsing, a full quota); `GameState.save()` keeps the result in `save_blocked` and emits `save_failed` once per failed save, and `SaveGuard` shows its notice once per visit (see *Layout*). In the web export `SaveGuard` also asks `navigator.storage.persist()` once, so the browser keeps the data. Everything is saved when it is changed; an unfinished match gives nothing and is not resumed.

**Hacks turning off:** `expire_hacks()` runs at each load, at every sync and every 30 s
(`EXPIRY_CHECK_SECONDS`, a timer of `GameState`). A hack whose `until` has passed is removed,
the save is written and `progress_changed` is emitted. Only the hacks go: nothing that was gained
or chosen is removed (spec 16, S19). `_keep_usable_selection()` then chooses another unlocked
fighter (the sample fighter, else the first unlocked one) when the chosen one is locked again
(S22), and `_keep_usable_skins()` gives a fighter its Default skin when its chosen skin is not
owned any more (a skin worn only under OPENSESAME; a bought skin stays, spec 10 S13); `reset_hacks()` does the same when all hacks are turned off. A running match keeps the
fighter and skin it started with (`MatchArena._player_fighter`), and gives them its trophies.

Credits, unlocked fighters and power levels change with play (unlock-and-upgrade spec) and are
saved at once: a match adds its credits next to its trophies (`earn_credits`, `award_trophies`),
and the fighter screen buys with `unlock` and `upgrade`, the Shop and the fighter screen with `buy_skin`; each is one `save()` and a
`progress_changed`. A fighter unlocked or a level bought while a hack was on is saved like any
other: `expire_hacks` and `reset_hacks` change hacks only, so it stays after the hack ends. The
saved level is never lowered when the power-22 limit goes away; the level that counts is
`min(saved level, Hacks.max_power)` (`Economy.power_of`), so a level above 11 is kept and counts as
11 until power 22 is on again. Credits are saved as the real number even while unlimited credits
shows ∞; resetting the hacks shows them again.

## Server, hack codes and rooms (*hack codes: done, spec 05 and `creator` in spec 15; rooms: done, spec 14, created fighters in spec 15*)

Rooms and hack codes come from the **existing FastAPI server** in `server/` (S15), unchanged
and with no Godot-only endpoint, so the Godot game and the Svelte game share the same codes
and rooms. The Godot game calls it with `HTTPRequest` (`HackServer`) and, for rooms, `WebSocketPeer`:

| Call | What | Spec |
|------|------|------|
| `GET /api/hacks` | The hack codes (for the QR page, `HackServer.list_hacks`; since spec 15 only after the QR password, `QrPassword`) | 05, 15 |
| `POST /api/hacks/redeem` with `{"code": "…"}` | The hack for a code (any case, spaces trimmed), or 404 "Unknown code" (`HackServer.redeem`); a hack id the game does not know is "unknown" too; `hypercharge` is known since spec 12 and `creator` since spec 15 (the game shows its own, translated name and description, never the server's text) | 05, 15 |
| WebSocket `/api/rooms` | Rooms with up to 2 friends: the messages `create`, `join`, `start`, `state`, `lobby` and `input` from the client; `room`, `left`, `closed` and `error` from the server (`server/src/hack_star_server/rooms.py`); the protocol is below | 14 |

**World-coin codes (spec 18, D11).** They are not in this table and not on the server: the ten
codes, their amounts and the 30 days are in `game/world_coin_codes.gd` (`WorldCoinCodes`), which
`GameState.redeem_code` asks before `HackServer`; the server's `GET /api/hacks` list and
`rooms.py` did not change for spec 18. The QR page prints them next to the server's codes (after
the password, spec 15).

**Rooms (spec 14).** The server stays **unchanged**: it only keeps rooms and passes text messages, and never looks at the match. The Godot game reaches it through `RoomClient` and the production `WebSocketTransport` (`WebSocketPeer`, text only, 256 KB buffers, one connection to `RoomLink.socket_url(HackServer.base_url())`, i.e. `ws(s)://<the page's address>/api/rooms`; the transport interface exists so tests run without a network).

- **Messages (D2).** A socket's first message is `{"type":"create","member":M}` (new room, slot 0, the host) or `{"type":"join","code":"ABCD","member":M}` (any case; the first free slot, 1 or 2); anything else gets `not-in-room`. `M` is `{fighter, skin, power, hyper}`. The server answers every member on each join and leave with `{"type":"room","code","you","started","members":[…]}`. Errors: `no-room`, `full`, `started`, `bad-member`, `too-many-rooms`, `too-big` (over 64 KB), `bad-message`, `not-in-room` (`RoomProtocol.error_text` words them). The host's `start`, `state` (relayed to the friends only) and `lobby` (marks the room not started, relayed, `room` again); a friend's only message is `input` (passed to the host with its `slot`, and only while the room is started); the server also sends `left` (a friend went) to the host and `closed` (the host went, the room is gone) to the friends.
- **Host-authoritative match (D3).** One device — the host's — runs the whole match (`MatchArena`: its fighter, the bots, the shots, damage, Supers, timer, overtime, result). A friend (`GuestArena`) simulates only its own fighter's walking, so it reacts at once, sends its position and its fire and Super presses, and shows the host's snapshots. A friend's shot is created by the host and appears about one snapshot (50 ms) later; its own fighter turns and flashes at once.
- **Fighter ids (D4; spec 15 D16).** The server accepts its 15 fighter ids (the ten of specs 13 and before and, already, `marina`, `drako`, `spectra`, `mecha` and `zeus`) and **created fighters**: the id `custom` … `custom-15`, a 16- or 18-character look code as the skin and a `name` (1–12) — so spec 15 needed **no server change**. **Skins (spec 17, D5, D10):** a created fighter's seat carries the look code of the **worn skin's full look** as its skin, so friends see the same parts, colours and skin; the 18-character code (hands and legs, heads and bodies up to 4) is already legal for the server's pattern, so spec 17 needed no server change either, and a previous version of the game refuses a code with new parts and shows Blaze instead of an error. The Godot game's five others (Beatbolt, Flarekid, Echo, MagMax, Beatbolt2) go as the stand-in `blaze` with the real `"<fighter>:<skin>"` as the skin (at most 20 characters), and the kind and the stats are worked out on each device from the id and the power. A friend's created fighter is built on each device from the look code (`CreatedModel`; `FighterModel.setup("custom…", skin)` builds from a look code when the skin is one and from the account's own row when the skin is `default`), so a friend's `custom` never clashes with the host's; bots are never created fighters; a created id with no valid look code or name is the Blaze stand-in.
- **Versions (D5; spec 18, D15).** The host's `state` messages carry `"v":1`; its `start` carries `"v":1` for Canyon Small (exactly what a previous version understands, so its players may join) and `"v":2` (`RoomProtocol.WORLDS_VERSION`, `start_version(world, size)`) for any other world or size, which a previous version refuses with its version text ("Update the game" now): a friend that gets another version, or a `start` that does not decode, shows "This room is from another version of the game. Update the game" and leaves. Rooms of the Godot and the Svelte game do not mix (same message names, other contents).
- **Start (D6; spec 18, D15).** `{"type":"start","v":1|2,"world","size","settings":{…},"fighters":[…]}`: the people first (slot 0, 1, 2), then the bots (no `slot`), `RoomMatch.fighter_count` = `max(bots + 1, people + 1)`, so there is always at least one bot. The bot level is the host's; the host's world and size are the friends' for the match, even when locked for them (`GuestArena._chosen_world()` reads them from `RoomClient.start_info`; the friend's own choice and wallet are never touched); a layout is never sent (every device generates it from the ids).
- **Snapshot (D7, D9).** `{"type":"state","v":1,"seq","m":{…},"f":[[x,z,facing,health,out,charge,hyper_charge,hyper_left,dash],…],"s":[[id,owner,x,z,dx,dz,speed,range,size,travelled],…]}` every 0.05 s (20 a second) and once at the end; the friend ignores a lower `seq` and draws everyone else 0.1 s behind the newest snapshot, between two snapshots (`SnapshotBuffer`), so motion is smooth at 60 frames per second. Nothing else is sent: a hit is a lower health, a knock-out `out`, a shot a new `id`.
- **Friend's input (D8).** `{"type":"input", …}`: `x`, `z`, `facing` every 0.05 s while the fight is on, `fire:[dx,dz]` and `super:[dx,dz]` at the press (ground directions), `quit:true` on leaving. The host (`RoomHost`) checks every number and keeps the position inside the arena (except while that fighter dashes); the rules, not the friend, decide the cool-down and the meter.
- **Leaving (D17).** A friend who leaves (or loses the connection) is taken over by a bot of the host's level on the team, with its place, health and meter; if all friends go the host plays on. If the host leaves, `RoomHostDriver` sends a last snapshot with a draw before it closes, and the friends show a draw (they get the draw's trophies and credits as usual).
- **Network (D19).** One connection per room, to the address the page came from; no other address is contacted, nothing leaves the Wi-Fi, no account; devices on another network cannot join.
- **Checks.** The default tests need no server: the `FakeRoomServer` in `tests/support/` models `rooms.py`. `tools/test_rooms_e2e.ps1` runs the same scenarios in `tests/e2e/e2e_rooms.gd` against the real server (see *Tests and checks*).

**Same address (D3).** The web export reaches the server at `/api` on the address the page came
from, as the Svelte game does through the Vite proxy (`ui/vite.config.ts`: `/api` goes to
`127.0.0.1:8180`, WebSockets included). That needs no CORS settings in the server and works
the same on an iPad over Wi-Fi. The local tool that serves `build/web/` and forwards `/api`
(HTTP and WebSocket) to the server is `tools/serve_web.ps1` (spec 05, D3): it runs
`tools/serve_web.py` on port 8060 with `-ApiUrl` (default `http://127.0.0.1:8180`, where
`cd server; uv run hack-star-server` listens); `-Https` serves a self-signed certificate
(`tools/make_cert.py`, kept in `build/cert/`) for the camera on an iPad. The server runs with
`uv` from the `server/` folder; its tests stay in `server/tests/`.

## Languages (*done — spec 15*)

The game speaks English, German, Swiss German (`gsw`, written as Zurich German), Spanish and
Italian (spec 15, D2–D5). **Mechanism:** not Godot's `tr()` and CSV/PO files, but a pure table in
`game/`, because rule scripts return text and a test can then check it with no scene, no import
step and no locale Godot may lack. `Languages` (`IDS`, `NAMES`, `from_locales`) says which
language a list of browser locales means; `Strings` (`use`, `t`, `count`, `in_language`) reads the
table of the current language (a static, like `ArenaLayout.use`), falls back to English and then to
the key, fills `{name}` placeholders and picks `key.one` / `key.other` for counts. The texts are one
file per **area** in `game/i18n/` (`common`, `accounts`, `creator`, `hacks`, `home`, `settings`,
`qr`, `types`, `fighters`, `shop`, `info`, `help`, `vocab`, `match`, `friends`, `toasts`, `saving`, `music`, `worlds`), each with
the five dictionaries `EN`, `DE`, `GSW`, `ES` and `IT`, registered in `Strings.AREAS`. A key is
`area.thing`; the Svelte dictionaries' words are reused where the English matches, the rest is
written for the project. **The language belongs to the account** (`GameState.language`, set when an
account is loaded, switched or changed; `Strings.use` follows it; `GameState.reset()` puts `en`
back, so the tests read English); a new account takes the browser's language
(`Profile.browser_locales()`: `navigator.languages` in the web export, `[OS.get_locale()]`
elsewhere, replaceable by a test). **Live switching:** `Profile.set_language` emits
`language_changed`; every screen with text has `_apply_texts()`, called in `_ready` and on that
signal, and never caches a translated string, so a switch repaints the open screen; the Info page
rebuilds its rows. **Not translated:** fighter names, skin names, the hack codes, the title "Hack
star", numbers and "C" (the 13 **world names and the three size names are translated**, spec 18, S22, D13: area `worlds`). Rule scripts that return text (`Hacks`, `ControlsHelp`,
`Vocabulary.list()`, `MatchSettings.summary`, `RoomProtocol.error_text`, `RoomMatch.lineup_text`,
`Shop`, `Match`, `CameraViews`, `LightPresets`, `ColourVariations`, `Accounts.problem_text`)
call `Strings`. **Layout:** a longer German or Italian text must not widen a screen, so the headers
are `ScreenHeader`s and the rows wrap or scroll; `tests/test_translated_*.gd` check the five sizes
in every language. **Tests (the ratchet):** `test_languages.gd` (the detection table),
`test_strings.gd` (every key in every language with the same placeholders, none empty, and every
character in the theme's font and the display font), `tests/test_no_hardcoded_text.gd` (scans
`scenes/**/*.tscn`, `scenes/**/*.gd` and `game/*.gd` for text literals; its `PENDING` list of files
that still had some shrank in Steps 20–23 and is **empty** now, so a literal in any file fails the
test — a name, a code or a number goes into its `ALLOWED` list with a reason),
`tests/support/text_audit.gd` (the visible texts of a screen) with `test_translated_screens.gd`,
`test_translated_fighters.gd` and `test_translated_matches.gd` (no English left in `de`, `gsw`,
`es` and `it`, a switch rewrites the open screen, five sizes) and
`test_new_screens_languages.gd` (the creator, the accounts panel and the list with the Create card
at five sizes in `en`, `de` and `gsw`). **How to add a text:** add the key to every dictionary of
its area in `game/i18n/<area>.gd` (the same placeholders), write `Strings.t("area.key")` in code,
set it in `_apply_texts()`. **How to add a language:** its id and name in `Languages`, one
dictionary in every area, a rule in `Languages.from_locales`. **Spec 17:** the areas `saving` (the blocked-save notice) and `music` (the Music block of Settings, developer mode, About and its credit headings, and the MIT text — the same English legal text in all five languages) and new keys in `creator` (the parts and the skins) and in `vocab` and `help` (Skin, Music, About, the creator's parts and skins). **Exempt:** the developer page and the request text are English only; their files are in `scenes/dev/` and `game/dev/`, which `test_no_hardcoded_text.gd` skips (`test_dev_folders.gd` checks what is in them).

## Art and licences

Everything in the game is original or has a free licence (S7). **Music (spec 17, S36):** the repository contains no music, no track list and no track name. Music is made for the project or uses a free licence (CC0 or CC BY with its version, credited in the game's About panel). Each developer keeps their own tracks and lists in the git-ignored `assets/music/` (`tracks.json` and the chosen `.mp3` files at the top, `dev/candidates.json` and `dev/files/` for the candidates; `dev/` has a `.gdignore`, so the candidates are never imported); the game reads `tracks.json`, the web export ships the chosen tracks and `tracks.json` of the computer that exports (`export_presets.cfg`: `include_filter` has `assets/music/tracks.json`, `exclude_filter` has `assets/music/dev/*`) and is silent when there is no folder. Whoever adds a track checks its licence on its source page and is responsible for it ([LICENSES.md](../LICENSES.md), [README](../README.md#music-and-the-developer-page)). The rest of the assets: Today: own work built in code
(fighters, the drawn fighter Beatbolt credited to the child, Beatbolt2 built in code after Echo's
pictures, the canyon, the Glimmer Isles props,
the toon and menu shaders, the icons drawn in code), the author's Glimmer Isles palette pack
(`scenes/glimmer_isles/`, made by the author, MIT), the pictures of Flarekid, Echo and MagMax
(`characters/blaze2/`, `characters/echo/`, `characters/magmax2/`: cards, 12 frames and a
projectile each, generated by the author with an AI image tool from Mattia's drawing or the
author's own idea, the tool and the origin per character to be confirmed by the author; the hero
pictures are kept but not exported), the display font Lilita One (SIL OFL 1.1,
with `assets/fonts/OFL.txt`), 14 Kenney *Game Icons* (CC0, with `assets/icons/License.txt`),
Godot's built-in default font for body text, GUT and ProtonScatter (editor tools, not exported)
and jsQR 1.4.0 (Apache-2.0, `web/jsQR.js`, copied into the web export for the camera scanner).
The font and icon pack versions are pinned in `tools/versions.json`, with their source and
SHA-256 in `LICENSES.md`. Every asset and
third-party part is listed in [LICENSES.md](../LICENSES.md); add a row there in the same Step
that adds an asset.

## Tests and checks

Tests are GUT 9.7.1 files in `tests/`: `test_movement.gd` checks `game/movement.gd` (also `follow`);
`test_combat.gd` checks the combat rules and `test_arena_layout.gd` the canyon layout (start,
dummies and bushes free of walls, `in_bush`); `test_world_layouts.gd` the worlds and the Glimmer
Isles layout (starts free and 4 m apart, every cover reachable on foot, `GameState.reset()` back to the canyon) and `test_chosen_world.gd`
the chosen world in Training and a match (`test_worlds_screen.gd` and `test_worlds_screen_sizes.gd` check the worlds screen);
`test_glimmer_props.gd` the props and `test_glimmer_isles.gd` the baked Glimmer Isles (no addon,
props in every ridge and patch, none on a start point, filled with toon materials in the game); `test_fighters.gd`, `test_prestige.gd`, `test_rarity.gd`, `test_sample_progress.gd`,
`test_vocabulary.gd` and `test_game_state.gd` check the rules and the session (the active hacks,
saved to a file under `user://test/`); `test_hacks.gd`, `test_save_data.gd` and `test_qr_code.gd`
check the hack rules, the save file and the QR encoder (against `tests/fixtures/`);
`test_hack_server.gd` checks `HackServer` with a fake responder, so no test uses the network;
`test_hack_effects.gd` checks the effects on the screens; `test_fighter_model.gd` checks the 3D
fighters (the run and attack animations) and `test_drawn_fighter.gd` every drawn fighter (in the list, unlocked also for old saves, the numbers of the fighter it plays like, its look file and drawing parts, on home, in Training and a match, animations and see-through; a save that chose a removed one falls back to Blaze; the six originals unchanged); `test_home.gd`, `test_fighter_list.gd`, `test_fighter_screen.gd`, `test_info.gd`,
`test_back_button.gd`, `test_hack_screen.gd` and `test_qr_page.gd` check the scenes, `test_qr_scanner.gd` the camera messages;
`test_arena.gd` checks the arena (the walls from the layout, the selected fighter's model, the
camera following, Space and the aim stick firing, a click firing nothing, Back), `test_arena_dummies.gd` the dummies
in the arena (a shot lowers one, a tap aims at the nearest), `test_target_dummy.gd` a dummy alone,
`test_shot.gd` a shot (it ends at a wall or after its range), `test_arena_effects.gd` the effect
pools and the see-through in a bush, and `test_touch_joystick.gd` the stick and its `released` signal; `test_screens.gd` checks the screen constants and
`go_to`; `test_screen_sizes.gd` checks that every screen fits five screen sizes (the arena with its aim stick) and that Play,
Info, Back, the cards, the skin buttons and Select react to a mouse click and a touch (real input
pushed with `tests/ui_input.gd`); `test_ui_scale.gd` checks the scale factor. The match (spec 07):
`test_match_settings.gd`, `test_match.gd` and `test_bot_brain.gd` check the settings, the match flow
and the bots' brains without a scene; `test_combat.gd` also checks the fighters' health and healing;
`test_fighter_health.gd` checks the hits, the bars, the knock-out and that a shot never hits its
shooter; `test_match_arena.gd` checks the match scene (start points, bots, the countdown lock, a
tap on a bot, the results, Back); `test_match_hud.gd` and `test_result_screen.gd` check the HUD and
the result screen; `test_home.gd` checks **Play** and **Training**; `test_screen_sizes_match.gd`
checks the match HUD and the result screen at the five sizes, with mouse and touch. The trophies
(spec 08): `test_trophies.gd` and `test_prestige.gd` check the rules (the change, the floor of the
last Prestige); `test_match_trophies.gd` checks the award at the end of a match;
`test_result_trophies.gd` the trophy part of the result screen; `test_save_data_v2.gd`,
`test_save_data.gd` and `test_game_state_save.gd` the save file (version 2, the version 1
migration, the progress kept between a restart and the fields checked); `test_save_data_v3.gd` the version 3 file (the end times, the version 2 and 1 migrations with 3 days from now, the checks); `test_hack_times.gd` the durations, the end times and the time left text, `test_hack_expiry.gd` a timed hack turning off (its end time, the chosen fighter, the match keeping its fighter, a for-ever hack); `test_hack_time_rows.gd` the time left on the hack screen; `test_save_tabs.gd` two games on one save file (the merge of hacks, trophies and unlocks, the revision, the sync at the front, the one-time web migration with a fake `localStorage`, `SaveStore` as a file). The controls and the help (spec 16): `test_arena_space.gd` checks Space firing at the nearest
target and held fire, `test_controls_help.gd` the help texts (their numbers from the rules),
`test_controls_hint.gd` the start hint (shown, faded, clear of the match HUD at five sizes with the keyboard text and with the touch text, ignores the mouse),
and `test_hack_screen_scan.gd` the scan button and its hint without and with a scanner. The look
(spec 09): `test_theme_look.gd` checks the theme (the display font with its outline on titles,
buttons and numbers, body text on the default font, the button colours with hover, press and
focus, every icon of `Icons`, the icon chip); `test_home_look.gd` the home screen (an icon and a
colour on every button, **Play** the largest and yellow, in the corner when wide and across the
bottom when tall, the trophy and coin chips, the outlined logo, the gradient and the pedestal);
`test_canyon_look.gd` the canyon (walls and props cel-shaded with the outline, the ground without
one); `test_arena_framing.gd` that the near wall covers at most 10 % of the screen height at the
start of Training and a match, at the five sizes, in every world, with the player in view;
`test_screens_look.gd` the result, info, hack and QR screens (the gradient, the back arrow, the
yellow **Play again**, the trophy icon, the pedestal, the hack buttons' colours and icons).
The reopening of spec 09: `test_cutout_fighters.gd` the picture fighters (in the list and
unlocked, also for old saves, the card picture, the outlined quad with its shadow, see-through,
the front idle frame and its height, the hit flash, the muzzle star, the knock-out, Training and a match);
`test_fighter_reveal.gd` the reveal on home and the fighter screen (the pop, the sparks and halo in
the rarity colour, none on the pictures, the entrance) and the picture fighters' idle;
`test_camera_views.gd` the views (`V` and `1`–`4`, the toast, the player and its bar on screen in
every one of the eight views at the five sizes, Overview's four walls, Classic unchanged, the blend, kept for the
next match); `test_light_presets.gd` the lighting (`L`'s order, `K` on any preset, every preset
changes the sun, sky, ambient and colour balance in both worlds, Classic back to the world's own
light, glow only in Neon night, kept for the next match, the shared environment unchanged);
`test_world_decor.gd` the new decoration (at least three kinds per world, moving, no collider,
the layouts unchanged). The animated fighters (spec 09 M): `test_animated_fighters.gd` MagMax's
data and an old save, every frame and projectile from its final folder (no old path, loaded once),
12 frames of one size per fighter, the front idle frame at the planned height, the card on the card
and skin button, MagMax in Training and a match; `test_cutout_animator.gd` the view per
direction and diagonal, the front at the start, the last view kept, the walk loop's order and pace,
the hop, the shoot frame for 0.25 s in the shot's view for the player and a bot, the back view for
W in all four camera views, flash and see-through with the frames; `test_projectile_look.gd` the
three shoot their own pictures (others the ball), turned along the flight, shared mesh and
material, as fast and as far, stopped by walls with `Combat.DAMAGE`; `test_showcase.gd` the
loop's order within 8 s, never still, the shot with its projectile and sparks, drag and tap with
mouse and touch, the restart after 3 s, only the fighter screen reacts, home, fighter screen and
result, shapes unchanged; `test_living_cards.gd` only the animated cards live, idle and walk, the
sweep, cards out of sight still, locked grey and still, the five sizes. The third reopening
(spec 09 P, H, X, E): `test_glimmer_palette.gd` the pack (no file names the pack's old path, the
lighting scene loads, the export filter), Original pinned to the look before, every Glimmer colour
from the palette or a pack material, the lagoon and waterfalls, the pack's light in Classic (no fog) and the
pack's sky in Bright day only over the pack's light as delivered, light tiles and border tops that
cannot wash to white, the
`.tres` unchanged, the same colliders, baked places and start points in every variation;
`test_colour_variations.gd` `C`'s order, wrap, toast and default, a switch equal to a fresh build
in both worlds, the canyon's Original and Glimmer equal, Lagoon and Glow night different and only
from the palette, `L` and `K` on top, kept for the next match, `C` on no other action;
`test_more_views.gd` the yaw helpers, the eight views' order, keys 5–8 and the number pad, each
view's yaw and Cinematic's swing, and with turned cameras W, S, A, D and the sticks moving the
player by the screen with the right back / front / side frame for the player and a bot in every
view; `test_beatbolt2.gd` Beatbolt2's data and old saves, his look file and idea parts, shapes
(joined per material) in the toon look with the outline, his card picture, Training and a match,
the stride, the cannon raised for a shot and lowered, see-through, hit and knock-out.
`test_camera_views.gd` and `test_cutout_animator.gd` keep their "looks north" tests for the four
views without a yaw.
`test_mvp_flow.gd` plays
F0–F5 in one run (see *Spec order*). Unlock and Upgrade: `test_economy.gd` checks the prices, the upgrade cost, the stats of
power 1, 11 and 22, the credits per result, `power_of` and the pure purchases (the settings'
credits and bot power are in `test_match_settings.gd`); `test_game_state_buying.gd` `unlock`,
`upgrade`, `earn_credits` and `power_of` (too few credits, free with unlimited credits, 22 only
with power 22, saved and reloaded, kept after a hack ends); `test_fighter_screen_buying.gd` the
buttons and their texts in every state and the celebration, with the price chip in
`test_fighter_list.gd`; `test_match_credits_power.gd` the credits of each result and the power
level's health and damage of the player and the bots; `test_shot.gd` the damage a shot takes off.
Skins and the Shop (spec 10): `test_shop.gd` the prices, the daily prices, the skin list, the local
day number, the skin of the day and `try_buy`; `test_hacks.gd` `is_skin_unlocked`;
`test_save_data_skins.gd` the `owned_skins` field and the migration of older files;
`test_game_state_skins.gd` `owns_skin`, `select`, the union of two tabs and the skins after a hack
ends; `test_game_state_shop.gd` `buy_skin`, the daily price, the pick that stays all day and the
hacks; `test_shop_screen.gd` the Shop's cards and their states, `test_shop_celebration.gd` the
"NEW SKIN!" panel; `test_fighter_screen_skins.gd` the lock, price and **Buy** on the fighter screen
(the Shop and the buy button at the five sizes are in `test_screen_sizes.gd`); `test_vocabulary.gd`
and `test_controls_help.gd` the Shop words and the Shop section. Overtime and match options (spec 11):
`test_match_options.gd` the new `MatchSettings` fields (`overtime_seconds`, `overtime_removes_cover`,
`summary`, `chosen`, `apply_chosen`, the 1–5 limit); `test_save_data_settings.gd` and
`test_game_state_settings.gd` the saved `settings` field (checked fields, old files, version 3 unchanged, the
merge keeping this tab's choice, reload); `test_settings_screen.gd` the Settings screen and the home
gear (a tap saves, the screen follows another tab) and `test_settings_screen_sizes.gd` the screen at
the five sizes; `test_match_overtime.gd` the overtime rules of `Match` (start, timer, banner,
`cover_gone`, the results, a draw's rewards); `test_match_overtime_screen.gd` the countdown's
"Hard · 3 bots", the OVERTIME! banner and the timer chip (the HUD at the five sizes);
`test_cover_removal.gd` `ArenaLayout.remove_cover` and the canyon's and Glimmer Isles' break (only the
border left, the decoration and border untouched, the colour switch afterwards);
`test_match_overtime_cover.gd` the match breaking the cover once at the start of overtime in both
worlds (a ray and the player pass, bots see and move in the open, the full layout back on leaving);
`test_vocabulary.gd` the word "Overtime" and `test_controls_help.gd` the Match text. Super and Hypercharge
(spec 12): `test_super_meter.gd` the pure `SuperMeter` (charge, use, Hypercharge, factors, `fan_angles`,
`bar_color`) and `test_match_settings.gd` the new numbers; `test_hack_hypercharge.gd` the hack (typed,
scanned, saved, 3 days, reset, the two effects) with `test_hacks.gd`, `test_hack_server.gd` and
`test_qr_page.gd` (4 rows) adapted; `test_shot_super.gd` a shot's `max_range`, `through_walls`,
`size_scale` and `hit_target`; `test_fighter_super.gd` the fighter's meter, boosts, glow and bar;
`test_super_blast.gd` charging, the blast, the Hypercharge, the hack and the `super` action in Training
and a match; `test_super_button.gd` the touch button and `test_screen_sizes_super.gd` its place at the
five sizes (clear of the sticks, Back, the labels and the hint); `test_match_super.gd` the bots' Supers
and `test_bot_brain.gd` their `"super"` key; `test_vocabulary.gd` and `test_controls_help.gd` the Super
words, the "Super and Hypercharge" section and the hint keys. More fighters (spec 13): `test_new_fighters.gd`
and `test_new_fighters_screens.gd` the four shape fighters (catalogue, skins, locked start and prices,
`OPENSESAME`, an old save, the bots' pool — 15 then, 20 since spec 15 —, the five sizes) with `test_fighters.gd`,
`test_fighter_model.gd`, `test_drawn_fighter.gd`, `test_shop.gd`, `test_fighter_list.gd` and
`test_sample_progress.gd` adapted to 15 fighters and 12 skins (20 fighters and 57 skins since spec 15); `test_fighter_types.gd` the types'
numbers and mapping, `test_economy.gd` `stats` with a type and `test_fighter_type_screens.gd` the type on
the card and the screen at the five sizes; `test_attacks.gd` the shots of every type's attack and
Super, `test_combat.gd` `in_blast` and `dash_contact`, `test_super_meter.gd` a share of a hit and
`test_bot_brain.gd` a range and a Super reach; `test_arena_types.gd` and `test_match_types.gd` the
normal attacks by type in Training and a match, `test_super_types.gd` the shockwave, beam and bomb
and `test_super_dash.gd` the dash; `test_ballistics.gd` and `test_bot_match_sim.gd` the pure shot
paths and the bot-only simulation (deterministic for a seed, the layout restored); and
`test_type_fairness.gd` the fairness check (S5: 100 bot-only matches, every type wins 10 %–30 % of
the decided ones; about 4 s, `-Select type_fairness`); `test_vocabulary.gd` and
`test_controls_help.gd` the words "Tank", "Sharpshooter" and "Thrower" and the "Fighter types"
section. **Rooms (spec 14):** the pure rules have one test each (`test_room_protocol.gd`, `test_room_link.gd`, `test_teams.gd`, `test_room_start.gd` for `RoomMatch`, `test_room_host.gd`, `test_room_snapshot.gd`, `test_snapshot_buffer.gd` with a 20 per second source drawn at 60 frames per second, `test_room_state.gd`, `test_room_transport.gd`, `test_match_teams.gd`); the scenes are tested with the `FakeRoomServer` (a host and two friends on `MemoryTransport` ends): `test_room_client.gd`, `test_teams_arena.gd`, `test_match_team.gd`, `test_match_room_host.gd`, `test_guest_arena.gd`, `test_friends_screen.gd`, `test_home_friends.gd`, `test_lobby_screen.gd`, `test_result_room.gd` and `test_screen_sizes_friends.gd` (Friends and lobby at the five sizes); `test_vocabulary.gd` and `test_controls_help.gd` the word "Room" and the "Play with friends" section. The fake server is checked against the **real** one by `tests/e2e/e2e_rooms.gd` (create, join, full, no-room, bad member, start, state and input, a friend and then the host leaving, a 9-fighter 64-shot `state`), run by `tools\test_rooms_e2e.ps1`: it starts `uv run uvicorn hack_star_server.app:app` on port 18180 from `server/`, waits for `/api/health`, runs Godot with `-gdir=res://tests/e2e -gprefix=e2e_` and `HACK_STAR_E2E_URL`, and stops the server by process id; it needs `uv`, takes a few seconds, and is **not** called by `test.ps1`, `lint.ps1` or `export_web.ps1`. Run it when the room messages or the server change. A match with a friend on a second browser tab or device through `serve_web.ps1` is a play-test by hand. **Accounts, created fighters and languages (spec 15).** The pure rules each have a test (`test_accounts.gd`, `test_progress.gd`, `test_accounts_data.gd` with `test_save_store.gd`, `test_created_fighters.gd`, `test_qr_password.gd`, `test_languages.gd`, `test_strings.gd`); `GameState` and `Profile` are tested with `test_game_state_accounts.gd`, `test_game_state_created.gd`, `test_profile.gd`, `test_profile_created.gd` and `test_save_tabs.gd` (two tabs, the credits-by-change rule); the screens at the five sizes in files of their own, because `test_screen_sizes.gd` and `test_home.gd` are at gdlint's 20-method limit: `test_creator_screen.gd`, `test_create_card.gd`, `test_fighter_list_created.gd`, `test_fighter_screen_created.gd`, `test_accounts_panel.gd`, `test_home_account.gd`, `test_settings_account.gd`, `test_qr_password.gd`, `test_hack_descriptions.gd`, with the match, room and model tests `test_created_model.gd`, `test_match_created.gd` and `test_room_created.gd`; `tests/support/save_files.gd` writes and reads a version 4 save with accounts, so a test that needs a save file does not write JSON by hand. The new fighters and skins: `test_marina_drako.gd`, `test_spectra_mecha_zeus.gd`, `test_new_fighters_detail.gd` (the comparison list and the performance budget of *3D models*), `test_toon_shine.gd`, `test_skin_extras.gd`, `test_other_skins.gd` and `test_fighter_picture_batches.gd`. The translations: `test_translated_screens.gd`, `test_translated_fighters.gd`, `test_translated_matches.gd` and `test_new_screens_languages.gd` (see *Languages*). English is what the tests compare, because `GameState.reset()` sets `en`.
**Skins, saving and music (spec 17).** Parts and skins: `test_created_parts.gd`, `test_created_model_parts.gd`, `test_creator_parts.gd`, `test_created_skins.gd`, `test_profile_skins.gd`, `test_game_state_skins.gd`, `test_save_data_skins.gd`, `test_creator_skin_mode.gd`, `test_fighter_screen_created_skins.gd`, `test_fighter_screen_skins.gd` and `test_room_skins.gd`. Saving: `test_save_store_blocked.gd`, `test_save_guard.gd`, `test_device_settings.gd`, `test_game_state_device.gd`, `test_saving_everything.gd` (changes everything, restarts with `load_saved()` and compares), `test_match_unfinished.gd` and `test_home_account_sync.gd`. Music and About: `test_music_library.gd`, `test_music.gd` (fake track lists through `Music.tracks_source`; no test reads the real `assets/music/`, which is absent on a clean checkout), `test_settings_music.gd`, `test_settings_developer.gd`, `test_developer_code.gd`, `test_about_credits.gd`, `test_about_screen.gd`. Developer page: `test_music_tools.gd` and `test_dev_page.gd` (a temporary folder under `user://test/music/`), `test_music_request.gd`, `test_home_dev.gd` and `test_dev_folders.gd`. `tests/pre_run_hook.gd` also calls `Music.stop()`, resets `Music.tracks_source` and `Music.page_visible`, `SaveGuard.reset()` and `Screens.start_dev = false` at each script boundary. What a script cannot check — the sound, `navigator.storage.persisted()` and a really blocked `localStorage` in a browser — is a play-test by hand.
**Worlds and world coins (spec 18).** The pure rules have one test each (`test_world_sizes.gd`, `test_world_layout_gen.gd`, `test_world_coins.gd`, `test_world_coin_codes.gd`, `test_world_save.gd`), `test_world_layouts_all.gd` proves all 39 layouts with `WorldLayoutCheck`, `test_world_styles.gd`, `test_world_builder.gd` and `test_world_decor.gd` check the styles and the scenery, and **`test_world_budget.gd` is the iPad budget (D17)**: ceilings on meshes, MultiMesh instances, materials, colliders, shadow casters and nodes for every world and size and for the worst match (9 fighters in a Large world), set from a measurement of Canyon Small. `GameState` glue: `test_game_state_worlds.gd`, `test_game_state_world_accounts.gd`, `test_game_state_world_codes.gd`. Screens: `test_worlds_screen.gd`, `test_worlds_screen_sizes.gd`, `test_home_worlds.gd`, `test_result_worlds.gd`, `test_hack_screen_worlds.gd`, `test_qr_page_worlds.gd` and the five-size fit in `test_screen_sizes_worlds.gd`. Rooms: `test_room_worlds.gd` (all 39 pairs, `v` 1 only for Canyon Small, a locked world for a friend). Bots: `test_bot_worlds.gd` (every layout, three levels, the first sighting and decided matches; no search rule was needed). The whole feature: `test_worlds_flow.gd` (earn, buy, choose and play a Large world, overtime, reload; Training too), `test_worlds_smoke.gd` (an arena in all 39 pairs) and `test_worlds_languages.gd` (every text in five languages). The full run has grown with the many world tests; run the new ones by precise name with `-Select`.

**Test layout and isolation (spec 15 Step 24).** One state is shared by every test script of a run: the autoloads (`GameState`, `Profile`, `RoomClient`, `HackServer`), the root window, the `fighters` group, the save file. A script that leaves something behind can fail a later one only in a full run — a match arena that stayed in the tree keeps shooting and is counted by the next script's `fighters` group, a window size changed by one test moves the next one's dialogs, a replaced callable or a frozen clock changes the next one's rules. The cause found in Step 24 was one test that opened a match under a placeholder node and, because `tree.current_scene` is `null` under GUT's command line, skipped its own clean-up (`is_instance_valid(_previous)`). The rule for a test that shows a scene is: remember `tree.current_scene` and `tree.root.size`, restore both and free what you added in `after_each` **without a guard on the remembered scene being valid**. The pre-run hook now also guards every script: `tests/pre_run_hook.gd` connects to GUT's `start_script` and `end_script` and, before and after each test script, puts the root window size back, frees every child of the root that was not there at the start of the run (and prints `[hook] leftover node freed after <script>: …`, so the culprit is named), restores `current_scene`, `Engine.time_scale` and the input actions, leaves any room (`RoomClient.leave()`, its `transport_factory` and `start_room`), clears `HackServer.fake_responder` and `Profile.locales_source`, points `GameState` at the run's save file and calls `GameState.reset()`. A test script therefore starts from English, the sample progress, the canyon and an empty tree whatever ran before it; it must still clean up after itself, because the hook only catches what a script forgets. `-Select match` runs no longer see the `custom` or bot-shot errors that the leftover arena caused. One intermittent hang of a full run (once, at the end of `test_settings_screen_sizes.gd`; earlier once in `test_screen_sizes_match.gd`) is not explained: the scripts pass alone, and if a run prints nothing for 10 minutes, stop it and run again.
A test that wants the plain shot sets `fighter.set_type("")`; `test_match_super.gd` seeds
the match's `rng`, so its bot is the same every run. Use the precise names with `-Select`
(not `-Select screen`). Headless runs cannot take
screenshots, so the layouts are checked by state and size tests.
Every test saves to `user://test/run_save.json`, never to the
player's file: the pre-run hook `tests/pre_run_hook.gd` sets `GameState.save_path` and starts from
the sample progress. Only `tools/test.ps1` passes the hook (`-gpre_run_script`): GUT started from
the editor's panel needs the hook set in its settings, or the tests write the player's file. Run
them headless, from the `hack_star_godot` folder:

| Command | What |
|---------|------|
| `.\tools\check_tools.ps1` | The pinned versions of Godot, export templates, gdtoolkit, GUT and ProtonScatter |
| `.\tools\test.ps1` | All GUT tests; exit code 0 means they pass. `-Select <text>` runs only the test scripts whose name contains the text (`.\tools\test.ps1 -Select economy`): quicker while you work on one part, but give one specific name — a broad text such as `screen` matches many scene tests and can hang; the last Step of a spec runs the whole suite |
| `.\tools\lint.ps1` | `gdlint` and `gdformat --check` on `game/`, `scenes/`, `tests/` |
| `.\tools\export_web.ps1` | Exports the game to `build\web\` |
| `.\tools\test_rooms_e2e.ps1` | The room tests of `tests/e2e` against the real Python server on port 18180 (needs `uv`; not part of `test.ps1`; spec 14) |
| `.\tools\serve_web.ps1` | Serves `build\web\` on port 8060 for a desktop browser or an iPad, and forwards `/api` to the hack server (`-ApiUrl`, `-Https`; see the [README](../README.md#run-the-hack-server-and-the-web-game)) |

The rules for the code are in [.specs/guidelines/gdscript.md](../.specs/guidelines/gdscript.md).
A Step is done when `test.ps1` and `lint.ps1` pass; the last Step of a spec also runs
`export_web.ps1`. When a spec changes `server/`, `cd server; uv run pytest` must pass too.
What a script cannot check — the play-test on a real iPad and phone (touch, at least 30 frames
per second, S1, S3, S6, and the hack codes with the in-game camera over `-Https`, the camera app
and the on-screen keyboard, spec 05 D6) — is done by the author with `export_web.ps1` and
`serve_web.ps1`; the FPS label in the arena (switched on in Info: **Show FPS (play-test)**) shows the frame rate.

## Spec order

The specs are in [.specs/features/README.md](../.specs/features/README.md). The MVP (S8) is
specs 03–08, which bring F0–F5 of the feature list; the later specs follow the feature list
(S10). F0–F5 are built and play together: `tests/test_mvp_flow.gd` goes through home, a hack
code, the fighter list and screen, a match, the result with its trophies and home again, then
loads the progress of a fresh start from the same file. Unlock and Upgrade (F6) is built too: credits
from matches, unlocking, upgrading and power levels in matches. The Skins Shop (F7, spec 10) is built
too: owned skins, the Shop with the skin of the day, and buying on the fighter screen. Overtime and
the match options (F8, spec 11) are built: the Settings screen (bot level, 1–5 bots, saved), and
overtime, one more minute without rocks and bushes and a draw at its end. The Super and the Hypercharge
(F10, spec 12) are built: a Super meter charged by hits, the Super blast (E, right mouse button or the
touch button), the Hypercharge after 2 Supers, Supers for the bots, and the `HYPERCHARGE` hack code. More fighters
(F9, spec 13) are built: four new fighters (15 in all), five fighter types (Tank, Sharpshooter,
Speedy, Thrower and Spreader) with their own health, speed, attack and Super, bots that play them,
and a fairness test over bot-only matches. Play with Friends (F11, spec 14) is built: rooms on the existing server (unchanged), a host-authoritative match for up to 3 devices on the same Wi-Fi with friends on the host's team against the bots, the Friends screen and the lobby with its code and QR code, smooth snapshots, leaving by a friend or the host, rewards on each device, and the end-to-end room tests against the real server. Accounts, Create a Fighter, New Fighters and Languages (F12, spec 15) are built: up to five accounts per device with their own progress, hacks and language (save format version 4 under its own key, the old save migrated and kept), a reset, the creator and the `CREATOR` hack (one free created fighter, more with the code), created fighters in matches and rooms, the QR page behind a password, 20 fighters (five new, more detailed and shiny) with 57 skins, and the whole game in English, German, Swiss German, Spanish and Italian with a test that no screen keeps a text literal. The Fighter Studio, Saves and Music (spec 17) is built: five heads and bodies, hands and legs for created fighters and up to five free skins of their own (worn at home, in matches and in rooms), everything saved at once with a notice when the browser blocks saving, a device block (music, developer mode) in the version 4 save, music in matches from the git-ignored local `assets/music/` (none in the repository), the About panel with the credits, developer mode and the developer page with the music tools. Worlds and World Coins (spec 18) is built: 13 worlds in Small, Medium and Large (three free in Small, ten bought with world coins), a world choice for Play, Training and a room (a room uses the host's world, `start` `v` 2), world coins earned per 500 trophies and the world-coin codes in `game/world_coin_codes.gd` (once every 30 days, checked in the game), the worlds screen, bots that reach each other in every layout and a budget for an iPad. Each spec needs only features of specs
with a lower number. The Godot specs live in
`hack_star_godot/.specs/`, not in the root `.specs/` ([AGENTS.md](../../AGENTS.md)).

## How to…

**Add a screen.** Create `scenes/<name>.tscn` and `scenes/<name>.gd` (same name); build the UI
with anchors and containers and the shared parts of *UI foundation* (the theme, a Back button
from `scenes/ui/back_button.tscn`); add its path as a constant of `Screens`, open it with
`Screens.go_to(...)`; write `tests/test_<name>.gd` that loads the scene and checks its controls,
and add its size checks to `tests/test_screen_sizes.gd`; add a row to *Screens* above.

**Add a game rule.** Create `game/<name>.gd` (`extends RefCounted`, `class_name`, static
functions, typed, no scene access), call it from the scene, and write `tests/test_<name>.gd`
that calls it directly; add a row to *Game rules* above.

**Add a test.** Create `tests/test_<name>.gd` (`extends GutTest`, functions named
`test_…`), run `.\tools\test.ps1`, then `.\tools\lint.ps1`.

**Add an asset.** Put it in `assets/`, add its source and licence to
[LICENSES.md](../LICENSES.md), and name it in this document.
