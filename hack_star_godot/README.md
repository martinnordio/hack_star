# Hack star (Godot)

This folder holds the Godot version of Hack star: a re-implementation with the
[Godot Engine](https://godotengine.org/) 4.7.2, for the browser only (desktop, iPad and phone).
It is the first basic game so far: a home screen, a fighter list with twenty fighters (six first ones, four more — **Coco**, **Sparky**, **Sir Clank** and **Kira** — and five newer, more detailed and shinier ones — **Marina**, **Drako**, **Spectra**, **Mecha Max** and **Zeus Jr.** —, each with its skins and one of five types, see [Fighters and types](#fighters-and-types); **Beatbolt** comes from a child's drawing, **Flarekid**, **Echo** and **MagMax** are animated from the author's pictures, and **Beatbolt2** is Echo rebuilt in 3D from shapes) and a card to **create your own fighter** (see [Create a fighter](#create-a-fighter)), a fighter screen, an info page with the words of the game, a 3D arena in two worlds — the canyon and **Glimmer Isles** — where
your fighter runs and shoots at three target dummies (with bushes to hide in), and the hack
codes: a hack screen to type or scan a code, the five hacks, and a QR code page behind a password. The hack codes are checked by the FastAPI server in `server/`. The first match is there too: a "last fighter standing" fight in the chosen world against bots, with health, healing, a timer and a result. A Super and a Hypercharge (see [Super and Hypercharge](#super-and-hypercharge)) are part of every fight. A win gives trophies, with Prestige levels, and credits (every result does); the credits unlock fighters and raise power levels, which change health and damage in a match. The trophies, credits, unlocked fighters, power levels, owned skins, the chosen fighter, the created fighters, the language and the Settings choice (bot level, number of bots) are saved between visits, **per account**: up to five accounts share one device, each with its own progress, hacks and language (see [Accounts and reset](#accounts-and-reset)). The game speaks English, German, Swiss German, Spanish and Italian (see [Languages](#languages)). The skins (57 of them) are bought in a Shop (see [Skins and the Shop](#skins-and-the-shop)). Up to two friends can join your match from their own devices on the same Wi-Fi (see [Play with friends](#play-with-friends)). The first playable version (F0–F5 of the feature list) is complete. Since spec 09 the game has a new look (see [The look](#the-look)). The Python + Svelte game in the rest of the repository is unchanged; see the [root README](../README.md).

## Layout

| Folder | What |
|--------|------|
| `project.godot` | The Godot project (open this file in the editor) |
| `scenes/` | Screens and objects (`.tscn`) with their scripts |
| `game/` | Pure rules (movement, fighters, accounts and progress in `Accounts`, `Progress` and `AccountsData`, created fighters in `CreatedFighters` and their skins in `CreatedSkins`, the device's music and developer settings in `DeviceSettings`, the music rules in `MusicLibrary`, the About credits in `AboutCredits`, the developer code in `DeveloperMode`, the music tools of the developer page in `game/dev/`, the QR password in `QrPassword`, the languages in `Languages` and `Strings` with the texts in `game/i18n/`, fighter types in `FighterTypes`, normal attacks and Supers in `Attacks`, shot paths in `Ballistics`, the bot-only match simulation in `BotMatchSim`, Prestige, rarity, credits and power in `Economy`, match options and overtime in `MatchSettings` and `Match`, skin prices and the skin of the day in `Shop`, sample progress, vocabulary, hacks, save file, QR code, and the rooms for playing with friends: `RoomProtocol`, `RoomLink`, `Teams`, `RoomMatch`, `RoomHost`, `RoomSnapshot`, `SnapshotBuffer`) without scenes |
| `tests/` | Automated tests (GUT); `tests/support/` has the `FakeRoomServer`, `save_files.gd` (writes a save file with accounts) and `text_audit.gd` (the visible texts of a screen); `tests/pre_run_hook.gd` sets the test save file and cleans up between test scripts; `tests/e2e/` the room tests against the real server (see [Tests](#commands)) |
| `docs/` | The architecture: where each part lives and what comes next ([architecture](docs/architecture.md)); how a drawing becomes a fighter ([drawing to fighter](docs/drawing_to_fighter.md)); which drawing tools to use ([drawing tools](docs/drawing_tools.md)) |
| `addons/gut/` | GUT 9.7.1, the test tool, with its licence |
| `addons/proton_scatter/` | ProtonScatter 4.2.0, the editor tool that places the Glimmer Isles props (not exported), with its licence |
| `tools/` | PowerShell scripts for the checks, export and serving |
| `web/` | Browser scripts copied into the web export: the camera QR scanner and jsQR (with its licence) |
| `build/` | Web export (created by the scripts, git-ignored) |
| `.specs/` | Specs of this game (see [Specs](#specs)) |

Read [docs/architecture.md](docs/architecture.md) before you work on a spec, and keep it up to
date in the spec that changes it. The hack codes come from the FastAPI server in `server/` of
the repository, the same server as the Svelte game (the rooms of [Play with friends](#play-with-friends)
too, with no change to the server); the Godot game does not have its own.

## Install on Windows

Run the commands in PowerShell, from the `hack_star_godot` folder.

1. **Godot 4.7.2** (the standard build, no .NET):

   ```powershell
   winget install --id GodotEngine.GodotEngine --version 4.7.2 -e
   ```

   winget does not add a `godot` command to the PATH. The scripts find Godot in the winget
   folder. If Godot is somewhere else, point the scripts to it (this session only):

   ```powershell
   $env:GODOT = "C:\path\to\Godot_v4.7.2-stable_win64_console.exe"
   ```

2. **Export templates 4.7.2** (needed for the web export). Either:

   - in the Godot editor, open **Editor > Manage Export Templates > Download and Install**; or
   - download the file and extract three files from it:

     ```powershell
     $tpz = "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_export_templates.tpz"
     Invoke-WebRequest -Uri "https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz" -OutFile $tpz
     $templates = "$env:APPDATA\Godot\export_templates\4.7.2.stable"
     New-Item -ItemType Directory -Force -Path $templates | Out-Null
     Add-Type -AssemblyName System.IO.Compression.FileSystem
     $zip = [System.IO.Compression.ZipFile]::OpenRead($tpz)
     foreach ($name in 'version.txt', 'web_nothreads_release.zip', 'web_nothreads_debug.zip') {
         $entry = $zip.Entries | Where-Object { $_.FullName -eq $name }
         [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $templates $name), $true)
     }
     $zip.Dispose()
     Remove-Item $tpz
     ```

3. **uv** from [docs.astral.sh/uv](https://docs.astral.sh/uv/) (the server uses it too; the
   iPad server runs with it). Then the lint tool, gdtoolkit 4.5.0:

   ```powershell
   uv tool install gdtoolkit==4.5.0
   ```

4. **GUT 9.7.1** (the test tool) is already in `addons/gut/`, and **ProtonScatter 4.2.0**
   (the editor tool that places the Glimmer Isles props) in `addons/proton_scatter/`. Nothing
   to install.

5. Check that everything is in place:

   ```powershell
   .\tools\check_tools.ps1
   ```

   Each line says OK or what to install. The last line is `All pinned tools OK.`

   If PowerShell says that scripts are disabled, allow local scripts once:
   `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`.

The versions are fixed in [tools/versions.json](tools/versions.json) for everybody.

## Run in the editor

1. Start Godot and choose **Import**; select `hack_star_godot\project.godot`; then **Import & Edit**.
2. Press **F5** (Run Project). The home screen plays a short entrance (a click, a touch or a key
   skips it) and then shows your fighter, trophies, credits, **Hack star**, **Play**, **Training**,
   **Fighters**, **Info**, **Hack**, **Shop** and **Settings** (the gear), and the **account** button (your name) at the top that switches between up to five accounts (see [Accounts and reset](#accounts-and-reset)). The hack codes need the server running, see
   [Run the hack server and the web game](#run-the-hack-server-and-the-web-game).
3. **Play** starts a match (see [How to play a match](#how-to-play-a-match)). **Training** opens the
   arena with three target dummies. **Fighters** lists the twenty fighters and the ones you create (and the **Create a fighter** card), each card with its type, trophies, power
   level and Prestige; open one to see its skins, try a skin on, and press **Select** to make it
   the home fighter (a skin you do not own shows a lock and its price, and **Buy** takes the place of **Select**).
   **Shop** sells skins (see [Skins and the Shop](#skins-and-the-shop)). **Settings** (the gear) picks the bot level and the number of bots (see [Settings](#settings)). **Info** starts with "How to play"    (the controls, the match, Training, the fighter types, the Super, trophies,
   the Shop and the hack codes), then explains the words of the game. **Hack** opens the hack screen
   (see [Hack codes](#hack-codes)). Every screen has **Back** (top-left) that returns to the home
   screen. The world button at the top (the world and size, **Canyon · Small** at the start) opens the
   worlds screen: 13 worlds in three sizes, chosen for **Play**, **Training** and a room (see
   [Worlds, sizes and world coins](#worlds-sizes-and-world-coins)).

## The look

Spec 09 gave the game the look of the Svelte game: every menu stands on a purple gradient with
light rays (`MenuBackground`), the fighter on home and on the fighter screen stands on a pedestal,
the title, headings, buttons and numbers use the bold display font **Lilita One** with a dark
outline, the buttons have icons and their own colours (a large yellow **Play**) and react to a
hover and a press, and trophies, credits, power, the timer and the fighters left are shown as
chips with icons. Fighters, the canyon and Glimmer Isles share one cel-shaded toon material with a
dark outline that stays visible on a card and in the arena. **Glimmer Isles** is a fantasy world
of floating islands with glowing crystals and giant mushrooms; its props are placed with the
ProtonScatter editor addon and baked into a plain scene (see
[How to change Glimmer Isles](#how-to-change-glimmer-isles)). The frames-per-second label is
hidden: switch it on in **Info → Show FPS (play-test)** (kept while the game is open). How the
look is built: [docs/architecture.md](docs/architecture.md) (*UI foundation*, *3D models*); the
font and icons and their licences: [LICENSES.md](LICENSES.md).

Since the reopening of spec 09:

- **Three animated picture fighters:** **Flarekid** (a kid whose hood is a flame — the "hero
  upgrade" of Blaze, Legendary, plays like Blaze), **Echo** (the sound-powered hero, Mythic, plays
  like Luna) and **MagMax** (a green hero with flaming hair and lava-rock fists, Epic, plays like
  Rocko), unlocked for everyone, shown with the author's pictures from `characters/blaze2/`,
  `characters/echo/` and `characters/magmax2/`: 12 frames each, an outlined cut-out with a soft
  shadow in 3D, the card picture on the cards.
- **In play** they show their back walking up the screen, their front walking down and their side
  walking left or right (the same in every camera view), play a walk loop with a small hop, idle
  and breathe when they stop, strike a shoot pose with a star at the muzzle on every shot, and
  shoot their own projectile (a lava fist, a sound wave, a fireball); they flash white when hit,
  are see-through in a bush and tip over and fade at a knock-out.
- **Showcase:** on home, the fighter screen and the result they pop in and then play a 7 s loop —
  idle, a turn through their views, walk steps on the spot, a shot with their projectile and
  sparks. On the fighter screen, drag left or right over the fighter to turn it, tap or click it to
  make it shoot (mouse and touch); the loop goes on 3 s later.
- **Living cards:** on the fighter list their card carries a small figure that idles and walks, and
  a light sweep in the rarity colour crosses the card every 4 s (locked cards stay grey and still).
  How they work and how to add another one from the same kind of delivery:
  [Picture fighters](docs/drawing_to_fighter.md#picture-fighters-flarekid-echo-magmax).
- **Reveal:** every fighter on a pedestal (home, the fighter screen, the result) pops in with a
  burst of sparks and a halo in its rarity colour; the picture fighters then play their showcase.
- **Camera views:** eight views in Training and a match — **Classic** (the default), **Close**,
  **Behind**, **Overview**, **Low**, **Side**, **Diagonal** and **Cinematic** (`V`, `1`–`8`; see
  [Controls](#controls)). Side and Diagonal turn the camera and Cinematic swings it slowly, so the
  keys, the sticks and the shots work by the screen: up is always up the screen, and the fighters
  show their back going up the screen in every view.
- **Brighter worlds:** warmer, more saturated colours in both worlds, and new moving decoration —
  blossoms, waving flags, circling birds and a stream in the canyon; fireflies, pulsing crystals,
  waterfalls and turning islands in Glimmer Isles.
- **Lighting presets:** **Bright day** (the default: the brightest and most colourful with the
  calmest floor, so the fighters stand out most), **Golden sunset**, **Neon night** (the only one
  with glow), **Candy pop** and **Classic** (the light before), plus a saturation boost (`L`, `K`).
- **The Glimmer Isles palette:** Glimmer Isles takes its colours from the author's palette pack
  in `scenes/glimmer_isles/` (a 66-colour palette, 11 materials, a sky and lighting scene; its UI
  theme is not used): crystals, ferns, mushrooms, islands, a lagoon under the island and the
  waterfalls in the pack's colours and materials, still cel-shaded with the dark outline, lit by
  the pack's sky and sun (as delivered in the **Classic** preset, without the pack's fog; the
  default **Bright day** shows the pack's sky too).
- **Colour variations:** `C` switches the worlds that have colour tables — Canyon and Sky Islands
  (the former Glimmer Isles) in Small; the other worlds keep their one look and ignore `C` — between **1 Original** (the look before the
  palette, to compare), **2 Glimmer** (the default: the palette in Glimmer Isles; the canyon as
  in Original), **3 Lagoon** (a bright lagoon day; the canyon an oasis) and **4 Glow night** (a
  twilight night with glowing crystals, mushrooms and gold sparkles), all from the palette;
  `L` and `K` work on top.
- **Beatbolt2:** Echo rebuilt as a 3D fighter of shapes (Mythic, plays like Luna, unlocked for
  everyone): his proportions and colours measured on Echo's pictures, compared with them from the
  front, the back and both sides in five rounds, with his own walk (a stride) and shot (the arm
  cannon raised); the comparison sheets and the eight game views next to Echo are in
  [docs/screenshots/beatbolt2/](docs/screenshots/beatbolt2/), how he was made in
  [Beatbolt2](docs/drawing_to_fighter.md#beatbolt2-a-picture-fighter-rebuilt-from-shapes).

## How to play a match

Press **Play** on the home screen. The match is in the same world as Training (the one chosen on
home), without the
dummies: your fighter and the bots (three at the start; **Settings** changes their number and level),
each at its own start point. A short controls hint shows
at the start and fades by itself; **How to play** on the Info page has the same rules in full.

1. **Countdown:** "3", "2", "1", then "FIGHT!". Nobody moves or shoots during the countdown.
   The countdown also shows your choice, for example "Hard · 3 bots".
2. **Fight:** shoot the bots with Space or the right stick (see [Controls](#controls)). Every fighter has a health bar above it: green
   for you, red for the bots. A shot takes off part of the health bar and shows the damage
   number. A fighter that is not hit and does not shoot for 3 seconds slowly gets its health back.
3. **Bots:** they walk around, go for the nearest opponent they can see and shoot at it. They
   fight each other too. On "easy" they react late, miss more often and shoot more slowly. A bot
   in a bush is hard to see: it only sees you in a bush within 2.5 m, and a bot in a bush turns see-through, like you. Bots charge and use Supers too (see [Super and Hypercharge](#super-and-hypercharge)).
4. **Knock-out:** a fighter with no health left is knocked out and leaves the arena. The chip
   top-right shows how many fighters are left.
5. **Timer:** 2:00 at the top of the screen, red in the last 10 seconds.
6. **Overtime:** when the 2 minutes are over and more than one fighter is still in, the match
   does not end: a big **OVERTIME!** banner shows, the timer shows one more minute (1:00), and
   every rock, crystal ridge and bush of the arena breaks apart with a burst of pieces and is gone
   for the rest of the match, so nobody can hide (the four border walls stay). If one fighter is
   left, the normal result follows; if more than one is still in when the minute ends, it is a
   draw.
7. **Result:** after the match the result screen shows **Victory!** (you are the last one
   standing), **Defeat** with your place (for example "You finished 3rd") when you are knocked
   out, or **Time's up!** (a draw) when overtime ends with more than one fighter still in. The screen also
   shows the credits you earned ("+100 C" with the coin) and the trophy change. **Play again**
   starts a new match; **Home** goes home. **Back** in a match goes home at any time, with no
   result.

A match gives credits and trophies (see [Trophies and Prestige](#trophies-and-prestige) and
[Credits, unlocking and power levels](#credits-unlocking-and-power-levels)); it unlocks nothing
by itself, and the hacks change nothing in a match except the power level limit (`POWER22`) and your
Super (`HYPERCHARGE`). Your fighter
plays with the health and damage of its power level, and the bots play at power 5. The bot level
and the number of bots come from **Settings** (see [Settings](#settings)); harder bots give no
extra trophies or credits. The other match
settings (match length, overtime length `overtime_seconds` — 0 switches overtime off — and
whether it removes the cover `overtime_removes_cover`, healing, bush sight, trophies and credits per
result, the bots' power level) are the values at the top of `game/match_settings.gd`; change a
value there and the next match uses it. Training has no overtime and no bots.

## Worlds, sizes and world coins

Spec 18. Every match and every Training session is played in a **world** in a **size**. The game
has **13 worlds**, each in **Small** (20 × 26 m, as big as the first arena), **Medium** (24 × 32 m,
about 1.5 times the ground) and **Large** (28 × 38 m, about 2 times the ground); a bigger size has
more cover too, so fighters walk further to meet. Every world has its own look and layout, made
for this game. The rules of a match stay the same in all of them: the number of fighters, the
match length, overtime (walls and cover break apart), bots that find and fight the others
(measured in all 39 layouts), Training dummies, Supers and rewards.

| World | At the start | World coins to unlock |
|-------|--------------|-----------------------|
| **Canyon** (the first arena), **Jungle Ruins**, **Neon Docks** | free in Small | Medium and Large cost coins |
| **Lava Forge**, **Sky Islands**, **Crystal Caves**, **Mini City**, **Kata Jungle**, **Candy Factory**, **Robot Workshop**, **Pirate Cove**, **Moon Base**, **Desert Oasis** | locked | 500 up to Small, 750 up to Medium, 1000 up to Large |

**World coins** (shown next to the credits on the home screen, on the worlds screen and in the
result): a new account has 0.

- **Earning:** each time the total trophies of the account reach the next multiple of 500 (500,
  1000, 1500, …) for the first time, the account gets **250 world coins** at once and the result
  screen shows "+250 world coins". Each step pays only once, even if the trophies fall and rise
  again. An account saved before this spec gets the coins for the steps it had already reached,
  once.
- **Buying:** a locked world is bought in a package that unlocks everything up to a size (500,
  750 or 1000 world coins), so nobody pays twice for a size. The next size of a world you own costs
  **250** and needs the size before it. Without enough coins the button says "Need N more world
  coins" and nothing changes. Credits and the hacks have no effect on world coins (`INFINITY`
  gives no coins and `OPENSESAME` unlocks no world).
- **Codes:** special hack codes give 500 or 1000 world coins. Each account can use a code once
  every **30 days** (the refusal names the day it works again). The codes, the amounts and the 30
  days are in **`game/world_coin_codes.gd`**, and the codes are printed on the password-protected
  QR page (see [Hack codes](#hack-codes)). They are checked in the game, not by the server (the
  server is unchanged), and are typed or scanned like other hack codes.
- **Reset** puts the coins, the bought worlds and the choice back to the start and lets every
  code be used again.

**How to play a world.** On the home screen the world button (for example **Canyon · Small**) opens
the worlds screen: a card per world (a strip of its colours, its name, a lock while no size is
unlocked, and three size buttons). A size button is green with a tick when it is your choice,
shows its price when you can buy it, or waits for the size before it. Pressing an unlocked size
chooses it and goes home; the choice is kept for each account and used by **Play** and
**Training**. In a room the **host's** world and size are used and friends play in it even if they
have not unlocked it; a friend on a previous version of the game can join only a room in Canyon
Small and is told to update for any other (see [Play with friends](#play-with-friends)). Colour
variations (`C`) exist only in Canyon and Sky Islands Small; the lighting presets and the
saturation boost (`L`, `K`) work in every world. The worlds screen, the world coins and the codes
work with the mouse and with touch.

**Where it is.** The rules are in `game/` (`Worlds`, `WorldSizes`, `WorldCoins`, `WorldCoinCodes`,
`WorldAccount`, `WorldSave`, and the layouts `WorldRecipes`, `WorldLayoutGen`, `WorldLayoutCheck`
and the looks `WorldStyles`), the scenery in `scenes/` (`Canyon`, `GlimmerIsles` for Sky Islands
Small, and the generic `WorldBuilder` with `WorldProps` and `WorldLooks`), the worlds screen is
`scenes/worlds_screen.tscn`; see [docs/architecture.md](docs/architecture.md). Tests (give a
precise name to `-Select`): `world_sizes`, `world_layout_gen`, `world_layouts_all`,
`world_styles`, `world_builder`, `world_budget` (the draw budget for an iPad), `world_coins`,
`world_coin_codes`, `world_save`, `game_state_worlds`, `worlds_screen`, `home_worlds`,
`result_worlds`, `hack_screen_worlds`, `qr_page_worlds`, `room_worlds`, `bot_worlds`,
`worlds_flow`, `worlds_smoke` and `worlds_languages`.

## Fighters and types

The game has **20 fighters** in its catalogue (and the ones you create, see [Create a fighter](#create-a-fighter)). Each fighter has a **type** (shown on its card and on its screen, with
a line of what it does) that sets its health, speed, attack and Super. Blaze, Rocko, Turbo and Marina are
unlocked at the start, and so are the five picture and drawing fighters; the others are unlocked
with credits at their rarity's price (see [Credits, unlocking and power levels](#credits-unlocking-and-power-levels)).
The skins are the ones of the Svelte game's server (same ids, names and rarities); each costs the price of its rarity.

| Fighter | Rarity | Type | Skins besides Default |
|---------|--------|------|-----------------------|
| Blaze | Rare | Spreader | Lava (Epic), Phoenix (Legendary), Frost (Epic), Shadow (Super Rare), Candy (Rare) |
| Rocko | Rare | Tank | Crystal (Epic), Emerald (Mythic), Magma (Epic), Snowman (Rare) |
| Turbo | Super Rare | Speedy | Neon (Mythic), Golden (Legendary), Jungle (Rare), Midnight (Epic) |
| Frosty | Epic | Thrower | Snow King (Legendary), Lava Yeti (Epic), Candy Floss (Rare), Abominable (Mythic) |
| Luna | Mythic | Sharpshooter | Galaxy (Mythic), Supernova (Legendary), Solar (Epic), Neon Cat (Super Rare), Shadow Cat (Mythic) |
| Pixel | Legendary | Spreader | Glitch (Legendary), Retro (Rare), Gold Bot (Legendary), Virus (Epic) |
| Coco | Rare | Thrower | Pirate (Epic), Astro (Epic), King (Legendary), Banana (Rare) |
| Sparky | Super Rare | Speedy | Gold (Mythic), Ice Dog (Epic), Hot Dog (Rare), Cyber (Mythic) |
| Sir Clank | Epic | Tank | Dragon Knight (Legendary), Paladin (Epic), Dark Knight (Mythic), Royal (Legendary) |
| Kira | Legendary | Sharpshooter | Sakura (Legendary), Storm (Epic), Samurai (Mythic), Ghost (Rare) |
| Beatbolt, Echo, Beatbolt2 | Mythic | Sharpshooter (play like Luna) | none |
| Flarekid | Legendary | Spreader (plays like Blaze) | none |
| MagMax | Epic | Tank (plays like Rocko) | none |
| Marina | Rare | Speedy | Lava Surf (Epic), Tropical (Rare), Mermaid (Legendary) |
| Drako | Epic | Spreader | Ice Dragon (Epic), Gold Dragon (Legendary), Shadow Dragon (Mythic) |
| Spectra | Epic | Thrower | Pumpkin (Epic), Snow Ghost (Rare), Rainbow (Legendary) |
| Mecha Max | Mythic | Tank | Red Mech (Rare), Camo (Epic), Golden Mech (Legendary) |
| Zeus Jr. | Legendary | Sharpshooter | Poseidon (Epic), Hades (Mythic), Sun God (Legendary) |

That is **57 skins** in all. Coco, Sparky, Sir Clank, Kira and the five newer fighters are built from
shapes (`scenes/shapes/`). **Marina, Drako, Spectra, Mecha Max and Zeus Jr.** have at least twice
the parts of the most detailed older fighter, shiny parts (`ToonMaterials.toon(…, shine)`: a
hard-edged highlight) or glowing ones, and parts that move on their own while they stand
(`MOVING` in each model file: Marina's board and hair, Drako's wings and tail, Spectra's cards and
cape, Mecha Max's arms and antenna, Zeus Jr.'s clouds and bolts). A skin looks different by its
colours and by one extra part (crown, wings, cape, halo and so on, from `SkinExtras`,
`scenes/shapes/skin_extras.gd`). The five drawn or picture fighters keep only their Default skin.
The numbers of a type
are factors on the power level's health and damage, on the walking speed and on the reload time
(a factor above 1 means slower shots); the Basic type (no type, factors 1, a plain 9 m shot) is
what code without a type gets:

| Type | Health | Damage | Speed | Reload | Normal attack | Super |
|------|--------|--------|-------|--------|---------------|-------|
| Tank | 1.45 | 1.25 | 0.95 | 1.05 | big shot, 5.5 m | **Shockwave**: a ring of 16 shots (24 hypercharged) around you, 5.5 m (7 m) |
| Sharpshooter | 0.65 | 0.95 | 1.00 | 1.60 | fast thin shot, 11.5 m | **Beam**: one shot that goes through every fighter on its way, 15 m |
| Speedy | 0.90 | 0.80 | 1.25 | 0.80 | quick shots, 8 m | **Dash**: rushes forward 6 m (9 m) and hurts what it touches |
| Thrower | 0.75 | 1.10 | 0.95 | 1.40 | lobbed shot that flies over walls and explodes (1.4 m), 9 m | **Bomb**: one big lobbed shot with a blast of 3 m (4 m), 10 m |
| Spreader | 1.00 | 1.00 | 1.00 | 1.30 | 3 shots in a fan, 7.5 m, 46 % of the damage each | **Blast**: the fan of big shots below |

The bots play every fighter by its type too (they pick from the twenty catalogue fighters, never a created one). The numbers are the
constants at the top of `game/fighter_types.gd` (`FighterTypes`); the shots they make are built by
the pure `Attacks` (`game/attacks.gd`).

**Fairness test.** `tests/test_type_fairness.gd` plays 100 bot-only matches headless, with the pure
`BotMatchSim` (`game/bot_match_sim.gd`, with `Ballistics` for the shot paths) at the same rules as
the game, one fighter of each type at power 5, Hard bots, fixed seed 7, and checks that every type
wins between 10 % and 30 % of the matches that have a winner (at least 75 % of the matches must have
one). Run it with `.\tools\test.ps1 -Select type_fairness`; it takes about 4 seconds. If a change
breaks it, tune the numbers of `FighterTypes` in small steps; never change the limits, the seed or
the number of matches. The other tests of this feature: `-Select fighter_types`,
`-Select fighter_type_screens`, `-Select new_fighters`, `-Select attacks`, `-Select arena_types`,
`-Select match_types`, `-Select super_types`, `-Select super_dash`, `-Select ballistics` and
`-Select bot_match_sim`.

## Super and Hypercharge

Every fighter has a **Super meter**. Each shot that hits an enemy (a dummy in Training, a fighter in
a match) adds one share to it: **5 hits** fill it, whatever the damage (the three shots of a
Spreader's fan share one hit). A Super never charges the meter. The meter shows in a bar over the
fighter (blue while it fills, gold when it is full) and, on a touch screen, as a ring around the
Super button.

- **The Super:** when the meter is full, press **E**, the **right mouse button** or the Super button
  (touch). Every type has its own Super (see [Fighters and types](#fighters-and-types)). The
  Spreader's is the **Super blast**: a fan of **5** big shots that fly 30% farther, go through
  rocks and walls (but stop at the first fighter or dummy they hit) and do 20% more damage than a
  normal shot. Firing empties the meter. It aims like Space (the nearest target in range, else
  straight ahead); the touch button uses the right stick's direction when the stick is held.
- **Hypercharge:** after **2 Supers** the Hypercharge meter is full (the bar turns magenta and the
  button says "HYPER"). The next Super is a Hypercharge: for **5 seconds** the fighter glows and
  moves 25% faster, does 25% more damage, and the Super is bigger (the blast has **7** shots, the
  shockwave 24, the beam is wider, the bomb's blast larger, the dash longer). A knock-out empties
  both meters; nothing is saved between matches.
- **Bots:** they charge by hitting and fire their Super at their target when it is within the
  Super's reach. On
  **Easy** a bot never gets a Hypercharge; on **Medium** and **Hard** it does after 2 Supers.
- **Training:** the Super and the Hypercharge work against the dummies the same way.
- **Hack `HYPERCHARGE`:** your Super charges 3 times faster (2 hits) and every Super is a
  Hypercharge. The hack is read when the arena starts; bots are never affected.

The numbers are the values at the top of `game/match_settings.gd` (`HITS_TO_SUPER`,
`SUPERS_PER_HYPERCHARGE`, `HYPERCHARGE_SECONDS`, `HYPERCHARGE_BOOST`, `SUPER_SHOTS`,
`HYPER_SUPER_SHOTS`, `SUPER_DAMAGE`, `SUPER_RANGE_FACTOR`, `SUPER_SPREAD`, `SUPER_SHOT_SIZE`,
`HACK_CHARGE_GAIN`); the rules are the pure `SuperMeter` in `game/super_meter.gd`. To run only the
tests of this feature: `.\tools\test.ps1 -Select super_meter`, `-Select hack_hypercharge`,
`-Select shot_super`, `-Select fighter_super`, `-Select super_blast`, `-Select super_button`,
`-Select screen_sizes_super` (not `-Select screen`) and `-Select match_super`.

## Settings

**Settings** (the gear on the home screen) picks the **bot level** (Easy, Medium or Hard) and the
**number of bots** (1 to 5) of every match (not Training). The default is Easy and 3 bots. A tap
saves the choice at once, on the device (see **Saved** below), and the screen shows the choice
("Hard · 3 bots"). Progress saved before this existed keeps working and gives the default. Settings
also has the **language** of the account (one button per language) and **Reset coins and trophies**
(see [Languages](#languages) and [Accounts and reset](#accounts-and-reset)), the **Music** switch and
the choice of track (for the whole device; see [Music and the developer page](#music-and-the-developer-page)),
**About** (the game's version, the music credits and the MIT licence) and **Developer mode**.

## Trophies and Prestige

Every match changes the trophies of the fighter you played with (the home fighter):

| Result | Trophies |
|--------|----------|
| Victory (the last fighter standing) | +10 |
| Defeat (you are knocked out) | 0 |
| Time's up (a draw) | 0 |

The result screen shows the change, the count "trophies / next Prestige" and a bar from the
last Prestige to the next one; the count goes up from the old total. A fighter reaches a new
**Prestige** level at every 1000 trophies (Prestige 1 at 1000, Prestige 2 at 2000, and so on); a
new Prestige is celebrated on the result screen, and the home screen, the fighter list and the
fighter screen show a Prestige badge from 1000 trophies. A defeat never takes a fighter below its
last Prestige. The numbers are `trophies_per_win` and `trophies_per_defeat` in
`game/match_settings.gd`; the Prestige size is `TROPHIES_PER_LEVEL` in `game/prestige.gd`.

The trophies of each fighter are saved with the match (see **Saved** below), so they are there
after a reload.

## Credits, unlocking and power levels

You start with 500 credits (**C**, the coin) and earn more after every match; the result screen
shows them ("+100 C"):

| Result | Credits |
|--------|---------|
| Victory | +100 |
| Defeat | +20 |
| Time's up | +20 |

Credits buy two things on the **fighter screen** (**Fighters** on home, then a card):

- **Unlock** a locked fighter. The price is by rarity: Rare 160, Super Rare 430, Epic 925,
  Mythic 1900, Legendary 3800 credits. The locked card in the list shows the price too ("160 C").
  After buying, "UNLOCKED!" pops with a burst of stars and **Select** works. Without enough
  credits the button is disabled and says "Need 40 more C".
- **Upgrade** an unlocked fighter to the next power level: 20 × the level it has (1 → 2 costs 20,
  10 → 11 costs 200). At the top, 11 (22 with the `POWER22` hack), the button says "Max power".

Each power level above 1 adds 10 % health and 10 % damage; the fighter screen shows both, with the
fighter's type factors (see [Fighters and types](#fighters-and-types)). For a fighter without a
type, power 1
has 3200 health and 480 damage, power 11 has 6400 and 960, and power 22 has 9920 and 1488; a Tank
at power 1 has 4640 health and 600 damage, a Sharpshooter 2080 and 456. In a
match your fighter plays with the numbers of its power level and type, and each bot plays at power 5
with the numbers of its own type. Training keeps the fixed damage of 480, times the damage factor of
the chosen fighter's type.

The hacks: with `INFINITY` unlocking and upgrading are free ("Unlock · free") and the credits stay
∞; the credits you earn are still added behind it. With `POWER22` fighters can be upgraded to 22
and the higher levels count in matches. A fighter unlocked and a level bought while a hack was on
stay when the hack turns off or is reset; a level above 11 is kept but counts as 11 until
`POWER22` is on again. Every purchase and every credit earned is saved at once.

The prices, the upgrade cost and the 10 % are in `game/economy.gd` (`Economy`); the credits per
result and the bots' power are in `game/match_settings.gd`.

## Skins and the Shop

Every fighter's **Default** skin is owned from the start; every other skin is bought with credits
(**C**). The price is by the skin's rarity:

| Rarity | Price |
|--------|-------|
| Rare | 100 C |
| Super Rare | 200 C |
| Epic | 300 C |
| Mythic | 600 C |
| Legendary | 1500 C |

The **Shop** button on the home screen opens the **Shop**: a card for each of the 57 skins with its
picture (drawn in batches of 12, so a phone is not asked for 57 stages at once), the skin and fighter name, the rarity and its price or "Owned"; Legendary skins glow
(a gold border). One skin you do not own is the **Skin of the day**, 30 % off (for example 300 C
becomes 210 C), shown first with a ribbon; it changes every day (the local day) and stays the same
all day, also after you buy it (it then shows "Owned"). **Buy** takes the credits, pops "NEW SKIN!"
and offers **Wear it** or **Later**. Without enough credits the button is disabled and says "Need N
more C". A skin of a locked fighter says "Unlock <fighter> first" and cannot be bought until the
fighter is unlocked.

On the **fighter screen**, a skin you do not own shows a lock and its price. Tapping it still shows
it on the 3D fighter (try it on), but **Select** is replaced by **Buy · N C** (the daily price for
the skin of the day); after buying, **Select** works.

The hacks: with `OPENSESAME` every skin counts as owned; with `INFINITY` buying is free ("Buy ·
free") and the saved credits do not change. A skin bought while a hack was on stays owned when the
hack turns off or is reset; a skin only worn under `OPENSESAME` is Default again when it ends.
Owned skins are saved at once. A save from before the Shop (no owned skins in it) keeps the skins
it had chosen as owned.

The prices and the 30 % discount are in `game/shop.gd` (`Shop`). The skin of the day is the day number modulo 57. To run only some tests, for
example `.\tools\test.ps1 -Select shop` runs every test script with "shop" in its name (also `-Select skin_extras`, `-Select other_skins`, `-Select picture`).

## Accounts and reset

Up to **five accounts** share one device (S1–S6 of spec 15). **Account** (the person icon and the
name in the top bar of the home screen; under it on a tall screen) opens a list: a tap on an
account switches to it, so two taps from home change the player; the pencil renames an account;
**Add account** asks for a name (1–16 characters, not used by another account, any letter case)
and makes it the current one with 500 credits, no trophies, only the start fighters and the
browser's language. The sixth account is refused with "You can have up to 5 accounts". Accounts
cannot be deleted. An account has its own credits, trophies, power levels, unlocked fighters,
owned and worn skins, chosen fighter, **created fighters**, **active hack codes**, Settings choice and
**language**. A game saved before accounts (`hack_star_save`) becomes the first account,
**Player 1**, with everything it had; the old save is left unchanged.

**Reset coins and trophies** (in Settings, after a question) puts the current account back to the
start: 0 credits, 0 trophies, power level 1, only the start fighters (Marina included), no bought
skins, Default skins worn, Blaze chosen. The name, the language, the hack codes, the Settings
choice and the created fighters (with 0 trophies and power 1) stay, and other accounts are not
touched.

**Saved:** one file with all accounts, format version 4. In the browser it is the page's
`localStorage` item `hack_star_accounts`; on the computer `hack_star_accounts.json` in
`%APPDATA%\Godot\app_userdata\Hack star\`. Two tabs merge per account (unions of unlocked fighters,
skins, hacks and created fighters; the higher trophies and power levels); credits are merged by
their change (a payment in one tab is not given back by another one). Code: `Accounts`,
`Progress` and `AccountsData` in `game/`, the autoload `Profile` (`scenes/autoload/profile.gd`:
add, rename, switch, reset, language, create and change a fighter) and `GameState`. Tests:
`-Select accounts`, `-Select progress`, `-Select game_state_accounts`, `-Select profile`,
`-Select accounts_panel`, `-Select home_account`, `-Select settings_account`, `-Select save_tabs`.

## Create a fighter

The Fighters list has a **Create a fighter** card. The creator (`scenes/creator.tscn`) takes a
name (1–12 characters), one of the five types, a main and a second colour (eight each), one of
five heads, one of five bodies, hands (Round, Fists or Claws) and legs (Feet, Springs or Wheels),
with a live 3D preview; the first choice of each part is the drawing every created fighter had
before, so older fighters look the same. The first fighter is free and usable
at once: it has trophies, power levels and a skin (Default) like any fighter, and can be chosen
for Training, matches and rooms. The fighter screen of a created fighter has **Change** (a
change costs 500 C; trophies, power and skin stay). More than one created fighter needs the hack
code `CREATOR`: with it active the card stays and each extra fighter costs 500 C (free with
`INFINITY`), up to 15; when `CREATOR` ends the extras stay but are locked until it is entered
again ("Active again when you enter the CREATOR code"). A created fighter is one row of data on the
account (`CreatedFighters`, ids `custom`, `custom-2` … `custom-15`); its 3D model is built from the
look by `CreatedModel` (`scenes/shapes/created_model.gd`); in a room it travels as its id with the
look code (`L<type><head><body><main><second>`, or the longer form with the hands and legs when they are not the first choice) as the skin and its name, which the unchanged
server accepts. Friends see it, with the worn skin's parts and colours; a friend on a previous version sees Blaze instead of an error.

**Skins of your own.** A created fighter can have up to **five skins** of its own (`CreatedSkins`): on its screen, **Make a skin** opens the creator with the same rows (colours and parts; the type stays the fighter's), **Save skin** is free, **Change skin** and **Delete skin** (after a question) too, and the skins are "Skin 1" to "Skin 5" in the player's language. They are never bought; a skin is worn at home, in matches and in rooms like any other, and deleting the worn one puts Default back. Tests: `-Select created_skins`, `-Select creator_skin`, `-Select fighter_screen_created_skins`, `-Select profile_skins`, `-Select room_skins`.

**Saved at once.** Every change — a skin, a fighter, a Settings tap, a purchase — is saved when it is made, so closing the game loses nothing; an unfinished match gives nothing and is not resumed. In the browser the game asks the browser to keep its data (`navigator.storage.persist()`), and if the browser refuses to save (a private window or a full storage) a notice says so once per visit. The device's choices — the Music switch, the track and developer mode — are saved for the device, not for an account (an optional `device` block of the version 4 save). The version shown in About is `application/config/version` in `project.godot`: raise it for each release. Tests: `-Select saving_everything`, `-Select save_guard`, `-Select save_store_blocked`, `-Select device`. Tests: `-Select created`, `-Select creator`, `-Select create_card`,
`-Select fighter_list_created`, `-Select match_created` and `-Select room_created`.

## Languages

The game speaks **English, German, Swiss German (Zurich German), Spanish and Italian**. A new account
takes the browser's language (`navigator.languages`; Swiss German for `gsw`, `gsw-*` and `de-CH`;
English when none is known; on the computer `OS.get_locale()`). **Settings** has one button per
language, and the choice belongs to the account; it switches every open screen at once. Fighter
names, skin names, the hack codes, the title "Hack star", numbers and "C" are not
translated; the 13 world names and the three size names are (for example Himmelsinseln, Islas del
Cielo).

**How to add or change a text.** The texts are plain GDScript, one file per area in
`game/i18n/<area>.gd` (`common`, `accounts`, `creator`, `hacks`, `home`, `settings`, `types`,
`fighters`, `shop`, `info`, `help`, `vocab`, `match`, `friends`, `toasts`, `qr`, `worlds`), each with five
dictionaries `EN`, `DE`, `GSW`, `ES` and `IT`, registered in `Strings.AREAS`. A key is
`area.thing`; `{name}` is a placeholder and `key.one` / `key.other` are the two forms of a count.
In code write `Strings.t("area.thing", {"name": value})` (never a text between quotes: the test
`tests/test_no_hardcoded_text.gd` fails for a screen or a rule that has one) and in a screen put the
texts in `_apply_texts()`, called in `_ready` and on `Profile.language_changed`. Add the key to
**all five** dictionaries with the same placeholders (`tests/test_strings.gd` checks every key in
every language, and that the font has every character). **To add a language:** add its id and its
name to `Languages.IDS` and `Languages.NAMES`, a dictionary for it in every area, the detection
rule in `Languages.from_locales`, and the language button appears in Settings. Tests:
`-Select languages`, `-Select strings`, `-Select hardcoded`, `-Select translated` and `-Select new_screens_languages` (the creator, the accounts panel and the list at five sizes in `en`, `de` and `gsw`).

## Music and the developer page

**The repository has no music.** Music is made for the project or uses a free licence (CC0 or
CC BY, credited in the game's About panel). No track, no track list and no choice is committed,
and no document of the repository names a track: every developer adds their own tracks on their
own computer, in the git-ignored folder `hack_star_godot/assets/music/` (listed in `.gitignore`;
Godot imports only files inside the project):

| Path | What |
|------|------|
| `assets/music/tracks.json` | The chosen tracks (up to ten): a JSON array of `{id, title, author, licence, source, file, credit?}`; the game reads it |
| `assets/music/<file>.mp3` | The chosen tracks' files (Godot imports them) |
| `assets/music/dev/candidates.json` | The candidates (up to 15): `{"tracks": [{…, "chosen": true or false}]}` |
| `assets/music/dev/files/<file>.mp3` | The candidates' files; `dev/` has an empty `.gdignore`, so they are never imported or exported |

No folder, no list or no file is never an error: the game is silent. The tests do not read the
folder (they use fake lists and a temporary folder), so a clean checkout passes.

**Recommended licences.** Use music made for the project, **CC0**, or **CC BY** with its version
(for example CC BY 4.0). CC0 needs nothing; CC BY needs the credit the source asks for, shown in
the About panel with the title linked to its source and the licence linked to its official
Creative Commons page. Never use a licence that forbids commercial use (NC) or changes (ND) or asks
for share-alike (SA), and never a track that copies or samples an existing recording, melody or
lyrics. The developer page refuses a track with any other licence; that is a format check, not a
licence review.

**How a new track is checked.** Read the licence on the track's source page (not only in the
listing), save a dated copy of that page (for example a PDF or a screenshot, kept outside the
repository), copy the exact credit the source asks for, and only then add the track. Whoever adds
a track is responsible for it.

**In the game.** **Settings** has the **Music** switch (on the first time, kept for the whole
device and all its accounts) and one button per chosen track; the chosen track plays during every
match (Training, against bots and with friends), starts with the match, stops when it ends or the
player leaves, and pauses while the browser tab is hidden. **About** (Settings) shows the name and
version, the credits of the chosen tracks, a note that the tracks are unchanged and not under the
MIT licence, and the MIT licence of the game. The web export ships the chosen tracks and
`tracks.json` of the computer that exports and is silent when that computer has none
(`export_presets.cfg` keeps `assets/music/dev/*` out).

**Developer mode and the developer page.** **Developer mode** in Settings asks for the developer
code (the same code as the QR page; a wrong code shows a message) and stays on for the device
until it is switched off. In developer mode Settings shows **Developer page**. The page (English
only) has one section per topic — **Music** now — and lists each candidate with its title, author,
source, licence and credit, whether it is chosen, and **Play/Stop**, **Choose/Unchoose** and
**Delete** (a chosen track cannot be deleted first); it also has a ready-to-copy request text for
the AI assistant that finds more candidates (the moods, the licences, at most 15 candidates).
Open it from Settings in developer mode, or run the game with it:

```powershell
godot --path hack_star_godot -- --dev
```

(in the web export the address `/?dev` does the same, and asks for the code first). **The music
tools — Play, Choose, Delete — work only in the desktop run from the project folder** (the editor's
Play or `godot --path hack_star_godot`): a web export, an exported game and another device, for
example an iPad on the same Wi-Fi, show the list and the request text and no buttons. Tests:
`-Select music`, `-Select about`, `-Select developer`, `-Select dev_page`, `-Select dev_folders`.

## Commands

Run them from the `hack_star_godot` folder.

| Command | What it does |
|---------|--------------|
| `.\tools\check_tools.ps1` | Checks the pinned versions of Godot, the export templates, gdtoolkit, GUT and ProtonScatter |
| `.\tools\test.ps1` | Runs the GUT tests headless (without the editor); fails if a test fails. Use it, not the editor's GUT panel: only this script sets the pre-run hook (`tests/pre_run_hook.gd`) that keeps the tests off your save file and cleans up between the test scripts (it frees a scene a script left in the tree and puts the window size, the room connection, the clock and the language back, and prints `[hook] leftover node freed after <script>` so you see which script forgot to clean up; a test that shows a scene still restores `tree.current_scene` and `tree.root.size` itself). `-Select <text>` runs only the test scripts whose name contains the text, for example `.\tools\test.ps1 -Select economy`; it is quicker while you work on one part, but a Step is finished with the whole suite. Give one specific name (a broad text such as `screen` matches many scene tests and can take very long) |
| `.\tools\lint.ps1` | Runs `gdlint` and `gdformat --check` on `game/`, `scenes/` and `tests/` |
| `.\tools\export_web.ps1` | Exports the game for the web into `build\web\` |
| `.\tools\serve_web.ps1` | Serves `build\web\` on port 8060 and forwards `/api` to the hack server; options in [Run the hack server and the web game](#run-the-hack-server-and-the-web-game) |
| `.\tools\test_rooms_e2e.ps1` | Runs the room tests of `tests\e2e` against the real Python server (see [Play with friends](#play-with-friends)); not part of `test.ps1` |
| `.\tools\bake_world.ps1` | Bakes Glimmer Isles: rebuilds the ProtonScatter scene `scenes/worlds/glimmer_isles/scatter_source.tscn` with its fixed seeds and writes `baked.tscn`, the only file the game loads (see below) |

### How to change Glimmer Isles

The props of Glimmer Isles are placed with the ProtonScatter addon, but the game never runs the
addon (it would rebuild on a thread, which the single-threaded web export cannot do): it loads the
baked result.

1. Open `scenes/worlds/glimmer_isles/scatter_source.tscn` in the editor and change a scatter (its
   boxes, modifiers or seed), or change a prop in `scenes/worlds/glimmer_isles/props/`. The
   crystal-ridge and fern-patch boxes follow `game/glimmer_isles_layout.gd`: move them together
   with the layout.
2. Run `.\tools\bake_world.ps1`; it writes `scenes/worlds/glimmer_isles/baked.tscn`.
3. Run `.\tools\test.ps1` (`tests/test_glimmer_isles.gd` checks that every ridge and patch has its
   props, no prop stands on a start point and the baked file needs no addon) and commit both
   scenes.

### How to turn a drawing into a fighter

A child's drawing can become a fighter of the game, built by Claude via Copilot from shapes:
how to photograph it (privacy first), where to put the photo, the exact request to Claude and
what the result can and cannot be are in [docs/drawing_to_fighter.md](docs/drawing_to_fighter.md).
A drawing can also join as an animated picture fighter, like Flarekid, Echo and MagMax: how they
work and how to add one from a delivery of 12 frames, a card, a hero picture and a projectile are in
[Picture fighters](docs/drawing_to_fighter.md#picture-fighters-flarekid-echo-magmax).
A picture fighter can also be rebuilt as a 3D fighter of shapes, as Echo became **Beatbolt2**:
measure the pictures, sample their colours, build from shapes and compare in rounds — see
[Beatbolt2](docs/drawing_to_fighter.md#beatbolt2-a-picture-fighter-rebuilt-from-shapes).

For a 3D model with a skeleton and animations made with other tools (Google Flow → Meshy →
Claude in Godot), the recommended workflow, the facts and terms of each tool (licence first) and
the limits a model must meet to join the game are in [docs/drawing_tools.md](docs/drawing_tools.md).

## Run the hack server and the web game

The hack codes are checked by the FastAPI server in `server/` (the same server as the Svelte
game). Run it in its own PowerShell window, from the `server` folder of the repository:

```powershell
cd ..\server
uv run hack-star-server
```

It listens on port 8180. Keep it running. Then, in the `hack_star_godot` folder:

```powershell
.\tools\export_web.ps1
.\tools\serve_web.ps1
```

`serve_web.ps1` serves the web export on port 8060 and forwards every `/api` request to the
server, so the page and the server share one address and the game needs no setup. It prints the
addresses to open: this computer (`http://localhost:8060`) and, for an iPad or a phone on the
same Wi-Fi, `http://<this computer's IPv4 address>:8060`. It runs until you press Ctrl+C.

| Option | Default | What |
|--------|---------|------|
| `-Port <n>` | `8060` | The port of the web game |
| `-ApiUrl <url>` | `http://127.0.0.1:8180` | Where the hack server listens; `/api` requests go there |
| `-Https` | off | Serves `https://` with a self-signed certificate, made once into `build\cert\` (git-ignored). The camera of the browser needs `https://` on an iPad or a phone; the browser warns once, so accept the certificate |

Without the server the game says "Can't reach the hack server" and `/api` answers 502. Windows
may ask to allow Python through the firewall on private networks.

## Hack codes

On the home screen, **Hack** opens the hack screen. Type a code and press **Use code** (or Enter), or
press **Scan QR code** and point the camera at a QR code (in the browser). The server checks the
code; any letter case and spaces around it are fine. The world-coin codes (see
[Worlds, sizes and world coins](#worlds-sizes-and-world-coins)) are checked in the game and are
not in this table; they are printed on the QR page.

**Scan QR code** works only in the browser version, where the browser has a camera. Elsewhere
(the desktop run) the button is disabled and a line says "Camera scanning works in the browser
version — type the code here". To scan:

- **On this computer:** run `.\tools\export_web.ps1`, then `.\tools\serve_web.ps1` (with the
  server running), and open `http://localhost:8060`. The browser allows the camera on `localhost`.
- **On a phone or an iPad:** run `.\tools\serve_web.ps1 -Https` and open the `https://` address it
  prints; accept the self-signed certificate once (see [Play on an iPad or a phone](#play-on-an-ipad-or-a-phone)).

The desktop run (F5, or `godot --path .`) shows the hint and the code is typed (Godot 4.7 has no
webcam on Windows).

| Code | Hack | Effect |
|------|------|--------|
| `INFINITY` | Unlimited credits | Credits never run out (the home screen shows ∞) |
| `OPENSESAME` | Unlock everything | Every fighter and every skin is unlocked |
| `POWER22` | Power 22 | Power levels go up to 22 instead of 11 (shown as "Power 7 / 22") |
| `HYPERCHARGE` | Hypercharge | Your Super charges 3 times faster and every Super is a Hypercharge (bots are not affected; read when the arena starts) |
| `CREATOR` | Creator | Lets you create more than one fighter: with it active the Create card stays and each extra fighter costs 500 C, up to 15 (see [Create a fighter](#create-a-fighter)) |

A hack never changes trophies, unlocks or power levels by itself; turning all hacks off brings the
normal rules back. `INFINITY` makes unlocking and upgrading free, and `POWER22` raises the upgrade
limit and lets the higher levels count in matches (see [Credits, unlocking and power
levels](#credits-unlocking-and-power-levels)); `HYPERCHARGE` changes the Super in Training and in a
match (see [Super and Hypercharge](#super-and-hypercharge)). The hack screen and the QR page show the
game's own, translated name and description of each hack (the server's text of `CREATOR` is not
used). Hacks belong to the **account** that entered them.

**QR codes:** the QR page asks for a **password** first (`M6D2`, exact letters; the constant
`PASSWORD` in `game/qr_password.gd`), so the printed codes stay with the parents. A wrong password
says "Wrong password", shows no code and does not even ask the server for the codes; leaving the
page and opening it again asks again. It is a hurdle for children, not security: the password and
the codes are in the public source. Open the QR page from the Wi-Fi address of this computer
(`http://<this computer's IPv4 address>:8060`), not from `localhost`: the game puts the address
of the page into every QR code, and a phone cannot open `localhost`. The **QR codes** button on the hack screen opens a page with a QR code for each
code. Scan it with the camera app or with **Scan QR code** in the game: the link opens the game
with the code, which is redeemed once. **Save image** saves the picture as a PNG (a download in
the browser, or a file in the user folder on the computer), for printing.

**How long a code lasts:** `INFINITY`, `OPENSESAME`, `HYPERCHARGE` and `CREATOR` stay on for 3 days after they are entered,
then turn off by themselves; `POWER22` stays on for ever. Entering a 3-day code again while it is on
starts a new 3 days. A code that is on when this version first opens gets its 3 days from that
moment. The times are the server's (`duration_seconds` in `server/src/hack_star_server/hacks.py`).

**Time left:** the hack screen lists each active hack with how long it stays on, for example
"Unlimited credits · 2 days 5 hours left", "Hypercharge · 3 days left" or "Power 22 · Lasts for
ever". Whole hours are shown, rounded down; under an hour it says "Less than 1 hour left". The times
are refreshed every minute while the screen is open.

**When a code turns off:** it goes off by itself. The game checks at the start, when it comes to the
front and every 30 seconds. What was gained or chosen stays: trophies, power levels, the fighters
unlocked without the code (also a fighter bought while a code was on) and the skins bought (also
while a code was on). A fighter that only OPENSESAME unlocked is locked again, and so are the skins it made usable (a skin worn only under it is Default again); if
it was the chosen fighter, the Home screen shows another unlocked fighter. A match that is running
keeps the fighter it started with and gets its trophies. **Turn all hacks off** does the same at once.

**Two tabs:** the game can be open in several tabs of the same browser and address (for example a
hack QR code opened in a new tab). A hack, trophies, unlocked fighters or owned skins gained in one tab are kept
when another tab saves, because each save first merges the newer save of the other tab. A tab that
comes back to the front shows the others' changes without a reload. The accounts, their progress, hacks and created fighters are merged per account (see [Accounts and reset](#accounts-and-reset)); credits are merged by their change, so a payment in one tab is not given back by another; the chosen fighter and skin, the name, the language and the Settings choice come from the tab that saved last.

**Known limitation (two tabs):** a hack turned off in one tab (**Turn all hacks off**) can come
back when another tab, which has not come to the front since, saves: the merge of hacks is a union.
Turning all hacks off in a single tab works; with two tabs open, turn them off in the tab you
use and reload the other one first.

**Saved:** the accounts, each with its progress and its active hacks, in one save (format version 4): the trophies,
power levels, unlocked fighters, owned skins, credits, created fighters, the language, the Settings choice (bot level and number of bots), and the hacks, each with the time it turns off. The game
saves each change at once.
In the browser the save is in the storage of this address (`localStorage`, key
`hack_star_accounts`), so it is kept on the same device and browser only, and every tab of that address
shares it; on the computer it is the file `hack_star_accounts.json` in
`%APPDATA%\Godot\app_userdata\Hack star\`. The old save (`hack_star_save`) is read once, only when there is no accounts save, and is never changed. To clear
the hacks only, press **Turn all hacks off** on the hack screen and confirm. To start an account over, use **Reset coins and trophies** in Settings. To start fresh (the
sample progress, no hacks), delete that file while the game is closed, or in the browser clear
the site's data for this address.

## Play on an iPad or a phone

1. Connect the iPad and the computer to the same Wi-Fi.
2. Start the server (see [Run the hack server and the web game](#run-the-hack-server-and-the-web-game)),
   then on the computer: `.\tools\export_web.ps1`, then `.\tools\serve_web.ps1 -Https`. It prints
   an address such as `https://192.168.1.20:8060`.
3. If Windows asks, allow Python through the firewall on private networks.
4. On the iPad, open that address in Safari and accept the self-signed certificate once. Without
   `-Https` the page works, but the in-game camera does not (the browser needs `https://`); typing
   a code still works.
5. Check landscape and portrait, the touch joystick, and a hack code typed and scanned. For the
   frame rate, open **Info**, switch on **Show FPS (play-test)**, go back and start a match with
   4 fighters (**Play**) in the canyon and in Glimmer Isles: the label top-right should show 30
   or more.

To play a match together with friends on their own iPads or phones, see
[Play with friends](#play-with-friends).

## Play with friends

Up to three players (a host and 2 friends) play one match together, each on their own device, in
a **room** on the server in `server/`. Everything stays on your Wi-Fi.

**How to play together**

1. Start the hack server and the web game as in
   [Run the hack server and the web game](#run-the-hack-server-and-the-web-game):
   `uv run hack-star-server` in `server`, then `.\tools\export_web.ps1` and `.\tools\serve_web.ps1`
   (with `-Https` if a device should scan QR codes with its camera). The same address serves the
   game and the rooms (`/api/rooms`), so nothing else is to set up.
2. On **every** device open the game at the computer's **Wi-Fi address** that `serve_web.ps1`
   prints (such as `http://192.168.1.20:8060`), **not** `localhost`: a friend's device cannot
   reach the computer's `localhost`. Allow Python through the firewall on private networks.
3. The host opens **Settings** first and chooses the bot level and the number of bots (the match
   has that many fighters, 4 with the default; always at least one bot). The friends take the
   places of bots.
4. The host presses **Play with friends** on the home screen and **Create a room**. The lobby
   shows a **4-letter code**, a **QR code** and the players with their fighters.
5. A friend opens **Play with friends**, types the code and presses **Join** (or **Scan** to read
   the QR code with the camera, or opens the link the QR code holds: the game address with
   `?room=CODE` joins at once). A room holds the host and up to **2 friends**.
6. The host presses **Start** (friends are optional). Everyone sees the same match. After the
   match **Play again** takes everyone back to the lobby for another one; **Home** leaves the room.

**Rules of a room match.** The friends are on the host's **team** against the bots; shots, blasts
and dashes do not hurt teammates. The team wins when only teammates are left and loses when all
of them are out; the timer and overtime are the host's. If a **friend** leaves or loses the
connection, a bot takes their fighter and the match goes on. If the **host** leaves, the match
ends as a draw for the others. Each kid's trophies and credits for the result are saved on their
**own device** (nothing about a room is saved), and hacks work only on the device that entered
them (the HYPERCHARGE hack gives only that kid's fighter the always-on Hypercharge).

**How it works.** The **host's device** is the only one that runs the match (the rules, the bots,
the shots, the damage, the Supers, the timer): it sends its state 20 times a second, and the
friends' devices show it, with smooth motion between the updates. A friend's own fighter walks at
once on its own device and sends its position, shots and Supers to the host. The server only keeps
the rooms and passes the messages; it never looks at the match, and **the server is unchanged**
(the Godot game talks to the same `/api/rooms` WebSocket as the Svelte game). Rooms of the Godot
game and of the Svelte game do not mix (the messages have another content and a version `v`, so a
device of the other game is refused with "This room is from another version of the game"). The
messages and formats are described in [docs/architecture.md](docs/architecture.md).

**Network and limits.** The game opens one connection, to the address the page came from, and
sends nothing anywhere else; there is no login. Devices on **another network** cannot join, and the
server must run on the computer whose address the page came from. A room cannot be joined after
the host has started the match, and a friend whose connection dropped does not rejoin (a bot plays
on). A created fighter goes to the room with its look and its name (a friend sees it), and a friend's own created fighters never clash with yours.

**Tests.** `.\tools\test.ps1` needs no server or network: a `FakeRoomServer` in `tests/support/`
models the server. To run only the room tests: `-Select room_protocol`, `room_link`, `room_state`,
`room_transport`, `room_client`, `room_start`, `room_host`, `room_snapshot`, `snapshot_buffer`,
`teams`, `match_team`, `match_room_host`, `guest_arena`, `friends_screen`, `home_friends`,
`lobby_screen`, `result_room` and `screen_sizes_friends` (not the broad `-Select screen`). To be
sure the model is right, `.\tools\test_rooms_e2e.ps1` runs the same room scenarios of
`tests\e2e` against the **real server**: it starts `uv run uvicorn hack_star_server.app:app` on
port 18180 (not 8180) from `server`, waits for `/api/health`, runs Godot with
`-gdir=res://tests/e2e -gprefix=e2e_`, and always stops the server again. It needs `uv` and the
server's packages (`cd server; uv sync`), takes a few seconds, and is **not** part of `test.ps1`,
`lint.ps1` or `export_web.ps1`: run it when you change the room messages or the server.

## Controls

- **Computer:** WASD or the arrow keys move the fighter. **Space** shoots with the fighter's type's
  attack (a fan, a lobbed shot, a long or short range; see [Fighters and types](#fighters-and-types)): hold it to keep firing
  (the shots come with a short cool-down). Space shoots at the nearest target in range (in a match,
  the nearest bot; in Training, the nearest dummy), or straight ahead when none is in range.
  **E** or the **right mouse button** fires the Super when it is full (see
  [Super and Hypercharge](#super-and-hypercharge)), aimed like Space. The mouse never shoots and
  never aims with its cursor; the right button is only the Super, and the browser's own context
  menu does not open over the game.
- **Start hint:** when Training or a match starts, a short hint (Move, Shoot, Super and "View: V or 1-8,
  light: L and K, colours: C" on their own lines, then "More in Info") shows at the bottom of the
  screen and fades out after a few seconds; it does not block the game.
- **iPad and phone:** the left touch joystick (bottom-left) moves the fighter. The right stick
  (bottom-right) aims and fires: drag it past the dead zone to fire that way, or tap it to fire at
  the nearest dummy in range (straight ahead when none is in range; in a match, the nearest bot).
  A thin line on the ground shows the aim while the stick is dragged. Both sticks appear only on a touch screen.
  The **Super button** (a round button above the right stick, with a charge ring around it) fires
  the Super when it is full; if the right stick is held past the dead zone the Super flies that
  way, else at the nearest target. The start hint stands above the sticks and names the sticks
  and the Super button.
- **Info:** the "How to play" section of the Info page repeats these controls and the rules.
- **Camera views:** in Training and a match **V** switches to the next view — **Classic** (the
  default, the angled view from above), **Close** (nearer), **Behind** (low, behind the fighter,
  looking up the arena), **Overview** (high above, the whole arena), **Low** (at the fighter's
  head height, looking past him up the arena), **Side** (from the side of the arena, looking
  across it), **Diagonal** (high, from a corner at 45°) and **Cinematic** (behind and above,
  swinging slowly to and fro) — and **1**–**8** (also on the number pad) choose one directly, also
  during the countdown. In every view the keys and the sticks move the fighter by the screen (up is
  up the screen) and the shots fly that way. The name shows briefly at the top; the view is kept
  while the game is open (not saved). Touch players keep Classic.
- **Colours:** in Training and a match **C** switches to the next colour variation — **1 Original**
  (the colours before the Glimmer Isles palette, to compare), **2 Glimmer** (the default), **3
  Lagoon** and **4 Glow night** — in both worlds, also during the countdown; the lighting preset,
  the boost and the view stay. The number and name show briefly at the top ("Colours 2:
  Glimmer"); the choice is kept while the game is open (not saved). Touch players keep Glimmer.
- **Lighting:** in Training and a match **L** switches to the next lighting preset — Bright day
  (the default), Golden sunset, Neon night, Candy pop and Classic (the light before the spec 09
  reopening, to compare) — and **K** switches an extra saturation boost on or off, on top of any
  preset. The name shows briefly at the top; the choice is kept while the game is open (not saved).
  The lighting applies on top of the colour variation.
- **Dummies:** in Training three straw dummies stand in the arena. A shot takes off part of the health bar
  and shows the damage number; a dummy that breaks apart comes back with full health after 5 s.
- **Bushes:** in a cactus patch the fighter turns see-through, so you can look at the ground
  and the cacti behind it. Shots stop at the rocks and walls, and at the dummies and fighters (a
  Thrower's shots and every Super except the Speedy's dash go over or through the rocks and walls).
- **Back** (top-left) returns to the home screen.
- **Entrance:** a click, a touch or a key (for example Space) skips the entrance of the home screen.
- **Frame rate:** hidden for players; with **Info → Show FPS (play-test)** switched on, the label
  top-right of the arena shows the frames per second.

## Resources outside the folder

| Resource | Where it lives | In git? |
|----------|----------------|---------|
| Art | Built in code from simple shapes with toon shaders (fighters, arena, Glimmer Isles); the icons in `assets/icons/` (Kenney, CC0) | Yes |
| Fonts | `assets/fonts/LilitaOne-Regular.ttf` (OFL) for titles, buttons and numbers; Godot's default font for body text | Yes |
| Drawing photos | `%USERPROFILE%\hack_star_drawings\` ([drawing to fighter](docs/drawing_to_fighter.md)) | No, never committed |
| Music | `assets/music/` in this folder; Godot only imports files inside the project | No, git-ignored: the repository has no music |

Music is made for the project or uses a free licence (CC0 or CC BY, credited in the game's About
panel). It is never committed: see [Music and the developer page](#music-and-the-developer-page)
for the local folder and how a track is checked. Every file with a licence is listed in
[LICENSES.md](LICENSES.md).

## Specs

The ordered list of the specs is [.specs/features/README.md](.specs/features/README.md). The MVP
is specs 03–08, and the order follows the feature list. Work through it from the first spec
that is not closed: **S0** (check each statement against the game as built so far),
`REQUIREMENTS:` if a statement does not fit, then `PLAN:` → `IMPLEMENT:` → `REVIEW:` →
`CLOSE:` with the root kit's commands. The Godot specs live in `hack_star_godot/.specs/`, not in
the root `.specs/` (see [AGENTS.md](../AGENTS.md)).

Specs of this game are in `hack_star_godot/.specs/features/`. The rule for them is in
[AGENTS.md](../AGENTS.md): a new Godot spec goes into `hack_star_godot/.specs/features/`, and
its reviews, changes and costs go into `hack_star_godot/.specs/`, never into the root `.specs/`.
The root kit's prompts are used, with the GDScript rules in
`hack_star_godot/.specs/guidelines/gdscript.md` and the Godot checks above instead of
`pytest` or `npm`.

Costs are measured from the repository root, with the kit's scripts. The cost list is built
like this:

```powershell
cd ..
.specs\kit\tools\costs_ledger.ps1 -Root hack_star_godot -CostsLink ../../.specs/kit/COSTS.md
```

For a stage's cost, run `.specs\kit\tools\usage.ps1` from the same folder.

The rooms of [Play with friends](#play-with-friends) are specified in
[spec 14](.specs/features/done/2026_11_22_14_play_with_friends_spec.md); the check of its last Step
also runs `.\tools\test_rooms_e2e.ps1`. Accounts, created fighters, new fighters and skins, and
the languages are specified in
[spec 15](.specs/features/done/2026_11_22_15_accounts_fighters_and_languages_spec.md). The worlds, sizes
and world coins are specified in
[spec 18](.specs/features/done/2026_11_22_18_worlds_and_world_coins_spec.md).

`hack_star_godot/.specs/spec-nx.json` holds only a copy of the root `cost` block. Keep the two
`cost` blocks equal when you change them.

## Licence and disclaimer

Hack star is open source under the [MIT licence](../LICENSE), © 2026 Martin Nordio and Mattia
Nordio. The licences of the third-party parts (the Godot Engine and GUT) are in
[LICENSES.md](LICENSES.md).

Hack star is an independent fan project. It is not affiliated with, endorsed, sponsored or
approved by Supercell, and it contains no Supercell code, art, sound or other content. All
trademarks belong to their owners.
