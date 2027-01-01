## Test Quality Review

Scope: the uncommitted changes of `apps/battle_team` (diff, `lib/selection/**`, `test/selection/**`, `test/helpers/clipboard.dart`).

### Coverage summary

- Test run: pass (1509 tests, as the caller reports; I did not run the suite and ran no mutation).
- Coverage: 100 % of lines on every changed lib file (as the caller reports).
- Test files: `JoinedSelectionDelegate` and `CopyableBlock` have no test file of their own. `copyable_area_test.dart` exercises their behaviour (cell separator, line breaks, empty cells, the trailing break, rows scrolled out), so I raise no finding.
- Copy behaviour: tests pin 3 of the 17 places that use `CopyableArea`.

### State management test quality

No Bloc or Cubit changed.

### UI component test quality

- `copyable_area_test.dart`: good. It asserts the exact clipboard text, covers mouse, long press, Ctrl+A, the lazy list, rows scrolled out and a drag past the edge.
- `battle_log_pages_test.dart`: good. Exact text for the wide and phone layouts.
- `unit_stats_sheet_test.dart`: good. The close-button drag test pins the `Stack` layout (a mouse drag of 5 px exceeds the precise pan slop). One claim in its name has no assertion.
- `battle_view_test.dart`: good for the status panel, Ctrl, and the press on the map. The third test fails without the `onPointerDown` unfocus or the `FocusScopeNode`. Cmd has no test.

### Findings

#### Important: 14 wrapped texts have no test

Removing any of these wrappers leaves every test green (the line coverage comes from rendering, not from selecting):

| Place | Location |
| --- | --- |
| Alert banner (relic taken, countdown) | `lib/alerts/widgets/alert_banners.dart:42` |
| Sign-in and sign-up failure | `lib/authentication/widgets/authentication_submit.dart:33` |
| Entry: waiting message, join problem, join dialog | `lib/battle/view/battle_entry_page.dart:192`, `:268`, `:347` |
| Load failure | `lib/battle/view/battle_page.dart:289` |
| Help panel | `lib/battle/view/battle_view_widgets.dart:37` |
| Help and credits dialogs | `lib/battle/widgets/battle_dialogs.dart:12`, `:32` |
| Phone menu status | `lib/battle/widgets/phone_menu.dart:81` |
| Battle log: live note, problem | `lib/battle_log/view/battle_log_page.dart:176`, `:319` |
| Battle log list message | `lib/battle_log/view/battle_logs_page.dart:103` |
| Storage confirm dialog | `lib/storage/widgets/storage_confirm_dialog.dart:122` |

Fix: in each existing widget test file, add one test per screen that selects the text, copies it and asserts `copied()`. A helper that selects all and copies (`tap`, Ctrl+A, Ctrl+C) keeps each test to a few lines. Start with the alert banner and the log and load problems, which a player is likeliest to paste to team mates.

#### Important: no test holds Cmd

`lib/battle/view/battle_view_keys.dart:11`. Deleting `|| keyboard.isMetaPressed` leaves every test green. The copy itself would still work with the default bindings (C is unbound), but Cmd with `-`, `=` or an arrow would move the camera. Fix: repeat the Ctrl assertions with `LogicalKeyboardKey.metaLeft`. Also hold Ctrl on Enter with a pending preview: the new early return stops it confirming an order, and no test says so. Moving the check below the Enter branch would pass today.

#### Suggestion: "selects no text" has no assertion

`test/unit_stats/view/unit_stats_sheet_test.dart:278`. The test asserts only that the dialog closes; once closed, no selection can remain to check. Fix: drop "and selects no text" from the name.

#### Suggestion: name a test for the requested frame

`test/selection/widgets/copyable_area_test.dart:18`. Only the `pump` helper's comment says that `ensureVisualUpdate` is under test. From the Flutter source, the lazy phone test ("offers Copy and no Select all") should fail without the call, because it long-presses before any other frame; the dragging tests would not, since `dragSelect` pumps. The battle log tests use `pumpAndSettle`, which always draws one more frame. A helper change to `pumpAndSettle` would silently drop the guard. Fix: add a named test ("the rows of a still list are selectable at once") that long-presses a lazy list after pumping scheduled frames only.

### Anti-patterns found

None: no tautologies, no tests without assertions, no over-verification.

### Recommendations

1. Pin copy on the 14 other areas, alert banner and problem messages first.
2. Hold Cmd, and Ctrl+Enter, in the battle view tests.
3. Optional: a finger swipe still scrolls the log list on a phone, now that a `SelectionArea` wraps it. Flutter provides this, but no test of the change pins it.

### Verdict

Pass. No critical gap; two important test gaps to close before merging.
