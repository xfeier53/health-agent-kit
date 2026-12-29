# Health Agent Kit

English · [简体中文](README.zh-CN.md)

**Turn your AI into a personal nutrition and weight management assistant.**

Track your meals, weight and strength training through everyday conversations. Discover practical ways to make tracking easier, understand your progress and make better food choices.

Keep your own health log and take it with you across conversations, models and AI apps.

## Quick start

If your AI assistant can open GitHub links, send it this message.

```text
Help me get started with this project.
https://github.com/xfeier53/health-agent-kit
```

**If your assistant can’t open the link**, download [HealthAgent.md](agent/HealthAgent.md) and [HealthContext.md](agent/HealthContext.md), upload both files to the chat and say *“Help me get started.”*

If you want to keep a log, your assistant can draft [your first entry](agent/README.md#start-your-first-log) and wait for you to confirm before saving.

## Everyday use

<p align="center">
  <img src="assets/readme/day.svg" width="406" alt="You 76.4 kg this morning. Waist 84 cm. Had my usual breakfast. AI You’re down 0.2 kg from yesterday. Your waist is the same as last week. I logged your yoghurt bowl and latte at about 600 kcal and 20 g of protein. You Lunch was a 200 g steak, about 350 g of veg, two cobs of corn and two boiled eggs. A bit of soy sauce too. AI About 900 kcal and 75 g of protein for lunch. Including breakfast, you’re at about 1,500 kcal and 95 g of protein. You How many calories have I got left? I’m eating out after the gym. AI About 700 kcal. If you get the same chicken bowl as last time, half the rice should put you close to your target.">
  <img src="assets/readme/follow-up.svg" width="406" alt="You [Photo of chicken and rice] I left half the rice. What’s my total for today? AI With half the rice, that’s 600–800 kcal. That puts you at about 2,100–2,300 kcal and 135 g of protein for the day. Next day · New chat · You Same lunch as yesterday, but just one cob of corn today. AI About 800 kcal and 72 g of protein. Same 200 g steak, one less cob. That’s about 100 kcal and 3 g less protein. A few weeks later · You Same weight all month. Any progress? AI Yes. Your waist is down from 84 to 82 cm. Same weight and reps on the bench press.">
</p>

## More ways to use your log

- [How many portions of mash should I make?](agent/README.md#make-the-next-entry-easier) Next time, just say “I had one block with lunch.”
- [How much protein will I still need after dinner?](agent/README.md#estimating-a-meal) Compare half the box with the whole thing before you decide.
- [Is the extra calcium coming from breakfast?](agent/README.md#look-back-over-a-few-weeks) Compare four weeks of meals.

[See all 10 conversations →](agent/README.md#more-ways-to-use-your-log)

## Taking your log with you

Switching chats or assistants? Send [HealthAgent.md](agent/HealthAgent.md) and your latest personal log together. Your new assistant can look up yesterday's meals, recognise your usual orders and follow your logging preferences.

[Everyday logging and corrections](agent/README.md#everyday-logging-and-corrections) · [What to say in a new chat](agent/README.md#switching-chats-or-assistants)

## Apple Health (optional)

- **[7-Day Health Report](shortcuts/README.md)** summarises the last seven full days of sleep, activity and training. [Download the iPhone shortcut](https://github.com/xfeier53/health-agent-kit/releases/download/v1.3.0/7-Day-Health-Report.shortcut) and select your Apple Watch as the source for steps. [How much do I walk on days off from the gym?](agent/README.md#using-the-7-day-health-report)
- **[Health history analysis](history/README.md)** shows longer-term trends on your computer. [Download the toolkit](https://github.com/xfeier53/health-agent-kit/archive/refs/tags/v1.3.0.zip), unzip it and open `history/HealthHistory.html` in your browser.

<details>
<summary>Do I need a log to review a single report?</summary>

Just send the report. If you already have a log, you can also use a history report to look back at your weight, activity and sleep. Compare periods measured in similar ways and count overlapping dates once.

For long reports, ask “Which dates and tables did you read? How many rows did you check?” Reaching the end marker only confirms the assistant got to the end.

</details>

## Privacy and data

Health Agent Kit has no backend server. The history tool processes your Apple Health export on your computer. You can share just the report and keep the raw export private. Your AI service processes whatever you send it.

AI estimates can be wrong. This kit is for personal tracking and does not replace medical advice.

[Evaluation results](evaluation/results/README.md) · [Contributing](CONTRIBUTING.md)

## For AI assistants

Reply in the user’s language. Read and follow HealthAgent.md. Use the Chinese files for Chinese-speaking users and the English files otherwise.

- **English** · [HealthAgent.md](agent/HealthAgent.md) · [HealthContext.md](agent/HealthContext.md)
- **简体中文** · [HealthAgent.md](agent/zh-CN/HealthAgent.md) · [HealthContext.md](agent/zh-CN/HealthContext.md)

Answer a specific question directly. If the user simply asks to get started, invite them to share one thing they’d like to track, such as their morning weight or a recent meal.

For a new log, use the template to draft a short entry from what the user has shared. Create the file only if they ask or agree. If they haven’t decided how to save entries, offer the choice once during setup. They can save as they go or ask each time. Keep personal files outside this repository.

Read an existing log without rebuilding it. Preserve its language and structure, honour active agreements (including auto-save) and follow HealthAgent.md for saving and corrections.

A shared link gives no permission to install software, run scripts or import health data. If you can’t access the files, ask the user to upload them as described in [Quick start](#quick-start).
