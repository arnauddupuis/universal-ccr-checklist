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
  name: 'm3-j-answers-corrections',
  description: 'Milestone M3: one correction round by the implementer back in the worktree of the last task, from the findings of its reviewer and of its domain-checker',
  phases: [
    { title: 'Correct', detail: 'one implementer in the existing worktree, runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WTREE = ROOT + '/.claude/worktrees/wf_5516d01e-e1a-1'
const REV = ROOT + '/docs/step-7/reviews/m3/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'

const TASK = `You are called as the implementer of this project, for the CORRECTION ROUND of the last task of milestone M3, "Rules and shipped cell types" (the rules apply Arnaud's answers J1, J2 and J4: decision D39 of docs/step-7/decisions.md).

You are NOT given a new worktree. Work in the existing worktree of the branch: ${WTREE} (branch worktree-wf_5516d01e-e1a-1, last commit bf4fe25; main is at b0aab8a and is an ancestor of the branch, so your first check passes there). You are the one owner of that branch, with the same files as the task: docs/step-7/rules.md; lib/rules/**; test/rules/**; lib/data/repositories/run_closer.dart and test/data/repositories/**; docs/step-7/database.md and docs/step-7/checklist-format.md where they describe what the rules read or record. Run every command from that folder. Run "flutter pub get" first if packages are missing; tools/check.sh regenerates the generated code and the checklist files.

YOUR SCRATCH FOLDER, yours alone: ${SP}m3-j-corrections (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT}. Read only: the probes of the reviewer in ${SP}rv-j-code (src/ holds its probes, its oracle and its fault runner) and of the domain-checker in ${SP}rv-j-domain.

The brief of the task still holds (${ROOT}/tools/workflows/m3-j-answers.js, a file of the main checkout, read only): new commits on that branch only (never amend, never a merge, never a push); no domain value in lib/rules; schema version 1, the hash form and the kept file are closed; docs/content/** is not yours and docs/content/cell-types.md must keep the sha256 b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052; every row of a decision table has its line in rules.md and in its test; every quotation is found word for word; an engineering point is a decision of yours, never a question for Arnaud (decision D20); tools/check.sh must exit 0 and "python3 -I tools/gate.py M3" must print "49 requirements, 0 not proven" before you report.

A reviewer and a domain-checker read bf4fe25. Their reports are files of the MAIN checkout, read only: ${REV}j-answers-review-code.md ("code") and ${REV}j-answers-review-on-real-values.md ("values"). On the real files nothing is wrong: the three sentences give a diver exactly what Arnaud's words say, and nothing that was right moved. What they found is on shapes that no shipped file reaches. Read each finding whole before you correct it. Correct exactly this list:

1. "code" B1, with "values" F2 (it blocked the merge). Decision D39 (4): "A cell without an installation date gets its info whatever its type". The warning of GR12 is given from the dates of the cell alone, BEFORE the checks of its type: also for a cell whose type is not in the frozen file (beside "not judged, cellTypeUnknown") and for a cell whose values froze two types (beside cellTypesDiffer). The warning of GR7 (no manufacture date) has the same fault since before this task: correct it in the same place, since open point O2 of rules.md already reads the sentence as "every cell". Rows of R7 for an unknown type and for two types, for each of the two warnings; rewrite your decision 9.46. Once per cell still holds.
2. "code" N1: a row with two roles and a time held short of both: under each answer, the level is the HIGHER of the levels of the short roles (your own decision 9.43 and rules.md R11 rule 6 say so; the code takes GR11 whatever the levels). With GR10 decided and GR11 left open, every answer gives at least the level of GR10: that is what is recorded.
3. "code" N2: a role whose duration is left open, beside a role of the same row that is short: the warning of the short role is recorded and the open duration is returned as a "may be higher" entry with its question (D37 (c)); the sentence of 2.4.4 "with no such entry beside it, has the level of every answer" must stay true.
4. "code" N3: a duration whose KIND alone is left open (a minimum or a maximum), on the row or on a default rule: decision D39 (1) says "whatever the kind of that duration": both answers agree, so a time held below the number records the warning and a time held at or above it gives nothing; correct row R11.40.
5. "code" N4, its first two points: a row with a role and NO duration, where rule 1 of R11 gives that role no default (a pre-breathe): a time held gives nothing, not "not judged, generalRuleMissing"; an open role with no duration and a time held gives nothing where every answer gives nothing. Two roles left open on one row: no answer names the same role twice (the format forbids it). Its third point (a duplicated entry when two general rules share one question): correct it if it is one line, else list it under "What I did not do".
6. Wording: "15,900 cases" in rules.md or in a test comment, if you wrote it, is 14,900 (596 + 172 + 7,076 + 7,056); leave the reports of others alone.

NOT IN THIS ROUND: "values" F1 (the answers of the open role of the real row R46: it is settled by the Sidewinder sheet, not by code), F3, F4, F5 and F6; anything that is not on the list.

NOTHING THAT WAS RIGHT MAY MOVE. Run again, from copies in your scratch folder: the recomputed cases of /tmp/claude-1000/rc-m3-code (0 differences); the probes on real values of ${SP}rv-j-domain (its copy/test/probe/*.dart and their outputs there: the outputs on your last commit must be identical to its outputs on bf4fe25, line for line, since no shipped file reaches what you correct; explain any line that differs); and the reviewer's own enumeration in ${SP}rv-j-code/src where you can run it: its differences for B1 and N1 to N3 must now be 0, and say what you could not run.

FOR EACH CORRECTION, a test that fails without it: make the fault in a copy in your scratch folder and say what the test printed. List every row changed (old and new result) and added; none removed without its reason.

Final report: tools/check.sh (last lines, exit code); "python3 -I tools/gate.py M3"; the commits; git status --short; "sha256sum docs/content/cell-types.md"; one line per item 1 to 6 (corrected: the commit and the test; or not corrected: why); the rows changed and added; the faults and what each printed; the probes rerun with their counts; "Decisions taken"; API changes for M4, M5 and M6 if any; "What I did not do"; "Questions for Arnaud" or "none".`

const SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m3_line: { type: 'string' },
    sheet_sha256: { type: 'string' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the round' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'gate_m3_line', 'report'],
}

phase('Correct')
const result = await agent(TASK, { label: 'implementer: M3, the correction round of the last task', phase: 'Correct', agentType: 'implementer', schema: SCHEMA })
return result
