# Session M7.25: A unit's AP when it comes onto the field

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 25. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (plan, app), `packages/battle_rules`, `packages/battle_host`, `packages/battle_client`, `packages/battle_backend` (vendored copies) · **Branch:** `bt/m7-25-arrival-ap` · **Depends on:** M7.24 (shared packages, one at a time).
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`, `vgv-ai-flutter-plugin:bloc` (the app part).
**Read** (`plan/` is `apps/battle_team/plan/`):
- **Rules:** COMBAT-02, COMBAT-06, ECO-07, HQ-33, HQ-46, UNIT-44; decisions 110, 210, 239, 245, 250.
- **Data:** `storage.deploy_ap` in `data/battle.yaml`; `test_unit` in `data/units.yaml`.
- **Rules code:**
  - `ApPool` and `ApPool.full` (`battle_rules/lib/src/ap/ap_pool.dart`);
  - `StorageRules.deploy` and its `isCommander` (`storage/storage_rules.dart`);
  - `testUnitId` (`data/units_data.dart`);
  - the battle settings' reader (`data/battle_settings.dart`).
- **Host code:** the purchase in `SectionOrders` (`battle_host/lib/src/orders/section_orders.dart`), where a bought unit gets `ApPool.full`.
- **Client and app code:**
  - `OrderPreCheck.deploy`, which pays `storage.deployAp` (`battle_client/lib/src/pre_check/order_pre_check.dart`);
  - the storage panel's deploy cost (`storageDeployCost`, `StorageState.deployAp`, in `apps/battle_team/lib/storage/`).

## Steps, in this order (one PR per package)
1. **Plan** (`battle_team`):
   - Record decisions 256 and 257 in `specs/00-overview.md` as the issue words them; mark decision 110 revised by 257.
   - ECO-07: a bought unit arrives with `purchase.arrival_ap` AP, the test unit with all its AP. HQ-33: the commander deploys for no AP.
   - `data/battle.yaml`: a `purchase` block with `arrival_ap: 10`, commented with ECO-07 and decision 256.
2. **`battle_rules`**:
   - The settings read `purchase.arrival_ap`, and the validation refuses a negative value.
   - `StorageRules.deploy` takes no AP from the commander: his pool comes out unchanged, and he is never refused `not_enough_ap`.
   - Something like `ApPool.arriving(max:, value:, recoveryDelayS:, at:)`, or the existing constructor, gives a pool at a value under its maximum.
3. **`battle_host`**: a bought unit's pool starts at `min(arrival_ap, ap_max)`, a test unit's full. A new section's commander still starts full (decision 210).
4. **`battle_client`**: `OrderPreCheck.deploy` charges the commander nothing, so a stored commander with 0 AP passes.
5. **The app**: the storage panel shows the deploy cost on each unit but the commander, or says the commander deploys free (en, fr).
6. **`battle_backend`**: vendor `battle_rules` and `plan_data` again (`melos run backend:vendor` in hawkbee). Say in the PR which functions to deploy.
7. **Gates** per package (§4, §6); **show it**: a screenshot of the storage panel with the commander and a soldier stored. **Finish** (§5): rules, host, client, backend, then battle_team and hawkbee. Say in the hawkbee PR that the hosts must be rebuilt after M7.22 to M7.25.

## Tests to write
- `ECO-07 a bought unit arrives with 10 AP` (rules settings, host).
- `UNIT-44 a bought test unit arrives with all its AP`.
- `decision 210 a new section's commander arrives with a full pool`.
- `COMBAT-02 a bought unit recovers from 10 AP at the battle's rate`.
- `HQ-33 the commander deploys for no AP`, with 0 AP (rules, host, pre-check).
- `HQ-33 a soldier with 9 AP is refused a deployment` (`not_enough_ap`).
- App: `M7.25 the storage panel shows no deployment cost on the commander`.

## Stop and ask when
- A testing battle's settings (`test_units: true`) should change `arrival_ap` too: the issue says nothing.

## Pitfalls
- At each battle start every unit's AP are restored to full (decision 83, `battle_start.restore_ap`). Nothing changes there.
- Host tests that buy a unit and act with it at once relied on 30 AP. Give those units AP explicitly in the fixture (as M7.15 did with `OrdersFixture.charge`), and say so in the log.
- The soul trial runners buy units and act at once. After this session, a bought soldier waits for its AP: note it for the next AI war.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 25).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Before it runs live
After M7.22 to M7.25 are merged:
- rebuild both hosts (8081, 8083) and the app together (M7.23 changed the wire format);
- deploy the functions the backend PRs name;
- push the submodules before the hawkbee pin.
