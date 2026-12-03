# Handoff

State of the project for a session that starts with no memory of the previous ones. Read [CLAUDE.md](../CLAUDE.md) and [REQUIREMENTS.md](../REQUIREMENTS.md) first; this file only adds what they do not say.

Last updated: 2026-12-02, at the start of step 5.

## Do this first

Arnaud validated the step 3 report on 2026-12-02 ("yes step 5 can open"). Step 4 is done. **Step 5, the plan, is open.** Do not ask the questions of the report again: his answers are in REQUIREMENTS.md and in the section "Answers from Arnaud" at the end of [step-3/report.md](step-3/report.md).

1. Run `git status` and `git log --oneline -5`. Arnaud sometimes edits or commits files himself between turns.
2. Look in `docs/step-5/` for what exists of the plan, and continue from there.
   - On 2026-12-02 six research agents were started for the plan: a cold trace of the requirements, UI/UX recommendations, the on-device import of paper sheets, storage and data model, build, test and delivery, and the transcription of the KISS manufacturer's checklist for the Sidewinder merge.
   - Their results are files named `result.md` in a session scratch directory, under `step5/` (`requirements-trace`, `uiux`, `import`, `storage`, `build-test`, `sidewinder`). The scratch directory does not survive a reboot. They are copied into `docs/step-5/research/` as they arrive; a subject with no file there is not done or not copied yet.
   - Method agreed for step 5: the main session writes the plan from those results, then two or three fresh agents review the plan against REQUIREMENTS.md (coverage of every requirement, unsourced or altered domain claims, feasibility and order). No application code is written in step 5.
   - The plan must contain a proposal for the merged Sidewinder checklist, with every step traced to the Protec sheet or to the KISS checklist, for Arnaud to validate. Choices such as the calibration order are questions for him.
   - Questions nobody has asked him yet, to put in the plan: who checks the translations of safety steps, whether the right to ship the checklists covers the KISS manufacturer's checklist, and whether the rEvo v0.6 card changes the rEvo variations.
3. One reading still needs his word (it is under "Open" in the report and not in REQUIREMENTS.md): the default of 3 minutes for the negative and positive checks applies only when neither the checklist nor the manufacturer's manual gives a duration, and the option to keep going is not offered where a duration is a maximum.
4. Step 5 includes research on current UI/UX recommendations for mobile applications (REQUIREMENTS.md, "Project steps"). The section "Inputs already gathered for the plan" below and section 6 of the report are the starting material.
5. The plan goes in `docs/step-5/`, with a summary in the chat. Arnaud validates it in step 6. Do not start development (step 7) before he does.

## Where the project stands

The steps are the numbered ones in REQUIREMENTS.md.

| Step | State | Result |
|---|---|---|
| 1. Analyse the checklist templates | Done, all questions answered | [step-1/checklist-templates-analysis.md](step-1/checklist-templates-analysis.md) and one verbatim transcription per source in [step-1/templates/](step-1/templates/) |
| 2. Analyse the hand-filled sheets | Done, all questions answered, readings confirmed by Arnaud | [step-2/scanned-checklists-analysis.md](step-2/scanned-checklists-analysis.md) and [step-2/scans-reference-readings.json](step-2/scans-reference-readings.json) |
| 3. Report with sourced research | Done | [step-3/report.md](step-3/report.md) and the quotes behind it in [step-3/evidence/](step-3/evidence/) |
| 4. Arnaud validates the report | Done, validated on 2026-12-02 | "Answers from Arnaud" in [step-3/report.md](step-3/report.md); REQUIREMENTS.md updated |
| 5. Plan | **In progress** | `docs/step-5/` |
| 6 to 8. Validation of the plan, development, first version | Not started | |

Everything is committed locally. Nothing has been pushed by an agent, and Arnaud has not asked for a push.

## Handling his answers in step 4

- **REQUIREMENTS.md was deliberately left unchanged during step 3.** Several findings contradict it, and the report asks him instead of deciding. His answers of 2026-12-02 are now in it, except the open ones.
- **Answers that changed after a follow-up.** Three first answers were replaced once he saw the sources, and only the last one is in REQUIREMENTS.md: 18 months from manufacture (first 24), millivolt levels in air of 10, 9.5 and 9 (first 9.5, 9 and 8.5), and the English Symbios checklist prevailing (first "follow the newer translations"). The report keeps both.
- **Rules that changed.** "The checklist wins over the cell type" is gone: the most conservative of the printed range and the cell type applies. All pre-entry lists are reminders, the O2ptima Preflight and the rEvo pre-jump check included.
- **Owed to Arnaud in the plan:** the content of the merged Sidewinder checklist (Protec sheet and KISS checklist). He decided to merge and must validate the result. The plan proposes it with every step traced to its source; the choices (order, limits) are questions for him and are not made for him.
- **To ask him in the plan:** REQUIREMENTS.md builds the rEvo variations from "the 2 rEvo documents" of `input_data`. There are now three with the v0.6 card. Ask whether the card changes the rEvo checklists.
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
- Nothing else is expected. On 2026-12-02 he added `O2ptima-Post-Dive-Checklist.pdf` and `revo-v6-card.jpg` to `input_data/checklists_templates`. Post-dive checklists are not in the first version, so the first was not transcribed. The second is the photograph of the v0.6 card already described in [step-3/evidence/revo.md](step-3/evidence/revo.md): one face readable, the other card mostly hidden.

## Inputs already gathered for the plan (step 5)

These are notes, not decisions. The plan has to settle them with Arnaud.

- **Import of paper sheets:** on-device handwriting recognition is the riskiest feature and nothing so far tests it; the readings in step 2 were made by large vision models. Prototype it against [scans-reference-readings.json](step-2/scans-reference-readings.json), which is confirmed ground truth. Check whether the chosen engine needs Google Play Services at run time. Section "What this means for the import" of the step 2 analysis lists ten requirements observed on the sheets.
- **Data model:** section 6 of the step 3 report lists what the sources imply (limits with a source and two sides, durations that can be a maximum, the manufacture date as a rule input). The step 1 analysis lists the structures the forms use (several checklists per unit, sub-steps, tables filled over several steps, optional steps, notes).
- **Distribution:** Google Play Store, and an APK on GitHub if possible. F-Droid was dropped, so Google Play SDKs are allowed.
- **Building with several agents:** sub-agent definitions, the git workflow once several agents write code, a permission allowlist in `.claude/settings.json` so background agents do not stall on prompts, and pass or fail decided by command output (tests, 85% coverage) were all deferred to the plan. For functional tests, the Genymotion skill can start several cloud devices; the limits are in the Tooling section of REQUIREMENTS.md.
- **REQUIREMENTS.md has no open point left.** The FX CCR leak-test loss was settled: any drop is a warning.
