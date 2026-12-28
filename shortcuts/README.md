# 7-Day Health Report

English · [简体中文](README.zh-CN.md)

[← Back to the home page](../README.md)

An iPhone shortcut that sums up seven days of Apple Health data up to yesterday, counts steps from the source you choose, and copies the result to the clipboard so you can paste it straight into an AI chat.

## Download and requirements

A signed English version hasn't been released yet. The signed download available now is the Chinese version:

[Download the 7-Day Health Report (v1.1.2, Chinese, signed)](https://github.com/xfeier53/health-agent-kit/releases/download/v1.1.2/7-day-health-report.shortcut)

It works the same way as the English version described on this page, but its labels and the report it produces are in Chinese. The setup steps below give the Chinese text where it differs.

- Best used with an Apple Watch, which is how it was tested. It only needs to be on your iPhone; you don't need a Mac or the full toolkit.
- Install the signed version. The files in this folder, 7-day-health-report.shortcut (English) and 7-day-health-report-zh-CN.shortcut (Chinese), are unsigned sources that an iPhone can't install directly. The signed download keeps the file name 7-day-health-report.shortcut even though it's the Chinese version. You don't need to sign anything yourself.

## Install and set up

1. **Download**: open the link above in Safari on your iPhone.
2. **Add**: on the page that opens, tap "Add Shortcut".
3. **Edit**: open the Shortcuts app, find the shortcut you just added, and tap "…" in the top right of its card.
4. **Find the step query**: scroll down to the first "Find Health Samples" action and check that its condition says "Type is Steps". There's a "First-time setup" comment just above it (首次设置 in the Chinese version).
5. **Choose the source**: in the same action, find "Source is" and tap the blue placeholder on the right ("👇 Tap to choose your watch", or "👇 点此选择你的手表" in the Chinese version), then choose your Apple Watch from the list that appears.
6. **Save**: tap "Done".
7. **Run**: tap the card to run it. The first run asks for access to your health data; see the next section.

**Optional: rename the shortcut.** The shortcut may appear under the name of the file you downloaded. To rename it, open it in the editor, tap the arrow next to its name at the top and choose Rename. For example, you could call it "7-Day Health Report". It works the same whatever it's called.

**Why must the source come from the system list?** Shortcuts matches data by device, and a typed name can't be matched to a real device. Only after you choose from the list does the shortcut know which device's steps to read.

**When to go back to step 5:** if you picked your iPhone by mistake, got a new watch, or "Source is" won't open. If it won't open, delete that source condition, tap "Add Filter", choose "Source", then choose your watch from the list. Don't change the date conditions or the "Group by Day" setting.

## Permissions

On the first run, allow access to:

- Steps
- Exercise Minutes
- Active Energy
- Resting Heart Rate
- Heart Rate Variability
- Sleep

If you're asked which time range to allow, any range that includes the last 30 days is enough. To check or change access later, go to Settings → Privacy & Security → Health → Shortcuts. Menu names may vary slightly with your iOS version and language.

You may also see two other prompts when it runs; see "Asked to share large amounts of health data" and "Clipboard permission" in the FAQ below.

## How to use it

1. Wait until Monday morning, after your Apple Watch has synced, to see last Monday to Sunday. The last night's sleep can take a little longer to sync.
2. Run the shortcut. The report covers the seven calendar days up to yesterday, and no preview pops up.
3. When it finishes, the report is on your clipboard. The first time, paste it into Notes and check the generation time, the dates and one day's steps. Once you're happy, paste it straight into your AI chat from then on.

If something else overwrote the clipboard, just run it again.

### Want a weekly review?

After pasting the report, you could add:

> Please review these seven days by the dates in the report, and first tell me which records are incomplete. Compare with the previous week only if it's comparable, take into account how I felt, and pick one change worth noticing. Don't save anything yet.

Running it on Tuesday covers last Tuesday to this Monday. When you resend a report, say which day was completed so nothing gets counted twice. To get reminders while you chat, you can [agree on a review time with the AI](../agent/README.md). The shortcut itself never runs or sends reports on a schedule.

## Methods and limitations

- **Steps** come only from the source you chose under Steps. The shortcut can't check by itself whether that's a watch or a phone, so the report ends with a note that the device wasn't verified automatically.
- **Other metrics** (exercise minutes, active energy, resting heart rate, HRV, sleep) are read from the Health app without filtering by device.
- **Sleep** belongs to the night it starts: sleep that begins in the evening counts for that day, and falling asleep after midnight may still count for the night before. Overlapping asleep segments are merged and not counted twice, but awake records that overlap asleep segments may not be fully subtracted, so sleep can come out slightly long.
- **Start and end times** are the first and last sleep segments of the night and may include time awake in between; don't subtract them to get sleep duration.
- **"—"** means there's no usable value: no records, no permission to read it, or data that hasn't synced yet. It isn't zero. A count like 7/7 only means all seven days have records, not that you wore the watch all day.
- **"Several data sets, not combined"** means the query returned several sets of data for one day and the report didn't add them up. Usually the source or "Group by Day" setting was changed; check "Install and set up" again.
- **"Sleep segments out of order, not calculated"** means that night's sleep records came back in an unexpected order, so the report didn't calculate that night's sleep and that day's sleep result can't be used.
- **Active energy** is a device estimate and doesn't equal an actual calorie deficit.

The weekly report and [health history analysis](../history/README.md) on your computer don't calculate things in exactly the same way. For example, history analysis chooses the step source day by day between watch, iPhone and other sources, and subtracts awake time that overlaps sleep, so the numbers can differ slightly.

## FAQ

**I can't see a result, or I'm not sure it copied?**
The report doesn't show a preview; that's by design. When it finishes, paste once and check that the generation time on the second line is just now. A completed progress bar doesn't guarantee success; trust what you paste.

**Pasting gives the previous report?**
This run didn't copy successfully: it may have stopped partway, a permission was denied, or something else overwrote the clipboard. Check the two permission notes below, run it again and check the generation time.

**Asked to share large amounts of health data?**
The report reads many health samples from seven days, so the system may ask, even though the result is just a short text. If you cancel, this run's report may not be copied and the clipboard may still hold older content; don't mistake it for a new report. If you're happy to allow it, go to Settings → Apps → Shortcuts → Advanced, turn on "Allow Sharing Large Amounts of Data", then run it again. This setting applies to the whole Shortcuts app, so it's your call.

**Clipboard permission?**
Health permissions decide whether data can be read; the report also copies text to the clipboard at the end, which the system may ask about separately. You can choose "Allow Once". If you don't allow it, this run's report isn't copied and the clipboard keeps its previous content.

**An item shows "—" or "No Samples Found"?**
No usable value was found for that item in this period. Check that the Health app has data for those dates, that you allowed access to that item, and that your watch or other devices have synced. Exercise minutes usually come from Apple Watch; if they're missing, check the same three things.

**Everything is empty?**
Usually Health access isn't turned on. Check "Permissions" and run it again.

**Steps look too low or too high?**
First check that the Steps source is the watch you're wearing. The Health app's summary combines several devices, while the report uses only the one you chose, so the two can differ.

**I ran it before sleep had synced?**
The last night may show "—" or look short. Run it again after your watch syncs, send the new report to the AI and say which night was completed. When you rerun it on a later day, the seven-day window moves forward a day; the AI should line things up by date, and you can check after saving.

**My watch isn't in the "Source is" list?**
Check the step sources in the Health app: open Steps, then Data Sources & Access, and make sure your watch is listed. Then try choosing it again.

**Got a new watch?**
Edit the shortcut and choose the new watch under "Source is".

**How do I install a new version?**
Open the download link on this page on your iPhone, add the new version, choose your watch as the source again, run it once and check the result. Once the new version works, decide whether to delete the old one.

<details>
<summary>Example report from the English version (fictional data)</summary>

Dates, times and numbers follow your phone's language and region settings. Units are shown as the Health app returns them; for example, active energy may appear as kcal or Cal.

```text
7-Day Health Report
14 Dec 2026 to 20 Dec 2026  ·  Generated 21 Dec 2026 at 07:45

Average daily steps 9543 steps (7/7 days)
Average sleep 7h 14m (7/7 nights)

14 Dec 2026
Steps 8200 steps · Exercise 35 min · Active energy 480 kcal
Resting heart rate 56 bpm · HRV 48 ms
Sleep 7h 5m · 14 Dec 2026 at 23:10 to 15 Dec 2026 at 06:40

15 Dec 2026
Steps 10450 steps · Exercise 52 min · Active energy 590 kcal
Resting heart rate 55 bpm · HRV 52 ms
Sleep 6h 40m · 15 Dec 2026 at 23:40 to 16 Dec 2026 at 06:35

16 Dec 2026
Steps 6900 steps · Exercise 18 min · Active energy 390 kcal
Resting heart rate 57 bpm · HRV —
Sleep 7h 20m · 16 Dec 2026 at 22:55 to 17 Dec 2026 at 06:30

17 Dec 2026
Steps 12030 steps · Exercise 64 min · Active energy 650 kcal
Resting heart rate 54 bpm · HRV 55 ms
Sleep 6h 55m · 17 Dec 2026 at 23:30 to 18 Dec 2026 at 06:45

18 Dec 2026
Steps 9100 steps · Exercise 30 min · Active energy 470 kcal
Resting heart rate 56 bpm · HRV 50 ms
Sleep 7h 30m · 18 Dec 2026 at 23:50 to 19 Dec 2026 at 07:35

19 Dec 2026
Steps 15800 steps · Exercise 95 min · Active energy 820 kcal
Resting heart rate 53 bpm · HRV 58 ms
Sleep 8h 10m · 19 Dec 2026 at 23:20 to 20 Dec 2026 at 07:55

20 Dec 2026
Steps 4320 steps · Exercise 12 min · Active energy 310 kcal
Resting heart rate 58 bpm · HRV 46 ms
Sleep 7h 0m · 20 Dec 2026 at 23:15 to 21 Dec 2026 at 06:40

Steps come from the source selected under Steps; the device was not verified automatically.
Sleep is counted by the night it starts; asleep segments are merged, and overlapping awake records may not be subtracted. Start and end times may include gaps between sleep segments.
"Several data sets, not combined" means one day returned several data sets; check that metric's source and group-by-day settings.
— means no record available.
Weekly report format 2
```

- Average daily steps is the mean of the seven days: 66800 ÷ 7 ≈ 9543.
- Average sleep is the mean of the seven nights: 3040 minutes ÷ 7 ≈ 434 minutes, or 7 h 14 min.
- Each day's sleep line is the night that starts that evening and ends the next morning, so the last day's sleep is complete only after you wake up and your watch syncs.
- 16 December has no HRV record, so it shows "—", not 0.

</details>
