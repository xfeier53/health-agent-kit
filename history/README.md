# Health history analysis

English · [简体中文](README.zh-CN.md)

[← Back to the home page](../README.md)

Turn the export from the iPhone Health app into trend charts and text reports you can give to an AI, right on your own computer. The metrics covered are listed below.

Two different ZIP files are involved:

- **Toolkit ZIP**: this project downloaded from GitHub. Unzip it first.
- **Health export ZIP**: your personal export from the Health app. You can usually give it to the web page as it is, without unzipping.

## Export your Apple Health data

1. Open the Health app on your iPhone and tap your profile picture in the top right.
2. Tap "Export All Health Data" and confirm. With a lot of data this takes a while, so stay on that screen.
3. Send the ZIP it creates (usually export.zip, or 导出.zip if your iPhone is set to Chinese) to your computer with AirDrop, iCloud Drive or any other way.

Several years of data can be a few hundred MB, so reading takes some time. The page shows progress.

## Using the web page

**The basic steps:**

1. Unzip the toolkit and open history/HealthHistory.html in Safari or Chrome. The page runs locally on your computer and doesn't need the internet. Use the English / 简体中文 switch in the top right to change language.
2. Click "Choose ZIP or XML file", or drag the export ZIP onto the page. If the browser can't unzip it, unzip it on your computer first and choose export.xml (or 导出.xml) inside.
3. Check the settings at the top, then download a report under "Choose what to download" (see the next section).

**Settings at the top of the page:**

- **Comparison start**: the reference period is the stretch before this date. By default it's your first weigh-in, or 28 days before the export date if there are no weigh-ins. Your first weigh-in might be from years ago, when you briefly used a scale, not when your plan began. To evaluate a plan, set this to the day the plan started.
- **Step source**: by default "Watch first, then iPhone (recommended)", which uses one source per day. You can also choose "Apple Watch only", "iPhone only" or one specific device. This setting determines the main step count. Breakdowns, such as the separate Apple Watch and iPhone step columns, the per-source baselines and the step source overview, may still include steps from other devices, so check a file before sharing it.
- **HRV and heart rate**: by default "All sources"; you can also choose "Apple Watch only".

**Optional views:**

- "01 Period comparison": choose how many days to compare (7, 28 or 90) between the reference and recent periods.
- "02 Trends": switch between year, month, week and day and between metrics to see the chart and table. The chart range (last 90, 180 or 365 days, or all history) limits the chart, the table below it and "Export chart range as CSV"; it never trims the reports or the other downloads.
- "03 Workout check": tick "Only workouts to check" to find workouts of two hours or longer, with odd durations or overlapping each other.
- "Coverage and sources": how many days each metric has records, plus data quality notes.
- "Reading notes (shown only on this device)": types found in the export that aren't analysed yet. These aren't written to any report.

Switching language doesn't require choosing the export again. Your settings stay, and the page, charts and any files you download afterwards switch to the selected language. Numbers and methods are the same in both languages.

When you're done, click "Clear export". It only clears the page; downloaded files and your original export aren't affected.

## Report types

| File | Best for | Time span | Not included |
| --- | --- | --- | --- |
| Health history report (recommended) | Giving an AI long-term changes to analyse, and looking up a particular day or week | Daily, weekly, monthly and yearly records for every year | Individual sleep segments |
| Detailed report | Checking the sleep records for a particular night | Same, plus every sleep segment | — |
| AI brief | Talking about recent weeks only | Daily for the last 28 days, plus monthly history, the period comparison, dates to check from the last year and, when recorded, the date and value of the first weigh-in | Personal baselines, step source overview, yearly and weekly summaries, earlier daily records, workout and weigh-in details, sleep segments |
| Summary TXT | A short text overview | Period comparison plus yearly or monthly statistics | Daily records |
| CSV tables | Analysing in a spreadsheet yourself, or sending only the part you need | See below | — |

The AI brief isn't limited to the last four weeks; it also carries monthly history and your first weigh-in. To share only the last few days, download and open the brief, then copy just the dates and content you need.

**What's inside:**

- The health history report and the detailed report contain daily, weekly, monthly and yearly statistics, the period comparison, personal baselines, the step source overview, all workouts, weight and body composition details, dates to check and gaps without records.
- To download the detailed report on the web page, click "Prepare detailed report" first, then download it when it's ready. The AI brief is under "More export options".
- The summary TXT can be "Period comparison and yearly overview", "Monthly heart rate and weight" or "Full monthly statistics".
- CSV:
  - "All history · daily / weekly / monthly / yearly CSV" cover all history, whatever the chart range.
  - "Export chart range as CSV" uses the period (day, week, month or year) and range currently selected for the trend chart. It includes every metric column, not just the metric in the chart, and only data from inside the range: a week, month or year that starts before the range is cut at the start of the range and recalculated from the days inside it.
  - "Export all workouts as CSV", "Weight details CSV" and "Sleep segments CSV" list individual records.

**Format and end marker:**

- The first line of the health history report, the detailed report and the AI brief gives the report type and format version (currently format 4); English reports also say "English" there. The opening lines describe the date range, source settings and what was left out, each table heading gives its row count, and the file ends with a separate line [END OF REPORT] (【报告结束】 in Chinese reports).
- English and Chinese reports have the same tables, columns, rows and numbers; only the labels differ. Key terms in both languages are listed at the end of this page.
- The summary TXT is a separate "summary format 1", and each CSV file has a single table. Neither has row counts or an end marker.

**What the source settings apply to:** every export follows the settings at the top of the page. Individual workout, weigh-in and sleep segment records aren't filtered by the "HRV and heart rate" setting.

## Supported health metrics

Some optional metrics (such as heart rate recovery, cycling, swimming, walking metrics and daily heart rate statistics) get no column when they have no values under the current settings. Other metrics (such as waist, body fat and VO₂ Max) keep an empty column even without records. A blank or "—" means no value is available. A 0 can be a recorded value or a calculated result, such as a count of zero matching samples.

**Weight and body composition**

| Metric | Unit | Daily value |
| --- | --- | --- |
| Weight, lean body mass | kg | Earliest measurement of the day |
| Waist | cm | Earliest measurement of the day |
| Body fat | % | Earliest measurement of the day |

Each metric uses its own earliest measurement of the day, so weight and body fat don't have to come from the same reading. The earliest weigh-in of a day isn't necessarily a fasting morning weight. If that earliest moment has several different readings (for example two scales recording at once), the daily table uses their median and flags a same-time conflict. The details table keeps every reading: the one equal to the daily value is marked as used; if the median isn't an actual reading, none is marked. Readings at other times that day aren't affected.

**Steps and daily activity**

| Metric | Unit | Daily value |
| --- | --- | --- |
| Steps | steps | Total from one source |
| Walking + running distance | km | Total from one source |
| Flights climbed | floors | Total from one source |
| Active energy | kcal | Activity rings first, otherwise total from one source |
| Resting energy | kcal | Total from one source |
| Exercise minutes | min | Activity rings first, otherwise total from one source |
| Stand hours | h | Activity rings first, otherwise the hours marked as stood |
| Time in daylight | min | Total from one source |
| Cycling distance | km | Total from one source |
| Swimming distance | m | Total from one source |

**Heart and cardio**

| Metric | Unit | Daily value |
| --- | --- | --- |
| HRV (SDNN) | ms | Mean of the day's samples |
| Resting heart rate | bpm | Mean of the day's samples |
| Daily mean, median, lowest and highest heart rate | bpm | All heart rate samples that day |
| Heart rate during sleep | bpm | Mean of samples inside that night's asleep intervals |
| Awake non-workout heart rate (estimated) | bpm | Median of the samples left after removing sleep and workouts |
| Walking heart rate average | bpm | Mean of the day's samples |
| Heart rate recovery (1 min) | bpm | Mean of the day's samples |
| VO₂ Max | mL/kg/min | Mean of the day's samples |
| Respiratory rate and blood oxygen during sleep | breaths/min, % | Mean of samples starting inside asleep intervals |
| Respiratory rate and blood oxygen (all day) | breaths/min, % | Mean of the day's samples |

**Sleep and recovery** (by the night sleep starts)

| Metric | Unit |
| --- | --- |
| Sleep duration | min |
| Deep, REM, core and unspecified sleep | min |
| Awake during sleep, awakenings | min, times |
| Sleep bouts, longest continuous sleep, longest gap between sleep bouts | bouts, min |
| Unrecorded time | min |
| First sleep start, last sleep end | Time, plus the full date and time |

The start and end of individual sleep segments are only in the detailed report and "Sleep segments CSV".

**Walking metrics** (mostly measured by iPhone while you walk; daily mean of samples)

| Metric | Unit |
| --- | --- |
| Walking speed | km/h |
| Step length | cm |
| Double support time, walking asymmetry, walking steadiness | % |

**Workouts**

Each workout lists the local start and end time, type, duration, energy, average and highest heart rate, distance and check notes. Daily statistics include the number of workouts, total workout time, time per workout and workouts to check.

**Sources and coverage** (the AI brief has no step source overview or personal baselines)

- Step source overview: date range, record count, dates with values and coverage for each source category.
- In the daily table: Apple Watch steps, iPhone steps, step source status, multiple sources to check, same-time reading conflicts.
- Gaps without records, dates to check, personal baselines.

Not every device produces all of these metrics; it depends on your export.

## Methods

**Dates**

- Each record counts on its local date in the export, so after travelling across time zones the date may differ from what your phone shows now.
- The export day is incomplete and isn't included in daily statistics. Sleep that ends on the morning of the export day still counts for the night before.

**Duplicates, invalid and missing data**

- Records with the same source, metric, start and end time and value count once. Heart rate is de-duplicated by source, time and value. Workouts with the same type and start and end time count once.
- Different readings of the same metric at the same moment, duplicate activity rings and overlapping sleep stages are handled by fixed rules (see below), so the results don't depend on the order of records in the export.
- Records with an unrecognised unit or value are skipped; the report gives how many and lists some of the types.
- Activity rings dated before 2015-04-24 (when Apple Watch was released) are placeholders in the export and aren't used in any statistics; the report says how many were ignored.
- The reports try to tell these cases apart: types the tool doesn't support yet (listed only in "Reading notes"), records skipped because they couldn't be recognised, no records in the export, and records filtered out by the current source settings.
- When a day has no value, the table cell is blank or shows "—"; it's left out of averages and isn't treated as zero. A 0 recorded in the export counts as usual.

**Step source**

- The step source setting determines the main step count. The separate Apple Watch and iPhone step columns, the per-source step baselines and the step source overview keep every source by design, so they may still include steps from other devices. Check a file before sharing it.
- Each day uses one source; steps from different devices are never added together. The default order is Apple Watch, iPhone, then other sources.
- If one category has several devices, the one with the most records that day is used, with a fixed order for ties. "Multiple sources to check" lists only other candidates of the same category under the current settings, not every source that wasn't chosen.
- Sources are told apart by device category, source name and device model. Two devices with the same name and model can't be told apart and count as one source.
- Steps can change noticeably when you start wearing a watch or switch devices. The report also lists Apple Watch and iPhone steps separately, so you can compare like with like.

**Energy and other totals**

- Only active energy, exercise minutes and stand hours use the activity rings first (recorded zeros included).
- When a date has several activity rings, each metric is handled separately: identical values count once, missing fields don't overwrite existing values, and when values differ, the larger one is used as the estimate of the day's total; they're never added. If the smaller one was actually a later downward correction, this can't be detected. Conflicting dates and candidate values are listed in "Dates to check".
- Without rings, Apple Watch is used first; without watch records, the source with the most records that day.
- The tool never adds a workout's energy to daily active energy. Device active and resting energy are estimates and don't equal an actual calorie deficit.

**Sleep**

The report uses two different time windows for sleep:

- **Nightly sleep statistics**: segments are assigned by their local start time; segments starting between 18:00 and 14:00 the next day count for that night.
- **Awake non-workout heart rate**: all asleep periods of the day are removed, including naps and segments outside the night window.

How segments are merged:

- Asleep segments of the same night are merged and not counted twice.
- When segments overlap, explicit awake time comes before asleep; specific stages come before unspecified sleep; within the same level, Apple Watch comes before other sources. Time only in bed doesn't count as asleep.
- When different stages at the same level (for example deep and REM) overlap, the time can't be assigned to either and counts as unspecified sleep; total sleep stays the same. The data quality notes list how many nights and minutes were affected.
- A night with only in-bed or awake records has no sleep duration.
- First sleep start and last sleep end are the earliest and latest asleep moments of the night. They can include an afternoon nap and aren't your bedtime and wake-up time.
- Durations use real elapsed time and stay correct across daylight saving changes.

**Heart rate**

- All valid heart rate samples are read, assigned to the local date of each sample and summarised per day only.
- The daily mean and median are calculated over samples. The watch usually samples more often during workouts, so those periods carry more weight and can affect the daily mean and median; these aren't time-weighted daily averages.
- Heart rate during sleep uses only samples inside that night's actual asleep intervals and belongs to that night.
- Awake non-workout heart rate (estimated): asleep periods and recorded workouts are removed first, with periods that cross midnight or overlap merged, then the median of the remaining samples is used. Everyday activity such as walking that wasn't recorded as a workout is still included. Days without sleep records can't remove sleep time and are flagged in the daily table.
- The "HRV and heart rate" setting applies to HRV, resting heart rate, daily heart rate statistics, heart rate during sleep and awake non-workout heart rate. Walking heart rate average, heart rate recovery, respiratory rate, blood oxygen and VO₂ Max aren't affected. Average and highest heart rate in the workout table come from each workout's own statistics.

**Period statistics and the period comparison**

- Weekly, monthly and yearly values are equal-weight averages of the daily values in the period; missing dates are left out.
- Exceptions: workouts, workout time and workouts to check are totals for the period; time per workout is divided by the number of workouts with a duration.
- In the period comparison, the reference period is the N days before the comparison start, and the recent period is the last N days before the export date (not earlier than the comparison start). The two don't have to be next to each other. When they have different lengths, totals aren't compared.

**Personal baselines**

- Windows: all history, plus the last 365, 180, 90, 28 and 7 calendar days up to the day before the export. Windows are cut by date, not by the last N records.
- Each metric first gets one value per day or per night; then the mean, median, P10, P25, P75, P90 and population standard deviation are calculated. Percentiles use linear interpolation at position (n−1)×p of the sorted values.
- With one value, only that value is listed; with fewer than 7, the row is marked as a small sample.
- Coverage is the share of window days with records and never exceeds 100%.
- Workout duration is counted per workout and per type, currently only for "All history": the count is the number of workouts, and the number of workout dates and the average per week are listed too.
- Personal percentiles are only for comparing with yourself and aren't medical standards.

**Workout flags**

Workouts of 120 minutes or more, without a duration, with a duration clearly longer than the start-to-end span, or overlapping another workout are flagged for checking. They stay in the statistics; more than two hours can be perfectly normal.

**How this differs from the 7-Day Health Report**

- The weekly report takes steps only from the source chosen in the shortcut, which isn't guaranteed to be the watch, and sleep may not fully subtract overlapping awake records.
- Health history analysis chooses the step source day by day and subtracts overlapping awake time from sleep.
- So the numbers can differ slightly. For long-term comparisons, use data measured the same way with enough coverage. If you've already confirmed the device source for a day, don't let another report's default override it.

This tool can't fully reproduce how the Health app calculates its own statistics, so some days may differ from what the Health app shows.

## Mac command-line script

If you'd rather not use the web page, you can create reports directly with a script on a Mac. It needs Node.js 22 or later; without Node.js, just use the web page.

**Double-click**: double-click HealthReport.command in the history folder and choose the export ZIP or export.xml in the window that opens. It creates the health history report in English and selects it in Finder. If macOS blocks the file, use the Terminal commands below instead.

**In Terminal**: first `cd` into the toolkit folder you actually unzipped (its name may include a version number), then run the script. These examples assume the export ZIP is in your Downloads folder:

```bash
bash history/HealthReport.command ~/Downloads/export.zip
bash history/HealthReport.command --detailed ~/Downloads/export.zip
bash history/HealthReport.command --brief ~/Downloads/export.zip
bash history/HealthReport.command --watch-only ~/Downloads/export.zip
bash history/HealthReport.command --lang zh-CN ~/Downloads/export.zip
bash history/HealthReport.command --help
```

- No option: creates the health history report Health-Report-<export date>.txt.
- `--detailed`: creates the detailed report Health-Detailed-<export date>.txt.
- `--brief`: creates the AI brief Health-Brief-<export date>.txt.
- `--watch-only`: uses Apple Watch steps only for the main step count; works with the options above. Breakdowns may still include steps from other devices, so check the file before sharing it.
- `--lang zh-CN`: writes the report, messages and errors in Simplified Chinese. The default is `--lang en`. With only a language option and no file, a file picker opens.
- `--brief` and `--detailed` can't be used together.
- Reports are saved in the same folder as the export ZIP or XML. If a file with the same name exists, a number is added, for example Health-Report-2026-12-21-2.txt; nothing is overwritten.
- The script uses the same defaults as the web page: one step source per day (watch, then iPhone, then other sources) and all sources for HRV and heart rate. To use Apple Watch heart rate only, or one specific step device, use the web page.

Upgrading from v1.0.0? Without options, v1.0.0 created a full report with sleep segments and watch-only steps. Now add `--detailed` for sleep segments and `--watch-only` for the old step source.

## Asking an AI to analyse

You usually only need to send the report TXT, not the raw export.zip. The prompts below can be copied as they are and say which file they need.

**First look at a history report** (health history report or detailed report)

```text
First tell me the range you actually read, the data sources and the main gaps. Using metrics with enough records, describe my personal baselines and long-term changes, with dates and evidence. If I haven't said what my goal is, just describe what you see. Don't change my log for now.
```

**Recent weeks only** (the AI brief works too)

```text
Please look at the last 28 days. Compare with my history only where a comparable baseline exists, and give the time range and sources. Without a baseline, describe only the recent changes and what's uncertain.
```

**Find weeks with short sleep** (needs the health history report, or the weekly or daily CSV)

```text
Look at my sleep over the past year. Describe the monthly changes first, then list the weeks with short sleep and how many valid nights each had. If you only have monthly data, stop at monthly conclusions.
```

**Check completeness** (only for the health history report, detailed report and AI brief)

```text
Please separate the number of tables and rows the report says it has, what you actually read, and how many rows you checked. If you only saw part of it, tell me which conclusions can't be drawn yet.
```

## FAQ

**The export ZIP won't open?**
Unzip it on your computer first, then choose export.xml (or 导出.xml) inside. If that still fails, try a recent version of Safari or Chrome.

**What's the difference between export.xml and export_cda.xml?**
export.xml (called 导出.xml on some Chinese-language iPhones) is the health data itself, so choose that. export_cda.xml is a clinical document format that this tool doesn't read.

**Nothing happens when I click download?**
Some in-app browsers don't support downloads. Save HealthHistory.html to your computer and open it directly in Safari or Chrome. "Download requested" only means the browser received the request; check your downloads list for the file.

**Reading is slow?**
Years of data is a lot, so reading takes a while. Keep the page open.

**The report doesn't match the Health app?**
Common reasons: the report takes steps from one source while the Health app's summary combines devices; the export day isn't included; sleep is assigned and subtracted differently. See "Methods" above.

**A metric is missing, or a whole column is empty?**
Either the export has no records for it, or the current source settings filtered it out. "Coverage and sources" on the page lists metrics with no values under the current settings; change the source settings and look again to tell which.

**Steps changed a lot in one year?**
This usually happens when you start wearing a watch or switch devices. Check "Step source overview" in the report, and compare Apple Watch or iPhone steps on their own.

**The report is too big for the AI?**
Decide what question you want answered first. For long-term trends, the health history report is much smaller than the detailed report, and you can ask the AI to read the personal baselines at the top first, then other tables as needed. For a full year of weekly data, send just "All history · weekly CSV". For recent weeks, use the AI brief or the summary.

## Key terms in English and Chinese

| English | 中文 |
| --- | --- |
| Health history report | 历史分析报告 |
| Detailed report | 详细报告 |
| AI brief | 给 AI 的简报 |
| Summary TXT | 摘要 TXT |
| Reference period, recent period, comparison start | 参考期、近期、比较起点 |
| Valid days | 有效天数 |
| Personal baselines | 个人基准 |
| Step source overview, step source status | 步数来源概况、步数来源状态 |
| Multiple sources to check | 多来源待核对 |
| Same-time reading conflicts | 同刻读数冲突 |
| Dates to check | 需要确认的日期 |
| Gaps without records | 无记录区间 |
| Activity rings | 活动圆环 |
| Exercise minutes (Apple's Exercise ring) | 锻炼分钟 |
| Workouts (recorded workout sessions) | 训练 |
| Sleep duration, unspecified sleep, unrecorded time | 睡眠时长、未分期睡眠、无记录间隔 |
| Awake non-workout heart rate (estimated) | 清醒非训练期心率（估算） |
| [END OF REPORT] | 【报告结束】 |
