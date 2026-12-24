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
  name: 'm2-data-layer-wave-1-correction-review-2',
  description: 'Milestone M2, first wave: one reviewer per branch reads the small second correction round and runs the probes of the two blockers again',
  phases: [
    { title: 'Review the second corrections', detail: 'one reviewer on the database branch, one on the checklist file format branch' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-1/'

const COMMON = (commit, before, checkout, branch) => `You are called as the reviewer of this project.

Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2). You review the SECOND, SMALL correction round of one task of its first wave, before the main session merges the branch. The gate of M2 is not expected to be met by this wave: do not report what belongs to the second wave.

Commit to review: ${commit} (branch ${branch}). The last review read ${before}; what you review is "GIT_OPTIONAL_LOCKS=0 git diff ${before} ${commit}", a small diff: read it whole. Your checkout, a detached checkout of ${commit} made for you alone: ${checkout}. Run tools/check.sh in it once (it regenerates generated files, which git ignores); report its last lines, its exit code, and git status --short before and after.

Read, in the MAIN checkout (read only, never write there): the review that found the blocker and the author's report of this round, both named below, the brief of this round (${ROOT}/tools/workflows/m2-data-layer-wave-1-corrections-2.js), and ${REV}README.md, which says where every other finding went: a finding kept there for the second wave or for a later milestone is NOT a finding of yours.

YOUR JOB:
1. For each point of the brief of this round: closed or not closed. Closed means that the probe or the mutation of the last reviewer, run again on ${commit}, is now caught. The last reviewer's probes are in the folder named below: copy what you need into a NEW folder of your own under /tmp/claude-1000/, never write in that folder nor in the checkout. Do not trust the author's "done".
2. Read the diff for a NEW defect: something broken by the correction, a test weakened or removed without a reason, a domain value in the code, a change outside what the brief allowed.
3. One line of verdict: merge, or correct first, with the one thing to correct.

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20 of docs/step-7/decisions.md): an engineering point is a finding with the correction you recommend, never a question for him. Keep your report short: one table for the points, then only the findings that are not closed or new, each as "blocks the merge" or "does not block the merge" with where it should go.
`

const DB = COMMON('22d05e2', 'f3c5f8d', ROOT + '/.claude/worktrees/review-m2w1d-db', 'worktree-wf_99638254-8b2-1') + `
THE TASK: the database. The review that found the blocker: ${REV}correction-review-database.md (B1, and L1, L2, L5, L6). The author's report: ${REV}correction-2-report-database.md. The last reviewer's probes and mutations: /tmp/claude-1000/rc-m2w1c-db (mut/ holds the mutation scripts, among them no_transaction and cancel_no_tx; copy/ is a copy of the OLD commit: make your own copy of the new one).

Look hardest at:
- B1: with the transaction of lib/data/db/schema_upgrade.dart replaced by a plain call, do the tests of test/data/migration_test.dart now fail? With the check of violated foreign keys removed? With an error in the middle, is every table, every trigger and the view as before, and foreign keys on again?
- L6: cell_types_json is now NOT NULL from the start of a run. Run the SQL attacks a1 to a5 again on a file built from the new schema.drift (build.py), in the four modes: no row of a closed run may change, and a closed run can still not lose that column. Is the kept schema file drift_schemas/app_database/drift_schema_v1.json the schema of schema.drift (tools/check.sh compares them)? The author replaced a test that asserted the old dead end by a test that names CHK-33: does that test quote the sentence of REQUIREMENTS.md exactly, and does it claim only what it proves?
- The author says the last review was wrong on one fact: drift's alterTable keeps the views on its normal path and drops them only in a fallback. Read drift 2.35.4 lib/src/runtime/query_builder/migration.dart in the pub cache and say who is right; database.md must say what the code does.
`

const FORMAT = COMMON('16739cf', '12942cc', ROOT + '/.claude/worktrees/review-m2w1d-fmt', 'worktree-wf_99638254-8b2-2') + `
THE TASK: the checklist file format. The review that found the blocker: ${REV}correction-review-format.md (B1, and the points 1, 4, 5, 6 that do not block). The author's report: ${REV}correction-2-report-format.md. The last reviewer's probes: /tmp/claude-1000/review-m2w1c-fmt-probe (mine.dart and po2.dart are the probes of B1; fx/ holds a copy of the sheet fixtures; fuzz2.dart and insert.dart are the fuzzers; schema_diff.py and schema_ins.py use Python's jsonschema). Run a Dart probe with "dart --packages=<your checkout>/.dart_tool/package_config.json run <file>" after "flutter pub get" in your checkout.

Look hardest at:
- B1: run mine.dart and po2.dart again: the rules of tools/content/tests/fixtures/sample-unit.md (line 88; lines 227 to 233) and a tolerance on two columns that hold a number with no unit must now decode. Is there any refusal left, for a rule between two answers, that check 30 of docs/content/FORMAT.md (or tools/content/sheet.py) does not back? A limit in another unit than its value stays refused on purpose.
- The author found one more refusal that no check of the sheets backs and left it in place: "shown" on a part filled by the diver (diverPartComputed). It is listed in the specification under "Refused by the decoder and by no check of the sheets". Say whether a REAL sheet needs it: look at docs/content/sidewinder.md and at the sample cell types sheet tools/content/tests/fixtures/cell-types.md, not only at the invented fixture sample-unit.md. If a real sheet needs it, it blocks the merge; if only the invented fixture does, it goes to the list of the main session (FORMAT.md and the format must agree before the generator exists).
- The constructors now throw on more cases (LoadedModelFile with a sheet and an origin that is not shipped; a text with no entry; a default language outside the format; a text without the default language; a question named twice). Run both fuzzers again, whole: nothing may throw out of the decoder (a constructor that throws inside the decoder instead of an error in the list is a new defect), every accepted file round-trips, and no accepted file is refused by the real JSON Schema validator.
- The test that no number of a sheet is in lib/data/format: does it now read Rule lines and a leading point, and does it still pass for the right reason?
`

phase('Review the second corrections')
const [db, format] = await parallel([
  () => agent(DB, { label: 'reviewer: database, second correction round', phase: 'Review the second corrections', agentType: 'reviewer' }),
  () => agent(FORMAT, { label: 'reviewer: checklist file format, second correction round', phase: 'Review the second corrections', agentType: 'reviewer' }),
])
return { db, format }
