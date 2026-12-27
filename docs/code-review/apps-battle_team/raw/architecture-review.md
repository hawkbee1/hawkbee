# Architecture Review: apps/battle_team

Scope: `apps/battle_team/lib` (generated code excluded), `pubspec.yaml`, `analysis_options.yaml`. Packages under `packages/` were read to judge boundaries.

Stack: Flutter app in the hawkbee pub workspace; Cubit state management (`bloc`, `flutter_bloc`, `bloc_lint`); flutter_scene rendering; Appwrite through `appwrite_api_client`; battle host over WebSocket through `battle_client`. Layers as wired: entry points (`main_*.dart`) -> `bootstrap` (builds `AppwriteApiClient`) -> `App.fromApiClient` / `App.playtest` (build repositories) -> `MultiRepositoryProvider` -> cubits -> widgets.

## Layer Separation

Violations found: 2 (reverse imports), plus placement and leakage issues below.

- `apps/battle_team/lib/battle/data/battle_repository.dart:10-13` — repository imports presentation code: `battle/shots/shot_effect(s).dart` and `battle/sounds/sound_cue(s).dart`. `shot_effects.dart:6` in turn imports `battle/world/unit_armies.dart`, the rendering folder. The `shots` and `sounds` getters (lines 133-156) turn host messages into tracers, muzzle flashes and sound cues: drawing and audio concerns inside the repository.
- `apps/battle_team/lib/alerts/cubit/alerts_cubit.dart:6` — cubit imports `battle/widgets/wait_format.dart` for `remainingOf` (line 85). Business logic depends on the widgets folder.

Placement of `lib/<feature>/data/` (asked for judgement):

- The data clients themselves are packages (`appwrite_api_client`, `battle_client`), so no raw SDK or socket code lives in the app. The folders hold the repository layer: `AuthenticationRepository`, `BattleRepository`, `BattleRepositoryFactory`, `AppwriteBattleLocator`, `AppwriteBattleLogRepository`, `AppwriteNamesRepository`, `PlayerSettingsRepository`, `LiveBattleLog`.
- VGV puts the repository layer in `packages/` as plain Dart packages, and the project rule says packages live in hawkbee `packages/` as their own repos. `backend_status_repository` already follows it. The in-app repositories are therefore a deviation (Important, not a reverse import): their dependency direction is correct, but nothing stops a cubit or widget from reaching into their internals, and one of them (`BattleRepository`) already imports presentation code.
- Acceptable in the app: asset loaders over Flutter's `AssetBundle` (`map_assets.dart`, `unit_bodies.dart`, `order_checks.dart`, `fog/data/ground_sight_loader.dart`), app configuration (`battle_settings.dart`, `playtest_settings.dart`), and `key_bindings.dart` (Flutter `LogicalKeyboardKey`). They belong to the Flutter app and are not data clients. Naming them `data/` mixes them with repositories; a `loaders/` or `assets/` folder would read clearer.

Clean: all `authentication`, `names`, `battle_log`, `settings` repositories import only data packages and their own models; no widget imports `appwrite_api_client`; `bootstrap.dart` and `app.dart` are the only importers of `appwrite_api_client` outside `data/`.

## State Management Assessment

- BattleCubit (`battle/cubit/battle_cubit.dart`, 1042 lines): exposes `shots` and `sounds` repository streams through getters (296, 299); `battle_view.dart:168` and `sounds/sound_listener.dart:53` subscribe to them. Breaks the project rule that widgets take UI data from state, never from cubit getters. Transient events could be a `Stream` on a dedicated effect cubit, or a `BlocListener` on a counter/event list in state.
- BattleView (`battle/view/battle_view.dart`, 1316 lines): `_tap` (425-472), `_openMenu`, `_hover` and `_key` route orders from state: fire aims at enemies only (decision 247, line 451), a first-person move goes at once (444), a teammate's unit is selected on long press (decision 270), the HQ is selectable (468, decision 263). These are game rules in a widget. The widget should pass the pick result (`unitId`, `enemyId`, `ground`, `relicId`) to one cubit method that decides.
- BattlePage (`battle/view/battle_page.dart:158-194`): a `late final Future` in the widget State loads the map, bodies, pre-check, previewer, ground sight, models and builds the world, tracking progress in a `ValueNotifier`. Data loading and its progress belong in a cubit with a loading state; the page only renders it.
- StorageCubit (`storage/cubit/storage_cubit.dart:5`): imports `battle_cubit.dart` only for `OrderNotice` (189, 200), which lives in the `part` file `battle_state.dart:53`. Couples two cubits' libraries; `ShopCubit` and `ShareCubit` likely do the same through `order_sender.dart`. Move `OrderNotice` to a shared model file.
- open_battle_log (`battle/widgets/open_battle_log.dart:20-25`): a widget function builds `LiveBattleLog` from `BattleRepository.requestLog` and `BattleLogRepository`. `LiveBattleLog.read` pages the host's log and renames players from the second repository: inter-repository composition, done outside a cubit.
- BattleLogCubit takes a `read` closure instead of a repository: acceptable, keeps the cubit testable.
- AuthenticationCubit, SettingsCubit, NamesCubit, BattleEntryCubit, BattleLogsCubit, BackendStatusCubit, FogCubit, ClockCubit, ShopCubit, ShareCubit, AlertsCubit: created in `BlocProvider.create`, closed by the provider, repositories injected. Correct.
- Units by composition: no unit subclass, no HQ special type in the app; HQ is a `UnitView` with `isTeamOwned`. `HqCard` is a view of a unit. Clean. `battle_cubit.dart:221` picks the default selection by the literal `'commander'` type name (minor; a UnitType component would be closer to the rule).

## Dependency Direction

- Presentation -> data package: widgets import the whole `battle_client` barrel (`battle/widgets/move_panel.dart:1`, `weapon_panel.dart`, `side_panel.dart`, `shop_panel.dart`, `storage_panel.dart`, `share_dialog.dart`, `action_bar.dart`, ...) for pre-check result types (`MovePreview`, `PreCheckRefused`, `PreChecked`). `packages/battle_client/lib/battle_client.dart:11-33` exports the data adapters (`BattleClient`, `WebSocketTransport`, `AppwriteHostFinder`, `OllamaModel`) beside the domain rules (`OrderPreCheck`, `MovePreviewer`, `GroundSight`). The barrel makes no layer boundary: any widget can construct a socket client. Split the pre-check/sight domain into its own package (or a second library entry point such as `battle_client/pre_check.dart`) and import only that from cubits and widgets.
- Repository -> presentation: `battle_repository.dart` -> `battle/shots`, `battle/sounds` -> `battle/world` (see Layer Separation).
- Business logic -> presentation: `alerts_cubit.dart` -> `battle/widgets/wait_format.dart`.
- Repository builds its own data clients: `BattleRepository` constructs `BattleClient` (line 47) and `AppwriteHostFinder` (62) and defaults `WebSocketTransport`. `BattleRepositoryFactory` hides this; inject a `BattleClient` factory instead so bootstrap owns the data clients.
- No circular package dependencies: `battle_protocol` <- `battle_rules`/`battle_pathfinding` <- `battle_map`, `battle_client`, `battle_stats`; the app sits on top.

Clean: authentication, names, battle_log, settings, backend_status chains.

## Package Structure

The app adds no package. Observations on the app itself:

- `pubspec.yaml`: workspace member, version constraints on workspace packages (resolved locally by `resolution: workspace`; fine in a pub workspace). `analysis_options.yaml` includes `very_good_analysis` and `bloc_lint/recommended`; disables `public_member_api_docs` (acceptable for an app).
- Barrels: `alerts`, `clock`, `fog`, `settings`, `share`, `shop`, `storage`, `unit_stats` have none; `app.dart:10-11` imports `settings` internals directly.
- `lib/main.dart`: the Flutter template's Hello World (`MainApp`), added 2026-11-20, not wired to `bootstrap`. `flutter run` without `-t` starts it.
- `app/view/app.dart:17-18` reads `APPWRITE_ENDPOINT`/`APPWRITE_PROJECT_ID` again (also in `bootstrap.dart:14-15`), and the `App` factories build every repository and `SharedPreferencesAsync`. VGV wires repositories in the entry point/bootstrap and passes them to `App`.
- `packages/settings_repository` exists (dart_code_3D) while Battle Team keeps `PlayerSettingsRepository` in-app: no conflict, but the name invites confusion if BT settings move to a package.

## Verdict

Fix 2 Critical reverse imports (repository -> shots/sounds/world, cubit -> widgets) before merging further work on these files; then address the 7 Important findings, chiefly moving the repository layer to packages and taking rules and loading out of BattleView/BattlePage.
