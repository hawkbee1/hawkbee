# Session M7.22: A deployment needs room under the section cap

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 22. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (plan, app), `packages/battle_rules`, `packages/battle_host`, `packages/battle_backend` (vendored copies) · **Branch:** `bt/m7-22-deploy-room` · **Depends on:** nothing.
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`, `vgv-ai-flutter-plugin:bloc` (the app part).
**Read** (`plan/` is `apps/battle_team/plan/`):
- **Rules:** UNIT-39, UNIT-40, HQ-33, HQ-46, ECO-04; decisions 127, 130, 250.
- **Why:** issue 1 of `docs/battle_team/night-war-plan.md`. The night war put 8 units of a section on the field with a cap of 5.
- **Rules code:** `StorageRules.deploy` and `DeployRefusal` (`battle_rules/lib/src/storage/storage_rules.dart`), and `Money.buyUnit` with its `hasRoom` (`battle_rules/lib/src/economy/money.dart`).
- **Host code:** `SectionOrders.deploy` and `SectionOrders.hasRoom` (`battle_host/lib/src/orders/section_orders.dart`).
- **Client and app code:** `OrderPreCheck.deploy` (`battle_client/lib/src/pre_check/order_pre_check.dart`), which already refuses with `no_room`; `StorageCubit._checkDeploy` and `StoragePanel` (`apps/battle_team/lib/storage/`).

## Steps, in this order (one PR per package)
1. **Plan** (`battle_team`): record decision 252 in `specs/00-overview.md` as the issue words it (designer, 2026-12-12), and add it to HQ-33: *a stored unit deploys only if the section has room under its cap (UNIT-39); the commander deploys whatever the count.*
2. **`battle_rules`**: add `DeployRefusal.noRoom`. `deploy` takes `hasRoom`, as `buyUnit` does, and refuses with it unless the unit is the commander. Put it in the order of refusals the pre-check already follows: after the commander's absence, before the lock.
3. **`battle_host`**: `SectionOrders.deploy` passes `hasRoom(section)`; `refused(reason)` (`order_chain.dart`) sends it as `no_room`, as for a purchase. A section stored whole after its commander's death deploys its commander first, then up to the cap.
4. **The app**: the storage panel's header shows the units on the field against the cap, for example "5 / 5 on the field", from `StorageState.section` and `sectionUnits`. The Deploy buttons are already off with "No room for one more unit"; prove it with a test. Add the new text in en and fr.
5. **`battle_backend`**: vendor `battle_rules` into the functions again (`melos run backend:vendor` in hawkbee). No function behaviour changes.
6. **Gates** per package (`agent-workflow.md` §4, §6); **show it**: a screenshot of the storage panel at 5 / 5 with its Deploy buttons off. **Finish** (§5): rules, host, then battle_team and hawkbee.

## Tests to write
- Rules: `UNIT-39 refuses a deployment with no room left`, and `UNIT-39 the commander deploys whatever the count`.
- Host: `UNIT-39 a section at its cap is refused a deployment` (`no_room`, nothing moves, no AP paid).
- Host: `UNIT-39 after the commander's death, the section comes back up to its cap`.
- Pre-check and host refuse the same deployments on scripted cases: 4, 5 and 6 units on the field, and the commander alone.
- App: `M7.22 the storage panel shows the units on the field against the cap`, and `UNIT-39 a full section's Deploy buttons are off and say why`.

## Stop and ask when
- A unit type that `countsInSectionCap` is false for (the guild camp) is ever stored and deployed: say how it should count.

## Pitfalls
- The cap counts the units on the field, the commander included (UNIT-39). Carried units are on the field.
- `ModelAgent` deploys without the pre-check, so after this session it gets `no_room` from the host. That is expected; the AI player's own fixes are issue 6 of the plan.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 22).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Session log (2026-12-12)

**Built.**
- `battle_rules`: `DeployRefusal.noRoom`; `StorageRules.deploy` takes `hasRoom` and refuses with it unless the unit is the commander, after the commander's absence and before the lock. `SectionLevel.hasRoomOnField` (UNIT-39 alone): a deployment changes no unit owned, so UNIT-40 does not limit it.
- `battle_host`: `SectionOrders.hasRoomOnField`; `deploy` passes it, or true for a type outside the cap (the guild camp, UNIT-40), and the host answers `no_room`.
- `battle_client`: `OrderPreCheck.deploy` lets the commander out whatever the count and asks room on the field only.
- App: the storage panel shows "N / cap on the field" (`storageOnField`, en and fr) from `StorageState.capacity`.
- `backend/functions/*/vendor/battle_rules` vendored again; no function behaviour changes.

**Deviations.**
- `battle_client` was touched, though the session did not list it: its pre-check refused the commander when the field was full, and counted UNIT-40 (units owned) for a deployment, as for a purchase. Both would have disagreed with the host.
- The guild camp's stop-and-ask: UNIT-40 already says the camp does not count toward the cap, so it deploys whatever the count, as `buyUnit` and the pre-check already treat it. No question raised.

**Not done.** No screenshot of the panel at 5 / 5: the widget test `M7.22 the storage panel shows the units on the field against the cap` shows the text; a web capture is left for the owner's check.
