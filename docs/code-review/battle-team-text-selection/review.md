# Code Review — battle team: text to read is selectable

22 findings · 🔴 0 critical · 🟡 12 important · 🔵 10 suggestions
Agents: vgv-review, architecture-review, test-quality-review, code-simplicity-review, flutter-reviewer (static review only). Paths are in `apps/battle_team`, as they were when reviewed: `lib/selection` is now `lib/text_selection`.

## Findings Index

| ID | Severity | Rule | Location | Finding | Outcome |
|----|----------|------|----------|---------|---------|
| FINDING-01 | 🟡 Important | `tests/untested-behaviour` | `lib/alerts/widgets/alert_banners.dart:42` | Test that the other 14 wrapped texts can be selected and copied | Fixed: `expectCopyable` at every place. |
| FINDING-02 | 🟡 Important | `tests/untested-behaviour` | `lib/battle/view/battle_view_keys.dart:11` | Test Cmd, and Ctrl+Enter, against the battle view's keys | Fixed. |
| FINDING-03 | 🟡 Important | `flutter/accessibility` | `lib/battle_log/view/battle_log_page.dart:206` | Log lines can only be copied with a pointer (unverified) | Open: a new button is the owner's choice. |
| FINDING-04 | 🟡 Important | `flutter/accessibility` | `lib/selection/widgets/copyable_area.dart:55` | Every CopyableArea is a Tab stop with no focus indicator (unverified) | Fixed: the Tab key passes them by. |
| FINDING-05 | 🟡 Important | `vgv/silent-partial-copy` | `lib/selection/widgets/copyable_area.dart:57` | Disable the document-boundary shortcuts in the lazy area | Fixed; the tests fail without it. |
| FINDING-06 | 🟡 Important | `flutter/bloc` | `lib/selection/widgets/copyable_block.dart:11` | Use a primary constructor (unverified) | Skipped: the app keeps the classic form. |
| FINDING-07 | 🟡 Important | `flutter/testing` | `test/battle/view/battle_view_test.dart:676` | Name the behaviour, not "copies it" (unverified) | Fixed. |
| FINDING-08 | 🟡 Important | `flutter/testing` | `test/battle/view/battle_view_test.dart:686` | Split the tests that check two scenarios (unverified) | Fixed. |
| FINDING-09 | 🟡 Important | `flutter/testing` | `test/battle_log/view/battle_log_pages_test.dart:238` | Build the expected texts from tester.l10n (unverified) | Fixed in the new tests. |
| FINDING-10 | 🟡 Important | `flutter/testing` | `test/selection/widgets/copyable_area_test.dart:1` | Give the delegate and the block test files of their own (unverified) | Fixed. |
| FINDING-11 | 🟡 Important | `flutter/testing` | `test/selection/widgets/copyable_area_test.dart:47` | Use matchers in the new expectations (unverified) | Fixed. |
| FINDING-12 | 🟡 Important | `flutter/testing` | `test/selection/widgets/copyable_area_test.dart:166` | Read the menu labels from MaterialLocalizations (unverified) | Fixed. |
| FINDING-13 | 🔵 Suggestion | `simplicity/unclear-comment` | `lib/battle/view/battle_view.dart:147` | Reword the comment on the battle view's focus scope | Fixed. |
| FINDING-14 | 🔵 Suggestion | `vgv/shortcut-conflict` | `lib/battle/view/battle_view_keys.dart:11` | End the text selection when Escape is pressed in the battle view | Fixed. |
| FINDING-15 | 🔵 Suggestion | `vgv/inconsistent-application` | `lib/battle_log/view/battle_log_page.dart:205` | Make the log's "no match" and "empty" messages selectable | Fixed. |
| FINDING-16 | 🔵 Suggestion | `vgv/misplaced-file` | `lib/selection/model/joined_selection_delegate.dart:1` | Move JoinedSelectionDelegate out of model/ | Fixed. |
| FINDING-17 | 🔵 Suggestion | `simplicity/unclear-comment` | `lib/selection/model/joined_selection_delegate.dart:58` | Reword the doc comment of _boxOf | Fixed. |
| FINDING-18 | 🔵 Suggestion | `vgv/ambiguous-name` | `lib/selection/selection.dart` | Name the feature folder text_selection | Fixed. |
| FINDING-19 | 🔵 Suggestion | `architecture/barrel-leaks-internal` | `lib/selection/selection.dart:1` | Keep JoinedSelectionDelegate out of the selection barrel | Fixed. |
| FINDING-20 | 🔵 Suggestion | `vgv/duplicated-state` | `lib/selection/widgets/copyable_area.dart:33` | Let CopyableArea build a CopyableBlock instead of owning a second delegate | Fixed. |
| FINDING-21 | 🔵 Suggestion | `tests/implicit-regression-guard` | `test/selection/widgets/copyable_area_test.dart:18` | Name a test for the frame the selection delegate asks for | Fixed. |
| FINDING-22 | 🔵 Suggestion | `tests/unasserted-test-name` | `test/unit_stats/view/unit_stats_sheet_test.dart:278` | Drop "selects no text" from the close button test's name | Fixed. |

## Important

### FINDING-01 · `tests/untested-behaviour` · `lib/alerts/widgets/alert_banners.dart:42`
Test that the other 14 wrapped texts can be selected and copied.
- **Why**: Only 3 of 17 CopyableArea uses were pinned; removing the others left every test green.
- **Fix**: Add a select-and-copy test per screen.
- **Reported by**: [test-quality-review](raw/test-quality-review.md)
- **Outcome**: Fixed: `expectCopyable` at every place.

### FINDING-02 · `tests/untested-behaviour` · `lib/battle/view/battle_view_keys.dart:11`
Test Cmd, and Ctrl+Enter, against the battle view's keys.
- **Why**: Deleting the Cmd half, or moving the check below the Enter branch, left every test green.
- **Fix**: Repeat the Ctrl assertions with Cmd, and check that Ctrl+Enter confirms nothing.
- **Reported by**: [test-quality-review](raw/test-quality-review.md)
- **Outcome**: Fixed.

### FINDING-03 · `flutter/accessibility` · `lib/battle_log/view/battle_log_page.dart:206`
Log lines can only be copied with a pointer (unverified).
- **Why**: A keyboard, switch or screen reader user has no way to copy the log.
- **Fix**: Add a button that copies all the lines shown.
- **Reported by**: flutter-reviewer
- **Outcome**: Open: a new button is the owner's choice.

### FINDING-04 · `flutter/accessibility` · `lib/selection/widgets/copyable_area.dart:55`
Every CopyableArea is a Tab stop with no focus indicator (unverified).
- **Why**: Each SelectionArea has a focusable node of its own.
- **Fix**: Keep the areas out of the Tab order.
- **Reported by**: flutter-reviewer
- **Outcome**: Fixed: the Tab key passes them by.

### FINDING-05 · `vgv/silent-partial-copy` · `lib/selection/widgets/copyable_area.dart:57`
Disable the document-boundary shortcuts in the lazy area.
- **Why**: Ctrl+Shift+End (macOS: Cmd+Shift+Down, Shift+End) extended the selection over the built rows only.
- **Fix**: Map both document-boundary intents to the same DoNothingAction.
- **Reported by**: [vgv-review](raw/vgv-review.md)
- **Outcome**: Fixed; the tests fail without it.

### FINDING-06 · `flutter/bloc` · `lib/selection/widgets/copyable_block.dart:11`
Use a primary constructor (unverified).
- **Why**: The package is on Dart 3.13.
- **Fix**: Skip it if the app keeps the classic form.
- **Reported by**: flutter-reviewer
- **Outcome**: Skipped: the app keeps the classic form.

### FINDING-07 · `flutter/testing` · `test/battle/view/battle_view_test.dart:676`
Name the behaviour, not "copies it" (unverified).
- **Why**: A vague name.
- **Fix**: Rename it.
- **Reported by**: flutter-reviewer
- **Outcome**: Fixed.

### FINDING-08 · `flutter/testing` · `test/battle/view/battle_view_test.dart:686`
Split the tests that check two scenarios (unverified).
- **Why**: A failure does not say which one broke.
- **Fix**: One test each.
- **Reported by**: flutter-reviewer
- **Outcome**: Fixed.

### FINDING-09 · `flutter/testing` · `test/battle_log/view/battle_log_pages_test.dart:238`
Build the expected texts from tester.l10n (unverified).
- **Why**: The app copy was repeated in the tests.
- **Fix**: Use the localizations; keep the separators literal.
- **Reported by**: flutter-reviewer
- **Outcome**: Fixed in the new tests.

### FINDING-10 · `flutter/testing` · `test/selection/widgets/copyable_area_test.dart:1`
Give the delegate and the block test files of their own (unverified).
- **Why**: They were only exercised through CopyableArea.
- **Fix**: Add the mirrored files.
- **Reported by**: flutter-reviewer
- **Outcome**: Fixed.

### FINDING-11 · `flutter/testing` · `test/selection/widgets/copyable_area_test.dart:47`
Use matchers in the new expectations (unverified).
- **Why**: Raw values were compared.
- **Fix**: Use `equals` and `hasLength`.
- **Reported by**: flutter-reviewer
- **Outcome**: Fixed.

### FINDING-12 · `flutter/testing` · `test/selection/widgets/copyable_area_test.dart:166`
Read the menu labels from MaterialLocalizations (unverified).
- **Why**: A `findsNothing` on a hard-coded label passes if the wording changes.
- **Fix**: Use `copyButtonLabel` and `selectAllButtonLabel`.
- **Reported by**: flutter-reviewer
- **Outcome**: Fixed.

## Suggestions

### FINDING-13 · `simplicity/unclear-comment` · `lib/battle/view/battle_view.dart:147`
Reword the comment on the battle view's focus scope.
- **Why**: It took a second reading.
- **Fix**: Say when the keys reach the view.
- **Reported by**: [code-simplicity-review](raw/code-simplicity-review.md)
- **Outcome**: Fixed.

### FINDING-14 · `vgv/shortcut-conflict` · `lib/battle/view/battle_view_keys.dart:11`
End the text selection when Escape is pressed in the battle view.
- **Why**: The view took Escape and left the text's menu open.
- **Fix**: Unfocus the text on the back command too.
- **Reported by**: [vgv-review](raw/vgv-review.md)
- **Outcome**: Fixed.

### FINDING-15 · `vgv/inconsistent-application` · `lib/battle_log/view/battle_log_page.dart:205`
Make the log's "no match" and "empty" messages selectable.
- **Why**: The other messages of the page are.
- **Fix**: Wrap both in CopyableArea.
- **Reported by**: [vgv-review](raw/vgv-review.md)
- **Outcome**: Fixed.

### FINDING-16 · `vgv/misplaced-file` · `lib/selection/model/joined_selection_delegate.dart:1`
Move JoinedSelectionDelegate out of model/.
- **Why**: It reads render boxes: presentation code.
- **Fix**: Move it to widgets/.
- **Reported by**: [vgv-review](raw/vgv-review.md), [architecture-review](raw/architecture-review.md)
- **Outcome**: Fixed.

### FINDING-17 · `simplicity/unclear-comment` · `lib/selection/model/joined_selection_delegate.dart:58`
Reword the doc comment of _boxOf.
- **Why**: It read as if the text were off screen.
- **Fix**: Name the coordinate space.
- **Reported by**: [code-simplicity-review](raw/code-simplicity-review.md)
- **Outcome**: Fixed.

### FINDING-18 · `vgv/ambiguous-name` · `lib/selection/selection.dart`
Name the feature folder text_selection.
- **Why**: "Selection" already means the selected unit, and the filtered log lines.
- **Fix**: Rename the folder and its barrel.
- **Reported by**: [vgv-review](raw/vgv-review.md), [architecture-review](raw/architecture-review.md)
- **Outcome**: Fixed.

### FINDING-19 · `architecture/barrel-leaks-internal` · `lib/selection/selection.dart:1`
Keep JoinedSelectionDelegate out of the selection barrel.
- **Why**: Only the two widgets use it.
- **Fix**: Delete the export.
- **Reported by**: [architecture-review](raw/architecture-review.md)
- **Outcome**: Fixed.

### FINDING-20 · `vgv/duplicated-state` · `lib/selection/widgets/copyable_area.dart:33`
Let CopyableArea build a CopyableBlock instead of owning a second delegate.
- **Why**: The same lifecycle was written twice.
- **Fix**: Give CopyableBlock an `endsLine` parameter.
- **Reported by**: [vgv-review](raw/vgv-review.md), [code-simplicity-review](raw/code-simplicity-review.md)
- **Outcome**: Fixed.

### FINDING-21 · `tests/implicit-regression-guard` · `test/selection/widgets/copyable_area_test.dart:18`
Name a test for the frame the selection delegate asks for.
- **Why**: Only a comment in a helper said it was under test.
- **Fix**: Add a named test.
- **Reported by**: [test-quality-review](raw/test-quality-review.md)
- **Outcome**: Fixed.

### FINDING-22 · `tests/unasserted-test-name` · `test/unit_stats/view/unit_stats_sheet_test.dart:278`
Drop "selects no text" from the close button test's name.
- **Why**: The test does not check it.
- **Fix**: Rename it.
- **Reported by**: [test-quality-review](raw/test-quality-review.md), flutter-reviewer
- **Outcome**: Fixed.
