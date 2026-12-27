# Code simplicity review: apps/battle_team

Core purpose: play a battle (view, orders, fog, shop, storage, logs). Sampled review of lib/; focus on parallel unit paths and abstractions.

## Findings
1. Three parallel unit cards (UnitCard, HqCard, TeammateCard) plus an inline `_unit` in ActiveUnitDisplay repeat the HP and AP meters (same colours, labels, AP formatting). Breaks the "one unit pipeline" rule; HqCard is UnitCard minus name/sight/weapon/waiting. Fix: one card of unit components, a shared HP/AP meter widget.
2. NearUnitDrawing: single implementation (AnimatedSoldiers), documented as swappable "after a measurement". YAGNI; inline AnimatedSoldiers into UnitInstances (tests may use a fake; keep a function type if so).
3. battle_view.dart (1316 lines) mixes input, camera, keys, phone and wide overlays, header, toolbar, labels. Split overlays/input into files.
4. battle_cubit.dart (1042 lines) and battle_state.dart (553) are large; split by concern.
5. Playtest flavor (main_playtest.dart, PlaytestSettings, FixedBattleLocator, App.playtest) duplicates the normal entry path; confirm still used or remove.
6. BattleRepositoryFactory is a one-method class holding three constants; a closure or passing settings would do.

Estimated LOC reduction: about 400 to 600 for 1, 2, 5, 6.
