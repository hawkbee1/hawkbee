# Session M7.33: A unit's stats, from its name

**Specification:** M7 Issue 33 (`apps/battle_team/plan/milestones/m7-client.md`); decisions 237, 260, 267 to 269; UNIT-45, UNIT-48, MAP-51.
**Packages:** `apps/battle_team` (app) · **Branch:** `main`, one local commit per phase, no push
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`.

## Why
The designer's MVP ticket (gtd #625), 2026-12-22: a player presses or clicks a unit's name to see its stats. Today the card shows HP, AP, sight, camouflage and the weapon, but not what the unit's type can do (speed, ranges, damage), nor how a unit with skills differs from its type.

## Design
- **What is shown** (decision 237: only what the section knows).
  - Own unit: what the host sent (`UnitView`, `UnitPrivate`): HP and AP with their maxima and recovery, sight, camouflage, level and XP, the weapon in its slot and its rounds. Beside each, the type's value when the unit's differs (skills, level).
  - Teammate's unit: its type and level, as `TeammateCard` knows them, and the type's values. Nothing of its HP, AP or position beyond what the view gives.
  - The type's values: hit points, AP and recovery, speed by terrain (`movement`), sight, camouflage, buy level, weapon slots and, for each weapon, range, damage and AP cost.
- **Data.** A `UnitTypeStats` read model (pure Dart, `lib/unit_stats/model/`), made from `battle_rules`' `UnitsData` and `CombatData` parsed from the bundled `plan/data` (`unitsAsset`, `combatAsset`), the way `loadOrderPreCheck` loads them. No number in `lib/`.
- **UI.**
  - The unit's name becomes a button (`TextButton` look, the same title style) in `UnitCard`, `TeammateCard` and the phone's `ActiveUnitDisplay`. The rename button stays beside it.
  - It opens `UnitStatsSheet`: a modal bottom sheet on a phone (shorter side < 600), a dialog on desktop. Two columns, "this unit" and "its type", when they differ.
  - A `UnitStatsCubit` is not needed if the sheet reads only the selected `UnitView`, the names and the loaded `UnitTypeStats`. Provide `UnitTypeStats` from `BattlePage` with the other loaded data.
- **l10n.** Every label in `app_en.arb` and `app_fr.arb`; the units as the card already writes them (m, AP, AP/h).

## Implementation Phases

### Phase 1: the read model
**Status:** Done
**Scope:** `UnitTypeStats` from the bundled data; its loading beside the order pre-check.
**Files touched:** `lib/unit_stats/model/*.dart`, `lib/battle/data/*.dart`, tests.
**Acceptance criteria:**
- The stats of `soldier`, `commander`, `mortar` and the HQ read from the real `plan/data` match the file.
- A weapon slot lists each weapon's range, damage and AP cost from `combat.yaml`.

### Phase 2: the sheet
**Status:** Done
**Scope:** the name buttons; `UnitStatsSheet` on phone and desktop; own and teammate units.
**Files touched:** `lib/battle/widgets/unit_card.dart`, `teammate_card.dart`, `active_unit_display.dart`, `lib/unit_stats/view/*.dart`, `lib/l10n/arb/*.arb`, tests.
**Acceptance criteria:**
- A tap on the selected unit's name opens its stats; the close button, a tap outside or Escape closes them; rename still works.
- An own unit with a skill shows its own value and its type's. A teammate's unit shows its type's values and its level, no HP or AP (decision 237 test).
- English and French, phone and desktop.

### Phase 3: docs
**Scope:** this log; the README row; a screenshot of the sheet on phone and desktop sizes (web build, `agent-workflow.md` §6).
**Acceptance criteria:** the log names the stats shown and where each comes from.
