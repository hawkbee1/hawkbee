# Next developments

What the Claude sessions of Sunday 2026-11-29 and Monday 2026-11-30 opened: `hawkbee-e0` (VS Code, hawkbee), `soul-c1` (VS Code, soul: the Battle Team AI trials) and `hawkbee-33` (Remote Control, hawkbee). Work planned before (the M7 issues, the golden tests, the benchmarks) stays in its own plans and is not repeated here.

## Decisions that gate the work

| Decision | Recorded in | Gates |
|---|---|---|
| Units of the first test release, and what unlocks the others | `Q-UNIT-27` | 3 |
| Scout on a motorbike | `Q-UNIT-28` | 3 |
| Artillery as a bazooka | `Q-UNIT-29` | 3 |
| Teams inspired by an animal, with paid skins | `Q-SOC-20` | 3 |
| Pounding a place: one shot per order, or a standing order | `Q-CBT-40` | 1, 4 |
| The interface principle "the unit, then the action, then the place" | [proposal](https://claude.ai/artifact/ADhjtx4vfue9X8CE9edYc3), section 4 | 1, 2 |
| Free CC0 models for the test release, or our own animal models first | the same page, sections 2 and 3 | 3 |
| `vescles`: keep it as a forest map, or give a new centre | `packages/battle_map/maps/README.md` | 5 |

The `Q-` questions are in `apps/battle_team/plan/specs/95-open-questions.md`.

## Before the work

**Rebuild the host image** with the seven maps, then start `host-3x2` (port 8083). The steps are in `packages/battle_host/README.md`.

## Battle Team

### 1. Orders: the unit, then the action, then the place

The designer, on 2026-11-29: the game starts to look good, but its panels and buttons don't make anyone want to play. Today a tap on the ground previews a move at once (`_tap` in `lib/battle/view/battle_view.dart`). Firing at a position is a switch, and one panel mixes the unit's state, its weapon, the planned move and seven text buttons.

- **Mockups first.** Start with the battle screen, for the designer's review, then turn it into M7 issues.
- **Choosing a unit** shows a short card (HP, AP, weapon) and a bar with only the unit's own actions (`actions` in `data/units.yaml`, plus move, fire, pound, unit view and store).
- **Choosing an action** puts the map in an aiming mode. It shows the range, the valid targets and the AP cost under the pointer, then a preview to confirm, or Escape to cancel.
- **Right-click (web, desktop) or long-press (phone)** on the map opens the actions possible at that place for the chosen unit. A plain tap on the ground no longer gives an order.
- **Pound** is an action of its own for the artillery (`Q-CBT-40`).
- **Show what a player can't see today,** and the AI trials (item 4) can't either:
  - the order a unit has queued, and until when it waits for AP;
  - how full a relic's capture is.
- **Then every screen:** choosing a battle, account, battle (map, unit card, toolbar), units, storage and shop, settings, credits. Start with screenshots of each as it is.

### 2. A battle log for players

Players read a log after a battle with the columns datetime / section / unit / action / result (designer, 2026-11-30; decisions 83 and 143, UNIT-32). The host already logs every command, refused ones included, with the events it caused (`LogEntry`, Appwrite Storage `bt_battle_logs`). Nothing turns it into readable lines yet.

- **Show the log as rows.** A prototype does it: `bin/battle_log.dart` in soul's `private/trials/bt_model_trial/` (soul 542db24).
  - **Columns:** section by player name, unit with its type, action, and result (hit or miss with damage, arrival, capture, refusal and its reason).
  - **Shots:** a shot that waits for AP shows as its own row.
  - **Left out:** the host's repeated AP re-checks.
- **Real date and time.** The log keeps only battle time, so the battle's start must be stored as a date and time. The prototype is a few seconds off.
- **Fog.** A player's log must not show more than the section learned (decisions 234 and 237: no unseen shooter). The host log holds everything, so the log has to be filtered per section.
- **Serving it.** A section reads its own log through the backend. Players have no access to the bucket.
- **The screen.** A "Battle log" screen in the app, as part of item 1. Also a host or backend command, for development.
- **Check `battle_stats` first.** Statistics and medals are computed from the same logs (decision 143), so check what reading code they can share.

### 3. Units of the first test release

This depends on `Q-UNIT-27` to `Q-UNIT-29` and `Q-SOC-20`.

- **Data:** `data/units.yaml` follows the decisions (the scout's movement class, the artillery's weapon) and the unlocking.
- **Free CC0 models** (gtd#536, and the proposal page, section 2):
  - **Toon Shooter Game Kit** (Quaternius, glTF): 3 animated characters, a rocket launcher and a tank.
  - **Car Kit** (Kenney): a 4×4 for the jeep and trucks for the radio. Its formats aren't checked; export it to glTF with Blender if needed.
  - **What's missing:** no motorbike in the packs read. The two styles may clash.
- **Our own animal models:** prototype one unit (a slug commander) in the game before making seven. Paid skins are cosmetics (SOC-27).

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

### 5. Maps

- **Keep the start-point placer.** The five 3 × 2 km maps got their HQs and relics from a script, not by hand. It is saved, outside any repository, in `/root/battle_map-start-points/`: `place_starts.dart` and `verify_starts.dart`, with their outputs.
  - **The tool:** it becomes a `battle_map` tool, with tests.
  - **The rules it follows:** open, flat ground with free room; one relic in the middle at the same push cost from both HQs; two pairs whose costs mirror each other; checked with `battle_pathfinding`.
  - **The README:** it describes those rules, but it doesn't point to the tool yet.
- **Re-centre `vescles`** if the designer gives a new centre: import it again, place its points again, and copy it again into the app and the host.

### 6. After the right-handed migration (flutter_scene 0.25)

- **In the running app,** check that soldiers face where they walk and that the HQ faces the right way. The infantry's `frontYaw` went from π to 0 through the importer change, not from a render.
- **Regenerate `apps/dart_code_3d/visual_baselines/`** on a device. They are stale since the migration.
- **`apps/battle_team/macos/Flutter/GeneratedPluginRegistrant.swift`** has plugin lines reordered by `pub get`. Commit it or restore it.
