# Personal health log

English · [简体中文](README.zh-CN.md)

[← Back to the home page](../README.md)

AI memory and conversation length are limited, so when you start a new conversation or switch AI services, earlier chats may not fully carry over. Your health log is a Markdown file that you keep yourself. It holds your goals, eating and training habits, daily entries, foods you eat often and important conclusions. Give it to the AI in a new conversation and you can pick up where you left off.

## What to upload

| What you want to do | Files to upload |
| --- | --- |
| Set up a log for the first time | HealthAgent.md + the blank template HealthContext.md |
| Keep using an existing log | HealthAgent.md + your latest personal log |
| Only analyse a weekly report or history report | Just the report; no log needed |

HealthAgent.md tells the AI how to help you; HealthContext.md is a blank template. After setup you get your own personal log, usually called health_context.md. From then on you use that personal log, and the blank template stays unchanged. Keep your personal log outside the toolkit folder.

The Chinese versions of both files are in agent/zh-CN. If you already have a personal log, upload it with HealthAgent.md. The AI carries on with its existing structure and conventions and doesn't go through setup again.

The AI replies in the language you write in. You can use the English HealthAgent.md and chat in Chinese, or the other way round. Your log keeps its original language and structure, and switching the language you chat in doesn't make the AI rewrite or translate it.

## Setting up for the first time

Upload HealthAgent.md and HealthContext.md, then send the starter message from the home page with your own goal:

```text
Please follow HealthAgent.md and act as my long-term health assistant.
Use HealthContext.md to set up my personal health log.

My goal is to lose fat while keeping as much muscle as I can.

Start by getting to know my situation, habits and goals.
Ask me whatever you need, then suggest a plan that fits me.

Once the log is drafted, let me check it before you save it.
```

**What usually happens next:**

1. If it needs more information, the AI asks one or two questions first. If you only want to track strength training, for example, you can start by saying what you usually train.
2. You see a short draft of the log in the conversation, with a suggested next step. Anything you haven't recorded yet can be added later.
3. Check the draft, then say "Yes, save it." Download the personal log it creates, or save the full text as a Markdown file. Saying "let me see the plan first" doesn't count as agreeing to save.

You don't have to give everything at once. If you only log training, you can leave out food and weight; whenever you want to add something, tell the AI and ask it to save it to your log.

**Already have years of Apple Health data?** You can export a [health history report](../history/README.md) first and send it along during setup. The AI can learn your past weight, activity and sleep from it and ask fewer questions. You can also start logging now and add the report later.

**Saving and backups.** AI apps handle files differently. If yours can create files, download the new version. If not, ask for the full text and save it as a file yourself. Keep it in cloud storage or a folder you use often, and keep one or two older versions.

## Daily logging

Use your own words; there's no need to copy the template each time. Some made-up examples:

```text
72.4 kg this morning. Lunch was 150 g cooked rice, a serving of stir-fried broccoli and 200 g raw chicken breast, with a tablespoon of olive oil.
```

```text
Leg day: squats 80 kg 5×5, Romanian deadlifts 60 kg 3×10, the last set was tough. What should I have for dinner? I've got eggs, tofu and tomatoes.
```

```text
Yesterday's dinner was two slices of wholemeal toast and a bowl of oats with milk.
```

This meal counts towards yesterday. To write it to the file, say "Please add yesterday's dinner to my log." Anything you say you "plan" or "are going to" do is treated as a plan; tell the AI what actually happened once you've eaten or trained.

## Make the next entry easier

All numbers below are made up. Pick whatever helps. To reuse something in future conversations, ask the AI to save it, and give it your latest log in the new conversation.

**For foods you buy often, photograph the label once.** Take a clear photo of the packaging and nutrition panel, and tell the AI how you usually count portions.

> These chicken sausages are 25 g each. Save them as "chicken sausages" and count them by the sausage from now on. I haven't eaten any today.

If the label says 160 kcal and 20 g of protein per 100 g, two sausages are 50 g, about 80 kcal and 10 g of protein. The saved entry keeps the original label values and the weight per sausage. Next time, "I had two chicken sausages" is enough. If the size or flavour changes, check the new label first.

**Usual takeaway orders and regular breakfasts can have short names too.**

> Please save 40 g oats, 200 mL milk and one banana as "my usual oat cup". That's what I had today, with an extra half banana. Count the extra banana in this chat only, and don't save today's meal.

Next time "my usual oat cup" still counts one banana. For takeaway, you can save the size, extras and sauces you usually order. An occasional change only affects that meal.

**For food in the shell or batch cooking, say what you weighed.**

> This batch of prawns was 500 g in the shell and 300 g peeled. Work out the yield for this batch only.

The yield for this batch is 60%. If you've already given the peeled weight for a meal, the AI uses that weight directly and doesn't apply the 60% again. You can also record the raw and cooked weight of one pot of rice.

> The stew came to 900 g in total. I ate a third of the pot yesterday and half of what was left today. How much did I have today?

300 g yesterday, 300 g today, 300 g left. Oil and sauce for the whole pot are shared out by the amount eaten; the full recipe is only for working out portions, so log what you actually ate that day.

**Tell the AI what's worth following up.**

> For daily updates I only need calories and protein. For the next few back sessions, keep track of how many reps I get on the first set at the same weight and rest time. Please save this preference and the plan to my log.

Some questions only need a few sessions. Once you have the answer, you can stop following up.

## Saving, corrections and partial saves

HealthAgent.md tells the AI to log and calculate in the conversation by default. When you already have a log, requests that clearly name what to record, such as "log this total for me" or "add yesterday's dinner", also count as permission to save. Permission covers only what you named this time. If you just want to talk something through, say "don't write to the file yet."

- **Correct it in this chat only:** "Sorry, lunch was 150 g of chicken breast." The AI corrects its estimate in this conversation and leaves the file alone.
- **Correct the log:** "Please change yesterday's lunch in my log to 150 g." The AI changes that entry and any affected totals.
- **Save only part of something:**

```text
Please update my log with this weekly report and how I felt after waking. Only change those two things and leave everything else as it is. Tell me what you actually saved.
```

After saving, open the file and check the update date, the places the AI says it changed, and that no entries have gone missing.

## Using the 7-Day Health Report

After running the [7-Day Health Report](../shortcuts/README.md), paste the report into the AI and add how you slept, your energy and how training felt. If you resend the same week's report or rerun it the next day, HealthAgent.md tells the AI to line things up by date, count the same data once and fill in what was missing. In a newer log that stores daily values, weekly averages are calculated only when needed. After saving, check that no date appears twice and that resent values landed on the right dates. If an older log already has weekly summaries, check those totals too.

To analyse a single weekly report in a new conversation, you could ask:

```text
Please read this weekly report and point out the changes most worth noticing and any missing data. With only this week, describe this week and don't guess my usual levels. Step source: [the device category you chose, or "unverified"].
```

## Adjusting how you log

Once you've used it for a while, you can change how the AI replies at any time and ask it to save that to your log so new conversations follow it:

> From now on, daily updates only need calories and protein; skip the macro percentages. Please save this preference to my log.

> You don't need to remind me to save foods I eat often. I'll ask when I want to.

## Agreeing on when to review

These reminders only happen when you open a conversation and send a message. You can change the timing, pause them or skip one. To carry an agreement into new conversations, say separately that you want it saved.

**Once a week.** If you usually weigh yourself on Mondays, you could agree:

> Every Monday morning, the first time I report my weight, if I haven't given you last week's report yet, remind me to paste one after my watch syncs. If I skip it that week, don't ask again. Please save this agreement to my log.

Running the shortcut on Monday usually covers last Monday to Sunday. On Tuesday it covers last Tuesday to this Monday. Have the AI line things up by the dates shown in the report. Without a watch, you can simply say:

> Using only my log, review last week's eating and training. Tell me how many days were fully logged, pick the one change most worth noticing, then say what to keep or adjust next week. Don't save anything yet.

**Look at micronutrients now and then.** Once your food records are fairly complete, try it once and agree on how often if it's useful.

> Look at the well-logged days over the last four weeks and tell me which foods my calcium, magnesium and similar nutrients mostly come from. List how many days could be estimated, what information is missing, and one practical change. Count only supplements I've confirmed taking, and list them separately. Don't save anything yet.

To make it regular, you could say: "At every four-week review, ask me once whether to look at nutrition, and skip it if there isn't enough data. Please save this reminder preference."

Four weeks is only an example. With only calorie and protein totals, micronutrients are hard to work out. First check whether your records include the kinds of food, amounts and ingredients. Intake estimates can't diagnose a nutrient deficiency.

## Using the health history report

Send the [health history report](../history/README.md) to the AI to set up your personal baselines and look back at long-term changes. When you export a new report later, the dates will overlap with the old one; HealthAgent.md tells the AI to go by date and count overlapping dates once.

If you're worried the AI didn't read everything, ask:

```text
Please separate the number of tables and rows the report says it has, what you actually read, and how many rows you checked. If you only saw part of it, tell me which conclusions can't be drawn yet.
```

Seeing [END OF REPORT] at the end (【报告结束】 in Chinese reports) only shows the AI reached the end; it doesn't mean every table in between was read.

## New conversation or new AI

Upload HealthAgent.md and the personal log you saved most recently, then send:

```text
Please take over this log and keep our existing agreements. Tell me my goal, the last date each type of record covers, anything recent that's incomplete and any open to-dos. Don't change any files yet.
```

If the old conversation is full or won't open, that's fine: use the latest saved log and fill in the missing dates afterwards. To check, ask what the last complete entry and the most recent incomplete entry are, and carry on once they match what you remember.

## FAQ

**What if the AI can't save files?**
Ask it for the complete new version of the log, copy it and save it under the same file name. If it only gives you a changed section, make sure it says exactly where that section goes, and don't overwrite the whole log with it.

**What if the AI seems to have forgotten things?**
This can happen when a conversation gets long. Upload your latest log again, or start a new conversation and take over as described above.

**Not sure which of two logs is the latest?**
Check the update date at the top of each file, then the last few entries of each kind of record and any recent corrections. The one saved more recently might still be missing some records. If you're unsure, don't overwrite either; give both to the AI and ask it to point out the differences.

**Can I switch to a different AI?**
Usually, yes; the log is an ordinary Markdown file. AI apps differ in how well they read and create files and how closely they follow instructions, so after switching, check that it read your log correctly as described above.

**Do I need an Apple Watch?**
No. If you only log food, weight and training, you don't need a watch at all. The weekly report needs a watch; health history analysis also works with iPhone health data alone.

**How should I back up?**
Keep the latest version after every save, plus one or two older ones. When your log gets long, the AI asks for your agreement before moving older details to an archive file named by year, for example health_log_2026.md. Keep the archives too.
