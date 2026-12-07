# Worlds and World Coins Spec

> **Author:** Martin Nordio
> **Status:** 📎 NOT INTEGRATED — kept for documentation only (was: ✅ Done)
> **Created:** 2026-11-16
> **Last updated:** 2026-11-16
> **Branch:** `feature/worlds-and-world-coins-sonnet` — not merged; the code stays only on that branch. This copy keeps the run's costs for the model comparison and is not counted as a feature.
> **Issue:** #24

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-16 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | ~1.98 M | ~CHF 0.60 (72 credits) | Part 1 written (from ideas.md, "From Mi and Ma") |
| 2026-11-16 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | ~480 k | ~CHF 0.14 (17 credits) | Part 1 revised: open questions answered — ten worlds to buy with their names, sizes 1.5× / 2×, world coins for existing trophies, UNLOCK_ALL not for worlds, reset clears used codes, older friends only in Canyon Small, five codes of each amount |
| 2026-11-16 | requirements | `CREATE ISSUE:` | Claude Opus 5.5 | — | — | issue #24 created |
| 2026-11-16 | plan | `PLAN:` | Claude Opus 5.5 | ~3.09 M | ~CHF 0.91 (109 credits) | Part 2 written |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~1.00 M (53 k in · 942 k cached · 10 k out) | ~CHF 0.28 (33 credits) | Step 1 done |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~1.37 M (24 k in · 1.33 M cached · 15 k out) | ~CHF 0.29 (34 credits) | Step 2 done |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~2.28 M (25 k in · 2.24 M cached · 13 k out) | ~CHF 0.35 (41 credits) | Step 3 done |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~2.62 M (12 k in · 2.60 M cached · 6 k out) | ~CHF 0.30 (35 credits) | Step 4 done |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~2.96 M (22 k in · 2.93 M cached · 13 k out) | ~CHF 0.40 (47 credits) | Step 5 done |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~6.04 M (26 k in · 6.00 M cached · 14 k out) | ~CHF 0.68 (81 credits) | Step 6 done |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~2.62 M (18 k in · 2.60 M cached · 9 k out) | ~CHF 0.34 (40 credits) | Step 7 done |
| 2026-11-16 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | ~1.89 M (19 k in · 1.86 M cached · 9 k out) | ~CHF 0.27 (33 credits) | Step 8 done |
| 2026-11-16 | review | `REVIEW:` / `CODE REVIEW:` | Claude Sonnet 5.5 | ~871 k (30 k in · 823 k cached · 17 k out) | ~CHF 0.28 (33 credits) | semantic diff written; code review: approve with follow-ups (0 blocking, 3 should-fix, 3 nit) |
| 2026-11-16 | implementation | `CLOSE:` | Claude Sonnet 5.5 | ~273 k (13 k in · 257 k cached · 3 k out) | ~CHF 0.07 (9 credits) | spec closed |

---

## Cost summary

This feature used ~27.5 M tokens, ~CHF 4.91 (584 credits) — estimate, see [COSTS.md](../../kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Opus 5.5 | ~2.46 M | ~CHF 0.74 (89 credits) | 4.7 % |
| plan | Claude Opus 5.5 | ~3.09 M | ~CHF 0.91 (109 credits) | 5.7 % |
| implementation | Claude Sonnet 5.5 | ~21.05 M | ~CHF 2.98 (353 credits) | 18.6 % |
| review | Claude Sonnet 5.5 | ~871 k | ~CHF 0.28 (33 credits) | 1.7 % |
| pr | — | N/A | N/A | N/A |
| **Total** | | **~27.5 M** | **~CHF 4.91 (584 credits)** | **30.7 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | ~1.00 M | ~CHF 0.28 (33 credits) | 1.7 % |
| Step 2 | Claude Sonnet 5.5 | ~1.37 M | ~CHF 0.29 (34 credits) | 1.8 % |
| Step 3 | Claude Sonnet 5.5 | ~2.28 M | ~CHF 0.35 (41 credits) | 2.2 % |
| Step 4 | Claude Sonnet 5.5 | ~2.62 M | ~CHF 0.30 (35 credits) | 1.8 % |
| Step 5 | Claude Sonnet 5.5 | ~2.96 M | ~CHF 0.40 (47 credits) | 2.5 % |
| Step 6 | Claude Sonnet 5.5 | ~6.04 M | ~CHF 0.68 (81 credits) | 4.3 % |
| Step 7 | Claude Sonnet 5.5 | ~2.62 M | ~CHF 0.34 (40 credits) | 2.1 % |
| Step 8 | Claude Sonnet 5.5 | ~1.89 M | ~CHF 0.27 (33 credits) | 1.7 % |
| CLOSE | Claude Sonnet 5.5 | ~273 k | ~CHF 0.07 (9 credits) | 0.5 % |
| **Total implementation** | | **~21.05 M** | **~CHF 2.98 (353 credits)** | **18.6 %** |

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

**Built:** The game has 13 worlds (Canyon, Jungle Ruins and Neon Docks free in Small; ten more to buy), each in Small, Medium and Large, and a world screen before Play, Training and a room's START to choose, buy and grow them. World coins are a second currency: 250 for each new 500 trophies and ten hack codes (500 or 1000) that an account can use once every 30 days. Friends play in the host's world; friends on the previous version only in Canyon Small. Saved progress is version 8 and older saves migrate.
**Differs from the plan:** The "clear line from every spawn" test became a walk-ability test on a fighter-sized grid; `worldCoinsFor` takes the paid steps instead of the total before the match; the world is a field of the start message beside `settings`; the world-coin codes are `Hack` entries of the same list; bushes are placed before walls so every world keeps hiding places. Frame rate on a real iPad and the result-screen line were not checked in the browser (Deferred Items).
**Files:** `ui/src/lib/game/worlds.ts`, `worldShop.ts`, `settings.ts`, `progress.ts` (v8), `accounts.ts`, `hacks.ts`, `models/arena3d.ts` and `themes.ts`, `WorldScreen.svelte`, `WorldGallery.svelte`, `Arena.svelte`, `ArenaScene.svelte`, `HackScreen.svelte`, `QrPage.svelte`, `net/room.ts`, `net/shared.ts`, `server/src/hack_star_server/rooms.py`, `hacks.py`, `world_codes.py`, the five dictionaries, `README.md`, `docs/architecture.md`.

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
Started: 2026-11-16 20:19

The test for "a clear line from every spawn towards the centre" checks that every spawn, the start and the dummies can walk to each other on a grid the size of a fighter: a stricter and more useful guarantee than a straight line.

**Done (2026-11-16 · ~5m · Claude Sonnet 5.5)** — `worlds.ts` with 13 worlds, three sizes and a seeded mirror-symmetric generator; names in five languages; `worlds.test.ts` (96 tests). `npm test` 363 passed, `npm run check` 0 errors · ~1.00 M · ~CHF 0.28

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
Started: 2026-11-16 20:24

`worldCoinsFor(total, paidSteps)` takes the paid steps instead of the total before the match (D8's `totalBefore`): the same result, one argument less. `chooseWorld` (saving the choice) is in `worldShop.ts` for Step 5. `defaultProgress()` (the sample used when nothing is saved) has 750 world coins and 3 steps, as its 1745 trophies would have earned.

**Done (2026-11-16 · ~4m · Claude Sonnet 5.5)** — saved progress v8 with migration from v2–v7, merge rules, prices in `settings.ts`, `worldShop.ts`, world coins paid in `Arena.svelte`. `npm test` 380 passed, `npm run check` 0 errors · ~1.37 M · ~CHF 0.29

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
      size (820 × 1180) — screenshots of several themes, frame rate noted.

### Notes
Started: 2026-11-16 20:28

Themes are data in `models/themes.ts` (colours, border, plant and wall cap kinds); `ArenaScene` takes a `theme` prop (Canyon by default) that Step 4 passes. The generator now places bushes before walls, so every world keeps at least four bushes (a test checks it). `/?gallery=worlds` shows all worlds; `&world=<id>&size=<size>` shows one. Checked in the browser: the gallery of 13 worlds and Lava Forge Large from above. The Large world at iPad size with a frame rate is checked in Step 4, when matches use the chosen world.

**Done (2026-11-16 · ~5m · Claude Sonnet 5.5)** — 13 themes, themed `buildArena`, `ArenaScene` draws `world.arena` with a larger shadow area, world gallery. `npm test` 422 passed, `npm run check` 0 errors, gallery screenshots checked · ~2.28 M · ~CHF 0.35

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
Started: 2026-11-16 20:32

The arena's sky gradient follows the world's theme. Matches with friends still use Canyon Small until Step 6. In the "bots-only" test fighter 0 is a bot too, so the match ends when it is knocked out or when one is left; the test requires that it does not end by time up. Checked in the browser (account Player 1, saves edited for the check): Lava Forge Large match and Neon Docks Medium Training both start and draw correctly. The frame rate of a Large world on an iPad was not measured (the shared browser page is hidden and pauses animation); it stays in the Deferred real-device check.

**Done (2026-11-16 · ~3m · Claude Sonnet 5.5)** — matches and Training use `selectedWorld`; themed sky; bots seek after 6 s; `worldPlay.test.ts` (66 tests). `npm test` 488 passed, `npm run check` 0 errors, browser check of a Large match and a Medium Training · ~2.62 M · ~CHF 0.30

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
Started: 2026-11-16 20:34

A world or size that was just unlocked is chosen at once. Checked in the browser on the dev account (saves edited and restored from a backup kept in localStorage): grow Canyon to Medium and buy Lava Forge Small with confirmation, refusals with "Need N more WC" when the coins ran out, start, reload — kept; no horizontal overflow at 390 × 844, 844 × 390 and 820 × 1180. The "+250 world coins" line on the result screen is covered by the unit tests of the earning rule, not played to the end in the browser (winning a match by hand was not practical).

**Done (2026-11-16 · ~4m · Claude Sonnet 5.5)** — `WorldScreen.svelte` before Play and Training, world-coin chip on Home, world-coin line on the result screen, texts in five languages. `npm test` 488 passed, `npm run check` 0 errors, browser check at three sizes · ~2.96 M · ~CHF 0.40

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
Started: 2026-11-16 20:38

The world is a field of the start message (`world`), next to `settings`, rather than inside them; a start without it is from the previous version and means Canyon Small. The server removes outdated friends (`left` to the host, error `update` to the friend, whose socket it closes) and tells the host with a new `removed` message; the host sees them on the world screen before starting (a warning that names them unless Canyon Small is chosen) and in the lobby afterwards. The browser check used two tabs of the same account, so it showed host and friend in the same world (Lava Forge Small, a world the account had just bought) but not a friend without the world; the unit test covers a friend that has not unlocked it. A Large world in a room was not played in the browser.

**Done (2026-11-16 · ~5m · Claude Sonnet 5.5)** — world in the start message, member `version`, server removal of previous-version friends outside Canyon Small, the host's world screen before a room's match, texts in five languages. `uv run --no-sync pytest` 50 passed, `npm test` 496 passed, `npm run check` 0 errors, two-tab browser check · ~6.04 M · ~CHF 0.68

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
Started: 2026-11-16 20:43

The world-coin codes are `Hack` entries of the same list, with the optional fields `world_coins` and `reuse_days`, so the hack screen, the scanner and the QR page needed no second path; the tests of the five normal hacks now look only at the entries without `world_coins`. The list on the hack screen shows each used code masked (`WC5-••••X`) with the date it works again. Checked in the browser: redeem, refusal with the date, a second account ("Tester", added for the check) gets its own 500, the QR page lists all 10 codes.

**Done (2026-11-16 · ~3m · Claude Sonnet 5.5)** — `world_codes.py`, `Hack` with `world_coins` / `reuse_days`, `useWorldCode`, hack screen refusal and list, QR page, texts in five languages. `uv run --no-sync pytest` 63 passed, `npm test` 501 passed, `npm run check` 0 errors, browser check · ~2.62 M · ~CHF 0.34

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
      reload, a second tab and an old save.

### Notes
Started: 2026-11-16 20:45

The README describes the world-coin codes in a paragraph, without listing them. The browser passes were done step by step (world screen at 390 × 844, 844 × 390 and 820 × 1180; reload; two tabs in a room; a second account; the QR page) and the dev account's real version 7 save was loaded as the old-save check: it became version 8 with 750 world coins for its 1745 trophies, the three free worlds and Canyon Small chosen, credits and fighters unchanged; the original save was put back afterwards. Not checked on a real iPad or phone, and not played to the end of a match that crosses a 500-step (see the Deferred Items).

**Done (2026-11-16 · ~3m · Claude Sonnet 5.5)** — README and `docs/architecture.md` describe worlds, sizes, world coins, prices, world-coin codes, progress v8 and rooms. `uv run --no-sync pytest` 63 passed, `npm test` 501 passed, `npm run check` 0 errors, `npm run build` built · ~1.89 M · ~CHF 0.27

---

## Deferred Items

Tasks set aside for a future spec, so nothing is forgotten.

| Task | Reason | Target Spec |
|------|--------|------------------|
| Server-side record of used world-coin codes (D10) | The game has no server accounts; clearing the browser's data lets a code be used early | a later accounts spec, if wanted |
| Music or rules of their own per world | Part 1 asks for looks and layouts only (S6) | a later spec, if wanted |
| Real-device check of Large worlds on an iPad and phone | Real-device testing is spec 5's subject | [Device and end-to-end testing](../../features/2026_11_14_5_device_and_end_to_end_testing_spec.md) |
| Play a match to the end across a 500-trophy step in the browser (the "+250 world coins" line) | Winning by hand was not practical; the earning rule is unit-tested | the same device and end-to-end spec |
| A friend on the new version in a Large world in a room, played in the browser | Only Lava Forge Small was checked with two tabs; sizes are covered by tests | the same device and end-to-end spec |
| Two tabs that reach the same 500-trophy step both add 250 world coins (review finding 1) | World coins merge as a delta; a rare race, no data is lost | a later bug-fix spec, if wanted |
| Check that the chosen world is still unlocked when a match starts (review finding 2) | Only possible after a reset or merge in another tab; the choice can only be made from unlocked worlds | a later bug-fix spec, if wanted |
| Component tests for `WorldScreen.svelte` and `HackScreen.svelte` (review finding 5) | Their rules are in tested modules; the screens were checked in the browser | [Device and end-to-end testing](../../features/2026_11_14_5_device_and_end_to_end_testing_spec.md) |

---

## Review Log

| Date | Reviewer | Scope | Outcome | Findings |
|------|----------|-------|---------|----------|
| 2026-11-16 | AI assistant (Claude Sonnet 5.5) | semantic diff | [review page](https://github.com/martinnordio/hack_star/blob/feature/worlds-and-world-coins-sonnet/.specs/review/2026-11-16_feature-worlds-and-world-coins-sonnet.html) | — |
| 2026-11-16 | AI assistant (Claude Sonnet 5.5) | diff | Approve with follow-ups | 6: 0 Blocking, 3 Should-fix, 3 Nit |

### Code review 2026-11-16

| # | Finding | Layer | Class | Severity | Target |
|---|---------|-------|-------|----------|--------|
| 1 | If two tabs both reach the same 500-trophy step before syncing, each adds 250 and the merge adds both | code | test | Should-fix | deferred |
| 2 | `Arena.svelte` plays `selectedWorld` without checking it is still unlocked | code | test | Should-fix | deferred |
| 3 | S23: a Large world on a real iPad or phone was not measured | spec | test | Should-fix | deferred (spec 5) |
| 4 | The "+250 world coins" result line and a Large world in a room were not played in the browser | spec | test | Nit | deferred (spec 5) |
| 5 | No component tests for `WorldScreen.svelte` and `HackScreen.svelte` | code | test | Nit | deferred |
| 6 | Two unused texts (`worlds.selected`, `worlds.locked`) removed during the review | scan | dead-code | Nit | fixed now |

Good: every world and size is tested for reachability and cover; old saves migrate and the merge rules have a two-tab test; prices, amounts and codes each live in one file; every text exists in five languages.

---

## Definition of Done

- [x] Requirements · Part 1 agreed (S1..S24 testable, open questions answered)
- [x] Plan · Part 2 written; every Step has a goal and tasks
- [x] Implementation · every Step's tasks checked; `uv run pytest`, `npm test`, `npm run check` and `npm run build` pass; README / `docs/architecture.md` updated where affected
- [x] Review · review page written; no Blocking finding open
- [x] Spec closed · moved to `.specs/features/done/`
- [ ] Pull request · opened with the spec summary; reviewed; merged; branch deleted
