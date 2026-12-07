# Godot specs — ordered list

The specs of the Godot game, in the order they are worked on. 01, 02 and the first 09 (Better
Graphics) are Godot specs; 03–18 are the finished specs of the Python + Svelte game, moved here with their requirements
only (Part 1), numbered in the order the features were built
([2026_11_21_02_move_specs_to_godot_spec.md](done/2026_11_21_02_move_specs_to_godot_spec.md)).
Each spec only needs features of specs with a lower number. Two specs carry **09**: Better Graphics, a new Godot spec, was put in front of Unlock and Upgrade after the moved specs had their numbers; the numbers stay as they are (file names, links and issues use them), and Better Graphics comes first.

The MVP is specs 03–08 (features F0–F5, statement S8); the order follows the feature list.

**How to work through it:** take the first spec that is not *closed*, then
1. **S0** — check each statement against the Godot game as built so far and the Godot
   architecture (`hack_star_godot/docs/architecture.md`, spec 03);
2. `REQUIREMENTS: <spec file> — …` if a statement does not fit (and to answer open questions);
3. `PLAN:` → `IMPLEMENT:` → `REVIEW:` → `CLOSE:` with the root kit (`.specs/kit/`, see
   `AGENTS.md`).

Update the status of a spec here whenever it changes.

**Status:** *to move* (not moved yet) · *requirements* · *planned* · *implemented* · *closed*.

| Order | Spec | Moved from | Status |
|-------|------|------------|--------|
| 01 | [Godot Setup and First Game](done/2026_11_21_01_godot_setup_and_first_game_spec.md) | — (Godot spec) | closed |
| 02 | [Move Specs to Godot](done/2026_11_21_02_move_specs_to_godot_spec.md) | — (Godot spec) | closed |
| 03 | [MVP and Architecture](done/2026_11_21_03_mvp_and_architecture_spec.md) | [2026_11_12_mvp_and_architecture_spec.md](../../../.specs/features/done/2026_11_12_mvp_and_architecture_spec.md) (#1) | closed |
| 04 | [Basic UI](done/2026_11_21_04_basic_ui_spec.md) | [2026_11_12_basic_ui_spec.md](../../../.specs/features/done/2026_11_12_basic_ui_spec.md) (#2) | closed |
| 05 | [Hack Codes](done/2026_11_21_05_hack_codes_spec.md) | [2026_11_12_hack_codes_spec.md](../../../.specs/features/done/2026_11_12_hack_codes_spec.md) (#3) | closed |
| 06 | [Graphics Demo](done/2026_11_21_06_graphics_demo_spec.md) | [2026_11_12_graphics_demo_spec.md](../../../.specs/features/done/2026_11_12_graphics_demo_spec.md) (#4) | closed |
| 07 | [First Match](done/2026_11_21_07_first_match_spec.md) | [2026_11_12_first_match_spec.md](../../../.specs/features/done/2026_11_12_first_match_spec.md) (#5) | closed |
| 08 | [Trophies](done/2026_11_21_08_trophies_spec.md) | [2026_11_12_trophies_spec.md](../../../.specs/features/done/2026_11_12_trophies_spec.md) (#6) | closed |
| 09 | [Better Graphics](done/2026_11_21_09_better_graphics_spec.md) | — (Godot spec) (#35) | closed |
| 09 | [Unlock and Upgrade](done/2026_11_22_09_unlock_and_upgrade_spec.md) | [2026_11_12_unlock_and_upgrade_spec.md](../../../.specs/features/done/2026_11_12_unlock_and_upgrade_spec.md) (#7) | closed (without review) |
| 10 | [Skins Shop](done/2026_11_22_10_skins_shop_spec.md) | [2026_11_12_skins_shop_spec.md](../../../.specs/features/done/2026_11_12_skins_shop_spec.md) (#8) | closed (without review) |
| 11 | [Overtime and Match Options](done/2026_11_22_11_overtime_and_match_options_spec.md) | [2026_11_12_overtime_and_match_options_spec.md](../../../.specs/features/done/2026_11_12_overtime_and_match_options_spec.md) (#9) | closed (without review) |
| 12 | [Super and Hypercharge](done/2026_11_22_12_super_and_hypercharge_spec.md) | [2026_11_12_super_and_hypercharge_spec.md](../../../.specs/features/done/2026_11_12_super_and_hypercharge_spec.md) (#11) | closed (without review) |
| 13 | [More Fighters](done/2026_11_22_13_more_fighters_spec.md) | [2026_11_12_more_fighters_spec.md](../../../.specs/features/done/2026_11_12_more_fighters_spec.md) (#10) | closed (without review) |
| 14 | [Play with Friends](done/2026_11_22_14_play_with_friends_spec.md) | [2026_11_12_play_with_friends_spec.md](../../../.specs/features/done/2026_11_12_play_with_friends_spec.md) (#12) | closed (without review) |
| 15 | [Accounts, Fighters and Languages](done/2026_11_22_15_accounts_fighters_and_languages_spec.md) | [2026_11_13_accounts_fighters_and_languages_spec.md](../../../.specs/features/done/2026_11_13_accounts_fighters_and_languages_spec.md) (#15) | closed (without review) |
| 16 | [Bug Fixes](done/2026_11_21_16_bug_fixes_spec.md) | [2026_11_14_bug_fixes_spec.md](../../../.specs/features/done/2026_11_14_bug_fixes_spec.md) (#17) | closed (reopened 2026-11-22 for the author's bug reports, closed again) |
| 17 | [Fighter Studio, Saves and Music](done/2026_11_22_17_fighter_studio_saves_and_music_spec.md) | [2026_11_14_1_fighter_studio_saves_and_music_spec.md](../../../.specs/features/done/2026_11_14_1_fighter_studio_saves_and_music_spec.md) (#19) | closed (without review) |
| 18 | [Worlds and World Coins](done/2026_11_22_18_worlds_and_world_coins_spec.md) | [2026_11_16_worlds_and_world_coins_spec.md](https://github.com/martinnordio/hack_star/blob/feature/worlds-and-world-coins/.specs/features/done/2026_11_16_worlds_and_world_coins_spec.md) (#24, branch `feature/worlds-and-world-coins`) | closed (without review) |

