# Session M7.39: Relics hide in the fog of war

**Specification:** M7 Issue 39 (`apps/battle_team/plan/milestones/m7-client.md`); RELIC-30, MAP-49; decision 274, revising decision 232; Q-REL-22; RELIC-10, RELIC-16, UNIT-34, UNIT-36; decisions 237, 246.
**Packages:** `battle_protocol`, `battle_host`, `battle_client`; `apps/battle_team` (plan: written 2026-12-27; app) · **Branch:** `main`, one local commit per phase, no push
**Skills:** `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:internationalization`.

## Why
The designer, 2026-12-27: *Relics are not visible if in the fog of war, players have to explore the map and find the relics.* Today every section is sent every relic, position and owner, whatever it sees (decision 232): `SectionSight.relics` is every relic (`battle_host/lib/src/fog/fog_of_war.dart`), and the app's status strip counts every team's relics.

## Design
Q-REL-22 holds what is assumed: a relic shows while the section sees the ground it stands on, through its own units, its team's HQ or a reporting scout; nothing of it stays once out of sight; the countdown and the relic alert stay; the orders do not change.

- **Protocol** (`battle_protocol`).
  - `TickUpdate.relicsGone`: the relics that went out of the section's sight, by ID, as `gone` is for units. Default empty.
  - The JSON and binary codecs carry it; protocol 3 changes in place, as 5f6be67 did. Regenerate the samples (`tool/write_samples.dart`, `test/fixtures/v3`); if `tool/message_sizes.dart` prints other sizes, update the table of `plan/stack/03-networking.md`.
  - The doc comments of `SectionView.relics`, `TickUpdate.relics` and `RelicView` say "the relics it sees (RELIC-30)".
- **What a section sees** (`battle_host`, `FogOfWar`).
  - `SectionSight.relics` holds the relics the section sees. A relic is seen when one of the section's units on the field or its team's units (the HQ), or a reporting scout of its team (`_reporters`), sees the ground of the relic's cell (`seesGround`, the line of decision 246). Check an observer only when the relic is within its reach (`_reachOf`).
  - Staleness: a relic that moved, appeared or left the battle makes every section's sight stale (relics move at 5 m/h, so this is rare). A unit near a change of the world (`touched`) makes its sections stale even when it saw no unit: today `_drop` marks them only when it saw one, and it may now see a relic's ground.
- **What a section is sent** (`battle_host`).
  - `SectionViews.whole` lists only `sight.relics`.
  - `UpdateStream._update` sends a relic in sight that appeared or whose view changed, and puts in `relicsGone` the relics sent before and no longer in sight (and drops them from `_Sent.relics`). A relic that leaves the battle (RELIC-26) goes out the same way.
- **The battle log** (`battle_host`, `_visibility`). `knows` covers relics as it covers units: a relic is known when it is in the section's relic set before or after (`_Sent.relics` ∪ `sight.relics` for the stream, the previous sight ∪ the new one for `_record`). Today every ID that is not a unit is known: keep that for the world's objects, not for relic IDs (`state.relics` or `_before.relics`). Then, by Q-REL-22:
  - `MoveStarted`, `MoveStopped` of a relic and `Crushed` by a relic: the existing `seen([...])`.
  - `RelicCaptured`: known, or the section's team is `team` or `previousOwner`.
  - `CaptureLost`: known, or the section's team is `team`.
  - `RelicLost`: known, or the section's team is `previousOwner`.
  - The countdown events stay shown to all.
- **Orders do not change** (Q-REL-22): `_captureOrder` and `_push` keep their checks.
- **Client** (`battle_client`).
  - `HeldView` removes `relicsGone`.
  - The AI player's view (`model_view.dart`) heads its list "Relics in sight", says when none is in sight that the relics must be found by exploring the map, and its rules text says relics show only while a unit sees them.
- **App** (`apps/battle_team`). The scene already removes a relic missing from the snapshot (`_placeRelics`). Changes:
  - The status strip says `Relics in sight` / `Reliques en vue` (`alertsRelics`).
  - Doc comments that cite MAP-49 for relics cite RELIC-30.
  - A decision 237 test: a relic gone from sight leaves the world (`FakeWorld`), the strip and the place menu.
- **Recorded streams.** Re-record the host's streams (`battle_host/tool/record_streams.dart`) into `battle_client`'s fixtures; the app's tests replay them.

## Implementation Phases

### Phase 1: the wire
**Status:** Done
**Scope:** `TickUpdate.relicsGone`, both codecs, samples.
**Files touched:** `packages/battle_protocol/lib/src/messages.dart`, `lib/src/codec/wire_messages.dart`, tests, `test/fixtures/v3`.
**Acceptance criteria:** a `TickUpdate` with `relicsGone` round-trips in JSON and binary; one without it encodes as before apart from what the new field costs.

### Phase 2: the host
**Status:** Done
**Scope:** `SectionSight.relics`, the views, the stream, the log's visibility; recorded streams.
**Files touched:** `packages/battle_host/lib/src/fog/fog_of_war.dart`, `lib/src/stream/section_views.dart`, `lib/src/stream/update_stream.dart`, tests, `tool/streams`, `packages/battle_client/test/fixtures/streams`.
**Acceptance criteria:**
- `RELIC-30`: a section whose units see no relic gets none in its whole view; a unit walking to see a relic's ground brings it, whole, in an update; walking away sends it in `relicsGone`.
- Its team's HQ and a scout reporting through a radio show a relic; an ally's unit does not.
- A relic pushed out of every unit's sight goes out; one pushed into sight comes in.
- A relic event in the battle log reaches only the sections Q-REL-22 names; the countdown and the relic alert reach every section they did.

### Phase 3: client and app
**Status:** Done
**Scope:** `HeldView`, the AI player's view, the status strip, the decision 237 test.
**Files touched:** `packages/battle_client/lib/src/held_view.dart`, `lib/src/agent/model_view.dart`, tests; `apps/battle_team/lib/alerts/**`, `lib/l10n/arb/*`, tests.
**Acceptance criteria:**
- A `TickUpdate` with `relicsGone` removes the relic from the held view.
- The AI player's view lists only the relics in sight and says to explore when none is.
- In the app, a relic gone from sight is no longer drawn, counted in the strip or offered in the place menu.

### Phase 4: docs
**Status:** Done
**Scope:** this log; the README row; READMEs of `battle_protocol` and `battle_client` where they say every relic is known; `docs/battle_team/playtest.md` if it says so. The hosts and the app are rebuilt together (wire change).

## Session log

### The wire (phase 1)
- **`TickUpdate.relicsGone`** (`battle_protocol`): the relics gone out of the section's sight, by ID, after `relics` in both codecs (`relics_gone`). Protocol 3 changed in place; the host message fixtures of `test/fixtures/v3` were written again, with a new sample `tick_relic_gone`.
- An empty tick is 20 bytes, one more than before; the test that caps it now allows 20, and `plan/stack/03-networking.md` says so.

### The host (phase 2)
- **`SectionSight.relics`** (`FogOfWar._build`) holds the relics on ground that one of the section's units on the field, its team's units (the HQ) or a reporting scout of its team sees (`_seesRelic`: within the observer's reach, then the ground line of decision 246, `seesGround` from the observer's cell). Allies' units do not count.
- **Staleness.** Every section's sight goes stale when a relic moves, comes or leaves (`_relicCells`). A unit near a change of the world now makes its sections stale even when it saw no unit.
- **The stream.** The whole view lists only the relics in sight. An update sends a relic that came into sight or changed, and puts in `relicsGone` those sent before and no longer seen.
- **The battle log.** `knows` treats a relic ID like a unit ID (known before or after); other IDs that are not units stay known (the world's objects). `RelicCaptured` also goes to the team that took the relic and the team that lost it, `CaptureLost` to its team, `RelicLost` to its owner. A relic's moves and crushes follow the existing `seen` rule.
- **Tests.** In `fog_of_war_test.dart`: no relic far away; a unit, its team's HQ and a radio-relayed scout show a relic, an ally does not; a relic that moves; an object destroyed in the line. The randomized "fresh fog" comparison now checks relics too. In `update_stream_test.dart`: a relic comes into a view whole and leaves by ID; the relic events by Q-REL-22; the checker of every message refuses a relic view out of sight.
- **Deviation.** The re-recorded streams went into `battle_client`'s fixtures with phase 3, not phase 2, so that each commit of `battle_client` passes its tests.

### Client and app (phase 3)
- **`HeldView`** removes `relicsGone`.
- **The AI player's view.** The list is headed "Relics in sight", says "Relics in sight: none. Explore the map to find them." when empty, and the rules text says that relics hide in the fog of war.
- **The app.** The status strip's title is "Relics in sight" / "Reliques en vue" and counts only those; the scene already drops a relic missing from the snapshot. `FakeWorld` records the relics shown, and a decision 237 test (`battle_view_fog_test.dart`) checks that a relic gone out of sight is no longer drawn or counted. The strip's widget test now scrolls: in French the longer title puts the strip on two lines of the test font.
- Not changed: the orders (Q-REL-22), the place menu and the order planner, which already work only on the relics in the snapshot.

### What the owner rebuilds
The wire changed: rebuild the hosts (`dockers battle_team/update_local_battle_host.sh`) and the app together. No Appwrite function reads tick updates, so none needs redeploying.

### For the designer
Q-REL-22 (what shows a relic, what stays known, orders, log) and Q-REL-23 (relics start at the same points every battle, and the app's map files list them).

