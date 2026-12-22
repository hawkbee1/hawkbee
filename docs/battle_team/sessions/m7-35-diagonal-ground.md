# Session M7.35: Roads, bridges and rivers drawn on the diagonal

**Specification:** M7 Issue 35 (`apps/battle_team/plan/milestones/m7-client.md`); `stack/04` (frame budget).
**Packages:** `apps/battle_team` (app) · **Branch:** `main`, one local commit per phase, no push
**Skills:** `vgv-ai-flutter-plugin:testing`, `flutter_scene-idioms`, `flutter_scene-performance`, `flutter_scene-verification-loop`.
**Depends on:** M7.34 (same ground files).

## Why
The designer's MVP ticket (gtd #625), 2026-12-22: roads, bridges and rivers look like stairs. That is bad for the player and not realistic. Draw them on the diagonal, with ground for part of a cell where needed. The map stays a grid of cells (2 m on the new maps). Only the drawing changes.

## Design
- **The corner rule** (marching squares on the cell centres, the issue's assumption).
  - For each corner of a cell, look at its two side neighbours there and the diagonal one. When the two side neighbours agree on a terrain other than the cell's, the corner triangle shows their terrain. The triangle is cut from the middle of one side to the middle of the next: 1/8 of the cell.
  - On a 45° stair, the outer corner of each step loses a triangle to the ground and the notch takes one of road. Both cuts lie on the same straight line through the middle of the steps.
  - **Saddles:** two road cells touching only by a corner. When a corner's diagonal neighbour is the cell's own terrain, the corner is cut only if the side terrain is drawn over the cell's. The order is water (river, lake), then road, then town street, then every other terrain. So a road or a river one cell wide on the diagonal stays one band.
  - **Square corners** (found in phase 1): the 2×2 rule alone also cuts the inner corners of a crossroads, which look like a stair's step from the four cells around the corner. A corner is cut only if one of its flanks, the cells beside its two side neighbours (`(x+dx, y−dy)` and `(x−dx, y+dy)`), is not the side terrain. A step of a stair always has one; a square corner (crossroads, right-angle turn, the corner of a lake) has none.
  - The flanks lie on the far side of the cell: the shader needs a border of one cell round each page's terrain texture (phase 2).
  - A pure-Dart reference, `groundTerrainAt(cells, x, y)`, gives the terrain at any point of a cell. It is tested on fixtures: a 45° road three cells wide, a one-cell diagonal road, a 2:1 road, a river with a bridge, a lake shore, a crossroads.
- **On the GPU.** The ground shader (`assets/materials/ground.fmat`) does the same per fragment. It needs the cell index of the page's terrain texture, its four side neighbours and the diagonal one at texel centres, at mip level 0, and the drawing order (the texture's alpha channel, written by `terrainPagePixels`).
  - Check first what the `.fmat` language offers (`textureLod`, a texel size as a parameter): read `flutter_scene`'s material compiler. Do not guess.
  - Far tiles, where a cell is under a pixel, skip the rule (by the texture's derivative), so the cost is near ground only.
  - The GPU file stays drawing only; the rule's tests are on the Dart reference. If the shader and the reference must be proved equal, add a `flutter_scene` golden of the fixtures (`docs/goldens/`).
- **Bridges.** Today `bridgeDecks` gives a deck per cell, drawn as blocks (`building_mesh.dart`, `bridgeLook`), which stair on a diagonal crossing.
  - Each bridge becomes one straight slab along its cells' main axis (the principal axis of their centres), as long as its cells reach and as wide as its road. It stays at the deck height `bridgeDecks` gives.
  - Pure Dart (`bridgeSlab(cells, cellSizeM)` → centre, direction, length, width), tested on a straight, a 45° and a 2:1 bridge.
- **Rules untouched.** The cells, `MapData`, movement, sight and `MAP-50` widths do not change. Nothing on the host.

## Implementation Phases

### Phase 1: the reference rule
**Status:** Done
**Scope:** `groundTerrainAt` and the drawing order; the alpha channel in `terrainPagePixels`.
**Files touched:** `lib/battle/world/ground_pages.dart`, a new `lib/battle/world/diagonal_ground.dart`, tests.
**Acceptance criteria:**
- Each fixture's boundary is straight where its stair was: a 45° stair gives one line; a one-cell diagonal road gives a continuous band; a crossroads keeps its square corners where the roads meet at right angles.

### Phase 2: the shader
**Status:** Done
**Scope:** the corner rule in `ground.fmat`, near tiles only.
**Files touched:** `assets/materials/ground.fmat`, `lib/battle/world/ground_material.dart`.
**Acceptance criteria:**
- Pictures on `mesnil_au_grain` and `la_trinite` (roads at angles, the stream, a lake shore) show straight edges, near and from far, with no seam between tiles or pages.
- Frame time on `la_trinite` (web build, the benchmark of M7.13 if it runs) within 5 % of before.

**Found (for the log, phase 4):**
- The terrain's texture of a page holds one cell more on each side (`terrainPageBorder`); the tiles' coordinates do not change, so the fog's texture keeps its size. The shader reads the 3×3 cells with `texelFetch` where a cell spans more than a pixel, fades into the filtered sample from 1 to 2 cells a pixel, and takes the filtered sample only where it shows.
- The cut is smoothed over one pixel; the cells' own sides are sharp, where they were blurred over a cell before.
- Pictures (`docs/battle_team/screenshots/m7-35/`, throwaway entry: `BattlePage` over an in-memory host, commander at a chosen cell, sight 400 m; web profile build, SwiftShader): mesnil_au_grain at cell (75, 75) (the stream, a road at about 2:1); la_trinite at (1100, 800) (a wide road at 45°), at (1024, 876) (roads at shallow angles across the edge of two pages, x = 1024) and at (1110, 668) (a river bank). No lake on either map: the river banks stand for a shore. No seam at the page edge, near or far.
- At angles other than 45° (2:1, 3:2) a boundary is flat runs joined by 45° cuts: the issue's criterion, but it still reads as steps on the wide roads of la_trinite. Ask the designer whether that is enough.
- Frame time (M7.13's benchmark is not built): mean frame interval in headless Chromium on SwiftShader, la_trinite at (1100, 800), 15 s a view; before 3 runs, after 2. Top-down 99.7 → 104.0 ms (+4 %), zoomed in 96.7 → 98.5 ms (+2 %), from the unit 340.7 → 359.2 ms (+5 %). Two runs of one build differ by up to 7 %, and SwiftShader shades on the CPU: a check on a device is still M7.13's.

### Phase 3: bridges
**Status:** Done
**Scope:** one slab per bridge.
**Files touched:** `lib/battle/world/building_mesh.dart`, `battle_space.dart`, `scene_battle_world.dart` or the streamer that draws decks, tests.
**Acceptance criteria:** a bridge crossing at an angle is one straight deck over its river; units still cross it at the deck height.

**Found (for the log, phase 4):**
- A bridge's cells are one cell wide, a 4-connected stair along the road's centre line, over the water only (the import's `cellsAlong`); the road at its ends is 2 to 6 cells wide. So the slab is as wide as the band its cells make: one cell (2 m) straight, 1.7 cells at 45°, 2.1 at 2:1. It covers every cell's centre, where units stand at the deck's height (`TerrainSurface`, unchanged). Making it as wide as the road at its ends needs the road's width in the map: left for the designer.
- A bridge is drawn whole, in the chunk of its cell nearest its middle (`objectChunks`), so a bridge across two chunks is one slab: 24 vertices, where it had 20 a cell.
- Pictures of bridges wait for phase 4: la_trinite has 7 (two twin ones, 21 and 22 cells, at (1175, 600)), saint_lo_1km 2 (45° and about 2:1), mesnil_au_grain none.

### Phase 4: docs
**Scope:** this log, with before and after pictures in `docs/battle_team/screenshots/m7-35/`; the README row.
