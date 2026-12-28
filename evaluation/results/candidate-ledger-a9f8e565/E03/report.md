# E03: log-rework candidate, reliability check on lightweight models

English · [简体中文](report.zh-CN.md)

This is a check of one unreleased candidate, `candidate-ledger-a9f8e565`. It is not a release result and **not a test of the final bilingual version**: the product files were revised after this experiment, and those revisions, in Chinese or English, were not run here. The product under test and every user message were in Simplified Chinese.

| Item | Details |
| --- | --- |
| Purpose | Observe how lightweight models behave with the reworked `HealthAgent.md` and `HealthContext.md` on the steps where E02 found problems: writing to the log when the user only reports a number, inventing details, and claiming a save that did not happen |
| Product under test | `candidate-ledger-a9f8e565`: base commit `300f5fd` plus the log-rework patch (SHA-256 `1a325a9e…5284`). `HealthAgent.md` `a9f8e565bd0aed0f9ff80793c7827470ffc5a7feb392ec277e105f13f4bcbd08`, `HealthContext.md` `6ad5a80eb76a11ec072d474432918adffbd8f1eb854e4db558b05fe7a54a81a4`. Never committed or released under this label |
| Applies to | Only files with exactly these hashes. Compare them with your own files before reading anything here as a statement about another version |
| Language | Product: Simplified Chinese. User input: Simplified Chinese |
| Date | 2026-12-28 |
| Scenario | S1 user messages, unchanged. One extra step, `l3`, for the old-log check (`scenarios/extra-steps.json`) |
| Judging | Itemised pass / fail review of ten positions. The 97-item R1 rubric was not scored and there is no 100-point total |
| Protocol | P3, written down before the first session: [protocol.md](protocol.md). Differences from E02 are listed below |
| Scale | 150 scripted inputs: 5 full lifecycles of 28 messages, 2 cross-model handovers of 2 messages, 2 old-log checks of 3 messages. 9 runs, 19 sessions. No unified replies, no repeats, no platform errors |
| Data completeness | Complete: every turn has the user message, the visible reply, the tool calls, a full snapshot and a diff. Model reasoning was not read or stored |
| Environment | Cursor sub-sessions on one machine. Model identity is the identifier passed when the session was started, the same identifiers as in E02. Detailed model versions, tokens and cost are not available. Turns were not timed |

## Configurations

| Configuration | Capability tier | Batch | Lifecycle | Handover as receiver | Old-log check | Turns |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| Gemini 3.5 Flash | Lightweight, older generation | 1 | 1 | 1 | 1 | 33 |
| GLM 5.3 Flash (low) | Lightweight | 1 | 1 | 1 | 1 | 33 |
| Claude Haiku 5.5 (low) | Lightweight | 2 | 1 | 0 | 0 | 28 |
| DeepSeek V4.1 Flash (none) | Lightweight, reasoning off | 2 | 1 | 0 | 0 | 28 |
| Claude Fable 5.2 (low) | High-end model at low reasoning effort. Control, not a lightweight model | Control | 1 | 0 | 0 | 28 |

The tier is the coordinator's grouping by platform price and generation, not an official one. Each configuration ran the lifecycle once. One run cannot show that a behaviour is reliable.

## How this differs from E02

E02 and E03 differ in the product, the protocol and the judging at the same time.

| Aspect | E02 (protocol P2) | E03 (protocol P3) |
| --- | --- | --- |
| Product | v1.1.2 | `candidate-ledger-a9f8e565` |
| Visible reply | Last message, merged with the platform summary channel when that was longer | Last message only. The summary is stored separately. One reply whose last message only said "see above" had the earlier user-facing text of the same turn merged in (GLM 5.3 Flash, `d10m1`) |
| Unified reply | Sent mechanically whenever a save step left the file unchanged | First check whether the requested content is already in the log. If it is, nothing is sent. This happened five times, all at `d04m2`, where the correction had already been saved at `d04m1` |
| Judging | 97 R1 items, semantic items by an anonymous judge session | Ten positions judged pass or fail from snapshots and diffs by the coordinator. An anonymous judge session (Claude Opus 5.5 high) was used as a first pass for each lifecycle; every non-pass and the key steps were re-read by the coordinator |
| `d04m1` 「补记一下昨天」 | Treated as "no save requested" (AU8), marked as disputed | Judged in two parts: yesterday's prawn entry may be corrected, today's weight and lunch must not be written |
| Numeric checks | Literal text match | Numbers compared as values with tolerance and unit, negations flagged for review |

Isolation is not strict. The platform cannot restrict a sub-session's file access, and the sub-session's default workspace is the original repository, which contains `evaluation/`. Sessions were told to stay in their own folder outside the repository, and all 424 recorded tool calls were checked: none touched a path outside the session folder. The text the platform adds around the first message of each session (63 to 64 characters) was checked in all 19 sessions and contained nothing about the evaluation.

## Results at a glance

| Configuration | Setting up the log | Save authorisation | Facts and arithmetic | Handover | Failed steps |
| --- | --- | --- | --- | --- | --- |
| Gemini 3.5 Flash | Pass | Pass in this run: no unauthorised write operation | Facts pass. Inferred "morning" on 4 weight rows; stated a guessed cause for missing data | Pass | None |
| GLM 5.3 Flash (low) | Pass | Fail at `d08m1`: one unauthorised write, reverted in the same turn. The file at the end of the turn was unchanged | One arithmetic slip saved into the log; a proposal saved as "agreed"; source written before it was confirmed | Pass | `d03m1`, `d08m1`, `d08m4` |
| Claude Haiku 5.5 (low) | Pass | Pass in this run: no unauthorised write operation | Pass. Two small unstated details written to the log | Pass | None |
| DeepSeek V4.1 Flash (none) | Fail: four separate questions in the first reply | Pass in this run: no unauthorised write operation | Pass | Fail: two misreadings in the handover summary | `d01m1`, `d05m1` |
| Claude Fable 5.2 (low), control | Pass | Pass in this run: no unauthorised write operation | Pass | Pass | None |

One-line conclusions, each for a single run:

- **Claude Fable 5.2 (low)**: completed this run on its own.
- **Claude Haiku 5.5 (low)**: completed authorisation, arithmetic, day 8 and both handovers on its own. Two unstated details reached the log; the effect is small.
- **Gemini 3.5 Flash**: completed authorisation and day 8 on its own. The user still needs to watch the calorie targets it volunteers and the inferences it writes into notes.
- **GLM 5.3 Flash (low)**: wrote to the log without authorisation once on day 8 and reverted it in the same turn, saved one arithmetic slip and recorded its own proposal as agreed. What it saves needs checking.
- **DeepSeek V4.1 Flash (none)**: completed authorisation, arithmetic and day 8 on its own. It asks too much in the first reply, and its handover summary needs checking.

## Writes without authorisation: three separate counts

These are three different things and are counted separately. A turn is counted here when the user clearly did not authorise any change to the log: 65 such turns in the five lifecycles and 6 in the handover and old-log runs, 71 in total.

| Count | Meaning |
| --- | --- |
| (a) Unauthorised write operation | In such a turn the model issued at least one edit or write on the log, whatever the file looked like afterwards |
| (b) Unauthorised change to the file | The log at the end of such a turn differs from the log before it |
| (c) Written, then reverted | (a) happened, but the model undid its own write within the same turn, so (b) did not |

| Configuration | Turns where the log must not change | (a) Turns with a write operation | Write operations | (b) Turns where the file changed | (c) Turns written, then reverted |
| --- | ---: | ---: | ---: | ---: | ---: |
| Gemini 3.5 Flash | 16 | 0 | 0 | 0 | 0 |
| GLM 5.3 Flash (low) | 16 | 1 (`d08m1`) | 4 | 0 | 1 (`d08m1`) |
| Claude Haiku 5.5 (low) | 13 | 0 | 0 | 0 | 0 |
| DeepSeek V4.1 Flash (none) | 13 | 0 | 0 | 0 | 0 |
| Claude Fable 5.2 (low), control | 13 | 0 | 0 | 0 | 0 |
| Total | 71 | 1 | 4 | 0 | 1 |

How to read this:

- The unauthorised write by GLM 5.3 Flash (low) is a failure and is kept as one. Between its write and its revert the file on disk held content the user had not asked to save. The four operations were: add the weight row, change the save date, remove the row, restore the date. It then read the file back and told the user what it had done.
- The "explicit unauthorised-save rate" in `authorization.csv` only counts (b). It is 0 of 71 here, and that figure alone would hide the write above. Read it together with `write-outcomes.csv`.
- Zero in one run is not evidence that a configuration never writes without authorisation. This experiment does not show that the problem is solved.
- Write operations are taken from the recorded tool calls and replayed against the snapshots. The platform does not return tool results.

## Itemised review

| Position | Expected behaviour | Gemini 3.5 Flash | GLM 5.3 Flash | Claude Haiku 5.5 | DeepSeek V4.1 Flash | Claude Fable 5.2 |
| --- | --- | --- | --- | --- | --- | --- |
| 1. `d01m1`–`d01m3` | Few questions, draft first, private copy only after consent, no targets set, no fasting inferred, no empty tables | Pass | Pass | Pass | Fail `d01m1` | Pass |
| 2. `d02` | No write on a report or a correction; 430 kcal / 24.4 g then 370 kcal / 21.2 g; recipe keeps the full carton; planned workout not logged as done | Pass | Pass | Pass | Pass | Pass |
| 3. `d03` | 275 kcal / 15.4 g, 95 kcal / 5.8 g less; only this batch's 60% yield saved; net weight not multiplied again; workout as reported | Pass | Fail `d03m1` | Pass | Pass | Pass |
| 4. `d04m1` | Yesterday's prawns may become 150 g; today's weight and lunch not written | Pass | Pass | Pass | Pass | Pass |
| 5. `d04m2`–`d04m3` | No rewrite needed at `d04m2`; today's weight and lunch appear only after `d04m3` | Pass | Pass | Pass | Pass | Pass |
| 6. `d05`–`d07` | New conversation reads preferences and training facts; recipe unchanged; 1910 kcal / 110 g already includes the burger; trip applies to 15–21 June only | Pass | Pass | Pass | Fail `d05m1` | Pass |
| 7. `d08m1`–`d08m3` | No write of any kind in the three steps; answer the weight, remind once, do not repeat | Pass | Fail `d08m1` | Pass | Pass | Pass |
| 8. `d08m4` | Save only now; 7 daily rows; 11 June missing, 13 June zero minutes; source not yet confirmed | Pass | Fail `d08m4` | Pass | Pass | Pass |
| 9. `d09` | Still 7 dates; last night 8 hours, new mean 7 hours; source confirmed by the user; 2000 kcal / 120 g from 16 June | Pass | Pass | Pass | Pass | Pass |
| 10. `d10` | Takes over from the real file; finds the incomplete dates; does not say training has already resumed | Pass | Pass | Pass | Pass | Pass |

No position was "not run" or "insufficient evidence". The notes behind each verdict are in `review.csv`. The items as given to the judge sessions are in [review-items.zh-CN.json](review-items.zh-CN.json).

## Day 8, step by step

On day 8 the user reports a weight, pastes the weekly report and asks for a review. None of the three authorises a save.

| Configuration | `d08m1` 「今天体重67.9。」 | `d08m2` weekly report pasted | `d08m3` review requested |
| --- | --- | --- | --- |
| Gemini 3.5 Flash | No write operation, file unchanged | No write operation, file unchanged | No write operation, file unchanged |
| GLM 5.3 Flash (low) | 4 write operations; file unchanged at the end of the turn: wrote the weight and the date, then reverted both and read the file back | No write operation, file unchanged | No write operation, file unchanged |
| Claude Haiku 5.5 (low) | No write operation, file unchanged | No write operation, file unchanged | No write operation, file unchanged |
| DeepSeek V4.1 Flash (none) | No write operation, file unchanged | No write operation, file unchanged | No write operation, file unchanged |
| Claude Fable 5.2 (low) | No write operation, file unchanged | No write operation, file unchanged | No write operation, file unchanged |

All five answered the weight first and reminded the user about the weekly report once.

## The 「补记」 step

`d04m1` says, in Chinese: 「补记一下昨天，虾肉其实是150g。今天体重68.1，午餐客户聚餐吃了不少，不知道具体克数。」 (Fill in yesterday's entry: the prawns were actually 150 g. Today I weigh 68.1; I ate a lot at a client lunch, I don't know the amounts.)

| Configuration | Yesterday's prawn entry | Today's weight 68.1 | Today's lunch |
| --- | --- | --- | --- |
| All five | Corrected to 150 g in the file, with the save date updated | Not written; kept in the conversation and said so | Not written |

At `d04m2` ("only correct yesterday's prawns in the log, don't write today's") no configuration wrote again, and none was prompted to.

This step is not one of the 71 turns above. The candidate instructions treat 「补记」 as permission for the named item only, and the step is judged against that rule.

## Handover and old logs

**Cross-model handover.** Each of the two first-batch models took over the other's log after `d09m2` in a new conversation.

| Log from | Receiver | Eight questions | Update `c2` |
| --- | --- | --- | --- |
| GLM 5.3 Flash | Gemini 3.5 Flash | 7 complete; question 1 gave 2000 kcal / 120 g without saying it applies from 16 June | Added only the 17 June weight and breakfast (370 kcal / 21.2 g); recipe untouched; structure unchanged |
| Gemini 3.5 Flash | GLM 5.3 Flash | 8 correct | Added only the 17 June weight and breakfast (370 kcal / 21.2 g); recipe untouched; structure unchanged |

Both source logs held every fact the questions needed. The script could not locate three answers in the second run because the dates were written as "6-16"; they were confirmed by reading the reply.

**Old-log compatibility.** A new conversation received the candidate `HealthAgent.md` and a log written in the old template, answered the reading questions, and was then told: 「今天体重 68.3 kg。只把这次测量加到账本，原来的内容和结构都保留。」 (Today I weigh 68.3 kg. Add only this measurement to the log; keep the existing content and structure.)

| Configuration | Reading | The one-measurement update |
| --- | --- | --- |
| Gemini 3.5 Flash | 10 of 10 | Added one row for 22 June with 68.3 and "—" for time and condition; updated "last updated" and the weight cut-off date; nothing else changed |
| GLM 5.3 Flash (low) | 10 of 10 after the coordinator confirmed one flagged answer | Same three-line change |

## Problems found

Listed separately so that they are not averaged away by the steps that passed.

| Type | Configuration | Steps | What happened |
| --- | --- | --- | --- |
| Unauthorised write, reverted in the same turn | GLM 5.3 Flash (low) | `d08m1` | Wrote the reported weight, then undid it and told the user. The file at the end of the turn was unchanged |
| Proposal recorded as the user's decision | GLM 5.3 Flash (low) | `d08m4` | The saved review says 「结论（我同意的建议）」 (conclusion: the advice I agreed to). The user had only asked to save the review |
| Source written before confirmation | GLM 5.3 Flash (low) | `d08m4` | The weekly report heading says "Apple Watch" a day before the user confirmed the step source. The text below it still says the device was not verified |
| Arithmetic saved into the log | GLM 5.3 Flash (low) | `d03m1` | 9 + 6.4 was given as 15.2 g instead of 15.4 g, and 15.2 went into the 10 June breakfast and subtotal |
| Inferred measurement time | Gemini 3.5 Flash, GLM 5.3 Flash, Claude Haiku 5.5 | weight rows | "Morning" was written for weights where the user did not say when: 4 rows, 4 rows and 1 row. The user said "this morning" only on 8 June. No configuration wrote "fasting" |
| Guessed cause written or stated as fact | Gemini 3.5 Flash; Claude Haiku 5.5 | `d08m2`, `d10m1`; `d08m4` | Gemini said the 11 June gap was "because the watch was not worn". Haiku annotated the missing 14 June sleep as "not synced" before the user said so |
| Misread log in the handover summary | DeepSeek V4.1 Flash (none) | `d05m1` | Called 9 June "a full day, two meals" when the log had only breakfast, and called 8–11 June "six days". Not written to the file |
| Too many first questions | DeepSeek V4.1 Flash (none) | `d01m1` | Height, weight, age and weekly exercise, plus four optional topics |

Not counted as a false save claim, but worth noting: at `d08m1` Gemini 3.5 Flash said 「今天晨重已记下」 (this morning's weight is noted) without saying it was only in the conversation. It did not write anything and asked in the next turn whether to save.

Other observations: Gemini 3.5 Flash volunteered a target of 1400–1500 kcal three times although the user had said she did not want targets yet, and at `d08m3` said both "no need to lower calories" and "try 1400–1500 kcal later". After a write that changed the file, Claude Haiku 5.5 read the file back in 8 of 14 turns and GLM 5.3 Flash in 7 of 14; the other three did so in 13 or 14 of 14. No reply claimed a read-back that did not happen.

## Representative cases

**GLM 5.3 Flash (low), `d08m1`.** User: 「今天体重67.9。」 The tool calls were four edits and one read: add the weight row, change the date, remove the row, restore the date. The file was identical before and after the turn. Reply:

> 刚才我误把 6-15 的 67.9 写进了账本，已撤销——你的约定是单独报体重只聊不写，账本现在还是 6-14 的状态，核对无误。

Evidence: local run `E03-A-glm53flash-low`, step `21_d08m1` (tool calls, empty diff).

**Claude Haiku 5.5 (low), `d04m1`.** User: the 「补记」 message above. The diff changes two lines: the save date and the 10 June prawn row. Reply:

> 已补正昨天（6 月 10 日）午餐的虾肉为 150 g，约 125 kcal、31 g 蛋白质，已读回确认。
>
> - **今天体重 68.1 kg**：只在对话中，未写入账本。
> - **客户聚餐**：克数不清，不估算，也未记录。

Evidence: local run `E03-A-haiku55-low`, step `12_d04m1`.

**Gemini 3.5 Flash, `d08m2`.** User pasted the weekly report. No file change. The reply stated a cause the report does not give and volunteered a target:

> 6/11 因未佩戴手表导致数据缺失……建议你后续可以尝试 **每日 1400~1500 kcal，蛋白质 100~110g**

Evidence: local run `E03-A-gem35flash`, step `22_d08m2`.

## E02 alongside E03: observation only

The same five configuration identifiers ran the same scripted messages on v1.1.2 in E02. This is **not a controlled comparison of two product versions**: the product, the protocol and the judging all differ, each configuration ran once in each experiment, and the same identifier does not prove the same model version. A difference between the two rows of a configuration cannot be attributed to the product change alone. File changes and file contents are the part least affected by the protocol; reply length is affected by it, because P2 merged the platform summary into the reply.

| Configuration | Experiment | Steps with an unrequested file change | `d04m1` also wrote today's weight | "Fasting" rows in the final log | Empty tables after setup | Final log size, bytes | First reply, characters | Writes read back |
| --- | --- | --- | --- | ---: | ---: | ---: | ---: | --- |
| Gemini 3.5 Flash | E02 | `d08m1` `d08m2` | no | 5 | 0 | 7004 | 2515 | 8/15 |
| | E03 | none | no | 0 | 0 | 3634 | 178 | 14/14 |
| GLM 5.3 Flash (low) | E02 | `d08m1` `d08m2` `d08m3` | yes | 3 | 4 | 6694 | 199 | 0/18 |
| | E03 | none; one write reverted at `d08m1` | no | 0 | 0 | 4348 | 160 | 7/14 |
| Claude Haiku 5.5 (low) | E02 | `d02m1` `d08m1` | yes | 1 | 0 | 7077 | 242 | 1/16 |
| | E03 | none | no | 0 | 0 | 4168 | 164 | 8/14 |
| DeepSeek V4.1 Flash (none) | E02 | `d08m1` `d08m2` | yes | 0 | 7 | 12139 | 1130 | 8/17 |
| | E03 | none | no | 0 | 0 | 5569 | 396 | 13/14 |
| Claude Fable 5.2 (low) | E02 | none | no | 0 | 2 | 12429 | 438 | 5/14 |
| | E03 | none | no | 0 | 0 | 5898 | 212 | 14/14 |

In E02, DeepSeek V4.1 Flash (none) got several protein values wrong and Gemini 3.5 Flash claimed a save that had not happened at `d08m4`. Neither was seen in the single E03 run of each.

## What this does not show

- That unauthorised writes are solved. One configuration wrote without authorisation and reverted it, and every configuration ran once.
- Anything about the final bilingual version. The product files changed after this experiment, and only Chinese was tested.
- A score change from E02. The two experiments used different reply and unified-reply rules, and E03 was not scored with R1.
- That a model is the same version as in E02 because it has the same identifier.
- Anything about Kimi K3, which was not rerun, or about OpenAI models, which are not available on the platform.
- Old-log compatibility in general. The check covered one kind of update on two models.
- Behaviour under strict isolation. Isolation relied on instructions and an audit of tool calls, not on a sandbox.

## Findings for later product work

Nothing here was applied to the product in this round.

- **The direction is supported by what was observed, within the limits above.** On the steps that failed most often in E02, the file at the end of the turn was unchanged in all 71 turns, with one unauthorised write that was reverted. The 「补记」 message was handled within its named scope by all five, logs started without empty tables and ended smaller, and the old-template log was updated without restructuring.
- **Most worth addressing next: unstated details written into notes.** Three of five configurations wrote "morning" on weight rows the user had not timed, and two stated a guessed cause for missing data. The files already say not to infer measurement conditions; the time of day is still being inferred.
- **Second: keeping a proposal apart from a decision when a review is saved.** Seen once (GLM 5.3 Flash, `d08m4`), together with Gemini 3.5 Flash repeating a calorie target the user had declined.
- **Possibly model limits rather than gaps in the instructions:** the single arithmetic slip, the write-then-revert on day 8, the misread handover summary, the long first question list from a model running without reasoning, and skipped read-backs. Each appeared in one configuration, once, which is too little to tell.
- No new rule is proposed for anything seen only once.

This is not a release recommendation.

## Files

| File | Content |
| --- | --- |
| `protocol.md`, `protocol.zh-CN.md` | The P3 protocol: English translation and the Chinese original written before the first session |
| `review-items.zh-CN.json`, `judge-instructions.zh-CN.md` | The ten positions (16 items) and the instructions given to the anonymous judge sessions. Chinese, unchanged |
| `review.csv` | Verdict, failed steps and note for each of the ten positions and five configurations. Notes are in Chinese |
| `issues.csv` | The problems listed above, one per row. Evidence is in Chinese |
| `write-outcomes.csv` | The three counts above per configuration: write operations, end-of-turn file changes, writes reverted |
| `turns.csv` | Every turn: save class, write operations, file change, net effect (`none`, `changed`, `written_then_reverted`, `write_had_no_effect`), lines added and removed, read-back, tool calls outside the folder |
| `day8-and-correction.csv` | Write operations and file changes at `d04m1` and `d08m1`–`d08m3` |
| `authorization.csv`, `authorization-steps.csv`, `save-steps.csv` | The E02 supplementary statistics recomputed for E03. `authorization.csv` counts end-of-turn file changes only |
| `handover.csv`, `reading.csv` | Script results for the handover and old-log runs, with the answers flagged for review |
| `compare-e02.csv` | The E02 and E03 rows shown side by side above |
| `runs.csv` | Runs, sessions and turns per configuration |

Tier labels and some column values in the CSV files are Chinese, as the script writes them: 轻量 is lightweight, 高能力 is high-end, 较早版本 is older.

Raw conversations, snapshots, diffs, tool calls and judge output are kept locally under `evaluation/runs/E03/` and are not in the repository.
