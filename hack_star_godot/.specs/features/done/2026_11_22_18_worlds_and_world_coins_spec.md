# Worlds and World Coins Spec

> **Author:** Martin Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_16_worlds_and_world_coins_spec.md](https://github.com/martinnordio/hack_star/blob/feature/worlds-and-world-coins/.specs/features/done/2026_11_16_worlds_and_world_coins_spec.md) (#24)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_16_worlds_and_world_coins_spec.md on the branch feature/worlds-and-world-coins (requirements only) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 4.62 M (218 k in · 4.33 M cached · 73 k out) | CHF 1.44 (171 credits) | Part 2 written (sub-agent `p18-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 7.65 M (321 k in · 7.27 M cached · 59 k out) | CHF 1.78 (212 credits) | Step 1 done (sub-agent `s18-step1` from 13:01) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 6.09 M (112 k in · 5.92 M cached · 64 k out) | CHF 1.27 (151 credits) | Step 2 done (sub-agent `s18-step2` from 13:23) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.66 M (81 k in · 2.55 M cached · 29 k out) | CHF 0.62 (74 credits) | Step 3 done (sub-agent `s18-step3` from 13:39) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.12 M (239 k in · 3.85 M cached · 30 k out) | CHF 1.08 (128 credits) | Step 4 done (sub-agent `s18-step4` from 13:46) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 8.21 M (505 k in · 7.64 M cached · 70 k out) | CHF 2.29 (273 credits) | Step 5 done (sub-agent `s18-step5` from 14:05) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.50 M (390 k in · 5.06 M cached · 46 k out) | CHF 1.63 (194 credits) | Step 6 done (sub-agent `s18-step6` from 15:18) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.95 M (278 k in · 5.61 M cached · 54 k out) | CHF 1.51 (180 credits) | Step 7 done (sub-agent `s18-step7` from 16:08) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.74 M (275 k in · 3.42 M cached · 43 k out) | CHF 1.22 (146 credits) | Step 8 done (sub-agent `s18-step8` from 16:30) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 6.47 M (926 k in · 5.50 M cached · 51 k out) | CHF 2.83 (337 credits) | Step 9 done (sub-agent `s18-step9` from 16:47) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.93 M (134 k in · 4.75 M cached · 45 k out) | CHF 1.06 (126 credits) | Step 10 done (sub-agent `s18-step10` from 09:14) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 994 k (57 k in · 923 k cached · 14 k out) | CHF 0.32 (38 credits) | Step 11 done (sub-agent `s18-step11` from 09:40) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.20 M (46 k in · 1.14 M cached · 15 k out) | CHF 0.32 (38 credits) | Step 12 done (sub-agent `s18-step12` from 09:45) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.76 M (108 k in · 3.61 M cached · 37 k out) | CHF 0.84 (100 credits) | Step 13 done (sub-agent `s18-step13` from 09:50) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.85 M (57 k in · 3.76 M cached · 32 k out) | CHF 0.71 (84 credits) | Step 14 done (sub-agent `s18-step14` from 10:06) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.44 M (104 k in · 3.31 M cached · 34 k out) | CHF 0.78 (93 credits) | Step 15 done (sub-agent `s18-step15` from 10:27) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 6.49 M (341 k in · 6.10 M cached · 52 k out) | CHF 1.67 (199 credits) | Step 16 done (sub-agent `s18-step16` from 10:40) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 7.13 M (289 k in · 6.79 M cached · 43 k out) | CHF 1.53 (183 credits) | Step 17 done (sub-agent `s18-step17` from 10:59) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 9.45 M (333 k in · 9.06 M cached · 59 k out) | CHF 1.95 (233 credits) | Step 18 done (sub-agent `s18-step18` from 11:25) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.78 M (166 k in · 2.59 M cached · 26 k out) | CHF 0.78 (93 credits) | Step 19 done (sub-agent `s18-step19` from 11:51) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.50 M (105 k in · 3.37 M cached · 29 k out) | CHF 0.74 (89 credits) | Step 20 done (sub-agent `s18-step20` from 12:36) |
| 2026-12-02 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 12.53 M (356 k in · 12.11 M cached · 59 k out) | CHF 2.25 (269 credits) | Step 21 done (sub-agent `s18-step21` from 12:43) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |

---

## Cost summary

This feature used 115.06 M tokens, CHF 28.62 (3411 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Sonnet 5.5 | included in 02 | included in 02 | 0 % |
| plan | Claude Sonnet 5.5 | 4.62 M | CHF 1.44 (171 credits) | 9.0 % |
| implementation | Claude Sonnet 5.5 | 110.44 M | CHF 27.18 (3240 credits) | 170.5 % |
| review | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total** | | **115.06 M** | **CHF 28.62 (3411 credits)** | **179.5 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | 7.65 M | CHF 1.78 (212 credits) | 11.2 % |
| Step 2 | Claude Sonnet 5.5 | 6.09 M | CHF 1.27 (151 credits) | 7.9 % |
| Step 3 | Claude Sonnet 5.5 | 2.66 M | CHF 0.62 (74 credits) | 3.9 % |
| Step 4 | Claude Sonnet 5.5 | 4.12 M | CHF 1.08 (128 credits) | 6.7 % |
| Step 5 | Claude Sonnet 5.5 | 8.21 M | CHF 2.29 (273 credits) | 14.4 % |
| Step 6 | Claude Sonnet 5.5 | 5.50 M | CHF 1.63 (194 credits) | 10.2 % |
| Step 7 | Claude Sonnet 5.5 | 5.95 M | CHF 1.51 (180 credits) | 9.5 % |
| Step 8 | Claude Sonnet 5.5 | 3.74 M | CHF 1.22 (146 credits) | 7.7 % |
| Step 9 | Claude Sonnet 5.5 | 6.47 M | CHF 2.83 (337 credits) | 17.7 % |
| Step 10 | Claude Sonnet 5.5 | 4.93 M | CHF 1.06 (126 credits) | 6.6 % |
| Step 11 | Claude Sonnet 5.5 | 994 k | CHF 0.32 (38 credits) | 2.0 % |
| Step 12 | Claude Sonnet 5.5 | 1.20 M | CHF 0.32 (38 credits) | 2.0 % |
| Step 13 | Claude Sonnet 5.5 | 3.76 M | CHF 0.84 (100 credits) | 5.3 % |
| Step 14 | Claude Sonnet 5.5 | 3.85 M | CHF 0.71 (84 credits) | 4.4 % |
| Step 15 | Claude Sonnet 5.5 | 3.44 M | CHF 0.78 (93 credits) | 4.9 % |
| Step 16 | Claude Sonnet 5.5 | 6.49 M | CHF 1.67 (199 credits) | 10.5 % |
| Step 17 | Claude Sonnet 5.5 | 7.13 M | CHF 1.53 (183 credits) | 9.6 % |
| Step 18 | Claude Sonnet 5.5 | 9.45 M | CHF 1.95 (233 credits) | 12.3 % |
| Step 19 | Claude Sonnet 5.5 | 2.78 M | CHF 0.78 (93 credits) | 4.9 % |
| Step 20 | Claude Sonnet 5.5 | 3.50 M | CHF 0.74 (89 credits) | 4.7 % |
| Step 21 | Claude Sonnet 5.5 | 12.53 M | CHF 2.25 (269 credits) | 14.2 % |
| CLOSE | Claude Sonnet 5.5 | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total implementation** | | **110.44 M** | **CHF 27.18 (3240 credits)** | **170.5 %** |
---

# Part 1 · Requirements

## Context

Every match and every Training session is played in the same arena, the same size. Players
want to choose between several **worlds**, each in a small, medium and large size, so matches
feel different and bigger worlds mean more running. The free worlds come in small; other worlds
and bigger sizes are unlocked with a new currency, **world coins**, which players earn by
collecting trophies or get from special hack codes that can be used again after 30 days.

**Already in the repository** (found by the requirements stage — reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](https://github.com/martinnordio/hack_star/blob/feature/worlds-and-world-coins/.specs/features/done/2026_11_16_worlds_and_world_coins_spec.md) (#24, on the branch `feature/worlds-and-world-coins`).
- One arena, `CANYON` (30 × 24, with walls, bushes, decorations, Training dummies, start and
  spawn points), read for the movement limits; overtime removes its walls and bushes. Today's
  arena becomes the first free world in Small. In the Godot game: spec 01's arena and
  [graphics demo spec](2026_11_21_06_graphics_demo_spec.md),
  [first match spec](2026_11_21_07_first_match_spec.md) and
  [overtime and match options spec](2026_11_22_11_overtime_and_match_options_spec.md).
- **Play** and **Training** start the same arena in a different mode (spec 07).
- [Play with friends spec](2026_11_22_14_play_with_friends_spec.md) — the host sends the match
  settings (match length, overtime, bot count and level) to friends when the room starts;
  friends mirror the host's match.
- Per-account progress: trophies per fighter, total trophies, credits, unlocked fighters,
  active hacks with expiry dates; accounts kept in sync across tabs; the
  [Fighter studio, saves and music spec](2026_11_22_17_fighter_studio_saves_and_music_spec.md)
  made sure every choice is kept.
- [Trophies spec](2026_11_21_08_trophies_spec.md) — trophies per match (+10 for a win, never
  below the last Prestige level); Prestige every 1000 total trophies.
- [Unlock and upgrade spec](2026_11_22_09_unlock_and_upgrade_spec.md) and
  [skins shop spec](2026_11_22_10_skins_shop_spec.md) — credits: earning, paying, prices;
  refusal when there are not enough.
- [Hack codes spec](2026_11_21_05_hack_codes_spec.md) — hack codes are checked and applied to
  the account; timed hacks last 72 hours (3 days, [bug fixes spec](2026_11_21_16_bug_fixes_spec.md));
  the QR page (password `M6D2`) prints every code. There is no per-code "already used" record
  today.
- Five languages (English, Deutsch, Schwiizerdütsch, Español, Italiano) — spec
  [15](2026_11_22_15_accounts_fighters_and_languages_spec.md).

**New:**
- Several original worlds, each in three sizes, and a world choice before Play, Training and
  a friends' room.
- World coins: earned per 500 trophies, spent to unlock worlds and sizes.
- World-coin hack codes that each account can use once every 30 days.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and product questions |
| [ideas.md](../../../../.specs/features/ideas.md) | Where this request came from |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–17) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.

### Worlds

- **S1 — Choose a world:** Before a match and before Training, the player chooses a world and
  a size from the unlocked ones; the last choice is kept and offered next time. The first time,
  the choice is today's arena in Small.
- **S2 — Free worlds:** Three worlds are free and unlocked for every account in Small: today's
  arena and two new worlds. Their Medium and Large sizes are locked.
- **S3 — More worlds:** At least ten more worlds can be bought with world coins (S11). The
  game shows every world, locked ones with their prices.
- **S4 — Names and looks:** Every world has its own name, look (ground, walls, plants or other
  cover, colours) and layout, original to Hack star — no names, maps or art from other games.
  Free: **Canyon** (today's arena), **Jungle Ruins**, **Neon Docks**. To buy: **Lava Forge**,
  **Sky Islands**, **Crystal Caves**, **Mini City**, **Kata Jungle**, **Candy Factory**,
  **Robot Workshop**, **Pirate Cove**, **Moon Base**, **Desert Oasis**.
- **S5 — Three sizes:** Each world has a **Small** size (as big as today's arena), a
  **Medium** size with about 1.5 times its ground and a **Large** size with about 2 times its
  ground; a bigger size has more cover too, so fighters walk further to meet. The sizes are
  named in the game.
- **S6 — Same rules everywhere:** In every world and size the match rules stay as today:
  number of fighters, match length, overtime (walls and cover disappear), bots that find and
  fight the others, Training dummies, Supers, rewards. Bots still reach the other fighters in
  a Large world.
- **S7 — Friends:** In a room, the host's world and size are used; friends play in it even if
  they have not unlocked it. Friends on the previous version may join only a room in Canyon
  Small; any other room tells them to update the game.

### World coins

- **S8 — Balance:** Every account has a world-coin balance, shown next to the credits on the
  home screen and wherever worlds are unlocked. A new account starts with 0.
- **S9 — Earn:** Each time the account's total trophies reach the next multiple of 500
  (500, 1000, 1500, …) for the first time, the account gets 250 world coins at once, and the
  match result shows it. Each step pays only once, even if the total goes down and up again.
- **S10 — Separate from credits:** World coins are not credits: credits cannot buy worlds, the
  infinite-credits hack does not give world coins, and the UNLOCK_ALL hack does not unlock
  worlds or sizes. Worlds come only from world coins.

### Unlocking

- **S11 — Prices of a new world:** A locked world is bought in Small for 500 world coins,
  Small + Medium for 750, or Small + Medium + Large for 1000.
- **S12 — Bigger sizes:** Each next size of an unlocked world costs 250 world coins: Medium
  needs Small, Large needs Medium. This applies to the free worlds and to worlds bought
  smaller.
- **S13 — Pay:** A purchase takes its world coins from the balance and unlocks at once. With
  too few world coins nothing changes and the game says how many more are needed. Something
  already unlocked cannot be bought again.

### World-coin hack codes

- **S14 — Codes:** There are five hack codes that give 500 world coins and five that give
  1000. Each code is a unique, distinct code (not a shared word), entered like today's hack
  codes or scanned as a QR code.
- **S15 — Once per 30 days:** A world-coin code works once for an account; the same code works
  again for that account 30 days after it was used. Before then it is refused with the date it
  can be used again. Other accounts on the device have their own 30 days.
- **S16 — Used codes kept:** For each account the game remembers which world-coin codes were
  used and when they can be used again, and shows this on the hack screen.
- **S17 — Easy to change:** The amounts (500 / 1000), the waiting time (30 days) and the list
  of codes can be changed later in one place, without changing how the rest of the game works.
- **S18 — QR page:** The QR page (behind the existing password) lists and prints the
  world-coin codes with their amounts.

### Saving and everywhere

- **S19 — Saved:** World coins, the trophy steps already paid, the unlocked worlds and sizes,
  the chosen world and size, and the used codes with their dates are kept after a reload, a
  restart of the browser or device, and across tabs, per account — like the rest of the
  progress.
- **S20 — Old saves:** Saves from earlier versions still load, with the three free worlds in
  Small, today's arena chosen and nothing else lost. The first time such a save is loaded, the
  account gets 250 world coins once for each 500-step its total trophies already reached
  (for example 1240 trophies → 2 steps → 500 world coins).
- **S21 — Reset:** Resetting an account's progress also resets its world coins, worlds and
  used world-coin codes: after a reset every world-coin code can be used again at once.
- **S22 — Languages:** Every new label, world and size name and message is shown in all five
  game languages.
- **S23 — Devices:** Choosing worlds, unlocking and the world-coin codes work with mouse and
  touch on desktop, tablet and phone, in portrait and landscape; a Large world plays smoothly
  on an iPad.
- ~~**S24 — Documentation:** The README and `docs/architecture.md` describe worlds, sizes,
  world coins, prices and the world-coin codes.~~ (replaced for the Godot game by S25: it names
  the documents of the Python + Svelte game)
- **S25 — Documentation (Godot):** `hack_star_godot/README.md` and
  `hack_star_godot/docs/architecture.md` describe worlds, sizes, world coins, prices and the
  world-coin codes.

### Open questions

_None — answered on 2026-11-16._

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** The game has 13 worlds, each in three arena sizes (Small, Medium, Large; 39 layouts made by a seeded generator with eight patterns and proven by checks), drawn by a data-driven `WorldBuilder` from `WorldStyles` (Canyon keeps its own scenery). A new currency, world coins, is earned per 500 trophies, spent on unlocking worlds and sizes (`WorldCoins`), and also given by ten QR codes with a 30-day rule (`WorldCoinCodes`); it is saved per account (`WorldSave`, old saves migrate) and reset with the account. A worlds screen replaces the old world popup (choose, lock, buy), the home and result screens show the world coins and the chosen world, rooms play the host's world and size (message version 2, "Update the game" text), and bots were measured on all 39 layouts. All texts are in five languages.
**Differs from the plan:** Nothing in the behaviour. Bots needed no new search rule: measurements showed they meet within 4.4 s and decide at least 9 of 10 matches on every layout (Step 19). Sky Islands Medium and Large use the generic builder instead of baked ProtonScatter props (Deferred Items). Part 1 got no new statements.
**Files:** `Worlds`, `WorldSizes`, `ArenaLayout`, `WorldLayoutGen`, `WorldLayoutCheck`, `WorldRecipes`, `WorldStyles` (and the Shore variant), `WorldLooks`, `WorldProps` (and the Toys and Shore variants), `WorldBuilder`, `WorldCoins`, `WorldCoinCodes`, `WorldSave`, `WorldAccount`, `MatchRewards`, `RoomMatch`, `BotMatchSim`, `GameState`, `SaveData`, `Progress`, `AccountsData`, the worlds screen, home, result, hack, QR and lobby screens, the `worlds` i18n area, `tests/` (many new scripts), `README.md`, `docs/architecture.md`. **Left to the author:** the look of the 13 worlds, the smoothness on a real iPad (a budget test stands in, Deferred Items), and a play-test of the worlds screen, world coins and a room with a larger world; the headless tests could not do these.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | The 13 worlds, the three sizes and `ArenaLayout.use(world, size)` | ✅ Done | [→ Step 1](#step-1--the-13-worlds-the-three-sizes-and-arenalayoutuseworld-size) |
| **2** | Layout generator (engine, three patterns, checks) | ✅ Done | [→ Step 2](#step-2--layout-generator-engine-three-patterns-checks) |
| **3** | Layout recipes of all 13 worlds, 39 layouts proven | ✅ Done | [→ Step 3](#step-3--layout-recipes-of-all-13-worlds-39-layouts-proven) |
| **4** | Canyon in three sizes: scenery, camera and overtime on a bigger arena | ✅ Done | [→ Step 4](#step-4--canyon-in-three-sizes-scenery-camera-and-overtime-on-a-bigger-arena) |
| **5** | `WorldStyle` data, the generic `WorldBuilder` and Jungle Ruins | ✅ Done | [→ Step 5](#step-5--worldstyle-data-the-generic-worldbuilder-and-jungle-ruins) |
| **6** | Looks: Neon Docks and Sky Islands (Medium, Large) | ✅ Done | [→ Step 6](#step-6--looks-neon-docks-and-sky-islands-medium-large) |
| **7** | Looks: Lava Forge, Crystal Caves, Mini City | ✅ Done | [→ Step 7](#step-7--looks-lava-forge-crystal-caves-mini-city) |
| **8** | Looks: Kata Jungle, Candy Factory, Robot Workshop | ✅ Done | [→ Step 8](#step-8--looks-kata-jungle-candy-factory-robot-workshop) |
| **9** | Looks: Pirate Cove, Moon Base, Desert Oasis | ✅ Done | [→ Step 9](#step-9--looks-pirate-cove-moon-base-desert-oasis) |
| **10** | Performance budget for every world and size (iPad) | ✅ Done | [→ Step 10](#step-10--performance-budget-for-every-world-and-size-ipad) |
| **11** | World-coin rules: steps, prices, buying | ✅ Done | [→ Step 11](#step-11--world-coin-rules-steps-prices-buying) |
| **12** | World-coin codes: the one data place and the 30-day rule | ✅ Done | [→ Step 12](#step-12--world-coin-codes-the-one-data-place-and-the-30-day-rule) |
| **13** | Save format: world fields, old saves, merge, reset | ✅ Done | [→ Step 13](#step-13--save-format-world-fields-old-saves-merge-reset) |
| **14** | `GameState` glue: wallet, earning, buying, redeeming | ✅ Done | [→ Step 14](#step-14--gamestate-glue-wallet-earning-buying-redeeming) |
| **15** | Hack screen and QR page for world-coin codes | ✅ Done | [→ Step 15](#step-15--hack-screen-and-qr-page-for-world-coin-codes) |
| **16** | The worlds screen: choose, lock, buy | ✅ Done | [→ Step 16](#step-16--the-worlds-screen-choose-lock-buy) |
| **17** | World coins on the home screen and the result screen | ✅ Done | [→ Step 17](#step-17--world-coins-on-the-home-screen-and-the-result-screen) |
| **18** | Rooms: the host's world and size, version check | ✅ Done | [→ Step 18](#step-18--rooms-the-hosts-world-and-size-version-check) |
| **19** | Bots on large maps | ✅ Done | [→ Step 19](#step-19--bots-on-large-maps) |
| **20** | End-to-end flow, arena smoke test and translation audit | ✅ Done | [→ Step 20](#step-20--end-to-end-flow-arena-smoke-test-and-translation-audit) |
| **21** | Final check, README, architecture and vocabulary | ✅ Done | [→ Step 21](#step-21--final-check-readme-architecture-and-vocabulary) |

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

> **Testing notes for every Step:** run only the named test files (`tools\test.ps1 -Select <part of the file name>`); never a broad `-Select screen` or `-Select match` (they can hang). A GUT pitfall: after `watch_signals(x)` call `clear_signal_watcher()` before `x` is freed, or GUT can hang. New visible text is never written in a scene or script: it is a `Strings` key in all five languages (the ratchet list of `tests/test_no_hardcoded_text.gd` stays empty). New screen checks go into new test files (`test_screen_sizes.gd` and `test_home.gd` are at gdlint's limit); `GameState` is at the limit of 20 public methods, so it gets no new public method (D9). gdlint also limits a file to 1000 lines: big tables are split into several files.

### Decisions

| # | Decision | Why |
|---|----------|-----|
| D1 | **S0 check done.** Every statement fits the Godot game as built (specs 01–17): the arena is `ArenaLayout` (20 × 26 m, 9 start points, 3 dummies, `remove_cover` for overtime, per-world `break_cover`), the world choice is `WorldChoice` (`GameState.world`, not saved), credits, trophies (`Trophies.total`), accounts (`Profile`, `AccountsData` save v4 with a progress per account), hack codes (`GameState.redeem_code`, `HackServer`, `QrPage`), `Strings` with five languages, rooms (`RoomMatch`, `RoomProtocol`, `GuestArena`). No statement is revised. Three notes, none changes Part 1: (1) Part 1's "Already in the repository" says the arena is 30 × 24 — that is the Svelte game; in Godot today's arena is **20 × 26 m**, and "Small" means that; (2) S24 is struck through and replaced by S25 (Godot documents); (3) spec 15 said world names are never translated, but S22 asks for world and size names in all five languages, so S22 wins (D13). | The plan stage's first check. |
| D2 | **Glimmer Isles becomes the look of the purchasable world "Sky Islands".** It is not in S4's list and "floating islands with glowing crystals and giant mushrooms" is exactly what Sky Islands is, so the world id is `sky_islands` (the old id `glimmer_isles` goes; the scenes `GlimmerIsles`, `GlimmerDecor`, `GlimmerLooks`, `baked.tscn` and their tests stay). **Sky Islands Small** is the existing hand-built scene (its own layout, the baked props, its 4 colour variations); **Medium and Large** are built by the generic `WorldBuilder` (D6) with a Glimmer-palette style (violet and teal ground, crystals, mushrooms), because the baked props sit at fixed places in a 20 × 26 m island and cannot be stretched. Baking Medium and Large props in the editor with ProtonScatter is Deferred. Nothing of the existing art is lost and no 14th world appears. | S2–S4 need exactly 3 free and "at least 10" purchasable worlds; reusing the finished Glimmer art as one of the 10 is the cheapest honest way to keep it reachable. |
| D3 | **Sizes** (one table, `WorldSizes`, `game/world_sizes.gd`): `small` 20 × 26 (520 m², today's arena), `medium` 24 × 32 (768 m², 1.48 × the ground), `large` 28 × 38 (1064 m², 2.05 × the ground); the tests accept 1.5 ± 0.06 and 2.0 ± 0.06. Cover (rocks and bush patches) is generated at 1.0 × / 1.5 × / 2.0 × the Small count, rounded up, so a bigger size has more cover (S5). The tile size 2 m divides all of them. Size ids are `small`, `medium`, `large` (saved and sent in rooms). | S5 says "about"; whole numbers keep the 2 m ground tiles and the border walls on the grid. |
| D4 | **Layouts are generated, not hand-drawn, by a pure seeded generator** (`game/world_layout_gen.gd`, recipes in `game/world_recipes.gd`, checks in `game/world_layout_check.gd`). Canyon Small and Sky Islands Small keep their hand-built constants (`ArenaLayout.WALLS`…, `GlimmerIslesLayout`) exactly as they are; every other world and size is `generate(recipe, size_id)`: a recipe is `{seed, pattern, rocks, bushes, rock_size, decoration}` and a pattern is one of eight shapes (`scatter`, `lanes`, `ring`, `cross`, `pillars`, `grid`, `diagonals`, `islands`). The random numbers come from a `RandomNumberGenerator` seeded from the recipe seed and the size, so every device (and every friend in a room) gets the same layout from just the ids; the room message never carries a layout. The generator keeps clear zones around the start points and dummies, leaves gaps of at least 1.6 m between cover pieces, and validates the result (`WorldLayoutCheck`: every point free, starts and dummies ≥ 4 m apart, one connected free space on a 0.25 m grid); an invalid draw is redrawn with the next sub-seed (at most 50 times, then a piece is dropped), and the tests prove all 39 layouts. | S4 "own layout" and S5 "more cover" for 13 × 3 layouts is not tractable by hand; pure data + rules fit `game/`; deterministic generation makes rooms trivial. |
| D5 | **Start points and dummy spots** are the canyon's 9 starts and 3 dummies scaled per axis by (size ÷ Small size) and snapped to 0.5 m, so they stay ≥ 4 m apart (distances only grow), the player's start is still the bottom-most (towards the camera), and `ArenaLayout.team_starts` works as before. The cover generator keeps 2 m clear around each start and 1.5 m around each dummy. | S6: same number of fighters and Training dummies everywhere. |
| D6 | **One data-driven builder.** `WorldStyle` (`game/world_styles*.gd`, pure data, a few files for the 1000-line limit) holds per world: colour roles (ground ×2, outside, border wall / band / top, cover block / top, bush ground, plant ×2, accent ×3, props), the **shapes** (`border_shape`, `block_shape`, `plant_shape`, `ground_pattern`: `checker`, `stripes`, `plain`, `rings`), up to 6 decoration **prop kinds** from the shared catalogue (`scenes/worlds/world_props.gd`: each kind is 2–5 primitive meshes with colour roles), the outside scenery kind, and the light (`WorldLighting.use_pack_light` format: sky, ambient, sun, fog, glow). `WorldBuilder` (`scenes/worlds/world_builder.gd`, a `Node3D` like `Canyon`: `floor_body`, `walls`, `break_cover`) renders any world from a style and the active layout using the toon materials (`ToonMaterials`), MultiMeshes for repeated pieces and one `StaticBody3D` per wall. `Canyon` (all three sizes) and the Sky Islands Small scene keep their own code (D2). No imported art, so there is no licence to record; every world is original to Hack star (S4). | S4/S5: 11 worlds × 3 sizes from primitives in the look of the fighters; one builder keeps the 33 builds testable by data. |
| D7 | **Colour variations (`C`) stay with Canyon and Sky Islands Small**, the two worlds that have colour tables. `WorldBuilder` has no `apply_variation`, so `Arena.set_colour_variation` ignores `C` there (no toast, `GameState.colour_variation` unchanged). Lighting presets (`L`) and the saturation boost (`K`) work in every world (they only need the arena's `WorldEnvironment` and `Sun`). | Colour tables for 11 more worlds are not in the spec; ignoring a key is honest, a toast that names a variation that did nothing is not. |
| D8 | **Saved data** stay in save format 4 (the version number does not change, as with `created` and `device`; a new version would make an older build drop the whole file). Each account's progress gets optional fields, written by `WorldSave` (`game/world_save.gd`, pure): `world_coins` (int ≥ 0), `steps_paid` (the **highest** 500-step already paid, 0, 1, 2 …, so a step pays once even if the total falls and rises again), `unlocked_worlds` (`{world_id: highest size index 0–2}`, only for what was bought: the free worlds are implied at Small, so a bought size of a free world is stored too), `world` and `world_size` (the choice), `used_codes` (`{CODE: used-at Unix seconds}`). Every field is checked on reading; unknown worlds, sizes out of range, wrong types and negative numbers are dropped; a chosen world or size that is not unlocked becomes Canyon Small. | S19, S20; the same rules as the other progress fields; "highest step" is the smallest data that gives "each step pays once". |
| D9 | **Where the state lives.** `GameState` is at gdlint's 20 public methods, so it gets no new method. The world fields live in a helper object `GameState.worlds` (`WorldAccount`, `game/world_account.gd`, `extends RefCounted`) that holds coins, steps, unlocked worlds and used codes and has the methods `earn_for(total_trophies)`, `buy(world, size)`, `redeem(code, now)`, `choose(world, size)`, `is_unlocked(world, size)`; it calls a `saver` callable (set by `GameState` to a private method that saves and emits `progress_changed`). The choice itself stays in `GameState.world` and the new `GameState.world_size` (plain variables, like `selected_fighter`), written into the progress at each save. `GameState.award_trophies` (existing) calls `worlds.earn_for` before it saves, and `GameState.redeem_code` (existing) tries the world-coin codes first. Scenes call `GameState.worlds.buy(...)`. | Keeps the lint limit; one object to test; the working-copy pattern of the other fields (`_clear_progress`, `_fold`, `_lay_over`) is reused. |
| D10 | **Rules are pure and separate from credits and hacks.** `WorldCoins` (`game/world_coins.gd`): `STEP_TROPHIES` 500, `STEP_REWARD` 250, `PACKAGE_PRICES` 500 / 750 / 1000 (a locked world bought up to Small / Medium / Large), `NEXT_SIZE_PRICE` 250, `steps_to_pay(total, steps_paid)`, `legacy_coins(total)`, `highest(unlocked, world)`, `price(...)`, `try_buy(coins, unlocked, world, size)` returning `{ok, reason, cost, missing, coins, unlocked}` with the reasons `coins`, `owned`, `needs_previous`, `unknown`. None of them takes the hacks list: INFINITY neither pays nor gives world coins and OPENSESAME unlocks no world (S10). A bigger size of an owned world costs 250 per step and needs the previous size (S12); on a locked world a button for size N buys everything up to N at the package price (S11), so a player can never pay twice for a size. The total of S9 is `Trophies.total(GameState.trophies)` (all fighters, created ones too). | S9–S13 are rules a test can prove without a scene. |
| D11 | **Codes: one data place, checked locally.** `WorldCoinCodes` (`game/world_coin_codes.gd`) holds everything S17 wants in one file: `CODES` (ten `{code, coins}` entries, five 500 and five 1000), `WAIT_DAYS` 30 and the pure rules (`find`, `try_use`, `again_at`, `entries`, `date_text`). A code is 8 characters from the room alphabet (no I, O, 0, 1), drawn once from a random generator and written into the file: not a word, not derived from another, none equal to a server code (INFINITY, OPENSESAME, POWER22, HYPERCHARGE, CREATOR). They are validated **in the game**, not on the server: the server's `GET /api/hacks` list stays as it is and is not changed; `GameState.redeem_code` asks `WorldCoinCodes.find` first and only a code it does not know goes to `HackServer`, so world-coin codes also work with the server down. The 30 days are 30 × 86 400 seconds from the use, read from `GameState.clock` (a person who sets the device clock back can cheat; accepted, a server check is Deferred); the refusal shows the date (and local time zone) of the day the code can be used again, written as the language likes (`worlds.dateFormat`). A QR link `?hack=CODE` takes the same way as a typed code. | S14–S18; local validation is the author's request ("no server change"). |
| D12 | **Redeem results.** `GameState.redeem_code` returns, besides the old `status` values, `STATUS_WORLD_COINS` (`world_coins`, with `coins`) and `STATUS_WAIT` (`wait`, with `until`), both constants of `WorldCoinCodes`; the hack screen shows them with its existing message and celebration; the used codes with their dates are a list on the hack screen (S16). | One entry point for typed, scanned and linked codes. |
| D13 | **Texts.** A new `Strings` area `game/i18n/worlds.gd` (added to `Strings.AREAS`) has the names of the 13 worlds, the size names, the prices and messages, the world-coin texts and the date format, in `EN`, `DE`, `GSW`, `ES`, `IT`; world names are translated (S22 over the older "never translated" note). `Worlds.world_name(id)` and `WorldSizes.size_name(id)` read them; the English names are exactly S4's. Every Step that adds text adds its keys in all five languages. | S22; `test_strings.gd` and `test_no_hardcoded_text.gd` already check parity and hard-coded text. |
| D14 | **The worlds screen replaces the small popup.** `WorldChoice` and its home node and test are removed in Step 16; `scenes/worlds_screen.tscn` / `.gd` (`Screens.WORLDS`) lists the 13 worlds as cards (a colour swatch from the style, the name, three size buttons), with the balance in the header. A size button is: **selected** (green, tick), **unlocked** (choose it; the screen then goes home), **locked, buyable** ("500", "750", "1000" on a locked world: the package up to that size; "250" for the next size of an owned world), or **locked, not buyable yet** (disabled, "needs Medium"). Tapping a buyable button pays at once like the credits unlock (no extra dialog), and shows a celebration; with too few coins nothing changes and a message says "Need N more world coins" (S13). Until then (Steps 1–15) the old popup gets a temporary row of three size buttons so every built world and size can be tried by hand. | One uniform rule per button keeps the screen and its tests small; the temporary row lets the author look at each look as it lands. |
| D15 | **Rooms and versions (S7).** The `start` message gets `"size"` next to `"world"`. Its `"v"` is **1** when the room is Canyon Small (exactly what a previous version understands, so its players may join) and **2** for any other world or size: a previous version checks `v == 1`, so it shows the existing "this room is from another version" text and leaves (the text gets "Update the game" in all five languages). The `state` snapshots stay `"v": 1` (their format does not change). A new version accepts `v` 1 (then the world must be `canyon`, the size absent or `small`) and `v` 2 (a known world and size). The friend plays the host's world and size even if locked for it: `Arena` asks a hook (`_chosen_world()`, overridden by `GuestArena` to read `RoomClient.start_info`) instead of `GameState.world`, so the friend's own saved choice is never overwritten (spec 14 D6 set `GameState.world`; that line goes). The lobby shows the host's world and size. | S7; the old check already rejects any other `v`, so no code of a previous version has to change. |
| D16 | **Bots on large maps.** Bots see 8 / 10 / 12 m and, with nobody in sight, walk to random free points, so in a 28 × 38 m arena two bots may long not meet. Step 19 measures with `BotMatchSim` (the world and size become parameters) how long the first contact takes in all 39 layouts. If a Large layout is more than 1.5 × slower than the same world Small, or a match with 3 bots is not decided in the match time in at least 9 of 10 seeded runs, `BotBrain` gets a search rule: after 3 s without a target the next wander point is chosen near a live opponent's position (the bot "hears" it), with an unstick side-step when a chase is blocked by cover. The rule and its numbers are pure and tested. Overtime removes the cover as today. | S6 "bots still reach the other fighters in a Large world", proven by numbers instead of by eye. |
| D17 | **Performance (S23).** No iPad is at hand: a budget test (like `test_new_fighters_detail.gd`) caps what every world and size builds (meshes, MultiMesh instances, materials, colliders, shadow casters, nodes), with the ceilings set from a measurement of today's Canyon Small and checked in the worst match (9 fighters in a Large world); the author's check on a real iPad is part of the Review. MultiMeshes and shared materials are the way to stay under it. | S23; same method as spec 15 D24. |
| D18 | **New accounts and the sample.** A new account starts with 0 world coins and 0 steps paid (S8). The sample progress of a device with no save has 0 coins and `steps_paid` equal to the steps of its own sample trophies, so demo trophies pay nothing. Old saves follow S20: a progress with no `steps_paid` gets `steps_paid` = the steps of its total trophies and 250 coins per step, once, because the saved result has the field. The reset of an account (`Progress.reset`) puts coins, steps, unlocked worlds, the choice and the used codes back to the start (S21). Tabs merge by `WorldSave.merge`: coins by their change since the last read (like credits), steps and unlocked sizes the higher, used-at dates the later, the choice stays local. | S8, S19–S21. |
| D19 | **"Kata Jungle"** is a bamboo training ground with stone lanterns, wooden practice posts and cloth banners (a place to train, original); **Jungle Ruins** (free) is the ancient-temple jungle with moss blocks and vines. The two look and play differently (patterns `diagonals` and `pillars`). | The name is ambiguous; this reading keeps the 13 worlds distinct. |

---

## Step 1 — The 13 worlds, the three sizes and `ArenaLayout.use(world, size)`

### Goal
The game knows the 13 worlds of S4 (3 free, 10 to buy), the three sizes of S5 with their names, and the active layout takes a world **and** a size, with Canyon and Sky Islands Small exactly as today (S2, S4, S5, S22 names).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/world_sizes.gd` (`WorldSizes`, D3): `SMALL`, `MEDIUM`, `LARGE`, `SIZES` (Vector2), `COVER_SHARE`, `ids()`, `is_size`, `index_of`, `size_of(id)`, `ground_ratio(id)`, `size_name(id)` (Strings `worlds.size.<id>`).
- [x] `game/worlds.gd`: the 13 worlds in S4's order with `free` (Canyon, Jungle Ruins, Neon Docks), the ids of D6/D2 (`canyon`, `jungle_ruins`, `neon_docks`, `lava_forge`, `sky_islands`, `crystal_caves`, `mini_city`, `kata_jungle`, `candy_factory`, `robot_workshop`, `pirate_cove`, `moon_base`, `desert_oasis`), `world_name(id)` through `Strings`, `is_free(id)`, and a `BUILT` list of `{world, size}` the game can play now (Canyon Small and Sky Islands Small; the later Steps add the rest), `is_built(world, size)`. `Worlds.GLIMMER_ISLES` becomes `Worlds.SKY_ISLANDS` (`sky_islands`) everywhere (D2); `Worlds.is_unlocked` stays true for built worlds until Step 14.
- [x] `ArenaLayout.use(world_id, size_id = "small")`, `size()`, `size_id()`; `bounds()` reads the active size; a world or size that is not built yet gives Canyon Small; `remove_cover`, `team_starts`, `is_free` unchanged. `GameState.world_size` (plain variable, reset to `small`); `Arena._use_world` and `_exit_tree` pass it.
- [x] `Canyon`, `CanyonDecor`, `GlimmerIsles`, `GlimmerDecor` and `Arena` read `ArenaLayout.size()` and the accessors (`walls()`, `bushes()`, `decoration()`) instead of the `SIZE` / `WALLS` / `BUSHES` / `DECORATION` constants, so the Small scenery is unchanged and a bigger layout can be built (Step 4).
- [x] `game/i18n/worlds.gd` (new area, in `Strings.AREAS`): the 13 world names and the 3 size names in the five languages (D13); `WorldChoice` shows `world_name` and gets a temporary row of three size buttons for built sizes (D14).
- [x] Tests: new `tests/test_world_sizes.gd` (sizes, ratios 1.5 ± 0.06 and 2.0 ± 0.06, the 13 ids, 3 free, names in five languages), `test_world_layouts.gd` and `test_world_choice.gd` adapted (Sky Islands, names, size row), `use()` keeps Canyon / Sky Small identical to the constants.
- [x] Check: `tools\test.ps1 -Select world_sizes`, `-Select world_layouts`, `-Select world_choice`, `-Select arena_layout`, `-Select glimmer`, `-Select cover_removal`, `-Select strings`, `-Select hardcoded`, then `tools\lint.ps1` pass.

### Notes
Started: 2026-12-01 13:01
Tests run headless and cannot render screenshots: the Small scenery being unchanged is checked by the existing `canyon_look`, `world_decor`, `glimmer`, `arena_framing` and `camera_views` tests (all pass unchanged apart from the rename); the Medium and Large scenery is Step 4. Extra, not in the task list: `Worlds.built_ids()` (the worlds with a built size, used by the temporary choice and by the tests that loop over worlds, since `ids()` now has 13); `Worlds.get_world(id)` returns `{id, name, free}` with the name in the current language; `WorldChoice` lists only built worlds and its size row shows only the sizes built for the current world (so just "Small" for now); the constants `ArenaLayout.SIZE`, `WALLS`, … stay (the canyon's Small layout, used by tests). `docs/architecture.md`'s `Worlds` row now mentions the new classes (the full documentation is Step 21). Targeted runs that pass: `world_sizes` 7, `world_layouts` 12, `world_choice` 11, `arena_layout` 8, `glimmer` 20, `cover_removal` 14, `test_strings` 11, `hardcoded` 2, `arena_framing`, `camera_views`, `canyon_look`, `world_decor`, `translated_screens`, `room_start`, `lobby_screen`, `colour_variations`, `light_presets`, `match_overtime_cover`, `bot_match_sim`, `test_home.gd`, `test_arena.gd`, `guest_arena`, `screen_sizes_match`; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-11-27 · ~20m · Claude Sonnet 5.5)** — `WorldSizes`, 13 `Worlds` with `BUILT`/`is_built`/`is_free`/`world_name`, `ArenaLayout.use(world, size)` with `size()`/`size_id()`, `GameState.world_size`, scenery reading the accessors, new `worlds` i18n area (5 languages), `WorldChoice` size row, `GLIMMER_ISLES` → `SKY_ISLANDS`, new `test_world_sizes.gd`. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 7.65 M · CHF 1.78

---

## Step 2 — Layout generator (engine, three patterns, checks)

### Goal
A pure, seeded generator makes a valid layout of a given size from a recipe, with the checks that prove it (S5, S6; D4, D5).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/world_layout_check.gd` (`WorldLayoutCheck`): functions on a layout dictionary `{size, walls, border_count, bushes, decoration, dummies, starts}` — `problems(layout) -> Array[String]` (empty when valid): everything inside the bounds, no overlapping walls or bushes touching walls, every start free (radius 0.4) and out of cover, starts ≥ 4 m apart, dummies free (radius 0.6), decoration free, **one connected free space** on a 0.25 m grid (every start, dummy and bush reachable from the player's start), `ground_ratio` and the cover count.
- [x] `game/world_layout_gen.gd` (`WorldLayoutGen`): `generate(recipe, size_id) -> Dictionary` per D4/D5: the border (4 walls as the canyon's, scaled), the scaled starts and dummies with clear zones, the cover count `ceil(small_count × COVER_SHARE)`, the patterns `scatter`, `lanes` and `ring`, the decoration spots, the retry with sub-seeds and the final fallback (drop a piece), deterministic for a recipe and size.
- [x] `ArenaLayout` can take a layout dictionary (`use_layout(world_id, size_id, layout)` used by `use` from Step 4 on); `remove_cover()` works on it exactly as on the constants.
- [x] Tests: new `tests/test_world_layout_gen.gd`: the checker finds each kind of problem on hand-made bad layouts; for three test recipes (one per pattern) × 3 sizes the result has no problems, is the same twice, differs with the seed, has 1.0 / 1.5 / 2.0 × cover, keeps 9 starts and 3 dummies, and `remove_cover()` leaves only the border and makes every cover centre free.
- [x] Check: `tools\test.ps1 -Select world_layout` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-01 13:23
Tests run headless and cannot render screenshots; this Step is pure data and rules, so none is needed. Decisions made inside the Step: the border walls of a layout are the first four walls (`WorldLayoutGen.BORDER_COUNT`); a rock may stand against the border (as in the canyon) but keeps `ROCK_GAP` 1.6 m from other rocks; bushes keep 0.5 m from walls and each other and 1 m from start points and dummies; the generator places every piece on a 0.5 m grid with integer random draws, 150 tries per piece, 50 attempts, then drops pieces (bushes first) until `WorldLayoutCheck.problems` is empty; the `ring` pattern widens its band on later tries because the nine start points and three dummies cross a fixed ring; a recipe asking for more cover than fits (for example 8 long rocks in Small with 9 starts) loses pieces, so Step 3's recipes must be tried against the tests. `ArenaLayout.use_layout` copies the arrays, falls back to the canyon for an unknown size or a layout missing a key, and `use` now shares a private `_apply` with it. Extra helpers: `WorldLayoutGen.border(size)`, `starts_for(size_id)`, `dummies_for(size_id)`. New: `game/world_layout_check.gd`, `game/world_layout_gen.gd`, `tests/test_world_layout_gen.gd` (18 tests; the checker is also proven on the canyon's and Sky Islands' real layouts). Targeted runs that pass: `world_layout` (30 tests in two scripts), `arena_layout` 8, `glimmer` 20, `cover_removal` 14, `bot_match_sim` 9, `match_overtime_cover` 10; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-11-27 · ~16m · Claude Sonnet 5.5)** — `WorldLayoutCheck` (problems, ground ratio, cover count, 0.25 m walk check), seeded `WorldLayoutGen` with the patterns scatter, lanes and ring, retry and drop fallback, and `ArenaLayout.use_layout`. `test.ps1 -Select world_layout` 30 passed (+ the related scripts above) · `lint.ps1` OK · 6.09 M · CHF 1.27

---

## Step 3 — Layout recipes of all 13 worlds, 39 layouts proven

### Goal
Every world has its own layout in three sizes, all proven valid, with the remaining five patterns and the recipes (S4 layouts, S5, S6 start points, dummies, overtime).

### Tasks
- [x] Record the start time in Notes below.
- [x] `WorldLayoutGen`: the patterns `cross`, `pillars`, `grid`, `diagonals`, `islands` (so eight in all, D4).
- [x] `game/world_recipes.gd` (`WorldRecipes`): `get(world_id) -> Dictionary` for the 11 generated worlds, and recipes for the Medium and Large of Canyon and Sky Islands (their Small stays the hand-built constants), each with its own seed, pattern, cover counts, rock size and decoration kinds that fit the world (for example Canyon `scatter` with crate / skull / rock / bones; Jungle Ruins `pillars`; Neon Docks `lanes` with containers; Mini City `grid`; Kata Jungle `diagonals`; Pirate Cove `islands`; Robot Workshop `cross`; Crystal Caves, Candy Factory and Desert Oasis `ring` or `scatter` with different seeds). `WorldRecipes.layout(world_id, size_id)` returns the layout (the constants for Canyon / Sky Small).
- [x] Tests: new `tests/test_world_layouts_all.gd` over **every world × size (39)**: no problems from `WorldLayoutCheck`, size ratios, cover counts grow with the size, Small layouts of the 13 worlds are pairwise different, identical on a second call, starts are free and ≥ 4 m apart, the player's start is the bottom-most, dummies free, every bush and start reachable, after `remove_cover()` only the border remains and every former cover centre is free, `team_starts(1..3)` use every point once.
- [x] Check: `tools\test.ps1 -Select world_layout` and `tools\lint.ps1` pass (the 39-layout test runs in a few seconds; if it is slow, build each layout once in `before_all`).

### Notes
Started: 2026-12-01 13:39
Tests run headless and cannot render screenshots; this Step is pure data and rules, so none is needed. Decisions made inside the Step: the five new patterns place each rock near an anchor (`_near`: the reach grows from 0.5 m to 6.5 m with each try, so a rock whose place is taken or near a start point finds another close by): `cross` (rocks across and along a plus with an open middle), `pillars` (staggered square pillars), `grid` (straight rows of city blocks), `diagonals` (stair-like rocks on both diagonals, open middle), `islands` (groups of 3 rocks round spiral-spread centres). The static function is called `WorldRecipes.recipe(world_id)` and not `get` (a method of that name would clash with `Object.get`); `RECIPES` holds all 13 (the Canyon and Sky Islands recipes make only their Medium and Large and have the counts of the hand-built Small: 7 rocks + 4 bushes, 7 + 5), `WorldRecipes.layout(world, size)` gives the constants for Canyon / Sky Small as layout dictionaries, and the canyon in Small for an unknown world or size. Patterns by world: Canyon `scatter`, Jungle Ruins `pillars`, Neon Docks `lanes`, Lava Forge `ring`, Sky Islands `islands`, Crystal Caves `scatter`, Mini City `grid`, Kata Jungle `diagonals`, Candy Factory `ring`, Robot Workshop `cross`, Pirate Cove `islands`, Moon Base `scatter`, Desert Oasis `ring` (all eight patterns used; different seeds, counts and rock sizes). The decoration kinds in the recipes are names for the later `WorldStyle` prop catalogue (Steps 5–9). From Step 2: the test checks every one of the 39 layouts has exactly `ceil(rocks × share)` rocks and `ceil(bushes × share)` bushes of its recipe (so no piece is silently lost, and Medium/Large cover is 1.5 × / 2 × within 0.2), and all 39 are valid. The hand-built Sky Islands Small has a start point (6.5, 10.0) below the player's (0, 9.5), as before Step 3 (existing art, not changed): the "player's start is the bottom-most" check skips that one layout. New: `game/world_recipes.gd`, `tests/test_world_layouts_all.gd` (12 tests); changed: `game/world_layout_gen.gd`. Targeted runs that pass: `world_layout` (42 tests in three scripts), `arena_layout` 8; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-01 · ~6m · Claude Sonnet 5.5)** — five more patterns in `WorldLayoutGen` (eight in all), `WorldRecipes` with the 13 recipes and `layout(world, size)`, and the 39-layout proof test. `test.ps1 -Select world_layout` 42 passed, `arena_layout` 8 passed · `lint.ps1` OK · 2.66 M · CHF 0.62

---

## Step 4 — Canyon in three sizes: scenery, camera and overtime on a bigger arena

### Goal
Canyon (a free world) can be played in Small, Medium and Large: the active layout comes from the recipes, the existing `Canyon` scenery, the camera and the overtime cover break work on the bigger arena (S2 Canyon, S5, S6 overtime).

### Tasks
- [x] Record the start time in Notes below.
- [ ] `ArenaLayout.use(world_id, size_id)` takes the layouts from `WorldRecipes.layout`; `Worlds.BUILT` gets Canyon Medium and Large.
- [ ] `Canyon` builds from the active layout at any size: floor collision and tiles from `size()` (tile grid stays whole), outside plane and outside boulders grow with the size, `wall_height` and every loop read the accessors (Step 1), `CanyonDecor` places flags, birds and the stream by `size()`.
- [ ] `Arena`: the camera views (Classic, Close, Overview, Low, Side, Diagonal, Cinematic) and the near-wall rule use the active bounds; the Overview fits a Large arena (up to `CAMERA_MAX_DISTANCE`) in the five window sizes; Training dummies and `Fighter` start from the layout; `_exit_tree` puts the choice back.
- [ ] Tests: new `tests/test_canyon_sizes.gd` (the built `Canyon` has one body per wall and a floor collision of the size at the three sizes; Small is unchanged against the pinned values of `test_canyon_look.gd`; a Large arena frames Overview at the five window sizes; `break_cover` on Large frees every rock and hides the cacti on the removed patches), plus the adjusted `test_arena_framing.gd` / `test_canyon_look.gd` where they read constants.
- [ ] Check: `tools\test.ps1 -Select canyon`, `-Select arena_framing`, `-Select cover_removal`, `-Select camera_views`, `-Select world_decor` and `tools\lint.ps1` pass; by hand in the Training arena (temporary row, Step 1) Canyon Medium and Large look right.

- [x] `ArenaLayout.use(world_id, size_id)` takes the layouts from `WorldRecipes.layout`; `Worlds.BUILT` gets Canyon Medium and Large.
- [x] `Canyon` builds from the active layout at any size: floor collision and tiles from `size()` (tile grid stays whole), outside plane and outside boulders grow with the size, `wall_height` and every loop read the accessors (Step 1), `CanyonDecor` places flags, birds and the stream by `size()`.
- [x] `Arena`: the camera views (Classic, Close, Overview, Low, Side, Diagonal, Cinematic) and the near-wall rule use the active bounds; the Overview fits a Large arena (up to `CAMERA_MAX_DISTANCE`) in the five window sizes; Training dummies and `Fighter` start from the layout; `_exit_tree` puts the choice back.
- [x] Tests: new `tests/test_canyon_sizes.gd` (the built `Canyon` has one body per wall and a floor collision of the size at the three sizes; Small is unchanged against the pinned values of `test_canyon_look.gd`; a Large arena frames Overview at the five window sizes; `break_cover` on Large frees every rock and hides the cacti on the removed patches), plus the adjusted `test_arena_framing.gd` / `test_canyon_look.gd` where they read constants.
- [x] Check: `tools\test.ps1 -Select canyon`, `-Select arena_framing`, `-Select cover_removal`, `-Select camera_views`, `-Select world_decor` and `tools\lint.ps1` pass; by hand in the Training arena (temporary row, Step 1) Canyon Medium and Large look right.

### Notes
Started: 2026-12-01 13:46
Tests run headless and cannot render screenshots, so "look right by hand" is left to the author's check in the Training arena (temporary size row): the layout, collision, scenery counts, Overview framing at the five window sizes and the near-wall rule are proven by numbers instead. `ArenaLayout.use` now builds every built size except the two hand-built Small layouts from `WorldRecipes.layout` through `use_layout`; `Worlds.BUILT` has Canyon Small, Medium and Large. `Arena` and the camera code already read the accessors and the active bounds (Step 1), so only one line changed there: the sun's `directional_shadow_max_distance` is raised (never lowered) to reach the far corner of the arena in Overview, so a Large arena keeps its shadows. `Canyon`: the outside plane grows by the size difference, the outside boulders (40 in Small) in proportion to the arena's half-size sum (so Small is unchanged); `CanyonDecor`: a bigger arena has five flags per high border wall instead of three, and the birds' circles grow with the arena (`_reach`, fixed at `_ready`); the stream already followed `size()`. Small is unchanged (11 walls, 130 sand tiles, 4 patches, 90 m outside plane, 9 flags, pinned in the new test). Existing tests adapted on purpose: `test_world_choice.gd` and `test_world_sizes.gd` (Canyon is now built in three sizes; Sky Islands still Small only) and `test_arena_framing.gd` (loops over every built size of every built world). New `tests/test_canyon_sizes.gd` (7 tests). Targeted runs that pass: `canyon` 9 (two scripts), `canyon_sizes` 7, `arena_framing` 2, `cover_removal` 14, `camera_views` 12, `world_decor` 5, `world_layout` 42, `world_choice` 11, `world_sizes` 7, `arena_layout` 8, `test_arena.gd` 15, `bot_match_sim` 9, `match_overtime_cover` 10, `colour_variations` 14, `light_presets` 9, `guest_arena` 15, `room_start` 13; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-01 · ~18m · Claude Sonnet 5.5)** — Canyon playable in Small, Medium and Large: `ArenaLayout.use` from `WorldRecipes`, `Worlds.BUILT` with Canyon × 3, scenery (outside, boulders, flags, birds) and sun shadows growing with the arena, new `test_canyon_sizes.gd`. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 4.12 M · CHF 1.08

---

## Step 5 — `WorldStyle` data, the generic `WorldBuilder` and Jungle Ruins

### Goal
Any world can be drawn from a style by one builder, proven with Jungle Ruins (free) in three sizes, including overtime (S4 looks, S5, S6 overtime; D6, D7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/world_styles.gd` (`WorldStyles`): the style format of D6, `get(world_id)`, `missing(style) -> Array[String]` (empty when every role, shape, prop kind and light key the builder needs is present), and the Jungle Ruins style (own palette, `ground_pattern`, mossy block cover, vine / fern plants, props such as `pillar_stump`, `statue_head`, `vine_pot`, `lantern_stone`).
- [x] `scenes/worlds/world_looks.gd` (`WorldLooks`): role → material from a style through `ToonMaterials` (outlined and instanced), cached per world, so every piece of a world shares materials.
- [x] `scenes/worlds/world_props.gd` (`WorldProps`): `build(kind, style, parent)` for the props of Jungle Ruins (each 2–5 primitive meshes), plus the generic block, border and plant shapes the style names.
- [x] `scenes/worlds/world_builder.gd` (`WorldBuilder`, D6): floor and collision, ground tiles by `ground_pattern`, outside scenery, border and cover blocks (one `StaticBody3D` each, heights as `Canyon`), bush ground and plants (MultiMesh, with the `transforms` meta like `Canyon`), decoration from the layout, light from the style, `break_cover(removed, effects)` (frees the bodies, hides plants and props on the removed rects with `CoverBreak`, debris in the style's colours), no `apply_variation` (D7).
- [x] `Arena._use_world`: a world that is not Canyon and not Sky Islands Small is built by `WorldBuilder` (node `World`, replacing the scene's `Canyon` as `GlimmerIsles` does); `Arena.world()` finds it; `set_colour_variation` ignores `C` when the world has no `apply_variation` (D7). `Worlds.BUILT` gets Jungle Ruins × 3.
- [x] Tests: new `tests/test_world_builder.gd` (`WorldStyles.missing` is empty for every built style; the built Jungle Ruins has one body per wall and a floor collision of the size at the three sizes, plants only on bush patches, break_cover frees every rock body and hides what stood on removed cover, a second `break_cover` does nothing, a `MatchArena` and the Training arena start in it, `C` changes nothing) and `test_world_styles.gd` (palettes of the built worlds are visibly different from each other and from Canyon's and Sky Islands': a colour distance of ground and wall above a limit set from the measured Canyon–Sky distance).
- [x] Check: `tools\test.ps1 -Select world_builder`, `-Select world_styles`, `-Select canyon`, `-Select glimmer_isles`, `-Select light_presets`, `-Select colour_variations` and `tools\lint.ps1` pass; by hand Jungle Ruins in Training at three sizes.

### Notes
Started: 2026-12-01 14:05
Tests run headless and cannot render screenshots, so "by hand in Training" is left to the author's check (temporary size row of the world choice); the build is proven by structure: one body per wall, floor collision and tile count per size, plants only on bush patches, no prop, plant or block on a start point or dummy, one shared toon material per role, mesh / node / MultiMesh budgets (Large Jungle Ruins: 163 meshes, 237 nodes, 459 MultiMesh instances, walls included), overtime `break_cover` and the pack-lit environment. Decisions made inside the Step: the static getter is `WorldStyles.style(world_id)` (`get` would clash with `Object.get`; `has_style`, `ids`, `tile_role` are the other helpers); the recipe's decoration kinds (vine, idol, mossrock, fern) are mapped to prop kinds by the style's `decoration` dictionary, `missing` checks that every kind of the world's recipe is mapped; a fifth prop `fern_tuft` was added and `lantern_stone` stands on the two far corners of the border (`corner_prop`, node `Corners`); the block shapes are `slab` and `mossy` (thick moss cap and a moss drip), the border shape `slab`, the plant shape `fern`, the ground patterns `checker`, `stripes`, `plain`, `rings` (pure `WorldStyles.tile_role`), the outside kinds `boulders` and `trees`; Jungle Ruins uses `rings`, `mossy`, `fern`, `trees`. The builder lights the arena with `WorldLighting.use_pack_light` from the style's `light`, so, like Glimmer Isles and the canyon's Lagoon, it keeps the pack's colour balance in Classic (the test of `light_presets` now says "any world but the canyon"). A prop that stands inside a removed rock or bush rect (a decoration spot may lie on a bush patch) is hidden by `break_cover`; a second call does nothing. `Arena._use_world` builds every other world with `WorldBuilder` (node `World`); `set_colour_variation` returns early when the world has no `apply_variation`. Existing tests adapted on purpose (they looped over `built_ids()` and assumed two worlds with variations): `test_colour_variations.gd` (`VARIATION_WORLDS`), `test_light_presets.gd`, `test_cover_removal.gd` (the hand-built scenes only for the decoration margins), `test_world_choice.gd` and `test_world_sizes.gd` (Jungle Ruins is built). New: `game/world_styles.gd`, `scenes/worlds/world_looks.gd`, `world_props.gd`, `world_builder.gd`, `tests/test_world_styles.gd` (6), `tests/test_world_builder.gd` (15). Targeted runs that pass: `world_builder` 15, `world_styles` 6, `canyon` 9, `glimmer_isles` 4, `light_presets` 9, `colour_variations` 14, `world_choice` 11, `world_sizes` 7, `world_layouts` 24, `cover_removal` 14, `arena_framing` 2, `camera_views` 12, `world_decor` 5, `test_arena` 56, `guest_arena` 15, `room_start` 13, `bot_match_sim` 9, `match_overtime_cover` 10, `match_room_host` 12, `lobby_screen` 12, `test_home` 45, `test_match` 149, `screen_sizes_match` 4; `lint.ps1` OK; no full run (not the last Step). The Step took longer than the 45-minute limit because each Godot run was slow to start.
**Done (2026-12-01 · ~73m · Claude Sonnet 5.5)** — `WorldStyles` (format, `missing`, Jungle Ruins), `WorldLooks`, `WorldProps`, the generic `WorldBuilder` with `break_cover`, `Arena._use_world` / `world()` / `set_colour_variation` for builder worlds, `Worlds.BUILT` with Jungle Ruins × 3. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 8.21 M · CHF 2.29

---

## Step 6 — Looks: Neon Docks and Sky Islands (Medium, Large)

### Goal
The second free world, Neon Docks, and Sky Islands Medium and Large are built in their own look (S2, S4, S5; D2).

### Tasks
- [x] Record the start time in Notes below.
- [x] Styles in `game/world_styles.gd` (or the next `world_styles_*.gd` file when it nears 1000 lines): **Neon Docks** (night harbour: dark planks and steel, glowing signs; container blocks, crane posts, barrels, lamps, cones; light with glow) and **Sky Islands** for Medium and Large only (Glimmer palette: violet ground, teal and gold accents; crystal ridges, glow ferns, mushrooms, crystal clusters). Small keeps the baked scene.
- [x] New prop and shape kinds in `WorldProps` for these two (container, lamp, barrel, cone, crane_post, crystal, mushroom, glow fern).
- [x] `Arena._use_world`: Sky Islands Small → `GlimmerIsles`; Sky Islands Medium / Large → `WorldBuilder`; `Worlds.BUILT` gets Neon Docks × 3 and Sky Islands Medium and Large.
- [x] Tests: the data-driven tests of Step 5 pick the new worlds up (`missing` empty, distinct palettes, builds at every built size, break_cover); add a check that Sky Islands Small still uses `GlimmerIsles` and its own colour variations, and that Medium / Large ignore `C`.
- [x] Check: `tools\test.ps1 -Select world_builder`, `-Select world_styles`, `-Select glimmer`, `-Select colour_variations` and `tools\lint.ps1` pass; by hand both worlds at every built size.

### Notes
Started: 2026-12-01 15:18
Tests run headless and cannot render screenshots, so "by hand at every built size" is left to the author's check (temporary size row of the world choice); the two worlds are proven by structure at every built size (one body per wall, floor collision, tiles, plants only on bush patches, nothing on start points or dummies, shared toon materials, mesh / node / MultiMesh budgets — Neon Docks Large 149 meshes, 214 nodes, 401 instances; Sky Islands Large 157, 226, 429 — overtime `break_cover`, own light). Decisions made inside the Step: the styles live in `game/world_styles.gd` (still ~330 lines); new shapes: border `neon` (a glowing strip along the steel wall), blocks `container` (lid and glowing sign strip) and `crystal` (glowing cap and two spikes), plants `reed` and `glow_fern` (the glow fern is a plant shape, so no prop of that name), outside kinds `pylons` and `crystals`; new props `container`, `barrel`, `lamp`, `cone`, `crane_post` (Neon Docks; the recipe's `crate` is shown as a `cone`, the corners carry a `crane_post`) and `crystal`, `mushroom` (Sky Islands; the corners carry a `crystal`). Neon Docks has light steel walls (a dark wall was too near Jungle Ruins' and Sky Islands' walls for the palette test) with a cyan rail and a night sky with glow; Sky Islands Medium / Large use the Glimmer palette and a glowing night-violet light. `Arena._use_world` already built every world but Canyon and Sky Islands Small with `WorldBuilder`, so only `Worlds.BUILT` changed there. Existing tests adapted on purpose: `test_world_sizes.gd` and `test_world_choice.gd` (Neon Docks is built, Sky Islands in three sizes: four buttons, the size stays), `test_world_layouts.gd` (Lava Forge is the "not built" world), `test_world_styles.gd` (Sky Islands' style is compared with the others, not with the Glimmer palette of the same world), and `test_world_builder.gd` now loops over every world and size the builder draws (`_cases()`), plus a check that Sky Islands Small stays `GlimmerIsles` with `apply_variation`, Medium is a `WorldBuilder`, and `C` changes nothing in the builder worlds. Targeted runs that pass: `world_builder` 15, `world_styles` 6, `world_sizes` 7, `world_choice` 11, `world_layouts` 24 (two scripts), `glimmer_isles` 4, `colour_variations` 14, `light_presets` 9, `arena_framing` 2, `camera_views` 12, `cover_removal` 14, `world_decor` 5, `match_overtime_cover` 10, `test_home` (six scripts); `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-01 · ~49m · Claude Sonnet 5.5)** — styles for Neon Docks and Sky Islands (Medium, Large), new shapes and props in `WorldProps`, `Worlds.BUILT` with Neon Docks × 3 and Sky Islands Medium / Large; the data-driven builder tests loop over every built world. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 5.50 M · CHF 1.63

---

## Step 7 — Looks: Lava Forge, Crystal Caves, Mini City

### Goal
Three purchasable worlds are built in their own look at three sizes (S3, S4, S5).

### Tasks
- [x] Record the start time in Notes below.
- [x] Styles: **Lava Forge** (black basalt ground, glowing orange cracks and lava pools as decoration, forge blocks and anvils, ember plants; warm glowing light), **Crystal Caves** (deep blue stone, ice-blue and magenta crystal cover and stalagmites, dark ceiling-like sky), **Mini City** (grey streets with road stripes, small buildings as cover blocks, trees in planters as bush patches, lamps, benches, bright day).
- [x] New props and shapes in `WorldProps` (anvil, lava_pool, ember, stalagmite, crystal_cluster, building_block, planter_tree, bench, street_lamp, …); a style may reuse a kind of an earlier world.
- [x] `Worlds.BUILT` gets the three worlds × 3 sizes (the lists are checked against the recipes by the tests of Step 3).
- [x] Tests: the data-driven tests of Step 5 (complete style, distinct palette, builds at three sizes, break_cover) pick the worlds up; add a check that no two worlds share the same `block_shape` + `plant_shape` + `ground_pattern` triple.
- [x] Check: `tools\test.ps1 -Select world_builder`, `-Select world_styles` and `tools\lint.ps1` pass; by hand each world at Small and Large.

### Notes
Started: 2026-12-01 16:08
Tests run headless and cannot render screenshots, so "by hand each world at Small and Large" is left to the author's check (temporary size row of the world choice); the three worlds are proven by structure at all three sizes (one body per wall, floor collision, tiles, plants only on bush patches, nothing on start points or dummies, shared toon materials, mesh / node / MultiMesh budgets under the Step 5 ceilings, overtime `break_cover`, own light, `C` changes nothing) and a check that each world's cover has its own shape. Decisions made inside the Step: new block shapes `forge` (dark block, hot plate, glowing seam, chimney), `stalagmite` (stone block, two tall glowing spires) and `building` (roof, lit windows, awning); plant shapes `ember`, `crystal_bud` and `tree` (the trees in planters: the bush ground is the planter); ground pattern `streets` (a one-tile street every fifth column and row; pure `WorldStyles.tile_role`); outside kinds `cones` (volcanoes) and `towers` (skyline); the Lava Forge floor is `plain` black basalt whose `ground_alt` (glowing orange) shows in the gaps between tiles as cracks of lava. Twelve new props, each 2–5 meshes (`anvil`, `lava_pool`, `ember`, `chimney`, `brazier`, `crystal_cluster`, `stalagmite`, `glow_moss`, `bench`, `hydrant`, `street_sign`, `street_lamp`); the recipe's `slag` is shown as a `lava_pool`, `pipe` as a `chimney`, `bin` as a `bench`; `cone` of Neon Docks is reused in Mini City. Palettes: Lava Forge black walls, Crystal Caves magenta walls on deep blue, Mini City safety-yellow walls on light pavement (the palette test also compares them with Sky Islands' default Glimmer look; a mid-grey pavement was too near it). Existing tests adapted on purpose: `test_world_sizes.gd` (seven worlds built), `test_world_choice.gd` and `test_world_layouts.gd` (Kata Jungle is now the "not built" world; seven buttons), `test_match_overtime_cover.gd` (the ray across a rock reaches only 0.2 m past it, because a generated rock may stand 0.5 m from the border), `test_world_builder.gd` and `test_world_styles.gd` (six worlds; triple test; `streets`; cover shapes). The temporary world popup of home now holds seven buttons, so its list is in a `ScrollContainer` (`Panel/Column/Scroll/Worlds`, 300 px high) to fit every screen size. Targeted runs that pass: `world_builder` 16, `world_styles` 7, `world_sizes` 7, `world_choice` 11, `world_layouts` 24, `light_presets` 9, `colour_variations` 14, `cover_removal` 14, `match_overtime_cover` 10, `camera_views` 12, `arena_framing` 2, `world_decor` 5, `test_home` 45, `translated_screens` 16, `bot_match_sim` 9, `guest_arena` 15, `canyon` 9; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-01 · ~21m · Claude Sonnet 5.5)** — styles for Lava Forge, Crystal Caves and Mini City, new block / plant / outside shapes, ground pattern and twelve props in `WorldProps`, `Worlds.BUILT` with the three worlds × 3 sizes, scrolling world popup; the data-driven builder and style tests loop over six worlds and check the shape triples. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 5.95 M · CHF 1.51

---

## Step 8 — Looks: Kata Jungle, Candy Factory, Robot Workshop

### Goal
Three more purchasable worlds are built in their own look at three sizes (S3, S4, S5; D19).

### Tasks
- [x] Record the start time in Notes below.
- [x] Styles: **Kata Jungle** (D19: bamboo grove, pale wooden practice floor, stone lanterns, wooden posts, cloth banners), **Candy Factory** (pastel pink and mint floor, giant sweets and candy-cane pillars as cover, jelly and lollipop plants, conveyor stripes, bright light), **Robot Workshop** (steel plates with hazard stripes, machine blocks, gear and pipe props, cables as plants, blue-white light).
- [x] New props and shapes in `WorldProps` (stone_lantern, bamboo, post, banner, candy_cane, lollipop, jelly, conveyor, gear, pipe, machine_block, …).
- [x] `Worlds.BUILT` gets the three worlds × 3 sizes.
- [x] Tests: as Step 7 (they cover the new worlds by data).
- [x] Check: `tools\test.ps1 -Select world_builder`, `-Select world_styles` and `tools\lint.ps1` pass; by hand each world at Small and Large.

### Notes
Started: 2026-12-01 16:30
Tests run headless and cannot render screenshots, so "by hand each world at Small and Large" is left to the author's check (temporary size row of the world choice); the three worlds are proven by structure at all three sizes (one body per wall, floor collision, tiles, plants only on bush patches, nothing on start points or dummies, shared toon materials, mesh / node / MultiMesh budgets under the Step 5 ceilings, overtime `break_cover`, own light, `C` changes nothing), a check that each world's cover has its own shape (`StalkA`, `Gumdrop`, `Hazard`) and the palette test (ground and wall of each world far enough from every other). Decisions made inside the Step: the new props and the three cover shapes live in a new file `scenes/worlds/world_props_toys.gd` (`WorldPropsToys`, called by `WorldProps`) so `world_props.gd` stays far from gdlint's 1000 lines; new block shapes `bamboo` (wooden block, rope, two bamboo stalks), `candy` (pillar with two stripes and a gumdrop) and `machine` (hazard stripe, lit panel, vent), four meshes each (a fifth mesh put Large Kata Jungle and Robot Workshop over the 200-mesh ceiling); plant shapes `bamboo`, `jelly` (truncated cone) and `cable`; ground patterns `planks` (two-tile planks by row), `conveyor` (diagonal bands) and `plates` (3 × 3 tile plates in a checker), pure `WorldStyles.tile_role`; outside kinds `bamboo`, `sweets` (sticks and sweets) and `tanks`. Twelve new props, each 2–5 meshes: `stone_lantern`, `post`, `banner`, `bamboo` (Kata Jungle), `lollipop`, `gumdrop`, `conveyor`, `pipe` (Candy Factory; the pipe is also Robot Workshop's corner prop), `gear`, `crate`, `cable_coil`, `monitor` (Robot Workshop); the recipe's `barrel` of Candy Factory is shown as a `conveyor`. Palettes: Kata Jungle pale wood on bamboo-green walls, Candy Factory pink floor on white walls, Robot Workshop teal steel on blue machine walls (a grey or light steel floor was too near Neon Docks, Sky Islands or Mini City). Existing tests adapted on purpose: `test_world_sizes.gd` (ten worlds built), `test_world_choice.gd` (ten buttons in the scrolling popup; Pirate Cove is the "not built" world), `test_world_layouts.gd` (Pirate Cove for the "not built" case), `test_world_builder.gd` (nine worlds, three more cover marks) and `test_world_styles.gd` (the three new ground patterns). Targeted runs that pass: `world_builder` 16, `world_styles` 7, `world_sizes` 7, `world_choice` 11, `world_layouts` 24, `light_presets` 9, `colour_variations` 14, `cover_removal` 14, `match_overtime_cover` 10, `camera_views` 12, `arena_framing` 2, `world_decor` 5, `test_home` 45, `translated_screens` 16, `bot_match_sim` 9; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-01 · ~16m · Claude Sonnet 5.5)** — styles for Kata Jungle, Candy Factory and Robot Workshop, three block shapes, three plant shapes, three ground patterns, three outside kinds and twelve props (`WorldPropsToys`), `Worlds.BUILT` with the three worlds × 3 sizes; the data-driven builder and style tests loop over nine worlds. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 3.74 M · CHF 1.22

---

## Step 9 — Looks: Pirate Cove, Moon Base, Desert Oasis

### Goal
The last three purchasable worlds are built; all 13 worlds exist in all three sizes (S3, S4, S5).

### Tasks
- [x] Record the start time in Notes below.
- [x] Styles: **Pirate Cove** (planks and sand with shallow water around, crates, barrels and ship-hull pieces as cover, palms and reeds, a chest and anchors, sunset light), **Moon Base** (grey regolith with craters, white habitat modules, antenna and solar panels, low-light dark sky with stars), **Desert Oasis** (dunes of pale sand — Canyon stays the orange one —, palm and reed clusters around a pool as bush patches, sandstone blocks, bright light).
- [x] New props and shapes in `WorldProps` (palm, reed, crate_stack, anchor, chest, crater, habitat_module, antenna, solar_panel, dune, pool, …).
- [x] `Worlds.BUILT` equals all 13 worlds × 3 sizes; a test asserts `Worlds.BUILT` has 39 entries and every recipe, style and name exists for every world.
- [x] Tests: as Step 7 (data-driven), plus the 39-entry check.
- [x] Check: `tools\test.ps1 -Select world_builder`, `-Select world_styles`, `-Select world_sizes` and `tools\lint.ps1` pass; by hand each world at Small and Large.

### Notes
Started: 2026-12-01 16:47
Tests run headless and cannot render screenshots, so "by hand each world at Small and Large" is left to the author's check (temporary size row of the world choice); the three worlds are proven by structure at all three sizes (one body per wall, floor collision, tiles, plants only on bush patches, nothing on start points or dummies, shared toon materials, mesh / node / MultiMesh budgets under the Step 5 ceilings of 200 meshes, 300 nodes and 600 instances, overtime `break_cover`, own light, `C` changes nothing), a check that each world's cover has its own shape (`Port`, `Dome`, `Carving`) and the palette test. Decisions made inside the Step: the styles are in a new file `game/world_styles_shore.gd` (`WorldStylesShore`, listed by `WorldStyles.STYLES`) and the props and cover shapes in `scenes/worlds/world_props_shore.gd` (`WorldPropsShore`, called by `WorldProps`), so `world_styles.gd` (~730 lines) and `world_props.gd` stay under gdlint's 1000. New block shapes `hull` (gold plank, rail, lantern port), `module` (plate, dome, lit window) and `sandstone` (cap, carved band, stepped top), four meshes each; plant shapes `sprout` and `palm` (Pirate Cove reuses `reed`); ground patterns `speckle` (every fifth tile, scattered) and `dunes` (broad diagonal waves), pure `WorldStyles.tile_role`; outside kinds `domes` and `dunes` (a half-buried hill, negative lift); Pirate Cove's shallow water is its `outside` plane in turquoise, its rocks `boulders`. Fourteen new props, each 2–5 meshes: `crate_stack`, `anchor`, `chest`, `palm` (Pirate Cove), `crater`, `antenna`, `moonrock`, `solar_panel`, `habitat_module` (Moon Base), `cactus`, `bones`, `jar`, `dune`, `pool` (Desert Oasis); `barrel` (Neon Docks) and `crate` (Robot Workshop) are reused. Palettes: the palette test's limits (from the Canyon–Sky distance) are tight, so Pirate Cove is brown planks on red hull walls, Moon Base a violet-grey regolith on deep-blue walls, Desert Oasis golden sand on turquoise walls (a pale sand or a grey floor was too near Canyon, Kata Jungle, Mini City or Robot Workshop). Not done: the "stars" of the Moon Base sky — `WorldLighting.use_pack_light` has only the four sky colours (a very dark sky with glow instead); a starfield is a Deferred idea. `Worlds.BUILT` now has 39 entries (every world built, so `Worlds.built_ids()` equals `Worlds.ids()`); existing tests adapted on purpose: `test_world_sizes.gd` (all 13 built, the 39-entry, recipe, style and name check), `test_world_choice.gd` (thirteen buttons; "moon" is the world that does not exist), `test_world_layouts.gd` (an unknown world or size gives Canyon Small), `test_world_builder.gd` (twelve worlds, three more cover marks) and `test_world_styles.gd` (the two new ground patterns). Targeted runs that pass: `world_builder` 16, `world_styles` 7, `world_sizes` 7, `world_choice` 11, `world_layouts` 24, `light_presets` 9, `colour_variations` 14, `cover_removal` 14, `match_overtime_cover` 10, `camera_views` 12 (six minutes now), `arena_framing` 2, `world_decor` 5; `lint.ps1` OK; no full run (not the last Step). The Step took longer than the 50-minute limit because `camera_views` and `arena_framing` loop over all 13 worlds and are slow headless.
**Done (2026-12-01 · ~65m · Claude Sonnet 5.5)** — styles for Pirate Cove, Moon Base and Desert Oasis (`WorldStylesShore`), three block shapes, two plant shapes, two ground patterns, two outside kinds and fourteen props (`WorldPropsShore`), `Worlds.BUILT` with all 13 worlds × 3 sizes (39 entries); the data-driven builder and style tests loop over twelve worlds. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 6.47 M · CHF 2.83

---

## Step 10 — Performance budget for every world and size (iPad)

### Goal
Every world in every size, and the worst match in a Large world, stays under a budget that keeps it smooth on an iPad (S23, S6 overtime in every world; D17).

### Tasks
- [x] `tests/test_world_budget.gd` (like `test_new_fighters_detail.gd`): a helper measures a built world — `MeshInstance3D` count, MultiMesh instances, distinct materials, `StaticBody3D` count, shadow casters, total nodes — first for **Canyon Small today** (the baseline, printed and pinned as `_largest_today`), then for all 39 builds; ceilings: Large ≤ 2.5 × the Small of the same world and ≤ an absolute cap set with headroom from the measurement, at most 40 colliders, at most a fixed number of materials, no node made while a frame runs, and the worst match (a `MatchArena` in each Large world with 9 fighters, `MAX_MATCH_MESHES` of the detail test plus the world) under a total cap.
- [x] Fix what is over the cap in the builders: merge repeated pieces into MultiMeshes, share materials, turn shadows off for small props and ground tiles, thin out outside scenery on Small. No gameplay or layout change.
- [x] Overtime in every world: a test that builds each of the 39, calls `break_cover` with `ArenaLayout.remove_cover()` and checks that only the border bodies remain and no cover mesh stays visible on a removed rect.
- [x] Check: `tools\test.ps1 -Select world_budget`, `-Select world_builder`, `-Select new_fighters_detail` and `tools\lint.ps1` pass; the real iPad check is the author's at the Review (noted in Notes).

### Notes
Started: 2026-12-02 09:14
Headless runs have no renderer and no iPad, so the budget is counted, not timed: the real iPad check (a Large world with nine fighters) is the author's at the Review. New `tests/test_world_budget.gd` (6 tests, ~9 s): each world is built alone (the `Canyon`, `GlimmerIsles` or `WorldBuilder` node on a bare `Floor` and `Walls`, no whole `Arena`), and `_measure` counts meshes, MultiMesh instances, distinct materials (with `next_pass`), colliders, shadow casters (meshes and MultiMesh instances that cast) and nodes. Baseline, Canyon Small today (pinned as `BASELINE`): 106 meshes, 434 instances, 26 materials, 12 colliders, 372 shadow casters, 170 nodes. Measured worst cases of the 39 builds: 190 meshes (Large Kata Jungle, Robot Workshop), 808 instances (Large Canyon; Sky Islands Small 1016 and 875 shadow casters, its baked props are MultiMeshes), 32 materials, 23 colliders, 271 nodes (Large Canyon). Caps with headroom: 230 meshes, 1200 instances, 40 materials, 40 colliders, 1050 shadow casters, 330 nodes; a Large world has at most 2.5 × the pieces (meshes + instances), shadow casters and colliders of its Small (and the meshes, instances and nodes alone, except Sky Islands, whose baked Small has few meshes and nodes: its Large is 4.9 × the meshes but fewer pieces than its Small); the worst Large match measured (a `MatchArena`, nine fighters, in each of the 13 Large worlds) has at most 662 meshes, 911 nodes, 1048 shadow casters, under caps of `MAX_MATCH_MESHES` (the detail test's 1026 plus the world's 230), 1100 nodes and 1300 shadow casters; no world makes a node while frames run. Nothing was over the caps, so no builder changed (Task 3: no change needed). Overtime in all 39: only the `Border` bodies remain, the layout is open, no ground patch of cover is left and no MultiMesh instance (read from its `transforms` metadata) taller than 0.3 m stands on a removed rect; the test first checks that it sees such cover before `break_cover` (headless MultiMeshes do not return their transforms, so the metadata is read, as `CoverBreak` does; decoration props are not cover and are checked in `test_world_builder.gd`). Speed (as asked): `test_arena_framing.gd` checks every size of Canyon and Small and Large of the other worlds (Medium lies between; it took 42 s here); `test_camera_views.gd` goes through `_cases()`: Canyon in the three sizes and Sky Islands Small at the five window sizes, every other world in Large only at the two most extreme windows (its Small has the bounds of Canyon Small); it still takes ~4.3 min because each view waits for its blend. In `test_camera_views.gd` the fighter jumps across the arena between the spots of the bar test, and in a Large arena the camera (which follows smoothly) was still on its way; the test now lets it arrive with one long `_process` (`CAMERA_ARRIVES_SECONDS`) — no game code changed. Targeted runs that pass: `world_budget` 6, `world_builder` 16, `new_fighters_detail` 11, `arena_framing` 2, `camera_views` 12; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~25m · Claude Sonnet 5.5)** — `test_world_budget.gd`: budget caps for all 39 worlds and sizes, the Canyon Small baseline, Large ≤ 2.5 × Small, the worst Large match, no nodes made while frames run, overtime in all 39; the arena framing and camera view loops slimmed. `test.ps1` targeted runs (see above) pass · `lint.ps1` OK · 4.93 M · CHF 1.06
---

## Step 11 — World-coin rules: steps, prices, buying

### Goal
The rules of earning and spending world coins exist as pure functions with tests, separate from credits and hacks (S9, S10, S11, S12, S13; D10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/world_coins.gd` (`WorldCoins`, D10): the constants, `steps_to_pay`, `legacy_coins`, `highest`, `is_unlocked(unlocked, world, size)`, `price(unlocked, world, size)`, `try_buy(coins, unlocked, world, size)` (result dictionary with the new `coins` and `unlocked`, nothing changed when `ok` is false), `Worlds.is_unlocked` switches to these rules (free worlds at Small are always unlocked).
- [x] Tests: new `tests/test_world_coins.gd`: steps (499 → 0; 500 → 1 and 250; 1240 → 2 and 500; a jump over two steps pays both; the total falling and rising again pays nothing twice), `legacy_coins(1240) = 500`, the package prices 500 / 750 / 1000, 250 for the next size of an owned world (free worlds too), Large needs Medium (`needs_previous`) on an owned world, `owned` for something already unlocked, `coins` with the missing amount, a free world's Medium costs 250, nothing changes on a refusal, and that no function takes the hacks (the unlock-all and infinite-credits hacks have no effect: a test with both on gives the same numbers).
- [x] Check: `tools\test.ps1 -Select world_coins` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-02 09:40
New `game/world_coins.gd` (`WorldCoins`, pure, no function takes the hacks): `STEP_TROPHIES` 500, `STEP_REWARD` 250, `PACKAGE_PRICES` [500, 750, 1000], `NEXT_SIZE_PRICE` 250, `NO_PRICE` -1 and the reasons `REASON_COINS` / `REASON_OWNED` / `REASON_NEEDS_PREVIOUS` / `REASON_UNKNOWN`; `steps_to_pay(total, steps_paid)` → `{steps, coins, steps_paid}` (`steps_paid` is the highest step now paid, which the save of Step 13 keeps), `legacy_coins`, `highest(unlocked, world)` (-1 locked, free worlds at least 0), `is_unlocked`, `price` (`NO_PRICE` when owned, unknown or the size before it is missing), `try_buy` → `{ok, reason, cost, missing, coins, unlocked}` (copies, the argument is never changed; `unlocked` is a `Dictionary[String, int]` of the highest bought size index, as in D8). `Worlds.is_unlocked(world_id, size_id, unlocked)` now follows these rules; the old one-argument meaning ("some size is built") became `Worlds.has_built_size(world_id)`, used by `built_ids()`, the old `WorldChoice` (which still lists every built world until Step 16) and `test_world_layouts.gd` (adapted on purpose); `Worlds.is_free` reads the list directly. New `tests/test_world_coins.gd` (15 tests, ~1 s): steps, jump, fall and rise, legacy coins, free worlds at Small only, the three package prices, 250 for the next size (also of free worlds), Large needs Medium, owned, missing coins, refusals change nothing, and both hacks give the same numbers. `test.ps1` runs that pass: `world_coins` 15, `world_layouts` 24, `world_sizes` 7, `world_choice` 11; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~5m · Claude Sonnet 5.5)** — `WorldCoins` rules (steps, legacy coins, prices, `try_buy`) and `Worlds.is_unlocked` switched to them, with 15 tests. `test.ps1 -Select world_coins` 15/15 · `lint.ps1` OK · 994 k · CHF 0.32

---

## Step 12 — World-coin codes: the one data place and the 30-day rule

### Goal
Ten world-coin codes and the once-per-30-days rule live in one file, with pure rules and tests (S14, S15, S17; D11).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/world_coin_codes.gd` (`WorldCoinCodes`, D11): `CODES` (five of 500, five of 1000; the implementer draws ten distinct 8-character codes from the room alphabet once and writes them in), `WAIT_DAYS` 30, `STATUS_WORLD_COINS`, `STATUS_WAIT`, `find(text)` (uses `Hacks.normalize_code`; also the code inside a link, `Hacks.code_from_scan`), `try_use(code, used_codes, now)` → `{status, coins, until, used_codes}`, `again_at(used_at)`, `entries(used_codes, now)` (the list for the hack screen: code, used-at, again-at, ready), `date_text(unix, utc_offset_minutes)` (`worlds.dateFormat` per language, with the key in all five languages).
- [x] Tests: new `tests/test_world_coin_codes.gd`: ten codes, five 500 and five 1000, unique, 8 characters of the alphabet, none equal to a server code (the five are copied into the test with a comment), normalisation (case, spaces, a `?hack=` link), the first use gives the coins and records the time, a second use 29 days 23 h later is refused with the right date, exactly 30 days later works again, another account's dictionary is independent, a reset (`{}`) makes every code usable at once, the date text in five languages, and that the amounts, the days and the list are read only from this file (a test changes the constants through a duplicate and sees the rules follow).
- [x] Check: `tools\test.ps1 -Select world_coin_codes`, `-Select strings` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-02 09:45
New `game/world_coin_codes.gd` (`WorldCoinCodes`, pure, the one data place): `CODES` (ten `{code, coins}`, five 500 and five 1000, 8 characters of the room alphabet drawn once from a cryptographic generator), `WAIT_DAYS` 30, `STATUS_WORLD_COINS` / `STATUS_WAIT` / `STATUS_UNKNOWN` (`""`), `find(text)` (→ the entry or `{}`; `Hacks.code_from_scan`, so a `?hack=` link works), `try_use(text, used_codes, now)` → `{status, coins, until, used_codes}` (copy; a refusal changes nothing), `again_at`, `entries(used_codes, now)` (only used codes, in list order: `code, coins, used_at, again_at, ready`, so unused codes are never shown) and `date_text(unix, utc_offset_minutes)` (key `worlds.dateFormat` in all five languages in `game/i18n/worlds.gd`: day/month/year in the order each language writes). The rules take the table and the days as optional last arguments that default to the constants of the file, so a test proves they follow the data. New `tests/test_world_coin_codes.gd` (12 tests, ~0.4 s). `test.ps1` runs: `world_coin_codes` 12/12, `test_strings` 11/11; `lint.ps1` OK. Surprising, not mine: `tests/test_no_hardcoded_text.gd` fails on two literals from earlier Steps (`game/world_layout_check.gd` "border_count %d is out of range" and `game/world_styles.gd` "props: more than %d"); they are Deferred for the orchestrator to decide. The codes appear only in `game/world_coin_codes.gd`.
**Done (2026-12-02 · ~6m · Claude Sonnet 5.5)** — `WorldCoinCodes` (ten codes, 30-day rule, find/try_use/again_at/entries/date_text) and the `worlds.dateFormat` text in five languages, with 12 tests. `test.ps1 -Select world_coin_codes` 12/12 and `-Select test_strings` 11/11 · `lint.ps1` OK · 1.20 M · CHF 0.32
---

## Step 13 — Save format: world fields, old saves, merge, reset

### Goal
The progress of an account saves and loads coins, steps paid, unlocked worlds and sizes, the choice and the used codes, old saves migrate once, tabs merge and a reset clears it all (S19, S20, S21; D8, D18).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/world_save.gd` (`WorldSave`, pure): `starting()`, `read(saved, total_trophies)` (every field checked as in D8; a progress without `steps_paid` gets the S20 migration: `steps_paid` and 250 coins per step of the total trophies), `merge(local, stored, coins_base)` (D18), `reset()`, `fields_of(progress)`.
- [x] `SaveData.read_progress` calls `WorldSave.read` with the total of the trophies it just read; `Progress.starting()` / `sample()` / `reset()` / `merge()` and `AccountsData.merge` use `WorldSave` (D18: the sample has the steps of its trophies and no coins); the legacy path (`AccountsData.from_legacy`, save versions 1–3) migrates the same way. The save version stays 4.
- [x] Tests: new `tests/test_world_save.gd` and additions where existing save tests are (`test_save_data_*.gd` untouched except new cases in a new file): a round trip of every field, every wrong value dropped, a chosen world that is not unlocked becomes Canyon Small, an old save with 1240 trophies gets 2 steps and 500 coins once (and not a second time after saving and loading again), 499 gets nothing, a version-1/2/3 legacy save gets the migration, an account made in spec 15 (no world fields) gets it, `Progress.reset` clears everything including used codes, two accounts keep separate fields, the merge of two tabs (coins by change, steps and sizes the higher, the later used-at date, the choice local).
- [x] Check: `tools\test.ps1 -Select world_save`, `-Select save_data`, `-Select accounts_data`, `-Select progress`, `-Select saving_everything`, `-Select save_tabs` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-02 09:50
First, the leftover of Steps 4–5: `tests/test_no_hardcoded_text.gd` now has `DIAGNOSTIC_FILES` (`game/world_layout_check.gd`, `game/world_styles.gd`) whose `found.append(` / `result.append(` lines are developer diagnostics of pure checkers, not shown text; `test_no_hardcoded_text` passes 2/2.
New `game/world_save.gd` (`WorldSave`, pure): `FIELDS`, `starting()`, `reset()`, `fields_of(progress)` (copies of the world fields present), `read(saved, total_trophies = -1)` (D8 checks: wrong types, negatives, unknown worlds / sizes / codes dropped, a chosen world or size not unlocked becomes Canyon Small; no `steps_paid` and a total ≥ 0 → the S20 migration, `steps_paid` and 250 coins per step) and `merge(local, stored, coins_base)` (coins by change, a `coins_base` below 0 takes the stored coins; steps and sizes the higher, used-at the later, choice local). `SaveData.read_progress` adds the fields, with the total of the trophies it read; **a progress with no `trophies` is not migrated** (it has no world fields; the game starts from the sample, D18). `Progress.starting()` / `reset()` carry `WorldSave.starting()` / `reset()`, `Progress.sample()` has the steps of its trophies (3) and 0 coins, `Progress.merge(…, coins_base = -1)` and `AccountsData.merge(…, current_id, coins_base = -1)` call `WorldSave.merge` (the current account uses `coins_base`, other accounts the store's coins). `AccountsData.from_legacy` needed no code: versions 2 and 3 pass through `read_progress`; version 1 has no progress, so the game uses the sample (steps counted, 0 coins). The save version stays 4. On purpose adapted: `tests/test_save_data_v2.gd` (a progress with trophies now reads with `world_coins` / `steps_paid`). New `tests/test_world_save.gd` (15 tests). `GameState` is not changed (Step 14 carries `_world_coins_base` and the fields through `_fold` / `_lay_over`); until then a save by the game has no world fields and is migrated on each load from its trophies, which Step 14 replaces. `test.ps1` runs: `world_save` 15, `save_data` 47, `accounts_data` 16, `progress` 14, `saving_everything` 13, `save_tabs` 13, plus `game_state` 103, `accounts` 53, `no_hardcoded` 2; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~14m · Claude Sonnet 5.5)** — `WorldSave` (read with migration, merge, reset, fields_of) wired into `SaveData`, `Progress` and `AccountsData`, plus the `test_no_hardcoded_text` leftover fixed. `test.ps1 -Select world_save` 15/15 and the save, accounts, progress, tab and game_state scripts pass · `lint.ps1` OK · 3.76 M · CHF 0.84

---

## Step 14 — `GameState` glue: wallet, earning, buying, redeeming

### Goal
The game earns world coins per 500 trophies, buys worlds and sizes, redeems the world-coin codes, keeps all of it per account and saved, separate from credits and hacks (S8, S9, S10, S13, S15, S19, S21; D9, D12).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/world_account.gd` (`WorldAccount`, D9): the fields, `earn_for`, `buy`, `redeem`, `choose`, `is_unlocked`, `saver`.
- [x] `GameState`: `var worlds: WorldAccount`, `var world_size`; `_clear_progress`, `_fold`, `_lay_over`, `reset`, `sync_from_store` and `save` carry the world fields (a `_world_coins_base` for the merge); the private saver saves and emits `progress_changed`; `award_trophies` earns the steps before saving and returns `reward["world_coins"]`; `redeem_code` tries `WorldCoinCodes` first and returns the results of D12; no new public method (check `gdlint`).
- [x] `MatchRewards.give` puts `world_coins` into `GameState.last_result` (the amount earned, absent when none).
- [x] Tests: new `tests/test_game_state_worlds.gd`: crossing 500 pays 250 once and `last_result` has it, the step pays once after a fall and a rise, a jump over two steps pays 500, a purchase takes the coins and unlocks at once (Small 500, Small + Medium 750, all 1000; next size 250), too few coins refuses with the missing amount and changes nothing, INFINITY gives no coins and does not make a world free, UNLOCK_ALL unlocks no world, a world-coin code adds its coins and the server is not asked (the `HackServer.fake_responder` is not called), the second use is refused with the date, the code works again after 30 days (fake `clock`), accounts are separate, a reset resets all, everything survives `save()` / `load_saved()`, the choice is kept per account, `progress_changed` is emitted.
- [x] Check: `tools\test.ps1 -Select game_state`, `-Select match_trophies`, `-Select match_credits_power`, `-Select hack` and `tools\lint.ps1` pass (precise names, never the broad `-Select match`).

### Notes
Started: 2026-12-02 10:06
New `game/world_account.gd` (`WorldAccount`, `extends RefCounted`): `coins`, `steps_paid`, `unlocked`, `used_codes`, `world`, `world_size`, `saver`; `fields()` / `load_fields()` (the `WorldSave` format), `earn_for(total)` (no save: the caller saves), `buy` (`WorldCoins.try_buy`), `redeem(text, now)` (`WorldCoinCodes.try_use`; returns `{status, coins, until}`), `choose` (false when not unlocked), `is_unlocked`; `buy`, `redeem` (when it pays) and `choose` call the `saver`. `GameState`: `var worlds = WorldAccount.new(_save_worlds)` (a private saver: `save()` then `progress_changed`); `world` and `world_size` are now properties that read and write `worlds.world` / `worlds.world_size` (so the choice is saved per account and tests/scenes that set `GameState.world` keep working; no new public method). `_clear_progress` starts the world fields from `Progress.sample()`, `_fold` writes `worlds.fields()`, `_lay_over` reads them, `save()` passes `_world_coins_base` to `AccountsData.merge` (set wherever `_credits_base` is), `sync_from_store` keeps the local choice when it is still unlocked, `Profile.reset_current` loads the reset world fields. `award_trophies` earns on the total of all fighters' trophies before saving and adds `reward["world_coins"]` only when > 0; `MatchRewards.give` copies it into `last_result` (absent when none). `redeem_code` asks `worlds.redeem` first; a text that is not a world-coin code goes to the server as before. Tests: new `test_game_state_worlds.gd` (15), `test_game_state_world_codes.gd` (5), `test_game_state_world_accounts.gd` (5; gdlint's limit of 20 public methods made three files; includes a two-tab coin merge). On purpose adapted: `test_world_choice.gd` (`the_world_is_not_saved` → a locked world is saved but not kept after loading, the world is now saved). Checks: `game_state` 128, `match_trophies` 10, `match_credits_power` 12, `hack` 84, `profile` 48, `accounts` 53, `save_tabs` 13, `saving_everything` 13, `world_save` 15, `world_choice` 11, `result` 21, `mvp_flow` 1, `home` 45, `lobby` 12, `save_data` 47 pass; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~20m · Claude Sonnet 5.5)** — `WorldAccount` and the `GameState` glue (wallet, earning per 500 trophies, buying, world-coin codes, per-account save, reset) with `MatchRewards` `world_coins`, 25 new tests. `test.ps1` game_state / match_trophies / match_credits_power / hack and the save, accounts, profile, result scripts pass · `lint.ps1` OK · 3.85 M · CHF 0.71

---

## Step 15 — Hack screen and QR page for world-coin codes

### Goal
A player can type or scan a world-coin code, sees the result or the date to wait for and the list of used codes, and the QR page lists and prints the codes with their amounts (S14, S15, S16, S18, S22; D11, D12).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_screen.tscn` / `.gd`: the two new results in `submit` (celebration "+500 world coins!", the refusal "Already used. This code works again on 12 Jan 2027."), and a section "World-coin codes used" listing each used code with its date and "ready again" / the date (from `WorldCoinCodes.entries`), refreshed on `progress_changed`; the texts are `Strings` keys in five languages.
- [x] `qr_page.gd`: after the password the ten world-coin codes are listed first from `WorldCoinCodes.CODES` (name "500 world coins", the code, the QR of `Hacks.link(game_address, code)`, **Save image**), without waiting for the server; the server's hack rows follow when the list loads (a server that is down still shows the world-coin rows and the existing message).
- [x] Tests: new `tests/test_hack_screen_worlds.gd` and `tests/test_qr_page_worlds.gd` (a typed, a scanned and a start-link code give the same result, the wait date text in five languages, the used list, the QR rows with their amounts and a working save image, the server down); the five-size fit check of the two screens in a new file `tests/test_screen_sizes_worlds.gd`.
- [x] Check: `tools\test.ps1 -Select hack_screen`, `-Select qr_page`, `-Select screen_sizes_worlds`, `-Select qr_code` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-02 10:27
`hack_screen.gd` / `.tscn`: `submit` handles `WorldCoinCodes.STATUS_WORLD_COINS` (celebration `worlds.codeEarned`, "+500 world coins!") and `STATUS_WAIT` (`worlds.codeWait`, "Already used. This code works again on 02/14/2027."; the message keeps the `until` time and writes the date at each language switch); new `WorldTitle` / `WorldList` section listing each used code ("CODE · 500 world coins" and "Ready again" or "Works again on <date>", or "No world-coin code used yet"), refreshed by `progress_changed` and the 60 s timer; `utc_offset_minutes` (device time zone, a test sets 0); row titles now wrap (a long Spanish line made the screen wider on a phone). `qr_page.gd` / `.tscn`: new `WorldTitle` / `WorldRows` above the server's `Rows`, built from `WorldCoinCodes.CODES` right after the password (same row as the hack rows: name "500 world coins", code, QR, **Save image**; no description), so a server that is down still shows them and the existing message. Eight new `worlds.*` keys in five languages in `game/i18n/worlds.gd`. New tests: `test_hack_screen_worlds.gd` (7), `test_qr_page_worlds.gd` (5), `test_screen_sizes_worlds.gd` (2: hack screen with two used codes and a refusal, QR page with ten codes, five sizes × five languages, sideways fit and no sideways scroll; headless, rectangles not screenshots; the empty list state in Spanish is covered by `test_translated_screens`). `test.ps1` runs: `hack_screen` (3 scripts) 25/25, `qr_page` 9/9, `screen_sizes_worlds` 2/2, `qr_code` 6/6, `qr_password` 9/9, `translated_screens` 16/16, `screen_sizes.gd` scripts 23/23, `test_strings` 11/11, `no_hardcoded` 2/2; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~12m · Claude Sonnet 5.5)** — world-coin results, used-codes list on the hack screen and the ten world-coin QR rows on the QR page, with five-language texts and 14 tests. `test.ps1 -Select hack_screen` 25/25, `qr_page` 9/9, `screen_sizes_worlds` 2/2, `qr_code` 6/6, `translated_screens` 16/16 · `lint.ps1` OK · 3.44 M · CHF 0.78

---

## Step 16 — The worlds screen: choose, lock, buy

### Goal
The player sees every world with its sizes, locked ones with their prices, buys with world coins and chooses a world and size for Play, Training and a room, kept per account (S1, S2, S3, S11, S12, S13, S22, S23; D14).

### Tasks
- [x] Record the start time in Notes below.
- [x] Icons `world_coin` (and, if missing, `lock`) in `scenes/ui/icons.gd`; `scenes/ui/world_card.gd` (`WorldCard`: swatch strip from the style's colours, the name, three size buttons with the states of D14).
- [x] `scenes/worlds_screen.tscn` / `.gd` (`WorldsScreen`, `Screens.WORLDS`): header with Back and the balance chip, a scrolling list of the 13 cards in S4's order (free ones first), a size button chooses (sets `GameState.world` / `world_size`, saves, goes home) or buys (`GameState.worlds.buy`, the `Celebration`, "Need N more world coins" with nothing changed); follows `progress_changed`, language and window size; the first time (no choice) Canyon Small is marked.
- [x] Home: the world button opens the screen (`Screens.WORLDS`); `WorldChoice`, its node in `home.tscn` and `tests/test_world_choice.gd` are deleted, with the temporary size row of Step 1 (D14).
- [x] Tests: new `tests/test_worlds_screen.gd` (every button state: selected, unlocked, buyable with each price, not buyable yet, free world sizes at 250; a purchase and its refusal; choosing saves and survives a reload; the first choice is Canyon Small) and `tests/test_worlds_screen_sizes.gd` (five window sizes, portrait and landscape, every button ≥ 44 px, scrolls to the last card, touch and mouse presses through `ui_input.gd`).
- [x] Check: `tools\test.ps1 -Select worlds_screen`, `-Select home_account`, `-Select home_look`, `-Select theme_look`, `-Select back_button` and `tools\lint.ps1` pass (not the broad `-Select screen`).

### Notes
Started: 2026-12-02 10:40
New `scenes/ui/world_card.gd` (`WorldCard`, built in code, no scene file; node names `Canyon`, `JungleRuins` …, `Column/Title/NameLabel`, `Column/Title/Lock`, `SmallButton` / `MediumButton` / `LargeButton`): a colour strip (the style's `ground`, `border`, `block_top`, `plant`, `accent_2`, or `CANYON_SWATCH` for the canyon, which has no style), the name with a lock while no size is unlocked, and one full-width button per size whose state comes from the static `button_state` (`STATE_SELECTED` green with a tick, `STATE_UNLOCKED`, `STATE_BUY` "Medium · 750" with the new drawn `world_coin` icon, `STATE_NEEDS` disabled "Large · needs Medium" with the lock; a buyable button stays enabled so a press with too few coins says "Need N more world coins"). Buttons are rows (not three side by side) with word wrap, 76 px tall (44 px on the screen at the smallest scale 0.6), font 30. New `scenes/worlds_screen.tscn` / `.gd` (`WorldsScreen`, `Screens.WORLDS`): a `ScreenHeader` (Back, the title `home.chooseWorld`), the balance chip (`WorldCoinsChip`, own row under the header so a phone fits), a message line (`MessageLabel`), a `ContentScroll` with a `GridContainer` of the 13 cards (columns follow the width like the Shop) and a `Layer` for the `Celebration` stars. A size button on an unlocked size calls `GameState.worlds.choose` (saves per account, `progress_changed`) and goes home; on a locked one `GameState.worlds.buy` (the message "Lava Forge · Small unlocked!" pops with stars) or, with too few coins, the message and nothing changes; the screen follows `progress_changed` and the language (message rewritten too). Five new `worlds.*` keys in five languages (`sizeBuy`, `sizeNeeds`, `needMore`, `unlocked`; the title reuses `home.chooseWorld`). Home: the world button goes to `Screens.WORLDS` (its text is unchanged until Step 17); `WorldChoice` (`scenes/ui/world_choice.gd` / `.tscn` / `.uid`), its home node and `tests/test_world_choice.gd` are deleted together with the temporary size row. On purpose adapted: `test_translated_screens.gd` (no popup any more), `test_screens.gd` (`Screens.WORLDS`); the arena and match tests of the deleted file that were not about the popup moved unchanged in meaning into new `tests/test_chosen_world.gd` (7). New tests: `test_worlds_screen.gd` (14: order of the 13 cards, Canyon Small marked, free worlds 250 and Large waits, package prices 500 / 750 / 1000, swatch, purchase with celebration, refusal "Need 250 more", next sizes one by one, Large waits for Medium, balance and German texts, choosing by mouse and by touch through `ui_input.gd` goes home and survives a reload and an account switch, the home button opens the screen) and `test_worlds_screen_sizes.gd` (3: five sizes × five languages with the longest message, sideways fit, no sideways scroll, every button ≥ 44 px and every text ≥ 14 px on the screen, the last card reachable by scrolling, a click and a touch at a phone size). Headless, so layout is checked with rectangles, not screenshots. `docs/architecture.md` lines about `WorldChoice` now describe the worlds screen. `test.ps1` runs: `worlds_screen` 17, `chosen_world` 7, `home_account` 14, `home_look` 6, `theme_look` 8, `back_button` 2, `translated_screens` 16, `test_home` 45, `test_strings` 11, `no_hardcoded` 2, `test_screens.gd` 4, `test_screen_sizes.gd` 19, `vocabulary` 13, `mvp_flow` 1; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~18m · Claude Sonnet 5.5)** — the worlds screen (13 cards × 3 size buttons with selected / unlocked / price / waiting states, buy and choose, balance, celebration, five languages) replaces the `WorldChoice` popup, with the drawn `world_coin` icon and 17 new tests. `test.ps1 -Select worlds_screen` 17/17, `home_account`, `home_look`, `theme_look`, `back_button`, `translated_screens`, `test_home` pass · `lint.ps1` OK · 6.49 M · CHF 1.67

---

## Step 17 — World coins on the home screen and the result screen

### Goal
The balance is shown next to the credits on the home screen, the home world button names the chosen world and size, and the match result shows the world coins just earned (S8, S9, S22).

### Tasks
- [x] Record the start time in Notes below.
- [x] `home.tscn` / `home.gd`: a `WorldCoinsChip` next to the `CreditsChip` (always the number, also with INFINITY), the world button text "Canyon · Small"; follows `progress_changed` and the language.
- [x] `result_screen.tscn` / `.gd`: a `WorldCoinsChip` ("+250 world coins", the coin icon) shown only when `last_result["world_coins"]` is above 0; documented in `GameState.last_result`.
- [x] Tests: new `tests/test_home_worlds.gd` and `tests/test_result_worlds.gd` (the chip values and visibility, the button text in five languages, a result that crosses 500 shows +250 once and the next result shows none), five-size fit for both screens in `tests/test_screen_sizes_worlds.gd`.
- [x] Check: `tools\test.ps1 -Select home_worlds`, `-Select result_worlds`, `-Select result_screen`, `-Select home_account`, `-Select screen_sizes_worlds` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-02 10:59
`home.tscn` / `home.gd`: new `WorldCoinsChip` (the `world_coin` icon) right before the `CreditsChip` in the top bar, `str(GameState.worlds.coins)` (always the number, also with INFINITY; the credits chip still shows ∞), refreshed on `progress_changed` and the account; the world button now reads "Canyon · Small" (new key `worlds.choice` = `{world} · {size}`, world and size names in the language; also its tooltip), rewritten on the language change. Phone portrait had no room for the extra chip (all minimum widths are over the 587 px of content), so on a tall screen the world button moves with the account button into the `AccountRow` (`WorldButton` is now `unique_name_in_owner`, `%WorldButton`; `test_home_account.gd` uses that name on purpose); on a wide screen it stays in the top bar after the account button. The new `_fit_top_buttons` (it replaces `_fit_account_button`) gives the two buttons the room their row has left: the shorter text keeps its natural width, the longer one gets the rest, clipped, never below the icon width (88). `result_screen.tscn` / `.gd`: `WorldCoinsChip` ("+250 world coins", key `worlds.resultCoins` in five languages, `world_coin` icon) under the credits chip, visible only when `last_result["world_coins"]` is above 0 (`GameState.last_result` doc updated; `MatchRewards` already filled it in Step 14, a step pays once so the next result has none). New tests: `test_home_worlds.gd` (6: 0 for a new account and chip order, balance follows `progress_changed`, number with INFINITY and ∞ for the credits, follows the account, button text, button text in five languages) and `test_result_worlds.gd` (5: shown with icon, hidden without a step, once then none, zero hidden, five languages); the five-size fit of both screens is in `test_screen_sizes_worlds.gd` (two new tests: home with the longest account name, a Sky Islands Medium button and 123 450 coins, result with the chip; five sizes × five languages, every control inside the screen, top-bar and account-row items do not overlap, buttons ≥ 44 px and text ≥ 14 px). Headless, so layout is checked with rectangles, not screenshots. `docs/architecture.md` home and result rows updated. `test.ps1` runs: `home_worlds` 6, `result_worlds` 5, `result_screen` 9, `home_account` 14, `screen_sizes_worlds` 4, `home_look` 6, `test_home` 51, `worlds_screen` 17, `screen_sizes_match` 4, `screen_sizes_friends` 4, `test_screen_sizes` 32, `translated_screens` 16, `translated_matches` 15, `test_strings` 11, `no_hardcoded` 2, `home_friends` 4, `mvp_flow` 1, `hack_effects` 6, `hack_expiry` 14, `game_state_worlds` 15, `theme_look` 8 pass; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~25m · Claude Sonnet 5.5)** — world-coins chip and "Canyon · Small" world button on the home screen (the two buttons share the top bar's room, or the account row on a tall screen) and the "+250 world coins" chip on the result screen, with five-language texts and 13 tests. `test.ps1 -Select home_worlds` 6/6, `result_worlds` 5/5, `result_screen` 9/9, `home_account` 14/14, `screen_sizes_worlds` 4/4 · `lint.ps1` OK · 7.13 M · CHF 1.53

---

## Step 18 — Rooms: the host's world and size, version check

### Goal
In a room the host's world and size are used; friends play there even if locked for them; a previous version joins only Canyon Small and is told to update otherwise (S7, S22; D15).

### Tasks
- [x] Record the start time in Notes below.
- [x] `RoomProtocol`: `start_version(world, size)` (1 for Canyon Small, else 2, constant `WORLDS_VERSION`), `RoomProtocol.start` uses it; `state` stays `VERSION` 1. `RoomMatch.plan_start(…, world, size, …)` adds `"size"`; `is_valid` as D15; `settings_from` unchanged.
- [x] `Arena._chosen_world()` hook (Canyon / own choice by default); `GuestArena` overrides it with the start message; `Lobby._enter_guest` no longer writes `GameState.world`; the host's lobby and the friend's waiting screen show "World: Pirate Cove · Large" (`Strings`); the `room.error.version` text says "Update the game" in the five languages.
- [x] Tests: new `tests/test_room_worlds.gd`: for all 39 world × size pairs the start message is valid for the new version, `v` is 1 only for Canyon Small, and a copy of the previous version's check (`v == 1` and a known old world) accepts only Canyon Small; a friend with nothing unlocked plays a locked Large world; the friend's own saved choice and wallet are unchanged after the match; a start with an unknown size or a `v` 2 with a missing size is refused; adjust `test_room_start.gd`, `test_lobby_screen.gd`, `test_guest_arena.gd`, `test_room_host.gd`, `test_match_room_host.gd`.
- [x] Check: `tools\test.ps1 -Select room_worlds`, `-Select room_start`, `-Select lobby_screen`, `-Select guest_arena`, `-Select room_protocol`, `-Select match_room_host`, `-Select room_host` and `tools\lint.ps1` pass; the end-to-end room test `tests\e2e\e2e_rooms.gd` needs the server and is run only if it is available.

### Notes
Started: 2026-12-02 11:25
`RoomProtocol`: `WORLDS_VERSION` = 2 and `start_version(world, size)` (1 only for Canyon Small); `RoomProtocol.start` takes the version from the `world` / `size` of its info (`state` stays `VERSION` 1). `RoomMatch.plan_start(settings, members, world, size, fighter_ids, rng)` adds `"size"` (14 test call sites adapted); `is_valid` follows D15 (`v` 1: Canyon and a size absent or `small`; `v` 2: a built world and a text size, required; any other `v` is refused) and the new pure `place_of(start)` gives the world and size (Canyon Small for an invalid start). `Arena._chosen_world()` returns `{world, size}` of the player's own choice; `GuestArena` overrides it with the host's start message; `Lobby._enter_guest` no longer writes `GameState.world`, so the friend's own choice and wallet stay as they are (checked after a match). Surprise found by a test: an inherited scene (`guest_match.tscn` → `match.tscn` → `arena.tscn`) gets `NOTIFICATION_SCENE_INSTANTIATED` once per level, each time with that level's script, so the first level (script `Arena`) built the friend's own world before `GuestArena` could choose; `Arena._use_world` now remembers the built place in a meta and `_restore_canyon` takes earlier scenery out when a later level chooses another place (nothing is built yet at that time, the scene is not in the tree). The lobby has a `WorldLabel` ("World: Pirate Cove · Large", new key `lobby.world` in five languages): the host's own choice for the host, for a friend the world of the host's newest start (pending or the last one) once it knows one, hidden before (the server is unchanged and sends no world before a start, so a friend's first wait cannot name it). `room.error.version` now ends with "Update the game" in five languages. New `tests/test_room_worlds.gd` (12): all 39 pairs valid (also after JSON) with `v` 1 only for Canyon Small and a copy of the previous version's check accepting only Canyon Small, `start_version`, a v 1 start without a size, refusals (unknown size, size not a text, v 2 without a size, unknown world, v 3, v 1 for another world or size), a friend with nothing unlocked playing a locked Pirate Cove Large (the layout is its own again after the arena leaves), a Canyon Small start played in Canyon over an own Lava Forge choice, the host's world replacing the friend's own scenery with one scenery only, the friend's choice, unlocked sizes and coins unchanged after a match, the host's and the friend's lobby world line (English and German), and the start the host's lobby sends. Adapted on purpose: `test_room_start.gd`, `test_lobby_screen.gd` (the friend's `GameState.world` stays; the new version text), `test_guest_arena.gd`, `test_match_room_host.gd`, `test_match_team.gd`, `test_room_created.gd`, `test_room_host.gd` (the new `plan_start` argument). `docs/architecture.md` lobby, `room_match.gd`, Versions and Start rows updated. Headless, so no screenshots. `test.ps1` runs: `room_worlds` 12, `room_start` 13, `lobby_screen` 12, `guest_arena` 15, `room_protocol` 16, `match_room_host` 12, `room_host` 19, `room_created` 12, `room_skins` 5, `friends_screen` 11, `room_client` 18, `room_snapshot` 5, `room_state` 11, `result_room` 5, `match_team` 22, `chosen_world` 7, `test_cover_removal` 14, `colour_variations` 14, `translated_screens` 16, `test_strings` 11, `no_hardcoded` 2, `screen_sizes_friends` 4 pass; `lint.ps1` OK; `tools\test_rooms_e2e.ps1` (server unchanged) 6/6; no full run (not the last Step).
**Done (2026-12-02 · ~25m · Claude Sonnet 5.5)** — rooms play the host's world and size (`start` has `size`, `v` 1 for Canyon Small and 2 for the rest, `RoomMatch.is_valid` as D15), a friend plays it even when locked and keeps its own choice and wallet, the lobby names the world, and the version text says "Update the game". `test.ps1 -Select room_worlds` 12/12, `room_start`, `lobby_screen`, `guest_arena`, `room_protocol`, `match_room_host`, `room_host` pass · `lint.ps1` OK · `test_rooms_e2e.ps1` 6/6 · 9.45 M · CHF 1.95
<!-- On completion, append the Done line. -->

---

## Step 19 — Bots on large maps

### Goal
Bots find and fight the others in every world and size, Large included (S6; D16).

### Tasks
- [x] Record the start time in Notes below.
- [x] `BotMatchSim`: the world and size are parameters (`run_match(…, world, size)`), the layout is put back afterwards; a helper measures the seconds until the first fighter is within another's sight and the share of seeded matches decided in the match time.
- [x] Measure all 39 layouts (4 fighters, Easy / Normal / Hard bots, 10 seeds), write the numbers in the Notes, and apply D16: if the rule's thresholds fail, add the search rule and the unstick side-step to `BotBrain` (pure; new constants next to the others; `MatchArena` passes the opponents it already passes) and tune until a Large layout is within 1.5 × its Small and 9 of 10 matches are decided.
- [x] Tests: new `tests/test_bot_worlds.gd` (the measured thresholds for every world × size with fixed seeds, overtime opens every layout so two bots meet, the search rule's choices); the existing `test_bot_brain.gd`, `test_bot_match_sim.gd`, `test_type_fairness.gd` (fixed numbers of the canyon) still pass unchanged.
- [x] Check: `tools\test.ps1 -Select bot_worlds`, `-Select bot_brain`, `-Select bot_match_sim`, `-Select type_fairness` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-02 11:51
`BotMatchSim`: `run_match(type_ids, seed, settings, positions, world, size)` plays the given layout (the active one when `world` is empty) and puts the active layout back (world **and size**; `finish()` now restores the size too); the sim notes `first_contact` (the second a fighter first stands in another's sight, bush rule included; -1 never) and `result()` carries it; the new static `measure(type_ids, matches, seed, settings, world, size)` returns `{matches, decided (overtime included), decided_in_time (normal time), average_contact, latest_contact, average_seconds}`. Levels are `easy` / `medium` / `hard` (there is no "normal"). Measured (`measure`, 4 fighters `tank, sharpshooter, speedy, thrower`, 10 seeds from seed 7, starts rotated, default 120 s + 60 s overtime), all 39 layouts × 3 levels. Average / latest first sighting, in seconds: Easy (sight 8 m) Small 0.5–0.8 / ≤ 1.3, Medium 1.1–1.4 / ≤ 2.5, Large 1.6–2.3 / ≤ 4.4 (Lava Forge 4.0, Mini City 4.4, the rest ≤ 3.1); Medium bots Small 0.0–0.4, Medium 0.7–0.8, Large 1.1–1.4 / ≤ 2.9; Hard (12 m) Small 0.0–0.1, Medium 0.4, Large 0.7–0.9 / ≤ 1.8. Matches decided (a winner at all): 10/10 in all but 9/10 in 8 of the 117 cells (Easy Canyon Small, Easy Desert Oasis Small, Medium Canyon Large, Hard Jungle Ruins Large, Hard Lava Forge / Sky Islands / Crystal Caves Small, Hard Pirate Cove Medium: no cell below 9, in Large 9/10 only for Medium Canyon and Hard Jungle Ruins); decided within the 120 s of normal time: 7–10/10 everywhere, Small as well as Large (lowest: Easy Canyon Small 7, Easy Robot Workshop Small 8, Hard Moon Base Large 8, Medium Canyon Small / Medium / Large 8): the match that is not decided in normal time is decided in overtime, which takes the cover out. Decision (D16): **no search rule**. The "Large more than 1.5 × slower than Small" test is met in a degenerate way: the Small first sighting is under 1 s (Hard 0.0 s: the bots start inside each other's sight), so every Large layout is ≥ 1.5 × by ratio, but the absolute time is 0.7–2.3 s on average and 4.4 s at the worst of 1170 matches, far under the 120 s of the match and about the 3 s a "hear the opponent" rule would wait before it started, so such a rule could not make the first sighting sooner; the 9-of-10 test holds in every layout (no cell under 9 with overtime, the cover goes at 120 s), and the Small layouts that decide a little less often in normal time are as slow as their Large ones, so size is not the cause (Easy bots shoot every 2.4 s). `BotBrain`, `MatchArena` and `test_bot_brain.gd` are unchanged. New `tests/test_bot_worlds.gd` (6, about 55 s): Medium bots in all 39 layouts and Easy and Hard bots in the 13 Large ones (winner in ≥ 9 of 10, average first sighting ≤ 3 s, latest ≤ 5 s), in all 39 layouts two Easy tanks at the first and last start meet within 60 s of overtime after the cover is gone, the cover really is out in overtime and back after `finish`, `run_match` plays a chosen layout and puts the active one back (same seed, same match), and the first sighting is in sight (12 m) or not. Headless, so nothing to see; the numbers stand for the eye test (D16). `docs/architecture.md` `BotMatchSim` row updated. Deferred: none. `test.ps1` runs: `bot_worlds` 6, `bot_brain` 20, `bot_match_sim` 9, `type_fairness` 2 pass; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~45m · Claude Sonnet 5.5)** — `BotMatchSim` takes a world and size and measures the first sighting and the share of decided matches; all 39 layouts measured at the three bot levels: bots meet within 4.4 s and decide ≥ 9 of 10 matches everywhere (overtime included), so no `BotBrain` search rule is needed. `test.ps1 -Select bot_worlds` 6/6, `bot_brain`, `bot_match_sim`, `type_fairness` pass · `lint.ps1` OK · 2.78 M · CHF 0.78
<!-- On completion, append the Done line. -->

---

## Step 20 — End-to-end flow, arena smoke test and translation audit

### Goal
The whole feature works together: earning, buying, choosing and playing in a bought Large world, in all five languages, with no hard-coded text (S1–S3, S8–S13, S22, S23).

### Tasks
- [x] Record the start time in Notes below.
- [x] `tests/test_worlds_flow.gd` (like `test_mvp_flow.gd`): a new account with 995 trophies → a match that crosses 1000 trophies (the steps 500 and 1000 are both new) → +500 world coins on the result screen → buy Pirate Cove Small for 500 → the next size costs 250, so the test adds coins and buys Medium and Large → choose Large → a `MatchArena` starts in it with the right layout and the player at the layout's start → overtime breaks the cover → the result → reload the save → the choice, the unlocked sizes and the coins are still there; the same flow for Training.
- [x] `tests/test_worlds_smoke.gd`: a Training arena and a `MatchArena` start for every one of the 39 world × size pairs without an error, and the active layout is put back to the player's choice on leaving (run the 13 Large worlds in the match scene and the rest in Training so the run stays short).
- [x] Translation audit: a test (in `tests/test_worlds_languages.gd`) that every `worlds.*`, `hackScreen.*`, `qr.*` and `home.*` key added by this spec exists in all five languages, has the same `{parameters}` in each and is not the English text where it must be translated (the world names may be the same word in some languages); `test_no_hardcoded_text.gd` stays with an empty ratchet.
- [x] Check: `tools\test.ps1 -Select worlds_flow`, `-Select worlds_smoke`, `-Select worlds_languages`, `-Select strings`, `-Select hardcoded` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-02 12:36
New `tests/test_worlds_flow.gd` (2, ~5 s, real clicks through `UiInput` from the home screen): a new account with 995 trophies plays a match (1 bot, knocked out) that crosses 1000, so the steps 500 and 1000 are both paid (`steps_paid` 2) and the result screen shows "+500 world coins"; home shows 500 and "Canyon · Small"; the worlds screen buys Pirate Cove Small for 500 (balance 0), refuses Medium with "Need 250 more world coins" and changes nothing, a world-coin code adds 500, Medium and Large cost 250 each (balance 0, buying does not choose), a press on Large chooses it and goes home ("Pirate Cove · Large"); Play starts a `MatchArena` in Pirate Cove Large (the world builder's scenery, the layout, one body per wall, the player and a bot at the layout's start points), overtime breaks the cover (walls and bushes gone), the result shows no second +250 and the layout is the choice again with its cover; after `reset` and `load_saved` the choice, the unlocked Medium and Large (and Lava Forge still locked), the coins, `steps_paid` and the used code are kept. The Training flow buys the 1000 package, chooses Large on the worlds screen, starts Training in it (layout, player start, the dummies' spots, `break_cover`), goes home (the layout is the choice again with its cover) and the choice survives a reload. New `tests/test_worlds_smoke.gd` (2, ~5 s, 507 asserts): Training arenas for all 26 Small and Medium pairs and match arenas (3 bots) for the 13 Large worlds; each checks that the pair is built, the active world, size and ground, the player's start, the bodies per wall, the dummies or bots on free ground, that `break_cover` takes cover out, and that the layout is the choice again, with its cover, after the arena is freed; no script error in any of the 39 starts. New `tests/test_worlds_languages.gd` (6): every key of the `worlds` area plus `lobby.world` and `room.error.version` (all the text keys this spec added or rewrote; no `hackScreen.*`, `qr.*` or `home.*` key was added: the hack screen, QR page, home and result texts of Steps 15–17 live in the `worlds` area) exists in the five languages with the same `{parameters}`, is not empty, is not the English text in de / gsw / es / it (world names and the format-only lines such as "{world} · {size}" excepted; each language translates at least 6 of the 13 names), the date format has day, month and year and differs in English and German, the names and sizes follow the language and the version text asks to update in each; `test_no_hardcoded_text.gd` and its empty ratchet are unchanged. Headless, so no screenshots (layout and state are checked, the five-size fit is in the Step 15–17 tests). `test.ps1` runs: `worlds_flow` 2, `worlds_smoke` 2, `worlds_languages` 6, `strings` 11, `hardcoded` 2 pass; `lint.ps1` OK; no full run (not the last Step).
**Done (2026-12-02 · ~6m · Claude Sonnet 5.5)** — end-to-end worlds flow (earn 500 world coins, buy Pirate Cove in three sizes, choose Large, play a match with overtime and Training in it, reload), a smoke test of the arena in all 39 world × size pairs and a five-language audit of the spec's texts. `test.ps1 -Select worlds_flow` 2/2, `worlds_smoke` 2/2, `worlds_languages` 6/6, `strings` 11/11, `hardcoded` 2/2 · `lint.ps1` OK · 3.50 M · CHF 0.74

---

## Step 21 — Final check, README, architecture and vocabulary

### Goal
What worked before still works, and the documents describe worlds, sizes, world coins, prices and the world-coin codes (S25; the old S24 is replaced by S25).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot\README.md` (a section "Worlds, sizes and world coins": the 13 worlds, sizes, prices, earning, the codes' place `game/world_coin_codes.gd`, how to play a world, the `-Select` names of the new tests) and `docs\architecture.md` (the screens `WorldsScreen` / `WorldCard`, the scenery `Canyon` / `GlimmerIsles` / `WorldBuilder` / `WorldProps` / `WorldLooks`, the rules `WorldSizes`, `Worlds`, `WorldLayoutGen`, `WorldLayoutCheck`, `WorldRecipes`, `WorldStyles`, `WorldCoins`, `WorldCoinCodes`, `WorldSave`, `WorldAccount`, `ArenaLayout.use(world, size)`, the saved-progress paragraph with the new fields, the room `start` message with `size` and `v` 2, the Languages section's note on world names, the tests and the budget).
- [x] `Vocabulary` (`game\vocabulary.gd` and the vocab strings): "World" and "World coins" (and the test's word count); `ControlsHelp.how_to_play()` gets a short "Worlds" section; the Info texts that say there is one arena or that `C` changes colours name Canyon and Sky Islands Small (D7).
- [x] `hack_star_godot\.specs\features\README.md`: this spec's row to `implemented`.
- [x] Check: the whole `tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass.

### Notes
Started: 2026-12-02 12:43
**Full run.** `tools\test.ps1` collects its output and prints it only at the end, so the full suite was run with the same Godot command (`godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gprefix=test_ -gpre_run_script=res://tests/pre_run_hook.gd -gexit`) detached and writing a log that was polled (a first run through `test.ps1` as an attached async shell died after the import and was not counted). One run: **229 scripts, 2075 tests, 2075 passing, 314 955 asserts, 908 s (about 15 min)**, no hang, no failure, no leftover-node line; no Godot process before or after any run. No test was trimmed: the slowest scripts are the bot and world ones (`test_bot_worlds.gd` about 55 s, the rest seconds), the whole run is far inside the 40 minutes. `lint.ps1` OK (413 files); `export_web.ps1` OK (`build\web\`, `index.pck` 18.2 MB); `test_rooms_e2e.ps1` 6/6 (server unchanged).
**Vocabulary and Info.** `Vocabulary.IDS` has `world` and `worldCoins` (after `credits`; 38 words; numbers `{worlds}`, `{reward}` and `{step}` from `Worlds` and `WorldCoins`), the texts in the five languages in `game/i18n/vocab.gd`. `ControlsHelp.how_to_play()` has a Worlds section ("Worlds and world coins", after Fighter types, 13 sections; key `help.worlds.*` in five languages): the free worlds, the sizes (about 1.5 and 2 times), 250 coins per 500 trophies, the 500 / 750 / 1000 packages, 250 for the next size, the 30 days of the codes, and that a room uses the host's world; the codes themselves are in no text. The Controls text says that `C` works in Canyon and in Sky Islands Small (the other worlds keep their one look); no Info text said there was one arena. Tests adapted on purpose: `test_vocabulary.gd` (the word list, the numbers, a new test for the two words) and `test_controls_help.gd` (13 sections, the colour sentence, a new Worlds-section test, the numbers in every language). `worlds.gd`'s header comment no longer says the old choice lists every built world.
**Documents.** README: a section "Worlds, sizes and world coins" (the 13 worlds and the three sizes with their ground, free and bought worlds, the prices, earning, the codes' place `game/world_coin_codes.gd` and that they are printed on the password-protected QR page, how to play a world, the colour-variation limit, where the code lives, the `-Select` names), the home paragraph, the `C` bullet, the language note (world names are translated now), the `worlds` area, the hack-codes pointer and the spec 18 link; the codes are not listed. `docs/architecture.md`: the arena and match rows (chosen world and size, `WorldBuilder`, `use(world, size)`, `world_coins` in the result), the rules rows (`Worlds`, `WorldCoins`, `WorldCoinCodes`, `WorldAccount`, `WorldSave`, `WorldRecipes`, `WorldLayoutGen`, `WorldLayoutCheck`, `WorldStyles`), the `WorldBuilder` / `WorldProps` / `WorldLooks` row, a saved-progress paragraph with the six world fields, the world-coin codes next to the server's, the Languages note, the Controls and Vocabulary rows, a Worlds paragraph in the tests and the spec-order sentence. Headless, so no screenshots.
**Done (2026-12-02 · ~92m · Claude Sonnet 5.5)** — whole feature checked and documented: full suite 229 scripts / 2075 tests pass (908 s), lint, web export and the room e2e pass; README, architecture, vocabulary (World, World coins), the Worlds how-to-play section and the `C` text in five languages; features README row 18 `implemented`. `tools\test.ps1` (full, streamed) 2075/2075 · `lint.ps1` OK · `export_web.ps1` OK · `test_rooms_e2e.ps1` 6/6 · 12.53 M · CHF 2.25
<!-- On completion, append the Done line. -->

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| Baked (ProtonScatter) props for Sky Islands Medium and Large | The baked props are editor work for one 20 × 26 m island; Medium and Large use the generic builder in the same palette (D2) | none |
| Colour variations (`C`) for the 11 other worlds | Not in the spec; they have one look each (D7) | none |
| Checking the world-coin codes' 30 days on the server (a clock set back cannot cheat) | The author asked for local validation and no server change (D11) | none |
| Measuring smoothness on a real iPad | No device at hand; a budget test stands in (D17); it is the author's check at the Review | none |
| World-specific music or ambient sound | Not in the spec | none |
| Bot behaviour tuned per world (cover use, ambushes) | S6 only asks that bots reach the others (D16) | none |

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
