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
  name: 'm2-data-layer-wave-2a-corrections',
  description: 'Milestone M2, second wave, part a: one correction round per branch, by the same implementer in its existing worktree, from the findings of the four reviews',
  phases: [
    { title: 'Correct', detail: 'two implementers, each back in its own worktree, each runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-2a/'

const COMMON = (worktree, branch, last) => `You are called as the implementer of this project, for the CORRECTION ROUND of a task of milestone M2, second wave, part a ("Data layer"; docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2).

You are NOT given a new worktree. Work in the existing worktree of that task: ${worktree} (branch ${branch}, last commit ${last}; main is at 240d131 and is an ancestor of the branch, so your first check passes there). Run every command from that folder. Run "flutter pub get" first; tools/check.sh regenerates the generated files.

The brief of the task as it was given: ${ROOT}/tools/workflows/m2-data-layer-wave-2a.js (a file of the MAIN checkout, which you read and never write). Its rules still hold: you commit on that branch only (new commits, never amend, never a merge, never a push); no domain value in the code; tools/check.sh must exit 0 before you report; a test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes, and never names a requirement of another milestone.

Agents that did not write the code read your commit. Their reports are files of the MAIN checkout: the paths are given below. The main session has sorted their findings (${REV}README.md): the list below says which ones you correct, and how where there was a choice. Read each finding whole in its review before you correct it: the review gives the evidence, the probe and the correction recommended. Where the list below and a review disagree, the list wins. Correct nothing that is not in the list.

Arnaud, the domain expert, has asked for fewer questions (decision D20 of docs/step-7/decisions.md). An engineering point is yours to decide and to list under "Decisions taken". Only a diving question that no file answers goes under "Questions for Arnaud".

For each finding you correct, add the test that would have caught it, and say in your report how you know that the test fails without the correction (a deliberate fault in a copy outside the worktree, and what the test printed). A reviewer will run the first reviewers' probes again on your last commit: a finding is closed when its probe fails, not when you say so.

Final report: tools/check.sh (last lines, exit code); the commits; git status --short; one line per finding of the list (corrected: the commit and the test; or not corrected: why); "Decisions taken"; the API changes that part b of the wave must follow; "Questions for Arnaud" or "none".
`

const FREEZE = COMMON(ROOT + '/.claude/worktrees/wf_4e663f6c-1bd-1', 'worktree-wf_4e663f6c-1bd-1', '5329e32') + `
YOUR TASK: what a closed run freezes, and its hash (lib/data/db, its tests, drift_schemas, docs/step-7/database.md). The schema is still version 1: change it and dump it again.
The reviews: ${REV}review-hash.md (called "hash" below) and ${REV}review-frozen-copies.md (called "copies" below).

FROM THE HASH REVIEW
- M1: a run closed by the layer must always match its own hash. The hash is computed from what the database holds, read back inside the closing transaction, never from what the caller passed (the reason of an abort today). And a text that SQLite cannot store as it is given (a lone surrogate) is refused with an ArgumentError before anything is written, in every text that the layer writes (the reason, the notes, the location, the buddy, the diver, a text value, a battery name, a step key...), so that what a diver typed is never silently changed. Tests: the cases of the review, for each text the layer writes.
- M2: the verification never throws because of the content of a run. It lists the closed runs without reading their content, and any failure to read one run (bytes that are not UTF-8, a frozen copy that cannot be read) is a mismatch of that run with no computed hash; the other runs are still checked. Test it with the bytes of the review, in a text of a run and inside a frozen copy.
- M3: the closed runs of the migration fixture hold a value in EVERY hashed field (notes, location, buddy, a timer and the time held, a text value, a warning with a whole limit edited by the user...), and the test asserts that no hashed column is NULL in them, so that a migration that loses any field fails the test of the gate. Show it with the mutation of the review (the rebuild that loses notes, location and buddy).
- M4: docs/step-7/database.md (the fields, the "left out" table, decision 20) says exactly which identifiers are in the canonical form (the unit, the definition, the cell: what the run points to, kept by the triggers that refuse a new key) and which are not (the rows of the run tables), and what follows: a renumbering of the first is reported as a change, a renumbering of the second is not seen.
- S1: commit a kept file of schema version 1, written by today's layer, with a completed and an aborted run that hold every field (as M3), whose hashes were stored by the code of version 1; a test verifies it with today's code; database.md, "Adding a schema version", says that these stored hashes are never recomputed, that the migration test of version N starts from that kept file, and that the canonical form holds the words of version 1 (a later version that renames a stored word maps it back). Say where the file lives and how it was made (a small script or a test that writes it on request, never at each run).
- S2: say in database.md why the hardware options are hashed as a list and not as the stored text, or hash the exact text like the two other frozen copies: your choice, with the reason.
- The test of the pure function in run_hash_test.dart proves that the hash is sensitive, not that a record is immutable: take CHK-37 out of its title.

FROM THE COPIES REVIEW
- M1: a run in progress cannot be moved to another unit, and a new run cannot take over the rows of another: the key of a run never changes, and no run is inserted under a key that a row of runs, answers, answer_values or recorded_warnings already carries (this closes REPLACE INTO runs and the take-over of rows left behind). Tests in the four modes, with the two probes of the review.
- S1: the frozen copy of the checklist is taken by startRun from the definition, as it takes the altered mark: NewRun no longer carries the text of the definition; a trigger refuses a run whose copy differs from the body of its definition when it starts, and any later change of that copy (default P26 of the plan: "a run in progress finishes on the version it started with"). The copy of the cell-type levels stays given by the caller and open while the run is in progress (decision D23 leaves that to milestones M4 and M5).
- S2, only its first half: a trigger refuses a value about a cell whose position is beyond the number of cells that the run froze. Which rule holds the copies of the cells of one run together is left to milestone M4: do not decide it, and say in database.md that it is open.
- S3: database.md says what the seeding of part b may and may not do with a row that a run points to (the three traps of the review, and the list of the columns that stay open to UPDATE).
- S4: tests that pin what must still be allowed, in the four modes: every column that S3 lists as open; cancelling a run and then deleting the cell, the unit or the definition that it alone pointed to; a cell created for a past date and a value of the run on it.
- R4: the sentence of database.md about when the copy of a cell is checked says what the trigger really does.
- R5: indexes for the lookups of the new triggers (answer_values.cell_id, runs.unit_id, runs.definition_id), with a line in database.md.
- NOT yours now: S2's second half, R1, R3; hash S3.
`

const GEN = COMMON(ROOT + '/.claude/worktrees/wf_4e663f6c-1bd-2', 'worktree-wf_4e663f6c-1bd-2', 'b5ffa93') + `
YOUR TASK: the generator of the checklist files (tools/content/generate.py and its tests, the step of tools/check.sh, test/data/format/draft_sheets_test.dart, docs/step-7/checklist-format.md). In this round you also own lib/data/format/** and assets/format/** for the points below that name them, under decision D25 (the decoder refuses a piece of content only where a check of the sheets refuses it too) and with the tests of the format (one malformed case per message; the round trip; the JSON Schema).
The reviews: ${REV}review-generator.md (called "generator" below) and ${REV}check-generated-files.md (called "files" below; it found no difference between the three generated files and their sheets).

NEW SINCE YOUR FIRST REPORT: the first draft of the cell types sheet exists. It is ${ROOT}/docs/content/cell-types.md, a file of the main checkout that is not committed yet. COPY it into docs/content/ of your worktree and COMMIT it there as it is, in a commit of its own ("the first draft of the cell types sheet, as the main session gave it"), without changing a character: the main session will have the same file at the merge. Your tests then run on three real sheets, and the path "the cell types file exists" of draft_sheets_test.dart is the one that tools/check.sh takes. Keep the other path tested (a test that removes the file in a temporary copy), or remove that path if nothing can reach it any more: your choice, with the reason. If the sheet does not pass "python3 -I -B tools/content/sheet.py check", or the Sidewinder sheet no longer passes with it, stop and report: do not edit a sheet.

FROM THE GENERATOR REVIEW
- M1: a placeholder with a leading zero is refused by the generator with the sheet, the line and the reason; and the grammar of a placeholder is the one of sheet.py (see M4).
- M2: "Limit V<n>: none" with a Hardware sub-line, after a printed limit: the specification says that a limit of a value may have a hardware condition, and the sheets can write it, so the decoder and the JSON Schema accept "hardware" on a limit that says none (D25); a malformed case and a real case for it. For a plain "Limit V<n>: none" with a Hardware sub-line, which gives no entry: say in the specification that the condition is then not carried, in the list of what the format cannot yet say.
- M3: the generator never ends with a traceback. A whole number too long to be read is refused like a decimal too long; and in the folder mode any error of one sheet is reported with the name of the sheet, every other sheet is still tried, and the exit code says that one failed. Tests.
- M4: the generator has no pattern of its own that can disagree with sheet.py. Either the forms with named groups live in sheet.py and are imported (the smallest change of sheet.py, with its tests and tools/content/mutation.py still passing: run mutation.py and report its result), or a test proves for each pattern of generate.py that it reads exactly what the pattern of sheet.py reads, on every line of every fixture and real sheet and on the mutated lines of the mutation script. Then the sentence of the specification and the docstring say what is true.
- S1: two different questions in one formula or in one tolerance: both are carried if the format can carry them, otherwise the generator refuses with the line; never one of the two dropped silently.
- S2: DATA-04. With the cell types file present, the test asserts the type and the unit of each part that a column of the Sidewinder worksheet cites (the millivolts in air and in oxygen), and of each value of the sheet that is decided, a unit "none" included; its name claims only what it asserts; what the draft leaves undecided is printed, as today.
- S3: a test for each refusal that the specification lists and no test covers (the list of the review), and "Formula on a printed column" taken out of the list of what no check of the sheets refuses, since check 33 refuses it.
- S4: the filter of the path without a cell types file drops the four errors that need that file by name, and keeps every other error.
- S5: one sentence in the specification: a real sheet that the generator refuses stops tools/check.sh in the tests of tools/content, before the step that generates.

FROM THE CHECK OF THE GENERATED FILES
- 1: the origins of the Kind line of a general rule are carried into the sources of the rule (today "minimum" of the default of the positive check has its only source, default P30 of the plan, on the sheet and not in the file). Milestone M3 asserts each shipped value against its requirement: every value of the cell types file must carry its origin. Check the same for the other keys of the cell types sheet whose origins are dropped today (Shown, Filled, Holds if it has one): carry them where the format has a place, and list in the specification the ones that are still not carried.
- 2: an open question on a level, a part, a general rule, a cell type or an application text of a draft must reach the file: an optional "questions" list on each (as the model, a list, a section and a row already have), allowed in a draft only; the generator fills it from their Questions lines. The decoder, the encoder, the JSON Schema, the specification (item 15 of what is not carried goes away) and the tests follow.
- 3: one sentence of the specification: a part that holds a linearity is the quotient shown as a percentage, quoting line 749 of docs/content/FORMAT.md, so that the code of milestones M3 and M6 reads it where it reads the format.

After these, generate the three real sheets again and check by a test that the round trip still holds for each.
`

phase('Correct')
const [freeze, generator] = await parallel([
  () => agent(FREEZE, { label: 'implementer: hash and frozen copies, correction round', phase: 'Correct', agentType: 'implementer' }),
  () => agent(GEN, { label: 'implementer: the generator, correction round', phase: 'Correct', agentType: 'implementer' }),
])
return { freeze, generator }
