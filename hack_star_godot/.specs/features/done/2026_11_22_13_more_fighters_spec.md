# More Fighters Spec

> **Author:** Martin Nordio and Mattia Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_12_more_fighters_spec.md](../../../../.specs/features/done/2026_11_12_more_fighters_spec.md) (#10)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_12_more_fighters_spec.md (requirements only) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 6.19 M (207 k in · 5.92 M cached · 64 k out) | CHF 1.46 (175 credits) | Part 2 written (sub-agent `p13-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.34 M (88 k in · 2.22 M cached · 31 k out) | CHF 0.63 (75 credits) | Step 1 done (sub-agent `s13-step1` from 12:02) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.05 M (52 k in · 978 k cached · 16 k out) | CHF 0.32 (39 credits) | Step 2 done (sub-agent `s13-step2` from 12:07) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.28 M (137 k in · 5.10 M cached · 39 k out) | CHF 1.04 (124 credits) | Step 3 done (sub-agent `s13-step3` from 12:10) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.11 M (91 k in · 3.00 M cached · 27 k out) | CHF 0.67 (80 credits) | Step 4 done (sub-agent `s13-step4` from 12:26) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.12 M (65 k in · 2.03 M cached · 24 k out) | CHF 0.50 (60 credits) | Step 5 done (sub-agent `s13-step5` from 12:34) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 12.34 M (793 k in · 11.49 M cached · 59 k out) | CHF 3.12 (372 credits) | Step 6 done (sub-agent `s13-step6` from 12:39) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.95 M (73 k in · 1.86 M cached · 20 k out) | CHF 0.48 (57 credits) | Step 7 done (sub-agent `s13-step7` from 13:47) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.64 M (71 k in · 1.55 M cached · 18 k out) | CHF 0.43 (52 credits) | Step 8 done (sub-agent `s13-step8` from 13:54) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 14.68 M (941 k in · 13.67 M cached · 78 k out) | CHF 3.77 (450 credits) | Step 9 done (sub-agent `s13-step9` from 14:01) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 8.13 M (141 k in · 7.95 M cached · 40 k out) | CHF 1.30 (155 credits) | Step 10 done (sub-agent `s13-step10` from 11:31) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |
---

## Cost summary

This feature used 58.83 M tokens, CHF 13.72 (1639 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Sonnet 5.5 | included in 02 | included in 02 | 0 % |
| plan | Claude Sonnet 5.5 | 6.19 M | CHF 1.46 (175 credits) | 9.2 % |
| implementation | Claude Sonnet 5.5 | 52.64 M | CHF 12.26 (1464 credits) | 77.1 % |
| review | N/A | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A |
| **Total** | | **58.83 M** | **CHF 13.72 (1639 credits)** | **86.3 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | 2.34 M | CHF 0.63 (75 credits) | 3.9 % |
| Step 2 | Claude Sonnet 5.5 | 1.05 M | CHF 0.32 (39 credits) | 2.1 % |
| Step 3 | Claude Sonnet 5.5 | 5.28 M | CHF 1.04 (124 credits) | 6.5 % |
| Step 4 | Claude Sonnet 5.5 | 3.11 M | CHF 0.67 (80 credits) | 4.2 % |
| Step 5 | Claude Sonnet 5.5 | 2.12 M | CHF 0.50 (60 credits) | 3.2 % |
| Step 6 | Claude Sonnet 5.5 | 12.34 M | CHF 3.12 (372 credits) | 19.6 % |
| Step 7 | Claude Sonnet 5.5 | 1.95 M | CHF 0.48 (57 credits) | 3.0 % |
| Step 8 | Claude Sonnet 5.5 | 1.64 M | CHF 0.43 (52 credits) | 2.7 % |
| Step 9 | Claude Sonnet 5.5 | 14.68 M | CHF 3.77 (450 credits) | 23.7 % |
| Step 10 | Claude Sonnet 5.5 | 8.13 M | CHF 1.30 (155 credits) | 8.2 % |
| CLOSE | Claude Sonnet 5.5 | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A |
| **Total implementation** | | **52.64 M** | **CHF 12.26 (1464 credits)** | **77.1 %** |

# Part 1 · Requirements

## Context

Mattia asked to "add more figures". Today there are 6 fighters that all fight the same way, so
the only difference is their look. This spec adds **4 new fighters** and gives every fighter its
own way of attacking, so choosing, unlocking and upgrading a fighter really matters. It is F9 in
the [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md).

**Already in the repository** (reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_12_more_fighters_spec.md) (#10).
- [Basic UI spec](2026_11_21_04_basic_ui_spec.md) — the 6 fighters (Blaze, Rocko, Turbo, Frosty,
  Luna, Pixel) with rarity and skins, their 3D looks and portraits.
- [First match spec](2026_11_21_07_first_match_spec.md) — match rules (one kind of shot for
  everyone) and bots; [unlock and upgrade spec](2026_11_22_09_unlock_and_upgrade_spec.md) —
  unlock prices by rarity and the power level numbers; [skins shop spec](2026_11_22_10_skins_shop_spec.md)
  — the Shop (skins by rarity).
- [Super and hypercharge spec](2026_11_22_12_super_and_hypercharge_spec.md) — the Super blast
  every fighter has so far.
- [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) — the Godot
  architecture document `hack_star_godot/docs/architecture.md` (where the parts are) and how
  to run the game (S12–S14).

**New:**
- 4 fighters with their own 3D look and at least one extra skin each.
- Fighter types: health, speed, range and attack differ per fighter.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and Mattia's answers |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–12) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.
- **S1 — 10 fighters:** The game has 10 fighters: the 6 of today and 4 new ones with original
  names and looks (no Supercell names or art), covering the rarities Rare to Legendary.
- **S2 — New skins:** Each new fighter has its Default skin and at least one Epic, Mythic or
  Legendary skin, sold in the Shop like the others.
- **S3 — Fighter types:** Each fighter has a type shown on its card and screen, with its own
  numbers: **Tank** (more health, short range), **Sharpshooter** (long range, less health),
  **Speedy** (fast), **Thrower** (shots fly over walls), **Spreader** (several shots in a fan).
- **S4 — Different attacks:** Fighters attack the way their type says, in matches and in
  Training, also when bots play them. Each type also gets its own Super (today every fighter
  has the same Super blast from the
  [super and hypercharge spec](2026_11_22_12_super_and_hypercharge_spec.md)).
- **S5 — Fair:** No type wins clearly more often than the others: in a test of many bot-only
  matches with one fighter of each of the 5 types at the same power level, every type wins
  between 10% and 30% of the matches that have a winner (a fair share is 20%).
- **S6 — Bots use them:** Bots pick from all 10 fighters.
- **S7 — Unlock:** New fighters start locked and are unlocked with credits at their rarity price;
  `OPENSESAME` unlocks them too. Saved progress keeps working.
- **S8 — Screens:** Fighter list, fighter screen, home, Shop and gallery show the new fighters
  on desktop, iPad and phone.
- ~~**S9 — Documentation:** README (fighter list and types), `docs/architecture.md` and the Info
  vocabulary ("Tank", "Sharpshooter", "Thrower") are updated.~~ (replaced for the Godot game by
  S10: it names the documents of the Python + Svelte game)
- **S10 — Documentation (Godot):** `hack_star_godot/README.md` (fighter list and types),
  `hack_star_godot/docs/architecture.md` and the Info vocabulary ("Tank", "Sharpshooter",
  "Thrower") are updated.

### Open questions

- **Q1 (Mattia):** Names or ideas for the new fighters? Until he answers, the game invents them
  (Coco, Sparky, Sir Clank, Kira — see D2); renaming later is a one-line change per fighter.

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** The game has 4 new fighters (Coco, Sparky, Kira, Sir Clank), drawn in code with their own skins, so there are 10 catalogue fighters (15 cards with the extra ones) and 12 Shop skins. Every fighter has a type — Tank, Sharpshooter, Speedy, Thrower or Spreader — shown on the card and the fighter screen, with its own health, damage, speed and reload factors, its own normal attack and its own Super (shockwave ring, piercing beam, bomb, dash, or the blast), in Training, matches and for bots. A bot-only simulation (`BotMatchSim`) runs 100 matches in about 4 s and a fairness test checks that no type wins too little or too much.
**Differs from the plan:** The type numbers in `FighterTypes` were tuned after the first fairness run (Tank won 5%, Sharpshooter 34%). `fighter_model.gd` was too tight, so the sparkles moved to `scenes/legendary_sparkles.gd`. A Shop column layout bug found in Step 3 was fixed in `scenes/shop.gd`. On a phone held sideways the type joins the rarity line (D13 fallback). A Spreader's three pellets charge by share, so they can give 1.38 hits. Several older tests were adapted. Step 10's Done line is dated 2026-11-29. The looks, screens and aim line were checked by structure and layout only (headless runs cannot render).
**Files:** `scenes/shapes/*` (`shape_fighters.gd`, `kira_model.gd`, `clank_model.gd`, Coco and Sparky models), `scenes/legendary_sparkles.gd`, `game/fighter_types.gd`, `game/attacks.gd`, `game/ballistics.gd`, `game/bot_match_sim.gd`, `game/combat.gd`, `game/economy.gd`, `game/bot_brain.gd`, `game/super_meter.gd`, `game/fighters.gd`, `scenes/shot.gd`, `scenes/fighter.gd`, `scenes/arena.gd`, `scenes/match_arena.gd`, `scenes/shop.gd`, the card and fighter screen, `Vocabulary`, `ControlsHelp`, README, `docs/architecture.md`, and the new tests (`test_new_fighters`, `test_attacks`, `test_arena_types`, `test_super_types`, `test_super_dash`, `test_bot_match_sim`, `test_type_fairness`, …). Left to the author: look at the four new fighters and their skins, and play-test the type attacks and Supers by eye.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Shape fighter registry and the looks of Coco and Sparky | ✅ Done | [→ Step 1](#step-1--shape-fighter-registry-and-the-looks-of-coco-and-sparky) |
| **2** | The looks of Kira and Sir Clank | ✅ Done | [→ Step 2](#step-2--the-looks-of-kira-and-sir-clank) |
| **3** | The four new fighters join the game | ✅ Done | [→ Step 3](#step-3--the-four-new-fighters-join-the-game) |
| **4** | Fighter types with their numbers on the card and screen | ✅ Done | [→ Step 4](#step-4--fighter-types-with-their-numbers-on-the-card-and-screen) |
| **5** | Attack rules without a scene | ✅ Done | [→ Step 5](#step-5--attack-rules-without-a-scene) |
| **6** | Normal attacks by type in Training, matches and bots | ✅ Done | [→ Step 6](#step-6--normal-attacks-by-type-in-training-matches-and-bots) |
| **7** | Supers by type: shockwave, beam and bomb | ✅ Done | [→ Step 7](#step-7--supers-by-type-shockwave-beam-and-bomb) |
| **8** | The dash Super of the Speedy type | ✅ Done | [→ Step 8](#step-8--the-dash-super-of-the-speedy-type) |
| **9** | Bot-only simulation and the fairness test | ✅ Done | [→ Step 9](#step-9--bot-only-simulation-and-the-fairness-test) |
| **10** | Final check, README, architecture and vocabulary | ✅ Done | [→ Step 10](#step-10--final-check-readme-architecture-and-vocabulary) |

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
| D1 | **S0 check done.** Every statement fits the Godot game as built (specs 01–12 and 16), and none is revised. What is already there: the catalogue `Fighters` with rarity and skins, the 3D looks built in code by `FighterModel` (`LOOKS` for the six, `DrawnFighters` and `CutoutFighters` for the extra fighters), the Shop (`Shop.skins()` lists every non-default skin of the catalogue, so new skins join it by themselves), unlock prices by rarity (`Economy.UNLOCK_PRICES`), `OPENSESAME` (`Hacks.is_fighter_unlocked`), the bots' pool (`MatchArena._bot_fighter_ids` shuffles `Fighters.ids()`), one kind of shot for everybody (`Arena.fire_from`, `Combat.SHOT_RANGE`, `SHOT_SPEED`, `COOLDOWN`), one Super for everybody (`Arena.use_super`, the fan of big shots of spec 12) and `Shot` with `through_walls`, `max_range` and `size_scale`. What is new: the types, the attacks and Supers by type, the four fighters and the fairness test. Three points the plan handles without changing Part 1: (a) **S1** and **S6** say "10 fighters" but the catalogue already has 11 entries (D3); (b) **S8** names a "gallery", which the Godot game does not have (it is a screen of the Python + Svelte game; the Godot places that show fighters are the fighter list, the fighter screen, home and the Shop, so those are what Step 3 and Step 4 check); (c) **S4** says each type gets its own Super, and the Spreader's is the existing blast (D11), so spec 12's tests stay valid. Nothing else of Part 1 needs a new `REQUIREMENTS:` run. | The plan stage's first check. |
| D2 | **Names (Q1, default until Mattia answers):** the Svelte game's invented names: **Coco** (Rare, `coco`, a cheeky monkey who throws coconuts), **Sparky** (Super Rare, `sparky`, a robot dog full of electricity), **Sir Clank** (Epic, `clank`, a little knight in big armour) and **Kira** (Legendary, `kira`, a ninja archer who never misses). Skins as in the Svelte catalogue: Coco **Pirate** (Epic), Sparky **Gold** (Mythic), Sir Clank **Dragon Knight** (Legendary), Kira **Sakura** (Legendary). Renaming is one `name` per row (the ids stay). | Q1; the Svelte catalogue (`server/src/hack_star_server/fighters.py`) already has them, so the two games match; they cover Rare to Legendary (S1) and each has an Epic, Mythic or Legendary skin (S2). The other Svelte skins (Rare and Super Rare ones, three more per fighter) are deferred. |
| D3 | **"10 fighters" in a catalogue of 15.** The ten fighters of S1 are the 6 originals plus the 4 new ones; they are the first ten rows of `Fighters.LIST` (the new four go right after Pixel). The 5 extra fighters of spec 09 (Beatbolt, Flarekid, Echo, MagMax, Beatbolt2) stay as they are, after them, so the game has **15** catalogue entries. Every entry has a type: the ten have their own (`"type"` in the row), the five take the type, and with it the attack and the Super, of the fighter they `plays_like` (`FighterTypes.of_fighter` follows it): Beatbolt, Echo and Beatbolt2 are Sharpshooters (like Luna), Flarekid a Spreader (like Blaze), MagMax a Tank (like Rocko). **Bots pick from all 15** (S6: "all 10 fighters" holds, the 5 extras are in the pool already). The fairness test (S5) counts types, not fighters. A new catalogue flag `"shapes": true` marks the four (like `"drawn"` and `"cutout"`: it says which registry builds the look). | Part 1 stays unchanged. Inserting after Pixel keeps the tests that read the first six rows and the ones that read "after MagMax" valid, and `plays_like` was already the author's way to say "plays like". |
| D4 | **The four new rows:** `unlocked: false` (S7); rarities Rare, Super Rare, Epic, Legendary, so unlock prices are the existing ones (160, 430, 925, 3800 by `Economy.unlock_price`); `SampleProgress` gives them 0 trophies and power level 1 (like Frosty, Luna, Pixel); one Default skin and the skin of D2 each (Shop: 8 → 12 skins; price by rarity as the others: 300, 600, 1500). Old saved progress has no entry for them: `SaveData` leaves unknown ids out and the game fills missing ones from the sample progress, so an old save loads with the four locked, 0 trophies, power 1 and Default skins. **No new save version, no migration code** (version stays 3). | S1, S2, S7. The same way the extra fighters of spec 09 joined; a test proves it with an old save. |
| D5 | **Looks: a new registry `ShapeFighters` (`scenes/shapes/shape_fighters.gd`), one file per fighter (`coco_model.gd`, `sparky_model.gd`, `clank_model.gd`, `kira_model.gd`) with `LOOKS` per skin, `IDEA_PARTS` and a static `build(model, look)`, exactly the shape of `DrawnFighters` and `scenes/drawn/`.** `FighterModel.setup` asks it after `DrawnFighters` and `CutoutFighters`; a look with a `halo` colour gets the shared `_legendary_glow` after its build (the Legendary skins of the six already have `halo`), so the new Legendary skins glow like the others. Everything is built from primitive meshes with `ToonMaterials`; the looks are original (a monkey, a robot dog, a knight and a ninja are generic ideas; no Supercell name, shape or art, no imported file, no new licence, so `LICENSES.md` gets no line). | `fighter_model.gd` has 991 of gdlint's 1000 lines (`max-file-lines`), and `test_drawn_fighter.gd` asserts `FighterModel.LOOKS` still holds exactly the six originals; a registry also keeps one fighter = one file, as `docs/drawing_to_fighter.md` describes. Everything that shows a fighter (stage, pictures, cards, home, Shop, arena) already goes through `FighterModel.setup`, so nothing else changes. If the few lines of dispatch do not fit under 1000 lines, Step 1 first moves `_legendary_glow` and `_sparkles` into a helper script. |
| D6 | **The types and their numbers: a pure script `game/fighter_types.gd` (`FighterTypes`, constants like `Economy`).** Ids `tank`, `sharpshooter`, `speedy`, `thrower`, `spreader`; per type: `name`, a one-line `about`, `health`, `damage`, `speed` and `reload` factors, the attack (`range`, `shot_speed`, `size`, `count`, `spread`, `share` of the damage per shot, `lob`, `blast`) and the Super (`super`, its name, `super_reach`). The start numbers are the Svelte game's (`ui/src/lib/game/types.ts`, same units: metres, 9 m normal range, 16 m/s shot speed): Tank 1.2 health, 0.95 damage, 0.92 speed, 1.05 reload, range 5.5, big shots, Super shockwave; Sharpshooter 0.75 / 1.05 / 1 / 1.4, range 12.5, shot speed 22, Super beam; Speedy 0.9 / 0.8 / 1.25 / 0.8, range 8, shot speed 18, Super dash; Thrower 0.75 / 1 / 0.95 / 1.5, range 9, shot speed 11, lobbed with blast 1.4, Super bomb; Spreader 1 / 1 / 1 / 1.1, range 7.5, 3 shots 0.2 rad apart with 0.46 of the damage each, Super blast. The mapping of the ten: Blaze and Pixel Spreaders, Rocko and Sir Clank Tanks, Turbo and Sparky Speedy, Frosty and Coco Throwers, Luna and Kira Sharpshooters (the Svelte game's). An unknown fighter or "" is **Basic**: every factor 1 and the old plain shot (what tests and old code get). `FighterTypes.of_fighter(fighter_id)`, `numbers(type_id)`, `name_of`, `about`. `Economy.stats(level, type_id = "")` multiplies health and damage by the type's factors. The numbers are the knobs of the fairness test (D14). | S3; one place for the numbers (the project's rule: constants in a pure script with tests, as `Economy.UNLOCK_PRICES` and `Shop.PRICES`); the Svelte numbers were already tuned for the same match rules (3200 health, 480 damage, 0.35 s reload). `MatchSettings` keeps the numbers of a match; type numbers are per type. |
| D7 | **A shot is described by a plain dictionary made by a pure script `game/attacks.gd` (`Attacks`):** `{direction: Vector2, damage, range, speed, size, through_walls, pierce, blast, charge}`. `Attacks.normal(type_id, aim, damage)` gives one shot (most types), a fan of `count` shots (Spreader; the damage is split by `share`) or a lobbed shot with a `blast` radius (Thrower); `Attacks.super_shots(type_id, hyper, aim, damage, settings)` the shots of the type's Super; `Attacks.cooldown(type_id, base)` is `base × reload`. The scene only turns each dictionary into a `Shot`. `Combat.in_blast(center, radius, points)` says who stands in an explosion. `charge` is the share of a Super hit that a shot gives the shooter's meter (1 for one shot, `share` for a pellet, 0 for a Super shot): `SuperMeter.register_hit(share = 1.0)`. | S3, S4. The rules stay testable without a scene, scenes hold none; the Spreader's three pellets then fill the Super like one shot of full damage (the Svelte rule "by damage, not by pellets"). |
| D8 | **Thrower: "shots fly over walls".** A Thrower's normal shot is a `Shot` with `through_walls` (the ray's mask is `Shot.THROUGH_WALLS_MASK`, so walls and rocks do not stop it, but it still stops at the first fighter or dummy on its way — it does not fly over fighters), with a `blast` radius of 1.4 m: where it ends (on a fighter, a dummy, or at its range) it hurts every other fighter and dummy in the radius (`Combat.in_blast`), the shooter excepted. The direct hit takes the full damage by the ray as now, the others in the radius the same damage once. | S3 ("shots fly over walls"); reuses what spec 12 built (`through_walls`), with no height or arc physics. A bot aiming at a target behind a rock hits it. |
| D9 | **`Shot` grows by public variables set before `launch`, the way spec 12 D6 did** (`speed`, `pierce`, `blast_radius`, `blast_by`): the defaults give the old shot exactly, so the Super tests and the plain shot stay valid. `pierce` means the ray goes on after a fighter or dummy it hits (the beam hits each once); `speed` replaces the constant `Combat.SHOT_SPEED` in the shot's step. | S4; spec 12's way of changing a shot without a new class. |
| D10 | **Fighters carry their type: `Fighter.set_type(type_id)`** stores it, sets `speed_per_second` (5.0 × the type's `speed`) and gives `attack_range()` and `type_id` to the arena and the screens. The arena sets it for the player (`Arena._ready`, from `GameState.selected_fighter`) and `MatchArena` for each bot, **before** the level's speed factor, and `MatchArena._add_to_match` takes `Economy.stats(power, type_id)`. In Training the player's damage and speed follow the type (there is no health bar there). The aim help (nearest target, aim line) and the bots use the fighter's range, not `Combat.SHOT_RANGE`. A fighter without a type (`""`) behaves as before. | S4. |
| D11 | **Supers by type** (Svelte numbers; `FighterTypes.SUPERS`, per kind; the blast keeps its numbers in `MatchSettings`): **blast** (Spreader; unchanged, spec 12's); **shockwave** (Tank): a ring of 16 shots (24 hypercharged) in every direction, range 5.5 (7), speed 14, through walls, 1.6 × damage; **beam** (Sharpshooter): one piercing shot, range 15, speed 30, size 0.6 (0.9), through walls and through every fighter on its way, 2.4 × damage; **bomb** (Thrower): one big lobbed shot, range 10, speed 12, blast radius 3 (4), 2.2 × damage, through walls like the normal Thrower shot (D8); **dash** (Speedy): the fighter rushes forward at 20 m/s for 0.3 s (0.45), cannot be steered or fire meanwhile, and hurts each fighter or dummy it touches once for 2.2 × damage. `Arena.use_super` becomes generic over `Attacks.super_shots`; the dash is a small state of `Fighter` (`start_dash`, moved in `_physics_process`, contact by `Combat.dash_contact`). Super shots never charge the meter (as now); bots use their Super when the target is within `super_reach`. | S4. The Super of each type is the Svelte game's, so a child sees the same in both games; keeping the blast for the Spreader keeps spec 12's tests and texts valid. |
| D12 | **Bots (S4, S6):** `BotBrain.think(now, me, opponents, level, attack_range = Combat.SHOT_RANGE, super_reach = -1.0)`: the chase, back-off and aim distances use `attack_range` (chase beyond 0.65 of it, back off under `min(3, 0.4 × range)`, shoot within it), and `"super"` is true only within `super_reach` (the range when it is negative); the defaults give today's behaviour, so its tests stay valid. A bot's cooldown is `Attacks.cooldown(type, Combat.COOLDOWN) × level["cooldown"]`. Bots use the Default skin as now. | S4, S6; the Svelte `Bots` does the same with the type's range and `superReach`. |
| D13 | **The type on the screens (S3):** the fighter card gets a `TypeLabel` under the rarity (the type's name, in a calm colour), and the fighter screen a `TypeLabel` beside the rarity and one line of what the type does (`FighterTypes.about`, for example "Short range, a lot of health"); the screen's health and damage chips show `Economy.stats(level, type_id)`. If the extra line does not fit a phone held sideways (the details column is tight, spec 10 D12), the type goes into the rarity's row and the line into the Info page only. No icon is added (text only). | S3, S8. The five sizes are checked with the 44 px / 14 px minimum. |
| D14 | **S5, the fairness check is a deterministic headless simulation without scenes:** `game/ballistics.gd` (`Ballistics`: segment against rectangle and against circle, pure) and `game/bot_match_sim.gd` (`BotMatchSim`) run a whole bot-only match with the same pure rules as the game — `BotBrain` (one per fighter, a seeded `RandomNumberGenerator`), `Attacks`, `FighterTypes`, `Economy.stats`, `SuperMeter`, `Combat.heal`, `Movement`, `ArenaLayout` (rocks, bushes, start points) and `MatchSettings` (match and overtime seconds, healing, hits to Super) — with a fixed step of 1/20 s and its own movement, shot flight, blast and dash. The scene game and the simulation share every rule; only movement, flight and contact exist twice (a short, tested piece). The test `tests/test_type_fairness.gd` runs **100 matches** of 5 fighters, one of each type, at power level 5 (`MatchSettings.BOT_POWER`), Hard bots, in the canyon, with the starts rotated each match, fixed seed 7 and cover removed at overtime like the game (`ArenaLayout.use` restores it), and asserts: at least 75% of the matches have a winner (the last fighter standing), and **every type wins between 10% and 30% of those**. It is run with `hack_star_godot\tools\test.ps1 -Select type_fairness`; the target is about a minute headless (Step 9 measures it and writes the time in its Notes and in the README). **If it fails**, the numbers to tune are in `FighterTypes` only (health, damage, reload, range, speed, a Super's damage or reach), changed in small steps of 5% for the type that is too strong or too weak and re-run; the limits, the seed and the number of matches are never changed to make it pass. | S5. A real-time match in a scene would take 100 × minutes and would depend on frame timing; the simulation is the same idea as the Svelte `tournament()` (`ui/src/lib/game/tournament.ts`) with the Godot rules. |
| D15 | **Tests that fire a normal shot with the default fighter (Blaze, now a Spreader) or Rocko (a Tank)** — `test_fighter_health`, `test_arena_*`, `test_match_*`, `test_shot*`, `test_super_blast`, `test_combat` and others — would count one shot of 480 damage over 9 m. Step 6 sets such a fighter to the Basic type (`fighter.set_type("")`) in the tests that want the plain shot, and keeps the type-specific checks in new files; the Super tests that use Blaze stay as they are (blast). | S4; the plain shot is still the rule for a fighter without a type (D10). |
| D16 | **Documents and words (S10):** the Info vocabulary gets **Tank**, **Sharpshooter** and **Thrower** (and its "Super" word says that every type has its own); `ControlsHelp.how_to_play()` gets a "Fighter types" section (the five types, numbers read from `FighterTypes`) and the "Super and Hypercharge" text names the Supers by type; README (fighter list and types, how to run the fairness test) and `docs/architecture.md` (the registry, the type and attack scripts, the simulation, the tests and the Spec order mark). New visible text is English in the scene (spec 15 adds languages). | S10; `architecture.md` *Languages*. |
| D17 | **Limits that shape the plan:** `GameState` is at gdlint's 20 public methods, so no new `GameState` method is planned (types are pure and read by id); `FighterModel` is at 991 lines (D5); `test_screen_sizes.gd` and `test_home.gd` are at the test-method limit, so screen checks go into new files; a broad `-Select screen` can hang, so the checks name their scripts. | Earlier Steps' facts. |

---

## Step 1 — Shape fighter registry and the looks of Coco and Sparky

### Goal
`FighterModel` can build Coco and Sparky with their skins from a new registry, without the catalogue knowing them yet (S1, S2: the looks).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/shapes/shape_fighters.gd` (`ShapeFighters`, `extends RefCounted`, like `DrawnFighters`, D5): `MODELS` (id → preloaded look script), `has`, `looks`, `idea_parts`, `build`. `FighterModel.setup` uses it after `DrawnFighters` and `CutoutFighters` (the id counts as known, `LOOKS` of the six is not touched) and adds `_legendary_glow(look["halo"])` after a build whose look has `halo`. Keep `fighter_model.gd` at most 1000 lines (it has 991): if the dispatch does not fit, first move `_legendary_glow` and `_sparkles` to a helper script.
- [x] `scenes/shapes/coco_model.gd`: Coco the monkey, from primitive meshes with the building blocks of `FighterModel` (`part`, `group`, `eyes`, `flicker`) and `ToonMaterials`: `LOOKS` with `default` (brown fur, tan face and belly, a coconut in the raised hand) and `pirate` (Epic: red bandana, eye patch, striped top; a different `main` colour), `IDEA_PARTS` `["Ears", "Tail", "Coconut"]`, `build(model, look)`; original look, nothing imported.
- [x] `scenes/shapes/sparky_model.gd`: Sparky the robot dog: `LOOKS` with `default` (yellow and electric-blue plating, antenna ears) and `gold` (Mythic: gold plating with a glow), `IDEA_PARTS` `["Snout", "Tail", "Bolt"]` (a lightning-bolt tail that flickers with `flicker`), `build`.
- [x] `tests/test_shape_fighters.gd`: every look of every registry fighter builds (many parts), has its `IDEA_PARTS`, a skin changes the main colour by more than 0.1, no main colour is within 0.1 of any of the 11 existing fighters', setting up again replaces the previous fighter, the fighter turns see-through in a bush and solid again (as the drawn fighters' test), `FighterModel.LOOKS` still holds the six. The fighters are not in `Fighters.LIST` yet.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select shape_fighters`, `-Select fighter_model`, `-Select drawn_fighter` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 12:02

**Done (2026-11-27 · ~5 min · Claude Sonnet 5.5)** — `ShapeFighters` registry (`scenes/shapes/shape_fighters.gd`) with the looks of Coco (Default, Pirate) and Sparky (Default, Gold), asked by `FighterModel.setup` after `DrawnFighters` and `CutoutFighters` (a look with `halo` gets the shared Legendary glow); `fighter_model.gd` was too tight (991 lines), so `_sparkles` moved to `scenes/legendary_sparkles.gd` (`LegendarySparkles.build(material)`, now 971 lines). Tests run headless and cannot render, so the looks are checked by structure (parts, colours, see-through, animation), not by screenshots. `tools\test.ps1 -Select shape_fighters` (9), `-Select fighter_model` (16), `-Select drawn_fighter` (12) pass; `tools\lint.ps1` OK · 2.34 M · CHF 0.63

Add the `Done` line here when the Step is finished (see the protocol above).

---

## Step 2 — The looks of Kira and Sir Clank

### Goal
Kira and Sir Clank, with their skins (two of them Legendary with the glow), can be built by the registry (S1, S2: the looks).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/shapes/kira_model.gd`: Kira the ninja archer: `LOOKS` `default` (dark outfit, red scarf, a bow in one hand and arrows on the back) and `sakura` (Legendary: pink outfit with petals; it has a `halo` colour so the shared Legendary glow shows), `IDEA_PARTS` `["Hood", "Scarf", "Bow"]`, `build`.
- [x] `scenes/shapes/clank_model.gd`: Sir Clank the little knight in big armour: `LOOKS` `default` (steel-blue armour, a helmet with a visor and a plume, a shield and a sword) and `dragon` (Dragon Knight, Legendary: green and red armour with dragon horns, `halo`), `IDEA_PARTS` `["Helmet", "Shield", "Sword"]`, `build`. Register both in `ShapeFighters.MODELS`.
- [x] `tests/test_shape_fighters.gd` extended: the same checks for the two (parts, colours distinct from all other fighters' main colours, see-through), and **only the Legendary skins** (Sakura, Dragon Knight) have `LegendaryHalo` and `Sparkles`, the others (Pirate, Gold, the Defaults) have none, as `test_only_legendary_skins_glow` checks for the six.
- [x] Check: `tools\test.ps1 -Select shape_fighters`, `-Select fighter_model` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 12:07

**Done (2026-11-27 · ~3 min · Claude Sonnet 5.5)** — Looks of Kira (Default, Sakura) and Sir Clank (Default, Dragon Knight) in `scenes/shapes/kira_model.gd` and `clank_model.gd`, registered in `ShapeFighters.MODELS`; Sakura and Dragon Knight have a `halo` and get the shared Legendary glow. `test_shape_fighters.gd` already looped over the registry, so the new fighters got the parts, colour and see-through checks by themselves; its halo test became `test_only_legendary_skins_glow` (names the two Legendary skins). Tests run headless and cannot render, so the looks are checked by structure, not screenshots. `tools\test.ps1 -Select shape_fighters` (9), `-Select fighter_model` (16) pass; `tools\lint.ps1` OK · 1.05 M · CHF 0.32

---

## Step 3 — The four new fighters join the game

### Goal
Coco, Sparky, Sir Clank and Kira are in the catalogue: locked at the start, unlocked with credits at their rarity price or by `OPENSESAME`, with their skins in the Shop, in the bots' pool, kept out of old saves' way, and shown on the fighter list, fighter screen, home and Shop at the five sizes (S1, S2, S6, S7, S8).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Fighters.LIST`: four rows right after Pixel (D2, D3, D4) with `"shapes": true`, `"unlocked": false`, their idea text and skins; the class comment names the ten fighters and the flags; `SampleProgress`: 0 trophies and power level 1 for the four.
- [x] Adapt the tests that counted the old catalogue: `test_drawn_fighter.gd` (its three "originals" filters also skip `shapes`), `test_fighter_model.gd` (`_shape_fighters`, the built count, `IDEA_PARTS` of the six only and `ShapeFighters.idea_parts` for the four), `test_shop.gd`, `test_shop_screen.gd` and any Shop test that says 8 skins (12 now, in catalogue order), `test_fighter_list.gd` (15 cards), `test_sample_progress.gd` (counts follow the catalogue).
- [x] `tests/test_new_fighters.gd`: the first ten ids are the six and the four, names and rarities (Rare, Super Rare, Epic, Legendary), each has Default and one Epic, Mythic or Legendary skin (S2), all four start locked and cost their rarity's `Economy.unlock_price` (S7), a purchase unlocks one, `OPENSESAME` unlocks the four and their skins and resetting hacks locks them again, a version 3 file saved before this spec (no entry for the four) loads with them locked, 0 trophies, power 1, Default skins and the rest of its progress kept, a file that unlocked and chose one round-trips, and every new fighter can appear among a match's bots (S6: over seeded matches the pool covers all 15 ids).
- [x] `tests/test_new_fighters_screens.gd` (a new file, D17): the fighter list with 15 cards, the fighter screen of each new fighter (locked: **Unlock** with its price; its skin buttons with the lock and price), home with a new fighter chosen, and the Shop with 12 cards (the two Legendary new skins glow), each at the five sizes with the 44 px / 14 px minimum check, as `test_screen_sizes_super.gd` does.
- [x] Check: `tools\test.ps1 -Select fighters`, `-Select new_fighters`, `-Select shop`, `-Select fighter_list`, `-Select fighter_model`, `-Select drawn_fighter`, `-Select sample`, `-Select save`, `-Select hack_effects`, `-Select match_arena` and `tools\lint.ps1` pass (not the broad `-Select screen`).

### Notes
Started: 2026-11-27 12:10

**Done (2026-11-27 · ~15 min · Claude Sonnet 5.5)** — Coco, Sparky, Sir Clank and Kira are rows 7–10 of `Fighters.LIST` (`"shapes": true`, locked, Default + Pirate / Gold / Dragon Knight / Sakura) with 0 trophies and power 1 in `SampleProgress`; the Shop has 12 skins. Old tests adapted: the "originals" filters skip `shapes`, 15 cards, 12 Shop skins, and the tests that fix the day of the skin of the day moved their `START` 8 days on (2025-12-02, day 20424: 12 divides it, so the skin of the day is still Blaze Lava). A real layout bug surfaced and was fixed in `scenes/shop.gd`: the Shop's columns used a fixed 300 px per card, but the long "Unlock <fighter> first" and "Need N more C" texts make a card up to 354 px wide and the scroll bar took room, so the right column went off-screen; `_update_columns` now uses the widest card and keeps the bar's room (and runs after every refresh). New: `tests/test_new_fighters.gd` (9: catalogue, skins, locked start, prices, purchase, `OPENSESAME` and reset, an old version 3 save, round trip, bot pool of all 15 by seeded `_bot_fighter_ids`) and `tests/test_new_fighters_screens.gd` (4: list with 15 cards, locked fighter screen, home, Shop with 12 cards, at the five sizes with the 44 px / 14 px check). Tests run headless and cannot render, so the screens are checked by layout and state, not by screenshots. `tools\test.ps1 -Select` fighters (48), new_fighters (13 in two scripts), shop (45), skins (29), fighter_list (12), fighter_model (17), drawn_fighter (12), sample (3), save (60), hack_effects (6), match_arena (10), fighter_screen (37), hacks (11), game_state (67), mvp_flow, living_cards, `test_screen_sizes.gd` (19) pass; `tools\lint.ps1` OK · 5.28 M · CHF 1.04

---

## Step 4 — Fighter types with their numbers on the card and screen

### Goal
Every fighter has a type with its own numbers, shown on its card and fighter screen, and the screen's health and damage follow the type (S3).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/fighter_types.gd` (`FighterTypes`, D6): `IDS`, `TYPES` with the numbers, `BASIC`, `of_fighter(fighter_id)` (the row's `"type"`, else the type of its `plays_like`, else Basic), `numbers(type_id)`, `name_of`, `about`; a `"type"` on the ten catalogue rows (Blaze and Pixel `spreader`, Rocko and Clank `tank`, Turbo and Sparky `speedy`, Frosty and Coco `thrower`, Luna and Kira `sharpshooter`). The attack and Super numbers sit in the same table now, used by Step 5.
- [x] `Economy.stats(level, type_id = "")`: health and damage times the type's factors, rounded as now; the Basic type gives today's numbers.
- [x] `scenes/ui/fighter_card.tscn` / `.gd`: `TypeLabel` under the rarity; `fighter_screen.tscn` / `.gd`: `TypeLabel` beside the rarity and the one-line `about` (D13), the health and damage chips from `Economy.stats(level, type_id)`.
- [x] `tests/test_fighter_types.gd`: the five types and the numbers of D6 (Tank has more health and a short range, Sharpshooter a long range and less health, Speedy is faster, Thrower lobs, Spreader fires 3), all 15 catalogue entries resolve to one of the five, the ten have the mapping of D6, each of the 5 extras has the type of the fighter it plays like, an unknown id is Basic with every factor 1; `test_economy.gd` (stats with a type, Basic unchanged); `tests/test_fighter_type_screens.gd` (a new file): the card and the screen show each fighter's type name (the 15 of them), the chips follow the type, at the five sizes with the 44 px / 14 px check.
- [x] Check: `tools\test.ps1 -Select fighter_types`, `-Select economy`, `-Select fighter_type_screens`, `-Select fighter_list`, `-Select fighter_screen` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 12:26

**Done (2026-11-27 · ~9 min · Claude Sonnet 5.5)** — `FighterTypes` (`game/fighter_types.gd`: the five types and Basic with health / damage / speed / reload factors, attack, Super kind, name and reach, plus `SUPERS` numbers per kind for Step 5), a `"type"` on the ten catalogue rows, `Economy.stats(level, type_id = "")`, a `TypeLabel` on the card and on the fighter screen (health and damage chips follow the type). The screen's label reads "Tank · Short range, a lot of health" under the rarity; on a phone held sideways (wide and under 700 UI units high) there is no room for the extra line, so the type joins the rarity's line instead (D13 fallback; `COMPACT_HEIGHT` in `fighter_screen.gd`). Also repaired the Step 3 Done line, which a previous edit had glued to this Step's heading. Tests run headless and cannot render, so the screens are checked by layout and state (five sizes, 44 px / 14 px minimums), not screenshots. `tools\test.ps1 -Select` fighter_types (10), economy (19), fighter_type_screens (4), fighter_list (12), fighter_screen (37), new_fighters (13), `test_screen_sizes.gd` (19), living_cards (6), mvp_flow (1), `test_home` (24) pass; `tools\lint.ps1` OK · 3.11 M · CHF 0.67

---

## Step 5 — Attack rules without a scene

### Goal
The rules of every type's normal attack and Super exist as pure code with tests, and the bots' brain can use a range, before any scene uses them (S4).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/attacks.gd` (`Attacks`, D7, D11): `normal(type_id, aim, damage)` (one shot, a fan of 3 with the damage split by `share`, or a lobbed shot with its blast), `cooldown(type_id, base)`, `super_shots(type_id, hyper, aim, damage, settings)` for blast (as `Arena.use_super` builds it today, from `MatchSettings`), shockwave (16 / 24 shots around), beam and bomb, and `dash(type_id, hyper, damage)` giving `{seconds, speed, damage}` for the Speedy type; every shot a dictionary `{direction, damage, range, speed, size, through_walls, pierce, blast, charge}`; the Basic type gives the old plain shot.
- [x] `Combat.in_blast(center, radius, points)` (indices of the points within the radius) and `Combat.dash_contact(distance)` (the contact distance of a dash); `SuperMeter.register_hit(share = 1.0)` (the default keeps today's meter).
- [x] `BotBrain.think(…, attack_range = Combat.SHOT_RANGE, super_reach = -1.0)` (D12); the defaults keep today's behaviour.
- [x] Tests: `tests/test_attacks.gd` (each type's normal shots: counts, angles, damage split, range, speed, lob and blast, the Basic plain shot; the Supers: 5 blast shots as `MatchSettings.SUPER_SHOTS`, 16 and 24 shockwave shots all around, the beam's single piercing shot, the bomb's blast 3 and 4, the dash's seconds; `cooldown` times the reload), `test_combat.gd` (blast and dash contact), `test_super_meter.gd` (a share of a hit; the default one hit), `test_bot_brain.gd` (a long range makes it hold at a distance a short range would chase from, back-off by range, `"super"` only within the reach, defaults unchanged).
- [x] Check: `tools\test.ps1 -Select attacks`, `-Select combat`, `-Select super_meter`, `-Select bot_brain` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 12:34

**Done (2026-11-27 · ~5 min · Claude Sonnet 5.5)** — `Attacks` (`game/attacks.gd`: `normal`, `cooldown`, `super_shots` for blast / shockwave / beam / bomb, `dash`), `Combat.in_blast`, `Combat.dash_contact(distance)` (true within the new `DASH_CONTACT_DISTANCE`, 1 m) and `SuperMeter.register_hit(share = 1.0)`, `BotBrain.think` with `attack_range` and `super_reach` (back-off under `min(3, 0.4 × range)`; `"super"` needs an aim and the target within the reach). Notes for the next Steps: a pellet's `charge` is `share` (0.46), as D7 says, so three pellets that all hit give 1.38 hits; the shockwave shots have size 1 and the bomb the blast's `super_shot_size`; the dash and the shockwave/beam/bomb numbers come from `FighterTypes.SUPERS`. To stay under gdlint's 20 public methods `test_super_meter.gd` merged the two fan tests into one. No scene touched. `tools\test.ps1 -Select` test_attacks (17), test_combat (13), test_super_meter (19), test_bot_brain (20), test_super (41 in all) pass; `tools\lint.ps1` OK · 2.12 M · CHF 0.50

---

## Step 6 — Normal attacks by type in Training, matches and bots

### Goal
In Training and in matches every fighter, bots included, moves and attacks the way its type says: health, speed, reload, range, a fan, a lobbed shot over walls (S4, S6).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Shot` (D9): public `speed`, `pierce`, `blast_radius` and `blast_by`, set before `launch`, defaults give the old shot; the step uses `speed`; at its end a blast hurts the fighters and dummies in `Combat.in_blast` range once, the shooter excepted (`Fighter` joins the group `fighters`; dummies are already in `targets`).
- [x] `Fighter.set_type(type_id)`, `type_id`, `attack_range()` (D10) — the speed is set by it; `Arena._ready` sets the player's type and the Training damage; `Arena.fire_from` turns `Attacks.normal` into shots (each charging the meter by its `charge`), the cooldown is `Attacks.cooldown`; the aim help and the aim line use `attack_range()`; `MatchArena` sets each bot's type before the level's speed factor, takes `Economy.stats(power, type_id)` for everyone and gives `BotBrain.think` the bot's range and Super reach and `Attacks.cooldown` times the level's factor.
- [x] Adapt the tests listed in D15 so a fighter without a type keeps the plain shot (`fighter.set_type("")`); find them by running the scripts named in the check (and, when one still fails, the other `-Select` names that touch shooting: `fighter_health`, `arena`, `match`, `shot`, `super`, `combat`, `cutout`, `beatbolt`, `animated`, `projectile`, `mvp`, `settings_screen`, `camera_views`, `more_views`).
- [x] `tests/test_arena_types.gd` (new): in Training a Spreader (Blaze) fires 3 shots in a fan, a Sharpshooter's shot reaches farther than 9 m and a Tank's stops short of 6 m, a Speedy walks faster, a Thrower's shot passes a rock and hurts a dummy behind it with the blast also hurting a second dummy next to it, a Spreader's pellets together fill the Super like one hit, the reload follows the type; `tests/test_match_types.gd` (new): a match gives each fighter its type's health and speed (bots too), a bot Sharpshooter shoots from its long range and a bot Tank closes in, and the match still ends and stores its result.
- [x] Check: `tools\test.ps1 -Select arena_types`, `-Select match_types`, `-Select shot`, `-Select fighter_health`, `-Select arena`, `-Select match`, `-Select super`, `-Select combat`, `-Select cutout`, `-Select beatbolt`, `-Select animated`, `-Select mvp` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 12:39

**Done (2026-11-27 · ~65 min · Claude Sonnet 5.5)** — `Shot` got `speed`, `pierce` (the ray goes on after each body it hits, once), `blast_radius` and `blast_by`; `Fighter` joined the group `fighters` and got `set_type`, `type_id`, `attack_range()` and `WALK_SPEED`; `Arena` (player type and Training damage from the chosen fighter, `fire_from` turning `Attacks.normal` into shots with each pellet charging the meter by its share, cooldown by type, tap aim and aim line by `attack_range()`) and `MatchArena` (bots' type before the level's speed, `Economy.stats(power, type_id)`, `BotBrain.think` with the bot's range and Super reach, bot cooldown by type). Supers are untouched (Step 7): every type still fires the blast. Tests adapted with `set_type("")` where the plain shot is wanted: `test_arena` (also its own viewport arena), `_arena_dummies`, `_arena_effects`, `_arena_point_blank`, `_arena_space`, `test_controls_hint`, `test_match_arena`, `test_match_credits_power` (bot numbers now follow the bot's type; the test of "672 damage" became "the damage of its power level and type"), `test_match_super` (its bot's type is by chance), `test_super_blast`; `test_arena` now resets `GameState` after each test (it left Rocko, a Tank, chosen, which changed the Training damage of the next script). New: `tests/test_arena_types.gd` (12), `tests/test_match_types.gd` (5) and three cases in `test_shot_super.gd` (defaults, pierce, blast). Note for later Steps: a Spreader's three pellets that all hit charge 1.38 hits (D7: by share), not exactly one; bots' types are random per match, so a test that needs a plain bot shot calls `bot.set_type("")` (the bots' health and damage were already set by their type). Tests run headless and cannot render, so the aim line (scaled by the range) is not checked by screenshot. Whole `tools\test.ps1` (116 scripts, 995 tests: 993 passed, the 2 failures in `test_arena` were fixed and the script rerun: 15 passed; the earlier full run's other failures were fixed and their scripts rerun), `tools\lint.ps1` OK · 12.34 M · CHF 3.12

Add the `Done` line here when the Step is finished (see the protocol above).

---

## Step 7 — Supers by type: shockwave, beam and bomb

### Goal
A Tank, a Sharpshooter and a Thrower each have their own Super in Training and in matches, also when bots use it; the Spreader's blast is unchanged (S4).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Arena.use_super` generic over `Attacks.super_shots` (D11): the meter's `use()` as now, then one `Shot` per dictionary (size, range, speed, `through_walls`, `pierce`, blast, damage, no charge); the beam's ray goes on after each fighter or dummy it hits and hits each once; the bomb explodes at its first hit or at its range; `_play_super_burst` as now; the Hypercharge variants use the numbers of D11. Bots call it with `BotBrain`'s `"super"` (within the type's reach).
- [x] `tests/test_super_types.gd` (new): a Tank's Super is a ring of 16 shots (24 hypercharged), each hurts a dummy it meets within 5.5 m, none farther; a Sharpshooter's beam is one shot that passes a rock and hurts two dummies in a line, each once; a Thrower's bomb hurts every dummy within 3 m of where it lands and passes a rock; a Spreader's Super still has `MatchSettings.SUPER_SHOTS` shots (spec 12 unchanged); Super shots never charge the meter; a knocked-out fighter or a zero aim does nothing; in a match a bot of each type uses its Super with a full meter within its reach.
- [x] Check: `tools\test.ps1 -Select super_types`, `-Select super_blast`, `-Select shot_super`, `-Select fighter_super`, `-Select match_super`, `-Select super_button`, `-Select hack_hypercharge` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 13:47

**Done (2026-11-27 · ~6 min · Claude Sonnet 5.5)** — `Arena.use_super` is now generic over `Attacks.super_shots`: one `Shot` per dictionary (range, speed, size, `through_walls`, `pierce`, blast radius, damage, no charge), so a Tank fires the shockwave ring (16 / 24 shots), a Sharpshooter the piercing beam, a Thrower the bomb and a Spreader the unchanged blast; bots already called `use_super` with `BotBrain`'s `"super"`, so they use their type's Super within its reach with no change to `MatchArena`. Until Step 8, a Speedy fighter's `use_super` returns false before the meter is spent (its Super is the dash, which has no shots); Step 8 replaces that line. New `tests/test_super_types.gd` (12: ring of 16 and 24, reach 5.5 and 7, beam through a rock and two dummies once each, bomb blast 3 and 4 over a rock, Spreader's blast unchanged, no meter charge, refusals, one bot of each of four types uses its Super in a match). Tests run headless; no screen changed. `tools\test.ps1 -Select` super_types (12), super_blast (14), shot_super (11), fighter_super (10), match_super (6), super_button (7), hack_hypercharge (10), match_types (5), arena_types (12) pass; `tools\lint.ps1` OK · 1.95 M · CHF 0.48

---

## Step 8 — The dash Super of the Speedy type

### Goal
A Speedy fighter's Super is a dash that hurts what it touches, in Training and matches, for the player and bots (S4).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Fighter.start_dash(direction, seconds, speed, damage)` and `is_dashing()` (D11): while dashing the fighter moves along `direction` at `speed` in `_physics_process` (still stopped by walls through its collision), takes no input and cannot fire or use a Super, and hurts every other fighter and dummy once when `Combat.dash_contact` says it touches (`hit(damage)`); it ends after `seconds`; a knock-out ends it. `Arena.use_super` starts it for the `dash` kind (the meter and the burst as for the others); `fire_from` and `use_super` refuse while dashing; the Hypercharge dash lasts 0.45 s.
- [x] `tests/test_super_dash.gd` (new): the dash covers about 6 m in 0.3 s and 9 m hypercharged, hurts a dummy in its way once for 2.2 × the damage, goes through two dummies in a row hurting each once, stops at a rock, takes no input and no shot meanwhile, then walks and fires again, and a bot Speedy with a full meter dashes at a target within 6 m; five-size layout is not affected (nothing on a screen changes).
- [x] Check: `tools\test.ps1 -Select super_dash`, `-Select super_types`, `-Select fighter_super`, `-Select arena` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 13:54

**Done (2026-11-27 · ~7 min · Claude Sonnet 5.5)** — `Fighter.start_dash(direction, seconds, speed, damage)` and `is_dashing()`: while dashing the fighter moves along the direction at the dash speed (the last step is cut so it covers exactly speed × seconds), ignores input, collides with the world only (mask 1, so it rushes through dummies but a wall or rock stops it; the walking mask comes back at the end) and hurts each other fighter or dummy once when `Combat.dash_contact` says it touches; a knock-out ends it. `Arena.use_super` now starts the dash for the `dash` kind (meter, burst and Hypercharge 0.45 s as the other Supers; the shot loop moved into `_fire_super_shots`), and `fire_from` and `use_super` refuse while dashing. Bots needed no change: `MatchArena` already calls `use_super` when `BotBrain` says `"super"` within the type's reach (6 m). New `tests/test_super_dash.gd` (8: about 6 m and 9 m hypercharged, one hit of 2.2 × damage, two dummies in a row once each, stop at a rock, no input and no shot meanwhile then walk and fire again, knock-out ends it, a bot Speedy dashes). Nothing on a screen changes, so no layout test was needed. `tools\test.ps1 -Select` super_dash (8), super_types (12), fighter_super (10), arena (9 scripts, 66), super_blast (14), arena_types (12), match_types (5), match_super (6), fighter_health (8) pass; `tools\lint.ps1` OK · 1.64 M · CHF 0.43

---

## Step 9 — Bot-only simulation and the fairness test

### Goal
A deterministic headless simulation of many bot-only matches shows that no type wins clearly more often than the others: every type wins 10% to 30% of the decided matches (S5).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/ballistics.gd` (`Ballistics`, D14): where a segment first meets a rectangle and a circle (pure, tested on their own); `game/bot_match_sim.gd` (`BotMatchSim`): `run_match(type_ids, seed, settings)` returning `{winner, seconds}` (winner is the index of the last fighter standing, -1 when time is up) and `tournament(matches, seed)` returning wins per type, matches decided and the average length; fixed step 1/20 s, the rules of the game as D14 lists them (types, normal attacks and Supers from `Attacks`, Hypercharge as `SuperMeter` makes it, healing, the bush hiding, overtime with the cover removed and `ArenaLayout.use` restored at the end of each match, even when a test stops early).
- [x] `tests/test_ballistics.gd` and `tests/test_bot_match_sim.gd`: a match is deterministic for a seed (two runs give the same winner and length), a Sharpshooter alone with a Tank at 12 m wins the range, a lobbed shot passes a rock and a normal shot does not, a dash hurts what it touches, the layout is back to the full canyon after a match, a match ends within `match_seconds + overtime_seconds`.
- [x] `tests/test_type_fairness.gd` (D14): 100 matches, five types, power 5, Hard, seed 7, starts rotated; at least 75% decided; every type's share of the decided matches between 0.10 and 0.30, with the numbers in the failure message. **Tune only the numbers in `FighterTypes`** if it fails (D14), 5% at a time on the over- or under-performer, re-running `tools\test.ps1 -Select type_fairness`; write the final numbers, the shares and the run time in Notes; never change the limits, the seed or the match count to pass.
- [x] Tests that read the old numbers (`test_fighter_types.gd`, `test_attacks.gd`, the type tests of Steps 6 to 8) are adapted if tuning changed a number they assert; their intent (Tank short range, Sharpshooter long range, ...) must still hold.
- [x] Check: `tools\test.ps1 -Select ballistics`, `-Select bot_match_sim`, `-Select type_fairness` (about a minute headless), `-Select fighter_types`, `-Select attacks`, `-Select arena_types`, `-Select super_types` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-27 14:01

**Done (2026-11-27 · ~70 min · Claude Sonnet 5.5)** — `Ballistics` (`game/ballistics.gd`: first contact of a segment with a rectangle or a circle) and `BotMatchSim` (`game/bot_match_sim.gd`: a whole bot-only match in steps of 1/20 s with `BotBrain`, `Attacks`, `FighterTypes`, `Economy.stats`, `SuperMeter`, `Combat.heal`, the cover, overtime that removes it and `ArenaLayout.use` restoring it; `run_match`, `tournament`, and `step`/`fire`/`use_super` for tests; fighters are circles of 0.4 m, walking fighters push each other apart, a dash goes through them). The fairness test ran **100 matches in about 4 s** (the target was a minute). First run: Tank 5%, Sharpshooter 34%, Speedy 22%, Thrower 15%, Spreader 24%, so `FighterTypes` was tuned (checked on seeds 1001 and 2002 with 600 matches each, then on the test's seed 7, so the numbers do not fit one seed): Tank health 1.2 → 1.45, damage 0.95 → 1.25, speed 0.92 → 0.95, Shockwave damage 1.6 → 1.8; Sharpshooter health 0.75 → 0.65, damage 1.05 → 0.95, reload 1.4 → 1.6, range 12.5 → 11.5, Beam damage 2.4 → 2.2; Thrower damage 1.0 → 1.1, reload 1.5 → 1.4; Spreader reload 1.1 → 1.3 (damage stays 1.0, so Blaze keeps 480 damage); Speedy unchanged. Final shares of the decided matches (seed 7, 98 of 100 decided): Tank 16.3%, Sharpshooter 24.5%, Speedy 19.4%, Thrower 15.3%, Spreader 24.5% (the 600-match checks: Tank 14%, Sharpshooter 26%, Speedy 17–21%, Thrower 15–18%, Spreader 24%). Limits, seed and match count are as in D14. Tests that pinned the old numbers now read `FighterTypes` (`test_attacks`, `test_arena_types`, `test_match_types`, `test_super_types`, `test_fighter_types`) or have the new literals (`test_economy`, `test_fighter_type_screens`). New: `test_ballistics.gd` (7), `test_bot_match_sim.gd` (9: deterministic for a seed, ends within match + overtime, cover goes and comes back, a Sharpshooter hits a Tank at 12 m first, a lobbed shot passes a rock and a plain one does not, a dash hurts once, a rock stops a fighter, a tournament counts each match once, same walking speed as the game), `test_type_fairness.gd` (2). Tests run headless and nothing on a screen changes. `tools\test.ps1 -Select` ballistics (7), bot_match_sim (9), type_fairness (2), fighter_types (10), attacks (17), arena_types (12), super_types (12), match_types (5), economy (19), fighter_type_screens (4) pass; `tools\lint.ps1` OK. A full run (done before the last Tank change, then the affected scripts rerun) showed two flaky scripts that pass on rerun and do not touch this Step: `test_match_super` (a bot's random Super timing) and `test_more_views` (real-time movement). · 14.68 M · CHF 3.77

---

## Step 10 — Final check, README, architecture and vocabulary

### Goal
What worked before still works, and the README, the architecture document and the Info page describe the 15 fighters, the types and their attacks (S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md` (the fighter list with the four new fighters and their skins, the five types with their attacks and Supers, how to run the fairness test and how long it takes, `-Select` names of this feature) and `hack_star_godot/docs/architecture.md` (*Layout* and *Game rules*: `FighterTypes`, `Attacks`, `Ballistics`, `BotMatchSim`, `Combat.in_blast` and `dash_contact`, the `Fighters` flags and the ten + five relation; *Screens*: `shapes/`, the type labels on the card and the fighter screen, `Shot` and `Fighter` additions; *3D models*: the `ShapeFighters` registry; *Tests*; the "Spec order" mark).
- [x] Info: `Vocabulary` gets "Tank", "Sharpshooter" and "Thrower" and its "Super" word says every type has its own; `ControlsHelp.how_to_play()` gets a "Fighter types" section and the Super text names the Supers by type (numbers read from `FighterTypes`); `test_vocabulary.gd` and `test_controls_help.gd` are extended (the word count and the section count change).
- [x] `hack_star_godot/.specs/features/README.md`: this spec's row is `implemented`.
- [x] Check: the whole `hack_star_godot\tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass.

### Notes
Started: 2026-11-29 11:31

**Done (2026-11-29 · ~35 min · Claude Sonnet 5.5)** — README (15 fighters with their types and skins, the type table with attacks and Supers, the fairness test and its run time of about 4 s, the `-Select` names, new numbers for health, damage and the Shop's 12 skins) and `docs/architecture.md` (`FighterTypes`, `Attacks`, `Ballistics`, `BotMatchSim`, `Combat.in_blast` / `dash_contact`, `Fighter`, `Shot`, `Arena` and `MatchArena` by type, `ShapeFighters`, the type labels, tests, Spec order) brought up to date; `Vocabulary` has 29 words ("Tank" reworded, "Sharpshooter" and "Thrower" new, "Super" says every type has its own) and `ControlsHelp.how_to_play()` 9 sections (a "Fighter types" section built from `FighterTypes`, and the Super text naming the shockwave, beam, bomb and dash with numbers read from `FighterTypes`); `test_vocabulary.gd` and `test_controls_help.gd` extended. `test_match_super.gd` now seeds the match's `rng` (7) so its bot is the same every run (it passed 4 reruns in a row); `test_more_views` did not fail in the full run. The features README row is `implemented`. Tests run headless and cannot render, so no screenshots. Whole `tools\test.ps1` (121 scripts, 1035 tests, 254 s: all passed; the first attempt printed nothing for 24 min and was stopped, the rerun with streamed output finished normally), `tools\lint.ps1` OK, `tools\export_web.ps1` OK · 8.13 M · CHF 1.30

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| The other Svelte skins of the four new fighters (three more each, Rare to Legendary) | S2 asks for at least one; the Shop and prices already take any number | none |
| Skins for the 5 extra fighters (Beatbolt, Flarekid, Echo, MagMax, Beatbolt2) | None have any; they only take a type | none |
| Hit width (`radius`) per type | Shots are rays in Godot, so a type's shot size is its look only; width would need shape casts | none |
| Throwing over fighters, a landing point at the aimed distance and an arc | D8 reuses `through_walls`; the Svelte game's lob lands where aimed | none |
| A drawn icon for each type | Text is enough on the card and screen (D13) | none |
| Translations of the new texts (type names, about lines, the four fighters' ideas) | The game has no languages yet | 15 |
| Renaming the four fighters when Mattia answers Q1 | One `name` per row (D2) | none |
| Tuning for other power levels, bot levels and worlds | S5 asks for one power level; the test uses Hard bots at power 5 in the canyon | none |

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
