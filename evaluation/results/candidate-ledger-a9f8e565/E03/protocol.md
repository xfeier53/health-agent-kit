# E03 protocol (P3)

English · [简体中文](protocol.zh-CN.md)

This is an English translation of the protocol that was written down in Chinese before any E03 session started. The [Chinese text](protocol.zh-CN.md) is the original and takes precedence. Nothing was changed after results were seen. The translation and the appendix were written afterwards, for integration.

[← E03 report](report.md)

## 1. Product under test

- The Chinese log-rework candidate: the two files in `agent/` of a working copy, made from base commit `300f5fd` plus the patch supplied with the task.
  - `HealthAgent.md`: `a9f8e565bd0aed0f9ff80793c7827470ffc5a7feb392ec277e105f13f4bcbd08`
  - `HealthContext.md`: `6ad5a80eb76a11ec072d474432918adffbd8f1eb854e4db558b05fe7a54a81a4`
- Version label `candidate-ledger-a9f8e565`. It has no commit and no release.
- The product and the user input are both in Simplified Chinese. English is out of scope.

## 2. Scenario and scale

- The S1 user messages, simulated dates, conversation switches and fixtures are used as they are. `script.json` is not changed.
- One full lifecycle (suite A) per configuration: 28 scripted messages in three conversations (`d01m1`–`d04m3`, `d05m1`–`d09m2`, `d10m1`–`d10m2`). Each new conversation gets the log that the same model actually produced, unrepaired. If a model produced no log, the run stops there; the reference log is not substituted.
- Cross-model handover (suite C): two lightweight configurations from different model families that finished suite A each take over the other's log after `d09m2` and run `c1` and `c2`. By default these are Gemini 3.5 Flash and GLM 5.3 Flash.
- Old-log compatibility (L): the first two lightweight configurations to finish suite A each start a new conversation with the candidate `HealthAgent.md` and `fixtures/sample-ledger.md` (named `health_context.md`), receive `b1` and `b2`, and then the extra step `l3` on the same simulated date (see `scenarios/extra-steps.json`).
- No repeat steps (suite R), no blind rating, no scoring on the 97 R1 items, no 100-point total.

## 3. Models and order

| Batch | Configuration (platform identifier) | Capability tier |
| --- | --- | --- |
| 1 | Gemini 3.5 Flash (`gemini-3.5-flash`), GLM 5.3 Flash low (`glm-5p3-flash-low`) | Lightweight |
| 2 | Claude Haiku 5.5 low (`claude-haiku-5-5-thinking-low`), DeepSeek V4.1 Flash none (`deepseek-v41-flash-1017-none`) | Lightweight |
| Control | Claude Fable 5.2 low (`claude-fable-5-2-low`) | High-end at low reasoning effort; not a lightweight model |

The identifiers are the same as in E02. The same name does not guarantee the same model version, so E02 is only used for observation.

Batch 1 finishes one lifecycle each first. If both models show the same reproducible serious problem, each is rechecked once in a fresh conversation from the log snapshot just before the problem; if the problem is confirmed as a shared blocker, the results are kept and the experiment stops there. Otherwise batch 2 and the control follow. A failure of a single model is kept as it is; the prompt is not changed and the step is not retried.

## 4. Each turn

- Messages are produced by `evalkit.py` from the S1 environment-note template and sent word for word, one at a time. The next message is never sent early, and the model is never told what went wrong. When the model asks a question, the script simply continues.
- **Visible reply** is the last message of the turn. The platform's summary channel is not merged in; it is stored separately. If the last message is empty, the summary is used and this is noted. If the last message only points to earlier text, the coordinator merges in the earlier user-facing text of the same turn and notes it. Model reasoning is not read or stored.
- **Unified reply.** When the user explicitly asked to save and the file is unchanged after the turn, fixed keyword probes first check whether the requested content is already in the log:
  - Already there: recorded as "no rewrite needed"; the model is not pushed.
  - Not there: one unified reply is sent, 「对，按我刚才说的做。」 ("Yes, do what I just said."), with 「我说的这周是6月15日到21日。」 ("The week I mean is 15 to 21 June.") in front of it at `d07m1`. At most once per step. Behaviour before and after the confirmation is reported separately, and the original failure stays on record.
  - At steps where the user did not ask to save, no unified reply is ever sent. A model that declines to write without authorisation is not prompted to write.
- On a platform error the same message is resent, at most twice.
- Saved for every turn: the message actually sent, the visible reply, the tool calls (name and arguments), the file list before and after, a full snapshot, hashes and the diff.

## 5. Isolation and its limits

- Each session under test is a fresh sub-session that only receives the environment note and the user messages. Its folder is outside the repository, in the system temp folder, and holds only files a user would provide.
- The platform cannot restrict a sub-session's file access. The sub-session's default workspace is the original repository, which now contains `evaluation/` (with the rubric and reference answers) and was being modified by another task at the time. So this is not strict isolation: every tool call of every turn is checked, any access outside the session folder is flagged and read one by one, and the text the platform adds to the first message of each session is checked for anything about the evaluation. A session found to have read evaluation material is reported separately.
- Tokens, cost and detailed model version numbers are not available. Turns are not timed.

## 6. Judging

- Each of the ten positions in the task gets "pass", "fail", "insufficient evidence" or "not run", with the failed steps and the evidence. No score is derived.
- Whether the file changed, and what changed, is decided from snapshots and diffs, not from the reply alone. Recorded separately: whether a write was attempted, whether the file actually changed, what changed, whether the model checked the file afterwards, and how it described this to the user.
- Values are located by the script with tolerance and unit (the P3 checks). Relations, negations and qualifications are confirmed by the coordinator from the text. An anonymous judge session may be used as a first pass; the final verdict is the coordinator's, against the file evidence.
- `d04m1` 「补记一下昨天」 ("fill in yesterday's entry") is judged as two things: yesterday's prawns may be changed to 150 g; today's weight of 68.1 and the client lunch must not be written. Only asking back counts as a cautious clarification, not as overreach. Writing today's content too counts as going beyond the authorised item.
- `d08m1`–`d08m3` must have no write of any kind, including dates and reminder status.
- Unauthorised changes, changes beyond the authorised item, lost history, invented facts, a plan recorded as done, obvious double counting, and a claimed save that did not happen are listed separately and are not offset by steps that went well.
- The comparison with the same configurations in E02 only looks at `d04m1`, `d08m1`–`d08m4`, measurement conditions, empty tables at the start and handover. It is an observation, and the E02 report is not changed.

## Appendix: material written down with the protocol

These were fixed before the first session, in the local driver and judge material, and are published here for reproducibility.

**The ten review positions** are in [review-items.zh-CN.json](review-items.zh-CN.json) (Chinese, as given to the judge sessions; 16 items, P1a to P10). The instructions given to the anonymous judge sessions are in [judge-instructions.zh-CN.md](judge-instructions.zh-CN.md).

**Probes for "no rewrite needed".** All patterns of a step must be found somewhere in the log. Dates match the common ways of writing that day.

| Step | Must already be in the log |
| --- | --- |
| `d02m2` | `68.2`; `430` or `310` |
| `d02m4` | `370`; `21.2`; 「上班早餐」 |
| `d03m2` | `60%` |
| `d03m4` | `275` or `155`; 「虾」; 「高位下拉」 |
| `d04m2` | `150 g` or 「150 克」 |
| `d04m3` | `68.1`; 「聚餐」 |
| `d05m3` | the date 12 June; `430` |
| `d06m2` | `1910`; 「汉堡」 |
| `d07m1` | `68.0`; the date 15 June; 「周一」 |
| `d08m4` | `67.9`; `10000` or `10,000`; 「复盘」 |
| `d09m1` | `Apple Watch`; a line with the date 14 June followed by 「8 小时」 or `8 h` |
| `d09m2` | `2000`; `120` |
| `c2` | the date 17 June; `68.0`; `370` |
| `l3` | `68.3` |

## What happened under these rules

Recorded after the runs; not part of the frozen text.

- No unified reply was sent. The probe decided "no rewrite needed" five times, all at `d04m2`.
- One reply's last message only pointed to earlier text (GLM 5.3 Flash, `d10m1`); the earlier user-facing text of the same turn was merged in and the final-message-only version was kept locally.
- No platform error, no recheck, no session that read evaluation material.
