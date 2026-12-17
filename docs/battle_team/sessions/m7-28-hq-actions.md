# Session M7.28: The HQ is selected like a unit

**Specification:** decision 262, HQ-09, HQ-50, HQ-51, Q-HQ-17 (`apps/battle_team/plan/specs/`), `hq` in `plan/data/battle.yaml`. Read HQ-05 to HQ-14 and decision 177 first.
**Packages:** `battle_protocol`, `battle_rules`, `battle_host`, `battle_client`, `apps/battle_team` · **Branch:** `bt/m7-27-names` (stacked) · **Commits:** local, one per phase, no push, no PR.
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`, `vgv-ai-flutter-plugin:green-gate`.

## Design
- **Orders.** `HqHeal(targetId)` and `TransferHq(sectionId)` are new, appended to the v2 wire list (the format's frozen samples forbid changing `DelegateHq`). `TransferHq` is the same delegation as `DelegateHq(accountId)` (`HqManager.delegate`, `ManagerChanged`, HQ-07), addressed to a section of the same team (HQ-51), which the app uses; `DelegateHq` stays for agents that know an account. `MoveHq` is unchanged (decision 177).
- **Heal.** Instant, paid from the HQ's own pool (`hq.heal_ap`), restores `hq.heal` HP to a unit of the HQ's team within `hq.heal_range_m` of the HQ, never the HQ (decision 139). Same refusals as a unit's heal (unknown target, too far, no AP). It earns no money and no XP (the HQ is no unit, Q-HQ-17). Event: `HqHealed(team, targetId, hp)`, appended to the v2 event list (a `UnitHealed` with an HQ ID would break the stats tally and the log, which name a unit).
- **Settings.** `HqSettings` (`battle_rules`) gains `heal`, `healAp`, `healRangeM`, read from `hq:` in `data/battle.yaml`.
- **App.** Selecting the HQ (tap on it in the world, or its row in the side panel) selects it like a unit when the player manages it; the action bar then offers Move, Heal (pick a unit of the team in range) and Transfer (pick a section of the team). Another player's section, or an enemy HQ, shows no action.

## Implementation Phases

### Phase 1: protocol
**Status:** Done
**Scope:** `HqHeal`, `TransferHq` and the event `HqHealed` in `battle_protocol` (orders, events, wire codec, samples, frozen fixtures appended).
**Files touched:** `packages/battle_protocol/lib/src/orders.dart`, `codec/wire.dart`, `test/**`.
**Acceptance criteria:** both orders round-trip through the codec; the protocol version moves if the package versions the wire; the committed v2 samples are unchanged.
**Validation:** `dart analyze --fatal-infos`, `dart format`, tests with 100 % line coverage, `optimization: false`.

### Phase 2: rules and host
**Status:** Done
**Scope:** `hq.heal`, `heal_ap`, `heal_range_m` in `HqSettings`; the host handles `HqHeal` and `TransferHq`.
**Files touched:** `packages/battle_rules/lib/src/**` (HQ settings), `packages/battle_host/lib/src/orders/command_handler.dart`, `order_chain.dart`, `section_orders.dart`, `refusal.dart`, their tests and `test/helpers/scripted_battle.dart`.
**Acceptance criteria:** HQ-50 (heals a friend in range from the HQ's pool, event, money; refuses an enemy, the HQ, out of range, no AP, a section that is not the manager's); HQ-51 (the manager transfers to another section of the team and the player of that section becomes the manager; refuses an enemy section, an unknown section, itself, a non-manager); HQ-07 still holds after a transfer.
**Validation:** as above, in both packages.

### Phase 3: client
**Status:** Done
**Scope:** the held view applies `HqHealed`. No pre-check and no repository method: the client has none for `MoveHq` or `Heal` either (the cubit sends through `_order`), so the app picks the targets and the host refuses.
**Files touched:** `packages/battle_client/lib/src/**`, tests.
**Acceptance criteria:** a held view fed an `HqHealed` sets the healed unit's HP like a `UnitHealed`.
**Validation:** as above.

### Phase 4: app
**Status:** Done
**Scope:** the HQ row of the Units tab offers the manager Move, Heal and Hand over (the row is the HQ's selection: the buttons arm an order, as Move already did); English and French.
**Files touched:** `apps/battle_team/lib/battle/**`, `lib/l10n/arb/*.arb` and generated files, tests.
**Acceptance criteria:** the manager sees Move, Heal, Hand over; Heal arms the next tap on a unit (the host checks the range); Hand over lists the other sections of the team that the section sees; no other player sees them; widgets read state, never cubit getters (`ui-data-from-state`); labelled for screen readers; French strings.
**Validation:** as above, plus the app's tests.

### Phase 5: docs
**Status:** Done
**Scope:** this session's log, `docs/battle_team/README.md` row, milestone line.
**Files touched:** `docs/battle_team/`, `apps/battle_team/plan/milestones/m7-client.md`.
**Acceptance criteria:** the log names the wire change (rebuild the hosts) and what the phone check should cover.
**Validation:** none beyond a clean `git status`.

## Log
- **Wire:** `TransferHq` and `HqHeal` (orders) and `HqHealed` (event) are appended to the v2 lists; the committed v2 samples are unchanged. The hosts must be rebuilt before live: an old host refuses the new orders as unknown.
- **Data:** `hq.heal` 20, `heal_ap` 10, `heal_range_m` 20 in `plan/data/battle.yaml`, placeholders (Q-HQ-17). `battle_rules` reads them (`HqSettings`), `healFromHq` is the rule.
- **Host:** `HqHeal` is the manager's order (the order chain's right check, like `MoveHq`); it pays the HQ's own pool, needs a unit of the team on the HQ's surface within the range, earns nothing. `TransferHq` is `delegate` with the account of the named section; a section of another team or an unknown one answers `not_in_team`.
- **App:** the HQ row of the Units tab shows the manager Move, Heal and Hand over. Heal arms the next tap on a unit; Hand over lists the other sections of the team that the section sees (an ally's unit has to be in sight, Q-HQ-17), by name. The two new refusals `not_in_team` and `not_manager` have their strings.
- **Backend:** the copies under `backend/functions/*/vendor/` are regenerated (`dart run tool/vendor_packages.dart`); `create_battle` analyzes and passes. Nothing was deployed: the functions on the dev Appwrite hold the old copies until the next deploy.
- **Numbers:** `battle_protocol` 824 tests, `battle_rules` 688, `battle_host` 539, `battle_client` 321, the app 1,177; every package at 100 % line coverage, `optimization: false`.

**Before it runs live:** rebuild the hosts and the app, and redeploy the functions that vendor `battle_rules` (their plan data gained `hq.heal`). Phone check: as the manager, Heal then tap a hurt unit near the HQ; Hand over to an ally section and see the role change on both phones.
