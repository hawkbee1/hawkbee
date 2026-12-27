# VGV Code Review: apps/battle_team

## Summary
The app is in good shape: the analyzer reports no issue on `lib/` and `test/`, every cubit has tests, the cubits follow one pattern (repository streams in, a per-second recompute, immutable Equatable states, `isClosed` checks after most awaits), and the presentation layer reaches Appwrite and `battle_client` only through repositories. No finding blocks a merge. The defects that remain sit at seams: three cubits emit after an await without checking `isClosed`; raw error text (`Goodbye(battleEnded)`, `'$error'`, a load error) reaches the player unlocalized; the battle cubit closes a repository it was injected with and that its provider also closes; and `BattleView` has grown to 1,316 lines, with derived data in `build` here and there. A leftover "Hello World" `lib/main.dart` is the default run target.

Scope sampled in depth: battle (cubit, state, repository, page, view, entry), authentication, shop, storage, alerts, clock, fog, settings, battle_log. The 3D world files (`lib/battle/world/`) were read only where the view calls them.

## Critical — Must Fix Before Merge
None.

## Important — Should Fix

- **apps/battle_team/lib/battle/cubit/battle_entry_cubit.dart:71** — emits after `await _locator.locate(...)` with no `isClosed` check (also line 59 after `join`).
  - Why: the loading screen shown during the lookup carries a log-out button (`battle_entry_page.dart:219`); logging out unmounts `BattleEntryPage`, its `BlocProvider` closes the cubit, and the pending `emit` throws `StateError('Cannot emit new states after calling close')` (bloc `bloc_base.dart:99`) into an unawaited future.
  - Fix: `if (isClosed) return;` after each await, as `ShopCubit._order` and `NamesCubit` do.

- **apps/battle_team/lib/battle_log/cubit/battle_log_cubit.dart:31** and **battle_logs_cubit.dart:26** — same emit-after-close pattern after an Appwrite function call.
  - Why: popping the log page while `bt_battle_log` runs closes the cubit; the emit then throws.
  - Fix: guard each emit after the await with `isClosed`.

- **apps/battle_team/lib/battle/data/battle_repository.dart:163** — `stopReason` returns `'$message'`, the Equatable `toString` of the host's `Goodbye`.
  - Why: `BattleState.problem` carries it to `_Header` (`battle_view.dart:1089`) and `PhoneMenu` (`phone_menu.dart:56`): a French player reads `Goodbye(GoodbyeReason.battleEnded)`. The cubit test pins this string (`battle_cubit_test.dart:167`).
  - Fix: expose a `StopReason` enum (battle ended, key revoked, unsupported version, lookup code) and map it to an ARB message in the view.

- **apps/battle_team/lib/battle/data/order_sender.dart:27** — `return '$error';` turns any exception into a "refusal code".
  - Why: `battleRefusal`'s `other{{code}}` fallback prints it as is, e.g. `ClientStoppedException(null)`, in the order notice, the shop and the storage panel.
  - Fix: return a fixed code such as `not_sent` (with an ARB entry in en and fr) and keep the error in the severe log only.

- **apps/battle_team/lib/battle/view/battle_page.dart:279** — `AsyncSnapshot(:final Object error) => Center(child: Text('$error'))`.
  - Why: a missing map asset or a failed GPU init shows an exception dump, unlocalized, with no way back but killing the app.
  - Fix: a localized error view with Retry (rebuild `_ready`) and Switch battle (`BattleEntryCubit.choose`).

- **apps/battle_team/lib/battle/view/battle_view.dart:1151** — `_UnitLabels` draws `unit.unitType` raw over the selected unit and the target.
  - Why: players see `commander`, `soldier` in both locales; every other place uses `l10n.unitTypeName` or `unitLabel`.
  - Fix: `unitLabel(l10n, names, unit)` or `l10n.unitTypeName(unit.unitType)`.

- **apps/battle_team/lib/battle/cubit/battle_cubit.dart:1040** — `BattleCubit.close` closes `_repository`, which `battle_entry_page.dart:119` provides and also disposes.
  - Why: the repository is shared with six other cubits; closing it from one consumer inverts ownership and closes it twice (harmless today only because `BattleClient.close` returns early once stopped).
  - Fix: drop `_repository.close()` from the cubit; the `RepositoryProvider` that created it owns its lifetime.

- **apps/battle_team/lib/alerts/cubit/alerts_cubit.dart:6** — imports `battle/widgets/wait_format.dart` for `remainingOf`.
  - Why: business logic depends on a presentation file; moving or reshaping the widget helpers breaks a cubit.
  - Fix: move `remainingOf` to `battle/data` (or `clock/`) and import it from there in both the cubit and the widgets.

- **apps/battle_team/lib/battle/widgets/unit_card.dart:146** — `context.read<BattleCubit>().state` inside `build`.
  - Why: `read` does not subscribe; the waiting orders' target names go stale when the target leaves sight until something else rebuilds the card. Breaks the project rule that UI data comes from state the widget listens to.
  - Fix: `context.select<BattleCubit, Map<String, UnitView>>((c) => c.state.units)` or pass the target view in from the parent.

- **apps/battle_team/lib/shop/widgets/shop_panel.dart:49** — `usable` weapons are derived in `build` from the roster and the selected unit.
  - Why: rule data computed in the view is untested as a unit and duplicated when another panel needs it.
  - Fix: put the usable weapons of the selected unit type in `ShopState` (the cubit can take the selected type via a `select(String? unitType)` method).

- **apps/battle_team/lib/authentication/cubit/authentication_cubit.dart:50** — `logOut` takes an `onFailure` UI callback.
  - Why: the failure never reaches state, so it is untestable with `blocTest` and the widget owns error flow.
  - Fix: emit a `logOutFailure` field in `AuthenticationState` and show the snackbar from a `BlocListener`.

- **apps/battle_team/lib/battle/view/battle_view.dart:126** — `_BattleViewState` spans about 940 lines; `build` alone about 210; the file is 1,316 lines.
  - Why: hit testing, key handling, camera control, phone and wide layouts and the toolbar live in one state class; each change touches the god widget and its 2,295-line test file.
  - Fix: extract `_pick`/`_toSegment` into a `BattlePicker` class, the key maps into a `BattleKeys` helper, and `_compactOverlays`/`_wideOverlays` into their own widgets.

- **apps/battle_team/lib/battle/view/battle_view.dart:881** — the `BattleCubit` listener has no `listenWhen`.
  - Why: every hover emit and every 1 s tick runs `world.show` over all units (spread, `tick(0)`), `showAim` (rings rebuilt each second while aiming a move, since the AP reach grows) and the camera sync.
  - Fix: `listenWhen` on `revision`, `selectedId`, `targetId`, `pendingMove`, `aimOverlay`, `viewMode`, `weather`, `destroyed`.

- **apps/battle_team/lib/battle/world/scene_battle_world.dart:1** — ten files (7,545 lines) carry `coverage:ignore-file` because "flutter test has no GPU".
  - Why: `docs/goldens/README.md` shows flutter_scene frames render under `integration_test` with Xvfb; pure logic in these files (route choice, streaming budget) sits outside every gate.
  - Fix: run M7.14; meanwhile extract the GPU-free logic (chunk selection, glide routing) into tested classes and narrow the ignores.

## Suggestions

- **apps/battle_team/lib/main.dart:13** — a Flutter template "Hello World" `MainApp`, committed in f31a1fe, imports `package:flutter/material.dart` while the app uses `material_ui`. `flutter run` without `-t` launches it. Delete it.
- **apps/battle_team/lib/storage/cubit/storage_cubit.dart:55** — BattleCubit, StorageCubit, ShopCubit and BattleClockCubit each run their own 1 s `Timer.periodic`; countdowns can differ by a second between panels. Drive the recompute from one clock stream (`BattleClockCubit` or a repository tick).
- **apps/battle_team/lib/battle/cubit/battle_entry_cubit.dart:58** — `battle.warId!`: model `AccountBattle` as a sealed `JoinedBattle`/`OpenBattle` pair so a joinable battle always has its war.
- **apps/battle_team/lib/battle/view/battle_view.dart:274** — `widget.world.drawn[unitId]!`: fall back to `leaveFirstPerson()` as the `eye == null` branch does.
- **apps/battle_team/lib/battle/widgets/wait_format.dart:4** — `toStringAsFixed(1)` writes `1.5 h` in French; use `NumberFormat.decimalPattern(locale)`.
- **apps/battle_team/lib/shop/widgets/shop_panel.dart:95** — duplicates `orderNoticeText`; share one helper for `OrderNotice` and `PurchaseNotice`.
- **apps/battle_team/lib/battle/view/battle_view.dart:1293** — 42 hard-coded `Color(0x…)` in widgets outside the 3D world; the panel colour `0xCC1E2228` repeats. Move them to a `ThemeExtension`.
- **apps/battle_team/lib/battle/cubit/battle_state.dart:320** — `battleId` doc says "once the host said it has ended"; the cubit sets it at construction.
- **apps/battle_team/lib/app/view/app.dart:161** — `GoogleFonts.poppins()` fetches fonts at runtime; bundle them and set `GoogleFonts.config.allowRuntimeFetching = false`.
- **apps/battle_team/test/battle/view/battle_view_test.dart:73** — `_MockBattleCubit.state` re-implements the cubit's AP and action-bar derivation; give tests explicit states instead, and split the 2,295-line file by feature.

## Simplicity Assessment
- Lines that could be removed: about 20 (`lib/main.dart`, duplicate notice text), more once BattleView is split.
- Unnecessary abstractions: none found; the `BattleWorld` interface earns its keep (fake in tests).
- YAGNI violations: none significant.
- Complexity verdict: Minor tweaks needed (BattleView and BattleCubit size are the outliers).

## Testing Assessment
- New code with tests: yes for every cubit and repository; widgets are tested in grouped files.
- Test quality: meaningful (blocTest, mocktail, real-client FakeHost), with gaps on emit-after-close paths and a mock cubit that duplicates logic.
- State management test coverage: complete.
- UI component test coverage: partial (3D world files excluded by `coverage:ignore-file`).
