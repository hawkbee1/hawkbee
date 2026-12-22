# Session M7.34: Stronger ground colours

**Specification:** M7 Issue 34 (`apps/battle_team/plan/milestones/m7-client.md`); `stack/04` (frame budget).
**Packages:** `apps/battle_team` (app) · **Branch:** `main`, one local commit per phase, no push
**Skills:** `vgv-ai-flutter-plugin:testing`, `flutter_scene-looks`, `flutter_scene-verification-loop`, `dataviz` (colour distance method).

## Why
The designer's MVP ticket (gtd #625), 2026-12-22: the colours are too pastel for a battle game. Asked which parts, the designer said: the map ground. Today's `terrainColors` (`lib/battle/world/battle_space.dart`) are muted greys and greens: grass `(0.47, 0.62, 0.31)`, road `(0.36, 0.36, 0.38)`, town street `(0.56, 0.54, 0.50)`.

## Design
- **Only `terrainColors` changes.** Units, team colours (`team_colours.dart`), buildings and the interface keep theirs. The ground shader multiplies the terrain colour by the slope's grey and mixes in the fog tint and the weather's haze (`assets/materials/ground.fmat`, `weather_look.dart`). Check the new colours through all three.
- **Measured, not guessed.** A pure function `terrainContrast` (OKLab ΔE × 100, the method `team_colours.dart` documents) is tested on the pairs that meet on maps: grass and forest floor, grass and road, road and town street, grass and river, river and lake, rock and mountain, sand and grass, mud and grass. Each must be further apart than today, and every colour more saturated (OKLCh chroma) than today's.
- **Readable under the fog and the weather.** The same pairs, shaded by `FogShade` (seen once) and by each weather's haze at mid-distance, stay above a floor the session sets from today's values (report the numbers in the log).
- **The look.** Saturated, slightly darker greens for grass and forest, a dark asphalt road clearly apart from a lighter, warmer town street, deep blue water. Stay away from the team colours (Okabe–Ito blue `#0072B2`, yellow `#F0E442`): river and lake must not read as the blue team; a test checks ΔE between each terrain colour and each team colour.

## Implementation Phases

### Phase 1: the contrast measure and the new colours
**Status:** Done
**Scope:** `terrainContrast` and its tests; new `terrainColors`.
**Files touched:** `lib/battle/world/battle_space.dart`, a new `lib/battle/world/terrain_contrast.dart`, tests.
**Acceptance criteria:**
- Every listed pair is further apart than with today's colours; every colour has more chroma.
- No terrain colour is closer than ΔE 15 to a team colour.
- Under the fog's shade and each weather's haze, the pairs stay above the floor the log reports.

### Phase 2: pictures
**Status:** Done
**Scope:** before and after on `mesnil_au_grain` (fields, stream, wood) and a town of `la_trinite`, top-down and from a unit; clear weather and fog.
**Acceptance criteria:** the pictures are in `docs/battle_team/screenshots/m7-34/`, taken by the agent from a web build (`agent-workflow.md` §6), or the launch steps are in the log for the owner.

### Phase 3: docs
**Status:** Done
**Scope:** this log with the old and new colours and the contrast table; the README row.

## Session log

### Colours
`terrainColors` holds linear RGB; the sRGB below is what each colour shows as. Chroma is OKLCh × 100.

| Terrain | Before | After | Chroma before | Chroma after |
|---|---|---|---|---|
| grass | `#B6CE97` (0.47, 0.62, 0.31) | `#5FA82E` (0.114, 0.392, 0.027) | 7.9 | 17.1 |
| forest_floor | `#8EAD81` (0.27, 0.42, 0.22) | `#2A6A1E` (0.023, 0.144, 0.013) | 7.2 | 12.7 |
| sand | `#EFE7C8` (0.86, 0.80, 0.58) | `#D9AE62` (0.694, 0.423, 0.122) | 4.1 | 10.7 |
| mud | `#B3A690` (0.45, 0.38, 0.28) | `#6E4A2A` (0.156, 0.068, 0.023) | 3.4 | 6.8 |
| rock | `#C4C2BF` (0.55, 0.54, 0.52) | `#8C8B80` (0.262, 0.258, 0.216) | 0.5 | 1.6 |
| road | `#A2A2A6` (0.36, 0.36, 0.38) | `#3E3E44` (0.048, 0.048, 0.058) | 0.6 | 1.1 |
| town_street | `#C5C2BC` (0.56, 0.54, 0.50) | `#A99A80` (0.397, 0.323, 0.216) | 1.0 | 4.1 |
| mountain | `#B8B3AD` (0.48, 0.45, 0.42) | `#6E5544` (0.156, 0.091, 0.058) | 1.0 | 4.2 |
| river | `#8EB6E1` (0.27, 0.47, 0.75) | `#044666` (0.001, 0.061, 0.133) | 7.5 | 8.1 |
| lake | `#81ADDA` (0.22, 0.42, 0.70) | `#1C3E82` (0.012, 0.048, 0.223) | 8.1 | 12.1 |

Rock and road stay near grey on purpose: they gain chroma, but their contrast comes from lightness.

### Contrast
`terrainContrast` (OKLab ΔE × 100), before → after, for the pairs that meet on maps. Every view starts from flat ground (the slope's grey, 0.55 + 0.45 × 2/√6). *Seen once* is the fog of war's shade (`FogShade.tint`, keeping 0.55 of the ground); each *haze* is the weather's haze at mid-distance, half of the ground's colour.

| Pair | Open | Seen once | Clear haze | Rain haze | Fog haze | Snow haze |
|---|---|---|---|---|---|---|
| grass / forest_floor | 10.5 → 19.4 | 7.5 → 12.3 | 4.4 → 5.7 | 5.0 → 6.8 | 4.3 → 5.6 | 4.1 → 5.2 |
| grass / road | 13.3 → 33.5 | 9.5 → 18.9 | 5.5 → 8.1 | 6.3 → 9.8 | 5.5 → 8.1 | 5.1 → 7.4 |
| road / town_street | 10.1 → 32.1 | 7.2 → 18.0 | 4.1 → 7.8 | 4.7 → 9.3 | 4.1 → 7.6 | 3.8 → 7.0 |
| grass / river | 14.3 → 34.1 | 10.1 → 19.2 | 5.9 → 8.2 | 7.0 → 10.0 | 6.1 → 8.3 | 5.7 → 7.5 |
| river / lake | 2.9 → 5.8 | 2.1 → 2.9 | 1.2 → 1.2 | 1.3 → 1.5 | 1.1 → 1.3 | 1.1 → 1.1 |
| rock / mountain | 4.5 → 16.2 | 3.2 → 9.4 | 1.9 → 4.1 | 2.2 → 4.9 | 1.9 → 4.1 | 1.8 → 3.7 |
| sand / grass | 11.3 → 17.6 | 8.3 → 11.8 | 5.2 → 6.4 | 5.9 → 7.4 | 5.2 → 6.2 | 4.9 → 5.8 |
| mud / grass | 10.7 → 26.6 | 7.7 → 16.3 | 4.5 → 7.2 | 5.2 → 8.7 | 4.5 → 7.2 | 4.2 → 6.6 |

- **The floor** is each pair's *before* value in each view: the new colours must reach it (`terrain_contrast_test.dart`). In the open every pair is further apart; under the fog and the haze none is closer.
- River and lake stay close in every view, before and after: both are water, and the haze all but merges them (1.2 in clear weather both times).
- **Team colours.** The nearest team colour to each terrain, in ΔE: grass 23.6 (sky blue), forest_floor 21.3 (blue), sand 15.5 (yellow), mud 20.9 (vermillion), rock 16.2 (vermillion), road 18.8 (black), town_street 15.6 (vermillion), mountain 18.4 (blue), river 16.6 (blue), lake 15.7 (blue). All are above the floor of 15.

### Pictures
Taken from a web build: a throwaway entry, not committed, feeds the real `BattlePage` an in-memory host (the blue commander, sight 400 m so that the ground around it is lit, and the blue HQ), built twice in profile mode, once with the old `terrainColors` and once with the new ones; Chromium on SwiftShader under Xvfb, 1,400 × 900. The entry moves the commander to the nearest cell with no building within 16 m and no water within 4 m: in la_trinite's town a unit placed at random stands inside a building and sees nothing, and the whole view is greyed by the fog of war.

`mesnil_au_grain`, in the field west of the stream, by the road and the corner of the wood. Top-down as the battle opens, then zoomed out to the whole map, then from the commander (the eye button, turned east with four presses of E):

| | Before | After |
|---|---|---|
| Top-down | ![](../screenshots/m7-34/mesnil-top-clear-before.png) | ![](../screenshots/m7-34/mesnil-top-clear-after.png) |
| Whole map | ![](../screenshots/m7-34/mesnil-wide-clear-before.png) | ![](../screenshots/m7-34/mesnil-wide-clear-after.png) |
| From the commander | ![](../screenshots/m7-34/mesnil-unit-clear-before.png) | ![](../screenshots/m7-34/mesnil-unit-clear-after.png) |
| From the commander, fog | ![](../screenshots/m7-34/mesnil-unit-fog-before.png) | ![](../screenshots/m7-34/mesnil-unit-fog-after.png) |

`la_trinite`, at the river bend south of the town (2,290 m east, 1,360 m south): grass, a road, the river and the town's buildings; the ground the commander cannot see is shaded by the fog of war. From the commander, facing the houses:

| | Before | After |
|---|---|---|
| Top-down | ![](../screenshots/m7-34/la-trinite-top-clear-before.png) | ![](../screenshots/m7-34/la-trinite-top-clear-after.png) |
| From the commander | ![](../screenshots/m7-34/la-trinite-unit-clear-before.png) | ![](../screenshots/m7-34/la-trinite-unit-clear-after.png) |

What they show:
- Before, the grass is a pale sage, the stream and the river a light blue close to the clear sky's, and the road a faint grey line. After, the grass is a strong green, the water a deep blue that stands apart from the grass and from the sky, and the road a dark line in both views.
- Fog: in these views it changes only the sky. Its haze starts 1,500 m from the eye (`WeatherLook.hazeStartM`), past all of `mesnil_au_grain` (500 m) and past the ground in view at la_trinite, so the ground looks as it does in clear weather. La_trinite's pictures in fog showed the same, and are not kept.
- The ground under the fog of war (never seen) looks much the same before and after: the shade dominates it.
- La_trinite's town shows little street ground: its buildings cover nearly all of it, from above and from a unit's eyes. The street colour is mostly seen between blocks, under the fog of war's shade.

