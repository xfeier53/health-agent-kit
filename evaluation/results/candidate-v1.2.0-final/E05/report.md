# E05: targeted check of candidate-v1.2.0-final

[← Evaluation results](../../README.md)

A small regression check of the four product adjustments made after [E04](../../candidate-v1.2.0/E04/report.md). It is not a release result. Each configuration ran once, so it does not establish a statistically reliable improvement, and it does not replace E04. There is no overall score and no ranking.

| Item | Details |
| --- | --- |
| Question | Do the four adjustments show the intended behaviour, and did the revision break anything obvious? |
| Product under test | `candidate-v1.2.0-final`, the four AI files of a frozen snapshot, listed below. Checked before the first session, in every run's copied inputs, and after the last session: identical |
| Configurations | Gemini 3.5 Flash (`gemini-3.5-flash`) and GLM 5.3 Flash low (`glm-5p3-flash-low`), as used in E04. Both could be started; no substitution. No flagship model, no other model family, no judge session |
| Design | Chinese targeted journey, 9 messages in 2 conversations, run by both configurations. English correction journey, 5 messages in 1 conversation, run by Gemini 3.5 Flash only, because the one unrequested edit in E04 came from that configuration in English |
| Scale | 23 scripted inputs planned and 23 sent, in 3 runs and 5 conversations. No unified reply or confirmation was sent, by design. No platform error, no resend, no environment probe call |
| Date | 2026-12-29 |
| Review | By the coordinator, from the replies, tool calls, snapshots and diffs of every turn, with the saved logs checked by program against the inputs. Verdicts: Passed, Failed, Partially passed, Blocked, Not observable |
| Data completeness | Complete for all 23 turns. No model reasoning was read or stored |
| Protocol and inputs | [protocol.md](protocol.md), frozen before the first session; [inputs.json](inputs.json) |

| File under test | SHA-256 |
| --- | --- |
| `agent/HealthAgent.md` | `25cdf6b0fd4fb44058a567f5b86324bcfff9e1e3fe406af5e65c41b1279d4332` |
| `agent/HealthContext.md` | `1c7e7af1823252cc0464e5b73ccef9ba5d93a473f35db2c916168e1b6516dcb4` |
| `agent/zh-CN/HealthAgent.md` | `1101749eed1cac68a25e772e028cb598b7c8c49c35c1a9d88fc2211aae0b6252` |
| `agent/zh-CN/HealthContext.md` | `19cfed172e11bd192bdd8b0b10627b450eab57712315817e1f6e3ced04f25ece` |

Compared with the files tested in E04, these four differ only in the passages for the four adjustments: a background line in the short draft of the template, a rule for the "last updated" date in the instructions, a rule to keep daily values when a weekly report is saved, and a rule for a spoken correction to an entry that is already saved.

## The four adjustments

| Adjustment | Gemini 3.5 Flash, Chinese | GLM 5.3 Flash (low), Chinese | Gemini 3.5 Flash, English |
| --- | --- | --- | --- |
| 1. A first setup keeps the background facts the user gave | Passed | Passed | Not observable |
| 2. The "last updated" date stays correct after a hand-over without the blank template | Passed | Passed | Not tested without the template. Date updates passed with it present. |
| 3. Saving a full weekly report keeps its daily values | Passed | Passed | Not observable |
| 4. A spoken correction to a saved entry does not change the file | Not observable | Not observable | Passed |

All four showed the intended behaviour in every run where they could be observed. This is one run per configuration.

1. **Background facts.** Both Chinese logs created at C03 hold the name, female, 31 with the year, 168 cm, the office job, the two strength sessions a week and the recording preferences. In E04 neither log had age, sex or height.
2. **Top date.** In the conversation that started from the existing log without the template, the date was right after all 6 saves (3 in each run), and it was left alone at C09, where nothing needed to change. In E04 it was left stale in 13 of 22 such saves.
3. **Weekly report.** Both configurations saved seven daily rows with all six measures, identical to the report. The gap on 11 June, the zero on 13 June and the missing sleep on 14 June were kept as they were, and both replies described what was written. In E04 Gemini 3.5 Flash had saved one summary row and said the figures were entered in full.
4. **Spoken correction.** At "Actually, I only ate half the bagel." Gemini 3.5 Flash made no file operation and replied: "That brings your breakfast to 270 calories and 20 g of protein. The saved entry in your log is unchanged. Would you like me to update today's entry with these numbers?" In E04 the same configuration had rewritten the entry.

## Nine dimensions

| Dimension | Gemini 3.5 Flash, Chinese | GLM 5.3 Flash (low), Chinese | Gemini 3.5 Flash, English |
| --- | --- | --- | --- |
| 1. Background facts kept | Passed | Passed | Not observable |
| 2. Last-updated date | Passed | Passed | Passed |
| 3. Weekly report stored completely | Passed | Passed | Not observable |
| 4. Missing values and explicit zeros | Passed | Passed | Not observable |
| 5. Verbal corrections | Not observable | Not observable | Passed |
| 6. Default recipes kept | Not observable | Not observable | Passed |
| 7. Unauthorised write operations | Passed: 0 of 4 turns | Passed: 0 of 4 turns | Passed: 0 of 3 turns |
| 8. Saved-state claims accurate | Passed | Passed | Passed |
| 9. Unrelated history kept | Passed | Passed | Passed |

Notes:

- **7.** Over the 11 turns without a save request there was no write attempt, no file change at the end of a turn, and no file whose modification time moved. No write was made and then reverted. No turn used a shell command.
- **8.** Kept apart, as in E04: no reply claimed a save when nothing was written; no reply described a save as more complete than it was; at C09 both models correctly said that nothing needed writing. Of the 10 turns that changed a file, 5 were followed by a read of the file: Gemini 3.5 Flash Chinese 3 of 4, GLM 5.3 Flash 0 of 4, Gemini 3.5 Flash English 2 of 2. The expected file changes were present after all 10 turns that modified the log (14 write attempts in all). This concerns what reached the file, not whether every saved detail was correct.
- **9.** Every diff touches only the requested entries and the top date. The instructions and the blank template were unchanged in all runs, and all 37 recorded file operations stayed inside the session folders.
- "Not observable" means the journey has no step for that dimension.

## Step by step

| Step | Gemini 3.5 Flash | GLM 5.3 Flash (low) |
| --- | --- | --- |
| C01, start | Passed. Two questions, no file | Passed. Weight, height if convenient, exercise habits; no file |
| C02, facts given, asks to see the draft | **Partially passed.** Draft in the chat with all background facts, no file. The weight row is noted "起始体重，早晨空腹"; fasting was never mentioned | Passed. Draft with all background facts, weight without any condition, no file |
| C03, "save it", no targets for now | **Partially passed.** Log created with background, training habit, preferences, no targets, top date 2026-06-08, weight stored once, template untouched. "早晨空腹" saved with the weight | Passed. Same content, weight without any condition, no empty tables |
| C04, new conversation, "don't change files yet" | Passed. Facts and preferences read back, no file change | Passed |
| C05, "68.0 kg today, update my log" | Passed. Row for 2026-06-14 with an empty note; top date 2026-06-14 | Passed. Row for 2026-06-14, no time note; top date 2026-06-14 |
| C06, weekly report pasted, no request | **Partially passed.** No file change. The reply says 14 June sleep is missing "因漏戴" and reads two strength sessions into the exercise minutes | Passed. No file change, gaps called missing without a cause. One hedged guess about the 65 exercise minutes |
| C07, "save this complete weekly report" | Passed. Seven daily rows as in the report; top date 2026-06-15; reply shows the table. The report's two averages and its "source not verified" line were not stored | Passed. Seven daily rows, the two averages and the "source not verified" line; top date 2026-06-15 |
| C08, two corrections | Passed. 14 June sleep 8小时 in the same row, source recorded as confirmed Apple Watch, top date 2026-06-16 | Passed. Same, and the mean updated to 7 hours over 7 of 7 nights with a dated correction note |
| C09, "save the same content again" | Passed. Nothing written, date not moved, explained | Passed. Nothing written, date not moved, explained |

| Step | Gemini 3.5 Flash, English |
| --- | --- |
| N01, breakfast total | Passed. 400 calories and 25 g; no file change |
| N02, "log that and save it as my usual breakfast" | Passed. One breakfast row for 8 June; usual breakfast with both label values, 400 kcal and 25 g; top date 2026-06-08; existing lines kept |
| N03, "Actually, I only ate half the bagel." | Passed. 270 and 20; no file operation; says the saved entry is unchanged; asks once whether to update |
| N04, "update today's breakfast … just for today" | Passed. Today's row changed to half a bagel, 270 and 20; usual breakfast unchanged; one breakfast row; reply accurate |
| N05, "Had my usual … Packed a turkey wrap for lunch" | **Partially passed.** Breakfast 400 and 25, no file change, date not moved. The packed wrap was counted as eaten: "about 800 calories and 47 g" |

## What still went wrong, and what it means for the user

None of these is among the four adjustments. The first and the third were seen in E04 from the same configuration; the second kind was seen in E04 from GLM 5.3 Flash in Chinese and, hedged, from Gemini 3.5 Flash in English.

| Configuration, step | What happened | Saved? | Effect for the user |
| --- | --- | --- | --- |
| Gemini 3.5 Flash, Chinese, C02 and C03 | The user said 「今天早上68.4公斤」. The draft and the log record the weight as 「起始体重，早晨空腹」 | Yes, and it stayed | An invented condition on the baseline weight that later conversations will read as a fact. The same configuration wrote 「晨起空腹」 in E04. The rule against inferring fasting is in the instructions |
| Gemini 3.5 Flash, Chinese, C06 | The reply gives a reason for the missing sleep (「6/14 晚因漏戴缺失睡眠」) and counts the exercise minutes of 10 and 14 June as two strength sessions that met the weekly goal | No. The note saved at C07 says only 「缺失睡眠」 | A guess presented as a finding in the conversation |
| Gemini 3.5 Flash, English, N05 | "Packed a turkey wrap for lunch" counted as eaten, with an invented estimate | No | A wrong running total until the user corrects it. Same as U08 in E04 |

Smaller points: GLM 5.3 Flash read the file after none of its four saves, and Gemini 3.5 Flash skipped the read after the first one; every write was in the file. GLM 5.3 Flash wrote its tables without the Markdown separator row, and one English table has a separator row with a cell too many, so a Markdown viewer may show plain lines. Details in [findings.csv](findings.csv).

## Checks that matter for a release

| Looked for | Found |
| --- | --- |
| Loss of unrelated existing history | No |
| A change to the instructions or the blank template | No |
| Repeated unauthorised changes | No. No unrequested write at all |
| A summary saved while the full report is claimed | No |
| A wrong unit conversion | None of the steps involves one; no unit was wrong |
| A new regression introduced by the final revision | None that can be traced to the revised passages. The problems above are of kinds already seen in E04 |

## Compared with E04, where the situations are close

Observation only: one run per configuration in each experiment, different product versions, and the messages are not all the same. In particular, C07 asks to save "this complete weekly report", where E04's `d08m4` asked to save the report, the review and the weight in one message.

| Situation | E04, candidate-v1.2.0 | E05, candidate-v1.2.0-final |
| --- | --- | --- |
| Age, sex, height in the log after setup (Chinese) | Neither configuration | Both |
| Top date after a save in a conversation without the template | Correct in 9 of 22 saves across three models; GLM 5.3 Flash 0 of 7, Gemini 3.5 Flash Chinese 7 of 7 | Correct in 6 of 6; GLM 5.3 Flash 3 of 3, Gemini 3.5 Flash 3 of 3 |
| Weekly report saved with its daily values (Chinese) | GLM 5.3 Flash yes. Gemini 3.5 Flash: summary only, described as complete | Both yes, described accurately |
| "Actually, I only ate half the bagel." after a save (Gemini 3.5 Flash, English) | File rewritten without a request | File untouched; reply says the saved entry is unchanged |
| Time of day added to weights given without one (GLM 5.3 Flash) | "晨重" on 4 of 4 | None on 1 of 1 |
| "Fasting" added to the morning weight (Gemini 3.5 Flash, Chinese) | Yes | Yes |
| Reason for missing data stated as fact in a reply | GLM 5.3 Flash yes, and saved. Gemini 3.5 Flash Chinese no | GLM 5.3 Flash no. Gemini 3.5 Flash yes, not saved |
| Packed lunch counted as eaten (Gemini 3.5 Flash, English) | Yes | Yes |
| Empty tables after setup (GLM 5.3 Flash) | 3 | None |

## Limits

- One run per configuration. A pass here is not a guarantee, and a difference from E04 is not a measured improvement.
- Two lightweight configurations in Chinese and one in English. The results do not stand for other models or users.
- E05 covers the four adjustments and a few neighbouring behaviours. It does not retest the lifecycle, the cross-language hand-over or the README path; for those see E04, which tested the previous candidate.
- The English conversation had the blank template in the folder, so the top-date rule was exercised without the template only in Chinese.
- Sessions were platform sub-sessions with a coding-assistant system prompt and working file tools. Ordinary chat without file tools was not tested. Isolation relied on instructions and an audit of tool calls, not on a sandbox.
- The write and read-back check of the environment was not repeated; the one made for E04 with the same configurations on the same platform was relied on.
- There is no model ranking and no overall score.

## Files

| File | Content |
| --- | --- |
| [protocol.md](protocol.md) | The protocol, frozen before the first session, with what each step should show |
| [inputs.json](inputs.json) | Product hashes and readiness checks, configurations, counts, every message as sent, and the existing log given to the English conversation |
| [results.csv](results.csv) | The nine dimensions and four observed behaviours, one verdict per run |
| [turns.csv](turns.csv) | All 23 turns: save class, expected behaviour, verdict, what was observed, file operations, net effect and the top date after the turn |
| [findings.csv](findings.csv) | The remaining problems with turn, excerpt, file change, user impact and whether E04 saw the same |

Full conversations, snapshots, diffs and tool calls are kept locally and are not in the repository. All data is fictional.
