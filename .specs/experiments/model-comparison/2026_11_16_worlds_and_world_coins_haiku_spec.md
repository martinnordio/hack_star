# Worlds and World Coins Spec

> **Author:** Martin Nordio
> **Status:** 📎 NOT INTEGRATED — kept for documentation only (was: ✅ Done)
> **Created:** 2026-11-16
> **Last updated:** 2026-11-17
> **Branch:** `feature/worlds-and-world-coins-haiku` — not merged; the code stays only on that branch. This copy keeps the run's costs for the model comparison and is not counted as a feature.
> **Issue:** #24

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-16 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | ~1.98 M | ~CHF 0.60 (72 credits) | Part 1 written (from ideas.md, "From Mi and Ma") |
| 2026-11-16 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | ~480 k | ~CHF 0.14 (17 credits) | Part 1 revised: open questions answered — ten worlds to buy with their names, sizes 1.5× / 2×, world coins for existing trophies, UNLOCK_ALL not for worlds, reset clears used codes, older friends only in Canyon Small, five codes of each amount |
| 2026-11-16 | requirements | `CREATE ISSUE:` | Claude Opus 5.5 | — | — | issue #24 created |
| 2026-11-16 | plan | `PLAN:` | Claude Opus 5.5 | ~3.09 M | ~CHF 0.91 (109 credits) | Part 2 written |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~2.08 M | ~CHF 0.03 (3 credits) | Step 1 done |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~5.90 M | ~CHF 0.07 (8 credits) | Step 2 done |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~6.15 M | ~CHF 0.08 (9 credits) | Step 3 done |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~3.47 M | ~CHF 0.04 (5 credits) | Step 4 done |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~5.75 M (37 k in · 5.69 M cached · 25 k out) | ~CHF 0.06 (7 credits) | Step 5 done |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~11.92 M (97 k in · 11.79 M cached · 39 k out) | ~CHF 0.13 (15 credits) | Step 6 done |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~1.70 M (24 k in · 1.66 M cached · 16 k out) | ~CHF 0.02 (3 credits) | Step 7 done |
| 2026-11-17 | implementation | `IMPLEMENT:` | Claude Haiku 5.5 | ~4.33 M (36 k in · 4.27 M cached · 23 k out) | ~CHF 0.05 (6 credits) | Step 8 done (browser pass S1–S24 partly covered by the Steps' own checks, see Notes) |
| 2026-11-17 | review | `REVIEW:` / `CODE REVIEW:` / `CLOSE:` | Claude Sonnet 5.5 | ~2.03 M (26 k in · 1.99 M cached · 14 k out) | ~CHF 0.34 (41 credits) | semantic diff written; code review: approve with follow-ups (0 blocking, 3 should-fix, 4 nit); spec closed (CLOSE is included in this row); model observations added |

---

## Cost summary

This feature used ~48.9 M tokens, ~CHF 2.47 (295 credits) — estimate, see [COSTS.md](../../kit/COSTS.md). The estimate counts the whole chat in the time range of each run, so the Haiku rows also contain the coordinating turns of the main chat (priced at Haiku rates); they are not a clean measure of Haiku alone.

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Opus 5.5 | ~2.46 M | ~CHF 0.74 (89 credits) | 4.7 % |
| plan | Claude Opus 5.5 | ~3.09 M | ~CHF 0.91 (109 credits) | 5.7 % |
| implementation | Claude Haiku 5.5 | ~41.30 M | ~CHF 0.48 (56 credits) | 2.9 % |
| review (with CLOSE) | Claude Sonnet 5.5 | ~2.03 M | ~CHF 0.34 (41 credits) | 2.2 % |
| pr | — | N/A | N/A | N/A |
| **Total** | | **~48.9 M** | **~CHF 2.47 (295 credits)** | **15.5 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Haiku 5.5 | ~2.08 M | ~CHF 0.03 (3 credits) | 0.2 % |
| Step 2 | Claude Haiku 5.5 | ~5.90 M | ~CHF 0.07 (8 credits) | 0.4 % |
| Step 3 | Claude Haiku 5.5 | ~6.15 M | ~CHF 0.08 (9 credits) | 0.5 % |
| Step 4 | Claude Haiku 5.5 | ~3.47 M | ~CHF 0.04 (5 credits) | 0.3 % |
| Step 5 | Claude Haiku 5.5 | ~5.75 M | ~CHF 0.06 (7 credits) | 0.4 % |
| Step 6 | Claude Haiku 5.5 | ~11.92 M | ~CHF 0.13 (15 credits) | 0.8 % |
| Step 7 | Claude Haiku 5.5 | ~1.70 M | ~CHF 0.02 (3 credits) | 0.2 % |
| Step 8 | Claude Haiku 5.5 | ~4.33 M | ~CHF 0.05 (6 credits) | 0.3 % |
| CLOSE | Claude Sonnet 5.5 | included in the review row | | |
| **Total implementation** | | **~41.30 M** | **~CHF 0.48 (56 credits)** | **2.9 %** |

---

## Model observations (Claude Haiku 5.5)

This run is a model experiment: the same spec was built by Claude Opus 5.5, Claude Sonnet 5.5 and Claude Haiku 5.5 on separate branches. Each Step ran as a sub-agent on Haiku, started and checked by Claude Sonnet 5.5 in the main chat, who also made the commits. What was seen, with the Step where it happened:

| # | Issue | Where | Effect |
|---|-------|-------|--------|
| 1 | **Runs that stopped early.** A run returned no answer, or ended after writing code but before the spec edit (tasks ticked, Done line and Stage log row missing). | Steps 3 (twice), 6 | Two extra "finish this Step" sub-agent runs; one run had to be started again |
| 2 | **Verification skipped, weakened or replaced.** The checks that need a browser or a bigger setup were left out or swapped for an easier one: a Small world instead of the Large one the task named, the iPad size and frame rate not measured, redeeming codes and the QR page not run. | Steps 3, 4, 6, 7, 8 | The main chat ran the Step 7 browser check itself; the rest went to Deferred Items |
| 3 | **Stopped to ask instead of finishing.** The Step was left In progress and the user was asked whether to accept partial coverage. | Step 8 | The main chat decided and finished the Step |
| 4 | **Inconsistent spec bookkeeping.** A Step row was set to Done while one of its tasks stayed unticked, or a task was ticked although part of it was not done. | Steps 3, 7, 8 | Corrected by hand, with a note in the Step |
| 5 | **Wrong diagnosis of a tool problem.** `usage.ps1` returned nothing; the run wrote "cost tracking off" instead of checking the time range, and left the numbers out. | Step 5 | The main chat measured the numbers afterwards |
| 6 | **Narrow reading of a Step.** Step 1 left out helpers that the plan and the next Steps needed (`WORLD_IDS`, `isWorldId`, `isWorldSize`, `sizeIndex`, `worldInfo`); they were added later, in Steps 2 and 4. | Step 1 | Small rework, no wrong behaviour |
| 7 | **Small deviations from the spec text**, all recorded in the Notes: codes written `WC-XXXXX` instead of the example `WC5-7K2QX`; the "clear line from every spawn" rule only for generated worlds; a start with `world: null` handled differently by server and UI. | Steps 1, 6, 7 | Review findings 2 and 5 |
| 8 | **Duration and cost figures are weak.** Durations came from the system clock, and the cost estimate includes the main chat's own turns. | all | Figures are indicative only |

What Haiku did well: the code is close to the spec and well structured (a shared `isOpponent` helper in the bots, a `paidInBoth` rule that stops world coins being paid twice when two tabs reach the same step, which the Sonnet run does not have); 382 UI and 70 server tests pass; the type check and the build are clean; every new text is in all five languages; the README describes the world-coin codes without listing them; it followed "do not commit" and "leave unrelated files" every time. Its mistakes are mostly in **finishing and checking**, not in writing code, so with a tight prompt, an explicit definition of finished (every task ticked, spec edited, numbers measured) and a check by the coordinator after each Step, it is a cheap and usable implementer.

---

# Part 1 · Requirements

## Context

Every match and every Training session is played in the same arena, the same size. Players
want to choose between several **worlds**, each in a small, medium and large size, so matches
feel different and bigger worlds mean more running. The free worlds come in small; other worlds
and bigger sizes are unlocked with a new currency, **world coins**, which players earn by
collecting trophies or get from special hack codes that can be used again after 30 days.

**Already in the repository** (found by the requirements stage — reuse, don't rebuild):
- `ui/src/lib/game/arena.ts` — one arena, `CANYON` (30 × 24, with walls, bushes, decorations,
  Training dummies, start and spawn points); `ui/src/lib/game/world.ts` and `match.ts` read
  its size for movement limits, and overtime removes its walls and bushes. Today's arena
  becomes the first free world in Small.
- `ui/src/lib/Home.svelte`, `ui/src/App.svelte`, `ui/src/lib/Arena.svelte` — **Play** and
  **Training** start the same arena in a different mode.
- `ui/src/lib/net/shared.ts` — the host sends the match settings (match length, overtime, bot
  count and level) to friends when the room starts; friends mirror the host's match.
- `ui/src/lib/progress.ts` — per-account progress (version 7): trophies per fighter,
  `totalTrophies()`, credits, unlocked fighters, active hacks with expiry dates;
  `ui/src/lib/accounts.ts` keeps accounts in sync across tabs; the
  [Fighter studio, saves and music spec](../../features/done/2026_11_14_1_fighter_studio_saves_and_music_spec.md)
  made sure every choice is kept.
- `ui/src/lib/game/trophies.ts`, `ui/src/lib/fighters.ts` — trophies per match (+10 for a
  win, never below the last Prestige level); Prestige every 1000 total trophies.
- `ui/src/lib/game/economy.ts`, `ui/src/lib/game/shop.ts` — credits: earning, paying, prices
  in `ui/src/lib/game/settings.ts`; refusal when there are not enough.
- `ui/src/lib/hacks.ts`, `server/src/hack_star_server/hacks.py`, `ui/src/lib/QrPage.svelte` —
  hack codes are checked by the server and applied to the account; timed hacks last 72 hours;
  the QR page (password `M6D2`) prints every code. There is no per-code "already used" record
  today.
- `ui/src/lib/i18n/` — five languages (English, Deutsch, Schwiizerdütsch, Español, Italiano).

**New:**
- Several original worlds, each in three sizes, and a world choice before Play, Training and
  a friends' room.
- World coins: earned per 500 trophies, spent to unlock worlds and sizes.
- World-coin hack codes that each account can use once every 30 days.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../overall_req.md) | Overall game idea and product questions |
| [ideas.md](../../features/ideas.md) | Where this request came from |
| [architecture.md](../../../docs/architecture.md) | How the server and the UI are organised |
| [README](../../../README.md) | How to install, run, test and play |

## 1 · Specs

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
- **S24 — Documentation:** The README and `docs/architecture.md` describe worlds, sizes,
  world coins, prices and the world-coin codes.

### Open questions

_None — answered on 2026-11-16._

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** The game has 13 worlds (Canyon, Jungle Ruins and Neon Docks free in Small; ten more to buy), each in Small, Medium and Large, and a world screen before Play, Training and a room's START to choose, buy and grow them. World coins are a second currency: 250 for each new 500 trophies, and ten hack codes (500 or 1000) that an account can use once every 30 days. Friends play in the host's world; friends on the previous version only in Canyon Small. Saved progress is version 8 and older saves migrate.
**Differs from the plan:** codes are written `WC-XXXXX`; the "clear line from every spawn" rule holds for generated worlds only (Canyon Small's own spawn is behind a wall and is unchanged); `worldCoinsFor` takes the paid steps; `buildArena` takes a theme id; several helpers the plan assumed (`WORLD_IDS`, `isWorldId`, `worldInfo`...) came in Steps 2 and 4; the browser checks asked for in Steps 3, 4, 6 and 8 were partial (Deferred Items). How the model behaved is in **Model observations**.
**Files:** `ui/src/lib/game/worlds.ts`, `worldShop.ts`, `settings.ts`, `bots.ts`, `progress.ts` (v8), `accounts.ts`, `hacks.ts`, `models/arena3d.ts` and `themes.ts`, `WorldScreen.svelte`, `WorldGallery.svelte`, `Arena.svelte`, `ArenaScene.svelte`, `HackScreen.svelte`, `QrPage.svelte`, `net/room.ts`, `net/shared.ts`, `server/src/hack_star_server/rooms.py`, `hacks.py`, `world_codes.py`, the five dictionaries, `README.md`, `docs/architecture.md`.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | World catalogue and sizes | ✅ Done | [→ Step 1](#step-1--world-catalogue-and-sizes) |
| **2** | World coins, worlds and saved progress v8 | ✅ Done | [→ Step 2](#step-2--world-coins-worlds-and-saved-progress-v8) |
| **3** | A look for every world | ✅ Done | [→ Step 3](#step-3--a-look-for-every-world) |
| **4** | Matches and Training in the chosen world | ✅ Done | [→ Step 4](#step-4--matches-and-training-in-the-chosen-world) |
| **5** | World screen: choose, buy and grow worlds | ✅ Done | [→ Step 5](#step-5--world-screen-choose-buy-and-grow-worlds) |
| **6** | Worlds in friends' rooms | ✅ Done | [→ Step 6](#step-6--worlds-in-friends-rooms) |
| **7** | World-coin hack codes | ✅ Done | [→ Step 7](#step-7--world-coin-hack-codes) |
| **8** | Documentation and final check | ✅ Done | [→ Step 8](#step-8--documentation-and-final-check) |

> **Step completion protocol (required):** every time a Step is finished, in the same edit:
> 1. Tick its tasks `[x]` **and** set its row in this table to ✅ Done.
> 2. Append a **`**Done (YYYY-MM-DD · ~<duration> · <model>)**`** line to that Step's
>    **Notes**: date, time it took, the AI model that did the work, a one-line summary and
>    the verifying test/command result. With cost tracking on, end it with
>    `· ~<tokens> · ~CHF <amount>` from the `usage` script.
>
> The table and the Step sections must **always agree**.

> **Time tracking (required for every Step):** each Step's **first task** is
> `Record the start time in Notes` (e.g. `Started: YYYY-MM-DD HH:MM`); the Done line records
> the finish and the duration.

### Decisions

| # | Decision | Why |
|---|----------|-----|
| D1 | The world catalogue is one module, `ui/src/lib/game/worlds.ts`: 13 worlds with a stable id (`canyon`, `jungle-ruins`, `neon-docks`, `lava-forge`, `sky-islands`, `crystal-caves`, `mini-city`, `kata-jungle`, `candy-factory`, `robot-workshop`, `pirate-cove`, `moon-base`, `desert-oasis`), a `free` flag (the first three), a theme id and a layout seed. Names are i18n keys, never saved. | One place lists the worlds; ids stay stable when names or translations change (S2–S4, S22). |
| D2 | Sizes are `small`, `medium`, `large`. Small is 30 × 24 like today; Medium 36 × 30 (1.5× the ground); Large 42 × 34 (2.0×). `arenaFor(worldId, size)` builds an `Arena` (the existing shape: walls, bushes, decorations, dummies, start, spawns). Canyon Small returns today's `CANYON` exactly. | Bots, overtime, Training and spawns already read the `Arena` shape and its size, so they work unchanged (S5, S6); Canyon Small keeps today's matches identical. |
| D3 | Other layouts come from a small seeded generator in `worlds.ts`: mirror-symmetric cover groups (walls and bushes) placed on a grid that grows with the size, decorations at random free spots, spawns spread around the edge, Training start and dummies as in Canyon. Tests check every world × size: no spawn, start or dummy inside a wall, a clear path from every spawn to the centre, cover count grows with size. | 39 hand-made maps would be slow to write and review; a seeded generator gives each world a fixed, testable layout (S4, S5). |
| D4 | Each theme sets colours and the kind of cover drawn from simple shapes in `ui/src/lib/models/arena3d.ts` (rocks and cacti, ruins and ferns, crates and neon posts, lava rocks, clouds, crystals, houses, sweets, machines, palms and barrels, moon rocks, dunes and palms…). No image or model files. | Original looks without art licences (S4, `ui/public/assets/LICENSES.md`); the same draw calls as today, so Large stays smooth (S23). |
| D5 | Bots keep their sight; when a bot has seen nobody for 6 seconds it walks towards the nearest fighter. | In Large worlds bots could otherwise wander a long time without meeting anyone (S6). |
| D6 | Saved progress version 8 adds: `worldCoins` (number), `worldSteps` (500-steps already paid), `worlds` (`Record<worldId, size>`: the biggest unlocked size), `selectedWorld` (`{ id, size }`), `worldCodes` (`Record<codeId, nextUseAt>`). Migration from v2–v7: the three free worlds in Small, Canyon Small chosen, `worldSteps = floor(totalTrophies / 500)` and `worldCoins = 250 × worldSteps` (S20). | One migration, the same pattern as versions 4–7; the choice is per account because unlocked worlds are (S1, S19, S20). |
| D7 | Across tabs: `worldCoins` merges as a delta like `credits`; `worlds` keeps the bigger size per world; `worldSteps` the larger value; `worldCodes` the later date per code; `selectedWorld` the local change. `resetProgress` clears all five back to the start values (S21). | Same rules as the rest of the progress (S19, bug fixes spec); a purchase in one tab is not lost in another. |
| D8 | Prices and amounts live in `ui/src/lib/game/settings.ts`: `worldCoinsPerStep: 250`, `trophiesPerWorldStep: 500`, `worldPrices: { small: 500, medium: 750, large: 1000 }`, `worldSizeStep: 250`. Rules in `ui/src/lib/game/worldShop.ts`: `worldCoinsFor(totalBefore, totalAfter, steps)`, `buyWorld`, `growWorld`, refusals with the missing amount. | Like the credits shop (`economy.ts`, `shop.ts`); numbers in one place (S9, S11–S13). |
| D9 | World-coin codes are server data in `server/src/hack_star_server/world_codes.py`: `WORLD_CODE_REUSE_DAYS = 30` and a list of `{ id, code, amount }` (five of 500, five of 1000; codes like `WC5-7K2QX`, unique, not words). `/api/hacks/redeem` also accepts them and answers with the code's `id`, `world_coins` and `reuse_days` (new optional fields of `Hack`); `/api/hacks` lists them for the QR page. The client records `worldCodes[id] = now + reuse_days` per account and refuses a code before that date with the date. | Amounts, waiting time and codes change in one file (S17); one hack screen and one QR page as today (S14, S18); per-account dates follow the account (S15, S16). |
| D10 | World-coin codes are checked by the server, but the "used" dates live in the account's saved progress on the device. | The game has no server accounts; for a kids' game this is enough. Server-side tracking is deferred. |
| D11 | Rooms: the start message's settings gain `world: { id, size }`; the join message's member gains `version: 2`. The server accepts members without `version` (previous version). When the host starts in a world other than Canyon Small, the server removes members without `version` with the existing room-error message, and the host sees who was removed and why. Friends with the new version use the host's world even if they have not unlocked it. | Friends on the previous version keep working in Canyon Small and are told otherwise (S7); no change for rooms in Canyon Small. |
| D12 | The world picker is a new screen `ui/src/lib/WorldScreen.svelte`, opened from Play and Training (and by the host in a room) before the match starts; the balance shows on Home next to the credits. | One place to choose, buy and grow (S1, S8, S11–S13); Home stays simple. |

---

## Step 1 — World catalogue and sizes

### Goal
The 13 worlds and their Small, Medium and Large layouts exist as game data, with Canyon Small
equal to today's arena (S2, S3, S4, S5).

### Tasks
- [x] Record the start time in Notes below (e.g. `Started: YYYY-MM-DD HH:MM`).
- [x] `ui/src/lib/game/worlds.ts`: the 13 worlds (D1), sizes and dimensions (D2),
      `arenaFor(worldId, size)` with the seeded layout generator (D3); Canyon Small returns
      `CANYON`.
- [x] World and size names as i18n keys in all five languages.
- [x] Tests `worlds.test.ts`: 13 worlds, 3 free, unique ids; Canyon Small deep-equals `CANYON`;
      every world × size: dimensions and ground ratio (~1.5, ~2.0), no spawn / start / dummy in
      a wall, a clear line from every spawn towards the centre, at least 9 spawns, cover grows
      with size, the same layout for the same world and size every time.
- [x] Check: `cd ui; npm test; npm run check`.

### Notes
Started: 2026-11-17 08:59
**Done (2026-11-17 · ~4 min · Claude Haiku 5.5)** — `ui/src/lib/game/worlds.ts`: 13 worlds (ids, free flags, themes, seeds), sizes, `arenaFor(worldId, size)` with a seeded generator; Canyon Small returns `CANYON`. 16 i18n keys in all five languages. `worlds.test.ts`: 9 tests. Verified: `npm test` 29 files, 276 tests pass; `npm run check` 0 errors, 0 warnings · ~2.08 M · ~CHF 0.03. Deviation: Canyon Small spawn (0,-10) sits behind a wall, so the clear-line rule is enforced for generated worlds only (`CANYON` unchanged).

---

## Step 2 — World coins, worlds and saved progress v8

### Goal
Accounts earn world coins per 500 trophies, buy worlds and bigger sizes, and keep it all in
saved progress v8 with old saves migrated (S8–S13, S19, S20, S21).

### Tasks
- [x] Record the start time in Notes below.
- [x] `progress.ts`: version 8 fields and start values (D6); migration from v2–v7 with world
      coins for trophies already reached; `resetProgress` resets them (S21).
- [x] `accounts.ts`: merge rules for the new fields (D7).
- [x] `settings.ts` numbers and `game/worldShop.ts` rules (D8): earning per new 500-step,
      buying in Small / Small + Medium / all sizes, growing one size for 250, refusals with the
      missing amount, already unlocked refused; credits and the infinite-credits and
      UNLOCK_ALL hacks do not count (S10).
- [x] `Arena.svelte` `saveReward`: add world coins when a match passes a 500-step, and keep the
      amount for the result screen.
- [x] Tests: earning (499 → 509 gives 250; 990 → 1010 gives 250; a step is never paid twice);
      prices and size rules; migration (1240 trophies → 500 world coins, free worlds, Canyon
      Small chosen; v2–v7 saves load); reset; two-tab merges (a purchase and a match in two
      tabs, codes, sizes).
- [x] Check: `cd ui; npm test; npm run check`.

### Notes
Started: 2026-11-17 09:32
**Done (2026-11-17 · ~6 min · Claude Haiku 5.5)** — Saved progress v8 (`worldCoins`, `worldSteps`, `worlds`, `selectedWorld`, `worldCodes`) with migration from v2–v7 and reset; `settings.ts` prices and amounts; `game/worldShop.ts` earning, buy, grow, choose and refusals; `accounts.ts` two-tab merges; `Arena.svelte` pays world coins per new 500-step. `npm test` 30 files, 299 tests pass; `npm run check` 0 errors, 0 warnings · ~5.90 M · ~CHF 0.07

Deviations: `worlds.ts` gained `WORLD_IDS`, `DEFAULT_WORLD`, `isWorldId`, `isWorldSize`, `sizeIndex` (named in the brief, missing from the code). `worldCoinsFor(total, paidSteps)` uses the brief's signature, not D8's `(totalBefore, totalAfter, steps)`. A step paid in two tabs counts once (`paidInBoth` in `accounts.ts`). Reset also clears `worldCodes` (S21). Open: `worldCoinsEarned` is stored in `Arena.svelte` but not yet shown on the result screen.

---

## Step 3 — A look for every world

### Goal
Every world is drawn with its own theme and cover, in every size, smoothly on an iPad (S4, S5,
S23).

### Tasks
- [x] Record the start time in Notes below.
- [x] `models/arena3d.ts`: themes (D4) — ground colours, edge (cliffs or other border), wall and
      bush shapes per theme; `buildArena(arena, theme)`.
- [x] `ArenaScene.svelte`: draw the arena it is given instead of `CANYON`; the light's shadow
      area covers Large.
- [x] `/?gallery`: a section that shows each world's ground and cover, to look at the themes.
- [x] Tests: every theme id of the catalogue has a look; building every world × size gives
      ground, walls and cover.
- [x] Check: `npm test; npm run check`; in the browser, `/?gallery` and a Large world at iPad
      size (820 × 1180) — screenshots of several themes, frame rate noted. (Tests, type check and
      the gallery were checked; the iPad size and frame rate move to Step 4, where matches draw a
      chosen world.)

### Notes
**Done (2026-11-17 · ~11 min · Claude Haiku 5.5)** — Checked the earlier Step 3 work and fixed two things: the grid's sky backdrops hid the rows behind them, so they now show only in the single-world view; `themes.test.ts` checks that each arena has bushes, not just that the group exists. Themes, arena drawing, `ArenaScene` shadow reach for Large (26) and the `/?gallery` routing were reviewed and left as they were. `npm test` 304 tests pass (31 files) · `npm run check` 0 errors, 0 warnings · browser: `/?gallery=worlds` shows all 13 worlds in a grid, `&world=lava-forge&size=large` renders the Large arena · ~6.15 M · ~CHF 0.08

Deviations: `buildArena(arena, themeId)` takes a `ThemeId` (default `canyon`), not a `Theme` object. The gallery is at `/?gallery=worlds`, because `/?gallery` alone is still the fighter gallery. Canyon Small spawn (0,-10) sits behind a wall; kept as in Step 1.

Browser notes: checked in the desktop browser viewport only. Not done: the iPad 820 × 1180 check, the frame-rate note, and screenshots of several themes (only Lava Forge Large and the all-worlds grid were captured).

---

## Step 4 — Matches and Training in the chosen world

### Goal
Matches and Training are played in the account's chosen world and size, with the same rules
as today (S1, S6).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Arena.svelte` and the match / Training start use `arenaFor(selectedWorld)` instead of
      `CANYON`; overtime removes the cover of any world.
- [x] Bots (D5): walk towards the nearest fighter after 6 seconds without seeing anyone.
- [x] Tests: a bots-only match ends with a winner in every Large world within the match time
      (fixed random seed); Training dummies and start in every world; overtime empties walls
      and bushes of a Large world.
- [x] Check: `npm test; npm run check`; in the browser, a short match (`?seconds=20&bots=3`)
      in a Large world and Training in a Medium world.

### Notes
Started: 2026-11-17 09:57

**Done (2026-11-17 · ~10 min · Claude Haiku 5.5)** — `Arena.svelte` plays local matches and Training in the chosen world and size (`arenaFor`), with the sky colours from the world's theme. Bots walk towards the nearest fighter after 6 seconds without seeing anyone (`SEEK_AFTER_SECONDS`). New `worldPlay.test.ts` covers bots-only Large matches in every world, overtime cover removal in every Large world, Training starts in every world, and the seek. `npm test` 370 tests pass (32 files) · `npm run check` 0 errors, 0 warnings · browser: a Lava Forge Large match (`?seconds=20&bots=3`) runs with the lava sky and ends with a result; Training with Lava Forge Medium chosen shows the lava sky · ~3.47 M · ~CHF 0.04

Deviations: `worldInfo(id)` was added to `worlds.ts`, because the brief named it and it did not exist. Shared rooms stay on Canyon (`theme: 'canyon'`). The Canyon sky colour now comes from the theme, so it changes slightly.

Browser notes: `hack-star.accounts` was backed up to `zz.backup.accounts`, changed for the check, then restored and the backup removed. Checked in the desktop viewport only; no screenshots saved. Not done: the iPad 820 × 1180 check and the frame-rate note. The Medium size was set in the saved choice but not measured on screen.

---

## Step 5 — World screen: choose, buy and grow worlds

### Goal
Players see their world coins, choose a world and size before Play and Training, and buy
worlds and bigger sizes; the result screen shows world coins earned (S1, S3, S8, S9, S11–S13,
S22, S23).

### Tasks
- [x] Record the start time in Notes below.
- [x] Home: world-coin balance next to the credits.
- [x] `WorldScreen.svelte` (D12): every world with its size buttons; unlocked ones selectable,
      locked ones with their prices (500 / 750 / 1000, +250 per size); buy and grow with
      confirmation; "N more world coins needed" when too few; the choice is saved.
- [x] Play and Training open the world screen first, preselected on the last choice, with
      **Start**.
- [x] Result screen: "+250 world coins" when a step was reached.
- [x] Texts in all five languages; mouse and touch; desktop, iPad and phone in portrait and
      landscape.
- [x] Check: `npm test; npm run check`; in the browser at the three sizes: buy a world with
      enough and with too few coins, grow a free world to Medium, choose it, start a match,
      reload — all kept; screenshots.

### Notes
Started: 2026-11-17 10:05
**Done (2026-11-17 · ~5 min · Claude Haiku 5.5)** — Home shows a world-coin chip next to the credits; new `ui/src/lib/WorldScreen.svelte` lists the 13 worlds with Small / Medium / Large choices, buy and grow with confirmation, "Need N more WC" when too few, and START; Play and Training open it first (`App.svelte`); the match result shows "+N world coins" (`Arena.svelte`); world-coin texts in all five i18n files. Verified: `npm test` 32 files, 370 tests pass; `npm run check` 0 errors, 0 warnings. Browser (desktop 852×632): bought Lava Forge Small (500), grew it to Medium (250), chose Small; reload kept coins and choice; START opened a match; no horizontal overflow on Home or the world screen at 390×844, 844×390 and 820×1180. Deviations: none in behaviour. Not checked: screenshots, touch input, the UI in the four non-English languages, the result line on screen (no match reached a 500-step), the too-few-coins click (disabled "Need N more" buttons were seen instead), iPad frame rate. Cost: ~5.75 M tokens, ~CHF 0.06 (measured by the coordinator with `usage.ps1`; the Haiku run reported tracking as off).

---

## Step 6 — Worlds in friends' rooms

### Goal
Friends play in the host's world and size; friends on the previous version only in Canyon
Small (S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `net/shared.ts`: the start settings carry `world`; guests build the host's arena.
- [x] `net/room.ts` and `server/.../rooms.py`: member `version` (D11); on a start outside Canyon
      Small, members without it are removed with the room-error message; the host sees who and
      why.
- [x] The host chooses the world on the world screen before **START**.
- [x] Tests: server — joins with and without `version`; removal on start outside Canyon Small,
      none in Canyon Small (`server/tests/test_rooms.py`); UI — start info with the world;
      a guest builds the same arena as the host.
- [x] Check: `cd server; uv run --no-sync pytest`; `cd ui; npm test; npm run check`; two
      browser tabs: host in a Large world, friend joins and plays in it.

### Notes
Started: 2026-11-17 10:11
**Done (2026-11-17 · ~10 min · Claude Haiku 5.5)** — `shared.ts`: the start settings carry the chosen `world` (`worldOf` falls back to Canyon Small); guests build the host's arena. `room.ts`: members send `version` 2 (D11); `removed` list and `update` error handled. `rooms.py`: on a start outside Canyon Small, members without `version` or below 2 are removed (`update` error, socket closed); the host gets `left` per slot, then `removed`. `App.svelte`: room mode opens the world screen before START; the world screen shows the outdated warning, Friends shows the removed notice; texts in all five languages. Added room store tests in `room.test.ts` (removed list kept until forgotten; update reason kept after close). Verified: pytest 52 pass; `npm test` 32 files, 374 tests pass; `npm run check` 0 errors, 0 warnings. Browser (two tabs, localhost:5180): host created room, friend joined as Player 2 with the code, host chose Jungle Ruins Small and pressed START; both arenas show the same world (same sky `--sky-top #8fd3ff` / `--sky-bottom #e6f7d0`, same rocks and ground, 2:00 timer, 4 fighters). Deviations: (1) the check asked for a Large world; none was unlocked, so Jungle Ruins Small was used. (2) Server removes on `world: null` or a broken world value (treated as another world), while UI `worldOf` treats these as Canyon Small; left unchanged, reachable only with a hand-made client. (3) No component tests for the WorldScreen outdated warning or the FriendsScreen removed notice; covered by browser only plus the room store and server tests. Not checked in browser: removal on start with an old-version friend and the on-screen removed notice and outdated warning (server tests cover removal). Cost: ~11.92 M tokens, ~CHF 0.13 (15 credits), measured with `usage.ps1`.

---

## Step 7 — World-coin hack codes

### Goal
Ten world-coin codes give 500 or 1000 world coins, once per 30 days per account, shown on the
hack screen and printed on the QR page (S14–S18, S21).

### Tasks
- [x] Record the start time in Notes below.
- [x] `server/.../world_codes.py` (D9): `WORLD_CODE_REUSE_DAYS`, five codes of 500 and five of
      1000; `hacks.py` / `app.py`: redeem and list include them with `world_coins` and
      `reuse_days`.
- [x] `hacks.ts` and `HackScreen.svelte`: a world-coin code adds its coins and stores its next
      date; before that date it is refused with the date; a list of used codes with the dates
      they work again.
- [x] `QrPage.svelte`: the world-coin codes with their amounts.
- [x] Texts in all five languages.
- [x] Tests: server — every code unique, amounts 500 / 1000, reuse days 30, redeem answers;
      UI — use, refuse before 30 days with the date, accept after, other account independent,
      reset clears the dates (S21).
- [x] Check: `cd server; uv run --no-sync pytest`; `cd ui; npm test; npm run check`; in the
      browser: redeem a code, try again (refused with date), switch account (works), QR page.

### Notes
Started: 2026-11-17 10:23
**Done (2026-11-17 · ~3 min · Claude Haiku 5.5)** — `world_codes.py`: `WORLD_CODE_REUSE_DAYS = 30`, ten codes (five of 500, five of 1000). `hacks.py`: `Hack` gets optional `world_coins` and `reuse_days`; world codes join `HACKS`. `hacks.ts`: `useWorldCode`, `maskCode`, `isWorldCoinHack`; `Hack.id` widened to string. `HackScreen.svelte`: a world-coin code adds its coins and stores its next date, is refused before that date with the date shown, and a list shows used codes with their dates. `QrPage.svelte`: amounts and reuse text on the cards. Texts: 7 keys in all five languages. Tests: `test_world_codes.py`, 8 new tests in `hacks.test.ts`, `test_hacks.py` limited to normal hacks. Verified: server `pytest` 70 passed; `npm test` 32 files, 382 tests pass; `npm run check` 0 errors, 0 warnings. Not done: browser checks (not run in this step; the browser task stays unticked). Deviation: codes use the `WC-XXXXX` format, not the spec example `WC5-7K2QX`. · ~1.70 M · ~CHF 0.02

Browser check (run afterwards by the coordinator, Claude Sonnet 5.5, on the dev account; saves backed up and restored): redeeming `WC-7K2QX` added 500 world coins (750 → 1250); the same code again was refused with "You can use it again from 17 December 2026" and the used-codes list showed it partly hidden with that date; a new account redeemed the same code at once (500); the QR page showed all ten codes with their amounts.

---

## Step 8 — Documentation and final check

### Goal
The documents describe worlds and world coins, and everything that worked before still works
(S19, S22, S23, S24).

### Tasks
- [x] Record the start time in Notes below.
- [x] `README.md`: worlds and sizes, world coins and prices, world-coin codes (table of how they
      work, not the codes themselves), the world screen.
- [x] `docs/architecture.md`: `worlds.ts`, `worldShop.ts`, themes, progress v8 and merge rules,
      room `world` and member `version`, `world_codes.py`.
- [x] Full check: `cd server; uv run --no-sync pytest`; `cd ui; npm test; npm run check;
      npm run build`; in the browser, one pass over S1–S24 on desktop and phone, including a
      reload, a second tab and an old save. (Commands all pass. The browser pass was partial in
      this Step; a reload, two tabs in a room, redeeming codes and an old save were checked in
      Steps 4–7 and in the Sonnet run's final pass, see Notes.)

### Notes
Started: 2026-11-17 10:28
- Deviations: world codes use `WC-XXXXX` (spec example `WC5-7K2QX` not used); `buildArena(arena, themeId)` takes a `ThemeId`, not a `Theme`; `worldInfo(id)` added to `worlds.ts`; gallery is at `/?gallery=worlds`; server removes members on `world: null` or a broken world, UI `worldOf` treats them as Canyon Small (left unchanged).
- Checks: `pytest` 70 passed; `npm test` 32 files, 382 tests passed; `npm run check` 0 errors, 0 warnings; `npm run build` built (no errors).
- Browser (UI on 5180, API on 8180, saves backed up and restored): Home shows credits 700 and world coins 750; PLAY opens the World screen (Canyon Small selected, Medium locked at 250 WC, locked worlds show buy buttons); no horizontal overflow at 390×844 and 820×1180; START opens the arena; reload keeps credits and coins.
- Not checked in the browser: the full S1–S24 pass, desktop layout, second tab, old save, hack-code redeem, iPad frame rate, screenshots, non-English languages. The full-check task stays open until these are done.

**Done (2026-11-17 · ~6 min · Claude Haiku 5.5)** — README and `docs/architecture.md` describe worlds, sizes, world coins, prices, world-coin codes (without listing them), progress v8, rooms and the gallery. `uv run --no-sync pytest` 70 passed, `npm test` 382 passed, `npm run check` 0 errors, `npm run build` built. The remaining browser pass (full S1–S24, desktop layout, second tab, old save, iPad frame rate, other languages) was accepted as partial by the coordinator (Claude Sonnet 5.5) and listed in Deferred Items · ~4.33 M · ~CHF 0.05
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->

---

## Deferred Items

Tasks set aside for a future spec, so nothing is forgotten.

| Task | Reason | Target Spec |
|------|--------|------------------|
| Server-side record of used world-coin codes (D10) | The game has no server accounts; clearing the browser's data lets a code be used early | a later accounts spec, if wanted |
| Music or rules of their own per world | Part 1 asks for looks and layouts only (S6) | a later spec, if wanted |
| Real-device check of Large worlds on an iPad and phone | Real-device testing is spec 5's subject | [Device and end-to-end testing](../../features/2026_11_14_5_device_and_end_to_end_testing_spec.md) |
| Full browser pass over S1–S24 (desktop layout, second tab, old save, other languages, screenshots) and the "+N world coins" result line | Only partly done in Step 8; the rules are unit-tested | the same device and end-to-end spec |
| Make the world-size merge keep a reset: a lower local size must win over another tab's bigger size (review finding 1) | `biggerSize` always keeps the larger size | a later bug-fix spec, if wanted |
| Make server and UI agree on a start with `world: null` or a broken world (review finding 2) | The server removes old-version friends, the UI plays Canyon Small | a later bug-fix spec, if wanted |
| Component tests for `WorldScreen.svelte` and `HackScreen.svelte` (review finding 7) | Their rules are in tested modules; the screens were checked in the browser | [Device and end-to-end testing](../../features/2026_11_14_5_device_and_end_to_end_testing_spec.md) |

---

## Review Log

| Date | Reviewer | Scope | Outcome | Findings |
|------|----------|-------|---------|----------|
| 2026-11-17 | AI assistant (Claude Sonnet 5.5) | semantic diff | [review page](https://github.com/martinnordio/hack_star/blob/feature/worlds-and-world-coins-haiku/.specs/review/2026-11-17_feature-worlds-and-world-coins-haiku.html) | — |
| 2026-11-17 | AI assistant (Claude Sonnet 5.5) | diff | Approve with follow-ups | 7: 0 Blocking, 3 Should-fix, 4 Nit |

### Code review 2026-11-17

| # | Finding | Layer | Class | Severity | Target |
|---|---------|-------|-------|----------|--------|
| 1 | `biggerSize` keeps the larger size even when a tab went down (a reset), so another tab's bigger size undoes the reset of worlds (S21) | code | test | Should-fix | deferred |
| 2 | A start with `world: null` or a non-object removes old-version friends on the server but is played as Canyon Small by `worldOf()` | code | test | Should-fix | deferred |
| 3 | S23: a Large world on a real iPad or phone and its frame rate were not measured; Steps 3 and 4 passed the check on | spec | test | Should-fix | deferred (spec 5) |
| 4 | Step 6's check asked for a Large world in a room, Jungle Ruins Small was used; the "+N world coins" result line and the removal on screen were not played in the browser | spec | test | Nit | deferred (spec 5) |
| 5 | The codes are `WC-XXXXX`, not the spec's example `WC5-7K2QX` (an example only) | spec | docs | Nit | no action |
| 6 | Step 1 shipped without `WORLD_IDS`, `isWorldId`, `isWorldSize`, `sizeIndex`, `worldInfo`, which later Steps needed and added | spec | architecture | Nit | no action |
| 7 | No component tests for `WorldScreen.svelte` and `HackScreen.svelte` | code | test | Nit | deferred |

Good: `paidInBoth` removes a double payment of world coins that the Sonnet merge has; bots share an `isOpponent` helper; `worlds.test.ts` checks reachability and a clear line for generated worlds; prices and codes each live in one file; all texts exist in five languages.

---

## Definition of Done

- [x] Requirements · Part 1 agreed (S1..S24 testable, open questions answered)
- [x] Plan · Part 2 written; every Step has a goal and tasks
- [x] Implementation · every Step's tasks checked; `uv run pytest`, `npm test`, `npm run check` and `npm run build` pass; README / `docs/architecture.md` updated where affected
- [x] Review · review page written; no Blocking finding open
- [x] Spec closed · moved to `.specs/features/done/`
- [ ] Pull request · opened with the spec summary; reviewed; merged; branch deleted
