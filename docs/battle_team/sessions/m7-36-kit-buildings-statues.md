# Session M7.36: Buildings from the Toon Shooter kit, relics as statues

**Specification:** M7 Issue 36 (`apps/battle_team/plan/milestones/m7-client.md`); RELIC-01; decision 237; `stack/04` (frame budget).
**Packages:** `apps/battle_team` (app, `tool/models`, `assets_src/3d_models`) · **Branch:** `main`, one local commit per phase, no push
**Skills:** `flutter_scene-idioms`, `flutter_scene-performance`, `flutter_scene-looks`, `flutter_scene-verification-loop`, `vgv-ai-flutter-plugin:testing`.
**Depends on:** M7.35 (same building and bridge files).

## Why
The designer's MVP ticket (gtd #625), 2026-12-22: draw buildings and relics in 3D, from the elements in the inbox. The inbox (`/volume/hawkbee/inbox/`, not tracked) is Quaternius' Toon Shooter Game Kit, CC0. The toon soldier (M7.26) came from it, and `assets/3d_models/SOURCES.md` already credits it. Today buildings are boxes made in code with flat roofs (`building_mesh.dart`), and a relic is a 12 m pillar in its owner's colour (`_pillar` in `scene_battle_world.dart`). RELIC-01 says relics are huge statues of the gods of war. The kit has none, so the designer asked for a CC0 statue, to approve before use.

## Design
- **The statue first.** It needs the designer's choice, so ask while the buildings are built.
  - Candidates found on 2026-12-22, all CC0 scans of plaster casts by the SMK (National Gallery of Denmark) on Sketchfab: the Borghese Gladiator (a warrior in combat) and the Doryphoros (the spear bearer). Look for a god of war (Ares, Mars) in the SMK's CC0 collection (`smk.dk/3d`, the SMK Sketchfab profile) before proposing.
  - Check each licence on its page; keep the downloaded `license.txt` in `assets_src/3d_models/<folder>/`. Show the designer a picture of each, and use only the one picked.
  - Downloads go into an empty folder outside the repository first (untrusted data).
- **Kit models through `tool/models`.**
  - A new `building` budget kind in `inspect.mjs`: near 1,500 triangles; far, a box of the model's bounds in its main colour.
  - Recipes for `Structure_1` to `_4`, `Container_Long`, `Container_Small`, `WaterTank_Platform` and `Pipes`. The kit models have no textures, only one flat colour per material: keep them as vertex colours, one material for all, so a chunk draws all its kit buildings in a few instanced meshes.
  - The statue gets a `relic` kind (near 4,000 triangles, far 300) and a white material the plinth's colour sits beside.
  - Copy the sources used from `inbox/` into `assets_src/3d_models/toon_shooter_kit/`. Add the outputs to `assets/3d_models/` and `SOURCES.md`. `build.sh` rebuilds them all.
- **Which building gets which model** (pure Dart, tested).
  - For each building of a chunk, its outline's oriented bounds: the long side's direction, length and width, from its cells.
  - A kit model fits when scaling it to the bounds changes it by at most a third on each side. Among the fits, pick by `buildingSeed`, so the same building always gets the same model.
  - A building that no model fits (town blocks) keeps its mesh made in code. Its walls take the kit's colours (the red, blue, green, yellow and teal of the containers) instead of `buildingLooks`. It gets a kit piece (water tank, pipes) on its roof, picked by its seed, on one roof in three.
  - Only the drawing changes: a building's cells, hit points and sight blocking stay the map's. A destroyed building (the delta layer) loses its model as it loses its box today.
- **Relics.** The statue, scaled to about 12 m, on a plinth in its owner's colour (`teamColor`, white for nobody's). The plinth is made again on capture, as the pillar is today. The plinth's top shows the capture radius as the ring already does.
- **The world interface.** If drawing kit buildings needs a new call of `BattleWorld`, extend the interface first, then `FakeWorld`, then the GPU class (`agent-workflow.md` §6). The choice of models is in tested pure Dart; the GPU class only places instances.

## Implementation Phases

### Phase 1: the statue, proposed
**Status:** Done
**Scope:** find, check and picture the CC0 statues; ask the designer; build the chosen ones.
**Files touched:** `assets_src/3d_models/<statue>/`, `tool/models/*`, `assets/3d_models/`.
**Acceptance criteria:** the designer picked the statues. Their source, author and licence are in `SOURCES.md`. Near and far fit the `relic` budget.

### Phase 2: kit models
**Status:** Done
**Scope:** the `building` kind, the recipes, the lightened kit buildings.
**Files touched:** `tool/models/*`, `assets_src/3d_models/toon_shooter_kit/`, `assets/3d_models/`, `pubspec.yaml`.
**Acceptance criteria:** every kit model used is within budget (`inspect.mjs`); `build.sh` rebuilds them.

### Phase 3: buildings drawn with the kit
**Status:** Done
**Scope:** the fitting rule; instancing per chunk; kit colours and roof pieces on the blocks.
**Files touched:** `lib/battle/world/building_mesh.dart`, a new `lib/battle/world/kit_buildings.dart`, the streamer and `scene_battle_world.dart`, tests.
**Acceptance criteria:**
- On `mesnil_au_grain` (a farm) and `la_trinite` (a town), buildings are kit models where they fit and kit-coloured blocks elsewhere; the same building gets the same model on every load.
- A destroyed building disappears.
- Frame time on `la_trinite` measured before and after, in the log.

### Phase 4: relics as statues
**Status:** Done
**Scope:** the statue, drawn at random for each battle among the three (decision 273), and its plinth in place of the pillar.
**Files touched:** `lib/battle/world/scene_battle_world.dart`, `unit_model.dart` or a new model loader, tests through `FakeWorld` where the interface changed.
**Acceptance criteria:** each relic is the statue on a plinth of its owner's colour, white for nobody's, changing on capture.

### Phase 5: docs
**Status:** Done
**Scope:** this log, with pictures in `docs/battle_team/screenshots/m7-36/`; the README row.

## Session log

### Statues (phase 1)
- **Picked by the designer** on 2026-12-26, all CC0 scans of casts on Sketchfab: the Zeus or Poseidon of the Artemision and the Doryphoros (SMK, National Gallery of Denmark), and Graf Salm (noe-3d.at). Each relic draws one at random when the battle starts (decision 273). The Nio temple guardian (Minneapolis Institute of Art) was picked too, then dropped the same day: the scan is a front shell, open behind, so from behind most of it is not drawn.
- **`tool/models/statue.mjs`.** `source` keeps only a download's geometry, compressed with meshopt: 0.7 to 2.2 MB in `assets_src/3d_models/<statue>/statue.glb` for 6 to 130 MB downloaded. The recipe: one white material (plaster), 12 m tall on the origin, facing +Z as the scans do; near 4,000 triangles with smooth normals creased at 60°, far 300 shaded flat. `inspect.mjs` has the `relic` budget, which all six files fit.
- **Sizes:** the Zeus 12.8 × 12 × 3.0 m (its arms spread), Graf Salm 5.0 × 12 × 3.3, the Doryphoros 4.2 × 12 × 4.4. Graf Salm and the Doryphoros keep the small base of their cast.
- **Pictures** `statue-<statue>.png`: near above, far below; front, right, back, top. They are a software render of the built models with back faces culled, not the game's.

### Buildings (phase 3)
- **The rule** is pure Dart in `lib/battle/world/kit_buildings.dart`. `kitModelFor` takes a building's oriented bounds (`orientedBounds`, the former `bridgeSlab`, now used by bridges and buildings) and returns a model whose long side, filled to the outline, changes by a third at most on each side; the building's seed picks among the models that fit. `kitFill` stands the model on the lowest ground of the building's cells, scaled to the outline, and in height by the geometric mean of the two scales. `KitTown` holds, for each map, the kit model or the block of each building, the roof pieces, and the destroyed buildings.
- **What fits.** On `la_trinite`, 516 of 3,721 buildings get a kit model: 173 small containers, 100 long ones, 145 each of `Structure_1` and `_3`, 109 of `_2` and 104 of `_4`. On `mesnil_au_grain`, one of its four buildings does. The others, town blocks and long farm sheds, are blocks.
- **Blocks** take the kit's grey roofs over walls in its red, blue, green, yellow and teal (`kitLooks`, which replaces `buildingLooks`). One roof in three, picked by the seed, carries a water tank or pipes on its middle cell, at their own size or smaller to fit the roof.
- **Drawing.** Each chunk draws the kit models of the buildings whose middle cell is in it, as one instanced mesh per model part: the near model within 300 m of the eye (`kitNearM`), the far box beyond. `KitModels` (`kit_models.dart`, GPU) loads the 8 models and measures their footprint; `BattlePage` loads them as a tenth step.
- **Deviation: destroyed buildings.** The plan said a destroyed building "loses its box today". It did not: the 3D world never read the delta layer. So `BattleWorld` gains `showDestroyed(cells)` (interface, then `FakeWorld`, then `SceneBattleWorld`). `BattleCubit` reads the cells of `ObjectDestroyed` into `BattleState.destroyed` when `worldVersion` changes. The view hands them on once for each change. The streamer drops the buildings standing there and makes their chunks again, with the chunks around them, where walls now face the gap.

### Relics (phase 4)
- **The statue of a relic** is `relicStatueOf` (`lib/battle/world/relic_statues.dart`, pure Dart). It is drawn at random for each battle and kept to the end, whoever takes the relic (decision 273, the designer's answer to Q-REL-21 on 2026-12-26). The draw is an FNV-1a hash of the battle's id and the relic's, so every player sees the same statue on every load and every platform, with no change to the protocol. `BattlePage` gives the battle's id to `SceneBattleWorld`.
- **Drawing.** `UnitModels` loads the three statues beside the HQ. A relic is a plinth 6 m wide and 2 m tall in its owner's colour (`teamColor`, white for nobody's), made again on capture as the pillar was, with its statue standing on it: near within 300 m of the eye (`statueNearM`), far beyond. The pillar is gone.
- **Deviation: no capture ring.** The design said the plinth's top shows the capture radius "as the ring already does". The 3D world draws no capture ring today, and the client does not know the radius, so the plinth is only the plinth.

This is the mean frame interval in headless Chromium on SwiftShader, as in M7.35, from profile web builds of the same throwaway entry. It covers two places on la_trinite, 15 s a view, 2 runs of each build. Cell (1100, 800) is M7.35's place. Cell (1340, 975) is the district with the most kit models.

| Place | View | Before | After | Change |
|---|---|---|---|---|
| (1100, 800) | Top-down | 114.1 ms | 112.4 ms | −2 % |
| (1100, 800) | Zoomed in | 123.5 ms | 131.8 ms | +7 % |
| (1100, 800) | From the unit | 399.7 ms | 403.7 ms | +1 % |
| (1340, 975) | Top-down | 161.0 ms | 157.3 ms | −2 % |
| (1340, 975) | Zoomed in | 172.9 ms | 169.3 ms | −2 % |
| (1340, 975) | From the unit | 345.6 ms | 356.3 ms | +3 % |

Two runs of one build differ by up to 10 % here, so no change can be told apart from the noise. The device check stays with M7.13.

### Pictures
They are in `docs/battle_team/screenshots/m7-36/`, named `<place>-<before|after>-<top|near|far|unit>.png`. *Before* is the build of phase 2, which draws buildings as M7.35 did; *after* is the build of phase 3. The throwaway entry is M7.35's (`?map=&cx=&cy=&hx=&hy=`), with `&d=x,y` added: the building on that cell is destroyed in the delta layer.
- `la-trinite`: commander at (1340, 975), HQ at (1330, 975).
- `la-trinite-destroyed`: commander at (1343, 962), the `Structure_2` building on (1348, 954) destroyed. `la-trinite-standing-after` is the same view with nothing destroyed. *Before* still draws the destroyed building as a block.
- `mesnil-farm`: the one building of the farm that a kit model fits, at (92, 125). `mesnil-blocks`: the long sheds at the map's west edge, drawn as blocks.
- `relics`: on `mesnil_au_grain` in battle `b-2` (`&b=b-2`), commander at (125, 122), HQ at (125, 140), three relics added with `&r=x,y;x,y;x,y`. That battle draws a different statue for each: `relic-1`, nobody's, at (115, 112) is the Zeus on a white plinth. `relic-2`, blue's, at (125, 110) is the Doryphoros on a blue plinth. `relic-3`, red's, at (135, 112) is Graf Salm on a yellow plinth (`red` is the second team, yellow in the palette). `relics-far` is zoomed out.
- `relics-taken-before` and `-after`: the same place with `&take=45`, which sends a `TickUpdate` 45 s after sign-in where blue holds `relic-1`. Its plinth turns from white to blue, its Zeus stays, and the HUD counts blue 2, red 1.

