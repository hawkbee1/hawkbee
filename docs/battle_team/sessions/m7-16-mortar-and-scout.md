# Session M7.16: The mortar and the motorbike scout

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 16. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (`plan/data` and app), `packages/battle_rules`, `packages/battle_host`, `packages/battle_protocol`, `packages/battle_stats`, `packages/battle_client` · **Branch:** `bt/m7-16-mortar-scout` · **Depends on:** M7.15 (merged, or stack on it).
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`.
**Read** (`plan/` is `apps/battle_team/plan/`): decisions 242, 243, 244; COMBAT-55 (bombard), UNIT-34 (scout), UNIT-38; Q-UNIT-28, Q-UNIT-29; `plan/data/units.yaml` (the header, `scout`, `artillery`, `jeep`, `soldier`), `plan/data/combat.yaml` (`artillery` weapon, its multipliers, splash, missed shots), `plan/data/terrain.yaml` (the `wheeled` profile), `plan/milestones/economy.yaml` (prices).

## Values: suggested defaults
The designer, 2026-11-30: the new units take suggested defaults, tuned in testing. Write these into `plan/data`, each marked `# placeholder`:

- **Unit `mortar`** (replaces the unit `artillery`; the category stays `artillery`): `movement_class: foot`, `armor_type: infantry`, `hit_box_m: { width: 0.8, length: 1.2, height: 1.8 }`, `weight: 2`, `hp: 90`, `ap_per_m: 1.2`, `attack: 10`, `defense: 4`, `move_speed: 4`, `vision_range: 120`; `weapons: { default: mortar, allowed: [mortar] }`; `actions: [capture, push]`.
- **Weapon `mortar`** (replaces the weapon `artillery`): `base_damage: 30`, `range_m: 800`, `ap_per_shot: 10`, `base_accuracy: 0.40`, `rate_of_fire_rpm: 6`, `magazine_capacity: 1`, `reload_time_s: 8`, `unload_time_s: 10`, `move_while_loaded: false`, `airborne_factor: 0.0`, `splash_radius_m: 6`, `deforms_terrain: true`, `indirect_fire: true`. Multipliers: infantry 1.0, light_vehicle 0.8, heavy_vehicle 0.3, structure 1.0, hq 0.8, relic 0.
- **Scout**: `movement_class: wheeled`, `armor_type: infantry` (the rider is exposed), `hit_box_m: { width: 0.8, length: 2.0, height: 1.6 }`, `weight: 2`, `ap_per_m: 0.2`, `move_speed: 20`; the rest unchanged (`hp: 70`, `vision_range: 300`, rifle, `actions: [capture, push, observe]`, observe can't move).

Then tick Q-UNIT-28 and Q-UNIT-29's remaining "Open" parts with "→ suggested defaults, tuned in testing (designer, 2026-11-30)".

## Steps, in this order
1. **`plan/data`** as above; the `version:` of each changed file goes up by one; every reference to the unit or weapon `artillery` follows (the commander's `allowed` list, the comments of `combat.yaml`).
2. **`battle_rules`**: data load and validation; tests that name the artillery unit or weapon (`hit_chance_test`, `weapons_test`) and the scenario harness (`ArtilleryOrder`, `'artillery'` in `scenario.dart`, `scenario_runner.dart`): rename to `mortar` where it means the unit or the weapon, keep "bombard" where it means the attack kind.
3. **`battle_protocol`**, **`battle_stats`**, **`battle_client`**, **`battle_host`**: samples, fixtures and tests that use `artillery` as a unit type or weapon; `command_handler.dart`'s mention. Frozen samples change: regenerate them as M6.2 says, not by hand.
4. **The app**: `unit_model.dart` (`vehicleUnitTypes`: the mortar is on foot, the scout a vehicle model until its own exists), `sound_bank.dart` (the mortar's sound).
5. **Gates** per package; **show it** (a mortar pounding a place on a testing battle: one shot, splash, crater); **finish** (§5).

## Tests to write
- `decision 242 the mortar is on foot and carries no anti_tank` (data).
- `decision 243 the scout moves with the wheeled profile` (data).
- `decision 244 a pound is one shot per order` (host: a `FireAtPosition` fires once and leaves no standing order).
- `COMBAT-55 a mortar shot splashes and deforms the ground`.

## Stop and ask when
- A suggested value breaks a rule elsewhere (a weight a transport can't carry, a range beyond the sight rules of indirect fire).

## Pitfalls
- `plan/data` is also bundled in the app and in the host's Docker build (`packages/battle_host/build/docker/plan/data/`): rebuild, don't copy by hand.
- Battles already in the local Appwrite may hold `artillery` units: a host loading them fails. Say so in the PR; close or recreate the testing battles with the `appwrite-local` skill if the owner agrees.

## Acceptance criteria
- [x] The acceptance criteria of the issue (m7-client.md, Issue 16): the data loads and validates and every package's tests pass on the real files; the pound is proved by tests, not by a picture (see the log).
- [x] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6), except the screenshot of §6 "Showable" (see the log).

## Session log
**Built** (2026-11-30, branch `bt/m7-16-mortar-scout` in each repository, stacked on `bt/m7-15-ap-only`: M7.15 is not merged):
- **`plan/data`** (`battle_team`): `units.yaml` v16: the unit `artillery` is the **mortar** (foot, infantry armour, 0.8 × 1.2 × 1.8 m, weight 2, 90 HP, 1.2 AP/m, speed 4, sight 120 m, weapon `mortar`), the scout is **wheeled** (infantry armour, 0.8 × 2.0 × 1.6 m, weight 2, 0.2 AP/m, speed 20); `test_unit`'s allowed list says `mortar`. `combat.yaml` v15: the weapon `artillery` is the weapon `mortar` (30 damage, 800 m, 10 AP, accuracy 0.40, 6 rpm, reload 8 s, unload 10 s, splash 6 m, crater, indirect) with its multipliers. Every changed value is marked `# placeholder`; the comments of `combat.yaml` follow. Specs: MAP-11 to MAP-13 and the roster table of UNIT (the mortar on foot, the scout wheeled), the 3 mortar shots of a full pool in `96-design-risks.md`, Q-UNIT-28 and Q-UNIT-29 ticked "suggested defaults, tuned in testing (designer, 2026-11-30)". `stack/05` still says "an artillery splash is 8 m": a stack record, left as it is.
- **`battle_rules`**: no code needed for the data (it loads and validates as is). The harness order `ArtilleryOrder` / `order: artillery` is now `BombardOrder` / `order: bombard` (the attack kind, COMBAT-55); the scenario `artillery_radio_relay.yaml` is `mortar_radio_relay.yaml` (the mortar is 700 m from the tanks: its range is 800 m now) with its expected summary (`damage=10.50`, `ap_used=20.00`, the second shot at 8 s). `weapons_test` reads the mortar. New `test/src/data/plan_roster_test.dart` reads the real files.
- **`battle_protocol`**, **`battle_stats`**: the sample and fixture strings name the mortar; the frozen samples and the stats log were regenerated by their tools (the protocol's with the original key order kept), no format change.
- **`battle_host`**: tests and helpers use `mortar-1` of type `mortar`; the recorded streams of `battle_client` were regenerated with `tool/record_streams.dart`. `lib/` needed no change (a comment).
- **`battle_client`**: the pre-check tests name the mortar and its 800 m range; the regenerated streams.
- **The app**: `vehicleUnitTypes` is `jeep`, `tank`, `truck`, `scout` (the mortar takes the infantry model, the scout the vehicle one until its own exists: a 5.85 m tank-sized scout on the map); `SoundBank`: the mortar walks (`foot`), the scout has an engine, the mortar's shot is the `cannon` file (no new sound); the ARB names `mortar` / Mortier in `battleWeapon` and `unitTypeName`.
- **Backend**: `tool/vendor_packages.dart` re-vendored the functions (`create_war` and `create_battle` tests pass).

**Tests named by the session**: `decision 242 the mortar is on foot and carries no anti_tank` and `decision 243 the scout moves with the wheeled profile` (rules `plan_roster_test.dart`, real files), `decision 244 a pound is one shot per order` and `COMBAT-55 a mortar shot splashes and deforms the ground` (host `orders_test.dart`: a `FireAtPosition` is one `Attacked`, 10 AP, an empty magazine, nothing waiting and no second shot after 2 minutes; an enemy and a friend on the aimed cell both take 30, a unit 22 m away none, the crater is dug on the aimed point with radius 6). Also `UNIT-37 a truck and a boat carry the mortar and the scout` (weight 2 fits `max_unit_weight` 2, the stop-and-ask check of the session), `UNIT-34 the scout keeps capture, push and observe`, `decision 242 decision 243 the mortar walks, the scout rides an engine` (app).

**Gates** (format, `dart analyze --fatal-infos` clean; 100 % lines, `optimization: false`): `battle_rules` 654 tests, `battle_protocol` 791, `battle_stats` 33, `battle_client` 285, `battle_host` 497 (3 live tests skipped, they need Appwrite), the app 772. The app's analyze keeps the two infos of `lib/main.dart` noted in M7.15.

**Deviations**:
- Naming (assumed, not a rule): `ArtilleryOrder` is `BombardOrder`, not `MortarOrder`: the order is the attack kind, the unit and the weapon are the mortar. `artillery` stays where it means the category or COMBAT-12's indirect fire (the `artillery:` parameter of `HitChance.landingPoint`, the synthetic `cannon` of `hit_chance_test`).
- Tests that depended on the old numbers: the host's unload is 10 s (was 30); the truck test now holds six units (the scout weighs 2) and the `too_heavy` case is the jeep, the mortar being refused only because the truck is full; the crater test uses seed 21 (the shot of seed 20 digs no crater under radius 6); the pre-check's range cases are 700 m and 801 m.
- No new sound: "the mortar's sound" is the `cannon` file.

**Not done**: the picture. A web build with a throwaway entry needs a host that digs a crater, and a live host run closes the running playtest battle and resets its passwords (workflow §6), which I did not do without the owner. The acceptance ("one shot, splash and crater") is proved on the real data by the two host tests above, not by an image. To see it: start a host and `dart run tool/playtest.dart` (docs/battle_team/playtest.md), buy a mortar with the test unit's battle (`test_units` on; the roster now lists `mortar`), deploy it near a unit and fire at a position (**Fire at position**, then a tap).

**After the merge**: the hosts must be rebuilt (`docker/prepare.sh …` then `docker build`: `packages/battle_host/build/docker/plan/data/` is a stale copy until then), and a battle in the local Appwrite or a host's `--data` folder that holds an `artillery` unit or weapon cannot be loaded by the new host: close or recreate the testing battles (`appwrite-local`), the owner to say when. The scout's new class changes its AP cost (0.2 AP/m, 150 m on 30 AP) and the mortar's (1.2 AP/m, 25 m): tune in testing.
