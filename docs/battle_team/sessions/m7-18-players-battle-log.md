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
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 18).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Session log
