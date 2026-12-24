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
  name: 'm3-gate-review',
  description: 'Milestone M3: the review of its gate on main, by one reviewer that did not write the code, which also checks the last small correction round',
  phases: [
    { title: 'Gate', detail: 'one reviewer in its own detached checkout of main' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const CO = ROOT + '/.claude/worktrees/review-m3-gate'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'
const REV = 'docs/step-7/reviews/m3/'

const TASK = `You are called as the reviewer of this project.

Milestone: M3, "Rules and shipped cell types". These rules decide what a diver is told about his oxygen cells before a dive. All its code is merged on main. The main session is about to declare that M3 has met its gate, to add M3 to tools/gates-done.txt and to push. docs/step-7/gates.md says when: "A milestone meets its gate when command 1 exits 0 on main, command 2 exits 0 for the milestone, each line of its row below is done, and a reviewer that did not write the code has read it." You are that last check. Nothing is to be merged after you: you say whether the gate is met, and what is not.

Your checkout, a detached checkout of main at d8cd753, made for you alone: ${CO}. A new checkout has no packages and no generated files: tools/check.sh gets them all.
YOUR SCRATCH FOLDER, yours alone: ${SP}gate-m3 (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/ (the folders of earlier agents are kept, read only), nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT}.

What M3 is: docs/step-5/plan.md, "Milestones", row M3 ("Limits with two sides and three levels, the most conservative of two limits, the rule between two answers, cell age rules, linearity, kinds of duration; the shipped cell-type file"; gate: "Table-driven tests where each row names its requirement. A test asserts each shipped level against its requirement (CELL-11b to CELL-18) and the default of FIELD-10. The mechanical checks of gate 2."), "Gate 2: no domain value in the code" of the same plan, and docs/step-7/gates.md, row M3 and the table "Requirements that two milestones must prove" (FIELD-10 and LIN-19 have their first proof in M3). Its history: docs/HANDOFF.md, the sections on milestone M3; the specification docs/step-7/rules.md; the decisions of the main session, which are not requirements and not for you to reopen: docs/step-7/decisions.md, D35 to D39; the reviews with what was done with each finding: ${REV} (review-engine.md, review-closing-and-gate-2.md, check-on-real-values.md, correction-review-*.md, d37-review-*.md, j-answers-review-*.md, j-answers-correction-review.md).

Rules that your instructions may not hold yet: Arnaud, the domain expert, has asked for fewer questions (decision D20): an engineering point is a finding with the correction you recommend, never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". A finding that an earlier review already raised and that the handoff keeps for a later milestone ("Kept for later from M3, by milestone") is not a finding of yours, unless it stops the gate. Keep your report short.

1. Command 1: run tools/check.sh in your checkout. Its last lines, its exit code, git status --short before and after.
2. Command 2: "python3 -I tools/gate.py M3": its output whole (49 requirements). For EACH of the 49 requirements of M3 (the section of M3 in docs/step-5/requirements-coverage.md), open one test that gate.py names, find the sentence of REQUIREMENTS.md that it quotes (grep -F: it must be there word for word), and say in one line whether the test proves that sentence as far as the rules can, or only names it. A requirement that is named and not proven means the gate is not met: say which and why. Give most of your time to the four that are new since 2026-12-06 (FIELD-57, FIELD-58, CELL-33, CELL-34) and to FIELD-10, LIN-19, CELL-11b to CELL-18.
3. Each line of the row M3 of docs/step-7/gates.md, with a fault tried against it IN A COPY of the checkout under your scratch folder (the review of the gate of M2 found a check that could never fail: a check counts only when a fault makes it fail):
 (a) "test/rules/ holds the tables, each row with its requirement": test/rules/table_sync_test.dart ties the rows of rules.md to the rows that ran: change the Result cell of one row of rules.md, comment one row out of a test, add a row to rules.md that no test runs: each must fail.
 (b) "test/rules/shipped_levels_test.dart asserts each shipped level against its requirement": in a copy of docs/content/cell-types.md, change one at a time: the number of one millivolt level, the word of one level (warning to critical), the side of one, the months of one age limit, the percentage of the linearity, the default of FIELD-10 (the 60 seconds, the 3 minutes), and the level of each of GR10 to GR13; regenerate as tools/check.sh does and run the test: each must fail. Then change the number INSIDE the sentence of a copy of REQUIREMENTS.md to match a changed sheet: say what happens (the test reads its expected value from the quoted sentence; the reading of REQUIREMENTS.md is checked elsewhere by tools/check.sh: does that other check then fail?).
 (c) The lint on numeric literals of lib/rules (tools/lint/no_numeric_literals.py, run by tools/check.sh): write in a copy of lib/rules a level decided by a literal (a comparison with 75, with 0, a Duration of 60 seconds, a hexadecimal, the index of an enum): tools/check.sh or the lint alone must fail on each; say which pass.
 (d) test/rules/data_drives_warning_test.dart: fix one level, one side and one number as a constant in a copy of lib/rules: the test must fail.
 (e) "A critical warning recorded and the run completed (FIELD-06)": test/data/repositories/run_closer_test.dart; and the record against the rules, test/data/repositories/closing_record_test.dart: write a wrong level for one cause in the mapping of the record: it must fail.
4. THE LAST CORRECTION ROUND WAS READ BY NO REVIEWER: commits 55c0a6d..a6224fc of the merged branch ("GIT_OPTIONAL_LOCKS=0 git diff 55c0a6d a6224fc": lib/rules/events.dart, lib/rules/durations.dart, rules.md and tests). Its brief is tools/workflows/m3-j-answers-corrections-2.js, its report ${REV}j-answers-correction-2-report.md, and the six points it answers are in ${REV}j-answers-correction-review.md ("Does not block the merge", points 1 to 6, and its last section "For the reviewer of the gate of M3": follow it). For each of the six points: closed or not, by making the reviewer's fault again in a copy (F2'', M1, M6, M8 and the unreadable-rule entry of point 1) and naming the row that fails. Then the diff for new defects: an entry "not judged" now given beside a warning at the highest level (row R11.60): is it right under D37, and can it be given where no answer would raise anything? resolveDuration now gives "no duration" for a default that resolves to the pre-breathe: is any shipped row changed by it (run the durations of the real Sidewinder file: the negative check 60 s maximum, the positive check 3 min, the pre-breathe 5 min minimum)?
5. Nothing that was right moved, on main: the recomputed cases of /tmp/claude-1000/rc-m3-code (cases.json, cmp.py, tools/, copy/test/probe/arith_probe_test.dart): 0 differences; the probe on real values with ARNAUD'S 27 CONFIRMED CELLS (${SP}rv-j-corr/dom, or ${SP}rv-j-domain/copy/test/probe/domain_probe_test.dart with its output there): identical to its output on 55c0a6d, line for line. "sha256sum docs/content/cell-types.md" is b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052, the file that a domain-checker read (${REV}j-sheet-check.md). "GIT_OPTIONAL_LOCKS=0 git diff d5a2d78 d8cd753 -- lib/data/db/schema.drift drift_schemas test/data/db/kept" is empty and the kept file of schema version 1 still verifies: schema version 1 is closed. lib/data/db/run_hash.dart: say whether the canonical form of the hash changed since d5a2d78, and if a line changed, what.
6. In ten lines at most: what the implementer of milestone M4 (units, cells, settings: the home screen judges the age of the cells with judgeCellAge) will find missing or misleading in lib/rules and rules.md 2.9.

Your report: a table with one row per requirement (proven, or named only) and one row per line of the gate (done, or not, with the fault that proves it), the six points of item 4, then the findings in two groups ("Stops the gate" and "Does not stop the gate", each with where it should go), then ONE line: "The gate of M3 is met" or "The gate of M3 is not met:" and what is missing.`

phase('Gate')
const review = await agent(TASK, { label: 'reviewer: the gate of M3 on main', phase: 'Gate', agentType: 'reviewer' })
return { review }
