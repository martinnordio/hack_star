# Overtime and Match Options Spec

> **Author:** Martin Nordio and Mattia Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_12_overtime_and_match_options_spec.md](../../../../.specs/features/done/2026_11_12_overtime_and_match_options_spec.md) (#9)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_12_overtime_and_match_options_spec.md (requirements only) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 4.27 M (153 k in · 4.07 M cached · 44 k out) | CHF 1.03 (123 credits) | Part 2 written (sub-agent `p11-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.88 M (36 k in · 1.83 M cached · 9 k out) | CHF 0.31 (37 credits) | Step 1 done (sub-agent `s11-step1` from 10:09) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.21 M (43 k in · 1.16 M cached · 10 k out) | CHF 0.27 (32 credits) | Step 2 done (sub-agent `s11-step2` from 10:11) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.88 M (90 k in · 2.76 M cached · 27 k out) | CHF 0.65 (77 credits) | Step 3 done (sub-agent `s11-step3` from 10:13) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.43 M (45 k in · 1.37 M cached · 13 k out) | CHF 0.32 (38 credits) | Step 4 done (sub-agent `s11-step4` from 10:21) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 859 k (46 k in · 801 k cached · 12 k out) | CHF 0.26 (31 credits) | Step 5 done (sub-agent `s11-step5` from 10:24) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.16 M (79 k in · 2.05 M cached · 27 k out) | CHF 0.57 (68 credits) | Step 6 done (sub-agent `s11-step6` from 10:26) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.53 M (60 k in · 1.46 M cached · 13 k out) | CHF 0.35 (42 credits) | Step 7 done (sub-agent `s11-step7` from 10:31) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.03 M (59 k in · 959 k cached · 11 k out) | CHF 0.30 (36 credits) | Step 8 done (sub-agent `s11-step8` from 10:34) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.18 M (108 k in · 4.05 M cached · 27 k out) | CHF 0.80 (95 credits) | Step 9 done (sub-agent `s11-step9` from 10:36) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.71 M (998 k in · 2.70 M cached · 11 k out) | CHF 2.41 (287 credits) | orchestrator of the run (plan and Steps 1–9, 10:03–10:45, main chat: checks and commits) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |

---

## Cost summary

This feature used 25.14 M tokens, CHF 7.27 (866 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Sonnet 5.5 | included in 02 | included in 02 | 0 % |
| plan | Claude Sonnet 5.5 | 4.27 M | CHF 1.03 (123 credits) | 6.5 % |
| implementation | Claude Sonnet 5.5 | 20.87 M | CHF 6.24 (743 credits) | 39.1 % |
| review | N/A | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A |
| **Total** | | **25.14 M** | **CHF 7.27 (866 credits)** | **45.6 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | 1.88 M | CHF 0.31 (37 credits) | 1.9 % |
| Step 2 | Claude Sonnet 5.5 | 1.21 M | CHF 0.27 (32 credits) | 1.7 % |
| Step 3 | Claude Sonnet 5.5 | 2.88 M | CHF 0.65 (77 credits) | 4.1 % |
| Step 4 | Claude Sonnet 5.5 | 1.43 M | CHF 0.32 (38 credits) | 2.0 % |
| Step 5 | Claude Sonnet 5.5 | 859 k | CHF 0.26 (31 credits) | 1.6 % |
| Step 6 | Claude Sonnet 5.5 | 2.16 M | CHF 0.57 (68 credits) | 3.6 % |
| Step 7 | Claude Sonnet 5.5 | 1.53 M | CHF 0.35 (42 credits) | 2.2 % |
| Step 8 | Claude Sonnet 5.5 | 1.03 M | CHF 0.30 (36 credits) | 1.9 % |
| Step 9 | Claude Sonnet 5.5 | 4.18 M | CHF 0.80 (95 credits) | 5.0 % |
| orchestrator | Claude Sonnet 5.5 | 3.71 M | CHF 2.41 (287 credits) | 15.1 % |
| CLOSE | Claude Sonnet 5.5 | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total implementation** | | **20.87 M** | **CHF 6.24 (743 credits)** | **39.1 %** |

---

# Part 1 · Requirements

## Context

Mattia's feedback ([overall_req.md](../../../../.specs/overall_req.md), "Feedback from Mattia"): matches stay
2 minutes against 3 bots that also fight each other, but the **bot level should be chosen in a
configuration**, and when time runs out with bots still in, **the match goes on for another
minute without walls**. This is F8 in the
[MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md).

**Already in the repository** (reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_12_overtime_and_match_options_spec.md) (#9).
- [First match spec](2026_11_21_07_first_match_spec.md) — the match (countdown, timer,
  results), the match settings with the bot levels easy/medium/hard, the arena with its walls,
  the bots.
- [Trophies spec](2026_11_21_08_trophies_spec.md) and
  [unlock and upgrade spec](2026_11_22_09_unlock_and_upgrade_spec.md) — rewards for the
  "time's up" result, and the saved progress they extend.
- [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) — the Godot
  architecture document `hack_star_godot/docs/architecture.md` (where the parts are) and how
  to run the game (S12–S14).

**New:**
- A **Settings** screen for the player (bot level, number of bots), saved on the device.
- **Overtime**: one more minute in which the walls disappear.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and Mattia's answers |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–10) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.
- **S1 — Confirmed defaults:** A match lasts 2 minutes, against 3 bots, and bots also fight each
  other (Mattia confirmed; no change).
- **S2 — Settings screen:** A **Settings** button on the home screen opens a screen where the
  player picks the **bot level** (Easy, Medium, Hard) and the **number of bots** (1 to 5). The
  default is Easy and 3 bots.
- **S3 — Settings saved:** The choice is saved on the device at once and used by every match
  (not Training) until changed. Older saved progress keeps working.
- **S4 — Settings shown:** The match countdown shows the chosen level (for example "Hard · 3 bots").
- **S5 — Overtime:** When the 2 minutes end and more than one fighter is still in, the match is
  not over: a big **"OVERTIME!"** banner appears and the timer shows one more minute.
- **S6 — No walls:** At the start of overtime every wall and cactus bush in the arena breaks
  apart with an effect and is gone for the rest of the match, so nobody can hide.
- **S7 — Overtime end:** If only one fighter is left during overtime, the normal result follows
  (victory or defeat). If more than one fighter is still in when overtime ends, the result is a
  **draw** with the "time's up" rewards.
- **S8 — Settings in one place:** The overtime length and the "no walls" rule are settings next
  to the others in `SETTINGS`.
- ~~**S9 — Screen sizes and documentation:** The Settings screen works on desktop, iPad and phone
  in both orientations; README, `docs/architecture.md` and the Info vocabulary ("Overtime") are
  updated.~~ (replaced for the Godot game by S10: it names the documents of the Python + Svelte
  game)
- **S10 — Screen sizes and documentation (Godot):** The Settings screen works on desktop, iPad
  and phone in both orientations; `hack_star_godot/README.md`,
  `hack_star_godot/docs/architecture.md` and the Info vocabulary ("Overtime") are updated.

### Open questions

- **Q1 (Mattia) — answered 2026-11-12:** "Then it is a draw but …" → **it is a draw**. A draw
  after overtime gives the same as "time's up" today (0 trophies, 20 credits).
- **Q2 (Mattia):** Should harder bots give more trophies or credits? Default: no, the same.

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** A **Settings** button (gear icon) on the home screen opens a Settings screen where the player picks the bot level (Easy, Medium, Hard) and the number of bots (1–5); the choice is saved at once with the progress (optional `settings` field, `SaveData.VERSION` stays 3, old saves give Easy and 3 bots), is used by every match and is shown in the countdown ("Hard · 3 bots"). When the 2 minutes end with more than one fighter in, the match goes on for one more minute: an "OVERTIME!" banner shows, the timer counts the overtime minute, and every rock, crystal ridge and bush in both worlds breaks apart with a debris effect (the border stays). One fighter left gives the normal result; more than one at the end is a draw (`TIME_UP`, 0 trophies, 20 credits). The overtime length and the no-cover rule live in `MatchSettings`; the Info vocabulary ("Overtime"), the Match help text, README and `docs/architecture.md` are updated.
**Differs from the plan:** Nearly nothing. The home `SettingsButton` is an icon-only gear (tooltip "Settings") after Fighters, because a text button made the home overflow on phone landscape (Step 3). `hide_inside` works on the MultiMesh `transforms` metadata (the canyon now stores it like Glimmer's `Baked`), because a headless MultiMesh cannot be read back (Step 6). Headless tests cannot render screenshots, so the screen layouts were checked as rectangles at the five sizes.
**Files:** `game/match_settings.gd`, `game/match.gd`, `game/arena_layout.gd`, `game/save_data.gd`, `game/game_state.gd`, `game/vocabulary.gd`, `scenes/settings.tscn` + `settings.gd`, `scenes/home.tscn` + `home.gd`, `scenes/match.tscn`, `scenes/match_arena.gd`, `scenes/cover_break.gd`, `scenes/canyon.gd`, `scenes/glimmer_isles.gd`, `scenes/arena_effects.gd`, `Icons`/`Screens`, new tests (`test_match_options`, `test_save_data_settings`, `test_game_state_settings`, `test_settings_screen*`, `test_match_overtime*`, `test_cover_removal`), `README.md`, `docs/architecture.md`.
**Left to the author:** the visual look of overtime (banner, debris, empty arena in both worlds) in the editor or a web run (Step 8) and the Settings screen on real devices; headless tests could not check them. Review was skipped on purpose.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Match options in `MatchSettings` | ✅ Done | [→ Step 1](#step-1--match-options-in-matchsettings) |
| **2** | Settings saved with the progress | ✅ Done | [→ Step 2](#step-2--settings-saved-with-the-progress) |
| **3** | Settings screen and the home button | ✅ Done | [→ Step 3](#step-3--settings-screen-and-the-home-button) |
| **4** | Overtime in the match flow | ✅ Done | [→ Step 4](#step-4--overtime-in-the-match-flow) |
| **5** | Match HUD: level and bots, OVERTIME banner, timer | ✅ Done | [→ Step 5](#step-5--match-hud-level-and-bots-overtime-banner-timer) |
| **6** | Layout without cover, break effect, the canyon | ✅ Done | [→ Step 6](#step-6--layout-without-cover-break-effect-the-canyon) |
| **7** | Glimmer Isles breaks apart too | ✅ Done | [→ Step 7](#step-7--glimmer-isles-breaks-apart-too) |
| **8** | Overtime breaks the cover in the match | ✅ Done | [→ Step 8](#step-8--overtime-breaks-the-cover-in-the-match) |
| **9** | Final check, README and architecture | ✅ Done | [→ Step 9](#step-9--final-check-readme-and-architecture) |

> **Step completion protocol (required):** every time a Step is finished, in the same edit:
> 1. Tick its tasks `[x]` **and** set its row in this table to ✅ Done.
> 2. Append a **`**Done (YYYY-MM-DD · ~<duration> · <model>)**`** line to that Step's
>    **Notes**: date, time it took, the AI model that did the work, a one-line summary and
>    the verifying test/command result, ending with `· ~<tokens> · ~<currency> <amount>` from
>    the `usage` script.
>
> The table and the Step sections must **always agree**.

> **Time tracking (required for every Step):** each Step's **first task** is
> `Record the start time in Notes` (e.g. `Started: YYYY-MM-DD HH:MM`); the Done line records
> the finish and the duration.

### Decisions

| # | Decision | Why |
|---|----------|-----|
| D1 | **S0 check done.** Every statement fits the Godot game as built (specs 01–10, 16): `MatchSettings` has `bot_count` (1–8, default 3), `bot_level` (easy/medium/hard, default "easy") and `match_seconds` 120 (S1); `Match` (`game/match.gd`) is pure and ends with `Result.TIME_UP` (a draw, 0 trophies, 20 credits) when the time is up (S7); the arena builds its colliders and scenery from `ArenaLayout` (S6). Three readings, with Part 1 unchanged: **S8's "`SETTINGS`" is `MatchSettings`** (`game/match_settings.gd`, the Godot place for the numbers of a match); **S6's "every wall" means every rock** — the four border walls (`ArenaLayout.border_count()`) stay, they are the edge of the arena and the physical stop that keeps fighters inside (the Svelte game's `removeCover` also kept its border), and the rocks, the crystal ridges of Glimmer Isles and every bush (cactus patches, glow-fern patches) break apart; **S2's 1–5 bots** is a limit of the Settings screen only (D8). **Q1** is answered (a draw after overtime is the same as time's up today); **Q2** takes its default: harder bots give no extra rewards (D5). | The plan stage's first check; the readings make the wording fit the Godot code without a `REQUIREMENTS:` round. |
| D2 | The overtime numbers are two new fields of `MatchSettings` next to `match_seconds`: `overtime_seconds` (constant `OVERTIME_SECONDS` 60.0; `0` switches overtime off, never negative) and `overtime_removes_cover` (constant `OVERTIME_REMOVES_COVER` true). | S8; the existing way a test (or a later options screen) changes a number per instance. |
| D3 | `Match` stays pure and decides everything about overtime: a flag `in_overtime`, `cover_gone()` (true once overtime has started and `overtime_removes_cover` is on), `overtime_banner_text()` ("OVERTIME!" for `OVERTIME_BANNER_SECONDS` 2.0 from its start, else "") and the timer (`seconds_left` / `timer_text` / `timer_red` count the `match_seconds + overtime_seconds` span in overtime). The scene only polls these in `MatchArena._physics_process` and acts once. A large `advance(delta)` that jumps over the whole overtime still ends the match. | S5, S6, S7; no signal or scene access in `game/`, every rule is testable by calling `advance`. |
| D4 | Overtime starts only when the time is up with **more than one fighter in** and `overtime_seconds > 0`; otherwise the match ends as before. When overtime runs out the existing `_time_up()` runs: `Result.TIME_UP` (a draw) or, with `time_up_result == "defeat"`, a defeat. One fighter left during overtime ends it by the existing `knock_out` (victory or defeat). **No new `Result` value**: a draw after overtime is the same result as time's up today (Q1), so the trophies, credits and result screen need no change. | S7, Q1. |
| D5 | **Q2 default: no extra rewards for harder bots.** Trophies and credits do not read `bot_level`; bots keep `bot_power` 5 at every level. A test checks the three levels pay the same. | Q2's stated default; one line to change later. |
| D6 | **Saved format.** The progress dictionary of the save file gets one optional field `settings` = `{"bot_level": String, "bot_count": int}`. **`SaveData.VERSION` stays 3**: a new optional field needs no migration (the way spec 10 added `owned_skins`). An old save has no `settings` and gives the defaults (Easy, 3 bots); an older game reading a new save ignores the unknown field. Reading checks every field: `bot_level` must be a known level, `bot_count` a whole number from `MatchSettings.MIN_BOTS` to `MatchSettings.MAX_SETTINGS_BOTS` (5); a wrong or missing field is left out, so its default stays. `_merge` (another tab's newer save, spec 16 D7) leaves this game's choice as it is, like the credits; `_lay_over` (load and `sync_from_store`) applies the saved choice. | S3 "older saved progress keeps working"; no version bump keeps old files and the version-3 reader untouched. |
| D7 | **`GameState` is at gdlint's limit of 20 public methods**, so it gets **no new public method**. The choice lives in the existing `GameState.match_settings` (the next match reads it already); the Settings screen sets `bot_level` / `bot_count` there and calls the existing `GameState.save()`. The saved fields are made and read by two small functions on `MatchSettings` (`chosen()` → `{bot_level, bot_count}`, `apply_chosen(saved)`), so `save()` and `_lay_over` need one line each. | S3; no new `GameState` API and the format rule is pure and tested. |
| D8 | The Settings screen offers 1–5 bots (`MatchSettings.MAX_SETTINGS_BOTS`, S2); `MatchSettings.bot_count` itself still clamps to 1–8 for tests and developers. A saved count above 5 is left out when read (D6). | S2; the existing clamp and the tests that use more bots stay valid. |
| D9 | **The Settings screen** is a new scene `scenes/settings.tscn` with `settings.gd` (`SettingsScreen`; not `Settings`, to stay clear of Godot's own names), laid out like the Info page (Back, title, a scrolling column): two rows of toggle buttons in a `ButtonGroup` — **Easy · Medium · Hard** and **1 · 2 · 3 · 4 · 5** — and a line with the choice (`MatchSettings.summary()`). A tap saves at once (no Save button) and the screen follows `GameState.progress_changed` (another tab). `Screens.SETTINGS` is the new screen constant. The home screen gets a **Settings** button in its `MoreRow` with a new drawn icon `settings` (a gear, own work in `Icons`, like `heart` and `sword`: no new file, no new licence). | S2, S3, S10; toggle buttons are big enough to tap on a phone and need no text input. |
| D10 | **Removing cover** is data first: `ArenaLayout.remove_cover()` keeps only the border in the active walls and empties the active bushes (assigning new arrays, never editing the constants) and returns what it removed `{"walls": Array[Rect2], "bushes": Array[Rect2]}` (empty arrays the second time, so it is safe to call twice). `in_bush`, `is_free` and the bots (`BotBrain` wander points, `_opponents_of`) read the active layout, so they are right at once: nobody is "in a bush", bots no longer steer around rocks. `ArenaLayout.use` (called by every arena at `_ready`) puts the full layout back, and `MatchArena._exit_tree` also calls it so the static state never stays without cover. | S6; the layout is static state shared by the rules, so one call changes all of them together. |
| D11 | **How the scenery breaks apart** (both worlds): the arena frees every non-border `StaticBody3D` in `Walls` (collision and mesh together; shots use physics rays, so they pass at once), frees the ground patches (`BushGround`, `FernGround`), and **hides every MultiMesh instance whose ground position lies inside a removed rect** (set its transform to zero scale): the canyon's stacked boulders (`Boulders`) and cacti (`CactusTrunks`, `CactusArms`, `CactusFlowers`, `CactusBlossoms`), Glimmer's baked crystal clusters, ferns and small mushrooms (`Baked`). Using positions needs no change to the bake or to the lists the worlds keep. The effect is a pooled `ArenaEffects.DEBRIS` burst (12 `CPUParticles3D`: the most pieces of any world is 7 rocks + 5 bushes) at the centre of each removed rect in the colour of that cover. The worlds' `_painted` lists drop the freed meshes, so switching the colour variation (`C`) after overtime does not touch freed nodes. | S6; physics and scenery are built from the same rects, and a position test keeps the border and the decoration crystals untouched. |
| D12 | **HUD:** the existing 120 pt `CountdownLabel` (400 px wide) is too small for "OVERTIME!", so `match.tscn` gets two new labels under `Hud/MatchHud`: `OvertimeBanner` (big, centred, shown while `Match.overtime_banner_text()` is not empty) and `SettingsLabel` (under the countdown number, shown during the countdown only, text `MatchSettings.summary()` → "Hard · 3 bots", "Easy · 1 bot"). | S4, S5; no change to the number's layout. |
| D13 | Tests that reach a time up with `match_seconds` of a second or two and expect `TIME_UP` at once (`test_match.gd`, `test_match_arena.gd`, `test_match_trophies.gd`, `test_match_credits_power.gd`, `test_match_hud.gd` where it applies) now set `overtime_seconds = 0.0` (the rule with no overtime) or advance past the overtime, in Step 4; the new behaviour has its own tests in new files (`test_match_overtime.gd`, …), because `test_match_settings.gd`, `test_match.gd`, `test_screen_sizes.gd` and `test_home.gd` are at the limit for tests per file. | Keeps every Step green. |
| D14 | New visible text is English in the scene ("Settings", "Bot level", "Number of bots", "Easy", "Medium", "Hard", "OVERTIME!", "Hard · 3 bots"), as the game has no translations yet (spec 15 adds the languages and moves all texts). | `architecture.md` *Languages*. |

---

## Step 1 — Match options in `MatchSettings`

### Goal
The numbers and texts of the match options exist as pure rules with tests: the overtime length and the no-cover rule, the 1–5 bots of the Settings screen, the level names and the "Hard · 3 bots" text (S2, S4, S8).

### Tasks
- [x] Record the start time in Notes below.
- [x] `MatchSettings` (D2, D6, D8): constants `OVERTIME_SECONDS` 60.0, `OVERTIME_REMOVES_COVER` true, `MAX_SETTINGS_BOTS` 5; fields `overtime_seconds` (never negative) and `overtime_removes_cover`; `level_ids()` (easy, medium, hard in this order), `summary()` ("Hard · 3 bots", "Easy · 1 bot" — the level's name with a capital, the count with "bot" or "bots"), `chosen()` → `{bot_level, bot_count}` and `apply_chosen(saved)` (sets only the keys present: a known level, a count from 1 to 5; anything else is ignored).
- [x] `tests/test_match_options.gd` (a new file): defaults (Easy, 3 bots, 120 s, overtime 60 s, cover removed), `overtime_seconds` never negative, `summary()` for 1 and for 3 bots and for every level, `chosen()` / `apply_chosen` round trip, unknown level or count 0, 6 or a string ignored, and the three levels give the same trophies and credits (`Economy.credits_for`, `Trophies.change_for`) for every result (Q2, D5).
- [x] Check: `tools\test.ps1 -Select match_options`, `-Select match_settings` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:09
**Done (2026-11-27 · ~2 min · Claude Sonnet 5.5)** — `MatchSettings` got `OVERTIME_SECONDS`, `OVERTIME_REMOVES_COVER`, `MAX_SETTINGS_BOTS`, the fields `overtime_seconds` (never negative) and `overtime_removes_cover`, `level_ids()`, `summary()`, `chosen()` and `apply_chosen()` (a count must be a whole number, so 2.5 or "3" is ignored); new `tests/test_match_options.gd`. `test.ps1 -Select match_options` 8/8, `-Select match_settings` 7/7, `lint.ps1` OK · 1.88 M · CHF 0.31

---

## Step 2 — Settings saved with the progress

### Goal
The chosen bot level and number of bots are saved on the device at once and read back at the next start; older saves keep working (S3).

### Tasks
- [x] Record the start time in Notes below.
- [x] `SaveData` (D6): `_read_progress` reads the optional `settings` dictionary into `progress["settings"]` with only the valid fields (a known `bot_level`, a whole `bot_count` from 1 to `MAX_SETTINGS_BOTS`); the class comment lists the new field; `VERSION` stays 3.
- [x] `GameState` (D7, no new public method): `save()` writes `"settings": match_settings.chosen()` into the progress; `_lay_over` calls `match_settings.apply_chosen(progress.get("settings", {}))`; `_merge` leaves the settings alone; the doc comments of `match_settings` ("session only, not saved") and of the saved fields say what is saved now.
- [x] `tests/test_save_data_settings.gd` (new): written and read back, a file without `settings` (a version 2 and a version 3 file from before) gives no `settings` and no error, unknown level, count 0 / 6 / 2.5 / a string, a `settings` that is not a dictionary: left out field by field.
- [x] `tests/test_game_state_settings.gd` (new, a file under `user://test/`): choose Hard and 5 bots, `save()`, `reset()`, `load_saved()` → Hard and 5 bots again; an old save leaves Easy and 3; `sync_from_store` takes the choice another tab saved (and emits `progress_changed`); `_merge` keeps this game's choice; `reset()` gives the defaults.
- [x] Check: `tools\test.ps1 -Select save_data`, `-Select game_state` and `tools\lint.ps1` pass (the existing `test_save_data*.gd` and `test_game_state*.gd` stay green).

### Notes
Started: 2026-11-27 10:11
**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `SaveData._read_progress` reads the optional `settings` (valid fields only, `VERSION` stays 3; the saved count is already an `int` from `_whole_number`, so `apply_chosen` accepts it); `GameState.save()` writes `match_settings.chosen()`, `_lay_over` applies it, `_merge` leaves it alone, doc comments updated; new `tests/test_save_data_settings.gd` (8) and `tests/test_game_state_settings.gd` (6). `test.ps1 -Select save_data` 36/36, `-Select game_state` 67/67, `lint.ps1` OK · 1.21 M · CHF 0.27

---

## Step 3 — Settings screen and the home button

### Goal
A **Settings** button on the home screen opens a screen where the player picks the bot level and the number of bots (1 to 5), saved at once, and it fits every screen size (S2, S3, S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Icons`: a drawn icon `settings` (a gear; add it to `DRAWN` and an `_inside_settings` test on points in 0..1 like `_inside_heart`); `Screens.SETTINGS = "res://scenes/settings.tscn"`.
- [x] `scenes/settings.tscn` + `settings.gd` (`SettingsScreen`, D9): `Margin/Column` with a `Header` (`BackButton`, `Title` "Settings", a balance spacer as the Info page), a `ContentScroll` with the rows **Bot level** (Easy, Medium, Hard) and **Number of bots** (1–5) as toggle buttons in a `ButtonGroup`, each at least 44 px high with text of at least 14 px, and a line `ChoiceLabel` with `MatchSettings.summary()`. The buttons show `GameState.match_settings`; a tap sets `bot_level` / `bot_count` and calls `GameState.save()`; the screen follows `GameState.progress_changed`. The menu background and theme variations of the Info page are used.
- [x] `home.tscn` / `home.gd`: a `SettingsButton` in `MoreRow` (icon `settings` in `BUTTON_ICONS` and in the icon loop, handler `_on_settings_pressed` → `Screens.go_to(Screens.SETTINGS)`).
- [x] `tests/test_settings_screen.gd` (new): the buttons show the saved choice (default Easy and 3), a tap changes `GameState.match_settings` and the save file at once (read the store back), exactly one level and one count pressed at a time, a change of `progress_changed` moves the pressed buttons, the choice reaches the next `MatchArena` (bot count and level).
- [x] `tests/test_settings_screen_sizes.gd` (new, with the helpers as in `test_screen_sizes_match.gd`; `test_screen_sizes.gd` and `test_home.gd` are at the limit): the Settings screen and the home `SettingsButton` fit the five sizes, the 44 px / 14 px minimums, and Back and the home button react to a click and a touch (without leaving the test scene, as `test_play_reacts_to_mouse_click`).
- [x] Check: `tools\test.ps1 -Select settings_screen`, `-Select home`, `-Select theme_look` (it draws and checks every icon) and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:13
**Done (2026-11-27 · ~8 min · Claude Sonnet 5.5)** — drawn gear icon `settings` and `Screens.SETTINGS`; new `scenes/settings.tscn` + `settings.gd` (`SettingsScreen`: Easy/Medium/Hard and 1–5 bots as toggle buttons in two `ButtonGroup`s in flow rows, 72 px high, saved at once, follows `progress_changed`, `ChoiceLabel` with the summary); the home `SettingsButton` in `MoreRow` is an icon-only gear (88×84, tooltip "Settings") placed after Fighters, because a text button made the home overflow on phone landscape (3 rows instead of 2); new `tests/test_settings_screen.gd` (8) and `tests/test_settings_screen_sizes.gd` (4, five sizes by rectangles: headless tests cannot render screenshots). `test.ps1 -Select` settings_screen 12/12, test_home.gd 18/18, home_look 6/6, theme_look 8/8, test_screen_sizes.gd 19/19, test_screens, mvp_flow, screen_sizes_match, world_choice, hack_effects green, `lint.ps1` OK · 2.88 M · CHF 0.65

---

## Step 4 — Overtime in the match flow

### Goal
When the 2 minutes end with more than one fighter in, the match goes on for one more minute and ends with the normal result or a draw (S5, S7, S8).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Match` (D3, D4): `OVERTIME_BANNER_SECONDS` 2.0; `in_overtime`; `advance` starts overtime when the fight time reaches `match_seconds` with `fighters_left() > 1` and `overtime_seconds > 0`, and the match ends with `_time_up()` when `match_seconds + overtime_seconds` is reached (also in one big `advance`); `seconds_left`, `timer_text` ("1:00" at the start of overtime) and `timer_red` (last 10 seconds of either part) follow; `cover_gone()` and `overtime_banner_text()`.
- [x] Adapt the tests that expect `TIME_UP` at once (D13): `test_match.gd`, `test_match_arena.gd`, `test_match_trophies.gd`, `test_match_credits_power.gd`, `test_match_hud.gd` where it applies set `overtime_seconds = 0.0`; `test_mvp_flow.gd` and the others stay as they are.
- [x] `tests/test_match_overtime.gd` (new): no overtime before the time is up; at `match_seconds` it starts (phase still FIGHT, `can_act`, `in_overtime`, timer "1:00", then "0:59"); banner "OVERTIME!" for 2 s only; `cover_gone()` true in overtime, false before and with `overtime_removes_cover` off; one fighter knocked out down to the player → victory in overtime, the player knocked out → defeat with its place; overtime ends with more than one in → `TIME_UP` (draw, place 0) and with `time_up_result = defeat` a defeat; `overtime_seconds = 0` gives the old time up; one big `advance(500.0)` ends the match; the draw gives 0 trophies and 20 credits (`Trophies`, `Economy`, Q1).
- [x] Check: `tools\test.ps1 -Select match_overtime`, `-Select test_match.gd`, `-Select match_arena`, `-Select match_trophies`, `-Select match_credits`, `-Select match_hud` (one name each, no broad `-Select match`) and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:21
**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `Match` got `OVERTIME_BANNER_SECONDS`, `in_overtime`, overtime in `advance` (also in one big advance), `seconds_left` / `timer_text` / `timer_red` for the overtime minute, `cover_gone()` and `overtime_banner_text()`; the time-up tests of `test_match.gd`, `test_match_arena.gd`, `test_match_trophies.gd` and `test_match_credits_power.gd` set `overtime_seconds = 0.0` (`test_match_hud.gd` needed no change); new `tests/test_match_overtime.gd` (12). `test.ps1 -Select` match_overtime 12/12, test_match.gd 10/10, match_arena 10/10, match_trophies 10/10, match_credits 12/12, match_hud 6/6, `lint.ps1` OK · 1.43 M · CHF 0.32

---

## Step 5 — Match HUD: level and bots, OVERTIME banner, timer

### Goal
The countdown shows the chosen level and number of bots, and a big "OVERTIME!" banner shows when overtime starts (S4, S5).

### Tasks
- [x] Record the start time in Notes below.
- [x] `match.tscn` (D12): `Hud/MatchHud/SettingsLabel` (under the countdown number, `HudLabel`, about 32 pt) and `Hud/MatchHud/OvertimeBanner` (centred, big, wide enough for "OVERTIME!" at the smallest size, hidden at the start); `match_arena.gd` shows `MatchSettings.summary()` while `match_state.phase == Match.Phase.COUNTDOWN`, and the banner while `Match.overtime_banner_text()` is not empty; the timer chip already follows `Match.timer_text()`.
- [x] `tests/test_match_overtime_screen.gd` (new): "Hard · 3 bots" and "Easy · 1 bot" in the countdown from `GameState.match_settings`, hidden at the fight; the banner appears when the time is up with bots in, disappears after 2 s, the timer chip reads "1:00" then counts down and turns red in the last 10 seconds; the Hud fits the five sizes in the countdown and in overtime (`_assert_inside`, as `test_screen_sizes_match.gd`).
- [x] Check: `tools\test.ps1 -Select match_overtime_screen`, `-Select match_hud`, `-Select screen_sizes_match` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:24
**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `match.tscn` got `Hud/MatchHud/SettingsLabel` (32 pt, under the countdown number) and `OvertimeBanner` (88 pt, orange, hidden at the start); `match_arena.gd` shows `MatchSettings.summary()` in the countdown only and the banner while `Match.overtime_banner_text()` is not empty. Headless tests cannot render screenshots, so the layout is checked at the five sizes (inside, clear of the sticks and chips); new `tests/test_match_overtime_screen.gd` (7). `test.ps1 -Select` match_overtime_screen 7/7, match_hud 6/6, screen_sizes_match 4/4, `lint.ps1` OK · 859 k · CHF 0.26

---

## Step 6 — Layout without cover, break effect, the canyon

### Goal
Rocks and bushes can be removed from the active layout, the arena has a break effect, and the canyon breaks its rocks, boulders, cacti and bush patches apart (S6).

### Tasks
- [x] Record the start time in Notes below.
- [x] `ArenaLayout` (D10): `remove_cover()` (keeps the first `border_count()` walls, empties the bushes, returns `{"walls", "bushes"}`; the second call returns empty arrays) and `inside_any(point, rects, margin)`; the constants stay untouched; `use()` restores the full layout.
- [x] `ArenaEffects` (D11): kind `DEBRIS` (a burst of larger chips thrown up and falling, `CPUParticles3D`), pool 12 in `POOL_SIZES` (comment: the most pieces of one world is 12).
- [x] A scene helper `scenes/cover_break.gd` (`CoverBreak`, static): `free_bodies(walls)` frees every non-border `StaticBody3D` of `Walls` and returns their centres; `hide_inside(instances, rects, margin)` sets the transform of every instance of a `MultiMeshInstance3D` whose ground position lies inside one of the rects (grown by `margin`) to zero scale, and returns how many.
- [x] `Canyon.break_cover(removed, effects)`: `free_bodies`, free the `BushGround` meshes, `hide_inside` on `Boulders` (rock rects, margin 0.2 — the border boulders on the border walls stay) and on `CactusTrunks`, `CactusArms`, `CactusFlowers`, `CactusBlossoms` (bush rects, margin 0.45), play `DEBRIS` at each removed rect's centre in `CanyonLooks.color("rock" / "cactus", variation)`, and prune freed meshes from `_painted`.
- [x] `tests/test_cover_removal.gd` (new): `remove_cover()` keeps exactly the border (4 walls) and empties the bushes in both worlds, `in_bush` is false at a former bush, `is_free` is true inside a former rock, the second call removes nothing, `use()` brings the full layout back, `GameState.reset()` too; the decoration spots and the border are never inside a removed rect (data check for both layouts); the canyon after `break_cover`: only `Border*` bodies are left in `Walls`, no `BushGround` and no non-zero cactus instance inside a former bush, the border boulders still visible, 11 `DEBRIS` bursts do not grow the pool, and `Canyon.apply_variation` (and the arena's `set_colour_variation`) still works afterwards (no freed node touched).
- [x] Check: `tools\test.ps1 -Select cover_removal`, `-Select arena_effects`, `-Select canyon` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:26
**Done (2026-11-27 · ~5 min · Claude Sonnet 5.5)** — `ArenaLayout.remove_cover()` / `inside_any()`; `ArenaEffects.DEBRIS` (pool 12, box chips); new `scenes/cover_break.gd` (`CoverBreak`: `free_bodies`, `hide_inside`, `free_role`); `Canyon.break_cover(removed, effects)`. A headless MultiMesh cannot be read back, so `hide_inside` works on the node's `transforms` metadata (the canyon's `_add_multimesh` now stores it, like Glimmer's `Baked`) and writes the zero-scale transforms back to it and to the MultiMesh; Step 7 reuses it. New `tests/test_cover_removal.gd` (11; no screenshots headless, so the break is checked as data and nodes). `test.ps1 -Select` cover_removal 11/11, arena_effects 6/6, canyon 2/2, arena_layout 8/8, world_layouts 8/8, colour_variations 14/14, `lint.ps1` OK · 2.16 M · CHF 0.57

---

## Step 7 — Glimmer Isles breaks apart too

### Goal
In Glimmer Isles the crystal ridges, the fern patches and their baked crystals, ferns and mushrooms break apart the same way (S6).

### Tasks
- [x] Record the start time in Notes below.
- [x] `GlimmerIsles.break_cover(removed, effects)` (D11): `CoverBreak.free_bodies` (the `Crystal*` bodies), free the `FernGround` meshes, `hide_inside` on the baked `crystal_cluster` parts (wall rects, margin 0.2) and on the `glow_fern` and `small_mushroom` parts (bush rects, margin 0.3), `DEBRIS` at each rect's centre in `GlimmerLooks.color("plinth" / "fern_ground", variation)`, prune freed meshes from `_painted`.
- [x] Extend `tests/test_cover_removal.gd` (or a new `test_cover_removal_glimmer.gd` if it grows past the limit for tests per file): in Glimmer Isles only `Border*` bodies are left, no baked crystal cluster is visible inside a former ridge and no fern or small mushroom inside a former patch, the decoration crystals and mushrooms (`GlimmerIslesLayout.DECORATION`) and the border crystals are all still visible, `GlimmerIsles.apply_variation` and the `C` switch (`set_colour_variation`) work afterwards, `Baked` keeps its `transforms` meta and instance counts.
- [x] Check: `tools\test.ps1 -Select cover_removal`, `-Select glimmer` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:31
**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `GlimmerIsles.break_cover(removed, effects)` (constants `CRYSTAL_MARGIN` 0.2, `FERN_MARGIN` 0.3) reusing `CoverBreak` on the baked parts' `transforms` metadata. `tests/test_cover_removal.gd` gets 3 tests (ridges and patches, decoration and border crystals stay, colour switch afterwards; no screenshots headless, so the break is checked as data and nodes); its canyon helper now tolerates the arena having no `Canyon`. `test.ps1 -Select` cover_removal 14/14, glimmer 20/20, `lint.ps1` OK · 1.53 M · CHF 0.35

---

## Step 8 — Overtime breaks the cover in the match

### Goal
At the start of overtime the walls and bushes of the active world break apart for the rest of the match, and the bots and the player see the arena without cover (S6, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `MatchArena` (D3, D10, D11): in `_physics_process`, when `match_state.cover_gone()` first becomes true, `break_cover()` (public, once): `ArenaLayout.remove_cover()` and the world's `break_cover(removed, _effects)`; `_exit_tree` calls `ArenaLayout.use(GameState.world)`.
- [x] `tests/test_match_overtime_cover.gd` (new, both worlds): with `match_seconds` 1 s and one bot the arena is intact before the time is up, `ArenaLayout.walls().size()` is the border after it, the physics bodies of the rocks are gone (a ray through a former rock reaches the other side), `in_bush` is false where a bush was and the bot there is no longer see-through, bots keep moving and choosing targets (a brain `think` with the new layout returns a move and an aim), the player can walk through a former rock; with `overtime_removes_cover` off nothing breaks; a victory in overtime and a draw at its end store the right `last_result` (draw: `TIME_UP`, 20 credits, no trophies); leaving the match (`_exit_tree`) puts the full layout back.
- [x] A short look in the editor or a web run at a match with `match_seconds` and `overtime_seconds` shortened (a developer edit of the values in `game/match_settings.gd`, not committed): the banner, the debris and the empty arena in both worlds (the author's check; not blocking for the headless tests).
- [x] Check: `tools\test.ps1 -Select match_overtime`, `-Select match_arena`, `-Select mvp` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:34
**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `MatchArena.break_cover()` (public, once: `ArenaLayout.remove_cover()` then the world's `break_cover(removed, _effects)`, called from `_physics_process` when `cover_gone()`; `GlimmerIsles` or `Canyon` is found by node name) and `_exit_tree` puts the full layout back. New `tests/test_match_overtime_cover.gd` (10, both worlds: intact before, only the border after, a ray through a former rock, the player walks through it, a bot in a former bush is no longer see-through, brain sees and moves in the open, rule off breaks nothing, breaks once, victory and draw results, layout back on leaving). The look in the editor or a web run is the author's check and was not done (headless tests cannot render screenshots). `test.ps1 -Select` match_overtime 29/29 (overtime 12, screen 7, cover 10), test_match_arena.gd 10/10, mvp 1/1, `lint.ps1` OK · 1.03 M · CHF 0.30

---

## Step 9 — Final check, README and architecture

### Goal
What worked before still works, and the documents, the Info page and the help text describe the settings and overtime (S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md`: the home buttons (Settings), a section on the Settings screen and the options (bot level, bots 1–5, saved on the device), "How to play a match" (overtime: one more minute, the rocks and bushes break apart, a draw at its end; the countdown shows the level), the `-Select` hints, the saved-progress text and the match settings paragraph (`overtime_seconds`, `overtime_removes_cover`).
- [x] `hack_star_godot/docs/architecture.md`: screens table (`settings.tscn`), `Match` (overtime), `MatchSettings` (new fields, `summary`, `chosen`), `ArenaLayout.remove_cover`, `ArenaEffects.DEBRIS`, `CoverBreak`, the worlds' `break_cover`, `SaveData` / the saved-progress section (`settings`, version 3 unchanged), the tests list and the spec order.
- [x] Vocabulary: a new word "Overtime" in `game/vocabulary.gd` (and `tests/test_vocabulary.gd`, 27 words); `ControlsHelp.how_to_play()`, section "Match": says the match goes on for `OVERTIME_SECONDS` seconds without walls and bushes when more than one fighter is left and that Settings chooses the bots (numbers from `MatchSettings`; `tests/test_controls_help.gd` extended).
- [x] `hack_star_godot/.specs/features/README.md`: the row of this spec is `implemented`.
- [x] Check: the whole `tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass.

### Notes
Started: 2026-11-27 10:36
**Done (2026-11-27 · ~9 min · Claude Sonnet 5.5)** — README (home gear, new Settings section, overtime in "How to play a match", saved text, `-Select` hint, the match-settings paragraph) and `docs/architecture.md` (settings screen, `Match` overtime, `MatchSettings`, `ArenaLayout.remove_cover`, `ArenaEffects.DEBRIS`, `CoverBreak`, the worlds' `break_cover`, `MatchArena`, saved `settings`, tests list, spec order; statements made outdated by specs 09–11 replaced, e.g. "five buttons", "not saved", "three bots", 26 words); new word "Overtime" (27 words) and the Match help text with Settings and overtime (`test_vocabulary.gd` 5/5, `test_controls_help.gd` 6/6 extended); features README row `implemented`. Full `test.ps1` 832/832 in 100 scripts, `lint.ps1` OK (rerun after the last format fix of `vocabulary.gd`; its tests rerun green), `export_web.ps1` OK. The author's look at overtime in the editor or a web run (Step 8) is still open: headless tests cannot render screenshots · 4.18 M · CHF 0.80

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| More rewards for harder bots | Q2 default: no, the same (D5); the numbers stay in `MatchSettings` | none |
| A slow shrinking or tween of each piece while it breaks | The burst of `DEBRIS` is the effect of S6 (D11); no per-piece animation needed | none |
| Settings for the match length, the overtime length or the bots' fighters on screen | Only the bot level and the number of bots are asked (S2); the other numbers stay in `MatchSettings` (S8) | none |
| Settings (and every new text) in other languages | Spec 15 adds the languages (D14) | 15 |
| Breaking the border walls | The border keeps fighters inside (D1) | none |

---

## Review Log

| Date | Reviewer | Scope | Outcome | Findings |
|------|----------|-------|---------|----------|
| _YYYY-MM-DD_ | _AI assistant (model) / person_ | _requirements / plan / diff_ | _Approve / Request changes_ | _notes_ |

---

## Definition of Done

- [x] Requirements · Part 1 agreed (S1..Sn testable, open questions answered)
- [x] Plan · Part 2 written; every Step has a goal and tasks
- [x] Implementation · every Step's tasks checked; `tools/test.ps1`, `tools/lint.ps1` and `tools/export_web.ps1` pass; README / `docs/architecture.md` updated where affected
- [ ] Review · skipped by the author (closed without review)
- [x] Spec closed · moved to `hack_star_godot/.specs/features/done/`
- [ ] Pull request · opened with the spec summary; reviewed; merged; branch deleted
