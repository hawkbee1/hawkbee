# Sessions M7.19 to M7.21: filter and order, the whole log, the live log

**Issues:** `apps/battle_team/plan/milestones/m7-client.md`, Issues 19, 20 and 21 (decision 249; Q-UNIT-32 assumed).
**Packages:** `battle_protocol`, `battle_client`, `battle_backend`, `battle_host`, `apps/battle_team`, `backend/functions/battle_log` · **Depends on:** M7.18.
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`.

## Session log (2026-12-08)

**M7.19, filter and order** (`battle_team`): `LogSelection` keeps the lines whose texts hold every word typed and orders them by a `LogColumn`; the cubit keeps `query`, `column` and `ascending` in `BattleLogLoaded`. A wide screen orders by a tap on a column name, a phone through a menu; reading the log again keeps both.

**M7.20, the whole log** (`battle_host`, `battle_backend`, `bt_battle_log`): at the end of a battle `SimulationHost.wholeLog` is written as one file (`battleLogFileId`) in place of the section files; `BattleLogs.read` gives it to any player who had a section in the battle. The section files, `sectionLogs` and the `not_your_section` refusal are gone. A battle that ended before this change has only section files: its log answers `unknown_battle_log` (not ready).

**M7.21, the live log**: new messages `LogRequest(from)` and `LogReply(from, total, lines)` (appended to the tags, version 1 fixtures extended). `Endpoints.log` answers from `SimulationHost.sectionLog` (what the section learned, no second fog), a page of `logPage` = 1000 lines at most, the built log cached for `logCache` = 5 s. The host's key holds no Users scope, so `bt_battle_log` also answers `{battle, names: [accounts]}` with the names of accounts that have a section in the battle; `LiveBattleLog` pages through the host, asks for the names and never shows an account. The battle screen's "Battle log" button opens the live log while the battle runs, the whole log once it has ended.

**Not done.** No screenshot of the new screens; no run of the live log on a device against a running host.

**Before it runs live**: deploy `bt_battle_log` (`backend/functions/battle_log`, re-vendored with `melos run backend:vendor`), rebuild the hosts (new messages), rebuild the app.
