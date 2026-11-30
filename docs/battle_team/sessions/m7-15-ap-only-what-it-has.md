# Session M7.15: A unit spends only the AP it has

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 15. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `packages/battle_rules`, `packages/battle_host`, `packages/battle_protocol`, `packages/battle_client`, `packages/battle_backend` (vendored copies), `apps/battle_team` (app texts) · **Branch:** `bt/m7-15-ap-only` · **Depends on:** nothing.
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`, `vgv-ai-flutter-plugin:bloc` (the app part).
**Read** (`plan/` is `apps/battle_team/plan/`): COMBAT-02, COMBAT-06, MAP-20, HQ-14; decisions 228, 245 (and 56, 180 for what they revise); Q-CBT-41; `ApPool` (`battle_rules/lib/src/ap/ap_pool.dart`: `readyAt`, `payWhenReady`), `MovementCost.move` (`battle_rules/lib/src/movement/movement_cost.dart`); `planAt`, `ApCheck` and the `_refusedFor` mapping in `battle_host/lib/src/orders/` (`order_chain.dart`, `command_handler.dart`); `UnitPrivate.waiting` and `OrderDelayed` in `battle_protocol`; the session logs of M4.3, M4.4, M4.10, M7.2, M7.8 and the `/build` of 2026-11-30 (`docs/next-devs.md`, phases 1 to 3).

## Steps, in this order (one PR per package)
1. **`battle_rules`**: a pay that needs AP the pool doesn't hold now is refused, with one refusal (rename `costAboveApMax` to a code that says "not enough AP" everywhere it is used: weapons, role actions, capture, push, storage, activity). `MovementCost.move` prices the whole path and refuses it when it costs more than the pool holds; the crawl at the recovery rate goes. Weapon waits (rate of fire, reload, busy) stay as they are (Q-CBT-41). Fix the scenario harness and its scenarios that relied on waiting for AP.
2. **`battle_protocol`**: the refusal code on the wire; `UnitPrivate.waiting` documented as orders that wait for their weapon. New samples in both encodings; sizes unchanged or recorded.
3. **`battle_host`**: `planAt` waits only for the weapon; every AP shortfall is an `OrderRefused`. The HQ's moves follow the same rule (HQ-14). Server-managed units' fire check (decision 228) gets the refusal instead of a wait. The `battle_host log` command's "waits for AP" wording goes.
4. **`battle_client`**: `OrderPreCheck` and `MovePreviewer` refuse the same orders; `ModelAgent`'s prompt (`model_view.dart`: "A move longer than the unit's AP is fine…", "An accepted order may wait for the unit's AP…") says a move or an order beyond the unit's AP is refused; `NearestEnemyAgent` and the AI-tuning log handle the refusal.
5. **`battle_backend`**: vendor the new `battle_protocol` and `battle_stats` into the functions again (as hawkbee f05eab5).
6. **The app**: the move and fire panels stop showing a wait for AP; an order beyond the AP shows off, with the host's code, en + fr.
7. **Gates** per package (§4, §6); **show it** (a screenshot of a refused move and a refused shot); **finish** (§5): rules, protocol, host, client, backend, then battle_team and hawkbee. The wire format changes: say in the hawkbee PR that the hosts must be rebuilt.

## Tests to write
- `COMBAT-06 refuses a move beyond the unit's AP`, `COMBAT-06 refuses a shot beyond the unit's AP`, `COMBAT-06 accepts the shot once the AP have recovered`.
- `MAP-20 a unit with no AP left does not move` (no crawl).
- `HQ-14 refuses an HQ move beyond its AP`.
- `Q-CBT-41 a shot waiting for its weapon stays in waiting and runs`.
- `decision 228 a server-managed unit without the AP fires nothing`.
- Pre-check and host refuse the same orders on scripted cases (grass, slope, a shot, a capture).

## Stop and ask when
- A rule still reads as "waits for AP" after the spec changes of 2026-11-30 (battle_team 0ad557e): propose the fix as a question for `95-open-questions.md`.
- A push contribution (the push pot, decision 171) or a timed role action (build, repair: paid as it goes?) can't be priced up front: say how it is paid today and ask.

## Pitfalls
- M7.2's acceptance "a 1 s recovery delay moves a soldier continuously" assumed the crawl: with the test unit's 10,000 AP it still holds; with a soldier it no longer does.
- The trials in soul run against these hosts: after the merge, rebuild the host image before the next AI run.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 15).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Session log
**Built** (2026-11-30, one branch `bt/m7-15-ap-only` in each repository):
- **`battle_rules`**: `ApPool.pay(cost, at)` replaces `readyAt` and `payWhenReady`: null when the pool holds less than the cost at the order. Every paid order pays at once: `Armory.fire` checks and pays at the order and still starts when the weapon is free (`at`), `pickUp`, `RoleActionRules.resume`/`heal`, `CaptureRules.contribute`, `PushingRules.contribute`, `StorageRules.deploy`, `startActivity`. One refusal, `notEnoughAp`, in `WeaponRefusal`, `ActionRefusal`, `DeployRefusal`, `Refusal` and the new `MoveRefusal` (`impassable`, `notEnoughAp`). `moveAlong` takes the price of the whole path (`costAp`) and returns a sealed `MoveResult` (`Movement` or `MovementRefused`); `MovementCost.move` prices the path with `ofPath` and pays it at the order, the pool dated then (no crawl). `moveHq` returns `HqMoveResult` (`HqMove` or `HqMoveRefused`). The scenario harness logs `cannot move: notEnoughAp`; the three scenarios give the same results as before.
- **`battle_protocol`**: no format change (the refusal is a free string, already sampled as `not_enough_ap`). `OrderDelayed`, `UnitPrivate.waiting` and `WaitingOrder` describe a wait for the weapon. Two new frozen samples, `tick_shot_refused_not_enough_ap` (38 bytes) and `tick_shot_waits_for_weapon` (30 bytes), in `tool/message_sizes.dart`; the other sizes are unchanged.
- **`battle_host`**: `ApRefused.code` is `not_enough_ap`; `_refusedFor` maps `notEnoughAp`; a move and an HQ move switch on the new results (HQ-14); `Observe` pays at once. `planAt` and the chain's docs say only the weapon waits. The server-managed fire check needed no code: its `Fire` goes through the chain and gets the refusal (decision 228). `battle_host log` says "waits for its weapon until".
- **`battle_client`**: `PreCheckRefusal.notEnoughAp` (`not_enough_ap`), `PreCheckPassed` without `apWait`; `_paid` refuses what the AP do not pay now. `MovePreview` without `apWait`; a path beyond the AP is `MoveRefused(notEnoughAp, costAp:)`. New `OrderPreCheck.contributeToCapture` (on field, `already_owned`, `not_in_actions`, `outside_radius`, the AP) for the capture parity case; `OrderPreCheck` takes the battle's `CaptureSettings`. `ModelAgent`'s prompt: a move or an order beyond the AP is refused and the unit stays; a shot waits only for its weapon. `NearestEnemyAgent` rests a unit refused `not_enough_ap` until it has one more AP than then (or a full pool), so it does not resend a refused shot at every update. The AI-tuning log writes a refused shot's row at once (tested).
- **`battle_stats`**: docs only (a waiting shot waits for its weapon).
- **Backend**: `tool/vendor_packages.dart` vendored `battle_rules`, `battle_protocol`, `battle_stats` and `plan_data` into the seven functions (hawkbee); they analyze and their tests pass. `packages/battle_backend` itself needed no change, so it has no PR.
- **The app**: the move panel shows a refused move's cost against the unit's AP (`moveCostOver`) and the host's code; the fire and storage panels lose the AP wait; `battleRefusal` knows `not_enough_ap`, `not_in_actions`, `outside_radius`, `already_owned`; `battleApWait` and `moveWait` are gone. en + fr.
- **Plan** (battle_team): the issue text of M7.15 to M7.18, and `combat.yaml` `ap.at_zero: refuse` (the owner's choice, see below).

**Tests named by the session**: `COMBAT-06 refuses a move beyond the unit's AP` (rules `movement_test.dart`: 30 m accepted, 31 m refused with 30 AP), `COMBAT-06 refuses a shot beyond the unit's AP` and `COMBAT-06 accepts the shot once the AP have recovered` (rules `weapons_test.dart`, host `pre_check_test.dart`), `MAP-20 a unit with no AP left does not move` (rules, client), `HQ-14 refuses an HQ move beyond its AP` (rules `push_and_hq_test.dart`, host `orders_test.dart`), `Q-CBT-41 a shot waiting for its weapon stays in waiting and runs` (host `update_stream_test.dart`), `decision 228 a server-managed unit without the AP fires nothing` (host `server_sections_test.dart`). Pre-check against host: grass (30 m accepted, 34 m refused), a slope (5.7° onto forest floor, AP just under and just over the price), a shot and a capture contribution (host `move_preview_test.dart`, `pre_check_test.dart`).

**Gates**: format and `dart analyze --fatal-infos` clean; 100 % lines: `battle_rules` 647 tests, `battle_protocol` 791, `battle_client` 285, `battle_host` 495, `battle_stats` 33, the app 771 (`optimization: false`). The app's analyze keeps two infos in `lib/main.dart`, a "Hello World" committed in f31a1fe that no flavor uses: left for the owner.

**Deviations**:
- Host tests that walked long distances on a soldier's 30 AP now give the walker 10,000 AP (`OrdersFixture.charge`, as the test unit), inside `prepare` where a replay is compared. The scripted battle's `soldier-3` stops at (10, 0), 30 m, and a second shot of `commander-1` waits for its rate of fire, so the recovery test still has a waiting order.
- A paid order given while the unit's pool is dated ahead (moves dated it at arrival before this session) pays from what that pool spares; nothing dates a pool ahead any more.
- A shot waiting for its weapon is checked against the AP at the order and again when it runs: the AP it will spend are not held for it, so a later order can spend them and the shot is then refused when it runs.

**Questions**: `combat.yaml` `ap.at_zero` still read "act_at_regen_rate · decision 56 … paid actions wait for enough AP". Asked; the owner chose `at_zero: refuse` (2026-11-30).

**Pictures** (web profile build, headless Chromium, software WebGL; I looked at each one; the real `BattlePage` and map `saint_lo_1km` over a scripted in-memory host, a throwaway entry not committed: a commander with 30 AP, a soldier with 1 AP, a red soldier 45 m away):

| A shot beyond the AP (rifle: 2 AP) | A move beyond the AP (45.9 AP for 30) |
|---|---|
| ![shot](../screenshots/m7-15-shot-refused-en.png) | ![move](../screenshots/m7-15-move-refused-en.png) |

| French |
|---|
| ![french](../screenshots/m7-15-move-refused-fr.png) |

**Two traps of the web build** (for the next session's pictures): `web/flutter_bootstrap.js` preloads every asset at the wrong path (`assets/<key>`, all 404) and, since the five 3 × 2 km maps, Chromium runs out (`net::ERR_INSUFFICIENT_RESOURCES`) before the app's own `map.yaml` request, which fails: in a throwaway build make `beginPreloading` return at once in `build/web/flutter_bootstrap.js`. The release build of the throwaway stopped on a minified `Provider not found`; the profile build of the same entry ran. Neither was looked into further.

**After the merge**: the hosts' refusal code changes (`cost_above_ap_max` → `not_enough_ap`) and moves no longer crawl: rebuild the host image (and `host-3x2`) before the next AI run in soul.
