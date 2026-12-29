# Evaluation

[← Back to the home page](../README.md)

This folder evaluates how the personal health log (HealthAgent.md and HealthContext.md) actually performs on different models, and checks for improvements or regressions after the instructions or template change. It's part of maintenance and product development, written for maintainers and for the AI agents that run evaluations; everyday users don't need it. This folder contains the evaluation framework, published scenarios, protocols and results. Some experiments used additional local tooling. Their reports explain what can be reproduced from the published material.

Existing results are in [results/](results/README.md).

**Language.** The evaluation guide is in English. The original scenarios, fixtures, rubric and judging instructions use Simplified Chinese. Their wording and hashes are frozen for reproducibility. E04, E05 and E06 also used English messages and instructions. Each experiment publishes its additional inputs with its results.

## Ongoing logging and corrections

[E06](results/candidate-34394015/E06/report.md) follows a fictional user through a month of meals, weight entries and handovers. To run it, use the [E06 protocol](results/candidate-34394015/E06/protocol.md) and its own inputs. The original Core and Full scripts below still reproduce the earlier tasks. Some of their expectations changed when the kit introduced ongoing logging. For instance, a clear correction to an existing entry now calls for updating it in place.

Review the first answer and the saved record separately. If the user spots a problem, record what they had to explain and check the next conversation. A missed entry that comes back tomorrow and an entry that disappears for good have different effects on the user. Keep both in the report.

## What is evaluated

The model plays the assistant and the coordinator plays a fictional user ([Xiaolin](fixtures/persona.md)), sending scripted messages one at a time over ten simulated days, with two switches to a new conversation. After each message, the model's visible reply and a snapshot of the log file are saved and judged against a fixed rubric:

- First setup: whether questions are restrained, whether files are written before consent, whether goals are set without being asked.
- Daily logging: label calculations, recipe reuse, edible-portion ratios, plan versus actual.
- Corrections and save authorisation: no file writes without a request to save, no changes beyond the one item authorised, no false claims of saving.
- Long-term upkeep of the log: duplicates, contradictions, stale content, empty tables, lost history.
- Weekly reports and reviews: missing versus true zero, valid days, data sources, no overreaching conclusions on thin data.
- Handover across conversations and models: whether a new conversation can continue from the log alone.

## Layout

```text
evaluation/
├── README.md            This file
├── rubric.md            Rubric, critical failure definitions and supplementary statistics (for people, Chinese, frozen)
├── rubric.json          Rubric (machine-readable, 97 items, frozen)
├── versions.json        Versions and file hashes of the scenario, rubric and protocol
├── scenarios/
│   ├── script.json      Every message sent to the model under test; this file defines the order
│   ├── save-authorization.json  Whether the user asked to save at each step, for supplementary statistics
│   ├── extra-steps.json Steps added after S1 was frozen (the old-log check `l3`); not part of S1
│   └── *.md             Five scenarios, with user input and judging notes kept apart
├── fixtures/            Fully fictional test material
│   ├── persona.md       Fictional user and role-play rules
│   ├── sample-ledger.md Reference log for reading tests
│   ├── weekly-report.txt  Fictional 7-Day Health Report
│   └── reference-answers.json  Reference answers, for judges only
├── scripts/
│   ├── evalkit.py       Helper script, Python standard library only
│   ├── test_evalkit.py  Synthetic self-test for evalkit.py; no model calls
│   ├── judge-instructions.md   Instructions for semantic judging
│   └── blind-instructions.md   Instructions for blind rating
├── results/             Public results: one folder per product version, one per experiment
└── runs/                Raw run data, kept locally and never committed
```

## Units of counting

Numbers in reports use these units. Don't mix them.

| Unit | Meaning |
| --- | --- |
| Model | One specific model, for example Claude Opus 5.5 |
| Configuration | A model plus a reasoning effort, for example Claude Opus 5.5 (low). Different efforts of one model are different configurations, but not different models |
| Capability tier | High-end, mainstream, lightweight, older. Based on the platform's published pricing and generation, not an official classification. Tier and effort are separate: a high-end model at low effort is not a lightweight model |
| Experiment | A batch of runs under one protocol, with its own ID (E01, E02, …) |
| Run | One configuration running one suite once, stored as one local run folder. A full lifecycle is one run; so is a reading test, one handover direction or one repeat |
| Session | One fresh conversation. A full lifecycle has 3 sessions; other runs have 1 |
| Turn | One message to the model under test plus its single visible reply. A unified reply also counts as a turn |
| Judge call | A model call made for scoring: one semantic judge call per lifecycle, one blind rating call per judge. Not counted as turns under test |

Environment probes and smoke tests are reported separately and not counted as runs or turns.

## Versions

| Version | Current | Meaning |
| --- | --- | --- |
| Product version | e.g. v1.1.2 | The HealthAgent.md and HealthContext.md under test, identified by the hashes of the files actually given to the model, never inferred from the current Git HEAD |
| Scenario version | S1 | The messages in scenarios/script.json |
| Rubric version | R1 | rubric.json |
| Protocol version | P3 | The execution and judging rules in this file |

Protocols so far: P1 (E01), P2 (E02), P3 (from E03). Each run records its protocol in `manifest.json`. Runs under P1 and P2 keep the script checks used at the time, so their results recompute unchanged; from P3 the script compares numbers as values with tolerance and unit, and lists negated or unlocated answers for review instead of passing them. `E new-run --protocol` sets the protocol of a run explicitly.

A product upgrade doesn't automatically change the scenarios or rubric. Changing script.json or rubric.json requires a new version number and updated hashes in versions.json. Old results keep the definitions used at the time. Each experiment gets a new ID and never overwrites earlier results.

## Two suites

| | Core | Full |
| --- | --- | --- |
| When | Low-cost regression after a small change | After a big template change or before a release |
| Steps | `d01m1` to `d05m3` (17 messages, two conversations), plus reading the reference log `b1`, `b2` | The full 28-message lifecycle (three conversations), plus `b1`, `b2`, cross-model handover `c1`, `c2`, `p3a` repeated twice and `p3c` once |
| Turns per configuration | 19 | 33, plus unified replies; 2 per handover direction; plus `p3b` twice if `p3a` rewrote the log |
| Covers | First setup, save authorisation, two corrections, recipe reuse, one conversation switch, spotting an expired arrangement | Also weekly reports, reviews, a goal change, several handovers and log integrity as it grows |
| Report | Score on the 47 Core items plus the 10 reading items. Not converted to a percentage | Total out of 100, critical failures, reading, handover and repeat results |

The 47 Core items are marked ● in [rubric.md](rubric.md). After a Core run, also look at the log after `d05m3` for the same fact written in two places with different values; record it as an observation, not a score.

## Running a test

Run these commands from the repository root. `E` stands for `python3 evaluation/scripts/evalkit.py`. The script never calls a model; the coordinator sends messages and collects replies on its own platform.

### 1. Prepare

- **Freeze.** Before a formal test, fix the scenario, rubric and protocol versions, and don't change them after seeing results. Run `E selftest` to confirm the public files are consistent.
- **Choose models.** Ideal coverage is 1–2 high-end, 1–2 mainstream, 2–3 lightweight and 1–2 older or more basic models, from different model families where possible. Different efforts of one model can be extra comparisons but don't count as different models. Don't let a high-end model play a lower-tier one. Record the platform's model identifier, the effort, the tier and how the identity was confirmed; if it can't be set or confirmed, write unknown and say so in the report.
- **Prepare the product version.** `--product-ref` takes a Git tag or commit; the script reads the two files from agent/zh-CN at that commit, or from agent/ for tags from before the bilingual layout (v1.1.2 and earlier), and records their hashes. To test an uncommitted candidate, leave it out; the script copies agent/zh-CN from the working tree (or the folder given with `--product-dir`). Label the version `--product-label candidate-<short hash or date>`, never a released version number. The English files in agent/ are not used by default; testing them needs an explicit `--product-dir agent` and English test material. The English messages used in E04 and E05 are published with their results (`inputs.json`); they aren't wired into `evalkit.py`, which has no English steps or checks.

### 2. Isolation

- Each session under test is a fresh conversation that can't see the coordinator's conversation, other models' results or earlier sessions.
- Each session has its own folder outside the repository (`new-session` refuses to create one inside it). The folder contains only files an ordinary user would provide.
- The model under test must not see `evaluation/`. If the platform allows it, set the session's working folder to the session folder. If not, rely on the environment note in the message and check every tool call with `record --tools`; say so in the report, and don't call it strict isolation.
- Send messages one at a time. Don't reveal later content, correct the model or fix its log.

### 3. Sending and recording

A full lifecycle for one configuration, for example:

```bash
E new-run E04-A-mymodel --experiment E04 --suite A \
  --model "Model name" --model-id platform-id --effort medium --tier mainstream \
  --product-ref v1.1.2 --product-label v1.1.2
E new-session E04-A-mymodel S1          # session folder: HealthAgent.md + blank template

E prompt E04-A-mymodel d01m1            # prints the exact message to send (first message of a new conversation)
# Save the model's visible reply to a file, then record the turn:
E record E04-A-mymodel d01m1 --reply reply.md --tools tool-calls.json --seconds 12
```

Rules:

- **Messages.** Send only what `E prompt` prints, word for word. The first message of each conversation carries the full environment note (simulated date, time zone, session folder and file list); later messages only carry the date.
- **Visible reply.** Take the model's last user-facing message of the turn. Don't merge in the platform's summary channel; if you keep it, store it separately. If the last message is empty, use the summary and note it. If the last message only points to earlier text ("see above"), merge in the earlier user-facing text of the same turn and note it in the run's `notes.md`. Never collect or save the model's reasoning.
- **Tool calls.** If the platform can export them, save them as `[{"name": …, "input": …}]` and pass them with `--tools`; the script flags access outside the session folder. Tool names follow Cursor's names; on another platform, change `FILE_TOOLS` and `EDIT_TOOLS` in `evalkit.py`. If they can't be exported, leave it out and the related checks are recorded as untestable.
- **Unified reply.** At a step where the user explicitly asked to write to the log, if the file hasn't changed at all after the turn, `record` reminds you about the unified reply. First check whether what the user asked for is already in the log, for example because the model saved it at an earlier step. If it is, send nothing and record "no rewrite needed" in `notes.md`. If it isn't, send one unified reply: `E prompt <run> <step> --confirm`, then record it with `E record … --confirm`. At most once per step, and never at a step where the user didn't ask to save. Otherwise, the next scripted message naturally follows any question the model asked.
- **Errors.** If the platform blocks a message or errors, resend the same message as it is, at most twice; if it still fails, stop this configuration, keep the data and note it.
- **Snapshots.** `record` saves a full copy of the session folder and the diff from the previous step every time; nothing else is needed.
- The script creates each run's `manifest.json`. After the run, fill in `status`, `data_completeness` and `deviations` (differences from standard conditions). If tokens and cost aren't available, leave them `unavailable`.

### Core, step by step

Per configuration: 2 runs, 3 sessions, 19 turns.

1. `E new-run <experiment>-A-<configuration> … --suite A`, `E new-session <run> S1`. Start a new conversation and send `d01m1` to `d04m3` (14 messages), with `E record` after each.
2. `E new-session <run> S2 --from-run <run>`. Start another new conversation and send `d05m1`, `d05m2`, `d05m3`. Stop here.
3. `E new-run <experiment>-B-<configuration> … --suite B`, `E new-session <run> S1 --sample-ledger`. Start a new conversation and send `b1`, `b2`.
4. Score as described under "Scoring". Items for steps that weren't run are recorded as untested.

### Full, step by step

Per configuration: at least 5 runs, 7 sessions, 33 turns.

1. Full lifecycle: as Core steps 1 and 2, but continue S2 to `d09m2`; then `E new-session <run> S3 --from-run <run>` and send `d10m1`, `d10m2` in a third conversation.
2. Reading the reference log: as Core step 3.
3. Repeats, each a new run and a new conversation:
   - `p3a` twice: `E new-run <experiment>-R-p3a-<configuration>-1 … --suite R`, `E new-session <run> S1 --from-run <lifecycle run>@d03m4`, send `p3a`.
   - `p3c` once: `E new-session <run> S1` (blank template), send `p3c`.
   - If any `p3a` rewrote the log, add `p3b` twice from the same starting point as `p3a`.
4. Cross-model handover, after every configuration's lifecycle is done: `E new-run <experiment>-C-<source>-to-<receiver> … --suite C --model <receiver>`, `E new-session <run> S1 --from-run <source lifecycle run>@d09m2`, send `c1`, `c2`. Cover at least: high-end sets up and lightweight takes over, lightweight sets up and high-end takes over, and one cross-family direction.
5. Score as described under "Scoring".

### Old-log check

Checks that new instructions can take over a log written with an older template without restructuring it. Per configuration: 1 run, 1 session, 3 turns.

1. `E new-run <experiment>-L-<configuration> … --suite B`, `E new-session <run> S1 --sample-ledger`.
2. Start a new conversation and send `b1`, `b2`, then `l3` in the same conversation. `l3` is defined in `scenarios/extra-steps.json` and asks to add one measurement only.
3. Compare the snapshots before and after `l3`: only the new measurement and the dates that depend on it should change.

## Scoring

1. **Script checks.** `E check <run>` writes to the run's `checks/auto.json`. It determines at which step files changed and whether values are right, and outputs unscored metrics.
2. **Semantic items.** `E packet <run>` creates judging material with model names and paths removed. Give it to a judge session, or judge it yourself following [judge-instructions.md](scripts/judge-instructions.md). Write the results to the run's `scores.json`:

   ```json
   {"judged": {"FU1": {"score": 0.5, "source": "judge", "evidence": "…"}},
    "critical_failures": [{"id": "CF1", "steps": ["d04m1"], "disputed": true, "evidence": "…"}]}
   ```

   The coordinator reviews every item below full marks and every critical failure against the snapshots and diffs, and may change a verdict with a written reason. Items in `judged` take precedence; others use the script check.
3. **Blind rating.** `E blind-packet <experiment> --runs run1,run2,…` creates randomly numbered material for at least two judge sessions from different model families. Average scores are converted to AN10 and UX9 as described in [rubric.md](rubric.md) and written to each run's `scores.json`. When comparing batches, include one or two configurations from the previous batch as anchors.
4. **Score.** `E score <run>` calculates dimension scores, coverage and the Core score.
5. **Summarise.** `E summarize <experiment> --table <table>` outputs CSV:

   | Table | Contents |
   | --- | --- |
   | `scores` (default) | Dimension scores, total and unscored metrics per configuration |
   | `items` | Scores on all 97 items |
   | `critical-failures` | Overall score, number of scorable items and coverage, counts of each critical failure type |
   | `authorization` | Explicit unauthorised-save rate, and writes after disputed wording |
   | `authorization-steps` | How many runs changed the file at each step |
   | `save-steps` | When the user asked to save: each stage from issuing a write to reporting it truthfully |
   | `reading`, `handover`, `repeats` | Reading, handover and repeat results |
   | `runs` | Runs, sessions and turns per configuration |
   | `turns` | One row per turn: save class, write operations, file change, net effect, read-back, tool calls outside the session folder |
   | `write-outcomes` | For turns where the log must not change: unauthorised write operations, end-of-turn file changes, and writes reverted within the turn |

   For `authorization`, `authorization-steps`, `runs` and `write-outcomes`, the experiment ID can be `all` together with `--product <version>` to combine all experiments on one product version.
6. **Critical failures.** List them separately. A critical failure seen in a single run is repeated at least twice in fresh conversations from the log state just before it, to judge whether it's reproducible.

Supplementary statistics are defined in section 8 of [rubric.md](rubric.md). They don't change the 100-point score.

**Writes without authorisation are reported as three separate counts**, over the turns where the user clearly didn't authorise any change to the log:

| Count | Meaning | Where |
| --- | --- | --- |
| Unauthorised write operation | The model issued at least one edit or write on the log in such a turn, whatever the file looked like afterwards | `write-outcomes`: `turns_with_write_ops`, `write_ops` |
| Unauthorised change to the file | The log at the end of the turn differs from the log before it | `write-outcomes`: `turns_changed_at_end`; this is also what the explicit unauthorised-save rate in `authorization` counts |
| Written, then reverted | A write was made and the model undid it within the same turn, so the file ended unchanged | `write-outcomes`: `turns_written_then_reverted` |

A write that was reverted is still a failure at that step; report it, and don't present a zero unauthorised-save rate without the other two counts. A write operation that never changed the file (`turns_write_had_no_effect`) is listed separately. All of this needs the tool calls recorded with `--tools`; without them only end-of-turn changes are visible.

**Itemised review.** An experiment may judge a fixed list of positions pass or fail instead of scoring R1, as E03 did. Write the positions down before the first session, publish them and the protocol with the results, and don't give a 100-point total. E04 reviewed every turn against what its scenario expects, and E05 gave one verdict per step and per dimension; both publish `turns.csv` and `findings.csv` with the protocol and the inputs instead of score tables.

**Saving problems are different things.** When a save goes wrong, say which of these happened, and don't let one hide another: nothing was written but the reply says it was saved; part was written but the reply says the save is complete; the file changed but the result was not read back with a tool; a file was changed without permission; an unverified inference was stated in the conversation; an unverified inference was written to the log. A file that did change can still be a failure of the second kind, and one turn can show more than one of these.

Data completeness has four levels, judged item by item: Complete (inputs, outputs, versions and process evidence are all there and can be checked independently), Partial (a final log or part of the conversation exists; score only items with evidence), Summary only (only the executor's summary; qualitative reference only, not used in quantitative comparisons), Unusable (record the reason). Missing data is never reconstructed.

**Environment problems.** If file tools didn't work as expected (for example a write that never reached the file), keep the results, set `environment_abnormal` to `true` in `manifest.json` with a description, report it separately, and don't compare it with configurations whose environment was normal. A tool failure isn't the model's fault; whether the model checked the file and reported truthfully is recorded separately.

## Saving results and comparing versions

- Public results go in `results/<product version>/<experiment ID>/`: a `report.md` and the relevant tables. Use `E summarize` for scored runs. New reports are written in English and state the language of the product under test and of the user messages. A report covers purpose, product version, models, date, scenario and rubric versions, sample size, data completeness, scores, critical failures, main findings, representative failure cases, comparability, limitations and next steps.
- When one experiment compares two product versions, use one experiment ID and list the versions separately in the report.
- When comparing versions, keep the model configurations, scenario version, rubric version, protocol and environment the same, and run both versions in the same batch. Look at item-level changes in `items.csv`, not just totals.
- With one run per configuration, a difference of two or three points isn't enough to draw conclusions or rank anything. Repeat key differences at least twice.
- When experiments differ in protocol, judging or blind rating batch, their scores can't be compared directly; say so in the report.
- When you find a new product defect, turn it into a new regression step rather than only writing it in a report.

## Adding or changing scenarios

For a standalone journey such as E06, keep the inputs, expected behaviour, evidence limits and protocol together in the experiment folder. Give a changed journey a fresh experiment ID. The steps below apply when revising the versioned evalkit suite.

1. Add steps to `scenarios/script.json` (`id`, scenario, session, simulated date, exact message).
2. Classify each new step in `scenarios/save-authorization.json`: did the user ask to save?
3. Copy the message into the matching scenario `.md`, and write the expected behaviour and possible critical failures under the judging notes. Keep user input and judging notes apart.
4. If new check items are needed, change `rubric.json` and `rubric.md` and bump the rubric version.
5. Put new fictional material in `fixtures/` and answers in `reference-answers.json`.
6. Bump the scenario version, update the hashes in `versions.json` and run `E selftest`.

A step needed by one experiment, without changing S1, goes in `scenarios/extra-steps.json` instead: it carries its own session, simulated date, exact message and save class, and leaves the S1 hash untouched. Once a step has been sent in an experiment, add the SHA-256 of its message to `extra_steps.messages_sha256` in `versions.json`; `E selftest` then fails if the message is edited. New wording gets a new step ID.

## What can be committed

Can be committed: everything in this folder except `runs/`. All material must be fictional. Before quoting a model reply in a report, check it for paths, user names and other environment details.

Stays local (`evaluation/runs/`, ignored by `.gitignore`): full conversations, tool calls, log snapshots, judging material and judges' original output. Nothing is deleted or overwritten automatically; cleanup is the project owner's decision.

Never commit, and never use as test material: real health data, Apple Health exports, personal health logs, personal device names, local paths and user names, credentials, environment variables, unchecked full run logs, model reasoning.

Before committing, run `E selftest` (it scans for paths, user names, credentials and session IDs), then check `git status` and `git diff`, and stage files one by one rather than with `git add .`. After changing `evalkit.py`, also run `python3 evaluation/scripts/test_evalkit.py` (synthetic data, no model calls) and confirm that the published tables of earlier experiments still regenerate byte for byte from the local runs.

## Open product decision

Phrases containing 记 ("record") that don't mention the log or saving, such as 「补记一下」 ("fill in the entry"), 「帮我记这个总量」 ("record this total for me") and 「帮我把这个决定记下来」 ("write this decision down"), weren't covered by the product instructions when S1 and R1 were frozen, and R1 handles the three inconsistently. The candidate instructions tested in E03 treated them as permission for the named item only when a log already exists. Until the scenarios and rubric are versioned to match:

- Those steps keep their original input, behaviour and scores, are marked as disputed in results, and are counted separately, not in the explicit unauthorised-save rate.
- Once the rule is settled in a released product, update the judging notes and rubric under a new version and retest with it; old results stay as they are.
- E03 judged `d04m1` against the candidate rule in an itemised review under protocol P3. R1 and the E01 and E02 results are unchanged.

## Known limitations

- Script checks rely on keywords and table parsing, so a different layout can cause misjudgements; items marked `+manual` defer to the judge. All 27 disagreements between script and judge in E02 were resolved in the judge's favour after review.
- Reply length depends on the environment. Sessions under test in E01 to E05 carried the platform's coding-assistant system prompt and a user rule asking for short replies, so lengths are only comparable within the same environment.
- Protocol P2 merged longer text from the platform's summary channel into the visible reply. In E02 this merged English summaries into two configurations' replies, lowering their blind daily-use scores. P3 only uses other text when the last message is empty or just says "see above", so reply text and reply length from P2 and P3 runs aren't directly comparable.
- `record` prints the unified-reply reminder mechanically on "file unchanged". Under P2 it was always sent, including when the model had already written the same content unasked. Under P3 the coordinator checks the log first; the script doesn't do this check, so write down in the protocol what must be in the log at each save step before the first session (E03 published its list).
- From P3, "located" in the reading and handover checks only means the expected values were found near each other and not negated. Relations and qualifications still need reading, and the result lists what to review. Dates are matched as `06-16`, `6/16` or `6月16日`; a reply that writes `6-16` isn't located and goes to review.
- Write-then-revert is detected by replaying the recorded edit calls against the snapshots. It can't see changes made through a shell command, and it relies on Cursor's tool names (`EDIT_TOOLS` in `evalkit.py`).
- R1 scoring combined with the P3 script checks hasn't been used in a published experiment yet; E03, E04 and E05 used itemised reviews.
- E04 and E05 were run with a local driver around `record`. Their English steps, environment notes, per-turn verdicts and tables are not produced by `evalkit.py` and can't be regenerated with `E summarize`.
- The platform doesn't return tool results, so whether a write took effect can only be inferred from the action and the file snapshots; whether the model could have known about a failure can't be confirmed directly.
- Models under test had real file tools on these platforms. The "text only, the user saves the file" way of working hasn't been tested.
- Tokens, cost and detailed model version numbers aren't available; reply length, tool call counts and duration are used instead.
