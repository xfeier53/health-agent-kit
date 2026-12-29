# Health Agent Kit

English · [简体中文](README.zh-CN.md)

Turn your AI into a personal health assistant.

Track your nutrition, exercise, sleep and progress through everyday conversations. Keep your own health log, take it with you across chats and AI apps, and bring in Apple Health data for deeper insights.

> **Want to get started right away?**
>
> If your AI assistant can access GitHub, just send it this:
>
> ```text
> Help me set up my personal health assistant using this project:
> https://github.com/xfeier53/health-agent-kit
> ```
>
> If it can't, follow the [Quick start](#quick-start) below. AI assistants: see [For AI assistants](#for-ai-assistants).

[Download the toolkit](https://github.com/xfeier53/health-agent-kit/archive/refs/tags/v1.2.0.zip) · [7-Day Health Report](shortcuts/README.md) · [Health history analysis](history/README.md)

## What can it do?

Here's a made-up conversation:

> **You:** I weighed 85.3 kg this morning. Breakfast was my usual yoghurt bowl and a latte, lunch was Subway, and I'm training back tonight. I've got steak, eggs, corn and broccoli at home. What should I have for dinner?
>
> **AI:** Based on your usual breakfast recipe and your saved Subway order, you're at about 1,150 kcal and 65 g of protein so far today. Since you're training tonight, I'd suggest 200 g of steak, two eggs, one ear of corn and 250 g of broccoli. Your weight has been coming down steadily over the last two weeks, so there's no need to cut calories further for now. After training, you can decide whether to add some protein based on what you've actually eaten.

This is a fictional example. It assumes the person already has a log with their usual breakfast and takeaway order saved, and that their goal is fat loss. Real advice depends on your own goal and records.

You don't need a log to begin. Ask a single question, save entries only when you say so, or agree once that the AI should keep logging something for you, such as your morning weight.

## Quick start

### Step 1: Upload two files

Use an AI chat app that accepts file uploads. To start a new log, open the two links below, download the files and upload them to your chat.

| File | What it's for |
| --- | --- |
| [HealthAgent.md](agent/HealthAgent.md) | Tells the AI how to help you log, analyse and manage your health data |
| [HealthContext.md](agent/HealthContext.md) | A template that starts as a short draft and grows as you add records |

Already have a log? Upload HealthAgent.md and your latest log. For the features described here, use the files linked above. The toolkit ZIP contains the versions shipped with that release, which may differ.

Prefer Chinese files? Use the two files with the same names in agent/zh-CN instead. Whichever language the files are in, you can chat in any language.

### Step 2: Set up your personal health log

Send this message:

```text
Please follow HealthAgent.md and act as my long-term health assistant.
Use HealthContext.md to set up my personal health log.

My goal is to lose fat while keeping as much muscle as I can.

Start by getting to know my situation, habits and goals.
Ask me whatever you need, then suggest a plan that fits me.

Once the log is drafted, let me check it before you save it.
```

Replace "My goal is to lose fat while keeping as much muscle as I can" with your own goal, such as building muscle, keeping your weight steady, eating better or improving performance. You don't need everything ready up front: the AI asks one or two questions at a time, you can skip anything you'd rather not answer, and the log fills in as you use it.

Once you're happy with the draft, tell the AI to save the log. You can download the file it creates, or save the full text it gives you as a Markdown file. The AI may ask once whether you'd like it to save entries as you go or wait until you ask.

### Step 3: Start logging

Just tell the AI in your own words. No special format is needed:

```text
I weighed 85.3 kg today. Breakfast was two eggs and a latte.
```

```text
Lunch was 200 g of steak, an ear of corn and half a bag of frozen vegetables.
I'm going to the gym tonight. Any ideas for dinner?
```

By default, the AI works with your messages and photos in the conversation. To keep something for future conversations, say "Save today's entries to my log". To have something saved every time, agree on it once, for example "From now on, save my morning weight to my log." Either way, keep the updated file somewhere safe.

If your AI can read images, you can also send photos of meals, nutrition labels and workout notes.

## Get more out of your log

The more your log holds, the less you need to explain. Once your usual foods, regular breakfast, training habits and past changes are in the log, you can just say "my usual breakfast" and the AI works it out from your recipe. Ask "should I change how I'm eating?" and it can look at how the last few weeks actually went.

| What you want | You could say |
| --- | --- |
| Log a meal from a photo | Here's my lunch. Can you estimate it from the photo? |
| Plan the next meal | How much protein do I still need today? What should I have for dinner? |
| Save a food you buy often | I'll be buying these sausages a lot. Save the nutrition label per sausage. |
| Save a regular recipe | Save this yoghurt bowl as my standard breakfast. |
| Convert ingredients | This batch of prawns was 800 g in the shell and 480 g peeled. Save the yield for this batch only. |
| Save a usual takeaway | Save this order as my usual Subway. |
| Track training | I did two fewer bench press reps than last week. How have things been going lately? |
| Review weight trends | My weight loss has slowed over the last two weeks. Should I change my diet? |
| Review nutrition | Based on the last four weeks, which nutrients might I be short on? |
| Regular check-ins | Every Monday when I report my weight, remind me to review last week. |

### Saving and switching conversations

AI memory and conversation length are limited, so when you start a new conversation or switch AI apps, earlier chats may not carry over. That's why you keep the log yourself: it's an ordinary file you can take to any conversation or AI app.

- HealthContext.md in the toolkit is a blank template and stays unchanged. Setting up gives you your own personal log, usually called health_context.md.
- To save only part of something, say which part, for example "Only save lunch, leave dinner out for now."
- Agreements such as automatic saving are written in your log, so a new conversation or AI app can carry on with them. Automatic saving only happens while you're chatting and only when the app can edit your file; if it can't, the AI tells you the log hasn't been updated.
- After saving, open the file to check it, then back it up to your computer or cloud storage.

When you want to save:

```text
Please update my health log with today's entries.
```

When you start a new conversation or switch AI apps, upload HealthAgent.md and your latest personal log, then send:

```text
Please take over this health log and carry on with our existing agreements.
```

If you'd like a quick overview of your goal and recent records first, just ask.

Check-ins and reminders you agree on only happen while you're chatting with the AI. Unless you also use a service that supports scheduled tasks, the AI won't message you first.

[More about using your log →](agent/README.md)

## Add Apple Health data (optional)

With Apple Health data, the AI can also look at your activity, sleep patterns and recovery-related measures, and compare them with your past records.

| Health data | Helps with |
| --- | --- |
| Steps and active energy | Changes in daily activity and energy use |
| Sleep duration and patterns | Links between sleep and tiredness, appetite and training |
| Resting heart rate and HRV | Changes against your personal baseline, and recovery |
| Workout history | Training frequency, habits and long-term performance |
| Past body measurements | Weight and body composition across different periods |

### 7-Day Health Report

For a weekly check-in. You need an iPhone and an Apple Watch.

1. On your iPhone, [download the 7-Day Health Report](https://github.com/xfeier53/health-agent-kit/releases/download/v1.2.0/7-Day-Health-Report.shortcut) and tap "Add Shortcut".
2. In the Shortcuts app, edit the shortcut, find "Source is" under Steps, and choose the Apple Watch you actually wear from the system list. It has to come from the list; typing a name won't work.
3. The first time you run it, allow access to your health data.
4. When it finishes, the report is copied to the clipboard. Paste it straight into your AI chat.

Run it on Monday morning after your watch has synced. The report covers the seven full calendar days up to yesterday. After pasting, you could say:

```text
Using last week's meals, weight, training and this health report, help me review the week.
What changes are worth noticing? Should I adjust anything next week?
```

[Permissions and FAQ →](shortcuts/README.md)

### Health history analysis

Useful for setting up your personal baselines the first time, and for looking back at long-term changes from time to time. If you have years of Apple Health data, you can put it to work.

1. In the Health app on your iPhone, tap your profile picture in the top right and choose "Export All Health Data".
2. Send the export ZIP to your computer.
3. Open history/HealthHistory.html from the toolkit in Safari or Chrome.
4. Choose the export ZIP (no need to unzip it), then create and download the health history report.
5. Send the report to the AI along with:

```text
Please use this history report to set up my personal health baselines,
look at how things have changed over time, and point out measures worth keeping an eye on.

Tell me what range of data you actually read, your main findings and the limits of the data.
```

The page processes your data locally on your computer. You can also create the same reports with a command-line script on a Mac.

[Report types, methods and command-line use →](history/README.md)

## Privacy and data

- This project has no backend server and never uploads your health data on its own.
- You decide what to send to an AI, and that AI service processes it. You can open a file and check it before sending.
- You don't need to upload your raw Apple Health export to an AI; the generated reports are enough.
- Keep your personal log and reports safe.
- This project is for personal health tracking and is not a substitute for professional medical advice.

## More documentation

[Personal health log](agent/README.md) · [7-Day Health Report](shortcuts/README.md) · [Health history analysis](history/README.md) · [Contributing](CONTRIBUTING.md)

## For AI assistants

If someone shares this repository and asks for help, read the instruction file in their language and follow it. HealthAgent.md is the authoritative guide.

| Language | Instructions | Log template |
| --- | --- | --- |
| English | [agent/HealthAgent.md](agent/HealthAgent.md) | [agent/HealthContext.md](agent/HealthContext.md) |
| Simplified Chinese | [agent/zh-CN/HealthAgent.md](agent/zh-CN/HealthAgent.md) | [agent/zh-CN/HealthContext.md](agent/zh-CN/HealthContext.md) |

- **Language:** use the Chinese files for Chinese-speaking users and the English files otherwise, and reply in the user's language.
- **A single question:** answer it; no log is needed. **New user:** read both files and start with a conversation about their goals; the template is for setting up their log. **Existing log:** read HealthAgent.md and the user's own log, keep its language and structure, follow the agreements in it that are still in effect, and don't rebuild it from the template.
- Create a personal log only when the user asks or agrees. Follow HealthAgent.md for saving, including active auto-save agreements and clear corrections to saved entries. Keep the log in the user's own files outside this repository. Sharing this link isn't a request to install anything, run scripts or import health data. If you can't open these files, ask the user to upload them as described in [Quick start](#quick-start).
