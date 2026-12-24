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
  name: 'm3-j-answers-correction-review',
  description: 'Milestone M3: one reviewer runs the first probes again on the corrected commit of the last task, before its merge',
  phases: [
    { title: 'Review the corrections', detail: 'one reviewer, the probes of the first two reviews run again' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const REV = ROOT + '/docs/step-7/reviews/m3/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'
const CO = ROOT + '/.claude/worktrees/review-j-c'

const TASK = `You are called as the reviewer of this project.

Milestone: M3, "Rules and shipped cell types" (docs/step-5/plan.md, "Milestones"; docs/step-7/gates.md, row M3). These rules decide what a diver is told about his oxygen cells before a dive. You check the CORRECTION ROUND of the last task of the milestone (the rules apply three answers of Arnaud, decision D39 of docs/step-7/decisions.md), before the main session merges the branch.

Commit to check: 55c0a6d (branch worktree-wf_5516d01e-e1a-1). The first reviews read bf4fe25; the correction is "GIT_OPTIONAL_LOCKS=0 git diff bf4fe25 55c0a6d" (10 files, all under lib/rules, test/rules and docs/step-7/rules.md). Your checkout, a detached checkout of 55c0a6d made for you alone: ${CO}. Run tools/check.sh in it once, first (it gets the packages and regenerates the files that git ignores); report its last lines, its exit code, and git status --short before and after. "python3 -I tools/gate.py M3" must print "M3: 49 requirements, 0 not proven". "sha256sum docs/content/cell-types.md" must print b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052.

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-j-corr (create it). Every copy, probe and output goes there. Never write or delete anything else under /tmp/claude-1000/ (the folders of the first reviewers are kept, read only), nothing in the checkout beyond what tools/check.sh generates, nothing in the main checkout ${ROOT}.

Read, in the MAIN checkout (read only; not all are committed yet): the two first reviews, ${REV}j-answers-review-code.md and ${REV}j-answers-review-on-real-values.md; the brief of the correction round, ${ROOT}/tools/workflows/m3-j-answers-corrections.js (it says which findings were sent to the round and how); the author's correction report, ${REV}j-answers-correction-report.md; and, in your checkout, decisions D36 to D39 of docs/step-7/decisions.md (taken by the main session: not for you to reopen, but say so plainly if the code does something else than they say, or if it tells a diver something that a sentence of REQUIREMENTS.md contradicts).

1. For EVERY finding that the brief sent to the round (B1 with GR7; N1; N2; N3; the points of N4): closed, not closed, or closed with a new defect. Closed means that the probe of the first reviewer, run again on 55c0a6d, no longer shows the difference, AND that the fault, made again in a copy, is caught by a test of the repository. The first reviewer's probes, oracle and fault runner are in ${SP}rv-j-code (src/; the author says that it could NOT run fault.py and its fault sets: you run them, adapted to the changed code). Run its whole enumeration (the 100,000+ cases of j_probe_test.dart with oracle.py) and say what is left in each category; the author changed 1,135 cases that the oracle had not flagged on bf4fe25 (families A21, B and A in its report) and says that each is right: take at least forty of them across the three families, work out by hand what every answer gives under D37 and D39, and compare.
2. Nothing that was right may move. The recomputed cases of /tmp/claude-1000/rc-m3-code (cases.json, cmp.py, tools/, copy/test/probe/arith_probe_test.dart): 0 differences. The probes on real values of the domain-checker, in ${SP}rv-j-domain (copy/test/probe/*.dart with their outputs on bf4fe25): run copies on 55c0a6d and diff each output; the author says that only four lines differ, all cases of B1 (a cell without an installation date whose type is not known, or whose values froze two types: now the info of GR12 beside the entry not judged). Confirm it line by line; ARNAUD'S 27 CONFIRMED CELLS, the millivolt levels, the linearity around 75, the ages and the durations must be identical. "GIT_OPTIONAL_LOCKS=0 git diff b0aab8a 55c0a6d -- lib/data/db/schema.drift drift_schemas test/data/db/kept lib/data/db/run_hash.dart docs/content tools" must show only the sheet docs/content/cell-types.md (and nothing of the schema, the hash, the kept file, the tools).
3. The correction diff for NEW defects: a correction that broke something else (the new functions judgeMissingDates and timeToReachAs; EventAnswer made a class; the "allowed" filter of the answers of an open role and its fallback "when none is left every answer is judged": can that fallback record a warning that a valid answer would not give?); the decision of the author that on a row with a check and a pre-breathe a default without a role is the check's for the time held, while resolveDuration still answers otherwise for the pre-breathe: can a screen of M6 and the record then disagree, and does rules.md say so where M6 will read it? judgeRun still never throws (every part open at once, two open roles, a role with no duration, a negative time held, a cell of an unknown type with no date at all). Each of the 20 rows added and the row changed (R11.40) is in rules.md with its Result cell and runs (table_sync); no row removed; no test loosened; no domain value in lib/rules (the lint passes with no new exception; no level word, zero or duration written for these rules); every quotation added is found word for word (grep -F).
4. Make at least eight faults of your own in the corrected code (not those of the author's table), among them: GR7 given twice for a cell of unknown type with two values; the missing-date warnings given for a cell that HAS its dates when the type is unknown; the higher level among short roles taken as the lower; the entry "is it higher?" given when the level cannot be higher; an open kind judged as a maximum only. Say which test fails with which message, or that none does.

Rules that your instructions may not hold yet: Arnaud has asked for fewer questions (decision D20): an engineering point is a finding with the correction you recommend, never a question for him. Your report starts with one table (the finding with its review and label; closed, not closed or new defect; the evidence in a few words). Then the findings in two groups only: "Blocks the merge" and "Does not block the merge" (each with where it should go: before the gate of M3; a later milestone, named; or nothing). Then your verdict in one line: merge, or correct first, with what to correct. This is the last review before the review of the gate of M3: say also, in one paragraph, what the reviewer of the gate should look at first.`

phase('Review the corrections')
const review = await agent(TASK, { label: 'reviewer: M3, the correction round of the last task', phase: 'Review the corrections', agentType: 'reviewer' })
return { review }
