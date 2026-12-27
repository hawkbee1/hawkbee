## Test Quality Review: apps/battle_team

Method: read `AGENTS.md`, `coverage/lcov.info` (dated 2026-12-27 12:07, newer than every `lib/` and `test/` file except generated l10n, so current), the test helpers, and sampled tests. Did not run tests.

### Coverage Summary
- Test run: not run (hook-blocked). lcov shows 148 instrumented files, 0 uncovered lines. The last gate run reports 100%.
- Files with a same-named test: 96 of 178 `lib/` files. The remaining 82 are all covered through grouped test files (`battle_cubit_*_test`, `battle_log_cubits_test`, `alerts_widgets_test`, `storage_widgets_test`, ...), barrels, enums, state classes, or `main_*` entry points. No source file with logic lacks any test, so there is no Critical gap.
- The 100% figure has holes the gate cannot see:
  - 9 files are `// coverage:ignore-file` (about 2,500 lines, mostly the 3D renderer).
  - 8 files with logic never load in a test run, so lcov omits them: `lib/bootstrap.dart`, `lib/battle/trust_host_io.dart`, `lib/battle/trust_host_stub.dart`, `lib/main*.dart` (five files), `lib/battle/world/battle_world.dart` (interface only), plus enums and constants (`connection_status.dart`, `log_column.dart`, `loading_palette.dart`).

### State Management Test Quality
- Mixed style. `blocTest` is used in `share`, `battle_log`, `settings`, `names`, `authentication`, `backend_status`, `battle_entry`, `battle_cubit_hq` and `battle_cubit_share`. About 190 cubit tests still use `test()` with `cubit.state` reads, and none asserts the emitted state sequence: `battle_cubit_fire/orders/move_test`, `battle_cubit_test`, `shop_cubit_test`, `alerts_cubit_test`, `fog_cubit_test`, `storage_cubit_test`, `battle_state_test`, the four `*_over_the_stream_test` files. The owner chose blocTest, so these deviate. Most drive a real cubit through `FakeHost` and `pumpEventQueue(times: 500)`, which blocTest's `act`/`wait`/`expect` can express.
- Cubit tests cover failure paths well: refusals, `sendOrder` failures, closed cubit, locked section, duplicate relic alerts, and the like.
- `battle_cubit_fire_test` declares `late BattleCubit cubit` and closes it in `tearDown`. A test that never calls `play()` throws `LateInitializationError` in teardown and masks the real failure.

### UI Component Test Quality
- Mocked cubits (`MockBattleCubit`, `MockStorageCubit`, `MockShareCubit`) are used in `weapon_panel`, `aim_hint_label`, `teammate_card`, `battle_view_test`, `storage_widgets` (one group), and `share_dialog`. `battle_view_fog_test`, `battle_view_fire_test`, `battle_view_orders_test`, `phone_widgets_test` and `selected_unit_panel_test` build real `BattleCubit`/`StorageCubit`/`FogCubit` over `FakeHost`. They exercise cubit logic again through the widget, which makes widget failures hard to attribute.
- `tester.l10n` is used 84 times, but about 530 finders use English literals (`battle_view_test` 138, `battle_entry_page_test` 67, `storage_widgets_test` 62, `selected_unit_panel_test` 51, `battle_view_orders_test` 48, `shop_panel_test` 44, `phone_widgets_test` 42, `battle_log_pages_test` 38). These tests fail on a copy edit, and they do not cover French except where `locale:` is passed.
- About 12 files pump an inline `MaterialApp(...)` instead of `pumpApp`, because `pumpApp` accepts only auth and backend-status providers.

### Anti-Patterns Found
- Real-time waits of 1.1 s: `battle_clock_cubit_test.dart:81`, `shop_cubit_test.dart:387`, `battle_cubit_test.dart:620`, `storage_widgets_test.dart:889`; `battle_page_test.dart:104` polls in 100 ms steps up to 100 times. Slow and timing-dependent; `fakeAsync` or `tester.pump(Duration)` (as in three other tests of the same clock cubit) removes the wait.
- `pumpEventQueue(times: 500)` at 30 call sites: a magic number that stands in for "settled".
- `battle_clock_cubit_test.dart`: the first two `testWidgets` never use `tester`.
- No tautological assertions, no tests without assertions, no mockito, no `skip:` on tests. Every test file has a `group`.

### Gaps
- `lib/battle/widgets/wait_format.dart`: `formatWait`, `formatAp`, `remainingOf` are pure functions with boundaries (59 s / 60 s / 3600 s, `ap % 1`, `until < now`). Only widget tests reach them.
- `lib/battle/data/order_sender.dart` `sendOrder` and `lib/fog/data/ground_sight_loader.dart` `loadGroundSight` have no direct test. `sendOrder` is reached through shop and battle cubit tests; the `MapFormatException`/`GameDataException` paths of `loadGroundSight` are not.
- `lib/battle/trust_host_io.dart`: `trustHost` accepts a bad certificate for one host only; the `certificateHost == host` check has no test. `lib/bootstrap.dart` throws `StateError` when the Appwrite defines are missing, with no test.
- The renderer files carry the comment "needs a GPU context that `flutter test` does not have". `flutter_scene`'s own CI renders frames in `integration_test` under Xvfb with Mesa llvmpipe, and the repo's golden plan (`docs/goldens`) is open. The app has no `integration_test/` directory.

### Recommendations
1. Convert the cubit tests that read `cubit.state` into `blocTest` (start with `shop`, `alerts`, `fog`, `storage`, then the three `battle_cubit_*` files).
2. Replace English literals in finders with `tester.l10n.<key>`; extend `pumpApp` with a `providers` parameter and retire the inline `MaterialApp` wrappers.
3. Replace the five real-time waits with fake time.
4. Add direct unit tests for `wait_format`, `sendOrder`, `loadGroundSight` failures, and `trustHost`.
5. Add the `integration_test` golden/smoke harness (plan G1/G2) so the 2,500 ignored renderer lines get a test.

### Verdict
No Critical gap. Fix the Important items before the next merge.
