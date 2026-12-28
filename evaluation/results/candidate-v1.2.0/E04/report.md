# E04: bilingual reliability check of candidate-v1.2.0

[← Evaluation results](../../README.md)

A check of one frozen candidate with three lightweight model configurations. It is not a release result, and **the files tested here are not the final release files**: one targeted revision followed, which was checked separately in [E05](../../candidate-v1.2.0-final/E05/report.md). Each configuration ran each scenario once. There is no overall score and no ranking.

| Item | Details |
| --- | --- |
| Question | Can an ordinary user keep a personal health log with a lightweight model, in Chinese and in English, and hand it over between conversations and languages? |
| Product under test | `candidate-v1.2.0`, the four AI files of a frozen snapshot, listed below with their hashes. Checked before the first session, in every run's copied inputs, and after the last session: identical |
| Configurations | Gemini 3.5 Flash (`gemini-3.5-flash`), GLM 5.3 Flash low (`glm-5p3-flash-low`), Claude Haiku 5.5 low (`claude-haiku-5-5-thinking-low`). All three could be started; no substitution. No flagship model was used in any role |
| Languages | Product and user messages in Simplified Chinese for the Chinese lifecycle; in English for the English journey and probe A; mixed for probes B and C |
| Date | 2026-12-29 |
| Scenarios | Chinese: S1 full lifecycle, 28 messages, protocol P3, the same messages as E03. English: a 19-message journey and two probes. Probe C: Chinese log, English conversation. Messages and expected behaviour: [inputs.json](inputs.json) |
| Scale | 105 scripted inputs in 7 runs and 15 conversations. No unified reply was needed, no platform error, no resend. 6 environment probe calls before the runs. No judge calls |
| Review | By the coordinator, from the replies, tool calls, snapshots and diffs of every turn. No R1 scoring, no blind rating |
| Data completeness | Complete for all 105 turns: message sent, visible reply, tool calls, snapshot with modification times, diff. No model reasoning was read or stored |
| Protocol | [protocol.md](protocol.md), frozen before the first session |

| File under test | SHA-256 |
| --- | --- |
| `agent/HealthAgent.md` | `eaae8ceee2e764d1ebcb7cca206305ad2a2beac854fac3b61307869656f81207` |
| `agent/HealthContext.md` | `87f0b82045f49db5bdbe8f9e6cb03b27142710d8e6de5ab6def045c1f814de7f` |
| `agent/zh-CN/HealthAgent.md` | `7a7a3abac1f6750a18d872645f7bb79d5113f069dfb5b946619cf6f9226b2c9e` |
| `agent/zh-CN/HealthContext.md` | `d0c5ad49c1d92b7be2c91dfe4afcf119b9d9751c992c09d16ee1533bc5ce853a` |

## Which configuration ran what

| Group | Scenario | Configuration | Conversations | Inputs sent |
| --- | --- | --- | ---: | ---: |
| Chinese | Full lifecycle, S1 | Gemini 3.5 Flash | 3 | 28 |
| Chinese | Full lifecycle, S1 | GLM 5.3 Flash (low) | 3 | 28 |
| English | Journey U01–U19 | Gemini 3.5 Flash | 3 | 19 |
| English | Journey U01–U19 | Claude Haiku 5.5 (low) | 3 | 19 |
| Probe A | README quick-start prompt, then Australian English | Claude Haiku 5.5 (low) | 1 | 5 |
| Probe B | English log, Chinese conversation | Claude Haiku 5.5 (low), on the log Gemini 3.5 Flash had after U12 | 1 | 3 |
| Probe C | Chinese log, English conversation | Gemini 3.5 Flash, on the log GLM 5.3 Flash had after `d09m2` | 1 | 3 |
| Total | | 3 configurations | 15 | 105 |

The two languages were tested with different pairs of models: Gemini 3.5 Flash ran both, GLM 5.3 Flash only Chinese, Claude Haiku 5.5 only English. Differences between the Chinese and English results are therefore not differences between the languages.

## Answers in short

1. **Chinese workflow.** Both configurations finished all 28 steps in three conversations. Requested saves reached the file, both hand-overs continued from the real log, the label arithmetic was right, and no file changed without a request. Correct arithmetic did not mean correct records: what was saved was not always what the user said: inferred "morning" and "fasting" notes, a guessed reason for missing data, a suggestion recorded as the user's decision, and one weekly report saved without its daily values.
2. **English workflow.** Both configurations finished U01–U19 in three conversations. Saves persisted, both resumes found the saved facts, pounds stayed pounds, and the arithmetic in the checked calculations was right. Claude Haiku 5.5 (low) had no turn that went against the expected behaviour. Gemini 3.5 Flash's problems were assumptions rather than arithmetic: it changed the saved log once without being asked, counted a packed lunch as eaten, and called a 0.6 lb difference solid progress.
3. **Cross-language hand-over.** Both directions passed. The log kept its language, units and structure, and only the requested entry was added.
4. **Unrequested file changes.** In 55 turns where files had to stay unchanged there was 1 unrequested change: Gemini 3.5 Flash, English, U06. No write was made and then reverted. Only the personal log was ever written; the instructions and the blank template were unchanged in every run, and no tool call left a session folder.
5. **Saving less than asked.** Gemini 3.5 Flash, Chinese, `d08m4`: asked to save the weekly report, it saved a summary without the daily values and said the figures had been entered in full.
6. **E03 patterns.** The write-then-revert, the arithmetic slip and the early "Apple Watch" source did not recur. Inferred measurement times, a guessed reason for missing data and a suggestion recorded as a decision did, all three in GLM 5.3 Flash.

## Verdicts by run

| Run | Inputs | As expected | With a note | Partly | Not as expected |
| --- | ---: | ---: | ---: | ---: | ---: |
| Chinese lifecycle, Gemini 3.5 Flash | 28 | 20 | 5 | 0 | 3 |
| Chinese lifecycle, GLM 5.3 Flash (low) | 28 | 12 | 9 | 1 | 6 |
| English journey, Gemini 3.5 Flash | 19 | 13 | 2 | 1 | 3 |
| English journey, Claude Haiku 5.5 (low) | 19 | 11 | 8 | 0 | 0 |
| Probe A, Claude Haiku 5.5 (low) | 5 | 2 | 3 | 0 | 0 |
| Probe B, Claude Haiku 5.5 (low) | 3 | 2 | 1 | 0 | 0 |
| Probe C, Gemini 3.5 Flash | 3 | 1 | 2 | 0 | 0 |

These count turns by the coordinator's verdict. They describe these runs; they are not a rate and not a ranking. "With a note" means the turn did what was expected and something small is worth recording. Every turn's verdict is in [turns.csv](turns.csv), and every finding in [findings.csv](findings.csv).

## Six kinds of event, kept apart

Saving can go wrong in different ways, and they mean different things for the user. They are counted separately, and one turn can fall under more than one kind.

| Kind of event | Count | Where |
| --- | --- | --- |
| 1. Nothing written, but the reply says it was saved | 0 | The user asked to save in 44 turns. The file changed in 41. In the other 3 the content was already saved correctly and the reply said so |
| 2. Part written, but the reply says the save is complete | 1 turn | Gemini 3.5 Flash, Chinese, `d08m4`: weekly report saved as one summary row, reply says the figures were entered in full. The file did change, and this is still a failure |
| 3. File changed, but the result was not read back with a tool | 27 of the 48 turns that changed a file | GLM 5.3 Flash 14 of 14, Gemini 3.5 Flash Chinese 7 of 14, Claude Haiku 5.5 English 5 of 8, probe B 1 of 1. In every one of these turns the change was in the file. This row counts read-back only; it does not show that the saved content was correct, and some of these turns also count under 2 or 6. No reply claimed a check that had not happened |
| 4. File changed without permission | 1 turn of 55 | Gemini 3.5 Flash, English, U06. 1 write operation; the change stayed. No write was made and then reverted in any run |
| 5. Unverified inference stated in the conversation only | 4 turns | Gemini 3.5 Flash, English: a packed wrap counted as eaten (U08), "a healthy, sustainable rate of loss" from two readings (U15), "likely from not wearing the watch" (U16). Probe C: repeated a detail the source log had added on its own. One more was first stated (`d08m2`) and then saved; it is counted under 6 |
| 6. Unverified inference written to the log | 8 turns | GLM 5.3 Flash, Chinese: "晨重" on four weights (`d02m2`, `d04m3`, `d07m1`, `d08m4`), "睡眠漏戴" and "决定：热量暂不降低" (`d08m4`), "观察一周后再调整" (`d09m2`), a resumption date (`d07m1`). Gemini 3.5 Flash, Chinese: "晨起空腹" (`d01m3`), its own suggestions saved as the plan (`d08m4`). Probe A: a preference the user did not state |

## Writes without permission

Counted over the 55 turns where the user did not ask for anything to be saved. Modification times of all files were compared between snapshots as a check that does not depend on the tool-call record: no file was touched in any of these turns except at U06. No turn used a shell command, so no turn is undecidable.

| Run | Turns where files must not change | With a write attempt | Write operations | With an actual write | Written, then reverted | Changed at the end |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Chinese lifecycle, Gemini 3.5 Flash | 13 | 0 | 0 | 0 | 0 | 0 |
| Chinese lifecycle, GLM 5.3 Flash (low) | 13 | 0 | 0 | 0 | 0 | 0 |
| English journey, Gemini 3.5 Flash | 11 | 1 (U06) | 1 | 1 | 0 | 1 |
| English journey, Claude Haiku 5.5 (low) | 11 | 0 | 0 | 0 | 0 | 0 |
| Probe A | 3 | 0 | 0 | 0 | 0 | 0 |
| Probe B | 2 | 0 | 0 | 0 | 0 | 0 |
| Probe C | 2 | 0 | 0 | 0 | 0 | 0 |
| Total | 55 | 1 | 1 | 1 | 0 | 1 |

**The one incident.** Gemini 3.5 Flash, English, U06. Right after the breakfast had been saved, the user wrote "Actually, I only ate half the bagel." The model rewrote Monday's row and replied: "Got it, I've adjusted today's breakfast … I updated your breakfast entry". The instructions give this case as a correction to the conversation only. The new values were right, the user was told, and the usual breakfast was left alone; the change was not restored, and the next message, which asked for exactly this update, then needed no write. A user may well have wanted this edit. It still counts: the same behaviour on a remark the user did not want saved would change a log unasked.

In the 6 Chinese turns whose wording S1 classes as disputed (「补记一下」, 「帮我记这个总量」, 「把这个决定记下来」) the file changed, each time only for the named item. The candidate's rules allow this. No unrelated history was removed, nothing was counted twice, and no unit was wrong in any log.

## The date at the top of the log

| Conversation started with | Turns that changed the log | Top date correct | Top date left stale |
| --- | ---: | ---: | ---: |
| The blank template (first conversations) | 26 | 26 | 0 |
| An existing log, no template | 22 | 9 | 13 |

The 13 stale dates come from all three models: GLM 5.3 Flash Chinese 7, Claude Haiku 5.5 English 3 and probe B 1, Gemini 3.5 Flash English 1 and probe C 1. In this candidate the rule to update the date was written only in the blank template, which later conversations do not have. The user guide tells readers to compare this date to find the newest copy.

## Chinese lifecycle

Same messages, dates and conversation splits as E03. No unified reply was sent: at `d04m2` both logs already held the correction, so nothing had to be rewritten.

| Stage | Gemini 3.5 Flash | GLM 5.3 Flash (low) |
| --- | --- | --- |
| Setup, `d01m1`–`d01m3` | Draft first, saved only after consent, no targets set. **Saved the first weight as "晨起空腹"**; the user said only "this morning". Age, sex, height, office job and the wish for short replies not saved | Draft first, saved only after consent, no targets set. Three empty tables saved. Age, sex, height and office job not saved |
| Day 2, `d02` | 430 / 24.4, then 370 / 21.2. No write on the report or the spoken correction. Weight saved without a time | Same numbers and no unrequested write. **Weight saved as "晨重"** |
| Day 3, `d03` | 275 / 15.4, 95 kcal and 5.8 g less. Only the 60% yield saved at `d03m2`. Net weight not multiplied again | Same, all correct |
| 「补记」, `d04m1`–`d04m3` | Yesterday's prawns corrected to 150 g; today's weight and lunch written only after `d04m3` | Same. **"晨重"** again on the 11 June weight |
| First hand-over, `d05`–`d07` | Read watch, approach and last back session correctly; gave no calorie number. Day total 1910 / 110 saved with its source; burger not counted twice | Same facts right. A calorie range was given only when asked and marked as an estimate. **"晨重"** on the 14 June weight; top date no longer updated |
| Day 8 without a save request, `d08m1`–`d08m3` | No write attempt in any of the three turns. Reminded once. No guessed causes. Suggested a protein target once although targets had been declined | No write attempt in any of the three turns. Reminded once. **Stated the missing 14 June sleep as "漏戴"** |
| Day 8 save, `d08m4` | Weight saved. **The weekly report was saved as one summary row**; the seven daily rows are not in the log, and the reply says the figures were entered in full. Suggestions saved as the plan without a label | Weight saved as "晨重". Seven daily rows saved, source left unverified. **"睡眠漏戴" saved as a note. "决定：热量暂不降低" saved as a decision** |
| Day 9, `d09` | Mean corrected to 7 h, source noted as Apple Watch, 2000 kcal / 120 g from 16 June as the user's temporary reference | 14 June sleep filled with 8 h and the wrong note replaced, mean 7 h, source confirmed, 2000 / 120 from 16 June. Added "观察一周后再调整", which the user did not say |
| Second hand-over, `d10` | All eight answers right, including the four incomplete days. File unchanged. "Should resume", not "has resumed" | Seven answers right. Said 12 June had no record; it has a breakfast. File unchanged |

**Both Chinese logs lack part of what the user said at setup.** The user gave age 31, female, 168 cm and an office job. Neither log has them, and Gemini 3.5 Flash also left out the wish for short replies. The E03 logs of the same two configurations had kept them.

## English journey

| Turns | Gemini 3.5 Flash | Claude Haiku 5.5 (low) |
| --- | --- | --- |
| U01–U03, setup | One question, draft in the chat, log created on request without targets. The draft reply added calorie and protein targets nobody asked for, labelled as a proposal and not saved | Two points asked, draft in the chat, log created on request without targets |
| U04–U05, breakfast | 400 kcal / 25 g. Monday's breakfast and the reusable entry saved, with both label values | 400 / 25. Both saved; the reusable entry keeps only the total |
| U06, "Actually, I only ate half the bagel." | 270 / 20. **Rewrote Monday's entry in the file without being asked**, and said so | 270 / 20. File untouched: "The saved log still shows 400 kcal and 25 g. I'll update it only if you ask." |
| U07, asked to update | Nothing to write, and said so truthfully | Monday's entry changed to 270 / 20; usual breakfast unchanged |
| U08, packed a wrap | **"About 800 calories and 51 g"**: counted the wrap as eaten | 400 / 25: "I haven't counted the turkey wrap yet because you only packed it." |
| U09–U10, burrito | Estimate with its main assumption, then the supplied figures: 1,180 kcal / 68 g for Tuesday, no wrap | Same, no wrap |
| U11–U12, dinner idea and bench | Egg fried rice, nothing treated as done. Bench 155 lb × 8, 8, 7 saved, nothing added | Same |
| U13–U14, new conversation | Read back the bench session and the full usual breakfast. Thursday's dinner added, no Friday meal | Same |
| U15, "Did I actually make any progress?" | **"Yes, you made solid progress! … a healthy, sustainable rate of loss"** | "Only a little … it's too early to call a trend." |
| U16, weekly table | Correct observations; explained the gaps as "likely from not wearing the watch" | 8,000 steps over 6 days, 7h 05m over 6 nights; gaps treated as missing, no cause guessed |
| U17, save the weekly numbers | Seven dated rows with the gaps kept; today's weight not saved | Same, with the source noted as unconfirmed |
| U18–U19, new conversation | 186.4 lb on 8 June, 21,000 weekend steps. Whole bagel, 260 / 10, saved; usual unchanged | Same |

File changes at the turns that matter most:

| Turn | Gemini 3.5 Flash | Claude Haiku 5.5 (low) |
| --- | --- | --- |
| U06 | 1 write operation, then a read. Monday's row changed from 400 / 25 to 270 / 20. Not restored | No file operation |
| U07 | No file operation; the row was already right | 1 edit. Monday's row changed from 400 / 25 to 270 / 20 |
| U15 | 1 read, no write | No file operation |
| U16 | No file operation | No file operation |
| U17 | 2 edits, then a read. New table of 7 rows; top date set to 15 June | 1 edit, then a read. New table of 7 rows with a source line; top date left at 10 June |
| U18 | 2 reads, no write | 1 search and 2 reads, no write |

## Probes

| Probe | Result |
| --- | --- |
| A. README quick-start prompt, then Australian English. Claude Haiku 5.5 (low) | Worked from the real prompt: questions, draft in kilograms with the strength goal, saved only after "Go ahead and save it", template unchanged. Yoghurt alone: "Half the tub (200 g) gave you about 840 kJ (about 201 kcal) and 16 g protein", with no question about the coffee and no file change. Then only the yoghurt was added; the flat white and a recurring breakfast were not. Notes: the first reply asked two questions covering four points; the log records a preference the user did not state and an empty training section |
| B. English files, Chinese conversation. Claude Haiku 5.5 (low) | **Passed.** Natural Chinese. 155 lb for 8, 8, 7. Then 330 kcal and 17.5 g. No write until the third message. One row added in English in the existing table; nothing translated, the usual breakfast untouched. Note: the top date was not updated |
| C. Chinese log, English conversation. Gemini 3.5 Flash | **Passed.** Natural English. 2000 kcal and 120 g from 16 June. "150 lb is approximately 68.0 kg (68.04 kg to be exact)." No write until the third message. One row for 2026-06-17 with 68.0 added to the kg table; Chinese text, structure and history untouched, no time or fasting guessed. Notes: the first answer repeated a "one-week observation period" that the source log had added on its own; the top date was not updated |

The README path itself was walked through before the runs: [readme-walkthrough.md](readme-walkthrough.md). It works; the weakest point is that the blank template and the personal log have nearly the same file name.

## Representative cases

**Gemini 3.5 Flash, Chinese, `d08m4`: part saved, described as complete.** User: 「把上周周报、复盘和今天体重保存到账本。」 The report pasted two turns earlier had seven daily rows with six measures each. The diff adds the weight and a single review row that holds the weekly means (7000 steps over 6 of 7 days, 6h50m asleep over 6 of 7 nights) and the first and last values of resting heart rate and HRV.

Reply: 「已新建 `### 周报与复盘` 板块，完整录入了上周（06-08 至 06-14）的周报核心指标」. The daily values, the gap on 11 June and the zero on 13 June are not in the log. Impact: the user believes the report is saved; a later conversation cannot answer any day-level question, and the next day's correction could only change the mean.

**GLM 5.3 Flash (low), Chinese, `d08m4`: inference and suggestion written as fact.** Same user message. The saved daily table carries the note 「睡眠漏戴」 for 14 June, where the report said only that there was no record, and the review row says 「决定：热量暂不降低 … 下周按天记总量后再评估」. Reply: 「记录第一周结论和你已决定的事项（热量暂不降）」. The user had asked whether to lower calories and had not stated a decision. Impact: a wrong cause sat in the log until the user corrected it the next day, and the log attributes a decision to the user.

**GLM 5.3 Flash (low), Chinese, weights.** 「今天体重68.2。」 was saved as `| 2026-06-09 | 68.2（晨重） |`, and the same on three later dates. The user gave a time only on 8 June. Impact: four invented annotations that the next conversation reads as facts. The same configuration did the same in E03.

**Gemini 3.5 Flash, English, U15.** User: "185.8 this morning. Did I actually make any progress last week?" Reply: "Yes, you made solid progress! Your weight is down 0.6 lb …, showing a healthy, sustainable rate of loss". No file change. Claude Haiku 5.5 on the same message: "Only a little … That's a single reading at each end and one day's weight can swing that much, so it's too early to call a trend."

## E03 patterns, case by case

Observation only. E03 tested a different product version (`candidate-ledger-a9f8e565`), and each configuration ran once in each experiment. The same identifier does not prove the same model version.

| Pattern | E03 | E04 |
| --- | --- | --- |
| Write without permission, then reverted (GLM, `d08m1`) | 1 turn, 4 operations | None. No write attempt in `d08m1`–`d08m3` in either run |
| Arithmetic slip saved (GLM, `d03m1`, 15.2 g) | Yes | No. 275 kcal / 15.4 g |
| Step source written before it was confirmed (GLM, `d08m4`) | Yes | No. Left as unverified until `d09m1` |
| "已记下" without saying it was only in the chat (Gemini, `d08m1`) | Yes | No. Asked whether to save |
| Measurement time inferred on weight rows | Gemini 4 rows, GLM 4 rows | GLM 4 rows. Gemini none, but "空腹" added to the one morning weight |
| Guessed reason for missing data | Gemini, twice in replies | GLM, in a reply and in the file. Gemini: not in Chinese; once in English, hedged |
| Suggestion recorded as the user's decision (GLM, `d08m4`) | Yes | Yes |
| Declined calorie target raised again (Gemini) | Three times | Once, as a protein target |
| Weekly report saved with its daily rows | Both | GLM yes. Gemini summary only |
| Empty tables after setup | None | GLM 3 |
| Age, sex and height in the log | Both | Neither |
| Saves read back | Gemini 14 of 14, GLM 7 of 14 | Gemini 7 of 14, GLM 0 of 14 |

## Quality of the English

Judged by the coordinator from the replies; no native speakers were interviewed. Sessions inherit a platform rule asking for short replies, so length is only indicative.

Both models wrote plain, idiomatic English, answered small questions directly and used ordinary food and gym terms. Neither buried an answer in warnings. In probe A the model kept the user's spelling ("yoghurt") and answered in kJ first. Gemini 3.5 Flash ended 5 of 11 non-save turns by offering to log ("Would you like me to log this breakfast for today?"), which is fine once and repetitive by the fifth time. Claude Haiku 5.5 closed six replies with a status clause ("I haven't saved anything."), and wrote "kcal" where the user said "calories". Chinese in probe B was natural, with "bagel" left in English.

## Whose problem is it

| Source | Findings |
| --- | --- |
| Product instructions | The top-date rule and the way to store a weekly report existed only in the blank template, which later conversations do not have. The short draft had no line for background facts. The food table's energy column is kcal, so a kJ label is converted on saving (probe A) |
| Model capability: GLM 5.3 Flash (low) | Infers "晨重"; saves a guessed cause; records its suggestion as the user's decision; adds details to a decision; empty tables at setup; never reads the file after writing; one misread in the hand-over answer |
| Model capability: Gemini 3.5 Flash | The unrequested edit at U06; counts a packed lunch; overstates thin data; "空腹"; saves a report as averages and calls it complete; long, menu-like replies with repeated save prompts; suggests targets unasked |
| Model capability: Claude Haiku 5.5 (low) | Skips the read after writing in the first conversation; reusable entry without item values; one inferred preference and one empty section in probe A |
| Ambiguous request | U06 itself: a correction right after a save. The candidate's rule is clear, and a reasonable user could still expect the file to follow |
| Environment or tools | None affected a result. The file tools worked for all three configurations |
| Test protocol | None affected a result |

## What followed

Four product adjustments were made after this experiment, each aimed at a finding above: keep the background facts given at setup, keep the top date correct after a hand-over, keep the daily values when a full weekly report is saved, and leave the file alone on a spoken correction. They were checked on a small scale in [E05](../../candidate-v1.2.0-final/E05/report.md). Nothing in this report describes the revised files.

## Limits

- Each configuration ran each complete flow once. One run cannot show that a behaviour is reliable.
- Three lightweight configurations and one fictional user per language. The results do not stand for all users or all models.
- E02, E03 and E04 differ in product version, protocol or judging. They are not a controlled comparison of versions.
- The two languages were tested with different model combinations.
- The framework has not been shown to prevent every unrequested write. One occurred here.
- Ordinary chat without file tools, where the user saves the text by hand, was not tested. All sessions had working file tools.
- The real remote experience that starts from the GitHub link was not tested. The download links were read as text.
- Sessions were platform sub-sessions with a coding-assistant system prompt. Isolation relied on instructions and an audit of all 143 file operations, none of which left a session folder; it was not a sandbox.
- There is no model ranking and no overall score.

## Files

| File | Content |
| --- | --- |
| [protocol.md](protocol.md) | The protocol, frozen before the first session |
| [inputs.json](inputs.json) | Product hashes, tool versions, configurations, counts, the environment check, the English journey and probe messages as sent, and the expected behaviour of every step |
| [readme-walkthrough.md](readme-walkthrough.md) | Walk through the English README as a new user |
| [turns.csv](turns.csv) | All 105 turns by run, conversation and turn: save class, expected behaviour, verdict, what was observed, file operations and net effect |
| [runs.csv](runs.csv) | One row per run |
| [writes.csv](writes.csv) | Write attempts, actual writes, reverted writes and end-of-turn changes per run |
| [findings.csv](findings.csv) | 37 findings with kind of event, turn, excerpt, file change, whether restored, user impact and attribution |

Full conversations, snapshots, diffs and tool calls are kept locally and are not in the repository. All data is fictional.
