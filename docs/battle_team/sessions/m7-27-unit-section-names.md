# Session M7.27: Unit and section names

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 27. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (plan, app), `packages/battle_rules` (the name rules), `packages/hawkbee_schema` (the row), `packages/battle_backend`, `packages/battle_host` (a test fake), hawkbee `backend/` (config, a new function, the vendored copies) · **Branch:** `bt/m7-27-names` · **Depends on:** none.
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`, `vgv-ai-flutter-plugin:green-gate`, `appwrite-local` (the dev backend).
**Read** (`plan/` is `apps/battle_team/plan/`):
- **Plan:** UNIT-45, UNIT-46 (every player sees the names, the enemy included: designer, 2026-12-16) (`specs/20-units-and-progression.md`), decisions 260 and 261 (`specs/00-overview.md`), Q-UNIT-34 and Q-SOC-21 (`specs/95-open-questions.md`), decision 237.
- **Rows:** `packages/hawkbee_schema/lib/src/battle_rows.dart` (`SectionRow`, `KeptSection`, `KeptUnit`); `bt_sections` in `backend/appwrite.config.json`.
- **Backend:** `packages/battle_backend/lib/src/wars.dart` (`sectionIdOf`, `join`, `end`), `guilds.dart` (a section's player asking for something: the model for `bt_names`), `function_kit.dart` (`serve`, `Execution`, `textOf`), `refused.dart`, `appwrite_rows.dart`; `backend/functions/guild_requests/` (layout, `vendor/`, tests) and how the other functions are vendored and deployed.
- **App:**
  - `lib/battle/data/battle_locator.dart` (reads `bt_sections`), `lib/battle_log/data/battle_log_repository.dart` (calls a function);
  - `lib/battle/view/battle_view.dart` and `lib/battle/widgets/active_unit_display.dart` (`battleName`, `playerName`: where the screen shows the player's section, Q-SOC-21);
  - every place that names a unit by its type: `unit_card.dart`, `active_unit_display.dart`, `unit_action_bar.dart`, `place_menu_sheet.dart`, `order_preview.dart`, `aim_hint_label.dart`, `storage_confirm_dialog.dart`, `storage/widgets/storage_panel.dart`, `battle_log/model/log_line_texts.dart`;
  - `UnitView.sectionId` and `UnitView.team` (`battle_protocol` `messages.dart`).

## Design
- **Rows.** `bt_sections` gains `name` (varchar 24, null) and `unit_names` (text, JSON map, null for none). `SectionRow` gains `name` and `unitNames`, read from and written to both columns, so every writer keeps them.
- **Drawn names.** A pure function, in `battle_rules` so the backend and the app share it (the review moved it there from `hawkbee_schema`, which holds no rule): `drawnUnitName(unitId)` and `drawnSectionName(sectionId)`. A stable hash of the ID's UTF-8 bytes (FNV-1a 32-bit, never `String.hashCode`, which differs between the VM and the web) picks from two fixed lists: about 200 short surnames from many countries for units, about 100 call signs for sections ("Falcon", "Granite"…), kept with the function. - **Renaming.** `Names` in `battle_backend` (the Guilds pattern): `rename({caller, sectionId, unitId?, name})`. Refusals: `unknown('section')`, `not_your_section` (403), `bad_name` (400: over 24 characters once trimmed, or a control character), `bad_unit` (400: empty or over 64 characters: a commander's ID is 42). An empty name removes the given one. It writes the row with `copyWith`, and returns it.
- **The function** `bt_names` (`backend/functions/names/`, like `guild_requests`): body `{sectionId, unitId?, name}`, executed by `users`, scopes `rows.read`, `rows.write`. Deployed to the local Appwrite.
- **The app.**
  - A `NamesRepository` (Appwrite adapter and an in-memory one for tests and the playtest entry): `namesOf(sectionIds)` reads the sections' rows; `rename(...)` calls `bt_names`.
  - A `NamesCubit`: state holds, by section, its name and its unit names. It loads the battle's sections, both teams, when the battle opens (from the battle's `teams`, through what the battle screen already has) and again after each rename. Widgets read the state, never values from the cubit's getters or methods.
  - `unitLabel(names, unit)`: the unit's name, through `UnitView.sectionId`, for any unit the screen shows, an enemy's included (decisions 260, 261; only units the section sees reach the screen, decision 237). Wherever the app names a unit by its type, the name goes above or before the type.
  - The section's name shows next to the player's name on the battle screen.
  - A rename dialog (a text field, 24 characters at most, Save, Cancel, and a "drawn name" action that clears it) opens from the unit card of an own unit and from the section's name. Another player's units, a teammate's or an enemy's, show their names with no rename action.

## Steps, in this order
1. **Rows:** `hawkbee_schema` (the row fields, the drawn names, tests), then `backend/appwrite.config.json` (the two columns, the function), then push the table change to the local Appwrite. Check there whether `upsertRow` keeps a column it is not given; write the answer in the session log.
2. **Backend:** `Names` in `battle_backend` with its tests; `Wars` and `Guilds` keep the names when they write a section (a test each, through `MemoryRows`).
3. **Function:** `backend/functions/names/` with its tests; re-vendor every function that holds `hawkbee_schema` or `battle_backend`; deploy all of them to the local Appwrite (the old ones would wipe the names). Run `bt_names` once as `bt-blue` on the open test war `tw-mxqbzrfw`, then clear that name.
4. **App:** repository, cubit, `unitLabel`, the widgets above, the dialog, English and French strings; tests to 100 %.
5. **Plan:** mark the issue done in the milestone's parallel line as the other sessions do, and update this session's row in `docs/battle_team/README.md`.

## Tests to write
- `drawnUnitName` and `drawnSectionName`: the same name for the same ID; a known ID gives a known name (so a change of the hash or the lists fails a test); two IDs of the open war give names from the lists.
- `SectionRow`: round trip with and without names; an old row with neither column reads.
- `Names` (UNIT-45, UNIT-46 in the test names): renames a unit, the section; clears; refuses another player's section, 25 characters, a control character, an empty or 65-character unit ID; an unknown section.
- `Wars.join`, `Wars.end`, `Guilds`: a section's names survive.
- The function: a body with each field, a missing `sectionId`.
- App: the cubit loads and renames (`blocTest`, mocked repository); a unit shows its name, own, a teammate's and an enemy's; only an own unit offers the rename; the dialog saves, clears and cancels; the French strings.

## Stop and ask when
- the local Appwrite refuses the new columns or the new function, or a deploy fails twice;
- a change would touch the host or the protocol.

## Pitfalls
- `String.hashCode` is not stable across platforms: the web and the phone would draw different names.
- An upsert written by an old function drops the new columns: deploy every function that writes a section.
- A name shows only for a unit the screen shows: never list the names of an enemy's unseen units (decision 237).
- `bt_sections` is readable by every signed-in user: never trust the client with a check; `bt_names` does them.

## Acceptance criteria
Those of Issue 27.

## Before it runs live
- The app is rebuilt (the names are app-side). The hosts are not rebuilt: nothing changed in them.
- The local Appwrite already has the columns and the functions from step 3; Appwrite Cloud gets them at its next push.

## Session log
Built 2026-12-16 with `/build` on `bt/m7-27-names` in hawkbee, `apps/battle_team`, `packages/battle_backend`, `packages/battle_rules` and `packages/battle_host`.

**Done:**
- Designer, same day: every player sees the names, the enemy included (decisions 260, 261 say so; Q-UNIT-34 keeps only the valid-name rules as Assumed).
- `bt_sections` has `name` (varchar 64) and `unit_names` (text), pushed to the local Appwrite; the other tables did not change.
- The name rules live in `battle_rules` (`lib/src/names/names.dart`): FNV-1a over UTF-8, the same on the VM and the web (checked through `dart compile js`); 172 surnames, 100 call signs. A name is at most 24 characters once trimmed and holds no control or format character (bidi overrides, zero-width marks, BOM, soft hyphen); a section names 200 units at most; a unit ID is 64 characters at most (a commander's is 42).
- `Rows.update` writes only the columns given (Appwrite `updateRow`). `Names`, `Wars.end` and `Guilds` write only their own columns, so a rename, a carry-over and a guild change never undo one another. `Wars.join` still creates the whole row.
- `bt_names` (`backend/functions/names`) and the eight `bt_` functions redeployed to the local Appwrite after the review fixes.
- The app: `NamesCubit` per battle (`BattlePage`) and per log (`BattleLogPage`); a unit's name before its type wherever a unit is named (active unit display, unit card, aim hint, order preview, place menu, action bar, aim banner, storage panel and dialog, battle log), the section's name next to the player's; a pencil on the player's own unit and section opens the rename dialog (`NameInput`, formz); a failure shows a snack bar each time; a saved name is announced to screen readers.

**Upsert check (step 1):** on the local Appwrite 2.7.1, an `upsertRow` that leaves a column out keeps that column's value (probe row, deleted after). The old functions could not wipe the names; the partial writes above are for writers that run at the same time.

**Live runs as `bt-blue` on `tw-mxqbzrfw`:** section and commander renamed, then cleared; `kept` unchanged (173 characters before and after); a numeric `unitId` answers 400 `bad_unitId`, a bidi override 400 `bad_name`, another player's section 403. The first run found a real bug: the unit ID cap was 36, below a commander's 42 characters; it is 64 now.

**Review** (six agents, full tier; report in hawkbee `docs/reviews/review.md`, not committed): 41 findings, 3 dropped. All Critical and Important ones applied at the owner's word ("Apply all"), the companion's unverified ones included: the lost update, the layer import, the 200-answer check, `optionalTextOf`, the 200-name cap, format characters, `formz`, the cubit (isClosed, addError, a failure cleared before each rename), the 48 dp pencil, the announcement, the move to `battle_rules`, the unused `SectionRow` getters, and the test findings (private mocks, groups, l10n strings, one scenario per test, wiring and log assertions, teammate names, no rename on another player's unit).
- Suggestions applied: the AimHint doc sentence, the null check, the milestone's writers, `showRenameDialog` made private, `hawkbee_schema` as a dev dependency of the function, every failure reason and French in the snack bar tests.
- Deferred:
  - FINDING-34: the field counts graphemes and `checkedName` UTF-16 units, so 13 emoji show "13/24" with Save off; counting graphemes in the rules core needs the `characters` package there.
  - FINDING-35: the pencil keeps `Colors.white70`, as the other icons of the same panels do.
  - FINDING-38: `name` stays varchar 64 on the server; `checkedName` is the only writer's guard, and the column cannot shrink in place on rows that exist.
- Numbers: `battle_rules` 683 tests, `hawkbee_schema` 19, `battle_backend` 70, the functions 48, `battle_host` placement 30, the app 1,166; every package at 100 % line coverage.

**Pictures** (widget renders with the Roboto fonts, `test/` throwaway not committed):

| English | French | Rename dialog |
|---|---|---|
| ![en](../screenshots/m7-27-names-en.png) | ![fr](../screenshots/m7-27-names-fr.png) | ![dialog](../screenshots/m7-27-rename-en.png) |

**Before it runs live:** rebuild the app (the names are app-side). The hosts need no rebuild: `battle_host` changed only in a test. Appwrite Cloud gets the columns and `bt_names` at its next push.

