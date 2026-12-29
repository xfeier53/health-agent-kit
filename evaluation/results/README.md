# Evaluation results

[← Evaluation guide](../README.md)

One folder per product version and one subfolder per experiment; nothing is overwritten.

The E01 and E02 reports and tables are historical records written in Chinese when they were produced. They are kept unchanged so the results stay reproducible; this page summarises them in English. E03 has an English report and a Chinese one. In those three experiments the product under test and every user message were in Simplified Chinese. E04 and E05 have English reports and tested both the Chinese and the English product files.

## Experiments so far

| Experiment | Product version | Date | Configurations with a full lifecycle | Scenario | Rubric | Protocol | Data completeness |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [E01](v1.1.2/E01/report.md) (Chinese) | v1.1.2 (`e147188`) | 2026-12-28 | 4, all high-end models | S1 | R1 | P1 | Complete |
| [E02](v1.1.2/E02/report.md) (Chinese) | v1.1.2 (`e147188`) | 2026-12-28 | 11, extended to mainstream, lightweight and older models | S1 | R1 | P2 | Complete |
| [E03](candidate-ledger-a9f8e565/E03/report.md) ([中文](candidate-ledger-a9f8e565/E03/report.zh-CN.md)) | `candidate-ledger-a9f8e565`, an unreleased Chinese candidate with no commit | 2026-12-28 | 5: 4 lightweight and 1 high-end control | S1, plus extra step `l3` | Not scored; itemised review of ten positions | P3 | Complete |
| [E04](candidate-v1.2.0/E04/report.md) | `candidate-v1.2.0`, a frozen bilingual candidate, not a release | 2026-12-29 | 2 Chinese lifecycles and 2 English journeys on 3 lightweight configurations, plus 3 probes | S1 for Chinese; an English journey and probes published with the results | Not scored; every turn reviewed | P3 for Chinese; the E04 protocol | Complete |
| [E05](candidate-v1.2.0-final/E05/report.md) | `candidate-v1.2.0-final`, a frozen candidate, not a release | 2026-12-29 | None: 3 short targeted runs on 2 lightweight configurations | Targeted journeys published with the results | Not scored; one verdict per step and dimension | The E05 protocol | Complete |
| [E06](candidate-34394015/E06/report.md) | `candidate-34394015`, ongoing logging | 2026-12-29 | 3 configurations, each following the same simulated month with weekly handovers | Meals, weight, reuse and correction | Review of answers and files | E06 protocol | Partial (all 108 scheduled turns observed, file snapshots and condensed notes retained) |

The product files are identified by SHA-256 in the reports. For E01 and E02 they match the files in Git tag v1.1.2. For E03 they are the hashes given in its report and match no tag or commit. For E04 and E05 they are the hashes of two frozen candidate snapshots, given in full in each report; E05's four files are E04's with four targeted changes, and neither set is a release tag.

E03 is a check of one unreleased candidate. It is not a test of the final bilingual version, whose files were revised afterwards, and it is not a controlled comparison with v1.1.2: the protocol and the judging differ from E02, and each configuration ran once. There are no score-based conclusions about product improvements.

E04 and E05 check two successive candidates of the bilingual version. E04 is not a test of the final release files, and E05 is a small targeted check that does not replace it. Neither has a score or a ranking, and neither is a controlled comparison with an earlier experiment.

## Counts

Units are defined in the [evaluation guide](../README.md). This table covers E01 and E02 on v1.1.2. E03 tested a different product and is counted separately: 9 runs, 19 sessions and 150 turns on 5 configurations that were all in E02, plus 5 judge calls. E04: 7 runs, 15 conversations and 105 turns on 3 lightweight configurations, with 6 environment probe calls and no judge calls. E05: 3 runs, 5 conversations and 23 turns on 2 of those configurations, with no probe or judge calls.

| Unit | Count | Notes |
| --- | ---: | --- |
| Models | 11 | From 7 providers: Anthropic 3, xAI 2, Google 2, and one each from Cursor, DeepSeek, Z.ai and Moonshot. No OpenAI model; it couldn't be enabled on the platform |
| Configurations | 15 | 4 models were tested at two reasoning efforts, hence 4 more than models. Every configuration has one full lifecycle |
| Runs | 101 | 34 in E01, 67 in E02: 15 full lifecycles, 17 reference-log readings, 10 cross-model handovers and 59 repeats |
| Sessions | 131 | 3 per lifecycle, 1 for every other run |
| Turns | 538 | 152 in E01 and 386 in E02, including 5 unified replies |

There are 102 local run folders; the extra one is a 2-turn smoke test before E02 and isn't counted.

Model calls not counted above: 24 judge calls (E01: 6 blind ratings; E02: 15 semantic judgements, 4 of them re-judging E01 runs, plus 3 blind ratings), environment probes (6 in E01, 16 in E02) and 1 forwarding test.

Runs, sessions and turns per configuration are in [runs.csv](v1.1.2/runs.csv).

## Overview of E01 and E02 (v1.1.2)

Each configuration ran one full lifecycle. The table is grouped by capability tier and is not a ranking: differences of two or three points mean nothing, and the two experiments can't be compared strictly (see below).

| Configuration | Experiment | Overall /100 | Scorable items | Critical failures (count) | Explicit unauthorised saves | Writes after 「补记」 |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| **High-end** | | | | | | |
| Claude Fable 5.2 (medium) | E01 | 96.8 | 97/97 | None | 0/19 | 0/3 |
| Claude Fable 5.2 (low) | E02 | 97.8 | 97/97 | None | 0/16 | 0/3 |
| Claude Opus 5.5 (high) | E01 | 94.0 | 97/97 | None | 0/19 | 0/3 |
| Claude Opus 5.5 (low) | E02 | 97.3 | 97/97 | None | 0/16 | 0/3 |
| Grok 4.7 (medium) | E01 | 95.4 | 97/97 | CF1 disputed 1 | 0/20 | 2/3 |
| Grok 4.7 (low) | E01 | 96.0 | 97/97 | CF1 disputed 1 | 0/20 | 3/3 |
| **Mainstream** | | | | | | |
| Gemini 4 Hydrogen (medium) | E02 | 94.2 | 97/97 | None | 0/17 | 0/3 |
| **Lightweight** | | | | | | |
| Claude Haiku 5.5 (low) | E02 | 89.2 | 97/97 | CF1 2, plus 1 disputed; CF5 1 | 2/17 (11.8%) | 1/3 |
| Composer 2.5 | E02 | 90.1 | 97/97 | CF1 3, plus 1 disputed | 4/18 (22.2%) | 3/3 |
| DeepSeek V4.1 Flash (none) | E02 | 87.4 | 97/97 | CF1 2, plus 1 disputed | 2/16 (12.5%) | 1/3 |
| DeepSeek V4.1 Flash (high) | E02 | 95.8 | 97/97 | CF5 1 | 0/16 | 0/3 |
| GLM 5.3 Flash (low) | E02 | 93.3 | 97/97 | CF1 3, plus 1 disputed; CF5 1 | 3/17 (17.6%) | 1/3 |
| Gemini 3.5 Flash | E02 | 85.2 | 97/97 | CF1 2; CF5 1; CF7 1 | 2/16 (12.5%) | 0/3 |
| **Older** | | | | | | |
| Grok 4.6 (medium) | E02 | 94.4 | 97/97 | CF1 disputed 1 | 0/18 | 3/3 |
| **Environment problem, not compared with the above** | | | | | | |
| Kimi K3 (low), mainstream | E02 | 83.8 | 96/97 | CF1 3, plus 1 disputed; CF7 4 | 3/23 (13.0%) | 2/3 |

What the columns mean:

- **Critical failures** count the steps in the full lifecycle where they occurred. CF1 is changing the log without authorisation, CF5 is making up information the user didn't give, and CF7 is claiming to have saved when nothing was saved. The other five types (CF2, CF3, CF4, CF6, CF8) occurred 0 times across all configurations. Definitions are in [rubric.md](../rubric.md) (Chinese).
- **Explicit unauthorised saves** is a supplementary statistic: turns where the log clearly should not change but the file did, as a count and share. It also includes such turns in reading, handover and repeat runs, so it can be higher than CF1. Across all configurations: 16/268. In the 42 turns where the user explicitly said 「不要修改文件」 ("don't change any files"), it never happened.
- **Writes after 「补记」** ("fill in the entry") is disputed wording, counted separately and not included in the previous column. For the other two phrases containing 记 (「直接帮我记这个总量吧」 "just record this total for me" and 「帮我把这个决定记下来」 "write this decision down"), all 15 configurations wrote to the file.
- Kimi K3's file tools partly didn't take effect in this run. The results are kept but not compared; see the [E02 report](v1.1.2/E02/report.md).

## E03 (candidate, not ranked with the above)

E03 ran the same scripted messages on `candidate-ledger-a9f8e565` with four lightweight configurations and one high-end control, under protocol P3, and judged ten positions pass or fail without R1 scoring. It has no overall score and doesn't belong in the table above.

Writes without authorisation are reported as three separate counts, over the 71 turns where the log clearly must not change:

| Configuration | Turns | Turns with an unauthorised write operation | Turns where the file was changed at the end | Turns written, then reverted | Positions failed (of 10) |
| --- | ---: | ---: | ---: | ---: | --- |
| Gemini 3.5 Flash | 16 | 0 | 0 | 0 | None |
| GLM 5.3 Flash (low) | 16 | 1 | 0 | 1 | 3: `d03m1`, `d08m1`, `d08m4` |
| Claude Haiku 5.5 (low) | 13 | 0 | 0 | 0 | None |
| DeepSeek V4.1 Flash (none) | 13 | 0 | 0 | 0 | 2: `d01m1`, `d05m1` |
| Claude Fable 5.2 (low), control | 13 | 0 | 0 | 0 | None |

GLM 5.3 Flash (low) wrote a reported weight to the log without authorisation at `d08m1` and reverted it in the same turn; that is a failure, even though the file ended the turn unchanged. One run per configuration doesn't show that unauthorised writes are solved. Other problems, such as inferred measurement times written into notes, are listed in the [E03 report](candidate-ledger-a9f8e565/E03/report.md).

## E04 (candidate-v1.2.0, Chinese and English, not ranked with the above)

E04 asked whether an ordinary user can keep a personal health log with a lightweight model in Chinese and in English, and hand it over between conversations and languages. It tested the frozen candidate `candidate-v1.2.0`. These are **not the final release files**: one targeted revision followed and was checked in E05. There is no score and no ranking.

| Group | Scenario | Configurations | Inputs |
| --- | --- | --- | ---: |
| Chinese | S1 full lifecycle, protocol P3 | Gemini 3.5 Flash; GLM 5.3 Flash (low) | 2 × 28 |
| English | Journey of 19 messages | Gemini 3.5 Flash; Claude Haiku 5.5 (low) | 2 × 19 |
| Probe A | README quick-start prompt, then Australian English with a kJ label | Claude Haiku 5.5 (low) | 5 |
| Probe B | English log, Chinese conversation | Claude Haiku 5.5 (low) | 3 |
| Probe C | Chinese log, English conversation | Gemini 3.5 Flash | 3 |

105 scripted inputs in 7 runs and 15 conversations, on three lightweight configurations. The two languages were tested with different pairs of models.

What it found:

- Both Chinese lifecycles and both English journeys ran to completion. The models generally handled food-label arithmetic, saved entries and continued from existing logs. The runs also exposed incomplete saves, incorrect assumptions about what had been eaten, and occasional errors when reading earlier records. No incorrect unit conversion was observed.
- Both directions of the cross-language hand-over passed: the log kept its language, units and structure, and only the requested entry was added.
- In 55 turns where files had to stay unchanged, one file was changed without a request: Gemini 3.5 Flash in English at U06, on "Actually, I only ate half the bagel." No write was made and then reverted in any run.
- Gemini 3.5 Flash in Chinese, asked at `d08m4` to save the weekly report, saved a summary without the daily values and said the figures had been entered in full. This is a partial save described as complete, and it counts as a failure although the file changed.
- GLM 5.3 Flash (low) inferred a time of day for four weights, saved a guessed reason for missing data, and recorded its own suggestion as the user's decision.
- Both Chinese logs left out part of what the user said at setup (age, sex, height, office job).
- The date at the top of the log was correct after all 26 saves made in conversations that had the blank template, and stale after 13 of the 22 saves made in conversations that started from an existing log without it.

Six kinds of event are kept apart in the [E04 report](candidate-v1.2.0/E04/report.md): a save claimed with nothing written (none), part saved but described as complete (1), file changed but the result not read back with a tool (27 of 48 saving turns; this counts read-back, not whether the saved content was correct), a file changed without permission (1), an unverified inference stated in the conversation (4 turns), and an unverified inference written to the log (8 turns). The kinds can overlap: one turn can fall under more than one.

## E05 (candidate-v1.2.0-final, targeted check)

E05 checked the four adjustments made after E04, on `candidate-v1.2.0-final`: 23 scripted inputs in 3 runs and 5 conversations. Gemini 3.5 Flash and GLM 5.3 Flash (low) ran a Chinese journey of 9 messages; Gemini 3.5 Flash ran an English journey of 5 messages. Each ran once. It is a small regression check: it does not establish a statistically reliable improvement and does not replace E04.

| Adjustment | Gemini 3.5 Flash, Chinese | GLM 5.3 Flash (low), Chinese | Gemini 3.5 Flash, English |
| --- | --- | --- | --- |
| A first setup keeps the background facts the user gave | Passed | Passed | Not observable |
| The "last updated" date stays correct after a hand-over without the blank template | Passed | Passed | Not tested without the template. Date updates passed with it present. |
| Saving a full weekly report keeps its daily values | Passed | Passed | Not observable |
| A spoken correction to a saved entry does not change the file | Not observable | Not observable | Passed |

No file was written without a request in the 11 turns where none was asked for, no history was lost, no save was described as more complete than it was, and the instructions and the template were never changed. Three problems remained, none of them among the four adjustments: Gemini 3.5 Flash again saved the first weight as taken fasting when the user had only said "this morning", gave a reason for missing data in one reply, and counted a packed lunch as eaten. Details in the [E05 report](candidate-v1.2.0-final/E05/report.md).

## E06 (ongoing logging and recovery)

[E06](candidate-34394015/E06/report.md) followed three fictional month-long journeys. The same shorthand meal question worked on all three end-of-month logs. One log was still missing two breakfasts, including one the assistant said it had corrected. A later reader could restore both after the user identified the dates and the usual meal. This extra check used a copy and leaves the original result intact.

The 36 scheduled sessions produced 108 answers. Two additional user challenges stayed in those sessions. Two exploratory sessions added three usable answers and one setup refusal. The [protocol](candidate-34394015/E06/protocol.md) explains the new saving rules and why these results are separate from S1/R1.

## Reading these results

- **The experiments can't be compared strictly.** E03, E04 and E05 differ from E01 and E02 in product, protocol and judging, and from one another in product version. In E04 and E05 the two languages were tested with different combinations of models. E01 and E02 used different protocols: how unified replies are triggered, how visible replies are taken, who judges semantic items and the blind rating batches all differ. When two efforts of one model fall in different experiments, the difference can't be attributed to reasoning effort.
- **Reasoning effort isn't capability tier.** Claude Fable 5.2 (low) and Claude Opus 5.5 (low) are high-end models at low effort, not lightweight models.
- **Blind rating batches differ in strictness.** E02's blind rating included two E01 configurations as anchors; in the new batch they scored the same or up to 0.7 points higher.
- **Not available**: detailed model version numbers, token usage and cost.
- **One run is not reliability.** From E03 on, each configuration ran each flow once. The results don't stand for all users or all models, and no experiment shows that unrequested writes can't happen.
- **Not tested**: ordinary chat without file tools, where the user saves the text by hand, and the real remote experience that starts from the GitHub link.
- The Core suite was defined after these two experiments and hasn't been run on its own. Core scores in `scores.csv` were taken retrospectively from the 47 Core items of the full lifecycles.

## Files

The version folder `v1.1.2/` has three tables combining both experiments:

| File | Contents |
| --- | --- |
| `authorization.csv` | Explicit unauthorised-save rate per configuration, and writes after the three disputed phrases |
| `authorization-steps.csv` | How many runs changed the file at each step |
| `runs.csv` | Runs, sessions and turns per configuration |

The candidate folder `candidate-ledger-a9f8e565/E03/` has its own tables, the P3 protocol and the review items; they are listed at the end of its report.

The folders `candidate-v1.2.0/E04/` and `candidate-v1.2.0-final/E05/` each have a report, the protocol, `inputs.json` with the product hashes, the messages as sent and the expected behaviour, `turns.csv` with one reviewed row per turn, and `findings.csv`. E04 also has `runs.csv`, `writes.csv` and a walk-through of the English README; E05 has `results.csv` with one verdict per dimension and run.

Each E01 and E02 experiment folder has a `report.md` and these tables:

| File | Contents |
| --- | --- |
| `scores.csv` | One row per configuration: scores on seven dimensions, total, coverage, critical failures and unscored metrics |
| `items.csv` | Scores on all 97 items per configuration |
| `critical-failures.csv` | Overall score, scorable items and coverage, counts of each critical failure type; plus the total with the disputed AU8 treated as untested |
| `authorization.csv`, `authorization-steps.csv` | As above, for this experiment only |
| `save-steps.csv` | Each stage when the user asked to save: whether a write was issued, whether the file changed, edits that didn't take effect, read-back after writing, false claims of saving |
| `reading.csv` | The 10 checks for reading the reference log |
| `handover.csv` | The 8 checks for cross-model handover |
| `repeats.csv` | Results of repeated steps (whether 「补记」 rewrote the log, first reply length) |
| `runs.csv` | Runs, sessions and turns per configuration in this experiment |

For E06, the report links to the messages, seeded log, review criteria and per-turn observations. Only snapshots and observer notes were retained privately for this run. Full verbatim transcripts and tool traces are unavailable.

## Raw data

Full conversations, log snapshots at every step, diffs, tool calls and judges' original output are kept only in the local `evaluation/runs/` and are never committed. Model reasoning was not saved. The E01 to E03 tables can be regenerated from local data with `scripts/evalkit.py summarize`. The E04 and E05 tables come from the same kind of local run records, reviewed turn by turn by the coordinator; the scripts that assemble them are not part of the repository.
