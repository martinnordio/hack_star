# Unlock and Upgrade Spec

> **Author:** Martin Nordio and Mattia Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_12_unlock_and_upgrade_spec.md](../../../../.specs/features/done/2026_11_12_unlock_and_upgrade_spec.md) (#7)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_12_unlock_and_upgrade_spec.md (requirements only) |
| 2026-11-22 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | included in [16](2026_11_21_16_bug_fixes_spec.md) | included in [16](2026_11_21_16_bug_fixes_spec.md) | S13 added from spec 16 (its S0: bugs whose feature comes with this spec) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 3.42 M (170 k in · 3.23 M cached · 19 k out) | CHF 0.79 (94 credits) | Part 2 written; includes the one-off reading of the kit and of the specs 09–18 for the whole run; suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.47 M (114 k in · 1.34 M cached · 15 k out) | CHF 0.48 (57 credits) | Step 1 done (sub-agent `s09-step1` from 07:48) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 846 k (42 k in · 789 k cached · 15 k out) | CHF 0.27 (33 credits) | Step 2 done (sub-agent `s09-step2` from 08:16) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 6.59 M (129 k in · 6.41 M cached · 53 k out) | CHF 1.25 (149 credits) | Step 3 done (sub-agent `s09-step3` from 08:19) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.40 M (54 k in · 2.32 M cached · 23 k out) | CHF 0.50 (59 credits) | Step 4 done (sub-agent `s09-step4` from 08:36) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.74 M (104 k in · 3.61 M cached · 28 k out) | CHF 0.76 (90 credits) | Step 5 done (sub-agent `s09-step5` from 08:45) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.29 M (820 k in · 3.46 M cached · 19 k out) | CHF 2.17 (258 credits) | orchestrator of the run (Steps 1–5, 07:48–08:52, main chat: checks and commits) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |
---

## Cost summary

This feature used 22.76 M tokens, CHF 6.22 — see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of plan |
|-------|--------|--------|------------|---------------|
| requirements | Claude Sonnet 5.5, Claude Opus 5.5 | included in 02 and 16 | included in 02 and 16 | included in 02 and 16 |
| plan | Claude Sonnet 5.5 | 3.42 M | CHF 0.79 (94 credits) | 4.9 % |
| implementation | Claude Sonnet 5.5 | 19.34 M | CHF 5.43 (646 credits) | 34.0 % |
| review | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total** | | **22.76 M** | **CHF 6.22 (740 credits)** | **38.9 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of plan |
|------|-------|--------|------------|---------------|
| Step 1 | Claude Sonnet 5.5 | 1.47 M | CHF 0.48 (57 credits) | 3.0 % |
| Step 2 | Claude Sonnet 5.5 | 0.85 M | CHF 0.27 (33 credits) | 1.7 % |
| Step 3 | Claude Sonnet 5.5 | 6.59 M | CHF 1.25 (149 credits) | 7.8 % |
| Step 4 | Claude Sonnet 5.5 | 2.40 M | CHF 0.50 (59 credits) | 3.1 % |
| Step 5 | Claude Sonnet 5.5 | 3.74 M | CHF 0.76 (90 credits) | 4.7 % |
| orchestrator | Claude Sonnet 5.5 | 4.29 M | CHF 2.17 (258 credits) | 13.6 % |
| CLOSE | Claude Sonnet 5.5 | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total implementation** | | **19.34 M** | **CHF 5.43 (646 credits)** | **34.0 %** |

---

# Part 1 · Requirements

## Context

Credits and power levels are shown but do nothing: Frosty, Luna and Pixel can only be opened
with a hack, and power 22 is just a number. This spec lets players earn credits in matches,
spend them to unlock fighters and upgrade power levels, and makes power levels change health and
damage in matches — so the hack codes "unlimited credits" and "power 22" really pay off. It is F6
in the [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md).

**Already in the repository** (found by the requirements stage — reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_12_unlock_and_upgrade_spec.md) (#7).
- [Hack codes spec](2026_11_21_05_hack_codes_spec.md) — `INFINITY` (credits shown as ∞),
  `OPENSESAME` (all unlocked), `POWER22` (max power 22). Its S12 said power 22 only changes
  what is shown "until F6" — this spec is F6.
- [Basic UI spec](2026_11_21_04_basic_ui_spec.md) — credits (500 at start), power levels and
  unlocked fighters in the saved progress; fighter list and fighter screen.
- [First match spec](2026_11_21_07_first_match_spec.md) and
  [trophies spec](2026_11_21_08_trophies_spec.md) — matches, fixed health 3200 and damage
  480, settings, rewards after a match.
- [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) — the Godot
  architecture document `hack_star_godot/docs/architecture.md` (where the parts are) and how
  to run the game (S12–S14).

**New:**
- Credit prices for unlocking (by rarity) and upgrading (by level), credits earned in matches,
  power levels that change health and damage.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and the questions to Mattia |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–08) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.
- **S1 — Earn credits:** After a match the player gets credits: 100 for a victory, 20 for a
  defeat or time's up. The result screen shows them (for example "+100 C").
- **S2 — Unlock price:** A locked fighter's screen shows its price by rarity, as in Brawl Stars:
  Rare 160, Super Rare 430, Epic 925, Mythic 1900, Legendary 3800 credits. The fighter list shows
  the price on locked cards.
- **S3 — Unlock:** With enough credits, **Unlock** takes the price from the credits, unlocks the
  fighter with a celebration, and it can be selected. Without enough credits the button is
  disabled and says how many credits are missing.
- **S4 — Upgrade:** An unlocked fighter's screen has **Upgrade** to the next power level for
  20 × the current level credits (level 1 → 2 costs 20, 10 → 11 costs 200). At the maximum
  (11, or 22 with the power-22 hack) the button says "Max power".
- **S5 — Stats:** The fighter screen shows the fighter's health and damage. Each power level
  above 1 adds 10%: power 1 has 3200 health and 480 damage, power 11 has 6400 and 960, power 22
  has 9920 and 1488.
- **S6 — In matches:** The player's fighter plays with the health and damage of its power level;
  bots play at power 5 (a setting).
- **S7 — Unlimited credits:** With the unlimited-credits hack, unlocking and upgrading are free
  and the credits stay ∞ (completes S4 of the hack codes spec).
- **S8 — Power 22:** With the power-22 hack, fighters can be upgraded up to 22 and the higher
  levels count in matches (replaces S12 of the hack codes spec).
- **S9 — Saved:** Credits, unlocked fighters and power levels are saved at once and kept after
  the browser is closed. Resetting hacks brings back the real credits and the 11 limit, but
  fighters unlocked and levels bought while a hack was on are kept (levels above 11 count again
  only with power 22).
- **S10 — Settings:** Credits per result, prices, upgrade cost, the 10% per level and the bots'
  power level are in one place.
- ~~**S11 — Documentation:** README and `docs/architecture.md` describe credits, unlocking,
  upgrades and power.~~ (replaced for the Godot game by S12: it names the documents of the
  Python + Svelte game)
- **S12 — Documentation (Godot):** `hack_star_godot/README.md` and
  `hack_star_godot/docs/architecture.md` describe credits, unlocking, upgrades and power.
- **S13 — Bought with a code stays:** Fighters unlocked and power levels bought while INFINITY or
  OPENSESAME was active stay when the code turns off by itself after its 3 days
  ([spec 16](2026_11_21_16_bug_fixes_spec.md), S16), as after resetting the hacks (S9).
  _(added from spec 16, 2026-11-22)_

### Open questions

_None. "How strong should bots be?" is added to the questions to Mattia; until then bots play
at power 5 (S6, S10)._

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** A match now pays credits (100 for a win, 20 for a defeat or time up) that are saved at once and shown on the result screen as "+100 C". Locked fighters show their price on the card and can be unlocked on the fighter screen (**Unlock · price**, "Need N more C", free with INFINITY, an "UNLOCKED!" celebration); unlocked fighters can be upgraded with **Upgrade · cost** up to power 22 (only with the power-22 hack above 11). Health and damage come from the power level (`Economy.stats`, +10 % per level); bots play at `bot_power` 5. What was bought stays when a hack ends. README, architecture, vocabulary and the how-to-play text describe it.
**Differs from the plan:** Almost nothing. The "UNLOCKED!" pop was moved from the hack screen into a shared `Celebration` (the hack screen uses it too). The action buttons and stat chips were made a little smaller to fit a phone held sideways. The unused `MatchSettings.fighter_health` field was removed (constant `FIGHTER_HEALTH` stays). Existing match tests were adapted to the new health (the sample Blaze is at power 7). The screenshot of the fighter screen in Step 3 could not be taken (headless tests); the five-size layout tests cover it.
**Files:** `game/economy.gd`, `game/match_settings.gd`, `game/game_state.gd`, `game/hacks.gd`, `game/fighter.gd`, `game/shot.gd`, `scenes/ui/celebration.gd`, `scenes/ui/fighter_card`, `fighter_screen.tscn` / `.gd`, `match_arena.gd`, `result_screen`, `tests/test_economy.gd`, `test_game_state_buying.gd`, `test_fighter_screen_buying.gd`, `test_match_credits_power.gd`, `README.md`, `docs/architecture.md`. Left to the author: a visual and play-test check of the fighter screen at a desktop and a phone size, and of the feel of bot power 5.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Economy rules and settings | ✅ Done | [→ Step 1](#step-1--economy-rules-and-settings) |
| **2** | Buying, earning and saving in `GameState` | ✅ Done | [→ Step 2](#step-2--buying-earning-and-saving-in-gamestate) |
| **3** | Fighter list and fighter screen | ✅ Done | [→ Step 3](#step-3--fighter-list-and-fighter-screen) |
| **4** | Credits and power in matches | ✅ Done | [→ Step 4](#step-4--credits-and-power-in-matches) |
| **5** | Final check, README and architecture | ✅ Done | [→ Step 5](#step-5--final-check-readme-and-architecture) |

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
| D1 | **S0 check done.** Every statement fits the Godot game as built (specs 01–09 and 16): there is a fighter list with lock chips, a fighter screen with a disabled **Select** for locked fighters, a result screen with a trophy part, `GameState` saves credits, `unlocked` and `power_levels` already, and hacks turn off by themselves (spec 16). No statement is revised. | The plan stage's first check. |
| D2 | The numbers live in two places only: `Economy` (`game/economy.gd`) holds the prices, the upgrade cost per level and the 10 % per level; `MatchSettings` holds what a match reads: `credits_per_win` 100, `credits_per_defeat` 20, `credits_per_time_up` 20 and `bot_power` 5, next to the trophy numbers. | S10; the match numbers belong to the match settings a test can change per instance, the prices are constants like the other game numbers. |
| D3 | Health and damage of a fighter come from `Economy.stats(level)` → `{health, damage}` (`round(3200 × (1 + 0.1 × (level − 1)))`, same for 480). `Fighter` gets a `damage` field (default `Combat.DAMAGE`); `Shot.launch` takes the damage and `Arena.fire_from` passes the shooter's. Training keeps the fixed 480 (its fighter has no health) — only matches use the power level. | S5, S6; one small change in the shot path, no change for Training and for the tests that fire without a match. |
| D4 | The power level that counts is `min(saved level, Hacks.max_power(hacks))` (`Economy.power_of`); the saved level is never lowered, so after the power-22 hack turns off the level above 11 is kept but counts as 11. | S8, S9, S13. |
| D5 | `GameState.unlock(fighter_id)` and `GameState.upgrade(fighter_id)` return a result dictionary `{ok, reason, missing, cost}` (`Economy.try_unlock` / `try_upgrade` are pure and return the same shape from plain values); they spend with `Hacks.spend` (free with INFINITY, credits unchanged), change `unlocked` / `power_levels` and save at once. A fighter or level bought while a hack was on stays: nothing removes it when the hack turns off (`expire_hacks` and `reset_hacks` touch hacks only). | S3, S4, S7, S9, S13. |
| D6 | Credits for a match are added in `MatchArena._store_result_when_over` next to the trophies, saved at once, and kept in `last_result["credits"]` (the amount); the result screen shows "+100 C" with the coin icon. With INFINITY the saved credits still grow (the hack hides them), as in the Svelte game. | S1; same place and same save as the trophy reward. |
| D7 | Bots get `bot_power` (5): health and damage from `Economy.stats(5)`, so their shots do 1.4 × 480 = 672 damage. A bot's `Fighter` carries its own `damage`. | S6, S10. |
| D8 | The celebration after **Unlock** is the hack screen's existing "unlocked!" pop (a label with a short burst) in the fighter screen; no new art. | S3; reuse. |
| D9 | New visible text is English in the scene, as the game has no translations yet (spec 15 adds the languages and moves all texts). | `architecture.md` *Languages*. |

---

## Step 1 — Economy rules and settings

### Goal
The prices, the upgrade cost, the stats per power level and the credits per result exist as pure rules with tests (S2, S4, S5, S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/economy.gd` (`Economy`): `UNLOCK_PRICES` (Rare 160 … Legendary 3800), `UPGRADE_COST_PER_LEVEL` 20, `POWER_BONUS_PER_LEVEL` 0.1; `unlock_price(rarity)`, `upgrade_cost(level)`, `stats(level)`, `credits_for(outcome, settings)`, `power_of(saved_level, hacks)`, and the pure purchases `try_unlock(credits, price, hacks)` / `try_upgrade(credits, level, hacks)` returning `{ok, cost, missing, reason}` (`credits`, `max-power`).
- [x] `MatchSettings`: `credits_per_win`, `credits_per_defeat`, `credits_per_time_up` (never negative) and `bot_power` (1–22).
- [x] `tests/test_economy.gd`: the price table, 20 → 200 upgrade costs, the stats of power 1, 11 and 22 (3200/480, 6400/960, 9920/1488), credits per result, `power_of` with and without the power-22 hack, the missing credits, free purchases with INFINITY.
- [x] Check: `tools/test.ps1` (the new test file) and `tools/lint.ps1` pass.

### Notes
Started: 2026-11-27 07:48
**Done (2026-11-27 · ~27 min · Claude Sonnet 5.5)** — `Economy` (prices, upgrade cost, stats, `credits_for`, `power_of`, `try_unlock` / `try_upgrade`) and `MatchSettings` credits per result and `bot_power` added; the settings tests are in `test_match_settings.gd` (gdlint allows 20 public methods per file). Full `tools/test.ps1`: 625 tests passed (22 new, 81 scripts) · `tools/lint.ps1` OK · 1.47 M · CHF 0.48
<!-- On completion, append the Done line. -->

---

## Step 2 — Buying, earning and saving in `GameState`

### Goal
`GameState` unlocks fighters, upgrades power levels and earns credits, saves each change at once and keeps what was bought when a hack ends (S3, S4, S7, S8, S9, S13).

### Tasks
- [x] Record the start time in Notes below.
- [x] `GameState.unlock`, `GameState.upgrade`, `GameState.earn_credits(amount)`, `GameState.power_of(fighter_id)` (D4, D5); credits never below 0.
- [x] `Hacks.power_amount` and the screens read the counting level (`min(level, max)`), so after the power-22 hack ends a level 15 shows `11 / 11`.
- [x] `tests/test_game_state_buying.gd`: unlock and upgrade with enough and too few credits, the free purchases with INFINITY (credits unchanged), upgrade to 22 only with power 22, saved and reloaded through a save file, bought fighters and levels kept after `expire_hacks` and `reset_hacks`, level above 11 counted again only with power 22.
- [x] Check: `tools/test.ps1` (the new file and `test_game_state*.gd`) and `tools/lint.ps1` pass.

### Notes
Started: 2026-11-27 08:16
**Done (2026-11-27 · ~4 min · Claude Sonnet 5.5)** — `GameState.unlock`, `upgrade`, `earn_credits` and `power_of` (each change saved at once and emits `progress_changed`; refused calls return `{ok, reason, missing, cost}` with the extra reasons `unknown`, `unlocked`, `locked`); `Hacks.power_amount` clamps a saved level to the limit; the fighter screen and card show `GameState.power_of`. `tools/test.ps1 -Select game_state`: 37 passed (14 new in `test_game_state_buying.gd`); `-Select hack` 63, `fighter` 92, `screen_sizes` 20 passed · `tools/lint.ps1` OK · 846 k · CHF 0.27

---

## Step 3 — Fighter list and fighter screen

### Goal
Players see prices, stats, **Unlock** and **Upgrade** on the screens, with a celebration on unlocking (S2, S3, S4, S5, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `FighterCard`: a locked card shows its unlock price in the lock chip ("160 C"); `fighter_list.tscn` keeps its layout at the five sizes.
- [x] `fighter_screen.tscn` / `.gd`: the credits next to the coin, the health and damage of the counting level as `IconChip`s, **Unlock · 160 C** for a locked fighter (disabled with "Need 40 more C" when short, "Unlock · free" with INFINITY, a short celebration "UNLOCKED!" after buying, then **Select** works), **Upgrade · 20 C** for an unlocked fighter ("Need N more C", "Max power" at the limit); the screen follows `progress_changed`.
- [x] `tests/test_fighter_screen_buying.gd` (and the existing screen tests): the buttons and their texts in every state, the five-size layout check of `test_screen_sizes.gd` for the new rows.
- [x] Check: `tools/test.ps1` and `tools/lint.ps1` pass; the fighter screen is looked at in a screenshot at a desktop and a phone size.

### Notes
Started: 2026-11-27 08:20<!-- On completion, append the Done line. -->
**Done (2026-11-27 · ~15 min · Claude Sonnet 5.5)** — Locked cards show the price in the lock chip ("160 C", "free" with INFINITY). The fighter screen has the credits chip, health and damage chips (new drawn icons `heart` and `sword`), **Unlock · price** / **Upgrade · cost** with "Need N more C", "… · free" and "Max power", and an "UNLOCKED!" pop with stars over the fighter; the pop was moved out of the hack screen into the shared `Celebration` (`scenes/ui/celebration.gd`), the hack screen uses it too. To fit a phone held sideways the action buttons and stat chips are a little smaller and the Details column is tighter. The screenshot could not be taken (the tests run headless); the layout is covered by the five-size tests (`test_fighter_screen_fits_every_size`, new `test_locked_fighter_screen_fits_every_size`, and the 44 px / 14 px minimum check). `tools/test.ps1 -Select fighter` 107 passed (13 new in `test_fighter_screen_buying.gd`, 2 new in `test_fighter_list.gd`), `hack` 63, `screen` 78, `theme` 8 passed · `tools/lint.ps1` OK · 6.59 M · CHF 1.25<!-- On completion, append the Done line. -->
---

## Step 4 — Credits and power in matches

### Goal
A match gives credits, the result screen shows them, and fighters play with the health and damage of their power level (S1, S6, S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Fighter.damage`, `Shot.launch(… damage)` and `Arena.fire_from` pass the shooter's damage (D3).
- [x] `MatchArena`: the player's `max_health` and `damage` from `Economy.stats(GameState.power_of(player))`, the bots' from `bot_power` (D7); the credits of the result are earned and stored in `last_result["credits"]` (D6).
- [x] `ResultScreen`: "+100 C" with the coin icon (hidden when there is no `credits` key); `GameState.last_result` documented.
- [x] Tests: `test_match_arena.gd` / `test_result_screen.gd` (credits 100, 20, 20 added and saved; a power 11 player has 6400 health and its shot does 960; bots 4480 health and 672 damage), `test_shot.gd` (damage passed).
- [x] Check: `tools/test.ps1` and `tools/lint.ps1` pass.

### Notes
Started: 2026-11-27 08:36
**Done (2026-11-27 · ~12 min · Claude Sonnet 5.5)** — `Fighter.damage` and `Shot.damage` (`launch(…, hit_damage)`, `Arena.fire_from` passes the shooter's); `MatchArena` gives the player `Economy.stats(GameState.power_of(player))` and the bots `bot_power` stats, earns the result's credits (saved at once, `last_result["credits"]`); the result screen has a `CreditsChip` ("+100 C", coin icon, hidden without the key). New `test_match_credits_power.gd` (11 tests: credits 100/20/20/setting/INFINITY saved, power 1/11/15 player, shot 960, bots 4480 and 672, `bot_power`), plus tests in `test_shot.gd` (2) and `test_result_screen.gd` (1); `test_match_arena.gd`, `test_match_trophies.gd` and the result paths of `test_screen_sizes_match.gd` adapted to the new health (the sample progress has Blaze at power 7, so the old 3200 no longer holds). `tools/test.ps1 -Select` match 59, shot 5, result 15, arena 54, fighter 107, screen 79, home 24, cutout 22, views 24, mvp 1 passed · `tools/lint.ps1` OK · 2.40 M · CHF 0.50
<!-- On completion, append the Done line. -->

---

## Step 5 — Final check, README and architecture

### Goal
What worked before still works, and the documents describe credits, unlocking, upgrades and power (S9, S12).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md` and `docs/architecture.md` (the `Economy` rules, `MatchSettings` credits and bot power, `GameState` buying, the fighter screen, the result screen, the saved progress paragraph "not yet changed by play").
- [x] Vocabulary: "Credits", "Power level" updated for what they do now (`Vocabulary`, its tests and `ControlsHelp.how_to_play()`).
- [x] `hack_star_godot/.specs/features/README.md`: status *implemented*.
- [x] Check: the whole `tools/test.ps1`, `tools/lint.ps1` and `tools/export_web.ps1` pass.

### Notes
Started: 2026-11-27 08:45
**Done (2026-11-27 · ~7 min · Claude Sonnet 5.5)** — README (new section "Credits, unlocking and power levels", the match, hack-code and `-Select` text) and `docs/architecture.md` (`Economy`, `MatchSettings` credits and `bot_power`, `GameState` buying and `progress_changed`, fighter card and screen, `Celebration`, result credits chip, `Fighter.damage` / `Shot` `hit_damage`, the saved-progress paragraph, tests, `-Select`); `Vocabulary` "Credits" and "Power level" say what they do (still 24 words); `ControlsHelp.how_to_play()` has a new section "Credits and power" (6 sections, numbers from `Economy` / `MatchSettings`; `test_controls_help.gd`, `test_vocabulary.gd` extended); the `fighter_health` leftover resolved by removing the unused `MatchSettings.fighter_health` field (the constant `FIGHTER_HEALTH` stays as the `Fighter` default); the features README row of spec 09 is `implemented`. `tools/test.ps1`: 673 tests passed (84 scripts) · `tools/lint.ps1` OK · `tools/export_web.ps1` OK · 3.74 M · CHF 0.76
<!-- On completion, append the Done line. -->

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| Training with power levels (dummies hit for the power's damage) | Training has no health and the spec says "in matches" (S6) | none |
| "How strong should bots be?" | Question to Mattia; the setting `bot_power` makes it a one-line change | none |
| `MatchSettings.fighter_health` is no longer read by matches (health comes from `Economy.stats`); remove or document it | Resolved in Step 5: the unused field `fighter_health` was removed (and its line in `test_match_settings.gd`), the architecture table now says health comes from `Economy.stats`; the constant `MatchSettings.FIGHTER_HEALTH` stays as the default of a `Fighter` and of `test_combat.gd` | done |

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
