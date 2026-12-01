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
- [x] The acceptance criteria of the issue (m7-client.md, Issue 17): each mockup's screen reproduced on the web and a phone width, **over an in-memory host, not on the playtest battle** (see the log); no order sent by a tap on the ground; every action reachable by keyboard and screen reader.
- [x] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6), with the two old infos of `lib/main.dart`.

## Session log

**Built** (2026-11-30 and 12-01, branch `bt/m7-17-unit-action-place` in hawkbee, `battle_team` and `battle_client`, stacked on `bt/m7-16-mortar-scout`: M7.15 (#82) and M7.16 (#83) are not merged):
- **`battle_client`** `OrderPreCheck`: `shoot` (a unit's next shot wherever it goes: on the field, armed, a round, the AP), `act` (a role action: on the field, listed by its type, the AP), `roleCostAp` (the price of a capture or push contribution, a repair, a heal, an observation, from the plan data) and `distanceM` (the host's horizontal distance), with tests; 299 tests, 100 % lines.
- **App, pure Dart** (`lib/battle/orders/`, tested alone): `UnitAction` (move, fire, pound, reload, capture, push, build, repair, heal, observe, view, store, each with what it asks of the player: a place, a unit, a relic, nothing to choose, or nothing at all), `ActionBar` (the bar of a unit from its type and its private view; a unit off the field has none), `OrderPlanner` and `PendingAction` (what an action does at a unit, a relic or a place: the order it sends, the distance, the AP cost, the pound's splash radius, the pre-check's refusal), `PlaceMenu` and `PlaceOption` (what a unit can do at a pressed place), `AimOverlay` (range, AP reach on flat grass, valid targets, impact), `AimHint` (the cost under the pointer: `AimHintLabel` follows the mouse while an action is aimed and gives way to the preview), `RelicPot` (the team's capture pot: AP, orders left, end, the units and enemies near it).
- **The flow in `BattleCubit`**: `chooseAction`, `aimAt`, `confirm`, `escape`, `actionBar`, `placeOptions`, `choosePlaceOption`, `hintAt`, `aimOverlay`; the state gained `aiming` and `pendingAction` beside `pendingMove`, and lost `groundFire`, `target`, `fireSelected`, `fireSelectedAt` and the weapon checks the panel used. A tap on the ground sends nothing and prepares nothing; a choice and a place prepare an order, **Confirm** (or Enter) sends it after planning it again with the AP of that moment, Escape gives up one step at a time (the preview, the aiming, the armed HQ move, the selection).
- **Widgets**: `SelectedUnitPanel` (the card, the bar and the preview; one sheet on a phone with the reminder of the long press), `UnitCard` (type, HP and AP bars, weapon, the orders waiting for the weapon with the time they run at and "it waits for its weapon, not for AP"), `UnitActionBar` (one icon per action, a tooltip and a `Semantics` label with its name, off and greyed with the reason when the AP or the state cannot pay; every icon is a button, reachable by Tab and Enter), `OrderPreview`, `AimBanner`, `AimHintLabel`, `RelicPotLabels` (a ring over each relic whose pot the host sent) and `RelicPotLines`, `showPlaceMenu`. `WeaponPanel` now holds the weapon line and the Swap buttons.
- **The 3D seam**: `BattleWorld.showAim(AimOverlay?)`, then `FakeWorld.aim`, then `SceneBattleWorld` (rings in segments like the path: range blue, AP reach white, valid targets amber, impact red).
- **Gestures**: a right-click (`onSecondaryTapUp`; the browser's context menu is disabled on the web, `browser_context_menu.dart`) and a long press open the place menu; a drag and a long press share the map's detector, and the tests show a drag pans and opens no menu while a long press opens it and moves nothing.
- l10n en + fr: the action names, the aim banner, the card, the preview, the place menu, the pot, ten refusal codes (`build_later`, `no_relic_here`, `target_not_friendly`, `not_owner`, `pot_full`, `enemy_in_radius`, `too_few_pushers`, `too_far`, `unknown_relic`, `target_is_hq`); the keys of the old buttons are gone. Docs: `agent-workflow.md` §6, `playtest.md`; plan: Q-UNIT-30, Q-REL-18, Q-REL-19, Q-CBT-42 (assumed).

**Icons** (Material icons of `material_ui`, one table: `lib/battle/widgets/action_icons.dart`; the designer can change any):

| Action | Icon | Another that reads well |
|---|---|---|
| move | `near_me` | `directions_walk`, `open_with` |
| fire | `gps_fixed` | `my_location` |
| pound | `crisis_alert` | `rocket_launch`, `blur_circular` |
| reload | `autorenew` | `replay` |
| capture | `flag` | `flag_circle` |
| push | `keyboard_double_arrow_right` | `fast_forward` |
| build | `construction` | `handyman` |
| repair | `build` | `build_circle` |
| heal | `medical_services` | `healing` |
| observe | `radar` | `explore`, `travel_explore` |
| unit view | `visibility` | `videocam` |
| store | `inventory_2` | `warehouse` |

**Tests named by the session** (app): `M7.17 a unit's bar lists only its own actions` and `M7.17 the mortar has pound and the soldier does not` (`test/battle/orders/action_bar_test.dart`, `selected_unit_panel_test.dart`); `decision 245 an action beyond the unit's AP is off and says why` (`action_bar_test.dart`, and greyed with its tooltip in `selected_unit_panel_test.dart`); `M7.17 a tap on the ground sends no order` (cubit `battle_cubit_orders_test.dart`, view `battle_view_test.dart`, `battle_view_fire_test.dart`); `M7.17 Escape cancels the aiming` (cubit, `battle_view_fire_test.dart`); `M7.17 the place menu lists the actions possible there` (`place_menu_test.dart`, cubit, `battle_view_orders_test.dart` with a right-click and a long press, and the gesture arena: a drag pans and opens no menu, a long press opens it and moves nothing); `decision 244 pound sends one FireAtPosition` (cubit `battle_cubit_fire_test.dart`, view `battle_view_fire_test.dart`, `order_planner_test.dart`); `decision 237 the aiming shows no unseen target` (`aim_overlay_test.dart`, cubit, view: the world marks only the enemy in view) and `decision 237 the capture pot shows to its team only` (`relic_pot_test.dart`, view `battle_view_orders_test.dart`: a relic the host sent no pot of shows nothing). Accessibility: `M7.17 every action is reachable by keyboard` (Tab reaches each icon in order, Enter presses it), `M7.17 every icon has a Semantics label with its name; an action that is off says why`, `M7.17 the bar and the card are in French`. Also COMBAT-06, COMBAT-11, COMBAT-12, COMBAT-14, COMBAT-33, RELIC-05, RELIC-08, RELIC-19, RELIC-24, UNIT-33, UNIT-34, UNIT-35, UNIT-38, Q-CBT-41 (waiting orders shown) in the same files.

**Gates**: format and `dart analyze --fatal-infos` clean in `battle_client` (299 tests, 100 % lines). App: 903 tests (772 before), **100 % line coverage**, `optimization: false`; the analyzer keeps the two infos of `lib/main.dart` noted in M7.15 and M7.16 (an unused "Hello World" from before), left for the owner.

**Deviations and assumptions**
1. **No chance to hit in the preview** (the `Aim` mockup shows "48 %"): the host sends none and the app computes no rule (decision 3). Q-CBT-42, assumed. The preview shows the distance, the cost and the AP now.
2. **The mockups' "AP run out here, then 1 m a second" (`Confirm`) and "Pound here · in 8 s" (`Menu`) are gone**: decision 245 came after the mockups. A move or a pound beyond the AP is off and says why.
3. **Build is listed and off** ("choosing what to build comes later"): a structure chooser and the aiming of its cells (a bridge from one end to the other) are an issue of their own. Q-UNIT-30, assumed.
4. **Capture is one order per unit**; the mockup's "Capture with the 3 units" is not built (it says itself it is a proposal). Q-REL-18, assumed. **Push is sent without a path** (decision 219): Q-REL-19, assumed.
5. **Reload is an action of the bar** although the issue does not list it, so that a unit can still reload; **Swap** stays on the card, only when there is a spare weapon. The weapon panel lost Fire, Fire at position and Reload.
6. **Fire and Pound**: a weapon with indirect fire pounds and does not fire at a unit; any other weapon fires. The engineer's charge (splash, direct) lost its "Fire at position" of M7.5: it fires at a unit within its 5 m.
7. **No keys per action** (the mockups show M, F, C, P, V, R): every action is a button reached by Tab and pressed by Enter, Enter confirms a preview and Escape gives up; keys per action in the settings are left for a later issue.
8. **The AP reach ring is on flat grass** (`MovementCost` of `battle_rules` for one metre of grass), labelled so; the real path is priced by the preview.
9. **The place menu is Material's popup**, dark with the app's theme where the mockup draws it light.
10. `StoreButton` stays in the Units tab; the bar's store icon says the same (Store now, Recall (6.0 h), or why not) in its tooltip.

**Found, not fixed**
- The key names in the banner come from Flutter's key labels: in French it reads "Escape pour annuler", as the help already did.
- The relic is named by its ID ("Capture relic-1"), as the alerts already do; relics have no names in the view.

**Not done, and why**
- **Not on the playtest battle**: a live run closes the owner's running playtest battle and resets its passwords (workflow §6), and the hosts must be rebuilt after M7.15 and M7.16 anyway. The pictures are the real `BattlePage`, cubits and flutter_scene world over a scripted in-memory host (a throwaway entry, not committed) on `saint_lo_1km`: a soldier with 18 AP and an order waiting for its weapon, a mortar with 4 AP, a commander, a test unit, a red soldier 52 m away, a relic whose blue pot holds 25 of 50 AP. **To do on the owner's side**: after merging M7.15 to M7.17 and rebuilding the hosts, run the playtest (`playtest.md`), choose a unit, an action, then a place; right-click and long-press on a phone; paste a recording here.

**Pictures** (web profile build, headless Chromium, software WebGL; I looked at each one):

| Before: one text panel and seven buttons | Before, phone |
|---|---|
| ![before](../screenshots/m7-17-before-battle-en.png) | ![before phone](../screenshots/m7-17-before-phone-en.png) |

| `Main`: the card (waiting order) and the bar | `Aim`: Fire chosen, the target ringed, the cost under the pointer |
|---|---|
| ![main](../screenshots/m7-17-main-en.png) | ![aim](../screenshots/m7-17-aim-hover-en.png) |

| `Aim`: the shot prepared, Confirm or Cancel | `Aim`: the 400 m range ring, from afar |
|---|---|
| ![aim confirm](../screenshots/m7-17-aim-confirm-en.png) | ![range](../screenshots/m7-17-aim-range-en.png) |

| `Confirm`: Move chosen, the AP reach ring and the path | `Menu`: right-click with the soldier |
|---|---|
| ![confirm](../screenshots/m7-17-move-confirm-en.png) | ![menu](../screenshots/m7-17-menu-soldier-en.png) |

| `Menu`: the mortar, Pound here 10 AP, no way to the river | `Capture`: the pot ring, the capture radius, the preview |
|---|---|
| ![menu mortar](../screenshots/m7-17-menu-mortar-en.png) | ![capture](../screenshots/m7-17-capture-en.png) |

| `Phone`: the sheet and its icons | `Phone`: long press, the actions at that place | French |
|---|---|---|
| ![phone](../screenshots/m7-17-phone-main-en.png) | ![phone menu](../screenshots/m7-17-phone-menu-en.png) | ![fr](../screenshots/m7-17-capture-fr.png) |
