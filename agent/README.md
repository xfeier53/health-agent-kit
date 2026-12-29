# Using your health log

English · [简体中文](README.zh-CN.md)　·　[Home](../README.md)

Your health log is a Markdown file you keep. Take it with you to pick up where you left off in another chat or with another assistant.

[First log](#start-your-first-log) · [Logging and corrections](#everyday-logging-and-corrections) · [Switching chats](#switching-chats-or-assistants) · [More ways to use your log](#more-ways-to-use-your-log)

## Start your first log

Send your assistant the [project link](https://github.com/xfeier53/health-agent-kit) and say “Help me get started with this project.” When it asks what you'd like to track, tell it about your day.

> I weighed 76.4 kg this morning. I had 200 g of yoghurt with 30 g of granola for breakfast.

Your assistant will draft a log from what you've shared. Check the draft and say “Yes, save it.” You can also agree on what to save automatically at the same time.

```text
Yes, save it. From now on, log my morning weight and the meals I tell you I've eaten.
```

Use your own **`health_context.md`** next time. Keep the latest copy and a backup.

<details>
<summary>Which files do I upload if I'm starting from scratch?</summary>

Upload [HealthAgent.md](HealthAgent.md), the instructions for your assistant, and [HealthContext.md](HealthContext.md), the blank template. Keep your personal log outside the toolkit folder and leave the template blank.

</details>

## Everyday logging and corrections

Once you've agreed on automatic saving, just say what you ate and how much. Otherwise your assistant works in the chat until you ask it to save an entry.

- **Log a meal.** “I had last night's leftovers for lunch.” Your assistant can log the food even if the nutrition details are unclear.
- **Correct it.** “Actually, I only ate half the box.” That updates lunch and the day's totals. Your usual portion stays the same.
- **Try an idea.** “What if I finish the other half tonight?” You can see the numbers before deciding. Log the rest once you've eaten it.

<details>
<summary>How do I skip an entry, pause or resume automatic saving?</summary>

“Skip this one” applies once. “Pause from now on” takes effect with that message. Later you can say “Resume as before and include today's entry” or cancel the agreement.

“I'm only interested in dinner calories” is a preference. “Log my dinners automatically” is an agreement. If you only agreed to save morning weights, a waist measurement in the same message stays in the chat.

</details>

<details>
<summary>How do I keep my usual meals and reply preferences?</summary>

With ongoing food logging, your assistant can maintain labels, recipes and conversions. Keep earlier pack sizes for past meals. To save just a meal, say “Log this meal and leave my usual foods alone.”

You can also say “Just give me calories and protein for meals. Save the detail for reviews. Please keep that preference in my log.” Setting a reminder or reply preference doesn't turn on automatic logging.

</details>

## Switching chats or assistants

Check your recent entries, corrections and automatic saving agreement. Upload **[HealthAgent.md](HealthAgent.md) and your latest personal log** to the new chat.

```text
Let's carry on with this log. Same breakfast as yesterday, with 10 g less granola.
```

With yesterday's 30 g of granola in the log, your new assistant can work out that you had 20 g today and follow any agreements still in effect. You can switch languages and keep the original language and layout of your log.

<details>
<summary>Which copy of my log should I keep?</summary>

Compare the latest dates in each section and check recent corrections. When in doubt, ask the assistant to show the differences before overwriting anything. Archiving, deleting or reorganising entries needs your approval.

</details>

## More ways to use your log

Open a question and try it with your own details. The examples use fictional records and assume an agreement is in place wherever entries are saved automatically.

### Make the next entry easier

<details>
<summary><strong>Should I split this batch of mash into eight portions or ten?</strong></summary>

```text
I've made a big batch of mash with 2 kg of peeled raw potatoes,
40 g of butter, 300 mL of full cream milk and 400 g of frozen corn kernels.
What's the total?
```

**AI** About **2,060 kcal and 63 g of protein** for the batch. If you freeze it in equal blocks, just tell me how many you get.

**You** Going by how much I usually have with lunch, how many portions would you make?

**AI** I'd go with **ten**. At about 206 kcal each, that's close to your usual 160 g of cooked rice at lunch (about 210 kcal). Split it into eight and each block comes to about 258 kcal.

**You** Done. I froze it in ten blocks. Save that for this batch.

**AI** Saved. Each block is about 206 kcal and 6.3 g of protein.

_A few days later, in a new chat_

**You** I had one block of that mash with lunch.

**AI** From the batch you split into ten, that adds **about 206 kcal and 6.3 g of protein** to lunch.

<details>
<summary>How the batch was calculated</summary>

These estimates use raw peeled potatoes and example product labels. They assume all the ingredients stay in the batch and the mixture is divided evenly. Follow the ingredient links for the values used.

| Ingredient | Amount | kcal | Protein |
| --- | ---: | ---: | ---: |
| [Potatoes][pot] | 2,000 g | 1,157 | 40 g |
| [Butter][but] | 40 g | 289 | Under 0.4 g |
| [Full cream milk][milk] | 300 mL | 186 | 10.2 g |
| [Frozen corn][corn] | 400 g | 432 | 12.4 g |

The comparison uses calories per portion. The cooked weight of a block is unknown without a final weight. A different potato variety, milk or recipe can change the estimate.

</details>

</details>

<details>
<summary><strong>I added more granola. How did breakfast end up lower in calories?</strong></summary>

```text
Save this as my usual breakfast. It's 200 g of yoghurt, 100 g of berries,
30 g of granola and a latte. Here's a photo of the granola label.
```

**AI** Saved. I've used your usual 200 mL of full cream milk for the latte.

_The next morning_

**You** Same bowl, but I poured in 40 g of granola. Had a long black today. Was that more granola than usual?

**AI** Yes, 10 g more. At 450 kcal per 100 g on the label, that's 45 extra kcal. Switching to a long black took out about 124 kcal of milk. **Breakfast came to about 80 kcal less overall.**

**You** What if I say “the usual” tomorrow?

**AI** I'll use 30 g of granola and a latte. Those two changes were just for today.

</details>

<details>
<summary><strong>Can I just say “half a bowl of rice” when I get takeaway?</strong></summary>

```text
I always put takeaway rice in the same blue bowl.
Can I weigh it once and be done with it?
```

**AI** Weigh the empty bowl, then fill it to your usual level without packing the rice down any more than usual. Weigh it again and we'll have a reference.

**You** It's 170 g empty and 350 g with rice up to the blue line. Save that for me.

**AI** Saved. The bowl weighs **170 g** empty and holds about **180 g of cooked rice** up to the line.

_Next time you order_

**You** I had about half a bowl of rice today.

**AI** Using the blue line as your full portion, that's about **90 g of cooked rice**.

</details>

### Estimating a meal

<details>
<summary><strong>If I eat the whole box tonight, how much protein will I still need?</strong></summary>

So far today you've had about 1,350 kcal and 90 g of protein. Your targets in this example are 2,200 kcal and 140 g.

```text
If I finish the box I packed up at lunch, how many calories will I have left?
How much more protein will I need?
```

**AI** We estimated the box at 650 kcal and 40 g of protein at lunchtime. That would leave you **about 200 kcal and 10 g of protein** to reach your targets.

**You** What about half the box?

**AI** Half of everything would leave you about **525 kcal and 30 g of protein**.

_After dinner_

**You** I finished the whole thing.

**AI** Logged the full box for dinner. Today's total is about **2,000 kcal and 130 g of protein**.

</details>

<details>
<summary><strong>How do I count my share of a takeaway we split?</strong></summary>

```text
We shared the food in that photo. I had half the rice and about 60% of each dish.
Can you break it down for me?
```

**AI** From the photo, I'd put the rice at 300 kcal, the chicken at 500 and the other dishes at 300. Your share comes to about 150, 300 and 180 kcal respectively, or **630 kcal** all up.

**You** My chicken weighed 200 g with the bones. I weighed the bones afterwards and they were 50 g.

**AI** That leaves **150 g of chicken**. Using an estimate of 180 kcal per 100 g of cooked chicken, that's 270 kcal. Replacing the 300 kcal estimate brings your meal to about **600 kcal**.

</details>

### Look back over a few weeks

<details>
<summary><strong>Is my new breakfast where the extra calcium is coming from?</strong></summary>

```text
Can you check the last four weeks?
Is my calcium intake up because I started having those yoghurt bowls?
```

**AI** Each fortnight has 10 days with detailed records. In the second fortnight you added 200 g of yoghurt on eight mornings, up from none in the first. That's 240 mg of calcium per bowl according to your label, or **192 mg extra per day** on average across the 10 days. Your milk and tofu portions barely changed.

**You** What if I'd had a long black instead of a latte on those eight mornings?

**AI** The 200 mL of full cream milk in your latte provides about 236 mg of calcium. Across the 10 days, switching would lower your daily average by **about 189 mg**, almost cancelling out the increase from the yoghurt.

This estimate uses the [milk label][milk] and an example yoghurt label. Daily calorie and protein totals alone can't tell you how much calcium or magnesium you had. Count supplements separately and only if you took them. A food log alone can't diagnose a deficiency.

</details>

<details>
<summary><strong>Am I eating the same things all the time?</strong></summary>

```text
Forget calories and protein for a moment.
Looking at last month's dinners, what might I have missed?
```

**AI** Of the 20 dinners with detailed entries, 14 included the same frozen veg mix. Fish appeared once. That leaves out lunches and dinners with incomplete records.

**You** What's one thing I could change without spending longer cooking?

**AI** You often have roast chicken and rice on Wednesdays. Next time try a fish fillet in place of the chicken. Keep the rice and veg as they are.

</details>

<details>
<summary><strong>Same weight and two fewer reps on shoulder press. Am I going backwards?</strong></summary>

```text
My weight's barely moved in weeks. I lost two reps on my second set
of shoulder presses today. Can you check my earlier sessions?
```

**AI** Your average body weight for this week and last week is only 0.1 kg apart and your waist went from 84 to 82 cm. At 35 kg you still did 10 reps on the first set, then 7 instead of 9 on the second. You went lighter after that, so I'd leave the later sets out. **One session doesn't establish a downward trend.**

**You** Can we keep an eye on that?

**AI** Let's compare the first two sets on the same machine, at the same point in your next two sessions. Tell me the reps and rest times afterwards so we can see whether that second set keeps dropping.

</details>

### Using the 7-Day Health Report

<details>
<summary><strong>How much do I walk on days I don't go to the gym?</strong></summary>

Run the [7-Day Health Report](../shortcuts/README.md) on your iPhone and paste it into the chat. In this example, the log also lists every gym visit that week.

```text
I averaged almost 10,000 steps this week.
Can you check my training log and tell me what I averaged on days I didn't go to the gym?
```

**AI** You averaged **7,130 steps** on those four days. On Tuesday, Thursday and Saturday, your gym days, you averaged 12,760. The overall average was 9,543.

**You** If I want to average 10,000 next week, how much more would I need to walk on just the days off?

**AI** Based on this week, **800 extra steps on each of those four days**. You walked 66,800 steps, leaving 3,200 to reach 70,000.

<details>
<summary>See the seven days behind the example</summary>

The step counts come from the [sample report](../shortcuts/README.md) for 14–20 December 2026. The gym dates are fictional log entries added for this example.

| Date | Steps | Gym visit |
|---|---:|---|
| Mon, 14 Dec | 8,200 | No |
| Tue, 15 Dec | 10,450 | Yes |
| Wed, 16 Dec | 6,900 | No |
| Thu, 17 Dec | 12,030 | Yes |
| Fri, 18 Dec | 9,100 | No |
| Sat, 19 Dec | 15,800 | Yes |
| Sun, 20 Dec | 4,320 | No |

These are full-day counts. They don't tell us how many steps were taken inside the gym.

</details>

</details>

<details>
<summary><strong>Can I get a weekly reminder and fill a gap without counting the same day twice?</strong></summary>

```text
When I first tell you my weight on Monday, remind me to share last week's
report if I haven't already. Save that reminder.
```

**AI** Saved. I'll remind you when you check in with your weight on Monday.

_Tuesday, after the watch syncs_

**You** Sunday's steps were missing yesterday. I ran the shortcut again. Can you fill in Sunday for me?

**AI** I've filled in Sunday's steps. The report moved forward by a day, so I only copied the missing count.

The shortcut covers the last seven full days through yesterday. Steps come from the device you selected. A Monday report covers Monday to Sunday. On Tuesday it covers Tuesday to Monday. Reminders only happen when you send a message. Missing values stay blank and explicit zeros stay zero.

</details>

[pot]: https://www.foodstandards.gov.au/science-data/food-nutrient-databases/afcd/search/food/F007247
[but]: https://www.devondale.com.au/en/products/butter/unsalted-butter
[milk]: https://dairyfarmers.com.au/product/original-milk/
[corn]: https://www.coles.com.au/product/birds-eye-frozen-corn-kernels-825g-9189518
