## Architecture Review

Scope: uncommitted changes in `/volume/hawkbee/apps/battle_team` (text selection).
Basis: code reading only; no test run.

### Layer Separation
- Violations found: 0
- `lib/selection/**` imports only Flutter, `material_ui`, and its own delegate: no bloc, repository, data package, or other feature.
- The changed screens add one import each, `selection/selection.dart`. None adds a call to a repository or a data source.

### State Management Assessment
- `CopyableArea`, `CopyableBlock`: Correct. A selection is UI state, so a `StatefulWidget` that owns its delegate and disposes it is enough; a cubit would be over-engineered. Flutter unmounts the child `SelectionContainer` before the delegate is disposed.
- `BattleView` focus: Correct. `FocusScopeNode` keeps the focus inside the view once a selected text loses it, and `State.dispose` still disposes the node. After the settings screen, `_focus.requestFocus()` may return the focus to the last focused child; key events still bubble up to `_key`.
- `_key` ignores keys pressed with Ctrl or Cmd. This blocks no binding: `lib/settings/view/settings_page.dart:139` refuses modifiers as command keys.
- No business logic moved into a widget.

### Dependency Direction
- Direction violations: 0
- `alerts`, `authentication`, `battle`, `battle_log`, `storage`, `unit_stats` -> `selection`. `selection` depends on no feature, so the change creates no cycle.
- Every consumer imports the barrel; none reaches into `selection/model` or `selection/widgets`.

### Package Structure
- `lib/selection` in the app, not in a package: right for now. It has one consumer app and three small files. Extract it when a second app needs it.
- Single responsibility: yes.

### Suggestions

1. **`lib/selection/model/joined_selection_delegate.dart:12`: the delegate is not a model.**
   It extends `StaticSelectionContainerDelegate`, schedules frames, and reads render boxes. The 12 other files in the app's `model/` folders import no Flutter library directly; this one imports `rendering.dart`, `scheduler.dart`, and `widgets.dart`. Move it to `lib/selection/widgets/`, beside the two widgets that use it.

2. **`lib/selection/selection.dart:1`: the barrel exports an internal class.**
   Only `copyable_area.dart` and `copyable_block.dart` use `JoinedSelectionDelegate`, and both import it directly. VGE `barrel_files.md` says to leave out a file that is not meant for the public. Other barrels here export every file, so this is a small gain: screens could no longer build a delegate and forget to dispose it.

3. **`lib/selection/selection.dart:2`: the feature name already means something else here.**
   "Selection" in this app is the selected unit (`BattleState.selectedId`) or the filtered lines of the log (`LogSelection`). `lib/selection` reads as unit selection. The widgets are already called `Copyable*`; `lib/copyable_text/copyable_text.dart` would match them.

### Verdict
Architecture is clean. Three optional suggestions; nothing blocks the merge.
