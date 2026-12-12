# Plan: host, rules and AI player after the night war

The AI war `aw-mxjod6ll` (2026-12-12, 8 maps, blue 3 sections against red 4, all sections played by Ollama models through `battle_client`'s `ModelAgent`) found the bugs and gaps below. The evidence, battle by battle, is in the night's study (`~/.bt_night_war/study.md` in the dev container). The designer answered the plan's questions the same day: decisions 251 to 258 below are theirs.

Each issue becomes a session file in `docs/battle_team/sessions/`: issues 1 to 4 are M7.22 to M7.25 (M7 Issues 22 to 25). Issue 9 is three sessions: 9a (host and accounts), 9b (client and app) and 9c (decision 258). Order:
- 1, then 4: both change `StorageRules.deploy`, `OrderPreCheck.deploy` and the storage panel. 2, 3 and 5 go beside them. One host rebuild after all five.
- 6 and 7 in parallel, then 8, which reuses 7's built map in the runner.
- 9a, then 9b and 9c. 10 at any time: the ads have no code link to 9.
- 11 last, after 6 (its map), 7 (the better agent), 9a (the `btbot` label) and the rebuild.

Each "Assumed" below goes into `95-open-questions.md` as a question with "Assumed: …", in its issue's session.

## 1. Decision 252: a deployment needs room under the section cap (host bug)

**Seen.** Battle 1, bt-ai-blue-1 at 02:06: its commander died, so its section went to storage (commander death rule). It then deployed the commander, bought 4 soldiers (5 on the field: the cap), and deployed 3 stored soldiers, all accepted: 8 units on the field with a cap of 5. Red's sections ended with 8 too.

**Cause.** `StorageRules.deploy` (`battle_rules/lib/src/storage/storage_rules.dart`) checks storage, the commander (decision 250), the lock, nearby enemies and AP, but not the cap. Only a purchase checks it (`PurchaseRefusal.noRoom`, `economy/money.dart`).

**Decision to record** (designer, 2026-12-12): *A stored unit deploys only if the section has room under its cap (UNIT-39). The commander deploys whatever the count: he counts in the cap and is the first out.* In HQ-33.

**Change.**
- `battle_rules`: `DeployRefusal.noRoom` (code `no_room`); `deploy` takes the section's active count and cap, as the purchase does.
- `battle_host`: pass the count where it calls `deploy`.
- `battle_client` and the app already refuse it: `OrderPreCheck.deploy` checks the room when `StorageCubit._checkDeploy` passes the section, and the Deploy button says "No room for one more unit". The storage panel gains the count, for example "5 / 5 on the field".
- Tests: `UNIT-39 refuses a deployment with no room left`, in the rules, on the host, in the pre-check, and in the storage cubit and panel.

## 2. Decision 251: a relic is captured as soon as its pot is full

**Decision to record** (designer, 2026-12-12): *A relic is captured the moment its team's capture pot is full. There is no capture duration. An enemy within the radius still blocks contributions and empties the pot (RELIC-06, RELIC-08); the XP is shared when the pot fills (decision 179).* It revises decisions 97, 170 and 173.

**Specs and data.** `00-overview.md`: decision 251, and decisions 97, 170 and 173 marked revised by it. `30-special-units-and-victory.md`: RELIC-05 (drop "the 30-minute capture starts once the pot is full"), RELIC-08 ("progress" is the pot), RELIC-09 (duration removed from the settings). `data/battle.yaml`: delete `capture.duration_s`. Victory (`relics_to_hold` held for `hold_s`) does not change.

**Code.**
- `battle_rules`: `actions/capture.dart`. The contribution that fills the pot captures the relic. `capturedAt` and `fullAt` go, and so does `durationS` in `data/battle_settings.dart`.
- `battle_host`: the capture event fires on that contribution. The snapshot codec drops the timer.
- `battle_protocol`: `CaptureView.capturedAt` and the event's `AddedToCapture.capturedAt` go. **This changes the wire format**: `protocolVersion` goes to 2 (designer, 2026-12-12), so a host or app not rebuilt refuses the other with `Goodbye(unsupportedVersion)` instead of misreading it. Logs, write-ahead logs and stats written in version 1 no longer read. Rebuild the hosts and the app together.
- `battle_client`: the `ModelView` text ("the relic is yours in N s") and `OrderPreCheck`.
- App: `RelicPot` and its widget lose the countdown.
- Runners: the trial and night war scripts drop `captureDuration`.
- Tests: each RELIC rule touched, by its ID.

## 3. Decision 253: a resurrected commander comes back with his default weapon

**Seen.** Battle 1: killed commanders resurrected unarmed (COMBAT-29: a killed unit drops its weapon), and the AI never re-armed them.

**Decision to record** (designer, 2026-12-12): *A commander resurrects in storage with his type's default weapon, loaded.* In UNIT-28, and COMBAT-29 notes it. Assumed: the weapon he carried still drops where he died (COMBAT-29).

**Change.** `battle_host` `SectionOrders.commanderDied` (`orders/section_orders.dart`) sets `WeaponState.forNewUnit(commander.type, combat)` instead of `WeaponState.unarmed()`. Test: `UNIT-28 a resurrected commander has his default weapon, loaded`.

## 4. Decisions 256 and 257: a unit's AP when it comes onto the field

**Today.** A bought unit arrives with a full pool, 30 AP (`ApPool.full` in `SectionOrders`, `orders/section_orders.dart`). Every deployment costs 10 AP, the commander's too (`StorageRules.deploy`).

**Decisions to record** (designer, 2026-12-12):
- 256: *A bought unit arrives with 10 AP, then recovers as usual (COMBAT-02). The test unit arrives with all its AP (UNIT-44).* In ECO-07. A new section's commander is not bought: he arrives with a full pool (decision 210).
- 257: *Deploying a stored unit costs it 10 AP, except the commander, who deploys for nothing.* It revises decision 110, in HQ-33.

**Change.**
- `data/battle.yaml`: `purchase.arrival_ap: 10`, read into the battle settings and validated on load.
- `battle_host`: a bought unit's pool starts at that value, the test unit's (`testUnitId`) full.
- `battle_rules`: `StorageRules.deploy` takes no AP from the commander (`isCommander`).
- `battle_client` and the app: `OrderPreCheck` charges the commander nothing; `StorageCubit` puts each unit's deploy cost in its state, and the storage panel shows it.
- Tests: `ECO-07 a bought unit arrives with 10 AP`, `UNIT-44 a bought test unit arrives with all its AP`, `HQ-33 the commander deploys for no AP`.

## 5. Shots accepted with an empty magazine (to investigate)

**Seen.** Battle 1, 02:38: blue soldiers shown with "rounds 0" had fire orders accepted, while 20 other shots were refused `empty_magazine`.

**Known.** `Armory.fire` refuses 0 rounds (`battle_rules` `combat/weapons.dart`). A reload refills the magazine when it is ordered, not when it ends: only `busyUntil` waits. The update stream builds `UnitPrivate.rounds` from the state and sends a diff after each tick and each accepted order. So the host likely had rounds, and the model's "rounds 0" was older than an order in the same answer (a reload before the fire) or than the last update.

**Work.** A `battle_host` test: fire down to 0, reload, fire, and read the section's update stream after each order. If the stream shows the refill, look at when `ModelView` takes its snapshot and whether it applies the answer's own orders; if it does not, fix the stream (`stream/section_views.dart`).

## 6. Relics a team cannot reach (map check)

**Seen.** Battle 5 (la_trinite): red sent 599 moves toward relic-3 (cell 820, 610), all refused `no_path`.

**Work.** In `battle_map`, a check (in `place_starts` or a test over the built maps) that every relic and every HQ start can be reached on foot from each HQ start, with `battle_pathfinding`. Run it on the 8 maps. Move any relic that fails (RELIC-28 allows walled-in relics, but a map should not start with one).

## 7. AI player (`battle_client` `ModelAgent`)

The night's main limit: the models see no terrain, and the agent cuts a move in a straight line, so rivers and towns stopped them dead. There were 907 `no_path` refusals on saint_lo_1km and 1,114 on la_trinite, and the armies met only on the 500 m map.

- **Moves along a real path.** Plan the move with the client's own `MovePreviewer` and `NavigationPathPlanner` (`pre_check/`, the app's path preview), on the built map and the delta layer. `MovePreviewer` refuses a path that costs more than the unit's AP, so the agent cuts the planned path where its AP cost reaches the unit's AP, and sends the `Move` with its path. This replaces the straight cut and its per-unit halving. It needs the built map in the runner, which reads it from `battle_map`.
- **Relics it holds.** Send no capture order for a relic the team owns or whose pot is full: 149 `already_owned` refusals in battle 1 alone. Use `OrderPreCheck`, the same check as the app, and say in the view that the order was dropped.
- **The first deploy waits for the commander.** Wait for the first snapshot that holds the section's commander before deploying. Today the first purchases are refused `commander_not_deployed` and the next round deploys again. After issue 9 a player's AI never makes that first deployment (in person only), so this wait serves the game's bots.
- Tests: a move cut where its path's AP runs out; no capture order for a relic the team owns or whose pot is full; no deployment before the commander is in the snapshot.

## 8. Images for the AI players: a top-down map

**What** (designer, 2026-12-12). Each decision sends the model a top-down map of what its section sees, beside the text view. AI-03: the image shows only what the section sees (its fog), nothing more.

**Which models.** Of the local models, gemma4:12b, gemma4:26b, gemma4:31b and gemma3:27b accept images (Ollama `vision` capability); the others stay on text. `OllamaModel` (`adapters/ollama_model.dart`) adds the image to the message's `images` (base64); the `OrderModel` port takes an optional image.

**The map**, drawn in pure Dart (`package:image`, a new `battle_client` dependency), with no GPU:
- the built map's terrain colours, water, roads and buildings, with height shading;
- the section's fog, from `GroundSight` and `FogTracker`. `FogTracker` lives in the app (`fog/model/fog_tracker.dart`) and imports the app's `FogModel` and `UnitBodies`: move the three into `battle_client` (`sight/`) with their tests first, and have the app import them from there;
- own units with their short ids, seen enemies, relics with their owner and pot, and the HQs;
- a grid labelled in metres, so the model reads coordinates off it.

Two images for the large maps: the whole map, and a zoom around the section's units. Each image is saved and named in the AI-tuning log (`ModelOrderLog`). This also shows the models the terrain the text view lacks, the other half of issue 7.

Tests: AI-03, the image shows no enemy the section does not see; a text-only model gets no image.

## 9. Decision 254: limits on players' AI

**Why.** The game earns money from ads, which only people see (issue 10). A player may let an AI play through the API (AI-03, AI-04), but must keep playing in person, in the app.

**Decision to record** (designer, 2026-12-12). It revises AI-03 and decision 157 ("only the rate of its calls is limited").
- *An account's API key works only for 24 hours after its player's last action in the game. Outside that window, the host refuses the key's orders.*
- *Within 24 hours, an account's AI may give 200 orders, plus 2 for each action its player made in person in the app.*
- *Some actions are only in person: joining a war, the section's first deployment of a battle, and firing at the enemy HQ.*
- *For an AI, a shot aimed inside the enemy HQ's hit box counts as firing at the HQ, and splash from a shot aimed outside it does not damage the HQ.*
- *An AI plays only its account's own section. The game's own AI follows the same rule: one account, one section.*
- *The game's own bots have none of these limits: the server-managed sections (AI-06) and the accounts the team runs for tests and trials.*

**Assumed.**
- A player's action is an order the host accepts from the app (origin `player`, AI-05), or joining a war. Refused orders earn nothing.
- Every order the host receives from the key counts in the 200, accepted or refused.
- The 24 hours slide: the count is over the last 24 hours, not per calendar day.
- A first-person shot is aimed inside the HQ's hit box when its aim line, before dispersion, meets that box before anything else.

**Specs and data.** `80-ai-and-automation.md`: AI-03 revised, then AI-10 the window, AI-11 the quota, AI-12 the in-person actions (with an AI's shots and splash at the HQ), AI-13 the own section, and AI-14 the exemption. `data/battle.yaml`: an `ai_limits` block (`window_h: 24`, `base_orders: 200`, `orders_per_action: 2`).

**Code, 9a (host and accounts).**
- Joining a war already needs a signed-in session (`callerOf` in `battle_backend`, the `x-appwrite-user-id` header), which an API key cannot give. Test: `AI-12 joining a war refuses an API key`.
- An AI plays only its own section already: the key identifies the account (AI-04), and the host gives it that account's section. Test: `AI-13 an API key plays only its account's section`.
- Accounts: a table `bt_ai_usage` behind a host port, `AiUsageStore`, with a memory adapter and an Appwrite adapter that pass one contract suite, as `AccountCheck` does. One row per account and host: the time of the last personal action and hourly counts of personal actions and AI orders for the last 24 hours. A host sums the account's rows when the AI connects, keeps its own counts in memory and writes its row at most once a minute, so a few orders over the quota can pass between writes. One row per host means two hosts never overwrite each other's counts. Add the table to stack/02's Appwrite data. Assumed: when Appwrite cannot be reached, the host allows the orders and logs it.
- Exemption: an Appwrite label `btbot` on the team's bot accounts. `AccountCheck.apiKey` returns the account and whether it has the label, read the way `Admins` reads `btadmin` (`battle_backend` `appwrite_rows.dart`), once per connection. Server-managed sections give orders with origin `server` and are never checked.
- Runners: the trial and night war accounts get the `btbot` label.
- `battle_host`: an `AiLimitCheck` in the order chain (`orders/order_chain.dart`). For origin `ai` and no `btbot` label, it refuses:
  - `player_away`, outside the window;
  - `ai_quota_spent`, when the quota is used up;
  - `in_person_only`, for the section's first deployment of the battle, or a shot at the enemy HQ: a `Fire` at it, a `FireAt` a position inside its hit box (decision 248), or a first-person shot aimed inside it.
  - Splash at an HQ: see decision 258 below (9c).
- Tests: `AI-10 refuses an AI order outside the 24-hour window`, `AI-11 refuses an AI order once the quota is spent`, `AI-11 a personal action adds 2 orders`, `AI-12 refuses an AI's first deployment and its shot at the HQ`, `AI-14 a btbot account has no limits`, and the store's contract suite.

**Code, 9b (client and app).**
- `battle_client`: `OrderPreCheck` knows the three refusals, so `ModelAgent` does not send them. `ModelView` tells the model what is left of its quota and which orders are its player's. The quota reaches the client in the section's view: **a second wire change**.
- App: the three codes in the en and fr texts. The app has no account screen: the settings page shows the AI's state, for example "Your AI: 143 orders left, until tomorrow 18:40 unless you play". An `AiUsageCubit` holds the orders left and the window's end in its state, from the account's `bt_ai_usage` rows (readable by their account) through a repository, and recomputes them on its own timer. The time is formatted for the locale.

**Decision 258 (9c)** (designer, 2026-12-12): *Splash damages an HQ within its radius, as it damages units (COMBAT-55), except splash from an AI's shot (decision 254).* Today no splash reaches an HQ: the splash loop of `_fireAt` (`orders/command_handler.dart`) takes only units.
- Assumed: the distance is from the landing point to the HQ's hit box (decision 248), and splash hurts any HQ in the radius, friend or foe, as COMBAT-55 does for units.
- `battle_host`: `_fireAt` adds each HQ to the splash victims, with armour `hq`, unless the order's origin is `ai` from an account without the `btbot` label. The world's bombard is unchanged.
- Tests: `COMBAT-55 splash damages an HQ in its radius` and `AI-12 an AI's splash spares the HQ`.

## 10. Decision 255: ads from Google (AdMob, AdSense)

**Decision to record** (designer, 2026-12-12): *The app shows ads from Google's network: a banner, a full-screen ad (interstitial) when a battle log opens, and rewarded ads that give goodies.* The goodies (skins, AP, bonuses) are defined later. AP and bonuses change the rules, so each needs its own decision then. Assumed: the banner sits on the battle screen, clear of the 3D view's controls.

**Code.**
- The plugin is `google_mobile_ads` (AdMob). It runs on Android and iOS only.
- App: an `ads` feature behind an `Ads` port: show a banner, show an interstitial, and show a rewarded ad that answers with its reward. It has an AdMob adapter on Android and iOS, an AdSense adapter on the web, a no-op adapter elsewhere, and a fake in the tests. Each adapter comes in by conditional import, so neither plugin compiles where it cannot run. The app provides `Ads` with `RepositoryProvider`; a `BlocListener` on the battle log shows the interstitial when it opens. No ad code reaches `battle_client` or the AI player.
- Tests: the banner on the battle screen, the interstitial when a battle log opens, the rewarded flow and its reward text in en and fr, all with the fake.
- Consent: players in France and the rest of the EEA must consent before ads are personalised. On mobile, the plugin's User Messaging Platform (`ConsentInformation`) asks for it at launch, from `bootstrap`; on the web, AdSense's own consent message.
- **Off mobile** (designer, 2026-12-12):
  - Web: assumed AdSense, through `google_adsense` (Flutter's labs package, 0.1.2). Its ad unit widget (experimental) shows the banner, and H5 Games Ads (its `h5` library, Google's Ad Placement API) show the interstitial and the rewarded ads. H5 Games Ads is a closed beta: apply with an approved AdSense account and the game on a site the owner runs. Until it accepts the site, the web shows the banner only.
  - macOS, Windows and Linux: the builds go to players, with no ads for now. Google has no ad network there, and no Flutter package covers them; a revenue system for them is researched later (hawkbee1/gtd #607). Until then, a player on a computer keeps their AI running (decision 254) without seeing an ad.
- Development shows Google's test ad units only. Real units go in at release, so the team's own devices never count impressions.
- Stack: two new plugins are a stack change, so a new record, `stack/09-ads.md`, for the designer to confirm: the plugins, their licence check, and the test ad units.
- Owner: create the AdMob account, the app's IDs (Android manifest, iOS `Info.plist`) and the ad units.

## 11. The next automated war: one section per model on each side

**What** (designer, 2026-12-12). As many sections per team as there are Ollama models. Each model plays one section in blue and one in red, so both teams field the same models.

**Models.** All but `nomic-embed-text`, which only makes embeddings: 22 models, so 22 sections a side, 44 in the war, and 220 units at the start:
- small: qwen2.5-coder:1.5b-base, starcoder2:3b, mistral:7b, qwen2.5-coder, llama3.1:8b, deepseek-r1:8b, qwen3:8b, gemma4 (8 B), gemma4_claude_code_light;
- medium: gemma4:12b, gemma4-12b-hermes, gpt-oss:20b, devstral:24b, gemma4:26b, gemma4_claude_code, gemma3:27b, gemma4:31b, deepseek-r1:32b;
- large: qwen4 (56 B), deepseek-r1:70b, gpt-oss:120b, qwen3:235b.

**Risks.**
- **Round time.** Every section waits for its turn, and switching models means loading them. Order each round by model, both sides of a model back to back, so each model loads once per round. Log each round's length.
- **Memory.** qwen3:235b needs 142 GB, gpt-oss:120b 65 GB, and deepseek-r1:70b 42.5 GB. Before the war, check that the Ollama machine loads each one. A model that cannot load sits out, logged as `model_error`, as in the night war.
- **Base models.** starcoder2:3b and qwen2.5-coder:1.5b-base are not tuned to chat, so they will likely send nothing usable. They still play.

**Runner** (`bin/war.dart` in the soul trials). The model list comes from Ollama's `/api/tags`, minus the embedding models. Each team has one section per model, and a section keeps its model for the whole war. The accounts are `bt-ai-<model>-blue` and `bt-ai-<model>-red`, with the `btbot` label (issue 9a). It runs after issues 6 (mesnil_au_grain's relics reachable), 7 (the better agent) and 9a (the label), on rebuilt hosts.

**Map and length** (designer, 2026-12-12). One battle on mesnil_au_grain, with no time limit: it lasts until a team wins (RELIC-14: only one HQ left, or all 5 relics held for 2 hours: the war's settings set `victory.hold_s` to 7200). The game's bots have none of decision 254's limits, so they fire at HQs. The runner stops when the host ends the battle; if neither team wins, it runs until stopped by hand.

## Before it runs live

- Issues 1 to 4: decision 251 changes the wire format (`CaptureView`, protocol version 2). End the battles running on the hosts first: their write-ahead logs are version 1. Rebuild both hosts (8081, 8083) and the app together. Battle logs from before no longer open.
- Issue 9a: a new Appwrite table (`bt_ai_usage`) pushed from `backend/appwrite.config.json`, and the `btbot` label on the bot accounts.
- Issue 9b: the quota in the section's view changes the wire format again: protocol version 3, the same steps.
- Push the submodules before the hawkbee pin.
