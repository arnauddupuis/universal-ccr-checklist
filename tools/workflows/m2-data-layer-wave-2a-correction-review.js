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
  name: 'm2-data-layer-wave-2a-correction-review',
  description: 'Milestone M2, second wave, part a: one reviewer per branch reads the correction round and runs the first reviewers\' probes again on the corrected commit',
  phases: [
    { title: 'Review the corrections', detail: 'one reviewer on the hash and frozen copies branch, one on the generator branch' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m2-wave-2a/'

const COMMON = (commit, before, checkout, branch, scratch) => `You are called as the reviewer of this project.

Milestone: M2, "Data layer" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M2). You review the CORRECTION ROUND of one task of its second wave, part a, before the main session merges the branch. The repositories, the seeding, the opening of the database at start and the device test are part b: do not report their absence.

Commit to review: ${commit} (branch ${branch}). The first reviewers read ${before}; the correction is "GIT_OPTIONAL_LOCKS=0 git diff ${before} ${commit}": read it whole. Your checkout, a detached checkout of ${commit} made for you alone: ${checkout}. Run tools/check.sh in it once (it regenerates files that git ignores); report its last lines, its exit code, and git status --short before and after.

Your scratch folder, yours alone: ${scratch} (create it). Write nowhere else outside your checkout's ignored files: not in the folders of the first reviewers, not in the session scratchpad that other agents share, not in the main checkout.

Read, in the MAIN checkout (read only): ${REV}README.md (what the main session did with each finding: what was sent to this correction round, what is kept for part b or for a later milestone; a finding kept for later is NOT a finding of yours), the first reviews and the author's correction report, named below, and the brief of the correction round (${ROOT}/tools/workflows/m2-data-layer-wave-2a-corrections.js).

YOUR JOB, in this order:
1. For EVERY finding that was sent to the correction round: closed, not closed, or closed with a new defect. A finding is closed when the probe of the first reviewer, run again on ${commit}, no longer breaks the code, and a test of the repository would catch the fault if it came back (make the fault in a copy under your scratch folder and run the test). The first reviewers' probes are still on this machine, in the folders named below: copy what you need into your scratch folder and adapt it to the changed API (the correction report lists the changes). Where a probe cannot be run again, say so and say what you did instead. Do not trust the author's "corrected".
2. Read the whole correction diff for NEW defects: a correction that broke something else, a new refusal that goes too far, a test weakened or removed without a reason, a test that names a requirement without proving it or names a requirement of another milestone, a domain value in the code (gate 2 of the plan), a change outside what the briefs allowed.
3. Judge the decisions that the author took alone (its "Decisions taken"): sound, or to change, with the reason.

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20 of docs/step-7/decisions.md): an engineering point is a finding with the correction you recommend, never a question for him. Your report starts with one table (the finding with its review and label; closed, not closed or new defect; the evidence in a few words). Then the findings in two groups only: "Blocks the merge" and "Does not block the merge" (each with where it should go: part b, a later milestone, or nothing). Then your verdict in one line: merge, or correct first, with what to correct.
`

const DB = COMMON('b7654cc', '5329e32', ROOT + '/.claude/worktrees/review-m2w2ac-db', 'worktree-wf_4e663f6c-1bd-1', '/tmp/claude-1000/rc-m2w2a-db') + `
THE TASK: what a closed run freezes, and its hash (lib/data/db, test/data, docs/step-7/database.md).
First reviews: ${REV}review-hash.md and ${REV}review-frozen-copies.md. The author's correction report: ${REV}correction-report-freeze-and-hash.md (read its "Incidents" first: the author deleted a folder of the shared scratchpad that another agent used; that is why you have a folder of your own).
The probes of the first reviewers: /tmp/claude-1000/rv-hash (proj/ is a copy of the OLD commit with test/review_*_test.dart: the surrogate, the invalid UTF-8, the NULL columns, the texts, the race; pin.py) and /tmp/claude-1000/rev-m2w2a-freeze (the REPLACE and re-key probes, the four modes, the timing).

Look hardest at, because a diver's history rests on them:
- Hash M1. The author could not compute the hash "from what the database holds" and chose: hash the caller's reason, read the run back inside the closing transaction, roll back on any difference; and refuse a lone surrogate in every text. Is there a text that SQLite stores differently from what the caller gave and that is NOT a lone surrogate (a NUL, a very long text, another encoding matter), and what happens then: is the run left in progress with nothing written, and can the diver still abort (REQUIREMENTS.md: "The diver can abort at any moment")? Does an ArgumentError ever hold the text a diver typed (decision D7 keeps typed text out of errors and logs)? Does any text path of the layer miss the guard?
- Hash M2: with damaged bytes in each text column of each run table and in each frozen copy, does the verification report that run and still check the others? The author rethrows a SqliteException as a failure of the whole check and says that branch has no test: is that the right line between "one run is damaged" and "the file cannot be read", and can a damaged run reach that branch?
- Hash S1, the kept file test/data/db/kept/closed_runs_v1.sqlite: is it really what today's layer writes (write it again on request in a copy and compare the content, not the bytes); does a test verify its stored hashes with today's code without ever recomputing and storing them; does every hashed field hold a value in it (the author says altered is 0 and the origin "shipped" in every closed run: is that a hole worth closing now, while the file can still be written again)? A binary file in git: is it small, and is it excluded from nothing that matters (the coverage, the format check)?
- Copies M1: run the two REPLACE probes and the re-key probe again in the four modes; then try other ways to move a run in progress or to adopt rows (INSERT OR REPLACE with another rowid, UPDATE OR REPLACE, a run deleted with foreign keys off and its key reused by startRun, a run inserted with an explicit id that only orphan rows carry). The author added an AFTER INSERT trigger because the id is unknown in a BEFORE trigger: does a refusal in an AFTER trigger really undo the insert in every mode?
- Copies S1: startRun now copies the body of the definition and a trigger holds it. Can a run start on a definition whose body changed between the read and the insert? Does a legitimate path need to give another text (a checklist typed from paper, a scanned sheet: plan P1 and P24 say they are runs in progress of a chosen checklist)?
- What must still be allowed (copies S3, S4): cancel then delete; the open columns; cells created for a past date. The new triggers "apply only while the run is in progress": read each one and say whether a closed run is then covered by the immutability triggers for the same thing.
- The cost again: time 1000 saveValue calls as the first reviewer did, before and after this round.
`

const GEN = COMMON('44c6233', 'b5ffa93', ROOT + '/.claude/worktrees/review-m2w2ac-gen', 'worktree-wf_4e663f6c-1bd-2', '/tmp/claude-1000/rc-m2w2a-gen') + `
THE TASK: the generator of the checklist files, and in this round changes of the checklist file format and of tools/content/sheet.py.
First reviews: ${REV}review-generator.md and ${REV}check-generated-files.md. The author's correction report: ${REV}correction-report-generator.md. Another agent deleted a scratch folder that this author used while it worked (see the "Incidents" of ${REV}correction-report-freeze-and-hash.md): so run the author's fault proofs again yourself rather than trust their printed outputs.
The probes of the first reviewer: /tmp/claude-1000/rev-gen. The fuzzers and the schema probes of the reviews of the format (first wave) are in /tmp/claude-1000/review-m2w1c-fmt-probe (fuzz2.dart, insert.dart, schema_diff.py, schema_ins.py with Python's jsonschema): the format changed in this round, so run them again.

Look hardest at:
- tools/content/sheet.py changed (named groups, new constants, check 18 on a shared pattern). It is the checker of the sheets that Arnaud validates: prove that it accepts and refuses exactly what it did. Run its tests and "python3 -I tools/content/mutation.py" (report the counts); then run the OLD sheet.py (git show b5ffa93:tools/content/sheet.py into your scratch folder) and the new one on every sheet of docs/content and of tools/content/tests/fixtures and on a few hundred lines mutated by a script of yours (one character changed in a Limit, Rule, Duration, Value, Holds, Shown, general rule and placeholder line): the two must give the same verdict and the same messages on every one. A line that one accepts and the other refuses blocks the merge.
- The three real sheets, docs/content/sidewinder.md, app-texts.md and cell-types.md (the third was committed on this branch as the main session gave it: confirm that it is byte for byte ${ROOT}/docs/content/cell-types.md): generate them, decode them through the one entry point, encode them again. Compare the generated files with those of the commit before the correction (b5ffa93, generated in a copy with the same three sheets): every difference must be one that the correction round asked for (the questions of the cell types and of the texts, the origins of the Kind of a general rule). A value, a text, a number or a level that changed blocks the merge.
- The format changed: "hardware" on a limit that says none; "questions" on a cell type, a level, a worksheet definition, a part, a general rule and an application text; sources read on a general rule whose value is undecided. Decision D25: the decoder refuses a piece of content only where a check of the sheets refuses it too. Run the two fuzzers again, whole: nothing throws, every accepted file round-trips, no accepted file is refused by the real JSON Schema validator. Is "questions" refused outside a draft everywhere it was added?
- The author changed code of lib/data/format because the existing test "no number of a sheet in lib/data/format" failed once the real cell types sheet arrived with its 12 and its 10 (a month count written DateTime.monthsPerYear, a substring bound, an example number in a message). Read each change: is the behaviour the same, and is that test still honest, or is the code now bent to pass it?
- Generator M1 to M4 and S1 to S5 with the first reviewer's probes; then the claim "generate.py compiles only the patterns of sheet.py": grep for any other parsing of a line of a sheet.
- The author removed the path of draft_sheets_test.dart that worked without a cell types file, and the test now fails when that sheet is missing. On the main checkout the sheet will be committed with this merge: is there any order of the merge in which tools/check.sh fails for a reason other than "the sheet is not there yet"?
- DATA-04: does the test now assert what its name says, on the real files?
`

phase('Review the corrections')
const [db, generator] = await parallel([
  () => agent(DB, { label: 'reviewer: hash and frozen copies, the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
  () => agent(GEN, { label: 'reviewer: the generator, the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
])
return { db, generator }
