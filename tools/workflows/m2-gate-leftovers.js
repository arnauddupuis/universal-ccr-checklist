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
  name: 'm2-gate-leftovers',
  description: 'Milestone M2: one last small task before its gate, six points of the last two reviews, none of which touches the schema',
  phases: [
    { title: 'Correct', detail: 'one implementer in its own worktree, runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-2b/'
const SCRATCH = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/m2-gate-leftovers'

const TASK = `You are called as the implementer of this project, in your own git worktree.

Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones"; its gate is the row M2 of docs/step-7/gates.md). All its code is merged on main. This is ONE LAST SMALL TASK before its gate: six points left by the last two reviews. Keep the change small.

Read first, beside what your instructions list: docs/HANDOFF.md, the section on milestone M2; docs/step-7/decisions.md, D20 and D29 to D33; the two reviews that the points come from, in your worktree: docs/step-7/reviews/m2-wave-2b/correction-2-review-seeding-and-start-up.md (points 1, 2, 4, 5, 7 of its "Findings: none blocks the merge") and docs/step-7/reviews/m2-wave-2b/correction-2-review-generator.md (point 2). Read each point whole: it gives the evidence, the probe and the correction recommended.

Rules that your instructions may not hold yet:
- A new worktree has no packages, no generated code and no generated checklist files: run "flutter pub get", then tools/check.sh once (it generates everything).
- YOUR SCRATCH FOLDER, yours alone: ${SCRATCH} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp or under the session scratchpad, and never write in the main checkout ${ROOT}: every path you write starts with your worktree or with your scratch folder.
- You may commit on the branch of your worktree (new commits; never amend, never a merge, never a push; nothing on main).
- SCHEMA VERSION 1 IS CLOSED (decision D30). Do not change lib/data/db/schema.drift, drift_schemas/**, lib/data/db/run_hash.dart's form, nor the kept file test/data/db/kept/closed_runs_v1.sqlite. tools/check.sh fails if the schema changes. If a point seems to need such a change, do not make it: report it.
- No domain value in the code. Arnaud has asked for fewer questions (decision D20): an engineering point is yours to decide and to list under "Decisions taken".
- For each point, a test that fails without the correction; say in your report how you know (the fault made in a copy in your scratch folder, and what the test printed).
- tools/check.sh must exit 0 in your worktree before you report.

Files you own: lib/data/db/open_local_database.dart and its tests, the tests of test/data/seeding, docs/step-7/database.md, docs/step-7/checklist-format.md (one line). Nothing else.

THE SIX POINTS
1. (seeding and start-up review, point 1) The check of the file on a read-only connection makes SQLite create a -shm and an empty -wal beside a file in WAL mode, and the code deletes them afterwards when they were not there before. Delete them ONLY when the file is refused: when the file is accepted, leave them, since the connection of the application opens next and SQLite removes them when it closes. A second connection that opened the file in between can then never lose the name of its -wal. Adapt the tests that expected the deletion after an accepted file; add a test that an accepted file opened by the application afterwards holds every committed row, and that after the application closes it no helper file is left that was not there before. The reviewer's probe is described in the review (a second connection that opens the file between the snapshot and the delete).
2. (point 2) The fallback for a file that the read-only connection cannot read. For a hot journal the fallback stays (the review proved it: the file is rolled back by SQLite, then checked on the connection of the application before anything of ours is written). For a -wal whose index cannot be rebuilt (SQLITE_READONLY_RECOVERY) no test reaches the fallback, and on that path a refused file would be written when the connection closes: either write a test that reaches it and proves that a file that must be refused is refused with its -wal unchanged, or take that code out of the fallback so that it becomes a failure of the database (the failure screen; the file untouched). Your choice, with the reason; in both cases a test.
3. (point 4) The documentation of DatabaseFileRefusedException says that the file is left byte for byte as it was: say what is true (a hot journal is rolled back by SQLite first; database.md already says so).
4. (point 5) A test in test/data/seeding/run_starter_test.dart: an edit of a level made for one cell type, and one made for "all", then the level shipped with its cell type undecided: the edit is left aside and the run takes the shipped level. The reviewer's fault ("undecided matches any scope") must fail it.
5. (point 7) One word of docs/step-7/database.md, "Adding a schema version": the kept file holds no LIST whose kind is undecided (the table of the cell types has no kind column): correct the sentence.
6. (generator review, point 2) docs/step-7/checklist-format.md gives "R0" as an example of an identifier that the generator refuses: the checker of the sheets already refuses a bare zero, so that example is never reached: give "Q01" and "LV04" only.

Final report: tools/check.sh (last lines, exit code); your worktree, branch, commits; git status --short of your worktree and of the main checkout; one line per point; "Decisions taken"; "Questions for Arnaud" or "none".`

phase('Correct')
const result = await agent(TASK, { label: 'implementer: the last small task before the gate of M2', phase: 'Correct', agentType: 'implementer', isolation: 'worktree' })
return { result }
