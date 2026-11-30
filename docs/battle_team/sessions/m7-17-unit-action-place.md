# Session M7.17: Orders: the unit, then the action, then the place

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 17. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Package:** `apps/battle_team` · **Branch:** `bt/m7-17-unit-action-place` · **Depends on:** M7.15, M7.16.
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:material-theming`, `vgv-ai-flutter-plugin:accessibility`, `vgv-ai-flutter-plugin:internationalization`, `vgv-ai-flutter-plugin:green-gate`.
**Read:** the approved mockups, a Design canvas: https://claude.ai/artifact/UmfpJu5Yp8P2Yrb1B2A3df (read its `project/canvas.json`, then each `project/*.dc.html` with the Artifact tool's `read` and `path`: `Main` choose the unit, `Aim` aim a shot, `Confirm` confirm a move, `Menu` the right-click menu, `Capture` a capture under way, `Phone` the phone layout); the proposal https://claude.ai/artifact/ADhjtx4vfue9X8CE9edYc3, section 4; decisions 3, 237, 244, 245; UNIT-38; `lib/battle/` (`view/battle_view.dart` and its `_tap`, `widgets/side_panel.dart`, `move_panel.dart`, `weapon_panel.dart`, `cubit/battle_cubit.dart`); `OrderPreCheck` and `MovePreviewer` in `battle_client`; `UnitPrivate.waiting` and `RelicView.capture` in `battle_protocol`; the session logs of M7.5, M7.6, M7.8, M7.9 and M7.15.

## Steps
1. **Screenshots first**: the battle screen as it is, on the web build (§6, "Running it"), into the session log.
2. **An action model** (pure Dart, tested alone): `UnitAction` (move, fire, pound, the type's `actions`, unit view, store), each with its icon, its label key and its pre-check (`OrderPreCheck`: AP, state, weapon). The bar of a unit is a function of its type and its private view.
3. **The flow in the cubit**: `selectUnit`, `chooseAction`, an aiming state (the action, the reach, the cost under the pointer), `preview`, `confirm`, `cancel` (Escape, the back button). A tap on the ground only aims when an action is chosen; it never sends.
4. **Icons, not text** (designer, 2026-11-30): Material Symbols from the app's theme; one icon per action, a tooltip and a `Semantics` label with its name (en + fr); a disabled action keeps its icon greyed and its tooltip says why. List the icon chosen for each action in the session log, so the designer can change any.
5. **The unit card** (HP, AP, weapon, an order waiting for its weapon and until when) and **the action bar**, as in `Main`; the aiming overlays through the `BattleWorld` seam (range ring, reach, valid targets): extend the interface, then `FakeWorld`, then `SceneBattleWorld`.
6. **The place menu**: right-click (web, desktop) and long press (phone) on the map list the chosen unit's actions possible at that place, as in `Menu`; then the same aiming and confirm.
7. **The capture pot** of a relic, for its team only, as in `Capture`.
8. **The phone layout** of `Phone`. **Gates** (§4, §6); **show it** (each mockup's screen on the playtest battle, web and phone width); **finish** (§5).

## Tests to write
- `M7.17 a unit's bar lists only its own actions` (the mortar has pound, the soldier not).
- `decision 245 an action beyond the unit's AP is off and says why`.
- `M7.17 a tap on the ground sends no order`; `… Escape cancels the aiming`; `… the place menu lists the actions possible there`.
- `decision 244 pound sends one FireAtPosition`.
- `decision 237 the aiming shows no unseen target` and `… the capture pot shows to its team only`.
- Accessibility: every action reachable by keyboard; a `Semantics` label per icon; en and fr.

## Stop and ask when
- A mockup asks for something the host doesn't send (decision 3: the app computes no rule).
- No Material Symbol reads well for an action (pound, push, observe): propose two and ask.

## Pitfalls
- Desktop right-click: Flutter's web build shows the browser's context menu unless it is disabled (`BrowserContextMenu.disableContextMenu()`).
- A long press and a camera drag on a phone fight over the same gesture: test the gesture arena on the map.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 17).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Session log
