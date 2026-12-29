# My health log

This template is only a starting point. You can record things your own way, or let the assistant fill it out gradually within what you've agreed. An existing log keeps its own format; there's no need to migrate it.

**When creating a log, save it as `health_context.md` and keep the blank template.** Replace the brackets with real content and write each thing only once. Remove unused lines, empty headings and notes. Leave out the save date in a preview, and leave out the time zone if it's unknown.

```markdown
# My health log

Last updated [local date saved] · Time zone [local time zone]

## Goals and preferences

- Goal: [what I want to work on]
- Current approach: [confirmed approach and when it started]
- Recording preferences: [what to track and how replies should look]
- Auto-save: [the scope, limits and current status I've explicitly agreed; leave this line out if there's no agreement]

## History

### Food

| Date | Meal | Food and amount actually eaten |
|---|---|---|
| [date] | [meal] | [food and amount actually eaten] |

## Reference data

- [Short name]: [portion, conversion or recipe basis to reuse later]
```

If you only log dinner, you can drop the Meal column. If you only log weight or training, use that kind of record instead. The notes below are for reference; don't copy them wholesale into a personal log.

**Extend it your own way.** To compare which lunch keeps you full longer, you could add "Hungry again at" to the food records. Prefer adding a column or a note where it belongs, and start a new section only when something needs tracking separately. Note the unit or what a custom field means, and don't guess values for past entries.

## Goals and preferences

This helps an assistant taking over see where things stand. If a few sentences cover it, there's no need for subsections.

- **Goal and background**  Only information the person wants to keep that relates to the goal. If you include age, note the year it was recorded. Look up changing values such as weight in the history.
- **Current approach**  Keep adopted strategies, long-term habits and temporary arrangements with start and end dates apart. When something changes, keep when the old approach applied and the main reasons.
- **Preferences**  Only tastes, restrictions, routines, recording style and reply preferences the person has clearly stated. Don't infer likes from how often something is eaten.
- **Auto-save (optional)**  Keep it separate from recording preferences. It carries over to new conversations, models and apps while it's in effect. When it's paused, keep the original scope, for example "Auto-save: morning weight (paused); everything else only when I ask." Update the same line when it's resumed or cancelled.
- **Reminders (optional)**  What was agreed, how often, and whether it's paused.

## History

Record things by the date they happened, choosing columns as needed. Use the units the person uses; an existing log keeps its units, converting first if needed. Leave unknowns blank or write "—", keep recorded zeros, and mark estimates with "about".

| Record | Simplest form | Add as needed |
|---|---|---|
| Food | Date, meal, food and amount actually eaten | Energy kcal, protein g, carbohydrate, fat, changes this time and the basis of the estimate |
| Weight and measurements | Date, value and unit | Waist, time, device, measurement conditions |
| Training | Date, activity, what was actually done | Exercise order, load, sets, reps, rest, effort and how it felt |

When a meal is logged by its short name, keep whatever tells this serving, version or batch apart. A day's total is usually worked out from its meals, and logging up to dinner doesn't mean the whole day is logged. If the person gives a separate whole-day total, keep the original figure and its source, and don't count the details it already includes again.

### Optional extensions

**Reviews**  Record the period, coverage, main findings, the adjustments decided and why. Keep the details or sources needed to recalculate. Keep what-ifs, suggestions and undecided options apart. Keep a to-do only for something that needs following up across conversations, and leave the conclusion once it's resolved. Handover summaries and where each kind of record ends can be worked out from the actual entries when needed.

**Nutrition analysis**  This can go in a review. Keep the period, valid days, main food sources, the basis for portions and what's missing. To keep an eye on a nutrient, add a column to the food table. Record supplements actually taken by date.

**Daily health table**  With a weekly report or other daily data, use one row per local activity date. Record steps, exercise minutes, active energy, time asleep, sleep start and end, resting heart rate, HRV, source and notes as needed. Sleep belongs to the night it starts; include dates when it crosses midnight, and record how the person felt after waking on the date it happened. Keep device exercise minutes and actual workouts separate.

One batch of data can share a note giving the known period, generation and receipt times, source and any important corrections. Merge a resent report by date and metric. With only weekly totals, keep the original values, units and coverage; don't split them into daily figures. Note any important difference between a reported value and a recalculation.

## Reference data

Include only what saves repeating an explanation or a calculation. Use one line where one line will do, and group entries once there are many. Saving a recipe or a prepared meal doesn't mean it was eaten.

- **Foods and regular orders**  Short name, brand or order details, package size, original label values and their basis (e.g. per 100 g or per serving), usual portion, source. When the size changes, note the date it applies from and keep the old conversion for earlier meals.
- **Recipes and combinations (optional)**  Ingredient amounts and known nutrition, oil and method, finished amount, portion size and estimated nutrition per portion. One-off changes go only with that meal.
- **Portions and conversions (optional)**  The food, container, how it's served and the food's net weight, with the empty weight noted separately. For raw-to-cooked and edible-portion ratios, keep the weight and state of the same batch before and after preparation.
- **Batches and portions (optional)**  Tell batches apart by date or short name. Keep the batch total and how it was divided. For even portions, nutrition per portion can be saved; for uneven ones, go by the amount actually taken.
- **Personal history baselines (optional)**  Metric, unit, period, how the metric is calculated (e.g. per day or per session), number of valid observations, source and limitations. An old baseline only describes that time.

When tidying reference data, you can first point out duplicates or entries that have a newer version. Something that hasn't come up for a long time may still be useful. Merge or remove entries only with the person's agreement, making sure older records can still be understood and recalculated.
