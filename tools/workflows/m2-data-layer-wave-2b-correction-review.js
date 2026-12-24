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
  name: 'm2-data-layer-wave-2b-correction-review',
  description: 'Milestone M2, second wave, part b: three reviewers read the correction round and run the first reviewers\' probes again on the corrected commits, before schema version 1 is closed by the merge',
  phases: [
    { title: 'Review the corrections', detail: 'two reviewers on the seeding and start-up branch, one on the generator branch' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-2b/'

const COMMON = (commit, before, checkout, branch, scratch) => `You are called as the reviewer of this project.

Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2). You review the CORRECTION ROUND of part b of its second wave, the last part before its gate, before the main session merges the branch.

Commit to review: ${commit} (branch ${branch}). The first reviewers read ${before}; the correction is "GIT_OPTIONAL_LOCKS=0 git diff ${before} ${commit}": read it whole. Your checkout, a detached checkout of ${commit} made for you alone: ${checkout}. Run tools/check.sh in it once, first (it gets the packages and regenerates the files that git ignores); report its last lines, its exit code, and git status --short before and after.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/ (the folders of the first reviewers are kept, read only, for their probes), nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout.

Read, in the MAIN checkout (read only): ${REV}README.md (what the main session did with each finding: what was sent to this correction round, what is kept for later; a finding kept for later is NOT a finding of yours), the first reviews and the author's correction report, named below, the brief of the correction round (${ROOT}/tools/workflows/m2-data-layer-wave-2b-corrections.js), and decisions D30 and D31 of ${ROOT}/docs/step-7/decisions.md.

YOUR JOB, in this order:
1. For EVERY finding of your lens that was sent to the correction round: closed, not closed, or closed with a new defect. Closed means that the probe of the first reviewer, run again on ${commit}, no longer breaks the code, and a test of the repository would catch the fault if it came back (make the fault in a copy in your scratch folder and run the test). Copy the probes you need from the folders named below and adapt them to the changed API (the correction report lists the changes, and its "Notes" say which probes must now open the layer before they damage a file). Do not trust the author's "corrected".
2. Read the whole correction diff, within your lens, for NEW defects: a correction that broke something else, a refusal that goes too far, a test weakened or removed without a reason, a test that names a requirement without proving it or names a requirement of another milestone, a domain value in the code (gate 2 of the plan), a change outside what the briefs allowed.
3. Judge the decisions that the author took alone (its "Decisions taken"): sound, or to change, with the reason.

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20): an engineering point is a finding with the correction you recommend, never a question for him. Your report starts with one table (the finding with its review and label; closed, not closed or new defect; the evidence in a few words). Then the findings in two groups only: "Blocks the merge" and "Does not block the merge" (each with where it should go: before the gate of M2, a later milestone, or nothing). Then your verdict in one line: merge, or correct first, with what to correct.
`

const DB = COMMON('faa7d78', '634a204', WT + 'review-m2w2bc-db', 'worktree-wf_de724a02-3f9-1', '/tmp/claude-1000/rc-m2w2b-db') + `
YOUR LENS: the database layer, the schema, the hash, the kept file, the seeding and the frozen copies. Another reviewer reads the start-up, the check of the file that the application opens, the home screen and its texts in this same commit: do not repeat that.
First reviews: ${REV}review-database.md (M1, S1 to S6, R1, R3) and ${REV}review-seeding.md (S1, S2, S3, R1, R2, R4). The author's correction report: ${REV}correction-report-seeding-and-start-up.md. The probes of the first reviewers: /tmp/claude-1000/rv-m2w2b-db (proj/, sql/ with build.py, closed2.sql, drops.sql; the fault w_words_misread) and /tmp/claude-1000/rv-m2w2b-seed (copy/test/probe/ with p1, p2 and p6, and probe/compare.py).

THE MERGE OF THIS COMMIT CLOSES SCHEMA VERSION 1 AND VERSION 1 OF THE CANONICAL FORM OF THE HASH FOR GOOD: after it, every change is a version 2 with a migration, and the kept file test/data/db/kept/closed_runs_v1.sqlite is never written again. So this is the last look. Read lib/data/db/schema.drift whole as it stands.

Look hardest at:
- The kept file (database M1): read it yourself with python3's sqlite3 and list, for each stored word of version 1 (the states of an answer, the levels of a warning, the origins of a run and of a definition, the kinds of a cell, the forms of a limit: a bound and a tolerance), the closed run that holds it; a word that no closed run holds blocks the merge. Does every hashed field hold a value that is not a default, with both values of each 0/1 field present? Write the file again on request in a copy: the same content? Run the fault of the first review (a reader that misreads the other words), each word on its own: does the test of the kept file fail each time? Do its closed runs decode from their own rows?
- The schema, last time: run the SQL attacks again on a file built from the final schema, in the four modes, adapted to the new columns and triggers (the tolerance of a warning, the application identifier, the retired rows, the cell types protected, no cascade on the levels, no empty names): no row of a completed or aborted run may change; what a run points to stays protected. Then the other direction: do the new triggers and CHECKs refuse anything legitimate that a later milestone is known to need (the correction of a cell or of a unit in M4; a level edited; the seeding of a new version of the application; a run in progress on a list retired meanwhile, which must still be completed, aborted or cancelled; the author extended "no empty text" to the diver's name, the location, the buddy, the key and the source of a limit: is NULL accepted for each, and does the layer turn an empty text into NULL or refuse it with a typed error)?
- The hash: the canonical form of version 1 changed again (the tolerance of a warning). Is the pinned hash the SHA-256 of the pinned bytes (python3 hashlib)? Does the table of fields of database.md equal the code? Find a change of a closed run that the hash does not see among the new fields (the distance of a tolerance, its scale, whether the value at the distance raises).
- A run starts only with copies that decode (database S2, seeding S1): the five cases of the seeding review through the new one way to start a run; can any code of lib/ outside lib/data/db start a run another way; does the check run on the row as stored and roll back on failure, leaving nothing? editLevel and the rule "an edit applies only while it is valid for the level as shipped": try an edit made valid, then the shipped level changed under it (quantity, form, unit), then changed back: what do a new run's copies hold each time, and is the user's edit ever lost from its row?
- The cache of prepared statements is off (database S1): the 8 cases of the review, and the cost: time 1000 saves of a value before and after on this machine, as the earlier reviews did (numbers only).
- Retired rows (S3, seeding S2, S3) and decision D31 (decodeFrozenRun chooses its reader from the format version of the copies; an unknown version is a typed failure).
`

const START = COMMON('faa7d78', '634a204', WT + 'review-m2w2bc-start', 'worktree-wf_de724a02-3f9-1', '/tmp/claude-1000/rc-m2w2b-start') + `
YOUR LENS: the start-up, the check of the file that the application opens, the repository, the home screen and its texts. Another reviewer reads the schema, the hash, the kept file, the seeding and the frozen copies in this same commit: do not repeat that.
First reviews: ${REV}review-start-up.md (findings 1, 2, 3, 5, 6, R4, R8) and, for the check of the file, ${REV}review-database.md (S4). The author's correction report: ${REV}correction-report-seeding-and-start-up.md. The probes of the first reviewer: /tmp/claude-1000/rv-m2w2b-start.

Look hardest at:
- The database of this machine, again: list /home/arnaud/.local/share/io.github.arnauddupuis.universalccrchecklist (and any file of the application under ~/.cache) with sizes and modification times BEFORE you run anything and AFTER tools/check.sh: any difference blocks the merge.
- The check of the file (start-up 2, database S4). A file is now ours only if it carries an application identifier and, for a known version, the kept schema, checked by a fingerprint held in the code. Try, through the code of the start-up, with the bytes of the file (and of its -wal and -shm files) compared before and after: a file of another application at version 1, with and without our identifier; our schema with one table dropped, one trigger dropped, one index dropped, one trigger whose text was changed by one character, one extra table added by a tool; a file created by the code of the commit BEFORE this round (634a204: it has no identifier; such files exist on this machine only if someone ran that branch, and the main branch never created one: say what the application does with it and whether that is right); an empty file; a file whose creation was stopped half way. Does a file that the application itself created and used (units, runs, an edited level, a retired row after a seeding) always pass the check at the next start, including after SQLite has reformatted nothing but an ANALYZE or a VACUUM was run on it by a tool (the fingerprint is of the SQL text of the schema: does a VACUUM or an ANALYZE change what it reads: sqlite_stat tables, for example)? A refusal of the application's own good file would lock a diver out of his history: it blocks the merge.
- The failure screen now says "Nothing was deleted." in the five languages: is it true in every case that shows that screen (find each path to the screen in the code and try it)? Translate the four other languages back to English: is one of them weaker or different in meaning?
- A locked database and a folder that cannot be written (start-up 3): what is reported, what does the log hold (a kind, never a text), and does a new start work once the lock is gone?
- The draft notice (start-up 1): shown unless the model file, the cell types file AND the application texts file are all sealed. Try the eight combinations with invented files: only "all three sealed" may show no notice. Where is it computed? The test on the real shipped content (start-up 5): does it use the real generated files and a real database, and would it fail if the notice vanished, if a title read "? (Q2)" or "null", at 200% text, in the four themes? The English notice pinned to TX8 of the shipped texts (start-up 6): change one of the two in a copy and run the test.
- The disclaimer still sits above everything: with the database slow and with the database refused, the first frame is the disclaimer only.
- integration_test/durable_saving_test.dart after this round (the statement cache is off, the file check changed): still the four facts, the timings printed, no threshold; anything that only holds on Linux (it runs next on an Android device).
`

const GEN = COMMON('a8208a4', '272f7b6', WT + 'review-m2w2bc-gen', 'worktree-wf_de724a02-3f9-2', '/tmp/claude-1000/rc-m2w2b-gen') + `
YOUR LENS: the generator branch, a small diff (4 files).
First review: ${REV}review-generator-leftovers.md (findings 1, 2, 3). The author's correction report: ${REV}correction-report-generator.md. The probes of the first reviewer: /tmp/claude-1000/rv-m2w2b-gen (probes/, the faulty copies f1/ and f2/, repo/).

Look hardest at:
- Finding 3, the one that matters: tools/content/tests/test_real_sheet_numbers.py ties every number of a real sheet to its generated file with a reader of its own. (a) Is that reader really independent: does it import any pattern, table or function from generate.py or sheet.py, directly or through a helper? (b) Run the first reviewer's fault again (a copy of the generator that writes the level "12" as "13"): caught? Then faults of your own, each in a copy of the generator, each on ONE line of a real sheet: a number of each level of the cell types sheet in turn (there are few: do them all), "below" read as "at or below" and the reverse, a level word, a unit, the divisor of a formula, the decimals and the word of a Shown line, the number, the unit and the kind of each general rule, a duration, the bound of the battery limit of the Sidewinder sheet, a "? (Qn)" replaced by a number, a number replaced by a "? (Qn)", a limit dropped from the file, a limit added to the file. Give the table: fault, caught or not, by which test. A fault that changes what a diver's reading is judged against and that NO test of tools/check.sh catches blocks the merge. (c) The other direction: change the SHEET in a copy (one number of one level) without touching the generator: the generated file follows, and the test still passes (it must not pin today's values: gate 2 says no domain value in the code or in a test that is not a quote of its source: does the test hold any number of a sheet?). (d) Does the test fail closed: a line of a form that its reader does not know stops it; the count of lines read equals a plain count.
- Finding 1: a question is named as the sheet writes it. The author found that the DECODER and the JSON Schema refuse a question whose number has a zero in front ("Q01"), so a sheet with "Q01", which the checker of the sheets accepts, now gives a file that the decoder refuses; decision D29 says that the generator never writes a file that the decoder refuses. Prove it by running (generate such a sheet from a copy of a fixture, decode the file). The author left the choice to the main session: (a) the generator refuses such a number with the sheet, the line and the reason, as it refuses a placeholder with a zero in front, or (b) the decoder and the schema accept it (decision D31 allows the decoder to accept more). Say which you recommend and why, and what each costs. This blocks the merge until one is done: say so in your verdict.
- Finding 2 (check 35) and the paragraph on decision D31 in checklist-format.md: read them.
- The three files generated from the real sheets with this commit are byte for byte those of main (d012ff8, generated in a copy). "python3 -I tools/content/mutation.py": its counts.
`

phase('Review the corrections')
const [database, startup, generator] = await parallel([
  () => agent(DB, { label: 'reviewer: schema, hash, kept file, seeding; the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
  () => agent(START, { label: 'reviewer: start-up, the file check, the home screen; the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
  () => agent(GEN, { label: 'reviewer: the generator; the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
])
return { database, startup, generator }
