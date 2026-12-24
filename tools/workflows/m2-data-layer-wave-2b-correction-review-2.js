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
  name: 'm2-data-layer-wave-2b-correction-review-2',
  description: 'Milestone M2, second wave, part b: one reviewer per branch reads the second, small correction round and runs the probes of its points again, before the merge',
  phases: [
    { title: 'Review the second corrections', detail: 'one reviewer on the seeding and start-up branch, one on the generator branch' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-2b/'

const COMMON = (commit, before, checkout, branch, scratch) => `You are called as the reviewer of this project.

Milestone: M2, "Data layer" (docs/step-7/gates.md, row M2). You review the SECOND, SMALL correction round of part b of its second wave, before the main session merges the branch.

Commit to review: ${commit} (branch ${branch}). The last review read ${before}; what you review is "GIT_OPTIONAL_LOCKS=0 git diff ${before} ${commit}", a small diff: read it whole. Your checkout, a detached checkout of ${commit} made for you alone: ${checkout}. Run tools/check.sh in it once, first (it gets the packages and regenerates the files that git ignores); report its last lines, its exit code, and git status --short before and after.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/ (the folders of the earlier reviewers are kept, read only), nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout.

Read, in the MAIN checkout (read only): ${REV}README.md (its section "The correction round, its review, and the second small round" says what this round holds; a finding kept for later is NOT a finding of yours), the reviews and the author's report named below, and the brief of this round (${ROOT}/tools/workflows/m2-data-layer-wave-2b-corrections-2.js).

YOUR JOB:
1. For each point of the brief of this round: closed or not closed. Closed means that the probe or the fault of the last reviewer, run again on ${commit}, is now caught, and that a test of the repository fails when the fault comes back (make it in a copy in your scratch folder). Do not trust the author's "done".
2. Read the diff for a NEW defect: something broken by the correction, a refusal that goes too far, a test weakened or removed without a reason, a domain value in the code, a change outside what the brief allowed.
3. One line of verdict: merge, or correct first, with the one thing to correct.

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20 of docs/step-7/decisions.md): an engineering point is a finding with the correction you recommend, never a question for him. Keep your report short: one table for the points, then only the findings that are not closed or new, each as "blocks the merge" or "does not block the merge" with where it should go.
`

const DB = COMMON('3f65ada', 'faa7d78', WT + 'review-m2w2bd-db', 'worktree-wf_de724a02-3f9-1', '/tmp/claude-1000/rd-m2w2b-db') + `
THE TASK: the database, the seeding, the start-up and the home screen. The reviews of the last round: ${REV}correction-review-database-and-seeding.md (B1, B2, B3, R-a, R-c) and ${REV}correction-review-start-up.md (A, B, C, D). The author's report: ${REV}correction-2-report-seeding-and-start-up.md. The probes of the last reviewers: /tmp/claude-1000/rc-m2w2b-db and /tmp/claude-1000/rc-m2w2b-start.

FIRST, the thing that must not have moved: schema version 1, the canonical form of the hash and the kept file are closed. Confirm that "GIT_OPTIONAL_LOCKS=0 git diff faa7d78 3f65ada -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart" is empty or changes no field, and that the pinned hash of test/data/db/run_hash_test.dart is unchanged.

Look hardest at point A, because it deletes files beside a diver's database: the check of the file now runs on a read-only connection before the application opens the file, and "SQLite creates a -shm and an empty -wal to read a WAL file. They are deleted after the check when they were not there before." Read lib/data/db/open_local_database.dart line by line. Can that code ever delete a -wal or a -shm that holds or protects data: a -wal that existed before the check (of any size); a -wal that was created by the check but that another connection wrote to in between; a file whose name only looks like it; a symbolic link? Try each on files of your own: a good file of ours closed cleanly, with an unreplayed -wal (rows committed but not checkpointed: after the application opens it, are those rows there?), with a -wal and no -shm, with a hot rollback journal, an empty file, no file, a file refused for each kind of refusal. In every case compare the rows of the database and the set of files before and after, and say what was deleted. A committed row lost, or a file of data deleted, blocks the merge. What happens when the check cannot open the file read-only (the author says a hot journal and a -wal whose index cannot be rebuilt fall back to the check on the connection of the application): is a file that must be refused still refused there before anything is written to its schema or its rows?
Then: point B (the application's own file after ANALYZE, PRAGMA optimize and VACUUM: accepted; run the last reviewer's fault F6); B2 (an edit of a level stays at the place it was made for: the cases of the last review, and back again; and the author's own note: once the shipped level moves, the edited row stays at the old place and the table has one row per level key, so what does the read of the levels that apply now return for that key, and what does a new run freeze: the shipped level, as the brief asks?); B1 (the negative number and the over-long number, refused before anything is stored, with an error that never holds the number); B3; R-a (an emptied diver's name, location or buddy is stored as NULL by the layer); D (one notice per draft model: make a second draft model in a copy, as the author did).
`

const GEN = COMMON('822c74b', 'a8208a4', WT + 'review-m2w2bd-gen', 'worktree-wf_de724a02-3f9-2', '/tmp/claude-1000/rd-m2w2b-gen') + `
THE TASK: the generator branch. The review of the last round: ${REV}correction-review-generator.md (its two blockers). The author's report: ${REV}correction-2-report-generator.md. The probes of the last reviewer: /tmp/claude-1000/rc-m2w2b-gen (probes/, faults/, faults2/, faults3/, repo/ with the Dart probe test/zz/q01_probe_test.dart).

1. An identifier written with a zero in front is refused by the generator for every code. (a) The three REAL sheets of docs/content must still generate, byte for byte the files of main (d012ff8, generated in a copy): a refusal of a real sheet blocks the merge. (b) The new scan reads lines of a sheet with patterns of its own, outside sheet.py (decision D29 says that the patterns that read a line of a sheet live in sheet.py only): read zero_identifiers() and say what it scans and how; can it refuse a line of a sheet that writes no identifier at all with a zero in front (a number such as "0.5", "007" in Cells allowed, a duration "05", a date, a page "PDF page 04", a text that holds "R01" inside quotes, a printed limit "(V07)", the line Last numbers, a version)? Try each on a copy of a fixture: a false refusal of a legitimate sheet blocks the merge, since the next unit sheets will hold such lines. (c) The other way: rewrite each kind of identifier with a zero in front in each fixture and in each real sheet, one line at a time, in every place where the generator carries an identifier into the file, and decode the file when the generator does not refuse: any file that the Dart decoder refuses for the spelling of an identifier is a hole. (d) The author refuses a bare zero ("R0") too and says that no test pins it: does "sheet.py check" accept such a sheet at all?
2. The test that ties each real sheet to its file now compares what a level judges, the kind of a cell type and the role of a default. Run the six faults of the author's report again in copies of the generator (each must fail the test), then the 79 one-line faults of the last review (faults/ and faults2/: still all caught?). Is the reader of the test still independent of generate.py and sheet.py (no import of a pattern or a table)? Does the test hold any number of a sheet (it must not pin today's values)? The count for the application texts went from 0 to 19 lines read because Shown is now counted: are those lines compared with anything, and should they be (the Shown line of a text is not carried into the file: the specification says so)?
3. "python3 -I tools/content/mutation.py": its counts and its exit code (capture the exit code itself, not that of a pipe).
`

phase('Review the second corrections')
const [database, generator] = await parallel([
  () => agent(DB, { label: 'reviewer: seeding and start-up, second correction round', phase: 'Review the second corrections', agentType: 'reviewer' }),
  () => agent(GEN, { label: 'reviewer: generator, second correction round', phase: 'Review the second corrections', agentType: 'reviewer' }),
])
return { database, generator }
