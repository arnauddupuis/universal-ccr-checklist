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
  name: 'm2-data-layer-wave-1-corrections-2',
  description: 'Milestone M2, first wave: the second, small correction round, one blocker per branch found by the reviewers of the corrections',
  phases: [
    { title: 'Correct', detail: 'two implementers, each back in its own worktree, each runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-1/'

const COMMON = (worktree, branch, last, review) => `You are called as the implementer of this project, for a SECOND, SMALL correction round of a task of milestone M2, first wave ("Data layer"; docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2).

You are NOT given a new worktree. Work in the existing worktree of that task: ${worktree} (branch ${branch}, last commit ${last}; main is at 411b95f and is an ancestor of the branch, so your first check passes there). Run every command from that folder. Run "flutter pub get" first; tools/check.sh regenerates the generated files.

The rules of the first brief still hold (tools/workflows/m2-data-layer-wave-1.js in that worktree): you commit on that branch only (new commits, never amend, never a merge, never a push); no domain value in the code; tools/check.sh must exit 0 before you report; a test that proves a requirement names it beside the sentence of REQUIREMENTS.md it quotes.

A reviewer ran the first reviewers' probes again on ${last}. Its report is a file of the MAIN checkout, which you read and never write: ${review}. Every finding of the first round is closed; one finding blocks the merge, and a few small ones are folded into this round. The list below says exactly what to do; where it and the review disagree, the list wins. Do nothing that is not in the list: the other points of the review are kept for the second wave. Keep the change small.

Arnaud, the domain expert, has asked for fewer questions (decision D20). An engineering point is yours to decide and to list under "Decisions taken". Only a diving question that no file answers goes under "Questions for Arnaud".

For each point, say in your report how you know that its test fails without the correction (the mutation of the review, run in a copy outside the worktree, and its output).

Final report: tools/check.sh (last lines, exit code); the commits; git status --short; one line per point of the list; "Decisions taken"; "Questions for Arnaud" or "none".
`

const DB = COMMON(ROOT + '/.claude/worktrees/wf_99638254-8b2-1', 'worktree-wf_99638254-8b2-1', 'f3c5f8d', REV + 'correction-review-database.md') + `
YOUR TASK: the database.

1. B1, the blocker (tests only; the code is right): the rollback of a failed migration is not proven. In test/data/migration_test.dart: the snapshot holds EVERY table of the file, not only the run tables; the test "a migration that leaves a row pointing to nothing is rolled back" also asserts that PRAGMA foreign_key_check is empty after the failure and that nothing of any table changed; add a case where a step throws in the middle, after rebuildTable, and assert that the view and every trigger are still there, that every row is unchanged and that foreign keys are on again. The mutation of the review (the transaction of schema_upgrade.dart replaced by a plain call) must then fail these tests: show it.
2. L6, a dead end of the interface, decided by the main session: the frozen copy of the cell-type levels is taken when a run STARTS, as the frozen copy of the definition is (default P26 of the plan: "a run in progress finishes on the version it started with"). So cell_types_json is NOT NULL on every run, NewRun.cellTypesJson is required, and the CHECK that tied it to the status of the run goes or becomes the plain NOT NULL (the schema is still version 1: dump it again). A run can then always be completed or aborted (REQUIREMENTS.md: "The diver can abort at any moment"): a test starts a run and aborts it at once. Update database.md and its decision 4.
3. L1: the test that finds who uses schema_upgrade.dart resolves each import as databaseImportsOutside does (a package URI and a double-quoted import are found), and allows app_database.dart only.
4. L2: prove that cancelRun is one transaction: make the last of its deletes fail (the review says how) and assert that the answers, the values and the warnings of the run are still there. The mutation "cancelRun without the transaction" must fail it.
5. L5, one sentence: database.md gives for the drop of the view a reason that comes from raw SQL and not from drift; say what drift's alterTable really does (the review names the lines) and why the procedure still drops the view itself, or remove that step if it does nothing; and say that the migration test of the first real schema change must change the text of a trigger before migrating, since today's test cannot see a trigger that is not recreated.

NOT yours now: L3, L4, L7.
`

const FORMAT = COMMON(ROOT + '/.claude/worktrees/wf_99638254-8b2-2', 'worktree-wf_99638254-8b2-2', '12942cc', REV + 'correction-review-format.md') + `
YOUR TASK: the checklist file format.

1. B1, the blocker: the decoder refuses rules that a sheet accepted by "python3 -I -B tools/content/sheet.py check" can say (the fixture tools/content/tests/fixtures/sample-unit.md, line 88 and lines 227 to 233; and the real FX CCR "PO2" table, whose columns hold a number with no unit and whose tolerance is printed "+/- 0.05"). The main session's brief listed the worksheet rules without condition: that was its mistake, and THE RULE of the first correction round wins. So, for a RULE BETWEEN TWO ANSWERS, of a row and of a worksheet alike: remove every refusal that no check of the sheets backs, which is the four refusals of worksheet rules added in the last round (two columns of different units, the unit of a tolerance against the columns, a column compared with itself, a column of printed text) and the older refusals of a row rule on units (two values of different units, the unit of a tolerance against the value). Each becomes a case of "Accepted today, to decide" in the specification and of the test group of that name, with its message identifier and its malformed case removed. What stays refused for a rule is only what check 30 of FORMAT.md refuses, and what makes a file impossible to read back.
   A LIMIT in another unit than its value stays refused: the first brief asked for it by name. It stays in the list "Refused by the decoder and by no check of the sheets" of the specification, alone there if nothing else is left; the main session adds the same check to the sheets before the generator exists. Check that the fixture sample-unit.md, written in the format (you may add it by hand to the real cases test, with its invented values), now decodes.
   Then prove it: a test that takes every rule line of tools/content/tests/fixtures/sample-unit.md and of docs/content/sidewinder.md (read the files in the test, as the test of the numbers does) is more than this round needs; but add to real_cases_test.dart the two rules of the fixture that were refused (line 88; lines 227 to 233) and a tolerance on two columns that hold a number with no unit, each decoded without error.
2. Folded in, non-blocking 1 of the review: the constructor of LoadedModelFile throws an ArgumentError when the origin is not shipped and the file holds a sheet, so that nothing but a file read as shipped can ever say "sealed". A test.
3. Non-blocking 4: the classes refuse what the decoder refuses and the encoder would still write: a LocalizedText with no entry, a text without the default language of its file where a class can know it, a default language that is not a language of the format, a question named twice. Where a class cannot know it (the default language belongs to the file), the specification's sentence on the round trip names the case. Tests.
4. Non-blocking 5: the test that no number of a sheet is in lib/data/format also reads the Rule lines, and reads a number written with a leading point (".18") as "0.18" too.
5. Non-blocking 6: the reason given for the bound of 40 characters is wrong (the review gives the counter-example): correct the sentence in format_values.dart and in the specification. The bound itself stays.

NOT yours now: non-blocking 2, 3, 7 (beyond what point 1 removes) and 8.
`

phase('Correct')
const [db, format] = await parallel([
  () => agent(DB, { label: 'implementer: database, second correction round', phase: 'Correct', agentType: 'implementer' }),
  () => agent(FORMAT, { label: 'implementer: checklist file format, second correction round', phase: 'Correct', agentType: 'implementer' }),
])
return { db, format }
