# Session M7.23: A relic is captured as soon as its pot is full

**Issue:** `apps/battle_team/plan/milestones/m7-client.md`, Issue 23. It is the specification of this session: read it entirely, with the milestone's "Conventions".
**Packages:** `apps/battle_team` (plan, app), `packages/battle_rules`, `packages/battle_protocol`, `packages/battle_host`, `packages/battle_client`, `packages/battle_backend` (vendored copies) · **Branch:** `bt/m7-23-capture-at-once` · **Depends on:** M7.22 (shared packages, one at a time).
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:green-gate`, `vgv-ai-flutter-plugin:bloc` (the app part).
**Read** (`plan/` is `apps/battle_team/plan/`):
- **Rules:** RELIC-05 to RELIC-09, RELIC-14; decisions 97, 170, 173, 176, 179 (what decision 251 revises and keeps).
- **Data:** `capture` in `data/battle.yaml`.
- **Rules code:** `CaptureRules`, `CapturePot.fullAt` and `capturedAt` (`battle_rules/lib/src/actions/capture.dart`); `CaptureSettings` (`battle_rules/lib/src/data/battle_settings.dart`).
- **Host code:**
  - `orders/relics.dart`: `AddedToCapture` schedules `CaptureEnds`.
  - `core/battle.dart`: the `CaptureEnds` timer.
  - `core/snapshot_codec.dart`: `snapshotVersion`, `fullAt`, `captureEnds`.
  - `stream/section_views.dart`.
- **Wire:** `CaptureView.capturedAt` (`battle_protocol/lib/src/messages.dart`) and `AddedToCapture.capturedAt` (`events.dart`), with their codecs in `codec/wire.dart` and `codec/wire_messages.dart`.
- **Client code:** `ModelView`'s relic lines (`battle_client/lib/src/agent/model_view.dart`) and `OrderPreCheck.contributeToCapture`.
- **App code:** `RelicPot` (`lib/battle/orders/relic_pot.dart`) and `RelicPots` (`lib/battle/widgets/relic_pots.dart`).

## Steps, in this order (one PR per package)
1. **Plan** (`battle_team`):
   - Record decision 251 in `specs/00-overview.md` as the issue words it, and mark decisions 97, 170 and 173 revised by it.
   - Rewrite RELIC-05 (no 30-minute capture), RELIC-08 (the progress is the pot) and RELIC-09 (no duration among the settings).
   - Delete `capture.duration_s` from `data/battle.yaml`.
2. **`battle_rules`**:
   - The contribution that fills the pot captures the relic: `contribute` returns a result that says so.
   - `fullAt`, `capturedAt` and `CaptureSettings.durationS` go.
   - `ActionRefusal.potFull` goes too if nothing can reach it any more: a full pot is a captured relic, and its next contribution is `already_owned`.
   - Fix the scenarios that waited for a capture.
3. **`battle_protocol`**: `CaptureView.capturedAt` and `AddedToCapture.capturedAt` go. **This changes the wire format**, so `protocolVersion` (`codec/fields.dart`) goes to 2 (designer, 2026-12-12): a stale peer gets `Goodbye(unsupportedVersion)`. Version 1 is not read any more, old logs included. Write the samples again in both encodings under `test/fixtures/v2`, delete `v1`, and record the sizes. `plan/stack/03-networking.md` names the samples "of version 1": make it 2.
4. **`battle_host`**:
   - The capture (`RelicCaptured`, the XP share of decision 179) happens on the contribution that fills the pot.
   - `CaptureEnds` and its scheduling go.
   - The snapshot drops `fullAt` and the timer: bump `snapshotVersion` to 3.
5. **`battle_client`**: `ModelView` says nothing of a capture time; `OrderPreCheck` loses the full-pot case if step 2 dropped it. In `ModelRules`, the `captureDuration` field goes.
6. **The app**: `RelicPot` and its widget lose the countdown and its texts (en, fr). A full pot no longer shows: the relic is the team's.
7. **`battle_backend`**: vendor `battle_rules`, `battle_protocol` and `plan_data` again (`melos run backend:vendor` in hawkbee). Say in the PR which functions to deploy: those that read the battle settings or the protocol.
8. **Gates** per package (§4, §6); **show it**: a screenshot of the team's pot filling, then the relic owned. **Finish** (§5): rules, protocol, host, client, backend, then battle_team and hawkbee. Say in the hawkbee PR that the hosts and the app must be rebuilt together, after the running battles end: their write-ahead logs are protocol version 1, so no snapshot migration is written.

## Tests to write
- `RELIC-05 the contribution that fills the pot captures the relic` (rules and host, same tick, `RelicCaptured` sent).
- `RELIC-06 an enemy in the radius blocks the contribution that would fill the pot`.
- `RELIC-08 an enemy entering the radius empties a pot that is not full`.
- `RELIC-09 the capture settings hold no duration` (data loads; an old `duration_s` key is refused like any unknown key, if the loader refuses unknown keys).
- `decision 179 the capture XP is shared when the pot fills`.
- Protocol: the version 2 samples decode, a version 1 frame throws `UnsupportedVersionException`, and the sizes are recorded.

## Stop and ask when
- A rule other than RELIC-05 to RELIC-09 still speaks of a capture duration: propose the fix as a question for `95-open-questions.md`.

## Pitfalls
- Victory (RELIC-14: relics held for `victory.hold_s`) is a different timer. It does not change.
- The trial and war runners in the soul repository (`private/trials/bt_model_trial/bin/trial.dart` and `war.dart`) pass `captureDuration` and `capture.duration_s`. After this session they no longer build: update them, or tell the owner if the session runs where soul is absent.
- The recorded streams that `battle_client` ships as fixtures (`test/fixtures/streams/*.hex`) are binary. If one fails to decode after the wire change, record it again with the tool that made it; never hand-edit one.
- `ModelView`'s rules text explains the capture with `rules.captureDuration` ("the relic is yours after …"). Rewrite that sentence, not just the number.

## Acceptance criteria
- [ ] The acceptance criteria of the issue (m7-client.md, Issue 23).
- [ ] The definition of done (`docs/battle_team/agent-workflow.md` §4 and §6).

## Session log (2026-12-12)

**Built.**
- Plan: decision 251 recorded; decisions 97, 170 and 173 marked revised by it; RELIC-05, RELIC-08 and RELIC-09 rewritten; `capture.duration_s` out of `data/battle.yaml`; `stack/03-networking.md` names the version 2 samples and their sizes.
- `battle_rules`: `CaptureContributed.captured` says the contribution filled the pot. `CapturePot.fullAt`, `CaptureRules.capturedAt`, `CaptureSettings.durationS` and `ActionRefusal.potFull` are gone: a full pot is a captured relic, and its next contribution is `already_owned`. `CapturePot.plus` adds a contribution.
- `battle_protocol`: `CaptureView.capturedAt` and `AddedToCapture.capturedAt` gone; `protocolVersion` 2; samples in `test/fixtures/v2`, `v1` deleted. A version 1 frame throws `UnsupportedVersionException`.
- `battle_host`: the capture handler calls `Relics.capture` in the same plan when the pot fills, so `AddedToCapture` and `RelicCaptured` (and the victory hold) come out of the one order. `CaptureEnds` and `finishCapture` gone; `snapshotVersion` 3 without `fullAt`. `Rewards` rebuilds the full pot from the state before the order and the batch's `AddedToCapture`, so decision 179's share counts the filling contribution.
- `battle_client`: `ModelRules.captureDuration` gone; the rules text says the order that fills the pot makes the relic yours at once; the relic line shows the pot only. The recorded streams were recorded again with `battle_host`'s `tool/record_streams.dart`.
- App: `RelicPot.capturedAt`, the countdown line and `relicPotEnds` (en, fr) gone, and `pot_full` from the refusal texts.
- Backend: `battle_rules`, `battle_protocol` and `plan_data` vendored again. Deploy every function that holds them: `api_keys`, `battle_host`, `battle_log`, `create_battle`, `create_war`, `daily_stats`, `end_battle`, `guild_requests`.

**Numbers.** `AddedToCapture` is 28 bytes in version 2 (34 in version 1 when it filled the pot); a relic's pot in view is 1 byte smaller, 7 when it was full. The other measured sizes are unchanged.

**Deviations.**
- The recorded streams changed by more than the version byte: they also pick up older data changes that no one had recorded (HQ values of decision 248). Nothing was edited by hand.
- The soul runners (`bin/trial.dart`, `bin/war.dart`) lost `captureDuration` and `--capture-s`; `trial.dart` also gained the `captureRadiusM` it lacked. Left uncommitted in soul (`war.dart` is untracked there).

**Questions raised.** Q-REL-20 (decision 222 names captures among its timers; assumed it no longer applies to them). Q-REL-17's assumption no longer mentions when the capture ends.

**Not done.** No screenshot: the widget test `decision 251 a pot one order from full shows no countdown` shows the panel; a web capture is left for the owner's check.

**Before it runs live.** End the battles running on the hosts, then rebuild both hosts (8081, 8083) and the app together: their write-ahead logs and snapshots are version 1 and 2, and none is migrated. Battle logs from before no longer open.
