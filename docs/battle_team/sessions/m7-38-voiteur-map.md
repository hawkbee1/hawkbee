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
**Status:** Done
**Scope:** this log; the README row; what the owner rebuilds (host images, app).

## Session log

### The shrink factors (phase 1)
- **`ImportSpec`** reads `shrink` and `height_shrink` (both 1 when absent). `fetch_map_sources` fetches `width × cell_size_m × shrink` of ground; the importer puts a real point at `(real − origin) / (cell_size_m × shrink)`, samples one height per cell and divides it by `height_shrink`, draws lines at their real `width_m` around the shrunk centre line, and shrinks areas, buildings and points.
- **Tests** (`map_import_test.dart`, `map_sources_test.dart`, `import_spec_test.dart`): a point 1,000 m east of the origin lands on cell 50, a 6 m road is 3 cells wide, 412.3 m becomes 137.4 m. `vieux` and `charezier` re-import byte for byte without the factors.

### The map (phase 2)
- **`voiteur`**: 500 × 500 cells of 2 m, centred on the OpenStreetMap place node of Voiteur, data and heights of 2026-12-27, built from its import file with no correction by hand. Its section in `battle_map`'s `maps/README.md` gives the ground's shares, the heights (74 to 199 m, a third of 223 to 598 m) and the push costs of both HQs to each relic.
- **Deviation: bridges.** Shrunk ten times, a river's band swallows the short road ways on either side of a crossing, so a bridge stopped in the water. A bridge now follows the road's ways until the road leaves the river's band, and holds each cell once (13 bridges, up to 31 cells long; 8 crossings of minor roads and tracks that run inside the band are left without one). The five 3 × 2 km maps import byte for byte as before.
- **Rivers.** No river around Voiteur has a `width` tag; the import file gives the Seille and its tributaries 10 m and the mill races 4 m, not the 20 m of the other maps.
- **Heights.** Slopes are 10/3 times steeper than real. A mean over 3 × 3 cells was kept: 17 % of the edges are too steep for wheeled units, against 18 % with no mean and 16 % with 5 × 5. Pushed relics reach 52 % of the map; the wooded escarpment in the south-east third is out of their reach, so the east HQ stands at its foot. Written into Q-MAP-32 for the designer: are those slopes wanted, or should heights be divided by more than 3?

### In the game (phase 3)
- **The app** bundles `maps/built/voiteur` (`pubspec.yaml` assets; `map_assets_test.dart` lists it).
- **The hosts.** `host-saint-lo` and its spare serve `voiteur` (`battle_host` `docker/compose.yaml`), and `docs/battle_team/playtest.md` stages it with the other maps.
- **A battle**, with the owner's agreement: `vt-my5nav5b-1`, in its own war `vt-my5nav5b` with new accounts for blue and red (`vt-*@battleteam.local`), so the test war is untouched. Host `voiteur-local` claimed it, run from the checkout in `factory1` (port 8092, data in `packages/battle_host/build/voiteur`); it stops with the session that started it, and the rebuilt `host-saint-lo` takes the battle once the lease runs out. Seen from the web build as blue: [the map](../screenshots/m7-38/battle-map.png), the Seille, the woods and Voiteur's blocks; [blue's HQ](../screenshots/m7-38/battle-hq-near.png), drawn by M7.37 inside the wood west of the Seille.

### What the owner rebuilds
- **Host images**: `battle_team/update_local_battle_host.sh` from the `dockers` repository on the laptop, which pulls hawkbee and its submodules, stages every map (`voiteur` added to its list), builds the image and restarts both hosts. The image also carries M7.37's HQ draw, whose required `hq_start` setting old snapshots lack: end the battles started before M7.37 first. No wire change.
- **The app**, for the new map asset.
- **Q-MAP-32** waits for the designer.
