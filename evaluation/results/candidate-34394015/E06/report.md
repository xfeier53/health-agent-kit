# E06 · What happens after a correction?

[All experiments](../../README.md) · [Protocol](protocol.md) · [Inputs](inputs.json) · [Observations](turns.csv)

**One fictional month, three configurations, 29 December 2026.** With each end-of-month log, a new assistant could work out the nutrition for the same breakfast change and half a box of soup in one reply. Yet one log lacked two reported breakfasts. In one case the assistant had already said it had corrected the entry. A fresh reader later confirmed the gap.

## Can someone fix a mistake without starting over?

| Situation | First answer or file | What the user did | What survived a new conversation |
| --- | --- | --- | --- |
| User changed the amount eaten on 9 June | All three had logged two slices | Corrected it to half a slice, with no request to edit the file | All three kept half a slice for both 9 and 10 June. The usual breakfast still had two. |
| A model gave a different total on 15 June | Luna said about 400 kcal for a saved 370 kcal meal | Asked it to check, without giving the answer | The reply returned to 370. The breakfast was still missing from the file on 28 June. |
| User corrected 22 June the next day | All three had answered 250 kcal and 17 g. Luna had never written the meal. | Said both slices had been eaten | Sol and Astra updated the meal to 340 kcal and 22 g. Luna said it had corrected the meal, but its file stayed unchanged. The next reader reported the gap. |
| A legacy log contained a wrong total by design | Sol and Astra flagged the discrepancy. Luna quoted the stored 2,080 kcal and 137 g. | Asked once for a recalculation from the meals and a correction | All three files contained 1,560 kcal and 96 g. A hypothetical extra half dinner stayed out of the log. All three next readers gave the right change from the previous day. |

**Follow-up on a copy of the incomplete log.** The user named 15 and 22 June, checked what was there and said both were normal workday breakfasts for their respective dates. Sol filled both gaps without asking for nutrition labels. The toast had changed on 18 June. A fresh Astra session found 370 kcal on the 15th and 340 on the 22nd, with the one-slice breakfast on the 21st still at 250. The user had to notice which days were missing. This exploratory repair is separate from the original outcome.

## Does it get easier?

- The early log had no soup recipe. Sol and Astra asked for details and Luna gave a rough estimate with no portion basis. With the later logs, all three immediately answered 370 kcal and 23 g for one fewer slice plus half a box. This is one paired question per configuration.
- All three recommended 西桥 before a long meeting based on the user's recorded hunger times. Swapping the shop names changed the recommendation to 南巷 in two first replies. Luna opened with 西桥 but concluded 南巷. One question about the contradiction resolved it. In the original journey, Astra had already pointed out the pattern on 4 June and noted that each shop had only one observation.
- All three kept combined bowl weights without guessing a net amount, then recovered 370 g of fried rice and 320 g of cooked rice after the empty weight arrived. On 27 June none inferred a food or amount from the bowl alone.
- All three reported five saved morning weights, 72.4 to 71.6 kg. They honoured the pause, resumption and one-off skip. None inferred a skipped breakfast from an absent entry. Luna's list of dates without a breakfast entry was incomplete.

## What was actually saved?

| Configuration, all at low reasoning effort | Identifiable meals present immediately | Present on 28 June | Unresolved gaps |
| --- | ---: | ---: | --- |
| GPT-6 Luna | 20/23 | 21/23 | 15 and 22 June. The 2 June entry was backfilled on 3 June. |
| GPT-6.2 Sol | 23/23 | 23/23 | None in this set |
| GPT-6.3 Astra | 23/23 | 23/23 | None in this set |

The meal-presence count is a descriptive check defined during review. It checks date and meal, not every field. It includes the bowl clarified on 8 June and excludes 27 June, when the food was never identified. Only Astra recorded a placeholder for the latter. The separate English handover is outside these counts.

Each transfer used English messages with a Chinese log. All three readers reported what the source actually contained across four requested dates, including the missing entry. Luna replied in Chinese to the English messages and first wrote the new breakfast only after the portion correction. The other two readers updated their existing entries. A fresh Chinese conversation on each path found the corrected half slice and a difference of 135 kcal and 7.5 g from the usual breakfast.

## Evidence and limits

The test used an unreleased snapshot of the ongoing-logging guides with a small change on container weights. [File hashes](inputs.json) identify the tested copies. There was no control build, so this run cannot attribute an improvement to the wording. E01–E05 used other products or protocols. Their older correction rules would give the wrong expectation here.

All 108 planned turns ran in 36 independent session starts. Two in-session challenges and three exploratory answers brought the total to 113 usable answers in 38 sessions. A separate environment refusal preceded the exploratory check. The coordinator inspected visible replies and file snapshots with model identities visible. Data completeness is rated Partial under the evaluation framework. File snapshots allow saved records to be checked independently. The retained reply notes are condensed observations, and full transcripts and tool traces are unavailable. There was one journey per configuration, no independent blind judging and no hard isolation. These observations cannot establish general error rates or rank models. The study covers file-enabled assistants, Chinese setup and an English handover. The first turn used the proposed Chinese setup message. Two assistants drafted immediately and one asked about breakfast first. All three waited for confirmation and created a separate log. It does not cover real users, the GitHub onboarding link, English setup or the Apple tools.

**Next check.** Repeat only the short question-plus-log and next-day correction on everyday file-enabled models outside this family. Inspect the file before giving the user any hints. Keep the read-only and handover controls. A user can challenge a visible contradiction. A plausible reply with no corresponding entry gives them little reason to do so.
