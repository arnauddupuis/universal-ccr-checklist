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
  name: 'm3-rules-corrections',
  description: 'Milestone M3: one correction round by an implementer back in the worktree of the branch, from the findings of the two reviewers and of the domain-checker, with decision D36 of the main session',
  phases: [
    { title: 'Correct', detail: 'one implementer in the existing worktree, runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m3/'
const SCRATCH = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m3-corrections'

const TASK = `You are called as the implementer of this project, for the CORRECTION ROUND of milestone M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M3).

You are NOT given a new worktree. Work in the existing worktree of the branch: ${ROOT}/.claude/worktrees/wf_ae789bdb-c8d-1 (branch worktree-wf_ae789bdb-c8d-1, last commit 18aaf0f; main is at d5a2d78 and is an ancestor of the branch, so your first check passes there). Three implementers built the milestone there and have finished; you are now the one owner of that branch: docs/step-7/rules.md, lib/rules/**, test/rules/**, lib/data/repositories/run_closer.dart and current_cell_types.dart with their tests, the closing in lib/data/db (code only), lib/startup/application_data.dart, lib/app.dart for one provider, tools/lint/** with the step of tools/check.sh that runs it, docs/step-7/database.md. Run every command from that folder. Run "flutter pub get" first; tools/check.sh regenerates the generated code and the checklist files.

YOUR SCRATCH FOLDER, yours alone: ${SCRATCH} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp or under the session scratchpad, and never write in the main checkout ${ROOT}: every path you write starts with your worktree or with your scratch folder.

The brief of the milestone, with the decisions A to F of the main session: ${ROOT}/tools/workflows/m3-rules.js (a file of the MAIN checkout, read only). Its rules still hold: you commit on that branch only (new commits; never amend, never a merge, never a push); the rules are pure and hold no domain value; SCHEMA VERSION 1 OF THE DATABASE IS CLOSED (no change of lib/data/db/schema.drift, of drift_schemas, of the canonical form of the hash, of the kept file); the checklist file format may only grow; docs/content/** and tools/content/** are not yours; a test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes and never names a requirement of another milestone; tools/check.sh must exit 0 before you report, and "python3 -I tools/gate.py M3" must still print 0 not proven.

Two reviewers and a domain-checker read the commit. Their reports are files of the MAIN checkout, read only: ${REV}review-engine.md ("engine"), ${REV}review-closing-and-gate-2.md ("closing"), ${REV}check-on-real-values.md ("values"). Nobody found a wrong number: the engine agreed with 15,900 cases recomputed apart, and with the linearity of every cell of Arnaud's own confirmed sheets. What they found is around it. The main session has sorted their findings: the list below says which ones you correct, and how where there was a choice. Read each finding whole in its review before you correct it. Where the list and a review disagree, the list wins. Correct nothing that is not in the list.

DECISION D36 OF THE MAIN SESSION (read it in ${ROOT}/docs/step-7/decisions.md; it settles the open points O12 and the abort):
(1) A limit or a step that a sheet has decided only in part is judged WHERE EVERY POSSIBLE ANSWER GIVES THE SAME RESULT, and only there. A bound whose side is decided and whose edge ("the number itself raises") is not: a value strictly beyond the number is a warning whatever the answer; the value exactly on the number is "not judged" with its question. A bound whose side is not decided is "not judged" (the answers differ). A failed step whose tick is not decided: both answers give at least the level of an optional step that failed, so that level is recorded, and what is left (whether it is the higher level) is "not judged" with its question. A level that is not decided is "not judged". No default is ever chosen: say in the specification, for each form of a partly decided limit, what every answer has in common and what is judged from it. The warning that is recorded for a limit whose edge is not decided must say so in the record: look at what the table of recorded warnings can hold as it is (a column that can be empty), and say in rules.md how a reader tells such a row; if the table cannot hold it without a change of the schema, STOP on this point and report: do not change the schema.
(2) An abort is never stopped by the rules. When the judgement of the run fails while a run is aborted (the run cannot be decoded from its own row; the function of the rules throws), the abort still closes the run and records ONE row whose cause is a new word that says that the run could not be judged when it was closed, at the level "warning", with no limit; the record then never reads as "no warning". A failure of the database itself still fails the abort (nothing can be written). A COMPLETION in the same case is refused and leaves the run in progress with nothing written, as today. Add the cause word to the closed list of rules.md; tests for both (the rules throw: the abort is recorded with that one row and its hash verifies; the completion is refused).

FROM THE ENGINE REVIEW
- 1 (it must be corrected): an undecided part of the linearity (its "filled", its formula, what it holds) is never dropped without a word: each gives "not judged" with its question, for each cell that has a reading, as the review says. A row of the table R8 for each case.
- 2: the test that ties the document and the tests compares the expected outputs too, and the rows that really RAN: a row of the document whose expected output or input was changed, a row of a test that is commented out or moved into a list that never runs, must each fail it. Show each with the faults of the review.
- 3: the age of a cell is never skipped without a word: a cell that a value is about and that the input does not hold, a type that is not known, a manufacture date that is not a date: each gives a "not judged" entry with a reason, once per cell.
- 4, with "values" S3 and S4: the duration of a step. The role is the role of the ROW: asked for a role that the row does not have, the function returns no duration (or "not decided"), never the default of another role; a negative or a positive check with no duration in a file without the general rule of its role gives the reason that the specification names. And a duration whose number, unit and kind are decided is returned with them even when only "keep going" is not decided: that one part is marked not decided, with its question. Rows of the table R11 for each.
- 5: a row for each of the four branches that no row holds (the review names the four faults that passed every test): each fault must now fail a row.
- 6, 7, 9, 10: the function that judges a run never throws: make "a question or a reason" something that the types hold; a column that names a part outside its definition gives "not judged", not an exception; an undecided "holds" of a column gives its question, not "units differ"; a level whose cell type is not decided is named as not judged when a cell has no installation date.

FROM THE CLOSING REVIEW
- S1: the test "data drives the warning" also changes the LEVEL, the SIDE and the edge of each level and of each limit of a part in the decoded copy, and expects the judgement to move with each; the fault of the review (a constant level for the linearity) must fail it, and so must a constant side and a constant edge.
- S2: decision D36 (2) above.
- S3: the source test that only the closing repository closes a run cannot be bypassed by a wrapper inside lib/data/db: it excludes only the two files that hold the methods (and generated files), and asserts that no other file of lib/data/db names them. The fault of the review must fail it.
- S4: the lint of gate 2 also reads the public numeric constants of the folders that lib/rules may import and refuses a use, in lib/rules, of one that is not on a short list written in the script with its reason; it has an explicit list of the names of DateTime and Duration that lib/rules may use; and it refuses a string whose content decodes to a number (hexadecimal text, escapes). The faults of the review's table that an honest author could write (the product of two constants of DateTime; the index of an enum) must fail tools/check.sh; say which of the unlikely ones still pass.
- R1: the test of the closing compares the recorded rows with the output of the function of the rules DIRECTLY, field by field, through a mapping written in the test (not the one that wrote the rows), on a run that raises every cause and every form of limit, with an edited level; the review describes the fixture.
- R4, R5: two sentences of rules.md say more than the code does (an edited level loses its trailing zeros; minutes are converted for a Duration): make them true.
- R6: what milestone M4 needs to judge the age of the cells on the home screen exists and is documented: the mapping from a cell of the database to a cell of the rules is one public function, used by the closing too; the data of the rules outside a run is provided to the widget tree beside the application data; one sentence of rules.md says what M4 calls.

FROM THE CHECK ON REAL VALUES
- S1 and S2 are decision D36 (1): after it, on the REAL generated Sidewinder file, a failed step whose tick is undecided records a warning; and its battery limit, whose side AND edge the draft sheet leaves undecided in one word, stays "not judged" (the answers differ): say so in rules.md, "What the draft sheet leaves undecided", as a point for the main session and the sheet (the sheet must be able to decide the side alone).
- R2: write in rules.md, where milestone M6 will read it, that the column computed_linearity_pct of docs/step-2/scans-reference-readings.json is rounded while the application cuts (six cells differ by one hundredth), so no test may take that column as the expected output of the engine: the readings are the reference, not that column.
- The open points of rules.md: O13 is settled ("then a warning (orange) at the limit", answer A16 d); O8 is decided by REQUIREMENTS.md for the shipped file ("the age limit and the 75% linearity limit always apply"); O6 and O9 are engineering: write each as decided, with its sentence, and leave as open only what is really a question of diving for Arnaud (O7; O10 for the solid state sensor; O3 and O5 with what the code does meanwhile). Then list, at the end of your report, the questions for Arnaud exactly as they should be put to him, each with the sentence of his that it rests on and nothing more than his words.

For each finding you correct, a test that fails without the correction; say in your report how you know (the fault of the review, made in a copy in your scratch folder, and what the test printed). A reviewer will run the first reviewers' probes again on your last commit.

Final report: tools/check.sh (last lines, exit code); "python3 -I tools/gate.py M3"; the commits; git status --short of your worktree; one line per finding of the list (corrected: the commit and the test; or not corrected: why); what you stopped on, if anything; "Decisions taken"; the API changes that milestones M4, M5 and M6 must follow; "Questions for Arnaud".`

phase('Correct')
const result = await agent(TASK, { label: 'implementer: M3, the correction round', phase: 'Correct', agentType: 'implementer' })
return { result }
