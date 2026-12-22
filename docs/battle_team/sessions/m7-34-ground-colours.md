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
**Scope:** this log with the old and new colours and the contrast table; the README row.

## Session log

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

