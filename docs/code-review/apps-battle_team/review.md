# Code Review — apps/battle_team

83 findings · 🔴 2 critical · 🟡 50 important · 🔵 31 suggestions
Across 52 files. Agents: vgv-review-agent, architecture-review-agent, test-quality-review-agent, code-simplicity-review-agent, flutter-reviewer (companion). 0 dropped; 93 agent findings merged to 83. flutter-reviewer graded its own findings and quoted the lines, so its grades are kept and its quotes were checked like the others (none is marked unverified). flutter-reviewer notes: "Depth went to battle, authentication, shop, battle_log, settings, share and storage. `lib/battle/world/`, `lib/battle/sounds/`, `lib/fog/model/`, `lib/unit_stats/`, `lib/names/data/`, `battle_locator.dart` and layered architecture, theming and l10n are outside the loaded standards (bloc, testing, static-security, accessibility) or were not reviewed in depth. Accessibility findings assume WCAG 2.2 AA on Android, iOS and Web."

Review scope: the whole app (lib, test, android manifest) on main at 7f69ee4; generated code excluded.

## Findings Index

| ID | Severity | Rule | Location | Finding |
|----|----------|------|----------|---------|
| FINDING-01 | 🔴 Critical | `architecture/layer-violation` | `apps/battle_team/lib/alerts/cubit/alerts_cubit.dart:6` | Stop AlertsCubit importing a widgets file |
| FINDING-02 | 🔴 Critical | `architecture/layer-violation` | `apps/battle_team/lib/battle/data/battle_repository.dart:10-13` | Remove presentation imports from BattleRepository |
| FINDING-03 | 🟡 Important | `flutter/static-security` | `apps/battle_team/android/app/src/main/AndroidManifest.xml:4` | Turn off Android backup of the session |
| FINDING-04 | 🟡 Important | `flutter/bloc` | `apps/battle_team/lib/alerts/cubit/alerts_cubit.dart:46` | Emit alerts from a handler, not a stream callback |
| FINDING-05 | 🟡 Important | `flutter/bloc` | `apps/battle_team/lib/authentication/cubit/authentication_cubit.dart:29` | Emit authentication status from a handler, not a stream callback |
| FINDING-06 | 🟡 Important | `vgv/error-in-state` | `apps/battle_team/lib/authentication/cubit/authentication_cubit.dart:50` | Report log-out failures through AuthenticationState |
| FINDING-07 | 🟡 Important | `architecture/repository-layer-placement` | `apps/battle_team/lib/authentication/data/authentication_repository.dart` | Move in-app repositories into packages |
| FINDING-08 | 🟡 Important | `flutter/static-security` | `apps/battle_team/lib/authentication/view/sign_in_page.dart:75` | Validate credentials in form state with length limits |
| FINDING-09 | 🟡 Important | `flutter/bloc` | `apps/battle_team/lib/battle/cubit/battle_cubit.dart:99` | Emit battle updates from handlers, not timers and stream callbacks |
| FINDING-10 | 🟡 Important | `architecture/ui-data-from-state` | `apps/battle_team/lib/battle/cubit/battle_cubit.dart:296` | Stop exposing shot and sound streams through cubit getters |
| FINDING-11 | 🟡 Important | `vgv/resource-ownership` | `apps/battle_team/lib/battle/cubit/battle_cubit.dart:1040` | Let the provider alone close the battle repository |
| FINDING-12 | 🟡 Important | `vgv/emit-after-close` | `apps/battle_team/lib/battle/cubit/battle_entry_cubit.dart:71` | Guard BattleEntryCubit emits after the battle lookup |
| FINDING-13 | 🟡 Important | `architecture/repository-constructor-injection` | `apps/battle_team/lib/battle/data/battle_repository.dart:47` | Inject BattleClient instead of building it in BattleRepository |
| FINDING-14 | 🟡 Important | `vgv/unlocalized-error-text` | `apps/battle_team/lib/battle/data/battle_repository.dart:163` | Map the host stop reason to a localized message |
| FINDING-15 | 🟡 Important | `vgv/unlocalized-error-text` | `apps/battle_team/lib/battle/data/order_sender.dart:27` | Stop passing exception text off as a refusal code |
| FINDING-16 | 🟡 Important | `flutter/static-security` | `apps/battle_team/lib/battle/data/playtest_settings.dart:23` | Stop compiling the playtest password into the binary |
| FINDING-17 | 🟡 Important | `tests/missing-test-file` | `apps/battle_team/lib/battle/trust_host_io.dart` | Test the trustHost certificate check and the bootstrap failure |
| FINDING-18 | 🟡 Important | `architecture/business-logic-in-ui` | `apps/battle_team/lib/battle/view/battle_page.dart:158` | Move asset loading out of BattlePage's State |
| FINDING-19 | 🟡 Important | `vgv/unlocalized-error-text` | `apps/battle_team/lib/battle/view/battle_page.dart:279` | Replace the raw load error on the battle page with a retry view |
| FINDING-20 | 🟡 Important | `vgv/god-widget` | `apps/battle_team/lib/battle/view/battle_view.dart:126` | Split the 1,316-line BattleView state class |
| FINDING-21 | 🟡 Important | `architecture/business-logic-in-ui` | `apps/battle_team/lib/battle/view/battle_view.dart:451` | Move order-routing rules from BattleView into BattleCubit |
| FINDING-22 | 🟡 Important | `vgv/avoidable-rebuild` | `apps/battle_team/lib/battle/view/battle_view.dart:881` | Add listenWhen to the battle world listener |
| FINDING-23 | 🟡 Important | `flutter/accessibility` | `apps/battle_team/lib/battle/view/battle_view.dart:940` | Give keyboard users a way to pick targets |
| FINDING-24 | 🟡 Important | `flutter/accessibility` | `apps/battle_team/lib/battle/view/battle_view.dart:1084` | Announce connection and battle-end status changes |
| FINDING-25 | 🟡 Important | `vgv/unlocalized-ui-text` | `apps/battle_team/lib/battle/view/battle_view.dart:1151` | Localize the unit labels drawn over the map |
| FINDING-26 | 🟡 Important | `flutter/accessibility` | `apps/battle_team/lib/battle/view/battle_view.dart:1158` | Mark the target label by more than colour |
| FINDING-27 | 🟡 Important | `flutter/accessibility` | `apps/battle_team/lib/battle/widgets/active_unit_display.dart:98` | Make the unit display header focusable and 48 dp tall |
| FINDING-28 | 🟡 Important | `simplicity/duplicate-widget-code` | `apps/battle_team/lib/battle/widgets/active_unit_display.dart:202` | Extract shared HP/AP meters used in three places |
| FINDING-29 | 🟡 Important | `simplicity/parallel-unit-paths` | `apps/battle_team/lib/battle/widgets/hq_card.dart:18` | Merge HqCard into one unit card pipeline |
| FINDING-30 | 🟡 Important | `architecture/dependency-direction` | `apps/battle_team/lib/battle/widgets/move_panel.dart:1` | Split battle_client's pre-check domain from its data adapters |
| FINDING-31 | 🟡 Important | `architecture/inter-repository-composition` | `apps/battle_team/lib/battle/widgets/open_battle_log.dart:23` | Compose the live battle log in a cubit, not a widget |
| FINDING-32 | 🟡 Important | `flutter/accessibility` | `apps/battle_team/lib/battle/widgets/side_panel.dart:261` | Expose selection state to screen readers |
| FINDING-33 | 🟡 Important | `flutter/accessibility` | `apps/battle_team/lib/battle/widgets/unit_card.dart:94` | Announce the host's answers to orders |
| FINDING-34 | 🟡 Important | `vgv/read-in-build` | `apps/battle_team/lib/battle/widgets/unit_card.dart:146` | Watch the battle state in the waiting-orders card |
| FINDING-35 | 🟡 Important | `tests/missing-unit-test` | `apps/battle_team/lib/battle/widgets/wait_format.dart:3` | Add direct tests for the wait_format functions |
| FINDING-36 | 🟡 Important | `vgv/coverage-exclusion` | `apps/battle_team/lib/battle/world/scene_battle_world.dart:1` | Narrow the coverage ignores on the 3D world files |
| FINDING-37 | 🟡 Important | `vgv/emit-after-close` | `apps/battle_team/lib/battle_log/cubit/battle_log_cubit.dart:31` | Guard battle log cubit emits after the Appwrite read |
| FINDING-38 | 🟡 Important | `flutter/static-security` | `apps/battle_team/lib/share/widgets/share_dialog.dart:91` | Validate the share amount in state |
| FINDING-39 | 🟡 Important | `flutter/bloc` | `apps/battle_team/lib/shop/cubit/shop_cubit.dart:53` | Emit shop updates from handlers, not timers and stream callbacks |
| FINDING-40 | 🟡 Important | `vgv/logic-in-ui` | `apps/battle_team/lib/shop/widgets/shop_panel.dart:49` | Compute the usable weapons in ShopCubit state |
| FINDING-41 | 🟡 Important | `flutter/testing` | `apps/battle_team/test/authentication/view/sign_in_page_test.dart:40` | Use tester.l10n in the sign-in page tests |
| FINDING-42 | 🟡 Important | `tests/cubit-test-not-bloctest` | `apps/battle_team/test/battle/cubit/battle_cubit_fire_test.dart:70` | Convert battle cubit tests to blocTest |
| FINDING-43 | 🟡 Important | `flutter/bloc` | `apps/battle_team/test/battle/cubit/battle_cubit_test.dart:68` | Build a fresh cubit in each blocTest |
| FINDING-44 | 🟡 Important | `tests/hardcoded-ui-strings` | `apps/battle_team/test/battle/view/battle_view_test.dart:806` | Use tester.l10n instead of English literals in battle view finders |
| FINDING-45 | 🟡 Important | `flutter/testing` | `apps/battle_team/test/battle_log/cubit/battle_log_cubits_test.dart:12` | Move top-level setUp into the file's group |
| FINDING-46 | 🟡 Important | `tests/real-time-wait` | `apps/battle_team/test/clock/cubit/battle_clock_cubit_test.dart:81` | Replace 1.1 s real-time waits with fake time |
| FINDING-47 | 🟡 Important | `flutter/testing` | `apps/battle_team/test/helpers/mocks.dart:23` | Declare mocks private in each test file |
| FINDING-48 | 🟡 Important | `tests/cubit-test-not-bloctest` | `apps/battle_team/test/shop/cubit/shop_cubit_test.dart:76` | Convert shop, alerts and fog cubit tests to blocTest |
| FINDING-49 | 🟡 Important | `flutter/testing` | `apps/battle_team/test/shop/widgets/shop_panel_test.dart:76` | Mock the cubits in widget tests |
| FINDING-50 | 🟡 Important | `flutter/testing` | `apps/battle_team/test/shop/widgets/shop_panel_test.dart:94` | Extend pumpApp with providers and use it everywhere |
| FINDING-51 | 🟡 Important | `tests/hardcoded-ui-strings` | `apps/battle_team/test/shop/widgets/shop_panel_test.dart:136` | Use tester.l10n in storage and shop panel tests |
| FINDING-52 | 🟡 Important | `tests/cubit-test-not-bloctest` | `apps/battle_team/test/storage/cubit/storage_cubit_test.dart:94` | Convert storage cubit tests to blocTest |
| FINDING-53 | 🔵 Suggestion | `architecture/barrel-files` | `apps/battle_team/lib/app/view/app.dart:11` | Add barrel files to features that lack them |
| FINDING-54 | 🔵 Suggestion | `architecture/bootstrap-wiring` | `apps/battle_team/lib/app/view/app.dart:17` | Wire repositories in bootstrap rather than App factories |
| FINDING-55 | 🔵 Suggestion | `vgv/runtime-font-fetch` | `apps/battle_team/lib/app/view/app.dart:161` | Bundle Poppins instead of fetching it at runtime |
| FINDING-56 | 🔵 Suggestion | `flutter/bloc` | `apps/battle_team/lib/authentication/cubit/authentication_form_cubit.dart:57` | Report caught failures with addError |
| FINDING-57 | 🔵 Suggestion | `flutter/accessibility` | `apps/battle_team/lib/authentication/widgets/authentication_submit.dart:38` | Label the submit button while it shows a spinner |
| FINDING-58 | 🔵 Suggestion | `flutter/bloc` | `apps/battle_team/lib/battle/cubit/battle_cubit.dart:58` | Split BattleCubit by concern |
| FINDING-59 | 🔵 Suggestion | `vgv/unsafe-force-unwrap` | `apps/battle_team/lib/battle/cubit/battle_entry_cubit.dart:58` | Model joinable battles so warId needs no bang |
| FINDING-60 | 🔵 Suggestion | `vgv/stale-doc` | `apps/battle_team/lib/battle/cubit/battle_state.dart:320` | Fix the battleId doc comment |
| FINDING-61 | 🔵 Suggestion | `simplicity/parallel-entry-path` | `apps/battle_team/lib/battle/data/battle_locator.dart:78` | Confirm the playtest flavor is still used or remove it |
| FINDING-62 | 🔵 Suggestion | `simplicity/needless-factory` | `apps/battle_team/lib/battle/data/battle_repository_factory.dart:11` | Replace BattleRepositoryFactory with a closure or settings |
| FINDING-63 | 🔵 Suggestion | `flutter/static-security` | `apps/battle_team/lib/battle/trust_host_io.dart:18` | Restrict the certificate bypass to local hosts in debug |
| FINDING-64 | 🔵 Suggestion | `vgv/unsafe-force-unwrap` | `apps/battle_team/lib/battle/view/battle_view.dart:274` | Fall back to the overview when the unit is not drawn |
| FINDING-65 | 🔵 Suggestion | `vgv/hardcoded-style` | `apps/battle_team/lib/battle/view/battle_view.dart:1293` | Move panel colours into a ThemeExtension |
| FINDING-66 | 🔵 Suggestion | `flutter/accessibility` | `apps/battle_team/lib/battle/widgets/relic_pots.dart:89` | Let the relic pot AP text scale |
| FINDING-67 | 🔵 Suggestion | `vgv/locale-number-format` | `apps/battle_team/lib/battle/widgets/wait_format.dart:4` | Format waits with the locale's decimal separator |
| FINDING-68 | 🔵 Suggestion | `simplicity/single-implementation-interface` | `apps/battle_team/lib/battle/world/near_drawing.dart:15` | Inline NearUnitDrawing into its only implementation |
| FINDING-69 | 🔵 Suggestion | `flutter/static-security` | `apps/battle_team/lib/battle_log/data/battle_log_repository.dart:93` | Enforce section ownership on the server |
| FINDING-70 | 🔵 Suggestion | `flutter/accessibility` | `apps/battle_team/lib/battle_log/view/battle_log_page.dart:248` | Give the log filter field a persistent label |
| FINDING-71 | 🔵 Suggestion | `flutter/accessibility` | `apps/battle_team/lib/battle_log/widgets/log_line_view.dart:40` | Give sortable column headers a button role and sort label |
| FINDING-72 | 🔵 Suggestion | `tests/missing-test-file` | `apps/battle_team/lib/fog/data/ground_sight_loader.dart:16` | Test sendOrder and loadGroundSight failure paths directly |
| FINDING-73 | 🔵 Suggestion | `vgv/dead-code` | `apps/battle_team/lib/main.dart:13` | Delete the template Hello World main.dart |
| FINDING-74 | 🔵 Suggestion | `flutter/accessibility` | `apps/battle_team/lib/settings/view/settings_page.dart:64` | Label the top-down angle slider and add steppers |
| FINDING-75 | 🔵 Suggestion | `flutter/accessibility` | `apps/battle_team/lib/share/widgets/share_dialog.dart:159` | Name the unit on each share Send button |
| FINDING-76 | 🔵 Suggestion | `vgv/duplicated-code` | `apps/battle_team/lib/shop/widgets/shop_panel.dart:95` | Share one notice-text helper between orders and purchases |
| FINDING-77 | 🔵 Suggestion | `architecture/shared-model-placement` | `apps/battle_team/lib/storage/cubit/storage_cubit.dart:5` | Move OrderNotice out of BattleCubit's part file |
| FINDING-78 | 🔵 Suggestion | `vgv/duplicated-timer` | `apps/battle_team/lib/storage/cubit/storage_cubit.dart:55` | Drive per-second recomputes from one clock |
| FINDING-79 | 🔵 Suggestion | `flutter/testing` | `apps/battle_team/test/authentication/cubit/authentication_cubit_test.dart:28` | Drop ticket IDs from test descriptions and group by method |
| FINDING-80 | 🔵 Suggestion | `flutter/testing` | `apps/battle_team/test/authentication/cubit/authentication_cubit_test.dart:101` | Rename the state equality test to match its assertion |
| FINDING-81 | 🔵 Suggestion | `tests/late-teardown-hazard` | `apps/battle_team/test/battle/cubit/battle_cubit_fire_test.dart:79` | Guard tearDown close of the late cubit |
| FINDING-82 | 🔵 Suggestion | `vgv/test-duplicates-implementation` | `apps/battle_team/test/battle/view/battle_view_test.dart:73` | Stop re-deriving cubit state in the mock battle cubit |
| FINDING-83 | 🔵 Suggestion | `flutter/testing` | `apps/battle_team/test/helpers/real_cubit.dart:45` | Return the repository with the cubit instead of a global Expando |

## Critical

### FINDING-01 · `architecture/layer-violation` · `apps/battle_team/lib/alerts/cubit/alerts_cubit.dart:6`
Stop AlertsCubit importing a widgets file.
- **Why**: The cubit depends on the presentation folder for `remainingOf` (line 85), which reverses the dependency direction; changing the widget helpers can break business logic.
- **Fix**: Move `remainingOf` to a shared non-UI file (battle/model or a clock/time helper) and import it from the cubit and the widgets.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md) · vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-02 · `architecture/layer-violation` · `apps/battle_team/lib/battle/data/battle_repository.dart:10-13`
Remove presentation imports from BattleRepository.
- **Why**: The repository builds tracers and sound cues (`shots` and `sounds` getters, lines 133-156) from presentation code, and shot_effects.dart:6 pulls in battle/world/unit_armies.dart, so the data layer depends on the rendering folder.
- **Fix**: Make the repository expose raw host messages or a typed domain stream, and move the ShotEffects and SoundCues mapping into a cubit or the presentation layer.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)


## Important

### FINDING-03 · `flutter/static-security` · `apps/battle_team/android/app/src/main/AndroidManifest.xml:4`
Turn off Android backup of the session.
- **Why**: `<application` has no `android:allowBackup="false"`; the Appwrite SDK keeps the session cookie in the app documents directory (authentication_repository.dart:25), so `adb backup` can extract a live session.
- **Fix**: Add `android:allowBackup="false"` plus `android:fullBackupContent="false"` or data-extraction rules.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-04 · `flutter/bloc` · `apps/battle_team/lib/alerts/cubit/alerts_cubit.dart:46`
Emit alerts from a handler, not a stream callback.
- **Why**: AlertsCubit emits from a subscription callback; storage_cubit.dart:54-55, fog_cubit.dart:46, battle_clock_cubit.dart:28-29 and share_cubit.dart:48 do the same.
- **Fix**: Convert each to an event-driven subscription with `emit.forEach` / `emit.onEach`, or one shared ticker event.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-05 · `flutter/bloc` · `apps/battle_team/lib/authentication/cubit/authentication_cubit.dart:29`
Emit authentication status from a handler, not a stream callback.
- **Why**: The cubit emits from the `repository.status` subscription callback (line 30), outside any handler.
- **Fix**: Use an `AuthenticationSubscriptionRequested` event whose handler does `await emit.forEach(repository.status, onData: ...)`.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-06 · `vgv/error-in-state` · `apps/battle_team/lib/authentication/cubit/authentication_cubit.dart:50`
Report log-out failures through AuthenticationState.
- **Why**: The failure goes to a UI callback instead of state, so blocTest cannot check it and LogOutButton owns the error flow.
- **Fix**: Emit a log-out failure in AuthenticationState and show the snackbar from a BlocListener.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md) · flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-07 · `architecture/repository-layer-placement` · `apps/battle_team/lib/authentication/data/authentication_repository.dart`
Move in-app repositories into packages.
- **Why**: AuthenticationRepository, BattleRepository, AppwriteBattleLocator, AppwriteBattleLogRepository, AppwriteNamesRepository, PlayerSettingsRepository and LiveBattleLog live in lib/<feature>/data, not packages/ as VGV and the project rule require (backend_status_repository already does); nothing keeps UI code out of them.
- **Fix**: Extract each repository into its own pure-Dart hawkbee1/<name>_repository package (submodule); keep only the AssetBundle loaders and configuration classes in the app.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-08 · `flutter/static-security` · `apps/battle_team/lib/authentication/view/sign_in_page.dart:75`
Validate credentials in form state with length limits.
- **Why**: Credentials are checked only by TextFormField validators and raw controller text goes to the cubit and API, with no length cap (credential_validators.dart:41 is a regex only); sign_up_page.dart:67-69 is the same.
- **Fix**: Add Email/Password/Name FormzInputs with length limits (email ≤ 254) to AuthenticationFormState via onChanged; gate submit on `state.isValid`.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-09 · `flutter/bloc` · `apps/battle_team/lib/battle/cubit/battle_cubit.dart:99`
Emit battle updates from handlers, not timers and stream callbacks.
- **Why**: The 1 s Timer.periodic and the `listen(...)` callbacks at lines 101-108 call `emit` outside any handler.
- **Fix**: Use a `BattleStarted` handler with `emit.forEach` / `emit.onEach` for the repository streams and a ticker event.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-10 · `architecture/ui-data-from-state` · `apps/battle_team/lib/battle/cubit/battle_cubit.dart:296`
Stop exposing shot and sound streams through cubit getters.
- **Why**: battle_view.dart:168 and sounds/sound_listener.dart:53 subscribe to `cubit.shots` and `cubit.sounds`, which breaks the project rule that widgets take UI data from state and passes repository streams straight to the UI.
- **Fix**: Emit the transient effects through state (an effects list with a sequence number) or a dedicated effects cubit, consumed with BlocListener.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-11 · `vgv/resource-ownership` · `apps/battle_team/lib/battle/cubit/battle_cubit.dart:1040`
Let the provider alone close the battle repository.
- **Why**: The repository is injected and shared with six cubits, and battle_entry_page.dart:119 disposes it too, so it gets closed twice by an owner and a non-owner.
- **Fix**: Remove `_repository.close()` from BattleCubit.close and leave disposal to the RepositoryProvider.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-12 · `vgv/emit-after-close` · `apps/battle_team/lib/battle/cubit/battle_entry_cubit.dart:71`
Guard BattleEntryCubit emits after the battle lookup.
- **Why**: The lookup screen has a log-out button (battle_entry_page.dart:219); logging out closes the cubit, so the pending emit throws StateError (bloc_base.dart:99).
- **Fix**: Add `if (isClosed) return;` after `await _locator.locate(...)` and after `await _locator.join(...)`.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-13 · `architecture/repository-constructor-injection` · `apps/battle_team/lib/battle/data/battle_repository.dart:47`
Inject BattleClient instead of building it in BattleRepository.
- **Why**: The repository builds BattleClient, AppwriteHostFinder (line 62) and a default WebSocketTransport itself, so bootstrap does not own the wiring and tests must replace the client internals.
- **Fix**: Pass a BattleClient, or a factory for one, from bootstrap through BattleRepositoryFactory into the BattleRepository constructor.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-14 · `vgv/unlocalized-error-text` · `apps/battle_team/lib/battle/data/battle_repository.dart:163`
Map the host stop reason to a localized message.
- **Why**: BattleState.problem shows a protocol `toString()` such as `Goodbye(GoodbyeReason.battleEnded)` in the header and phone menu (battle_view.dart:1089), in both locales.
- **Fix**: Expose a StopReason enum from the repository and render it through an en/fr ARB select with a generic fallback.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md) · flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-15 · `vgv/unlocalized-error-text` · `apps/battle_team/lib/battle/data/order_sender.dart:27`
Stop passing exception text off as a refusal code.
- **Why**: The `other{{code}}` fallback of battleRefusal prints texts such as `ClientStoppedException(null)` to the player in the order, shop, storage and share notices.
- **Fix**: Return a fixed code such as `not_sent` with en/fr ARB entries, and keep the error in the severe log only.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md) · flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-16 · `flutter/static-security` · `apps/battle_team/lib/battle/data/playtest_settings.dart:23`
Stop compiling the playtest password into the binary.
- **Why**: An account password is baked into the playtest build through --dart-define; it is a throwaway local account the tool regenerates, which is why this is not Critical.
- **Fix**: Have tool/playtest.dart hand over a short-lived session or token instead, and never distribute playtest-flavor builds.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-17 · `tests/missing-test-file` · `apps/battle_team/lib/battle/trust_host_io.dart`
Test the trustHost certificate check and the bootstrap failure.
- **Why**: The `certificateHost == host` check is the only guard on accepting self-signed certificates, and neither trust_host_io.dart nor bootstrap.dart (StateError at line 19) loads in a test run.
- **Fix**: Test that the HttpOverrides callback accepts only [host] (reset the global in tearDown) and that bootstrap throws StateError without the defines.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-18 · `architecture/business-logic-in-ui` · `apps/battle_team/lib/battle/view/battle_page.dart:158`
Move asset loading out of BattlePage's State.
- **Why**: The widget State loads map, bodies, pre-check, previewer, ground sight and models, builds the world and tracks progress in a ValueNotifier: async orchestration outside any cubit.
- **Fix**: Create a BattleLoadCubit whose state holds progress, loaded data and error; the page renders it, then provides the battle cubits.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-19 · `vgv/unlocalized-error-text` · `apps/battle_team/lib/battle/view/battle_page.dart:279`
Replace the raw load error on the battle page with a retry view.
- **Why**: When a map, shader or the GPU fails to load, the player sees an unlocalized exception dump with no retry and no way back.
- **Fix**: Log the error, then show a localized message with Retry (rebuild `_ready`) and Switch battle actions.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md) · flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-20 · `vgv/god-widget` · `apps/battle_team/lib/battle/view/battle_view.dart:126`
Split the 1,316-line BattleView state class.
- **Why**: Picking, keys, cameras, two layouts and the toolbar sit in one state class of about 940 lines with a 210-line build; its test file has 2,295 lines.
- **Fix**: Extract the picker (_pick, _toSegment), key handling, and the compact and wide overlays (_Header, _Toolbar) into their own files.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md) · code-simplicity-review-agent · [details](raw/code-simplicity-review.md)

### FINDING-21 · `architecture/business-logic-in-ui` · `apps/battle_team/lib/battle/view/battle_view.dart:451`
Move order-routing rules from BattleView into BattleCubit.
- **Why**: _tap, _openMenu and _hover (lines 390-530) apply game rules in the widget: fire at enemies only (decision 247), first-person move at once, long press selects a teammate unit (decision 270), HQ selectable.
- **Fix**: Pass the pick result (unitId, enemyId, ground, relicId) to one cubit method such as `tap(hit)` / `longPress(hit)`; keep only the raycast in the view.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-22 · `vgv/avoidable-rebuild` · `apps/battle_team/lib/battle/view/battle_view.dart:881`
Add listenWhen to the battle world listener.
- **Why**: Every hover emit and every 1 s tick runs world.show over all units and syncs the camera; while a move is aimed, showAim rebuilds the rings each second.
- **Fix**: Filter on revision, selectedId, targetId, pendingMove, aimOverlay, viewMode, weather and destroyed.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-23 · `flutter/accessibility` · `apps/battle_team/lib/battle/view/battle_view.dart:940`
Give keyboard users a way to pick targets.
- **Why**: WCAG 2.1.1 (A): aiming at an enemy, a relic or a move destination, and opening the place menu, work only with a pointer; keys pan and zoom but pick nothing.
- **Fix**: Add a keyboard path, such as a list of visible targets and relics in the aim banner calling `cubit.aimAt(...)`, or a key-driven cursor with Enter.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-24 · `flutter/accessibility` · `apps/battle_team/lib/battle/view/battle_view.dart:1084`
Announce connection and battle-end status changes.
- **Why**: WCAG 4.1.3 (AA): connection lost, stopped and battle ended change silently for screen readers.
- **Fix**: Wrap the status text in `Semantics(liveRegion: true, ...)`.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-25 · `vgv/unlocalized-ui-text` · `apps/battle_team/lib/battle/view/battle_view.dart:1151`
Localize the unit labels drawn over the map.
- **Why**: Players read `commander` or `soldier` raw in both locales, while every other place uses unitTypeName or unitLabel.
- **Fix**: Use `unitLabel(l10n, names, unit)` or `l10n.unitTypeName(unit.unitType)`.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-26 · `flutter/accessibility` · `apps/battle_team/lib/battle/view/battle_view.dart:1158`
Mark the target label by more than colour.
- **Why**: WCAG 1.4.1 (A): the target and selected unit labels differ only by orange versus white.
- **Fix**: Add a localized "target" prefix or a target icon to the target label.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-27 · `flutter/accessibility` · `apps/battle_team/lib/battle/widgets/active_unit_display.dart:98`
Make the unit display header focusable and 48 dp tall.
- **Why**: WCAG 2.1.1 (A) and 2.5.8 (AA): the collapse/expand header uses a GestureDetector that keyboard and switch access cannot focus, with a hit area of about 20 dp.
- **Fix**: Use an InkWell with `BoxConstraints(minHeight: 48)` inside the existing Semantics label.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-28 · `simplicity/duplicate-widget-code` · `apps/battle_team/lib/battle/widgets/active_unit_display.dart:202`
Extract shared HP/AP meters used in three places.
- **Why**: The same HP and AP UnitMeter blocks (colours 0xFF9CBC7E and 0xFF82AEE8, AP formatting) appear in active_unit_display.dart:202, hq_card.dart:46 and unit_card.dart:74.
- **Fix**: Add one `UnitVitals(unit, ap)` widget and use it in all three.
- **Reported by**: code-simplicity-review-agent · [details](raw/code-simplicity-review.md)

### FINDING-29 · `simplicity/parallel-unit-paths` · `apps/battle_team/lib/battle/widgets/hq_card.dart:18`
Merge HqCard into one unit card pipeline.
- **Why**: HqCard repeats UnitCard's HP/AP meters (unit_card.dart:74-90) for one unit category, against the one-pipeline rule; selected_unit_panel.dart:57 picks it by `sectionId == null`.
- **Fix**: Render the HQ through UnitCard with optional parts (name, sight, weapon) driven by unit components.
- **Reported by**: code-simplicity-review-agent · [details](raw/code-simplicity-review.md)

### FINDING-30 · `architecture/dependency-direction` · `apps/battle_team/lib/battle/widgets/move_panel.dart:1`
Split battle_client's pre-check domain from its data adapters.
- **Why**: About 15 widgets import the battle_client barrel only for pre-check types, but packages/battle_client/lib/battle_client.dart:11-33 also exports BattleClient, WebSocketTransport, AppwriteHostFinder and OllamaModel, so presentation imports a data package.
- **Fix**: Move OrderPreCheck, MovePreviewer and GroundSight into their own package or library (e.g. battle_client/pre_check.dart) and import only that from cubits and widgets.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-31 · `architecture/inter-repository-composition` · `apps/battle_team/lib/battle/widgets/open_battle_log.dart:23`
Compose the live battle log in a cubit, not a widget.
- **Why**: A widget function builds LiveBattleLog, which pages the host log through BattleRepository and renames players through BattleLogRepository: two repositories combined outside business logic.
- **Fix**: Give BattleLogCubit (or a live-log cubit) both repositories, move LiveBattleLog's paging and naming into it, and leave the widget to push the page.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-32 · `flutter/accessibility` · `apps/battle_team/lib/battle/widgets/side_panel.dart:261`
Expose selection state to screen readers.
- **Why**: WCAG 4.1.2 (A): selection shows only by font weight and is not announced; the same at line 308 and storage_panel.dart:170.
- **Fix**: Wrap the buttons in `Semantics(selected: selected, ...)` and add a check icon.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-33 · `flutter/accessibility` · `apps/battle_team/lib/battle/widgets/unit_card.dart:94`
Announce the host's answers to orders.
- **Why**: WCAG 4.1.3 (AA): order answers appear silently; the same in phone_order_status.dart:37, shop_panel.dart:95, storage_panel.dart:105, share_dialog.dart:115, authentication_submit.dart:30 and battle_entry_page.dart:261 (alert_banners.dart:40 does it right).
- **Fix**: Use `Semantics(liveRegion: true, child: Text(line))`, or `SemanticsService.sendAnnouncement` in a BlocListener on `notice`.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-34 · `vgv/read-in-build` · `apps/battle_team/lib/battle/widgets/unit_card.dart:146`
Watch the battle state in the waiting-orders card.
- **Why**: `context.read` in build does not subscribe, so target names go stale, against the rule that UI data comes from listened state.
- **Fix**: Use `context.select` on `state.units`, or pass the target views in from the parent.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-35 · `tests/missing-unit-test` · `apps/battle_team/lib/battle/widgets/wait_format.dart:3`
Add direct tests for the wait_format functions.
- **Why**: formatWait, formatAp and remainingOf have boundaries (59 s/60 s/1 h, whole AP, past time, null now) reached only through widget tests.
- **Fix**: Add test/battle/widgets/wait_format_test.dart covering each branch and boundary.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-36 · `vgv/coverage-exclusion` · `apps/battle_team/lib/battle/world/scene_battle_world.dart:1`
Narrow the coverage ignores on the 3D world files.
- **Why**: Nine or ten world files (2,500 to 7,500 lines by the two counts) skip coverage on a "needs a GPU" claim that docs/goldens/README.md disproves (flutter_scene renders under Xvfb), so their GPU-free logic goes untested.
- **Fix**: Extract the GPU-free logic into tested classes, and add an integration_test harness (sessions G1/G2, M7.14) for the rest.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md) · test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-37 · `vgv/emit-after-close` · `apps/battle_team/lib/battle_log/cubit/battle_log_cubit.dart:31`
Guard battle log cubit emits after the Appwrite read.
- **Why**: Leaving the log page while bt_battle_log runs closes the cubit, so the emit throws StateError; BattleLogsCubit does the same at battle_logs_cubit.dart:26.
- **Fix**: Check `isClosed` after the await in BattleLogCubit.load and BattleLogsCubit.load before emitting.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-38 · `flutter/static-security` · `apps/battle_team/lib/share/widgets/share_dialog.dart:91`
Validate the share amount in state.
- **Why**: The money amount is parsed in the widget from raw controller text with no range or length check; an overflowing input silently becomes 0.
- **Fix**: Add an Amount FormzInput (positive, ≤ section money, max digits) to ShareState via onChanged and enable Send only when valid.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-39 · `flutter/bloc` · `apps/battle_team/lib/shop/cubit/shop_cubit.dart:53`
Emit shop updates from handlers, not timers and stream callbacks.
- **Why**: The snapshots subscription and the Timer.periodic at lines 54-56 emit outside any handler.
- **Fix**: Use a subscription event handled with `emit.forEach`, and a tick event.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-40 · `vgv/logic-in-ui` · `apps/battle_team/lib/shop/widgets/shop_panel.dart:49`
Compute the usable weapons in ShopCubit state.
- **Why**: The view derives which roster weapons the unit may use, so no cubit test covers that rule.
- **Fix**: Give ShopCubit the selected unit type and put the usable weapons in ShopState.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-41 · `flutter/testing` · `apps/battle_team/test/authentication/view/sign_in_page_test.dart:40`
Use tester.l10n in the sign-in page tests.
- **Why**: UI copy is hard-coded here and at lines 52 and 80 (and battle_view_test.dart:353), so copy edits break the tests and French is never checked.
- **Fix**: Use `field(tester.l10n.authenticationEmail)`, `tester.l10n.authenticationSignInButton`, and so on.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-42 · `tests/cubit-test-not-bloctest` · `apps/battle_team/test/battle/cubit/battle_cubit_fire_test.dart:70`
Convert battle cubit tests to blocTest.
- **Why**: About 90 tests in battle_cubit_fire/orders/move_test (and 36 in battle_cubit_test.dart:28) read cubit.state with test() and assert no emitted state sequence, against the owner's blocTest style.
- **Fix**: Rewrite them as blocTest with seeded state, act, and expect over emitted states.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-43 · `flutter/bloc` · `apps/battle_team/test/battle/cubit/battle_cubit_test.dart:68`
Build a fresh cubit in each blocTest.
- **Why**: The cubit under test is built in setUp (line 45) and shared through `build: () => cubit`; shop_cubit_test.dart:85 does the same.
- **Fix**: Build a fresh instance in `build:`, for example `build: () => BattleCubit(repository: repository, preCheck: testPreCheck())`.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-44 · `tests/hardcoded-ui-strings` · `apps/battle_team/test/battle/view/battle_view_test.dart:806`
Use tester.l10n instead of English literals in battle view finders.
- **Why**: About 530 `find.text('...')` literals across the tests (138 here; 67 in battle_entry_page_test, 62 in storage_widgets_test, 51 in selected_unit_panel_test) break on copy edits and skip French.
- **Fix**: Replace UI literals with tester.l10n.<key>; keep literals only for data such as unit names.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-45 · `flutter/testing` · `apps/battle_team/test/battle_log/cubit/battle_log_cubits_test.dart:12`
Move top-level setUp into the file's group.
- **Why**: setUp sits at the top level of main(); top-level setUpAll also appears in settings_cubit_test.dart:16, shop_cubit_test.dart:74, shop_panel_test.dart:65 and battle_cubit_test.dart:26 (battle_view_test.dart:163 does it on purpose for assets).
- **Fix**: Move each setUp/setUpAll into the file's top group; for shared assets, use one outer group holding the setUpAll.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-46 · `tests/real-time-wait` · `apps/battle_team/test/clock/cubit/battle_clock_cubit_test.dart:81`
Replace 1.1 s real-time waits with fake time.
- **Why**: Real sleeps make tests slow and timing-dependent; the same at shop_cubit_test.dart:387, battle_cubit_test.dart:620, storage_widgets_test.dart:889 and a 100 × 100 ms poll at battle_page_test.dart:104.
- **Fix**: Use fakeAsync or testWidgets with `tester.pump(const Duration(seconds: 1))`, and settle on an event, not a sleep.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-47 · `flutter/testing` · `apps/battle_team/test/helpers/mocks.dart:23`
Declare mocks private in each test file.
- **Why**: Every mock in this file is public and shared across test files, and some stub defaults in the constructor, which couples unrelated tests.
- **Fix**: Declare `class _MockBattleRepository extends Mock implements BattleRepository {}` per test file and keep shared stubbing in helper functions.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-48 · `tests/cubit-test-not-bloctest` · `apps/battle_team/test/shop/cubit/shop_cubit_test.dart:76`
Convert shop, alerts and fog cubit tests to blocTest.
- **Why**: shop (21 tests, e.g. line 111), alerts_cubit_test.dart:36 (13) and fog_cubit_test.dart:46 (8) use plain test() and direct state asserts; settings_cubit_test.dart:90 and authentication_cubit_test.dart:60 too.
- **Fix**: Use blocTest with build/act/expect, and `verify:` for repository calls.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md) · flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-49 · `flutter/testing` · `apps/battle_team/test/shop/widgets/shop_panel_test.dart:76`
Mock the cubits in widget tests.
- **Why**: The widget test uses a real ShopCubit, and battle_view_test.dart:192-202 uses real Settings, Storage, Shop, Fog and Alerts cubits, against the owner's mocked-cubit style.
- **Fix**: Use MockCubit with whenListen / `when(() => cubit.state)`; keep real cubits for the *_over_the_stream_test.dart integration tests.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-50 · `flutter/testing` · `apps/battle_team/test/shop/widgets/shop_panel_test.dart:94`
Extend pumpApp with providers and use it everywhere.
- **Why**: About 12 test files (shop_panel_test, battle_view_test:233-247, settings_page_test:25, battle_page_test, storage_widgets_test, battle_log_pages_test...) build MaterialApp inline because pumpApp takes only auth providers, duplicating locale and delegate setup.
- **Fix**: Add a `List<SingleChildWidget>? providers` parameter to test/helpers/pump_app.dart and migrate the inline wrappers.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md) · test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-51 · `tests/hardcoded-ui-strings` · `apps/battle_team/test/shop/widgets/shop_panel_test.dart:136`
Use tester.l10n in storage and shop panel tests.
- **Why**: Formatted copy is duplicated in the test; storage_widgets_test.dart:203 does the same ('No unit in storage').
- **Fix**: Build the expected text from tester.l10n (shopMoney and similar keys).
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-52 · `tests/cubit-test-not-bloctest` · `apps/battle_team/test/storage/cubit/storage_cubit_test.dart:94`
Convert storage cubit tests to blocTest.
- **Why**: 23 tests, only 2 of them blocTest; the rest assert the final state only, so intermediate emissions go unchecked.
- **Fix**: Convert the plain test() cases to blocTest with expect lists.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)


## Suggestions

### FINDING-53 · `architecture/barrel-files` · `apps/battle_team/lib/app/view/app.dart:11`
Add barrel files to features that lack them.
- **Why**: alerts, clock, fog, settings, share, shop, storage and unit_stats have no barrel file, so consumers import internal files directly.
- **Fix**: Add <feature>/<feature>.dart barrels and import through them.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-54 · `architecture/bootstrap-wiring` · `apps/battle_team/lib/app/view/app.dart:17`
Wire repositories in bootstrap rather than App factories.
- **Why**: App reads the Appwrite settings a second time (bootstrap.dart:14-15) and its factories build every repository and SharedPreferencesAsync, so configuration and wiring are split over two files.
- **Fix**: Build the repositories in bootstrap (or the main files) and pass them to App, reading the environment once.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-55 · `vgv/runtime-font-fetch` · `apps/battle_team/lib/app/view/app.dart:161`
Bundle Poppins instead of fetching it at runtime.
- **Why**: The app calls Google's font servers on first launch and falls back to another font offline.
- **Fix**: Bundle the Poppins weights in use and set `GoogleFonts.config.allowRuntimeFetching = false` in bootstrap.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-56 · `flutter/bloc` · `apps/battle_team/lib/authentication/cubit/authentication_form_cubit.dart:57`
Report caught failures with addError.
- **Why**: Failures are emitted without addError, so AppBlocObserver.onError never sees them; the same in battle_entry_cubit.dart:60,80, battle_log_cubit.dart:41, battle_logs_cubit.dart:27, settings_cubit.dart:30,68 (names_cubit.dart:62 does it right).
- **Fix**: Use `catch (failure, stackTrace) { addError(failure, stackTrace); emit(...failed...); }`.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-57 · `flutter/accessibility` · `apps/battle_team/lib/authentication/widgets/authentication_submit.dart:38`
Label the submit button while it shows a spinner.
- **Why**: WCAG 4.1.2 (A): while sending, the button holds only an unlabelled spinner, so screen readers announce an unnamed button.
- **Fix**: Give the CircularProgressIndicator a `semanticsLabel`, or wrap the button in `Semantics(label: label)`.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-58 · `flutter/bloc` · `apps/battle_team/lib/battle/cubit/battle_cubit.dart:58`
Split BattleCubit by concern.
- **Why**: The 1,042-line cubit covers connection, selection, view mode, move preview, aiming, place menu, weapon orders, HQ transfer and the clock.
- **Fix**: Split it over the shared repository (connection/view, aiming and order planning, weapon orders), as was done for Storage and Shop.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-59 · `vgv/unsafe-force-unwrap` · `apps/battle_team/lib/battle/cubit/battle_entry_cubit.dart:58`
Model joinable battles so warId needs no bang.
- **Why**: A nullable warId plus a `joined` bool lets an invalid record crash the join.
- **Fix**: Make AccountBattle a sealed pair (JoinedBattle, OpenBattle) where OpenBattle requires warId.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-60 · `vgv/stale-doc` · `apps/battle_team/lib/battle/cubit/battle_state.dart:320`
Fix the battleId doc comment.
- **Why**: The cubit sets battleId when it is built, so the comment misleads readers about when the log button appears.
- **Fix**: Document that battleId is the battle played, known from the start.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-61 · `simplicity/parallel-entry-path` · `apps/battle_team/lib/battle/data/battle_locator.dart:78`
Confirm the playtest flavor is still used or remove it.
- **Why**: FixedBattleLocator, PlaytestSettings, App.playtest and main_playtest.dart form a second entry path used only by the playtest flavor.
- **Fix**: Delete the flavor if the playtest tool is retired; otherwise keep it and ignore this finding.
- **Reported by**: code-simplicity-review-agent · [details](raw/code-simplicity-review.md)

### FINDING-62 · `simplicity/needless-factory` · `apps/battle_team/lib/battle/data/battle_repository_factory.dart:11`
Replace BattleRepositoryFactory with a closure or settings.
- **Why**: The class holds three constants and one `create` method, and battle_entry_page.dart:118 is its only caller.
- **Fix**: Pass a `BattleRepository Function(BattleAssignment)` built in app.dart.
- **Reported by**: code-simplicity-review-agent · [details](raw/code-simplicity-review.md)

### FINDING-63 · `flutter/static-security` · `apps/battle_team/lib/battle/trust_host_io.dart:18`
Restrict the certificate bypass to local hosts in debug.
- **Why**: Certificate validation is off for the endpoint host in the development and playtest flavors, and nothing stops a dev build pointed at a non-local endpoint from accepting any certificate.
- **Fix**: Guard with `assert(!kReleaseMode)` and allow only private or local hosts, or pin Traefik's certificate fingerprint.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-64 · `vgv/unsafe-force-unwrap` · `apps/battle_team/lib/battle/view/battle_view.dart:274`
Fall back to the overview when the unit is not drawn.
- **Why**: A unit the world has not drawn yet would crash the switch to first person.
- **Fix**: When `drawn[unitId]` is null, call leaveFirstPerson() as the `eye == null` branch does.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-65 · `vgv/hardcoded-style` · `apps/battle_team/lib/battle/view/battle_view.dart:1293`
Move panel colours into a ThemeExtension.
- **Why**: 42 hard-coded colours sit in widgets outside the 3D world, and the panel colour appears twice in this file.
- **Fix**: Define the panel and accent colours in a ThemeExtension and read them through Theme.of(context).
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-66 · `flutter/accessibility` · `apps/battle_team/lib/battle/widgets/relic_pots.dart:89`
Let the relic pot AP text scale.
- **Why**: WCAG 1.4.4 (AA): a fixed 48×48 box holds the AP text, which overflows the ring at large font scales.
- **Fix**: Wrap the text in `FittedBox(fit: BoxFit.scaleDown, ...)` or size the box from minHeight.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-67 · `vgv/locale-number-format` · `apps/battle_team/lib/battle/widgets/wait_format.dart:4`
Format waits with the locale's decimal separator.
- **Why**: French players read `1.5 h` instead of `1,5 h`.
- **Fix**: Use intl's NumberFormat.decimalPattern for the current locale.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-68 · `simplicity/single-implementation-interface` · `apps/battle_team/lib/battle/world/near_drawing.dart:15`
Inline NearUnitDrawing into its only implementation.
- **Why**: Only AnimatedSoldiers implements it, and its doc says it exists so the drawing "can be swapped after a measurement", which is speculative.
- **Fix**: Have UnitInstances take AnimatedSoldiers directly, or a plain function type if tests need a fake.
- **Reported by**: code-simplicity-review-agent · [details](raw/code-simplicity-review.md)

### FINDING-69 · `flutter/static-security` · `apps/battle_team/lib/battle_log/data/battle_log_repository.dart:93`
Enforce section ownership on the server.
- **Why**: Which sections are "mine" is a client-side query filter, and bt_sections is readable by any signed-in account, so any account can list another account's sections and wars.
- **Fix**: Use per-account row permissions, or a function that returns only the caller's ended battles.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-70 · `flutter/accessibility` · `apps/battle_team/lib/battle_log/view/battle_log_page.dart:248`
Give the log filter field a persistent label.
- **Why**: WCAG 3.3.2 (A): the filter field is named only by a hint that disappears once the player types.
- **Fix**: Use `labelText: context.l10n.battleLogFilter` instead of hintText.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-71 · `flutter/accessibility` · `apps/battle_team/lib/battle_log/widgets/log_line_view.dart:40`
Give sortable column headers a button role and sort label.
- **Why**: WCAG 4.1.2 (A): the sortable header has no button role and its sort arrow has no label; battle_log_page.dart:287 is the same.
- **Fix**: Wrap it in `Semantics(button: true, label: '<name>, sorted ascending/descending')`, or give the Icon a semanticLabel.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-72 · `tests/missing-test-file` · `apps/battle_team/lib/fog/data/ground_sight_loader.dart:16`
Test sendOrder and loadGroundSight failure paths directly.
- **Why**: No test names loadGroundSight or sendOrder (order_sender.dart:10); the MapFormatException/GameDataException paths and the failed/refused log lines go untested in isolation.
- **Fix**: Add small tests with a fake AssetBundle and a throwing repository mock.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-73 · `vgv/dead-code` · `apps/battle_team/lib/main.dart:13`
Delete the template Hello World main.dart.
- **Why**: `flutter run` without -t launches the Flutter template app, which does not call bootstrap and imports flutter/material instead of material_ui.
- **Fix**: Delete lib/main.dart, or make it call bootstrap like main_development.dart.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md) · architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-74 · `flutter/accessibility` · `apps/battle_team/lib/settings/view/settings_page.dart:64`
Label the top-down angle slider and add steppers.
- **Why**: WCAG 4.1.2 (A) and 2.5.7 (AA): the slider announces only its value, and there is no alternative to dragging.
- **Fix**: Wrap it in `Semantics(label: l10n.settingsTopDownAngle, ...)` and add − / + IconButtons.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-75 · `flutter/accessibility` · `apps/battle_team/lib/share/widgets/share_dialog.dart:159`
Name the unit on each share Send button.
- **Why**: WCAG 2.4.6 (AA): every unit's button is announced as "Send" with no unit, unlike the labelled buttons in the shop and storage.
- **Fix**: Add a `shareSendUnit(label)` ARB key and use it as the button's semantics label.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-76 · `vgv/duplicated-code` · `apps/battle_team/lib/shop/widgets/shop_panel.dart:95`
Share one notice-text helper between orders and purchases.
- **Why**: This repeats orderNoticeText (order_notice_text.dart), so the two texts can drift apart.
- **Fix**: Make the helper take order and refusal values, and use it for both OrderNotice and PurchaseNotice.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-77 · `architecture/shared-model-placement` · `apps/battle_team/lib/storage/cubit/storage_cubit.dart:5`
Move OrderNotice out of BattleCubit's part file.
- **Why**: StorageCubit imports BattleCubit's whole library only for OrderNotice (battle/cubit/battle_state.dart:53), tying one cubit to another.
- **Fix**: Put OrderNotice in a shared model file such as battle/orders/order_notice.dart and import it from both cubits.
- **Reported by**: architecture-review-agent · [details](raw/architecture-review.md)

### FINDING-78 · `vgv/duplicated-timer` · `apps/battle_team/lib/storage/cubit/storage_cubit.dart:55`
Drive per-second recomputes from one clock.
- **Why**: Four cubits each run their own 1 s timer, so countdowns can differ by a second between panels.
- **Fix**: Have the cubits tick on one shared clock stream (BattleClockCubit or a repository tick).
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-79 · `flutter/testing` · `apps/battle_team/test/authentication/cubit/authentication_cubit_test.dart:28`
Drop ticket IDs from test descriptions and group by method.
- **Why**: The `M7.12` prefix breaks the sentence the test name forms, and there are no per-method groups; the prefix is used throughout.
- **Fix**: Use `group('start', ...)`, drop the ID from the description, and keep it in a comment if needed.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-80 · `flutter/testing` · `apps/battle_team/test/authentication/cubit/authentication_cubit_test.dart:101`
Rename the state equality test to match its assertion.
- **Why**: The test says states "are equal" but asserts `isNot(...)` on different states.
- **Fix**: Rename it to 'are not equal with different account IDs' and add the real equality case.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

### FINDING-81 · `tests/late-teardown-hazard` · `apps/battle_team/test/battle/cubit/battle_cubit_fire_test.dart:79`
Guard tearDown close of the late cubit.
- **Why**: `late BattleCubit cubit` is assigned only inside play(), so a test that fails before play() throws LateInitializationError in tearDown and hides the real failure.
- **Fix**: Register `addTearDown(cubit.close)` inside play() and name the `pumpEventQueue(times: 500)` as a shared settle() helper.
- **Reported by**: test-quality-review-agent · [details](raw/test-quality-review.md)

### FINDING-82 · `vgv/test-duplicates-implementation` · `apps/battle_team/test/battle/view/battle_view_test.dart:73`
Stop re-deriving cubit state in the mock battle cubit.
- **Why**: The mock re-implements the AP and action-bar derivation, so the view tests can pass while the real cubit changes; the 2,295-line file is also hard to work in.
- **Fix**: Give each test an explicit BattleState through whenListen, and split the file by feature.
- **Reported by**: vgv-review-agent · [details](raw/vgv-review.md)

### FINDING-83 · `flutter/testing` · `apps/battle_team/test/helpers/real_cubit.dart:45`
Return the repository with the cubit instead of a global Expando.
- **Why**: The top-level Expando persists across tests.
- **Fix**: Return a record `(cubit, repository)` from realCubit instead of a global lookup.
- **Reported by**: flutter-reviewer · [details](raw/flutter-reviewer.md)

## Why this matters

The two Critical findings are the same defect in two places: business logic and data code reaching into presentation folders. Left alone, they make the planned UI rework able to break the repository and the alerts cubit. The biggest lever is the battle feature: BattleView, BattleCubit and BattleRepository hold about a third of the findings (god widget, game rules in the view, emits outside handlers, raw error text, cubit getters feeding the UI), so splitting them by concern clears many findings at once. Most test findings are one style migration (blocTest, mocked cubits, tester.l10n) that the owner already chose on 2026-12-13.
