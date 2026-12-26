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
**Built:** the draw uses its own `XorshiftRandom(seed ^ _hqDrawSalt)`, not the battle's random, so the 200 draws of a fixture map do not shift later rolls; `SharedMap.startGround` labels the push parts once per map; relics on islands are left out of the reach test. Recovery always restores a snapshot, so it never draws. No `fine` log: the host core has no logger (only the CLI's mason_logger). On `mesnil_au_grain` the whole west band lies behind the river (columns 33–57), where no pushed relic goes: the west HQ always takes its starting point; la_trinite's east band has no valid cell either, charezier's west 1,955 of 150,000 (for the designer, in phase 4). The draw is tested on `vieux` instead; the fog fixture `plain` puts its HQs on its points.
**Scope:** `Battle.start` draws the HQs; recovery keeps them.
**Files touched:** `packages/battle_host/lib/src/core/battle.dart`, tests.
**Acceptance criteria:**
- Two seeds on `mesnil_au_grain` give two different pairs of HQ places, each in its band and valid; one seed gives the same places twice.
- 3 and 4 teams take their own sides (fixture map); 5 teams on `saint_lo` are each in their circle.
- After `tries` invalid draws (fixture map all forest), the HQ takes the map's starting point.
- A battle restored from its snapshot, and one replayed from its log, has its HQs where they started.

### Phase 4: docs
**Scope:** this log; the README row; `battle_map`'s README on start areas. The hosts are rebuilt for it to play (no wire change).
