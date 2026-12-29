# Contributing

[← Back to the home page](README.md)

For anyone changing the code, maintaining the shortcut or publishing a release. For everyday use, see the [home page](README.md) ([简体中文](README.zh-CN.md)).

## Why this project exists

I started using an AI assistant while trying to lose fat without losing muscle. Over a couple of months, I gradually found ways to make everyday tracking easier and get more out of the information I was already collecting.

I could save my usual meals and only describe what changed. I could look back over weeks of food records to understand my nutrition beyond calories and protein. Keeping my own health log also meant I could start a new conversation or switch AI assistants without explaining everything all over again.

When I shared how I was using AI with friends, I realised that many of the things I'd come to rely on had never occurred to them. Their assistants could do those things too, but rarely suggested them.

**It's hard to ask an assistant for a shortcut you don't know exists.**

I built Health Agent Kit to share what I'd discovered through everyday use, so that others could benefit without having to discover everything for themselves.

## Product principles

- **Let people start small.** Build on what people have already shared and make repeated tasks easier over time.
- **Help people discover useful techniques.** Share practical ideas they might never have thought to ask for.
- **Respect individual habits and goals.** Let people choose what to track, how to track it and how much detail they want.
- **Make accumulated data useful.** Help people understand patterns, explore alternatives and make better everyday decisions.
- **Keep records trustworthy and under the user's control.** Protect the integrity of personal records and respect people's decisions about what to save.
- **Keep the kit simple and reliable.** Minimise setup, dependencies and maintenance. Design for everyday, affordable AI models.

When considering a change, ask what everyday problem it solves, how someone who needs it might discover it, and what extra complexity it introduces for people who may never use it.

## Product scope

Health Agent Kit focuses on nutrition and weight management, including the role of strength training in maintaining and building muscle. Sleep, activity and other health information provide supporting context. The kit helps people get more out of an AI assistant they already use.

### Core experience

- Log food, body measurements and training through everyday conversation.
- Get practical food and meal suggestions based on personal goals, preferences and circumstances.
- Build a personal health log gradually, reusing familiar foods, recipes, portions and past records.
- Use accumulated records to understand changes in diet, weight, body measurements and training performance.
- Carry on across conversations, models and AI services with the same personal log.

People can start with a single question, a meal or a workout. Setting up a log is optional, and a complete personal profile is never a prerequisite.

### Personalised techniques

Helping people discover useful techniques is part of the core experience, but each technique is optional. People should benefit from the kit without adopting any particular tracking routine.

Examples of techniques worth exploring include reusing nutrition labels, naming regular meals, recording container weights, working out portions from a batch, estimating meals from photos, comparing food choices and reviewing nutrition beyond calories and protein.

Introduce a technique when it fits the person's habits, goals or a recurring difficulty. A short, practical suggestion is usually enough; explain further when they show interest.

### Optional tools

Health history analysis and the 7-Day Health Report shortcut add context about activity, sleep, training and personal baselines. Each can be used on its own. The core experience needs no Apple device, wearable or imported health data.

### Reliability and data ownership

- Work in the conversation by default. Create a personal log only when the user asks or agrees. Save new entries on request or within the scope of an active auto-save agreement. A clear correction to a saved fact authorises updating that entry and any affected totals.
- Keep reported facts, estimates, plans, suggestions and confirmed decisions apart.
- Preserve existing records and the information needed to understand, reuse and correct them.
- Verify saved changes before reporting them as complete.
- Keep personal logs portable and under the user's control. Avoid collecting or sharing personal data that isn't needed, and process sensitive data locally where practical.

### Scope boundaries

People may use parts of the kit for their own purposes, including tracking training alone. Specialist sports coaching, clinical decision-making and building a comprehensive health management platform are outside the current development scope.

## Project structure

```text
health-agent-kit/
├── README.md / README.zh-CN.md     Home page (English default, Simplified Chinese)
├── CONTRIBUTING.md                 This file (English only)
├── agent/                          Personal health log
│   ├── README.md / README.zh-CN.md
│   ├── HealthAgent.md              Instructions for the AI (English)
│   ├── HealthContext.md            Blank log template (English)
│   └── zh-CN/
│       ├── HealthAgent.md          Instructions for the AI (Simplified Chinese)
│       └── HealthContext.md        Blank log template (Simplified Chinese)
├── assets/readme/                  Home page illustrations (SVG, English and Simplified Chinese)
├── shortcuts/                      iPhone 7-Day Health Report
│   ├── README.md / README.zh-CN.md
│   ├── 7-day-health-report.shortcut        Unsigned source, English
│   └── 7-day-health-report-zh-CN.shortcut  Unsigned source, Simplified Chinese
├── evaluation/                     Evaluation of the personal health log (English docs, Chinese test material)
└── history/                        Health history analysis
    ├── README.md / README.zh-CN.md
    ├── HealthHistory.html          Single-file web page, English / 简体中文 switch
    └── HealthReport.command        Mac command-line script (Node.js), --lang en | zh-CN
```

The three parts are independent: the log depends only on Markdown and whichever AI the user picks; the weekly report depends only on iPhone Shortcuts and the Health app; history analysis only reads the user's own Health export. Changing one part usually doesn't touch the others.

## Language policy

English is the primary language of the repository and its development workflow. Simplified Chinese is a fully supported user-facing language and the main language for real-world use and evaluation.

| English only | English and Simplified Chinese |
| --- | --- |
| Code comments, identifiers, developer documentation, this file, evaluation documentation and result summaries, commit messages, release notes | Home page, user guides in agent/, history/ and shortcuts/, HealthAgent.md, HealthContext.md, the web page, user-facing CLI messages, generated reports, the shortcut and its output |

- Don't keep translated copies of developer-only material.
- The Chinese user material is native source text. When changing behaviour, edit each language directly; don't translate English back into Chinese.
- The two languages don't need sentence-by-sentence correspondence, but product behaviour must be equivalent: the same authorisation rules, calculations, defaults and data interpretation. Check both versions side by side after any change.
- The AI instructions must not tie the conversation language to the file language, and an existing personal log keeps its own language unless the user asks otherwise.
- Keep Chinese literals that are needed to read Chinese input (for example 导出.xml, Chinese sleep stage names in the shortcut, Chinese device names) and the frozen Chinese evaluation material.

## Health history code

HealthHistory.html and HealthReport.command each contain the same shared statistics code between these comments:

```text
// ==== Shared core start: ...
// ==== End of parsing section ====
// ==== Shared core end ====
```

Both copies must be byte-identical so that the page and the script produce the same reports; change both together. The background worker in the web page cuts the script at "// ==== End of parsing section", so keep that line.

All user-facing text in the shared core goes through `tx(zh, en)`, which reads the global `lang` ('en' by default, or 'zh-CN'). Language only affects presentation: stored values, keys, comparisons and sort orders use language-neutral codes (workout flags, step source status, energy type, source ids, ring source 'ring'), and text is produced when a table or note is rendered. Keep it that way so that switching language can never change a number, a selection or an ordering. The web page re-renders everything after `setLang`, without parsing the export again.

Check consistency from the repository root. The command fails with a non-zero exit status if a marker is missing, out of order or duplicated, the core is empty, or the two copies differ:

```bash
node -e '
const fs=require("fs"),B="// ==== Shared core start",R="// ==== End of parsing section",E="// ==== Shared core end";
const core=f=>{const s=fs.readFileSync(f,"utf8"),a=s.indexOf(B),r=s.indexOf(R),b=s.indexOf(E);
if(a<0||r<0||b<0||!(a<r&&r<b)||s.indexOf(B,a+1)>=0||s.indexOf(E,b+1)>=0){console.error(f+": shared core markers missing, duplicated or out of order");process.exit(1)}
const c=s.slice(a,b);if(c.split("\n").length<10){console.error(f+": shared core is empty");process.exit(1)}return c};
if(core("history/HealthHistory.html")!==core("history/HealthReport.command")){console.error("The shared core differs between the web page and the script");process.exit(1)}
console.log("Shared core is consistent")' && bash -n history/HealthReport.command
```

**Regression checks**: generate a synthetic export.xml outside the repository with a temporary script (a few days to a few years of fictional records), then check the following. Don't commit the temporary scripts, synthetic data or generated reports. Use real health data only for checks on your own machine, and never write it into test notes.

- The same input as ZIP and as XML: all three reports (no option, `--detailed`, `--brief`) are byte-identical.
- The same records in a different order (forward, reverse, random): values, chosen sources, valid counts and conflict flags are identical. Row order in detail tables is currently only guaranteed for weight and body composition; compare other detail tables by content, not by line number.
- Each table heading's row count matches the actual rows, and all three history reports end with the end marker.
- Tables shared by the health history report and the detailed report are identical.
- A report generated in the browser from the same data matches the script output; the only allowed difference is the sentence explaining how to change settings.
- Both languages: `--lang zh-CN` output for an unchanged input is byte-identical to the previous release unless a change is intended. English and Chinese reports for the same input have the same tables, rows and columns, and every number, date, time and code is identical. On the web page, loading in one language and switching to the other gives the same output as loading directly in the other language, and filters stay as they were.
- Chart range on the web page: with "Last 90/180/365 days", the chart, the trend table and "Export chart range as CSV" only use dates in `[export date − N days, export date)`. A week, month or year that starts before the window is cut at the window start and recalculated from the days inside it (valid days, calendar days, averages, workouts, sources), for every metric column. Check the window's first day and the day before it, a window without records, and switching back to all history. Reports and the other downloads always cover all history.
- When a calculation changes, describe it in the release notes and bump the report format version if needed.

After editing the script, check it's still executable (`git ls-files -s history/HealthReport.command` shows 100755).

## Shortcut maintenance

- shortcuts/7-day-health-report.shortcut (English) and shortcuts/7-day-health-report-zh-CN.shortcut (Chinese) are unsigned sources that users can't install directly. Releases provide signed copies. Up to v1.1.2 the Chinese source was called shortcuts/七日健康周报.shortcut; the content is unchanged.
- The English source is generated from the Chinese one: same actions, UUIDs, filters, date calculations and output flow, with only the comments, variable names, output templates and the placeholder translated. The sleep-stage regular expression keeps its Chinese literals because it matches Health values on Chinese-language iPhones. When the shortcut logic changes, change the Chinese source, regenerate the English one the same way, and compare the two structurally (action identifiers, UUIDs and parameters apart from user-visible text).
- The Steps source condition keeps a placeholder ("👇 点此选择你的手表" / "👇 Tap to choose your watch") for users to replace. Don't commit a version tied to a personal device.
- Only re-sign after the shortcut changes. Signing sends a copy to Apple for verification. When the logic hasn't changed, reuse the previous verified signed files and only copy them under the release asset names.
- Sign on a Mac with the built-in shortcuts command, into a new folder, without overwriting earlier signed files. Sign each language separately:

```bash
mkdir -p signed
out="$(mktemp -d "$PWD/signed/candidate.XXXXXX")" &&
shortcuts sign --mode anyone \
  --input "shortcuts/7-day-health-report.shortcut" \
  --output "$out/7-Day-Health-Report.shortcut" &&
shortcuts sign --mode anyone \
  --input "shortcuts/7-day-health-report-zh-CN.shortcut" \
  --output "$out/7-Day-Health-Report-zh-CN.shortcut" &&
shasum -a 256 "$out"/*.shortcut
```

Release asset names from v1.2.0: 7-Day-Health-Report.shortcut (English, the default) and 7-Day-Health-Report-zh-CN.shortcut (Simplified Chinese). Releases up to v1.1.2 had one asset, 7-day-health-report.shortcut, which is the Chinese shortcut; leave those releases as they are.

When a signed shortcut is added on an iPhone, it takes the name of the downloaded file (for example "7-Day-Health-Report"). Signing removes any name stored in the source, so don't add WFWorkflowName to the sources. The shortcut guides tell users how to rename it if they want to.

A signed file is an Apple Encrypted Archive (AEA1). To check one, take the leaf certificate from the archive's authentication data, verify the signature with its public key and compare the workflow inside with the source; signing only rewrites `WFWorkflowClientVersion`:

```bash
f=signed/candidate.XXXXXX/7-Day-Health-Report.shortcut; d="$(mktemp -d)"
n=$(python3 -c "import struct,sys;print(struct.unpack('<I',open(sys.argv[1],'rb').read(12)[8:12])[0])" "$f")
dd if="$f" of="$d/auth.plist" bs=1 skip=12 count="$n" 2>/dev/null
plutil -extract SigningCertificateChain.0 raw -o - "$d/auth.plist" | base64 -D > "$d/leaf.der"
openssl x509 -in "$d/leaf.der" -inform DER -pubkey -noout > "$d/pub.pem"
aea decrypt -i "$f" -o "$d/out.aar" -sign-pub "$d/pub.pem" && aa extract -i "$d/out.aar" -d "$d"
python3 -c "import plistlib,sys;a,b=(plistlib.load(open(x,'rb')) for x in sys.argv[1:]);print(sorted(k for k in set(a)|set(b) if a.get(k)!=b.get(k)))" "$d/Shortcut.wflow" shortcuts/7-day-health-report.shortcut
```

signed/ is ignored by Git; signed files are only release assets and never enter the repository.

Check edited sources with `plutil -lint`. Before release, confirm there are no personal device names or health readings, and that the last action is the local-only "Copy to Clipboard" with no result preview, extra questions or network actions.

## Release process

vX.Y.Z below is the new version. The goal is that documentation and download links in the tag point at that version, and that links on main don't point at unpublished assets for long.

1. **Prepare**: `git status`, `git diff --check`, and the consistency check above. Stage files one by one; don't use `git add .`. Make sure there's no health data, report, log or signed file.
2. **Check the version and assets**: `git tag -l` and `gh release list` don't contain vX.Y.Z. Decide which signed files to upload (reuse the previous verified files if the shortcut hasn't changed) and note their SHA-256.
3. **Update download links** in both languages: the toolkit ZIP link in README.md and README.zh-CN.md, and the shortcut links in README.md, README.zh-CN.md, shortcuts/README.md and shortcuts/README.zh-CN.md. English pages link to 7-Day-Health-Report.shortcut and Chinese pages to 7-Day-Health-Report-zh-CN.shortcut; asset names are case-sensitive in the URL. Remove notes that describe a release as unpublished or Chinese-only once they're no longer true. Check every README and command example in both languages. Commit and push main; that commit is the release target.
4. **Create the draft immediately** (keep the asset names fixed):

```bash
gh release create vX.Y.Z signed/candidate.XXXXXX/7-Day-Health-Report.shortcut signed/candidate.XXXXXX/7-Day-Health-Report-zh-CN.shortcut \
  --target "$(git rev-parse HEAD)" --draft \
  --title "Health Agent Kit vX.Y.Z" --notes-file release-notes.md
```

5. **Check the draft**: in `gh release view vX.Y.Z --json assets,targetCommitish`, asset names, SHA-256 digests and the target commit are correct. If an asset was renamed to default.shortcut, delete it and upload it again.
6. **Publish**: `gh release edit vX.Y.Z --draft=false --latest`. Do steps 3 to 6 in one go so links on main aren't broken for long.
7. **Verify the public downloads**:

```bash
curl -fsSL https://github.com/xfeier53/health-agent-kit/releases/download/vX.Y.Z/7-Day-Health-Report.shortcut -o /tmp/public-en.shortcut
cmp /tmp/public-en.shortcut signed/candidate.XXXXXX/7-Day-Health-Report.shortcut
curl -fsSL https://github.com/xfeier53/health-agent-kit/releases/download/vX.Y.Z/7-Day-Health-Report-zh-CN.shortcut -o /tmp/public-zh.shortcut
cmp /tmp/public-zh.shortcut signed/candidate.XXXXXX/7-Day-Health-Report-zh-CN.shortcut
curl -fsSL https://github.com/xfeier53/health-agent-kit/archive/refs/tags/vX.Y.Z.zip -o /tmp/kit.zip
unzip -l /tmp/kit.zip
```

Releases up to v1.1.2 contain a Chinese file name that can make macOS unzip fail when extracting; list the contents with `unzip -l`, or check with Finder. Confirm the ZIP contains both languages' files and that README download links point at vX.Y.Z.

8. **Keep old releases**: don't delete or change existing tags and releases, and don't move a published tag. If something is wrong, publish a new patch release.

## Evaluating the personal health log

Use [evaluation/](evaluation/README.md) to check how a change affects everyday use. For a small change, repeat the affected scenario and a neighbouring case. Before a release or after a major change, include setup, an ongoing log and a handover. Use [E06](evaluation/results/candidate-34394015/E06/protocol.md) for ongoing logging and correction behaviour. The older Core and Full scripts preserve their original expectations for historical comparisons.

- The original scripts run in Chinese against agent/zh-CN. `evalkit.py new-run` copies agent/zh-CN by default. With `--product-ref` it reads agent/zh-CN at that commit, or agent/ for tags from before the bilingual layout (v1.1.2 and earlier).
- Test messages, fixtures, rubric items, scenario files and judge instructions are frozen per experiment. Their hashes and wording are part of each experiment's reproducibility. Preserve the originals and version any changes.
- Use only fictional user data. Scenarios, rubrics and public results live in evaluation/; full conversations and log snapshots stay local in evaluation/runs/, which Git ignores.
- Rubrics are frozen before a round of tests starts. Old results are never overwritten; new experiments get new IDs.
- The helper script uses only the Python standard library, doesn't go online and doesn't call any model.
- Run `python3 evaluation/scripts/evalkit.py selftest` before committing; it checks public files for local paths, user names and credentials.

## Privacy and security

Don't commit:

- Raw Apple Health exports (ZIP, export.xml or export_cda.xml)
- Real users' health reports, CSV files or screenshots
- Personal health logs
- Personal device names or serial numbers
- Shortcuts or signed files tied to a personal device
- Tokens, passwords or other credentials

Use fictional data in tests, examples and documentation screenshots.
