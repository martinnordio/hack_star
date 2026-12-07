# Model Comparison Experiment Spec

> **Author:** Martin Nordio
> **Status:** ✅ Complete — closed on `feature/worlds-and-world-coins-opus` (the experiment's merge)
> **Created:** 2026-11-16
> **Last updated:** 2026-12-07
> **Branch:** `main` (the experiment branches are listed in D1; the Opus branch was merged, the others are kept on git)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-16 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | ~789 k | ~CHF 0.22 (26 credits) | Part 1 and Part 2 written; branches set up |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | N/A | N/A | closed by the orchestrator in the merge run; cost counted in the Godot PR chat, not measured here |

---

# Part 1 · Requirements

## Context

The [worlds and world coins spec](../../experiments/model-comparison/2026_11_16_worlds_and_world_coins_base_spec.md) (#24) is a large
feature with a finished plan. We use it to compare how the AI model choice changes cost and
result: the same spec and plan are implemented three times, each on its own branch with a
different `models` setting, and one branch is kept. The other two are not merged, but their
specs are kept so their costs can be counted and compared.

**Already in the repository:**
- `.specs/spec-nx.json` — `models` (today fixed Claude Opus 5.5) and the `cost` block (on).
- `.specs/kit/models.md`, `.specs/kit/COSTS.md`, `.specs/kit/tools/usage.ps1`,
  `.specs/kit/tools/costs_ledger.ps1` — model check per stage, tokens and cost per Stage log
  row and Done line, `.specs/costs.md`.

**New:**
- Three branches with the same spec and plan and different models; a comparison and a choice.

## 1 · Specs

- **S1 — Same start:** All three branches start from the same commit of `main`, with the same
  worlds spec, the same Part 1 and the same Steps.
- **S2 — One difference:** The branches differ only in `models` in `.specs/spec-nx.json`
  (and, on the per-Step branch, the Model column the plan needs).
- **S3 — Same way of working:** Each branch is implemented with the kit's commands
  (`IMPLEMENT:` Step by Step, `REVIEW:`, `CLOSE:`), in its own chat session, by the same
  person, with the same checks.
- **S4 — Costs counted:** Every Stage log row and Done line of each branch has its tokens and
  cost from `usage.ps1`; nothing is computed by hand.
- **S5 — Compared:** For each branch the comparison records: total tokens and cost, time, the
  number of Steps that needed a fix or a second try, test results (`pytest`, `npm test`,
  `npm run check`, `npm run build`), review findings by severity, and a short judgement of
  the result in the browser (looks of the worlds, bots in Large worlds).
- **S6 — Choice:** One branch is chosen with a written reason; only it is merged into `main`
  and closes #24.
- **S7 — Kept for counting:** The worlds spec of the two other branches (with their Stage logs
  and Done lines) is copied to `.specs/experiments/model-comparison/` before their branches
  are deleted, so their costs stay in the repository; they are not counted again as features.

### Open questions

_None._

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** The worlds and world coins spec (#24) was implemented four times with different
models: Opus (fixed Claude Opus 5.5), Sonnet (added later, fixed Claude Sonnet 5.5), Haiku
(Haiku 5.5 sub-agents coordinated by Sonnet 5.5) and per Step (Opus, Sonnet and Haiku by
Step). The Opus run was chosen by the author and merged into `main`. The specs of the other
three runs and of their shared start are kept in
`.specs/experiments/model-comparison/`, marked NOT INTEGRATED, with a README that compares
tokens, cost, time, fixes, tests, review findings and size, says which numbers are estimated
and which measured, and explains how to compare with the Godot game later. The branches of the
three other runs stay on git.
**Differs from the plan:** four runs, not three (the Sonnet run was added later, so S1–S7 and D1
name three); the branches are kept, not deleted (the author's decision); the Haiku and
per-Step runs used sub-agents under a coordinator instead of one chat on one model, and the
per-Step run's implementation, review and close were measured in a Copilot CLI session while the
others are estimates from chat transcripts, so the totals are not directly comparable; the
author's reason for the choice is not recorded; the copies were made on the Opus branch (the
merge), not on `main`; the spec's own cost is not measured (see the Stage log).
**Files:** `.specs/experiments/model-comparison/README.md`,
`.specs/experiments/model-comparison/2026_11_16_worlds_and_world_coins_{base,per_step,haiku,sonnet}_spec.md`,
`.specs/features/done/2026_11_16_worlds_and_world_coins_opus_spec.md`,
`.specs/features/done/2026_11_16_model_experiment_spec.md` (this spec).

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Set up the three branches | ✅ Done | [→ Step 1](#step-1--set-up-the-three-branches) |
| **2** | Run the Opus branch | ✅ Done | [→ Step 2](#step-2--run-the-opus-branch) |
| **3** | Run the Haiku branch | ✅ Done | [→ Step 3](#step-3--run-the-haiku-branch) |
| **4** | Run the per-Step branch | ✅ Done | [→ Step 4](#step-4--run-the-per-step-branch) |
| **5** | Compare, choose and keep the specs | ✅ Done | [→ Step 5](#step-5--compare-choose-and-keep-the-specs) |

### Decisions

| # | Decision | Why |
|---|----------|-----|
| D1 | Branches: `feature/worlds-and-world-coins-opus` — `models: { "fixed": "Claude Opus 5.5" }`; `feature/worlds-and-world-coins-haiku` — `models: { "fixed": "Claude Haiku 5.5" }`; `feature/worlds-and-world-coins` — per Step: reasoning Claude Opus 5.5, standard Claude Sonnet 5.5, light Claude Haiku 5.5. | Two extremes and spec-nx's own mapping (S2). |
| D2 | The per-Step branch adds only the **Model (suggested)** column to the worlds spec's overview: Steps 1, 2, 3 and 6 reasoning (layout generator, migration and merge, graphics, room protocol); Steps 4, 5 and 7 standard; Step 8 light. | The plan stage would write it for per-Step models; the Steps themselves stay identical (S1). |
| D3 | Each branch runs in a new chat session, with the model selected in the picker before every command (`models.md` asks when it differs). | `usage.ps1` reads one transcript; separate sessions keep the costs apart (S4). |
| D4 | The kept copies go to `.specs/experiments/model-comparison/<branch>_spec.md`, outside `.specs/features/`. | `costs_ledger.ps1` counts only `features/` and `done/`, so the feature is counted once; the copies keep the other two costs (S7). |
| D5 | Order: Opus, Haiku, per-Step; each branch finishes `CLOSE:` before the next starts. The chosen branch then runs `PR:`. | Same person, no mixing of sessions; only one pull request (S3, S6). |

---

## Step 1 — Set up the three branches

### Tasks
- [x] Commit the worlds spec (Part 1, plan, issue #24) and this spec on `main`.
- [x] Create the three branches from that commit and set `models` on each (D1); add the Model
      column on the per-Step branch (D2); one commit per branch.

### Notes
Started: 2026-11-16 18:26

---

## Step 2 — Run the Opus branch

### Tasks
- [x] `git switch feature/worlds-and-world-coins-opus`; new chat; model Claude Opus 5.5.
- [x] `Load .specs/kit/implementation/prompt.md` → `IMPLEMENT: .specs/features/2026_11_16_worlds_and_world_coins_spec.md`
      Step by Step until Step 8; then `REVIEW:` and `CLOSE:`.
- [x] Record the branch's totals in the Results table below.

### Notes

**Done (2026-11-16 · ~1h 35m · Claude Opus 5.5)** — run on its own copy, [2026_11_16_worlds_and_world_coins_opus_spec.md](2026_11_16_worlds_and_world_coins_opus_spec.md) (closed in `features/done/`; this is the run that was merged into `main`); eight Step commits plus "Review and close the spec" on `feature/worlds-and-world-coins-opus`.

---

## Step 3 — Run the Haiku branch

### Tasks
- [x] `git switch feature/worlds-and-world-coins-haiku`; new chat; model Claude Haiku 5.5.
- [x] The same commands as Step 2.
- [x] Record the branch's totals in the Results table below.

### Notes

**Done (2026-11-17 · ~3h 16m · Claude Haiku 5.5, coordinated by Claude Sonnet 5.5)** — run on its own copy, [2026_11_16_worlds_and_world_coins_haiku_spec.md](../../experiments/model-comparison/2026_11_16_worlds_and_world_coins_haiku_spec.md) (NOT INTEGRATED); nine commits for the Steps, review and close on `feature/worlds-and-world-coins-haiku` (base `a6a0f64`, tip `2699c82`, not merged, kept on git). Totals (estimate): ~48.9 M tokens, ~CHF 2.47 (295 credits) with requirements and plan; ~43.33 M, ~CHF 0.82 (97 credits) for Steps, review and close (sum). Tests at the end: `pytest` 70, `npm test` 382, `npm run check` 0 errors, `npm run build` built. Review: 0 Blocking, 3 Should-fix, 4 Nit. The time runs from Step 1's "Started" (08:59) to the close commit (12:15).

Differs from the plan: the Steps ran as Claude Haiku 5.5 sub-agents, started and checked by Claude Sonnet 5.5 in the main chat, which also made the commits and ran review and close. Runs stopped early in Steps 3 (twice) and 6 and Step 8 stopped to ask (two extra "finish this Step" runs, one run started again); several browser checks were skipped or weakened and went to Deferred Items. The estimate counts the whole chat, so the Haiku rows include the coordinating turns. Details: the spec's "Model observations".

---

## Step 4 — Run the per-Step branch

### Tasks
- [x] `git switch feature/worlds-and-world-coins`; new chat; switch the model per Step as the
      spec's Model column says (`IMPLEMENT:` asks).
- [x] The same commands as Step 2.
- [x] Record the branch's totals in the Results table below.

### Notes

**Done (2026-11-18 · ~2h 16m · Claude Opus 5.5, Claude Sonnet 5.5, Claude Haiku 5.5)** — run on its own copy, [2026_11_16_worlds_and_world_coins_per_step_spec.md](../../experiments/model-comparison/2026_11_16_worlds_and_world_coins_per_step_spec.md) (NOT INTEGRATED); twelve commits on `feature/worlds-and-world-coins` (base `2cf090e`, tip `c88d9cb`, not merged, kept on git). Steps 1, 2, 3 and 6 ran on Opus, 4, 5 and 7 on Sonnet, 8 on Haiku, each as a sub-agent of a Claude Sonnet 5.5 orchestrator, in a Copilot CLI session. Totals: ~91.58 M tokens, ~CHF 24.47 (2,920 credits) with requirements and plan; 86.02 M, CHF 22.82 (2,722 credits) for Steps, orchestrator, review and close (sum). Implementation, review and close are **measured** from the session log (the plan and requirements are estimates), so the figures are not directly comparable with the other runs. Tests at the end: `pytest` 56, `npm test` 375, `npm run check` 0 errors, `npm run build` passed. Review (two Opus runs plus the Sonnet orchestrator): 0 Blocking, 2 Should-fix, 5 Nit. The time runs from Step 1's "Started" (13:34) to the "Close the spec" commit (15:50); a last commit (16:51) filled in the measured costs.

**Sonnet run (added later, not in D1):** a fourth branch, `feature/worlds-and-world-coins-sonnet` (base `a6a0f64`, tip `7265225`, ten commits, 2026-11-16 20:15 → 20:58), fixed Claude Sonnet 5.5 for implementation, review and close; copy [2026_11_16_worlds_and_world_coins_sonnet_spec.md](../../experiments/model-comparison/2026_11_16_worlds_and_world_coins_sonnet_spec.md) (NOT INTEGRATED). Totals (estimate): ~27.5 M tokens, ~CHF 4.91 (584 credits) with requirements and plan; ~21.92 M, ~CHF 3.26 (386 credits) for Steps, review and close (sum). Tests: `pytest` 63, `npm test` 501, `npm run check` 0 errors, `npm run build` built. Review: 0 Blocking, 3 Should-fix, 3 Nit. No fix or retry is recorded in its Step Notes.

---

## Step 5 — Compare, choose and keep the specs

### Tasks
- [x] Fill the Results table (S5) and write the choice (S6); the author's reason is not recorded.
- [x] Copy the worlds spec of the other runs (and the shared start) to
      `.specs/experiments/model-comparison/` (D4), marked NOT INTEGRATED, with an index
      `README.md` that holds this spec's results.
- [x] `PR:` on the chosen branch (PR opened by the orchestrator); the branches are kept, not
      deleted, at the author's request.

### Results

All figures from the runs' own specs; "not recorded" where a spec does not say. Cost, tokens
and credits are for Steps, review and close (requirements and plan are the same in all four:
~5.55 M, ~CHF 1.65, 198 credits, estimate). The first three runs are **estimates** from chat
transcripts; the per-Step run is **measured** from a Copilot CLI session log (implementation,
review, close), so it is not directly comparable. Full tables: [README](../../experiments/model-comparison/README.md).

| Branch | Models | Tokens | Cost (CHF) | Time | Fixes / retries | Tests | Review findings | In the browser |
|--------|--------|--------|------------|------|-----------------|-------|-----------------|----------------|
| `…-opus` (merged) | fixed Opus 5.5 | ~25.30 M (Steps, review, close) | ~CHF 7.39 (882 credits) | ~1h 35m | 3 (Step 1 map generator reworked, Step 5 world screen rewritten after an encoding slip, Step 7 Swiss German dates) | pytest 64, npm test 488, check 0, build ok | 0 blocking, 2 should-fix, 2 nits | every Step checked; Large world 60 fps at 820 × 1180 |
| `…-sonnet` (added later) | fixed Sonnet 5.5 (requirements, plan: Opus 5.5) | ~21.92 M (Steps, review, close; sum) | ~CHF 3.26 (386 credits; sum) | ~39 min (Step 1 start → close commit) | none recorded | pytest 63, npm test 501, check 0, build ok | 0 blocking, 3 should-fix, 3 nits | gallery of 13 worlds, Large match, world screen at three sizes, two tabs, old save; Large-world frame rate not measured |
| `…-haiku` | fixed Haiku 5.5 sub-agents, coordinated by Sonnet 5.5; review and close Sonnet 5.5 | ~43.33 M (Steps, review with close; sum; includes the main chat's coordinating turns) | ~CHF 0.82 (97 credits; sum) | ~3h 16m (Step 1 start → close commit) | many: runs stopped early in Steps 3 (twice) and 6, Step 8 stopped to ask, two extra "finish" runs, one run restarted, checks skipped | pytest 70, npm test 382, check 0, build ok | 0 blocking, 3 should-fix, 4 nits | desktop viewport mostly; iPad size, frame rate and full S1–S24 pass not done; Step 7 check run by the coordinator |
| `feature/worlds-and-world-coins` | per Step (Opus Steps 1, 2, 3, 6; Sonnet 4, 5, 7; Haiku 8; Sonnet orchestrator; review two Opus runs + Sonnet) | 86.02 M (Steps, orchestrator, review, close; **measured**; sum) | CHF 22.82 (2,722 credits; **measured**; sum) | ~2h 16m (Step 1 start → close commit) | none recorded | pytest 56, npm test 375, check 0, build ok | 0 blocking, 2 should-fix, 5 nits | all 13 worlds Large at 820 × 1180: 60 fps in the gallery (desktop GPU); room with an older friend; not a real iPad |

Code size of the change (`ui/` + `server/` against the base): Opus 40 files +2,043 / −101;
Sonnet 42 files +2,430 / −103; Haiku 42 files +2,735 / −127; per Step 43 files +2,914 / −148.

**Choice:** the Opus run was chosen by the author and merged into `main`; the author's reason is
not recorded. Headline numbers: Steps, review and close cost ~25.30 M tokens, ~CHF 7.39 (882
credits, estimate) for Opus; ~21.92 M, ~CHF 3.26 (386 credits, estimate) for Sonnet; ~43.33 M,
~CHF 0.82 (97 credits, estimate) for Haiku; 86.02 M, CHF 22.82 (2,722 credits, measured) for
per Step.

### Notes

S7 as built: copies in `.specs/experiments/model-comparison/`; branches kept (not deleted) at the author's request; copies marked NOT INTEGRATED.

**Done (2026-12-07 · Claude Sonnet 5.5)** — Results filled from the runs' specs; the copies of the three other runs and of the shared start are kept in `.specs/experiments/model-comparison/` with a README that compares them and explains how to compare with the Godot game; the `PR:` task: PR opened by the orchestrator for the Opus branch; the four branches stay on git.
---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|------------------|

---

## Review Log

| Date | Reviewer | Scope | Outcome | Findings |
|------|----------|-------|---------|----------|

---

## Definition of Done

- [x] Requirements · Part 1 agreed (S1..S7 testable, open questions answered)
- [x] Plan · Part 2 written; every Step has a goal and tasks
- [x] Implementation · every Step's tasks checked
- [x] Spec closed · moved to `.specs/features/done/`
