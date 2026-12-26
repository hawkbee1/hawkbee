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
**Status:** Waiting for the owner to download the four statues (Sketchfab needs a login) as glTF into `inbox/statues/{zeus_artemision,graf_salm,doryphoros,nio_guardian}/`. The designer picked all four on 2026-12-26, one per relic, picked at map creation; assumed: seeded by the relic so it is stable on every load (Q- to write). Until they are there, build Phase 3. Sketchfab: d4876aa609304682945145debedfc77e (Zeus or Poseidon, SMK), db96e43147a54ef881aca1549435481e (Graf Salm, noe-3d), 2b213f98afa742a5880af130b4d4eddc (Doryphoros, SMK), bba1547659574d4fad26da6e6d00f77f (Nio guardian, Mia), all CC0.
**Scope:** find, check and picture the CC0 statues; ask the designer; build the chosen one.
**Files touched:** `assets_src/3d_models/<statue>/`, `tool/models/*`, `assets/3d_models/`.
**Acceptance criteria:** the designer picked one. Its source, author and licence are in `SOURCES.md`. Near and far fit the `relic` budget.

### Phase 2: kit models
**Status:** Done
**Scope:** the `building` kind, the recipes, the lightened kit buildings.
**Files touched:** `tool/models/*`, `assets_src/3d_models/toon_shooter_kit/`, `assets/3d_models/`, `pubspec.yaml`.
**Acceptance criteria:** every kit model used is within budget (`inspect.mjs`); `build.sh` rebuilds them.

### Phase 3: buildings drawn with the kit
**Status:** Todo
**Scope:** the fitting rule; instancing per chunk; kit colours and roof pieces on the blocks.
**Files touched:** `lib/battle/world/building_mesh.dart`, a new `lib/battle/world/kit_buildings.dart`, the streamer and `scene_battle_world.dart`, tests.
**Acceptance criteria:**
- On `mesnil_au_grain` (a farm) and `la_trinite` (a town), buildings are kit models where they fit and kit-coloured blocks elsewhere; the same building gets the same model on every load.
- A destroyed building disappears.
- Frame time on `la_trinite` measured before and after, in the log.

### Phase 4: relics as statues
**Status:** Todo
**Scope:** the statue and its plinth in place of the pillar.
**Files touched:** `lib/battle/world/scene_battle_world.dart`, `unit_model.dart` or a new model loader, tests through `FakeWorld` where the interface changed.
**Acceptance criteria:** each relic is the statue on a plinth of its owner's colour, white for nobody's, changing on capture.

### Phase 5: docs
**Status:** Todo
**Scope:** this log, with pictures in `docs/battle_team/screenshots/m7-36/`; the README row.
