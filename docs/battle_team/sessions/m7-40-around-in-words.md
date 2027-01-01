# Session M7.40: What is around a unit, in words

**Specification:** M7 Issue 40 (`apps/battle_team/plan/milestones/m7-client.md`); decision 275; Q-GEN-03.
**Packages:** `packages/battle_client`, `apps/battle_team` (plan, app)

## Why
The 3D map is the only place that says where things are. A blind player hears the buttons and the alerts, and nothing of the battlefield; a player who cannot point has no way to name a place.

## Design
- **The list** (`lib/surroundings/`). `Surroundings` (pure Dart) sorts what `BattleState` holds: enemies, relics, friends, the nearest first, each with its distance on the ground and one of eight `CompassPoint`s. `SurroundingsDialog` shows them and follows the battle while it is open. A unit that moves is listed where it goes, its place for the host from the start of its move (decision 236), and the line says it is on its way.
- **No new order path.** A line, or the coordinates typed in `PlaceForm`, pops a `BattlePlaceMenuOpened`: the place menu of M7.17, then its preview and its Confirm.
- **Go towards it.** `MovePreviewer.towards` (`battle_client`) finds the last cell of the path that the AP pay for and that nobody seen stands in, priced by `preview` itself. Only the menu opened from the list offers it.
- **The move preview is said.** It is a live region whose label is the cost; the arrival, which counts down, is its value, so it is not said again each second.
- **Copy all lines.** `CopyLinesButton` copies the lines the filter keeps, those not on the screen too.

## Log
App and client package only: no wire, rule or data change, so only the app is rebuilt.

- **What stands at a place.** The menu opened from the list gets the enemy, the friend and the relic within a metre of the place, typed or chosen, as a press on the map does.
- **Enter.** It confirms a preview only as a new press, and not on a focused button: on Cancel it sent the order, and an Enter held from the menu confirmed the order it had just chosen. When a preview comes, the focus leaves the button the keyboard came from, so Enter confirms at once.
- A place with nothing to offer is no longer kept in the state (`placeAt`): the same place asked for twice opened nothing the second time. A pointer never falls twice on the same centimetre, a line of a list does.
- A line of the place menu with a long refusal ran out of the menu on a phone; the refusal now goes under the action when there is no room beside it.
- The list says when the unit can no longer act or the host is lost, and keeps the coordinates being typed while the units around change.
- **Reviews:** `flutter-reviewer` and `vgv-review-agent`; their findings are fixed, but one: `OrderPreview` still has the unit's AP in what a screen reader announces, so it says a prepared shot again each time the AP grow by a tenth.
- **Tests:** `battle_client` 353; app 1,592, all changed lines covered. Three test files do not compile until `hawkbee_schema` gives `seed` and `kept` their place (hawkbee #88).
- **Not checked:** a real screen reader (TalkBack, VoiceOver, NVDA), and no blind player has tried it.
