# Session M7.38: The Voiteur map, 10 × 10 km on 1 × 1 km

**Specification:** M7 Issue 38 (`apps/battle_team/plan/milestones/m7-client.md`); decision 272, Q-MAP-32; MAP-02, MAP-03, MAP-52; stack decision 5 (authoring).
**Packages:** `battle_map` (import, the new map), `apps/battle_team` (the bundled map), the hosts' compose files · **Branch:** `main`, one local commit per phase, no push
**Skills:** `vgv-ai-flutter-plugin:testing`, `appwrite-local` (the battle on it).
**Depends on:** M7.37 (both change `battle_map`).

## Why
The designer's MVP ticket (gtd #625), 2026-12-22: a map of the 10 × 10 km around Voiteur (Jura), shrunk by 10 to 1 × 1 km. Asked what shrinks, the designer said road and river widths stay real and heights are divided by 3 (decision 272). The rest is assumed (Q-MAP-32): buildings, woods and every area shrink with the distances.

## Design
- **Two shrink factors in the import file:** `shrink: 10` for the ground, `height_shrink: 3` for the heights.
  - `origin` stays the real north-west corner in Lambert-93. `width`, `depth` and `cell_size_m` are the map's: 500 × 500 cells of 2 m.
  - The area fetched (`fetch_map_sources`) is `width × cell_size_m × shrink`: 10 km. A real position (Lambert-93) becomes a map cell at `(real − origin) / (cell_size_m × shrink)`.
  - Heights are sampled every 20 m of real ground (one per cell) and divided by `height_shrink`. `height_mean_cells` is chosen again for 20 m samples: the IGN pairs at 2 m no longer apply. Test both and report the steepest slopes.
  - Lines (roads, rivers) are drawn at `width_m` in map metres (real widths) around their shrunk centre line. Areas, buildings and points shrink. `block_cells` and `blocks` keep their meaning in map cells.
  - A file without the two factors imports as today: the five 3 × 2 km maps and `mesnil_au_grain` import unchanged (a test re-imports one fixture both ways).
- **The map `voiteur`.**
  - Centre: the OpenStreetMap place node of Voiteur. Look it up when fetching (Overpass `node[place][name=Voiteur]`). Write its coordinates and the Lambert-93 corner in the import file's comment.
  - `fetch_map_sources`, `import_map`, `place_starts` (two teams), `check_starts`, `build_map`, as `maps/README.md` says. Downloads go into an empty folder outside the repository. Overpass sometimes answers 406: fetch again later (memory: map import data sources).
  - Its section in `maps/README.md`: the area, the data dates, the lowest and highest heights, the share of each terrain, where pushed relics cannot go (the escarpment), and the starting points' push costs.
- **In the game.**
  - The app bundles `maps/built/voiteur` as the other maps (`pubspec.yaml` assets, `loadBundledMapIds`).
  - A host serves it: a compose service beside `host-3x2`, or the playtest host's map list. Check `docs/battle_team/playtest.md` and the compose files. The owner rebuilds the images.
  - A battle on it: create one with the playtest tool or `bt_create_war` (`appwrite-local` skill) only if the owner agrees. It touches the running test war (memory: BT test war).

## Implementation Phases

### Phase 1: the shrink factors
**Status:** Done
**Scope:** `shrink` and `height_shrink` in `ImportSpec`; fetch, positions, heights and widths; tests.
**Files touched:** `packages/battle_map/lib/src/import/**`, `bin/fetch_map_sources.dart`, `bin/import_map.dart`, tests.
**Acceptance criteria:**
- A fixture imported with `shrink: 10` puts a real point 1,000 m east of the origin at cell 50. A 6 m road is 3 cells wide. With `height_shrink: 3`, a height of 412.3 m becomes 137.4 m.
- An import file without the factors gives the same source map as before, byte for byte.

### Phase 2: the map
**Status:** Done
**Scope:** `maps/source/voiteur/import.yaml`, the fetch, the import, the starting points, the build.
**Files touched:** `packages/battle_map/maps/source/voiteur/`, `maps/built/voiteur/`, `maps/README.md`.
**Acceptance criteria:**
- 500 × 500 cells of 2 m, centred on Voiteur. The Seille, the roads and the village are there; the heights are a third of the real ones.
- `check_starts` prints a push cost from each HQ to each relic. The README says what the ground left.

### Phase 3: in the game
**Status:** Done
**Scope:** the app's assets; a host that serves the map; a battle on it with the owner's agreement.
**Files touched:** `apps/battle_team/pubspec.yaml`, the compose or playtest files, `docs/battle_team/playtest.md`.
**Acceptance criteria:** the app lists the map as bundled; a host loads it; a battle on it shows the map (a screenshot from the web build, or the owner's).

### Phase 4: docs
**Scope:** this log; the README row; what the owner rebuilds (host images, app).
