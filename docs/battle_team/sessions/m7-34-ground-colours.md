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
**Scope:** before and after on `mesnil_au_grain` (fields, stream, wood) and a town of `la_trinite`, top-down and from a unit; clear weather and fog.
**Acceptance criteria:** the pictures are in `docs/battle_team/screenshots/m7-34/`, taken by the agent from a web build (`agent-workflow.md` §6), or the launch steps are in the log for the owner.

### Phase 3: docs
**Scope:** this log with the old and new colours and the contrast table; the README row.
