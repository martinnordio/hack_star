# Super and Hypercharge Spec

> **Author:** Martin Nordio and Mattia Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_12_super_and_hypercharge_spec.md](../../../../.specs/features/done/2026_11_12_super_and_hypercharge_spec.md) (#11)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_12_super_and_hypercharge_spec.md (requirements only) |
| 2026-11-22 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | included in [16](2026_11_21_16_bug_fixes_spec.md) | included in [16](2026_11_21_16_bug_fixes_spec.md) | S11 added from spec 16 (its S0: bugs whose feature comes with this spec) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 2.90 M (155 k in · 2.70 M cached · 40 k out) | CHF 0.88 (105 credits) | Part 2 written (sub-agent `p12-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.21 M (41 k in · 1.15 M cached · 14 k out) | CHF 0.30 (36 credits) | Step 1 done (sub-agent `s12-step1` from 10:51) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.69 M (69 k in · 1.60 M cached · 18 k out) | CHF 0.43 (51 credits) | Step 2 done (sub-agent `s12-step2` from 10:53) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 737 k (38 k in · 690 k cached · 8 k out) | CHF 0.21 (24 credits) | Step 3 done (sub-agent `s12-step3` from 10:57) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.52 M (62 k in · 1.44 M cached · 16 k out) | CHF 0.38 (45 credits) | Step 4 done (sub-agent `s12-step4` from 10:59) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.98 M (213 k in · 3.74 M cached · 27 k out) | CHF 0.99 (118 credits) | Step 5 done (sub-agent `s12-step5` from 11:04) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.10 M (86 k in · 2.99 M cached · 28 k out) | CHF 0.67 (80 credits) | Step 6 done (sub-agent `s12-step6` from 11:25) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.06 M (156 k in · 1.89 M cached · 15 k out) | CHF 0.61 (73 credits) | Step 7 done (sub-agent `s12-step7` from 11:31) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.61 M (114 k in · 3.47 M cached · 27 k out) | CHF 0.75 (90 credits) | Step 8 done (sub-agent `s12-step8` from 11:46) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.16 M (1.59 M in · 1.56 M cached · 7 k out) | CHF 3.53 (421 credits) | orchestrator of the run (plan and Steps 1–8, 10:45–11:53, main chat: checks and commits) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |
---

## Cost summary

This feature used 23.97 M tokens, CHF 8.75 (1043 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Sonnet 5.5, Claude Opus 5.5 | included in 02, 16 | included in 02, 16 | 0 % |
| plan | Claude Sonnet 5.5 | 2.90 M | CHF 0.88 (105 credits) | 5.5 % |
| implementation | Claude Sonnet 5.5 | 21.07 M | CHF 7.87 (938 credits) | 49.4 % |
| review | N/A | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A |
| **Total** | | **23.97 M** | **CHF 8.75 (1043 credits)** | **54.9 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | 1.21 M | CHF 0.30 (36 credits) | 1.9 % |
| Step 2 | Claude Sonnet 5.5 | 1.69 M | CHF 0.43 (51 credits) | 2.7 % |
| Step 3 | Claude Sonnet 5.5 | 737 k | CHF 0.21 (24 credits) | 1.3 % |
| Step 4 | Claude Sonnet 5.5 | 1.52 M | CHF 0.38 (45 credits) | 2.4 % |
| Step 5 | Claude Sonnet 5.5 | 3.98 M | CHF 0.99 (118 credits) | 6.2 % |
| Step 6 | Claude Sonnet 5.5 | 3.10 M | CHF 0.67 (80 credits) | 4.2 % |
| Step 7 | Claude Sonnet 5.5 | 2.06 M | CHF 0.61 (73 credits) | 3.8 % |
| Step 8 | Claude Sonnet 5.5 | 3.61 M | CHF 0.75 (90 credits) | 4.7 % |
| orchestrator | Claude Sonnet 5.5 | 3.16 M | CHF 3.53 (421 credits) | 22.2 % |
| CLOSE | Claude Sonnet 5.5 | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A |
| **Total implementation** | | **21.07 M** | **CHF 7.87 (938 credits)** | **49.4 %** |

# Part 1 · Requirements

## Context

Mattia asked for a **Hypercharge QR code**. In Brawl Stars a fighter charges its **Super** (a
special attack) by hitting enemies, and a **Hypercharge** makes the Super extra strong for a
short time. Hack star has neither yet, so this spec adds the Super, the Hypercharge, and a hack
code that gives Hypercharge. It is F10 in the
[MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) (it was planned as
part of F8).

**Already in the repository** (reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_12_super_and_hypercharge_spec.md) (#11).
- [Hack codes spec](2026_11_21_05_hack_codes_spec.md) — codes typed or scanned as QR, the
  printable QR codes, the list of hack codes, **Reset all hacks**.
- [First match spec](2026_11_21_07_first_match_spec.md) — match rules, bots, HUD and joysticks;
  [graphics demo spec](2026_11_21_06_graphics_demo_spec.md) — the arena, touch controls and
  Training.
- Fighter types come later with the [more fighters spec](2026_11_22_13_more_fighters_spec.md)
  (each type can have its own Super then); this spec does not need them.
- [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) — the Godot
  architecture document `hack_star_godot/docs/architecture.md` (where the parts are) and how
  to run the game (S12–S14).

**New:**
- Super charge, Super button and Super attack; Hypercharge; the `HYPERCHARGE` hack code.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and Mattia's answers |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–11) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.
- **S1 — Super charge:** Each hit on an enemy fills the fighter's Super meter; about 5 hits fill
  it. The meter is shown around the Super button and over the fighter.
- **S2 — Super:** When full, the player can use the Super: a **Super button** (right side, next
  to the aim joystick) on touch screens, the **E** key or right mouse button on a computer. The
  Super is a **Super blast**: a fan of 5 big shots that fly farther, go through walls and do more
  damage than normal shots. Using it empties the meter. (A different Super per fighter comes
  with the fighter types of the [more fighters spec](2026_11_22_13_more_fighters_spec.md).)
- **S3 — Hypercharge:** After 2 Supers the Hypercharge meter is full; the next Super is a
  **Hypercharge**: for 5 seconds the fighter glows, moves 25% faster, does 25% more damage and
  its Super blast has 7 shots.
- **S4 — Bots:** Bots charge and use Supers too (not Hypercharge on Easy).
- **S5 — HYPERCHARGE hack:** A new hack code `HYPERCHARGE` (typed or scanned as QR; also on the
  `/?qr` page) makes the player's Super charge 3 times faster and every Super a Hypercharge.
  **Reset all hacks** turns it off.
- **S6 — Training:** Super and Hypercharge work in Training against the dummies.
- **S7 — Screens:** The Super button fits on desktop, iPad and phone in both orientations
  without covering the joysticks.
- **S8 — Settings in one place:** Hits to charge, Hypercharge length and boosts are settings.
- ~~**S9 — Documentation:** README (controls, hack table), `docs/architecture.md` and the Info
  vocabulary (Super and Hypercharge already listed; add the hack code) are updated.~~ (replaced
  for the Godot game by S10: it names the documents of the Python + Svelte game)
- **S10 — Documentation (Godot):** `hack_star_godot/README.md` (controls, hack table),
  `hack_star_godot/docs/architecture.md` and the Info vocabulary (Super and Hypercharge already
  listed; add the hack code) are updated.
- **S11 — HYPERCHARGE lasts 3 days:** HYPERCHARGE is a 3-day code: it turns off by itself 3 days
  after it is entered, entering it again while it is active starts a new 3 days, and the hack
  screen shows its time left, like INFINITY and OPENSESAME
  ([spec 16](2026_11_21_16_bug_fixes_spec.md), S16–S18). _(added from spec 16, 2026-11-22)_

### Open questions

- **Q1 (Mattia):** What should the Hypercharge QR code do: every Super a Hypercharge (default),
  Hypercharge always on, or something else?

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** Fighters now charge a Super meter by hitting enemies (5 hits fill it; the bar shows over the fighter and, on touch screens, as a ring around a new Super button above the aim stick). A full meter fires the Super blast — a fan of 5 big shots that fly farther, go through walls and hurt more — with the E key, the right mouse button or the touch button; 2 Supers fill the Hypercharge meter and the third Super is a Hypercharge (5 s of glow, +25% speed and damage, 7 shots). Bots charge and use Supers too (Hypercharge on medium and hard, never on easy). The `HYPERCHARGE` hack code (typed or scanned, 3 days) triples the player's charge speed and makes every Super a Hypercharge. All numbers live in `MatchSettings`; Info texts, README and `docs/architecture.md` are updated.
**Differs from the plan:** Mostly nothing. `Arena` ended with 19 public methods and `use_super` needed no separate `super_blast.gd`. `ControlsHelp.TOUCH_HINT` became two lines so it still clears the countdown on a phone in landscape. While hypercharged the Super bar shows the Hypercharge time left (the charge is 0 then). The bot test does not put a wall in the way (the wall rule is tested in `test_super_blast`). Broad `-Select match` was not run (it can hang); match scripts were run by name. The web build's right mouse button (no browser context menu) was not opened in a browser.
**Files:** `game/super_meter.gd`, `game/match_settings.gd`, `game/hacks.gd`, `game/bot_brain.gd`, `scenes/shot.gd`, `scenes/fighter.gd`, `scenes/arena.gd`, `scenes/match_arena.gd`, `scenes/ui/super_button.tscn` + `.gd`, `scenes/arena.tscn`, `project.godot` (`super` action), `ControlsHelp`, `Vocabulary`, README, `docs/architecture.md`, and the new tests (`test_super_meter`, `test_hack_hypercharge`, `test_shot_super`, `test_fighter_super`, `test_super_blast`, `test_super_button`, `test_screen_sizes_super`, `test_match_super`). Left to the author: play-test the look (glow, bars, button) and the right mouse button in a browser, which headless tests could not check.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Super numbers in `MatchSettings` and the pure `SuperMeter` | ✅ Done | [→ Step 1](#step-1--super-numbers-in-matchsettings-and-the-pure-supermeter) |
| **2** | The `HYPERCHARGE` hack in `Hacks`, the server list and the QR page | ✅ Done | [→ Step 2](#step-2--the-hypercharge-hack-in-hacks-the-server-list-and-the-qr-page) |
| **3** | Shots with their own range, size and walls | ✅ Done | [→ Step 3](#step-3--shots-with-their-own-range-size-and-walls) |
| **4** | The fighter's meter, speed and damage boost, glow and bar | ✅ Done | [→ Step 4](#step-4--the-fighters-meter-speed-and-damage-boost-glow-and-bar) |
| **5** | Charging, the Super blast and the Super input in the arena and Training | ✅ Done | [→ Step 5](#step-5--charging-the-super-blast-and-the-super-input-in-the-arena-and-training) |
| **6** | The Super button on touch screens | ✅ Done | [→ Step 6](#step-6--the-super-button-on-touch-screens) |
| **7** | Bots charge and use Supers | ✅ Done | [→ Step 7](#step-7--bots-charge-and-use-supers) |
| **8** | Final check, README, architecture and vocabulary | ✅ Done | [→ Step 8](#step-8--final-check-readme-architecture-and-vocabulary) |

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
| D1 | **S0 check done.** Every statement fits the Godot game as built (specs 01–11 and 16), and none is revised. What is already there: shots as ray casts with their own `damage` (`Shot.launch(…, hit_damage)`, `Arena.fire_from`), `Fighter.damage` and `speed_per_second`, a health bar over match fighters, the two sticks (`Hud/TouchJoystick` left, `Hud/AimJoystick` right, 240 px boxes 32 px from the corners) and `Arena.touch_controls`, the bots (`BotBrain.think` → `{move, aim}`, `MatchSettings.LEVELS`), `HudToast`, `ArenaEffects`, the Info words "Super" and "Hypercharge", the 3-day hack machinery (`Hacks.duration_seconds`, `time_left_text`, the hack screen's rows). The server already has the `hypercharge` hack (code `HYPERCHARGE`, 72 h, `server/src/hack_star_server/hacks.py`) and the `/?qr` page lists what `GET /api/hacks` returns that `Hacks.is_known` accepts, so the game only has to learn the id (D3). Four points the plan handles without changing Part 1: (a) **S2** names the **right mouse button**, but the mouse does not shoot today (spec 16 D12: no mouse `_unhandled_input`, no ground-point aim) — D9 adds a `super` input action (E and right mouse button) that aims like Space; (b) **S6**: the player in Training has no health bar, so the Super bar is a bar of its own (D7); (c) **S7**: on a phone in portrait the two sticks leave only 106 px between them, so the button goes above the aim stick (D10); (d) **S11** needs no screen change: a timed hack already shows its time left (spec 16). | The plan stage's first check. |
| D2 | **Q1 (what the Hypercharge hack does): the default** — every Super is a Hypercharge, and the Super charges 3 times faster (S5, the Svelte `alwaysHyper` and `hackSuperGain`). The hack is local to the player (bots are never affected). | S5; the open question's stated default. |
| D3 | **The hack is `hypercharge`**, in `Hacks`: `HYPERCHARGE` id constant, in `ids()` and `display_name` ("Hypercharge", the server's name), 3 days in `duration_seconds` (`TIMED_SECONDS`, S11; entering it again starts a new 3 days, **Reset all hacks** turns it off — the machinery of spec 16, no new code). Pure effects next to `max_power`: `Hacks.super_charge_gain(hacks)` (`MatchSettings.HACK_CHARGE_GAIN` = 3.0 with the hack, else 1.0) and `Hacks.always_hypercharge(hacks)`. **Saved format: unchanged** (version stays 3, no new field): `SaveData` already keeps any id `Hacks.is_known` accepts, so a file with `hypercharge` is read and one without it is untouched; an older build drops the unknown id, as today. `creator` stays unknown until spec 17. No change to `HackServer`, `QrPage` or `HackScreen` code (they are driven by `Hacks`); only the tests that said "hypercharge is unknown" change, and the comment in `HackServer._known_hack` ("one of the three"). | S5, S11; the same shape as the three hacks of spec 05 and 16; the server is the source of the codes, the game keeps names and durations (`Hacks`, "keep the two equal"). |
| D4 | **The numbers live in one place, `MatchSettings` (S8)**, as constants and instance fields like `heal_delay` (a test sets the instance, the game reads `GameState.match_settings` in a match and in Training): `HITS_TO_SUPER` 5, `SUPERS_PER_HYPERCHARGE` 2, `HYPERCHARGE_SECONDS` 5.0, `HYPERCHARGE_BOOST` 0.25 (speed and damage), `SUPER_SHOTS` 5, `HYPER_SUPER_SHOTS` 7, `SUPER_DAMAGE` 1.2 (× a normal shot's damage), `SUPER_RANGE_FACTOR` 1.3 (× `Combat.SHOT_RANGE`), `SUPER_SPREAD` 0.14 rad between two shots of the fan, `SUPER_SHOT_SIZE` 2.0 (× a normal shot's look) and `HACK_CHARGE_GAIN` 3.0 — the Svelte `SETTINGS` (`ui/src/lib/game/settings.ts`). Each has an instance field with a setter that keeps it sane (at least 1 hit, 1 shot, a non-negative time). `LEVELS` gets `"hyper"` (easy `false`, medium and hard `true`, the Svelte `BOT_LEVELS`) for S4. Nothing is saved from them (only `bot_level` and `bot_count` are). | S8; the same split as spec 09 D2 / spec 11 D2; `MatchSettings` is the place the match numbers already are. |
| D5 | **The rules are pure, in `game/super_meter.gd` (`SuperMeter`, `extends RefCounted`, one instance per fighter, no scene):** `charge` and `hyper_charge` (0–1), `hyper_left` (seconds), set up with a `MatchSettings`, `can_hyper` (false for easy bots), `always_hyper` and `gain` (the hack). `register_hit()` adds `gain / hits_to_super` to the charge (rounded to 3 decimals, never above 1; **one hit is one share whatever its damage** — a Hypercharge's +25% damage does not charge faster, unlike the Svelte `damage / (f.damage × superHits)`: "about 5 hits" stays true), `is_full()`, `hyper_ready()` (`can_hyper` and (`always_hyper` or the Hypercharge meter is full)), `use()` → `{used, hyper}` (needs a full charge; empties it; a Hypercharge Super empties the Hypercharge meter and starts `hyper_left = hypercharge_seconds`, any other Super fills the Hypercharge meter by 1 / `supers_per_hypercharge` when `can_hyper`), `advance(delta)` (counts `hyper_left` down), `is_hyper()`, `speed_factor()` / `damage_factor()` (1 + boost while hypercharged, else 1) and `reset()`. Static helpers in the same script: `fan_angles(count, spread)` (the angles of a fan, centred on 0: 5 shots → −0.28 … +0.28 rad) and `bar_color(meter)` (the colour of the bar over the fighter: blue while charging, gold when full, magenta when the next Super is a Hypercharge, cyan while hypercharged). The state is per match and never saved. | S1, S3, S8; the Svelte `charge`, `useSuper`, `hyperReady` and `isHyper` as a pure class with the numbers from D4, so the rules are tested without a scene (guideline: rules in `game/`). |
| D6 | **A shot carries its own numbers:** `Shot` gets `max_range` (default `Combat.SHOT_RANGE`; `_physics_process` uses it instead of the constant), `through_walls` (the ray's mask drops the world layer: `0b110`, fighters and targets only, so rocks and walls are ignored; the default mask stays `COLLISION_MASK` 0b111), `size_scale` (the whole shot node is scaled, so ball, halo, tail and picture all grow), set as public variables **before `launch`** (`launch` already has 7 parameters; its `hit_damage` carries the damage). A new signal `hit_target(target: Object)` is emitted when the ray hits a collider that has `hit`, right after the damage and before `ended`, so the arena can charge the shooter; `ended` keeps its signature. A Super shot stops at the first fighter or dummy it hits, like a normal one — only walls and rocks are ignored. | S2; reuses the ray-cast shot (D8 of spec 06/07) instead of a new node; a signal keeps `Shot` ignorant of meters. |
| D7 | **`Fighter` owns its meter and shows it:** `var meter: SuperMeter` (created in `_ready` from `GameState.match_settings`), `meter.advance(delta)` in `_physics_process` (before the knocked-out return, so the timer is not stuck), `Fighter.shot_damage()` = `roundi(damage × meter.damage_factor())` (what `Arena.fire_from` passes to a shot) and `Fighter.move_speed()` = `speed_per_second × meter.speed_factor()` (what `Movement.velocity` gets), `meter.reset()` in `knock_out()`. **Over the fighter:** `show_super_bar()` adds a second `HealthBar` (`SuperBar`, fixed colour from `SuperMeter.bar_color`, just under the health bar, or at the same place as the health bar's slot when there is none — in Training) that `_process` keeps up to date, also for the picture fighters (it follows `_bar_offset()` like the health bar). **Glow:** a `HyperGlow` child, a translucent unshaded gold sphere (shared material, like the shots; no shader, no asset), visible while `meter.is_hyper()` and pulsing a little; hidden on knock-out. `GameState` is not touched (it is at gdlint's limit of 20 public methods and keeps nothing of the meters). | S1, S3; the fighter already owns its `damage` and speed; the glow is the cheapest effect that works with the Compatibility renderer on the web (as spec 10 D9). |
| D8 | **The arena fires the Super:** `Arena.use_super(fighter, direction) -> bool` (public, used by the player's input, the touch button and the bots; `Arena` goes from 17 to 18 public methods, the limit is 20): refuses when the fighter is knocked out, the direction is zero, or `meter.use()` fails (not full); the fighter turns and plays the shoot and attack animation like a normal shot; the blast is `SuperMeter.fan_angles(shots, SUPER_SPREAD)` turned around the aim, each a `Shot` with `damage = roundi(fighter.shot_damage() × SUPER_DAMAGE)`, `max_range = SHOT_RANGE × SUPER_RANGE_FACTOR`, `through_walls`, `size_scale = SUPER_SHOT_SIZE`, the shooter excluded; 5 shots, or 7 when this Super is a Hypercharge. The shared parts of `fire_from` (the shot's look, picture, muzzle) move into a private `_launch_shot`, so a normal shot is unchanged. Normal shots are connected to `hit_target` and call `shooter.meter.register_hit()` (so the player's hits on dummies and bots, and a bot's hits, charge); **Super shots never charge** (the Svelte rule). The Super has no cool-down of its own beyond the empty meter; it counts as an action for healing (`note_action`). When the player's Super is a Hypercharge, `HudToast` shows "HYPERCHARGE!" and the burst effect is bigger. If `arena.gd` gets near gdlint's 1000-line limit, the blast moves to `scenes/super_blast.gd`. | S1, S2, S3, S6; Training runs the same `Arena`, so the dummies work without extra code. |
| D9 | **Input (S2):** a new action `super` in `project.godot` with the physical key **E** (69) and the **right mouse button** (button index 2); `Arena._unhandled_input` handles `super` pressed → `use_super(_fighter, _aim_direction())` when `player_can_act()` — the **same auto-aim as Space** (the nearest dummy or bot in range, else straight ahead): the mouse still has no cursor aim (spec 16 D12), and a click on **Back** or a stick never Supers (a right click that a control takes is not unhandled). The touch button aims the same way, except that a held aim stick past `Combat.AIM_DEAD_ZONE` gives the direction. Tests check the action's events (`InputMap.action_has_event`) and a pressed `InputEventAction`; the web page's own context menu must not open (Godot's canvas prevents it; looked at in Step 8's export). | S2; keeps spec 16's "mouse never shoots", while the Super is a different action. |
| D10 | **Super button (S1, S2, S7):** `scenes/ui/super_button.tscn` + `super_button.gd` (`SuperButton`, a `Control` of 96 × 96 px) in `arena.tscn`'s `Hud` (so Training and the match share it), **above the aim stick** (right aligned, 24 px from the edge, its bottom edge a few px over the stick's 240 px box) — beside the stick there are only 106 px between the sticks on a phone in portrait (content 650 px wide), too little. Its `_draw` shows a disc, the **charge ring** (an arc that fills to the charge; gold when full and pulsing), a thin outer **Hypercharge ring** in two segments (one per Super of `supers_per_hypercharge`) and the word "SUPER" (a child `Label`, "HYPER" when the next Super is a Hypercharge). **It takes its own touches:** like `TouchJoystick` it handles `InputEventScreenTouch` in `_input` (so a thumb can press it while the other finger holds a stick — Godot's emulated mouse follows only the first finger) and also a left click for a laptop with a touch screen; a press emits `pressed`; a second press while the meter is empty does nothing. It is visible only where the sticks are (`DisplayServer.is_touchscreen_available()`), which on a computer leaves the bar over the fighter and the hint. Checked at the five sizes: inside the screen, clear of both sticks, **Back**, the FPS label, the match HUD labels and `ControlsHint`, 44 px or more on the screen (96 px × the 0.6 minimum scale). | S1, S2, S7; the sticks' own pattern; no art (drawn in code). |
| D11 | **Bots (S4):** `BotBrain.think` returns a third key `"super"` (`true` when it has a target within `Combat.SHOT_RANGE` and its reaction time is over, i.e. when it would also shoot); `MatchArena._drive_bot` calls `use_super(bot, aim)` when `choice["super"]` and `bot.meter.is_full()`. Bots' meters are made with `can_hyper = level["hyper"]` (easy: never a Hypercharge, medium and hard: after 2 Supers) and the normal gain: the hack never reaches them. Easy bots shoot rarely, so they charge slowly on their own. | S4; the Svelte `Bots` (a bot with a full Super uses it on its target). |
| D12 | **The hack is read when the arena starts** (`GameState.has_hack(Hacks.HYPERCHARGE)` in `Arena._ready` for the player's meter), like `_player_skin`: the hack turning off by itself in the middle of a match changes nothing for that match, and entering it later counts from the next one. Training and the match use the same code. | S5, S6; a rule that cannot change in the middle of a fight. |
| D13 | **Tests that change:** `test_hacks.gd` ("hypercharge is not known" becomes known), `test_hack_server.gd` (redeem `hypercharge` is `ok`, the list keeps it), `test_qr_page.gd` (4 rows with `HYPERCHARGE`), `test_game_state.gd` (the unknown-id line uses `"nope"`), `test_hack_effects.gd` (loops over `Hacks.ids()`), `test_match_settings.gd` / `test_bot_brain.gd` (the new keys) and the tests of `ControlsHelp` / `Vocabulary` (Step 8). New tests go into new files (`test_super_meter.gd`, `test_hack_hypercharge.gd`, `test_shot_super.gd`, `test_fighter_super.gd`, `test_super_blast.gd`, `test_super_button.gd`, `test_screen_sizes_super.gd`, `test_match_super.gd`), because `test_screen_sizes.gd`, `test_home.gd` and `GameState` are at gdlint's limit of 20 and a broad `-Select screen` can hang (use the precise names). | S1–S8. |
| D14 | **No new dependency, art, music, sound or licence.** All new visible text is English in the scenes ("SUPER", "HYPER", "HYPERCHARGE!"; spec 15 adds the languages and moves the texts); the start hints get the Super keys (`ControlsHelp`), the Info vocabulary gets the code and `how_to_play()` a "Super and Hypercharge" section with the numbers read from `MatchSettings` (S10). | `architecture.md` *Languages*; S10. |

---

## Step 1 — Super numbers in `MatchSettings` and the pure `SuperMeter`

### Goal
The Super and Hypercharge numbers are in `MatchSettings`, and the pure `SuperMeter` fills with hits, empties with a Super, fills the Hypercharge after 2 Supers and times a Hypercharge, without a scene (S1, S3, S8).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/match_settings.gd` (D4): the constants and their instance fields (`hits_to_super`, `supers_per_hypercharge`, `hypercharge_seconds`, `hypercharge_boost`, `super_shots`, `hyper_super_shots`, `super_damage`, `super_range_factor`, `super_spread`, `super_shot_size`, `hack_charge_gain`) with setters that keep them sane, and `"hyper"` in `LEVELS` (easy false, medium and hard true). `MatchSettings` keeps under 20 public methods (it adds none).
- [x] `game/super_meter.gd` (`SuperMeter`, D5): `register_hit`, `is_full`, `hyper_ready`, `use`, `advance`, `is_hyper`, `speed_factor`, `damage_factor`, `reset`, and the statics `fan_angles` and `bar_color`; the numbers all come from the `MatchSettings` it is given.
- [x] `tests/test_super_meter.gd`: 5 hits fill it (4 → 0.8), a hit never goes above 1, using needs a full meter and empties it, `gain` 3 fills in 2 hits, 2 Supers fill the Hypercharge meter and the third Super is a Hypercharge that empties it and starts 5 s, `advance` ends it after 5 s, speed and damage factors 1.25 only while hypercharged, `always_hyper`, `can_hyper` false never fills the Hypercharge meter, changed settings (`hits_to_super` 2, `hypercharge_seconds` 1) are used, `fan_angles` for 5 and 7 (centred, evenly spread, one shot gives `[0.0]`), `bar_color` in the four states, `reset`; `tests/test_match_settings.gd`: the defaults, the setters and the `"hyper"` flags.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select super_meter`, `-Select match_settings`, `-Select bot_brain` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:51

**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `MatchSettings` has the 11 Super/Hypercharge constants with sane setters and `"hyper"` in `LEVELS`; the pure `SuperMeter` (`game/super_meter.gd`) is added with `register_hit`, `use`, `advance`, factors, `fan_angles` and `bar_color` (magenta whenever the next Super is a Hypercharge, even while charging). A charge within 0.001 of 1 counts as full (so 3 hits of `hits_to_super` 3 fill it). `test_super_meter` 19/19, `match_settings` 11/11, `bot_brain` 16/16, lint OK · 1.21 M · CHF 0.30

---

## Step 2 — The `HYPERCHARGE` hack in `Hacks`, the server list and the QR page

### Goal
The game knows the hack `HYPERCHARGE`: it can be typed, scanned or listed on the QR page, lasts 3 days with its time left on the hack screen, turns off with **Reset all hacks**, and says what it changes (3× charge, every Super a Hypercharge) (S5, S11).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/hacks.gd` (D3): `HYPERCHARGE` (`"hypercharge"`), in `ids()`, `display_name` ("Hypercharge"), `duration_seconds` (3 days with INFINITY and OPENSESAME), `super_charge_gain(hacks)` and `always_hypercharge(hacks)`; the class comment says it names the effects; the "one of the three" comment in `scenes/autoload/hack_server.gd` is brought up to date.
- [x] Adapt the tests of D13 that said "hypercharge is unknown": `test_hacks.gd`, `test_hack_server.gd` (redeem and the list), `test_qr_page.gd` (the `HYPERCHARGE` row with its name, code and **Save image** button), `test_game_state.gd`, `test_hack_effects.gd`; `creator` stays unknown (`test_save_data.gd` keeps passing).
- [x] `tests/test_hack_hypercharge.gd`: the code typed in lower case and scanned as `?hack=hypercharge` turns the hack on through the fake server (`GameState.redeem_code`), it is saved and read back (version 3, no new field), its time is 3 days (`until_for`) and the hack screen row shows "Hypercharge · 3 days left" (the hack screen's `refresh`), entering it again while it is on starts a new 3 days, it turns off by itself after 3 days (`expire_hacks`), **Reset all hacks** turns it off, `super_charge_gain` is 3.0 with the hack and 1.0 without, `always_hypercharge` likewise, and the other hacks do not change either.
- [x] Check: `tools\test.ps1 -Select hacks`, `-Select hack_hypercharge`, `-Select hack_server`, `-Select qr_page`, `-Select hack_times`, `-Select hack_effects`, `-Select game_state`, `-Select save_data` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:53

**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `Hacks` knows `HYPERCHARGE` (id, `ids()`, name, 3 days, `super_charge_gain`, `always_hypercharge`); the server and QR page need no code (the `hack_server.gd` comment is updated); `test_hacks`, `test_hack_server`, `test_qr_page` (4 rows) and `test_game_state` (`"nope"`) are adapted, `test_hack_effects` already loops over `Hacks.ids()` and needed no change; new `test_hack_hypercharge` (10 tests). `hacks` 11/11, `hack_hypercharge` 10/10, `hack_server` 8/8, `qr_page` 4/4, `hack_times` 4/4, `hack_effects` 6/6, `game_state` 67/67, `save_data` 36/36, lint OK · 1.69 M · CHF 0.43

---

## Step 3 — Shots with their own range, size and walls

### Goal
A `Shot` can fly farther, be bigger, go through walls and rocks, and tells who it hit — the base of the Super blast (S2).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/shot.gd` (D6): `max_range`, `through_walls` (mask `0b110`), `size_scale` (applied in `launch`), the signal `hit_target(target)` emitted when the ray hits a collider with `hit`; the normal shot behaves exactly as before (default range, mask and scale); the class comment says so.
- [x] `tests/test_shot_super.gd` (with a rock or wall and a dummy in a small test scene, as `test_shot.gd` does): a normal shot stops at a wall in front of a dummy, a `through_walls` shot reaches the dummy behind it and hits it for its own `damage`, a shot with `max_range` 11.7 reaches a dummy at 10 m that a normal one does not, `size_scale` scales the shot, `hit_target` comes once with the dummy (and with a fighter), not for a wall, and before `ended`; the shooter is still never hit.
- [x] Check: `tools\test.ps1 -Select shot`, `-Select arena` (the shots of `Arena.fire_from` are unchanged) and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:57

**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — `Shot` has `max_range`, `through_walls` (`THROUGH_WALLS_MASK` 0b110), `size_scale` (scales the node in `launch`) and the signal `hit_target(target)` (after the damage, before `ended`); defaults keep the normal shot unchanged. New `test_shot_super` (9 tests). `shot` 14/14 (`test_shot` + `test_shot_super`), `arena` 54/54, lint OK · 737 k · CHF 0.21

---

## Step 4 — The fighter's meter, speed and damage boost, glow and bar

### Goal
Every `Fighter` has a `SuperMeter`; while hypercharged it moves 25% faster, its shots do 25% more damage and it glows; its meter shows in a bar over it (S1, S3).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/fighter.gd` (D7): `meter`, `advance` in `_physics_process`, `shot_damage()`, `move_speed()` (used by `Movement.velocity`), `reset` on knock-out, `show_super_bar()` (the `SuperBar`, `_process` keeps its ratio and colour from `SuperMeter.bar_color`, placed under the health bar, or in the health bar's place when there is none, and following `_bar_offset()` for the picture fighters) and the `HyperGlow` child (translucent unshaded gold sphere with a shared material, pulsing, hidden when the Hypercharge ends or the fighter is knocked out). `Arena.fire_from` passes `fighter.shot_damage()` (only this line of the arena changes in this Step).
- [x] `tests/test_fighter_super.gd`: a new fighter has an empty meter; `shot_damage()` is `damage` normally and `roundi(damage × 1.25)` while hypercharged (a test fills the meter and calls `use()`); the speed is 5.0 m/s and 6.25 m/s hypercharged (a fighter moved for one physics frame); the Hypercharge ends after `hypercharge_seconds` (a test sets 0.2 s); the glow shows only while hypercharged and for a drawn and a picture fighter alike; the bar's ratio follows the charge and its colour the state, it also shows in Training (a fighter without a health bar); a knocked-out fighter loses its Hypercharge, glow and bar.
- [x] Check: `tools\test.ps1 -Select fighter` (the whole family, including `fighter_super`), `-Select arena`, `-Select match` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 10:59

**Done (2026-11-27 · ~4 min · Claude Sonnet 5.5)** — `Fighter` has `meter` (a `SuperMeter` from `GameState.match_settings`, advanced every physics frame, reset on knock-out), `shot_damage()`, `move_speed()`, `show_super_bar()` / `super_bar()` (a `SuperBar` `HealthBar` under the health bar, or in its place in Training; while hypercharged it shows the Hypercharge time left in cyan, since the charge is 0 then) and a pulsing `HyperGlow`; `Arena.fire_from` passes `shot_damage()`. The glow and bar are updated in `_process` (a test waits a frame). Headless tests cannot render, so the look is checked by state only. New `test_fighter_super` 10/10; `fighter` family 129/129, `arena` 54/54, `match` 100/100, lint OK · 1.52 M · CHF 0.38

---

## Step 5 — Charging, the Super blast and the Super input in the arena and Training

### Goal
Hits charge the player's Super, the **E** key or the right mouse button fires the Super blast (5 shots, 7 in a Hypercharge) that flies farther, goes through walls and does more damage, and it all works in Training and the match, also with the `HYPERCHARGE` hack (S1, S2, S3, S5, S6).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/arena.gd` (D8, D9, D12): the private `_launch_shot` shared by `fire_from` and the blast; normal shots connect `hit_target` to `shooter.meter.register_hit()`; `use_super(fighter, direction)` with the fan, the numbers of D4 and no charging by Super shots; `_unhandled_input` handles `super` (the auto-aim of Space, only when `player_can_act()`); `_ready` gives the player's meter the hack (`Hacks.super_charge_gain`, `Hacks.always_hypercharge` of `GameState.active_hacks`) and `show_super_bar()`; a Hypercharge start shows the toast "HYPERCHARGE!" and a bigger burst (`ArenaEffects.FLASH`). Keep `Arena` at 20 public methods or fewer and `arena.gd` under 1000 lines; if tight, move the blast to `scenes/super_blast.gd`.
- [x] `project.godot`: the `super` action with the physical key E (69) and the right mouse button (index 2), written like the `shoot` action; `ControlsHelp.KEYBOARD_HINT` gets "Super: E or right mouse button" and its tests and the hint's five-size test (`test_controls_hint.gd`) are adapted.
- [x] `tests/test_super_blast.gd` (Training arena with dummies, and a wall between): 5 hits on a dummy fill the meter (the Super is refused at 4), the meter empties on use, the blast is 5 shots in a fan around the aim, goes through a wall and hurts the dummy behind it more than a normal shot (`roundi(480 × 1.2)` per shot), flies `SHOT_RANGE × 1.3`, the blast's hits do not charge, the second Super after the first makes the third a Hypercharge of 7 shots with +25% damage and speed for 5 s, then it ends; with the hack `hypercharge` 2 hits fill the meter and every Super is a Hypercharge; the hack is read at the start (turning it off in the middle changes nothing); `super` pressed (an `InputEventAction`) fires it, `InputMap` has E and the right mouse button for it, a click on **Back** does not; a match does not allow it during the countdown and after the end.
- [x] Check: `tools\test.ps1 -Select super_blast`, `-Select arena`, `-Select match_arena`, `-Select controls`, `-Select shot` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 11:04

**Done (2026-11-27 · ~20 min · Claude Sonnet 5.5)** — `Arena` has `use_super` (the fan of `super_shots`, 7 in a Hypercharge, `super_damage`, `super_range_factor`, through walls, bigger; Super shots never charge), a private `_launch_shot` / `_aim_fighter` shared with `fire_from`, normal shots charge their shooter through `hit_target`, the `super` action (`_unhandled_input`, auto-aim of Space, only when `player_can_act()`), the player's meter reads the `HYPERCHARGE` hack once in `_ready` (`gain`, `always_hyper`) and shows its bar, a Hypercharge Super shows the "HYPERCHARGE!" toast and a burst of all three flashes; `project.godot` has `super` (E and right mouse button); `ControlsHelp.KEYBOARD_HINT` names it. `Arena` has 19 public methods; `use_super` needs no `super_blast.gd`. New `test_super_blast` 14/14 (headless: state and events only, no screenshot); `test_controls_help` adapted. `super_blast` 14/14, `arena` 54/54, `match_arena` 10/10, `match` 100/100, `controls` 11/11, `shot` 14/14, lint OK · 3.98 M · CHF 0.99

---

## Step 6 — The Super button on touch screens

### Goal
Touch players see a Super button next to the aim stick, with the charge and Hypercharge meters around it, that fires the Super without covering a stick at the five sizes (S1, S2, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/ui/super_button.tscn` + `super_button.gd` (`SuperButton`, D10): the disc, the charge ring, the Hypercharge ring, "SUPER" / "HYPER", the pulse when full; `show_state(charge, hyper_charge, hyper_ready, hyper_active)`; the signal `pressed` from a screen touch in `_input` (and a left click), visible only where `DisplayServer.is_touchscreen_available()`; placed in `arena.tscn`'s `Hud` above `AimJoystick` (so `match.tscn` inherits it); `Arena._process` feeds it from the player's `meter`; its press calls `use_super` with the aim stick's direction when it is held past the dead zone, else the auto-aim. `ControlsHelp.TOUCH_HINT` names the button.
- [x] `tests/test_super_button.gd`: the ring follows the charge and the Hypercharge meter, the text changes to "HYPER", a touch inside presses and a touch outside does not, it can be pressed while a stick holds another finger (a second touch index), a press with a full meter fires 5 shots and with an empty one nothing, the aim stick's direction is used when held.
- [x] `tests/test_screen_sizes_super.gd` (a new file): in the arena and in the match, at the five sizes, the button is inside the screen, clear of both sticks, **Back**, the FPS label, the match HUD labels and `ControlsHint` (adapt the hint's width on a touch screen if it covers the button), and at least 44 px on the screen after the content scale; `test_controls_hint.gd` and `ControlsHelp` tests adapted.
- [x] Check: `tools\test.ps1 -Select super_button`, `-Select screen_sizes_super`, `-Select screen_sizes_match`, `-Select controls_hint`, `-Select arena` and `tools\lint.ps1` pass; no screenshot (headless runs cannot take one).

### Notes
Started: 2026-11-27 11:25

**Done (2026-11-27 · ~7 min · Claude Sonnet 5.5)** — `SuperButton` (`scenes/ui/super_button.tscn` + `.gd`, 96 × 96 px, drawn in code: disc, charge ring gold and pulsing when full, outer Hypercharge ring with one segment per Super, "SUPER" / "HYPER") takes its own screen touches and left clicks in `_input` (the mouse click a touch emulates is ignored, so a press counts once) and emits `pressed`; it sits in `arena.tscn`'s `Hud` above `AimJoystick` (so the match has it) and shows only with `touch_controls`. `Arena._process` feeds it from the player's meter; its press calls `use_super` with the aim stick's direction when held past the dead zone, else the auto-aim. `ControlsHelp.TOUCH_HINT` is now "Move: left stick, shoot: right stick" + "Super: the button above it" (two lines, so the hint still clears the countdown on a phone in landscape). Headless runs cannot take a screenshot: layout is checked by `test_screen_sizes_super` (five sizes, arena and match: inside, clear of both sticks, Back, FPS label, match HUD labels and hint, ≥ 44 px on screen). `super_button` 7/7, `screen_sizes_super` 1/1, `screen_sizes_match` 4/4, `controls_hint` 5/5, `controls_help` 6/6, `arena` 54/54, `super_blast` 14/14, `touch_joystick` 6/6, lint OK · 3.10 M · CHF 0.67

---

## Step 7 — Bots charge and use Supers

### Goal
Bots charge their Super by hitting, use it on their target, and become Hypercharged after 2 Supers except on Easy (S4).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/bot_brain.gd` (D11): `think` adds `"super"` (a target in `Combat.SHOT_RANGE` and its reaction time over); `scenes/match_arena.gd`: `_add_to_match` gives each bot a meter with `can_hyper = level["hyper"]` and the Super bar (`show_super_bar()`), `_drive_bot` calls `use_super(bot, aim)` when `choice["super"]` and the meter is full; the player's `HYPERCHARGE` hack never reaches a bot's meter.
- [x] `tests/test_bot_brain.gd`: `"super"` is true with a target in range after the reaction and false without a target, out of range or while reacting; `tests/test_match_super.gd`: a bot hit-for-hit fills its meter (5 hits on the player), a bot with a full meter fires 5 Super shots at the player in range (through a wall) and its meter empties, a bot's Hypercharge after 2 Supers on medium and hard but never on easy, bots' shots charge the bots, the player's hack leaves the bots' gain at 1, the Super bar shows over a bot.
- [x] Check: `tools\test.ps1 -Select bot_brain`, `-Select match_super`, `-Select match` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 11:31

**Done (2026-11-27 · ~15 min · Claude Sonnet 5.5)** — `BotBrain.think` returns `"super"` (a target in range and the reaction over, like `aim`); `MatchArena` gives each bot `meter.can_hyper = level["hyper"]` and a Super bar, and `_drive_bot` spends a full meter with `use_super` before it would shoot normally; the player's hack is set only on the player's meter in `Arena._ready`, so bots keep gain 1. The bot test does not put a wall in the way (the blast's wall rule is in `test_super_blast`); the 5-hit fill is checked at 4 hits plus refusal. Broad `-Select match` was not run (it can hang): the match scripts were run by name. `bot_brain` 18/18, `match_super` 6/6, `match_arena` 10/10, `match_hud` 6/6, `test_match.gd` 10/10, `match_trophies` 10/10, `match_overtime` 29/29, `match_options` 8/8, `match_credits_power` 12/12, `match_settings` 11/11, lint OK · 2.06 M · CHF 0.61

---

## Step 8 — Final check, README, architecture and vocabulary

### Goal
What worked before still works, and the documents, the hack table and the Info page describe the Super, the Hypercharge and the `HYPERCHARGE` code (S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md`: the controls (E, right mouse button, the touch button), a short section "Super and Hypercharge" (5 hits, the blast, 2 Supers and the 5 s Hypercharge, the bots, Training), the hack table (`HYPERCHARGE`, "Hypercharge", every Super a Hypercharge and 3× charge), "How long a code lasts" (now three 3-day codes) and the reset text, and `-Select` names of the new tests.
- [x] `hack_star_godot/docs/architecture.md`: *Screens* (`arena.tscn` and `match.tscn`: the Super button and the bar over the fighter; `shot.gd`'s new fields and `hit_target`; `fighter.tscn`: the meter, glow and bar; `ui/super_button`), *Input* (the `super` action, auto-aim, the mouse still has no cursor aim), *Game rules* (`SuperMeter`, `MatchSettings` numbers, `Hacks` `HYPERCHARGE`, `BotBrain` `"super"`), *Physics layers* (a shot may leave out the world layer), *Server, hack codes and rooms* (`hypercharge` is known now, `creator` is not), *Tests* and the "Spec order" mark.
- [x] Info: `Vocabulary` — "Super" and "Hypercharge" say what they do now and the hack code `HYPERCHARGE` is named (the "Hack code" or "Hypercharge" meaning); `ControlsHelp.how_to_play()` gets a "Super and Hypercharge" section with the numbers read from `MatchSettings` (hits, shots, seconds, percent), and the "Hack codes" section may name it; `test_vocabulary.gd` and `test_controls_help.gd` are extended.
- [x] `hack_star_godot/.specs/features/README.md`: this spec's row is `implemented`.
- [x] Check: the whole `hack_star_godot\tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass; the web build's right mouse button (no browser context menu) is noted if it can be looked at, else listed in the Notes.

### Notes
Started: 2026-11-27 11:46

**Done (2026-11-27 · ~7 min · Claude Sonnet 5.5)** — README (controls with E, right mouse button and the touch button; a "Super and Hypercharge" section; the hack table with `HYPERCHARGE`; "How long a code lasts" with three 3-day codes; bots; the intro and the outdated "planned — spec 12" text), `docs/architecture.md` (Screens, Input, Game rules with `SuperMeter`, `MatchSettings`, `Hacks`, `BotBrain`, Physics layers, Server, Tests, Spec order) and the Info texts (`Vocabulary` "Super" and "Hypercharge" with the code, `ControlsHelp` "Super and Hypercharge" section with numbers from `MatchSettings` and the code in "Hack codes") are updated; `test_controls_help` (8 sections, new Super test) and `test_vocabulary` extended. Right mouse button on the web: the engine's `index.js` has its `contextmenu` handler, but the build was not opened in a browser (no browser in this run), so the missing browser menu is left for the author's play-test. Full `test.ps1` 917/917 (108 scripts, 236 s), `lint.ps1` OK, `export_web.ps1` OK · 3.61 M · CHF 0.75

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| A different Super per fighter type (Svelte's ring, dash, piercing shot, lob) | S2 says the Super is the same fan until fighter types exist | 13 |
| Aiming the Super (and shots) with the mouse cursor | The mouse does not shoot (spec 16 D12); the right mouse button uses Space's auto-aim | none |
| A Super button on computers | S2 asks for it on touch screens; keys and mouse work on a computer | none |
| The `CREATOR` hack | Only `HYPERCHARGE` is in this spec; `Hacks` keeps `creator` unknown | 15 / 17 |
| Sounds and music for the Super | The game has no sound effects yet | none |
| Translations of the new texts | The game has no languages yet | 15 |
| Super and Hypercharge in rooms with friends | Rooms do not exist yet | 14 |
| Saving the meters between matches | The Super is a per-match meter (D5) | none |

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
