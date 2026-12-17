# Session M7.29: The HQ in the selected-unit panel and the action bar; its sight

**Specification:** M7 Issue 29 (`apps/battle_team/plan/milestones/m7-client.md`), decision 263, HQ-09, HQ-52, Q-HQ-18 (`plan/specs/`), `hq.sight_m` in `plan/data/battle.yaml`. Read decisions 177, 248, 262, HQ-10 to HQ-14, HQ-50, HQ-51, MAP-49 and the M7.28 session log first.
**Packages:** `battle_rules`, `battle_host`, `battle_client`, `apps/battle_team` · **Branch:** `bt/m7-29-hq-selected` · **Commits:** local, one per phase, no push, no PR.
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`, `vgv-ai-flutter-plugin:green-gate`.

## Design
- **Sight (HQ-52, Q-HQ-18).** `HqSettings` gains `sightM`, read from `hq.sight_m`. The host's `FogOfWar` counts each team's HQ as an observer of its manager's section: range `sightM`, eyes at the top of `hq.hit_box_m`, weather and terrain as for a unit, no observation bonus, nothing when eliminated or with no manager. A move of the HQ or a change of manager makes it check again (the fog already tracks HQ cells; the observer's key gains the manager's section). What it sees reaches the section as a unit's sight does. No wire change: the section receives seen units as before.
- **Ground fog.** `GroundSight` / `FogTracker` take the HQ as a source of the section's sight when the section manages it (`BattleSnapshot.managesHq`, the HQ's position), with the same range and eye height; the client's fog test against the host's (`client_fog_test.dart`) covers it.
- **Selection.** The HQ becomes a selection like a unit: `BattleState` selects it (a tap on the own HQ in the world, its row in the side panel); an enemy HQ is never selected (a tap on it stays a target pick, decision 247). The selected-unit panel draws an HQ card (HP of `hq.hp`, AP of `hq.ap_max`, the manager's section by name, M7.27). For the manager, `ActionBar` gives the HQ's bar: Move, Heal, Hand over, each with its icon in `action_icons.dart`, its cost and the pre-check's refusal; for another player of the team, no action.
- **Orders, the unit's way (M7.17).** Move then a place previews the path and its AP cost on the HQ's own movement (`hq.ap_per_m` on the `push` profile, decision 177) through `MovePreviewer` or a sibling for the HQ, refused beyond the HQ's AP; the confirm sends `MoveHq(to, path)`. Heal arms the pick of a unit of the team (aim overlay with `hq.heal_range_m`), the confirm sends `HqHeal`. Hand over opens the existing `TransferHqDialog`. The HQ is drawn gliding to where the host put it, as a unit is (decision 236: `Glide` over `HqView.movingUntil`, along the path when the section previewed it, else straight), not set there at once (the owner saw it teleport, 2026-12-17). The armed toggles of M7.28 (`hqMove`, `hqHeal`, `toggleHqMove`, `toggleHqHeal`) and the buttons on the Units tab's HQ row go: one way to order the HQ.

## Implementation Phases

### Phase 1: rules and host
**Status:** Done
**Scope:** `HqSettings.sightM`; the HQ as an observer of its manager's section in `FogOfWar`.
**Files touched:** `packages/battle_rules/lib/src/data/battle_settings.dart` and tests; `packages/battle_host/lib/src/fog/fog_of_war.dart`, tests.
**Acceptance criteria:** HQ-52: the manager's section sees an enemy unit within 30 m of its HQ with no unit of its own near it, and not one at 31 m or behind a hill; another section of the team does not (MAP-49); after a delegation or a transfer the new manager's section sees it and the old one does not; an eliminated HQ sees nothing; a moved HQ sees from its new cell.
**Validation:** `dart analyze --fatal-infos`, `dart format`, tests with 100 % line coverage, `optimization: false`.

### Phase 2: client
**Status:** Todo
**Scope:** the ground fog counts the HQ for the section that manages it; the HQ's move preview.
**Files touched:** `packages/battle_client/lib/src/**` (ground sight, move preview), `packages/battle_host/test/**/client_fog_test.dart`, tests.
**Acceptance criteria:** the client's ground in sight equals the host's with the HQ as a source; a section that does not manage the HQ gets no ground from it; the HQ's move preview prices the path as the host does (`hq.ap_per_m`, `push`) and refuses beyond the HQ's AP.
**Validation:** as above.

### Phase 3: app
**Status:** Todo
**Scope:** the HQ as a selection, its card, its bar, the unit → action → place flow for its orders; the HQ glides to its goal (`SceneBattleWorld`, `Glide`); the fog tracker fed with the HQ; the M7.28 row buttons and armed toggles removed; English and French.
**Files touched:** `apps/battle_team/lib/battle/**`, `lib/fog/**`, `lib/l10n/arb/*.arb` and generated files, tests.
**Acceptance criteria:** Issue 29's app criteria; a moving HQ is drawn gliding until its `movingUntil`; widgets read state, never cubit getters (`ui-data-from-state`); a test for decision 237 (an enemy HQ is not selectable and shows no card; what the HQ does not see does not show); labelled for screen readers; French strings.
**Validation:** as above, plus the app's tests.

### Phase 4: docs
**Status:** Todo
**Scope:** this session's log, `docs/battle_team/README.md` row, regenerate `backend/functions/*/vendor/` (`dart run tool/vendor_packages.dart`).
**Acceptance criteria:** the log says what to rebuild (hosts, app, functions that vendor `battle_rules`) and what the phone check should cover.
**Validation:** a clean `git status`.
