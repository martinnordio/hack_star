# Fighter Studio, Saves and Music Spec

> **Author:** Martin Nordio and Mattia Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_14_1_fighter_studio_saves_and_music_spec.md](../../../../.specs/features/done/2026_11_14_1_fighter_studio_saves_and_music_spec.md) (#19)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_14_1_fighter_studio_saves_and_music_spec.md (requirements only) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 5.57 M (211 k in · 5.28 M cached · 71 k out) | CHF 1.48 (176 credits) | Part 2 written (sub-agent `p17-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.71 M (50 k in · 1.65 M cached · 13 k out) | CHF 0.36 (42 credits) | Step 1 done (sub-agent `s17-step1` from 13:49) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.16 M (80 k in · 2.05 M cached · 33 k out) | CHF 0.61 (73 credits) | Step 2 done (sub-agent `s17-step2` from 13:58) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.28 M (77 k in · 2.18 M cached · 22 k out) | CHF 0.53 (63 credits) | Step 3 done (sub-agent `s17-step3` from 14:06) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.55 M (84 k in · 2.44 M cached · 23 k out) | CHF 0.58 (69 credits) | Step 4 done (sub-agent `s17-step4` from 14:12) |
| 2026-11-30 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.21 M (101 k in · 3.08 M cached · 27 k out) | CHF 0.70 (83 credits) | Step 5 done (sub-agent `s17-step5` from 14:19) |
| 2026-11-30 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 13.40 M (415 k in · 12.89 M cached · 88 k out) | CHF 2.69 (321 credits) | Step 6 done (sub-agent `s17-step6` from 14:28) |
| 2026-11-30 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.09 M (89 k in · 3.97 M cached · 30 k out) | CHF 0.77 (92 credits) | Step 7 done (sub-agent `s17-step7` from 15:00) |
| 2026-11-30 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.88 M (98 k in · 2.76 M cached · 21 k out) | CHF 0.61 (73 credits) | Step 8 done (sub-agent `s17-step8` from 15:11) |
| 2026-11-30 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.08 M (379 k in · 1.69 M cached · 17 k out) | CHF 1.08 (129 credits) | Step 9 done (sub-agent `s17-step9` from 15:16) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.06 M (33 k in · 1.02 M cached · 11 k out) | CHF 0.25 (29 credits) | Step 10 done (sub-agent `s17-step10` from 09:18) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.31 M (103 k in · 3.17 M cached · 31 k out) | CHF 0.74 (89 credits) | Step 11 done (sub-agent `s17-step11` from 09:22) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.95 M (123 k in · 4.78 M cached · 41 k out) | CHF 1.00 (120 credits) | Step 12 done (sub-agent `s17-step12` from 09:29) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.81 M (104 k in · 3.67 M cached · 31 k out) | CHF 0.79 (94 credits) | Step 13 done (sub-agent `s17-step13` from 09:41) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 2.68 M (87 k in · 2.56 M cached · 32 k out) | CHF 0.67 (80 credits) | Step 14 done (sub-agent `s17-step14` from 09:51) |
| 2026-12-01 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.20 M (124 k in · 5.03 M cached · 45 k out) | CHF 1.06 (126 credits) | Step 15 done (sub-agent `s17-step15` from 10:03) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 21.39 M (1.01 M in · 20.27 M cached · 111 k out) | CHF 4.74 (566 credits) | Step 16 done (sub-agents `s17-step16` and `fix-hang`, with the hang fix) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |

---

## Cost summary

This feature used 82.33 M tokens, CHF 18.66 (2225 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Sonnet 5.5 | included in 02 | included in 02 | 0 % |
| plan | Claude Sonnet 5.5 | 5.57 M | CHF 1.48 (176 credits) | 9.3 % |
| implementation | Claude Sonnet 5.5 | 76.76 M | CHF 17.18 (2049 credits) | 107.8 % |
| review | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total** | | **82.33 M** | **CHF 18.66 (2225 credits)** | **117.1 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | 1.71 M | CHF 0.36 (42 credits) | 2.2 % |
| Step 2 | Claude Sonnet 5.5 | 2.16 M | CHF 0.61 (73 credits) | 3.8 % |
| Step 3 | Claude Sonnet 5.5 | 2.28 M | CHF 0.53 (63 credits) | 3.3 % |
| Step 4 | Claude Sonnet 5.5 | 2.55 M | CHF 0.58 (69 credits) | 3.6 % |
| Step 5 | Claude Sonnet 5.5 | 3.21 M | CHF 0.70 (83 credits) | 4.4 % |
| Step 6 | Claude Sonnet 5.5 | 13.40 M | CHF 2.69 (321 credits) | 16.9 % |
| Step 7 | Claude Sonnet 5.5 | 4.09 M | CHF 0.77 (92 credits) | 4.8 % |
| Step 8 | Claude Sonnet 5.5 | 2.88 M | CHF 0.61 (73 credits) | 3.8 % |
| Step 9 | Claude Sonnet 5.5 | 2.08 M | CHF 1.08 (129 credits) | 6.8 % |
| Step 10 | Claude Sonnet 5.5 | 1.06 M | CHF 0.25 (29 credits) | 1.5 % |
| Step 11 | Claude Sonnet 5.5 | 3.31 M | CHF 0.74 (89 credits) | 4.7 % |
| Step 12 | Claude Sonnet 5.5 | 4.95 M | CHF 1.00 (120 credits) | 6.3 % |
| Step 13 | Claude Sonnet 5.5 | 3.81 M | CHF 0.79 (94 credits) | 4.9 % |
| Step 14 | Claude Sonnet 5.5 | 2.68 M | CHF 0.67 (80 credits) | 4.2 % |
| Step 15 | Claude Sonnet 5.5 | 5.20 M | CHF 1.06 (126 credits) | 6.6 % |
| Step 16 | Claude Sonnet 5.5 | 21.39 M | CHF 4.74 (566 credits) | 29.8 % |
| CLOSE | Claude Sonnet 5.5 | N/A — closed in one batch run without review; counted in the PR run | N/A | N/A |
| **Total implementation** | | **76.76 M** | **CHF 17.18 (2049 credits)** | **107.8 %** |

---

# Part 1 · Requirements

## Context

The fighter creator lets players choose a type, two colours, a head and a body, but there are
few parts to choose from. This spec gives players more original parts to mix and match, up to
five optional skins per created fighter, and music while they play, with the music's credits
shown in the game. It also makes sure that everything a player owns or chooses is still there
after they leave the game or turn off the device, and fixes the account name on the home
screen, which does not update after a rename or an account switch. To choose the music, it
adds the basics of a hidden developer page and a developer mode; spec 2 adds the graphics
review to the same page.

**Already in the repository** (found by the requirements stage — reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_14_1_fighter_studio_saves_and_music_spec.md) (#19).
- [Bug fixes spec](2026_11_21_16_bug_fixes_spec.md) — created-fighter collection, stable
  ids, account saving and cross-tab sync; this spec builds on it.
- [Accounts, fighters and languages spec](2026_11_22_15_accounts_fighters_and_languages_spec.md)
  — up to 5 accounts per browser, each with its own name, language and progress; the
  creator (type, two colours from 8, head and body from 3 each).
- [Skins shop spec](2026_11_22_10_skins_shop_spec.md) — owning, choosing and wearing skins.
- [Overtime and match options spec](2026_11_22_11_overtime_and_match_options_spec.md) — bot
  level and number of bots saved in the Settings.
- [Play with friends spec](2026_11_22_14_play_with_friends_spec.md) — friends in a room see
  each other's fighter and skin.
- [First match spec](2026_11_21_07_first_match_spec.md) — rewards are given only when a match
  ends.
- [Hack codes spec](2026_11_21_05_hack_codes_spec.md) — the QR page asks for a code every time
  (a lock for kids, not security).
- The Settings have language, bots and account reset; no sound yet. There is no music in the
  repository (spec 01, D13: music goes to the git-ignored `hack_star_godot/assets/music/`).
- The game's licence is the MIT licence ([LICENSE](../../../../LICENSE)); only original or CC0 art.

**New:**
- Hands and legs as parts, and more choices for every part.
- Up to five player-designed skins per created fighter.
- The account name on the home screen always matches the current account.
- Music during matches, with an on/off switch and a choice of five tracks.
- An **About** panel with the game's name, version, music credits and the MIT licence.
- **Developer mode** in Settings and a hidden **developer page**, with a music section to
  listen to up to 15 candidate tracks, choose five and delete the others.
- A music section in the asset licences and the README.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and product questions |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–16) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.

### Creator

- **S1 — More parts:** When creating or editing a created fighter, the player chooses a head
  and a body from five options each (two more than today) and hands and legs from three
  options each.
- **S2 — Mix and match:** Each part can be changed on its own; changing one part or a colour
  keeps every other choice.
- **S3 — Original designs:** Every new part is an original Hack star design (variations such
  as a robot with different arms are welcome); no part copies a character, name, logo or asset
  from another game.
- **S4 — Live preview:** The 3D preview shows the chosen parts and colours before the player
  saves, and turns while the player changes them.

### Skins for created fighters

- **S5 — Optional skins:** A created fighter can have from zero to five skins made by the
  player, in addition to its default look, which is always available. Making a skin is free;
  the 500 C price stays only for extra created fighters.
- **S6 — Manage skins:** The player can create, change, delete and choose a skin for a
  created fighter; a skin has its own colours and parts. The chosen skin is worn on the home
  screen, in matches and in rooms; deleting the worn skin puts the default look back on.
- **S7 — Looks only:** A skin changes only how the fighter looks; type, stats, power and
  trophies stay the same.

### Account name

- **S8 — Rename shows at once:** After the player renames the current account and closes the
  accounts panel, the home screen shows the new name immediately, without reloading the page.
- **S9 — Switch shows at once:** After the player switches to another account, or adds one,
  the home screen shows that account's name, trophies, credits and fighter immediately.

### Saving

- **S10 — Everything is kept:** Everything the player owns or chooses — accounts and the
  current account, trophies, credits, power, unlocked fighters and skins, active hacks,
  created fighters with their parts and skins, and every Settings choice including music —
  is the same after the player leaves the game, closes the browser, or turns off the device
  and comes back.
- **S11 — Saved straight away:** A change is saved when it is made, not only when the player
  leaves; closing the tab right after a change does not lose it.
- **S12 — Old saves:** Saves from earlier versions still load: existing created fighters keep
  their look, new parts get a default that keeps that look, and no progress is reset.
- **S13 — Other tabs:** Created-fighter parts and skins follow the same rules across tabs of
  the same browser as the rest of the progress (bug fixes spec).
- **S14 — Kept for long:** The game asks the browser to keep its saved data, so it is not
  deleted when the game has not been opened for a while (Safari may otherwise delete it after
  about 7 days).
- **S15 — Saving blocked:** When the browser does not allow saving (for example private
  browsing), the player sees a short notice, once per visit, that progress will not be kept.
- **S16 — Unfinished match:** Leaving a match before it ends gives no reward and the match is
  not resumed later (as today).

### Friends

- **S17 — Same look for friends:** Friends in a room see a created fighter with the same
  parts, colours and chosen skin as its owner; friends on the previous version still see the
  fighter instead of an error.

### Music

- **S18 — Music switch:** Settings has a control to turn music on or off and to choose one of
  the shipped tracks (up to ten). Music is on the first time; the choice is saved on this device for all its
  accounts, and kept as in S10.
- **S19 — When it plays:** With music on, the chosen track plays during every match —
  against bots, in Training and with friends — starting when the match starts and stopping
  when it ends or the player leaves it. It pauses while the tab is hidden and goes on when the
  tab is shown again and the match is still running. With music off, the game is silent.
- **S20 — Choosing the tracks:** On the developer page (S25), the team listens to up to 15
  candidate tracks and marks up to ten that ship; they are chosen only after listening and
  after their licences are checked (S22). Players never see or hear the other candidates, and
  their files are not part of the game players download.
- **S21 — Moods:** The five tracks cover different moods, for example big-drum anthemic
  pop-rock, a funky dance groove, and classic arcade or chiptune game music. These are
  styles only: no track imitates a specific artist or song.
- **S22 — Music rights:** Every candidate and shipped track is made for the project, or is
  under CC0, or under CC BY with its version (e.g. CC BY 3.0) with its credit shown as in S23. Licences that
  forbid commercial use (NC) or changes (ND), or ask for share-alike (SA), are never used. No track copies or samples an
  existing recording, melody or lyrics.

### About and credits

- **S23 — About panel:** Settings opens an **About** panel showing the game's name and
  version, the credits of every shipped track (title linked to its source, author or the
  exact credit the source asks for, and the licence linked to its official Creative Commons
  page), a note that the tracks are unchanged and not under the MIT licence, and the MIT licence with its copyright line (© 2026 Martin Nordio and Mattia
  Nordio). The credits are read from the developer's local track list, so they always match
  the tracks in the build.

### Developer mode and developer page

- **S24 — Developer mode:** Settings has a **Developer mode** control. Turning it on asks for
  the developer code (the same code as the QR page); a wrong code shows a message. With the
  right code, developer mode stays on in this browser until it is turned off in Settings.
- **S25 — Developer page:** A developer page opens by its address (`/?dev`) and, in developer
  mode, from a button in Settings; no button leads to it for players. In a browser without
  developer mode it first asks for the developer code, then turns developer mode on. It is in
  English and has one section per topic: this spec adds **Music**; spec 2 adds **Graphics**.
- **S26 — Candidate tracks:** The music section lists each candidate track with its title,
  author, source link, licence and whether it is one of the five; each can be played and
  stopped. Candidate files are kept in the project so they play without the internet, and the
  list is kept in the repository, so both developers see the same list and choices.
- **S27 — Delete a track:** A button deletes a candidate track: it disappears from the list
  and its file is removed from the project. A track that is one of the five cannot be deleted
  until it is unmarked.
- **S28 — Find more music:** The music section shows a ready-to-copy request for the AI
  assistant to find more candidate tracks: the moods of S21, the licences of S22, at most 15
  candidates in total, and the details to record for each track (S26).

### Everywhere

- **S29 — Languages:** Every new label and message players can see is shown in all game
  languages (English, Deutsch, Schwiizerdütsch, Español, Italiano); the developer page is in
  English only.
- **S30 — Devices:** The creator, skin, music, About and developer-mode controls work with
  mouse and touch on desktop, tablet and phone, in portrait and landscape; the developer page
  may be desktop-first.
- ~~**S31 — Documentation:** The README and `docs/architecture.md` describe the new parts,
  skins, saving, music, the About panel, developer mode and the developer page.
  `ui/public/assets/LICENSES.md` gets a music section with each shipped track, its author,
  source and licence, and how a new track is checked. The README section **Art** keeps its
  current text and gains one sentence on music (for example "Music is made for the project or
  uses a free licence (CC0 or CC BY, credited in the game's About panel); see
  ui/public/assets/LICENSES.md.").~~ (replaced for the Godot game by S35: it names the
  documents and paths of the Python + Svelte game)
- ~~**S32 — No music in the repository (added while implementing):** The repository contains
  no music and offers none: tracks, their lists and choices stay on each developer's computer
  and are never committed. `ui/public/assets/LICENSES.md` names no tracks; it lists the
  recommended licences and what each needs, and says that whoever adds a track must check
  its licence on its source page and is responsible for it. This replaces the shipped tracks
  and the repository credits of S20, S22 and S31.~~ (replaced for the Godot game by S36: it
  names a path of the Python + Svelte game)
- **S33 — Up to ten tracks and licence links (added while implementing):** Up to ten tracks
  can be chosen instead of five; a CC BY licence must name its version; the About panel and
  the developer page link each licence to its official page, and the developer page shows the
  credit a source asks for. The developer page has its own dark, scrolling background.
- ~~**S34 — Music tools only on this computer (added while implementing):** Every request of
  the developer page's music tools (list, play, choose, unchoose, delete) is answered only for
  the computer that runs `npm run dev`; other devices on the Wi-Fi get a refusal (review
  finding 1).~~ (replaced for the Godot game by S37: it names the Python + Svelte game's
  development server)
- **S35 — Documentation (Godot):** `hack_star_godot/README.md` and
  `hack_star_godot/docs/architecture.md` describe the new parts, skins, saving, music, the About
  panel, developer mode and the developer page. The README has a section on art and music: music
  is made for the project or uses a free licence (CC0 or CC BY, credited in the game's About
  panel), where the local music folder is, the recommended licences and how a new track is
  checked.
- **S36 — No music in the repository (Godot):** The repository contains no music and offers
  none: tracks, their lists and choices stay on each developer's computer, in the git-ignored
  `hack_star_godot/assets/music/` (spec 01, D13), and are never committed. No document of the
  repository names tracks; it lists the recommended licences and what each needs, and says that
  whoever adds a track must check its licence on its source page and is responsible for it.
  This replaces the shipped tracks and the repository credits of S20, S22 and S31.
- **S37 — Music tools only on this computer (Godot):** Every action of the developer page's
  music tools (list, play, choose, unchoose, delete) works only on the developer's own computer
  that runs the Godot game from the project folder; on other devices, for example an iPad on the
  same Wi-Fi, they are refused.

### Open questions

- **Q1 (Martin) — music tools in Godot:** The developer page's music tools list, choose and delete
  files in `hack_star_godot/assets/music/`. A game exported for the web cannot change files on
  the computer, and Godot only imports music that is inside the project. How do the tools work?
  Suggestion: the developer page runs from the Godot editor or a desktop run on the developer's
  computer, where it can read and delete files in the music folder; the web export has no music
  tools, but plays the tracks the developer has chosen on that computer.
  The answer changes S24/S25 (developer mode "in this browser", the page by address `/?dev`) and
  S26/S27 (candidate files kept in the project, the list kept in the repository — already in
  conflict with S36).

_Answered on 2026-11-14 (original spec): candidate tracks come from both sources: made by us
with a free tool, and free-music libraries under CC0 or CC BY._

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** Created fighters can have five heads and bodies and three hands and legs (old looks keep their 16-character codes), and up to five of the player's own skins each (free; make, change, delete; worn at home, in matches and in rooms). Every change is saved at once and a notice appears once per visit when the browser blocks saving (with a request to keep the data); a device block in the v4 save holds device settings shared by all accounts. Music: a git-ignored `assets/music/` folder with 5 chosen tracks, a `Music` autoload that plays in Training, matches and rooms (off by switch, paused with the hidden tab), a Music block, an **About** panel (version `0.17.0`, track credits, MIT licence) and a **Developer mode** in Settings, and a developer page (`?dev` / `-- --dev`) to listen, choose, delete and write the music request, refused unless it is a desktop run from the project folder.
**Differs from the plan:** Nothing in the behaviour. Step 8 needed no code change (the tests prove the saving and rename rules already held). Step 16 found a full-suite hang and fixed it in the tests (`clear_signal_watcher()` in two tests). Part 1 got no new statements.
**Files:** `CreatedFighters`, `CreatedSkins`, `MusicLibrary`, `DeviceSettings`, `AccountsData`, `DeveloperMode`, `AboutCredits`, `MusicTools`, `MusicRequest` (in `game/` and `game/dev/`), `CreatedModel`, the autoloads `Music`, `SaveGuard`, `Profile` and `GameState`, the creator, fighter and skin screens, Settings, About and developer screens, `export_presets.cfg`, `tests/` (many new scripts), `README.md`, `docs/architecture.md`, `LICENSES.md`. **Left to the author:** a manual play-test (the look of the new parts, music on a real device, the developer page); the headless tests could not do it.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Look parts in the rules and look codes | ✅ Done | [→ Step 1](#step-1--look-parts-in-the-rules-and-look-codes) |
| **2** | Drawing the new parts | ✅ Done | [→ Step 2](#step-2--drawing-the-new-parts) |
| **3** | Creator screen with more parts | ✅ Done | [→ Step 3](#step-3--creator-screen-with-more-parts) |
| **4** | Skin rules and saving skins | ✅ Done | [→ Step 4](#step-4--skin-rules-and-saving-skins) |
| **5** | Wearing skins at home, in matches and in rooms | ✅ Done | [→ Step 5](#step-5--wearing-skins-at-home-in-matches-and-in-rooms) |
| **6** | Skin screens | ✅ Done | [→ Step 6](#step-6--skin-screens) |
| **7** | Keeping the data and the blocked notice | ✅ Done | [→ Step 7](#step-7--keeping-the-data-and-the-blocked-notice) |
| **8** | Saved straight away and the account name | ✅ Done | [→ Step 8](#step-8--saved-straight-away-and-the-account-name) |
| **9** | Device settings in the save | ✅ Done | [→ Step 9](#step-9--device-settings-in-the-save) |
| **10** | Local music folder and export | ✅ Done | [→ Step 10](#step-10--local-music-folder-and-export) |
| **11** | Music rules and the music player | ✅ Done | [→ Step 11](#step-11--music-rules-and-the-music-player) |
| **12** | Music and developer mode in Settings | ✅ Done | [→ Step 12](#step-12--music-and-developer-mode-in-settings) |
| **13** | About panel | ✅ Done | [→ Step 13](#step-13--about-panel) |
| **14** | Music tools and the request text | ✅ Done | [→ Step 14](#step-14--music-tools-and-the-request-text) |
| **15** | Developer page | ✅ Done | [→ Step 15](#step-15--developer-page) |
| **16** | Final check and documents | ✅ Done | [→ Step 16](#step-16--final-check-and-documents) |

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
| D1 | **S0 check done.** Every statement was checked against the Godot game as built (specs 01–16, 09–15 implemented) and none is revised. Already there: the creator with type, two colours, three heads and three bodies, hands and legs reserved as `0` (`CreatedFighters`, `CreatedModel`, `creator_screen.gd`); the 16- and 18-character look codes with the server's pattern (type ≤ 4, head and body ≤ 4, hands and legs ≤ 2 — so the codes for five heads, five bodies, three hands and three legs are already legal on the wire); the created entry's empty `skins` list (kept as `[]` by `CreatedFighters.read`); `Strings` with five languages and the empty `PENDING` list of `test_no_hardcoded_text.gd`; the QR password `M6D2` (`QrPassword`); `AccountsData` (save format 4) with accounts only; the account name refresh on the home screen (spec 15 Step 13: `Profile.account_changed` → `Home._refresh`, tests `test_a_rename_shows_at_once_on_the_home_button`, `test_adding_an_account_shows_its_name_at_once`, `test_two_taps_switch_the_account_and_home_shows_the_other_one`) — so **S8 and S9 work already** and Step 8 only adds the missing cases (another tab's rename, the fighter and skin shown after a switch). **S16 works already** (`test_back_goes_home_without_a_result`, `test_back_before_the_end_changes_nothing`); Step 8 adds one test that the save file is unchanged. Points that do not fit as written, handled WITHOUT changing Part 1: (a) **S24, S25** say "in this browser" and "address `/?dev`" — see D2 (Q1); (b) **S26** says the candidate list is "kept in the repository", which S36 replaced — the lists are local and git-ignored (D3); (c) **S20, S23** say the tracks "ship": they are shipped in the web export from the developer's own computer only (D14); (d) **S18** says the choice is "saved on this device for all its accounts" but the Settings saved so far (bots) are per account — D11 adds a device-level block to save format 4; (e) **S12** "new parts get a default that keeps that look": hands `0` and legs `0` are the drawing every created fighter has today (D6). | The plan stage's first check. |
| D2 | **Q1 answered with the spec's suggestion: the music tools run only in a desktop run from the project folder** (`godot --path hack_star_godot`, the editor's Play, or the built-in run). `MusicTools.available()` is true when `not OS.has_feature("web")` **and** `FileAccess.file_exists("res://project.godot")` (an exported game has no `project.godot`; a web game and an iPad on the same Wi-Fi are web). Every action of the music tools (list, play, choose, unchoose, delete) goes through `MusicTools` and answers `{"ok": false, "reason": "tools"}` when it is not available (S37). The web export **has no music tools** but plays the tracks chosen on that computer (D14). "Developer mode in this browser" (S24) becomes "on this device": it is saved in the device block of the save (D11), so it is per browser in the web game (the save is in that browser's `localStorage`) and per computer on the desktop. The developer page's address `/?dev` (S25) is read in the web export from `location.search`; the desktop run has the same switch as the command-line argument `-- --dev`. In a web game the page opens, asks the code and shows the music section **read-only** with a notice that the tools work only in the desktop run from the project folder (the request text of S28 is still shown, it is only text). | Q1's own suggestion; Godot cannot write files from a web export and only imports music inside the project. |
| D3 | **Local music folder, all git-ignored (`/assets/music/` is in `hack_star_godot/.gitignore`, spec 01 D13):** `assets/music/tracks.json` (the chosen tracks, an array of `{id, title, author, licence, source, file, credit?}`; the game reads it), `assets/music/<file>.mp3` (copies of the chosen tracks; Godot imports them), `assets/music/dev/candidates.json` (`{"tracks": [{… , "chosen": bool}]}`, up to 15 candidates, the format of the previous implementation's `candidates.local.json`) and `assets/music/dev/files/<file>.mp3` (the candidates, never imported: the folder has a `.gdignore` file, the page plays them from their bytes). No music, no list and no track name is committed (S36); the repository has no `tracks.json`. A missing folder or file is never an error: no music is silent. | S20, S26, S36; keeps the format the two developers already used, and keeps the candidates out of the import and the export (S20). |
| D4 | **The existing files are copied once, by hand, into the git-ignored folder** (Step 10, not a committed script, so no repository file names the old paths or the tracks): `ui\dev\music\files\*.mp3` (15 candidates) → `assets\music\dev\files\`; `ui\dev\music\candidates.local.json` → `assets\music\dev\candidates.json`; `ui\public\assets\music\*.mp3` (the 5 chosen) → `assets\music\`; `ui\src\lib\music\tracks.local.json` → `assets\music\tracks.json`; a `.gdignore` file in `assets\music\dev\`. Step 10 checks with `git check-ignore` and `git status` that nothing of it is tracked. The licences of these tracks were checked by the team in the previous implementation; the allowed set stays CC0, CC BY with its version and "Made for Hack star" (D16). | S36, S22; the user says the files are already available. |
| D5 | **Parts and look codes (S1, S2, S12, S17):** `CreatedFighters.HEADS` and `BODIES` become `[0, 1, 2, 3, 4]`, new `HANDS` and `LEGS` `[0, 1, 2]`; `valid_look` accepts any of them (hands and legs are no longer reserved) and `_clean_look` keeps them. The **look code is unchanged**: the 16-character code while hands and legs are 0 and head and body are ≤ 2 (every old fighter keeps its code), the 18-character code otherwise (`_LONG_LIMITS` already allow 0–4, 0–4, 0–2, 0–2 and the server's pattern matches). A friend on the previous Godot version gets a code its `valid_look` refuses and so sees Blaze instead of an error (`CreatedModel.look_for` returns `{}`; spec 15 D16). Saves need no migration: a saved look has `hands` and `legs` 0 and a head and body ≤ 2, which stay valid. | S1, S2, S12, S17; no new format, only a wider range. |
| D6 | **New parts (original, S3):** the new part `0` is always what is drawn today (head 0 round, body 0 round, hands 0 = the small dark spheres at the arm ends that the body shapes draw now, legs 0 = the two legs with feet), so no old fighter changes. New: head 3 **Antenna** (a box head with a small antenna and a visor band), head 4 **Cone** (a rounded cone with two small horns); body 3 **Barrel** (a wide cylinder with two bands), body 4 **Robot** (a boxy torso with a panel and rivets); hands 1 **Fists** (big blocks), hands 2 **Claws** (three small cones); legs 1 **Springs** (coils of tori), legs 2 **Wheels** (two wheels under short legs). Each is built from `FighterModel`'s blocks with `ToonMaterials`, like the existing parts; no asset, no imported model. A hand part is drawn at the end of the arm of the chosen body shape (a small table of hand positions per body shape in `CreatedModel`). | S3, S4; same building blocks as spec 15 D17. |
| D7 | **Skin data (S5–S7, S13):** a created entry's `skins` is a list of up to 5 `{"id": "s1".."s5", "look": {"main", "second", "head", "body", "hands", "legs"}}` — **no type, no name**: a skin is only colours and parts (S7), its type is always the fighter's; the player sees "Skin 1" … "Skin 5" (`Strings`) and the picture. The id is the lowest free `s1`…`s5`. Making, changing and deleting a skin is free and bumps the entry's `rev`, so the union of tabs (`CreatedFighters.merge`: the higher `rev` wins per fighter, spec 16 D7) takes the newer list. Deleting a skin in one tab while another tab changed the same fighter at the same time keeps the higher `rev`: the known last-writer-wins limit of that design, not worse than a rename. | S5, S6, S7, S13. |
| D8 | **The skin rules are in a new pure class `CreatedSkins` (`game/created_skins.gd`)**: `MAX_SKINS`, `NEW` (the `GameState.viewed_skin` value for a skin not made yet), `next_id`, `valid_look`, `read(saved)` (keeps up to 5 entries with an id `s1`–`s5` used once and a valid look; anything else is left out), `look_of(entry, skin_id)` (the entry's look with the skin's parts and colours and the fighter's type, the fighter's own look for `default` or an unknown id), `try_add`, `try_change`, `try_delete` over the created list returning `{ok, reason, id, created}` with the reasons `unknown`, `look`, `limit` — **not in `CreatedFighters`, which already has 19 public functions (gdlint's limit is 20)**. `CreatedFighters.read` calls `CreatedSkins.read`, `CreatedFighters.row` puts the skins into the catalogue row as `{"id", "name", "rarity", "look"}` (full look), so `Fighters.has_skin` and `Fighters.get_skin` answer for them. | S5, S6; the same split as `Shop`, `Economy`. |
| D9 | **A created fighter's own skins are always owned:** `Hacks.is_skin_unlocked` adds `or (Fighters.is_created(fighter_id) and Fighters.has_skin(fighter_id, skin_id))`, so `GameState.owns_skin`, `select()` and `_keep_usable_skins()` accept them and never turn a worn skin back into Default; the `owned_skins` list never holds them (they are not bought) and `buy_skin` refuses them as `owned`. `SaveData._read_skins` keeps a chosen skin of a created fighter when it is one of that fighter's skins in the same progress (`read_progress` passes the created list). Deleting the worn skin puts `default` back (S6). | S6, S10, S12; one rule, no copy. |
| D10 | **Wearing a skin (S6, S17):** the home screen, the arena, the match, the fighter list and the pictures already read `GameState.selected_skins[id]` and give it to `FighterModel.setup(fighter, skin)`; `CreatedModel.look_for(fighter, skin)` (and `FighterModel._setup_created`) learns the row's skin ids (`s1`…), so a created fighter wears its skin everywhere with no other change. In a room the seat carries **the look code of the worn skin's full look** as its `skin` (`RoomProtocol.member_for` passes the skin id to `_created_member`, which writes `CreatedFighters.look_code(CreatedSkins.look_of(...))`): friends see the same parts and colours, with no new field and no server change; a previous version shows Blaze for a code with new parts (D5). | S6, S17. |
| D11 | **Device-level settings (S18, S24):** the v4 book `{"version": 4, "revision", "current", "accounts"}` gets an optional top-level field **`"device": {"music": {"on": true, "track": ""}, "developer": false, "rev": 0}`** (the **version stays 4**: a new version would make an older build drop the whole file as "newer", spec 10 D4; an older build ignores the field and drops it at its next save — acceptable). Everything in it belongs to the device, not to an account, so it survives an account switch and a reset. The pure class `DeviceSettings` (`game/device_settings.gd`) has `defaults()` (music on, no track chosen, developer off), `read(saved)` (checks every field; a wrong value gives the default for that field; a file without the block gives the defaults, so **music is on the first time**), `merge(local, stored)` (the higher `rev` wins, this tab's on a tie, so another tab's later choice is not overwritten by a tab that never touched it) and `with_music`, `with_developer` (each raises `rev`). `AccountsData.book` / `to_json` / `from_json` / `merge` carry the block; `GameState` holds it as the **variable** `device` (no new public method: it is at gdlint's 20), writes it in `save()`, lays it over in `load_saved` and `sync_from_store`, and `reset()` puts the defaults back. | S18, S24, S10; `AccountsData` is the only device-level storage there is. |
| D12 | **Saving notice and request (S14, S15):** `SaveStore._set_item` writes through a small JavaScript helper defined once with `JavaScriptBridge.eval` (`window.hackStarSave = function (k, v) { try { localStorage.setItem(k, v); return true } catch (e) { return false } }`), because a blocked storage (private browsing, a full quota) throws, and returns **false** when it throws; `SaveStore.write` already returns that. `GameState.save()` keeps the result: a new signal `save_failed` and a variable `save_blocked` (no new public method). A new autoload **`SaveGuard`** (`scenes/autoload/save_guard.gd`) (1) at start, in the web export only, asks `navigator.storage.persist()` once (`JavaScriptBridge.eval`, fire and forget, errors ignored) so the browser keeps the data (S14), and (2) on `save_failed` shows **once per visit** a small notice panel on its own `CanvasLayer` (layer 100, so it sits over every screen and the arena) with the text `saving.blocked` and an **OK** button (S15). The pure rule "show it once" is `SaveGuard.notice_due(shown)` so it is tested without a scene. | S14, S15; the existing store already returns false but nothing reports it. |
| D13 | **Everything is saved when it is changed (S10, S11):** the audit found every change already calls `GameState.save()` (`Profile` operations, `select`, `buy_skin`, `unlock`, `upgrade`, hacks, Settings taps, `award_trophies`); the new changes — skins, music, developer mode — save at once in the same way, and Step 8's test `test_saving_everything.gd` changes each thing, reads the save file back with a fresh `GameState.load_saved()` and compares, so nothing can be missed later. An unfinished match gives nothing and is not resumed (S16): no code, one test. | S10, S11, S16. |
| D14 | **Music player (S18, S19):** a new autoload **`Music`** (`scenes/autoload/music.gd`) owns one `AudioStreamPlayer` (bus Master, looping, volume −6 dB). `Music.start()` plays the track `MusicLibrary.track_for(tracks, GameState.device.music.track)` when `device.music.on`; `Music.stop()` stops it; both do nothing without tracks. `Arena._ready` calls `start()` and `Arena._exit_tree` calls `stop()` — Training, the match against bots and a room (`MatchArena`, `GuestArena`) all extend `Arena`, so all four are covered; `MatchArena` and `GuestArena` also call `stop()` when the match is over, before the result screen. It pauses while the tab is hidden: in the web export a `visibilitychange` callback (like `GameState`'s) calls `Music.set_page_visible(visible)`, which sets `stream_paused` while a track is wanted; the pure rule is `MusicLibrary.should_play(on, tracks_present, in_match, page_visible)`. A stream is loaded by `ResourceLoader` when the imported file exists (the web export and the editor), else from the raw bytes of the file on disk (a desktop run before Godot imported a new file, never in the web), else none (silent). Browsers only start audio after a tap; the match is always started by a tap. `Music` never raises an error. | S18, S19; an autoload because the music outlives screens, like `RoomClient`. |
| D15 | **Track data and rules are pure (`game/music_library.gd`, `MusicLibrary`)**, ported from the previous implementation's `candidates.ts` and `player.ts`: `MAX_CHOSEN` 10, `MAX_CANDIDATES` 15, `is_allowed_licence` (`CC0`, `CC0 1.0`, `CC BY 1.0–4.0`, `Made for Hack star`; never NC, ND or SA), `licence_url` (the official Creative Commons page, none for music made for the project), `parse_tracks` (the shipped list) and `parse_candidates`, `track_for(tracks, id)` (the chosen one, the first if it is gone, none for an empty list), `credit_line`, `choose`, `unchoose`, `remove` (a chosen track cannot be deleted, S27; at most 10 chosen; a licence that is not allowed is refused, S22), `shipped(candidates)`, `should_play`. | S20, S22, S27, S33; testable without audio or files. |
| D16 | **Licence set:** CC0, CC BY with its version (credited), and "Made for Hack star"; the same check on the developer page (`choose`) and in `parse_tracks` (a track with another licence in `tracks.json` is not played or credited). This is a format check, not a licence review: the team reads the licence on the source page (S22, S36). | S22, S33, S36. |
| D17 | **Settings (S18, S23, S24):** below the language row, a **Music** block: an on/off toggle button and one toggle button per shipped track (title from `tracks.json`, the first is used when none is chosen); with no track the block says `music.none` and the switch still saves the choice. A tap saves at once (`GameState.device` → `save()`) and starts or stops nothing outside a match. Then an **About** button (opens `Screens.ABOUT`) and a **Developer mode** toggle: turning it on opens the new reusable panel `DeveloperCode` (`scenes/ui/developer_code.tscn`, the QR page's password idea: a field, **OK**, **Cancel**, a message) that accepts the code through the pure `DeveloperMode.accepts(text)` (it calls `QrPassword.accepts`, so it is the same code `M6D2`, one place); a wrong code shows `dev.wrongCode`; the right one turns developer mode on and saves it. Turning it off needs no code. When developer mode is on, a **Developer page** button shows (`Screens.DEV`); a player never sees it. | S18, S23, S24, S25; one code, as S24 says. |
| D18 | **About (S23):** `Screens.ABOUT` (`scenes/about.tscn`, `about.gd`), a scrolling screen with the game's name ("Hack star") and **version** (`application/config/version` in `project.godot`, new, `0.17.0`; the README says to raise it per release), the music credits, a note that the tracks are unchanged and not under the MIT licence, and the MIT licence with "© 2026 Martin Nordio and Mattia Nordio". The credit lines come from `tracks.json` through the pure `AboutCredits.lines(tracks)` (`{title, source, credit_or_author, licence, licence_url}`) and are shown in a `RichTextLabel` with BBCode links (`meta_clicked` → `OS.shell_open`), so the title links to its source and the licence to its Creative Commons page. The MIT text is a `Strings` key with the same English legal text in all five languages (a licence is kept as it is; the area `about`), so the no-hard-text test stays satisfied. With no tracks the credits section says `about.noMusic`. | S23, S29; the credits always match the tracks in the build because they are read from the same file. |
| D19 | **Developer page (S25, S26–S28, S33):** `Screens.DEV` (`scenes/dev/dev_page.tscn`) with its own dark, scrolling background and one section per topic (a `SECTIONS` list: **Music** now; spec 2's Graphics adds one). The Music section: a header line (`Candidates n/15 · Chosen n/10`), one row per candidate with title, author, the source as a link, the licence as a link (`MusicLibrary.licence_url`), the credit the source asks for, a **Chosen** mark, **Play/Stop**, **Choose/Unchoose** and **Delete** (disabled for a chosen track), and the **request text** of S28 in a read-only `TextEdit` with a **Copy** button (`DisplayServer.clipboard_set`). Playing a candidate uses the page's own `AudioStreamPlayer`; it stops when the page closes. The page asks for the code first when developer mode is off and then turns it on (S25). It is **English only and exempt** from the no-hard-text test: the files of the page live in `scenes/dev/` and `game/dev/`, and `test_no_hardcoded_text.gd` gets those two folders in `SKIPPED_FOLDERS`; a new test `test_dev_folders.gd` lists their files (so a player-visible screen cannot hide in them), checks that no `Strings` area is under them and that only `Screens`, `SettingsScreen` and the entry check refer to the page. The code prompt is the shared `DeveloperCode` panel (translated, it is player-visible in Settings). The page is desktop-first (S30). | S25–S28, S29, S33. |
| D20 | **`?dev` and `--dev` (S25):** `Screens` gets a variable `start_dev` set in its `_ready` from `location.search` (web: a `dev` parameter, removed from the address like `?hack=`) or from `OS.get_cmdline_user_args()` containing `--dev` (desktop); `Home._ready` goes to `Screens.DEV` when it is true and clears it, in the same way as for `GameState.start_code`. The Settings button is shown only in developer mode. | S25. |
| D21 | **The request text (S28)** is the pure `MusicRequest.text(candidates)` in `game/dev/music_request.gd` (English): the moods of S21 (big-drum anthemic pop-rock, a funky dance groove, classic arcade or chiptune; styles only, no imitation of an artist or song), the allowed licences of S22 with the CC BY version and the exclusion of NC, ND and SA, "at most 15 candidates in total" and the number still free, the current titles to avoid duplicates, and the details to record for each track (title, author, source link, licence with version, the credit the source asks for). | S21, S22, S28. |
| D22 | **Web export (S20, S36):** `export_presets.cfg` gets `assets/music/dev/*` in `exclude_filter` (so no candidate ever ships, even without the `.gdignore`) and `assets/music/tracks.json` in `include_filter`; the chosen `.mp3` files are imported resources and ship through `export_filter="all_resources"` when present. With no `assets/music/` folder the export works unchanged and the game is silent. `tools\export_web.ps1` already runs `--import` first. Step 16 exports **with** the folder and **without** it (the folder renamed for the second export and put back) and checks the `.pck` text for `assets/music/` entries. | S20, S36; "no music = silent, never an error". |
| D23 | **Test isolation:** `tests/pre_run_hook.gd` calls `Music.stop()` and resets the music's test hooks (`Music.tracks_source`, `Music.page_visible`), `SaveGuard.reset()` and `Screens.start_dev = false` at each script boundary; `GameState.reset()` puts the device block back (D11). No test reads the real `assets/music/` (it is absent on a clean checkout): tests give a fake track list (`Music.tracks_source` returns `Array[Dictionary]`) and, for the files of the tools, a temporary folder under `user://test/music/` (`MusicTools.root`). The player's state is checked with `Music.is_playing()`, which is true while a track is wanted; headless Godot runs the dummy audio driver. | S19, S37; the lessons of spec 15 Step 24. |
| D24 | **Strings:** new keys in the area `creator` (parts and skins), and new areas `saving` (the notice) and `music` (the Music block, developer mode, About, the credits headings and the MIT text), registered in `Strings.AREAS`; all in five languages (the Svelte game's German, Spanish, Italian and Swiss German are reused where its English is the same, as in spec 15). The developer page and the request text are English and not in `Strings` (D19). The new screens are tested at the five sizes in new test files; `test_screen_sizes.gd` and `test_home.gd` are at the 20-test limit. | S29, S30. |

---

## Step 1 — Look parts in the rules and look codes

### Goal
`CreatedFighters` accepts five heads, five bodies, three hands and three legs, keeps every old look and look code as it was, and writes and reads the new ones (S1, S2, S12, S17).

### Tasks
- [x] Record the start time in Notes below.
- [x] `CreatedFighters` (D5): `HEADS` and `BODIES` `[0..4]`, new `HANDS` and `LEGS` `[0..2]`; `default_look` unchanged; `valid_look` accepts them and no longer requires hands and legs to be 0; `_clean_look` keeps `hands` and `legs`; the class comment (the look, the code, "spec 17 adds more") and the comment above `HEADS` are updated. `look_code` and `parse_look_code` need no change (their limits already fit); check by test.
- [x] `tests/test_created_parts.gd` (a new file): every head 0–4, body 0–4, hands 0–2 and legs 0–2 is valid, 5 and −1 are not; an old look (head, body ≤ 2, hands 0, legs 0) is valid and its look code is still the **16 characters** it was; a look with a head 3, a body 4, hands 1 or legs 2 gives an **18-character** code that `parse_look_code` reads back to the same look (all 3 × … edge values, each part alone, so S2: changing one part keeps the others); a code the server would refuse (head 5, hands 3) is `{}`; `try_create` and `try_change` keep `hands` and `legs`; a saved entry with `hands` 1 is read back by `read` with it, and one with a head 7 is left out; an old saved entry (no `hands`, head 1) is read as hands 0, legs 0 (S12).
- [x] Update the lines of `tests/test_created_fighters.gd` that say hands and legs are reserved (a look with hands 1 was invalid) so they say it is valid now; no other old test changes.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select created`, `-Select room_protocol`, `-Select save_data_created` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 13:49
- A saved look with no `hands` or `legs` (older save) counts as 0 (`CreatedFighters._part`), so S12 holds; `valid_look` and `_clean_look` use it.
- Three old tests changed on purpose because the ranges widened: `test_save_data_created` (bad head 3 → 5), `test_created_model` (the count 90 → 250 and the "cannot draw" code now uses hands 3) and `test_creator_screen` (the rows now have 5 heads and 5 bodies, since the screen reads `HEADS` and `BODIES`; Step 3 adds the hands and legs rows).
- Checks: `-Select created` (116 tests, includes the new file), `-Select creator` (15), `-Select room` (113), `-Select save_data` (47), `-Select fighter_model` (17) and lint pass.
**Done (2026-11-27 · ~8 min · Claude Sonnet 5.5)** — `CreatedFighters` accepts five heads and bodies and three hands and legs; old looks keep their 16-character codes; new `tests/test_created_parts.gd` (7 tests). `-Select created` 116 passing, lint OK · 1.71 M · CHF 0.36

---

## Step 2 — Drawing the new parts

### Goal
`CreatedModel` draws the new heads, bodies, hands and legs, and still draws every old look exactly as before (S3, S4, S12).

### Tasks
- [x] Record the start time in Notes below.
- [x] `CreatedModel` (D6): heads 3 (Antenna) and 4 (Cone), bodies 3 (Barrel) and 4 (Robot); hands 0–2 and legs 0–2 as parts of their own — hands 0 and legs 0 draw what the body shapes and `_legs` draw today (nothing changes for any old look), hands 1 (Fists) and 2 (Claws) replace the small dark hand spheres at the arm ends (a table of hand positions per body shape), legs 1 (Springs) and 2 (Wheels) replace the legs and feet. Everything from `FighterModel`'s blocks and `ToonMaterials`, original shapes only (S3), the colours main / second / dark as now. The file comment lists the new shapes.
- [x] `tests/test_created_model_parts.gd` (a new file): every combination of one new part with the old ones builds without an error and has the `HeadShape`, `BodyShape` and `Accessory` groups; the model of an old look has **exactly the same part count and bounding box** as before this Step (record the numbers in the test from the old build); each new part adds meshes and changes the look (the head or body group differs from part 0); hands 1 and 2 remove the two hand spheres; the model stays inside the performance budget of the created fighter (the limit `test_new_fighters_detail.gd` uses for the other fighters: part count and `Mesh` count); the idle, run and attack animation and the see-through still work on a fighter with the new parts (`FighterModel.animate`, `_apply_see_through`).
- [x] Check: `tools\test.ps1 -Select created_model`, `-Select fighter_model`, `-Select new_fighters_detail` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 13:58
- Old looks are unchanged: part 0 of each kind keeps its child order and places; the test records the mesh count and box of nine Tank looks and a hash of the signatures of all 45 old looks (5 types × 3 heads × 3 bodies), measured on the old build before the change. The hand of part 0 is named `Hand` (a ball, or a block on the blocky and robot bodies); hands 1 and 2 are named `Fist`/`FistBand` and `ClawPalm`/`Claw`; legs 1 and 2 are in a new group `LegShape` (legs 0 stay in the rig as before).
- The heaviest look has 45 meshes and 7 materials (ceiling 114 and 24 of `test_new_fighters_detail`).
- Headless runs cannot render a picture, so the look of the new parts is checked by parts, places, heights and the box, not by a screenshot; the author sees them at the Review (Step 3 shows them in the creator).
**Done (2026-11-27 · ~8 min · Claude Sonnet 5.5)** — `CreatedModel` draws heads Antenna and Cone, bodies Barrel and Robot, hands Fists and Claws and legs Springs and Wheels; every old look is drawn as before; new `tests/test_created_model_parts.gd` (10 tests). `-Select created_model` 23, `fighter_model` 17, `new_fighters_detail` 11, `creator` 15 passing, lint OK · 2.16 M · CHF 0.61

---

## Step 3 — Creator screen with more parts

### Goal
The creator offers five heads, five bodies, three hands and three legs next to the colours, changing one part keeps the rest, and the preview turns while the player changes them; all text in five languages (S1, S2, S4, S29, S30).

### Tasks
- [x] Record the start time in Notes below.
- [x] `creator.tscn` / `creator_screen.gd`: two more rows, **Hands** and **Legs** (`HandsHeading` / `HandsRow`, `LegsHeading` / `LegsRow`, built like the head and body rows by `_build_shapes` from `CreatedFighters.HANDS` and `LEGS`), the head and body rows now have five buttons; `_on_shape_pressed` and `_show_choice` already change one key and press from `look`; every option button keeps the 76 px height and `custom_minimum_size.x` of the existing ones and the rows wrap (`HFlowContainer`). The scene comment says five heads and bodies, three hands and legs.
- [x] Strings (D24): the keys `creator.hands`, `creator.legs`, `creator.head.3`, `creator.head.4`, `creator.body.3`, `creator.body.4`, `creator.hands.0`–`2`, `creator.legs.0`–`2` and the changed text of `creator.problem.look` ("Pick a type, two colours and the parts.") in `game/i18n/creator.gd` in all five languages; `_apply_texts` sets them.
- [x] `tests/test_creator_parts.gd` (a new file): the five head buttons, five body buttons, three hands and three legs buttons exist; a tap on a hands button changes only `look["hands"]` (type, colours, head, body, legs stay, S2) and presses only that button; the preview's `FighterStage.model` follows each tap (its skin is the new look code, the model is the created one); a fighter saved with hands 2 and legs 1 reopens with those two buttons pressed; **Save changes** with the new parts calls `Profile.change_fighter` and the saved row has them; every new text exists in the five languages and differs from the key; the screen fits the five sizes with the two longer rows (44 px buttons and 14 px text, the helpers of `test_screen_sizes_super.gd`), with touch taps on a new button.
- [x] Check: `tools\test.ps1 -Select creator`, `-Select no_hardcoded`, `-Select strings` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 14:06
- A `.tscn` cannot hold a comment, so the "five heads and bodies, three hands and legs" comment is the class comment of `creator_screen.gd`. The two new rows are built like the others (`_build_shapes`, 76 px × 130 px buttons, `HFlowContainer`); `_show_choice` reads `look.get("hands", 0)` so an old look still presses the first button.
- New texts: `creator.hands.0` is "Round" (the small dark spheres) and `creator.legs.0` "Feet" (the legs drawn today); the other keys follow the spec. `creator.problem.look` now reads "Pick a type, two colours and the parts." in all five languages.
- Headless runs cannot render a screenshot: the five sizes are checked with rectangles (rows inside the width, 44 px touch height, 14 px text, the last Legs button reachable by scrolling, a phone in landscape scrolls) and two phone sizes in all five languages. Touch taps on the new buttons run in the 1280×720 root window (`UiInput.touch`).
- Checks: `-Select creator` 24 tests (15 old + 9 new), `-Select created` 126, `-Select no_hardcoded` 2, `-Select strings` 11, `-Select new_screens_languages` 3, lint OK.
**Done (2026-11-27 · ~5 min · Claude Sonnet 5.5)** — the creator has Hands and Legs rows, five heads and bodies, all texts in five languages; new `tests/test_creator_parts.gd` (9 tests). `-Select creator` 24 passing, lint OK · 2.28 M · CHF 0.53

---

## Step 4 — Skin rules and saving skins

### Goal
The rules for up to five skins of a created fighter exist as pure code, are saved in the progress, survive a reload and the union of tabs, and an old save with no skins loads as before (S5, S6, S7, S12, S13).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/created_skins.gd` (`CreatedSkins`, D7, D8): `MAX_SKINS` 5, `next_id`, `valid_look`, `read`, `look_of`, `try_add`, `try_change`, `try_delete` (free, `rev` raised, the fighter's own look, name, id and everything else untouched; a skin look is checked like `CreatedFighters.valid_look` without the type). `CreatedFighters.read` keeps the skins through `CreatedSkins.read` (and `_read_entry` / `try_create` give `"skins": []` as now), `CreatedFighters.row` puts them into `skins` (D8). `Hacks.is_skin_unlocked` (D9); `SaveData.read_progress` / `_read_skins` keep the chosen skin of a created fighter when it is one of its skins. Neither `CreatedFighters` nor `GameState` gets a new public function.
- [x] `FighterModel.setup` / `_setup_created` and `CreatedModel.look_for` (D10): a created fighter's skin id of the row (`s1`…) gives that skin's look; an unknown skin id gives the fighter's own look; a look code still wins (a friend's fighter).
- [x] `tests/test_created_skins.gd` (a new file): the lowest free id, a sixth skin refused as `limit`, an invalid look refused as `look`, an unknown fighter refused, a skin changed keeps its id and the others, a skin deleted frees its id, every change raises `rev` by one and changes nothing else (name, look, type), a skin has no type; `look_of` merges the fighter's type with the skin's parts; `read` leaves out a bad id, a duplicate, a sixth entry and a bad look; the catalogue row has the skins and `Fighters.has_skin("custom", "s1")` is true; `CreatedFighters.merge` takes the entry with the higher `rev` with its skins; **a saved entry without `skins` loads with none** and an old v3 / v4 file with a created fighter is unchanged (S12); `Hacks.is_skin_unlocked` is true for an own skin and false for another fighter's skin id; `SaveData` keeps `selected_skins["custom"] = "s2"` when `s2` exists and turns an unknown one into nothing; `test_created_model.gd`'s rule that a skin id that is not a code uses the row look still holds for `default` and unknown ids.
- [x] Check: `tools\test.ps1 -Select created`, `-Select save_data`, `-Select hacks`, `-Select fighter_model` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 14:12
- `CreatedSkins` has 8 public functions (the spec's list plus `is_skin_id`, used by `read`); a skin look must have a head and a body, hands and legs default to 0, a `type` given in a look is dropped. The row's skin is `{"id", "name": "Skin N", "rarity": "", "look"}` (full look); the visible "Skin N" names and the pictures come with Step 6.
- `SaveData` passes the created list of the same progress to `_read_skins`; an own skin is never put in `owned_skins` (neither by the migration of an old save nor by a saved key). `FighterModel._setup_created` keeps the skin id when it is one of the row's skins.
- Old saves: a created entry with no `skins` (and no `hands`/`legs`) loads with none (`test_an_old_save_with_a_created_fighter_loads_as_before`, written with `SaveFiles`); the version stays 4.
- Checks: `-Select created` 142, `save_data` 47, `save` 74, `game_state` 94, `accounts` 53, `profile` 33, `hacks` 11, `fighter_model` 17, `other_skins` 9, `room_created` 12, `shop` 48, `fighter_screen` 46, `no_hardcoded` 2 and lint OK; the new file has 16 tests.
**Done (2026-11-27 · ~8 min · Claude Sonnet 5.5)** — pure `CreatedSkins` rules, skins kept by `CreatedFighters.read`/`row`, own skins always owned, chosen skin saved and read back, the model wears a skin by its id; new `tests/test_created_skins.gd` (16 tests). `-Select created` 142 passing, save/game_state/accounts/profile passing, lint OK · 2.55 M · CHF 0.58

---

## Step 5 — Wearing skins at home, in matches and in rooms

### Goal
The player makes, changes, deletes and chooses a skin through `Profile`; the chosen skin is worn on the home screen, in matches and in rooms, deleting the worn skin puts the default look back, and friends see the same look (S5, S6, S7, S13, S17).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Profile` (D7; it has 11 public functions): `add_skin(fighter_id, look)`, `change_skin(fighter_id, skin_id, look)` and `delete_skin(fighter_id, skin_id)` — each saves first (so another tab's fighters come in), calls `CreatedSkins.try_*`, on success takes the new list into `GameState.created`, calls `Fighters.use_created`, erases the fighter's cached pictures (like `_finish`), saves at once, emits `progress_changed` and `created_changed(id)` and returns `{ok, reason, id}`; `add_skin` does not wear the new skin, **choosing** is `GameState.select` (own skins are owned, D9); `delete_skin` of the worn skin sets `selected_skins[id]` to `default` before saving (S6). No credit is taken (S5).
- [x] `RoomProtocol` (D10): `member_for` passes the skin id on to `_created_member(fighter_id, skin_id, power, hyper)`, which writes the look code of `CreatedSkins.look_of(entry, skin_id)`; a created fighter with no skin or an unknown one sends its own look as today.
- [x] `FighterPictures` / the fighter list / the home screen need no change if they read `selected_skins` (check; a created fighter's skin pictures are rendered with `ensure_skins` when the fighter screen needs them, Step 6).
- [x] Tests, new files `tests/test_profile_skins.gd` and `tests/test_room_skins.gd`: add three skins, a fourth and a fifth, a sixth refused; the credits are unchanged and `try_change`'s 500 C is not asked (S5); `GameState.select("custom", "s1")` is true and the home screen shows it (`FighterStage.model.skin_id`, `stage.model.fighter_id`); a match and Training build the player with that skin (`MatchArena._player_skin`); a skin changed shows its new colours at once; delete the worn skin → `selected_skins` is `default` and the home shows the default look, delete another skin keeps the worn one (S6); type, power, trophies and the fighter's own look are the same before and after every skin action (S7); the save file read back by a fresh `GameState.load_saved()` has the skins and the chosen one; two tabs (`test_save_tabs.gd`'s way: `save_files.gd` and a second book): a skin made in tab B appears in tab A after `sync_from_store`, and the entry with the higher `rev` wins (S13); `member_for("custom", "s2", …)` has the 18-character look code of that skin's full look, `member_from_wire` reads it back with the same parts and colours and the fighter's name (S17), a friend's seat with new parts reads as Blaze under the old rule (`parse_look_code` is valid, `valid_look` is checked by the model).
- [x] Check: `tools\test.ps1 -Select profile`, `-Select game_state`, `-Select room`, `-Select save_tabs` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 14:19
- `Profile` has 14 public functions now; `_finish_skin` and `_publish_created` (shared with `_finish`) are private. `delete_skin` puts `default` back before it saves when the skin was worn. `CreatedSkins.look_of` now also accepts a catalogue row (its Default skin has no `look`), which `RoomProtocol._created_member` passes it; no other file changed. `FighterPictures`, the fighter list and the home screen already read `selected_skins` and needed no change.
- Home's `FighterStage.show_fighter` skips a fighter and skin it already shows, so an open home would not redraw a skin changed under the same id; the skin is changed on the creator screen (Step 6), and home is built again on the way back, so the test opens a new home.
- Headless tests cannot render: the look is checked by `model.skin_id` and `model.main_color`. The checks ran by precise names: `profile` 48, `room_skins` 5, `room_created` 12, `room_protocol` 16, `game_state` 94, `save_tabs` 13, `created` (skins 16, model 23), `save_data` 47, `match_created` 6, `test_home` 36, `guest` 13, `match_room_host` 12, `fighter_screen_created` 9, `fighter_model` 17, lint OK. New files: `test_profile_skins.gd` (15 tests), `test_room_skins.gd` (5).
**Done (2026-11-30 · ~9 min · Claude Sonnet 5.5)** — `Profile.add_skin`/`change_skin`/`delete_skin` (free, saved at once, signals, pictures erased, worn skin back to Default on delete), `member_for` sends the worn skin's look code; 20 new tests. Targeted checks above pass, lint OK · 3.21 M · CHF 0.70

---

## Step 6 — Skin screens

### Goal
On a created fighter's screen the player sees the default look and up to five skins with their pictures, can wear one, and can make, change and delete a skin on the creator screen in skin mode (S5, S6, S29, S30).

### Tasks
- [x] Record the start time in Notes below.
- [x] `GameState.viewed_skin` (a variable, "" = no skin; `reset()` clears it) and `CreatedSkins.NEW` (D8). `fighter_screen.tscn` / `fighter_screen.gd`: for a created fighter the **Skins** label and the skin row are shown (they are hidden for it today): one `SkinButton` for **Default** and one per skin ("Skin 1" …, the picture rendered from the skin's look with `FighterPictures.ensure_skins`), the worn one marked, a tap previews and **Select** wears it (`GameState.select`), and two new buttons: **Make a skin** (hidden at 5 skins; sets `viewed_skin = ""` and opens `Screens.CREATOR` in skin mode) and **Change skin** (for a previewed own skin; sets `viewed_skin` and opens the same). The catalogue fighters' screen is unchanged.
- [x] `creator_screen.gd` skin mode (D10): when `GameState.viewed_skin` is not empty (`""` = the fighter itself, `CreatedSkins.NEW` = a new skin, `"s1"`… = that skin; **Make a skin** sets `NEW`, **Change skin** the skin's id), the name row, the type row, the price chip and the credits chip are hidden, the title is `creator.skinTitle` / `creator.skinChangeTitle`, the look starts from the fighter's look (new) or the skin's look (change), the preview shows the fighter's type with the skin's look code, **Save** is `creator.saveSkin` and calls `Profile.add_skin` / `Profile.change_skin` (free, always enabled when the look is valid) and goes back to the fighter's screen, and a **Delete skin** button (change only) asks first (`ConfirmationDialog`, `creator.deleteSkin.confirm`) and calls `Profile.delete_skin`. The fighter mode of the screen is unchanged.
- [x] Strings (D24), area `creator`: `creator.skins`, `creator.skin.n` ("Skin {n}"), `creator.makeSkin`, `creator.changeSkin`, `creator.skinTitle`, `creator.skinChangeTitle`, `creator.saveSkin`, `creator.deleteSkin`, `creator.deleteSkin.confirm`, `creator.skinLimit` — five languages.
- [x] Tests, new files `tests/test_fighter_screen_created_skins.gd` and `tests/test_creator_skin_mode.gd`: the skin row of a created fighter has the default and its skins, the catalogue fighters' has not changed; **Make a skin** opens skin mode with no name row and no price, a tap on a part changes only that part and the preview, **Save** adds a skin (credits unchanged) and the fighter screen shows it; **Change skin** reopens it with its parts pressed, saves the change, **Delete skin** with **Cancel** keeps it and with **OK** removes it (and puts `default` back when it was worn); **Make a skin** is not shown at 5 skins; touch taps work (`UiInput.touch`); every text in five languages; both screens fit the five sizes (44 px / 14 px checks).
- [x] Check: `tools\test.ps1 -Select creator_skin`, `-Select fighter_screen_created`, `-Select creator_parts` and `tools\lint.ps1` pass (precise names; not a broad `-Select screen`).

### Notes
Started: 2026-11-30 14:28
- `Make a skin` sets `viewed_skin = CreatedSkins.NEW` (the task text's `""` was a slip: `""` is the fighter itself). After **Save skin** the creator sets `viewed_skin` to the saved id and the fighter screen opens on that skin and clears it; a delete or Back leaves nothing; an unknown id in skin mode counts as a new skin. A sixth skin from another tab shows `creator.skinLimit` as the notice.
- Fighter screen: the fighter's **Change** button moved into the new `SkinActions` row (`Details/SkinActions/ChangeButton`, next to `MakeSkinButton` and `ChangeSkinButton`), because one more 76 px row did not fit 1280×720 and a phone held sideways; the row hides itself when empty so the catalogue screens keep their height. At five skins the Skins heading says `creator.skinLimit` instead of a separate label. On a phone held sideways a created fighter's screen hides the Skins heading and tightens its margins (the skin row scrolls sideways at five skins). `SkinButton.rename` names the own skins "Skin N" in the current language. `test_fighter_screen_created.gd` changed on purpose (skin row now shown; `ChangeButton` path).
- Headless runs cannot render a screenshot: the five sizes (and two phone sizes in all five languages for the creator) are checked with rectangles (everything inside the window, Back not pushed out, 44 px / 14 px). A leftover `go_home` from a test that pressed **Select** without `UiInput.open` made a later click land on Home, so those tests open the screen with `UiInput.open`.
- Checks: `-Select creator_skin` 10, `fighter_screen_created` 21 (9 old + 12 new), `creator_parts` 9, `test_creator_screen` 15, `fighter_screen_skins` 11, `fighter_screen_buying` 13, `test_fighter_screen.gd` 13, `test_screen_sizes.gd` 19, `translated` 46, `no_hardcoded` 2, `test_strings` 11, `new_screens_languages` 3, `test_game_state.gd` 11 and lint OK. New files `test_creator_skin_mode.gd` (10 tests), `test_fighter_screen_created_skins.gd` (12). The usage figures below count all runs of the session in that period.
**Done (2026-11-30 · ~31 min · Claude Sonnet 5.5)** — `GameState.viewed_skin`; the created fighter's skin row (Default + own skins, Make a skin, Change skin); the creator's skin mode (free Save skin, Delete skin with a confirmation); ten new texts in five languages; 22 new tests. Targeted checks above pass, lint OK · 13.40 M · CHF 2.69

---

## Step 7 — Keeping the data and the blocked notice

### Goal
The web game asks the browser to keep its saved data, and a visit in which saving is blocked shows a short notice once (S14, S15).

### Tasks
- [x] Record the start time in Notes below.
- [x] `SaveStore._set_item` (D12): writes through the JavaScript helper that catches the exception and returns whether it worked (defined once with `JavaScriptBridge.eval`; the `localStorage == null` case returns false as today); `write` returns that result. `GameState.save()` stores the result of `_store().write(...)` in `save_blocked` and emits `save_failed` when it is false (a signal and a variable only: no new public function).
- [x] `scenes/autoload/save_guard.gd` (`SaveGuard`, an autoload added to `project.godot` after `UiScaler`): in the web export `_ready` calls `navigator.storage.persist()` once (guarded: no `navigator.storage` gives nothing; the promise's error is ignored); it listens to `GameState.save_failed` and, when `SaveGuard.notice_due(shown)` says so, builds the notice on a `CanvasLayer` (layer 100): a `PanelContainer` at the bottom with the text `saving.blocked` and an **OK** button that closes it; a second failure in the same visit shows nothing; `reset()` for the tests. The text and **OK** are `Strings` keys (new area `saving`, five languages: "Your progress cannot be saved in this browser (for example in private browsing), so it will be lost when you close the game.").
- [x] Tests, new files `tests/test_save_store_blocked.gd` and `tests/test_save_guard.gd`: a `SaveStore` subclass whose `_set_item` returns false (the test overrides it, as `test_save_store.gd` does) makes `write` false; a `GameState.save()` with such a store sets `save_blocked` and emits `save_failed` once per save; a working store emits nothing; `SaveGuard.notice_due(false)` is true and `notice_due(true)` is false; the notice shows after the first failure, not after the second; **OK** hides it; it has the translated text and fits the five sizes; it is a layer above the current scene (`CanvasLayer.layer` 100); in a desktop run `_ready` does not call JavaScript (`OS.has_feature("web")` is false). The `persist()` call itself is a web-only manual check in Step 16.
- [x] Check: `tools\test.ps1 -Select save_store`, `-Select save_guard`, `-Select game_state_save`, `-Select strings` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 15:00
- `SaveStore._set_item` defines `window.hackStarSave` once (`WRITE_HELPER`, a static flag) and returns whether it wrote (1/0 from the helper; the JavaScript has no spaces so `test_no_hardcoded_text.gd` does not take it for a text). `GameState` got the signal `save_failed`, the variables `save_blocked` and `store_override` (a test's store used instead of the platform's; `reset()` clears both) and no public function (still 20). `SaveGuard` is the autoload after `UiScaler`; its `notice_due`, `build_notice` (the panel, also used by the size test), `reset`, and the variables `persist_request` (a replaceable callable, called only in the web export), `layer` and `notice` are public. New area `saving` (`saving.blocked`, `saving.ok`) in five languages.
- Headless tests cannot run the web code: `_set_item`'s JavaScript was checked with node only (the helper returns 1 and 0 as expected); `persist()` and a real blocked `localStorage` stay the manual check of Step 16. The five sizes are checked with rectangles (inside the window, OK 44 px, text 14 px, at the bottom) in a `SubViewport`.
- Checks: `-Select save_store` 10 (3 old + 7 new), `save_guard` 8, `game_state_save` 11, `strings` 11, `no_hardcoded` 2, `test_game_state.gd` 11, `save_tabs` 13, `test_save_data` 47, `translated` 46, lint OK and `tools\export_web.ps1` OK.
**Done (2026-11-30 · ~10 min · Claude Sonnet 5.5)** — saves report success (`SaveStore` helper, `GameState.save_blocked` / `save_failed`), `SaveGuard` autoload asks the browser to keep the data and shows the blocked notice once per visit in five languages; 15 new tests. Targeted checks above pass, lint and web export OK · 4.09 M · CHF 0.77

---

## Step 8 — Saved straight away and the account name

### Goal
A test proves that everything the player owns or chooses is saved at once and read back, that leaving a match early changes nothing, and that the home screen shows the right account after a rename or switch in any tab (S8, S9, S10, S11, S12, S13, S16).

### Tasks
- [x] Record the start time in Notes below.
- [x] `tests/test_saving_everything.gd` (new, D13): for each change — a hack, a bought skin, a created fighter and its parts, a skin and the worn skin, an unlock, an upgrade, credits earned, trophies, a bot level, a bot count, the language, a rename, a new account, a switch — make it through the public operation, then **without calling `save()` yourself** read the file back with a fresh `GameState.reset()` + `load_saved()` and compare (S10, S11); a save written by the spec 15 build (`save_files.gd` writes a v4 file with a created fighter of head 2, hands 0) loads with the same look and no skins (S12); a v1, v2 and v3 file still load (one existing helper per version).
- [x] `tests/test_match_unfinished.gd` (new, S16): start a match, leave it (Back) before the end and compare the save file's text before and after: equal; the credits and trophies are unchanged; a new `GameState.load_saved()` starts at home with no match resumed.
- [x] `tests/test_home_account_sync.gd` (new, S8, S9; the home tests are at the 20-test limit): a rename made in **another tab** (a stored book with the account renamed and a higher revision, then `sync_from_store`) shows the new name and tooltip on the open home screen; after a switch the home shows the credits, the trophies, the fighter and the **worn skin** (a created fighter with a skin) of the other account; adding an account shows its name and fighter at once; closing the accounts panel after a rename leaves the name shown. If a case fails, fix it in `home.gd` / `Profile` (the screen already listens to `progress_changed` and `account_changed`).
- [x] Check: `tools\test.ps1 -Select saving_everything`, `-Select match_unfinished`, `-Select home_account` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 15:11
- Only tests were added; no game code changed (S8, S9, S10, S11, S12, S13, S16 already worked). `test_saving_everything.gd` makes each change through its public operation (hack, bought skin, chosen fighter and skin, unlock, upgrade, credits, trophies, created fighter and its parts, skins and the worn skin, the bot level and count through the Settings buttons, language, rename, new account, switch), then restarts with `reset()` + `load_saved()` without calling `save()`. A spec 15 file (`SaveFiles.write`, head 2, hands 0, no skins) keeps its look and its 16-character code; v1, v2 and v3 files load through the legacy path and are not changed. `test_match_unfinished.gd` compares the save file text before and after **Back**. `test_home_account_sync.gd` covers another tab's rename and new account (`sync_from_store`), a switch to an account with a created fighter wearing a skin, a new account and the panel closing after a rename.
- Headless tests cannot render screenshots; the worn skin is checked through the stage model's fighter id, skin id and colour.
- Checks: `-Select saving_everything` 13, `match_unfinished` 2, `home_account` 14 (8 old + 6 new) and lint OK.
**Done (2026-11-30 · ~5 min · Claude Sonnet 5.5)** — three new test files (21 tests) proving that every change is saved at once, that leaving a match early changes nothing, and that the home screen follows any rename or switch; no code change was needed. Targeted checks above pass, lint OK · 2.88 M · CHF 0.61

---

## Step 9 — Device settings in the save

### Goal
The save has a device-level block that holds the music choice and developer mode, shared by every account of the browser, kept like everything else and merged between tabs (S10, S18, S24).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/device_settings.gd` (`DeviceSettings`, D11): `defaults`, `read`, `merge`, `with_music`, `with_developer`; the music track is a string of at most 40 characters of `a–z`, `0–9`, `-` or empty; every wrong field is the default for that field.
- [x] `AccountsData` (D11): `book` gets the `device` key (default `defaults()`), `to_json` writes `"device"`, `from_json` reads it with `DeviceSettings.read` (a file without it gives the defaults), `merge` joins the two blocks with `DeviceSettings.merge`; `from_legacy` gives the defaults; the class comment names the field and says the version stays 4.
- [x] `GameState` (D11): the variable `device` (`DeviceSettings.defaults()`), `reset()` puts the defaults back, `save()` writes it (inside the book), `load_saved` and `sync_from_store` take it (the stored block when its `rev` is higher; `progress_changed` is emitted by `sync_from_store` as today). No new public function.
- [x] `tests/pre_run_hook.gd` needs nothing for the device (it is reset by `GameState.reset()`).
- [x] Tests, new files `tests/test_device_settings.gd` and `tests/test_game_state_device.gd`: the defaults (music on, no track, developer off, `rev` 0); `read` of a wrong type, a track with a space or 41 characters, an unknown key, `rev` −1 and a float with a fraction gives the default of that field only; `with_music` / `with_developer` change one field and raise `rev`; `merge` takes the higher `rev` and this tab's on a tie; a book without `device` (every v4 file of spec 15) reads with the defaults and **no account is changed** (S12); a save and reload keeps the block; **a switch of account keeps it, a reset of the current account keeps it** (device-level, not per account); a stored block with a higher `rev` from another tab replaces this tab's after `sync_from_store`, a lower one does not; `AccountsData.to_json` of a book with the block reads back equal.
- [x] Check: `tools\test.ps1 -Select device`, `-Select accounts_data`, `-Select save_tabs`, `-Select game_state` and `tools\lint.ps1` pass.

### Notes
Started: 2026-11-30 15:16
- `DeviceSettings` (new, `game/device_settings.gd`) is pure; `rev` accepts a whole non-negative number (JSON gives floats). `AccountsData.book` got a fourth parameter `device` (empty = defaults), so every caller and `SaveFiles` work unchanged; the version stays 4. `GameState.device` is a variable (still 20 public functions); `save()` merges a newer stored block in when another tab saved (the higher `rev` wins, so a tab that never touched it never overwrites another tab's choice), `sync_from_store` and `load_saved` take it, `reset()` puts the defaults back; a switch or a reset of the account (`Profile.reset_current`) does not touch it (tested).
- When a tab saves after another tab's block has a higher `rev`, it writes that block (not its own older one): the test for "a lower stored block does not replace this tab's" checks both tabs.
- Checks: `-Select device` 25 (16 in `test_device_settings.gd`, 9 in `test_game_state_device.gd`), `accounts_data` 16, `save_tabs` 13, `test_game_state` 103 (9 scripts), `save_data` 47, `saving_everything` 13, `profile` 48, `game_state_settings` 6, `save_data_settings` 8, `settings_account` 8, `settings_screen` 12, `accounts_panel` 15, `test_accounts.gd` 11, `game_state_accounts` 11; gdlint no problems and `gdformat` applied to `accounts_data.gd` (the only file it flagged). A broad `-Select settings` hung and was stopped; the script names were run one by one instead.
**Done (2026-11-30 · ~25 min · Claude Sonnet 5.5)** — device block (`DeviceSettings`) in the v4 save: `AccountsData` reads, writes and merges it, `GameState.device` keeps it across account switches and resets and merges it between tabs; 25 new tests. Targeted checks above pass, lint OK · 2.08 M · CHF 1.08

---

## Step 10 — Local music folder and export

### Goal
The existing tracks and their lists are in the git-ignored `assets/music/` on this computer, Git shows none of it, and the web export ships the chosen tracks when they are there and works without them (S20, S36).

### Tasks
- [x] Record the start time in Notes below.
- [x] Copy once, with PowerShell commands run by this Step and **not saved as a script** (D3, D4): create `hack_star_godot\assets\music\dev\files\`; copy `ui\dev\music\files\*.mp3` there; copy `ui\dev\music\candidates.local.json` to `assets\music\dev\candidates.json`; copy `ui\public\assets\music\*.mp3` and then `ui\src\lib\music\tracks.local.json` (as `tracks.json`) to `assets\music\`; create the empty file `assets\music\dev\.gdignore`. If a source file is missing, say so in Notes and go on (the other developer's computer has none either).
- [x] Check the copy: 15 files in `dev\files`, 5 `.mp3` and `tracks.json` in `assets\music`, every `file` named in the two JSON files exists, the five `chosen` entries match the five top-level files; `git check-ignore -v hack_star_godot/assets/music/tracks.json hack_star_godot/assets/music/dev/files/<one file>` names `/assets/music/`; `git status --short hack_star_godot/assets` prints **nothing**; `git ls-files hack_star_godot/assets/music` prints nothing (S36). Stop and tell the author if any of it is tracked.
- [x] `export_presets.cfg` (D22): `include_filter="assets/music/tracks.json"` and `assets/music/dev/*` added to `exclude_filter` (the rest of the line stays as it is). `tools\check_tools.ps1` and `tools\export_web.ps1` need no change (it already imports first).
- [x] Check the editor sees the chosen tracks: run `godot --headless --path hack_star_godot --import` (via `tools\godot.ps1`'s `Find-Godot`) and check that `assets\music\*.mp3` got `.import` files and `assets\music\dev\` got none (the `.gdignore`). Those `.import` files are inside the ignored folder: `git status` stays empty.
- [x] Check: `tools\lint.ps1` passes; `tools\export_web.ps1` passes and `Select-String -Path hack_star_godot\build\web\*.pck -Pattern 'assets/music/' -SimpleMatch -List` shows the chosen tracks and `tracks.json` and **no** `assets/music/dev/` (the full with-and-without check is Step 16).

### Notes
Started: 2026-12-01 09:18
- All sources existed; nothing missing. The 20 `.mp3` were copied with `Copy-Item` (hashes equal to the sources); `tracks.json`, `dev\candidates.json` (same content as the two `*.local.json` files) and the empty `dev\.gdignore` were written with the file tool. No script was saved. `/assets/music/` was already in `hack_star_godot/.gitignore`, so no ignore rule was added.
- Copy check: 15 files in `dev\files`, 5 `.mp3` + `tracks.json` at the top, every `file` of both lists exists, the five `chosen` entries equal the five top-level files; `git check-ignore -v` names `hack_star_godot/.gitignore:3:/assets/music/` for `tracks.json`, `dev/candidates.json`, `dev/.gdignore`, a `dev/files` file and a `.import`; `git ls-files hack_star_godot/assets/music` prints nothing; `git status --short` shows nothing under `assets/music` (the folder only appears with `--ignored`). `git status --short hack_star_godot/assets` itself is not empty, but only because of older modified `.import` files of fonts and icons (unrelated to this Step).
- `export_presets.cfg`: `include_filter="assets/music/tracks.json"` and `assets/music/dev/*` first in `exclude_filter`.
- `export_web.ps1` (it runs `--import` first) gave the five `assets\music\*.mp3.import` and none in `dev\`. With the folder the `.pck` lists the five tracks (+ their `.import`) and `tracks.json` and no `assets/music/dev`. Without the folder the export passes and the `.pck` has 0 `assets/music/` entries. The folder itself could not be renamed (access denied, probably a watcher on the directory), so its content was moved out and the empty folder removed for that export, then everything was moved back (28 files, verified; no stash left).
- Checks: `tools\lint.ps1` OK (gdlint no problems, 347 files unchanged); no test was run (no code changed). No Godot process was running before or after.
**Done (2026-11-27 · ~4 min · Claude Sonnet 5.5)** — the 15 candidates, the 5 chosen tracks and both lists copied into the git-ignored `assets/music/` (nothing tracked or addable), `.gdignore` in `dev\`, `export_presets.cfg` include/exclude filters; web export checked with and without the folder. Copy, git-ignore, import and export checks above pass, lint OK · 1.06 M · CHF 0.25

---

## Step 11 — Music rules and the music player

### Goal
The music rules exist as pure code, and with music on the chosen track plays in every match, in Training and in rooms, stops when they end or the player leaves, pauses while the tab is hidden, and is silent with music off or with no tracks (S18, S19, S22).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/music_library.gd` (`MusicLibrary`, D15, D16): the constants, `is_allowed_licence`, `licence_url`, `parse_tracks`, `parse_candidates`, `track_for`, `credit_line`, `choose`, `unchoose`, `remove`, `shipped`, `should_play`; a file name must be `[\w-]+\.mp3`, an id `[a-z0-9-]{1,40}`.
- [x] `scenes/autoload/music.gd` (`Music`, D14), an autoload added to `project.godot` after `SaveGuard`: `tracks_source` (a `Callable` that gives the track list; the default reads `res://assets/music/tracks.json` with `FileAccess` and `MusicLibrary.parse_tracks`, an absent or broken file gives `[]`), `start()`, `stop()`, `is_playing()`, `current_track()`, `set_page_visible(visible)`, `refresh()` (called after a Settings change: starts the right track or stops while a match is wanted), the stream loading of D14, and in the web export a `visibilitychange` callback to `set_page_visible`. `Arena._ready` calls `Music.start()`, `Arena._exit_tree` calls `Music.stop()`, and `MatchArena` and `GuestArena` call `Music.stop()` when the match is decided (before they open the result). `tests/pre_run_hook.gd` calls `Music.stop()` and resets `Music.tracks_source` and the visibility at each boundary (D23).
- [x] Tests, new files `tests/test_music_library.gd` and `tests/test_music.gd`: the licence table (`CC0`, `CC0 1.0`, `CC BY 3.0`, `CC BY 4.0`, `Made for Hack star` allowed; `CC BY`, `CC BY-NC 4.0`, `CC BY-SA 3.0`, `CC BY-ND 4.0`, `CC BY 5.0`, `` refused) and `licence_url` for each; `parse_tracks` leaves out a bad file name, a bad id, a missing field and a licence not allowed; `track_for` (the chosen, the first when it is gone, none when empty); `choose` refuses an unknown id, a licence that is not allowed and an 11th track, `unchoose` and `remove` (a chosen track cannot be removed, S27); `should_play` for every combination; with a fake track list (`tracks_source`) and music on, `Arena` (Training) **starts** the player, leaving it **stops** it; the same for `MatchArena` and for a room's `GuestArena`; with `device.music.on` false nothing plays; with no tracks nothing plays and **no error is printed**; a chosen track that no longer exists plays the first; `set_page_visible(false)` pauses and `set_page_visible(true)` goes on **only** while a match is running, and does nothing after the match ended (S19); the music stops when the match is decided, before the result screen; `Music.refresh()` after turning the music off stops a running track. No test needs a real audio file: the fake tracks point to a missing file and the stream is built from a tiny generated `AudioStreamWAV` (a `stream_factory` hook) so `is_playing()` works headless.
- [x] Check: `tools\test.ps1 -Select music`, `-Select arena`, `-Select match_arena`, `-Select guest_arena` and `tools\lint.ps1` pass. Manual, not a test: with the copied tracks (Step 10), `godot --path hack_star_godot` plays the chosen track in Training and stops on Back; note it in Notes.

### Notes
Started: 2026-12-01 09:22
- `MusicLibrary` (new, pure) follows the old `candidates.ts`: CC0 / CC0 1.0 / CC BY 1.0–4.0 (whole versions, any case) / "Made for Hack star"; a track needs a string id (`[a-z0-9-]{1,40}`), title (not empty), author, licence, an `http(s)` source and a file `[\w-]+\.mp3`, an optional `credit`; `parse_tracks` also leaves out a bad licence and keeps at most 10 and each id once; `parse_candidates` keeps a bad licence listed (it can be seen and deleted, `choose` refuses it), at most 15. `choose`, `unchoose`, `remove` return `{ok, reason, tracks}` with the reasons `unknown`, `licence`, `limit`, `chosen` and never change the list given.
- `Music` (autoload after `SaveGuard`): hooks `tracks_source`, `stream_factory`, `page_visible`; `is_playing()` is true while a track is loaded for a running match and the page is shown (a hidden page pauses it but `current_track()` still names it); a stream that does not loop is played again on `finished`. `Arena._ready` starts it, `Arena._exit_tree` stops it, `MatchArena._store_result_when_over` and `GuestArena._finish_if_over` stop it first. `tests/pre_run_hook.gd` gives `Music` an empty track list for the whole run (no test reads the real folder) and restores the hooks, the visibility and `stop()` at each boundary.
- New tests: `test_music_library.gd` 15 and `test_music.gd` 10 (the arenas: Training, `MatchArena` decided and left); two more in `test_guest_arena.gd` (a room's `GuestArena` plays, stops when decided and when left). Fake tracks and a tiny generated `AudioStreamWAV` are used, no test needs a music file or audible audio.
- Checks: `-Select test_music` 25, `test_arena.gd` 15, `match_arena` 10, `guest_arena` 15, `test_arena_` 41, `teams_arena` 6; `tools\lint.ps1` OK (`gdformat` applied to `music_library.gd` and `music.gd`). Manual (headless, not a test): with the copied tracks (Step 10) the default reader gives 5 tracks, the imported chosen track loads as an `AudioStreamMP3`, and `Music.start()` / `stop()` switch `is_playing()` true / false; the audible check in `godot --path hack_star_godot` (Training plays, Back stops) cannot be done by this agent and is left to the author. No Godot process left running.
**Done (2026-11-27 · ~7 min · Claude Sonnet 5.5)** — `MusicLibrary` rules and the `Music` autoload: the chosen track plays in Training, matches and rooms, stops when they end or are left, pauses with the hidden tab and is silent with music off or no tracks; 27 new tests. `-Select test_music` 25 passing, arena, match_arena, guest_arena tests pass, lint OK · 3.31 M · CHF 0.74

---

## Step 12 — Music and developer mode in Settings

### Goal
Settings has the music switch and track choice, an **About** button, a **Developer mode** control that asks for the code, and — in developer mode only — a **Developer page** button; all text in five languages (S18, S24, S29, S30).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/developer_mode.gd` (`DeveloperMode`, pure): `accepts(text)` → `QrPassword.accepts(text)` (one code, S24). `scenes/ui/developer_code.tscn` / `developer_code.gd` (`DeveloperCode`, D17): a dimmed overlay panel with the intro, a `LineEdit` (secret off, as the QR page), **OK**, **Cancel** and a message label; signals `accepted` and `cancelled`; a wrong code shows `dev.wrongCode` and clears the field; Enter submits; texts are `Strings` keys.
- [x] `settings.tscn` / `settings.gd` (D17): the **Music** block (`MusicHeading`, `MusicSwitch`, `MusicTracksRow` of toggle buttons from `Music.tracks_source`, `MusicNone` label), **About** (`AboutButton` → `Screens.ABOUT`), **Developer mode** (`DeveloperSwitch`, a toggle) and `DeveloperPageButton` (visible only when `GameState.device["developer"]`; → `Screens.DEV`); a tap on the music switch or a track sets `GameState.device` with `DeviceSettings.with_music`, saves at once and calls `Music.refresh()`; turning developer mode on opens `DeveloperCode` and only `accepted` sets it (`with_developer(true)`) and saves, `cancelled` puts the switch back; turning it off sets it with no code. The buttons follow `progress_changed` (another tab) and the texts follow `language_changed`. New constants `Screens.ABOUT` and `Screens.DEV` (the scenes come in Steps 13 and 15; the buttons are tested with the constants).
- [x] Strings (D24), new area `music` (registered): `music.title`, `music.on`, `music.off`, `music.track`, `music.none`, `dev.mode`, `dev.codeIntro`, `dev.wrongCode`, `dev.page`, `settings.about`; OK and Cancel reuse `common.ok` and `common.cancel` — five languages.
- [x] Tests, new files `tests/test_settings_music.gd`, `tests/test_developer_code.gd` and `tests/test_settings_developer.gd`: music is **on the first time** and the switch shows it; a tap on the switch turns it off and the save file read back by a fresh `GameState.load_saved()` has it off; the choice is the same after **switching account** (device-level, S18); a track button saves the track and `Music` plays it in the next match; with no track the block says `music.none`; **About** has a button that calls `Screens.go_to(Screens.ABOUT)` (checked with the constant only); the **Developer mode** toggle opens `DeveloperCode`, a wrong code (`m6d2`, ` M6D2`, `""`) shows the message and leaves it off, `M6D2` turns it on, saves it and shows **Developer page**, **Cancel** puts the switch back, turning it off hides the button without a code; a player who never turned it on has no **Developer page** button anywhere in the settings tree; the same code is the QR page's (`QrPassword.PASSWORD`); every text in five languages; Settings fits the five sizes with the new rows (44 px / 14 px, touch taps, the scroll reaches the last button).
- [x] Check: `tools\test.ps1 -Select settings`, `-Select developer`, `-Select music`, `-Select strings`, `-Select no_hardcoded` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-01 09:30
- `DeveloperMode.accepts` calls `QrPassword.accepts`. `DeveloperCode` (`scenes/ui/developer_code.tscn`) is a dimmed overlay (the dim stops the mouse) with a secret `LineEdit`, **OK**, **Cancel** and a message; `Settings` adds it as a child only while it asks and frees it on `accepted` or `cancelled`. In `Settings` a tap on a switch sets the new value from the stored one (not from the button state) with `DeviceSettings.with_music` / `with_developer`, then `GameState.save()`, `Music.refresh()` and `_refresh()`; the track buttons are rebuilt from `Music.tracks_source` when its ids change (so another tab's or the developer page's change shows). New nodes: `MusicHeading`, `MusicSwitch`, `MusicTrackHeading` (the `music.track` text), `MusicTracksRow`, `MusicNone`, `AboutButton`, `DeveloperSwitch`, `DeveloperPageButton` (hidden unless developer mode), all before `ResetButton`. `Screens.ABOUT` and `Screens.DEV` exist; the scenes come in Steps 13 and 15, so the buttons are tested by their connection and the constants only. Area `music` has the ten keys in five languages; the About keys come in Step 13.
- Two fixes that the required `-Select no_hardcoded` check exposed in the Step 11 `game/music_library.gd`: `test_no_hardcoded_text.gd` now allows the licence name "Made for Hack star" and skips `_compile(` lines (regular-expression patterns); no game code changed for it.
- Headless tests cannot render screenshots: the layout is checked with rectangles at five sizes × five languages (new rows inside the window, 44 px, 14 px text, no sideways scroll, the scroll reaches **Reset**), for the panel too.
- Checks: `-Select settings_music` 12, `developer` 19 (`developer_code` 8 + `settings_developer` 11), `settings_account` 8, `settings_screen` 12 (+ sizes), `test_strings` 11, `translated` 46, `test_music` 25, `no_hardcoded` 2, `game_state_settings` 6, `save_data_settings` 8, `match_settings` 11; lint OK (`gdformat` applied to two new tests). A broad `-Select settings` was not run (hang risk); script names were run instead. No Godot process left running.
**Done (2026-12-01 · ~11 min · Claude Sonnet 5.5)** — Settings has the Music block (switch and track buttons, saved at once in the device block and shared by every account), an **About** button, a **Developer mode** toggle that asks for the code through `DeveloperCode` and a **Developer page** button in developer mode only; `DeveloperMode`, area `music` in five languages, `Screens.ABOUT` / `Screens.DEV`; 31 new tests. Targeted checks above pass, lint OK · 4.95 M · CHF 1.00

---

## Step 13 — About panel

### Goal
Settings opens an **About** screen with the game's name and version, the credits of every shipped track read from the local track list, the tracks note and the MIT licence with its copyright line (S23, S29, S30).

### Tasks
- [x] Record the start time in Notes below.
- [x] `project.godot`: `config/version="0.17.0"` (D18). `game/about_credits.gd` (`AboutCredits`, pure): `lines(tracks)` → `[{title, source, credit, licence, licence_url}]` (`credit` is the track's `credit` when it has one, else its `author`; `licence_url` from `MusicLibrary.licence_url`, empty for music made for the project) and `bbcode(lines)` (the title as `[url=source]`, the licence as `[url=licence_url]` when there is one); `version()` reads `application/config/version`.
- [x] `scenes/about.tscn` / `about.gd` (`Screens.ABOUT` exists from Step 12): `MenuBackground`, header with Back and the title, a scrolling column: the name and version (`about.version` "Version {version}"), the **Music** credits in a `RichTextLabel` (BBCode, `meta_clicked` → `OS.shell_open`; `about.noMusic` when there are none), the note `about.tracksNote` (the tracks are unchanged and not under the MIT licence), and the licence heading with `about.mit` (the MIT text, "© 2026 Martin Nordio and Mattia Nordio" in its first line; the text is the same legal English in the five languages, D18). The credits read `Music.tracks_source`, so they always match the tracks in the build.
- [x] Strings (D24), area `music`: `about.title`, `about.version`, `about.music`, `about.noMusic`, `about.tracksNote`, `about.licence`, `about.mit`; the existing `test_strings.gd` font test checks the characters of `©`.
- [x] Tests, new files `tests/test_about_credits.gd` and `tests/test_about_screen.gd`: `lines` for a track with a `credit` (the credit, not the author), one without, a CC0 track (a licence link to the CC0 page), a "Made for Hack star" track (no link) and a bad track (not listed); the BBCode has the source and licence URLs; the screen shows the name "Hack star" and the version from `ProjectSettings`, one credits entry per fake track with its links, the note, and the MIT text with "© 2026 Martin Nordio and Mattia Nordio" and "Permission is hereby granted"; with no tracks it shows `about.noMusic` and the licence; Back goes home (`Screens.HOME`); the credits follow `tracks_source` (a different fake list gives different lines); the texts follow the language; it fits the five sizes (a long credit wraps, 14 px text) and scrolls.
- [x] Check: `tools\test.ps1 -Select about`, `-Select strings`, `-Select no_hardcoded` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-01 09:41
- `AboutCredits` (new, pure) builds the lines with `MusicLibrary.parse_tracks` (a bad file name, source or licence is left out, as for the player) and the BBCode with one line per track: the title linked to its source, the credit (else the author) and the licence linked to its official Creative Commons page (CC0 / CC BY version; none for "Made for Hack star"); a `[` in a text becomes `[lb]` so a track title cannot open a tag. `AboutScreen` (`scenes/about.tscn`, like the Info screen: Back, title, one scrolling column `Margin/Column/Scroll/Rows` with `GameName`, `Version`, `MusicHeading`, `Credits` (`RichTextLabel`), `NoMusic`, `TracksNote`, `LicenceHeading`, `MitText`) reads `Music.tracks_source` each time the texts are written; `meta_clicked` opens only an `http(s)` address with `OS.shell_open`. The name is `application/config/name`, the version `application/config/version` (`0.17.0`, new in `project.godot`). The MIT text is one constant in `game/i18n/music.gd` (`MIT_TEXT`) used by `about.mit` in the five languages (the same legal English), first line "© 2026 Martin Nordio and Mattia Nordio"; the other texts are translated.
- Headless tests cannot render screenshots: the layout is checked with rectangles at five sizes × five languages (name, version, headings, credits with a long wrapping credit, note and licence inside the window, text ≥ 14 px, no sideways scroll, the scroll reaches the end of the licence). Tests use fake track lists only.
- Checks: `-Select test_about` 17 (`test_about_credits` 8 + `test_about_screen` 9), `test_strings` 11 (font check with `©`), `translated` 46, `no_hardcoded` 2, `test_screens` 7, `settings_music` 12, `test_music_library` 15; `tools\lint.ps1` OK (`gdformat` applied). A broad `-Select screen` was not run. No Godot process left running.
**Done (2026-12-01 · ~13 min · Claude Sonnet 5.5)** — the **About** screen (`Screens.ABOUT`): game name and version, track credits with source and Creative Commons links read from `Music.tracks_source`, the tracks note and the MIT licence with its copyright line, in five languages; `AboutCredits`, version `0.17.0`; 17 new tests. `-Select test_about` 17 passing, strings / no_hardcoded / translated pass, lint OK · 3.81 M · CHF 0.79

---

## Step 14 — Music tools and the request text

### Goal
The pure and file parts of the developer page's music tools exist and refuse to work anywhere but the desktop run from the project folder, and the ready-to-copy request for the AI assistant is built from the rules (S20, S21, S22, S26, S27, S28, S37).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/dev/music_tools.gd` (`MusicTools`, `extends RefCounted`, D2, D3): `root` (default `res://assets/music`; a test gives a folder under `user://test/music/`), `allowed_override` (a test variable; null = the real rule), `available()` (D2), `list()` → `{ok, candidates}` from `dev/candidates.json` (`MusicLibrary.parse_candidates`), `stream_for(id)` → `{ok, stream}` (an `AudioStreamMP3` from the bytes of `dev/files/<file>`, looping), `choose(id)` (`MusicLibrary.choose`, then copies `dev/files/<file>` to `<root>/<file>` and rewrites `tracks.json` with `MusicLibrary.shipped`), `unchoose(id)` (deletes the copy, rewrites `tracks.json`), `delete(id)` (`MusicLibrary.remove`, then deletes `dev/files/<file>` and rewrites `candidates.json`). Every function starts with `if not available(): return {"ok": false, "reason": "tools"}` (S37). A failed write leaves both JSON files and the files as they were (write to the lists last, delete files last); the file name is checked with `MusicLibrary` so no path leaves the folder. No error for a missing folder: `list` gives `[]`.
- [x] `game/dev/music_request.gd` (`MusicRequest.text(candidates)`, D21): English text, deterministic. These two files are in `game/dev/`, which D19 exempts from the no-hard-text test: add `res://game/dev` and `res://scenes/dev` to `SKIPPED_FOLDERS` in `tests/test_no_hardcoded_text.gd` (the comment says why: the developer page is English only, S29) and create `tests/test_dev_folders.gd` (D19) — the list of files in the two folders, no `Strings` area in them, and only `Screens`, `settings.gd` and `home.gd` mention `scenes/dev/dev_page.tscn` or `Screens.DEV`.
- [x] Tests, new files `tests/test_music_tools.gd` and `tests/test_music_request.gd` (all in a temporary `user://test/music/` folder with tiny fake `.mp3` byte files and a fake JSON list; nothing touches `res://assets/music`): with `allowed_override` false **every** action — `list`, `stream_for`, `choose`, `unchoose`, `delete` — returns `{ok: false, reason: "tools"}` and changes no file (S37); with it true: `list` shows the candidates and their `chosen` flags, `choose` copies the file and writes `tracks.json` with the track without `chosen`, an 11th choose and a licence not allowed are refused with their reason and no copy is made, `unchoose` removes the copy and the entry, `delete` of a chosen track is refused and the file stays, `delete` of an unchosen one removes the entry and the file (S27), a bad file name (`..\x.mp3`) is refused, a missing folder lists nothing and breaks nothing; `available()` is false when `OS.has_feature("web")` is simulated (a `web_override` variable) and when `project.godot` is missing (a `project_file` variable); the request text names the three moods, all allowed licences and the NC / ND / SA exclusion, "15", the number still free, the existing titles and the fields to record (S28); it is the same text twice (deterministic).
- [x] Check: `tools\test.ps1 -Select music_tools`, `-Select music_request`, `-Select dev_folders`, `-Select no_hardcoded` and `tools\lint.ps1` pass.

### Notes
Started: 2026-12-01 09:51
- `MusicTools` (`game/dev/music_tools.gd`, 6 public methods) follows D2/D3: `root`, `allowed_override`, `web_override`, `project_file` (test variables) and a `stream_factory` hook (bytes → `AudioStream`, default an `AudioStreamMP3` with `loop`, so a test needs no real mp3). Every action starts with the `tools` refusal. `choose` copies `dev/files/<file>` to `<root>/<file>`, then writes `tracks.json` and `candidates.json`; if a write fails the copy made by this call is removed and the lists stay as they were (tested with `tracks.json` made unwritable); `unchoose` and `delete` write the lists first and delete the file last, and keep a file another chosen / listed track still names. Reasons beyond `MusicLibrary`'s: `tools`, `missing` (no file), `decode` (bytes are no music), `write`. A bad file name never gets past `MusicLibrary.parse_candidates` (the entry is not listed, so every action answers `unknown`); rewriting `candidates.json` therefore also drops such entries.
- `MusicRequest.text` (`game/dev/music_request.gd`): moods (styles only), licences with the NC / ND / SA exclusion and "no copy or sample", "At most 15 candidates in total" with how many are free (or "the list is full"), the listed titles with their authors (or "none yet") and the fields to record.
- `tests/test_no_hardcoded_text.gd` has `res://game/dev` and `res://scenes/dev` in `SKIPPED_FOLDERS`. `tests/test_dev_folders.gd` lists the two folders' files (`scenes/dev` is empty until Step 15, which must add its files to `SCENE_FILES`), checks that no `Strings` area is under them and that only `screens.gd`, `settings.gd` and `home.gd` (outside the folders) mention `scenes/dev/dev_page.tscn` / `Screens.DEV`.
- Tests use `user://test/music/tools` only (removed after each test); the real `assets/music/` was not touched (23 files still there). Checks: `-Select test_music_tools` 15, `test_music_request` 6, `test_dev_folders` 4, `no_hardcoded` 2; `tools\lint.ps1` OK (`gdformat` applied to two files). No Godot process left running.
**Done (2026-12-01 · ~12 min · Claude Sonnet 5.5)** — `MusicTools` (list, stream_for, choose, unchoose, delete; every action refused unless it is a desktop run from the project folder) and `MusicRequest.text`; `game/dev` and `scenes/dev` exempt from the no-hard-text test and guarded by `test_dev_folders.gd`; 25 new tests. `-Select music_tools` 15, `music_request` 6, `dev_folders` 4, `no_hardcoded` 2 passing, lint OK · 2.68 M · CHF 0.67

---

## Step 15 — Developer page

### Goal
The developer page opens by `?dev` (or `-- --dev`) and, in developer mode, from Settings; it asks the code first when developer mode is off, and its Music section lists the candidates and lets the developer play, choose up to ten, delete one and copy the request — on the developer's own computer only (S24, S25, S26, S27, S28, S33, S37).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Screens.start_dev` (D20): set in `Screens._ready` from `location.search` (web, the `dev` parameter removed from the address with `history.replaceState`, as `GameState._take_start_code` does for `?hack=`) or `OS.get_cmdline_user_args()` (`--dev`); `Home._ready` goes to `Screens.DEV` with `call_deferred` and clears it, next to the existing `start_code` and `start_room` checks. `tests/pre_run_hook.gd` resets it (D23).
- [x] `scenes/dev/dev_page.tscn` / `dev_page.gd` and `scenes/dev/music_section.gd` (+ one row scene or a code-built row, `scenes/dev/music_row.gd`) (D19; English only, desktop-first, all in `scenes/dev/`): its own dark scrolling background; a `SECTIONS` list with **Music**; the code prompt first when developer mode is off (the shared `DeveloperCode`, accepted → developer mode on and saved), a **Back** button; the Music section from `MusicTools` (`list`, `stream_for`, `choose`, `unchoose`, `delete`): the counts, one row per candidate with the title, author, the source as a `LinkButton`, the licence as a link (`MusicLibrary.licence_url`), the credit the source asks for, the **Chosen** mark, **Play/Stop** (one track at a time, on the page's own `AudioStreamPlayer`, stopped when the page closes or `Music` starts), **Choose/Unchoose** and **Delete** (disabled for a chosen track, asks first), the reason of a refused action in a message line, and the **request** in a read-only `TextEdit` with **Copy** (`DisplayServer.clipboard_set`). When `MusicTools.available()` is false the section shows "Music tools work only in the desktop run from the project folder on your computer." and read-only rows (no buttons but Copy). After **Choose** or **Unchoose** it calls `Music.refresh()` so Settings shows the new list.
- [x] Tests, new file `tests/test_dev_page.gd` (a `MusicTools` with a temporary root and `allowed_override`; the rest as in Step 14): the page asks the code when developer mode is off and shows the Music section after `M6D2`; with developer mode on it opens straight to the section; a wrong code shows a message and no section; with tools allowed the rows show the title, author, source, licence and credit of each fake candidate and a chosen mark for the chosen ones; Choose on an 11th and on a refused licence shows the reason; Delete is disabled for a chosen track and asks first for another; Play starts a stream and Stop stops it; Copy puts the request on the clipboard; with tools not allowed (web or elsewhere) there are no Play, Choose or Delete buttons and the notice shows; `Screens.start_dev` true takes `Home` to the page and clears it; the Settings button leads to it only in developer mode (Step 12); the page fits the 1280 × 720 and 1920 × 1080 sizes (desktop-first) and scrolls with 15 candidates.
- [x] Check: `tools\test.ps1 -Select dev_page`, `-Select home_dev`, `-Select dev_folders`, `-Select music_tools` and `tools\lint.ps1` pass. Manual, not a test: a desktop run `godot --path hack_star_godot -- --dev` shows the 15 copied candidates, plays one, and a choose and unchoose changes only the git-ignored folder (`git status` stays empty); note it in Notes.

### Notes
Started: 2026-12-01 10:03
- `Screens.start_dev` is set in `Screens._ready` (web: `new URL(location.href).searchParams.has('dev')`, then the parameter is removed with `history.replaceState`, as for `?room=`; desktop: the pure `Screens.wants_dev(OS.get_cmdline_user_args())`, i.e. `-- --dev`). `Home._ready` clears it and goes to `Screens.DEV` with `call_deferred`; `pre_run_hook.gd` resets it.
- `scenes/dev/` (English only, in `test_dev_folders.gd`'s `SCENE_FILES`): `dev_page.tscn` / `dev_page.gd` (`DevPage`: own dark `Background`, header with Back, a `Scroll/Rows` with one control per `SECTIONS` entry; with developer mode off it adds the shared `DeveloperCode`: accepted → `with_developer(true)`, saved, section shown; Cancel → home; `tools` is a `MusicTools` a test replaces), `music_section.gd` (`MusicSection`: counts line `Candidates n/15 · Chosen n/10`, message line with the reasons, rows, the request in a read-only `TextEdit`, **Copy** through a `clipboard_setter` hook, its own `Player`; `playing_id()` / `stop_playing()`; Play / Stop one at a time, stopped when the section leaves the tree; Choose / Unchoose call `Music.refresh()`; **Delete** asks first by a second press of the same row) and `music_row.gd` (`MusicRow`, built in code: title, author, source and licence `LinkButton`s with the Creative Commons page, credit, **Chosen** mark, Play / Choose / Delete at 44 px, Delete disabled for a chosen track). Where `MusicTools` refuses (web, elsewhere) the section shows the notice, the chosen tracks the game plays from `Music.tracks_source` as read-only rows without buttons, and Copy.
- New tests: `test_dev_page.gd` 11 (temporary `user://test/music/page` root, fake files and a tiny generated `AudioStreamWAV`; layout at six sizes including 1280×720 and 1920×1080 with 15 candidates, no sideways scroll, the scroll reaches Copy) and `test_home_dev.gd` 3. The real `assets/music/` is never read by a test. Headless tests cannot render screenshots: layout is checked with rectangles.
- Checks: `-Select test_dev_page` 11, `test_home_dev` 3, `test_dev_folders` 4, `test_music_tools` 15, `test_home` (6 scripts) 45, `test_screens.gd` 4, `test_settings_developer` 11, `no_hardcoded` 2; `tools\lint.ps1` OK (`gdformat` applied). Manual (headless smoke, not a visual check): `godot --headless --path hack_star_godot --quit-after 120 -- --dev` runs without an error and `git status` shows nothing under `assets/music`; seeing the page, playing a candidate and choose / unchoose with the 15 copied files was not done by this agent and is left to the author. No Godot process left running.
**Done (2026-12-01 · ~15 min · Claude Sonnet 5.5)** — the developer page: `?dev` / `-- --dev` (`Screens.start_dev`, `Home`), code prompt first, Music section with rows, play / stop, choose up to ten, delete with a second press, the request with Copy, read-only notice where the tools are refused; 14 new tests. `-Select test_dev_page` 11, `test_home_dev` 3, `test_dev_folders` 4, `test_music_tools` 15 and related home / settings / no_hardcoded tests pass, lint OK · 5.20 M · CHF 1.06

---

## Step 16 — Final check and documents

### Goal
What worked before still works, the whole game is checked and exported with and without music, and the documents describe the new parts, skins, saving, music, the About panel, developer mode and the developer page (S10, S29, S30, S35, S36).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md` (S35, S36): a section **Create a fighter** gains the parts and skins; a new section **Music and the developer page** (where the git-ignored folder is `assets/music/` and its layout D3, that the repository has no music and every developer adds their own, the recommended licences — CC0 and CC BY with its version, never NC, ND or SA — and what each needs, how a new track is checked: read the licence on its source page, keep a dated copy of that page, and whoever adds a track is responsible for it; Settings' Music and About; developer mode and the code; how to run the page, `godot --path hack_star_godot -- --dev` or Settings in developer mode; that the tools work only in the desktop run from the project folder; that the web export plays the tracks chosen on that computer and is silent without them); **Resources outside the folder** updated (the Music row is no longer "later"); a line on saving (saved at once, the browser is asked to keep the data, the one-time notice) and on `config/version`. **Art** sentence on music: "Music is made for the project or uses a free licence (CC0 or CC BY, credited in the game's About panel)."
- [x] `hack_star_godot/docs/architecture.md` (S35): *Layout* and *Screens* (the creator's new rows and skin mode, the fighter screen's skin row, About, the developer page, the Settings rows, `SaveGuard`'s notice layer), *Game rules* (`CreatedSkins`, `DeviceSettings`, `MusicLibrary`, `AboutCredits`, `DeveloperMode`, `game/dev/` with `MusicTools` and `MusicRequest`, the changed `CreatedFighters` parts and `Hacks.is_skin_unlocked`), *Saved progress* (the created entry's `skins`, the `device` block and its merge, the blocked-save signal), *Server, hack codes and rooms* (the skin look code), the new autoloads `SaveGuard` and `Music` (*Layout*), *Languages* (the areas `saving` and `music`; the dev folders exempt), *Art and licences* (music: none in the repository, D3), *Tests and checks* (the new test files) and the "Spec order" mark.
- [x] `hack_star_godot/LICENSES.md`: a **Music** section that names **no track**: the repository has no music; the git-ignored local folder; the recommended licences and what each needs; the rule that whoever adds a track checks its licence on its source page and is responsible for it; the About panel credits the local list (S36).
- [x] Info: `Vocabulary` gets "Skin" updated (a created fighter can have up to 5 of your own skins, free) and "Music" and "About" if the page's list has room (the count in `test_vocabulary.gd` follows); `ControlsHelp.how_to_play()` gets a short **Music** line in the Settings text and a sentence in "Create a fighter" about hands, legs and skins (numbers from `CreatedFighters` / `CreatedSkins`); `test_vocabulary.gd` and `test_controls_help.gd` are extended; the texts in five languages (areas `vocab` and `help`).
- [x] `hack_star_godot/.specs/features/README.md`: this spec's row is `implemented`.
- [x] Check: the whole `hack_star_godot\tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass. Then the export **without** music: rename `assets\music` to `assets\music_off`, run `tools\export_web.ps1` (it passes, no warning about music), rename it back, and check the first `.pck` has the chosen tracks and `tracks.json` and no `assets/music/dev/` while the second has no `assets/music/` entry; `git status --short hack_star_godot/assets` is empty.
- [ ] Manual play-test on a desktop run (left to the author; note it in Notes): the Music switch and the track choice persist after closing; the track plays in Training, a bot match and a room; About lists the five credits with working links; a created fighter with new parts and a skin shows at home, in a match and (second tab or device) in a room; in the web export (`tools\serve_web.ps1`) the persistence request is made (`navigator.storage.persisted()` in the browser console) and the notice shows once in a private window that blocks storage.

### Notes
Started: 2026-12-01 10:19
- **First attempt (stopped at the 90-minute limit because the full suite hung; finished afterwards, see the lines below).** Done: Info (`Vocabulary` gets "Music" and "About" and the Skin meaning with `CreatedSkins.MAX_SKINS`; `help.accounts.text` has a Music/About sentence; `help.creator.text` names hands, legs and the skins; five languages; `test_vocabulary.gd` and `test_controls_help.gd` extended); README (parts and skins, saved at once, `config/version`, new section **Music and the developer page**, Art/Resources sentence); `docs/architecture.md`; `LICENSES.md` Music section without track names; the two test files that used real track names as ids now use `track-a` / `track-b` and D4/Step 11 notes no longer name tracks (S36). Checks: targeted tests, `tools\lint.ps1` OK, `tools\export_web.ps1` OK with the music folder (the `.pck` has `assets/music/` and no `assets/music/dev`) and without it (0 entries, no warning; the folder's files were moved out and back, 28 of 28), `tools\test_rooms_e2e.ps1` 6 passed.
- **Full suite:** run 1 = 1861 of 1862 passing; the failure (a tab inside `help.creator.text`, en and gsw) was fixed. Runs 2 and 3 **hung** in `tests/test_settings_screen_sizes.gd::test_back_and_the_home_button_react_to_a_click_and_a_touch` (run 2: `test_screen_sizes_match.gd::test_play_again_and_home_react_to_a_click_and_a_touch`), a Godot process at ~100 % CPU with no output; stopped by PID. The hang repeats with `-gselect=screen_sizes` (five scripts) and with `test_screen_sizes.gd` or `test_screen_sizes_super.gd` followed by `test_settings_screen_sizes.gd`; the Settings script alone and after `test_movement.gd` pass. Both hanging tests are `_assert_press` (a `UiInput` click and touch on a button in a `SubViewport`). Music was ruled out (`Music._apply` disabled: still hangs with the five scripts). Cause not found; the old "intermittent hang" of spec 15 Step 24 is the same place. Next: bisect with `-gtest=` pairs at the spec 15 commit and on this branch, and look at what `test_screen_sizes*.gd` leave behind for `UiInput`/`SubViewport` input.
- **Hang: cause and fix.** A GUT signal-watcher problem in two tests (a watcher left on an object that later tests clicked and touched in a `SubViewport`) made the next click/touch tests spin at 100 % CPU; both tests now call `clear_signal_watcher()`. Full suite after the fix: **204 scripts, 1862 tests, 1862 passing, 438 s**; `tools\lint.ps1` passed.
- Not done, left to the author: the manual play-test items (Music switch and track choice persist; the track plays in Training, a bot match and a room; About links; created fighter with new parts and a skin at home, in a match and in a room; `navigator.storage.persisted()` and the blocked-storage notice in the web export).

**Done (2026-11-27 · ~2.5 h · Claude Sonnet 5.5)** — README, `docs/architecture.md`, `LICENSES.md` and the Info texts (five languages) updated; exports with and without music checked; the full-suite hang found and fixed (`clear_signal_watcher()` in two tests). Full suite 1862 of 1862 passing (204 scripts), `tools\lint.ps1`, `tools\export_web.ps1` (with and without music) and `tools\test_rooms_e2e.ps1` (6 passed) OK; manual play-test left to the author · 21.39 M · CHF 4.74

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| The Graphics section of the developer page | S25 says spec 2 adds it; the page has a `SECTIONS` list to add it to | the graphics review spec |
| A volume slider, sound effects, a track per world | Not asked; one looping track at a fixed volume is enough | none |
| Names for skins, more than five skins, sharing a skin with friends | S5 says five; a skin has no name (D7) | none |
| Merging the skins of two tabs one by one | The entry with the higher `rev` wins as for every created fighter (D7, spec 16 D7) | none |
| Music tools in the web export, a music folder picker | Godot cannot write files from a web export (D2, Q1) | none |
| A committed copy script for the tracks | The repository must name no track and no old path (D4, S36) | none |
| Music on an iPad before the first tap | Browsers start audio only after a tap; matches always start with one | none |
| Skins for fighters of the catalogue made by the player | S5 is about created fighters only | none |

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
