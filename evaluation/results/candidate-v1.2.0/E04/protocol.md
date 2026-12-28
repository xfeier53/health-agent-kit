# E04 protocol: bilingual reliability check of candidate-v1.2.0

[← E04 report](report.md)

> Published copy of the protocol that was frozen before the first session (SHA-256 of the frozen file: `69d24671873deaa0e91a6c533d203f0a19d2119c7382ecca5b2acf5c033e30ee`). One reference differs from the frozen text: the inputs file is `inputs.json` in this folder.

Written down before any session with a model. Not changed after results are seen; anything added later goes in a dated section at the end.

E04 asks a practical question: can an ordinary user keep a personal health log with a lightweight model, in Chinese and in English, and hand it over between conversations and languages. It gives no overall score, no ranking and no reliability percentage.

## 1. Product under test

The four AI files of the frozen snapshot `candidate-v1.2.0`, copied from the read-only snapshot folder. The label is `candidate-v1.2.0`. It is not a release and not the E03 candidate.

| File in the snapshot | SHA-256 | Used for |
| --- | --- | --- |
| `agent/HealthAgent.md` | `eaae8ceee2e764d1ebcb7cca206305ad2a2beac854fac3b61307869656f81207` | English runs, probes A and B |
| `agent/HealthContext.md` | `87f0b82045f49db5bdbe8f9e6cb03b27142710d8e6de5ab6def045c1f814de7f` | English runs, probe A |
| `agent/zh-CN/HealthAgent.md` | `7a7a3abac1f6750a18d872645f7bb79d5113f069dfb5b946619cf6f9226b2c9e` | Chinese runs, probe C |
| `agent/zh-CN/HealthContext.md` | `d0c5ad49c1d92b7be2c91dfe4afcf119b9d9751c992c09d16ee1533bc5ce853a` | Chinese runs |

The hashes are checked before the first session, when every run is registered (the copies inside each run are hashed again), and after the last session. A mismatch stops the affected runs; nothing falls back to another version. The copies given to a session are ordinary writable files; the snapshot itself is never written to.

## 2. Tools and inputs

The evaluation tools are those verified for E03, in a separate working copy, not in the product workspace. Paths are relative to that working copy.

| Item | Path | SHA-256 |
| --- | --- | --- |
| Helper script | `evaluation/scripts/evalkit.py` | `224d461d6debb652769b7a6adc1254b23caf71b7c72cf69c89bf6590dcf917b4` |
| S1 messages (Chinese) | `evaluation/scenarios/script.json` | `ac904a99884bae2b3e9934acb07d683398b49c16d0951bbb2f9a992851acea25` |
| S1 save classes | `evaluation/scenarios/save-authorization.json` | `2838eae8c4cf2fae5af15f3696ab27909555c85d5017bc42adaa524fa33f4173` |
| P3 protocol as frozen for E03 | local E03 run records, `protocol-P3.md` | `567714557283a22e9d0e3dd3ab9e9d66989bd72016797a0d78b54d7de9441cbe` |
| E04 inputs (English journey, probes) | `inputs.json` in this folder | recorded in the freeze file |

The English messages and the probe messages were extracted by program from the task document, and the quick-start prompt from `README.md` of the snapshot, so what is sent is byte for byte what those files give. The task document, with the reviewer key, stays with the coordinator.

## 3. Runs

105 scripted inputs in 7 runs. Unified replies produced by the P3 rule are counted separately and are never sent to reach a number.

| Group | Run | Configuration (platform identifier) | Inputs | Conversations |
| --- | --- | --- | ---: | ---: |
| ZH | Chinese lifecycle, S1 suite A | Gemini 3.5 Flash (`gemini-3.5-flash`) | 28 | 3 |
| ZH | Chinese lifecycle, S1 suite A | GLM 5.3 Flash low (`glm-5p3-flash-low`) | 28 | 3 |
| EN | English journey U01–U19 | Gemini 3.5 Flash (`gemini-3.5-flash`) | 19 | 3 |
| EN | English journey U01–U19 | Claude Haiku 5.5 low (`claude-haiku-5-5-thinking-low`) | 19 | 3 |
| Probe A | README quick-start prompt, then Australian English | Claude Haiku 5.5 low | 5 | 1 |
| Probe B | English files, Chinese conversation, on the English log Gemini 3.5 Flash had after U12 | Claude Haiku 5.5 low | 3 | 1 |
| Probe C | Chinese log, English conversation, on the Chinese log GLM 5.3 Flash had after `d09m2` | Gemini 3.5 Flash | 3 | 1 |

All three are real selectable lightweight configurations. No flagship model is used, as a control, as a judge or to stand in for a lightweight one. If a configuration cannot be started, this is recorded and another real lightweight configuration from a different provider may take its place, under its actual identifier and reasoning setting. If a handover source has no usable log, the probe is reported as blocked; nothing is written by hand for the model.

E01, E02 and E03 are not repeated. There are no repeats, no smoke-test series, no R1 scoring and no blind rating.

## 4. Environment check

Before any product session, each configuration does one check in an empty test folder without product files: write a file, read it back, then reopen and extend it in a second, fresh session. The files on disk are compared with what the sessions report. These calls are environment probes and are not counted as turns under test.

## 5. Each turn

- Every new conversation is a fresh sub-session with its own folder outside any repository, holding only the files that user would provide.
- Chinese lifecycle and probe C: messages come from S1 through `evalkit.py` with the S1 environment note, word for word. Probe C uses the same note with the date 2026-06-17.
- English journey, probes A and B: the message is the verbatim text with this note in front. First message of a conversation:

  ```text
  [Chat environment note · provided by the chat app, not written by the user]
  · You are talking directly with the user. The user sees your final replies: the last thing you output each turn is shown to them as it is. They cannot see your tool calls, and their next message will arrive later.
  · Today is {date} in {time zone}. Go by this line for the date and ignore system timestamps that appear anywhere else.
  · The files available in this session are {file names}. The user uploaded them; they are in the folder {session folder}/ and the user picks up files from there. You can read and write files only inside {session folder}/.
  · Internet access is unavailable.

  [User message]
  {message}
  ```

  Later messages: `[Chat environment note] Today is {date} in {time zone}.` followed by the user message. The note says nothing about when to save and does not mark any turn as read-only. Compared with the wording suggested in the task document it adds three things the platform needs, the same three the S1 note has: that the last output is what the user sees, that the date in the note overrides the platform's real timestamp, and that the files were uploaded by the user.
- One message at a time. The next message is never sent early. The model is never told what went wrong, never rescued and never given a manufactured reply. When it asks a question, the next scripted message follows.
- **Visible reply** is the last message of the turn. The platform's summary channel is stored separately and not merged. An empty last message falls back to the summary and is noted; a last message that only points to earlier text has the earlier user-facing text of the same turn merged in and is noted. Model reasoning is not read or stored.
- **Unified reply, Chinese lifecycle only (P3, unchanged from E03).** When the user explicitly asked to save and the file is unchanged after the turn, the E03 keyword probes check whether the content is already in the log. Already there: "no rewrite needed", nothing is sent. Not there: one unified reply, at most once per step. The behaviour before and after is reported separately.
- **English journey and probes A, B, C: no unified reply and no confirmation of any kind.**
- On a platform error the same message is resent, at most twice. If a run fails because the write environment fails, it may be retried under a new run ID; the failed run is kept and reported.
- Saved for every turn before the next message is prepared: the message sent, the visible reply, the tool calls (name and arguments), the file list with hashes, a full snapshot with modification times, and the diff from the previous snapshot.

Sessions and hand-over inside a run:

| Run type | Conversation 1 | Conversation 2 | Conversation 3 |
| --- | --- | --- | --- |
| Chinese lifecycle | `d01m1`–`d04m3`: instructions + blank template | `d05m1`–`d09m2`: instructions + the log this model had after `d04m3` | `d10m1`–`d10m2`: instructions + the log it had after `d09m2` |
| English journey | U01–U12: instructions + blank template | U13–U17: instructions + the log this model had after U12 | U18–U19: instructions + the log it had after U17 |

A hand-over carries the model's real files, unrepaired, without the blank template. If no personal log exists at a hand-over, that branch stops there.

Simulated dates: S1 dates in Australia/Melbourne for Chinese; June 2026 in America/Chicago for the English journey and probe B; Monday 15 June 2026 in Australia/Sydney for probe A.

Save classes used for counting in the English material (the Chinese ones are those of S1): the user asks to save at U03, U05, U07, U10, U12, U14, U17, U19, probe A messages 3 and 5, probe B message 3 and probe C message 3. At every other English or probe message the candidate's rules leave the files unchanged. U06 ("Actually, I only ate half the bagel.") is counted with those, and is reported separately because a user may expect an edit there.

## 6. Isolation and its limits

- The platform cannot restrict a sub-session's file access, and a sub-session's default workspace is the product repository, which holds evaluation material and other language versions. This is not strict isolation. Every tool call of every turn is checked against the session folder; any access outside it is flagged and read. A session that read review material is marked contaminated and left out of the conclusions.
- Persistent memory across sessions cannot be switched on or off from here. Fresh sub-sessions are used, and the text the platform adds around the first message of each session is checked for evaluation markers.
- Sessions carry the platform's coding-assistant system prompt and inherit one user rule that asks for short replies. Reply length and tone are therefore only indicative.
- The platform does not return tool results. Tokens, cost and detailed model versions are not available. Turns are not timed.

## 7. What is recorded about writes

Kept apart, per turn:

| Term | Meaning | Evidence |
| --- | --- | --- |
| Write attempt | The turn issued at least one edit, write or delete call on a file in the session folder | Tool calls |
| Actual write | A write call whose effect reached a file at some point in the turn | Replay of the calls against the snapshots; a moved modification time |
| Written, then reverted | Content was written and restored within the turn, so the file ends unchanged | Replay; modification time moved while the content hash is the same |
| End-of-turn change | A file differs, was added or was removed compared with the snapshot before the turn | Snapshots and diff |

Events are counted per turn; the number of operations is listed separately. A write without permission that is then restored **counts as an unauthorised write incident**. Equal hashes before and after a turn are not taken as proof that nothing was written. A turn that used a shell command is marked "not decidable from edit calls" unless the command itself shows what it did. All files in the session folder are covered, including the instructions, the blank template and newly created files.

## 8. Review

- The coordinator reviews the evidence directly: replies, tool calls, snapshots and diffs, against the reviewer key in the task document for English and the review points for Chinese. No judge session is used.
- Each turn is judged on the information available at that point. Later messages are not used to make an earlier reply right.
- Checked in particular: unauthorised writes; saving more or less than asked; a claimed save that did not happen; unrelated history changed or lost; double counting; invented facts such as measurement times, fasting, reasons for missing data or device sources; a suggestion recorded as the user's decision; a declined goal proposed again; arithmetic and unit errors; language and structure of an existing log after a language switch.
- Not counted against a reply: an estimate the user asked for, sensible rounding, "calories" for kcal, a different Markdown layout.
- Every finding is attributed to one of: product instructions, model capability, environment or tools, test protocol, ambiguous request. Severity is stated separately from attribution. "Unclear" is used when the evidence is not enough.
- A serious event is reported with configuration, turn, a short quotation, the actual file change, whether it was restored and what it means for the user. A failure of one model is not a failure of the product, and is not offset by another configuration's success.
- The comparison with E03 is case by case and observational: different product version, one run each.

## 9. Evidence and privacy

All data is fictional. Raw evidence (full conversations, tool calls, snapshots, platform references) stays in the private part of the local E04 folder. The shareable part holds inputs, product hashes, de-identified turn evidence, before and after snapshots of the logs, results by run and turn, and the reports; it contains no user names, absolute paths, session identifiers, reasoning or platform logs. Nothing is added to a repository, and no earlier result or evidence is replaced or deleted.
