# Handoff

State of the project for a session that starts with no memory of the previous ones. Read [CLAUDE.md](../CLAUDE.md) and [REQUIREMENTS.md](../REQUIREMENTS.md) first; this file only adds what they do not say.

Last updated: 2026-12-02, at the start of step 4.

## Do this first

Arnaud cleared the context and asked for one thing on return: **give him all 21 questions of the step 3 report in the chat, and he will answer them.**

1. Run `git status` and `git log --oneline -5`. Arnaud sometimes edits or commits files himself between turns.
2. Open the section "Questions for Arnaud" at the end of [step-3/report.md](step-3/report.md).
3. Give him the 21 questions, numbered as in the report, in its four groups. Each question must make sense without the report open: where a question says "(4.5)", say in a few words what the finding was.
4. Do nothing else until he answers. Step 5 is not open.

## Where the project stands

The steps are the numbered ones in REQUIREMENTS.md.

| Step | State | Result |
|---|---|---|
| 1. Analyse the checklist templates | Done, all questions answered | [step-1/checklist-templates-analysis.md](step-1/checklist-templates-analysis.md) and one verbatim transcription per source in [step-1/templates/](step-1/templates/) |
| 2. Analyse the hand-filled sheets | Done, all questions answered, readings confirmed by Arnaud | [step-2/scanned-checklists-analysis.md](step-2/scanned-checklists-analysis.md) and [step-2/scans-reference-readings.json](step-2/scans-reference-readings.json) |
| 3. Report with sourced research | Done | [step-3/report.md](step-3/report.md) and the quotes behind it in [step-3/evidence/](step-3/evidence/) |
| 4. Arnaud validates the report | **In progress**: 21 questions to put to him | |
| 5 to 8. Plan, validation, development, first version | Not started | |

Everything is committed locally. Nothing has been pushed by an agent, and Arnaud has not asked for a push.

## Handling his answers in step 4

- **REQUIREMENTS.md was deliberately left unchanged during step 3.** Several findings contradict it, and the report asks him instead of deciding. Once he answers, his answers go into REQUIREMENTS.md.
- **Record his words, not an improved version.** REQUIREMENTS.md is written in his voice. Where an answer had to be interpreted, say so in the chat and let him confirm.
- **Mark each question as answered in the report,** with his answer, the way the step 1 and step 2 documents do in their "Answered" lists.
- **Where the answers will probably land in REQUIREMENTS.md:**

| Questions | Subject | Section of REQUIREMENTS.md |
|---|---|---|
| 1 | Cell age from the manufacture date; the sentence about nitrogen bags | "O2 cells", galvanic cells |
| 2 | Upper millivolt limits; KISS range for the Sidewinder | "O2 cells"; "Pre-configured checklists" |
| 3, 4 | Linearity limit and what the result means | "Linearity worksheet"; "O2 cells" |
| 5 | Solid state sensors | "O2 cells" |
| 6 | FX CCR leak test | "Pre-configured checklists"; "Open points" (the 10% placeholder) |
| 7 | Oxygen purity note | "Linearity worksheet" |
| 8, 9 | Absorbent re-use; pre-breathe wording | "Fields"; "Pre-configured checklists" |
| 10 | A failed check never blocks | "Fields" (out of range; warning levels); "Checklists" (completion) |
| 11 | Bare ticks or mandatory values | "Fields" |
| 12 | Pre-entry checklists | "Fields" (steps in the water); "Pre-configured checklists" |
| 13 | Source document named in the "About" tab | "Pre-configured checklists" (versions) |
| 14 to 21 | Per-unit content of the pre-configured checklists | "Pre-configured checklists"; "Glossary" for question 20 |

- **Step 4 ends when he says the report is validated,** not when the questions are answered. Ask if it is unclear.

## How Arnaud works

Things learned over the first sessions that are not written elsewhere.

- **He answers numbered lists by number.** Keep the numbering stable between a question list and his reply.
- **He wants the project to use many agents.** He said so on 2026-12-01 ("heavily multi agents"). Say how many agents a workflow runs before or as it starts. The default guideline is under ten per workflow; the three workflows so far ran ten to twelve.
- **He edits documents directly.** He answered the Sidewinder questions inside [step-1/templates/sidewinder.md](step-1/templates/sidewinder.md). Check `git diff` when he says he answered something in a file.
- **He makes slips and says so.** He wrote a formula the wrong way round and "unit of current" for millivolts, and confirmed both as slips when asked. When an answer contradicts an earlier one or the evidence, ask before recording it; do not pick one silently.
- **He is the source for domain facts, and the sources can still disagree with him.** Step 3 found four such cases. Show both and ask.
- **English is not his first language.** Keep questions short and concrete.

## Methods used so far, to reuse

- **Transcribing a printed checklist:** one agent transcribes it into `docs/step-1/templates/`, a second reads the same PDF without seeing the first one's work, a script compares the two, and `tools/analysis/strict_check.py` searches every quoted string in the PDF text. The workflow is `tools/workflows/step1-transcribe-templates.js`. It was rerun as is for the O2ptima pre-flight page; rerun it for any checklist Arnaud adds.
- **Reading hand-filled sheets:** two blind readings per photo on upright, full-resolution tiles (`tools/workflows/step2-read-scans.js`), then an arithmetic cross-check. Two readings by the same model can share a mistake, so Arnaud confirmed the values.
- **Sourced research:** agents download the documents and quote from the downloaded text; `tools/analysis/verify_quotes.py` checks each quote against its document (`tools/workflows/step3-sourced-research.js`). The verified claims are in [step-3/evidence/claims.json](step-3/evidence/claims.json); `tools/analysis/q.py` searches them and `tools/analysis/report_check.py` checks that every quotation in a report exists in them.
- **After editing the step 3 report,** rerun `python3 -I tools/analysis/report_check.py docs/step-3/evidence/claims.json docs/step-3/report.md` from the repository root. Its remaining misses should only be section titles and phrases of ours in quotation marks.
- **The downloaded manuals are not kept.** They were in a session scratch directory (about 950 MB). Each evidence file lists the address and the SHA-256 of every document, so they can be downloaded again with `curl`.
- **The workflow scripts contain absolute paths** of Arnaud's machine and of the old scratch directory. Pass new paths in their arguments when reusing them.

## Things Arnaud may still add

- Photos of his sheets in other light conditions, in `input_data/scanned_checklists`. They are for prototyping the import in step 5 and block nothing.
- The O2ptima "Post Dive Checklist" and a rEvo v0.6 checklist card, if he has them (question 16 of the report).

## Inputs already gathered for the plan (step 5)

These are notes, not decisions. The plan has to settle them with Arnaud.

- **Import of paper sheets:** on-device handwriting recognition is the riskiest feature and nothing so far tests it; the readings in step 2 were made by large vision models. Prototype it against [scans-reference-readings.json](step-2/scans-reference-readings.json), which is confirmed ground truth. Check whether the chosen engine needs Google Play Services at run time. Section "What this means for the import" of the step 2 analysis lists ten requirements observed on the sheets.
- **Data model:** section 6 of the step 3 report lists what the sources imply (limits with a source and two sides, durations that can be a maximum, the manufacture date as a rule input). The step 1 analysis lists the structures the forms use (several checklists per unit, sub-steps, tables filled over several steps, optional steps, notes).
- **Distribution:** Google Play Store, and an APK on GitHub if possible. F-Droid was dropped, so Google Play SDKs are allowed.
- **Building with several agents:** sub-agent definitions, the git workflow once several agents write code, a permission allowlist in `.claude/settings.json` so background agents do not stall on prompts, and pass or fail decided by command output (tests, 85% coverage) were all deferred to the plan. For functional tests, the Genymotion skill can start several cloud devices; the limits are in the Tooling section of REQUIREMENTS.md.
- **The one open point of REQUIREMENTS.md** is the FX CCR leak-test loss. Step 3 found no source for any tolerated loss (question 6).
