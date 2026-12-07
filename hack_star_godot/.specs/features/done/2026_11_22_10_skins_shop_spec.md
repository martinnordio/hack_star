# Skins Shop Spec

> **Author:** Martin Nordio and Mattia Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_12_skins_shop_spec.md](../../../../.specs/features/done/2026_11_12_skins_shop_spec.md) (#8)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_12_skins_shop_spec.md (requirements only) |
| 2026-11-22 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | included in [16](2026_11_21_16_bug_fixes_spec.md) | included in [16](2026_11_21_16_bug_fixes_spec.md) | S13 added from spec 16 (its S0: bugs whose feature comes with this spec) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 2.83 M (127 k in · 2.67 M cached · 36 k out) | CHF 0.79 (94 credits) | Part 2 written (sub-agent `p10-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.37 M (51 k in · 1.29 M cached · 25 k out) | CHF 0.42 (50 credits) | Step 1 done (sub-agent `s10-step1` from 08:57) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.61 M (80 k in · 2.51 M cached · 24 k out) | CHF 0.58 (69 credits) | Step 2 done (sub-agent `s10-step2` from 09:00) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.37 M (77 k in · 2.26 M cached · 29 k out) | CHF 0.59 (71 credits) | Step 3 done (sub-agent `s10-step3` from 09:07) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 6.16 M (282 k in · 5.84 M cached · 42 k out) | CHF 1.43 (170 credits) | Step 4 done (sub-agent `s10-step4` from 09:14) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.22 M (92 k in · 4.09 M cached · 40 k out) | CHF 0.87 (104 credits) | Step 5 done (sub-agent `s10-step5` from 09:39) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.50 M (78 k in · 2.39 M cached · 26 k out) | CHF 0.58 (70 credits) | Step 6 done (sub-agent `s10-step6` from 09:49) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.79 M (101 k in · 2.66 M cached · 26 k out) | CHF 0.65 (78 credits) | Step 7 done (sub-agent `s10-step7` from 09:55) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.98 M (1.63 M in · 3.34 M cached · 19 k out) | CHF 3.85 (459 credits) | orchestrator of the run (plan and Steps 1–7, 08:52–10:03, main chat: checks and commits) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |
---

## Cost summary

This feature used 29.83 M tokens, CHF 9.76 (1165 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of plan |
|-------|--------|--------|------------|---------------|
| requirements | Claude Sonnet 5.5, Claude Opus 5.5 | included in 02 and 16 | included in 02 and 16 | included in 02 and 16 |
| plan | Claude Sonnet 5.5 | 2.83 M | CHF 0.79 (94 credits) | 4.9 % |
| implementation | Claude Sonnet 5.5 | 27.00 M | CHF 8.97 (1071 credits) | 56.4 % |
| review | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| pr | N/A | N/A — counted in the PR run | N/A | N/A |
| **Total** | | **29.83 M** | **CHF 9.76 (1165 credits)** | **61.3 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of plan |
|------|-------|--------|------------|---------------|
| Step 1 | Claude Sonnet 5.5 | 1.37 M | CHF 0.42 (50 credits) | 2.6 % |
| Step 2 | Claude Sonnet 5.5 | 2.61 M | CHF 0.58 (69 credits) | 3.6 % |
| Step 3 | Claude Sonnet 5.5 | 2.37 M | CHF 0.59 (71 credits) | 3.7 % |
| Step 4 | Claude Sonnet 5.5 | 6.16 M | CHF 1.43 (170 credits) | 8.9 % |
| Step 5 | Claude Sonnet 5.5 | 4.22 M | CHF 0.87 (104 credits) | 5.5 % |
| Step 6 | Claude Sonnet 5.5 | 2.50 M | CHF 0.58 (70 credits) | 3.7 % |
| Step 7 | Claude Sonnet 5.5 | 2.79 M | CHF 0.65 (78 credits) | 4.1 % |
| orchestrator | Claude Sonnet 5.5 | 4.98 M | CHF 3.85 (459 credits) | 24.2 % |
| CLOSE | Claude Sonnet 5.5 | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total implementation** | | **27.00 M** | **CHF 8.97 (1071 credits)** | **56.4 %** |
# Part 1 · Requirements

## Context

Kids love skins, especially Legendary ones ("something like a costume"), and in Brawl Stars they
are bought, which makes them special. In Hack star every skin is free to pick today. This spec
adds a **Shop** where skins are bought with credits, with a "skin of the day" on offer, and makes
the "unlock everything" hack really unlock every skin. It is F7 in the
[MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md).

**Already in the repository** (found by the requirements stage — reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_12_skins_shop_spec.md) (#8).
- [Basic UI spec](2026_11_21_04_basic_ui_spec.md) — the skins of the fighters with their
  rarities (Default, Epic, Mythic, Legendary), their 3D looks and portraits, the skin choice on
  the fighter screen (S7) and the chosen skins in the saved progress.
- [Hack codes spec](2026_11_21_05_hack_codes_spec.md) — `OPENSESAME` "unlocks every fighter
  and every skin" (S5), `INFINITY` unlimited credits.
- [Unlock and upgrade spec](2026_11_22_09_unlock_and_upgrade_spec.md) — credits earned in
  matches, purchases, "UNLOCKED!" celebrations.
- [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) — the Godot
  architecture document `hack_star_godot/docs/architecture.md` (where the parts are) and how
  to run the game (S12–S14).

**New:**
- Owned skins in the saved progress, skin prices, the Shop screen, the skin of the day.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and the questions to Mattia |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–09) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.
- **S1 — Owned skins:** Every fighter's Default skin is owned; other skins must be bought.
  Skins a player had already chosen before this spec stay owned.
- **S2 — Prices:** Epic 300, Mythic 600, Legendary 1500 credits.
- **S3 — Shop:** A **Shop** button on the home screen opens a screen with every non-default skin:
  picture, skin and fighter name, rarity, and its price or "Owned". Legendary skins glow.
- **S4 — Buy:** **Buy** takes the price from the credits, makes the skin owned with an "NEW SKIN!"
  celebration, and offers to wear it. Without enough credits the button is disabled and says how
  many credits are missing.
- **S5 — Fighter first:** A skin for a locked fighter shows "Unlock <fighter> first" and cannot be
  bought.
- **S6 — Skin of the day:** One skin the player does not own is "Skin of the day" at 30% off,
  shown first in the Shop; it changes every day and is the same all day.
- **S7 — Fighter screen:** Skins not owned show a lock and their price; tapping one still shows
  it on the 3D fighter ("try on"), but **Select** is replaced by **Buy · N C**.
- **S8 — Hacks:** With "unlock everything" every skin is owned; with unlimited credits buying is
  free and the saved credits do not change. Resetting hacks keeps skins bought while a hack was
  on (as for fighters, unlock and upgrade spec S9).
- **S9 — Saved:** Owned skins are saved at once and kept after the browser is closed; progress
  saved before this spec is kept (not reset).
- **S10 — Settings:** Skin prices and the skin-of-the-day discount are in one place.
- ~~**S11 — Documentation:** README, `docs/architecture.md` and the Info vocabulary ("Shop",
  "Skin of the day") are updated.~~ (replaced for the Godot game by S12: it names the documents
  of the Python + Svelte game)
- **S12 — Documentation (Godot):** `hack_star_godot/README.md`,
  `hack_star_godot/docs/architecture.md` and the Info vocabulary ("Shop", "Skin of the day") are
  updated.
- **S13 — Skins bought with a code stay:** Skins bought while INFINITY was active stay owned when
  the code turns off by itself after its 3 days ([spec 16](2026_11_21_16_bug_fixes_spec.md),
  S16), as after resetting the hacks (S8); when OPENSESAME turns off, the skins that were not
  bought are no longer owned. _(added from spec 16, 2026-11-22)_

### Open questions

_None._

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** A **Shop** button on the home screen opens a Shop with the 8 non-default skins (picture, skin and fighter name, rarity, price or "Owned"; Legendary cards glow in gold). Skins cost Epic 300, Mythic 600, Legendary 1500 credits; one unowned skin is "Skin of the day" at 30% off, shown first and kept all day even after it is bought. **Buy** charges the credits, saves the skin in the new `owned_skins` field of the progress (v3 file, with a migration from the already chosen skins and a union across tabs) and shows a "NEW SKIN!" celebration with **Wear it** / **Later**; a missing-credits state, "Unlock <fighter> first" for locked fighters and "free" with INFINITY are covered. On the fighter screen unowned skins show a lock and price, can still be tried on in 3D, and **Select** becomes **Buy · N C**. OPENSESAME owns every skin only while active; bought skins stay, other worn skins fall back to Default. README, architecture, Info vocabulary and "How to play" describe it.
**Differs from the plan:** Small changes only: `GameState.total_trophies`, `selected_skin` and `now` left the public API (`now` became the private `_now()`) to stay within gdlint's 20 public methods, with call sites and tests adapted (D7 still names `GameState.now()`); `REASON_OWNED` was added; `Shop.buy_text` and `Shop.price_text` were added so the Shop and fighter screen share texts; the home `MoreRow` buttons got a 200 px minimum width for the fifth button; the fighter-screen skin button keeps its 190 px height; some new checks sit in existing tests as private helpers because of gdlint's method limit; `test_mvp_flow.gd` needed to own its skin (missed by D15).
**Files:** `game/shop.gd`, `game/fighters.gd`, `game/hacks.gd`, `game/game_state.gd`, `game/save_data.gd`, `scenes/shop.tscn` / `shop.gd`, `scenes/ui/shop_card.*`, `scenes/ui/skin_button.*`, `scenes/fighter_screen.*`, `scenes/home.*`, `FighterPictures`, `Vocabulary`, `ControlsHelp`, `README.md`, `docs/architecture.md`, and tests (`test_shop*.gd`, `test_game_state_shop.gd`, `test_game_state_skins.gd`, `test_save_data_skins.gd`, `test_fighter_screen_skins.gd`, `test_screen_sizes.gd`).
**Left to the author:** no screenshot of the Shop, the celebration or the fighter screen at desktop and phone sizes was taken (headless runs have no renderer) — look at them in a play-test, including the gold glow.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Shop rules, skin ownership rule and prices | ✅ Done | [→ Step 1](#step-1--shop-rules-skin-ownership-rule-and-prices) |
| **2** | Owned skins in the saved progress and `GameState` | ✅ Done | [→ Step 2](#step-2--owned-skins-in-the-saved-progress-and-gamestate) |
| **3** | Buying and the skin of the day in `GameState` | ✅ Done | [→ Step 3](#step-3--buying-and-the-skin-of-the-day-in-gamestate) |
| **4** | Shop screen and the home button | ✅ Done | [→ Step 4](#step-4--shop-screen-and-the-home-button) |
| **5** | "NEW SKIN!" celebration and the offer to wear it | ✅ Done | [→ Step 5](#step-5--new-skin-celebration-and-the-offer-to-wear-it) |
| **6** | Fighter screen: lock, price and **Buy** | ✅ Done | [→ Step 6](#step-6--fighter-screen-lock-price-and-buy) |
| **7** | Final check, README, architecture and vocabulary | ✅ Done | [→ Step 7](#step-7--final-check-readme-architecture-and-vocabulary) |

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
| D1 | **S0 check done.** Every statement fits the Godot game as built (specs 01–09 and 16), and none is revised. What is already there: skins with their rarities in `Fighters` (8 non-default skins: Blaze Lava / Phoenix, Rocko Crystal, Turbo Neon, Frosty Snow King, Luna Galaxy / Supernova, Pixel Glitch; the drawn and picture fighters have only Default), the skin buttons and the **Select** button of the fighter screen (S7), `GameState.selected_skins` saved in `SaveData` (S1, S9), `Hacks.is_skin_unlocked` as a placeholder that is always true (S8), `Hacks.spend` (free with INFINITY, S8), `Celebration` (S4), `GameState.clock` (S6), and `expire_hacks` / `reset_hacks` that touch hacks only (S13). What is new: owned skins in the save, the prices, the Shop screen, the skin of the day. Two points the plan handles without changing Part 1: (a) **S6** says the skin of the day is "the same all day", but the Svelte rule picks from the skins not owned, so buying the skin of the day would make another skin "of the day" at once — D7 keeps the day's pick; (b) **S5** and **S7** meet on the fighter screen for a locked fighter (its **Select** is already "Locked" and **Unlock** sits beside it) — D12 says what shows. The Svelte skin prices of Rare (100) and Super Rare (200) are not in S2 because no skin has those rarities; D2 keeps them in the table. | The plan stage's first check. |
| D2 | **The numbers live in one place, `Shop` (`game/shop.gd`, pure), as constants like `Economy`:** `PRICES` (Rare 100, Super Rare 200, Epic 300, Mythic 600, Legendary 1500 — the Svelte table, so a later Rare skin has a price) and `DAILY_DISCOUNT` 0.3; `price(rarity)`, `daily_price(rarity)` (`roundi(price × 0.7)`: 210, 420, 1050), `skins()` (every non-default skin in catalogue order as `{fighter_id, skin_id}`), `day_number(unix_seconds, utc_offset_minutes)`, `skin_of_the_day(owned, hacks, day)` and `try_buy(credits, price, hacks)`. Not in `MatchSettings`: these are not match numbers. | S2, S6, S10; the same split as spec 09 D2 (prices are constants, a match number is a setting of the instance); `skin_of_the_day` and `try_buy` are the Svelte `skinOfTheDay` and `buySkin` as pure functions of values. |
| D3 | **A skin is owned when** it is the Default skin, or `UNLOCK_ALL` is on, or its key is in the owned list: `Hacks.is_skin_unlocked(fighter_id, skin_id, owned, hacks)` replaces the placeholder (and the line of `test_hacks.gd` that says "skins have no locks yet"). The key is `Fighters.skin_key(fighter_id, skin_id)` = `"<fighter_id>:<skin_id>"` (the ids have no colon), in `Fighters` so `Hacks` does not need `Shop`. A hack never writes into the owned list. | S1, S8, S13; the same shape as `Hacks.is_fighter_unlocked`; the hack effect is computed, not stored, so it goes away with the hack and what was bought stays. |
| D4 | **Saved format:** the version stays **3**; the progress gets an optional field `owned_skins`: a list of the keys of the bought non-default skins. It is checked when read: known fighter and skin, not Default, once each; anything else is left out. **Migration (S1):** a file whose progress has no `owned_skins` (every file of the specs 05–16) gets the skins it had chosen (`selected_skins`, non-default) as owned, in `SaveData`, so the pure rule is tested without a scene. A file that has the field is taken as it is. | S1, S9. No version 4: a new version makes an older build drop the whole file as "newer" (`SaveData`), while an extra optional field costs only that an older build ignores it. The migration only runs when the field is missing, so a skin chosen while a hack was on stays owned only for files from before this spec — afterwards a hack can wear a skin but not keep it (D13). |
| D5 | **In memory** `GameState.owned_skins: Array[String]` holds the same keys (as `unlocked` holds fighter ids); `GameState.owns_skin(fighter_id, skin_id)` applies D3 with the active hacks. A fresh game owns no extra skin (`reset()` empties the list; `SampleProgress` has nothing to add). Tests give a skin by appending its key (as they set credits). | S1; flat and like `unlocked`, so save, merge and tests stay simple (nested typed arrays in a `Dictionary` are not supported by GDScript 4). |
| D6 | `GameState.buy_skin(fighter_id, skin_id)` returns `{ok, reason, missing, cost}` like `unlock` / `upgrade` (spec 09 D5); reasons: `Economy.REASON_CREDITS`, `GameState.REASON_UNKNOWN`, `REASON_OWNED`, and `REASON_LOCKED` (the fighter is locked, S5). It charges the price of the day (D7) or the normal price with `Hacks.spend` (free with INFINITY, credits unchanged, S8), appends the key, saves at once and emits `progress_changed`. `select()` also refuses a skin that is not owned. `try_buy` is `Economy.try_unlock`'s rule for the missing credits (one place, no copy). | S4, S5, S8, S9. |
| D7 | **Skin of the day:** the Svelte rule — the skins not owned (with the hacks counted, so none with OPENSESAME), in catalogue order, number `day mod count` — with the **local** day number (`Shop.day_number(GameState.now(), GameState.utc_offset_minutes)`; `utc_offset_minutes` starts at `Time.get_time_zone_from_system()["bias"]` and a test sets it, as it sets `clock`). **To stay "the same all day" (S6) after it is bought,** `GameState.skin_of_the_day()` remembers the day's pick in memory (the day number and the key): on the same day it returns that pick even when it is now owned (the Shop shows it as "Owned", no other skin takes its place until the next day). The memory is not saved: a restart on the same day after buying it picks again from the skins left. | S6. Without the memory the Svelte behaviour breaks "same all day" on every purchase of the daily skin; saving the pick would add a field for a small gain (listed under Deferred Items). |
| D8 | **Shop screen:** `scenes/shop.tscn` + `shop.gd` (`Screens.SHOP`), one card per skin as `scenes/ui/shop_card.tscn` + `shop_card.gd` (`ShopCard`), on `MenuBackground` like the fighter list: header with Back, "Shop" and the credits chip (`Hacks.credits_amount`), then the skin of the day alone and first in a gold-ribbon card ("SKIN OF THE DAY", "30% off · was 300 C"), then a scrolling grid of the others; the columns follow the width. A card has the picture on a backdrop in the rarity's colour, the skin name, the fighter name, the rarity in its colour, and one of: "Owned" with a tick, "Unlock Frosty first" with a lock, **Buy · 300 C** (**Buy · free** with INFINITY, "Need N more C" and disabled when short). It follows `progress_changed`. The scene holds no rules: texts and states come from `Shop`, `Hacks` and `GameState`. | S3, S4, S5, S6. |
| D9 | **Glow of Legendary skins:** a gold border and a soft gold `shadow_*` on the card's `StyleBoxFlat` (the card's own style, in code like `FighterCard` does for its backdrop), no shader and no asset. | S3; the cheapest "glow" that also works with the Compatibility renderer on the web. |
| D10 | **Pictures:** the skins' pictures come from `FighterPictures` (rendered once off-screen, cached in `GameState.pictures`); a new `FighterPictures.ensure_shop(host)` renders the pictures of `Shop.skins()` that are not cached yet (the fighter screen already renders the skins of one fighter, `ensure_skins`). No imported art. | S3; reuse; art stays built in code (guideline). |
| D11 | **The home button:** **Shop** is a fifth button in the home screen's `MoreRow` (a wrapping row, so it fits the five sizes) with the existing drawn `coin` icon (no new icon, no licence); `Screens.SHOP` is the one way in. | S3; spec 09 D4's icons; no new art. |
| D12 | **Buying and wearing, in the Shop (S4):** **Buy** takes the credits and shows the celebration "NEW SKIN!" (`Celebration`, the skin and fighter name under it) with two buttons, **Wear it** (`GameState.select(fighter, skin)`; the home fighter becomes this one) and **Later** (closes it); the card turns to "Owned" at once. **On the fighter screen (S7)** the previewed skin that is not owned replaces **Select** with **Buy · N C**; after buying, the same "NEW SKIN!" pop shows and **Select** is there at once for the previewed skin — that is the offer to wear it. For a **locked fighter** (S5) the replacing button is disabled and reads "Unlock Frosty first" (the fighter's own **Unlock** stays beside it). Skin buttons that are not owned show a lock icon and the price in their third line. | S4, S5, S7. |
| D13 | **A chosen skin that is not owned falls back to Default:** `_keep_usable_skins()` in `GameState` (like `_keep_usable_selection` for fighters), run after `expire_hacks`, `reset_hacks`, `sync_from_store` and `load_saved`: when OPENSESAME ends, a skin that was only worn under it is replaced by Default for that fighter; a bought skin stays (S13). | S8, S13; a fighter must never wear a skin the player does not own. |
| D14 | **Tabs:** `_merge` (write) and `_lay_over` (read) take the **union** of the owned skins, like `unlocked`; credits stay this tab's, as in spec 16 D7 (so two tabs can both pay for the same skin once — the known limit of that design). | S9; spec 16 D7. |
| D15 | **Tests that choose a skin** (`test_game_state.gd`, `test_game_state_save.gd`, `test_save_tabs.gd`, `test_hack_expiry.gd`, `test_fighter_screen.gd`, `test_home.gd`, `test_arena.gd`, `test_match_arena.gd`, `test_result_screen.gd`) own it first (append the key, D5); Step 2 adapts them, as spec 09 Step 4 adapted the match tests. | S1; the old tests chose any skin freely. |
| D16 | **No new dependency, art, music or licence.** New visible text is English in the scenes (the game has no translations yet; spec 15 adds the languages and moves all texts). The Info vocabulary gets "Shop" and "Skin of the day" (S12) and `ControlsHelp.how_to_play()` a short "Shop" section, with the numbers read from `Shop`. | `architecture.md` *Languages*; S12. |

---

## Step 1 — Shop rules, skin ownership rule and prices

### Goal
The skin prices, the discount, the skin of the day, the buying rule and the ownership rule exist as pure code with tests (S2, S5, S6, S8, S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Fighters.skin_key(fighter_id, skin_id)` (D3) and `Hacks.is_skin_unlocked(fighter_id, skin_id, owned, hacks)` in place of the placeholder: Default skin, `UNLOCK_ALL`, or key in `owned`; update the line in `tests/test_hacks.gd`.
- [x] `game/shop.gd` (`Shop`, `extends RefCounted`, static functions, D2): `PRICES`, `DAILY_DISCOUNT`, `price`, `daily_price`, `skins()`, `day_number`, `skin_of_the_day`, `try_buy` returning `{ok, cost, missing, reason}` with the credits rule of `Economy.try_unlock` (call it, do not copy it; free with INFINITY).
- [x] `tests/test_shop.gd`: the price table (Epic 300, Mythic 600, Legendary 1500), the daily prices 210 / 420 / 1050, `skins()` has the 8 skins in catalogue order and no Default, `day_number` around midnight with offsets (+120 and −300 minutes) and its steady value through one local day, `skin_of_the_day` (same all day, changes the next day, skips owned skins, none when everything is owned or with OPENSESAME), `try_buy` (enough, short with `missing`, free with INFINITY); `tests/test_hacks.gd`: a Default skin, an owned skin, a skin not owned, OPENSESAME.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select shop`, `-Select hacks`, `-Select fighters` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 08:57
**Done (2026-11-27 · ~5 min · Claude Sonnet 5.5)** — `Fighters.skin_key`, `Hacks.is_skin_unlocked(fighter, skin, owned, hacks)` (Default, OPENSESAME or bought key), and the pure `Shop` (`PRICES`, `DAILY_DISCOUNT`, `price`, `daily_price`, `skins`, `day_number`, `skin_of_the_day` returning `{}` when none is left, `try_buy` calling `Economy.try_unlock`); `try_buy`'s parameter is `skin_price` so it does not shadow `Shop.price`. Pure rules, no scene: tested without screenshots. `test.ps1 -Select shop` 13/13, `hacks` 11/11, `fighters` 26/26 and `lint.ps1` OK · 1.37 M · CHF 0.42

---

## Step 2 — Owned skins in the saved progress and `GameState`

### Goal
`GameState` keeps the owned skins, saves them at once, reads old saves without losing the skins already chosen, and never lets a fighter wear a skin that is not owned (S1, S8, S9, S13).

### Tasks
- [x] Record the start time in Notes below.
- [x] `SaveData`: the `owned_skins` field of the progress (D4) written by `GameState.save()`, read and checked in `_read_progress`, and the migration from `selected_skins` when the field is missing; the class comment and the format line say so.
- [x] `GameState` (D5, D6, D13, D14): `owned_skins`, `owns_skin`, `reset()` empties it, `_lay_over` and `_merge` take the union, `save()` writes it, `select()` refuses a skin that is not owned, `_keep_usable_skins()` after `expire_hacks`, `reset_hacks`, `sync_from_store` and `load_saved`.
- [x] Adapt the tests listed in D15 so they own the skin they choose.
- [x] `tests/test_save_data_skins.gd` (the field written and read; unknown fighter, unknown skin, Default, a duplicate and a wrong type left out; a v3 file without the field gets its chosen skins; a v1 and v2 file likewise; a file with the field is not extended) and `tests/test_game_state_skins.gd` (`owns_skin` for Default, bought and OPENSESAME; `select` refuses a skin not owned and accepts an owned one; the save and reload keeps the skins; two tabs union; after OPENSESAME ends a skin worn only under it is Default again and a skin in the owned list stays).
- [x] Check: `tools/test.ps1 -Select game_state`, `-Select save`, `-Select hack` and the adapted tests pass, then `tools/lint.ps1`.

### Notes
Started: 2026-11-27 09:00
**Done (2026-11-27 · ~6 min · Claude Sonnet 5.5)** — `SaveData` reads and checks `owned_skins` and migrates a progress without it from its chosen skins (a v1 file has no progress, so nothing to migrate); `GameState` has `owned_skins`, `owns_skin`, the union in `_lay_over` / `_merge`, the field in `save()`, `select()` refusing a skin not owned and `_keep_usable_skins()` after `expire_hacks`, `reset_hacks`, `sync_from_store` and `load_saved`; the D15 tests own the skin they choose, and `test_save_data_v2.gd` / `test_save_data_v3.gd` expect the new field. `GameState` now has exactly 20 public methods (the gdlint limit): Step 3's three new public methods (`skin_of_the_day`, `skin_price`, `buy_skin`) need room first (see Deferred Items). Pure rules, no scene: tested without screenshots. `test.ps1 -Select` `game_state` 48/48, `save` 52/52, `hack` all pass (`hack_expiry` 14/14, `hacks` 11/11), `fighter_screen` 26/26, `home` 24/24, `arena` 54/54, `result_screen` 8/8, `skins` 18/18, and `lint.ps1` OK · 2.61 M · CHF 0.58

---

## Step 3 — Buying and the skin of the day in `GameState`

### Goal
`GameState` buys a skin for its price (the daily price for the skin of the day), free with unlimited credits, and keeps the day's pick all day (S4, S5, S6, S8, S9, S13).

### Tasks
- [x] Record the start time in Notes below.
- [x] `GameState.utc_offset_minutes` (from `Time.get_time_zone_from_system()["bias"]`; `reset()` takes it again), `GameState.skin_of_the_day()` with the in-memory pick of the day (D7) and `GameState.skin_price(fighter_id, skin_id)` (the daily price for the pick, else `Shop.price`).
- [x] `GameState.buy_skin(fighter_id, skin_id)` (D6): refuses unknown, owned, locked-fighter and short credits with `{ok, reason, missing, cost}` and changes nothing; on success charges with `Hacks.spend`, appends the key, saves, emits `progress_changed`.
- [x] `tests/test_game_state_shop.gd`: buying with enough and too few credits (the missing number), the daily skin at 210 and the same skin at 300 the next day, the pick stays the same all day and after it is bought, a skin of a locked fighter cannot be bought (S5) but can once the fighter is unlocked, free with INFINITY with the credits unchanged, saved and reloaded, bought skins stay after `expire_hacks` of INFINITY after its 3 days and after `reset_hacks` (S13), skins that were not bought are not owned when OPENSESAME ends, `progress_changed` emitted once per purchase.
- [x] Check: `tools/test.ps1 -Select game_state` and `tools/lint.ps1` pass.

### Notes
Started: 2026-11-27 09:07
**Done (2026-11-27 · ~6 min · Claude Sonnet 5.5)** — `GameState.utc_offset_minutes`, `skin_of_the_day()` (the day's pick kept in memory, not cached when empty), `skin_price()` and `buy_skin()` (`REASON_OWNED` added; checks unknown → owned → locked fighter → credits). Room for the 3 new public methods (the Deferred Item): `total_trophies()` became `Trophies.total(per_fighter)`, `selected_skin()` is read as `GameState.selected_skins[GameState.selected_fighter]` and `now()` became the private `_now()` (outside code reads `int(GameState.clock.call())`); call sites in `home.gd`, `arena.gd`, `match_arena.gd`, `hack_screen.gd` and 14 tests changed, behaviour the same; `GameState` has 20 public methods again. D7 and the old Step 2 note still say `GameState.now()` — it is `_now()` now. With INFINITY `buy_skin` returns the normal `cost` (as `unlock`); only the credits stay unchanged. `test_mvp_flow.gd` (missed by Step 2's D15) now owns Blaze Lava before choosing it. Pure state, no scene: tested without screenshots. `test.ps1 -Select` `game_state` 61/61 (13 new in `test_game_state_shop.gd`), `trophies` 24/24, `hack` 64/64, `save` 52/52, `fighter_screen` 26/26, `home` 24/24, `arena` 54/54, `result_screen` 8/8, `match` 59/59, `mvp` 1/1, and `lint.ps1` OK · 2.37 M · CHF 0.59

---

## Step 4 — Shop screen and the home button

### Goal
Players open the **Shop** from the home screen and see every non-default skin with its picture, names, rarity and price or "Owned", the skin of the day first and Legendary skins glowing; **Buy** works (S3, S4, S5, S6).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Screens.SHOP`, `scenes/shop.tscn` / `shop.gd` and `scenes/ui/shop_card.tscn` / `shop_card.gd` (D8, D9): header, credits chip, the skin of the day alone first with the ribbon and the discount line, the grid of the others, card states "Owned" / "Unlock <fighter> first" / **Buy** (enabled, "Buy · free", "Need N more C"), the gold glow for Legendary, follows `progress_changed`; **Buy** calls `GameState.buy_skin` (the celebration comes in Step 5). The pictures: `FighterPictures.ensure_shop` (D10).
- [x] `home.tscn` / `home.gd`: **Shop** button in `MoreRow` with the `coin` icon (D11), opens `Screens.SHOP`.
- [x] `tests/test_shop_screen.gd`: 8 cards, the skin of the day first (and not twice), the texts of every state, Legendary cards have the glow style and the others not, a buy changes the card to "Owned" and the credits chip, Back goes home; `test_screens.gd` lists `Screens.SHOP`; `test_home.gd`: the Shop button opens the shop; `test_screen_sizes.gd`: the shop and the home (with the fifth button) at the five sizes, with the 44 px / 14 px minimum check.
- [x] Check: `tools/test.ps1 -Select shop`, `-Select screen`, `-Select home` and `tools/lint.ps1` pass; the Shop is looked at in a screenshot at a desktop and a phone size when a renderer is available (headless runs cannot take it).

### Notes
Started: 2026-11-27 09:14
**Done (2026-11-27 · ~24 min · Claude Sonnet 5.5)** — `Screens.SHOP`, `shop.tscn` / `shop.gd` and `ShopCard` (`scenes/ui/shop_card.*`): header with Back and the credits chip, the skin of the day alone and first with a gold ribbon and "30% off · was N C", the other 7 skins in a scrolling grid (the 8 cards stay, the daily one moves to its box, so a bought daily skin stays first as "Owned"), states "Owned" / "Unlock <fighter> first" / **Buy** ("Buy · N C", "Buy · free", disabled "Need N more C"), a gold border and soft gold shadow for Legendary cards, follows `progress_changed`; `Shop.buy_text` (new, pure, so the fighter screen of Step 6 reuses the same texts), `FighterPictures.ensure_shop`, and the **Shop** button (`coin` icon) in the home `MoreRow`. The fifth button made the home column too tall at phone landscape, so the five `MoreRow` buttons have a minimum width of 200 (was 260; Training and Fighters keep their natural ~250) and three fit in a row. `test_home.gd` is at gdlint's 20 test methods: the Shop button is checked in the Fighters test (now `test_fighters_and_shop_open_their_screens_by_click_and_by_touch`). No renderer in headless runs: no screenshot at a desktop and a phone size (layout and state tests at the five sizes instead, with the 44 px / 14 px check). `test.ps1 -Select` `shop` 38/38 (11 new in `test_shop_screen.gd`, 1 in `test_shop.gd`), `test_screen_sizes.gd` 19/19, `home` 24/24, `fighter_list` 12/12, `screens` 7/7, and `lint.ps1` OK · 6.16 M · CHF 1.43
---

## Step 5 — "NEW SKIN!" celebration and the offer to wear it

### Goal
After **Buy** in the Shop a "NEW SKIN!" celebration shows the skin and offers to wear it (S4).

### Tasks
- [x] Record the start time in Notes below.
- [x] In `shop.tscn` / `shop.gd`: after a successful buy a panel with the `Celebration` pop ("NEW SKIN!", the skin name and the fighter name under it) and the buttons **Wear it** (`GameState.select`, then the panel closes and the home fighter is the new skin) and **Later**; a tap beside it also closes it; it never covers the credits chip or **Back**.
- [x] `tests/test_shop_screen.gd` (or `test_shop_celebration.gd`): the panel shows once per purchase with the right names, **Wear it** sets `GameState.selected_fighter` and its skin, **Later** changes nothing, no panel when the buy is refused; five-size layout of the open panel in `test_screen_sizes.gd`.
- [x] Check: `tools/test.ps1 -Select shop`, `-Select screen` and `tools/lint.ps1` pass.

### Notes
Started: 2026-11-27 09:39
**Done (2026-11-27 · ~10 min · Claude Sonnet 5.5)** — `shop.tscn` has a `Celebration` layer (below the header, so the credits chip and Back stay free) with a dim backdrop and a `CardPanel` holding "NEW SKIN!", the skin and fighter name, **Wear it** and **Later**; `shop.gd` shows it after a successful `GameState.buy_skin` only (refused buys show nothing), plays the `Celebration` pop and stars, **Wear it** calls `GameState.select` and closes, **Later** and a tap or touch beside the panel just close (the panel takes its own taps). `CenterContainer` has `mouse_filter` pass so a tap beside the panel bubbles to the layer. New `tests/test_shop_celebration.gd` (7 tests: refused buy, names, once per purchase, Wear it, Later, tap beside vs on the panel, touch); the five-size layout of the open panel (inside the screen, clear of the header, 44 px / 14 px minimum) is in `test_shop_fits_every_size` through a private helper, because `test_screen_sizes.gd` is at gdlint's 20 public methods. No renderer in headless runs: no screenshot. `test.ps1 -Select` `shop` 45/45 and `test_screen_sizes` 23/23 (not the broad `screen`), and `lint.ps1` OK · 4.22 M · CHF 0.87

---

## Step 6 — Fighter screen: lock, price and **Buy**

### Goal
On the fighter screen skins that are not owned show a lock and their price, can still be tried on in 3D, and **Select** becomes **Buy · N C** for them (S5, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `SkinButton`: a lock icon and the price line (the skin's price, "free" with INFINITY) for a skin that is not owned, updated when ownership changes; the picture and the preview behaviour stay.
- [x] `fighter_screen.tscn` / `.gd` (D12): a `BuySkinButton` that replaces **Select** while the previewed skin is not owned — **Buy · 300 C**, "Buy · free", "Need N more C" (disabled), and for a locked fighter disabled "Unlock <fighter> first"; **Buy** calls `GameState.buy_skin` and shows the "NEW SKIN!" pop (the `_unlocked_label` with another text), then **Select** is shown for the previewed skin; the screen follows `progress_changed` (a hack or another tab) and keeps the layout at the five sizes.
- [x] Tests: `tests/test_fighter_screen_skins.gd` (the lock and price on skin buttons, the try-on still changes the 3D fighter, **Select** vs **Buy** by ownership and by hack, the disabled texts, buying makes **Select** work, a locked fighter's skin cannot be bought, the daily price shows on the button of the skin of the day); `test_screen_sizes.gd`: the fighter screen with a not-owned skin previewed at the five sizes.
- [x] Check: `tools/test.ps1 -Select fighter`, `-Select screen` and `tools/lint.ps1` pass.

### Notes
Started: 2026-11-27 09:49
**Done (2026-11-27 · ~7 min · Claude Sonnet 5.5)** — `SkinButton.set_lock(price_text)` (a `LockBadge` in its top-right corner and the price as a third text line, empty text takes both away; `is_locked()`), `Shop.price_text` (new, pure: "300 C" or "free"), and `BuySkinButton` on the fighter screen: `_refresh_skins()` (run by `_refresh`, so by `progress_changed`, and by every try-on) shows **Buy · N C** / "Buy · free" / disabled "Need N more C" / disabled "Unlock <fighter> first" (with the fighter's **Unlock** beside it) in place of **Select** while the previewed skin is not owned; **Buy** calls `GameState.buy_skin` and plays the pop with "NEW SKIN!" (the `_unlocked_label` text is now set by `_celebrate(message)`, "UNLOCKED!" for a fighter), after which **Select** shows for the skin. The skin button keeps its 190 px height: 210 pushed **Select** off the phone landscape screen (the picture has a little less room under the third line). `test_fighter_screen.gd` expects the price line now. `test_screen_sizes.gd` is at gdlint's 20 public methods: the not-owned skin tried on (Buy in place of Select, lock and price, 44 px / 14 px check) is in the two fighter-screen tests through the private `_assert_buy_skin_fits` (unlocked fighter and locked fighter). No renderer in headless runs: no screenshot. `test.ps1 -Select` `fighter` 119/119 (11 new in `test_fighter_screen_skins.gd`), `test_screen_sizes` 23/23 (not the broad `screen`), `shop` 45/45, `home` 24/24, and `lint.ps1` OK · 2.50 M · CHF 0.58

---

## Step 7 — Final check, README, architecture and vocabulary

### Goal
What worked before still works, and the documents and the Info page describe the Shop, owned skins and the skin of the day (S9, S12).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md` (a short section on skins and the Shop, the prices and the daily discount, the hack effects, `-Select`) and `hack_star_godot/docs/architecture.md` (*Screens*: `shop.tscn` and the home **Shop** button, the fighter screen's skin buttons and **Buy**; `scenes/ui/` the shop card; *Game rules*: `Shop`, the new `Hacks.is_skin_unlocked`, `Fighters.skin_key`; *Saved progress*: `owned_skins`, the migration and the union across tabs; *Tests*; the "Spec order" mark).
- [x] Info: `Vocabulary` gets "Shop" and "Skin of the day", "Skin" says that skins are bought in the Shop; `ControlsHelp.how_to_play()` gets a "Shop" section (prices and the discount read from `Shop`); `test_vocabulary.gd` and `test_controls_help.gd` are extended.
- [x] `hack_star_godot/.specs/features/README.md`: this spec's row is `implemented`.
- [x] Check: the whole `hack_star_godot\tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass.

### Notes
Started: 2026-11-27 09:55
**Done (2026-11-27 · ~7 min · Claude Sonnet 5.5)** — README has a "Skins and the Shop" section (prices, daily discount, Shop and fighter-screen buying, hack effects, `-Select`) and the outdated lines about skins in the hack sections are fixed (skins bought stay, owned skins are merged across tabs, saved list); `docs/architecture.md` has the Shop screen row, the home **Shop** button, the fighter screen's lock, price and **Buy**, `ShopCard`, `Shop`, `Fighters.skin_key`, `Hacks.is_skin_unlocked`, `owned_skins` with the migration and the union, the new `GameState` skin methods, the tests and the Spec order mark; Info has the words "Shop" and "Skin of the day" (26 words, "Skin" and "Credits" updated) and a "Shop" section of "How to play" (7 sections, numbers read from `Shop`). The row of this spec in `features/README.md` is `implemented`. Full `test.ps1` 753/753 (91 scripts), `lint.ps1` OK, `export_web.ps1` OK · 2.79 M · CHF 0.65

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| Saving the skin of the day over a restart | The pick is kept in memory for the day (D7); a restart on the same day after buying it picks again. Saving it needs one more field for a small gain | none |
| Skins for the drawn and picture fighters, Rare and Super Rare skins | None exist; their prices are in `Shop.PRICES` already | none |
| Credits shared between tabs (two tabs paying for one skin) | The known limit of the merge of spec 16 D7 (credits stay this tab's) | none |
| A shop icon of its own | The coin icon is enough (D11); a drawn icon can replace it in one line | none |
| Translations of the new texts | The game has no languages yet | 15 |
| Room for Step 3's `GameState` methods under gdlint's 20 public methods (`GameState` has exactly 20 after Step 2) | Done in Step 3: `total_trophies`, `selected_skin` and `now` left the public API (see Step 3 Notes) | this spec, Step 3 |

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
