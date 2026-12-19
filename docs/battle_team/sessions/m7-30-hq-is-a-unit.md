# Session M7.30: The HQ is a unit; units are built by composition

**Specification:** M7 Issue 30 (`apps/battle_team/plan/milestones/m7-client.md`), decision 265, stack decision 7 as amended on 2026-12-17 (section "Units: composition, not inheritance"), Q-HQ-19, Q-HQ-20. Read HQ-01 to HQ-52 (`plan/specs/50-hq.md`), decisions 139, 177, 236, 237, 240, 262 to 264, MAP-49, and the M7.28 and M7.29 session logs first.
**Packages:** `battle_rules`, `battle_protocol`, `battle_host`, `battle_client`, `battle_stats` (only if it reads the HQ's events), `apps/battle_team` (plan, data, app) · **Branch:** `bt/m7-30-hq-is-a-unit` · **Commits:** local, one per phase, no push, no PR.
**Skills:** `vgv-ai-flutter-plugin:bloc`, `vgv-ai-flutter-plugin:testing`, `vgv-ai-flutter-plugin:internationalization`, `vgv-ai-flutter-plugin:green-gate`, `flutter_scene-idioms`.

## Why
The HQ ran on a model of its own at every layer:
- the host: `HqState` inside `TeamState`, with its own move, heal, fog watch and stream lists;
- the wire: `HqView` without `movingUntil`, sent in `hqs` and `hqsGone`;
- the client: `hqArrivals`, a side channel for the HQ's move;
- the app: `hqs`, `hqAp`, `ownHqId`, `hqOf`, and its own drawing and glide;
- the IDs: `'hq-'` decoded in 17 places.

Each feature of units was built a second time for the HQ, and the copies drifted. `_placeMark` looks only in the units, so the selected HQ has no ring. A sign-in during the HQ's move forgets the move. The HQ glides in a straight line, and the target ring stays at its goal.

The owner's report, "the HQ does not move", is the HQ-14 speed: 5 m per hour, so a 20 m move is drawn over 4 hours. That value is confirmed (decision 265). Decision 236 puts a moving unit at its goal for sight and deploying, which is why the fog opens there at once. That rule applies to every unit, and this session keeps it.

## Design
The rule of stack decision 7: one unit class, a type made of components, and inheritance only for sealed variants of one concept. Each difference between units is one of three things:
- **a value**, which goes in the data (`units.yaml`);
- **a new kind of ability**, which is a component;
- **a closed set of behaviours**, which is sealed variants inside a component.

`UnitState` and `UnitType` never get subclasses.

### Rules: `UnitType` as a set of components
`UnitType` stays the Type Object (one per entry of `units.yaml`, shared, derived per unit by `Evolution.evolve`). Its loose fields and `UnitRole` become typed, optional components. A component is present when the unit has the ability.

| Component | Values | Units |
|---|---|---|
| `movement` | profile (movement class or `push`), `apPerM`, `speedMps`, flying, sail; `blocked`: sealed `StopsBefore` (decision 240) or `EndsOrder` (HQ-12); `fallCrushes` (HQ-48) | every unit |
| `weapons` | default, allowed; absent when unarmed | all but the radio, the camp and the HQ |
| `heal` | HP, AP, `rangeM`, `earnsMoney` | medic, camp, HQ, test unit |
| `build`, `repair` | structures | engineer, test unit |
| `observe` | bonus, duration, AP, can move | scout, test unit |
| `relay`, `reports` | range | radio, scout |
| `carry` | capacity, heaviest unit | truck, boat |
| `aura` | radius | commander |
| `owner` | sealed `OwnSection`, `GuildChief`, `TeamManager` | `OwnSection` by default; camp; HQ |
| `storagePlace` | whose: the guild's, or the sections without a guild | camp, HQ |
| `life` | resurrects, leads its section, deploys free, for sale, storable, carried, healed and repaired, in the cap, placed at the team's start, eliminates its team | every unit |

- Rules ask for the component, never for `category` or the type ID. Where `units.yaml` has no key for a value (the commander's "leads its section"), the loader derives it from the category, in the loader only.
- The `actions` list stays the data's way of saying which actions a unit has, and the loader builds the action components from it and from `role`.
- The data keeps its shape. The only new keys are the HQ's (below) and those a derived value cannot cover.
- `HqSettings`, `moveHq`, `healFromHq` and `Mover.hq` go. `Mover.unit(type)` reads the movement component (the `push` profile for the HQ). The HQ's move and heal are the unit's move and heal with its components: a unit in the path ends the order (HQ-12); a fall over an edge crushes the units where it lands (HQ-48); its heal earns no money; it has no XP (Q-HQ-17).
- The `hq` entry of `units.yaml` takes the values and components of Q-HQ-19 (assumed shape, which the loader may adjust):

```yaml
  hq:                             # the team's HQ (decision 265; HQ-01 to HQ-52)
    category: hq
    base_power: 0                 # no section's (Q-HQ-19)
    owner: team_manager           # the team's; its manager orders it (HQ-05, HQ-07, HQ-09, HQ-51)
    placed_at_start: true         # at the team's starting point (HQ-01); destroyed, its team is out (HQ-18)
    storage_place: sections_without_guild   # HQ-03
    counts_in_section_cap: false
    storable: false
    movement_class: push          # moves on its own (decision 177)
    blocked_by_unit: ends_order   # HQ-12
    armor_type: hq
    hit_box_m: { width: 10, length: 10, height: 12 }   # decisions 183, 248
    base: { weight: 0, hp: 200, ap_max: 30, ap_per_m: 0.2, attack: 0, defense: 0, move_speed: 0.0013889, vision_range: 30 }   # move_speed: 5 m per hour (HQ-14)
    weapons: { default: null, allowed: [] }   # no HQ weapons (HQ-17)
    actions: [heal]
    role: { heal: 20, heal_ap: 10, heal_range_m: 20, transportable: false, healable: false }   # never healed or repaired (decision 139)
```

The `hq` block of `battle.yaml` goes. The medic's heal reach (15 m, a host constant until now) becomes `heal_range_m` on the medic, the camp and the test unit, with the same value. HQ-14, HQ-22, HQ-50 and HQ-52 point to `units.yaml` `hq`.

### Host: the HQ in the units
- **State and IDs.** `BattleState.units` holds each team's HQ, a `UnitState` placed at the team's starting point at setup (HQ-01). `TeamState` keeps only the manager, the holder and `eliminated`. A unit's owner becomes sealed: `SectionOwner(sectionId)` or `TeamOwner(team)`. The team's manager orders a team-owned unit. The compiler lists every place that assumed a section. The HQ's ID stays `hq-<team>`, made in one function and never parsed.
- **Orders.** `Move` and `Heal` serve every unit. The right-to-act check (Chain of Responsibility) asks the owner. `TransferHq` and `DelegateHq` stay, as the team manager's orders. One move and one heal remain, with their variants from the components.
- **Fog** (`FogOfWar`). The HQ is an observer like a unit: its range from its type, its eyes at its hit-box height. A team-owned unit's sight goes to every section of its team (decision 264) through the code that already sends a reporter's sight to the team. Every section of its team always knows it (MAP-49). `_hqs`, `_hqWatches`, `_hqSeenBy`, `_checkHq` and `_hqKeyOf` go.
- **Stream and views.** The HQ goes in `appeared`, `moved` (with `movingUntil`), `gone` and `ownUnits`. Its private state goes to every section of its team, and to no enemy (decision 237).
- **The rest through the unit.** Targets, damage, hit boxes, rewards (HQ-04), elimination (HQ-18 to HQ-20, from `life`), storage places (HQ-03, HQ-27: the unit with `storagePlace` for the section), relics and crushes.
- **Snapshot.** The format's version goes up by one (Q-HQ-20).

### Protocol
- `UnitView.sectionId` becomes nullable: null for a team-owned unit.
- `HqView`, `SectionView.hqs`, `TickUpdate.hqs`, `hqsGone`, `MoveHq`, `HqHeal` and `HqHealed` go. The HQ's heal is `UnitHealed`.
- `protocolVersion` becomes 3. The samples are regenerated, and the host's streams re-recorded (`battle_host/tool/record_streams.dart`).

### Client
- **`HeldView`.** No `_hqs` and no `_hqArrivals`: the HQ is among `units`, and its `movingUntil` comes as any unit's. The team's HQ is the unit no section owns (`UnitView.isTeamOwned`), never found by its ID.
- **Pre-checks.** The pre-check and `MovePreviewer` check the HQ's move and heal through the unit's code; `previewHq` goes.
- **`ModelAgent` and `model_view`** read the HQ as a unit.

### App
- **State.** `BattleState` loses `hqs`, `hqArrivals`, `hqAp`, `ownHqId`, `hqOf` and `selectedHq`. `positionOf`, `apOf` and `typeOf` read the units. The player may order a unit of his section, and the HQ when he manages it (`managesHq`).
- **Drawing.** `SceneBattleWorld` draws the HQ through `_units`: its model by type is the HQ building, with its team ring and flag. It glides along its route (`UnitRoutes`, the `push` mover). The selection ring and the target ring are sized to its hit box. The separate `_hqs`, `_hqGlides` and `_place` for HQs go.
- **Cards and actions.** The card and the action bar come from the unit's components: Move and Heal from the components, plus Hand over for the team's manager. `HqCard` stays as the card of a team-owned unit.
- **Fog.** `FogTracker` counts the HQ as one of the units whose private state the section holds: no HQ key.
- **Names.** The HQ shows as the HQ, with no drawn name (Q-HQ-19).

## Implementation Phases

### Phase 1: data and rules
**Status:** Done
**Scope:** the components on `UnitType`; the `hq` type in `units.yaml`, and the `hq` block removed from `battle.yaml`; `heal_range_m` on the medic, the camp and the test unit; `HqSettings`, `moveHq`, `healFromHq` and `Mover.hq` folded into the unit's code; category and type-ID checks moved into the loader; the specs' pointers (HQ-14, HQ-22, HQ-50, HQ-52) and Q-HQ-19.
**Files touched:** `apps/battle_team/plan/data/units.yaml`, `battle.yaml`, `plan/specs/50-hq.md`; `packages/battle_rules/lib/**`, tests.
**Acceptance criteria:** the rules' tests of HQ-10 to HQ-14, HQ-48 and HQ-50 pass on the `hq` type with its values unchanged (a 20 m move on flat grass costs 4 AP and takes 4 h); validation refuses an `hq` type with a weapon, and two types placed at the start; no `category ==` and no type ID outside `lib/src/data/`.
**Validation:** `dart analyze --fatal-infos`, `dart format`, tests with 100 % line coverage, `optimization: false` (VGV MCP `test` tool). The packages after this one build again in their own phase.

### Phase 2: protocol
**Status:** Done
**Scope:** nullable `UnitView.sectionId`; the HQ's messages, orders and event removed; protocol 3; codecs and samples.
**Files touched:** `packages/battle_protocol/lib/**`, samples, tests.
**Acceptance criteria:** JSON and binary round trips of a team-owned `UnitView`; a protocol-2 message is refused as an unsupported version.
**Validation:** as above.

### Phase 3: host
**Status:** Done
**Scope:** the HQ in `BattleState.units`; the sealed owner; one move and one heal; the fog and the stream without HQ paths; the snapshot version; the streams re-recorded.
**Files touched:** `packages/battle_host/lib/**`, `tool/record_streams.dart` output, tests.
**Acceptance criteria:**
- Every HQ test of the host passes, rewritten on the unit's orders: the manager's move and heal; another player's order refused; a unit in the path ends the move; the fall crushes; the transfer and the delegation; HQ-07 at a log-in; HQ-18 to HQ-20; the storage place.
- Every section of the team sees 30 m around the HQ and gets its HP and AP, and the enemy gets neither (decision 237).
- A moving HQ is sent in `moved` with its `movingUntil`.
- A snapshot of the previous version is refused.
**Validation:** as above.

### Phase 4: client
**Status:** Done
**Scope:** `HeldView`, the pre-check and the preview with the HQ as a unit; `ModelAgent` and `model_view`.
**Files touched:** `packages/battle_client/lib/**`, the host tests that import `battle_client` (`client_fog_test`, `battle_client_test`, `pre_check_test`, `move_preview_test`, `host_moves_test`), tests.
**Acceptance criteria:**
- The client's ground in sight equals the host's with the HQ as a unit.
- The HQ's move preview prices the path as the host does and refuses beyond its AP.
- A view built after a sign-in during an HQ move holds its `movingUntil`.
**Validation:** as above.

### Phase 5: app
**Status:** Done
**Scope:** the HQ among the units in `BattleState`, the world, the cards, the action bar and the fog; the HQ-only state and drawing removed; English and French.
**Files touched:** `apps/battle_team/lib/**`, `lib/l10n/arb/*.arb` and the generated files, tests.
**Acceptance criteria:**
- Issue 30's app criteria: the selection ring on the HQ at its size, the glide along its path, the target ring on the moving HQ.
- Widgets read state, never cubit getters (`ui-data-from-state`).
- Decision 237: an enemy HQ shows no card and no AP.
- Labelled for screen readers; French strings.
**Validation:** as above, plus the app's tests.

### Phase 6: backend and docs
**Status:** Done
**Scope:** regenerate `backend/functions/*/vendor/` (`dart run tool/vendor_packages.dart`); this session's log; the `docs/battle_team/README.md` row.
**Acceptance criteria:** the log says what to end, rebuild and redeploy before live: the running battles (Q-HQ-20), the hosts, the app, and the functions that vendor `battle_rules`. It also says what the phone check covers.
**Validation:** a clean `git status`.

## Log
- **Data and rules:** `units.yaml` has the `hq` type (decision 265), and `battle.yaml` has no `hq` block. The medic, the camp and the test unit carry `heal_range_m` 15. `UnitType` gains its components: `movement` (movement class, unit in the path, fall crushes), `heal` (out of `role`, with its reach), `life`, `owner` and `storagePlace`. `HqSettings`, `moveHq`, `healFromHq` and `Mover.hq` are folded into the unit's move and heal. `RoleActionRules.heal` takes the distance and refuses `tooFar`. The refusal `target_is_hq` is `target_not_healable`, for every type never healed nor repaired. Validation refuses a one-per-team type that `zero_hp.never_spared` misses. Rules check no category, except the zero-HP lists in the data.
- **Wire:** protocol 3. `UnitView.sectionId` is null for a unit its team owns, the HQ. `HqView`, `SectionView.hqs`, `TickUpdate.hqs`, `hqsGone`, `MoveHq`, `HqHeal` and `HqHealed` are gone, and the HQ moves, heals and is sent as a unit (`Move`, `Heal`, `UnitHealed`). A protocol-2 frame is refused (`UnsupportedVersionException`). `UnitView.sectionId` is required (`isTeamOwned` when null), and `SectionPrivate.storagePlaceId` names the section's storage place. The samples are in `test/fixtures/v3`.
- **Host:** the HQ is a `UnitState` in `BattleState.units`, placed at its team's starting point (HQ-01). A unit's owner is sealed (`SectionOwner`, `TeamOwner`), and the team's manager orders a team-owned unit. One move: a unit in the path ends the HQ's order (HQ-12), and its fall crushes (HQ-48). One heal: the reach comes from `heal_range_m`, and the HQ earns no money and no XP (Q-HQ-17). Fire, damage, rewards, storage places and elimination go through the unit, and a team is out once its HQ unit is gone (HQ-18); its units on the field are stored, its guild camp included (HQ-20). The host reads components, never a category: the commander is `life.leadsSection`, the guild camp is the guild's storage place (`storagePlaceOf`, once `portalOf`) and the unit its chief owns. Each section gets its storage place's ID. The fog keys an observer by its owner (`UnitOwner`, value-equal), and a shooter's or a prisoner's section is `requiredSectionId`, a switch on the owner. The fog watches the HQ as a unit, and its sight and private state go to every section of its team (decisions 237, 264). The stream sends it in `appeared`, `moved` (with `movingUntil`), `gone` and `ownUnits`. Snapshot format 4, and a format-3 snapshot is refused.
- **Client:** `HeldView` keeps the HQ among its units, and its `movingUntil` comes as any unit's, also after a sign-in. `OrderPreCheck.heal` serves every healer, the HQ included, with the rules' order of refusals. `previewHq`, `fireAtHq` and `hqHeal` are gone. The streams of `battle_host/tool/record_streams.dart` are re-recorded.
- **App:** the HQ is the team-owned unit (`isTeamOwned`). `BattleState` loses `hqs`, `hqArrivals`, `hqAp`, `ownHqId`, `hqOf` and `selectedHq`, and it gains `teamUnits`, `selects`, `orders`, `canAct` and `managesHq`. The world draws the HQ through `_units` as its `BuildingModel`, gliding along its route (`UnitRoutes`, `Mover.unit` with the `push` profile). Its selection and target rings are sized by `UnitBodies.reachOf` (`UnitRing`), and units deployed on its spot fan out round it, not it. The card and the bar come from its components, with Hand over for the manager; the bar shows for a unit the player orders. `FogTracker` has no HQ key. The storage place is the unit the host names (`BattleState.storagePlaceId`): store, deploy, swap and the shop use its position. The `move_hq` and `hq_heal` order strings are removed from the ARBs, and the log strings stay.
- **Assumed:** Q-HQ-13 (the storage view shows the storage place the host names: the guild's camp, else the HQ), Q-HQ-19 (the `hq` entry's shape), Q-HQ-20 (running battles ended, protocol-2 logs no longer read) and Q-HQ-21 (the HQ meets relics, captures, enemy sight and the commander's last blow as any unit, and a section without a guild swaps weapons at the HQ).
- **Deviations:** `battle_stats` reads no HQ event, but its log fixture was recorded again in protocol 3 (`dart run tool/write_fixture.dart`) because `bt_daily_stats`'s tests read it. `battle_host` depends on `meta` for `@immutable` owners.
- **Backend:** the copies under `backend/functions/*/vendor/` are regenerated (`dart run tool/vendor_packages.dart`). Nine functions vendor `battle_rules`, `battle_protocol` or the plan data: `api_keys`, `battle_host`, `battle_log`, `create_battle`, `create_war`, `daily_stats`, `end_battle`, `guild_requests` and `names`. Nothing was deployed.

**Before it runs live:**
1. End every battle still running, because a rebuilt host refuses their format-3 snapshots (Q-HQ-20). Battle 3 of test war `tw-mxqbzrfw` is already ended. A host that is not rebuilt may still simulate it.
2. Rebuild the hosts (protocol 3, snapshot format 4).
3. Rebuild the app, because a protocol-2 app cannot talk to a protocol-3 host.
4. Redeploy the nine functions listed above. Protocol-2 logs of ended battles can no longer be read by `bt_battle_log` or `bt_daily_stats`.

**Phone check:** as the manager, tap the HQ and see its selection ring at the building's size, then its card with Move, Heal and Hand over. Move it 20 m and see the path and the cost (4 AP on flat grass). Confirm, then watch the HQ glide along that path, not straight, with the target ring following it (at 5 m/h, 20 m takes 4 h). Sign out and in during the move, and see it still gliding, not set at its goal. Heal a hurt unit within 20 m of it. Hand it over to an ally, and see the bar move to their phone. On another phone of the team, see the HQ's HP and AP and the ground 30 m around it. On an enemy phone, see the HQ with its HP when it is in sight, and with no card, no AP and no bar.
