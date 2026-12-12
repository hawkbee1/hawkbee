# Session M7.24: A resurrected commander comes back with his default weapon

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 24. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (plan), `packages/battle_host` · **Branch:** `bt/m7-24-commander-armed` · **Depends on:** M7.23 (shared packages, one at a time).
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`.
**Read** (`plan/` is `apps/battle_team/plan/`):
- **Rules:** UNIT-28, UNIT-29, COMBAT-27, COMBAT-29; decisions 52, 53, 80, 125, 187.
- **Why:** issue 3 of `docs/battle_team/night-war-plan.md`. In the night war, killed commanders came back unarmed and fought no more.
- **Host code:** `SectionOrders.commanderDied` (`battle_host/lib/src/orders/section_orders.dart`, which sets `WeaponState.unarmed()`) and `CommandHandler._drop` (`orders/command_handler.dart`, the dropped weapon).
- **Rules code:** `WeaponState.forNewUnit` (`battle_rules/lib/src/combat/weapons.dart`).

## Steps, in this order
1. **Plan** (`battle_team`):
   - Record decision 253 in `specs/00-overview.md` as the issue words it, and add it to UNIT-28. COMBAT-29 points to it.
   - In `specs/95-open-questions.md`, add a question with "Assumed: the weapon he carried still drops where he died (COMBAT-29)".
2. **`battle_host`**: `commanderDied` gives the commander `WeaponState.forNewUnit(commander.type, battle.definitions.combat)`: his type's default weapon, loaded with a full magazine. The weapon he carried drops where he died, as before.
3. **Gates** (§4); **finish** (§5): host, then battle_team and hawkbee. No app change and no wire change: the private view already carries the weapon and its rounds.

## Tests to write
- `UNIT-28 a resurrected commander has his default weapon, loaded`: in storage, the default weapon, a full magazine, loaded.
- `COMBAT-29 a killed commander's weapon lies where he died`.
- `UNIT-28 the resurrected commander's weapon reaches his section's private view` (through the update stream).

## Stop and ask when
- The commander's type has no default weapon (`weapons.default` empty): `forNewUnit` gives him nothing, and the decision says he has one.

## Pitfalls
- His storage condition (`StorageRules.resurrect`: AP, morale and XP losses) does not change: only his weapon does.
- A commander who had swapped to another weapon gets his type's default, not the weapon he died with.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 24).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4).

## Session log (2026-12-12)

**Built.**
- Plan: decision 253 recorded in `00-overview.md`; UNIT-28 says the commander comes back with his type's default weapon, loaded; COMBAT-29 points to it. Q-CBT-44 holds the assumption that the weapon he carried still drops where he died.
- `battle_host`: `SectionOrders.commanderDied` gives the commander `WeaponState.forNewUnit(commander.type, battle.definitions.combat)` instead of an empty slot. `CommandHandler._dies` still drops the weapon he carried first, so a commander who had swapped gets his type's default, not the weapon he died with.
- Tests (`test/src/orders/section_orders_test.dart`): `UNIT-28 a resurrected commander has his default weapon, loaded`, `COMBAT-29 a killed commander's weapon lies where he died` (he dies with a half-empty machine gun; it lies on his cell), `UNIT-28 the resurrected commander's weapon reaches his section's private view` (through the host's update stream).

**Numbers.** Host: 526 tests, 100 % line coverage.

**Deviations.** None. Every commander type has a default weapon (the rifle), so the "stop and ask" case did not arise.

**Questions raised.** Q-CBT-44.

**Not done.** No screenshot: no app change; the private view already carries the weapon and its rounds.
