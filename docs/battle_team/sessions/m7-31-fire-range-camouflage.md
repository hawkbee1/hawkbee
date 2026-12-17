# Session M7.31: Firing costs 5 AP, ranges and sight fit the moves, camouflage

**Specification:** M7 Issue 31 (`apps/battle_team/plan/milestones/m7-client.md`), decisions 266 and 267, Q-CBT-45, Q-UNIT-35. Read decision 59 and the effective-vision formula (`plan/specs/10-map-and-terrain.md`, MAP-26 to MAP-35), decisions 167, 245, 246, COMBAT-06, COMBAT-11, COMBAT-12, and the M7.30 session log first.
**Packages:** `battle_rules`, `battle_host`, `battle_client` (tests), `apps/battle_team` (plan, data, app) · **Branch:** `bt/m7-31-fire-range-camouflage` · **Commits:** local, one per phase, no push, no PR.
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`, `vgv-ai-flutter-plugin:green-gate`.

## Why
The owner's tests: ranges and sight are far too long for what moving costs. A soldier walks 30 m on its 30 AP (`ap_per_m` 1.0), but sees 150 m and its rifle reaches 400 m for 2 AP a shot, so nobody has to move to fight.

Decision 266 sets a basic shot at 5 AP and cuts ranges and sight, so that moving is part of every fight. Decision 267 adds camouflage: a unit can stay hidden close to an enemy.

## Design
- **Data** (values of Q-CBT-45 and Q-UNIT-35, placeholders):
  - `combat.yaml`: the rifle's `ap_per_shot` goes from 2 to 5 and its `range_m` from 400 to 30.
  - `units.yaml`: `vision_range` is 30 for the commander, soldier, engineer, medic and mortar, and 150 for the scout.
  - `units.yaml`: a new key, `camouflage_m: 10`, on the units on foot (commander, soldier, engineer, medic, mortar, test unit). With no key, a unit's camouflage is 0.
- **Rules.**
  - Camouflage is a component of the unit type (M7.30), and the loader reads it.
  - `Vision.effectiveRange` takes the target's `camouflageM` and subtracts it after weather, terrain and height, never below 0, before the forest's cost.
  - The spec's formula gains the term, and a new rule MAP-51 states camouflage (decision 267).
  - Ground sight passes no camouflage: the ground fog does not change (decision 246).
- **Host.** `FogOfWar` checks each observer–target pair with the target's camouflage, for an enemy observer only. A unit is never hidden from its own team. The fire check (COMBAT-11: a unit fires only at what it sees) uses the same sight. No wire change: the enemy never learns a camouflage, and the app reads its own units' camouflage from the bundled data.
- **Balance sheet.** `packages/battle_rules/tool/balance_sheet.dart` prints one row per unit type of the real data:
  - the metres it covers with 10 AP on flat grass;
  - the shots 30 AP buy with its default weapon;
  - its sight, its default weapon's range and its camouflage;
  - the AP of a peek: the move of one range length in and out.

  A test runs the tool on `plan/data`, so it keeps working. The designer runs it after each change of values.
- **App.** Where the unit card shows a unit's sight, it shows its camouflage beside it. English and French.

## Implementation Phases

### Phase 1: data and rules
**Status:** todo
**Scope:** the values; `camouflage_m` read into the camouflage component; `Vision.effectiveRange` with the target's camouflage; the balance sheet; the spec's formula and MAP-51.
**Files touched:** `apps/battle_team/plan/data/combat.yaml`, `units.yaml`, `plan/specs/10-map-and-terrain.md`; `packages/battle_rules/lib/**`, `tool/balance_sheet.dart`, tests.
**Acceptance criteria:**
- A soldier with 30 AP can pay for 6 rifle shots, or a 10 m move and 4 shots; the rifle refuses a target at 31 m.
- The effective range of a soldier toward a unit with 10 m of camouflage is 20 m in clear weather on flat grass, and 30 m toward a tank.
- The balance sheet prints every unit type of `units.yaml`.
**Validation:** `dart analyze --fatal-infos`, `dart format`, tests with 100 % line coverage, `optimization: false` (VGV MCP `test` tool).

### Phase 2: host and client
**Status:** todo
**Scope:** camouflage in `FogOfWar` and in the fire check; the client's fog test.
**Files touched:** `packages/battle_host/lib/src/fog/**`, `lib/src/orders/**`, `packages/battle_host/test/**/client_fog_test.dart`, tests.
**Acceptance criteria:**
- An enemy soldier is seen at 20 m and not at 21 m, and is fired at only once seen.
- A friend is seen as before.
- The client's ground in sight still equals the host's.
**Validation:** as above.

### Phase 3: app
**Status:** todo
**Scope:** the camouflage on the unit card; English and French.
**Files touched:** `apps/battle_team/lib/battle/widgets/**`, `lib/l10n/arb/*.arb` and the generated files, tests.
**Acceptance criteria:** the card of an own soldier shows 10 m of camouflage, and a tank's shows none; labelled for screen readers; French strings.
**Validation:** as above, plus the app's tests.

### Phase 4: backend and docs
**Status:** todo
**Scope:** regenerate `backend/functions/*/vendor/`; this session's log; the `docs/battle_team/README.md` row.
**Acceptance criteria:** the log says what to rebuild (hosts, app, the functions that vendor `battle_rules`) and gives the balance sheet's output for the designer.
**Validation:** a clean `git status`.

## Log
