// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

export const meta = {
  name: 'm3-j-answers-sheet',
  description: 'The levels of Arnaud\'s answers J1, J2 and J4 written onto the cell types sheet as data, by a content-drafter in a separate checkout, then checked by a domain-checker, with one correction if needed',
  phases: [
    { title: 'Draft', detail: 'one content-drafter adds the new general rules and the level to the cell types sheet' },
    { title: 'Check', detail: 'one domain-checker compares every added line with REQUIREMENTS.md and his answers' },
    { title: 'Correct', detail: 'the drafter corrects its lines once, only if the check found something' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const CO = ROOT + '/.claude/worktrees/draft-celltypes'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'

const CONTEXT = `Arnaud, the domain expert, answered three questions on 2026-12-06 (J1, J2 and J4 of docs/step-7/questions-for-arnaud.md, section "The rules that judge a run (milestone M3)"; his chat answers are kept whole in docs/step-7/chat-2026-12-06-m3-rules.md). REQUIREMENTS.md follows since commit 974f0f2, with these sentences, which are the source:
- "### Fields", "End of a timer": "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- "### O2 cells", the dates of a cell: "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
- "### O2 cells", solid state sensors: "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
On that last one Arnaud refused, in sharp words, a wider sentence: "I answered your question only and my answer only applies to solid state sensor. I did not mention galvanic cells in my answer." So nothing may be written that reaches a galvanic cell, a reading in oxygen, or anything else than a solid state sensor that reads 0 mV in air.

Gate 2 of the plan: no level lives in the code; the rules read every level from the file generated from docs/content/cell-types.md. So these four levels must be on that sheet before the rules can apply them.

THE CHECKOUT: a detached checkout of commit 974f0f2, made for this work alone: ${CO}. The sheet is ${CO}/docs/content/cell-types.md. Read and run everything there; write NOTHING in the main checkout ${ROOT}.`

const DRAFT = `You are called as the content-drafter of this project.

${CONTEXT}

THE SHEET TO UPDATE: ${CO}/docs/content/cell-types.md (a first draft, not validated, not sealed; no "Arnaud:" line of it is filled). ITS FORMAT: ${CO}/docs/content/FORMAT.md. ITS SOURCES: the three sentences of REQUIREMENTS.md above, and nothing else. This sheet has no manufacturer's document behind these lines.

YOUR SCRATCH FOLDER, yours alone: ${SP}j-sheet-draft (create it). Every output of a script goes there. Change ONLY that one sheet, and only by adding what is listed below (and the header line "Last numbers", and whatever index or list of the sheet FORMAT.md says must follow an addition). Change no existing rule, level, question, "Arnaud:" or "History:" line.

WHAT TO ADD, each with its "Origin: REQ" quote copied by script from REQUIREMENTS.md of the checkout (a quote must be found word for word), in the form that the existing general rules GR5, GR7, GR8 and GR9 of the sheet already have:
1. A general rule: the level of a timed test stopped before its duration, the pre-breathe included: warning.
2. A general rule: the level of a positive check or a negative check whose time defined by the checklist is not reached: critical.
3. A general rule: the level of the warning that a cell has no installation date: info.
4. For the solid state sensor that reads 0 mV in air: critical. First look whether FORMAT.md and the sheet can write it as a millivolt LEVEL of the solid state cell type, in air, as the levels LV1 to LV9 are written, without saying more than his sentence. A level judges a number against a bound: say exactly, in your report, what the level you would write judges for a reading of 0, for a reading above 0 (must be nothing) and for a reading below 0 (find in lib/core/numbers of the checkout whether a typed number can be negative at all, and quote the code; you change no code). If the grammar can write "the reading is exactly 0" or a bound that is equivalent to it for every number that can be typed, write the level. If it cannot without also judging readings that his sentence does not name, do NOT write a level that says more: write it as a general rule like the three above (the level of the warning when a solid state sensor reads 0 mV in air: critical) and say so. In both cases say which you chose and why.
REQUIREMENTS.md also says, about a solid state sensor: "So my own millivolt levels for galvanic cells, which come from no model's documentation, do not apply to a solid state sensor". The new line is his own answer about the solid state sensor: cite its sentence, and do not touch the galvanic levels.

Arnaud has asked for fewer questions (decision D20 of docs/step-7/decisions.md): add no question to the sheet for a point of form or of engineering. A question is added only if one of the four lines cannot be written at all without a diving fact that no sentence gives; then say it in your report under "Questions for Arnaud" and write the value "? (Qn)" as FORMAT.md says.

Evidence, from ${CO}: "python3 -I -B tools/content/sheet.py check docs/content/cell-types.md" must exit 0, and also for docs/content/sidewinder.md and docs/content/app-texts.md (they are checked against this sheet); write the reading copy into your scratch folder with "sheet.py view" and read it. Then run the generator the way tools/check.sh does (read its step that writes assets/checklists/; generated files are ignored by git) and say whether the generated cell types file holds your four lines, quoting them from the file. Do NOT run tools/check.sh whole and do not touch any test: some tests may count the rules of the sheet, and that is the next agent's work; but run "GIT_OPTIONAL_LOCKS=0 git diff --stat" at the end and show that only the sheet changed.

Final report: the identifiers you added with their lines as written; for line 4, the form chosen and the three cases (0, above, below); each command with its output and exit code; what you did not do; "Questions for Arnaud" or "none".`

const CHECK = (draftReport) => `You are called as the domain-checker of this project.

${CONTEXT}

A content-drafter has just added lines to the sheet in that checkout (not committed: "GIT_OPTIONAL_LOCKS=0 git -C ${CO} diff" shows exactly what it added). Its report:

<report>
${draftReport}
</report>

YOUR SCRATCH FOLDER, yours alone: ${SP}j-sheet-check (create it). Write nothing else anywhere; change no file of the checkout (regenerating the ignored files of assets/checklists/ with the generator, the way tools/check.sh does, is allowed).

CHECK, one by one, with a status and its source for each:
1. Every added line against the sentence of REQUIREMENTS.md it cites: the level (info, warning, critical), what the line says it judges, and every quote found word for word (grep -F). Does a line say MORE than its sentence (a wider scope: a galvanic cell, a reading in oxygen, a negative reading, a test whose timer was never started), or LESS (the pre-breathe left out, the negative check left out)?
2. For the solid state sensor at 0 mV in air: what does the written line judge for a reading of 0, of 0.01, of a negative number (can a number be typed negative? read lib/core/numbers), for a galvanic cell at 0, for a solid state sensor at 0 in oxygen? Each must match his sentence: critical only for a solid state sensor that reads 0 mV in air. Run the engine on the generated file if the existing rules already read such a line (lib/rules is on this checkout as merged on main; a probe test in a COPY of the checkout under your scratch folder), or say that the rules do not read it yet.
3. Nothing else changed: no existing level, rule, question or "Arnaud:" line; the generated cell types file equals the one generated from the committed sheet but for the added lines (generate both and diff).
4. "python3 -I -B tools/content/sheet.py check" on the three sheets of docs/content: exit codes and lines.
5. Which tests of the repository would fail with this sheet as it is (run "flutter test test/rules test/data/format" in a COPY of the checkout under your scratch folder, after "flutter pub get" and the generation steps of tools/check.sh; a new checkout has no generated code): list them with their message. They are not a fault of the sheet: the list is for the implementer who takes the sheet next.

Decision D20: an engineering point is a finding with the correction you recommend, never a question for Arnaud. Report: one table (line; status: matches, says more, says less, wrong; source), then "Must be corrected on the sheet" (exact lines) and "For the implementer", then your verdict in one line: the sheet can go to the implementer, or correct first.`

const CORRECT = (draftReport, checkReport) => `You are called as the content-drafter of this project, for ONE correction of lines that you added.

${CONTEXT}

You added lines to ${CO}/docs/content/cell-types.md (not committed). A domain-checker read them. Correct ONLY what its section "Must be corrected on the sheet" lists, in the lines you added, and nothing else. Same rules as before: FORMAT.md, quotes copied by script, no "Arnaud:" line touched, no new question for a point of form. Your scratch folder: ${SP}j-sheet-draft. Then run "python3 -I -B tools/content/sheet.py check" on the three sheets of docs/content from ${CO}, and the generator, and report each command with its exit code, each line before and after, and anything of the check that you did NOT correct, with the reason.

<your first report>
${draftReport}
</your first report>

<the check>
${checkReport}
</the check>`

phase('Draft')
const draft = await agent(DRAFT, { label: 'content-drafter: the levels of J1, J2 and J4 on the cell types sheet', phase: 'Draft', agentType: 'content-drafter' })
phase('Check')
const VERDICT = {
  type: 'object',
  properties: {
    must_correct: { type: 'boolean', description: 'true when the section "Must be corrected on the sheet" holds at least one line' },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['must_correct', 'report'],
}
const check = await agent(CHECK(draft), { label: 'domain-checker: the added lines against REQUIREMENTS.md', phase: 'Check', agentType: 'domain-checker', schema: VERDICT })
let correction = null
if (check && check.must_correct) {
  phase('Correct')
  correction = await agent(CORRECT(draft, check.report), { label: 'content-drafter: one correction', phase: 'Correct', agentType: 'content-drafter' })
} else {
  log('The check asked for no correction of the sheet.')
}
return { draft, check, correction }
