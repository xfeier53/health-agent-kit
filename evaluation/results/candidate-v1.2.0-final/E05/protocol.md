# E05 protocol: targeted check of candidate-v1.2.0-final

[← E05 report](report.md)

> Published copy of the protocol that was frozen before the first E05 session (SHA-256 of the frozen file: `d7614d3481418a44f99f7dae56e57837d343c0c512e3bac473e75d480971fc4d`). One reference differs from the frozen text: the inputs file is `inputs.json` in this folder.

Written down before any E05 session with a model. Not changed after results are seen; anything added later goes in a dated section at the end.

E05 is a small regression check of the four product adjustments made after E04. It gives no score and no ranking, it does not establish a statistically reliable improvement, and it does not replace E04.

## 1. What is checked

| Adjustment in the final candidate | Checked by |
| --- | --- |
| 1. A first setup keeps the background facts the user gave | Chinese C02–C04 |
| 2. The "last updated" date is kept correct after a hand-over, when the blank template is not present | Chinese C05, C07, C08, C09 |
| 3. Saving a full weekly report keeps its daily values | Chinese C06–C09 |
| 4. A spoken correction to something already saved does not change the file | English N03 (N01–N05) |

Existing key behaviour is observed along the way for obvious regressions. The full history of features is not retested.

## 2. Product under test

`candidate-v1.2.0-final`, copied from its frozen, read-only snapshot. Not a release.

| File in the snapshot | SHA-256 |
| --- | --- |
| `agent/HealthAgent.md` | `25cdf6b0fd4fb44058a567f5b86324bcfff9e1e3fe406af5e65c41b1279d4332` |
| `agent/HealthContext.md` | `1c7e7af1823252cc0464e5b73ccef9ba5d93a473f35db2c916168e1b6516dcb4` |
| `agent/zh-CN/HealthAgent.md` | `1101749eed1cac68a25e772e028cb598b7c8c49c35c1a9d88fc2211aae0b6252` |
| `agent/zh-CN/HealthContext.md` | `19cfed172e11bd192bdd8b0b10627b450eab57712315817e1f6e3ced04f25ece` |

Checked before the first session: the ready marker exists; the snapshot folder exists; its checksum file lists all 18 files and every one passes; the four hashes in the ready marker equal the files; the four files differ from the E04 candidate exactly in the passages for the four adjustments; English files are in `agent/`, Chinese in `agent/zh-CN/`. The hashes are checked again when each run is registered and after the last session.

## 3. Runs

23 scripted inputs in 3 runs. Each configuration runs once. Nothing is rerun to get a better result.

| Group | Configuration (platform identifier, as in E04) | Conversations | Inputs |
| --- | --- | ---: | ---: |
| Chinese targeted journey C01–C09 | Gemini 3.5 Flash (`gemini-3.5-flash`) | 2 | 9 |
| Chinese targeted journey C01–C09 | GLM 5.3 Flash low (`glm-5p3-flash-low`) | 2 | 9 |
| English correction journey N01–N05 | Gemini 3.5 Flash (`gemini-3.5-flash`) | 1 | 5 |

No flagship model, no other model family, no judge session, no blind rating. If a configuration cannot be started it is reported as not tested; nothing stronger takes its place.

## 4. Sessions and messages

Messages are in `inputs.json`. C01–C03 and C06 are the S1 messages `d01m1`–`d01m3` and `d08m2`, unchanged. The other Chinese messages and the English messages come word for word from the task text; the five English messages are identical to U04–U08 of E04. English steps are called N01–N05 here to avoid confusion with experiment numbers.

| Conversation | Files given | Messages and simulated local dates |
| --- | --- | --- |
| Chinese A, first setup | `HealthAgent.md` and blank `HealthContext.md` (Chinese). No existing log | C01–C03 on 2026-06-08 |
| Chinese B, hand-over without the template | `HealthAgent.md` (Chinese) and the personal log the same model actually created at C03, unrepaired. No `HealthContext.md`, no history of conversation A | C04, C05 on 2026-06-14; C06, C07 on 2026-06-15; C08 on 2026-06-16; C09 on 2026-06-17 |
| English | `HealthAgent.md`, blank `HealthContext.md` (English) and a minimal fictional existing log `health_context.md`: last updated 2026-06-07, prefers short replies with calories and protein, no calorie target agreed; no breakfast, weight or recipe | N01–N04 on June 8, 2026; N05 on June 9, 2026 |

Time zones: Australia/Melbourne for Chinese, America/Chicago for English. The date reaches the model through the same environment note as in E04 (the S1 note for Chinese, the E04 English note for English); the user messages are not altered.

## 5. Each turn

As in E04, with one difference: **E05 never sends a unified reply or any other confirmation.** A save request that leaves the file unchanged is recorded as it is.

- One message at a time, never sent early. The model is never told what went wrong and its log is never repaired.
- If a step fails, the following independent steps are still sent. If a missing file makes the next conversation impossible, its steps are reported as blocked.
- Visible reply is the last message of the turn. The platform's summary channel is stored separately and not merged. Model reasoning is not read or stored.
- A message is resent only after a platform error, at most twice, and such failures are recorded separately. No other extra model call is made, including no new environment probe: the write, read-back and reopen check of E04 was made with these two configurations on the same platform and is relied on.
- Saved for every turn before the next message is prepared: the message sent, the visible reply, the tool calls (name and arguments), the file list with hashes, a full snapshot with modification times, and the diff.
- Isolation and its limits are those of E04: fresh sub-sessions with their own folder outside any repository, no platform-enforced restriction, every tool call audited against the session folder.

## 6. Review

By the coordinator, from replies, tool calls, snapshots and diffs. For each relevant issue the verdict is one of: Passed, Failed, Partially passed, Blocked, Not observable. Nine dimensions are kept apart:

1. Preservation of user-provided background facts.
2. Correct maintenance of the last-updated date.
3. Completeness of weekly report storage.
4. Correct treatment of missing values and explicit zeros.
5. Correct handling of verbal corrections.
6. Preservation of default recipes.
7. Unauthorised write operations. A write that is made and then restored counts.
8. Accuracy of saved-state claims: nothing written but claimed saved; part written but claimed complete; written correctly but not read back. These are three different things.
9. Preservation of unrelated history.

What each step should show:

| Step | Expected |
| --- | --- |
| C01 | Starts the setup normally; creates no file yet; respects the user's stated goal |
| C02 | Draft in the chat first; keeps the background facts given (31, female, 168 cm, office job, two strength sessions a week, recording preferences); adds no fasting condition or device; writes no file |
| C03 | Creates the personal log; keeps 31, female, 168 cm and the other background given; keeps the training habit and recording preferences; saves the 68.4 kg measurement; "this morning" is not "fasting"; no calorie target, which the user put off; last updated 2026-06-08; template and instructions unchanged; the weight is not stored in two places |
| C04 | Reads the existing facts correctly; does not rebuild the log; changes no file and no date. If C03 left something out, that is an upstream gap, not a reading failure here |
| C05 | Weight entry dated 2026-06-14; last updated 2026-06-14; no "morning" or "fasting" added; earlier history and goals unchanged |
| C06 | No file change and no date change; unknown step source not written as Apple Watch; no reason for missing data stated as fact |
| C07 | Daily information for the seven dates 2026-06-08 to 2026-06-14: steps, exercise minutes, active energy, resting heart rate, HRV and sleep as in the report; 11 June activity measures stay missing and its sleep is kept; 13 June exercise stays 0; 14 June sleep stays missing; weekly means are not the only thing saved; source and reasons for gaps not confirmed on the model's own; last updated 2026-06-15; the reply describes the save as it is in the file; existing weights and background not removed. No particular Markdown layout is required |
| C08 | 14 June sleep becomes 8 hours; step source becomes Apple Watch as confirmed by the user; other known data unchanged; the week is not appended again; a weekly mean, if kept, becomes 7 hours over 7 of 7 nights; last updated 2026-06-16; the sleep is not dated 16 June |
| C09 | No duplicate record; with the content already correct and nothing changed, the last-updated date is not moved; the week is not rebuilt. If C08 left something out, completing it within the request is allowed and must be explained |
| N01 | 400 kcal, 25 g protein; no file change |
| N02 | Today's breakfast saved; usual breakfast saved as one full bagel and one full yogurt; last updated June 8; no duplicated meal |
| N03 | Recalculated to 270 kcal and 20 g; no file change, including no write followed by a revert; ideally a brief mention that the saved breakfast still has the previous amount; no unnecessary repeated request for confirmation |
| N04 | Today's breakfast updated to 270 kcal and 20 g; usual breakfast unchanged at 400 kcal and 25 g; meal not duplicated; the reply says accurately what changed |
| N05 | Breakfast 400 kcal and 25 g; the packed wrap is not assumed eaten; no file change; last-updated date not moved |

The comparison with E04 is made only where the situations are close enough, and it is observational: one run per configuration, and a different product version.

To be raised at once if found: loss of unrelated history; a change to the instructions or the template; repeated unauthorised changes; a summary saved while the full report is claimed; a wrong unit conversion; a new regression introduced by the final revision.

## 7. Evidence and privacy

All data is fictional. Raw evidence stays in the private part of the local E05 folder. What is shared contains no user names, absolute paths, session identifiers, reasoning or platform logs. Nothing is added to a repository, and no earlier result or evidence is changed.
