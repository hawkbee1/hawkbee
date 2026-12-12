# Plan: host, rules and AI player after the night war

The AI war `aw-mxjod6ll` (2026-12-12, 8 maps, blue 3 sections against red 4, all sections played by Ollama models through `battle_client`'s `ModelAgent`) found the bugs and gaps below. The evidence, battle by battle, is in the night's study (`~/.bt_night_war/study.md` in the dev container). The designer answered the plan's questions the same day: decisions 251 to 258 below are theirs.

Each issue becomes a session file in `docs/battle_team/sessions/`: issues 1 to 4 are M7.22 to M7.25 (M7 Issues 22 to 25). Order: 1 to 4 together (rules and host, one wire change, one rebuild), then 5 and 6, then 7 and 8, then 9 and 10, then 11.

Each "Assumed" below is a guess to correct if wrong.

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
- `battle_protocol`: `CaptureView.capturedAt` goes. **This changes the wire format**: rebuild the hosts and the app together.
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
- `data/battle.yaml`: `purchase.arrival_ap: 10`, read into the battle settings.
- `battle_host`: a bought unit's pool starts at that value, the test unit's (`testUnitId`) full.
- `battle_rules`: `StorageRules.deploy` takes no AP from the commander (`isCommander`).
- `battle_client` and the app: `OrderPreCheck` and the storage panel show no deploy cost for the commander.
- Tests: `ECO-07 a bought unit arrives with 10 AP`, `UNIT-44 a bought test unit arrives with all its AP`, `HQ-33 the commander deploys for no AP`.

## 5. Shots accepted with an empty magazine (to investigate)

**Seen.** Battle 1, 02:38: blue soldiers shown with "rounds 0" had fire orders accepted, while 20 other shots were refused `empty_magazine`.

**Likely cause.** `Armory.fire` refuses 0 rounds, so the host's state probably had rounds: the section's private view (`UnitPrivate.rounds`) is likely not sent again when a reload ends.

**Work.** A `battle_host` test: fire down to 0, reload, wait for the reload to end, and read the section's update stream. If `rounds` stays 0, send the private view when a reload ends (`stream/section_views.dart`). If not, look at `ModelView`'s rounds instead.

## 6. Relics a team cannot reach (map check)

**Seen.** Battle 5 (la_trinite): red sent 599 moves toward relic-3 (cell 820, 610), all refused `no_path`.

**Work.** In `battle_map`, a check (in `place_starts` or a test over the built maps) that every relic and every HQ start can be reached on foot from each HQ start, with `battle_pathfinding`. Run it on the 8 maps. Move any relic that fails (RELIC-28 allows walled-in relics, but a map should not start with one).

## 7. AI player (`battle_client` `ModelAgent`)

The night's main limit: the models see no terrain, and the agent cuts a move in a straight line, so rivers and towns stopped them dead. There were 907 `no_path` refusals on saint_lo_1km and 1,114 on la_trinite, and the armies met only on the 500 m map.

- **Moves along a real path.** Plan the move with the client's own `MovePreviewer` and `NavigationPathPlanner` (`pre_check/`, the app's path preview), on the built map and the delta layer. Cut it where the path's AP cost reaches the unit's AP, and send the `Move` with its path. This replaces the straight cut and its per-unit halving. It needs the built map in the runner, which reads it from `battle_map`.
- **Relics it holds.** Send no capture order for a relic the team owns or whose pot is full: 149 `already_owned` refusals in battle 1 alone. Use `OrderPreCheck`, the same check as the app, and say in the view that the order was dropped.
- **The first deploy waits for the commander.** Wait for the first snapshot that holds the section's commander before deploying. Today the first purchases are refused `commander_not_deployed` and the next round deploys again.

## 8. Images for the AI players: a top-down map

**What** (designer, 2026-12-12). Each decision sends the model a top-down map of what its section sees, beside the text view. AI-03: the image shows only what the section sees (its fog), nothing more.

**Which models.** Of the local models, gemma4:12b, gemma4:26b, gemma4:31b and gemma3:27b accept images (Ollama `vision` capability); the others stay on text. `OllamaModel` (`adapters/ollama_model.dart`) adds the image to the message's `images` (base64); the `OrderModel` port takes an optional image.

**The map**, drawn in pure Dart (`package:image`), with no GPU:
- the built map's terrain colours, water, roads and buildings, with height shading;
- the section's fog, from `GroundSight` and the `FogTracker` logic the app uses;
- own units with their short ids, seen enemies, relics with their owner and pot, and the HQs;
- a grid labelled in metres, so the model reads coordinates off it.

Two images for the large maps: the whole map, and a zoom around the section's units. Each image is saved and named in the AI-tuning log (`ModelOrderLog`). This also shows the models the terrain the text view lacks, the other half of issue 7.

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

**Specs and data.** `80-ai-and-automation.md`: AI-03 revised, then one rule each for the window, the quota, the in-person actions, the own section and the exemption. `data/battle.yaml`: an `ai_limits` block (`window_h: 24`, `base_orders: 200`, `orders_per_action: 2`).

**Code.**
- Joining a war already needs a signed-in session (`callerOf` in `battle_backend`, the `x-appwrite-user-id` header), which an API key cannot give. Add a test that names the rule.
- An AI plays only its own section already: the key identifies the account (AI-04), and the host gives it that account's section. Add a test that names the rule.
- Accounts: a table `bt_ai_usage`, one row per account: the time of the last personal action and hourly counts of personal actions and AI orders for the last 24 hours. Both hosts share it through Appwrite. A host keeps the counts in memory and writes them at most once a minute, so a few orders over the quota can pass between writes.
- Exemption: an Appwrite label `btbot` on the team's bot accounts, read with the key when the AI connects. Server-managed sections give orders with origin `server` and are never checked.
- `battle_host`: in the order chain, for origin `ai` and no `btbot` label, refuse:
  - `player_away`, outside the window;
  - `ai_quota_spent`, when the quota is used up;
  - `in_person_only`, for the section's first deployment of the battle, or a shot at the enemy HQ: a `Fire` at it, a `FireAt` a position inside its hit box (decision 248), or a first-person shot aimed inside it.
  - Splash at an HQ: see decision 258 below.
- `battle_client`: `OrderPreCheck` knows the three refusals, so `ModelAgent` does not send them. `ModelView` tells the model what is left of its quota and which orders are its player's.
- App: the three codes in the en and fr texts. The account screen shows the AI's state, for example "Your AI: 143 orders left, until tomorrow 18:40 unless you play".
- Runners: the trial and night war accounts get the `btbot` label.

**Decision 258** (designer, 2026-12-12): *Splash damages an HQ within its radius, as it damages units (COMBAT-55), except splash from an AI's shot (decision 254).* Today no splash reaches an HQ: the splash loop of `_fireAt` (`orders/command_handler.dart`) takes only units.
- Assumed: the distance is from the landing point to the HQ's hit box (decision 248), and splash hurts any HQ in the radius, friend or foe, as COMBAT-55 does for units.
- `battle_host`: `_fireAt` adds each HQ to the splash victims, with armour `hq`, unless the order's origin is `ai` from an account without the `btbot` label. The world's bombard is unchanged.
- Tests: `COMBAT-55 splash damages an HQ in its radius` and `AI-xx an AI's splash spares the HQ`, with the rule's final ID.

## 10. Decision 255: ads from Google (AdMob, AdSense)

**Decision to record** (designer, 2026-12-12): *The app shows ads from Google's network: a banner, a full-screen ad (interstitial) when a battle log opens, and rewarded ads that give goodies.* The goodies (skins, AP, bonuses) are defined later. AP and bonuses change the rules, so each needs its own decision then. Assumed: the banner sits on the battle screen, clear of the 3D view's controls.

**Code.**
- The plugin is `google_mobile_ads` (AdMob). It runs on Android and iOS only.
- App: an `ads` feature behind an `Ads` port: show a banner, show an interstitial, and show a rewarded ad that answers with its reward. It has an AdMob adapter on Android and iOS, an AdSense adapter on the web, a no-op adapter elsewhere, and a fake in the tests. No ad code reaches `battle_client` or the AI player.
- Consent: players in France and the rest of the EEA must consent before ads are personalised. On mobile, the plugin's User Messaging Platform (`ConsentInformation`) asks for it at launch; on the web, AdSense's own consent message.
- **Off mobile** (designer, 2026-12-12):
  - Web: assumed AdSense, through `google_adsense` (Flutter's labs package, 0.1.2). Its ad unit widget (experimental) shows the banner, and H5 Games Ads (its `h5` library, Google's Ad Placement API) show the interstitial and the rewarded ads. H5 Games Ads is a closed beta: apply with an approved AdSense account and the game on a site the owner runs.
  - macOS, Windows and Linux: the builds go to players, with no ads for now. Google has no ad network there, and no Flutter package covers them; a revenue system for them is researched later (hawkbee1/gtd #607). Until then, a player on a computer keeps their AI running (decision 254) without seeing an ad.
- Development shows Google's test ad units only. Real units go in at release, so the team's own devices never count impressions.
- Stack: an Ads section in `stack/06-accounts-and-services.md`.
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

**Runner** (`bin/war.dart` in the soul trials). The model list comes from Ollama's `/api/tags`, minus the embedding models. Each team has one section per model, and a section keeps its model for the whole war. The accounts are `bt-ai-<model>-blue` and `bt-ai-<model>-red`, with the `btbot` label (issue 9). It runs after issue 7, so the war tests the better agent.

**Map and length** (designer, 2026-12-12). One battle on mesnil_au_grain, with no time limit: it lasts until a team wins (RELIC-14: only one HQ left, or all 5 relics held for 2 hours: the war's settings set `victory.hold_s` to 7200). The game's bots have none of decision 254's limits, so they fire at HQs. The runner stops when the host ends the battle; if neither team wins, it runs until stopped by hand.

## Before it runs live

- Issues 1 to 4: decision 251 changes the wire format (`CaptureView`). Rebuild both hosts (8081, 8083) and the app together.
- Issue 9: a new Appwrite table (`bt_ai_usage`) pushed from `backend/appwrite.config.json`, and the `btbot` label on the bot accounts.
- Push the submodules before the hawkbee pin.
