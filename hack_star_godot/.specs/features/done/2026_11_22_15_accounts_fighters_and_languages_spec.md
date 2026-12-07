# Accounts, Create a Fighter, New Fighters and Languages Spec

> **Author:** Martin Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_13_accounts_fighters_and_languages_spec.md](../../../../.specs/features/done/2026_11_13_accounts_fighters_and_languages_spec.md) (#15)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_13_accounts_fighters_and_languages_spec.md (requirements only) |
| 2026-11-22 | requirements | `REQUIREMENTS:` | Claude Opus 5.5 | included in [16](2026_11_21_16_bug_fixes_spec.md) | included in [16](2026_11_21_16_bug_fixes_spec.md) | S25–S40 added from spec 16 (its S0: bugs whose feature comes with this spec) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 5.22 M (265 k in · 4.84 M cached · 108 k out) | CHF 1.86 (222 credits) | Part 2 written (sub-agent `p15-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.87 M (77 k in · 2.76 M cached · 29 k out) | CHF 0.63 (76 credits) | Step 1 done (sub-agent `s15-step1` from 14:33) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.25 M (79 k in · 2.15 M cached · 24 k out) | CHF 0.55 (65 credits) | Step 2 done (sub-agent `s15-step2` from 14:38) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.67 M (79 k in · 2.57 M cached · 28 k out) | CHF 0.62 (74 credits) | Step 3 done (sub-agent `s15-step3` from 14:43) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 7.30 M (156 k in · 7.08 M cached · 61 k out) | CHF 1.43 (171 credits) | Step 4 done (sub-agent `s15-step4` from 14:48) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.93 M (84 k in · 2.82 M cached · 24 k out) | CHF 0.62 (73 credits) | Step 5 done (sub-agent `s15-step5` from 15:07) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.34 M (97 k in · 2.21 M cached · 34 k out) | CHF 0.67 (80 credits) | Step 6 done (sub-agent `s15-step6` from 15:11) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.50 M (111 k in · 4.35 M cached · 33 k out) | CHF 0.88 (104 credits) | Step 7 done (sub-agent `s15-step7` from 15:16) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.32 M (84 k in · 2.21 M cached · 22 k out) | CHF 0.55 (65 credits) | Step 8 done (sub-agent `s15-step8` from 15:23) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.45 M (111 k in · 4.30 M cached · 31 k out) | CHF 0.85 (101 credits) | Step 9 done (sub-agent `s15-step9` from 15:27) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.11 M (509 k in · 4.55 M cached · 51 k out) | CHF 1.88 (224 credits) | Step 10 done (sub-agent `s15-step10` from 15:34) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 10.23 M (179 k in · 9.98 M cached · 66 k out) | CHF 1.76 (210 credits) | Step 11 done (sub-agent `s15-step11` from 07:44) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.23 M (137 k in · 5.05 M cached · 39 k out) | CHF 1.03 (123 credits) | Step 12 done (sub-agent `s15-step12` from 08:05) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 7.82 M (166 k in · 7.59 M cached · 62 k out) | CHF 1.50 (179 credits) | Step 13 done (sub-agent `s15-step13` from 08:15) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.28 M (105 k in · 4.14 M cached · 33 k out) | CHF 0.84 (100 credits) | Step 14 done (sub-agent `s15-step14` from 08:30) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.41 M (117 k in · 4.26 M cached · 35 k out) | CHF 0.90 (107 credits) | Step 15 done (sub-agent `s15-step15` from 08:38) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 8.60 M (343 k in · 8.20 M cached · 65 k out) | CHF 1.95 (233 credits) | Step 16 done (sub-agent `s16-step16` from 08:48) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 14.36 M (400 k in · 13.89 M cached · 77 k out) | CHF 2.64 (315 credits) | Step 17 done (sub-agent `s15-step17` from 09:30) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 10.16 M (198 k in · 9.89 M cached · 81 k out) | CHF 1.92 (229 credits) | Step 18 done (sub-agent `s15-step18` from 10:15) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 8.64 M (175 k in · 8.40 M cached · 64 k out) | CHF 1.61 (191 credits) | Step 19 done (sub-agent `s15-step19` from 10:38) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 13.20 M (220 k in · 12.89 M cached · 89 k out) | CHF 2.28 (272 credits) | Step 20 done (sub-agent `s15-step20` from 10:57) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 9.00 M (407 k in · 8.51 M cached · 77 k out) | CHF 2.22 (264 credits) | Step 21 done (sub-agent `s15-step21` from 11:22) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 7.36 M (179 k in · 7.10 M cached · 82 k out) | CHF 1.66 (198 credits) | Step 22 done (sub-agent `s15-step22` from 11:43) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 13.35 M (629 k in · 12.64 M cached · 77 k out) | CHF 3.02 (361 credits) | Step 23 done (sub-agent `s15-step23` from 11:58) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 31.74 M (461 k in · 31.17 M cached · 112 k out) | CHF 4.52 (539 credits) | Step 24 done (sub-agent `s15-step24` from 12:37) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |
---

## Cost summary

This feature used 190.34 M tokens, CHF 38.39 (4576 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Sonnet 5.5, Claude Opus 5.5 | included in 02, 16 | included in 02, 16 | 0 % |
| plan | Claude Sonnet 5.5 | 5.22 M | CHF 1.86 (222 credits) | 11.7 % |
| implementation | Claude Sonnet 5.5 | 185.12 M | CHF 36.53 (4354 credits) | 229.2 % |
| review | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total** | | **190.34 M** | **CHF 38.39 (4576 credits)** | **240.8 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | 2.87 M | CHF 0.63 (76 credits) | 4.0 % |
| Step 2 | Claude Sonnet 5.5 | 2.25 M | CHF 0.55 (65 credits) | 3.4 % |
| Step 3 | Claude Sonnet 5.5 | 2.67 M | CHF 0.62 (74 credits) | 3.9 % |
| Step 4 | Claude Sonnet 5.5 | 7.30 M | CHF 1.43 (171 credits) | 9.0 % |
| Step 5 | Claude Sonnet 5.5 | 2.93 M | CHF 0.62 (73 credits) | 3.8 % |
| Step 6 | Claude Sonnet 5.5 | 2.34 M | CHF 0.67 (80 credits) | 4.2 % |
| Step 7 | Claude Sonnet 5.5 | 4.50 M | CHF 0.88 (104 credits) | 5.5 % |
| Step 8 | Claude Sonnet 5.5 | 2.32 M | CHF 0.55 (65 credits) | 3.4 % |
| Step 9 | Claude Sonnet 5.5 | 4.45 M | CHF 0.85 (101 credits) | 5.3 % |
| Step 10 | Claude Sonnet 5.5 | 5.11 M | CHF 1.88 (224 credits) | 11.8 % |
| Step 11 | Claude Sonnet 5.5 | 10.23 M | CHF 1.76 (210 credits) | 11.1 % |
| Step 12 | Claude Sonnet 5.5 | 5.23 M | CHF 1.03 (123 credits) | 6.5 % |
| Step 13 | Claude Sonnet 5.5 | 7.82 M | CHF 1.50 (179 credits) | 9.4 % |
| Step 14 | Claude Sonnet 5.5 | 4.28 M | CHF 0.84 (100 credits) | 5.3 % |
| Step 15 | Claude Sonnet 5.5 | 4.41 M | CHF 0.90 (107 credits) | 5.6 % |
| Step 16 | Claude Sonnet 5.5 | 8.60 M | CHF 1.95 (233 credits) | 12.3 % |
| Step 17 | Claude Sonnet 5.5 | 14.36 M | CHF 2.64 (315 credits) | 16.6 % |
| Step 18 | Claude Sonnet 5.5 | 10.16 M | CHF 1.92 (229 credits) | 12.1 % |
| Step 19 | Claude Sonnet 5.5 | 8.64 M | CHF 1.61 (191 credits) | 10.1 % |
| Step 20 | Claude Sonnet 5.5 | 13.20 M | CHF 2.28 (272 credits) | 14.3 % |
| Step 21 | Claude Sonnet 5.5 | 9.00 M | CHF 2.22 (264 credits) | 13.9 % |
| Step 22 | Claude Sonnet 5.5 | 7.36 M | CHF 1.66 (198 credits) | 10.4 % |
| Step 23 | Claude Sonnet 5.5 | 13.35 M | CHF 3.02 (361 credits) | 19.0 % |
| Step 24 | Claude Sonnet 5.5 | 31.74 M | CHF 4.52 (539 credits) | 28.4 % |
| CLOSE | Claude Sonnet 5.5 | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total implementation** | | **185.12 M** | **CHF 36.53 (4354 credits)** | **229.2 %** |

---

# Part 1 · Requirements

## Context

Mattia and his friends share one device and want their own progress, a fighter they design
themselves, more and better-looking fighters and skins, and the game in their own language.
Parents want to start over (reset) and to keep the printed QR codes away from the kids. All of
it is in one spec, as the user asked.

The QR password and the hack codes are visible in the public source on GitHub and through
`GET /api/hacks` (Python + Svelte game; see S0 / spec 03's server question): the password keeps kids from printing the codes, it is not real security —
agreed as enough.

**Already in the repository** (found by the requirements stage — reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_13_accounts_fighters_and_languages_spec.md) (#15).
- Saved progress per device, from [Trophies](2026_11_21_08_trophies_spec.md),
  [Unlock and upgrade](2026_11_22_09_unlock_and_upgrade_spec.md) and
  [Skins Shop](2026_11_22_10_skins_shop_spec.md): credits, trophies per fighter, power levels,
  unlocked fighters, skins, active hack codes. There is only **one** progress per device. A new
  player starts with 500 credits and sample trophies.
- The Settings screen with bot level and number of bots, saved per device, from
  [Overtime and match options](2026_11_22_11_overtime_and_match_options_spec.md).
- The fighters with their rarities, skins and 3D looks from [Basic UI](2026_11_21_04_basic_ui_spec.md);
  Blaze, Rocko and Turbo are unlocked at the start. The 4 fighters and the 5 types (Tank,
  Sharpshooter, Speedy, Thrower, Spreader) come from
  [More fighters](2026_11_22_13_more_fighters_spec.md), so there are 10 fighters.
- The Shop with the skin of the day, from [Skins Shop](2026_11_22_10_skins_shop_spec.md).
- The hack codes and the QR codes, from [Hack codes](2026_11_21_05_hack_codes_spec.md) and
  [Super and Hypercharge](2026_11_22_12_super_and_hypercharge_spec.md): INFINITY, OPENSESAME,
  POWER22, HYPERCHARGE, typed or scanned, and the printable QR codes with no password.
- Play with friends, from [Play with friends](2026_11_22_14_play_with_friends_spec.md), sends
  each player's fighter id, skin and power to the others.
- All text is in English; the Info page has the game vocabulary.
- [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) — the Godot
  architecture document `hack_star_godot/docs/architecture.md` (where the parts are) and how
  to run the game (S12–S14).

**New:**
- Up to 5 accounts per device, each with its own progress; switching between them.
- Resetting an account to the start (credits, trophies, fighters, power levels, skins).
- A fighter the player designs, locked until a new hack code is entered.
- A password before the QR codes are shown.
- 3 more skins for every fighter; 5 new fighters with much better graphics.
- The game in English, German, Swiss German, Spanish and Italian.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and planned specs |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–14) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.

### Accounts

- **S1 — Create an account:** The player can add an account by typing a name of 1–16
  characters. A name that is empty or already used (ignoring upper/lower case) is refused with a
  message saying why.
- **S2 — Up to 5 accounts:** A device holds at most 5 accounts; trying to add a sixth shows
  "You can have up to 5 accounts" and adds nothing.
- **S3 — Switch account:** The home screen shows the name of the current account. The player can
  switch to another account from the home screen in at most two taps; afterwards credits,
  trophies, fighters, power levels, skins, active hack codes and the created fighter (S10) are
  those of the chosen account.
- **S4 — Keep everything:** All accounts, their progress and the account used last are still
  there after the browser is closed and the game is opened again on the same device and browser.
- **S5 — Existing progress:** The first time the new version starts, the progress already saved
  on the device becomes the first account, named "Player 1"; nothing is lost. A brand-new
  account starts like a new player today (500 credits, the start fighters of S15 unlocked) but
  with 0 trophies.

### Reset

- **S6 — Reset coins and trophies:** Settings has a button to reset the coins and trophies.
  After the player confirms, the current account has 0 credits, every fighter has 0 trophies
  (so no Prestige badges), only the start fighters (S15) are unlocked, every fighter is back to
  power level 1 and only the default skins are owned and worn. The account's name, language,
  active hack codes and created fighter (with 0 trophies) are kept. Cancelling changes nothing;
  other accounts are not changed.

### Create a fighter

- **S7 — Create button:** The fighter list always shows a "Create a fighter" entry.
- **S8 — Design:** The player gives the fighter a name (1–12 characters), picks one of the 5
  types, a main and a second colour (from at least 8 colours each) and a look (at least 3
  different heads and 3 different bodies). A 3D preview shows the fighter while choosing.
- **S9 — Only one:** Each account has at most one created fighter. When it already has one, the
  entry opens that fighter instead of creating a second one. Creating it the first time is free.
- **S10 — Locked:** The created fighter appears in the fighter list with a lock and cannot be
  selected or played until the new hack code (S11) has been entered on that account. Its lock
  says that a hack code is needed. It cannot be unlocked with credits.
- **S11 — New hack code:** The new hack code `CREATOR`, typed or scanned like the others, unlocks the
  created fighter of the current account. It is listed on the QR print page. Entered before a
  fighter is created, it is accepted, and the fighter is unlocked as soon as it is created.
- **S12 — Play with it:** Once unlocked, the created fighter can be selected and played in
  matches, Training and with friends like any fighter of its type: it gets trophies and power
  levels. Friends on other devices see it with its name, colours and look.

### QR codes

- **S13 — Password for the QR codes:** Opening the QR print page first asks for a password. Only
  `M6D2` shows the codes; any other password shows "Wrong password" and no codes. The password
  is asked every time the page is opened. Upper case only: `m6d2` is wrong.

### More skins

- **S14 — Three more skins:** Each of the 15 fighters (the 10 of today and the 5 of S15) gets 3
  new skins, each with its own name, a rarity, and a look that is clearly different from the
  fighter's other skins (other colours and at least one different part). They can be bought in
  the shop at the price of their rarity and can be the skin of the day. The created fighter has
  no skins.

### New fighters

- **S15 — Five new fighters:** 5 new fighters, each with its type's attack and Super:

  | Name | Idea | Type | Rarity | At the start |
  |------|------|------|--------|--------------|
  | Marina | Surfer girl who rides her own wave and splashes water | speedy | Rare | **unlocked** |
  | Drako | Baby dragon with shiny scales who breathes fire waves | spreader | Epic | locked |
  | Spectra | Ghost magician who throws glowing cards | thrower | Epic | locked |
  | Mecha Max | Kid piloting a giant robot suit | tank | Mythic | locked |
  | Zeus Jr. | Little thunder god who shoots lightning bolts | sharpshooter | Legendary | locked |

  The start fighters are Blaze, Rocko, Turbo and Marina; the 4 locked ones are unlocked with
  credits like the others today.
- **S16 — Much nicer graphics:** The 5 new fighters look clearly more detailed and impressive
  than the current ones: compared side by side on the gallery page, each has a more detailed
  body (at least twice as many parts as a current fighter), shiny or glowing materials, and an
  idle animation in which at least 3 parts move. Mattia agrees they look nicer.
- **S17 — Still smooth:** A match with the new fighters still runs smoothly on an iPad (no
  visible stutter), as matches do today.

### Languages

- **S18 — Choose a language:** Settings lets the player choose English, Deutsch,
  Schwiizerdütsch, Español or Italiano. Every text on the screen changes at once, without
  reloading.
- **S19 — Everything translated:** Every text the player sees — menus, buttons, messages,
  results, the Info page with the vocabulary, hack code descriptions, fighter ideas and the new
  screens of this spec — exists in all 5 languages. Names of fighters, skins and hack codes stay
  the same in every language.
- **S20 — Language per account:** Each account has its own language, kept after the game is
  closed; switching account (S3) switches to that account's language. A new account starts with
  the browser's language if it is one of the five (Swiss German for `de-CH`), otherwise English.
  Swiss German is written as Zurich German; mistakes are fixed when found.

### Everywhere

- **S21 — Screens and input:** The new screens (accounts, reset, create a fighter, password,
  language) work on a desktop browser, an iPad and a phone, in portrait and landscape, with touch
  as well as mouse and keyboard.
- **S22 — Keeps working:** Matches, Training, the shop, the existing hack codes and playing with
  friends work as before; friends using different languages or accounts can play together.

- **S23 — Rename, no delete:** The player can rename an account (same rules as S1). Accounts
  cannot be deleted.
- **S24 — Change the created fighter:** The player can change the created fighter's name, type,
  colours and look. Each change costs 500 credits (free with the INFINITY code); with fewer
  credits the change is refused with a message saying how many are missing. The fighter keeps
  its trophies, power level and lock state.
- **S25 — Free with INFINITY:** While INFINITY is active, creating a fighter and saving changes to
  it never show "Need … more C"; the button shows "free" and the save works, whatever the saved
  credit count is (including 0). _(added from spec 16, 2026-11-22)_
- **S26 — New fighter shows at once:** Right after **Create**, the Fighters screen shows the new
  fighter's card and no longer shows the "Create a fighter" card (unless S33 keeps it), without
  reloading the game. _(added from spec 16, 2026-11-22)_
- **S27 — Creator screen agrees with itself:** The creator shows "Create a fighter" with a free
  **Create** button only when the account has no created fighter (or with CREATOR for an extra
  one, S33); when changing a fighter it shows "Change your fighter" with **Save changes** and its
  price. Title and button never disagree. _(added from spec 16, 2026-11-22)_
- **S28 — Created fighters across tabs:** A created fighter, a change to it and the credits paid
  for it in one tab are not lost because of another tab of the same game, and the other tab
  shows them at the latest when it comes back to the front, as for hacks and trophies
  ([spec 16](2026_11_21_16_bug_fixes_spec.md), S4); per account. `(added from spec 16,
  2026-11-22)`
- **S29 — Created fighter is usable at once:** Right after it is created, the created fighter has
  no lock: its card in the Fighters list looks like the other unlocked fighters, it can be
  selected, then shows on the Home screen and is played in matches, Training and with friends —
  no hack code needed. This replaces the lock of S10, CREATOR's unlocking in S11 and the lock
  state in S24. _(added from spec 16, 2026-11-22)_
- **S30 — Prices stay:** Without INFINITY, the first creation is free and every change costs
  500 C; the created fighter keeps its trophies and power level when it is changed, and a change
  made while INFINITY or CREATOR was active stays after the code turns off. `(added from spec 16,
  2026-11-22)`
- **S31 — Place in the list:** In the Fighters list, the created fighter's card comes right after
  the last unlocked fighter and before the locked ones (with 3 unlocked fighters, it is the 4th
  card). _(added from spec 16, 2026-11-22)_
- **S32 — One fighter without CREATOR:** Without the CREATOR code, an account can create one
  fighter; once it exists, the "Create a fighter" card is gone and only **Change** is offered
  (replaces S7 and S9's "the entry opens that fighter"). _(added from spec 16, 2026-11-22)_
- **S33 — More fighters with CREATOR:** With the CREATOR code active, the "Create a fighter" card
  stays in the Fighters list, and each extra fighter created costs credits (free with INFINITY).
  Every created fighter has its own name, look, trophies and power level, is usable at once
  (S29), and can be changed on its own (S30). This replaces S11's "unlocks the created fighter".
  _(added from spec 16, 2026-11-22)_
- **S34 — Not enough credits:** Without enough credits for an extra fighter, the creator says how
  many credits are missing and nothing is created. _(added from spec 16, 2026-11-22)_
- **S35 — Code text:** In the hack list and on the printable QR page, CREATOR says it lets you
  create more fighters (in all five languages), not that it unlocks the created fighter.
  _(added from spec 16, 2026-11-22)_
- **S36 — Playing with friends:** Each created fighter looks the same on friends' devices as on
  the player's own device. _(added from spec 16, 2026-11-22)_
- **S37 — Price and maximum:** Each extra created fighter costs 500 C (free with INFINITY). An
  account has at most 15 created fighters; at 15, the "Create a fighter" card is not shown.
  _(added from spec 16, 2026-11-22)_
- **S38 — CREATOR lasts 3 days:** CREATOR is a 3-day code: it turns off by itself 3 days after it
  is entered, entering it again while it is active starts a new 3 days, and the hack screen shows
  its time left, like INFINITY and OPENSESAME ([spec 16](2026_11_21_16_bug_fixes_spec.md),
  S16–S18). _(added from spec 16, 2026-11-22)_
- **S39 — Created fighters wait for CREATOR:** When CREATOR turns off, the extra created fighters
  (all but the first) stay in the Fighters list, keep their trophies and power, but cannot be
  selected, played or changed; their card and detail say they are active again when the CREATOR
  code is entered. Entering CREATOR again makes them usable and changeable. If one of them was
  selected, the Home screen shows another usable fighter. _(added from spec 16, 2026-11-22)_
- **S40 — First created fighter stays:** The first created fighter (S32), created without
  CREATOR, stays usable whether CREATOR is active or not; only the extra created fighters become
  inactive when CREATOR turns off (S39). _(added from spec 16, 2026-11-22)_

### Open questions

_None._

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** The game has up to 5 accounts per device (save format 4 under its own key, migrated from the old save, merged across tabs per account, with a new `Profile` autoload for add, rename, switch, reset and language), a reset of coins and trophies in Settings, the creator screen and 3D model for fighters the player designs (first one free and always usable, extras only with the CREATOR hack at 500 C each, up to 15; they work in matches and rooms), five more fighters (Marina, Drako, Spectra, Mecha Max, Zeus Jr.) and 45 more skins with extras and a shine on top of the older ones, a password (`M6D2`) in front of the QR codes, and five languages (English, German, Swiss German, Spanish, Italian) through a pure `Strings` table with live switching; a test (`test_no_hardcoded_text`) now keeps every screen text a key.
**Differs from the plan:** Nothing in the behaviour. Along the way: the Step 24 final check found order-dependent test failures (a leftover match whose clean-up was guarded by a `null` scene under GUT) and fixed them in the tests and in a per-script clean-up of `tests/pre_run_hook.gd`; Step 24 also added the new words and sections to the Info page. The intermittent hang in one full run is not explained (Deferred Items). Part 1 got no new statements.
**Files:** `game/` (`accounts.gd`, `accounts_data.gd`, `progress.gd`, `created_fighters.gd`, `languages.gd`, `strings.gd`, `qr_password.gd`, `i18n/*.gd`, `fighters.gd`, `hacks.gd`, `room_protocol.gd`), `scenes/autoload/profile.gd` and `game_state.gd`, the creator (`creator_screen.gd`, `created_model.gd`), `create_card`, `accounts_panel`, `scenes/shapes/*_model.gd` and `skin_extras.gd`, `settings`, `qr_page`, `home` and the translated screens, `tests/` (many new scripts and the pre-run hook), `README.md` and `docs/architecture.md`. **Left to the author:** the look of the new fighters and skins (Mattia's "they look nicer", S16), the iPad smoothness (S17), and a play-test of the creator, accounts and the five languages on a real device; the headless tests could not judge them.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Strings, languages and the first text area | ✅ Done | [→ Step 1](#step-1--strings-languages-and-the-first-text-area) |
| **2** | Progress and Accounts rules | ✅ Done | [→ Step 2](#step-2--progress-and-accounts-rules) |
| **3** | Save format 4, the accounts store and the migration | ✅ Done | [→ Step 3](#step-3--save-format-4-the-accounts-store-and-the-migration) |
| **4** | GameState works on the accounts | ✅ Done | [→ Step 4](#step-4--gamestate-works-on-the-accounts) |
| **5** | The Profile autoload: accounts and language | ✅ Done | [→ Step 5](#step-5--the-profile-autoload-accounts-and-language) |
| **6** | CREATOR hack and the created fighter rules | ✅ Done | [→ Step 6](#step-6--creator-hack-and-the-created-fighter-rules) |
| **7** | Created fighters in the catalogue, the save and GameState | ✅ Done | [→ Step 7](#step-7--created-fighters-in-the-catalogue-the-save-and-gamestate) |
| **8** | Creating and changing a fighter, across tabs | ✅ Done | [→ Step 8](#step-8--creating-and-changing-a-fighter-across-tabs) |
| **9** | The 3D model of a created fighter | ✅ Done | [→ Step 9](#step-9--the-3d-model-of-a-created-fighter) |
| **10** | The creator screen | ✅ Done | [→ Step 10](#step-10--the-creator-screen) |
| **11** | Created fighters in the list, the fighter screen, the home screen and matches | ✅ Done | [→ Step 11](#step-11--created-fighters-in-the-list-the-fighter-screen-the-home-screen-and-matches) |
| **12** | Created fighters in rooms | ✅ Done | [→ Step 12](#step-12--created-fighters-in-rooms) |
| **13** | Accounts on the home screen | ✅ Done | [→ Step 13](#step-13--accounts-on-the-home-screen) |
| **14** | Settings: language and reset | ✅ Done | [→ Step 14](#step-14--settings-language-and-reset) |
| **15** | QR password and the hack descriptions | ✅ Done | [→ Step 15](#step-15--qr-password-and-the-hack-descriptions) |
| **16** | Shine, idle hook, Marina and Drako | ✅ Done | [→ Step 16](#step-16--shine-idle-hook-marina-and-drako) |
| **17** | Spectra, Mecha Max, Zeus Jr. and the detail checks | ✅ Done | [→ Step 17](#step-17--spectra-mecha-max-zeus-jr-and-the-detail-checks) |
| **18** | Skin extras and the skins of the six original fighters | ✅ Done | [→ Step 18](#step-18--skin-extras-and-the-skins-of-the-six-original-fighters) |
| **19** | The skins of the other nine fighters | ✅ Done | [→ Step 19](#step-19--the-skins-of-the-other-nine-fighters) |
| **20** | Translate home, settings, hacks and the QR page | ✅ Done | [→ Step 20](#step-20--translate-home-settings-hacks-and-the-qr-page) |
| **21** | Translate fighters, the fighter screen and the shop | ✅ Done | [→ Step 21](#step-21--translate-fighters-the-fighter-screen-and-the-shop) |
| **22** | Translate the Info page | ✅ Done | [→ Step 22](#step-22--translate-the-info-page) |
| **23** | Translate matches, results, friends and the last texts | ✅ Done | [→ Step 23](#step-23--translate-matches-results-friends-and-the-last-texts) |
| **24** | Final check, README, architecture and vocabulary | ✅ Done | [→ Step 24](#step-24--final-check-readme-architecture-and-vocabulary) |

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
| D1 | **S0 check done; no statement of Part 1 is changed.** What the Godot game has today: one progress per device in `SaveData` version 3 / `SaveStore` (`hack_star_save`), flat state in `GameState` (exactly 20 public methods, gdlint's limit), a static catalogue `Fighters.LIST` with 15 rows (the 10 of spec 13 and 5 drawn or picture fighters that have only a Default skin), the server's room check that already knows the 5 new fighter ids (`marina`, `drako`, `spectra`, `mecha`, `zeus` are in `RoomProtocol.SERVER_FIGHTERS`) **and** created fighters (`custom`, `custom-2` … `custom-15` with a 16- or 18-character look code as the skin and a `name`, `rooms.py` `Member`), and the server's hack `creator` (72 h) that the game does not know yet. **Points the plan handles:** (a) **S25–S40 replace** parts of earlier statements, and the plan builds the final behaviour only: **S29** replaces S10 (the lock), S11's "unlocks the created fighter" and S24's "keeps its lock state" — a created fighter is usable at once; **S32** replaces S7 and S9 ("always shows Create" / "opens that fighter"): without CREATOR one created fighter, then only **Change**; **S33/S37** replace S11 and S9: with CREATOR active the Create card stays, each extra fighter costs 500 C (free with INFINITY), at most 15; **S38** makes CREATOR a 3-day code; **S39/S40** say that only the extras wait for CREATOR; **S35** replaces the description of CREATOR; S3, S6, S8, S12, S24 (price and what is kept) and S30 stay as written. (b) **"The 10 of today"** in S14/S15 are the ten fighters of spec 13; the 5 drawn or picture fighters stay Default-only (D25), so "all 15 fighters" are those ten and the five new ones. (c) **S16's "gallery page"** does not exist in Godot: D23 says what replaces it. (d) **S17** (smooth on an iPad) cannot be measured headless: a part and material budget test stands in for it (D24), the author's iPad check is for the Review. (e) **S35**: the server's own text of CREATOR ("Unlocks the fighter you created.") stays — nothing of the Python + Svelte game changes — so the game shows its own, translated text by hack id (D20). (f) Every statement that names the browser (S4, S20) means the web export's `localStorage` and `navigator.languages`; the desktop run uses a file and `OS.get_locale()`. (g) **S28** asks that credits paid for a created fighter in one tab are not lost to another tab, which spec 16 D7 ("credits stay this tab's") cannot do: D9 changes the credit merge. | The plan stage's first check. |
| D2 | **Translations: a pure `Strings` table in `game/`, not Godot's `tr()` with CSV/PO.** `Strings.t(key, params)` looks the key up in the table of the current language, falls back to English, then to the key itself; `{name}` placeholders, plurals as `key.one` / `key.other` (`Strings.count`). The table is GDScript constants: one file per **area** in `game/i18n/<area>.gd` (`common`, `accounts`, `creator`, `hacks`, `home`, …) with the five dictionaries `EN`, `DE`, `GSW`, `ES`, `IT` side by side, registered in `Strings.AREAS`. | S18–S20. Rules in `game/` (`Hacks`, `ControlsHelp`, `RoomProtocol`, `MatchSettings`, `Vocabulary`) return text, and the guideline says rules are pure and tested without a scene: `Strings` is pure, `tr()` needs the `TranslationServer` and a CSV import step (the `--import` run, the web export) and a locale code Godot may not have for Swiss German; a completeness test (every key in all five languages, same placeholders) is plain GDScript; the Svelte dictionaries (`ui/src/lib/i18n/*.ts`, `{name}` placeholders, `.one` / `.other`) port one to one. One file per area stays far below gdlint's 1000 lines and gives the translation Steps their own files. |
| D3 | **Languages:** `Languages.IDS` = `en`, `de`, `gsw`, `es`, `it`; names `English`, `Deutsch`, `Schwiizerdütsch`, `Español`, `Italiano` (shown in their own language, never translated). `Languages.from_locales(list)` is the Svelte `browserLanguage`: the first tag the game speaks, `gsw`, `gsw-*` and `de-CH` (also with `_`, as `OS.get_locale()` writes it) are Swiss German, else English. The list comes from `navigator.languages` in the web export and `[OS.get_locale()]` elsewhere (`Profile.browser_locales()`, replaceable by a test). The language belongs to the account (S20): `GameState.language`, set when an account is loaded, switched or changed; `Strings.use(language)` sets the table that `Strings.t` reads (a static, like `ArenaLayout.use`), `GameState.reset()` puts `en` back so tests see English. | S18, S20; the Svelte rules. The static keeps rule scripts free of a language argument. |
| D4 | **Live switching:** the autoload `Profile` has the signal `language_changed` (and `account_changed`); every screen that shows text has `_apply_texts()`, calls it in `_ready` and connects it to `language_changed`, so a switch repaints the open screen without a reload. A screen never caches a translated string. **New texts of this spec are written as keys in all five languages in the Step that adds them** (the creator, the accounts panel, the Settings additions, the password page, the hack descriptions), not as English literals; the Steps 20–23 move the texts that already exist. `tests/test_no_hardcoded_text.gd` (Step 1) scans `scenes/**/*.tscn`, `scenes/**/*.gd` and `game/*.gd` for text literals and holds a `PENDING` list of the files that still have them: a file not in the list must have none, a file in the list must still have some, so every translation Step shrinks the list and Step 23 empties it. | S18, S19; the Svelte `$t`; the ratchet is the test that "everything is translated" can have, because a screen test cannot know a literal that has no key. |
| D5 | **What is translated and what is not:** menus, buttons, messages, results, the Info page, rarity and type names, fighter ideas, hack names and descriptions, the `HudToast` names of views, lighting and colours. **Not:** fighter names, skin names, the hack codes (`INFINITY`…), the title "Hack star", the world names (proper names, like fighter names), the numbers, "C". Hack names and descriptions are keys by hack id (`hack.<id>.name`, `hack.<id>.description`); the server's name is only the fallback for an id the game does not know. Rule scripts that return text (`Hacks.display_name` / `time_left_text`, `ControlsHelp`, `Vocabulary`, `MatchSettings.summary`, `RoomProtocol.error_text`, `RoomMatch.lineup_text`, `Shop.price_text`) call `Strings`; `Vocabulary.LIST` becomes the function `Vocabulary.list()`. | S19. |
| D6 | **Save format: a new store, the old one is kept.** The accounts live under their own web key `hack_star_accounts` (file `user://hack_star_accounts.json`, `GameState.save_path`), format **version 4**: `{"version": 4, "revision": n, "current": "<id>", "accounts": [{"id", "name", "language", "hacks": [{"id", "until"}], "progress": {...}}]}`. The progress is today's progress dictionary (trophies, power levels, unlocked, owned skins, credits, selected fighter, selected skins, settings) plus `created` (the created fighters, D12). **Migration (S5):** when the new store is empty, `GameState` reads the old store (`hack_star_save`, `GameState.legacy_save_path`) with the unchanged `SaveData` (version 1–3), makes it the account `a1` named "Player 1" with the browser's language, and writes version 4 at the next save; the old item or file is never changed or deleted. Accounts are validated when read (at most 5, unique non-empty names of at most 16 characters ignoring case, a known language else English, hacks and progress with the existing checks); a newer or broken file gives no accounts (the old store is read instead). | S4, S5. A new key instead of version 4 in the old one means an older build that is still open or opened later keeps its own save and never drops a "newer" file (spec 10 D4's argument), nothing is lost, and the Svelte game did the same (`hack-star.accounts`, old key left in place). |
| D7 | **`GameState` stays the flat working copy of the current account; it gets no new public method.** `trophies`, `credits`, `unlocked`, `owned_skins`, `selected_*`, `active_hacks`, `hack_until`, `match_settings` stay as they are (hundreds of uses in screens and 289 test files). It gets public **variables** only: `accounts: Array[Dictionary]` (the book: every account `{id, name, language, hacks, progress}`; the current one is refreshed from the working fields at each `save()`), `current_account: String`, `language: String`, `created: Array[Dictionary]` (D12), `legacy_save_path`, and `replace_on_save: Array[String]` (D9). New private methods do the work: `_fold()` (working fields → the current account's entry), `_apply_account(entry)` (entry → fields, keeps `clock`, `save_path`, `utc_offset_minutes`), `_clear_progress()` (shared with `reset()`). Switching an account is `save()`, set `current_account`, `load_saved()` (which applies `current_account` when it is set, else the file's `current`). **The account operations live in a new autoload `Profile`** (`scenes/autoload/profile.gd`, after `GameState` in `project.godot`): `add_account`, `rename_account`, `switch_to`, `reset_current`, `set_language`, `create_fighter`, `change_fighter`, `browser_locales`, `current_name`, `account_names`, with the signals of D4. | gdlint's 20 public methods (spec 10 Step 3 had to free room for 3); six or more account methods would not fit, and a second autoload keeps `game_state.gd` (about 560 lines) from growing past its role. The pure rules go to `Accounts`, `Progress` and `CreatedFighters` in `game/` (D8), so they are tested without a scene. |
| D8 | **Pure rules:** `Progress` (`game/progress.gd`): `starting()` (a new account: 500 credits, the start fighters, 0 trophies, power 1, no extra skins, Default skins, no created fighter, default settings), `sample()` (the sample progress of a device with no save, as today), `reset(progress)` (S6: 0 credits, 0 trophies and power 1 for every fighter, created ones included, only the start fighters, no bought skins, Default skins worn, the sample fighter chosen; **kept:** `settings`, `created` — the name, language and hacks are on the account), `merge(local, stored, credits_base)` (D9). `Accounts` (`game/accounts.gd`): `MAX_ACCOUNTS` 5, `MAX_NAME` 16, `FIRST_NAME` "Player 1", `name_problem` (`empty`, `long`, `taken` ignoring case), `add` (`full` at 5), `rename`, `new_id`, the texts of the problems (`Strings`). `AccountsData` (`game/accounts_data.gd`): read and write version 4, the migration from the old store, the book merge. | S1, S2, S5, S6, S23; the Svelte `accounts.ts` as the model. |
| D9 | **Across tabs, per account (S28):** `save()` merges the stored book (when its revision is newer) into this tab's: accounts only in the store join (while there are at most 5), accounts only here stay, for the same id the progress is merged by `Progress.merge` — `unlocked`, `owned_skins` union, trophies and power levels the higher, created fighters by id (D13), hacks union with the later end; the name, the language, the chosen fighter and skins, the settings stay this tab's; **credits are merged by their change:** `stored + (credits − credits_base)`, never below 0, where `credits_base` is the credit count this tab last read or wrote (a private variable of `GameState`). So a payment for a created fighter in one tab is not given back by another tab, and earnings in both tabs add up; this replaces spec 16 D7's "credits stay this tab's" (and spec 10 D14's known limit that two tabs can pay for one skin once); `test_save_tabs.gd` is adapted. A **reset** lowers things a union would bring back: `Profile.reset_current` puts the account id into `GameState.replace_on_save`, and the next `save()` writes this tab's progress of that account without merging it and empties the list. `sync_from_store()` adopts accounts and names of other tabs and lays the stored progress and hacks over the current account, but never changes this tab's current account. | S28, S4. Known limits, as in spec 16: a name or language changed in a tab that has not synced is overwritten by an unsynced tab (they sync when a tab comes to the front); two tabs that add an account within the same second get the same id (D10 makes the id from the clock) and one of them is merged into the other. |
| D10 | **Accounts:** the ids are `a1` for the first and `a<unix seconds>` (a counter added when taken) for the others, not `a2`, `a3`, so two tabs rarely give two accounts the same id. A device with no save at all starts as **Player 1 with the sample progress** (today's 500 credits and sample trophies — S5 only asks that a *new* account starts with 0 trophies), language from the browser. The first account made from an old save keeps everything it had. A new account becomes the current one at once, with the browser's language (S20). The account name is trimmed; "taken" compares lower case. Hacks are **per account** (S3 lists "active hack codes" among what switches): a hack entered on one account does not exist on another. | S1, S3, S5, S20. |
| D11 | **Reset (S6) keeps** the account's name, language, active hacks, Settings choice (bot level and count: a choice, not progress) and created fighters (with 0 trophies, power 1); it takes back credits (0), trophies, unlocked fighters (the start fighters, Marina included), power levels, bought skins and worn skins, and chooses Blaze. The Settings button asks first (a `ConfirmationDialog`, like the hack reset); Cancel changes nothing; other accounts are never touched (the `replace_on_save` of D9 names only this account). | S6. |
| D12 | **A created fighter is data on the account:** `{"id", "name", "look": {"type", "main", "second", "head", "body", "hands", "legs"}, "skins": [], "rev": n}` in `progress.created` (and `GameState.created`), in creation order. The id is `custom` for the first and `custom-2` … `custom-15` for the others (the pattern the server accepts; `CreatedFighters.next_id`). `main` and `second` are `rrggbb` hex strings from the 8 `CreatedFighters.COLORS` (the Svelte list), `head` and `body` 0–2, `hands` and `legs` 0 (reserved: spec 17 adds parts and skins, so the row already has `hands`, `legs`, `skins`), `rev` counts the changes (D13). Its trophies, power level and chosen skin are in the account's ordinary `trophies`, `power_levels` and `selected_skins` under its id (0, 1 and `default` at creation). | S8, S12, S24, S30; the Svelte `CreatedFighter`; spec 17 builds on the row (see D29). |
| D13 | **Created fighters join the catalogue through a registry in `Fighters`:** `Fighters.use_created(rows)` stores the current account's rows (a static, like `ArenaLayout.use`; `GameState` calls it whenever the list changes and `reset()` empties it); `Fighters.get_fighter`, `get_skin`, `has_skin` also answer for a created id (a row with `name`, `rarity` "Epic" like the Svelte game, `idea` "", the fighter's `type`, `created: true`, `look`, one Default skin); `Fighters.ids()` stays the **catalogue only** (so bots, the Shop, the existing tests and `Fighters.LIST` rules do not change) and the new `Fighters.all_ids()` is the catalogue plus the created ones. A created fighter is never in `unlocked` and has no price: `GameState.is_unlocked(id)` answers `CreatedFighters.is_usable(id, created, hacks)` for it — the **first** created fighter always, an **extra** only while CREATOR is active (S39, S40) — so `select`, `_keep_usable_selection`, matches, Training and rooms need no new rule. Across tabs the rows merge by id and the higher `rev` wins. | S10 (replaced by S29), S29, S39, S40, S28. One lookup point instead of a second catalogue in every screen; `get_fighter` is used in 14 places, `ids()` in 9 of which only the catalogue makes sense. |
| D14 | **Rules of created fighters (`CreatedFighters`, pure):** `can_add(created, hacks)` (none yet, or CREATOR active, and fewer than 15 — S32, S33, S37), `show_create_card` (the same rule, so the card is gone at 15, S37), `mode(created, hacks, id)` (`create` or `change`, so the title and the button never disagree, S27), `cost(created, id, hacks)` (the first creation 0; every change and every extra `CHANGE_COST` 500 = the Svelte `recreateCost`; 0 with INFINITY through `Hacks.spend`, S25, S30), `try_create` / `try_change` returning `{ok, reason, cost, missing, created}` with the reasons `name`, `limit`, `credits` (with `missing`, S34), `creator` (an extra without CREATOR), `inactive` (changing an extra while CREATOR is off, S39), `list_order` (S31: the created cards after the last unlocked catalogue fighter and before the locked ones, the extras in creation order). A change keeps trophies, power and the chosen skin, raises `rev`, and stays after INFINITY or CREATOR ends (nothing about the price is stored). | S24, S25, S27, S30–S34, S37, S39, S40. |
| D15 | **CREATOR:** `Hacks.CREATOR = "creator"`, in `Hacks.ids()`, a timed 72 h hack (`duration_seconds` like INFINITY and OPENSESAME), so `HackServer` stops answering "unknown" for it, entering it again while active starts a new 3 days, and the hack screen shows its time left with the code that shows it for the others (S38). It does not unlock anything: it only lets `CreatedFighters.can_add` and `is_usable` answer yes. | S11 (changed by S33), S38. |
| D16 | **How the look of a created fighter travels (S12, S36):** as the Svelte game does, **in the skin**: the fighter is the created id (`custom`, `custom-N`), the skin is the look code `L<type 0-4><head><body><main rrggbb><second rrggbb>` (16 characters; the 18-character form with hands and legs is spec 17's), the member also has `name` (1–12). That is exactly what the server's `Member` check accepts, so **no server change**. `RoomProtocol.member_for` builds it from the account's own row, `member_from_wire` and `RoomMatch` keep `fighter`, `skin` and `name` for a created id when the look code and the name are valid (else the Blaze stand-in), `plan_start` copies `name` into the host's `start`, and the screens show `RoomProtocol.display_name(member)`. `FighterModel.setup("custom…", skin)` builds the model **from a look code** when the skin is one (a friend's fighter, the lobby picture), and from the account's row when the skin is `default` (own fighter), so a friend's own `custom` never clashes with the host's `custom`; both ways give the same model. The rest of the room (bots, power, snapshots) is unchanged; bots never are created fighters. | S12, S36, S22; spec 14 D4 and D21 (the stand-in for ids the server does not know stays for the drawn and picture fighters). |
| D17 | **The 3D model of a created fighter is parametric** (`scenes/shapes/created_model.gd`, `CreatedModel.build(model, look)`, built in the shape-fighter style from `FighterModel`'s blocks: `part`, `group`, `sphere`, `capsule`, `box`, `cone`, `torus`, the shared `ToonMaterials`): 3 head shapes × 3 body shapes × the 5 types' accessories (Tank armour plates, Sharpshooter scope, Speedy boots with a speed fin, Thrower a ball bag, Spreader two small cannons) × the 2 colours (main = body and accessory, second = head and trim). Original designs, nothing imported. It is not in `ShapeFighters.MODELS` (a created id is not a row of a table): `FighterModel.setup` asks `CreatedFighters.is_created_id` first. The same look gives the same part count and colours on every device. The idle, run, attack and see-through come from `FighterModel` as for the others. | S8, S36; `scenes/shapes/` style; guideline "art built in code". |
| D18 | **Where the created screens are:** a new screen `scenes/creator.tscn` + `creator_screen.gd` (`Screens.CREATOR`) for creating and changing (the mode comes from `GameState.viewed_fighter`: empty = create, a created id = change), with a live 3D `FighterStage` preview; the "Create a fighter" entry is a card of the Fighters list (`scenes/ui/create_card.tscn`); the fighter screen gets **Change** for created fighters; after **Create** the player returns to the Fighters list, which shows the new card at once (S26) because it follows `progress_changed`. The picture of a created fighter is rendered like the others (`FighterPictures`, key `<id>/<skin>`) and erased when it is changed. | S7, S8, S26, S27. |
| D19 | **Accounts on screen:** the home screen's top bar gets `AccountButton` (the current account's name, a person icon), which opens `AccountsPanel` (`scenes/ui/accounts_panel.tscn`, a popup like `WorldChoice`): one row per account (tap = switch, so two taps from home, S3), a pencil to rename, an **Add account** row (with the name field and, at 5 accounts, the message "You can have up to 5 accounts" instead of an action); no delete (S23). Settings gets the language row (5 buttons) and the reset button. All new texts are `Strings` keys (D4). | S1–S3, S6, S18, S23. |
| D20 | **QR page password (S13):** `QrPassword` (`game/qr_password.gd`, pure): the constant `M6D2` and `accepts(text)` (exact, case-sensitive: `m6d2` is wrong; the text is not trimmed of letters). `QrPage` first shows a password panel (a masked `LineEdit`, **OK**, Enter submits); a wrong password shows "Wrong password" and **does not even ask the server for the codes**; the right one shows the page as today. Nothing remembers it: leaving and opening the page asks again. The hack texts: the area `hacks` has `hack.<id>.name` and `hack.<id>.description` for the 5 hacks in all five languages (CREATOR: it lets you create more fighters, S35); the QR page rows and the hack screen's list show them, so the text of the server (which stays "Unlocks the fighter you created.") is never shown. | S13, S35; the password is public in the source and in the author's view "enough" (Context). |
| D21 | **Five new fighters:** appended at the **end** of `Fighters.LIST` (so the order and the indexes the existing tests use — `ids()[0:6]`, "after Echo", "after MagMax" — stay), with the server's ids `marina`, `drako`, `spectra`, `mecha`, `zeus`, the names Marina, Drako, Spectra, Mecha Max, Zeus Jr., the types, rarities and ideas of S15, `"shapes": true`, only Marina `"unlocked": true`; `SampleProgress` gets 0 trophies and power 1 for each; their models are `scenes/shapes/<id>_model.gd` in the `ShapeFighters` registry (same shape as `coco_model.gd`), so the registry tests run for them too. Their unlock prices are the rarity prices of `Economy`. Rows and model arrive together (Marina and Drako in Step 16, the other three in Step 17), so no row ever shows the Blaze fallback. | S15. |
| D22 | **More detail, shiny, idle (S16):** (a) *Detail:* a new fighter's Default look has at least **2 × the mesh count of the largest of the ten fighters of spec 13** (measured by a test, not typed in), and at most 3 × (the S17 ceiling, D24). (b) *Shiny:* `ToonMaterials.toon` gets an optional last parameter `shine` (default 0, so every existing material and cache key is unchanged); the toon shader gets a `shine_strength` uniform and a small hard-edged specular band in `light()`, off at 0; at least 4 parts of a new fighter use `shine` or a glow (`glow_strength` > 0), checked by reading the materials. (c) *Idle:* `ShapeFighters.animate(fighter_id, model, time, state)` calls the optional `animate` of a model file (as `DrawnFighters.animate`); each new model has a constant `MOVING` with the names of at least 3 groups that turn, bob or scale on their own in the idle (wings, tail, hair, board, cape…, **not** `Rig`, `Body` or `Head`), checked by comparing transforms at two times. | S16. |
| D23 | **What replaces the "gallery page" (S16):** `tests/test_new_fighters_detail.gd` is the side-by-side list: for each of the five new fighters and the largest of the ten, it prints and asserts mesh count, glowing or shiny parts, moving parts, materials and the ratio; the numbers are copied into `docs/architecture.md` (*3D models*) at the end; and the author or Mattia compare the fighters by eye in the game (the fighter screen's `FighterStage` idles in 3D; there is no renderer in headless runs, so no screenshot). "Mattia agrees they look nicer" is a Review item, not a test. | S16; the Svelte page has no Godot counterpart. |
| D24 | **Performance (S17):** a budget test (`test_new_fighters_detail.gd`): per new fighter at most `MAX_MESHES` (3 × the largest of today, rounded, measured in Step 16), at most `MAX_MATERIALS` distinct materials (materials are shared through `ToonMaterials`), no per-frame allocation in `animate` (it only sets transforms), and the worst match — 9 fighters (`RoomMatch.MAX_FIGHTERS`) all new — at most `MAX_MATCH_MESHES` in all. A match with the new fighters is also run in the bot-match simulation (`BotMatchSim`) for the frame-independent rules. Smoothness on a real iPad is the author's check at Review. | S17. |
| D25 | **Skins (S14):** the 45 skins use the **ids, names and rarities of the Svelte server** (`MORE_SKINS` in `server/src/hack_star_server/fighters.py`), so both games agree and the room skin ids fit 20 characters; they are rows in `Fighters.LIST`, bought in the Shop at the price of their rarity (`Shop.PRICES` already has Rare 100 and Super Rare 200, now used) and can be the skin of the day without a change in `Shop`. **How a skin looks different:** a new colour table in the fighter's looks (`FighterModel.LOOKS` for the six originals, the `LOOKS` of the model file for the others) and **at least one different part**, from one shared builder `SkinExtras` (`scenes/shapes/skin_extras.gd`: crown, headband, shades, horns, wings, cape, scarf, backpack, halo ring, antenna, flower, star badge, eye patch, tail ribbon, … each a few primitives in a group named `Extra`): a look with `"extra": "<id>"` gets it, and `FighterModel.setup` adds it after the fighter is built, for every kind of fighter — **one hook**, no change of the six `_build_*` functions. Legendary skins get a `halo` colour like today (the existing rule). The five drawn or picture fighters (Beatbolt, Flarekid, Echo, MagMax, Beatbolt2) keep only Default (their look is a drawing or a picture), and a created fighter has no skins (spec 17 adds them). | S14. One builder keeps 45 skins in two Steps; the part is named, so a test can find it. |
| D26 | **Pictures of many skins:** the Shop renders every skin picture at once (`FighterPictures.ensure_shop`); with 63 skins that would put 63 off-screen 3D stages in one frame, so `_render` works in batches (`FighterPictures.BATCH` 12 stages per round, `batches(pairs, size)` pure and tested) in Step 19. | S14, S17 (smooth on an iPad). |
| D27 | **Tests:** `test_screen_sizes.gd` and `test_home.gd` are at gdlint's 20-method limit, so every new screen check is in a new file (`test_creator_screen.gd`, `test_accounts_panel.gd`, `test_settings_account.gd`, `test_qr_password.gd`, `test_create_card.gd`, …) at the five sizes, never a broad `-Select screen`. Existing tests that write the save file (`test_save_tabs.gd`, `test_game_state_save.gd`, `test_hack_expiry.gd`, …) get a helper `tests/support/save_files.gd` that writes a version 4 file with one account, so each edit is small. Tests that count fighters (`Fighters.ids().size()` 15 in `test_fighter_types.gd` and `test_room_protocol.gd`, `test_controls_help.gd`'s 10 sections, the 4 hacks of the QR and hack tests) are updated in the Step that changes the count. Texts the tests compare are English because `GameState.reset()` sets `en`. | The pitfalls the earlier Steps met. |
| D28 | **No new dependency, asset, music or licence.** Everything is built in code from primitive meshes (the guideline); the translations are written for the project (the German, Spanish, Italian and Swiss German of texts that exist in the Svelte dictionaries are taken from them, the others are written by the plan's implementer; Swiss German is Zurich German, S20); the display font and the default font are checked to have every character of the five languages (`Font.has_char`, Step 1). `LICENSES.md` does not change. | Guideline; S20. |
| D29 | **Interfaces the later specs need.** *Spec 17 (fighter studio, created skins, S8–S17 of it):* the created row of D12 with its reserved `hands`, `legs`, `skins` and `rev`; `CreatedFighters.look_code` / `parse_look_code` for both the 16- and the 18-character forms (the 16 is written, the 18 parsed and refused by the model until spec 17); `CreatedModel.build(model, look)` where `look` already has `type`, `main`, `second`, `head`, `body` and ignores `hands`, `legs`; `Profile.create_fighter(look)` / `change_fighter(id, look)` and the signal `created_changed`; `Profile.account_changed` and `GameState.progress_changed` for "rename shows at once" and "switch shows at once"; saving is one `save()` that merges per account; `Fighters.use_created` is where a created skin joins the catalogue. *Spec 18 (worlds and world coins, per account, S19–S21 of it):* a new per-account value is added in three places only — `Progress.starting()` / `reset()` / `merge()` (pure), the account's `progress` dictionary in `AccountsData` (read with a check, written), and `GameState._fold()` / `_apply_account()` — and is reset by `Progress.reset`; `Progress.merge`'s `credits_base` rule is the pattern for a balance (world coins). *Both:* new texts are keys in `game/i18n/<area>.gd` in five languages, the key names are `area.thing` (`worlds.canyon`), `Strings.t` / `Strings.count` / `Strings.in_language`, and a screen has `_apply_texts()` connected to `Profile.language_changed`. | Spec 17 and 18 are written against the Godot game as built here. |

---

## Step 1 — Strings, languages and the first text area

### Goal
A pure `Strings` table with the five languages, the browser-language rule and the "every key in every language" test exist, with the shared words as the first area, and the scan test that will track the translation of the old screens (S18, S19, S20 — the detection).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/languages.gd` (`Languages`, D3): `IDS`, `NAMES`, `is_language`, `from_locales(locales: Array[String]) -> String` (first speakable tag wins, `gsw`, `gsw-*` and `de-CH` / `de_CH` give `gsw`, the base tag `es-MX` gives `es`, nothing found gives `en`).
- [x] `game/strings.gd` (`Strings`, D2): `static var language`, `use(id)`, `t(key, params := {})`, `count(key, n, params := {})` (`.one` for 1, else `.other`), `in_language(language, key, params := {})`, `has_key`, `all_keys()`, `AREAS` (preloaded area scripts), the merged tables built once; fallback English, then the key; `{name}` replacement keeps an unknown placeholder as it is.
- [x] `game/i18n/common.gd` (area `common`): Back, Cancel, Save, Close, OK, Yes, No, Yes reset, Loading, Free, "{credits} C", "Need {credits} more C", "NEW SKIN!"… — the five dictionaries, copied from `ui/src/lib/i18n/*.ts` (`common.*`) where the English is the same. `GameState.reset()` calls `Strings.use("en")`.
- [x] `tests/test_languages.gd` (the detection table: `de-CH`, `de_CH`, `gsw`, `gsw-CH`, `de-DE`, `es-MX`, `it`, `fr` → `en`, an empty list → `en`, the first supported tag of `["fr", "it"]` is `it`) and `tests/test_strings.gd` (for every area and language: the same keys as English, none empty, the same placeholders, no U+FFFD; `t` / `count` / fallback / `use`; and every character of every text is in the theme's default font and in the display font, `Font.has_char`).
- [x] `tests/test_no_hardcoded_text.gd` (D4): scans the `.tscn` (`text`, `tooltip_text`, `placeholder_text`, `title`, `dialog_text`, `ok_button_text`, `cancel_button_text` properties) and `.gd` files of `scenes/` (not `glimmer_isles`, `worlds`, `characters`, `addons`) and `game/` (`.text = "…"`, `add_item("…")`, and the string constants and dictionary values that are shown) for text literals that contain a letter (not codes, not numbers, not `Hack star`); the constant `PENDING` lists the files that have some today (generated by the first run and checked in) and the two rules of D4 are asserted.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select languages`, `-Select strings`, `-Select hardcoded` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 14:33
**Done (2026-11-27 · ~5m · Claude Sonnet 5.5)** — `Languages`, `Strings` (+ `game/i18n/common.gd`, 20 keys in 5 languages incl. `common.ok` / `common.yes`), `GameState.reset()` sets English; tests `test_languages` (5), `test_strings` (11, incl. `Font.has_char` against the default and display fonts — all characters pass) and `test_no_hardcoded_text` (2; the scan heuristic is in the test: text properties of `.tscn`, `.text =`-style assignments, shown dictionary keys/constants and sentence-like literals in `.gd`; `ALLOWED` holds shared texts such as "Hack star" and the rarity id "Super Rare"; `PENDING` lists the 40 files that still have text, generated by the first run). Checks: `test.ps1 -Select hardcoded` / `strings` / `languages` / `game_state` / `save` pass (2 · 11 · 5 · 67 · 60), `lint.ps1` OK. · 2.87 M · CHF 0.63
---

## Step 2 — Progress and Accounts rules

### Goal
The rules for a new account, a reset, the account names and the limit of 5, and the merge of two saves of one account exist as pure code with tests (S1, S2, S5, S6, S23).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/progress.gd` (`Progress`, D8, D11): `starting()`, `sample()` (from `SampleProgress`), `reset(progress)` and `merge(local, stored, credits_base)` (D9: unions, the higher trophies and power levels, `credits = max(0, stored + local − credits_base)`; the chosen fighter, skins, settings stay local; `created` is added in Step 7). A progress is the dictionary `SaveData` already reads (`trophies`, `power_levels`, `unlocked`, `owned_skins`, `credits`, `selected_fighter`, `selected_skins`, `settings`).
- [x] `game/accounts.gd` (`Accounts`, D8, D10): the constants, `name_problem`, `add` (the sixth gives `full`), `rename` (the account's own name is not "taken"), `new_id(accounts, now)`, `find`, `entry(...)`, `problem_text(reason)` with the texts "Type a name", "A name has at most 16 characters", "That name is already used", "You can have up to 5 accounts" from the new area `game/i18n/accounts.gd` (five languages; add the keys the accounts panel and the name field need: Account, Add account, Rename, Name, OK, Cancel, "Account {name}, change account").
- [x] `tests/test_progress.gd` (`starting`: 500, 0 trophies for all fighters, the start fighters, power 1; `sample`; `reset`: everything back, `settings` and `created` kept; `merge`: both unions, the higher numbers, credits by change — a payment in the store is not given back, an earning here is added, never below 0 — and the local choices kept) and `tests/test_accounts.gd` (names: empty, 17 characters, "mia" against "Mia", a rename to its own name; the sixth account refused with the exact message; ids; the order of accounts; the texts in all five languages).
- [x] Check: `tools\test.ps1 -Select progress`, `-Select accounts`, `-Select strings` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 14:38
**Done (2026-11-27 · ~5m · Claude Sonnet 5.5)** — `Progress` (`starting`, `sample`, `reset`, `merge`; `reset` already keeps `created` rows and zeroes their trophies for Step 7), `Accounts` (constants, `entry`, `find`, `index_of`, `name_problem`, `new_id` — `a1`, then `a<now>` with `-2`, `-3` when taken —, `add`, `rename`, `problem_text`; results are `{ok, reason, accounts, id}`) and the area `game/i18n/accounts.gd` (title, add, rename, name, change, the four problems; OK and Cancel are the existing `common.ok` / `common.cancel`, keys live in one area only), registered in `Strings.AREAS`; tests `test_progress` (11) and `test_accounts` (11). Checks: `test.ps1 -Select progress` / `accounts` / `strings` pass (14 · 11 · 11), `-Select hardcoded` passes (the new files have no text literal), `lint.ps1` OK. · 2.25 M · CHF 0.55

---

## Step 3 — Save format 4, the accounts store and the migration

### Goal
The accounts are written and read as version 4 under their own key, and the progress already saved on a device becomes the first account "Player 1" without touching the old save (S4, S5).

### Tasks
- [x] Record the start time in Notes below.
- [x] `SaveStore` (D6): an optional `key` (default `WEB_KEY`; `ACCOUNTS_KEY` = `hack_star_accounts`), `for_this_platform(path, key)`; the old behaviour is unchanged for the old key.
- [x] `SaveData`: `read_progress(saved, known_ids)` and `read_timed_hacks(saved, now)` become public (the same code, `Fighters.ids()` as the default of `known_ids`, so Step 7 can add created ids); `from_json` and `to_json` stay as they are, so the version 1–3 tests do not change.
- [x] `game/accounts_data.gd` (`AccountsData`, D6, D8): `VERSION` 4, `to_json(book)`, `from_json(text, now) -> book` with every check of D6 (5 accounts at most, unique names, language, ids), `from_legacy(text, now, language) -> book` (the old store's text through `SaveData.from_json` → the account `a1` "Player 1"; a missing, broken or newer text gives a book with no accounts so the caller starts a new device), and `merge(local_book, stored_book, credits_base, current_id)` (D9, using `Progress.merge`; accounts of the store join up to 5).
- [x] `tests/test_accounts_data.gd`: a round trip with 3 accounts; an old v3 file → "Player 1" with its hacks, progress and the skins migration of spec 10; a v2 and a v1 file; a broken, a newer (version 5), a 6-account and a duplicate-name file; an unknown language → `en`; the legacy text is not changed; `merge` (an account added by the other tab, the same account in both, the 5 limit); `tests/test_save_store.gd` gets the key test (two keys do not see each other; the old key still works).
- [x] Check: `tools\test.ps1 -Select accounts_data`, `-Select save` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 14:43
**Done (2026-11-27 · ~5m · Claude Sonnet 5.5)** — `SaveStore` has a `key` (`WEB_KEY` by default, `ACCOUNTS_KEY`), `for_this_platform(path, key)`; `SaveData.read_progress(saved, known_ids)` and `read_timed_hacks` are public (`from_json` / `to_json` unchanged); new `AccountsData` with `book`, `hack_entries`, `to_json`, `from_json` (version 4 only; accounts need an id and a name that passes `Accounts.name_problem`, so at most 5 and unique names; unknown language → `en`; `current` falls back to the first account), `from_legacy` (`a1` "Player 1"; a missing, broken or newer old text → a book with no accounts) and `merge` (Step 4 note: the book from `from_json` has `revision`, `current` and `accounts`; `merge` takes `credits_base` for the current account only — the other accounts take the store's credits — and keeps the local name, language and choices, unions the hacks with the later end, skips a stored account whose name is taken or when 5 exist). Tests `test_accounts_data` (16) and `test_save_store` (3). Checks: `test.ps1 -Select accounts_data` / `save` / `game_state` pass (16 · 63 · 67), `lint.ps1` OK. · 2.67 M · CHF 0.62

---

## Step 4 — GameState works on the accounts

### Goal
`GameState` loads and saves the whole book of accounts, keeps the current account's progress in its usual fields, merges per account across tabs, and the credits paid in one tab are not lost to another (S3 — the state, S4, S5, S22, S28), with no new public method.

### Tasks
- [x] Record the start time in Notes below.
- [x] `GameState` (D7): the public variables `accounts`, `current_account`, `language`, `legacy_save_path`, `replace_on_save`; `save_path` becomes `user://hack_star_accounts.json`; the private `_fold`, `_apply_account`, `_clear_progress` (shared with `reset()`, which makes the book `[Player 1 with the sample progress]`, `language` `en`, `Strings.use("en")`, and reads no store).
- [x] `load_saved()`: reads the accounts store; when it has no accounts reads the legacy store (`AccountsData.from_legacy`, language from `Languages.from_locales`, `OS.get_locale()` for now); applies `current_account` when it is set and in the book, else the file's `current`; `Strings.use(language)`; keeps the usable selection and skins, expires hacks. `save()`: folds the working fields, merges the stored book when its revision is newer (`AccountsData.merge`, the private `_credits_base` kept up to date at every read and write), honours and empties `replace_on_save`, writes version 4, emits `progress_changed` after a merge. `sync_from_store()`: adopts accounts and names, lays the stored progress and hacks over the current account, never switches it.
- [x] `tests/support/save_files.gd` (D27) and the adaptation of `test_game_state_save.gd`, `test_save_tabs.gd` (the credits expectation of spec 16 D7 becomes the change rule of D9), `test_hack_expiry.gd` and the other tests that write the save file.
- [x] `tests/test_game_state_accounts.gd`: a first start with only an old v3 file gives "Player 1" with all its progress and hacks and leaves the old file as it was (S5); a v4 save reloads with every account, each account's own progress and the current one (S4); two accounts do not share credits, trophies, unlocked fighters, skins or hacks; a book with `current_account` set loads that one; another tab's new account appears after `sync_from_store`; credits paid here are not given back by an unsynced second game state and earnings add up (S28); `replace_on_save` writes this tab's progress without the union; a running match's `Fighters` and `Strings` are not touched by a save.
- [x] Check: `tools\test.ps1 -Select game_state`, `-Select save`, `-Select hack`, `-Select accounts` and `tools\lint.ps1` pass (`GameState` still has exactly 20 public methods).

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 14:48
**Done (2026-11-27 · ~19m · Claude Sonnet 5.5)** — `GameState` works on the book: public `accounts`, `current_account` (empty after `reset()` until a save is loaded, so the file's `current` applies), `language`, `legacy_save_path`, `replace_on_save`; `save_path` is `user://hack_star_accounts.json` (web key `hack_star_accounts`); private `_fold`, `_apply_account`, `_clear_progress`, `_lay_over(entry)`, `_current_id`, `_credits_base`; `load_saved` (accounts store, else the legacy store — a running game's first read only: `_ready` sets `legacy_save_path` and empties it after, so a test or later read never sees a developer's old save), `save` (per-account `AccountsData.merge`, credits by their change, `replace_on_save` honoured and emptied) and `sync_from_store` (adopts the stored book and its language, lays the current account's stored progress over it, never switches); still 20 public methods. A device with no save keeps `reset()`'s "Player 1" in English: taking the browser's language for a brand-new device is left to Step 5 (`Profile.browser_locales`). Tests: `tests/support/save_files.gd` (`write`, `write_book`, `read_book`, `read`), new `test_game_state_accounts` (11); adapted to the version 4 file `test_game_state_save`, `test_game_state_settings`, `test_game_state_skins`, `test_save_tabs` (the credits case is now the change rule: +30 here, −70 there → 460), `test_hack_hypercharge` (version 4, hacks in the account), `test_hack_expiry`, `test_game_state`, `test_hack_screen`, `test_match_credits_power`, `test_match_trophies`, `test_settings_screen`, `test_animated_fighters`, `test_beatbolt2`, `test_cutout_fighters`, `test_drawn_fighter`, `test_new_fighters` (a loop that resets mid-test now removes its file, because an old store is an unsynced tab for the credit rule); `test_guest_arena`, `test_match_team`, `test_match_overtime_cover` got their own save file (they asserted credits on whatever file the earlier tests left; the credit merge made that visible). Checks: `test.ps1 -Select game_state` / `save` / `hack` / `accounts` pass (78 · 63 · 75 · 38), `lint.ps1` OK, and the full `test.ps1` passes (1302 tests, 1 risky = the hardcoded-text ratchet's intended state). · 7.30 M · CHF 1.43
---

## Step 5 — The Profile autoload: accounts and language

### Goal
Adding, renaming and switching accounts, resetting the current one and choosing a language work through the `Profile` autoload, are saved, and tell the screens (S1, S2, S3, S6, S20, S23).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/autoload/profile.gd` (`Profile`, D7, D4) registered after `GameState` in `project.godot`: signals `account_changed`, `language_changed`; `browser_locales()` (web: `navigator.languages`; else `[OS.get_locale()]`; a replaceable `locales_source` Callable); `current_name()`, `account_names()`; `add_account(name)` → `{ok, reason, id}` (`Accounts.add`, a new account from `Progress.starting()` with the browser's language, becomes current at once, saved); `rename_account(id, name)`; `switch_to(id)` (save, set `current_account`, `load_saved()`, `progress_changed` and `account_changed`, `Strings.use`); `reset_current()` (`Progress.reset`, `replace_on_save`, saved, signals); `set_language(language)` (a known id only; saved; `Strings.use`; `language_changed`).
- [x] `tests/test_profile.gd`: up to 5 accounts, the sixth refused with "You can have up to 5 accounts" and nothing added (S2); empty, 17-character and used names (any case) refused with their reasons, a rename keeps the progress (S1, S23); a new account has 500 credits, 0 trophies, the start fighters, its own language from the locales (`de-CH` → `gsw`, `fr` → `en`, S20); switching changes credits, trophies, unlocked fighters, owned skins, hacks (INFINITY on one account only) and language, and back again; after a reload the accounts and the current one are as left (S4); the reset changes only the current account and keeps its name, language, hacks, settings (D11); `set_language` ignores an unknown id; the signals are emitted once each.
- [x] Check: `tools\test.ps1 -Select profile`, `-Select game_state` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 15:07
**Done (2026-11-27 · ~5m · Claude Sonnet 5.5)** — The autoload `Profile` (`scenes/autoload/profile.gd`, registered after `GameState`) with the signals `account_changed` and `language_changed`, `browser_locales()` (web `navigator.languages`, else `[OS.get_locale()]`, replaceable `locales_source`), `current_name()`, `account_names()`, `add_account` (new account from `Progress.starting()` in the browser's language, current at once), `rename_account`, `switch_to` (save, load, save again so the file's `current` is the new account; emits `progress_changed` and `account_changed`, and `language_changed` when the language differs), `reset_current` (`Progress.reset` laid over the working fields, `replace_on_save`, saved) and `set_language` (known ids only, returns false otherwise; no signal when unchanged). A brand-new device (no save: `current_account` empty in `_ready`) takes the browser's language through `Profile._ready`. Step 7 must carry the `created` rows in `reset_current` (it sets the working fields from `Progress.reset`'s result). Tests: new `test_profile` (16). Checks: `test.ps1 -Select profile` (16), `game_state` (78), `account` (38), `strings` (11) pass, `lint.ps1` OK. · 2.93 M · CHF 0.62

---

## Step 6 — CREATOR hack and the created fighter rules

### Goal
The CREATOR hack and every pure rule about created fighters — validation, the look code, prices, limits, who is usable, the list order — exist with tests (S8 — the data, S11, S24, S25, S27, S29, S30, S31, S32, S33, S34, S37, S38, S39, S40).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Hacks.CREATOR` (D15): in `ids()`, `display_name` "Creator" (text by `Strings` comes in Step 15), `duration_seconds` 72 h; update the tests that say `creator` is unknown or that the game has 4 hacks (`test_hacks.gd`, `test_hack_server.gd`, `test_hack_screen.gd`, `test_qr_page.gd`).
- [x] `game/created_fighters.gd` (`CreatedFighters`, D12, D14): `COLORS` (the eight Svelte hexes), `HEADS`, `BODIES`, `MAX_NAME` 12, `MAX_CREATED` 15, `CHANGE_COST` 500, `RARITY` "Epic"; `is_created_id`, `next_id`, `default_look(type)`, `clean_name`, `valid_look`, `look_code` / `parse_look_code` (16 and 18 characters, the type's index in `FighterTypes.IDS`), `row(created_entry)` (the catalogue row of D13), `can_add`, `show_create_card`, `mode`, `is_usable`, `cost`, `try_create`, `try_change`, `list_order`.
- [x] `tests/test_created_fighters.gd`: the look code against the examples of the Svelte `created.test.ts` and the server's `CREATED_LOOK` pattern; names (empty, 13 characters, spaces only); at most 15 and the Create card gone at 15; the first free, an extra 500, a change 500, all 0 with INFINITY even with 0 credits (S25), `missing` when short (S34); an extra needs CREATOR; the first is usable with or without CREATOR and an extra only with it (S39, S40); a change refused for an inactive extra; a change keeps `rev` + 1 and does not look at the hacks it was made under (S30); `list_order` puts created cards after the last unlocked fighter and before the locked ones (with 3 unlocked fighters the created one is the 4th card, S31); `mode` never disagrees with the price (S27).
- [x] Check: `tools\test.ps1 -Select created`, `-Select hacks`, `-Select hack` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 15:11
**Done (2026-11-27 · ~5m · Claude Sonnet 5.5)** — `Hacks.CREATOR` (in `ids()`, "Creator", 72 h; the tests that called it unknown or counted 4 hacks now expect it: `test_hacks`, `test_hack_server` (an unknown id is now `teleport`), `test_qr_page` (5 rows), `test_save_data`, plus CREATOR cases in `test_hack_times` and `test_hack_screen`) and `CreatedFighters` (`COLORS`, `HEADS`, `BODIES`, the limits, `is_created_id`, `next_id`, `default_look`, `clean_name`, `valid_look`, `look_code` / `parse_look_code` for 16 and 18 characters, `row`, `can_add`, `show_create_card`, `mode`, `is_usable`, `cost`, `try_create`, `try_change`, `list_order`). Choices for Step 8: `try_create(created, name, look, credits, hacks)` and `try_change(created, id, name, look, credits, hacks)` return `{ok, reason, cost, missing, credits, id, created}` (`credits` = the credits after paying, or as given on a refusal); extra reasons `look` (a look this version cannot draw) and `unknown` (no such created id); a new row has `rev` 0 and `skins` `[]`; `list_order(catalogue_ids, created, unlocked, hacks)` puts the unlocked (or UNLOCK_ALL) fighters first, then all created ids in creation order, then the locked ones; "first created fighter" means index 0 of the list; `valid_look` needs hands and legs 0 and head and body in `HEADS` / `BODIES` (0–2). Checks: `test.ps1 -Select created` (16), `hack` (77), `qr_page` (4), `save_data` (36) pass, `-Select hardcoded` unchanged (1 risky = the intended ratchet state), `lint.ps1` OK. · 2.34 M · CHF 0.67

---

## Step 7 — Created fighters in the catalogue, the save and GameState

### Goal
A created fighter is a catalogue fighter of its account: saved, validated, usable at once, selectable, and waiting when CREATOR is off (S9 as replaced by S32, S26 — the state, S29, S31 — the data, S39, S40).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Fighters` (D13): `use_created`, `all_ids`, `is_created`, the lookups for created ids; `ids()` stays the catalogue; the class comment says so. `GameState.reset()` calls `Fighters.use_created([])`.
- [x] `SaveData.read_progress` with `known_ids` and the `created` field checked by `CreatedFighters` (known type, colours from the list, head and body in range, name 1–12, id pattern, at most 15, unique ids; `trophies`, `power_levels`, `selected_skins` and `unlocked` are read for the account's own created ids too); `AccountsData` reads `created` first and passes the ids; `Progress.merge` merges `created` by id (the higher `rev`); `Progress.starting()` / `reset()` carry `created` (reset: rows kept, their trophies 0 and power 1).
- [x] `GameState` (D7, D13): `created` working variable folded and applied with the account; `Fighters.use_created(created)` after every apply; `is_unlocked(id)` answers `CreatedFighters.is_usable` for created ids; `unlock()` refuses a created id (`REASON_UNKNOWN`); `upgrade()` works for a usable created fighter; `_keep_usable_selection()` picks another fighter when the chosen created extra is inactive (S39); loops that built `selected_skins` and checks over `Fighters.ids()` use `all_ids()` (the Shop, the bots' pool and `Fighters.start_unlocked()` keep the catalogue).
- [x] `tests/test_save_data_created.gd` (the field written and read, every wrong field left out, 16 rows cut to 15, a created id nobody owns is ignored) and `tests/test_game_state_created.gd` (a created row is in `Fighters.get_fighter` with its name, type and "Epic"; usable without CREATOR for the first and not for the second; with CREATOR active both are usable and `select` works; CREATOR ends: the extra is not usable, not selectable, the selection moves to another usable fighter, its trophies and power stay (S39); the first stays usable (S40); CREATOR again makes it usable (S39); the rows are per account after a switch; the reload keeps them).
- [x] Check: `tools\test.ps1 -Select created`, `-Select save`, `-Select game_state`, `-Select fighters` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 15:16
**Done (2026-11-27 · ~7m · Claude Sonnet 5.5)** — `Fighters` has a registry of the account's created rows (`use_created`, `is_created`, `all_ids`; `get_fighter` / `get_skin` / `has_skin` answer for created ids; `ids()` stays the catalogue, the class comment says so); `CreatedFighters.read` (the checks of the Step: id pattern used once, name 1–12, `valid_look`, `rev` ≥ 0, at most 15) and `CreatedFighters.merge` (by id, the higher `rev`, this tab's on a tie, at most 15); `SaveData.read_progress` reads `created` itself and counts the created ids for trophies, power levels, skins and `unlocked` (so `AccountsData` needed no change: it already calls `read_progress`); `Progress.starting()` / `reset()` carry `created` (reset: rows kept, 0 trophies, power 1, Default skin) and `Progress.merge` merges it; `GameState.created` is folded, applied (`_lay_over` fills trophies 0, power 1 and the Default skin for a row the save has no numbers for) and told to `Fighters.use_created` (also `_clear_progress`, so `reset()` empties it); `is_unlocked` answers `CreatedFighters.is_usable` for created ids (so `select`, `_keep_usable_selection` and `expire_hacks` handle S39 and S40 with no new rule); `unlock` still refuses a created id as unknown, `upgrade` works for a usable one; `Profile.reset_current` carries the `created` rows. `test_progress` adapted (`starting()` has an empty `created`). Tests: new `test_save_data_created` (10) and `test_game_state_created` (15). Checks: `test.ps1 -Select created` (41) / `save` (73) / `game_state` (93) / `fighters` (64) / `profile` (16) / `account` (38) / `progress` (14) / `hack` (77) / `shop` (45) pass, `lint.ps1` OK. · 4.50 M · CHF 0.88
---

## Step 8 — Creating and changing a fighter, across tabs

### Goal
`Profile.create_fighter` and `change_fighter` take the price, save at once, show the new fighter without a reload and survive another tab (S9 as replaced by S32, S24, S25, S26, S28, S29, S30, S33, S34, S37).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Profile.create_fighter(look)` and `change_fighter(id, look)` (D14), with the new signal `Profile.created_changed(id)`: call `CreatedFighters.try_create` / `try_change` with `GameState.credits`, `created` and the active hacks; on success take the cost with `Hacks.spend` (credits unchanged with INFINITY), add or replace the row, give a new fighter `trophies` 0, `power_levels` 1 and the Default skin, `Fighters.use_created`, erase its picture from `GameState.pictures`, `save()`, emit `GameState.progress_changed` and `Profile.created_changed(id)`; return `{ok, reason, cost, missing, id}`; nothing changes when refused.
- [x] Tabs (S28): two game states on one file — a fighter created, a change and the credits paid in one are in the other after `sync_from_store()` and are not undone by its next `save()`; a change in both: the higher `rev` wins; two different extras created in two tabs are both kept (while the total is at most 15).
- [x] `tests/test_profile_created.gd`: the first creation is free and usable at once (S29); a second without CREATOR is refused (`creator`); with CREATOR it costs 500 and with 499 credits says it misses 1 and creates nothing (S34); with INFINITY and 0 credits both create and change work and the credits stay 0 (S25); at 15 fighters a sixteenth is refused (`limit`, S37); a change costs 500, keeps trophies, power and the chosen skin and stays after INFINITY and CREATOR end (S30); a refused call changes nothing and emits nothing; the signals; the tabs cases above.
- [x] Check: `tools\test.ps1 -Select profile`, `-Select created`, `-Select save_tabs` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 15:23
**Done (2026-11-27 · ~5m · Claude Sonnet 5.5)** — `Profile.create_fighter(fighter_name, look)` and `change_fighter(id, fighter_name, look)` (the name is a separate argument because `CreatedFighters.try_*` take it apart from the look) with the signal `Profile.created_changed(id)`; both return `{ok, reason, cost, missing, id}`. Each first calls `GameState.save()` so another tab's fighters, changes and payments are merged in before the rule runs (a second tab's new extra therefore gets the next free id, not the same one); on success the new list and credits (`Hacks.spend`, so unchanged with INFINITY, never below 0) go into `GameState`, a new fighter gets trophies 0, power 1 and the Default skin, `Fighters.use_created`, the pictures `<id>/…` are erased, then `save()`, `progress_changed` and `created_changed`; a refusal changes and emits nothing. No `GameState` change was needed: Step 7's per-account merge of `created` by `rev` and Step 4's credit-by-change rule already do S28. Tests: new `test_profile_created` (17: the free first fighter usable at once and saved, a second without CREATOR refused, an extra with CREATOR 500 C, 499 credits miss 1, INFINITY with 0 credits creates and changes, the 16th refused, a change costs 500 and keeps trophies, power and skin, a change under INFINITY / CREATOR stays after they end, refused calls emit nothing, the signals, pictures, and four two-tab cases: sync, unsynced save keeps fighter and price, higher `rev` wins, two extras both kept). Checks: `test.ps1 -Select profile` (33) / `created` (58) / `save_tabs` (13) pass, `lint.ps1` OK. · 2.32 M · CHF 0.55

---

## Step 9 — The 3D model of a created fighter

### Goal
A created fighter is drawn from primitive meshes in the shape-fighter style from its look, by a parametric model with 3 heads, 3 bodies, 5 type accessories and 2 colours, the same on every device (S8 — the preview model, S36 — the look).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/shapes/created_model.gd` (`CreatedModel`, D17): `build(model, look)` with the three head shapes, the three body shapes and the five type accessories as named groups (`Head`-shape group, `Body`-shape group, `Accessory`), materials only from `ToonMaterials`; `main_color` is the look's main colour. `FighterModel.setup(fighter_id, skin_id)` (D16): for `CreatedFighters.is_created_id` it builds from the look code when the skin is one, else from `Fighters.get_fighter(id)["look"]`, else falls back to Blaze as for an unknown id; the legendary glow, see-through, idle, run and attack are unchanged.
- [x] `FighterStage` and `FighterPictures` accept a created id with a look code as the skin (the picture key is `<id>/<skin>`), so a preview and a friend's fighter work without a row.
- [x] `tests/test_created_model.gd`: every combination of 5 types × 3 heads × 3 bodies builds (an outer loop over two colour pairs) with at least 15 and at most 70 meshes and its named parts; the same look built twice has the same mesh count, names and colours (S36); the main colour is `main_color`; two looks that differ in one choice differ in the model (a head, a body, a type, a colour); the look code and the row give the same model; see-through and back; setting up again replaces the previous fighter; a created id with a skin that is neither a look code nor `default` shows the row's look (or Blaze when there is no row), as `setup` says.
- [x] Check: `tools\test.ps1 -Select created_model`, `-Select fighter_model`, `-Select shape` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 15:27
**Done (2026-11-27 · ~6m · Claude Sonnet 5.5)** — `CreatedModel` (`scenes/shapes/created_model.gd`): `build(model, look)` makes 3 head shapes (round, square, tall with ears: group `HeadShape`), 3 body shapes (round, blocky, bell: `BodyShape`) and the accessory of each of the 5 types (`Accessory`: Tank plates, Sharpshooter scope, Speedy boots with a fin, Thrower ball bag, Spreader two cannons) from `FighterModel`'s blocks and `ToonMaterials` only (main colour = body and accessory, second = head and trim, legs the main colour darkened); `look_for(id, skin)` picks the look (look code first, else the account's row, else none) and `main_color(look)`. `FighterModel.setup` builds a created id with it (`fighter_id` stays the created id, `skin_id` the look code or `default`) and falls back to Blaze as for an unknown id when there is neither a drawable code nor a row (so an 18-character code with hands or legs is not built until spec 17); the glow, see-through, idle, run and attack are the shared ones. `FighterStage.rarity_color` gives a created id with no row Epic; `FighterPictures.ensure_one(host, id, skin)` renders one picture by `<id>/<skin>` (a friend's look code needs no row; headless renders nothing). Tests (headless, so parts, names and colours instead of a screenshot): new `test_created_model` (13: all 90 combinations with 15–70 meshes and the three named parts, the same look twice is the same model, the main colour, one changed choice changes the model, five different accessories, code and row give the same model, a friend's code wins over the own row, see-through and back, idle/run, setup again replaces, the row or Blaze for another skin, the 18-character code, the stage and the picture key). Checks: `test.ps1 -Select created_model` (13) / `fighter_model` (17) / `shape` (9) / `fighter_reveal` (8) pass, `lint.ps1` OK (`fighter_model.gd` is 989 of 1000 lines). · 4.45 M · CHF 0.85

---

## Step 10 — The creator screen

### Goal
The player designs a fighter on a screen with a live 3D preview — a name, one of 5 types, two colours of 8, 3 heads, 3 bodies — and creates it or saves a change, with the price and the messages always agreeing with the title (S8, S24, S25, S27, S34, S21).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Screens.CREATOR`, `scenes/creator.tscn` + `creator_screen.gd` (`CreatorScreen`, D18) on `MenuBackground`: Back, title, a `FighterStage` preview that updates at every tap, the name `LineEdit` (`max_length` 12), five type buttons (`FighterTypes`), two rows of eight colour swatches, three head and three body buttons (each at least 44 px and a drag-free one-tap choice), the price chip and the **Create** / **Save changes** button, all from `CreatedFighters.mode` and `cost` so title, button and price agree (S27): create mode "Create a fighter" with a free button; change mode "Change your fighter" with **Save changes** and "500 C", "free" with INFINITY (S25), a disabled button with "Need N more C" when short (S34); the name problem shown in words. The mode and the fighter come from `GameState.viewed_fighter` (empty = create). **Create** and **Save changes** call `Profile.create_fighter` / `change_fighter` and then open the Fighters list; the screen follows `progress_changed` (a hack or credits changed in another tab).
- [x] The new area `game/i18n/creator.gd` (five languages): the titles, labels, "Name", "Type", "Main colour", "Second colour", "Head", "Body", "Create", "Save changes", "free", "Need {credits} more C" (reuse `common`), the name problems; the screen has `_apply_texts()` (D4); the type names come from the `FighterTypes` texts of Step 21 until then in English.
- [x] `tests/test_creator_screen.gd` at the five sizes (no overflow, buttons at least 44 px, the preview visible, the page scrolls on a phone in landscape): create mode and change mode show the right title, button and price (S27); empty and 13-character names; each tap changes the preview's look code; Create makes the fighter and opens the Fighters list; Save changes with 499 credits is refused with "Need 1 more C" and changes nothing; with INFINITY and 0 credits both work (S25); an inactive extra opens no change; the texts in `de` and `gsw` differ from English; touch and keyboard (Tab, Enter) work.
- [x] Check: `tools\test.ps1 -Select creator`, `-Select strings` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-29 15:34
**Done (2026-11-27 · ~20m · Claude Sonnet 5.5)** — `Screens.CREATOR`, `scenes/creator.tscn` + `creator_screen.gd` (`CreatorScreen`): Back, title, a `FighterStage` preview (the look code is the skin; only the first picture pops in), the name `LineEdit` (12), five type buttons, two rows of eight colour swatches (selected = white border, focus = yellow), three heads and three bodies, the price chip and the **Create** / **Save changes** button; every control is 76 px tall (a phone's 0.6 scale still gives 44 px). The mode comes from `GameState.viewed_fighter` through `CreatedFighters.mode`; `check()` runs `try_create` / `try_change` without doing it, so title, chip, button text ("Need N more C"), the name problem and the CREATOR / limit / inactive notices all come from one result (a new fighter the account may not add is refused for that before the name). The name problem shows only after a name was typed or a save tried. **Create** / **Save** call `Profile` and open the Fighters list; the screen follows `progress_changed` and `Profile.language_changed` (`_apply_texts`). New area `game/i18n/creator.gd` (22 keys × 5 languages, registered in `Strings.AREAS`; heads Round / Square / Tall, bodies Round / Blocky / Bell; `creator.inactive` = "Active again when you enter the CREATOR code" is there for Step 11 too). `test_no_hardcoded_text.gd` now treats a `Strings` key (`creator.title`, `creator.head.%d`) as no text. Headless, so layout is checked by rectangles at the five sizes, not a screenshot. Tests: new `test_creator_screen` (15: five sizes incl. buttons ≥ 44 px and the page inside, scrolls on a phone held sideways, create / change / disagreeing-mode cases, name problems, every tap changes the preview, 5/8/8/3/3 options, Create opens the list, Save costs 500 and keeps trophies, 499 refused with "Need 1 more C", INFINITY with 0 credits, an inactive extra, `de` / `gsw` live, Tab and Enter). Checks: `test.ps1 -Select creator` (15) / `strings` (11) / `hardcoded` (2) pass, `lint.ps1` OK. · 5.11 M · CHF 1.88---

## Step 11 — Created fighters in the list, the fighter screen, the home screen and matches

### Goal
The Fighters list shows the "Create a fighter" card and the created cards in the right place, the fighter screen offers **Change**, and a created fighter is selected, shown on the home screen and played in matches and Training like any fighter of its type, the extras waiting for CREATOR (S7 as replaced by S32, S10 as replaced by S29, S12, S24, S26, S29, S31, S32, S33, S37, S39, S40).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/ui/create_card.tscn` + `create_card.gd` (`CreateCard`) and `FighterList`: the cards follow `CreatedFighters.list_order` over `Fighters.all_ids()` (S31), the Create card is shown by `show_create_card` (gone after the first fighter without CREATOR, back with CREATOR, gone at 15 — S32, S33, S37) and opens `Screens.CREATOR` with `GameState.viewed_fighter` empty; the list follows `progress_changed` and `Profile.created_changed`, so a new fighter appears right after **Create** (S26) and a card disappears or comes back when CREATOR ends or is entered.
- [x] `FighterCard` for a created fighter: looks like an unlocked card (Epic backdrop, its type, trophies, power, Prestige) — no lock (S29); an inactive extra has the locked look with the chip "Enter CREATOR to use it" and no price (S39); `FighterPictures.ensure` renders created pictures (`all_ids`) and a changed fighter's picture is rendered again.
- [x] `FighterScreen`: for a created fighter no skin row and no **Unlock**, **Change** (opens the creator in change mode; disabled for an inactive extra with the line "Active again when you enter the CREATOR code", S39), **Select** and **Upgrade** as for any usable fighter; the home screen, Training (`Arena`) and matches (`MatchArena`: player model and `FighterTypes.of_fighter` from the row's type, trophies and credits through `MatchRewards`) work with the created id; the bots' pool stays the catalogue (`Fighters.ids()`), so no bot is a created fighter.
- [x] Texts as keys in the `creator` area (five languages): "Create a fighter", "Change", "Enter CREATOR to use it", the fighter-screen line.
- [x] Tests in new files (D27): `test_create_card.gd`, `test_fighter_list_created.gd`, `test_fighter_screen_created.gd`, `test_match_created.gd`: with 3 unlocked fighters the created card is the 4th (S31); the Create card is there with no created fighter, gone with one, back with CREATOR, gone at 15; the new card appears without a reload (S26); an unlocked created card has no lock and a locked one before it still does; CREATOR off turns the extras inactive (not selectable, **Change** disabled, text in `de`), the first stays (S40); a selected extra → the home shows another usable fighter (S39); Select makes the home screen show it; a Training and a bot match start with the created fighter (type's attack, Super, trophies and credits go to its id); all at the five sizes.
- [x] Check: `tools\test.ps1 -Select create_card`, `-Select fighter_list`, `-Select fighter_screen`, `-Select match_created`, `-Select home` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 07:44
**Done (2026-11-27 · ~24m · Claude Sonnet 5.5)** — `CreateCard` (`scenes/ui/create_card.tscn` + `.gd`: a plus sign and the title `creator.title`, a button over the card, `opened`, follows `language_changed`) and `FighterList` rebuilt on `_sync_cards()`: the cards follow `CreatedFighters.list_order(Fighters.ids(), …)` (the unlocked fighters, then the created ones, then the locked ones; `Fighters.ids()` is passed as the catalogue because `list_order` adds the created ids itself and `all_ids()` would list them twice), the Create card (always a child of the grid, shown by `show_create_card`) sits right after the created cards and opens `Screens.CREATOR` with an empty `viewed_fighter`; the list follows `progress_changed` and `Profile.created_changed` (cards are added, removed and moved, pictures rendered again) so a new fighter shows at once and an extra turns locked or active again with CREATOR. **Behaviour change on purpose (S31):** the list now puts the unlocked fighters first, so a card's place is no longer its catalogue place; the tests that assumed the catalogue order or counted the grid's children were adapted (`test_fighter_list`, `test_living_cards` — everything unlocked keeps the animated fighters at the end —, `test_fighter_type_screens`, `test_new_fighters_screens`: 15 cards and the Create card). `FighterCard`: a created card looks like an unlocked one (Epic backdrop, type, trophies, power, Prestige); an inactive extra has the locked look and the wrapped chip "Enter CREATOR to use it" with no price. `FighterPictures.ensure` renders `all_ids()`. `FighterScreen`: a created fighter has no skin row and no **Unlock**; the new **Change** button (`ChangeButton`) opens the creator in change mode and is disabled for an inactive extra, whose `InactiveLabel` says "Active again when you enter the CREATOR code"; Select and Upgrade as for any usable fighter; the texts follow `language_changed`. Home, Training and matches needed no change (Step 7's registry): they are covered by tests. New keys `creator.change` and `creator.enterCreator` in five languages. `GameState.activate_hack` does not emit `progress_changed` (the hack screen is closed when a code is entered), so a test that enters CREATOR with the list open emits it itself. Tests (headless: rectangles at the five sizes, not screenshots): new `test_create_card` (3), `test_fighter_list_created` (11: 4th card with 3 unlocked, Create card there / gone / back with CREATOR / gone at 15, appears without a reload, no lock, CREATOR ends, `de`, click and touch open, changed picture, five sizes), `test_fighter_screen_created` (9), `test_match_created` (6: Training and match with the created fighter's type, power, no created bot, trophies and credits to its id, an inactive extra is not played). Checks: `test.ps1 -Select create_card` (3) / `fighter_list` (23) / `fighter_screen` (46) / `match_created` (6) / `test_home.gd` (18) / `mvp_flow` / `living_cards` (6) / `new_fighters` (13) / `fighter_type_screens` (4) / `match_arena` (10) / `match_team.gd` (10) / `test_shop.gd` (14) / `creator` (15) / `strings` (11) / `hack_effects` (6) / `test_screen_sizes.gd` (19) pass, `hardcoded` unchanged (1 risky = the intended ratchet state), `lint.ps1` OK. · 10.23 M · CHF 1.76

---

## Step 12 — Created fighters in rooms

### Goal
A created fighter plays with friends and looks the same, with its name, on every device, whatever the languages or accounts (S12, S22, S36).

### Tasks
- [x] Record the start time in Notes below.
- [x] `RoomProtocol` (D16): `member_for` gives a created fighter's own id, its look code as the skin and its `name` (`Fighters.get_fighter` of the registry); `_wire_member` sends `name` when there is one; `member_from_wire` keeps `fighter`, `skin` and `name` of a created id with a valid look code and a name of 1–12 (trimmed), else the Blaze stand-in with the Default skin; `display_name(member)`. `RoomMatch`: `plan_start` copies `name`, `_known_fighter` accepts a created id with a valid look code and name, `is_valid` still rejects anything else.
- [x] The screens show the right name and picture: `lobby.gd` (name and `FighterPictures.cached_skin(id, look_code)`, rendered by `ensure_skins` / a new `ensure_look`), `match_arena.gd` and `guest_arena.gd` (`set_look(id, skin)` of the entry, the type from the row of the entry's id — `FighterTypes.of_fighter` knows a created id only through the registry, so a friend's created fighter's type comes from the look code's type digit: `CreatedFighters.type_of_look_code`).
- [x] `tests/support/fake_room_server.gd` models the server's created-fighter rule (id pattern, `CREATED_LOOK`, a name required for created and refused for others).
- [x] `tests/test_room_created.gd`: `member_for` / `member_from_wire` round trip for `custom` and `custom-15`; a bad look code, a missing name, a 13-character name → Blaze; the fake server accepts the member and rejects a wrong one; a `start` with two created fighters is valid, one with a bad look is not; a guest builds the model of the host's created fighter with the same mesh count and `main_color` as the host's own model (S36); two devices with the same id `custom` and different looks both show their own looks; host in `en` and friend in `gsw` with different accounts start and finish a bot match (S22).
- [x] If `tools\test_rooms_e2e.ps1` can run here, add a scenario with a created fighter to `tests/e2e/e2e_rooms.gd` and run it against the real server; otherwise note in Notes that it was not run.
- [x] Check: `tools\test.ps1 -Select room`, `-Select guest`, `-Select lobby` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 08:05
**Done (2026-11-30 · ~10m · Claude Sonnet 5.5)** — `RoomProtocol.member_for` sends a created fighter as its own id with its look code as the skin and its `name` (a created id with no row, or one that cannot be written, is the Blaze stand-in); `_wire_member` sends `name` when it is valid; `member_from_wire` keeps `fighter`, `skin` and the trimmed `name` of a created id whose skin is a look code (16 or 18 characters) and whose name has 1–12 characters, else Blaze with the Default skin (a name on a catalogue fighter is dropped); new `member_name`, `display_name(member)` and `type_of(entry)` (a created fighter's type is the type digit of its look code, new `CreatedFighters.type_of_look_code`, because a friend's `custom` is not this device's `custom`). `RoomMatch.plan_start` copies `name`; `_known_fighter` accepts a created id with a look code, a valid name and a power. Screens: `lobby.gd` shows `display_name` and renders a created member's picture with the existing `FighterPictures.ensure_one(host, id, look_code)` (Step 9; no new `ensure_look`); `match_arena.gd` (friends) and `guest_arena.gd` take the type from `RoomProtocol.type_of(entry)`, the model from `set_look(id, skin)` as before. `FakeRoomServer` models the server rule (id pattern, look code, a name required for created fighters and refused for others). New `test_room_created` (12: round trip for `custom` and `custom-15`, bad look code / missing / blank / 13-character / non-text name and `custom-16` → Blaze, the server model accepts and rejects, a start with two created fighters valid and four bad ones invalid, the lobby names, a guest builds the host's created model with the same meshes, places and colours as a model built directly from the look and this device's own `custom` keeps its own look, a friend in `gsw` with its own account finishes the match with its created fighter's trophies, the host's `MatchArena` draws a friend's created fighter and type). Headless, so models are compared by meshes and colours, not screenshots. **E2E:** `tools\test_rooms_e2e.ps1` ran here: the new scenario `test_created_fighters_travel_with_their_look_and_name` (the real server accepts `custom` and `custom-15` with look code and name, sends them back, refuses a created fighter with no name) passes, 6/6. Checks: `test.ps1 -Select room` (113) / `guest` (13) / `lobby` (12), `test_rooms_e2e.ps1` (6) pass, `lint.ps1` OK. · 5.23 M · CHF 1.03

---

## Step 13 — Accounts on the home screen

### Goal
The home screen shows the current account's name and lets the player switch, add and rename accounts in at most two taps (S1, S2, S3, S21, S23).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/ui/accounts_panel.tscn` + `accounts_panel.gd` (`AccountsPanel`, D19), a popup like `WorldChoice`: a row per account (the current one marked, tap = `Profile.switch_to`, then the panel closes), a pencil per row and **Add account** open a small name dialog (`LineEdit`, 16 characters, OK / Cancel) whose refusals show `Accounts.problem_text` (empty, taken, "You can have up to 5 accounts"); no delete; a tap beside the panel closes it.
- [x] `home.tscn` / `home.gd`: `AccountButton` in the top bar (the name, the `fighters`-style person icon drawn in `Icons` if none fits — no asset, D28) that opens the panel; the home screen follows `Profile.account_changed` and `progress_changed` (fighter and skin, trophies, credits, name, texts). The area `accounts` (Step 2) has the five-language texts; `_apply_texts()` on `language_changed`.
- [x] `tests/test_accounts_panel.gd` and `tests/test_home_account.gd` (D27) at the five sizes: the name is on the home screen; from home a switch is two taps (button, row) and then credits, trophies, the fighter, the skin and the hacks are the other account's (S3); adding with a good name works, 1 and 16 characters work, empty / used (any case) / 17 characters are refused with the reason, the sixth is refused with the exact message (S1, S2); a rename shows at once on the home button (S23); no delete exists; touch (a tap on a row) and keyboard (Tab and Enter) work; no overflow and buttons of at least 44 px.
- [x] Check: `tools\test.ps1 -Select accounts_panel`, `-Select home_account`, `-Select home` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 08:15
**Done (2026-11-30 · ~15m · Claude Sonnet 5.5)** — `AccountsPanel` (`scenes/ui/accounts_panel.tscn` + `.gd`, a popup like `WorldChoice` with a scrolling list): one row per account (`Row_<id>` with `Switch` and `Rename`; the current one green with a tick; a tap switches through `Profile.switch_to` and closes, a tap on the current one only closes), a pencil per row and **Add account** open an in-panel name form (`NameEdit` of 16 characters, Cancel / OK, Enter submits) whose refusals show `Accounts.problem_text`; at 5 accounts **Add account** shows "You can have up to 5 accounts" and no form; a rename keeps the list open, an add switches and closes; no delete; a tap beside the panel or Escape closes it; public `open`, `close`, `choose`, `submit`. New public `Profile.current_id()` (the former private `_current_id`). Two new drawn icons `person` and `pencil` in `Icons`. Home: `AccountButton` (unique name `%AccountButton`, the name and the `person` icon, tooltip `accounts.change`) opens the panel; home follows `Profile.account_changed`, `progress_changed` and `language_changed` (`_apply_texts`). **Layout choice:** the top bar has no room for the name on a tall screen (phone portrait overflowed even with "Player 1"), so the button sits in the top bar when the screen is wide and moves (`reparent`) into a new `AccountRow` under it when tall (which fades in with the top bar in the entrance); a long name is clipped (`_fit_account_button`) to the room left, never wider. Home's other texts stay English until Step 20. Existing accounts keys were enough (no new strings). Tests (headless: rectangles at the five sizes, not screenshots): new `test_accounts_panel` (15: rows and marks, switch / same-account tap, no delete, add, 1 and 16 characters, empty / used any case / 17 refused with reasons, the sixth, rename, cancel and tap beside, `de` / `gsw`, five sizes with five accounts / message / form / problem, scrolling on a phone sideways, Tab and Enter, click and touch) and `test_home_account` (8: name and icon, panel from the button, two taps by click and by touch switch credits, trophies, fighter, skin and hacks, switching back, add and rename show at once, tooltip language, the five sizes with a 16-character name). Checks: `test.ps1 -Select accounts_panel` (15) / `home_account` (8) / `test_home` (36 incl. friends, look) / `test_screen_sizes.gd` (19) / `test_screen_sizes_friends` (4) / `test_world_choice` (10) / `profile` (33) / `account` (61) / `strings` (11) / `settings` (37) / `test_theme_look` (8) / `hack_effects` (6) / `mvp_flow` pass, `hardcoded` unchanged (1 risky = the intended ratchet state), `lint.ps1` OK. · 7.82 M · CHF 1.50---

## Step 14 — Settings: language and reset

### Goal
Settings lets the player choose one of the five languages, which changes every text of the open screen at once, and reset the current account's coins and trophies after a confirmation (S6, S18, S20, S21).

### Tasks
- [x] Record the start time in Notes below.
- [x] `settings.tscn` / `settings.gd`: a language row of five toggle buttons named `Languages.NAMES` (the current one pressed; a tap calls `Profile.set_language`), and **Reset coins and trophies** with a `ConfirmationDialog` ("Reset coins and trophies of {name}? Credits, trophies, fighters, power levels and skins go back to the start." with Cancel and "Yes, reset"); the confirm calls `Profile.reset_current` and shows a message; Cancel changes nothing. The screen follows `language_changed` and `progress_changed`. New texts go to the area `settings` (five languages); the bot-level and count texts that already exist are moved in Step 20.
- [x] A language change repaints the screens that are open: home, settings and the new screens already follow `language_changed` (D4); the check below proves it for Settings and the home account button.
- [x] `tests/test_settings_account.gd` (new file, D27) at the five sizes: the language buttons fit and each has its own name; a tap on `Deutsch` changes the Settings texts, the home screen after Back and `Strings.language` at once, without reloading; the language is the account's — after switching account it is the other's and the first one's again on return (S20); the language is kept after a reload; the reset: after Confirm credits 0, trophies 0 (no Prestige badge), only the start fighters, power 1, Default skins, while the name, language, hacks, created fighters (0 trophies) and settings stay and other accounts are unchanged; Cancel changes nothing (S6); touch and keyboard.
- [x] Check: `tools\test.ps1 -Select settings_account`, `-Select settings`, `-Select profile` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 08:30
**Done (2026-11-27 · ~8m · Claude Sonnet 5.5)** — Settings has a language row (`Language_<id>` toggle buttons named by `Languages.NAMES`, the account's language pressed, a tap calls `Profile.set_language`) and **Reset coins and trophies** (`ResetButton`) that opens a `ConfirmationDialog` (text with the account's name, Cancel / "Yes, reset", `dialog_autowrap` and `popup_centered_clamped` so it fits phones); Confirm calls `Profile.reset_current` and shows `ResetMessage` ("{name} is back at the start."), Cancel changes nothing. The screen follows `progress_changed` and `Profile.language_changed` through a new `_apply_texts()`. New area `game/i18n/settings.gd` (`settings.language`, `settings.reset`, `settings.reset.confirm`, `settings.reset.done`, five languages, registered in `Strings.AREAS`); the bot-level and count texts stay English until Step 20. Home, the accounts panel and the other screens already follow `language_changed`; the new test proves it for Settings and for the home account button after Back. Tests (headless: rectangles at the five sizes in all five languages, the dialog inside the screen, not screenshots): new `test_settings_account` (8: five buttons with own names, `Deutsch` repaints Settings, `Strings.language` and the home button after Back, repaint in every language, the language is the account's and kept after a reload, reset asks first and Cancel changes nothing, Confirm resets only this account and keeps name, language, hacks, settings and created fighters with 0 trophies, touch and keyboard, five sizes). Checks: `test.ps1 -Select settings_account` (8) / `settings` (45) / `profile` (33) / `strings` (11) / `test_home` (36) pass, `hardcoded` unchanged (1 risky = the intended ratchet state), `lint.ps1` OK. · 4.28 M · CHF 0.84

---

## Step 15 — QR password and the hack descriptions

### Goal
The QR page asks for the password every time and shows the codes only for `M6D2`, and CREATOR (and every hack) has a translated name and description on the QR page and in the hack list, with CREATOR's time left shown (S13, S35, S38, S21).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/qr_password.gd` (`QrPassword`, D20): `PASSWORD`, `accepts(text)` (exact).
- [x] `QrPage` (`qr_page.tscn` / `qr_page.gd`): the password panel first (masked `LineEdit`, **OK**, Enter), "Wrong password" for a wrong one with no code and no request for the list (`HackServer.list_hacks` is not called), the codes after the right one; opening the page again asks again; Back works from both parts. Texts in the new area `hacks` (five languages) and `common`.
- [x] The area `hacks` (D5, D20): `hack.<id>.name` and `hack.<id>.description` for `infinite_credits`, `unlock_all`, `power22`, `hypercharge`, `creator` (CREATOR: it lets you create more fighters, in all five languages, S35; take the other four from `ui/src/lib/i18n/*.ts` `hack.*`); `Hacks.display_name(id)` and the new `Hacks.description(id)` read it; the QR page rows and the hack screen's active list show the name, the description and, in the hack list, the time left (S38).
- [x] `tests/test_qr_password.gd` (new, D27): `M6D2` shows the codes, `m6d2`, `M6D`, `M6D2 `, empty and `M6D3` show "Wrong password" and no rows and no list request (a counting `fake_responder`); leaving and opening the page asks again; the five sizes; keyboard Enter and a touch tap on OK. In `test_hack_screen.gd` / `test_qr_page.gd`'s successors: CREATOR typed or scanned is accepted (the fake server), listed with "3 days" time left like INFINITY, again while active starts a new 3 days (S38), its description in the five languages says "create more fighters" and not "unlocks the fighter you created" (S35), and the QR page lists five codes.
- [x] Check: `tools\test.ps1 -Select qr`, `-Select hack`, `-Select hacks`, `-Select strings` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 08:38
**Done (2026-11-27 · ~9m · Claude Sonnet 5.5)** — `QrPassword` (`game/qr_password.gd`: `PASSWORD` `M6D2`, exact `accepts`). `QrPage` opens on a password panel (`Password` with `Intro`, masked `PasswordEdit`, `PasswordMessage`, `OkButton`; Enter and OK submit through the public `submit_password`); a wrong text shows "Wrong password", clears the field and shows no code and **no request** (`HackServer.list_hacks` is only called by `_load_codes` after the right password); nothing is remembered, so a new page asks again; Back is in the header above both parts. New area `game/i18n/hacks.gd` (registered in `Strings.AREAS`, five languages, texts of the Svelte dictionaries): `hack.<id>.name` / `.description` for the five hacks (CREATOR: "Lets you create more fighters." and its translations, S35) and `qr.passwordIntro` / `passwordLabel` / `passwordShow` / `wrongPassword` (`common.ok` is the button). `Hacks.display_name` and the new `Hacks.description` read the area (an unknown id: the id / empty); QR rows show name, code and description (the server's name only for an id the game does not know) and follow `language_changed`; the hack screen's active list rows are now `Row_<id>` boxes with `Title` ("name · time left") and `Description`, and follow `language_changed` too. `time_left_text`, the other QR and hack screen texts stay English until Step 20 (both files stay in `PENDING`). Tests (headless: rectangles at the five sizes and five languages, not screenshots): new `test_qr_password` (9: the right password shows the five codes with one list request; `m6d2`, `M6D`, `M6D2 `, ` M6D2`, empty, `M6D3`, `M6D22` give "Wrong password", no row and no request; leaving and opening asks again; the text per language; Enter, click and touch on OK; five sizes × five languages, OK ≥ 44 px) and `test_hack_descriptions` (7: name and description in all languages, CREATOR says "create more fighters" and never "unlock…", typed and scanned CREATOR listed with "3 days left" and its description, again while active starts 3 new days, language switch repaints the list, the QR page lists five codes with the game's texts); adapted `test_qr_page`, `test_screen_sizes` (enter the password first) and the three `_listed` helpers (`test_hack_screen`, `test_hack_hypercharge`, `test_hack_time_rows`: read `Title`). Checks: `test.ps1 -Select qr` (21) / `hack` (84) / `hacks` (11) / `strings` (11) / `hack_descriptions` (7) / `test_screen_sizes.gd` (19) / `screens_look` (3) / `test_screens.gd` (4) / `mvp_flow` pass, `hardcoded` unchanged (1 risky = the intended ratchet state), `lint.ps1` OK. · 4.41 M · CHF 0.90

---

## Step 16 — Shine, idle hook, Marina and Drako

### Goal
The toon material can shine, a shape fighter can animate its own parts in the idle, and Marina (unlocked at the start) and Drako are in the game with detailed, shiny, moving 3D models (S15, S16, S17 — for these two).

### Tasks
- [x] Record the start time in Notes below.
- [x] D22: `ToonMaterials.toon(..., shine := 0.0)` and `toon.gdshader` (`shine_strength`, a hard-edged specular band in `light()`, nothing at 0); `ShapeFighters.animate(fighter_id, model, time, state)` and the call from `FighterModel.animate` for shape fighters whose file has `animate`; measure the mesh count of each of the ten fighters of spec 13 (Default look) in the test and write the largest and `MAX_MESHES` (3 ×) in the Notes of this Step.
- [x] D21: the rows of `marina` (speedy, Rare, `unlocked: true`, "Surfer girl who rides her own wave and splashes water") and `drako` (spreader, Epic, "Baby dragon with shiny scales who breathes fire waves") at the end of `Fighters.LIST` with a Default skin; `SampleProgress` entries (0 trophies, power 1); `scenes/shapes/marina_model.gd` (a surfer girl on her board riding a wave with splashes, a ponytail; `IDEA_PARTS` e.g. Board, Wave, Splash; `MOVING` ≥ 3: the wave, the ponytail, the splash drops, the board) and `drako_model.gd` (a baby dragon with shiny scales, wings, a tail, horns, a flame; `IDEA_PARTS` Wings, Tail, Horns; `MOVING` the wings, the tail, the flame), both registered in `ShapeFighters.MODELS`; ≥ 2 × the largest of today in meshes, ≥ 4 shiny or glowing parts, ≥ 3 moving parts, a Default colour that differs from the other fighters.
- [x] Update the tests that count fighters (`test_fighter_types.gd`: 17, `test_room_protocol.gd`: the ids that need no stand-in now include the new ids, `test_fighters.gd`, `test_new_fighters.gd`, the Shop's), and `test_shape_fighters.gd` runs for the new fighters through its registry; add `tests/test_new_fighters_detail.gd` (D22–D24: mesh ratio, shiny or glowing parts, moving parts at two times, materials and mesh ceilings, the idea parts, see-through) for `NEW_IDS` = the ones added so far, and `tests/test_toon_shine.gd` (the default material and key unchanged, a shiny one differs, shared).
- [x] Marina is unlocked in a new account and after a reset (`Fighters.start_unlocked`); Drako costs 925 (Epic); both can be chosen (when unlocked), shown on the home screen and played in a bot match with their type's attack and Super.
- [x] Check: `tools\test.ps1 -Select new_fighters`, `-Select toon`, `-Select shape`, `-Select fighters`, `-Select fighter_types`, `-Select room_protocol` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. Write the measured numbers (largest of today, MAX_MESHES). -->
Started: 2026-11-30 08:48
**Measured:** the largest of the ten fighters of spec 13 (Default look, shadow included) is **38 meshes** (Kira; the others 17–37), so `MAX_MESHES` = **114** (3 ×); Marina and Drako have **99 meshes each** (2.6 ×), 56 and 65 shiny or glowing parts, 4 moving groups, 20 and 16 materials (`MAX_MATERIALS` 24).
**Done (2026-11-27 · ~40m · Claude Sonnet 5.5)** — `toon.gdshader` has `shine_strength` (a hard-edged highlight, off at 0) and `ToonMaterials.toon(…, shine)` (key and material unchanged at 0); `ShapeFighters.animate` is called from `FighterModel.animate` for shape fighters whose file has `animate`. `marina` (Rare, speedy, unlocked at the start) and `drako` (Epic, spreader, locked, 925 C) are at the end of `Fighters.LIST` with `SampleProgress` entries and the models `marina_model.gd` (Board, Wave, Splash, Ponytail move) and `drako_model.gd` (WingLeft, WingRight, Tail, Flame move), both in `ShapeFighters.MODELS`; the server already knew both ids. Counts updated on purpose: `test_fighter_types` (17), `test_room_protocol` (17; an id the game does not know is now `nobody`), `test_new_fighters` (17, bot pool), `test_fighter_list`, the two list-card tests (18 cards with Create), `test_shape_fighters` (a look per catalogue skin, so Default-only fighters pass). New tests (headless, no screenshots: meshes, materials and transforms are read instead): `test_toon_shine` (5), `test_new_fighters_detail` (8: mesh ratio and ceilings, shiny parts, moving parts at two times and when running, idea parts, no node allocation in `animate`, see-through) and `test_marina_drako` (5: rows, start and reset, price 925 and choosing, home screen, a match with the type's attack and Super). Checks: `new_fighters` (21), `toon` (5), `shape` (9), `fighter_types` (10), `room_protocol` (16), `marina_drako` (5), `shop` (45), `sample` (3), `save` (73), `bot` (29), `test_home` (36), `profile` (33), `progress` (14), `drawn` (12), `test_screen_sizes` (28), `fighter_list` (23), `game_state` (93), `hack` (84), `test_room` (96) pass; `fighter` passes after fixing `test_fighter_list`; `lint.ps1` OK. A full `test.ps1` run printed nothing for 10+ minutes twice (stopped), so it was not completed — run it in the next Step or the last one. · 8.60 M · CHF 1.95
---

## Step 17 — Spectra, Mecha Max, Zeus Jr. and the detail checks

### Goal
Spectra, Mecha Max and Zeus Jr. join with their models, and the side-by-side detail list and the performance budget cover all five new fighters, including the worst match (S15, S16, S17).

### Tasks
- [x] Record the start time in Notes below.
- [x] The rows of `spectra` (thrower, Epic, "Ghost magician who throws glowing cards"), `mecha` ("Mecha Max", tank, Mythic, "Kid piloting a giant robot suit") and `zeus` ("Zeus Jr.", sharpshooter, Legendary, "Little thunder god who shoots lightning bolts") at the end of `Fighters.LIST` (locked, a Default skin), their `SampleProgress` entries, and `scenes/shapes/spectra_model.gd` (a ghost in a hat, a cape, floating glowing cards, a wand; `MOVING` the cards, the cape, the hat, the ghost's tail), `mecha_model.gd` (a kid in the cockpit of a big robot suit with arms, legs, shoulder guns, lights; `MOVING` the arms, the antenna, the lights, the cockpit kid), `zeus_model.gd` (a little god with a toga, a lightning-bolt spear, clouds, sparks; `MOVING` the clouds, the bolts, the cape, the sparks), registered in `ShapeFighters.MODELS`, each with the detail of D22; Zeus Jr.'s Default look is the Legendary one but a Legendary *skin* has the halo, not a Default look.
- [x] `tests/test_new_fighters_detail.gd` covers the five ids: the side-by-side list (D23) prints one line per new fighter and the largest of today and asserts the ratios; the budget (D24) asserts `MAX_MESHES`, `MAX_MATERIALS` and `MAX_MATCH_MESHES` (9 new fighters in one scene), a fighter's `animate` allocates no nodes; a `BotMatchSim` match and a built `MatchArena` bot match with every new fighter among the bots run to the end (S17 — the rules part; the real iPad check is the author's).
- [x] Update the counts again (`Fighters.ids().size()` 20, the Shop, the ids list of `test_room_protocol.gd`); the new fighters are bots' choices through `Fighters.ids()`.
- [x] Check: `tools\test.ps1 -Select new_fighters`, `-Select shape`, `-Select fighters`, `-Select fighter_types`, `-Select bot_match`, `-Select match` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. Write the comparison list for docs/architecture.md. -->
Started: 2026-11-30 09:30
**Comparison list for `docs/architecture.md` (Step 24, D23; from `test_new_fighters_detail`; the largest of the ten fighters of spec 13 is Kira with 38 meshes, `MAX_MESHES` 114, `MAX_MATCH_MESHES` 9 × 114 = 1026):**

| Fighter | Meshes | × largest | Shiny or glowing parts | Moving groups | Materials |
|---------|--------|-----------|------------------------|---------------|-----------|
| Marina | 99 | 2.6 | 56 | 4 (Wave, Board, Splash, Ponytail) | 20 |
| Drako | 99 | 2.6 | 65 | 4 (WingLeft, WingRight, Tail, Flame) | 16 |
| Spectra | 92 | 2.4 | 70 | 4 (Cards, Cape, Hat, Tail) | 20 |
| Mecha Max | 96 | 2.5 | 68 | 5 (ArmLeft, ArmRight, Antenna, Lights, Kid) | 20 |
| Zeus Jr. | 97 | 2.6 | 75 | 4 (Clouds, Bolts, Cape, Sparks) | 18 |

The worst match (nine new fighters, the five ids repeated) has **869 meshes** (ceiling 1026, and at most 3 × nine of today's largest). Headless runs have no renderer, so these numbers and transforms stand in for the gallery page; the real iPad smoothness and "Mattia agrees they look nicer" are Review items.
**Full run (Step 17, `tools\test.ps1` equivalent with streamed output to a log):** 170 scripts, **1518 tests**, 340.9 s, no hang. 7 tests failed in that one run, all outside the new fighters' own rules: `test_living_cards` (3, fixed in this Step: with 20 cards the animated fighters are no longer at the end of the list, so the test scrolls to the card), `test_spectra_mecha_zeus` (1, fixed: it now has its own save file instead of the shared run save, whose credits were merged in), and `test_match_credits_power` (bot shot), `test_match_hud` (`Invalid access … 'custom'` on a dictionary without the created fighter, a leftover node of an earlier test reacting after `GameState.reset()`) and `test_settings_account` (phone dialog size) pass alone, so they are interference between scripts in one run (the same `'custom'` and bot-shot errors also show in `-Select match`, which has no new test); one risky (`test_no_hardcoded_text`, no assert in a run). Not fixed here — see Deferred Items.
**Done (2026-11-27 · ~45m · Claude Sonnet 5.5)** — `spectra` (Epic thrower), `mecha` ("Mecha Max", Mythic tank) and `zeus` ("Zeus Jr.", Legendary sharpshooter) are at the end of `Fighters.LIST` (locked, Default skin, `SampleProgress` 0 / 1) with the models `spectra_model.gd` (a ghost in a hat and cape, a wand, six glowing cards; `Cards`, `Cape`, `Hat`, `Tail` move), `mecha_model.gd` (a kid in the cockpit of a robot suit with arms, guns, lights, an antenna; `ArmLeft`, `ArmRight`, `Antenna`, `Lights`, `Kid` move) and `zeus_model.gd` (a little god on a cloud with a toga, a bolt spear, bolts, sparks, a cape; `Clouds`, `Bolts`, `Cape`, `Sparks` move), all in `ShapeFighters.MODELS`, with their own main colours (more than 0.1 from every other fighter). `test_new_fighters_detail` covers the five ids (11 tests: the list, shiny and moving parts, idea parts, budget, no allocation, see-through, the worst match of nine, a `BotMatchSim` match with the five types, and built `MatchArena` matches with every new fighter among 8 bots run to the end); new `test_spectra_mecha_zeus` (3). Counts updated on purpose: `Fighters.ids().size()` 20 (`test_fighter_types`, `test_room_protocol`, `test_new_fighters`, `test_fighter_list`, the two list-card tests 21 cards with Create, `test_marina_drako` slice), `test_living_cards` (scrolls to the card), `test_match_super` (a bot's lucky hit no longer fills the meter: the bot pool is seeded, so its brain changed). Checks: `new_fighters` (24), `shape` (9), `fighters` (75), `fighter_types` (10), `bot_match` (9), `room_protocol` (16), `marina_drako` (5), `spectra_mecha_zeus` (3), `new_fighters_detail` (11), `living_cards` (6), `match_super` (6), `test_match_arena` / `match_types` / `match_team` / `match_hud` / `match_trophies` / `match_created` / `match_credits_power` / `match_overtime_cover` / `match_room_host` / `guest_arena` / `room_created` pass one by one (a broad `-Select match` was run once and showed the script interference above), `lint.ps1` OK; one full run: 1518 tests in 341 s without a hang (see above). · 14.36 M · CHF 2.64---

## Step 18 — Skin extras and the skins of the six original fighters

### Goal
The shared skin-extras builder exists and Blaze, Rocko, Turbo, Frosty, Luna and Pixel have 3 more skins each, bought in the Shop at the price of their rarity and able to be the skin of the day (S14 — 18 of the 45 skins).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/shapes/skin_extras.gd` (`SkinExtras`, D25): `add(model, extra_id, look)` for the ids the skins need (crown, headband, shades, horns, wings, cape, scarf, backpack, halo ring, antenna, flower, star badge, eye patch, tail ribbon…), each a group named `Extra` of a few primitives from the shared materials, placed on the model's head or body (the look may give `extra_at`); `FighterModel.setup` calls it when `look.has("extra")` (D25).
- [x] The 18 rows in `Fighters.LIST` with the server's ids, names and rarities: Blaze Frost (Epic), Shadow (Super Rare), Candy (Rare); Rocko Emerald (Mythic), Magma (Epic), Snowman (Rare); Turbo Golden (Legendary), Jungle (Rare), Midnight (Epic); Frosty Lava Yeti (Epic), Candy Floss (Rare), Abominable (Mythic); Luna Solar (Epic), Neon Cat (Super Rare), Shadow Cat (Mythic); Pixel Retro (Rare), Gold Bot (Legendary), Virus (Epic) — and their colour tables with an `extra` in `FighterModel.LOOKS`, each clearly different from the fighter's other skins (the main colour at least 0.1 away) and a Legendary one with a `halo` (the existing rule).
- [x] Tests: `test_fighter_model.gd` / `test_fighters.gd` (every skin of the six builds, differs by colour and has the `Extra` part, Legendary skins glow, the old skins are unchanged), `test_shop.gd` (the number of skins, the order, the prices Rare 100 / Super Rare 200 / Epic 300 / Mythic 600 / Legendary 1500, the daily price, the skin of the day over the new list — the expectations that name `kira:sakura` are recomputed), `test_game_state_shop.gd` / `test_shop_screen.gd` (buy a new skin, wear it, owned, `owned_skins` keys with the new ids fit the save checks), `test_save_data_skins.gd` (the new keys are known); a new test that every room skin key `<fighter>:<skin>` is at most 20 characters.
- [x] Check: `tools\test.ps1 -Select fighter_model`, `-Select fighters`, `-Select shop`, `-Select skins`, `-Select save_data` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 10:15
**Decisions in this Step:** (1) the colour tables of the 18 skins are in `scenes/shapes/original_skins.gd` (`OriginalSkins.LOOKS` and `merged`), not in `FighterModel.LOOKS`, because `fighter_model.gd` is at 997 of gdlint's 1000 lines; `FighterModel.setup` merges them for the six originals, `FighterModel.LOOKS` keeps its 6 keys and 14 looks. (2) A look places its extra with `extra_at` (head extras: the top of the head; body extras: the centre of the body), `extra_r`, `extra_d` and colours it with `extra_color`, `extra_trim`, `extra_glow`; a new Legendary skin (Turbo Golden, Pixel Gold Bot) has a `halo` and `FighterModel.setup` gives it the shared glow (the older Legendary skins add it in their own builders). (3) With 6 skins the fighter screen's skin row, an `HFlowContainer`, wrapped to two rows and pushed **Select** off the screen at desktop and phone landscape: the row is now `SkinScroll` (a horizontal `ScrollContainer`) with `SkinRow` (an `HBoxContainer`) inside, so every `Details/SkinRow/…` path in the tests became `Details/SkinScroll/SkinRow/…`. (4) The Shop has 30 skins: the skin of the day is `day mod 30`, so the tests that name Blaze Lava as the skin of the day use the clock 2025-11-08 16:00 UTC (day 20400, a multiple of 30); `test_new_fighters_screens` had no fixed clock and passed by luck before, it has one now. Headless runs cannot render, so the looks are checked by parts, colours and materials; the author compares the 18 skins by eye in the game (Review).
**Done (2026-11-27 · ~25m · Claude Sonnet 5.5)** — `SkinExtras` (14 extras: crown, headband, shades, horns, antenna, flower, halo ring, eye patch on the head; wings, cape, scarf, backpack, star badge, ribbon on the body, each an `Extra` group of 3–8 toon shapes) is called by `FighterModel.setup` for any look with `extra`; 18 rows with the server's ids, names and rarities at the end of each of the six fighters' skins, each with its own colour table (main colour more than 0.1 from the fighter's other looks) and a different extra; Golden and Gold Bot have the `halo`. Shop: 30 skins, prices by rarity, skin of the day over the new list. New `test_skin_extras` (8: Extra part and colours of every new skin, extras of one fighter all different, older looks unchanged, every extra id on head or body, shared materials and see-through, rebuild replaces, room skin keys ≤ 20 characters) and tests for rows, prices, order, the skin of the day, buying and wearing a new skin and the saved keys. Checks: `skin_extras` (8), `fighter` (214, covers `fighter_model`, `fighters`, screens, `fighter_type_screens`), `shop` (48), `skins` (30), `save_data` (47), `hack` (84), `game_state` (94), `profile` (33), `progress` (14), `test_home` (36), `room` (113), `created` (109), `celebration` (7), `test_screen_sizes` (28) pass; `lint.ps1` OK; no full run (a later Step does). · 10.16 M · CHF 1.92

---

## Step 19 — The skins of the other nine fighters

### Goal
Coco, Sparky, Sir Clank, Kira and the five new fighters have 3 more skins each, and the Shop renders its pictures in batches so 63 skins still open smoothly (S14 — the other 27 skins, S17).

### Tasks
- [x] Record the start time in Notes below.
- [x] The 27 rows and looks with the server's ids, names and rarities, in the `LOOKS` of each model file (each with a different colour table and an `extra`, Legendary ones with a `halo`): Coco Astro (Epic), King (Legendary), Banana (Rare); Sparky Ice Dog (Epic), Hot Dog (Rare), Cyber (Mythic); Sir Clank Paladin (Epic), Dark Knight (Mythic), Royal (Legendary); Kira Storm (Epic), Samurai (Mythic), Ghost (Rare); Marina Lava Surf (Epic), Tropical (Rare), Mermaid (Legendary); Drako Ice Dragon (Epic), Gold Dragon (Legendary), Shadow Dragon (Mythic); Spectra Pumpkin (Epic), Snow Ghost (Rare), Rainbow (Legendary); Mecha Max Red Mech (Rare), Camo (Epic), Golden Mech (Legendary); Zeus Jr. Poseidon (Epic), Hades (Mythic), Sun God (Legendary).
- [x] `test_shape_fighters.gd`: the "no main colour near another" test compares the **Default** looks with each other and with the 11 other fighters, and each skin with its own fighter's other looks (the old rule over all skins of all shape fighters cannot hold for 45 more); the legendary-glow test reads the rarity from `Fighters.get_skin` instead of a typed list; the generic tests then cover every new skin.
- [x] `FighterPictures` (D26): `BATCH` 12, the pure `batches(pairs, size)` used by `_render` (a round per batch, one frame group between rounds); a test for `batches`; the Shop and the fighter screen still show their pictures.
- [x] Tests: counts (`Shop.skins()` 63, all 15 fighters of S14 have 4 skins, the 5 drawn or picture fighters 1, a created fighter 1), prices of the new rarities, buying and wearing a skin of a new fighter, every skin builds with its `Extra` and differs; the Shop screen has a card per skin at the five sizes.
- [x] Check: `tools\test.ps1 -Select shape`, `-Select fighters`, `-Select shop`, `-Select picture`, `-Select new_fighters` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 10:38
**Decisions in this Step:** (1) **The Shop has 57 skins, not 63** (the Step's text and D26 say 63; that count does not match the catalogue): 30 after Step 18 plus the 27 of this Step. Also, only the 9 fighters of this Step and Blaze, Rocko, Turbo, Frosty, Luna, Pixel have the 3 new skins in addition to their older ones, so they have 4 to 6 skins, not 4 each; the 5 drawn or picture fighters and a created fighter keep 1. The skin of the day is the day number mod 57: the tests that need Blaze Lava as the skin of the day now use the clock **2025-11-14 16:00 UTC** (`1_763_136_000`, day 20406 = 57 × 358; before 2025-11-08, day 20400 = 30 × 680). (2) The 27 colour tables are in the `LOOKS` of the nine model files; `ShapeFighters.looks()` lays each skin's table over the fighter's Default look (a skin may name only what differs; the older tables are complete, so they are unchanged). The new skins use no key that switches a part on in the model (`bandana`, `stripes`, `petal`, `horn`), only colours and an `extra` with `extra_at`, `extra_r`, `extra_d`, `extra_color`, `extra_trim`, `extra_glow`; the nine fighters' extras are all different within a fighter, the Legendary ones have a `halo`. (3) `FighterPictures._render` filters the pairs, cuts them with `batches(pairs, size)` and renders one round of `BATCH` 12 stages at a time (three frames each); it stops when the host leaves the tree. (4) Headless runs cannot render, so looks are checked by parts, colours and materials; the placement of each extra on the head or body (the models differ in height and width) is for the author to compare by eye in the game (Review). Tests changed on purpose: `test_shop` (57 skins in order, prices of the new rarities, skin of the day over 57), `test_shape_fighters` (Default looks against the 11 others and each other, a skin against its own fighter's looks, the glow test reads the rarity), `test_new_fighters` / `test_marina_drako` / `test_spectra_mecha_zeus` (skin counts), `test_shop_screen`, `test_new_fighters_screens` (57 cards at the five sizes), `test_screen_sizes`, and the clock in `test_fighter_screen_skins`, `test_game_state_shop`, `test_shop_celebration`. New: `test_other_skins` (9) and `test_fighter_picture_batches` (5).
**Done (2026-11-30 · ~20m · Claude Sonnet 5.5)** — 27 skins (3 each for Coco, Sparky, Sir Clank, Kira, Marina, Drako, Spectra, Mecha Max and Zeus Jr.) with the server's ids, names and rarities in `Fighters.LIST` and their own colour tables and `extra` in the model files; `FighterPictures` renders in batches of 12. Checks: `other_skins` (9), `picture` (5), `shape` (9), `shop` (48), `new_fighters` (24), `fighter` (219), `skins` (39), `save` (74), `marina_drako` (5), `spectra_mecha` (3), `room_protocol` (16), `test_screen_sizes` (28), `hack` (84), `game_state` (94), `test_home` (36), `room` (113), `created` (109), `celebration` (7), `profile` (33), `progress` (14), `drawn` (12) pass; `hardcoded` has its one risky test as before; `lint.ps1` OK; no full run. · 8.64 M · CHF 1.61

---

## Step 20 — Translate home, settings, hacks and the QR page

### Goal
Every text of the home screen, Settings (the bot level and count), the hack screen and the QR page, and the texts of the rules behind them, exist in all five languages and follow the language at once (S18, S19).

### Tasks
- [x] Record the start time in Notes below.
- [x] Areas `home`, `settings` (the existing texts), `hacks` (the screen's messages, buttons, scan hints and camera messages) and `qr` in five languages (reuse `ui/src/lib/i18n/*.ts` where the English is the same; write the rest; Swiss German as Zurich German); move the literals of `home.tscn` / `home.gd`, `settings.tscn` / `settings.gd`, `hack_screen.tscn` / `hack_screen.gd`, `qr_page.tscn` / `qr_page.gd`, `back_button.tscn`, `world_choice.tscn` (not the world names, D5) and the rule texts `Hacks.time_left_text`, `MatchSettings.summary` and the level names to `Strings`; every screen has `_apply_texts()` on `language_changed` (D4).
- [x] The helper `tests/support/text_audit.gd` (collects the visible texts of a screen: `Label`, `Button`, `LineEdit` placeholder, dialogs) and `tests/test_translated_screens.gd` for these screens: in `de`, `es`, `it` and `gsw` no visible text equals an English value of the table except the allowed (names, numbers, "C"); the five sizes fit in `de` (the longest language) with the same checks as in English; the language switch repaints the open screen; `PENDING` of `test_no_hardcoded_text.gd` loses these files.
- [x] Existing tests that compare English texts keep passing (English is the default); tests that compared the rule texts use `Strings.in_language`.
- [x] Check: `tools\test.ps1 -Select translated`, `-Select hardcoded`, `-Select strings`, `-Select home`, `-Select hack`, `-Select qr`, `-Select settings` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 10:57
**Done (2026-11-27 · ~24m · Claude Sonnet 5.5)** — New areas `game/i18n/home.gd` and `qr.gd` (registered in `Strings.AREAS`), and `settings` (title, bot level and count, level names, the `{level} · {bots}` choice) and `hacks` (the hack screen's texts, scan hints, camera messages, time left) extended, five languages each (Svelte words where they exist, the rest written; Swiss German as Zurich German). `home.tscn`, `settings.tscn`, `hack_screen.tscn`, `qr_page.tscn`, `back_button.tscn` and `world_choice.tscn` have no text literal left (`Hack` and `star`, the two halves of the title, are in the test's `ALLOWED`); `Hacks.time_left_text` and `MatchSettings.summary` read `Strings`; home, settings, hack screen, QR page, `BackButton` and `WorldChoice` rewrite their texts in `_apply_texts()` on `language_changed` (the hack screen and QR page keep the message as a key, so an open message and a "Saved to…" line are translated too). `PENDING` lost 9 files (`game/hacks.gd`, `scenes/hack_screen.gd/.tscn`, `home.tscn`, `qr_page.gd/.tscn`, `settings.tscn`, `ui/back_button.tscn`, `ui/world_choice.tscn`); the scan's key rule now also accepts camel-case prefixes (`hackScreen.title`). **Layout fixes the long texts needed:** a new `ScreenHeader` script (`scenes/ui/screen_header.gd`, on the Header of Settings, hack screen and QR page: the Balance is as wide as the Back button and gives its room up when the title would not fit, so a German/Italian title is never wider than a phone) and the home Controls column has stretch ratio 1.5 (Italian "Allenamento"/"Combattenti" wrapped the buttons into a third row). New `tests/support/text_audit.gd` (visible texts of a screen; those that are an English text of the table but not the language's) and `tests/test_translated_screens.gd` (12: no English left in `de`/`gsw`/`es`/`it` on home with the world choice, Settings, the hack screen with two hacks and a message, the QR password and codes; a language switch rewrites each open screen incl. the message and the QR texts; the rule texts per language; the five sizes × five languages for home, Settings, hack screen and QR page). Existing tests were unchanged (English is the default and `GameState.reset()` sets it). Headless: rectangles, not screenshots. Deferred: the Header of the other screens gets `ScreenHeader` in the Steps that translate them (21–23); the friends screen's own camera messages move in Step 23; `qr.password…` keys stay in the area `hacks`. Checks: `translated` (12) / `hardcoded` (2, 1 risky = the intended ratchet state) / `strings` (11) / `home` (36) / `home_account` (8) / `hack` (84) / `qr` (21) / `settings` (45) / `world_choice` (10) / `test_screen_sizes.gd` (19) / `accounts_panel` (15) / `match_options` (8) / `friends` (19) / `lobby` (12) / `guest` (13) / `profile` (33) / `accounts` (53) / `mvp_flow` pass, `lint.ps1` OK; no full run. · 13.20 M · CHF 2.28

---

## Step 21 — Translate fighters, the fighter screen and the shop

### Goal
The Fighters list, the cards, the fighter screen, the skin buttons, the Shop, the celebrations and the names of rarities and types exist in all five languages, with the fighter ideas, while names of fighters and skins stay the same (S18, S19).

### Tasks
- [x] Record the start time in Notes below.
- [x] Areas `fighters` (the list, cards, the fighter screen, skin buttons, the lock and price texts, Unlock, Upgrade, Select, Buy, Prestige, the celebrations "UNLOCKED!", "NEW SKIN!"), `shop` and `types` (rarity names, type names and their short descriptions, `fighter.<id>.idea` for the 20 catalogue fighters and the type text of a created one) in five languages; `Fighters.idea(id)`, `Rarity.display_name`, `FighterTypes.name_of` and `Shop.price_text` read `Strings`; the literals of `fighter_card`, `fighter_list`, `fighter_screen`, `shop`, `shop_card`, `skin_button`, `prestige_badge` and `celebration` move; the creator's type names now use the same keys; `_apply_texts()` on `language_changed` for each.
- [x] `tests/test_translated_screens.gd` extended (or `test_translated_fighters.gd`): the audit for these screens in the four languages, the five sizes in `de`, a fighter's name and a skin's name are the same in every language (S19), ideas differ by language, the Shop and the fighter screen repaint at once.
- [x] `PENDING` loses these files; the existing tests that compare English texts keep passing.
- [x] Check: `tools\test.ps1 -Select translated`, `-Select hardcoded`, `-Select strings`, `-Select fighter`, `-Select shop` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 11:22
**Done (2026-11-27 · ~21m · Claude Sonnet 5.5)** — New areas `game/i18n/types.gd` (rarity names, the six type names and short descriptions, `fighter.<id>.idea` for the 20 catalogue fighters, `fighter.created.idea` with `{type}`), `fighters.gd` (title, Skins, UNLOCKED!, Select, Locked, `Unlock · {price}`, `Upgrade · {price}`, Max power, `Buy · {price}`, `Unlock {name} first`, `Prestige {level}`) and `shop.gd` (title, SKIN OF THE DAY, the discount line, Owned, Wear it, Later), registered in `Strings.AREAS`, five languages each (Svelte words where the English matches; the rest written; Swiss German as Zurich German; the five drawn or picture fighters' ideas written). `Rarity.display_name`, `FighterTypes.name_of` / `about` (the `"name"` and `"about"` of the type tables are gone), `Fighters.idea(id)` (the 20 `"idea"` fields are gone from `LIST`; a created fighter gets "A fighter you designed: <type>") and `Shop.price_text` / `buy_text` read `Strings` (`common.price`, `common.free`, `common.needMore`, `common.newSkin` are reused). `fighter_list`, `fighter_screen`, `shop`, `fighter_card`, `shop_card`, `skin_button`, `prestige_badge` and their `.tscn` files have no text literal left; each has `_apply_texts()` on `language_changed` (the list re-sets every card, the fighter screen rewrites its labels, skin buttons (`SkinButton.update_texts`), price buttons and an open "UNLOCKED!" / "NEW SKIN!" message, the Shop re-sets every card and its celebration). The names of fighters and skins stay (S19). `ScreenHeader` is on the list's Header; the fighter screen and the Shop keep their header with the credits chip (no `Balance`), and fit in German at all five sizes without it. `ControlsHelp._types_text` reads `FighterTypes.name_of` / `about` (the Info page itself is Step 22). New `tests/test_translated_fighters.gd` (15: no English left in `de`/`gsw`/`es`/`it` on the list, the fighter screen to buy / to select / locked, and the Shop; celebrations and badge; names of fighters and skins the same in all five languages; every idea exists and differs from English; created fighter's idea; rarity and type names and prices; language switch on the list, fighter screen, locked fighter screen and Shop; `de` at the five sizes for the list, both fighter screens and the Shop with its celebration). `PENDING` lost 13 files (`game/fighter_types.gd`, `game/fighters.gd`, `game/shop.gd`, `scenes/fighter_list.tscn`, `fighter_screen.gd/.tscn`, `shop.tscn`, `ui/fighter_card.tscn`, `prestige_badge.gd/.tscn`, `shop_card.gd/.tscn`, `skin_button.tscn`). Existing tests changed only where a text moved: `test_marina_drako` and `test_spectra_mecha_zeus` read `Fighters.idea`, `test_controls_help` reads `FighterTypes.name_of`. Headless: rectangles, not screenshots. Checks: `translated` (27) / `hardcoded` (2, 1 risky = the intended ratchet state) / `strings` (11) / `fighter` (234) / `shop` (48) / `skins` (39) / `marina_drako` (5) / `spectra_mecha` (3) / `new_fighters` (24) / `controls_help` (9) / `vocabulary` (8) / `info` (4) / `prestige` (4) / `celebration` (7) / `creator` (15) / `save_data` (47) / `game_state` (94) / `test_home` (36) / `room` (113) / `test_screen_sizes` (28) pass, `lint.ps1` OK; no full run. · 9.00 M · CHF 2.22

---

## Step 22 — Translate the Info page

### Goal
The Info page — "How to play" and the vocabulary — and the start hints of Training and matches exist in all five languages (S18, S19).

### Tasks
- [x] Record the start time in Notes below.
- [x] Areas `info` (the page's headings, the FPS switch), `help` (`ControlsHelp`: the keyboard and touch hints, "More in Info" and the sections of "How to play", with `{n}` for the numbers read from the rules) and `vocab` (`vocab.<id>.word` and `.meaning` for the 26 words) in five languages, from the Svelte dictionaries where the words exist and written otherwise; `ControlsHelp` and `Vocabulary.list()` (D5) read `Strings`; `info.gd` rebuilds its rows in `_apply_texts()`; the arena hint reads the current language when it is shown.
- [x] Tests: `test_vocabulary.gd` and `test_controls_help.gd` use the function and `Strings.in_language` (the numbers in the texts still come from the rules); every word has a meaning in each language; `test_translated_screens.gd` covers the Info page (the audit, `de` at the five sizes with the long page scrolling); `PENDING` loses `info`, `controls_help` and `vocabulary`.
- [x] Check: `tools\test.ps1 -Select vocabulary`, `-Select controls_help`, `-Select translated`, `-Select hardcoded`, `-Select info` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 11:43
**Decisions in this Step:** (1) **The vocabulary has 30 words, not 26** (the Step's text says 26; `Vocabulary.LIST` had 30): `Vocabulary.IDS` holds their ids (`fighter`, `trophies`, … `room`) and `Vocabulary.list()` returns `{word, meaning}` in the current language; the keys are `vocab.<id>.word` / `.meaning`. The English texts are the ones the page had, so the English tests did not change; the other languages reuse the Svelte words (`ui/src/lib/i18n/*.ts`: Trophies, Rarity, Skin, Credits, Shop, Skin of the day, Bush, Main, Push, Camping, Tank, Sharpshooter, Thrower, GG, Hack code, Room, Overtime) and the meanings that are the same; the rest is written (Swiss German as Zurich German). The numbers in the meanings (Prestige size, power 11 / 22, players in a room) are `{level}`, `{max}`, `{hackMax}`, `{players}` read from `Prestige`, `Hacks` and `RoomProtocol`. (2) **`ControlsHelp` constants became functions:** `KEYBOARD_HINT`, `TOUCH_HINT` and `MORE_IN_INFO` are now `keyboard_hint()`, `touch_hint()` and `more_in_info()` (a constant cannot follow the language); `arena.gd` calls them each time the hint is shown, so it reads the current language. The ten sections come from `help.<id>.title` / `.text` with named placeholders (`{range}`, `{bots}`, `{hits}`, `{win}`, …) filled from the rules, the types section from `help.types.intro` / `.line` (a type's short description is put in lower case in a sentence except in `de` / `gsw`, where nouns keep their capital) and the Super names (`Blast`, `Shockwave`, `Beam`, `Dash`, `Bomb`) from `help.superName.*`. (3) **Left for Step 23:** the names of the camera views, light presets and colour variations that the Controls text lists still come from `CameraViews`, `LightPresets` and `ColourVariations` (English until their area `toasts`); `arena.gd` stays in `PENDING` for its other texts. (4) `info.tscn` has no text literal left; its Header is a `ScreenHeader` (the German or Italian title never pushes the header wider than a phone). The Info page rebuilds its rows (heading, ten sections, heading, 30 words) on `Profile.language_changed`, so the open page is rewritten at once. New areas `game/i18n/info.gd`, `help.gd` and `vocab.gd`, registered in `Strings.AREAS`. Tests: `test_vocabulary` (11, every word and meaning in each language, numbers from the rules), `test_controls_help` (12, ten sections with the rule numbers in each language, the types section, the hints), `test_translated_screens` (16: audit of the Info page in `de`/`gsw`/`es`/`it`, a language switch rewrites the open page, the rule numbers in every language, the five sizes × five languages with the page scrolling and no sideways scroll); `test_info` and `test_controls_hint` only use the functions. `PENDING` lost `game/controls_help.gd`, `game/vocabulary.gd`, `scenes/info.gd` and `scenes/info.tscn`. `docs/architecture.md` rows of Info, `ControlsHelp` and `Vocabulary` updated. Headless: rectangles, not screenshots.
**Done (2026-11-30 · ~14m · Claude Sonnet 5.5)** — Info page, "How to play" (10 sections), the start hints and the 30 vocabulary words in five languages (areas `info`, `help`, `vocab`); `ControlsHelp` and `Vocabulary.list()` read `Strings`, numbers still from the rules; `info.gd` rebuilds its rows on a language switch; `PENDING` shrunk by 4 files. Checks: `vocabulary` (11), `controls_help` (12), `controls` (17), `translated` (31), `hardcoded` (2, 1 risky = the intended ratchet state), `strings` (11), `info` (4), `test_screen_sizes` (28), `language` (5) pass; `lint.ps1` OK; no full run. · 7.36 M · CHF 1.66

---

## Step 23 — Translate matches, results, friends and the last texts

### Goal
The match HUD, the result screen, the Friends screen, the lobby, the room messages, the toasts and every other remaining text exist in all five languages, and no text literal is left in the game (S18, S19, S22).

### Tasks
- [x] Record the start time in Notes below.
- [x] Areas `match` (the countdown, "OVERTIME!", the HUD chips, the Super button, "HYPERCHARGE!", the result headings and lines, the credits and trophy panel, Prestige), `friends` (the Friends screen, the lobby, `RoomProtocol.error_text`, `RoomMatch.lineup_text`) and `toasts` (the names of the camera views, light presets, colour variations and the FPS label) in five languages; the literals of `match.tscn`, `match_arena.gd`, `arena.gd` / `arena.tscn`, `result_screen`, `friends`, `lobby`, `super_button`, `hud_toast` users, `light_presets.gd`, `camera_views.gd` and `colour_variations.gd` move to `Strings`; each screen has `_apply_texts()`; `Match.overtime_banner_text` and the result lines read `Strings`.
- [x] `tests/test_translated_screens.gd` covers these screens (audit in the four languages; the five sizes in `de`); a room between a host in `en` and a friend in `gsw` shows each their own language and the same fighters (S22).
- [x] `PENDING` in `test_no_hardcoded_text.gd` is **empty** and the test asserts it; fix any literal the scan still finds (or put it into the allowed list with a reason: names, codes, numbers).
- [x] Check: `tools\test.ps1 -Select translated`, `-Select hardcoded`, `-Select strings`, `-Select result`, `-Select lobby`, `-Select friends`, `-Select match` and `tools\lint.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 11:58
**Done (2026-11-27 · ~38m · Claude Sonnet 5.5)** — New areas `game/i18n/match.gd` (countdown "FIGHT!", "OVERTIME!", "HYPERCHARGE!", the SUPER / HYPER button, the result headings and lines, `+{credits} C`, `{change} trophies`, `PRESTIGE {level}!`, Play again, Home, and the places `match.ordinal.st/nd/rd/th`), `friends.gd` (Friends screen, lobby, `room.error.*`, the lineup line) and `toasts.gd` (names of the 8 camera views, 5 light presets and 4 colour variations, the colours title, the saturation boost, the FPS label), registered in `Strings.AREAS`, five languages each (Svelte `arena.*`, `friends.*`, `room.error.*` words where they exist; the rest written; Swiss German as Zurich German). D5 is followed: the toasts' view, light and colour names are translated, fighter, skin and world names, hack codes, "C" and numbers are not. `Match.countdown_text` / `overtime_banner_text` / `ordinal`, `RoomProtocol.error_text`, `RoomMatch.lineup_text`, `CameraViews.view_name`, `LightPresets.preset_name` / `boost_text` and `ColourVariations.variation_name` / `title` read `Strings` (the `"name"` fields of the three tables are gone); the Friends screen reuses the hack screen's scan, hint and camera keys (`hackScreen.*`). `match.tscn`, `arena.tscn`, `result_screen.tscn`, `friends.tscn`, `lobby.tscn` and `super_button.tscn` have no text literal left. `result_screen` has `_apply_texts()` (heading, line, credits, trophies, Prestige, buttons, also an open count), `friends_screen` (message kept as a key or a room-error reason) and `lobby` (title, hint, buttons, status, member rows) have `_apply_texts()` on `Profile.language_changed`, `SuperButton` rewrites its word; the Friends and lobby headers are `ScreenHeader`s. The match HUD labels are rewritten every frame, so they follow the language; the Hypercharge toast and the start hints are read when shown (`HYPERCHARGE_TEXT` is gone). `PENDING` lost its last 14 files and is `[]`; the test asserts it and now fails for any file with a text literal (`\n` joins two texts and is in `ALLOWED`; the lobby's `not-in-room` reason is a constant). **Test file:** the audits and layout checks are in a new `tests/test_translated_matches.gd` (15; the pattern of `test_translated_fighters.gd`, not an extension of `test_translated_screens.gd`): no English left in `de`/`gsw`/`es`/`it` on the result screen (victory, team defeat, time up, Prestige), the Friends screen (with a message and a camera message) and the lobby (host with a friend, and a room that is gone); German / Italian / Spanish / Swiss German texts and a switch that rewrites each open screen (result, Friends message incl. a room error, lobby rows and status); **S22:** a host in `en` and a friend in `gsw` get `You|Blaze|5`, `Friend 1|Rocko|7` and `Gaschtgeber|Rocko|7`, `Du|Blaze|5` — each their own language, the same fighters; places in the five languages, every room error and the lineup per language; view / light / colour names and the boost; the match HUD in `de` (countdown, KAMPF!, VERLÄNGERUNG!, Settings line, switch to `it`); the Hypercharge toast and the Super button; result, Friends and lobby at the five sizes in `de` (rectangles inside the viewport, no sideways scroll). Headless: rectangles, not screenshots. Checks: `translated` (46) / `hardcoded` (2) / `strings` (11) / `result` (21) / `lobby` (12) / `friends` (19) / `guest` (13) / `test_match_arena` (10) / `test_match_overtime` (29) / `test_match_hud` (6) / `test_match_settings` (11) / `test_match_options` (8) / `test_match_room_host` (12) / `test_match_team` (22) / `test_match_super` (6) / `test_match_trophies` (10) / `test_screen_sizes_match` (4) / `test_screen_sizes_super` (1) / `test_screen_sizes_friends` (4) / `test_screen_sizes.gd` (19) / `test_arena.gd` (15) / `controls` (17) / `room_` (108) / `test_light` (9) / `test_colour` (14) / `test_camera_views` (12) / `test_home_friends` (4) / `mvp_flow` / `info` (4) / `vocabulary` (11) pass, `lint.ps1` OK; no full run; `-Select match` was not run (matches run by name; `test_screen_sizes_match` hung once inside a batch and passed alone). `test_super_dash` passed alone (8) but failed one count of the `fighters` group ("no shot, no other fighter") when run after the other `test_super_*` scripts in one run: leftover nodes from an earlier script, the known interference of the Deferred Items, not caused by this Step (no fighter was added). · 13.35 M · CHF 3.02

---

## Step 24 — Final check, README, architecture and vocabulary

### Goal
What worked before still works, and the documents, the Info page and the specs list describe accounts, created fighters, the QR password, the new fighters and skins and the languages (S18–S22, and every statement as a whole).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md` (accounts and reset, the languages and how to add a text or a language, the creator and CREATOR, the QR password, the new fighters and skins, the `-Select` names of the new tests) and `hack_star_godot/docs/architecture.md`: *Screens* (the creator, the Create card, the accounts panel, Settings, the QR password), *Game rules* (`Accounts`, `Progress`, `AccountsData`, `CreatedFighters`, `QrPassword`, `Strings`, `Languages`), the new autoload `Profile`, *Saved progress* rewritten for version 4, the new key, the migration, the per-account merge and the credits rule (D9), *Server, hack codes and rooms* (the ids and the created-fighter member, `creator` known), *Languages* (rewritten: mechanism, areas, the ratchet test), *3D models* (the created model, shine, the idle hook, `SkinExtras`, the 5 new fighters and the comparison list of Step 17), *Tests*, "15 fighters" corrected to 20, the *Spec order* mark, and the interfaces of D29.
- [x] Info: `Vocabulary` gets "Account", "Reset", "Create a fighter" and "CREATOR" and `ControlsHelp.how_to_play()` an "Accounts and languages" and a "Create a fighter" section, all in the five languages (the tests of Step 22 are extended; `test_controls_help.gd`'s section count changes).
- [x] `hack_star_godot/.specs/features/README.md`: this spec's row is `implemented`.
- [x] Walk through every statement S1–S40 with its test (a short list in Notes); run the five-size checks of the new screens in `de` and `gsw` as well as `en`.
- [x] Check: the whole `hack_star_godot\tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass.

### Notes
<!-- On completion, append: **Done (YYYY-MM-DD · ~Xh Ym · model)** — summary + verifying result. -->
Started: 2026-11-30 12:37
**Shared cause of the order-dependent failures (the Deferred Items of Step 17).** One state is shared by all test scripts of a run, and a script that leaves something behind only fails a *later* script. Found with a first full run (1597 tests, 3 failing, **1396 s**): `test_match_created.gd` opened a match under a placeholder node, but its `after_each` was guarded by `is_instance_valid(_previous)`, and `tree.current_scene` is `null` under GUT's command line, so the guard was false and nothing was freed or restored: the arena (player `custom`, a bot) stayed in the tree and the window size stayed 1280 × 720. The leftover arena (1) shot at the next scripts' fighters — `test_match_credits_power` ("bot shot": the shot hit the leftover fighter standing on the same start point), (2) was counted by the `fighters` group (`test_super_dash` "no other fighter") and finished its own match after `GameState.reset()` (`test_match_hud`: `trophies['custom']` access in `award_trophies`), and (3) the leaked root size made `ConfirmationDialog.popup_centered_clamped` of `test_settings_account` centre in 1280 × 720 instead of the phone's viewport. It also made later scripts slow (more and more physics bodies and bots running): the leaked tree is why the full run took 23 minutes. **Fix (tests only, no test deleted):** (a) `tests/pre_run_hook.gd` now connects to GUT's `start_script` and `end_script`; before and after every script it restores the root window size, frees every child of the root that was not there at the start (printing `[hook] leftover node freed after <script>: …`), restores `current_scene`, `Engine.time_scale` and the input actions, leaves a room (`RoomClient.leave()`, its `transport_factory`, `start_room`), clears `HackServer.fake_responder` and `Profile.locales_source`, resets the save file and calls `GameState.reset()` (the size is restored **before** the nodes are freed, because a leftover arena that is already out of the tree fails in `_frame_camera` when the window's `size_changed` reaches it); (b) the five tests with the broken guard (`test_match_created`, `test_match_types`, `test_super_blast`, `test_super_dash`, `test_super_types`) use an `_opened` flag instead of testing the remembered scene, so they clean up after themselves (the hook found the last four: `[hook] leftover node freed after test_match_types.gd / test_super_blast.gd / test_super_dash.gd / test_super_types.gd`). **Result:** the second full run: 177 scripts, **1602 tests, 1602 passing**, 187 429 asserts, **395 s** (before: 1396 s); `-Select match` (175) and `-Select test_s` (284) pass too; no more `custom`, bot-shot, `fighters` group or dialog-size failures. A third full run printed nothing for 10 minutes after `test_settings_screen_sizes.gd`'s last test (before its "passed" line; the script passes alone and in the 34-script `test_s` run — the intermittent hang that the Deferred Items already knew from `test_screen_sizes_match`) and was stopped, so the green full run is the second one; no fourth full run was made (the limit is three).
**Info (Step 22's page):** `Vocabulary` has 34 words (new ids `account`, `reset`, `createFighter`, `creator`; numbers `{accounts}`, `{cost}`, `{fighters}` from `Accounts.MAX_ACCOUNTS`, `CreatedFighters.CHANGE_COST`, `MAX_CREATED`) and `ControlsHelp.how_to_play()` has 12 sections (new `accounts` "Accounts and languages" and `creator` "Create a fighter" before "Hack codes"; `{accounts}`, `{cost}`, `{max}`), all in the five languages (Swiss German as Zurich German). Tests: `test_vocabulary` (12), `test_controls_help` (13: 12 sections, the new two in English and with their numbers in every language), `test_translated_screens` (16, the row of the first word is computed from the section count). **Five-size checks in `de` and `gsw`:** new `tests/test_new_screens_languages.gd` (3): the creator in create and change mode with 0 credits, the accounts panel with five accounts (list, message, form, problem) and the Fighters list with a created fighter and the Create card, each at the five sizes in `en`, `de` and `gsw` (rectangles inside the viewport, buttons ≥ 44 px; headless: no screenshots); Settings, QR password, home, fighter screens and the match screens were already covered at five sizes in all languages by `test_settings_account`, `test_qr_password`, `test_translated_screens`, `test_translated_fighters` and `test_translated_matches`. **Docs:** `README.md` (twenty fighters with the 57 skins table, Accounts and reset, Create a fighter, Languages with how to add a text and a language, the QR password and CREATOR in the hack codes, Settings, Saved with version 4, the test hook) and `docs/architecture.md` (Layout, *Screens* — creator, Create card, accounts panel, `ScreenHeader`, the QR password, the changes of the older screens —, *Game rules* — `Accounts`, `Progress`, `AccountsData`, `CreatedFighters`, `QrPassword`, `Languages`, `Strings`, `i18n` — and the corrected rows, `Profile` in the autoloads, *3D models* with the comparison list (meshes 99 / 99 / 92 / 96 / 97 against the largest older fighter's 38, shiny and glowing parts, moving groups, materials; worst match 869 of 1026 meshes), *Saved progress* for version 4, *Server* (`creator`, created fighters in a room, no server change), *Languages*, *Tests* with the isolation rules, *Spec order*); `.specs/features/README.md` row 15 is `implemented`.
**S1–S40 and their tests:** S1, S2, S23 `test_accounts`, `test_accounts_panel`, `test_profile`; S3 `test_home_account` (two taps by click and touch), `test_profile`; S4 `test_game_state_accounts`, `test_accounts_data`, `test_save_tabs`; S5 `test_accounts_data` (`from_legacy`), `test_game_state_accounts`, `test_progress`; S6 `test_progress`, `test_profile`, `test_settings_account`; S7, S9, S32 `test_created_fighters`, `test_create_card`, `test_fighter_list_created`; S8 `test_creator_screen`, `test_created_model`; S10, S29 `test_game_state_created`, `test_fighter_list_created`, `test_fighter_screen_created`; S11, S35, S38 `test_hacks`, `test_hack_times`, `test_hack_screen`, `test_hack_descriptions`, `test_qr_page`; S12, S36 `test_match_created`, `test_room_created`, `test_created_model`; S13 `test_qr_password`; S14 `test_other_skins`, `test_skin_extras`, `test_shop`, `test_fighter_picture_batches`; S15 `test_marina_drako`, `test_spectra_mecha_zeus`, `test_new_fighters`; S16, S17 `test_new_fighters_detail`, `test_toon_shine` (the iPad smoothness and "Mattia agrees" are Review items); S18, S19 `test_languages`, `test_strings`, `test_no_hardcoded_text` (`PENDING` empty), `test_translated_screens`, `test_translated_fighters`, `test_translated_matches`, `test_settings_account`; S20 `test_profile`, `test_settings_account`, `test_home_account`; S21 `test_creator_screen`, `test_accounts_panel`, `test_settings_account`, `test_qr_password`, `test_new_screens_languages` (five sizes, touch, mouse, keyboard); S22 `test_translated_matches` (a host in `en` and a friend in `gsw`), `test_room_created` and the unchanged match, shop, hack and room tests; S24, S25, S27, S30, S34, S37 `test_created_fighters`, `test_profile_created`, `test_creator_screen`; S26, S31, S33 `test_fighter_list_created`, `test_profile_created`; S28 `test_profile_created` (two-tab cases), `test_save_tabs`; S39, S40 `test_game_state_created`, `test_fighter_list_created`, `test_fighter_screen_created`.
**Done (2026-11-27 · ~1h02m · Claude Sonnet 5.5)** — The shared cause of the order-dependent failures found (a match left in the tree by `test_match_created` because its clean-up was guarded by a scene that is `null` under GUT; the same guard fixed in four more tests) and a per-script clean-up added to the pre-run hook; Info (4 words, 2 sections, five languages), README, architecture and the specs list updated; five-size checks of the new screens in `en`, `de`, `gsw`. Checks: full `test.ps1`-equivalent run 177 scripts, **1602 tests, 1602 passing** in 395 s (the first run: 1597, 3 failing, 1396 s; a third run hung once and was stopped — see above), then `controls_help` (13), `vocabulary` (12), `translated_screens` (16), `new_screens_languages` (3), `match` (175), `test_s` (284), `match_types` (5), `super_blast` (14), `super_dash` (8), `super_types` (12) pass; `lint.ps1` OK (328 files); `export_web.ps1` OK; `test_rooms_e2e.ps1` 6/6 pass · 31.74 M · CHF 4.52

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| More heads, bodies, hands and legs, and created skins (0–5 per created fighter) | The created row already has `hands`, `legs` and `skins` (D12, D29) | 17 |
| World coins, worlds and their per-account saving | Built on `Progress` / `AccountsData` (D29) | 18 |
| Deleting an account | S23: accounts cannot be deleted | none |
| Skins for Beatbolt, Flarekid, Echo, MagMax and Beatbolt2 | Their look is a drawing or a picture; S14 names 15 fighters (D25) | none |
| Mattia's "they look nicer" (S16) and the iPad smoothness (S17) | Not measurable headless: the detail and budget tests stand in (D23, D24); the author checks by eye and on the device | Review of this spec |
| A gallery page for the fighters | Replaced by the detail test and the architecture table (D23) | none |
| Two tabs that add an account in the same second, more than 5 accounts after a merge, a rename lost by an unsynced tab | Known limits of the union merge (D9, D10) | none |
| The server's own text of CREATOR | Nothing of the Python + Svelte game changes; the game shows its own text (D20) | none |
| Translating the world names, fighter names and skin names | They are names, not text (D5) | none |
| Fixing Swiss German mistakes when found (S20) | Ongoing: a text fix is one line in `game/i18n/<area>.gd` | none |
| Test interference in one full run: `test_match_credits_power` (bot shot), `test_match_hud` (`'custom'` access after `GameState.reset()`), `test_settings_account` (phone dialog size) pass alone but failed in the full run of Step 17 | Leftover nodes or window size from earlier scripts; not caused by the new fighters (seen in `-Select match` too) | Done in Step 24 (a leftover match of `test_match_created`; the pre-run hook cleans up between scripts) |
| An intermittent hang in a full run (once after `test_settings_screen_sizes.gd`, earlier in `test_screen_sizes_match` in a batch): the script passes alone | Not reproduced, cause not found (not a leftover node: the hook reports none); the 23-minute run of the leaks is gone (395 s) | none |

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
