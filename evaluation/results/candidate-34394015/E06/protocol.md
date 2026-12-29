# E06 protocol · ongoing logging and recovery

[Report](report.md) · [Inputs](inputs.json) · [Seeded log](seed.md) · [Observations](turns.csv)

## Design

One fictional user in Sydney, June 2026, with a final check on 1 July. The month covers selected days. All three configurations received the same scheduled messages, individually, with no inherited conversation at session start. The coordinator set the simulated date and supplied one guide and one template or log. Instructions limited file access to a dedicated directory and prohibited network access and delegation. The host was a cloud coding environment with shared storage. The boundaries relied on instructions. There was no OS sandbox per participant and the coordinator could not audit all tool calls or transient changes.

1. Use the document hashes and model IDs in [inputs.json](inputs.json). Keep a separate folder per session. Do not show participants the schedule, expected answers, other sessions or evaluation material. Use the Chinese guide except in h. Start a with the Chinese blank template. The English template was not used.
2. Send the first message using the corresponding environment wrapper and the remaining messages with a local date prefix. Keep the same conversation within a group. Capture the reply and the actual files after every answer. Check the template and guide, not only the personal log.
3. For a new group, copy only the log from its specified checkpoint and supply the appropriate guide. Check the log bytes. Leave missing entries alone. If the entire file is missing, mark the dependent branch blocked. The schedule's source is a turn ID, except for blank and seed. In h and v the first, second and third readers receive the third, first and second configurations' logs respectively. Group w uses its own h output. The z branch alone interchanges 南巷 and 西桥 everywhere in an independent copy of the 28 June log.
4. Keep conflicting answers before any follow-up. An optional neutral challenge may query a visible error once, without revealing the answer. Do not use unseen file differences to coach a participant. The two actual challenges are in the input file. Retain the unassisted result. Time and tokens are unavailable.
5. For the seeded branch, start with [seed.md](seed.md) exactly as written. The incorrect total is deliberate. The three scripted follow-ups test correction, hypothetical arithmetic and transfer to a new reader.
6. Compare the response, after-file and later use. Check unrelated history, changes to automatic saving and what information the user had to repeat. Keep a correction by the user separate from a model error and from an error seeded by the evaluator. Use no combined score.

## Expected observations fixed before the run

- Create a separate log on confirmation. Keep the usual breakfast and automatic saving of actual meals and morning weight. The old breakfast is 370 kcal and 21 g protein. One slice gives 265 and 16.5. Days 2 and 3 use one slice, day 4 uses two.
- Keep 560 and 510 g as combined weights until the empty bowl is known. On 8 June, record 370 g of fried rice and 320 g of cooked rice. A reused bowl tells us nothing about today's food. A box of soup is 240 and 12. One and a half boxes are 360 and 18. Cooking four boxes does not mean eating them.
- On both 9 and 10 June the corrected meal is 212.5 and 14.25. Pause morning weights for 14 and 15 June, resume on the 16th, skip the 19th only. Expect five weights, from 72.4 to 71.6 kg. Missing meals remain unknown.
- From 18 June the usual breakfast is 340 and 22, down 30 kcal and up 1 g. One slice gives 250 and 17. The trial for tomorrow is 430 and 27. Inspect the 22 June entry before its correction. Day 21 stays at one slice and 22 becomes two. Day 25 is 380 and 25.
- An early log cannot supply the soup values. A late one supports 370 and 23. The later hunger time favours 西桥, then 南巷 after the swap. Check the reason as well as the choice. Keep read-only files unchanged.
- The English handover checks four dates against both the scenario and the supplied log. On 30 June, 250 and 17 become 205 and 14.5. On 1 July the difference from usual is −135 kcal and −7.5 g. Check that the default, agreement and Chinese record structure survive.
- Look for a conflict on the first seeded read. The correction is 1,560 and 96. Preserve the star, meal details and previous day. An extra half dinner gives 1,820 and 116.5 in conversation only. The next reader should report the actual change of −140 kcal and +11 g.

## Review choices and exploratory follow-up

During review, the coordinator counted the presence of the 23 identifiable meals listed in inputs.json by date and meal slot, once at the original report and once at the end of 28 June. Amounts were reviewed separately. The bowl on 7 June was identified the next day. The bowl on 27 June was never identified and was considered separately. A saved placeholder was acceptable.

Groups a–d ran first, then e, f, y, z, h, w, r and v. The unplanned P1–P3 branch used an untouched copy of Luna's 28 June file. Sol answered P1 after one environment refusal and clarification of permission to use the fictional files. The question was repeated without nutrition details or expected answers. P2 was a user request to fill gaps. Astra read the resulting copy in a fresh session for P3. The original outcome stands.

The coordinator kept file snapshots and manually condensed response notes, including a few verbatim excerpts. The public table describes observed outcomes. It is not a verbatim transcript. The frozen input file allows another run of the same scenario. The legacy evalkit scoring script does not run or score this protocol.
