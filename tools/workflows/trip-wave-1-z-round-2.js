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
  name: 'trip-wave-1-z-round-2',
  description: 'The trip build, wave 1, task Z (the seams): the two contracts that its second review asks for before the merge, by one implementer back in the worktree of the task, then one reviewer on exactly those points. On Opus 5.5.',
  phases: [
    { title: 'Z', detail: 'the holder of the keep-going choice in the slot of the parts; what the second column of the worksheet gives; the whole check on the merge with main' },
    { title: 'Check', detail: 'one reviewer on the two contracts and on the merge with main' },
  ],
}

// args: { main, z }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/wf_7a297838-bd1-4'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const FIX = `You are called as the implementer of this project, for a SECOND SMALL ROUND on task Z of the trip build: THE SEAMS (the interface of the runs repository and its view types, the slot of the timer and worksheet parts, the stubs of the closing, the interface of the timer alerts, a fake; and the pure timer model joined to them). A reviewer read the first round tonight and asks for TWO contracts before the merge. Four implementers are cut from main as soon as this is merged and code against these files without talking to each other: what you write must be exact.

WHERE YOU WORK. You are NOT given a new worktree. Work in the worktree of the task: ${WT} (branch worktree-wf_7a297838-bd1-4, at ${args.z}, a clean tree; main at ${args.main} is merged into it: main gained tonight the cell reminders of milestone M4, with the wall test as they left it, the completion rules and the layer of task L, two changes of REQUIREMENTS.md and of the Sidewinder sheet with their tests). No other agent works in it: if a commit or an edit that is not yours appears while you work, stop and report. YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel", "git branch --show-current" and "git status --short" before any change. New commits only: never amend, never a merge, never a push, and no git command that rewrites a file. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}trip-z. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most one copy of the project in it; delete its build and .dart_tool folders at the end.

READ FIRST, in your worktree: the review, ${M5}wave-1-round-review-z.md (whole: its "must", its "should, tonight", and "FOR THE BRIEFS OF TOMORROW", which says how each task will USE what you write); the report of the round before, ${M5}wave-1-round-report-z.md; decisions D61 (h), (i) and D63 (c) to (e) of docs/step-7/decisions.md; the brief of the task, tools/workflows/trip-wave-1.js (the constants RULES and Z: their rules hold).

THE POINTS:
1. (the review, "Must" 3) FIRST, before any change: run tools/check.sh on the branch as it stands (the merge with main was never checked: main gained the wall test of the cell reminders and the completion rules of task L since the seams were written). Whatever fails is yours to understand and to correct in YOUR files (the seams, the fake, the timer model and their tests); a failure in a file that is not yours: stop on it and report.
2. (the review, "Must" 1) A CARRIER FOR THE "KEEP GOING" CHOICE, in the seam of the parts: the context that the run screen hands to a part gains a holder OWNED BY THE RUN SCREEN (one for the life of the screen of a run), with which a part reads and writes the choice of a step by its key, and from which the join of wave 3 takes the choices of all the steps to settle the timers before a closing. Its doc comment says: who creates it (the run screen), who reads and writes it (the timed step part), who reads all of it (the join, before a closing), that it lives as long as the screen of the run (a row that scrolls away and comes back keeps its choice; a screen left and found again starts with none: decision D61 (h), "keep going lives in memory"), and that a new start of a timer resets the choice of its step. The fake context of the tests has one. A test of the holder; a test that the plain implementation of the slot and the parts' constructors compile and run with it.
3. (the review, "Must" 2) THE SECOND COLUMN OF THE WORKSHEET, whose display is not decided (question Q3 of the cell types sheet; decision D61 (i)): the contract says, in these terms: once the reading it is computed from is typed, the repository gives "a computation not done, which waits for the question", drawn as a dash and ONE line under the table; while that reading is missing it gives "a computation that waits for a reading", drawn as nothing, like every computed cell. The sentence that said "is always this case" goes; the contract test follows.
4. (the review, "Should, tonight") On the slot of a timer alert (or on the view of a timed row): a timed row whose number is null gets no alert. A test of the seams for the value of a row found by its key when that value is on a HEADER row. On the case "the run cannot be read": an abort is offered only when the state of the run it carries is "in progress".
5. (the review, "Thursday", taken now because it costs one line and four implementers would otherwise meet it tomorrow) The view types re-export the timer model WITHOUT the functions that build or settle a timer from a row of the file, so that a screen cannot derive a timer (the compiler holds "a screen never derives a timer"); the repository imports the model directly. Only if the wall test and the analyzer accept it as it is: if it costs more than a line, leave it and say why. The stale sentence of the doc of the change signal ("L may add ...") says what is true.
6. Your report gives AGAIN, whole and corrected, the section "FOR THE NEXT TASKS" of the round before, one part per task (R, S, P, A, G, C, E, H), with the sentences of the review's "FOR THE BRIEFS OF TOMORROW" worked in and the two new contracts: it REPLACES the earlier one and is what tomorrow's implementers read.
For each point: a test that fails without it where a test can hold it. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report (short, but point 6 whole): tools/check.sh (the run before any change; the last run: last lines, exit code); the commit you started from and each commit you made; git status --short; each numbered point: done (commit, test) or not done and why; "FOR THE NEXT TASKS"; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none expected. In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read a SECOND SMALL ROUND on THE SEAMS of the trip build (milestones M5, M6 and M7: decisions D60, D61 and D63 of docs/step-7/decisions.md; the plan is docs/step-7/reviews/m5/trip-build-plan.md, section 4). A reviewer read the first round tonight and asked for two contracts before the merge (docs/step-7/reviews/m5/wave-1-round-review-z.md, in your checkout: read it whole). One implementer did them. Four implementers are cut from main as soon as you say "merge" and code against these files without talking to each other: this is the last look.

Commit to read: ${fix.end_commit} (branch worktree-wf_7a297838-bd1-4, with main at ${args.main} merged into it); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.z} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after: THIS IS THE CHECK OF THE SEAMS MERGED WITH MAIN, which the first review asked for: a failure is said first. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rl-trip-z2 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. Nothing from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

WHAT TO LOOK AT, and nothing wider:
1. The holder of the "keep going" choice: WRITE, in your scratch copy, the three users of tomorrow as throwaway code against it: a run screen that creates it and hands it to every part; a timed step part that reads the choice of its step, writes it, and resets it at a new start; the join, which takes the choices of all the steps and settles the timers before a closing with the function of the timer model, on the three timed rows of the SHIPPED Sidewinder list (R35, R37, R46: build their timers with the model on the shipped files): does it all fit without a change of the seam; does a row that leaves the screen and comes back keep its choice; what does the doc comment leave open.
2. The second column of the worksheet: the two cases as the contract now says them, against decision D61 (i) and the first review's wording; a repository written from the comment alone gives which case when the reading in air is typed, missing, half typed.
3. The three small points (a timed row with no number gets no alert; the value of a header row found by its key; an abort offered only for a run in progress) and the re-export of the timer model without its building functions: each holds, with the test or the compiler error that shows it (in a copy, make a file of lib/ui call the building function through the view types: it does not compile, or the wall refuses it, or neither: say which).
4. The seams merged with main: the wall test as the cell reminders left it accepts every seam; the fake still follows the contract (run its tests); nothing of main's (the completion rules, the reminders) was changed by the round ("git diff ${args.z} ${fix.end_commit} --stat": only files of the seams, the timer model and their tests).
5. The section "FOR THE NEXT TASKS" of the implementer's report, task by task: every sentence against the code; the sentences of the first review's "FOR THE BRIEFS OF TOMORROW" are in it. Write the corrections as sentences ready to paste.
6. Six faults of your own in what the round changed; for each, which test fails, or none.

Your report: tools/check.sh; point by point; then "Must be corrected before the merge" (only what would make tomorrow's tasks build on something wrong), "Should be corrected, can come later" (say where), "FOR THE BRIEFS OF TOMORROW" (corrections, ready to paste, or "none"); "Questions for Arnaud" (or "none"); one line: your verdict, "merge" or "do not merge yet". Keep it short.

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${fix.report}`

const SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean' },
    stopped_on: { type: 'string' },
    report: { type: 'string' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}

phase('Z')
const fix = await agent(FIX, { label: 'implementer Z (second round): the keep-going holder, the second column, the check on the merge', phase: 'Z', agentType: 'implementer', schema: SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }
phase('Check')
const review = await agent(REVIEW(fix), { label: 'reviewer: Z, the two contracts and the merge with main', phase: 'Check', agentType: 'reviewer', isolation: 'worktree' })
return { fix, review }
