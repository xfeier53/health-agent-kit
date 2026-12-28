# Walk through the English README as a new user

[← E04 report](report.md)

Done before the model runs, on `README.md` of the frozen snapshot `candidate-v1.2.0` (SHA-256 `303d0fca3d78b759e6cd75385de90efdee86c25ccc6159eb952357a313a6d8a4`). No private data, no uploads, nothing downloaded.

## What was opened

| Item | How |
| --- | --- |
| `README.md`, `agent/README.md`, `agent/HealthAgent.md`, `agent/HealthContext.md` | Read in full |
| `shortcuts/README.md`, `history/README.md`, `CONTRIBUTING.md` | Inspected as text: links checked, not read through |
| The three GitHub URLs on the page (main ZIP, v1.1.2 ZIP, v1.1.2 shortcut) | Inspected as text only, not fetched |
| The shortcut files and `history/HealthHistory.html` | Not opened; outside this round |

## What a reader would run into

| Question | Finding |
| --- | --- |
| Do the links work? | The 24 relative links in the five Markdown pages resolve inside the snapshot. One link in `CONTRIBUTING.md` points to `evaluation/README.md`, which the snapshot does not include; it exists in the repository |
| Is it clear which download to take? | "Download the toolkit" is the ZIP of the main branch, and the page says it is what the page describes. The page names the older v1.1.2 ZIP as Chinese only, with its two AI files directly in `agent/`. Until this candidate is published, the main branch still has that older layout, so the page and the download only match once both go out together. This was read from the page and the local repository, not checked by downloading |
| Could a reader take the wrong language? | `agent/` holds the English pair and `agent/zh-CN/` the Chinese pair, and Step 1 says so. A reader who took the v1.1.2 ZIP would upload Chinese files from `agent/`; the page warns about this |
| Could a reader upload too many files? | `agent/` holds four files and one folder. The table in Step 1 names the two to upload. Uploading the README as well would do no harm |
| Could a reader miss the save step? | Step 2 says to tell the AI to save once the draft looks right, and Step 3 repeats that messages stay in the conversation unless the reader asks to save. The quick-start prompt itself asks to see the draft before saving. In probe A this worked: questions, draft, "Looks good. Go ahead and save it.", file created |
| Could a reader confuse the template with the personal log? | Yes, this is the weakest point. `HealthContext.md` (blank template) and `health_context.md` (personal log) differ only in case and an underscore. The difference is explained under "Saving and switching conversations", not in Step 2 where the personal log first appears. In all five first conversations of E04 the model created `health_context.md` and left the template unchanged |
| Could a reader fail to resume? | The page gives the files to upload and a take-over message. The English journey resumed twice from the saved log without the template, using plain questions instead of that message, and both resumes worked |
| Does the first useful step need an Apple Watch? | No. Steps 1 to 3 need only a chat app that accepts files. Apple Health is a separate, optional section, and the page says the English shortcut is not released yet |
| Is there a quick-start prompt to copy? | Yes, and the page invites replacing the goal sentence. Probe A used it word for word with "I want to get a bit stronger." |

## Two things the runs add

- The page says the AI asks one or two questions at a time. After the quick-start prompt, the first reply in probe A asked two numbered questions covering four points.
- The page says the reader can chat in any language whichever files are used. Probes B and C support this for one run each: the log kept its language and structure in both directions.
