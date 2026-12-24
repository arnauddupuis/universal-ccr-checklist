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
  name: 'm4-wave-3-hi-corrections-2',
  description: 'Milestone M4, third wave, tasks H and I: the end of the correction round that a clear of the context cut (decision D56): two implementers on Opus 5.5 at the same time, each back in the worktree of its branch, checking what the first agent committed and finishing it',
  phases: [
    { title: 'Finish', detail: 'H: the settings and the editor of the levels; I: the units, the cells and the two date fields' },
  ],
}

// args: { h, i }: the head of each branch at this launch (main, 4c0b1b0, merged into both).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const FIRST = 'tools/workflows/m4-wave-3-hi-corrections.js'

const COMMON = (letter, constant, worktree, branch, head, first, scratch, state) => `You are called as the implementer of this project, to FINISH THE CORRECTION ROUND of task ${letter} of the third wave of milestone M4, "Units, cells, settings". Another implementer did this round until its session was cut, close to its end: it committed its corrections one by one and wrote NO report. You check what it left, finish what is missing, and write the report of the whole round.

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${worktree} (branch ${branch}, at ${head}; main is an ancestor of it; the round started from ${first}). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change. New commits only: never amend, never a merge, never a push, and no git command that rewrites a file (no checkout of a file, no restore, no stash, no reset: to undo an edit, edit the file back). Commit as soon as a correction stands. A new checkout has no generated code, but this worktree has already run tools/check.sh.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (it holds the logs, the fault scripts and one copy of the project of the first agent; use them). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished. THE COPY OF THE PROJECT IN ${scratch}/copy MAY STILL HOLD A PLANTED FAULT of a run that was cut: bring it back to the state of your worktree (rsync of lib and test from the worktree, with --delete, or compare with diff -r) before any run in it.

YOUR SPECIFICATION is the brief that the first agent was given, which you read whole, as text, in your worktree: ${FIRST}, its constant COMMON (the rules: what to read first, DECISION D56 of docs/step-7/decisions.md with D44 and D51 to D55, the reviews, the probes of the reviewers under ${SP}rv-*, what each correction must come with, the final report) and its constant ${constant} (YOUR FILES and THE CORRECTIONS, numbered). Everything it says holds, except what it says of the starting state (the tree is not clean, see below; the check of the start was already run).

THE STATE YOU FIND. ${state}

WHAT YOU DO, in this order:
1. Read D56 and the reviews, then "git log --oneline ${first}..HEAD" and the diff of each commit of the round. For EACH numbered correction of the brief, decide by the code and the tests, never by the title of a commit: done as D56 says, done in part, or not done. The notes of the first agent (${scratch}/interrupted-agent-notes.md) and its logs are leads, not proofs.
2. Finish what is missing or done in part, each with a test that fails without it.
3. For each correction, the fault or the probe that its reviewer named must fail a test NOW: run it again in the copy of your scratch folder (the scripts of the first agent can be reused once you have read them) and keep what each printed. A fault that no test fails is either corrected by a test, or explained in the report (why it cannot fail, or why it is outside D56).
4. tools/check.sh must exit 0 on your LAST commit, with a clean tree ("git status --short" empty), before you report. Then the line of "python3 -I tools/gate.py M4".

FINAL REPORT (the report of the WHOLE round, the first agent's commits included, since nothing else will tell the reviewers what was done): tools/check.sh (last lines, exit code); the line of the gate; the commit the round started from (${first}) and each commit of the round, marked "first agent" or "mine"; git status --short; each numbered correction: done (commit, test, what the fault or the probe printed) or not done and why, and for a correction of the first agent, what YOU checked of it; the table of every text that changed or is new, in the five languages, before and after; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.
`

const H = COMMON('H (the settings and the editor of the levels)', 'H', WT + 'wf_783ee934-979-1', 'worktree-wf_783ee934-979-1', args.h, '9ce482c', SP + 'm4w3-h',
  `The first agent made ten commits, d555197 to b07f1a3 (corrections 9, 4, 1, 5 for the settings, 8, 3, 2, 5 for the levels, 6, 7, by their titles); the main session then merged main (one line of documents: a content sheet, nothing of yours). ONE FILE IS NOT COMMITTED: test/ui/levels/level_texts_test.dart holds a new test ("the condition of a level of millivolts or percent follows the side and the edge that the file gives"), written by the first agent just before it was cut: read it, run it, keep and commit it if it is sound and say which fault it holds, or edit it out and say why. A whole run of tools/check.sh ended at exit 0 at 08:14 (${SP}m4w3-h/c-end.log), BEFORE that test and perhaps before the last commit: it proves nothing of the present tree. The fault runs were cut: ${SP}m4w3-h/faultrun/h.out (the faults of the first review of H, on the corrected code; M13 and N15 passed every test there: look at what the review of H said of each, and whether the uncommitted test is the answer to one of them), a11y.out (FH1 to FH9, written after the agent's last message: the run may be incomplete, and there is no "done" file), extra_faults.py (not run, or cut). ${SP}m4w3-h/round-faults.md is the first agent's own list of the fault of each correction and what it printed; texts-table.md is its table of the texts, to check against the five files of lib/l10n as they stand. The branch of task I that is in your worktree is its state BEFORE its own correction round: its files are not yours, as the brief says.`)

const I = COMMON('I (the units and the cells)', 'I', WT + 'wf_783ee934-979-2', 'worktree-wf_783ee934-979-2', args.i, '04a2462', SP + 'm4w3-i',
  `The first agent made two commits: ee20874 (by its title: the date fields read by their name, neutral errors that wrap, heads read in order, labels with their context, buttons that show a running save, one text per sentence: corrections 1 to 6) and d90d3da (the tests the reviews showed missing: correction 7); the main session then merged main (one line of documents: a content sheet, nothing of yours). The tree is clean. A whole run of tools/check.sh ended at exit 0 at 08:03 (${SP}m4w3-i/check-d56-1.log); whether it ran on d90d3da is for you to see: run it again on your last commit in any case. The agent was then on correction 8, running the probes of the reviewers again: ${SP}m4w3-i/probe-cell-dates-d56.txt was found identical to the reviewer's ${SP}rv-hi-domain/probe-cell-dates.txt (check it again). THE ONE OPEN POINT OF SUBSTANCE: the reviewer's probe of the typed dates (CELLS, point 1; ${SP}m4w3-i/rv/zz_probe_typed_dates_test.dart, copied into ${SP}m4w3-i/copy/test/) first hung or timed out around its case 9, at the save; the agent then added print lines to the copy of the probe, and the last log (${SP}m4w3-i/typed.log) shows the 20 cases ending. You settle what happened: did the probe as the reviewer wrote it stop ending because of correction 4 (a button that shows a running save, which a "pump and settle" waits on for ever; or a save that no longer ends in some case, which would be a defect of the round), and does each of its 20 cases give TODAY exactly what the review of the cells recorded (the typed date is the date stored and the date counted from)? Say case by case what differs, if anything; if the screen has a defect, correct it with a test in the repository; if only the probe had to change, say which lines and why, and leave the changed probe in your scratch folder for the reviewer. Because the two commits are large, your reading of them against corrections 1 to 7, point by point of D56, is the main part of your work: the faults FI1, FI3, FI9, FI10, FI11, FI12, FI13 of the accessibility review, O14 and M8, must each fail a test now, or you say why one cannot.`)

const SCHEMA = {
  type: 'object',
  properties: {
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    advisor_called: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report of the round, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}

phase('Finish')
const [h, i] = await parallel([
  () => agent(H, { label: 'implementer H (end of the corrections): the settings and the editor of the levels', phase: 'Finish', agentType: 'implementer', schema: SCHEMA }),
  () => agent(I, { label: 'implementer I (end of the corrections): the units, the cells, the two date fields', phase: 'Finish', agentType: 'implementer', schema: SCHEMA }),
])
return { h, i }
