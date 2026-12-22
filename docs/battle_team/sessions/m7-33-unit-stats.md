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
**Status:** Done
**Scope:** this log; the README row; a screenshot of the sheet on phone and desktop sizes (web build, `agent-workflow.md` §6).
**Acceptance criteria:** the log names the stats shown and where each comes from.

## Log
Built on `main` of `battle_team`, one local commit per phase, not pushed. No Wingspan review (owner, 2026-12-21). App only: no wire, rule or data change, so nothing to rebuild beyond the app.

- **Read model** (`lib/unit_stats/model/unit_type_stats.dart`): `UnitTypeStats` and `WeaponStats`, kept by type in a `UnitStatsBook`. `BattlePage` makes the book from the order pre-check's own `UnitsData` and `CombatData`, so the bundled `plan/data` is not read twice, and provides it with the other loaded data.
- **Name button** (`lib/unit_stats/view/unit_name_button.dart`): the unit's name in `UnitCard`, `TeammateCard` and the phone's `ActiveUnitDisplay` is a `TextButton` in the card's title style; the rename button stays beside it. `unitName` (`lib/names/widgets/unit_label.dart`) gives the name alone; the HQ, which no section names, is named by its type.
- **Sheet** (`lib/unit_stats/view/unit_stats_sheet.dart`): `showUnitStats` opens a modal bottom sheet below a 600 shorter side, a dialog (480 wide at most) above it. No cubit: the sheet reads the `UnitView`, the name and the book.
- **What shows, and where each value comes from:**

  | Line | This unit (own units only) | Its type |
  | --- | --- | --- |
  | Type, level | `UnitView.unitType`, `UnitView.level` (teammates' too) | |
  | XP earned | `UnitPrivate.xpEarned` | |
  | Hit points | `UnitView.hp` / `UnitView.maxHp` | `units.yaml` `hp` |
  | AP maximum | `UnitPrivate.ap.max` | `units.yaml` `ap_max` |
  | AP recovery | `UnitPrivate.ap.perHour` | |
  | Speed | | `units.yaml` `move_speed` (m/s) |
  | AP a metre on flat ground | | `units.yaml` `ap_per_m` |
  | Sight | `UnitPrivate.sightRangeM` | `units.yaml` `vision_range` |
  | Camouflage | | `units.yaml` `camouflage_m` (MAP-51) |
  | Bought at level | | `units.yaml` `buy_level` (decision 268; none for the HQ) |
  | Weapons | the one in `UnitView.weapon`, with `UnitPrivate.rounds` | `units.yaml` `weapons.allowed` and `default`; for each, `combat.yaml` `weapon_types` range, base damage, AP a shot, magazine |

  The two columns show only when a value of the unit differs from its type's (a skill, a level); otherwise one column. A teammate's unit has no private view, so it shows its level and its type's values, no HP, AP or XP (decision 237 test in `unit_stats_sheet_test.dart`).
- **l10n:** the labels in `app_en.arb` and `app_fr.arb`, with the units the card already writes (m, AP or PA, AP/h).
- **Tests:** app 1,325 at 100 % line coverage; analyze clean apart from two infos in `lib/main.dart`, which predate this session.
- **Not done:**
  - Speed by terrain: the sheet shows the speed and the AP a metre on flat ground. The terrain and movement-class multipliers (`terrain.yaml`) are the ground's, not the type's, and are not listed.
  - Attack and defense are in the read model but not shown: the design does not list them.

**Pictures** (widget renders with the Roboto fonts and the app's dark theme, a throwaway test not committed; the 3D world is not drawn behind them). An own soldier whose sight (60 m, the test unit's) differs from its type's 30 m, on desktop in English and on a phone in French; a teammate's level-5 soldier on desktop:

| Desktop, own unit | Phone, own unit (fr) | Desktop, teammate's unit |
| --- | --- | --- |
| ![desktop](../screenshots/m7-33-stats-desktop-en.png) | ![phone](../screenshots/m7-33-stats-phone-fr.png) | ![teammate](../screenshots/m7-33-stats-teammate-en.png) |
