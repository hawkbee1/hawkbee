# Session M7.37: The HQ starts at a random place of its team's starting area

**Specification:** M7 Issue 37 (`apps/battle_team/plan/milestones/m7-client.md`); decision 271, Q-HQ-23; HQ-01, MAP-03, RELIC-02.
**Packages:** `battle_map`, `battle_host`; `apps/battle_team` (plan, data: written 2026-12-22) · **Branch:** `main`, one local commit per phase, no push
**Skills:** `vgv-ai-flutter-plugin:testing`.

## Why
The designer's MVP ticket (gtd #625), 2026-12-22: HQ positions at the start should be more random. The area is a band along one side of the map for each team, up to 4 teams: the whole length of the side, a tenth of the map deep. Above 4 teams it is a circle. Today `Battle.start` (`battle_host/lib/src/core/battle.dart`) puts team *i*'s HQ on the map's starting point *i* (`map.host.hqStarts`), so every battle on a map starts the same way.

## Design
- **Data** (already in `plan/data/battle.yaml`): `hq_start: { band_depth_fraction: 0.1, circle_radius_fraction: 0.1, tries: 200 }`. `battle_rules` parses it into `BattleSettings` (a battle setting, like `capture`).
- **The areas** (`battle_map`, pure).
  - `StartAreas.of(map, teams)`. Up to 4 teams: give each team a side (west, east, north, south) so that the map's starting points for that count are nearest their sides in total (try every assignment, at most 24). Each band runs the whole length of its side and is `band_depth_fraction` of the map deep. With 3 or 4 teams, neighbouring bands share their corner square.
  - Above 4 teams: a circle of `circle_radius_fraction` × the shorter side around each starting point. Areas are in cells.
- **A valid place** (`battle_map`). The start placer's own test, moved from `lib/src/import/start_points.dart` (`StartRules`, `_fits`, the push reach) into the library proper, so the host and `place_starts` share one test. A valid place is on open, gently sloped ground with free room for the HQ, and a pushed relic reaches every relic from it. `place_starts` and `check_starts` keep their output.
- **The draw** (`battle_host`).
  - `Battle.start` draws each HQ's cell in its area with the battle's `SeededRandom` (stack decision 7: no unseeded random). It draws again on an invalid place, and falls back on the map's starting point after `tries`.
  - The cells drawn are part of the battle's start: the snapshot and the log already hold the HQ's cell, so a restored battle keeps them. Check that recovery does not draw again.
  - Log the number of draws per team at `fine`, by the host's logging rules.
- **Who else reads the starting points.** Grep for `hqStarts` and `teams:` readers: `run_command.dart` (counts only), the functions' vendored copies (`tool/vendor_packages.dart`), the AI wars' tools. Change only what places an HQ.

## Implementation Phases

### Phase 1: settings and areas
**Status:** Done
**Scope:** `hq_start` in `BattleSettings`; `StartAreas`.
**Files touched:** `packages/battle_rules/lib/**` (settings), `packages/battle_map/lib/**`, tests.
**Acceptance criteria:**
- On `mesnil_au_grain`, 2 teams: the west HQ's band is the west 50 m (a tenth of 500 m), the whole 500 m north to south; the east one mirrors it.
- On a square map with 4 teams, the four bands meet only in their corner squares; with 5 teams, the areas are circles around the 5 points.

### Phase 2: the shared place test
**Status:** Done
**Scope:** the start placer's test moved to the library; `place_starts` and `check_starts` on it.
**Files touched:** `packages/battle_map/lib/src/import/start_points.dart`, a new `lib/src/start_place.dart`, `bin/place_starts.dart`, `bin/check_starts.dart`, tests.
**Acceptance criteria:** `place_starts` on the five 3 × 2 km import files prints the same points as before.

### Phase 3: the draw in the host
**Status:** Done
**Scope:** `Battle.start` draws the HQs; recovery keeps them.
**Files touched:** `packages/battle_host/lib/src/core/battle.dart`, tests.
**Acceptance criteria:**
- Two seeds on `mesnil_au_grain` give two different pairs of HQ places, each in its band and valid; one seed gives the same places twice.
- 3 and 4 teams take their own sides (fixture map); 5 teams on `saint_lo` are each in their circle.
- After `tries` invalid draws (fixture map all forest), the HQ takes the map's starting point.
- A battle restored from its snapshot, and one replayed from its log, has its HQs where they started.

### Phase 4: docs
**Status:** Done
**Scope:** this log; the README row; `battle_map`'s README on start areas. The hosts are rebuilt for it to play (no wire change).

## Session log

### The areas (phase 1)
- **Settings.** `HqStartSettings` in `battle_rules` reads `hq_start` from `battle.yaml` into `BattleSettings.hqStart`. The key is required, so a snapshot of the settings without it no longer parses, as with `purchase`.
- **`startAreas(width:, depth:, starts:, settings:)`** in `battle_map` (`lib/src/start_areas.dart`) gives one `StartArea` per team, in the order of the map's starting points. Up to 4 teams, it tries every way of giving the sides and keeps the one where the points are nearest their sides in total, the first in the order west, east, north, south when two are as near. A `StartBand` runs its side's whole length, a tenth of the map deep, so with 3 or 4 teams neighbouring bands share their corner square. Above 4 teams, a `StartCircle` around each point, a tenth of the shorter side, cut by the map's edges. `draw(SeededRandom)` gives every cell of an area the same chance.

### The place test (phase 2)
- **`StartGround`** (`lib/src/start_place.dart`, exported by `battle_map.dart`) holds the start placer's rules (`StartRules`), its square test (`fits`, now also refused off the map) and its push costs, moved out of the import code. It is built from a `NavigationMap`, the model the host loads, so the host and `place_starts` share it. Ground is held by objects, constructions and the ends of links.
- **`hqFits(cell, relics)`** is the HQ's test: an open square of 26 m with no object, at most the last gentle slope (15 %), and the same push part as every relic. The parts (`GroundSearch.parts`) are labelled once per map, not one push search per draw.
- `place_starts` and `check_starts` print the same points as before on the five 3 × 2 km maps.

### The draw (phase 3)
- **`Battle.start`** draws each HQ's place in its area until `hqFits` accepts it, and takes the map's starting point after `hq_start.tries` (200) draws. Relics on a floating island are left out of the push test. `SharedMap.startGround` keeps the map's `StartGround`, so its parts are labelled once for all the battles of a map.
- **Deviation: the random.** The design said the battle's `SeededRandom`. The draw uses its own `XorshiftRandom` from the battle's seed mixed with a constant (`_hqDrawSalt`), so it is still seeded (stack decision 7), but the 200 draws of a map with no valid place do not shift the battle's later rolls.
- **Recovery.** A battle is always restored from a snapshot, which holds each HQ's cell, then its log is replayed; neither draws again. The tests check both.
- **Deviation: no log of the draws.** The design asked for the number of draws at `fine`. The host's core has no logger (only the CLI's `mason_logger`), so nothing is logged.
- **Tests** (`test/src/core/hq_start_test.dart`) draw on `vieux`, where both bands have room, not on `mesnil_au_grain` (below). 3 and 4 teams use a flat fixture map with a point on each side; 5 teams use `saint_lo`. The fog fixture `plain` now puts its HQs on their points, as its tests expect.

### What the bands hold
Cells of each band where an HQ may start (`hqFits`), counted on every built map for two teams, and the chance that all 200 draws miss, so that the HQ takes its point:

| Map | Band | Valid cells | Point taken |
|---|---|---|---|
| `arlay` | west · east | 33,726 · 46,363 of 150,000 | never |
| `charezier` | west · east | 1,955 · 101,978 of 150,000 | 1 battle in 14 · never |
| `la_trinite` | west · east | 157 · 0 of 150,000 | 4 battles in 5 · always |
| `mesnil_au_grain` | west · east | 0 · 3,207 of 6,250 | always · never |
| `saint_lo_1km` | north · south | 0 · 0 of 25,000 | always |
| `vescles` | west · north | 14,470 · 954 of 150,000 | never · 2 battles in 7 |
| `vieux` | west · east | 91,319 · 142,272 of 150,000 | never |

`saint_lo` has between 63 % and 89 % of valid cells in every area, for 2 to 5 teams. The causes differ: la_trinite's sides are town, forest and slopes (157 and 207 squares fit); mesnil's west band lies behind the river; saint_lo_1km's five relics lie in five parts that a pushed relic cannot cross between, so no place of that map reaches them all; vescles' two points are both near the west side, so the second team takes the north band. All this is Q-HQ-24, for the designer.

The hosts are rebuilt for the draw to play; there is no wire change.
