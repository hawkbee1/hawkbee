---
date: 2026-12-14
incident: model-war-mw-mxmalufh
severity: moderate
status: mitigated
---

# Model war mw-mxmalufh: rounds slowed to a stop, and a stop by hand ended the war

## Summary

The first model war (night-war plan, issue 11) ran 16 h 20 min on mesnil_au_grain, with 22 Ollama models each playing one blue and one red section. Rounds took 2 h 21, then 4 h 26, then 9 h 04. In round 3, 13 of the 22 models timed out, small ones included, because Ollama kept generating the requests the runner had already given up on. Stopping the runner by hand, so it could resume without the three largest models, closed the battle and ended the war: the runner's code did the opposite of what its comments said. Nobody was harmed and no data was lost. The armies never met, though, so the war says nothing yet about which model plays best. The runner fix is written but uncommitted, and no new war has started.

## Timeline

All times UTC.

| Time | Event |
|------|-------|
| 2026-12-13, before 20:17 | The owner rebuilds both hosts (protocol version 2). The exact time isn't logged. |
| 2026-12-13 20:17 | `model_war.sh` starts. The model check loads each of the 22 models: all load, with deepseek-r1:70b taking 84 s and qwen3:235b 99 s. |
| 2026-12-13 20:25 | War `mw-mxmalufh` is created. host-saint-lo claims battle `mw-mxmalufh-1` within 1 s, and all 44 accounts are deployed by 20:25:06. |
| 2026-12-13 22:46 | Round 1 ends after 2 h 21. deepseek-r1:70b, gpt-oss:120b and qwen3:235b time out on both sides: 40 min each (2 × 20 min). |
| 2026-12-14 03:13 | Round 2 ends after 4 h 26. The first small models of the round (qwen2.5-coder 1.5b, starcoder2, mistral) now time out too. |
| 2026-12-14 10:17 | Last order accepted. |
| 2026-12-14 12:17 | Round 3 ends after 9 h 04: 13 of 22 models time out. |
| 2026-12-14 12:38 | **Detected**, when the owner asks for the status. Ollama has only deepseek-r1:70b loaded, with 6.4 of its 45.6 GB on the GPU. A 5-token request to qwen2.5-coder 1.5b gets no answer in 2 min. |
| 2026-12-14 12:44 | The retry loop is stopped, then the runner gets SIGINT, to resume without the three big models. |
| 2026-12-14 12:45:46 | The runner ends round 4 (2 decisions) and closes the battle and the war: "closed by the runner (was running)". |
| ~2026-12-14 12:46 | The owner restarts Ollama. It's empty at 12:46:03 and answers the tiny request in 4 s. |
| 2026-12-14 12:46:22 | Resuming with `--skip` for the three big models fails: host-saint-lo turns the client away because the battle is closed, and the runner reports "Bad state: No element". The retry loop is stopped. |
| ~2026-12-14 12:55 | Cause of the closed war found, and the runner fixed (uncommitted). |

There's a gap: nothing watched the war between 20:25 and 12:38. The only progress line is written when a round ends, so the 9-hour round 3 looked the same as a healthy one until it finished.

## Impact

- **What was affected:** the model-war test only, on the local Appwrite server and host-saint-lo. No players, no live data.
- **Duration:** 16 h 20 of runner time. After about 22:46 on 2026-12-13, most of it was spent waiting on timeouts.
- **Severity:** moderate. The test produced little of what it was meant to measure, and it ended before anyone chose to end it. Nothing outside the test was touched.
- **Data impact:** none lost. The logs in `~/.bt_model_war/` are complete. Battle `mw-mxmalufh-1` is `closed`, and war `mw-mxmalufh` is over and can't be resumed.

## Root Cause

**1. Abandoned requests kept Ollama busy.** `OllamaModel` (`battle_client`, `adapters/ollama_model.dart`, built by the runner with `timeout: 20 min`) stops waiting after 20 min, but Ollama goes on generating that answer. Ollama works through requests one model at a time, so each abandoned request delays every request behind it. The three big models time out at the end of every round, so their abandoned work spills into the start of the next round, where the small models play first. That backlog grew from round to round:

| Round | Duration | Models timed out | Which ones |
|---|---|---|---|
| 1 | 2 h 21 | 3 | the 3 big ones |
| 2 | 4 h 26 | 6 | + qwen2.5-coder 1.5b, starcoder2, mistral |
| 3 | 9 h 04 | 13 | + the 7 small and medium models after them |

The big models ran too slowly to ever answer. deepseek-r1:70b had 6.4 of its 45.6 GB in GPU memory, so most of it ran on the CPU. gpt-oss:120b (65 GB) and qwen3:235b (142 GB) are larger still. The pre-war check (`_check` in `bin/model_war.dart`) only measures loading a model, so all three passed it.

**2. A stop by hand closed the war.** The header of `model_war.sh` says SIGINT "leaves the battle running", and the code comment says a battle stopped by `--hours` "stays running until --close". But `main` in `bin/model_war.dart` called `_finish` whenever the ending started with `stopped`, which covers both `stopped by hand` and `stopped: --hours`. `_finish` sets the battle to `closed` and the war to `over`. Nothing tests this runner, and the stop path had never run before.

## Contributing Factors

- **The plan's memory check tested loading, not answering.** Issue 11 lists the three big models' sizes and asks that each one load. They did, but none of them could answer within 20 min.
- **No progress between round ends.** `progress.txt` gets one line per round, so a section that timed out, or a round that ran 4 times longer than expected, didn't show until the round ended.
- **Nothing reacts to repeated timeouts.** A model that timed out in every round still got its full 2 × 20 min in the next one.
- **The resume path in `model_war.sh` dropped `WAR_ARGS`.** After a crash it resumed with only `--resume … --no-check`, which would have brought the skipped models back. It's fixed, uncommitted.
- **The runner's stop behaviour came from its comments.** The stop by hand was chosen because the comments said it was safe. The code wasn't read first.

## What the war taught about the models' play

The war reached about 13 h 50 of battle time, but **each section made only 3 decisions** in 16 h. The armies never met:

- All 220 units were alive at the end, 110 a side.
- No relic was captured.
- There were 3 fire orders, all refused `unknown_target`.

Accepted orders: 297 of 333 (blue 137, red 160). 294 of them were moves, plus 3 reloads.

| Group | Models | Result |
|---|---|---|
| No usable answer | qwen2.5-coder:1.5b-base, starcoder2:3b | 0 orders. These are base models, as the plan expected. |
| Empty answers | deepseek-r1:8b, deepseek-r1:32b | 0 orders: 10 empty answers (`FormatException` at character 1) plus timeouts. These are reasoning models, and the answer probably comes back in the thinking text, not the content. |
| Too large | deepseek-r1:70b, gpt-oss:120b, qwen3:235b | 0 orders: timed out every round. |
| Every order accepted, both sides | gemma4:26b, gemma4_claude_code, devstral:24b (29/30) | 15 orders a side. gemma4_claude_code is also fast, with a median answer time of 9 s. |
| Fast and clean, but cautious | gemma4_claude_code_light, gpt-oss:20b, gemma4 (8 B) | All orders accepted, but about half of each decision was "wait". gemma4_claude_code_light has a median answer time of 2.7 s. |
| Some refusals | qwen2.5-coder, gemma3:27b, gemma4:31b, qwen4, qwen3:8b, gemma4:12b, gemma4-12b-hermes, mistral:7b | Capture orders from outside the relic's radius (qwen2.5-coder, 10), moves over the unit's AP (12), and moves with no path (11). |

- **The blue side was refused far more than red:** 33 of the 36 refusals were blue. That's the same models on both sides, so the cause is likely the blue start: its terrain, or how far it is from the relics. This needs checking on the map.
- **Moves with no path are still there** (11). Issue 7, moving along a real path, was not done before this war.
- **Ordering each round by model works:** each section loaded its model at most twice in 3 decisions.
- **Decision speed is the real limit, more than order quality.** Even with no timeouts, a round of 19 models took about 30 min. At 5 orders per decision, the armies on mesnil_au_grain need many rounds to meet. The next war needs fewer slow models, or more done per decision, before it can rank the models by how they fight.

## Action Items

### Prevent

- [ ] Make the request timeout abort the HTTP request, and check with `/api/ps` that Ollama stops generating. References: `battle_client` `adapters/ollama_model.dart`.
- [ ] Cap each answer's length (`num_predict`), so no answer can run for 20 min. References: `battle_client` `adapters/ollama_model.dart`.
- [ ] Make the pre-war check time one real decision per model, not just its load, and leave out any model above a time budget (5 min, for example), logged in `models.jsonl`. References: `_check` in `bin/model_war.dart`.
- [ ] Leave out, by default, any model that doesn't fit in GPU memory (`size_vram` < `size` in `/api/ps` after loading). References: `bin/model_war.dart`.
- [ ] Read the answer of the deepseek-r1 models from their thinking output, or turn thinking off, so they stop returning empty content. References: `battle_client` `adapters/ollama_model.dart`.
- [ ] Commit the runner fix: a stop by hand or by `--hours` leaves the battle running, and `model_war.sh` keeps `WAR_ARGS` when it resumes. Then try a stop-and-resume once on a short battle before the next long war. References: `bin/model_war.dart` and `model_war.sh` in the soul trials.
- [ ] Do night-war plan issue 7 (moves along a real path) before the next war. References: `docs/battle_team/night-war-plan.md`.

### Detect

- [ ] Write a progress line for each section's decision (model, seconds, orders, or the error), not just one per round. References: `_run` in `bin/model_war.dart`.
- [ ] Log `/api/ps` (loaded models and their GPU share) at the start of each round. References: `bin/model_war.dart`.
- [ ] Find out why blue was refused 33 times and red 3 times, with the same models on both sides. References: mesnil_au_grain's start positions, `orders-mw-mxmalufh-1.jsonl`.

### Respond

- [ ] Skip a model for the rest of the war after 2 timeouts in a row, logged as `model_error`. References: `_run` in `bin/model_war.dart`.
- [ ] Put a short runbook in the header of `model_war.sh`: how to stop without ending the war, how to resume with `--skip`, how to end the war with `--close`, and how to clear Ollama on the Ubuntu machine (`sudo systemctl restart ollama`).

## Lessons Learned

- A timeout on the client side doesn't free the server. With Ollama it adds work, and that work grows every round.
- Loading a model proves nothing about whether it can answer in time. Measure a real decision.
- Read the code of a stop or close path before relying on it. Here the comments described the opposite of the code.
- When progress is written only per round, a 9-hour round goes unseen. Log each decision.
- 16 h gave each section only 3 decisions, so the war measured whether orders were valid and how fast models answered, not how they fight. Ranking the models needs much faster rounds.

## References

- Plan: `docs/battle_team/night-war-plan.md`, issues 7, 8 and 11
- Runner: `bin/model_war.dart`, `model_war.sh` (soul, `private/trials/bt_model_trial`, uncommitted)
- Logs: `~/.bt_model_war/`: `progress.txt`, `runner.log`, `rounds.jsonl`, `results.jsonl` (last line), `mw-mxmalufh-1.jsonl`, `orders-mw-mxmalufh-1.jsonl`, `models.jsonl`
- Battle `mw-mxmalufh-1` (closed) and war `mw-mxmalufh` (over), on the local Appwrite server
