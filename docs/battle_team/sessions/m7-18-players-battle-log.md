# Session M7.18: The players' battle log

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 18. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `packages/battle_stats`, `packages/battle_host`, `packages/battle_backend`, `apps/battle_team` (and `backend/appwrite.config.json` in hawkbee) · **Branch:** `bt/m7-18-battle-log` · **Depends on:** M7.17.
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`, `vgv-ai-flutter-plugin:green-gate`, `appwrite-local`.
**Read** (`plan/` is `apps/battle_team/plan/`): decisions 83, 143, 234, 237; UNIT-32; `BattleLog` and `LogRoster` in `battle_stats`; `battle_host log` (`lib/src/cli/log_command.dart`); `UpdateStream._visibility` and `FogOfWar` in `battle_host`; the `bt_battle_logs` bucket in `backend/appwrite.config.json` and the function that writes it; the session logs of M5.15, M5.17, M6.3, M6.4 and the battle-log commit of 2026-11-30 (hawkbee 3197e77).

## Steps
1. **What each section learned**: during the battle, the host records, per logged event, the sections that saw it, from the same visibility the update stream uses (no second fog). Store it beside the log, in the snapshot too (it survives a restart).
2. **`battle_stats`**: `BattleLog` takes a section and writes only the rows that section learned; a hit by an unseen shooter keeps the hit and drops the shooter (decision 234).
3. **`battle_backend`** and the bucket: one file per section at the end of the battle; a function returns a section's own log to its players, checked against the account; the bucket stays closed to players.
4. **The app**: a "Battle log" screen reached from the battle list and the end of a battle: datetime, section, unit, action, result, with the players' names (not their accounts), en + fr.
5. **Gates** per package; **show it** (a screenshot of a log); **finish** (§5).

## Tests to write
- `decision 237 a section's log holds nothing of units it never saw`.
- `decision 234 a hit by an unseen shooter keeps the hit and drops the shooter`.
- `UNIT-32 the log names players, not accounts`.
- Backend: a player reads its section's log and is refused another's.

## Stop and ask when
- Recording what each section saw costs more than the estimates of `stack/02` allow: give the measured size and ask before going on.

## Acceptance criteria
- [x] The acceptance criteria of the issue (m7-client.md, Issue 18).
- [x] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Session log

**Built** (2026-12-01; PRs: battle_stats #4, battle_backend #5, battle_host #28, battle_team #53, hawkbee: see the README row).

- **What each section learned** (`battle_host`): `UpdateStream.flush` records, for every section of the battle (subscribed or not), what it learned of each entry heard since the last flush. It uses the same `_visibility` as the updates: known = seen at the last flush or now; a shot cut as `_events` cuts it (`_shotLearned`). The record lives in `Battle.learned` (`SectionsLearned` of `battle_stats`) and in the snapshots (optional `learned` key, base64). The journal flushes the stream before each snapshot (`beforeSnapshot`), and the start entry is recorded at position 0. A recovery keeps the record up to the snapshot and records the replayed entries again, each at its time (`replay(onReplayed:)`).
- **`battle_stats`**: `SectionsLearned` (compact binary form), `BattleLog.section(sectionId, learned)` (own orders kept; another section's order dropped; an unseen shooter's hit becomes an `UnseenHit` with no shooter; a seen shot whose outcome is unseen becomes `Fired` with only the hits seen), `LogLine` (`LogAction`, `LogResult`), the plain form of a row, one JSON object a line.
- **Files and backend**: when a battle has ended, `BattlePlacement.report` writes each section's log (`SimulationHost.sectionLogs`) through `AppwriteSectionLogStore`: one gzip file per section in `bt_battle_logs`, named `sectionLogFileId(battle, section)` (`battle_backend`). This happens before the result is written; a failed write is reported and retried at the next sync. `BattleLogs` (`battle_backend`) and the new function `bt_battle_log` (`backend/functions/battle_log`, scopes `rows.read`, `users.read`, `files.read`, executed by `users`) return the caller's own section's log, each line naming its player through the Users API. Another section is refused (`not_your_section`, 403), and so are a battle the caller was not in, a battle not ended, and a log not written yet. The bucket keeps no permission: players have no access to it. `AppwriteIds.battleLogFunctionId`.
- **The app** (`lib/battle_log/`): `AppwriteBattleLogRepository`, `BattleLogsCubit`, `BattleLogCubit`, `LogLineTexts`, `BattleLogsPage` (from a "Battle logs" button on the battle list) and `BattleLogPage`. The battle screen offers the log once the host sent `BattleEnded` (`BattleRepository.ended`, `BattleState.ended`). Columns: date and time, section (player's name, "(you)"), unit, action, result. Every order and event kind is named in English and French.

**Deviations.**
- The files are written by the host, not by a `battle_backend` function: only the host holds what each section learned. `battle_backend` reads them.
- "Beside the log" is the snapshot plus a recording again on recovery. Nothing is uploaded next to the batches. Entries after the latest snapshot are recorded again at their own time rather than at the live flush, so a recovery can differ from the live record by what a moving unit saw within that second. The scripted restart test gives the same logs.
- The serve test waits 500 ms for a tick (it waited 50 ms, and under the full suite its tick line was sometimes uncovered).

**Questions.** Q-UNIT-31 (which players a section's log names, by what name), assumed.

**Measured** (`bin/load_test.dart`, saint_lo, 1,000 units, 24 h, against `main` built the same way):

| | main | M7.18 |
|---|---|---|
| log | 1.25 MB, 0.55 MB uploaded | same |
| record of what sections learned | none | 152 KB, 24 KB gzipped |
| snapshot | 445 KB, 41 KB gzipped | 649 KB, 77 KB gzipped |
| the 64 section logs at the end | none | 524 KB gzipped, built in 0.7 s |
| host CPU / simulated day | 8.3 s (+2.4 s fog) | 23.9 s (+0.8 s fog) |

The storage stays within `stack/02` (0.4 to 2.4 MB of log a day), so I went on. The CPU grows because this run subscribes nobody: the fog used to sync once a tick, and the record now asks for every section's sight at each flush. With players connected the fog already syncs at each flush.

**Show it.** A throwaway web entry (not committed) shows the real screens over an in-memory repository. The repository holds a log the host wrote: s-1's on `battle_host`'s plain map, where its mortar is hit three times by a soldier it never sees, then its counter-fire is refused. I looked at each picture.

| Battle log, wide | Phone, French | Ended battles |
|---|---|---|
| ![log](../screenshots/m718-log-en.png) | ![phone fr](../screenshots/m718-log-phone-fr.png) | ![list](../screenshots/m718-logs-en.png) |

**Before it runs live**: deploy `bt_battle_log` (`backend/appwrite.config.json`), and rebuild the hosts so that they record and write the section logs. A battle that started before then has no record for what it logged before the new host took it: its sections' logs hold only what came after.
