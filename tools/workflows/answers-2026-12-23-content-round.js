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
  name: 'answers-2026-12-23-content-round',
  description: 'The content round of Arnaud\'s answers of 2026-12-23 (decision D117 (c)): F19 on the cell types sheet (Q3), F22 on the rows R11 and R42 of the Sidewinder sheet. One content-drafter, one implementer for the tests that follow and the whole check, one domain-checker, one after the other in one worktree. Three agents.',
  phases: [
    { title: 'Sheets', detail: 'one content-drafter on the two sheets' },
    { title: 'Check', detail: 'the tests that follow, the whole check' },
    { title: 'Domain', detail: 'one domain-checker, value by value' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const QF = 'docs/step-7/questions-for-arnaud.md'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const SITUATION = `THE SITUATION. On 2026-12-23 Arnaud, the domain expert, answered the general questions of ${QF} (his words are on its "Arnaud:" lines). Decision D117 of docs/step-7/decisions.md (READ IT WHOLE) says what is built from them; its point (c) names this content round. THE RULE: an answer covers EXACTLY the question that was asked, with his words as typed, and nothing wider. The maps of the answers are docs/step-7/reviews/answers-2026-12-23/ (for this round: map-run-timers-record.md, the section F19; map-sheets-and-requirements-sentences.md, the section F22; check-of-the-readings.md, every line about F19, F22 and F14). TWO ANSWERS ARE TAKEN ONTO THE SHEETS, AND NO OTHER: F19 ("Decimals of computed values. The linearity is shown with 2 decimals, cut. With how many decimals, cut or rounded, are the other values that the application computes shown, for example the \\"/ .21\\" column of the worksheet?" His words: "same => 2 decimals cut") and F22 ("Printed words that tell the diver to compute. Some forms tell the diver to fill a column that the application computes itself: Protec \\"fill in column 1 and 2 of Linearity Worksheet\\" (column 2 is computed), FX CCR \\"Expected in O2 (divide measured air values by .21)\\". Are these words kept as printed, or changed so that they no longer ask the diver to compute?" His words: "change so that they no longer ask the diver to compute"). F14 IS NOT TAKEN: its two halves are asked again of him (the follow-up FU6 of ${QF}): the questions Q1, Q2 and Q4 of docs/content/cell-types.md and the levels they hold stay EXACTLY as they are, also where the checker of the sheets prints that F14 is answered.`

const SHEETS = `WHAT CHANGES ON THE SHEETS:
(a) docs/content/cell-types.md: the question Q3 (the decimals of the "/ .21" column of the worksheet, which waited for F19) takes the general answer F19 the way docs/content/FORMAT.md says a sheet takes a general answer (read its lines 60 to 77, and what "python3 -I -B tools/content/sheet.py check docs/content/cell-types.md" prints about Q3: "F19 is answered: write its answer in place of \\"? (Q3)\\" with the origin \\"ANSWER GENERAL F19\\""): the value that Q3 held open in the worksheet definition (the part WP2) becomes what his words give, 2 decimals, cut, with that origin; nothing else of the worksheet definition, of the levels, of the general rules or of the other questions changes.
(b) docs/content/sidewinder.md: the rows R11 ("Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet") and R42 ("… Fill column 3 and 4 of Linearity worksheet") tell the diver to fill columns of the linearity worksheet. FIRST establish from the sheets, with file and line, which columns of the worksheet the diver types and which the application computes (docs/content/cell-types.md, the worksheet definition WD1 and its parts; REQUIREMENTS.md on the linearity worksheet). For each of the two rows: IF its words ask the diver to fill a column that the application computes, its text becomes a PROPOSED wording, as close to the printed words as possible, that names only what the diver types, with the origins that FORMAT.md asks for a text changed by a general answer (the printed source kept as the source of the row; "ANSWER GENERAL F22" for the change; "PROPOSED" for the new words), and a question block on the sheet, in the form FORMAT.md gives, that shows him the printed words and the proposed words and asks his ok on the row; IF a row asks only for columns the diver types, it does NOT change and you say so. No other row changes. The history of a changed row is kept as FORMAT.md says. YOU NEVER WRITE, CHANGE OR REMOVE an "Arnaud:" line, a "History:" line or a "## Validation" part: only the main session does (FORMAT.md line 58): where the format wants his words on a line that only the main session writes, LIST the line and the words in your report.
(c) The reading copies docs/step-7/views/cell-types.view.md and sidewinder.view.md are regenerated in the same commits ("python3 -I -B tools/content/sheet.py view <sheet> <view>"), and "python3 -I -B tools/content/sheet.py check <sheet>" passes for the three sheets.`

const DRAFT = `You are called as the content-drafter of this project (Universal CCR Checklist), for ONE small content round on two sheets.

You work in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch answers-content-round ("git checkout -b answers-content-round") and commit on it only (new commits; never amend, merge or push). Run no tools/check.sh and no flutter command: the next agent does, in this same worktree. Your scratch folder, yours alone: ${SP}answers-content-drafter (create it; delete it at the end); write nothing under /tmp, nothing in the main checkout nor in another worktree.

${NO_ADVISOR}

${SITUATION}

THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, O2 cells, thresholds or procedures comes from your memory; every value and every sentence has its source on the sheet (a document of input_data/ through its transcription, REQUIREMENTS.md, an answer of Arnaud); what no source gives is a question for him on the sheet, never a guess and never a default. You write no shipped file by hand (assets/checklists/ is generated) and you validate nothing.

${SHEETS}

Final report (the field "report", plain text): the facts you established for (b), with file and line (which columns are typed, which computed); for each of Q3, R11, R42: what stood, what stands now, the origins, or "not changed" and why; the question blocks you added; the lines that only the main session writes, each with the exact words to put there; what "sheet.py check" prints for the three sheets; your commits; "git status --short"; "Questions for Arnaud" (diving content only, beyond the question blocks you wrote on the sheet; none is expected). "stopped" is true only if you stopped on a point that needs the main session.`

const DRAFT_SCHEMA = { type: 'object', properties: {
  worktree: { type: 'string' }, branch: { type: 'string' },
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['worktree', 'branch', 'end_commit', 'stopped', 'report'] }

const IMPL = (d) => `You are called as the implementer of this project (Universal CCR Checklist), to make the code and the tests FOLLOW a change of two content sheets that a content-drafter has just committed, and to run the whole check.

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${d.worktree}, on its branch ${d.branch}, whose tip is ${d.end_commit} (the drafter has finished). START EVERY Bash CALL WITH "cd ${d.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${d.branch}), "git rev-parse --short HEAD" (${d.end_commit}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. New commits on that branch only (never amend, merge or push).

LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it as "timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background and wait for it, changing no file while it runs; never two at the same time in the worktree (look with "ps" first). The worktree is new: the first tools/check.sh fetches the packages and generates the files. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

Your scratch folder, yours alone: ${SP}answers-content-impl (create it; delete it at the end). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree.

${SITUATION}

WHAT THE DRAFTER DID (its report is at the end): the commits ${args.main}..${d.end_commit}: "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${d.end_commit}".

WHAT YOU DO: (1) run tools/check.sh; (2) for each failure: a test or a comment that held the OLD content (the decimals of the "/ .21" column not decided; the old words of a row; a question identifier that no longer exists or is new; a count of questions) is corrected IN ITS WRONG LINES ONLY, to what the sheets now say, never an assertion weakened, each listed with its reason; if the code of the application must change to show the "/ .21" column with 2 decimals, cut (the map of the run family says no change of lib/ is expected: the generated file and three tests: VERIFY: what does the worksheet show for that column today, and by which rule: docs/step-7/rules.md, the rule of the cut), make the smallest change and a test that names F19 and quotes his words; (3) YOU DO NOT EDIT docs/content/*.md: if a sheet is wrong or the checker of the sheets refuses it, STOP and report (the drafter's work goes back to the main session); (4) tools/check.sh at exit 0 on your last commit with a clean tree. The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX). Nothing about diving from memory. No ARB key is expected (a new one goes in the five files with its draft marks AND in tools/content/tests/app_texts_keys_without_block.txt).

Final report (the field "report", plain text): the first tools/check.sh (its failures, whole); each changed line with its reason; what the worksheet shows for the "/ .21" column, before and after, with the test; tools/check.sh on your last commit (last lines, exit code); your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true only if you stopped on a point that needs the main session.

THE DRAFTER'S REPORT:
${d.report}`

const IMPL_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'report'] }

const CHECK = (d, f) => `You are called as the domain-checker of this project. You report only; you change no file and commit nothing.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${f.end_commit}", then check "git rev-parse --short HEAD" (${f.end_commit}). Run no tools/check.sh (the implementer ran it): read, and run only the quick sheet tools ("timeout 300 python3 -I -B tools/content/sheet.py check <sheet>"; "timeout 300 python3 -I -B tools/content/generate.py" if you need the generated file: read its usage first, and write its output only in your scratch folder). Your scratch folder, yours alone: ${SP}answers-content-dc (create it; delete it at the end). Write nothing under /tmp nor in another checkout.

${NO_ADVISOR}

${SITUATION}

What the round was asked:
${SHEETS}

Read "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${f.end_commit}" WHOLE. YOUR LENS, value by value and sentence by sentence: (1) Q3 and the part of the worksheet definition it held: the question as asked (F19), his words as typed, what the sheet now says: exactly "2 decimals, cut" for the "/ .21" column and nothing more (no other column, no rounding, no other value changed); its origin. (2) R11 and R42: for each, the printed words (the transcription of the source: file and line), which columns the diver types and which the application computes (the sheet and REQUIREMENTS.md, with lines), the new words: do they still say everything the printed words tell the diver to DO (turn on the computer, note the millivolts, …), remove only the request to fill a computed column, and add nothing? Any diving instruction lost or added is a finding. Their origins; the question block: does it show him the printed and the proposed words truthfully? (3) NOTHING ELSE of the two sheets changed: every other row, level, general rule and question, and above all Q1, Q2, Q4 of the cell types sheet and every "Arnaud:" and "History:" line, character for character. (4) The tests and the code that followed: each changed assertion says what the sheets now say; none is weakened. (5) F14: nothing of it was taken.

Final report (the field "report", plain text): your verdict on its own line, "merge" or "do not merge yet" ("do not merge yet" for any value or sentence a diver reads that is not exactly sourced, any change wider than the two answers, any line of his changed); then what must be corrected, with file and line; one status line per changed value and sentence, each with its source; "Should be corrected (later)"; "Questions for Arnaud": diving content only.

THE DRAFTER'S REPORT:
${d.report}

THE IMPLEMENTER'S REPORT:
${f.report}`

const CHECK_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

phase('Sheets')
const d = await agent(DRAFT, { label: 'sheets:drafter', phase: 'Sheets', agentType: 'content-drafter', isolation: 'worktree', schema: DRAFT_SCHEMA })
if (!d) return { failures: ['the drafter returned nothing'] }
log(`drafter ended at ${d.end_commit} on ${d.branch} (stopped ${d.stopped})`)
if (d.stopped) return { failures: ['the drafter stopped'], drafter: d }
phase('Check')
const f = await agent(IMPL(d), { label: 'check:implementer', phase: 'Check', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!f) return { failures: ['the implementer returned nothing'], drafter: d }
log(`implementer ended at ${f.end_commit} (check exit ${f.final_check_exit}, stopped ${f.stopped})`)
if (f.stopped || f.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], drafter: d, implementer: f }
phase('Domain')
const c = await agent(CHECK(d, f), { label: 'domain:checker', phase: 'Domain', agentType: 'domain-checker', isolation: 'worktree', schema: CHECK_SCHEMA })
return { failures: c ? [] : ['the domain-checker returned nothing'], worktree: d.worktree, branch: d.branch, end_commit: f.end_commit, verdict: c && c.verdict, drafter_report: d.report, implementer_report: f.report, check_report: c && c.report }