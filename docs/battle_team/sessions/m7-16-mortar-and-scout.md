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
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 16).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Session log
