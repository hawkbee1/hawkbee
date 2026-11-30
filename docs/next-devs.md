# Next developments

What the Claude sessions of Sunday 2026-11-29 and Monday 2026-11-30 opened: `hawkbee-e0` (VS Code, hawkbee), `soul-c1` (VS Code, soul: the Battle Team AI trials) and `hawkbee-33` (Remote Control, hawkbee). Work planned before (the M7 issues, the golden tests, the benchmarks) stays in its own plans and is not repeated here.

## Coding sessions

The work below is planned as Battle Team sessions (`docs/battle_team/README.md`, M7 table; issues in `apps/battle_team/plan/milestones/m7-client.md`), in this order:

| Session | What |
|---|---|
| [M7.15](battle_team/sessions/m7-15-ap-only-what-it-has.md) | A unit spends only the AP it has (decision 245) |
| [M7.16](battle_team/sessions/m7-16-mortar-and-scout.md) | The mortar and the motorbike scout, with suggested default values (decisions 242 to 244) |
| [M7.17](battle_team/sessions/m7-17-unit-action-place.md) | Orders: the unit, then the action, then the place, with icons, from the [approved mockups](https://claude.ai/artifact/UmfpJu5Yp8P2Yrb1B2A3df#artboard-15dd8cd198dd) |
| [M7.18](battle_team/sessions/m7-18-players-battle-log.md) | The players' battle log |

## Before the work

**Rebuild the host image** with the seven maps, then start `host-3x2` (port 8083). The steps are in `packages/battle_host/README.md`.

## Battle Team

### 1. Every screen

After M7.17, the other screens get the same treatment: choosing a battle, account, units, storage and shop, settings, credits. Start with screenshots of each as it is, then mockups for the designer.

### 2. Models of the first test release

- **Free CC0 models** (gtd#536, and the proposal page, section 2):
  - **Toon Shooter Game Kit** (Quaternius, glTF): 3 animated characters, a rocket launcher and a tank.
  - **Car Kit** (Kenney): a 4×4 for the jeep and trucks for the radio. Its formats aren't checked; export it to glTF with Blender if needed.
  - **What's missing:** no motorbike in the packs read, and the scout is a soldier on one. The two styles may clash.
- **Animal teams** (`Q-SOC-20`) are an idea for later, which needs more thinking and 3D units drawn first.

### 3. AI players driven by a model

These items come from the night trials of 2026-11-29 to 30. The report is in soul's `private/local-ai.md`, section "Night of 2026-11-29 to 30", and the tables come from `report.py` in the trial folder.
- **Reliability:** 28 battles so far, of 20 to 30 minutes, at 1, 3 and 5 AI players a side, with no model error, disconnect or lost host.
- **12b against 26b:** with the second version of the view, `gemma4:12b` plays as cleanly as `gemma4:26b`, with 85 to 94 % of orders accepted and about 9 s a decision.
- **Fair turns:** blue's lead came from deciding first. With alternating turns, 12b beat 26b in both 1-a-side battles, once in each colour.

- **A `ModelAgent` in `packages/battle_client`,** beside `NearestEnemyAgent` (the owner's choice, 2026-11-29). Port it from the throwaway trial (`bin/trial.dart`):
  - a text view, and orders in JSON;
  - short unit ids, mapped back to the host's;
  - strict rounds that alternate which side decides first;
  - one model per battle where possible, since changing model costs 8 to 19 s.
- **A third view version:** show each unit's queued order, or "busy for N s". The models resend the same fire orders at every decision while the earlier ones still wait for AP.
- **The protocol shows how full a relic's capture is.** The models can't tell how close a capture is, and players can't either (M7.17).
- **The agent writes the AI-tuning log** itself: datetime, section, unit, action, result, model, time spent and order. It uses the host's ids and joins each order to its outcome in the host log, such as whether a queued shot hit. Prototype: `ai_orders.py` in the trial folder (soul 542db24).
- **Testing battles for AI runs** keep `capture.duration_s` at 300. The rules' 30-minute capture never ends in a 20-minute run.
- **A nightly runner that doesn't depend on a Claude session.** Tonight it ran as a background task of soul's session, because auto mode refused to detach a process holding the Appwrite tooling key. It needs its own key, limited to the AI accounts and testing battles, so that it can run alone.

### 4. After the right-handed migration (flutter_scene 0.25)

- **In the running app,** check that soldiers face where they walk and that the HQ faces the right way. The infantry's `frontYaw` went from π to 0 through the importer change, not from a render.
- **Regenerate `apps/dart_code_3d/visual_baselines/`** on a device. They are stale since the migration.

## Implementation Phases

The `/build` of 2026-11-30 covers item 3 and the battle-screen mockups (now M7.17).

### Phase 1: Waiting orders and capture progress in the protocol

- **Status:** Done
- **Scope:** `UnitPrivate.waiting` lists a unit's orders that wait for AP or its weapon, with when they run; `RelicView.capture` gives the capture pot to the capturing team only. The host fills both; the Swift plugin registrant is committed.
- **Files touched:** `packages/battle_protocol/lib/src/messages.dart`, `packages/battle_protocol/lib/src/codec/wire_messages.dart`, `packages/battle_host/lib/src/core/battle.dart`, `packages/battle_host/lib/src/stream/section_views.dart`, `packages/battle_host/lib/src/stream/update_stream.dart`, their tests, `apps/battle_team/plan/specs/95-open-questions.md`
- **Acceptance criteria:** a fire order that waits for AP shows in its unit's `waiting` until it runs; a capture pot shows to its team and not to the other.
- **Validation:** analyze and 100 % coverage of battle_protocol and battle_host

### Phase 2: ModelAgent

- **Status:** Done
- **Scope:** `ModelAgent` in `battle_client`, ported from soul's `bin/trial.dart`: the third text view (queued orders, capture pot), JSON orders, short unit ids, the `OrderModel` port with an Ollama adapter, and rounds that alternate which side decides first.
- **Files touched:** `packages/battle_client/lib/src/agent/`, `packages/battle_client/lib/src/adapters/`, `packages/battle_client/lib/src/ports/`, their tests
- **Acceptance criteria:** tests drive two agents through rounds with a fake model and a fake host.
- **Validation:** analyze and 100 % coverage of battle_client

### Phase 3: AI-tuning log

- **Status:** Done
- **Scope:** the agent writes one row per order: datetime, section, unit, action, result, model, time spent and order, with the host's ids, and the outcome of a waiting shot once it runs.
- **Files touched:** `packages/battle_client/lib/src/agent/`, its tests
- **Acceptance criteria:** a waiting shot's row gets its hit or miss.
- **Validation:** analyze and 100 % coverage of battle_client

### Phase 4: Battle-screen mockups

- **Status:** Done
- **Scope:** mockups of the battle screen with "the unit, then the action, then the place", for the designer's review, published as an artifact.
- **Files touched:** none in the repositories
- **Acceptance criteria:** the page shows choosing a unit, aiming an action, the place menu, a queued order and a capture under way.
- **Validation:** manual: the designer reviews the page
