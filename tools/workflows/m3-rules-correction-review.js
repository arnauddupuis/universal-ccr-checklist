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
  name: 'm3-rules-correction-review',
  description: 'Milestone M3: one reviewer and one domain-checker read the correction round and run the first probes again on the corrected commit, before the merge',
  phases: [
    { title: 'Review the corrections', detail: 'a reviewer on the code and its checks, a domain-checker on real values' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REV = ROOT + '/docs/step-7/reviews/m3/'

const COMMON = (who, checkout, scratch) => `You are called as the ${who} of this project.

Milestone: M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M3). These rules decide what a diver is told about his oxygen cells before a dive. You check the CORRECTION ROUND of the milestone, before the main session merges the branch.

Commit to check: 4559478 (branch worktree-wf_ae789bdb-c8d-1). The first reviews read 18aaf0f; the correction is "GIT_OPTIONAL_LOCKS=0 git diff 18aaf0f 4559478" (34 files). Your checkout, a detached checkout of 4559478 made for you alone: ${checkout}. Run tools/check.sh in it once, first (it gets the packages and regenerates the files that git ignores); report its last lines, its exit code, and git status --short before and after.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/ (the folders of the first reviewers are kept, read only, for their probes), nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT}.

Read, in the MAIN checkout (read only): the three first reviews (${REV}review-engine.md, review-closing-and-gate-2.md, check-on-real-values.md), the author's correction report (${REV}correction-report.md), the brief of the correction round (${ROOT}/tools/workflows/m3-rules-corrections.js: it says which findings were sent to the round and how), and decisions D35 and D36 of ${ROOT}/docs/step-7/decisions.md (D36 was taken by the main session after the first reviews: it is not for you to reopen, but say so plainly if the code does something else than it says, or if it tells a diver something that a sentence of REQUIREMENTS.md contradicts).

Rules that your instructions may not hold yet: Arnaud, the domain expert, has asked for fewer questions (decision D20): an engineering point is a finding with the correction you recommend, never a question for him. Your report starts with one table (the finding with its review and label; closed, not closed or new defect; the evidence in a few words). Then the findings in two groups only: "Blocks the merge" and "Does not block the merge" (each with where it should go: before the gate of M3, a later milestone, or nothing). Then your verdict in one line: merge, or correct first, with what to correct.
`

const CODE = COMMON('reviewer', WT + 'review-m3c-a', '/tmp/claude-1000/rc-m3-code') + `
YOUR LENS: the code and its checks. A domain-checker runs the corrected engine on real values against REQUIREMENTS.md: do not repeat that.

1. For EVERY finding that the brief sent to the round: closed, not closed, or closed with a new defect. Closed means that the probe or the fault of the first reviewer, run again on 4559478, is now caught by a test of the repository (make the fault in a copy in your scratch folder and run the test). The first reviewers' probes are in /tmp/claude-1000/rv-m3-engine (copy/, tools/, cases.json: the 15,900 cases recomputed apart; the 22 mutants) and /tmp/claude-1000/rv-m3-closing: copy what you need and adapt it to the changed API (the correction report lists the changes). Run the 15,900 cases again: the correction must not have moved a number.
2. What must NOT have moved: schema version 1 of the database, the canonical form of the hash and the kept file ("GIT_OPTIONAL_LOCKS=0 git diff d5a2d78 4559478 -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart" must be empty or change no field; the kept file still verifies).
3. Decision D36 in the code. (1) A limit or a step decided only in part is judged where every possible answer gives the same result, and only there. Enumerate it yourself: for a bound, take each combination of what can be undecided (the side, the edge, the level, the unit, the number, the cell type or the hardware that it applies to) and each position of the value (far below, just below, exactly on, just above, far above the number): for each, work out what EVERY possible answer would give, and compare with what the code returns. Where all answers agree on a warning of one level and the code returns "not judged", or where the answers differ and the code records a warning, it is a finding. The author says that it read D36 "by its letter" for a level and a side that are not decided (a value that no answer raises is still "not judged") and that a raised level whose cell type is undecided is never recorded: say what a diver sees in each of those cases and whether it can ever be LESS than what every answer would give. A warning recorded for a limit whose edge is not decided is stored with an empty edge: can a reader of the record tell it from a warning whose limit has no edge by nature, and does the hash cover it? (2) The abort that the rules never stop: make the judgement throw in each way you can (an exception, an error that is not an exception such as a StateError or a stack overflow, a run whose copies do not decode): the abort closes the run with exactly one row "could not be judged", its hash verifies after the file is reopened; a completion in the same case is refused with nothing written; a failure of the database still fails the abort with nothing written. Can that row ever be written on a run whose judgement did NOT fail?
4. The whole correction diff for NEW defects: a correction that broke something else; the 215 rows of the tables: the test that ties the document to the tests now compares the expected results and the rows that ran: try the faults of the first review and three of your own; a test weakened or removed without a reason (the round changed 1487 lines: list every test that was removed or whose expectation was loosened, with the reason given); a domain value in the code or in a test that is not a quote; the lint: the faults that an honest author could write now fail tools/check.sh, and no file of lib/rules needs an exception that is not arithmetic.
5. "python3 -I tools/gate.py M3": its output. The correction report says that one new row (R7.35) names a requirement of milestone M4: does any test of the diff name a requirement of another milestone in a way that tools/gate.py counts as its proof (compare the output of gate.py for the other milestones with the main checkout)?
`

const DOMAIN = COMMON('domain-checker', WT + 'review-m3c-b', '/tmp/claude-1000/rc-m3-domain') + `
WHAT TO CHECK: what the CORRECTED rules would tell a diver, on real values, against REQUIREMENTS.md ("### Fields", "### Linearity worksheet", "### O2 cells", and the answers of Arnaud in docs/step-5/plan.md). A reviewer reads the code and its checks: do not repeat that. The files in scope: docs/step-7/rules.md as corrected; the three generated checklist files of assets/checklists/ (drafts: not a source); the engine lib/rules, which you run and do not review as code. The first domain check of this milestone is ${REV}check-on-real-values.md, with its probes in /tmp/claude-1000/rv-m3-domain (read only): copy them into your scratch folder, adapt them to the changed API, and run them all again.

1. Nothing that was right may have moved. Run every case of the first check again (the millivolts of a galvanic cell and of a solid state sensor at the real levels, exactly on each number and one hundredth on each side; the linearity at 74.99, 75.00, 75.01 and above 100; the ages on the day before the limit, on the limit day, the day after and in the month before, with installation days at the end of a month; a cell with no manufacture date) and Arnaud's 27 confirmed cells (docs/step-2/scans-reference-readings.json and docs/step-7/m1-new-sheets-readings.md): the same output as before, case by case. Give the counts and every case that changed.
2. Decision D36 (1), on the REAL generated Sidewinder file: a failed step whose tick the draft leaves undecided (the rows that the first check names, with questions Q14 and Q27) now records a warning: which level, from which general rule, and is that level the one that BOTH answers reach under REQUIREMENTS.md ("A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional")? What does the diver still see as not judged? The battery limit of the Sidewinder draft (its side and its edge are undecided in one word, question Q17) stays "not judged" at every voltage: confirm it, and confirm that rules.md says so as a point for the sheet. Then invented files for the other forms of a partly decided limit (a bound whose side is decided and whose edge is not: a value strictly beyond the number, and exactly on it; a level that is not decided; a cell type that is not decided): for each, write first what every possible answer would give under REQUIREMENTS.md, then what the engine returns. A case where the engine tells a diver something that one of the possible answers would make FALSE (a warning that one answer would not give; a level higher than one answer would give) is the gravest finding. A case where it says less than every answer would give is a finding too.
3. The durations after the correction, on the real Sidewinder file: the negative check (REQUIREMENTS.md: "Its timer stops at 60 seconds, with no possibility to keep going"), the positive check ("we default to 3 minutes"; plan, P30: "keep going" is offered since it is not a maximum), the pre-breathe (the draft prints a minimum and leaves "keep going" undecided: the number, the unit and the kind must now be returned, with only "keep going" not decided); a role asked that the row does not have returns no duration.
4. The open points of docs/step-7/rules.md as corrected, and the four "Questions for Arnaud" at the end of the correction report: is each one really open (no sentence of REQUIREMENTS.md and no answer of the plan decides it)? Does each question say exactly his words and no more, propose no answer, and ask one thing? Are the points that the first check found decided (the edge of an age limit; the linearity limit that always applies; the two that are engineering) now written as decided, each with its sentence?
5. The row that an abort records when the run could not be judged ("could not be judged", at the level warning, decision D36 (2)): REQUIREMENTS.md says "The diver can abort at any moment" and "An aborted checklist is kept in the history". Is there a sentence of REQUIREMENTS.md that this row contradicts, or that says what such a record must show?
`

phase('Review the corrections')
const [code, domain] = await parallel([
  () => agent(CODE, { label: 'reviewer: M3, the correction round', phase: 'Review the corrections', agentType: 'reviewer' }),
  () => agent(DOMAIN, { label: 'domain-checker: M3, the corrected rules on real values', phase: 'Review the corrections', agentType: 'domain-checker' }),
])
return { code, domain }
