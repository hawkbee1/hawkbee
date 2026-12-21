# Session M7.32: Unit levels from XP, commanders share money and units

**Specification:** M7 Issue 32 (`apps/battle_team/plan/milestones/m7-client.md`), decisions 268, 269 and 270, Q-UNIT-38, Q-ECO-07; UNIT-06, UNIT-47, UNIT-48, ECO-08, ECO-23 to ECO-25.
**Packages:** `battle_rules`, `battle_protocol`, `battle_host`, `battle_client`, `apps/battle_team` (plan, data, app) · **Branch:** `main`, one local commit per phase, no push
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`.

## Why
The designer, 2026-12-21: a unit's level grows with its own XP, special actions earn a fixed XP, and commanders standing together share money and units. A player sees a teammate's unit, its name and level, by a long press.

## Design
- **Data.**
  - `units.yaml` `progression.xp_sources`: `role_action: 5` becomes `action: { default: 1 }`, a fixed XP per special action (build, repair, heal, observe, push), 1 unless an action is listed.
  - `economy.yaml`: `sharing: { radius_m: 10, unit_fee_per_level: 10 }`.
- **Rules.**
  - `SectionLevel.unitLevel(earnedXp)`: a unit's level on `commander_levels` (UNIT-48).
  - `XpRules`: `ActionXp(action, origin)` replaces `RoleActionXp`, worth `xp_sources.action` for its action, anti-farming kept.
  - `SharingRules` (`economy/sharing.dart`): whether two commanders are within reach, the fee of a unit (10 w€ × level), and the refusal of a send in the host's order: not sendable, too far, buy level (UNIT-47), room (stored: UNIT-40; active: UNIT-39 and UNIT-40), money.
  - `MoneyRules.transfer` refuses `too_far` (ECO-08).
- **Protocol** (version bump).
  - `UnitView.level`: the level of a unit of the viewer's team; null for enemies and the HQ.
  - Order `SendUnit(unitId, toSectionId)`; event `UnitSent(unitId, fromSectionId, toSectionId, fee)`.
  - `Roster` gains the sharing radius and the fee per level: the app holds no copy of the plan's prices.
- **Host.**
  - `SendUnit`: the unit changes section where it stands; its orders and waiting orders end; the sender pays the fee.
  - `TransferMoney` needs the commanders within reach.
  - Rewards: action XP on a build, repair, heal, observation start and push contribution.
  - Views: the level of the viewer's team's units.
- **Client.** The pre-check of a send and of a money transfer: reach, sendable, fee or amount against the money. The receiver's room and level are the host's to check.
- **App.**
  - A long press (or a right-click) on a teammate's unit selects it, for viewing only.
  - The panel (phone and desktop) shows the level of the selected unit, own or teammate; a teammate shows its name and level and no order.
  - When the selected teammate is a commander within reach of the player's own, a Share button opens the share sheet: send money (amount), send units (each own unit that can go, its level and fee). English and French.

## Implementation Phases

### Phase 1: data and rules
**Scope:** the data; unit level; action XP; `SharingRules`; the money transfer's reach.
**Files touched:** `apps/battle_team/plan/data/units.yaml`, `plan/milestones/economy.yaml`; `packages/battle_rules/lib/**`, tests.
**Acceptance criteria:**
- A unit with 1,500 XP earned is level 3 on the plan's table.
- A heal earns 1 XP, the section taking its share.
- A send is refused in order: not sendable, too far, level, room, money; a level 2 unit costs 20 w€.

### Phase 2: protocol and host
**Scope:** the wire; `SendUnit`; the transfer's reach; action XP in the rewards; levels in the views.
**Files touched:** `packages/battle_protocol/lib/**`, `packages/battle_host/lib/**`, tests.
**Acceptance criteria:**
- A commander 8 m from a teammate commander sends a stored soldier: it is stored in the receiver's section, and the sender paid 10 w€.
- At 12 m, or without the receiver's room or level, the send is refused and costs nothing.
- A teammate sees the soldier's level; an enemy does not.

### Phase 3: client and app
**Scope:** the pre-checks; teammate selection; the level in the panels; the Share button and sheet.
**Files touched:** `packages/battle_client/lib/**`, `apps/battle_team/lib/**`, `lib/l10n/arb/*.arb`, tests.
**Acceptance criteria:**
- A long press on a teammate's soldier shows its name and level and no action bar.
- On a teammate commander within 10 m, the Share button opens the sheet; it sends money and a unit, each refusal shown.

### Phase 4: docs
**Scope:** this log; the README row.
**Acceptance criteria:** the log says what to rebuild.

## Log
Built on `main` (hawkbee, `battle_rules`, `battle_protocol`, `battle_host`, `battle_client`, `battle_team`), one local commit per phase, not pushed. No Wingspan review (owner, 2026-12-21).

- **Data:** `units.yaml` `xp_sources.action: { default: 1 }` replaces `role_action: 5`; `economy.yaml` gains `sharing` (10 m, 10 w€ a level).
- **Rules:**
  - `SectionLevel.unitLevel` and `hasStorageRoom`; `ActionXp` replaces `RoleActionXp`.
  - `SharingRules` (`Sending`, `SendAccepted`, `SendRefused`), and `MoneyRules.transfer` refuses `too_far`.
- **Protocol 3, extended in place**, as for decision 236: `UnitView.level`, `Roster.sharing`, `SendUnit`, `UnitSent`. New tags go last, so the logs of running battles stay readable; the host message samples are encoded again.
- **Host:**
  - `SendUnit`; the reach on `TransferMoney`; XP for an observation start and each push contribution.
  - The level of the viewer's team's units in its views.
- **Client:** the pre-checks `sendUnit`, `transferMoney`, `withinReach`, `sendFee`; `HeldView` keeps the level.
  - The recorded streams were recorded again. They now also carry M7.31's shorter sight, so fog hides nothing more than clear weather at the end. The logging tests (client and app) now take as hidden the units of `s-1` that `s-2` never holds.
- **App:**
  - A right-click or a long press on a teammate's unit selects it (`BattleState.isTeammate`). It has its own card (`TeammateCard`): name, section, level, and no order.
  - `BattleState.shareWith` comes from the own commander's reach, the commander found by the unit type's `leadsSection`.
  - `ShareCubit` and `ShareDialog` send money and units. The level shows on the unit card and on the phone's panel.
- **Tests:** rules 732 and protocol 824, both at 100 %; host 586 at 100 %; client 344; app 1,301 at 100 %. The client's one uncovered line, the `ModelRules` const constructor, predates this session.
- **To rebuild:** the hosts and the app together (the wire changed). The functions' vendored copies (`tool/vendor_packages.dart`) still hold the old rules and data, which agree with each other; regenerate them before the next function deploy.

