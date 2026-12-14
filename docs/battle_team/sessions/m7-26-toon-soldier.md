# Session M7.26: The toon soldier: team colour, its weapon, running

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 26. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (plan, data, app, `tool/models`), `packages/battle_backend` (vendored data) · **Branch:** `bt/m7-26-toon-soldier` · **Depends on:** none.
**Skills:** `flutter_scene-idioms`, `flutter_scene-kit` (animation, pooling), `flutter_scene-performance`, `flutter_scene-verification-loop`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`.
**Read** (`plan/` is `apps/battle_team/plan/`):
- **Plan:** Q-SOC-20 in `specs/95-open-questions.md`; decisions 183, 235 and 248 (the hit volume, the eyes at its top); the commander's `hit_box_m` in `data/units.yaml`; "Which model each element uses" and step 2 of `plan/poc/streamed-world.md`; the frame budget of `stack/04`.
- **The kit:** hawkbee `inbox/` (untracked, the owner's download). Only `Characters/glTF/Character_Soldier.gltf` is used: one skin, 17 animations, the body and the head, two shoulder pads, and 14 weapons. Each weapon is a rigid node under the right hand's bone `Index1.R`, placed in the grip. The colour that turns into the team's is the material `Character_Main` (vest and helmet). The kit has no texture.
- **Model pipeline:** `tool/models/` (`build.sh`, `lighten.mjs`, `bake_skins.mjs`, `inspect.mjs` and its budgets, `test/`); `assets/3d_models/SOURCES.md`.
- **App code** (`lib/battle/world/`):
  - `unit_model.dart`: `UnitKind`, `infantryKind`, `UnitShape` and its `tint`, `loadUnitModels`;
  - `unit_instances.dart`: one `InstancedMesh` per model, level and part, and the near and far levels;
  - `unit_armies.dart`: `armyUnitTypes`, `drawnAs`, `armyModelOf`;
  - `scene_battle_world.dart`: `show`, which gives each unit its `Glide`, and `tick`;
  - `glide.dart`; `tree_model.dart` (`loadModelParts`).
- **flutter_scene:** `Node.clone`, `Node.createAnimationClip` and `findAnimationByName`, `AnimationClip` (`loop`, `playbackTimeScale`, `seek`), `Node.visible`. Skinned content reports no bounds, so frustum culling never skips it (`flutter_scene-performance`).
- **Protocol:** `UnitView.weapon` (public: anyone who sees the unit sees it) and `UnitView.movingUntil`.

## Design
Two ways to draw a unit on foot, chosen by a pure function and tested:
- **near:** an animated node, a `Node.clone()` of the skinned model taken from a pool. It plays `Run_Gun` (or `Run` with an empty hand) in a loop while it moves, and `Idle` in a loop while it stands, with a short cross-fade between the two (clip weights). The weapon nodes that are not the unit's are `visible = false`. Give each clone a different start time in `Idle`, so a group does not breathe in step.
- **far:** instanced as today, baked in the first frame of `Idle`, with no weapon, tinted whole.

A unit moves from one way to the other the way it already switches between near and far. Every near unit on foot costs skinning and a draw of its own.

The team colour goes on the parts whose material is `Character_Main`, at full strength: the kit has no texture to show through, so there is no mixing with white. The animated nodes use one material per team, shared by the clones of that team.

The commander is drawn 1.5 times as big, near and far: a scale on his node and on his instances. His hit volume grows with him (decision 259), and his eyes with it: the host's sight and shots (`FogOfWar`, `CommandHandler`), the app's sight (`FogTracker`) and its first-person camera (`UnitBodies`) all read `hit_box_m.height`, so the data change reaches them with no code change.

## Steps, in this order
1. **Plan:**
   - Record the designer's note of 2026-12-14 in Q-SOC-20 as the issue words it.
   - Record decision 259 in `specs/00-overview.md` as the issue words it, and the issue's "Assumed:" item in `95-open-questions.md`.
   - `data/units.yaml`: the commander's `hit_box_m` becomes `{ width: 0.9, length: 0.9, height: 2.7 }`, commented with decision 259; bump the file's `version`.
   - Update the table "Which model each element uses": foot units of every team use the toon soldier; the worms and spiders keep only their jeep and scout.
2. **Sources:**
   - Copy `Character_Soldier.gltf` into `assets_src/3d_models/toon_soldier/`, with a `license.txt` that gives the kit's page and its licence, read on the page.
   - Add a row to `SOURCES.md`, which today says that every download is CC-BY.
   - Leave hawkbee's `inbox/` as it is: the owner deletes it.
3. **`tool/models`:** a recipe for a rigged character. Either extend `lighten.mjs` or write a small `character.mjs`, whichever is simpler. It must:
   - keep only the weapons in `--keep-weapons AK,SMG,RocketLauncher,GrenadeLauncher,Shovel`;
   - keep only the animations in `--keep-animations Idle,Run,Run_Gun`;
   - simplify while keeping `JOINTS_0` and `WEIGHTS_0`;
   - bake the far model with `--pose Idle` (frame 0).

   `build.sh` writes two files:
   - `infantry_near.glb`, skinned and animated, under an `infantry_rigged` budget that accepts a skin;
   - `infantry_far.glb`, baked, without weapons, under the 150-triangle budget.

   Remove the `infantry_*` lines of the CC-BY soldier and the armies' foot units (commander, soldier, engineer, mortar) from `build.sh` and from `assets/3d_models/`. Their sources stay in `assets_src/`. Add tests in `tool/models/test/` (`npm test`).
4. **App, pure and tested:**
   - In `unit_armies.dart`, `armyUnitTypes` drops the foot units, and `drawnAs` loses what no longer matters.
   - A `weaponModelOf(String? weapon)` holds the issue's table.
   - Something like `unitDrawAt(level, moving, hidden)` returns `running`, `idle`, `far` or `none`.
   - The commander's drawing scale, 1.5, beside `infantryKind`.
   - A play rate grows with the drawn ground speed, so the feet do not slide. Glide gains whether it is moving at a time, and its speed then. The reference speed is a constant set by eye; give its value in the log.
5. **App, GPU** (`coverage:ignore-file`, as now):
   - `UnitKind` gains the tint by material name.
   - A pool of animated nodes, behind its own class, named as a Strategy or an Object Pool in its doc comment. `SceneBattleWorld` passes it `UnitView.weapon` and the glide. `UnitInstances` draws only the far units on foot.
   - The debug overlay's `counts` gains `running`.
6. **Gates** (§4, §6). **Show it:** a picture of a blue commander beside a blue soldier and a red soldier, each with a different weapon, and two or three frames of one running. Use the web recipe of §6 or a throwaway entry over an in-memory host.
7. **Performance:** in the web build, with 30 near units on foot, half running, give the frame time and `counts` in the log. On the phone, the owner checks it (see below).
8. **`battle_backend`:** vendor `plan_data` again (`melos run backend:vendor` in hawkbee). Say in the PR which functions to deploy.
9. **Finish** (§5): battle_team, backend, then hawkbee.

## Tests to write
- `M7.26 every foot unit of every team is drawn as the toon soldier`; `M7.26 the jeep and the scout of blue and red keep their army's model`.
- `M7.26 a rifle is held as the AK`, and one test per row of the table; `M7.26 an unarmed unit holds nothing`.
- `M7.26 a near unit runs while it moves`; `M7.26 it plays Idle when it arrives`; `M7.26 a far unit never animates`.
- `M7.26 the commander is drawn 1.5 times as big`, near and far.
- `decision 259 the commander's hit volume is 0.9 × 0.9 × 2.7 m` (app `UnitBodies`, and his eye height 2.7 m).
- Run the suites of `battle_rules`, `battle_host` and `battle_client` against the new data: a test that relied on the commander's 1.8 m changes, and the log names it.
- `decision 237 a unit out of sight neither runs nor shows a weapon`.
- The play rate: zero at rest, and growing with the speed.
- `tool/models`: only the kept weapons and animations are left; the far model is narrower than the T-pose (rest extent 2.73 × 2.22) and has no weapon node; only `Character_Main` is tagged for the tint.

## Stop and ask when
- The kit's page does not say CC0, or anything else that allows commercial use with no credit.
- With 30 near units on foot, the frame time is above the `stack/04` budget in the web build. Give the numbers; do not cut the feature.

## Pitfalls
- **The rest pose is a T-pose** (2.73 wide, 2.22 tall, in model units). Bake the far model in `Idle` frame 0, never in the rest pose, and fit the 1.8 m by the posed height.
- **The weapons are not skinned.** They are rigid children of `Index1.R`, with their own scale (the AK at 0.42). Keep them as nodes in the near model, so they follow the hand.
- **Triangles:** 6,956 with the AK, against a near budget of 3,000. `lighten.mjs` bakes skins, so the rigged recipe must not call it as it is.
- **Shared materials:** `Node.clone()` shares materials. Painting one clone paints them all, so make one material per team.
- **The facing:** check which way the soldier faces and set `frontYaw` from that; do not assume +Z.
- **No wire change**, but the hosts read `units.yaml`: they are rebuilt for the new hit volume.
- Snapshots keep no unit data: check that a running battle's snapshot still reads; if it does not, say so in the log, as M7.25 did.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 26).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Before it runs live
- Rebuild both hosts (8081, 8083) and the app; deploy the functions the backend PR names.
- The owner runs a battle on the phone with about 30 units on screen and says whether it stays smooth.
