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

## Session log (2026-12-12)

**Built.**
- Plan: decisions 256 and 257 recorded in `00-overview.md`; decision 110 marked revised by 257. ECO-07 says a bought unit arrives with `purchase.arrival_ap` and the test unit with all its AP; HQ-33 says the commander deploys for no AP; UNIT-29's "each unit paying 10 AP" excepts him. `data/battle.yaml` version 11: a `purchase` block with `arrival_ap: 10`.
- `battle_rules`: `PurchaseSettings.arrivalAp` read from `purchase.arrival_ap`, written back by `toData`; `validateGameData` and `validateSettings` refuse a negative value. `ApPool.arriving` gives a pool at `min(ap, max)`. `StorageRules.deployCost(isCommander:)` is `deploy_ap`, 0 for the commander, and `deploy` pays it: a stored commander with 0 AP deploys.
- `battle_host`: `SectionOrders._arrivalPool` gives a bought unit `ApPool.arriving` with `arrival_ap`, the test unit `ApPool.full`. An admitted section's commander still starts full (decision 210); deploying him leaves his pool full.
- `battle_client`: `OrderPreCheck.deployCost(unitType)`; `deploy` pays it, so a stored commander with 0 AP passes.
- App: `StorageState.deployAp` replaced by `deployCosts` (by unit ID, from `deployCost`); the storage panel shows the cost under each stored unit, and under the commander "The commander deploys for no AP" (`storageDeployFree`, en, fr) instead of a cost.
- Backend: `battle_rules` and `plan_data` vendored again. Deploy `api_keys`, `battle_host`, `battle_log`, `create_battle`, `create_war`, `daily_stats`, `end_battle` and `guild_requests`.

**Tests.** `ECO-07 a bought unit arrives with 10 AP` (rules data, host), `UNIT-44 a bought test unit arrives with all its AP` (host), `decision 210 a new section's commander arrives with a full pool` (host admission), `COMBAT-02 a bought unit recovers from 10 AP at the battle's rate` (rules, host), `HQ-33 the commander deploys for no AP, with 0 AP` (rules, host, pre-check, storage cubit), `HQ-33 a soldier with 9 AP is refused a deployment` (rules, host, pre-check), `ECO-07` validation of a negative `arrival_ap`, `M7.25 the storage panel shows no deployment cost on the commander` (en, fr).

**Numbers.** Rules 669, host 531, client 319, app 1026 tests, all at 100 % line coverage.

**Deviations.**
- The rules test `decision 125 no lock after a commander's death` expected the resurrected commander to wait 10 hours for his 10 AP; with decision 257 he deploys at once, and the test now checks that, and that a soldier stored by his death still waits.
- No host test relied on a bought unit's 30 AP, so no fixture needed AP given by hand.
- The settings a host keeps in its snapshot now hold `purchase`: a snapshot written before this session no longer reads. M7.23 already requires the running battles to end before the rebuild.

**Questions raised.** None. A testing battle keeps `arrival_ap` at 10 unless its settings override it (`{'purchase': {'arrival_ap': …}}` works like any setting); the issue says nothing more.

**Show it.** A render of the real `StoragePanel` over a `StorageCubit` with a stored commander and a stored soldier, through a throwaway widget test with the Roboto font and the app's dark theme (not committed; not the whole app in a browser), in English and French: the commander's row says he deploys for no AP, the soldier's says 10 AP.

**For the next AI war.** The soul runners buy units and act with them at once: a bought soldier now has 10 AP, and waits for the rest at the battle's rate.

**Review (2026-12-13, M7.23 to M7.25 together).** Six review agents (VGV, architecture, tests, simplicity, PR readiness, the Flutter companion).
- Fixed: `battle_stats`' log fixture was still protocol version 1 after M7.23, so its suite and the `daily_stats` function's tests failed; recorded again with `tool/write_fixture.dart` (`battle_stats` branch `bt/m7-23-capture-at-once`). `battle_stats` 50 tests at 100 %, and the tests of the 8 vendored functions pass.
- Applied at the owner's choice: the companion's test style on the tests these sessions added (`blocTest` for `StorageCubit`, the storage panel's deploy costs and the relic pot over mocked cubits with `tester.l10n`, test files grouped under their class, `equals` matchers, `deployCost` in its own group); an overshooting capture contribution; `arrival_ap` varied and capped at `ap_max` on the host; `CaptureContributed.captured` required; one HQ-33 rules test instead of two; the Relics doc rewrapped; `03-networking.md` no longer calls the ID table "version 2".
- Declined by the owner: wording the free deploy without naming the commander, one deploy-cost rule shared by the rules and the pre-check, `Rewards` reading the AP added from the events, the protocol README's `"v": 1`. Left: the sample `btk_` key in `battle_protocol`'s samples (made up in M6), the dead "pot is full" text, capture through `Relics.hear`, the arrival rule in `battle_rules`, the version literals in the host tests.
- Numbers after the review: rules 671, protocol 806, host 532, client 321, stats 50, app 1028 tests, all at 100 %.
