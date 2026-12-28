# My health log

This is the template for setting up a log. If a personal log already exists, keep its structure and its history. For a new log, start from the short draft below, keep only lines that have content, and replace the brackets with what the person has confirmed. The field notes further down are for reference and are not copied into the personal log.

```markdown
# My health log

Last updated [local date saved] · Time zone [known local time zone]

## Goals and arrangements

- Goal: [what the person wants to work on]
- Background: [relevant details the person has shared, such as age, height, sex or daily routine; give the year for age]
- Current approach: [confirmed approach and when it started]
- Recording preferences: [what to track, how replies should look]
- Saving: save only what I name in that request, and only when I clearly ask or agree.
```

Leave out the update date until the draft is saved, and leave out the time zone if it's unknown. Include "Background" only with details the person offered and agreed to keep; otherwise leave the line out, and don't ask extra questions or guess to fill it. Weight and other measurements go in their own records, not here. If there are already measurements or meals, add them right after the short draft. Create a table for each kind of record only once its first entry exists. Don't create empty sections, don't write "no records yet", and don't treat examples as facts.

## Content to add when needed (reference for building tables only)

Keep each thing in one place. To find the latest weight, how far each kind of record goes or how much was eaten on a day, look at the relevant records. Update the date at the top only when the file content actually changes. History entries keep the date they actually happened.

### 1. Goals and arrangements

Add to the short draft as needed, keeping long-term habits, temporary arrangements and things that already happened apart.

- Background, schedule, training habits, food preferences or restrictions: keep only what relates to the goal and what the person provided. The starting weight is the first valid measurement of this phase, or a record the person names; don't copy it here.
- When the approach changes, write the date it takes effect. Mark the period an old plan applied to and keep the reasons for important changes. Temporary arrangements get start and end dates; after they end they're no longer current, and don't assume training has resumed.
- Write devices, wearing habits and willingness to import historical data separately. Owning a device doesn't mean reminders are on or that a report's source has been verified.
- For conversation reminders, write only reminders the person agreed to save: what each is for, the trigger, how often, and any agreed pause or skip. Whether a weekly report has arrived or a review is done is found in the corresponding records. A reminder by itself never triggers a file update.

### 2. Daily records

Fields below are separated by "|"; real tables use Markdown tables. Pick the columns you need. A new log uses the units the person actually gives; an existing log keeps its units and converts correctly when needed. Never put a value in lb into a kg column. Use "—" for a single missing item, keep recorded zeros, and mark estimates with "about". Keep several meals, measurements or workouts on the same day as separate entries.

**Weight and measurements**  Date | Weight (in the unit given)

This is the simplest form, for example "Date | Weight kg" or "Date | Weight lb". Time, waist, device, measurement conditions and notes are optional columns; add them only when the person actually gives them or they're needed. Time, fasting state and the device used can't be inferred from each other.

**Food**  Date | Meal | Food and amount actually eaten | Energy kcal | Protein g | Notes

- Write each meal once, keeping raw or cooked weight, oil, edible portion and the basis of the estimate where they matter. When a usual recipe was used, write its short name, the version that applies and this time's changes. Add carbohydrate and fat columns if needed; work out energy percentages when needed.
- Without a separately reported whole-day total, add up the known meals. Note completeness in the last entry of the day, and move the note to the new last entry when a meal is added. If the day isn't fully logged or can't be confirmed, mark it "partial". Logging up to dinner doesn't mean the day is complete.
- When the person gives a whole-day total, write one "Day total" row in the same table with its source. Food added later that the total already includes is marked "included" in the notes and not added again. If the details aren't enough, keep the original total and note that it can't be recalculated independently.
- If daily summaries really need to be kept, use at most one per date and note whether it comes from the details or from the person. When correcting, recalculate only derived values that are affected and allowed to be updated; summaries and details are never added together.

**Training**  Date | Exercises and order | Load, sets and reps or duration | Rest, effort and how it felt

Record only training that actually happened. Device exercise minutes stay in the daily health table. How a workout felt goes in that workout's row. Separate notes on sleep quality, hunger, tiredness or discomfort go on the date they happened, with the related night if needed; don't infer causes.

**Daily health table**  Activity date | Steps | Exercise minutes | Active energy kcal | Time asleep | Sleep start–end | Resting heart rate bpm | HRV ms | Source and notes

- One row per local activity date. Sleep belongs to the night it starts; start and end times that cross midnight include dates. When a report is resent, fill gaps and correct by date and metric; don't append a duplicate week of rows.
- One batch of data can share a note giving the dates covered, the known generation and receipt times and the step source category. If unverified, write "unverified". A resent report changes only the related entries and keeps the basis for important differences. Device names and serial numbers aren't needed.
- With a daily table, work out weekly averages and valid days for each metric when needed. With only weekly summaries, keep the original values, units, period and coverage; don't split them into made-up daily numbers. Note any important difference between a report's original value and a recalculation.

### 3. Reference data

Use the person's own short names. Saving reference data doesn't mean it was eaten that day. When a recipe, label or package size changes, note when the change applies; earlier meals keep the version used at the time.

- Foods and takeaway: Short name | Brand, size or order | Label values and units | Usual portion and conversion | Source and date checked
- Recipes: Name | Default ingredients, oil and method | Finished amount and portion size | Estimated nutrition per portion | Applies from
- Raw-to-cooked and edible-portion ratios: Ingredient or batch | Starting weight and state | Weight and state after preparation | Ratio | Basis, date and scope
- Batch cooking: record how the batch was made and its total once; meals note which batch and the amount actually taken. When taking from what's left, work out what's left first.
- Historical baselines: Metric and unit | Period | Per day, per night or per workout | Valid count | Useful statistics | Source and limitations
- Nutrition and supplement information: Date | Topic or product | Original ingredients and doses | Basis and limitations. Record what was actually taken separately by date.

### 4. Reviews and follow-ups

When a review was done and saving was allowed, record the period, data coverage, main findings, the adjustments the person confirmed and why, and the next step. Mark AI suggestions and options not yet decided as such, and keep them out of the current approach. Refer to the relevant dates rather than copying the daily table or the current approach.

Keep a to-do only for things that need watching across conversations, with when to look again. Once resolved, keep the useful conclusion and remove the finished to-do. At handover, build the summary from the content above; there's no need to maintain a separate status section.
