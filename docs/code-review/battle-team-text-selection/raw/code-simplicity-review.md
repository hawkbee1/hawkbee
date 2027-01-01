# Code simplicity review: text selection in battle_team

## Simplification Analysis

### Core Purpose
Let the player select the texts of the app, the battle log first, and copy them so that they paste as they read on screen.

### Unnecessary Complexity Found

1. `apps/battle_team/lib/selection/widgets/copyable_area.dart:32-39, 54` repeats `copyable_block.dart:20-31`: a `State` that creates a `JoinedSelectionDelegate`, disposes it, and wraps the child in a `SelectionContainer`. The two differ only in `endsLine`.

   Proposed:

   ```dart
   // copyable_block.dart
   const new({required this.child, this.endsLine = true, super.key});
   // state
   late final _delegate = JoinedSelectionDelegate(endsLine: widget.endsLine);

   // copyable_area.dart: a StatelessWidget
   final texts = CopyableBlock(endsLine: false, child: child);
   ```

   `_CopyableAreaState`, its `dispose`, and `createState` go away.

2. Two comments take a second reading: `battle_view.dart:146-147` ("and after that lost it") and `joined_selection_delegate.dart:58-59` ("not on the screen, where a list gives no place...").

### Checked and kept

- `JoinedSelectionDelegate` (`endsLine`, `_withoutLastBreak`, the `add` override) answers the measured constraints.
- `_boxOf` unites `boundingBoxes`; `Selectable.size` alone would lose the offset of a text fragment.
- `CopyableArea.lazy` has one caller (the battle log), and the "Select all" constraint requires it.
- The `Stack` in `unit_stats_sheet.dart` keeps the close button outside the area while the name and the table stay one selection. Two areas would split the copy.
- The Ctrl/Meta guard in `battle_view_keys.dart` is safe: the settings page refuses those keys as bindings (`settings_page.dart:142-147`).
- The map's `onPointerDown` unfocus and the `FocusScopeNode` are each covered by a behaviour test.
- `test/helpers/clipboard.dart`: both helpers are shared by several test files.

### Code to Remove
- `copyable_area.dart:28-39`: duplicate state and delegate lifecycle. About 12 lines.

### YAGNI Violations
None.

### Final Assessment
Total potential LOC reduction: under 10% of the new `lib` code
Complexity score: Low
Recommended action: Minor tweaks only
