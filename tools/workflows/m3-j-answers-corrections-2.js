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
  name: 'm3-j-answers-corrections-2',
  description: 'Milestone M3: a second, small correction round by the implementer in the worktree of the last task: one defect and the missing rows that the correction review found',
  phases: [
    { title: 'Correct', detail: 'one implementer in the existing worktree, runs tools/check.sh' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WTREE = ROOT + '/.claude/worktrees/wf_5516d01e-e1a-1'
const REV = ROOT + '/docs/step-7/reviews/m3/'
const SP = '/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/'

const TASK = `You are called as the implementer of this project, for a SECOND, SMALL correction round of the last task of milestone M3, "Rules and shipped cell types" (the rules apply Arnaud's answers J1, J2 and J4: decision D39 of docs/step-7/decisions.md).

You are NOT given a new worktree. Work in the existing worktree of the branch: ${WTREE} (branch worktree-wf_5516d01e-e1a-1, last commit 55c0a6d; main is at b0aab8a and is an ancestor of the branch, so your first check passes there). You are the one owner of that branch, with the same files as before: docs/step-7/rules.md; lib/rules/**; test/rules/**; lib/data/repositories/run_closer.dart and test/data/repositories/**. Run every command from that folder.

YOUR SCRATCH FOLDER, yours alone: ${SP}m3-j-corrections-2 (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT}. Read only: the probes of the reviewer of the first correction round in ${SP}rv-j-corr.

The rules of the task still hold (${ROOT}/tools/workflows/m3-j-answers.js and m3-j-answers-corrections.js, files of the main checkout, read only): new commits on that branch only (never amend, never a merge, never a push); no domain value in lib/rules; schema version 1, the hash form and the kept file are closed; docs/content/** is not yours and docs/content/cell-types.md keeps the sha256 b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052; every row of a decision table has its line in rules.md and in its test; every quotation is found word for word; an engineering point is a decision of yours, never a question for Arnaud (decision D20); tools/check.sh must exit 0 and "python3 -I tools/gate.py M3" must print "49 requirements, 0 not proven" before you report.

A reviewer ran the first probes again on 55c0a6d: its verdict is "merge", every finding of the first round is closed, and it left seven numbered points. Its report is a file of the MAIN checkout, read only: ${REV}j-answers-correction-review.md (section "Does not block the merge"). Read each point whole. Correct exactly these, and nothing else:

1. Its point 1 (a defect): an open duration beside a short role, when the general rule of the open duration CANNOT BE READ (absent, or of another form): today nothing is said, so the recorded warning reads as the level of every answer, which is false (D37 (d): under the answers where that role is short, the level cannot be told). Give an entry "not judged" for it, as your own decision 9.48 and row R11.56 already do for a default that cannot be read; the mirror case too (the pre-breathe's duration open with GR10 unreadable). A row for each.
2. Its point 2 (a missing test): a negative check with NO duration, held short, takes the default of its general rule (REQUIREMENTS.md: "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."; decision D39 (1)): a row for the negative check and a row for the positive check; the reviewer's fault F2'' (never a default for a time held) must fail them.
3. Its point 3 (a missing test): the warnings of GR7 and GR12 are given ONCE per cell also for a cell of an unknown type, and for a cell whose values froze two types, when two values are about that cell: a row for each; its fault M1 must fail them.
4. Its point 4 (wording): row R11.55 and decision 9.53 say that the format refuses a row with more open roles than it has roles; the decoder refuses only a role written twice, so a draft can hold that shape: say what is true (a draft may hold it; every answer is then judged and the highest level taken). No change of the decoder: lib/data/format is not yours.
5. Its point 5 (two choices with no test): a row for "at equal levels the rule of the check keeps the key" ([negative check, pre-breathe] both short, equal levels), and a row for "one entry per question" with two open durations of one rule; its faults M6 and M8 must fail them.
6. Its point 6 (it was sent to M6, and is cheap now): resolveDuration and timeToReachAs disagree on a row [negative check, pre-breathe] with one default duration without a role: asked for the pre-breathe, resolveDuration must answer as timeToReachAs does (no duration), so that a timer screen and the record cannot disagree; a row in the table of resolveDuration, and the sentence in rules.md 2.6 and R11 rule 1 where milestone M6 will read it.

NOTHING THAT WAS RIGHT MAY MOVE: run again, from copies in your scratch folder, the recomputed cases of /tmp/claude-1000/rc-m3-code (0 differences) and the probes on real values of ${SP}rv-j-corr/dom (or ${SP}rv-j-domain/copy/test/probe): their outputs on your last commit must be identical, line for line, to their outputs on 55c0a6d; explain any line that differs.

FOR EACH POINT, the fault named by the reviewer (or one of yours where it names none), made in a copy in your scratch folder: say what the test printed.

Final report, short: tools/check.sh (last lines, exit code); "python3 -I tools/gate.py M3"; the commits; git status --short; "sha256sum docs/content/cell-types.md"; one line per point 1 to 6 (corrected: the commit and the row; or not corrected: why); the rows changed and added; the faults and what each printed; the probes rerun; "Decisions taken"; API changes for M6 if any; "What I did not do"; "Questions for Arnaud" or "none".`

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
const result = await agent(TASK, { label: 'implementer: M3, the second small correction round', phase: 'Correct', agentType: 'implementer', schema: SCHEMA })
return result
