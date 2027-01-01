## VGV Code Review

### Summary

Ready to merge after one fix. The change is small, puts the selection behaviour in one feature folder, and keeps selection areas off buttons, fields, and the map. I checked its claims about Flutter against the SDK and they hold. One gap remains in the promise `CopyableArea.lazy` makes: it blocks "Select all" but leaves the document-boundary shortcuts, which cut a long log short in the same way. I read the code and ran no test.

### Critical

None.

### Important

- **`lib/selection/widgets/copyable_area.dart:57`**: `CopyableArea.lazy` blocks Ctrl+A but not Ctrl+Shift+End.
  - Why: Ctrl+Shift+End and Ctrl+Shift+Home (Linux, Windows, Android), Cmd+Shift+Down, and Shift+End (macOS) send `ExtendSelectionToDocumentBoundaryIntent` or `ExpandSelectionToDocumentBoundaryIntent`. `SelectableRegion` handles both (`selectable_region.dart:349-400`) by walking the registered selectables (`selectable_region.dart:3091-3123`), which in a lazy list are the built rows. The scroll view then jumps to the last of them (`scrollable.dart`, `_jumpToEdge`). A player who selects one line and extends to the end of the log pastes part of it, which is the failure the constructor's comment says it prevents.
  - Fix: disable the two intents beside `SelectAllTextIntent`. Both are overridable, as select-all is. Add a test like `Ctrl+A selects nothing`: select a line, send Ctrl+Shift+End, copy, and expect that line only.

    ```dart
    actions: {
      for (final intent in [
        SelectAllTextIntent,
        ExtendSelectionToDocumentBoundaryIntent,
        ExpandSelectionToDocumentBoundaryIntent,
      ])
        intent: DoNothingAction(consumesKey: false),
    },
    ```

### Suggestions

- **`lib/battle/view/battle_view_keys.dart:11`**: Escape skips the copy menu in the battle view.
  - Why: a selected text has the focus inside the view's `FocusScope`, so `_key` receives Escape before the app-level `DismissIntent` shortcut (`widgets/app.dart:1275`). By default Escape is `BattleCommand.back`: it gives up the previewed order, and the text's menu stays open. `SelectableRegion` would have closed the menu (`selectable_region.dart`, `_hideToolbarIfVisible`).
  - Fix: end the text selection on the back command too, as a press on the map does.
- **`lib/battle_log/view/battle_log_page.dart:205`**: "No match" and, at line 130, "empty log" stay unselectable, while `_Problem` in the same file and `_Message` in `battle_logs_page.dart` are wrapped.
  - Fix: wrap both in `CopyableArea`. Neither is near a control.
- **`lib/selection/widgets/copyable_area.dart:32`**: `CopyableArea` and `CopyableBlock` each hold a `State` whose only job is to create and dispose a `JoinedSelectionDelegate`.
  - Fix: give `CopyableBlock` an `endsLine` parameter (default `true`) and let a stateless `CopyableArea` build `CopyableBlock(endsLine: false, child: child)`.
- **`lib/selection/model/joined_selection_delegate.dart:1`**: this is the only file in any `lib/*/model/` folder that imports Flutter. It reads render boxes and schedules frames.
  - Fix: move it to `lib/selection/widgets/`.
- **`lib/selection/selection.dart`**: in this app "selection" already means the selected unit (`BattleState.selectedId`) and the filtered log lines (`LogSelection`).
  - Fix: rename the folder and barrel to `text_selection`.

### Checked and sound

- **`ensureVisualUpdate` in `add`**: a nested container registers from a microtask in the idle phase, where the parent's `addPostFrameCallback` waits for a frame nobody requests. During build and layout the call does nothing.
- **Delegate lifetime**: children unmount before the owning `State` disposes the delegate, and the SDK cancels its pending update on dispose.
- **Live regions**: `SelectionArea` adds no semantics node (`includeSemantics: false`, `excludeFromSemantics: true`), so `Semantics(liveRegion: true)` still merges with its text.
- **`FocusScope` in `BattleView`**: unfocusing a text returns the focus to the scope, so the keys keep working. The settings screen refuses modifier keys as bindings, so the Ctrl/Cmd guard disables no command.
- **`UnitStatsSheet`**: the `Table` still fills the width under the `Stack`, and the 48 px end padding keeps the name clear of the close button.
- **`StatusStrip`**: it stays unselectable on purpose, since it sits under an `IgnorePointer` to let the map take the press.

### Simplicity Assessment

- Lines that could be removed: about 10 (the duplicate `State`)
- Unnecessary abstractions: none
- YAGNI violations: none
- Complexity verdict: Minor tweaks needed

### Testing Assessment

- New code with tests: yes. The widget tests exercise the delegate through `CopyableArea`.
- Test quality: meaningful. They assert the clipboard text with a mouse and a long press, rows scrolled out of view, and a drag that scrolls.
- State management test coverage: not applicable, no state management unit changed.
- UI component test coverage: partial. The battle view, log, and stats sheet are covered; no test selects text in the dialogs, banners, or error messages.
