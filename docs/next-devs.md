# Next developments

What the Claude sessions of Sunday 2026-11-29 and Monday 2026-11-30 opened: `hawkbee-e0` (VS Code, hawkbee), `soul-c1` (VS Code, soul: the Battle Team AI trials) and `hawkbee-33` (Remote Control, hawkbee). Work planned before (the M7 issues, the golden tests, the benchmarks) stays in its own plans and is not repeated here.

## Decisions that gate the work

| Decision | Recorded in | Gates |
|---|---|---|
| The scout's and the mortar's stats (movement class, armour, speed, weight, weapon range) | `Q-UNIT-28`, `Q-UNIT-29` | 3 |
| The interface principle "the unit, then the action, then the place" | [proposal](https://claude.ai/artifact/ADhjtx4vfue9X8CE9edYc3), section 4 | 1, 2 |
| Free CC0 models for the test release, or our own animal models first | the same page, sections 2 and 3 | 3 |

The `Q-` questions are in `apps/battle_team/plan/specs/95-open-questions.md`.

## Before the work

**Rebuild the host image** with the seven maps, then start `host-3x2` (port 8083). The steps are in `packages/battle_host/README.md`.

## Battle Team

### 1. Orders: the unit, then the action, then the place

The designer, on 2026-11-29: the game starts to look good, but its panels and buttons don't make anyone want to play. Today a tap on the ground previews a move at once (`_tap` in `lib/battle/view/battle_view.dart`). Firing at a position is a switch, and one panel mixes the unit's state, its weapon, the planned move and seven text buttons.

- **Mockups.** The designer approved [the canvas](https://claude.ai/artifact/UmfpJu5Yp8P2Yrb1B2A3df#artboard-15dd8cd198dd) on 2026-11-30; turn it into M7 issues.
- **Actions are icons, not text** (designer, 2026-11-30): the action bar, the place menu and the confirm buttons show an icon for each action, with its name as a tooltip and as the accessibility label.
- **Choosing a unit** shows a short card (HP, AP, weapon) and a bar with only the unit's own actions (`actions` in `data/units.yaml`, plus move, fire, pound, unit view and store). An action the unit's AP can't pay for is shown unavailable (decision 245).
- **Choosing an action** puts the map in an aiming mode. It shows the range, the valid targets, how far the unit's AP take it and the AP cost under the pointer, then a preview to confirm, or Escape to cancel.
- **Right-click (web, desktop) or long-press (phone)** on the map opens the actions possible at that place for the chosen unit. A plain tap on the ground no longer gives an order.
- **Pound** is an action of its own for the mortar: one shot per order (decision 244).
- **Show what a player can't see today,** and the AI trials (item 4) can't either:
  - the order a unit has queued, and until when it waits for its weapon;
  - how full a relic's capture is.

### 1b. A unit spends only the AP it has

Decision 245 (designer, 2026-11-30): an order that costs more AP than the unit has is refused, moves included. Today such an order waits for AP, and a move goes on at the recovery rate (`planAt` and `payWhenReady` in `battle_host` and `battle_rules`). What waits for the weapon only is assumed in `Q-CBT-41`.

- **Rules and host:** refuse instead of waiting: shots, role actions, capture and push contributions, pick-ups, deploys, moves and the HQ's moves. Drop the crawl at the recovery rate from the movement cost.
- **Protocol:** `UnitPrivate.waiting` keeps only the orders that wait for their weapon.
- **`ModelAgent`:** its prompt in `model_view.dart` says a longer move goes on and an order waits for AP; tell the models a move or an order beyond the unit's AP is refused.
- **Server-managed units** (decision 228): their fire order is refused without the AP.
- **Then every screen:** choosing a battle, account, battle (map, unit card, toolbar), units, storage and shop, settings, credits. Start with screenshots of each as it is.

### 2. A battle log for players

Players read a log after a battle with the columns datetime / section / unit / action / result (designer, 2026-11-30; decisions 83 and 143, UNIT-32). `BattleLog` in `battle_stats` turns the host's log into those rows, dated by the `BattleStartTime` of the start entry, and `battle_host log <battle>` prints them for development. Still to do:

- **Fog.** A player's log must not show more than the section learned (decisions 234 and 237: no unseen shooter). What a section saw depends on its sight at each moment (`UpdateStream._visibility`), so the filter needs the battle's state: record each section's view during the battle, or replay the log on a host after it. Then each section gets its own file in `bt_battle_logs`.
- **Serving it.** A section reads its own log through the backend. Players have no access to the bucket.
- **Player names.** The rows name the player's account; the screen shows the player's name.
- **The screen.** A "Battle log" screen in the app, as part of item 1.

### 3. Units of the first test release

Decisions 242 and 243: the artillery type's first unit is the mortar, on foot and not tracked, with no `anti_tank`; the scout is a soldier on a motorbike. The other units' availability is decided for another release.

- **Data:** `data/units.yaml` follows the decisions: the scout's movement class and the mortar, once their stats (`Q-UNIT-28`, `Q-UNIT-29`) are given.
- **Free CC0 models** (gtd#536, and the proposal page, section 2):
  - **Toon Shooter Game Kit** (Quaternius, glTF): 3 animated characters, a rocket launcher and a tank.
  - **Car Kit** (Kenney): a 4×4 for the jeep and trucks for the radio. Its formats aren't checked; export it to glTF with Blender if needed.
  - **What's missing:** no motorbike in the packs read, and the scout is a soldier on one. The two styles may clash.
- **Animal teams** (`Q-SOC-20`) are an idea for later, which needs more thinking and 3D units drawn first.

### 4. AI players driven by a model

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
- **The protocol shows how full a relic's capture is.** The models can't tell how close a capture is, and players can't either (item 1).
- **The agent writes the AI-tuning log** itself: datetime, section, unit, action, result, model, time spent and order. It uses the host's ids and joins each order to its outcome in the host log, such as whether a queued shot hit. Prototype: `ai_orders.py` in the trial folder (soul 542db24).
- **Testing battles for AI runs** keep `capture.duration_s` at 300. The rules' 30-minute capture never ends in a 20-minute run.
- **A nightly runner that doesn't depend on a Claude session.** Tonight it ran as a background task of soul's session, because auto mode refused to detach a process holding the Appwrite tooling key. It needs its own key, limited to the AI accounts and testing battles, so that it can run alone.

### 5. After the right-handed migration (flutter_scene 0.25)

- **In the running app,** check that soldiers face where they walk and that the HQ faces the right way. The infantry's `frontYaw` went from π to 0 through the importer change, not from a render.
- **Regenerate `apps/dart_code_3d/visual_baselines/`** on a device. They are stale since the migration.

## Implementation Phases

The `/build` of 2026-11-30 covers item 4 and the battle-screen mockups of item 1.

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
