# Model comparison — worlds and world coins (#24)

This folder documents the **model experiment** of the Python + Svelte game: the same spec
(worlds and world coins, issue #24) and the same plan were implemented four times, each time
with different AI models, to compare cost and result. The experiment itself is the
[model experiment spec](../../features/done/2026_11_16_model_experiment_spec.md).

- **One run is merged:** the Opus run, on `feature/worlds-and-world-coins-opus`. Its spec is
  [2026_11_16_worlds_and_world_coins_opus_spec.md](../../features/done/2026_11_16_worlds_and_world_coins_opus_spec.md)
  (a normal closed spec in `features/done/`).
- **The other runs are NOT integrated.** Their specs are copied here, marked
  *NOT INTEGRATED — kept for documentation only*, so their costs, notes and review findings stay
  in the repository. Their code exists **only on their branches**, which are kept on git (not
  deleted).
- **These copies are not counted as features.** `costs_ledger.ps1` reads only `.specs/features/`
  and `.specs/features/done/`, so the worlds feature is counted once (the Opus run, in
  [costs.md](../../costs.md)) and these files are never added again.
- **Nothing is invented.** Every number below comes from one of the specs; where a spec does not
  say, the cell says "not recorded". Sums and differences that are not in a spec are marked
  "(sum)".

## The five documents

| Run | Spec | Branch | Tip | Base | Commits | Commit dates |
|-----|------|--------|-----|------|---------|--------------|
| Opus (**merged**) | [features/done/…_opus_spec.md](../../features/done/2026_11_16_worlds_and_world_coins_opus_spec.md) | `feature/worlds-and-world-coins-opus` | `6b92ce2` | `2cf090e` | 9 | 2026-11-16 19:06 → 20:12 |
| Sonnet | […_sonnet_spec.md](2026_11_16_worlds_and_world_coins_sonnet_spec.md) | `feature/worlds-and-world-coins-sonnet` | `7265225` | `a6a0f64` | 10 | 2026-11-16 20:15 → 20:58 |
| Haiku | […_haiku_spec.md](2026_11_16_worlds_and_world_coins_haiku_spec.md) | `feature/worlds-and-world-coins-haiku` | `2699c82` | `a6a0f64` | 13 | 2026-11-16 18:27 → 2026-11-17 12:16 |
| Per Step | […_per_step_spec.md](2026_11_16_worlds_and_world_coins_per_step_spec.md) | `feature/worlds-and-world-coins` | `c88d9cb` | `2cf090e` | 12 | 2026-11-16 18:27 → 2026-11-18 16:51 |
| Shared start | […_base_spec.md](2026_11_16_worlds_and_world_coins_base_spec.md) | `feature/worlds-and-world-coins` (start point) | — | — | — | the spec and plan before any Step |

The Opus and per-Step branches start at `2cf090e`; the Sonnet and Haiku branches at `a6a0f64`
(`2cf090e` plus the Opus run's spec copied to `main`). The commit dates of the Haiku and
per-Step branches start with their set-up commit on 2026-11-16 18:27; their Steps were run on
2026-11-17 and 2026-11-18. Requirements and plan (Opus, estimated) are the same in all four
specs and are not part of what the runs compare.

## How the numbers were obtained — not directly comparable

| Run | Source of the numbers | Per its spec's Cost summary |
|-----|-----------------------|------------------------------|
| Opus | **Estimated** (`~`) from the VS Code chat transcripts with `usage.ps1` | "estimate, see COSTS.md" |
| Sonnet | **Estimated** (`~`), same way | "estimate, see COSTS.md" |
| Haiku | **Estimated** (`~`), same way. The estimate counts the whole chat in each run's time range, so the Haiku rows also contain the coordinating turns of the main chat (priced at Haiku rates): "not a clean measure of Haiku alone". The Step 5 numbers were measured by the coordinator with `usage.ps1` after the sub-agent had reported tracking as off; Step 6's note also says "measured with `usage.ps1`" | "estimate, see COSTS.md" + that caveat |
| Per Step | Requirements and plan **estimated** (VS Code transcript). Implementation, review and `CLOSE:` ran in a **Copilot CLI session** that `usage.ps1` cannot read: those numbers are **measured** from the `session.usage_record` events of the session's `events.jsonl` (tokens and AI credits as billed per request, sub-agents included), converted to CHF at the settings' rate | "The two kinds of numbers are therefore not computed the same way, and the estimated Opus, Sonnet and Haiku branch figures are not directly comparable with these" |

So: **Opus, Sonnet and Haiku are three estimates of the same kind; the per-Step run is mostly a
measurement** (and includes an orchestrator and a review by two Opus runs plus the orchestrator).

## Models

| Run | Requirements, plan | Implementation | Review | `CLOSE:` |
|-----|--------------------|----------------|--------|----------|
| Opus | Claude Opus 5.5 | Claude Opus 5.5 | Claude Opus 5.5 | Claude Opus 5.5 |
| Sonnet | Claude Opus 5.5 | Claude Sonnet 5.5 | Claude Sonnet 5.5 | Claude Sonnet 5.5 |
| Haiku | Claude Opus 5.5 | Claude Haiku 5.5 sub-agents per Step, started and checked by Claude Sonnet 5.5 in the main chat | Claude Sonnet 5.5 | Claude Sonnet 5.5 (in the review row) |
| Per Step | Claude Opus 5.5 | Step 1, 2, 3, 6: Claude Opus 5.5 · Step 4, 5, 7: Claude Sonnet 5.5 · Step 8: Claude Haiku 5.5 (sub-agents) · orchestrator: Claude Sonnet 5.5 | two Claude Opus 5.5 runs plus the Claude Sonnet 5.5 orchestrator | Claude Sonnet 5.5 |

## Totals

Requirements and plan are the same in every run: **~5.55 M tokens, ~CHF 1.65, 198 credits**
(sum of ~2.46 M / ~CHF 0.74 / 89 credits and ~3.09 M / ~CHF 0.91 / 109 credits). "Build" is
everything after the plan: Steps, review and close, as each spec counts them (sum of its rows).

| Run | Total tokens | Total cost | Credits | Share of Copilot Business | Build only (Steps + review + close) |
|-----|--------------|-----------|---------|---------------------------|-------------------------------------|
| Opus (estimate) | ~30.85 M | ~CHF 9.04 | 1,080 | 56.8 % | ~25.30 M · ~CHF 7.39 · 882 credits |
| Sonnet (estimate) | ~27.5 M | ~CHF 4.91 | 584 | 30.7 % | ~21.92 M · ~CHF 3.26 · 386 credits (sum) |
| Haiku (estimate, includes coordinating turns) | ~48.9 M | ~CHF 2.47 | 295 | 15.5 % | ~43.33 M · ~CHF 0.82 · 97 credits (sum) |
| Per Step (**measured** implementation, review, close) | ~91.58 M | ~CHF 24.47 | 2,920 | 153.7 % | 86.02 M · CHF 22.82 · 2,722 credits (sum) |

"Share of Copilot Business" is the spec's own figure (monthly 1,900 credits).

### Cost per stage

Each cell: tokens · CHF · credits. Implementation is as each spec's Cost summary counts it:
Opus, Sonnet and per Step include `CLOSE:` in it (shown again in the last column); the per-Step
figure also includes the orchestrator (1.54 M · CHF 1.47 · 175 credits); Haiku has no separate
`CLOSE:` row: it is inside the review row.

| Run | Requirements | Plan | Implementation | Review | `CLOSE:` (inside the implementation figure unless noted) |
|-----|--------------|------|----------------|--------|----------------------------------------------------------|
| Opus | ~2.46 M · ~CHF 0.74 · 89 | ~3.09 M · ~CHF 0.91 · 109 | ~22.10 M · ~CHF 6.23 · 744 | ~3.20 M · ~CHF 1.16 · 138 | ~1.49 M · ~CHF 0.41 · 48 |
| Sonnet | same | same | ~21.05 M · ~CHF 2.98 · 353 | ~871 k · ~CHF 0.28 · 33 | ~273 k · ~CHF 0.07 · 9 |
| Haiku | same | same | ~41.30 M · ~CHF 0.48 · 56 | ~2.03 M · ~CHF 0.34 · 41 (with `CLOSE:`) | in the review row (not recorded separately) |
| Per Step | same | same | 65.36 M · CHF 15.64 · 1,865 | 20.66 M · CHF 7.18 · 857 | 1.19 M · CHF 0.41 · 49 |

The Opus review row and the other runs' review rows are not the same work: the Sonnet and Haiku
specs also record a separate code review (see the findings below), the Opus spec records one
semantic-diff review.

### Implementation by Step

| Step | Opus | Sonnet | Haiku | Per Step (model) |
|------|------|--------|-------|------------------|
| 1 | ~864 k · ~CHF 0.38 · 45 | ~1.00 M · ~CHF 0.28 · 33 | ~2.08 M · ~CHF 0.03 · 3 | 2.06 M · CHF 1.18 · 141 (Opus) |
| 2 | ~1.23 M · ~CHF 0.48 · 57 | ~1.37 M · ~CHF 0.29 · 34 | ~5.90 M · ~CHF 0.07 · 8 | 4.22 M · CHF 1.73 · 206 (Opus) |
| 3 | ~2.15 M · ~CHF 0.70 · 84 | ~2.28 M · ~CHF 0.35 · 41 | ~6.15 M · ~CHF 0.08 · 9 | 11.75 M · CHF 3.95 · 472 (Opus) |
| 4 | ~3.84 M · ~CHF 0.89 · 107 | ~2.62 M · ~CHF 0.30 · 35 | ~3.47 M · ~CHF 0.04 · 5 | 3.86 M · CHF 0.75 · 89 (Sonnet) |
| 5 | ~3.72 M · ~CHF 0.95 · 114 | ~2.96 M · ~CHF 0.40 · 47 | ~5.75 M · ~CHF 0.06 · 7 | 8.24 M · CHF 1.34 · 160 (Sonnet) |
| 6 | ~3.24 M · ~CHF 0.85 · 101 | ~6.04 M · ~CHF 0.68 · 81 | ~11.92 M · ~CHF 0.13 · 15 | 7.65 M · CHF 2.74 · 327 (Opus) |
| 7 | ~3.41 M · ~CHF 0.84 · 101 | ~2.62 M · ~CHF 0.34 · 40 | ~1.70 M · ~CHF 0.02 · 3 | 5.14 M · CHF 0.92 · 110 (Sonnet) |
| 8 | ~2.16 M · ~CHF 0.73 · 87 | ~1.89 M · ~CHF 0.27 · 33 | ~4.33 M · ~CHF 0.05 · 6 | 19.72 M · CHF 1.15 · 137 (Haiku) |

## Time, fixes, tests, findings, size

### Wall-clock

| Run | Date | From → to | Step durations written in the Done lines |
|-----|------|-----------|------------------------------------------|
| Opus | 2026-11-16 | ~1h 35m (the experiment spec's figure; Step 1 "Started" 18:39, close commit 20:12) | ~5 + 3 + 4 + 16 + 4 + 4 + 4 + 3 = ~43 min (sum) |
| Sonnet | 2026-11-16 | Step 1 "Started" 20:19 → close commit 20:58 (~39 min, from those two times) | ~5 + 4 + 5 + 3 + 4 + 5 + 3 + 3 = ~32 min (sum) |
| Haiku | 2026-11-17 | Step 1 "Started" 08:59 → review and close commit 12:15 (~3h 16m, from those two times) | ~4 + 6 + 11 + 10 + 5 + 10 + 3 + 6 = ~55 min (sum); the spec calls its duration figures weak (system clock) |
| Per Step | 2026-11-18 | Step 1 "Started" 13:34 → "Close the spec" commit 15:50 (~2h 16m, from those two times); a last commit at 16:51 filled in the measured costs | ~7 + 7 + 18 + 9 + 14 + 10 + 6 + 20 = ~91 min (sum) |

The two columns are not the same measure (the Done lines count the Step's work, the second
column also includes review, close and waiting); no spec records a total wall-clock of its own
except the Opus figure.

### Fixes and retries

- **Opus** — 3 (as recorded in the experiment spec's Results): Step 1 map generator reworked;
  Step 5 world screen rewritten after an encoding slip; Step 7 Swiss German dates (`de-CH`). The
  Opus spec's own Notes record the Step 1 walkable-path change and the Step 7 date fix; the
  Step 5 rewrite is only in the experiment spec's row.
- **Sonnet** — none recorded in the Step Notes.
- **Haiku** — the most (its "Model observations" table): runs that stopped early in Steps 3 (twice)
  and 6 (two extra "finish this Step" sub-agent runs, one run started again); Step 8 stopped to
  ask and the coordinator finished it; checks skipped or weakened in Steps 3, 4, 6, 7, 8 (the
  coordinator ran the Step 7 browser check itself, the rest went to Deferred Items); inconsistent
  ticks in Steps 3, 7, 8 corrected by hand; Step 1 left out helpers (`WORLD_IDS`, `isWorldId`,
  `isWorldSize`, `sizeIndex`, `worldInfo`) added in Steps 2 and 4.
- **Per Step** — none recorded in the Step Notes. Its review's first Should-fix (two stale tabs
  paying the same 500-step twice) was left for a follow-up.

### Tests (at the end of the run)

| Run | `pytest` | `npm test` | `npm run check` | `npm run build` |
|-----|----------|------------|-----------------|-----------------|
| Opus | 64 passed | 488 passed | 0 errors | built (chunk over 500 kB, as before) |
| Sonnet | 63 passed | 501 passed | 0 errors | built |
| Haiku | 70 passed | 382 passed | 0 errors, 0 warnings | built |
| Per Step | 56 passed | 375 passed | 0 errors | passed (chunk-size warning only) |

The test counts differ because each run wrote its own tests; they are not a quality score.

### Review findings

| Run | Reviewer and kind | Blocking | Should-fix | Nit | Where |
|-----|-------------------|----------|------------|-----|-------|
| Opus | Claude Opus 5.5, semantic diff, "Approve with follow-ups" | 0 | 2 | 2 | [review page](../../review/2026-11-16_feature-worlds-and-world-coins-opus.html) |
| Sonnet | Claude Sonnet 5.5, semantic diff and code review, "Approve with follow-ups" | 0 | 3 | 3 | its Review Log; review page on its branch |
| Haiku | Claude Sonnet 5.5, semantic diff and code review, "Approve with follow-ups" | 0 | 3 | 4 | its Review Log; review page on its branch |
| Per Step | Claude Opus 5.5 (two runs) with the Sonnet orchestrator, semantic diff | 0 | 2 | 5 | review page on its branch (it lists 7 findings; the spec's Deferred Items keep 6) |

The review pages of the three kept branches are not in this folder:
`git show <branch>:.specs/review/<file>.html` (files `2026-11-16_feature-worlds-and-world-coins-sonnet.html`,
`2026-11-17_feature-worlds-and-world-coins-haiku.html`, `2026-11-18_feature-worlds-and-world-coins.html`).

### In the browser (S5: looks of the worlds, bots in Large worlds)

- **Opus** — every Step checked; Candy Factory Large at 820 × 1180: 60 fps; Lava Forge Large
  match (`?seconds=20&bots=3`) at 60 fps; 13 distinct looks in the gallery; world screen without
  horizontal overflow at four sizes; two tabs in a room (Moon Base Large); old v7 save loaded on a
  phone size. Not a real iPad.
- **Sonnet** — gallery of 13 worlds, Lava Forge Large match and Neon Docks Medium Training,
  world screen at three sizes, two tabs, QR page, old v7 save. **Not measured:** the Large-world
  frame rate (the shared browser page pauses animation), the "+250 world coins" result line, a
  Large world in a room.
- **Haiku** — desktop viewport only for most checks; Lava Forge Large match, all-worlds gallery,
  two tabs (Jungle Ruins Small, not Large). **Not done:** iPad size and frame rate, screenshots of
  several themes, the full S1–S24 pass (accepted as partial, in Deferred Items); the Step 7
  redeem and QR check was run afterwards by the coordinator.
- **Per Step** — all 13 worlds in Large at 820 × 1180 at 60 fps in the gallery (desktop GPU, not
  a real iPad) with screenshots; a Large Neon Docks match and Jungle Ruins Medium Training
  (headless, frame rate not meaningful); a room in Neon Docks Large with a fresh friend and a
  previous-version friend; full pass in Step 8. **Not verified:** a real iPad (headless ~30 fps).

### Size of the change (`ui/` and `server/` against the base)

| Run | Files | Added | Removed |
|-----|-------|-------|---------|
| Opus | 40 | +2,043 | −101 |
| Sonnet | 42 | +2,430 | −103 |
| Haiku | 42 | +2,735 | −127 |
| Per Step | 43 | +2,914 | −148 |

## How to compare later with the Godot game

The Godot game re-implements the same game; its feature of the same name is
[Worlds and World Coins (Godot)](../../../hack_star_godot/.specs/features/done/2026_11_22_18_worlds_and_world_coins_spec.md).

- **Where the Godot costs are:** [hack_star_godot/.specs/costs.md](../../../hack_star_godot/.specs/costs.md)
  (the ledger of all Godot specs, with the cost per Step) and the **Cost summary** table of each
  spec in [hack_star_godot/.specs/features/done/](../../../hack_star_godot/.specs/features/done/).
  The Python + Svelte specs' costs are in [.specs/costs.md](../../costs.md).
- **Godot Worlds and World Coins:** requirements "included" in the move spec 02; plan 4.62 M ·
  CHF 1.44 (171 credits); implementation (18 Steps) 110.44 M · CHF 27.18 (3,240 credits);
  total **115.06 M · CHF 28.62 (3,411 credits)**, closed **without review**. Over all Godot
  specs: 1567.30 M · CHF 489.31 (58,354 credits).
- **How they were obtained:** the Godot specs call their numbers **measured** (from the Copilot
  CLI session), not estimated; the ledger's header carries the generic "may be wrong" warning.
  They ran on **Claude Sonnet 5.5 sub-agents** with a **Claude Sonnet 5.5 orchestrator**.

**Caveats — do not subtract one number from the other without these:**

1. **Stage coverage differs.** The Godot specs from Unlock and Upgrade to Worlds and World
   Coins (the 09–18 batch) are closed **without a review stage** (the ledger shows "—"; Bug
   Fixes (16) is the exception with a review) and have **no separate `CLOSE:` cost** (it is
   counted in a batch run of the PR); here every run has a review and a `CLOSE:`. Compare
   implementation with implementation (and the plan with the plan), not totals.
2. **Models differ.** The Svelte runs mix Opus, Sonnet and Haiku; the Godot specs ran on
   Sonnet 5.5 only.
3. **Measured vs estimated.** Opus, Sonnet and Haiku above are estimates from chat transcripts;
   only the per-Step run is measured like the Godot specs. Its figures are the closest in kind.
4. **Different work.** The Godot feature is rewritten for a different engine, planned in 18
   Steps (here 8) and planned again by Sonnet 5.5; the code sizes and test counts above do not
   apply to it.
