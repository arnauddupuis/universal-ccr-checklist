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
  name: 'm2-data-layer-wave-2b-corrections-2',
  description: 'Milestone M2, second wave, part b: the second, small correction round on both branches, from the reviewers of the corrections; no change of the schema',
  phases: [
    { title: 'Correct', detail: 'two implementers, each in the existing worktree of its branch, each runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-2b/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/'

const COMMON = (worktree, branch, last, scratch, review) => `You are called as the implementer of this project, for a SECOND, SMALL correction round of part b of the second wave of milestone M2 ("Data layer"; docs/step-7/gates.md, row M2).

You are NOT given a new worktree. Work in the existing worktree of the branch: ${worktree} (branch ${branch}, last commit ${last}; main is at d012ff8 and is an ancestor of the branch, so your first check passes there). Run every command from that folder. Run "flutter pub get" first; tools/check.sh regenerates the generated code and the checklist files.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp or under the session scratchpad, and never write in the main checkout ${ROOT}: every path you write starts with your worktree or with your scratch folder.

The rules of the part still hold (${ROOT}/tools/workflows/m2-data-layer-wave-2b.js, read only): you commit on that branch only (new commits; never amend, never a merge, never a push); no domain value in the code; tools/check.sh must exit 0 before you report; a test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes, and never names a requirement of another milestone.

A reviewer ran the first reviewers' probes again on ${last}. Its report is a file of the MAIN checkout, read only: ${review}. Every finding of the first round is closed. The list below says exactly what is left to do; where it and the review disagree, the list wins. Do nothing that is not in the list. Keep the change small.

Arnaud, the domain expert, has asked for fewer questions (decision D20): an engineering point is yours to decide and to list under "Decisions taken"; only a diving question that no file answers goes under "Questions for Arnaud".

For each point, a test that fails without the correction; say in your report how you know (the fault of the review, made in a copy in your scratch folder, and what the test printed).

Final report: tools/check.sh (last lines, exit code); the commits; git status --short of your worktree and of the main checkout; one line per point of the list; "Decisions taken"; "Questions for Arnaud" or "none".
`

const SEED = COMMON(ROOT + '/.claude/worktrees/wf_de724a02-3f9-1', 'worktree-wf_de724a02-3f9-1', 'faa7d78', SP + 'wave2b-seeding-corrections-2', REV + 'correction-review-database-and-seeding.md') + `
YOUR TASK: the branch of the database, the seeding, the start-up and the home screen. A second review of the same commit, for the start-up, is ${REV}correction-review-start-up.md: read it too.

NO CHANGE OF THE SCHEMA IN THIS ROUND. Schema version 1, the canonical form of the hash and the kept file test/data/db/kept/closed_runs_v1.sqlite stay byte for byte what they are at faa7d78: both reviewers found them sound, and they are closed. If a point below seems to need a change of lib/data/db/schema.drift or of the kept file, do not make it: report it.

From the review of the database and the seeding:
- B1: editLevel refuses a limit that the checklist file format cannot write (a sign, a scale or a length beyond the format), by the same rule as the format, before anything is stored; and the function that builds the frozen copies reports every failure of its own encoding as the typed error it documents, never as a raw ArgumentError. Tests of the two cases of the review.
- B2: an edit of a level belongs to the place it was made for. The seeding leaves the place of an edited row (what it applies to, the cell type, the quantity) as it was when the user edited it; the edit is applied to the frozen copies of a new run only while that place AND the form are those of the level as shipped; otherwise the edit is kept in its row and left aside, and the run takes the shipped level. seeding.md says so. Tests: the cases of the review (a level edited in millivolts in air, then shipped for millivolts in oxygen; then for another cell type; then for all), and back: when the shipped level returns to the place of the edit, the edit applies again.
- B3: the two tests that name CHK-37 without proving that the database refuses a change: take the number out of the first (test/data/db/retired_rows_test.dart), and make the second (test/data/db/applied_limit_and_names_test.dart) assert, before any trigger is dropped, that an update of the tolerance of a warning of an aborted run is refused.
- R-a: an empty text given for the diver's name, the location or the buddy is stored as "nothing" (NULL) by the layer, so that a screen that clears a field never meets a refusal; the documentation of the interface says so; a test of each of the three.
- R-c: one sentence in database.md, "Adding a schema version": which shapes the kept file does not hold (the review lists them), so that the migration test of a version 2 that touches those tables builds such rows itself.

From the review of the start-up:
- A: the check of the file really writes nothing. Run it on a connection opened read-only, before the connection of the application opens the file, and handle the file that does not exist yet; a file that is refused then keeps its -wal file as it was. Tests with an unreplayed -wal beside a refused file (the two probes of the review), with the bytes of the file and of its -wal compared before and after. If a read-only connection cannot do all of the check, say what it cannot do and make the sentences of the code and of database.md say what is true.
- B: a test that the application's own good file is accepted at the next start after a tool ran ANALYZE, PRAGMA optimize and VACUUM on it. The fault of the review (a filter that no longer leaves out the statistics tables of SQLite) must fail it.
- C: the description of the failure text in the translation files says what the sentence means (the diver's units and records are not deleted), and that the text is a draft for the sheet of the application's texts.
- D: the test on the real shipped content expects one notice for each model that is a draft, not at least one notice.
`

const GEN = COMMON(ROOT + '/.claude/worktrees/wf_de724a02-3f9-2', 'worktree-wf_de724a02-3f9-2', 'a8208a4', SP + 'wave2b-generator-corrections-2', REV + 'correction-review-generator.md') + `
YOUR TASK: the branch of the generator (tools/content/generate.py and its tests, docs/step-7/checklist-format.md). tools/content/sheet.py, docs/content/** and lib/data/format/** are NOT yours in this round: the decoder and the JSON Schema stay as they are.

- 1, decided by the main session as the reviewer recommends: the checklist file format has ONE spelling for an identifier, without a zero in front, and it stays so. The generator refuses every identifier of a block and every reference to one that a sheet writes with a zero in front, for every code (Q, L, S, R, V, O, B, W, C, M, N, CT, LV, WD, WP, GR, TX), with the sheet, the line and the reason, as it already refuses a placeholder written {V7.02}. The test of the last round that asserts that "Q01" is written becomes a test of the refusal (for a question and for at least one other code, in a marker, in a Questions line and as the identifier of a block); the sentence of checklist-format.md that says that a file names both "Q1" and "Q01" is replaced by a line in the list of what the generator refuses and no check of the sheets does. Prove by a test that no sheet accepted by the generator can now give an identifier that the decoder refuses for its spelling: generate the fixtures with each kind of identifier rewritten with a zero in front, one kind at a time, and expect the refusal each time.
- 2: the test that ties each real sheet to its generated file (tools/content/tests/test_real_sheet_numbers.py) also compares what a level judges: its Cell type (an identifier, "all", or an undecided marker) and its Quantity; the role that a general rule is the default for; and the Kind of a cell type. The four faults of the review (a level of millivolts in air written as millivolts in oxygen; an age from the installation written as from the manufacture; the cell type of a level changed; a level written for all) must each fail it, and so must a galvanic cell type written as solid state and a default written for the other role: show each. Add Shown to the plain count of its fail-closed check.
`

phase('Correct')
const [seeding, generator] = await parallel([
  () => agent(SEED, { label: 'implementer: database, seeding and start-up, second correction round', phase: 'Correct', agentType: 'implementer' }),
  () => agent(GEN, { label: 'implementer: generator, second correction round', phase: 'Correct', agentType: 'implementer' }),
])
return { seeding, generator }
