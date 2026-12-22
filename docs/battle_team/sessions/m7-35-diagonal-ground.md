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

### Phase 3: bridges
**Status:** Done
**Scope:** one slab per bridge.
**Files touched:** `lib/battle/world/building_mesh.dart`, `battle_space.dart`, `scene_battle_world.dart` or the streamer that draws decks, tests.
**Acceptance criteria:** a bridge crossing at an angle is one straight deck over its river; units still cross it at the deck height.

### Phase 4: docs
**Status:** Done
**Scope:** this log, with before and after pictures in `docs/battle_team/screenshots/m7-35/`; the README row.

## Session log

### The ground
- **The rule** is `groundTerrainAt` (`lib/battle/world/diagonal_ground.dart`), the reference the tests check; the drawing order sits in the alpha of the page's terrain texture (`terrainPagePixels`).
- **The shader.** The terrain texture of a page holds one cell more on each side (`terrainPageBorder`), so the flanks of a corner are there at a page's edge. The tiles' coordinates do not change, so the fog's texture keeps its size. Where a cell spans more than a pixel, the shader reads the 3 × 3 cells with `texelFetch`; it fades into the filtered sample from 1 to 2 cells a pixel, and uses the filtered sample alone beyond that.
- The cut is smoothed over one pixel. The sides of the cells are now sharp; before, they were blurred over a cell.
- **Angles other than 45°.** At 2:1 or 3:2, a boundary is flat runs joined by 45° cuts. That meets the issue's criterion, but on the wide roads of la_trinite it still reads as steps (Q-MAP-33).

### Frame time
M7.13's benchmark is not built yet, so this is the mean frame interval in headless Chromium on SwiftShader: la_trinite at cell (1100, 800), 15 s a view, 3 runs before and 2 after.

| View | Before | After | Change |
|---|---|---|---|
| Top-down | 99.7 ms | 104.0 ms | +4 % |
| Zoomed in | 96.7 ms | 98.5 ms | +2 % |
| From the unit | 340.7 ms | 359.2 ms | +5 % |

Two runs of one build differ by up to 7 %, and SwiftShader shades on the CPU, so the check on a device stays with M7.13.

### Bridges
- A bridge's cells are one cell wide: a 4-connected stair along the road's centre line, over the water only (the import's `cellsAlong`). The road at its two ends is 2 to 6 cells wide.
- So `bridgeSlab` makes the slab as wide as the band its cells form: one cell (2 m) when straight, 1.7 cells at 45°, 2.1 at 2:1. It covers the centre of every cell, where units stand at the deck's height (`TerrainSurface`, unchanged).
- Making it as wide as the road at its ends needs the road's width in the map (Q-MAP-33).
- A bridge is drawn whole, in the chunk of the cell nearest its middle (`objectChunks`), so a bridge across two chunks is still one slab: 24 vertices, where it had 20 for each cell.

### Pictures
Taken from web builds in profile mode. A throwaway entry, not committed, feeds the real `BattlePage` an in-memory host: the blue commander at the cell given in the URL (`?map=&cx=&cy=&hx=&hy=`), with sight 400 m, and the blue HQ. *Before* is the build of phase 1, which draws the same as before the session; *after* is the build of phase 3. Chromium ran on SwiftShader under Xvfb at 1,400 × 900, with `--disable-dev-shm-usage`: the container's `/dev/shm` holds 64 MB, and without that flag the GPU process runs out of memory after a load or two of la_trinite.

**The ground.** On `mesnil_au_grain`, at cell (75, 75): the stream, and a road at about 2:1. Shown top-down as the battle opens, zoomed in, zoomed out, and from the commander:

| | Before | After |
|---|---|---|
| Top-down | ![](../screenshots/m7-35/mesnil-top-before.png) | ![](../screenshots/m7-35/mesnil-top-after.png) |
| Near | ![](../screenshots/m7-35/mesnil-near-before.png) | ![](../screenshots/m7-35/mesnil-near-after.png) |
| Far | ![](../screenshots/m7-35/mesnil-far-before.png) | ![](../screenshots/m7-35/mesnil-far-after.png) |
| From the commander | ![](../screenshots/m7-35/mesnil-unit-before.png) | ![](../screenshots/m7-35/mesnil-unit-after.png) |

On `la_trinite`: a wide road at 45° (cell (1100, 800)); roads at shallow angles across the edge of two pages, x = 1024 (cell (1024, 876)), near and from far; and a river bank (cell (1110, 668)). Neither map has a lake, so the river banks stand in for a shore.

| | Before | After |
|---|---|---|
| Road at 45° | ![](../screenshots/m7-35/la-trinite-road-45-before.png) | ![](../screenshots/m7-35/la-trinite-road-45-after.png) |
| Shallow roads at a page edge, near | ![](../screenshots/m7-35/la-trinite-roads-shallow-near-before.png) | ![](../screenshots/m7-35/la-trinite-roads-shallow-near-after.png) |
| Page edge, far | ![](../screenshots/m7-35/la-trinite-page-edge-far-before.png) | ![](../screenshots/m7-35/la-trinite-page-edge-far-after.png) |
| River bank, near | ![](../screenshots/m7-35/la-trinite-river-near-before.png) | ![](../screenshots/m7-35/la-trinite-river-near-after.png) |
| River bank, from the commander | ![](../screenshots/m7-35/la-trinite-river-unit-before.png) | ![](../screenshots/m7-35/la-trinite-river-unit-after.png) |

**Bridges.** `mesnil_au_grain` has none. The commander stands on the road at one end of the bridge:
- la_trinite's twin bridges, 21 and 22 cells, at cell (1175, 621);
- saint_lo_1km's bridge at 45°, at cell (281, 268);
- saint_lo_1km's bridge at about 2:1, at cell (166, 81).

| | Before | After |
|---|---|---|
| la_trinite, twin bridges, near | ![](../screenshots/m7-35/la-trinite-bridges-near-before.png) | ![](../screenshots/m7-35/la-trinite-bridges-near-after.png) |
| la_trinite, twin bridges, from the commander | ![](../screenshots/m7-35/la-trinite-bridges-unit-before.png) | ![](../screenshots/m7-35/la-trinite-bridges-unit-after.png) |
| saint_lo_1km, 45° | ![](../screenshots/m7-35/saint-lo-bridge-45-near-before.png) | ![](../screenshots/m7-35/saint-lo-bridge-45-near-after.png) |
| saint_lo_1km, 2:1 | ![](../screenshots/m7-35/saint-lo-bridge-2to1-near-before.png) | ![](../screenshots/m7-35/saint-lo-bridge-2to1-near-after.png) |

What they show:
- **Edges.** Before, every road, river bank and stream edge is a stair of cells blurred over a cell. After, the edges at 45° are straight lines and the cells' sides are sharp. Shallow angles are flat runs joined by 45° cuts.
- **Page edges.** There is no seam at a page edge, near or far.
- **Bridges.** Before, a bridge at an angle is a stair of blocks, one for each cell; la_trinite's twin bridges show their one-cell jogs as notches. After, each bridge is one slab. The twin bridges are two straight slabs side by side, at the slight angle of their cells.
- **Width.** A slab is narrower than the road at its ends: 2 to 4 m, against a road of 4 to 12 m.
