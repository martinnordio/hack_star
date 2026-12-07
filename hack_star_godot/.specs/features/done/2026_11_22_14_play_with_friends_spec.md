# Play with Friends Spec

> **Author:** Martin Nordio and Mattia Nordio
> **Status:** ✅ Complete — closed on feature/godot-unlock-to-worlds (no review)
> **Created:** 2026-11-21
> **Last updated:** 2026-12-07
> **Branch:** `feature/godot-unlock-to-worlds` (one branch for the specs 09–18, by the author's request)
> **Moved from:** [2026_11_12_play_with_friends_spec.md](../../../../.specs/features/done/2026_11_12_play_with_friends_spec.md) (#12)

## Stage log

| Date | Stage | Command | Model | Tokens (estimate — see [COSTS.md](../../../../.specs/kit/COSTS.md)) | Cost (CHF) | Note |
|------|-------|---------|-------|--------|------|------|
| 2026-11-21 | requirements | move | Claude Sonnet 5.5 | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | included in [02](2026_11_21_02_move_specs_to_godot_spec.md) | moved from 2026_11_12_play_with_friends_spec.md (requirements only) |
| 2026-11-27 | plan | `PLAN:` | Claude Sonnet 5.5 | 5.31 M (234 k in · 5.00 M cached · 80 k out) | CHF 1.58 (188 credits) | Part 2 written (sub-agent `p14-plan`); suggested: fixed Claude Opus 5.5 · ran: Claude Sonnet 5.5 |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.05 M (102 k in · 2.92 M cached · 27 k out) | CHF 0.68 (82 credits) | Step 1 done (sub-agent `s14-step1` from 12:16) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.54 M (59 k in · 1.46 M cached · 20 k out) | CHF 0.42 (50 credits) | Step 2 done (sub-agent `s14-step2` from 12:20) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.38 M (59 k in · 1.30 M cached · 24 k out) | CHF 0.43 (52 credits) | Step 3 done (sub-agent `s14-step3` from 12:24) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 1.40 M (58 k in · 1.31 M cached · 26 k out) | CHF 0.45 (54 credits) | Step 4 done (sub-agent `s14-step4` from 12:28) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.64 M (100 k in · 3.50 M cached · 50 k out) | CHF 0.92 (110 credits) | Step 5 done (sub-agent `s14-step5` from 12:32) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.13 M (80 k in · 3.02 M cached · 30 k out) | CHF 0.67 (80 credits) | Step 6 done (sub-agent `s14-step6` from 12:41) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.64 M (138 k in · 5.46 M cached · 43 k out) | CHF 1.11 (132 credits) | Step 7 done (sub-agent `s14-step7` from 12:47) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.72 M (130 k in · 4.55 M cached · 42 k out) | CHF 1.01 (120 credits) | Step 8 done (sub-agent `s14-step8` from 12:59) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 3.84 M (179 k in · 3.60 M cached · 63 k out) | CHF 1.20 (144 credits) | Step 9 done (sub-agent `s14-step9` from 13:12) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 5.32 M (130 k in · 5.15 M cached · 39 k out) | CHF 1.03 (123 credits) | Step 10 done (sub-agent `s14-step10` from 13:24) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 4.68 M (138 k in · 4.50 M cached · 46 k out) | CHF 1.05 (125 credits) | Step 11 done (sub-agent `s14-step11` from 13:35) |
| 2026-11-27 | implementation | `IMPLEMENT:` | Claude Sonnet 5.5 | 9.10 M (159 k in · 8.90 M cached · 41 k out) | CHF 1.42 (170 credits) | Step 12 done (sub-agent `s14-step12` from 13:42) |
| 2026-12-07 | implementation | `CLOSE:` | Claude Sonnet 5.5 | included in the batch run of the PR | included in the batch run of the PR | spec closed without review (batch close of specs 09–18) |

---

## Cost summary

This feature used 52.75 M tokens, CHF 11.97 (1430 credits) — measured, see [COSTS.md](../../../../.specs/kit/COSTS.md).

| Stage | Models | Tokens | Cost (CHF) | Share of Copilot Business |
|-------|--------|--------|------------|---------------------------|
| requirements | Claude Sonnet 5.5 | included in 02 | included in 02 | 0 % |
| plan | Claude Sonnet 5.5 | 5.31 M | CHF 1.58 (188 credits) | 9.9 % |
| implementation | Claude Sonnet 5.5 | 47.44 M | CHF 10.39 (1242 credits) | 65.4 % |
| review | N/A | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A |
| **Total** | | **52.75 M** | **CHF 11.97 (1430 credits)** | **75.3 %** |

**Implementation by Step**

| Step | Model | Tokens | Cost (CHF) | Share of Copilot Business |
|------|-------|--------|------------|---------------------------|
| Step 1 | Claude Sonnet 5.5 | 3.05 M | CHF 0.68 (82 credits) | 4.3 % |
| Step 2 | Claude Sonnet 5.5 | 1.54 M | CHF 0.42 (50 credits) | 2.6 % |
| Step 3 | Claude Sonnet 5.5 | 1.38 M | CHF 0.43 (52 credits) | 2.7 % |
| Step 4 | Claude Sonnet 5.5 | 1.40 M | CHF 0.45 (54 credits) | 2.8 % |
| Step 5 | Claude Sonnet 5.5 | 3.64 M | CHF 0.92 (110 credits) | 5.8 % |
| Step 6 | Claude Sonnet 5.5 | 3.13 M | CHF 0.67 (80 credits) | 4.2 % |
| Step 7 | Claude Sonnet 5.5 | 5.64 M | CHF 1.11 (132 credits) | 6.9 % |
| Step 8 | Claude Sonnet 5.5 | 4.72 M | CHF 1.01 (120 credits) | 6.3 % |
| Step 9 | Claude Sonnet 5.5 | 3.84 M | CHF 1.20 (144 credits) | 7.6 % |
| Step 10 | Claude Sonnet 5.5 | 5.32 M | CHF 1.03 (123 credits) | 6.5 % |
| Step 11 | Claude Sonnet 5.5 | 4.68 M | CHF 1.05 (125 credits) | 6.6 % |
| Step 12 | Claude Sonnet 5.5 | 9.10 M | CHF 1.42 (170 credits) | 8.9 % |
| CLOSE | Claude Sonnet 5.5 | N/A | N/A — closed in one batch run without review; counted in the PR run | N/A |
| **Total implementation** | | **47.44 M** | **CHF 10.39 (1242 credits)** | **65.4 %** |

# Part 1 · Requirements

## Context

Mattia: "the players should have up to 2 friends to play". Today Hack star is single-player
against bots, all in the browser. Playing with friends means each kid plays on their own device
(iPad, phone, computer) in the same match, so the Python server must connect the devices (Python + Svelte game; see S0 / spec 03's server question). This
is the biggest change so far; it is F11 in the
[MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md).

**Already in the repository** (found by the requirements stage — reuse, don't rebuild):
- How the Python + Svelte game did it: [original spec](../../../../.specs/features/done/2026_11_12_play_with_friends_spec.md) (#12).
- [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) — the Godot
  architecture document `hack_star_godot/docs/architecture.md` (where the parts are, rooms
  included), how to run the game and play from an iPad or phone on the same Wi-Fi (S12–S14),
  and its open question about the server for rooms.
- [First match spec](2026_11_21_07_first_match_spec.md) and
  [overtime and match options spec](2026_11_22_11_overtime_and_match_options_spec.md) — the
  match rules, bots, the number of bots and the bot level in the Settings, overtime.
- Saved progress per device (no login) — each kid keeps their own fighters and trophies (specs
  [08](2026_11_21_08_trophies_spec.md), [09](2026_11_22_09_unlock_and_upgrade_spec.md)).

**New:**
- A **room** a player creates and friends join; a shared match between up to 3 devices.

| Document | Purpose |
|----------|---------|
| [overall_req.md](../../../../.specs/overall_req.md) | Overall game idea and Mattia's answers |
| `hack_star_godot/docs/architecture.md` | How the Godot game is organised (spec 03) |
| [README](../../../README.md) | How to open, run, test and export the Godot game |

## 1 · Specs

- **S0 — Check with the Godot game:** Before this spec is planned, each statement below is
  checked against the Godot game as built so far (specs 01–13) and the Godot architecture
  (spec 03, `hack_star_godot/docs/architecture.md`); a statement that does not fit — it names
  the Python + Svelte game, a later spec changed the behaviour, or it no longer makes sense —
  is revised with `REQUIREMENTS:` before `PLAN:`.
- **S1 — Create a room:** **Play with friends** on the home screen creates a room with a short
  code (4 letters) and a QR code to join.
- **S2 — Join:** A friend joins by typing the code or scanning the QR code. A room holds the host
  and up to **2 friends**; each sees the others' names and fighters.
- **S3 — Start:** The host starts the match; friends take the place of bots, so the match has
  as many fighters as the host's Settings say (default 4: 1 + 3 bots), with at least one bot.
  The bot level is the host's.
- **S4 — Same match:** Every device shows the same match: the same fighters, positions, shots,
  health, timer and overtime, with each kid controlling their own fighter.
- **S5 — Smooth:** On the same Wi-Fi, a kid's own fighter reacts at once to their controls, and
  the others move smoothly (no jumping) at 30 frames per second or more.
- **S6 — Rewards:** Each kid gets trophies and credits for their own result, saved on their own
  device; hacks work only on the device that entered them.
- **S7 — Leaving:** If a friend leaves or loses the connection, a bot takes their fighter and the
  match goes on; if the host leaves, the match ends as a draw for the others.
- **S8 — Network:** Works for devices on the same Wi-Fi as the server; nothing is sent outside it.
- ~~**S9 — Documentation:** README (how to play together), `docs/architecture.md` (rooms, how the
  match is shared) and the Info vocabulary ("Room") are updated.~~ (replaced for the Godot game
  by S10: it names the documents of the Python + Svelte game)
- **S10 — Documentation (Godot):** `hack_star_godot/README.md` (how to play together),
  `hack_star_godot/docs/architecture.md` (rooms, how the match is shared) and the Info
  vocabulary ("Room") are updated.

### Open questions

- **Q1 (Mattia):** Are friends on **your team** against bots (like Duo/Trio Showdown), or does
  everyone fight everyone? **Default used:** same team against the bots; shots do not hurt
  teammates; the team wins if one of you is the last one standing.
- **Q2 (Mattia / Martin):** Only in the same room/Wi-Fi, or also over the internet from
  different houses? **Default used:** same Wi-Fi (the internet needs the server online and a
  login, which is much more work).
- **Q3 (Martin) — server for rooms (Godot):** Rooms need a server that connects the devices. Does
  the Godot game use the existing FastAPI server (`server/`) for them, or something in Godot?
  This is the open question of the
  [MVP and architecture spec](2026_11_21_03_mvp_and_architecture_spec.md) ("Server for rooms and
  hack codes"); answer it there first. Suggestion: keep the FastAPI server (same rooms and codes
  as the Python game).

<!-- spec-nx:plan -->

---

# Part 2 · Plan

## Closing summary

**Built:** Up to 2 friends can play with one player in a room, each on their own device, on the same Wi-Fi. The home screen has a Play-with-friends button and a Friends screen (create a room, join by code, scan the QR or open `?room=`), then a lobby (code, QR, members, Settings summary, Start). The host's game runs the whole match as the authority: friends' input goes in, snapshots come out and friends see smooth motion; the three form one team against the bots (team result, teammates' shots pass each other), and Play again goes back to the lobby. A bot takes the place of a friend who leaves. It uses the existing Python rooms server unchanged (`git diff --stat -- server` is empty), through a WebSocket transport with a memory transport and a fake server for tests; `tools\test_rooms_e2e.ps1` runs 5 checks against the real server. README, `docs/architecture.md` and the Info texts (**Room**, **Play with friends**) are updated.
**Differs from the plan:** Nothing important. One test-pollution fix was found by the full run (`test_match_team.gd` now frees its placeholder scene). The full `test.ps1` buffers its output, so the Godot command was run with streaming output instead. The manual play-through with a friend on a second tab or device was not done (no second device was available to the agent).
**Files:** `game/room_protocol.gd`, `room_link.gd`, `teams.gd`, `room_match.gd`, `room_host.gd`, `room_snapshot.gd`, `snapshot_buffer.gd`, `room_state.gd`, `match.gd`, `arena_layout.gd`; `scenes/autoload/room_client.gd` with `RoomTransport`, `MemoryTransport`, `WebSocketTransport`, `FakeRoomServer`; `scenes/match_arena.gd`, `RoomHostDriver`, `guest_match.tscn` + `GuestArena`, `scenes/fighter.gd`, `scenes/shot.gd`, `MatchRewards`, `FriendsScreen`, `LobbyScreen`, the home screen and result screen, `tests/e2e/e2e_rooms.gd`, `tools/test_rooms_e2e.ps1`, README, `docs/architecture.md`, and about 20 new test scripts. Left to the author: the play-through with a friend on a second device through `tools\serve_web.ps1`, and the look and feel of the screens.

## 2 · Spec Overview

| Step | Description | Status | Detail |
|------|-------------|--------|--------|
| **1** | Room messages and links | ✅ Done | [→ Step 1](#step-1--room-messages-and-links) |
| **2** | Teams and the team result | ✅ Done | [→ Step 2](#step-2--teams-and-the-team-result) |
| **3** | Starting a room match and the host's rules | ✅ Done | [→ Step 3](#step-3--starting-a-room-match-and-the-hosts-rules) |
| **4** | Snapshots and smooth motion | ✅ Done | [→ Step 4](#step-4--snapshots-and-smooth-motion) |
| **5** | Transport, room state and the room client | ✅ Done | [→ Step 5](#step-5--transport-room-state-and-the-room-client) |
| **6** | The real WebSocket and the real server | ✅ Done | [→ Step 6](#step-6--the-real-websocket-and-the-real-server) |
| **7** | A team in the match arena | ✅ Done | [→ Step 7](#step-7--a-team-in-the-match-arena) |
| **8** | The host's match: input, snapshots and leaving | ✅ Done | [→ Step 8](#step-8--the-hosts-match-input-snapshots-and-leaving) |
| **9** | The friend's match | ✅ Done | [→ Step 9](#step-9--the-friends-match) |
| **10** | Home button and the Friends screen | ✅ Done | [→ Step 10](#step-10--home-button-and-the-friends-screen) |
| **11** | Lobby, start and back to the lobby | ✅ Done | [→ Step 11](#step-11--lobby-start-and-back-to-the-lobby) |
| **12** | Final check, README and architecture | ✅ Done | [→ Step 12](#step-12--final-check-readme-and-architecture) |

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
| D1 | **S0 check done, and the open questions answered with their defaults.** Every statement fits the Godot game as built (specs 01–13): the home screen has no friends button yet (S1); `MatchSettings` has the bot level and 1 to 5 bots with `MIN_BOTS` 1 and the Settings screen chooses them (S3); the match is a physics scene (`MatchArena`: `Fighter` bodies, `Shot` ray casts, `BotBrain`), so only one device can run it and the others must mirror it (S4, S5, D3); trophies and credits are saved per device by `GameState.award_trophies` and `earn_credits` (S6); the QR encoder `QrCode` / `QrImage`, the scanner `QrScanner` and the `?hack=` address are there to copy for `?room=` (S1, S2); `HackServer.base_url()` is the page's own address (S8). **Two things do not fit as they stand and are handled here without changing Part 1:** (a) S1 says the home button "creates a room", but joining must start from the same place, so the home button opens a small Friends screen whose **Create a room** button creates it with one tap and whose code field joins (a `?room=CODE` address skips it and joins at once, D14); (b) the server only knows 10 of the Godot game's 15 fighter ids, D4. **Q1:** friends are on the host's **team** against the bots; shots, blasts and dashes do not hurt teammates; the team wins when only teammates are left and loses when all of them are out (D10). **Q2:** the same Wi-Fi only; the game talks to the address the page came from and nothing else (D19). **Q3:** the existing FastAPI server, unchanged, with no Godot-only endpoint, through `WebSocketPeer` at `/api/rooms` on the page's address (D2, D12). | The plan stage's first check; the defaults of Part 1 are used as stated. |
| D2 | **The server's message protocol (read from `server/src/hack_star_server/rooms.py`; the server stays unchanged).** The server only keeps rooms and passes text messages; it never looks at the match. A client sends JSON text. **First message** of a socket: `{"type":"create","member":M}` (new room, the sender is slot 0 and the host) or `{"type":"join","code":"ABCD","member":M}` (code in any case, the first free slot 1 or 2); anything else gets `{"type":"error","reason":"not-in-room"}`. `M` is `{"fighter","skin","power","hyper"}` (fighter at most 20 characters and known to the server, skin at most 20, power 1 to 22, `hyper` a boolean; `name` only for a created fighter, which this game does not have); a bad `M` gets `bad-member`. The server answers every member of the room with `{"type":"room","code","you":slot,"started":bool,"members":[{"slot","fighter","skin","power","hyper"}]}` on each join and leave. Errors: `no-room`, `full` (3 members), `started` (the host has started the match and not gone back to the lobby), `bad-member`, `too-many-rooms` (100), `too-big` (a message over 64 KB), `bad-message`, `not-in-room`. **Host messages** (slot 0): `start`, `state` (relayed verbatim to the friends, never back to the host; `start` also marks the room started) and `lobby` (marks it not started, relays it, announces `room` again). **Friend messages:** only `input` is passed, and only while the room is started: to the host, with `"slot"` added. **Server to client** also: `{"type":"left","slot"}` to the host when a friend goes, `{"type":"closed"}` to the friends when the host goes (the room is gone). Everything else is dropped. | S1, S2, S7: the plan has to follow what the server really does (the Svelte game's `ui/src/lib/net/room.ts` and `shared.ts` are the model). |
| D3 | **The host is the only simulation.** The host's device runs the whole match as it does today (`MatchArena`: its own fighter, the bots, the shots, the damage, the Supers, the timer, overtime, the result). A friend's device runs only its own fighter's walking (so it reacts at once, S5), sends its position and its fire and Super presses to the host and shows the host's **snapshots**: the other fighters' positions and facing, every fighter's health and meters, the shots in flight, the match state. The friend's own position is the friend's (the host takes it as sent, kept inside the arena, except while that fighter dashes: then the host's position counts and the friend follows it, as the Svelte game does with `AFTER_DASH`); its health, meters and shots are the host's. A friend's shot is created by the host, so it appears about one snapshot (50 ms) after the press; the friend's fighter turns and plays its shoot animation and muzzle flash at once. | S4, S5. One simulation keeps every device the same; the rules, the bots and the hits are not written twice. |
| D4 | **A fighter on the wire, and the five fighters the server does not know.** The server accepts only its own 15 ids (blaze, rocko, turbo, frosty, luna, pixel, coco, sparky, clank, kira, marina, drako, spectra, mecha, zeus). The Godot game has 10 of them and five others (beatbolt, flarekid, echo, magmax, beatbolt2). `RoomProtocol.member_for` sends a known id as it is, and for an unknown id sends the stand-in `blaze` as `fighter` and the real `"<fighter>:<skin>"` as `skin` (at most 20 characters: the longest is checked in a test); `RoomProtocol.member_from_wire` turns it back (a skin containing `:` names the real fighter and skin; anything unknown becomes Blaze with the Default skin). The kind of fighter (`FighterTypes.of_fighter`) and its stats are worked out on each device from the id and the power, so no type is sent. Rooms of the Godot game and of the Svelte game are not meant to mix (D5); a change of the server to accept the Godot ids later only changes `member_for`. | The server stays unchanged (hint, Q3) and the kids' favourite fighters (Flarekid, Echo, MagMax, Beatbolt) must work in a room. |
| D5 | **Versioned messages.** The host's `start` and `state` carry `"v":1` (`RoomProtocol.VERSION`). A friend that gets another version, or a `start` that does not decode, shows "This room is from another version of the game" and leaves the room. The Svelte game's room messages have the same names but other contents (it has no `v`), so a Svelte device in a Godot room (or the other way round) fails at once and clearly instead of showing garbage. | S4; cheap safety for a protocol that the server does not check. |
| D6 | **The start message and how many fighters.** `{"type":"start","v":1,"world":"canyon","settings":{"match_seconds","overtime_seconds","overtime_removes_cover","countdown_seconds","time_up_result","bot_level","supers_per_hypercharge"},"fighters":[{"fighter","skin","power","hyper","slot"?}, …]}`. `fighters` lists the people first (slot 0, then 1, 2: the host's index is 0) and then the bots, which have no `slot`; the bots' ids are a shuffle of the fighters nobody plays (repeated if short), their power is the host's `bot_power`. The number of fighters is `RoomMatch.fighter_count(bot_count, people) = max(bot_count + 1, people + 1)`: with the Settings' 3 bots and 3 people that is 4 fighters (3 + 1 bot); with 1 bot and 3 people also 4; always at least one bot (S3). The bot level is the host's and is read on the host only (bots are driven there); the friends get `bot_level` only to show it. `world` is the host's `GameState.world` (the layout must be the same everywhere); a friend sets its own `GameState.world` to it for the match (not saved; the Home world button shows it afterwards). The friends' own match settings are never changed: they use a separate `MatchSettings` built from `settings` (`RoomMatch.settings_from`). | S3, S4; the Svelte `startInfo` is the model. |
| D7 | **The snapshot** the host sends every `SEND_EVERY` = 0.05 s (20 per second) and once more at the end: `{"type":"state","v":1,"seq":n,"m":{"phase","elapsed","overtime","result","place","alive":[0 or 1 …]},"f":[[x,z,facing,health,out,charge,hyper_charge,hyper_left,dash], …],"s":[[id,owner,x,z,dx,dz,speed,range,size,travelled], …]}`. `m` is `Match.view_state()` (D15); `f` has one row per fighter in `start.fighters` order (position on the ground, `rotation.y`, whole health, 0 or 1 for out and dash, the Super meter, the Hypercharge meter, the Hypercharge seconds left); `s` has one row per shot in flight (`Shot.net_id`, the owner's index, position, direction, `speed`, `max_range`, `size_scale`, distance already flown). Numbers are rounded to 2 decimals (the meters to 3). Nothing else is sent: a hit is seen as a lower health (flash and damage number), a knock-out as `out`, a shot as a new `id` (the owner plays its shoot animation and flash), the cover going as `m` (D15). Worst case (9 fighters, 64 shots) is a few KB, far under the server's 64 KB. A friend ignores a snapshot with a lower `seq`. | S4, S5; small, derived from the state, and nothing to keep in step (no event list). |
| D8 | **The friend's messages**, all `{"type":"input", …}` (the server adds `slot`): `x`, `z`, `facing` every 0.05 s while the fight is on and the fighter is not out; `fire:[dx,dz]` and `super:[dx,dz]` at the press, as ground directions (not screen directions); `quit:true` when the friend leaves the match. The host checks that every number is finite, keeps the position inside `ArenaLayout.bounds()`, and lets `fire_from` and `use_super` decide (the cool-down, a full meter, a dash in progress) so a friend cannot fire faster than the rules. A friend does not check anything beyond its own cool-down (`Combat.can_fire`) to avoid sending presses that cannot work. | S4, S5, S7. |
| D9 | **Smooth motion** (S5). A friend never draws a snapshot at once: `SnapshotBuffer` keeps the last 8 and draws every other fighter and shot at `now − DELAY_SECONDS` (0.1 s, two snapshots), linearly between the two around that time (the facing by `lerp_angle`), and past the newest for at most `MAX_EXTRAPOLATE_SECONDS` (0.25 s) along the last movement (shots along their direction and `speed`), then holds. It is pure and is tested with a 20 per second source drawn at 60 frames per second (no step is more than 1.3 times the speed times the frame time, and none is zero in the middle of a movement). The friend's own fighter is the real `Fighter` of the scene and is not moved by snapshots except while it dashes. The game already runs at 60 frames per second; nothing here makes a frame slower than that (no per-frame allocation in the buffer except small dictionaries). | S5: "no jumping at 30 frames per second or more" on the same Wi-Fi. |
| D10 | **Teams (Q1).** `Teams` (`game/teams.gd`): the people are team 0 (indices 0 to `humans − 1`), every bot is its own team (its index), so the bots still fight each other when the Settings say so. `Match.new(settings, count, humans = 1)` keeps its behaviour for 1 human: with more, the result is the team's (a defeat when every person is out, with the place `enemies left + 1`; a victory when no bot is left; the draw and the timer as now). A bot that takes a friend's place stays on the team and fights the enemy bots. `Fighter.team` (−1 for none) and `Shot.team` make a shot fly through a teammate (the ray adds the body to its exclude list and goes on: no damage, no `hit_target`, no end), `Shot._blast` and `Fighter._dash_hurt_touched` skip teammates, and the bots' targets come from `Teams.opponents`. The people start along the camera side: `ArenaLayout.team_starts(humans)` puts the bottom-most start points first (as the Svelte `teamArena`). | S4 and Q1; the same rules for the host's own and a friend's fighter, tested without a scene. |
| D11 | **Where the rules live** (pure scripts in `game/`, each with its test): `RoomProtocol` (messages, members, errors), `RoomLink` (code, link, socket address), `Teams`, `RoomMatch` (the start plan and the friend's checks), `RoomHost` (what the host does with a friend's message), `RoomSnapshot` (the snapshot's encode and decode), `SnapshotBuffer` (the smooth motion), `RoomState` (what the lobby shows: code, slot, members, error), `RoomTransport` and `MemoryTransport`. The scenes only wire them: `WebSocketTransport`, the autoload `RoomClient`, `RoomHostDriver`, `GuestArena`, the screens. `GameState` is at gdlint's limit of 20 public methods and gets **none**: the room lives in `RoomClient`, and the rewards go through the existing `award_trophies` and `earn_credits` from a new static helper `MatchRewards` (`scenes/match_rewards.gd`). | gdscript guideline: rules without scene access; `GameState` limit. |
| D12 | **The transport.** `RoomTransport` (`RefCounted`) is the small interface the room needs: `open(url)`, `send_text(text)`, `poll()`, `take_messages()` (the texts received since the last call), `state()` (`CONNECTING`, `OPEN`, `CLOSED`) and `close()`. `WebSocketTransport` (`scenes/web_socket_transport.gd`) is the production one on `WebSocketPeer` (`connect_to_url`, `send_text` because the server reads text only, `get_packet().get_string_from_utf8()`); `MemoryTransport` (`game/memory_transport.gd`, `MemoryTransport.pair()`) is a pair of linked in-memory ends for tests. The autoload `RoomClient` (`scenes/autoload/room_client.gd`, no `class_name`, like `HackServer`) owns the transport made by `transport_factory` (a Callable a test replaces), polls it each frame, parses with `RoomProtocol.parse`, keeps a `RoomState`, and has the signals `room_changed`, `message_received(message)` and `ended(reason)`, the calls `create_room(member)`, `join_room(code, member)`, `send(message)` and `leave()`, and the plain variables `role`, `start_info` and `start_room` that cross from screen to screen. The URL is `RoomLink.socket_url(HackServer.base_url())`: `ws(s)://` + the page's address + `/rooms`. | The hint's design: testable without a network; same address as the HTTP calls (D3 of the architecture's *Server* section). |
| D13 | **Tests without a server, and one with.** The default suite never needs a server or a network. `tests/support/fake_room_server.gd` (`FakeRoomServer`) is a GDScript model of `rooms.py` on `MemoryTransport` ends (create, join, full, no-room, started, `start` / `state` / `lobby` relayed to the friends, `input` to the host with the slot, `left`, `closed`, the member checks), so a test can run a host and two friends. To be sure the model is right, Step 6 adds **end-to-end tests against the real Python server** in `tests/e2e/e2e_rooms.gd` (a file prefix the default run does not pick up: `tools/test.ps1` runs `test_*` only) run by `tools/test_rooms_e2e.ps1`, which starts `uvicorn hack_star_server.app:app` on port 18180 with `uv` from the `server/` folder (not the game's 8180, so a server in use is not disturbed), waits for `/api/health`, runs Godot with `-gdir=res://tests/e2e -gprefix=e2e_`, and stops the server by its process id. It takes a few seconds, needs `uv` and the server's packages, and says so and exits with 1 when `uv` is missing. The same scenario as the fake server's test runs through the real `WebSocketPeer`. | S1, S2, S7; the fast model for every run, the real server to prove the model. |
| D14 | **Screens.** New: `friends.tscn` / `friends_screen.gd` (**Create a room**; a code field of 4 letters, **Join** and **Scan** with `QrScanner`; a message line with the server's errors in words; Back goes home), `lobby.tscn` / `lobby.gd` (the room code in big letters, the QR code of `RoomLink.link(QrPage.game_address(), code)` drawn with `QrImage.texture_for`, the members with their fighter picture, fighter name and power, the Settings summary and the number of fighters ("4 fighters: you, 2 friends and 1 bot"), **Start** for the host, "Waiting for the host to start…" for a friend, Back leaves), `guest_match.tscn` / `guest_arena.gd` (D9, the friend's match: it inherits `match.tscn` for the HUD nodes and replaces the root script by `GuestArena`, which extends `Arena`, not `MatchArena`, so none of the match flow runs). `Screens` gets `FRIENDS`, `LOBBY` and `GUEST`. The home button **Play with friends** (`FriendsButton` in `MoreRow`, the `fighters` icon) opens the Friends screen. The web game opened with `?room=CODE` reads it once in `RoomClient._ready` (the way `GameState` reads `?hack=`: `RoomLink.code_from_address`, then the address is cleaned with `history.replaceState`), keeps it in `RoomClient.start_room`, and Home goes to the Friends screen, which joins at once. The host chooses the bot level and number in the **Settings** screen **before** opening the room; the lobby shows them (read only). | S1, S2, S3; a second settings editor in the lobby would copy the Settings screen for no gain, and Back from Settings goes home (every Back goes home, architecture *Screens*). |
| D15 | **A friend shows the host's `Match`.** `Match` gets `view_state()` (`{phase, elapsed, overtime, result, place, alive}` as plain values) and `restore(state)` (checks the values and takes them). A friend keeps its own `Match` built from the start settings and calls `restore` with each snapshot's `m`, so the countdown text, "FIGHT!", the timer, the red timer, the "OVERTIME!" banner, "Fighters left" and `cover_gone()` are **the same functions** as on the host, not a second copy. `Arena.break_cover` (with `_cover_broken` and the `_exit_tree` that gives the layout back) moves from `MatchArena` to `Arena` so the friend's arena can call it when `cover_gone()` first becomes true (a friend's world has the same colliders, so shots and walking agree). | S4: same fighters, shots, health, timer and overtime on every device, without writing the match's texts twice. |
| D16 | **Results and rewards per device.** The match's end is the host's: `Match.result` and `place` for the team, sent in `m`. Every device then gives its own player's fighter the rewards, with its own settings and its own save: `MatchRewards.give(…)` (extracted from `MatchArena._store_result_when_over`; same numbers) calls `GameState.award_trophies(fighter, result)` and `GameState.earn_credits(Economy.credits_for(result, settings))` and fills `GameState.last_result` with the keys it has today plus `team_size` (people in the match) and `room` (true). Trophies and credits are never sent over the network and a friend's win never changes the host's save. The result screen shows "Your team is the last one standing!" or "Your team finished 2nd" when `team_size` is above 1, and its **Play again** goes to the lobby when `room` is true (the host sends `lobby`; the friends wait there) instead of a new match. A friend knocked out stays in the match and watches (its fighter is out, the camera stays) until the end. | S6; the same rules as a single-player match, applied where each kid's progress lives. |
| D17 | **Leaving and losing the connection (S7).** A friend leaves with Back: it sends `quit`, then closes; the server tells the host (`left`), and on `quit` or `left` the host's `RoomHost` gives a `takeover` command: the fighter keeps its place, health and meter and a `BotBrain` (at the host's level) plays it on the team. A friend whose connection drops is the same to the host (`left`). If **all** friends go the host plays on against the bots. If the **host** leaves (Back, or the connection drops), `RoomHostDriver` sends one last snapshot with the result TIME_UP (a draw) before it closes, and a friend that gets `closed` or a lost connection before the match is over shows a draw (`Match.Result.TIME_UP` with `place` 0), gets the draw's trophies and credits as usual, and goes to the result screen. A friend who leaves early gets no reward (it left; nothing is stored, the game goes home). A friend that loses its own connection sees the draw too (the match it cannot follow is over for it). | S7 as written; the Svelte `takeOver` and `stop` are the model. |
| D18 | **Hacks stay on their device (S6).** Hack codes, credits and the unlocked fighters are never sent. The only thing a hack changes in a shared match is what the Svelte game also shared: the HYPERCHARGE hack on a friend's device (`hyper` in its member) makes the host give **that friend's fighter** `meter.always_hyper` and the hack's `gain` (`Hacks.super_charge_gain`); it does nothing for anyone else. Power 22 counts in the member's `power` (the level that counts, `GameState.power_of`), so a friend's stats are what that kid would have in a match alone. | S6. |
| D19 | **Network and the Wi-Fi (S8).** The game opens exactly one connection for a room: `ws://` or `wss://` to the address the page came from (`HackServer.base_url()`), and the desktop's `127.0.0.1:8180` outside the web. No other address is contacted, nothing is sent to a third party, no account, no analytics; the QR code holds the game's own address (`QrPage.game_address()`, the page's address in the web export) and the code. A test checks that `RoomLink.socket_url` and `RoomLink.link` contain only the given address. The README says: open the game at the Wi-Fi address of the computer that runs the server (not `localhost`, which the friends cannot reach), and that a room needs the server running on that computer. Devices on other networks cannot join (Q2). | S8. |
| D20 | **New visible text is English in the scene** (spec 15 adds the languages): the Friends and Lobby screens, the errors (`RoomProtocol.error_text`), the home button and the result lines. The Info vocabulary gets **Room** and `ControlsHelp.how_to_play()` a **Play with friends** section in the last Step. The friend's start-up needs no new art: the lobby uses the existing `FighterPictures` and `IconChip`, the QR drawing and the existing icons (`fighters`, `check`, `close`, `play`). | `architecture.md` *Languages*; S10. |
| D21 | **What is not sent: created fighters' names.** The server's `name` is only for a created fighter (the Fighter Studio of spec 17 does not exist in the Godot game yet); this spec sends none. A friend's fighter is shown by its fighter name from the catalogue. | Nothing to send; deferred to spec 17. |

---

## Step 1 — Room messages and links

### Goal
The messages the server understands, a fighter on the wire, the 4-letter code and the join link exist as pure rules with tests (S1, S2, S8).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/room_protocol.gd` (`RoomProtocol`, D2, D4, D5): the constants (`CODE_LENGTH` 4, `LETTERS` without I and O, `MAX_FRIENDS` 2, `MAX_MEMBERS` 3, `MAX_MESSAGE` 65536, `VERSION` 1, `SERVER_FIGHTERS`, `STAND_IN` "blaze"); the builders `create(member)`, `join(code, member)`, `start(info)`, `lobby()`, `input(…)` (the four forms of D8: position, fire, super, quit); `parse(text)` (a dictionary with a text `type`, else empty: broken JSON, a list, a number, no type, a text over `MAX_MESSAGE`); `whole(value, fallback)` (JSON numbers arrive as floats); `member_for(fighter_id, skin_id, power, hyper)` and `member_from_wire(seat)` (D4: the stand-in and back, power 1 to 22, an unknown skin is Default); `error_text(reason)` for every reason `rooms.py` can send plus `disconnected` and `closed` ("No room with that code", "The room is full", "The match has already started", …).
- [x] `game/room_link.gd` (`RoomLink`, D14, D19): `normalize(text)` (a typed code, a plain code or a link with `?room=CODE`: upper case, letters only, at most 4), `is_complete(code)`, `link(address, code)` (`address?room=CODE`), `code_from_address(address)` (empty without `?room=`, like `Hacks.code_from_address`), `socket_url(base_url)` (`http://x/api` → `ws://x/api/rooms`, `https://` → `wss://`).
- [x] `tests/test_room_protocol.gd`: every builder's JSON round trip (whole numbers survive as floats), `parse` of garbage and of a message with no type, the member for **each of the Godot game's 15 fighters and each of their skins** (the 10 known ids as they are, the five others as stand-in plus `"<id>:<skin>"`, at most 20 characters, back to the same fighter and skin), a power of 0 or 23 is refused or clamped as the test states, an unknown id or skin comes back as Blaze Default, `error_text` has a text for every reason in the list of D2; if `server/src/hack_star_server/rooms.py` can be read from the project folder, its `CODE_LENGTH`, `MAX_MEMBERS`, `MAX_MESSAGE` and `LETTERS` equal the constants here (the test is pending when the file is not there).
- [x] `tests/test_room_link.gd`: typed codes in any case and with spaces, `?room=` links with other parameters and a `#` part, a scanned plain code, too short and too long, the link round trip, `socket_url` for http and https, with and without a port, and that the result and `link` contain the given host and no other address (S8).
- [x] Check: `hack_star_godot\tools\test.ps1 -Select room_protocol`, `-Select room_link` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-29 12:16
**Done (2026-11-27 · ~5 min · Claude Sonnet 5.5)** — `RoomProtocol` (builders `create`, `join`, `start`, `lobby`, `input_move`, `input_fire`, `input_super`, `input_quit`; `parse`, `whole`, `member_for`, `member_from_wire`, `error_text`; a `version` reason added for D5) and `RoomLink` with 24 tests (the constants and the 15 server ids are compared with `rooms.py` and `fighters.py` when they are next to the project; power outside 1 to 22 is clamped). `test.ps1 -Select room_` 24/24 passed · `lint.ps1` OK · 3.05 M · CHF 0.68
<!-- On completion, append the Done line. -->

---

## Step 2 — Teams and the team result

### Goal
Friends are on one team: the rules for who is whose enemy, the team's victory and defeat, the people's start points, and a `Match` that can be copied from the host's state exist as pure rules (S4; Q1 of D1).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/teams.gd` (`Teams`, D10): `team_of(index, humans)`, `same_team(a, b, humans)`, `opponents(index, humans, alive, bots_fight_each_other)` (the live indices fighter `index` may attack: nobody of its own team, other bots only when `bots_fight_each_other`, never itself; with `humans` 1 it gives what `MatchArena._opponents_of` gives today), `enemies_left(alive, humans)`.
- [x] `Match._init(settings, fighter_count, humans = 1)` and the team result of D10 in `knock_out` (`humans` is public; for 1 human nothing changes); `Match.view_state()` and `Match.restore(state)` (D15: values checked and clamped, an index list of the wrong length ignored).
- [x] `ArenaLayout.team_starts(humans)` (the active layout's start points reordered so the first `humans` are the bottom-most, ties by the smaller distance from the middle; for 1 human the first is `start()` as now).
- [x] `tests/test_teams.gd`: team of each index for 1 to 3 humans, `opponents` for a person, a bot with and without `bots_fight_each_other`, a friend's replacement bot, a knocked-out fighter left out, equal to the old rule for 1 human; `tests/test_match_teams.gd`: 3 people and 1 bot — the match goes on while one person is left, a defeat when all 3 are out (place 2 with one bot left), a victory when the bot is out, the time-up draw, 1 human unchanged (existing `test_match.gd` passes untouched); `restore(view_state())` gives the same `countdown_text`, `timer_text`, `overtime_banner_text`, `fighters_left` and `cover_gone` at times in the countdown, "FIGHT!", the fight, overtime and the end; `tests/test_arena_layout.gd` (or `test_world_layouts.gd`) gets `team_starts` for both worlds: the first `humans` points are the bottom-most and all points are still used once.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select teams`, `-Select match_teams`, `-Select match` (the old match tests, untouched), `-Select arena_layout`, `-Select world_layouts` and `hack_star_godot\tools\lint.ps1` pass (not the broad `-Select screen`).

### Notes
Started: 2026-11-29 12:20
`ArenaLayout.team_starts(1)` returns the starts as they are (so `start()` stays first); in Glimmer Isles the point `(6.5, 10.0)` is lower than `start()` `(0, 9.5)`, so only 2 or more people reorder. `Match._init`'s third parameter is named `people` (a parameter `humans` would hide the public variable). `MatchArena._opponents_of` is not wired to `Teams` yet (Step 7). Tests are layout/state tests (headless). Not run: the broad `-Select match`; the match tests were run by file (`test_match.gd`, `test_match_overtime.gd`, `test_match_arena.gd`).
**Done (2026-11-27 · ~6 min · Claude Sonnet 5.5)** — `Teams`, `Match` with `humans`, the team result, `view_state` / `restore`, and `ArenaLayout.team_starts`, with 19 new tests + 2 in `test_world_layouts.gd`. `test.ps1 -Select teams` 19/19 · `test_match.gd` 10/10 · `test_match_overtime.gd` 12/12 · `test_match_arena.gd` 10/10 · `arena_layout` 8/8 · `world_layouts` 10/10 · `lint.ps1` OK · 1.54 M · CHF 0.42

---

## Step 3 — Starting a room match and the host's rules

### Goal
The start message with the right number of fighters, its checks on a friend's device, and what the host does with a friend's message exist as pure rules (S3, S4, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/room_match.gd` (`RoomMatch`, D6): `fighter_count(bot_count, people)`; `plan_start(settings, members, world, fighter_ids, rng)` making the `start` message (people sorted by slot, the bots' ids a seeded shuffle of the fighters nobody plays, repeated when short, `bot_power` for the bots, `hyper` false for bots); `humans_of(start)`, `index_of_slot(start, slot)`, `is_valid(start)` (version, a known world and fighters, 2 to 9 fighters, people first, at least one bot, at most 3 people, slots distinct), `settings_from(start)` (a new `MatchSettings`, not the player's).
- [x] `game/room_host.gd` (`RoomHost`, D8, D17): made from a start message; `receive(message, now)` returns the commands for the scene as dictionaries — `{kind: "move", index, x, z, facing}`, `{kind: "fire", index, aim}`, `{kind: "super", index, aim}`, `{kind: "takeover", index}` — for `input` and `left` messages: unknown or bot slot, non-finite numbers and a fighter already taken over give nothing, positions are kept in `ArenaLayout.bounds()`, `quit` and `left` give one `takeover`; `is_remote(index)` (true until the takeover); `AFTER_DASH_SECONDS` 0.3 and `wants_position(index, dashing, now)` (false while the fighter dashes and for 0.3 s after, so the friend's old position does not pull it back).
- [x] `tests/test_room_start.gd`: counts for 1 to 5 bots and 1 to 3 people (3 bots and 3 people is 4 fighters, 1 bot and 3 people is 4, 5 bots and 1 person is 6), at least one bot always, no duplicate fighter among the bots while the pool lasts, same seed same plan, power and hyper of each person, `is_valid` accepts what `plan_start` makes and refuses a wrong version, an unknown world or fighter, no bot, a bot before a person, too many fighters, `settings_from` copies the host's numbers and leaves the player's `GameState.match_settings` alone; `tests/test_room_host.gd`: a move, a fire and a super of friend 1 and friend 2 go to their own indices, the host's slot and bot slots are ignored, a message with `NaN` or a text is ignored, a position outside the arena is brought inside, `quit` and `left` give one takeover and later input of that slot gives nothing, `wants_position` around a dash.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select room_start`, `-Select room_host`, `-Select match_settings` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-29 12:24
`plan_start` returns the whole message (`RoomProtocol.start` adds `type` and `v`), so `is_valid` accepts it as it is; a friend's `is_valid` also needs the first person in slot 0 (the host) and slots growing from there. `RoomHost.receive` takes a move only with `x` and `z` (a missing `facing` is 0), ignores a fire or super with no direction, and keeps the `now` argument unused (reserved; the dash timing is in `wants_position`). Fighter count: `bot_count` 4 with 2 people is 5 fighters, so 3 bots (`settings_from` sets `bot_count` to fighters less people). Tests are pure state tests (headless).
**Done (2026-11-29 · ~4 min · Claude Sonnet 5.5)** — `RoomMatch` (`fighter_count`, `plan_start`, `humans_of`, `index_of_slot`, `is_valid`, `settings_from`) and `RoomHost` (`receive`, `is_remote`, `wants_position`) with 20 tests. `test.ps1 -Select room_start` 13/13 · `room_host` 7/7 · `match_settings` 11/11 · `lint.ps1` OK · 1.38 M · CHF 0.43

---

## Step 4 — Snapshots and smooth motion

### Goal
The host's state becomes a small message and back, and a friend can draw other fighters and shots smoothly from snapshots 50 ms apart (S4, S5).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/room_snapshot.gd` (`RoomSnapshot`, D7): `encode(view)` (from plain dictionaries: the `Match.view_state()`, one dictionary per fighter and per shot; numbers rounded as D7; the message is the `state` of D7 with `v` and `seq`); `decode(message, fighter_count)` (an empty dictionary for a wrong version, a missing part, a row of the wrong length, a count of rows other than `fighter_count`, a number that is not finite, a negative health, more than `MAX_SHOTS` 64 shots; otherwise the same dictionaries back with ints for the whole numbers); `MAX_SHOTS`.
- [x] `game/snapshot_buffer.gd` (`SnapshotBuffer`, D9): `DELAY_SECONDS` 0.1, `MAX_EXTRAPOLATE_SECONDS` 0.25, `push(snapshot, now)` (a lower `seq` is dropped; only the 8 newest are kept), `sample(now)` returning the smoothed `{fighters: [{x, z, facing}], shots: [{id, x, z}]}` and the newest snapshot's health, meters, flags and `m` (they are not smoothed); `latest()`, `is_empty()`.
- [x] `tests/test_room_snapshot.gd`: a round trip of a match view with 4 fighters and 3 shots, the rounding, every kind of broken message gives empty, the biggest legal message (9 fighters, 64 shots) is under 8 KB (far under `RoomProtocol.MAX_MESSAGE`); `tests/test_snapshot_buffer.gd`: with snapshots at 20 per second of a fighter walking 5 m/s drawn at 60 frames per second, every step is between 0 and 1.3 times speed × frame time after the first two snapshots (no jump, no stop in the middle of a walk); a turn from 3.0 to −3.0 radians goes the short way; a late snapshot makes the fighter coast for at most 0.25 s and then stand; an old `seq` is ignored; a shot is extrapolated along its direction between snapshots and disappears when its id is not in the newest one; the health and meters are the newest snapshot's.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select room_snapshot`, `-Select snapshot_buffer` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-29 12:28
A snapshot as a dictionary is `{seq, m, fighters, shots}` (fighter `{x, z, facing, health, out, charge, hyper_charge, hyper_left, dash}` with `out` / `dash` as booleans, shot `{id, owner, x, z, dx, dz, speed, range, size, travelled}`); `encode` takes it, `decode` gives it back. `SnapshotBuffer` times snapshots by their arrival time (`push(snapshot, now)`); a snapshot with the same `seq` as the newest is dropped too. `sample` returns the newest snapshot's dictionaries with `x`, `z`, `facing` (fighters) and `x`, `z` (shots) smoothed. A shot is placed from the newest snapshot along its direction (`travelled` keeps it from starting behind its muzzle, `range` from flying past its end), so it vanishes as soon as the newest snapshot no longer has it (up to 0.1 s early; as the Step says). Largest message (9 fighters, 64 shots) is under 8 KB. Tests are pure state tests (headless).
**Done (2026-11-29 · ~3 min · Claude Sonnet 5.5)** — `RoomSnapshot` (`encode`, `decode`, `MAX_SHOTS`) and `SnapshotBuffer` (`push`, `sample`, `latest`, `is_empty`) with 17 tests. `test.ps1 -Select room_snapshot` 5/5 · `snapshot_buffer` 12/12 · `lint.ps1` OK · 1.40 M · CHF 0.45

---

## Step 5 — Transport, room state and the room client

### Goal
A device can create or join a room and exchange messages through a transport that is a fake in tests, with the room's state kept by a pure rule (S1, S2, S7, S8).

### Tasks
- [x] Record the start time in Notes below.
- [x] `game/room_transport.gd` (`RoomTransport`, D12): the interface with the states `CONNECTING`, `OPEN`, `CLOSED` and the functions of D12 (the base class does nothing; `send_text` while not `OPEN` is dropped); `game/memory_transport.gd` (`MemoryTransport.pair()`: two ends, what one sends the other takes; `close()` on one end makes the other `CLOSED`).
- [x] `game/room_state.gd` (`RoomState`, D11): `status` (`IDLE`, `CONNECTING`, `IN_ROOM`, `FAILED`, `CLOSED`), `code`, `slot`, `started`, `members` (each through `RoomProtocol.member_from_wire`), `error` (the server's reason or `disconnected` / `closed`); `apply(message)` for `room`, `error` and `closed` (anything else is ignored); `is_host()`, `friend_count()`, `people()`.
- [x] `scenes/autoload/room_client.gd` (autoload `RoomClient`, no `class_name`, D12) registered in `project.godot` after `HackServer`: `transport_factory`, `state`, `role` (`NONE`, `HOST`, `FRIEND`), `start_info`, `start_room`, the signals and calls of D12; `create_room` / `join_room` open the transport and send the first message when it is `OPEN`; `_process` polls and routes the messages (`room` and `error` and `closed` into `state` then `room_changed`; `left`, `start`, `state`, `lobby`, `input` as `message_received`); a transport that closes (or never opens) ends the room with `disconnected`; `leave()` closes and resets. Nothing is added to `GameState`.
- [x] `tests/support/fake_room_server.gd` (`FakeRoomServer`, D13): the model of `rooms.py` on `MemoryTransport` ends, with the same codes (4 letters from `RoomProtocol.LETTERS`), limits (3 members, 100 rooms), checks (`bad-member`, `not-in-room`, `too-big`, `bad-message`) and relays; `connect_client()` returns the client end.
- [x] `tests/test_room_state.gd`, `tests/test_room_transport.gd` and `tests/test_room_client.gd` (the client tests make `RoomClient` instances from the script with `transport_factory` pointing at the fake server, not the autoload): create gives a 4-letter code and the host's slot 0; a friend joins by the code in any case and both see both members and their fighters (S2); the third and the fourth device: the third joins (2 friends), the fourth gets `full`; a wrong code `no-room`; a room that has started gives `started` and `lobby` opens it again; `start` and `state` reach the friends and not the host; a friend's `input` reaches the host with its slot only while started; a friend leaving gives the host `left` and the others a new `room`; the host leaving gives the friends `closed`; `leave()` ends the room and a later room works; a transport that never opens gives `disconnected`; broken messages from the server are ignored; the transport's URL is `RoomLink.socket_url(HackServer.base_url())`.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select room_state`, `-Select room_transport`, `-Select room_client` and `hack_star_godot\tools\lint.ps1` pass; the game still starts (`-Select home` passes: the new autoload loads).

### Notes
Started: 2026-11-29 12:32
`RoomClient.poll(delta)` is the public frame step (`_process` calls it; tests call it directly); the first message is sent at the first `poll` once the transport is `OPEN`; the connection may stay `CONNECTING` for 8 s (`CONNECT_TIMEOUT_SECONDS`), then the room ends with `disconnected`. Without a `transport_factory` the base transport is used (never opens: `disconnected`); the real `WebSocketTransport` becomes the default in Step 6. `RoomState.apply` returns whether the message changed the state (so a broken `room` message emits nothing); `begin_connecting()` and `lose_connection()` are the two helpers the client needs. An `error` while in a room (e.g. `too-big`) keeps the room and only sets `error`. `MemoryTransport.pair(connecting)` and `finish_opening()` let a test open the connection late; its ends hold each other weakly. `FakeRoomServer.poll()` must be called between the clients' polls (the tests' `_pump`). GUT prints an exit-time "ObjectDB instances were leaked" warning for scripts that use `MemoryTransport` (script classes held by typed arrays at exit, no test object); exit code 0. Not run: the broad `-Select screen`/`match` and the full suite (not the last Step).
**Done (2026-11-27 · ~8 min · Claude Sonnet 5.5)** — `RoomTransport`, `MemoryTransport`, `RoomState`, the `RoomClient` autoload (registered after `HackServer`), `FakeRoomServer` and 35 tests (6 transport, 11 state, 18 client). `test.ps1 -Select room_` 84/84 (the five earlier room scripts included) · `-Select home` 24/24 (the autoload loads) · `lint.ps1` OK · 3.64 M · CHF 0.92

---

## Step 6 — The real WebSocket and the real server

### Goal
The game talks to the real server through `WebSocketPeer`, the address `?room=CODE` is read in the web export, and the fake server of Step 5 is proved right against the real Python server (S1, S2, S7, S8).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/web_socket_transport.gd` (`WebSocketTransport`, `extends RoomTransport`, D12): `open(url)` with `WebSocketPeer.connect_to_url`, `poll()` calls `peer.poll()` and collects every available packet as text, `state()` from `get_ready_state()`, `send_text`, `close()`; a failed open is `CLOSED`. It is the default of `RoomClient.transport_factory`.
- [x] `RoomClient._ready` in the web export: reads `?room=` (D14: `JavaScriptBridge.eval("location.href")`, `RoomLink.code_from_address`) into `start_room` and removes the parameter from the address with `history.replaceState`, the way `GameState._take_start_code` does for `?hack=`; outside the web nothing happens. `tests/test_room_client.gd` gets the cases that can run headless (`start_room` is empty outside the web).
- [x] `tests/e2e/e2e_rooms.gd` (D13): through two or three real `RoomClient`s with `WebSocketTransport` against the server at `OS.get_environment("HACK_STAR_E2E_URL")` (the test is pending when it is not set): the same scenario as `test_room_client.gd` — create and join, the fourth device `full`, `no-room`, `bad-member` for a power of 23, `start` then `state` to the friends, a friend's `input` to the host with its slot, `lobby` opens the room again, a friend leaves (`left`), the host leaves (`closed`) — and a `start`, a `state` of 9 fighters and 64 shots and a friend's input are relayed unchanged (so the snapshot size of Step 4 passes through the server).
- [x] `tools/test_rooms_e2e.ps1` (D13; PowerShell 5.1, comment-based help like the other tools): checks `uv` (a clear message and exit 1 when missing), starts `uv run uvicorn hack_star_server.app:app --port 18180` in the `server/` folder, waits for `http://127.0.0.1:18180/api/health` (up to 30 s), sets `HACK_STAR_E2E_URL=ws://127.0.0.1:18180/api/rooms`, runs the Godot tests of `tests/e2e` (`-gdir=res://tests/e2e -gprefix=e2e_`, the same way `tools/test.ps1` runs GUT), and always stops the server by its process id in `finally`. It is **not** called by `tools/test.ps1`, `tools/lint.ps1` or `tools/export_web.ps1`; the README (Step 12) says how and when to run it.
- [x] Check: `hack_star_godot\tools\test_rooms_e2e.ps1` passes (run it once; say in the Notes how long it took and that `uv run pytest` in `server/` still passes with the server unchanged), `hack_star_godot\tools\test.ps1 -Select room_client` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-29 12:41
`WebSocketTransport` sets 256 KB buffers (the peer's 64 KB default is below the server's limit) and treats `CLOSING` as `CLOSED`; `RoomClient.transport_factory` now defaults to it. `?room=` is read only in the web export (not testable headless: the test checks `start_room` stays empty and the default factory makes a `WebSocketTransport`). The e2e test points the real transport at `HACK_STAR_E2E_URL` through a small `E2eTransport` subclass (the client's own URL is the page's address); without the variable every e2e test is pending. The e2e is five tests (create/join/full/no-room, bad-member, start/state/input/lobby with `started`, friend leaving then host leaving, a 9-fighter 64-shot `state` relayed unchanged); one real-server difference from my first draft: `full` is checked before `started` (the fake server does the same). `tools\test_rooms_e2e.ps1` stops `uv` and its child processes by process id (`uv run` starts the Python server as a child); its logs are `build\e2e_server.log` and `build\e2e_server_error.log`. `test_rooms_e2e.ps1` ran in about 14 s with the real server (5/5 passed); `uv run pytest` in `server/` 45 passed, server unchanged. The e2e is not in `tools\test.ps1` (84 `room_` tests as before); `test_room_client.gd` is at gdlint's 20 public methods (two tests merged). Not run: the broad `-Select screen`/`match` and the full suite (not the last Step).
**Done (2026-11-27 · ~6 min · Claude Sonnet 5.5)** — `WebSocketTransport` (default of `RoomClient`), `?room=` in the web export, `tests/e2e/e2e_rooms.gd` and `tools/test_rooms_e2e.ps1`. `test_rooms_e2e.ps1` 5/5 against the real server · `test.ps1 -Select room_` 84/84 · `-Select home` 24/24 · `lint.ps1` OK · 3.13 M · CHF 0.67
---

## Step 7 — A team in the match arena

### Goal
The match arena can hold a team of people and bots: teammates' shots, blasts and dashes pass them by, the bots know their enemies, the people start together, the result is the team's, and a friend's arena can break the cover (S3, S4; D10, D15, D16).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Fighter.team` (−1 by default) and `Fighter.is_ally_of(other)`; `Shot.team` and the ray loop of `Shot._physics_process` that adds a teammate's body to its exclude list and goes on without damage, `hit_target` or end; `Shot._blast` and `Fighter._dash_hurt_touched` skip teammates; `Arena._launch_shot` sets `Shot.team` from the shooter. Training, dummies and every fighter with team −1 behave exactly as now.
- [x] `Arena.break_cover`, `_cover_broken` and the `_exit_tree` that restores `ArenaLayout.use(GameState.world)` move from `MatchArena` to `Arena` (the same code; `test_match_overtime_cover.gd` passes untouched).
- [x] `Shot.net_id` (set by `Arena._launch_shot` from a counter), `Shot.shooter` (the firing `Fighter`) and `Shot.display_only` (a display shot flies its `max_range` at its `speed` along its direction with no rays and no damage and emits `ended` as usual), and `MatchArena.shots_view()` (one dictionary per shot node: `id`, `owner` as the shooter's index in `fighters`, position, direction, `speed`, `max_range`, `size_scale`, `travelled`) — what Step 8 and Step 9 use.
- [x] `scenes/match_rewards.gd` (`MatchRewards`, D16): `give(result, place, fighter_id, skin_id, settings, team_size)` — what `MatchArena._store_result_when_over` does with `GameState.award_trophies`, `earn_credits` and `last_result`, plus the keys `team_size` and `room`; `MatchArena` calls it (numbers and keys as before for one person).
- [x] `MatchArena` reads `RoomClient.start_info` when `RoomClient.role` is `HOST`: the people (the host is index 0, the friends next, each with `set_look`, `set_type`, `Economy.stats(power, type)`, `Fighter.team`, the HYPERCHARGE hack of D18 on that fighter's meter, and a green health bar like the host's), the bots from the start list (power and look as listed), `ArenaLayout.team_starts(humans)`, `Match.new(settings, count, humans)`, the brains in a dictionary by index (the friends have none), `_opponents_of` from `Teams.opponents`, `bots()` and `tap_targets()` mean the enemies (`fighters.slice(humans)`), the result through `MatchRewards` with `team_size`; without a room everything is as before. The result screen shows the team lines of D16 when `team_size` is above 1.
- [x] `tests/test_teams_arena.gd`: a shot fired at an enemy behind a teammate passes the teammate and hurts the enemy, a blast and a dash hurt the enemy and spare the teammate, with team −1 shots hit as before, a display-only shot moves and ends without damage; `tests/test_match_team.gd` (a start from `RoomMatch.plan_start`, set in `RoomClient.start_info` with `role` `HOST`, no network): 3 people and 1 bot give 4 fighters, the people at the first `team_starts`, teammates' types and powers, the bot attacks a person and never a teammate of its own team, knocking out the bot is a victory with `team_size` 3 and the rewards stored, all three people out is a defeat, one person left keeps the fight going, the bot-only count (1 bot with 3 people) holds; the old `test_match_*.gd` pass untouched.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select teams_arena`, `-Select match_team`, `-Select match_arena`, `-Select match_trophies`, `-Select match_credits`, `-Select match_overtime`, `-Select arena`, `-Select shot`, `-Select result_screen` and `hack_star_godot\tools\lint.ps1` pass (not the broad `-Select screen`).

### Notes
Started: 2026-11-29 12:47
`Arena._ready` takes the player's start from a new `_start_point()` (`MatchArena` overrides it with `ArenaLayout.team_starts(people)[0]`), so the camera starts on the right point; a friend's fighter is added to the `Bots` node as `Friend<index>` (green health bar, Super bar, its `hyper` flag sets `meter.always_hyper` and `HACK_CHARGE_GAIN` on that fighter only). Every fighter of a match gets `Fighter.team` from `Teams.team_of` (a bot is its own team, so solo matches behave as before). `MatchArena` builds a room match only from a valid `RoomClient.start_info` with `role` HOST (else a match alone); `_brains` is now a `Dictionary[int, BotBrain]` by fighter index and `_opponents_of` uses `Teams.opponents`. `MatchRewards.give` has a trailing `in_room` parameter and always adds `team_size` and `room` to `last_result`. The result screen shows the team lines when `team_size` is above 1; its **Play again** to the lobby (D16) needs the lobby screen and is Step 11. One extra test in `test_result_screen.gd` (team lines). Tests are headless state tests (no screenshots). Run by name: `teams_arena` 6/6, `match_team` 10/10 (+ `match_teams` 12/12), `match_arena`, `match_trophies`, `match_credits`, `match_overtime` (3 scripts), the 10 `arena` scripts, 4 `shot` scripts, `result_screen` 9/9, and `match_super`, `match_types`, `match_hud`, `match_options`, `super_blast`, `super_dash`, `super_types`, `hack_expiry`, `mvp_flow`, `new_fighters`, `world_choice`, `settings_screen`, `hack_hypercharge`, `cover_removal`, `target_dummy`, `fighter_super`, `screen_sizes_match` — all pass. Not run: the broad `-Select screen`/`match` and the full suite (not the last Step).
**Done (2026-11-29 · ~12 min · Claude Sonnet 5.5)** — `Fighter.team` / `is_ally_of`, teammates passed by shots, blasts and dashes, `Shot.net_id` / `shooter` / `display_only`, `break_cover` moved to `Arena`, `MatchRewards`, `MatchArena` with a team (people, friends' fighters, brains by index, `Teams.opponents`, `shots_view`), team lines in the result screen, 17 new tests. All checks above pass · `lint.ps1` OK · 5.64 M · CHF 1.11

---

## Step 8 — The host's match: input, snapshots and leaving

### Goal
The host's device takes the friends' input, drives their fighters, sends snapshots to the friends and handles a friend or the host leaving (S4, S5, S6, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/room_host_driver.gd` (`RoomHostDriver`, a `Node` child of the match made by `MatchArena` when its `RoomClient.role` is `HOST`): feeds `RoomClient.message_received` into `RoomHost.receive`, applies the commands (`move`: set the friend's fighter position and `rotation.y` when `wants_position`; `fire`: `fire_from` with the type's cool-down; `super`: `use_super`; `takeover`: `MatchArena.take_over(index)`), sends `RoomSnapshot.encode` of the arena's state (`Match.view_state()`, each `Fighter`'s numbers, `MatchArena.shots_view()`) through `RoomClient.send` every `SEND_EVERY` seconds in `_physics_process` and once when the match is over; it never runs without a room.
- [x] `MatchArena.take_over(index)` (D17): creates the `BotBrain` for that index (the host's level and `bush_sight`), the fighter stays on the team with its health and meter; a bot in a friend's place also gets the bot's Super bar; `_drive_bot` drives it from then on.
- [x] Leaving: `MatchArena._exit_tree` / Back in a room match before the end makes the driver send a final snapshot with the result TIME_UP and then call `RoomClient.leave()`; after a finished match the room stays open (the lobby is Step 11); when the transport ends (`ended`) the host plays on against the bots with the friends taken over.
- [x] `tests/test_match_room_host.gd` (a `FakeRoomServer` and a host and two friend `RoomClient`s; the friends are driven by the test): a friend's `move` places its fighter, a `fire` creates a shot with that fighter's damage that does not hurt the host, a `super` works with a full meter and not without, a dashing friend's old position does not pull it back, snapshots arrive about every 0.05 s and decode with the right rows (positions, health after a hit, a shot id, `m` with the phase), a friend that sends `quit` or whose connection is closed is taken over by a bot that attacks the bots and not the host, all friends gone leaves a normal match, the host's Back sends a last snapshot with a draw and `closed` reaches the friends, the HYPERCHARGE `hyper` flag of a friend fills only that fighter's meter faster, and a snapshot with a hurt fighter shows the lower health.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select match_room_host`, `-Select match_team`, `-Select match_arena` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-29 12:59
The driver is created by `MatchArena._ready` only from a valid room start (so Training and a match alone never get one) and uses the autoload `RoomClient`; the tests make the autoload the host (its `transport_factory` points at the fake server, restored in `after_each`) and the two friends are instances of the script. `SEND_EVERY` is counted in physics time (a snapshot every 3 physics frames); a friend's `move` is taken only in the fight and for a fighter that is not out; the last snapshot after the end is sent once and the room stays open. Leaving before the end is done in the driver's `_exit_tree` (Back goes home, which frees the match): a last snapshot with phase OVER, result TIME_UP, place 0, then `RoomClient.leave()`. `RoomClient.ended` takes every friend's fighter over (through `RoomHost.receive` of a `left` per friend). `take_over` keeps the fighter's speed, health and meter (no bot-level speed factor). Friends' fighters have no running animation on the host (their position is set from the messages; see Deferred Items). Tests are headless state tests (no screenshots). Run by name: `match_room_host` 12/12, `match_team` 10/10, `match_teams` 12/12, `match_arena` 10/10, `match_trophies`, `match_credits`, `match_overtime` (3 scripts), `teams_arena`, `result_screen`, `room_` (8 scripts), `match_super`, `match_hud`, `mvp_flow`, `screen_sizes_match`, `match_options`, `hack_hypercharge` — all pass. Not run: the broad `-Select screen`/`match` and the full suite (not the last Step).
**Done (2026-11-29 · ~12 min · Claude Sonnet 5.5)** — `RoomHostDriver` (friends' input, snapshots, leaving), `MatchArena.take_over` and 12 tests. `test.ps1 -Select match_room_host` 12/12 · `match_team` 10/10 · `match_arena` 10/10 · `lint.ps1` OK · 4.72 M · CHF 1.01

---

## Step 9 — The friend's match

### Goal
A friend's device shows the host's match smoothly, moves its own fighter at once, sends its input, gets its own rewards and shows a draw when the host goes (S4, S5, S6, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Fighter.apply_remote(health, out)` (the health bar and the flash and damage number on a drop, `knock_out()` once on `out`), and a way to show a fighter that nobody drives (`set_physics_process(false)` and the running animation set by the arena); `scenes/guest_match.tscn` (inherits `match.tscn`, root script `scenes/guest_arena.gd`, `GuestArena extends Arena`).
- [x] `GuestArena` (D3, D9, D15): reads `RoomClient.start_info` (and sets `GameState.world` before the scene is built, in the lobby of Step 11; here a test sets it); builds the fighters from the start list (look, type, stats, `Fighter.team`; its own is the scene's `Fighter` at its index's `team_starts`, the others in `Bots`, driven by no one), its own `Match` and `MatchSettings` from the start (D15), `_super_button.segments` from the start settings; each frame feeds `RoomClient` snapshots into a `SnapshotBuffer`, places the others from `sample(now)`, sets health, meters (`charge`, `hyper_charge`, `hyper_left`, `always_hyper` from the member's `hyper`) and `out`, makes a display-only `Shot` for each new id (the owner plays its shoot animation and flash) and frees the ones that are gone, `restore`s the `Match` and updates the HUD with the same texts as the host (`countdown_text`, `timer_text`, red timer, banner, fighters left), calls `break_cover()` once when `cover_gone()` first becomes true; its own fighter walks with the local input as in the arena, follows the host's position only while the snapshot says it dashes (D3) and a friend's `fire` and `super` presses turn and animate it at once and send `fire` / `super` with ground directions (the cool-down is `Combat.can_fire` with its type's cool-down); position, facing are sent every `SEND_EVERY` through `RoomClient.send` while the fight is on; the aim help and a tap fire at the nearest **enemy** (`tap_targets`).
- [x] Rewards and the end: when the restored match is over it stores the result with `MatchRewards.give` (its own fighter, skin, settings and `team_size`) once and goes to the result screen after the same `END_WAIT_SECONDS`; when `RoomClient` ends (`closed`, `disconnected`) or the snapshot's version is wrong before the match is over the arena shows a draw (D17; a wrong version shows the message of D5 and leaves the room); Back sends `quit`, calls `RoomClient.leave()` and goes home with no result.
- [x] `tests/test_guest_arena.gd` (a `FakeRoomServer`, a host `RoomClient` driven by the test sending real `RoomSnapshot` messages, and a friend `GuestArena`): the fighters and their health bars from the start list; a snapshot places a fighter and a later one moves it smoothly (no jump, D9); a lower health flashes and shows a damage number and `out` knocks out once; a new shot id is shown and the shot disappears with its id; the timer, countdown, overtime banner and fighters left read as on the host; the cover breaks once; the friend's own fighter is not moved by snapshots and its input leaves as `input` messages (position about every 0.05 s, one `fire` per press within the cool-down, a `super` only with a full meter); the result is stored once with this device's own rewards (trophies and credits for the friend's own fighter, in this device's own `GameState`), `closed` before the end gives a draw with the draw's reward, Back sends `quit`; and one test that records the snapshots of a real `MatchArena` host match (some hits, a shot in flight, the cover gone), frees it, and shows them in a `GuestArena` (the two arenas are never in the tree together).
- [x] Check: `hack_star_godot\tools\test.ps1 -Select guest_arena`, `-Select match_room_host`, `-Select arena` and `hack_star_godot\tools\lint.ps1` pass.

### Notes
Started: 2026-11-29 13:12
`GuestArena` extends `Arena`; the friend's own fighter is the scene's `$Fighter` (index from `RoomMatch.index_of_slot` of `RoomClient.state.slot`), the others are fighters with `set_physics_process(false)` in `Bots` (`Host`, `Friend<n>`, `Bot<n>`); the host's `m`, health, meters and shots are drawn every frame from `SnapshotBuffer.sample(clock)` (`clock` is a Callable a test replaces). A shot is a display-only `Shot` that does not fly on its own: the arena places it from the snapshots and frees it (with the spark) when its id is gone. The own fighter's `fire` / `use_super` overrides turn and flash it at once and send the press; `player_can_act` is also false while the snapshot says it dashes (the host's newest position counts then). Rewards use `GameState.match_settings` of this device (D16), the start's fighter and skin, and `team_size`. A wrong version, `ended` (`closed`, `disconnected`) before the end shows the text in the toast and a draw; a match the host had already finished keeps its result. Back (the arena leaving the tree before the end) sends `quit` and calls `RoomClient.leave()` in `_exit_tree`, like the host's driver. `Fighter.apply_remote` shares `_show_damage` with `hit`. One change to `tests/support/fake_room_server.gd`: a friend's `input` after the host left the room is dropped (it indexed the empty seats). The screen is not in `Screens` yet (Step 11 adds `GUEST`). Tests are headless state tests (no screenshots); the smooth motion runs a 20 per second source at 60 frames per second on a fake clock; the last test replays the snapshots of a real `MatchArena` host match (a hit, a shot, the cover gone) into a `GuestArena`. Run by name: `guest_arena` 13/13, `match_room_host` 12/12, `arena` (85), `room_` (96), `fighter` (166), `shot` (33), `match_team` (22), `result_screen` 9, `match_arena`, `match_hud`, `mvp_flow`, `hack_hypercharge`, `target_dummy`, `super_dash`, `match_super` — all pass. Not run: the broad `-Select screen`/`match` and the full suite (not the last Step).
**Done (2026-11-29 · ~12 min · Claude Sonnet 5.5)** — `Fighter.apply_remote`, `guest_match.tscn` and `GuestArena` (the host's match drawn from snapshots, own input, rewards, draw, Back) with 13 tests. `test.ps1 -Select guest_arena` 13/13 · `match_room_host` 12/12 · `arena` 85/85 · `lint.ps1` OK · 3.84 M · CHF 1.20

---

## Step 10 — Home button and the Friends screen

### Goal
A player can open **Play with friends**, create a room, or join by typing a code, scanning a QR code or opening a `?room=` address (S1, S2).

### Tasks
- [x] Record the start time in Notes below.
- [x] `Screens.FRIENDS`, `Screens.LOBBY` and `Screens.GUEST` (D14); `home.tscn` / `home.gd`: `FriendsButton` in `MoreRow` ("Play with friends", the `fighters` icon in `BUTTON_ICONS`, minimum size 280 × 84) opens `Screens.FRIENDS`; when `RoomClient.start_room` is not empty Home goes to the Friends screen (like `start_code` goes to the hack screen).
- [x] `scenes/friends.tscn` / `friends_screen.gd` (`FriendsScreen`, D14, D20): the Back button, a heading, **Create a room**, a "Have a code?" row with a `LineEdit` (4 letters, upper case as typed, `RoomLink.normalize` on submit), **Join** (disabled until 4 letters) and **Scan** (`QrScanner` as the hack screen does: the camera messages for each reason, `RoomLink.normalize` of the scanned text), a message line (`RoomProtocol.error_text`); the member is `RoomProtocol.member_for(GameState.selected_fighter, its skin, GameState.power_of(it), Hacks.always_hypercharge(GameState.active_hacks))`; **Create a room** and **Join** call `RoomClient.create_room` / `join_room`, show "Connecting…" and disable the buttons, and when `room_changed` says the room is entered the screen opens `Screens.LOBBY` (`RoomClient.role` `HOST` or `FRIEND`); an error shows its text and enables the buttons again; a non-empty `start_room` is consumed (set empty) and joins at once; a server that cannot be reached says "Can't reach the room server. Is the game's server running?".
- [x] `tests/test_friends_screen.gd` (with `RoomClient.transport_factory` on a `FakeRoomServer`): the screen's controls and texts, Create opens the lobby as host with a 4-letter code, typing a code in lower case joins it, Join is disabled below 4 letters, a wrong code shows "No room with that code" and the buttons work again, a full room and a started room show their texts, an unreachable server shows its text, a scanned link and a scanned plain code join, a failed scan shows the camera message, `start_room` joins at once and is emptied; `test_home.gd` is at its limit: the home checks go into `tests/test_home_friends.gd` (the button opens the Friends screen by click and by touch, a game opened with a room code goes to the Friends screen and not to the hack screen); `tests/test_screen_sizes_friends.gd` (new file): the Friends screen and home with the new button at the five sizes (inside the visible area, every button at least 44 px, text at least 14 px), as `test_screen_sizes_match.gd` does.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select friends_screen`, `-Select home_friends`, `-Select screen_sizes_friends`, `-Select home`, `-Select mvp` and `hack_star_godot\tools\lint.ps1` pass (not the broad `-Select screen`).

### Notes
Started: 2026-11-29 13:24
**Deviation from the task text (home layout):** with a 280 × 84 `FriendsButton` in `MoreRow` (and even an 88 px icon-only one) the home column no longer fits on a phone in landscape (the two button rows would become three; the existing `test_screen_sizes.gd` home test failed at 844 × 390). `FriendsButton` is therefore an **icon-only** button (the `fighters` icon, tooltip "Play with friends", like the gear) in the **TopBar**, between the world button and the credits chip (`Margin/Column/TopBar/FriendsButton`, minimum 88 × 76); it opens `Screens.FRIENDS`. The Friends screen's heading is **Friends** (the longer "Play with friends" pushed the header wider than a portrait phone). `FriendsScreen` has `create_room()` and `join(text)`, `busy`, `scanner`, `can_scan` and `go_to` (a Callable a test replaces: `Screens.LOBBY` and `Screens.GUEST` exist as constants but the lobby scene comes in Step 11); Back while connecting gives the room up (`RoomClient.leave()` when the screen goes without having entered a room); a scanned text counts as a code only as a link with `?room=` or exactly 4 letters. The code field keeps upper-case letters only as they are typed. Tests are headless layout/state tests (no screenshots): 11 in `test_friends_screen.gd`, 4 in `test_home_friends.gd`, 3 in `test_screen_sizes_friends.gd` (five sizes). Not run: the broad `-Select screen`/`match` and the full suite (not the last Step).
**Done (2026-11-27 · ~10 min · Claude Sonnet 5.5)** — `Screens.FRIENDS` / `LOBBY` / `GUEST`, the home Play-with-friends button, `FriendsScreen` (create, join by code / scan / `?room=`, error texts) and 18 tests. `test.ps1 -Select friends_screen` 11/11 · `home_friends` 4/4 · `screen_sizes_friends` 3/3 · `home` 28/28 · `screen_sizes.gd` 23/23 · `mvp` 1/1 · `lint.ps1` OK · 5.32 M · CHF 1.03

---

## Step 11 — Lobby, start and back to the lobby

### Goal
The lobby shows the code, the QR code and the people, the host starts the match for everyone, and after a match everyone can go back to the lobby for another one (S1, S2, S3, S6, S7).

### Tasks
- [x] Record the start time in Notes below.
- [x] `scenes/lobby.tscn` / `lobby.gd` (`LobbyScreen`, D14, D20): Back (leaves the room, `RoomClient.leave()`, goes home); the code in big letters; the QR code (`QrImage.texture_for(RoomLink.link(QrPage.game_address(), code))`, `TEXTURE_FILTER_NEAREST`, as `QrPage` does, a short line "Open the game at this Wi-Fi address on the other device"); one row per member (the fighter's picture from `FighterPictures`, "You" or the slot's label, the fighter name, the power) following `RoomClient.room_changed`; the Settings summary (`MatchSettings.summary()`) and "N fighters: you, 2 friends and 1 bot" from `RoomMatch.fighter_count`; the host's **Start** (always possible: friends are optional) makes `RoomMatch.plan_start` from the room's members, the host's `GameState.match_settings` and `GameState.world`, puts it in `RoomClient.start_info`, sends it and opens `Screens.MATCH`; a friend sees "Waiting for the host to start…" and on a valid `start` message (`RoomMatch.is_valid`) sets `RoomClient.start_info`, `GameState.world` and opens `Screens.GUEST`, on an invalid one shows the message of D5 and leaves; `closed` or `disconnected` shows the reason and a **Home** button.
- [x] Back to the lobby (D16): the result screen's **Play again** goes to `Screens.LOBBY` when `GameState.last_result["room"]` is true; on the host it sends `lobby` (`RoomClient.send`) and keeps the room, on a friend it just opens the lobby and waits; **Home** leaves the room; after a match the lobby is the same screen (the host's Start makes a new match with whoever is in the room, friends who went home are not in it).
- [x] `tests/test_lobby_screen.gd` (a `FakeRoomServer`, a host lobby and two friend `RoomClient`s): the code and QR image (the QR's text is the link with `?room=` and the page address), the member rows grow and shrink as friends join and leave, the fighter count ("4 fighters: you, 2 friends and 1 bot" for 3 bots; with 5 bots "6 fighters: you, 2 friends and 3 bots"), Start sends a valid `start` message the friends receive and opens the match scene as host, the friends' lobbies open the guest scene and keep the host's world in `GameState.world`, an invalid `start` is refused with the D5 text, `closed` shows its text, Back leaves the room (the others see `left` / `closed`), and after a result `Play again` returns host and friends to a lobby where Start works again (`lobby` reached the friends and the server's `started` was cleared); `tests/test_result_room.gd`: the result screen with `room` true and `team_size` 3 shows the team lines and **Play again** opens the lobby, with `room` false everything is as before (`test_result_screen.gd` untouched); `tests/test_screen_sizes_friends.gd` gets the lobby with 1, 2 and 3 members at the five sizes.
- [x] Check: `hack_star_godot\tools\test.ps1 -Select lobby_screen`, `-Select result_room`, `-Select result_screen`, `-Select friends_screen`, `-Select screen_sizes_friends` and `hack_star_godot\tools\lint.ps1` pass (not the broad `-Select screen`).

### Notes
Started: 2026-11-29 13:35
`LobbyScreen` (`scenes/lobby.tscn` / `lobby.gd`) has a replaceable `go_to` (like the Friends screen), a public `rng` (the bots' fighters) and `start_match()`. The scene has the code, the QR picture (nearest filter) with the hint and the page address, the member rows (built in code: picture, "You" / "Host" / "Friend n", fighter name, power chip), the host's Settings summary and `RoomMatch.lineup_text` (new pure helper, "4 fighters: you, 2 friends and 1 bot"; shown on the host only, a friend does not know the host's settings), and a footer with the status, **Start** (host) and **Home** (room over). Back leaves the room; leaving the lobby any other way (Start, the guest match) keeps it. **One addition to `RoomClient`:** `pending_start` keeps a friend's newest `start` until a lobby uses it (emptied by `lobby` and `leave()`), because the host can press Play again and Start while a friend is still on its result screen; the friend's lobby takes it when it opens. A result with `room` true: **Play again** opens the lobby (the host sends `lobby` first), **Home** calls `RoomClient.leave()`; a lobby opened with no room (or a closed one) shows the reason and **Home**. Tests are headless layout/state tests (no screenshots): 12 in `test_lobby_screen.gd`, 5 in `test_result_room.gd`, 1 more (three room sizes × five screen sizes) in `test_screen_sizes_friends.gd`. Not run: the broad `-Select screen`/`match` and the full suite (not the last Step).
**Done (2026-11-29 · ~7 min · Claude Sonnet 5.5)** — `LobbyScreen` (code, QR, members, Settings summary, Start, a friend's wait and guest start, room over), Play again to the lobby and Home leaving the room, `RoomClient.pending_start`, `RoomMatch.lineup_text`, 18 tests. `test.ps1 -Select lobby_screen` 12/12 · `result_room` 5/5 · `result_screen` 9/9 · `friends_screen` 11/11 · `screen_sizes_friends` 4/4 · `room_client` 18/18 · `room_start` 13/13 · `test_screens` 7/7 · `lint.ps1` OK · 4.68 M · CHF 1.05

---

## Step 12 — Final check, README and architecture

### Goal
What worked before still works, the real server is proved, and the documents describe how to play together and how the match is shared (S8, S10).

### Tasks
- [x] Record the start time in Notes below.
- [x] `hack_star_godot/README.md`: a section **Play with friends** (how to start the server and the web game with `tools\serve_web.ps1`, open the game at the Wi-Fi address — not `localhost` — on every device, **Play with friends**, create a room, the 4-letter code and the QR code, join by typing or scanning, up to 2 friends, the host chooses the bots in Settings first, friends are on the host's team against the bots and shots do not hurt teammates, what happens when a friend or the host leaves, each kid's trophies and credits are saved on their own device, hacks stay local, **nothing leaves the Wi-Fi** (D19) and the limits: same Wi-Fi only, one server, Godot rooms and Svelte rooms do not mix), the new `-Select` names, and `tools\test_rooms_e2e.ps1` (what it needs, how long it takes, that it is not part of `tools\test.ps1`); the "Play on an iPad or a phone" and "Specs" sections mention it.
- [x] `hack_star_godot/docs/architecture.md`: *Layout* (the autoload `RoomClient`, the new `game/` scripts, `tests/support/` and `tests/e2e/`, `tools/test_rooms_e2e.ps1`), *Screens* (`friends`, `lobby`, `guest_match`, the home button, `MatchArena` with a team, `RoomHostDriver`, `GuestArena`, the result lines), *Game rules* (`RoomProtocol`, `RoomLink`, `Teams`, `RoomMatch`, `RoomHost`, `RoomSnapshot`, `SnapshotBuffer`, `RoomState`, `RoomTransport`, `MemoryTransport`, `Match.view_state` / `restore`, `ArenaLayout.team_starts`), the *Server, hack codes and rooms* section (title: rooms done, spec 14; the real message protocol of D2, the host-authoritative match, the snapshot and input formats of D7 and D8, the fighter ids of D4, the versions of D5, smooth motion of D9, leaving of D17, the network of D19), *Tests and checks* and the "Spec order" mark, and the *Saved progress* paragraph (rewards per device; nothing about rooms is saved).
- [x] Info: `Vocabulary` gets **Room** ("A place on the game's server where up to 3 players on the same Wi-Fi play one match together; one player makes it and the others join with its code.") and `ControlsHelp.how_to_play()` a **Play with friends** section (the code, the QR, the team, leaving, built from `RoomProtocol` numbers); `test_vocabulary.gd` and `test_controls_help.gd` are extended (the word and section counts change).
- [x] `hack_star_godot/.specs/features/README.md`: this spec's row is `implemented`.
- [x] Check: the whole `hack_star_godot\tools\test.ps1`, `tools\lint.ps1` and `tools\export_web.ps1` pass, `hack_star_godot\tools\test_rooms_e2e.ps1` passes, `git diff --stat -- server` shows no change (the server is unchanged, D2), and — by hand if a second device is at hand, otherwise say so in the Notes — a match with one friend on a second browser tab or device through `tools\serve_web.ps1` is played.

### Notes
Started: 2026-11-29 13:42
README: new section **Play with friends** (serve_web at the Wi-Fi address, rooms protocol in short, host-authoritative design, the limits, `-Select` names, `tools\test_rooms_e2e.ps1`, server unchanged), the intro, Layout, Commands, "Play on an iPad or a phone" and "Specs" updated. `docs/architecture.md`: Layout, Screens (home button, `MatchArena` team and `RoomHostDriver`, `friends`, `lobby`, `guest_match`, result lines), Game rules (the room scripts, `Match.view_state` / `restore`, `team_starts`, the vocabulary row), UI foundation, Saved progress, the Server section ("rooms: done, spec 14", the whole protocol), Tests and checks and Spec order. `Vocabulary` has **Room** (30 words) and `ControlsHelp.how_to_play()` a **Play with friends** section (10 sections, built from `RoomProtocol.CODE_LENGTH` and `MAX_FRIENDS`); `test_vocabulary.gd` and `test_controls_help.gd` extended. **A test-pollution fix found by the full run:** `tests/test_match_team.gd` left its match (and its `RoomHostDriver`) running when there was no previous scene to go back to, so its `state` messages reached `test_result_room.gd` (2 failures only in the full run); the test now frees its placeholder (`_placeholder`). The first two full runs of `test.ps1` printed nothing for over 10 minutes (it buffers its output until the end) and were stopped; the same Godot command was then run with streaming output. **Manual play-through (one friend on a second tab or device through `serve_web.ps1`): not done — no second device or tab was available to this agent; the author will play-test.**
**Done (2026-11-29 · ~36 min · Claude Sonnet 5.5)** — README and architecture describe playing together, the rooms protocol and the host-authoritative match; Info has **Room** and **Play with friends**; one test-pollution fix. Full suite 1232/1232 (141 scripts) · `lint.ps1` OK · `export_web.ps1` OK · `test_rooms_e2e.ps1` 5/5 · `git diff --stat -- server` empty · 9.10 M · CHF 1.42

---

## Deferred Items

| Task | Reason | Target Spec |
|------|--------|-------------|
| Playing over the internet from different houses (Q2) | Needs the server online and a login; the game only talks to the page's own address | none |
| Created fighters' names and looks in a room (the server's `name` and look checks) | The Fighter Studio does not exist in the Godot game yet (D21) | [spec 17](2026_11_22_17_fighter_studio_saves_and_music_spec.md) |
| Rooms that mix the Svelte game and the Godot game | The messages have different contents (D5); the server could carry both with a game field, but that is a server change | none |
| A server that accepts all of the Godot game's fighter ids (so the stand-in of D4 can go) | The server stays unchanged in this spec | none |
| Rejoining a match after the connection dropped | A bot takes the place (S7) and the room cannot be joined while started; a rejoin needs a server change | none |
| Cheating: the host takes a friend's position as sent and the server checks nothing in the match | A game between kids on one Wi-Fi; the host only keeps the position inside the arena (D8) | none |
| Prediction of a friend's own shots (showing the shot before the host's snapshot) | A shot appears about 50 ms after the press; the fighter's own turn and flash are at once (D3) | none |
| More than 2 friends, or everyone fighting everyone in a room | Q1's default is one team against the bots; the server's limit is 3 per room | none |
| Changing the bot level and number inside the lobby | The Settings screen does it before the room (D14) | none |
| A running animation for a friend's fighter on the host's screen | The host sets the friend's position from its messages and `Fighter._physics_process` resets `model.running`; it needs a movement-based animation hook | none |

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
