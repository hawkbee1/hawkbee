# Session M7.26: The toon soldier: team colour, its weapon, running

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 26. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (plan, data, app, `tool/models`), `packages/battle_backend` (vendored data), and any of `battle_rules`, `battle_host`, `battle_client` whose tests change with the new data · **Branch:** `bt/m7-26-toon-soldier` · **Depends on:** none.
**Skills:** `flutter_scene-idioms`, `flutter_scene-kit` (animation), `flutter_scene-performance`, `flutter_scene-verification-loop`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`.
**Read** (`plan/` is `apps/battle_team/plan/`):
- **Plan:**
  - Q-SOC-20 in `specs/95-open-questions.md`;
  - decisions 183, 235 and 248 (the hit volume, the eyes at its top);
  - the commander's `hit_box_m` and every type's `movement_class` in `data/units.yaml`;
  - `plan/poc/streamed-world.md`: "Starting budgets", "Models at hand", "Which model each element uses", steps 2 and 4;
  - the frame budget of `stack/04`.
- **The kit:** hawkbee `inbox/` (untracked, the owner's download). Only `Characters/glTF/Character_Soldier.gltf` is used.
  - It has one skin, 17 animations, the body and the head, two shoulder pads, and 14 weapons.
  - Each weapon is a rigid node under the right hand's bone `Index1.R`, placed in the grip.
  - The material `Character_Main` (vest and helmet) is the one that takes the team's colour.
  - The kit has no texture, and its buffer is embedded in the file.
- **Model pipeline:** `tool/models/` (`build.sh`, `bake_skins.mjs`, `inspect.mjs` and its budgets, `test/`); `assets/3d_models/SOURCES.md`.
- **App code:**
  - `lib/battle/world/unit_model.dart`: `infantryKind`, `UnitModels.of`, `loadUnitModels`;
  - `lib/battle/world/unit_instances.dart`: the instanced batches, and the level kept per unit;
  - `lib/battle/world/unit_armies.dart`: `armyUnitTypes`, `drawnAs`, `armyModelOf`;
  - `lib/battle/world/scene_battle_world.dart`: `show`, `_Unit`, `tick`;
  - `lib/battle/world/glide.dart`, `lib/battle/world/unit_levels.dart` (`unitLevelAt`);
  - `lib/battle/data/unit_bodies.dart`, `lib/fog/model/fog_tracker.dart`.
- **flutter_scene:**
  - `Node.clone` (it rebinds the skin and gives each clone its own primitives, which share their materials);
  - `Node.createAnimationClip` and `findAnimationByName`;
  - `AnimationClip` (`loop`, `play`, `stop`);
  - `Node.visible`.
  - Skinned content reports no bounds, so frustum culling never skips it (`flutter_scene-performance`).
- **Protocol:** `UnitView.weapon` (public: anyone who sees the unit sees it) and `UnitView.movingUntil`.

## Design
- **Which model.** A pure function picks the model of a unit:
  - its army's for the jeep and the scout of blue and red;
  - the toon soldier for every type with `movement_class: foot`: commander, soldier, engineer, medic, mortar, test unit;
  - the shared vehicle model for every other type.
- **Near units on foot:** an animated node each. It is a `Node.clone()` of the skinned model, made when the unit comes near and removed when it goes far or away.
  - It loops `Run_Gun` while it moves, or `Run` with an empty hand. It loops `Idle` while it stands.
  - A change of state stops one clip and plays the other, with no blend.
  - The weapon nodes that are not the unit's have `visible = false`.
  - This drawing is a Strategy for how near units on foot are drawn, named in its doc comment.
- **Far units on foot:** instanced as today, with the model baked in the first frame of `Idle`. They hold no weapon and take the team's colour whole.
- **The level, near or far,** is computed once per unit in `SceneBattleWorld` (`unitLevelAt`, with its hysteresis), then handed to both `UnitInstances` and the near drawing, so no unit is drawn twice or skipped for a frame.
- **The team colour** goes on the primitives whose material is `Character_Main`, at full strength: the kit has no texture to show through, so the colour is not mixed with white. Each team has one copy of that material, assigned to its clones' `Character_Main` primitives.
- **The commander's size.** Each type is drawn at its hit-box height over the soldier's, from the bundled `units.yaml` through `UnitBodies`: commander 2.7 / 1.8 = 1.5, the others 1. No 1.5 is written in `lib/`. His hit volume and his eyes grow with him (decision 259). The host's sight and shots (`FogOfWar`, `CommandHandler`), the app's sight (`FogTracker`) and its first-person camera (`UnitBodies`) all read `hit_box_m.height`, so the data change reaches them with no code change.

## Steps, in this order
1. **Plan:**
   - Rewrite Q-SOC-20 to the state of 2026-12-14, keeping what is still open. The animals keep only the jeep and the scout; every foot unit is the toon soldier. Delete the parts this replaces: the animals' commander, soldier, engineer and mortar, the test unit looking like an engineer, and the medic looking like its animal's soldier.
   - Record decision 259 in `specs/00-overview.md` as the issue words it, and the issue's "Assumed:" items in `95-open-questions.md`.
   - `data/units.yaml`: the commander's `hit_box_m` becomes `{ width: 0.9, length: 0.9, height: 2.7 }`, commented with decision 259; bump the file's `version`.
   - `plan/poc/streamed-world.md`:
     - the table "Which model each element uses";
     - a `toon_soldier` row in "Models at hand";
     - a near budget for the rigged soldier in "Starting budgets";
     - step 2: the rigged recipe beside the baked ones, and the new budget in `inspect.mjs`'s list;
     - step 4: the near units on foot are animated.
2. **Sources:**
   - Copy `Character_Soldier.gltf` into `assets_src/3d_models/toon_soldier/`, with a `license.txt` that gives the kit's page and its licence, read on the page.
   - Rewrite `SOURCES.md` wherever it becomes false:
     - the "all CC-BY" sentence and the "no skeleton" sentence;
     - a `toon_soldier` row;
     - the army rows, narrowed to the jeep and the scout.
   - The CC-BY `soldier` row stays while its source stays.
   - Leave hawkbee's `inbox/` as it is: the owner deletes it.
3. **`tool/models`:** a small `character.mjs`.
   - It keeps the weapons `AK`, `SMG`, `RocketLauncher`, `GrenadeLauncher` and `Shovel`, deletes the other nine, and keeps only the animations `Idle`, `Run` and `Run_Gun`.
   - It simplifies the body and the head while keeping `JOINTS_0` and `WEIGHTS_0`. Do not call `lighten.mjs`: it bakes skins.
   - For the far model, it sets each joint's translation, rotation and scale from frame 0 of `Idle`, deletes the weapons, then calls the existing `bakeSkins`.

   `build.sh` writes `toon_soldier_near.glb` (skinned, animated) and `toon_soldier_far.glb` (baked, no weapon, 150 triangles at most).

   **The near budget:** at most 3,000 triangles drawn per unit, counting the body, the head, the pads and its largest weapon. Measured on the source (2026-12-14): body 4,388, head 1,352, pads 88, weapons 662 (Shovel) to 1,261 (GrenadeLauncher). That makes about 7,100 per unit today. `inspect.mjs` gains a `soldier_rigged` budget that accepts a skin and counts that way.

   Delete from `build.sh` and from `assets/3d_models/`:
   - the `infantry_near` and `infantry_far` lines (the CC-BY soldier);
   - the armies' commander, soldier, engineer and mortar.

   Their sources stay in `assets_src/`. Add tests in `tool/models/test/` (`npm test`).
4. **`battle_backend`:** vendor `plan_data` again (`melos run backend:vendor` in hawkbee), so the gates run the vendored functions' tests on the new data. Say in the PR which functions to deploy.
5. **App, pure and tested:**
   - In `unit_armies.dart`:
     - `armyUnitTypes` becomes `{jeep, scout}` for both armies;
     - delete `drawnAs`, its lookup in `armyModelOf`, and its test;
     - update the comment on `vehicleUnitTypes`;
     - add a `modelOf(team, unitType, onFoot)` that returns the army's model, the toon soldier or the vehicle.
   - `UnitBodies` gains `isOnFoot(unitType)`, from `movement_class`, and `drawScaleOf(unitType)`, the type's hit-box height over the soldier's.
   - `weaponModelOf(String? weapon)` holds the issue's table; an unknown weapon or none gives an empty hand.
   - `soldierClipOf(moving:, weaponModel:)` returns `Run_Gun`, `Run` or `Idle`.
   - `Glide` gains `isMovingAt(now)`.
6. **App, GPU** (`coverage:ignore-file`, as now):
   - the near drawing of units on foot;
   - `SceneBattleWorld._Unit` keeps a mutable `weapon` and the level, both set on every `show`, and passes them to `UnitInstances` and to the near drawing; `UnitInstances` draws the far units on foot and the vehicles;
   - `UnitInstances.counts` gains `animated`.
7. **Gates** (§4, §6), with the vendored functions' tests. **Show it:** a picture of a blue commander beside a blue soldier and a red soldier, each with a different weapon, and two or three frames of one running. Use the web recipe of §6 or a throwaway entry over an in-memory host.
8. **Performance:** in a throwaway profiling entry (not committed), on the web build, with 30 near units on foot, half of them running. Give the frame time and `counts` in the session log. On the phone, the owner checks it (see below).
9. **Finish** (§5): the shared packages whose tests changed, then `battle_backend`, then `battle_team`, then hawkbee.

## Tests to write
- **Models:**
  - `Q-SOC-20 every foot unit of every team is drawn as the toon soldier`;
  - `Q-SOC-20 the jeep and the scout of blue and red keep their army's model`;
  - `Q-SOC-20 a radio, an encampment, a helicopter and a boat are drawn as the vehicle`.
- **Weapons:**
  - `M7.26 a rifle is held as the AK`, and one test per row of the table;
  - `M7.26 an unarmed unit holds nothing`;
  - `M7.26 an unknown weapon is held as an empty hand`.
- **Animations:**
  - `M7.26 a near unit runs with Run_Gun while it moves`;
  - `M7.26 an unarmed unit runs with Run`;
  - `M7.26 it plays Idle when it arrives`;
  - `M7.26 a far unit never animates`.
- **Size and sight:**
  - `decision 259 the commander is drawn 1.5 times as big`, and a soldier at 1;
  - `decision 259 the commander's hit volume is 0.9 × 0.9 × 2.7 m`, in `UnitBodies`, with his eye height 2.7 m;
  - `decision 235 the commander sees from 2.7 m`, in `FogTracker`.
- **Shared packages:** run the suites of `battle_rules`, `battle_host` and `battle_client` on the new data. The session log names the tests of decisions 183 and 248 that pass, and the tests that changed because they relied on the commander's 1.8 m.
- **Fog:** `decision 237 an enemy out of sight shows neither its weapon nor its move`, at the view over `FakeWorld`: once the host stops sending the enemy, nothing of it reaches `show`.
- **`tool/models`:**
  - only the five weapons and the three animations are left;
  - the near model is within its budget;
  - the far model is narrower than the T-pose (rest extent 2.73 × 2.22) and has no weapon node.

## Stop and ask when
- The kit's page does not say CC0, or anything else that allows commercial use with no credit.
- Simplifying cannot reach 3,000 triangles without visible damage: give the count and a picture.
- With 30 near units on foot, the web build takes more than 33 ms per frame from above, or more than 16.6 ms in first person (`stack/04`). Give the numbers; do not cut the feature.

## Pitfalls
- **The rest pose is a T-pose** (2.73 wide, 2.22 tall, in model units). Bake the far model in `Idle` frame 0, never in the rest pose, and fit the size by the posed height.
- **The weapons are not skinned.** They are rigid children of `Index1.R`, each with its own scale (the AK at 0.42). Keep them as nodes in the near model, so they follow the hand.
- **Shared materials:** clones share the material objects. Assign each team's copy of `Character_Main`; never change the colour of the shared material.
- **The facing:** check which way the soldier faces and set `frontYaw` from that; do not assume +Z.
- **`hidden` in `UnitInstances`** means the body the eye is inside (first person), not a unit out of sight: a unit out of sight never reaches `show`. Name the new parameter `insideEye`.
- **No wire change**, but the hosts read `units.yaml`: they are rebuilt for the new hit volume.
- **Snapshots** keep no unit data: check that a running battle's snapshot still reads. If it does not, say so in the session log, as M7.25 did.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 26).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Before it runs live
- Rebuild both hosts (8081, 8083) and the app; deploy the functions the backend PR names.
- The owner runs a battle on the phone with about 30 units on screen and says whether it stays smooth.

## Session log
**Built** (branch `bt/m7-26-toon-soldier` in hawkbee, `battle_team` and `battle_host`):
- **Plan:** decision 259 in `00-overview.md`; Q-SOC-20 rewritten to 2026-12-14 (only the jeep and the scout keep the army's look; on foot is `movement_class: foot`, every other type is the shared vehicle); Q-UNIT-33 records the assumption that the commander's eyes are at 2.7 m; `units.yaml` version 17, the commander's `hit_box_m` 0.9 × 0.9 × 2.7. `poc/streamed-world.md`: a toon soldier budget, a `toon_soldier` row in "Models at hand", the model table, the rigged recipe in step 2 and the animated near units in step 4.
- **Sources:** `assets_src/3d_models/toon_soldier/Character_Soldier.gltf` with its `license.txt`. The kit's page (https://quaternius.com/packs/toonshootergamekit.html) says CC0, "free to use in personal and commercial projects". `SOURCES.md` has the new row, and the army rows are narrowed to the scout and the jeep.
- **`tool/models`:**
  - `character.mjs`, the rigged recipe: `keepOnly`, `keepAttributes`, `poseAt` (cubic splines included), `buildNear`, `buildFar`.
  - `recipes.mjs`: the no-texture recipe and `simplifyTo`, moved out of `lighten.mjs` so that `character.mjs` reuses them for the far model.
  - `common.mjs`: `HAND_BONE`, `weaponNodes`, `riggedTriangles`.
  - `inspect.mjs`: the `soldier_rigged` budget.
  - `build.sh`: writes `toon_soldier_near.glb` and `toon_soldier_far.glb`, and no longer builds `infantry_*` or the armies' commander, soldier, engineer and mortar (those files are deleted; their sources stay).
  - `test/character.test.mjs`: 27 tests pass in `npm test`.
- **App, pure and tested:**
  - `unit_armies.dart`: `armyUnitTypes` is `{jeep, scout}`, `drawnAs` is gone, and the new `DrawnModel` (`ArmyModel`, `SoldierModel`, `VehicleModel`) and `modelOf(team, unitType, onFoot:)` choose the model.
  - `soldier_look.dart`: `soldierTeamMaterial`, `soldierWeaponModels`, `weaponModelOf`, `SoldierClip`, `soldierClipOf`, `animatesAt`.
  - `near_drawing.dart`: `NearUnitDrawing` (the Strategy's interface) and `drawingOf`, the hand-over between an instance and the near drawing, so that no unit is drawn twice or skipped.
  - `UnitBodies.isOnFoot` and `drawScaleOf` (a unit on foot's hit-box height over the soldier's; 1 for every other type, whose model is fitted to its own size).
  - `Glide.isMovingAt`.
- **App, GPU** (`coverage:ignore-file`):
  - `animated_soldiers.dart`: `AnimatedSoldiers`, the Strategy, a clone per near unit on foot. Each team has one copy of `Character_Main` at full strength. Only the slot's weapon is visible. Clips switch by `stop` + weight 0 and weight 1 + `play`: a stopped clip still counts in flutter_scene's blend at its time 0, so stopping it alone would blend.
  - `UnitInstances.place` takes the model, the level, the scale, `moving`, `weapon` and `insideEye`. Through `drawingOf`, it hands near units on foot to the Strategy and instances everything else.
  - `counts` gains `animated`.
  - `SceneBattleWorld` takes `UnitBodies`, owns `nearM` and computes each unit's level once per frame. Its `_Unit` keeps the weapon of every `show`. `unitCounts` is new.
  - `unit_model.dart`: `soldierKind`, `SoldierTemplate`, and `UnitModels.of(DrawnModel)`. The near clone is fitted by the far model's box, which is baked in the same frame.
- **`battle_host`:** the five "COMBAT-38 the final blow of a commander" tests aimed level, which flew over the soldier once the commander's eyes were at 2.7 m. They now aim from his eyes at the middle of the soldier (heights read from the plan's data). Seeds and outcomes are unchanged.

**Deviations:**
- `battle_backend` has no change: `melos run backend:vendor` writes the vendored copies into hawkbee's `backend/functions/*/vendor/plan_data`, so that is where the vendored data is committed. Deploy the six functions whose `plan_data` changed: `bt_battle_log`, `bt_create_battle`, `bt_create_war`, `bt_daily_stats`, `bt_end_battle`, `bt_guild_requests`.
- `vehicleUnitTypes` is deleted rather than re-commented: `modelOf` decides by the movement class, so nothing read it any more.
- The near clone takes its size from the far model's box (a skinned model reports no bounds). `frontYaw` is 0: the left foot is on +X and the hand holds the weapon forward on +Z, and the running soldier faces the way he runs on the screenshot.
- `FakeWorld` keeps the units it was shown (`shown`), for the decision 237 test of the weapon and the move.

**Tests:**
- Rule tests: Q-SOC-20 (`unit_armies_test.dart`); M7.26 weapons, clips and `animatesAt` (`soldier_look_test.dart`); the hand-over (`near_drawing_test.dart`); the model's clip, weapon and material names against `toon_soldier_near.glb` (`soldier_model_asset_test.dart`); decision 259 (`unit_bodies_test.dart`); decisions 235 and 259, the commander seeing from 2.7 m over a 2 m ridge that stops a soldier's line (`fog_tracker_test.dart`); decision 237, an enemy out of sight shows neither its weapon nor its move (`battle_view_fog_test.dart`); `Glide.isMovingAt` (`glide_test.dart`).
- Shared packages on the new data:
  - `battle_rules`: 671 tests pass.
  - `battle_client`: 321 pass, including `decision 183 a mortar does not fly: it is not aimed`.
  - `battle_host`: 532 pass, including `COMBAT-14 decision 183 a first-person shot flies to the first hit volume on its path` and the `decision 248 a first-person shot` group (it leaves from the eyes; the HQ is hit only within its building as drawn; an object that blocks sight stands 10 m tall; a unit reaches 15 m around).
- Changed because they relied on the commander's 1.8 m: the five COMBAT-38 final-blow tests of `battle_host`.
- The vendored functions' tests pass: create_battle 4, create_war 4, end_battle 3, battle_log 3, daily_stats 15, guild_requests 3.
- A running battle's snapshot still reads: it stores each unit's type id, and the hit box comes from the data when it is read.

**Review** (six agents; report in hawkbee `docs/reviews/review.md`, not committed):
- Fixed: a Critical bug, `drawScaleOf` scaling every type (the tank drew 8.1 m long). Also fixed: the hand-over moved out of the GPU file into `drawingOf`; the GLB name test; the stale CC-BY soldier text of the POC; the test-style findings (matchers, one case per test, groups); batch names from `DrawnModel.name` (`runtimeType` is minified on the web); `nearM` on the world; one budget check in `build.sh`.
- Deferred:
  - the run plays even when the platform asks for reduced motion (WCAG 2.3.3, AAA): the run shows game state, and a change is outside the issue;
  - the soldier's 1.8 m in `soldierKind` and the army fallback of `UnitModels.of` stay in the coverage-ignored loader;
  - no host test named for decision 259 beyond the five re-aimed ones;
  - the kit's glTF keeps its embedded buffer, as downloaded.
- App suite after the review: 1,077 tests pass, 100 % line coverage.

**Numbers:**
- Models: near 2,992 triangles drawn per unit (from 7,269; body, head, pads and the largest weapon), 29 parts in all, about 14 drawn per unit with its weapon, 546 KB. Far: 147 triangles, 1.41 × 2.15 model units against the T-pose's 2.73 × 2.22, 11 KB.
- Performance, from a throwaway entry (`tool/m726/demo_main.dart`, not committed): the real `BattlePage` over an in-memory host, a profile web build, Chromium on SwiftShader under Xvfb, 1,400 × 900. Thirty units on foot, 15 running. Frame times from `requestAnimationFrame`:

  | View | Counts | Mean | Median | p95 |
  |---|---|---|---|---|
  | From 700 m, every unit far | far 30 | 106.4 ms | 133.4 ms | 183.4 ms |
  | Zoomed in from above | animated 30 | 117.1 ms | 166.6 ms | 216.7 ms |
  | First person, from the commander | animated 29 | 146.0 ms | 233.2 ms | 283.2 ms |

  This is past both budgets (33 ms from above, 16.6 ms in first person), but the container has no GPU: SwiftShader renders on the CPU, and the scene with no near unit already takes 106 ms. The 30 animated units add about 11 ms on the mean from above. These numbers do not tell whether the feature fits on a device: the owner's phone check decides (see "Before it runs live").

**Pictures** (web build, the throwaway entry above; the teams are `team-1` and `team-2`, blue and yellow):

| A blue commander (AK), a blue soldier (SMG), a yellow soldier (rocket launcher) | Close |
|---|---|
| ![soldiers](../screenshots/m7-26-soldiers-en.png) | ![close](../screenshots/m7-26-soldiers-close.png) |

| A blue soldier running with his AK, three frames 250 ms apart | | |
|---|---|---|
| ![run 0](../screenshots/m7-26-run-0.png) | ![run 1](../screenshots/m7-26-run-1.png) | ![run 2](../screenshots/m7-26-run-2.png) |

| Thirty units on foot from above | First person, the yellow team running |
|---|---|
| ![thirty](../screenshots/m7-26-thirty.png) | ![first person](../screenshots/m7-26-first-person.png) |

**Noticed, not changed:**
- `teamColor` knows only `team-1` to `team-5`. The playtest's `blue` and `red` both come out grey, so a playtest battle shows no team colour on its soldiers.
- `lib/main.dart` is the scaffold's hello-world and keeps two analyzer infos (a deprecated Material import, a constructor type name). Every other file is clean.
