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
  name: 'texts-wave-corrections-2',
  description: 'The corrections of the texts wave continued in their worktree after "do not merge yet": the abort dialog decides whether timers were stopped after the write queue has drained. One implementer in the existing worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Correct', detail: 'the abort dialog and a timer start still in the queue' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { worktree, branch, tip, base }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const DIR = 'docs/step-7/reviews/app-texts-1/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in the worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. The round "texts-wave-corrections" (its brief: the constant SPEC of ${ROOT}/tools/workflows/texts-wave-corrections.js; its report and its review are on main: "git show main:${DIR}corrections-report.md" and "git show main:${DIR}corrections-review.md": READ THE REVIEW WHOLE) is on the branch ${args.branch} (commits ${args.base}..${args.tip}). Its letter (a) makes the abort confirmation truthful when its write fails: with a timer running, the timers are stopped, their alerts taken off, and a failed abort says so with a text of its own (TX686); with none running, nothing is touched and it says "Could not be saved. Nothing changed." (TX607). The review's verdict is "do not merge yet" for ONE point, M1: the dialog reads whether a timer runs BEFORE the write queue of the screen has drained; a timer START still in that queue is not seen, the timer is then stopped by the closing, its alert is NOT taken off, and a failed abort says "Nothing changed": the phone then alerts at the end of a timer that the screen shows stopped, after the diver was told that nothing changed. THE ALERT AT THE END OF A TIMER IS WHAT A DIVER RELIES ON (REQUIREMENTS.md line 92; docs/step-7/cell-reminders.md; decisions D107 to D112, D116, D119).`

const SPEC = `WHAT IS CORRECTED:
(a) M1 OF THE REVIEW: the abort dialog decides whether timers were stopped AFTER the write queue has drained and the closing has done its stops, never from a read made before (the review gives two ways: verify them in the code, choose, state why): a timer started but not yet saved when the abort is confirmed COUNTS; when a timer was stopped: its alerts are taken off at once and a failed abort says TX686; when the read that decides it fails: the safe side (say what you chose and why it loses no alert and tells nothing false). TESTS: the review's probe A as a test on the real database (the repository holds the save of a timer start; the abort is confirmed; the hold is released; the abort fails): TX686 is said, the alerts were taken off before the abort, the time held is saved once; the same with the abort succeeding (one record, the time held once, no alert left); two timers, one saved and one in the queue; no timer at all (TX607, nothing touched, as before).
(b) The review's S1: the test of TX686 staying at a later failure of the same dialog holds it (its fault F3 must be caught).
(c) The review's S3 and S4: the comment of TimerAlertReach.notAvailable says what the screen now says; the description of the key timerAlertChannelName in the five ARB files no longer says what does not hold for a channel that already exists (a description, not a text a diver reads: no block of the sheet changes for it; verify that the tie and the draft-mark tests still pass).
(d) ONE LINE OF THE SHEET, by the main session's decision (D122 (e); the review's S2): in docs/content/app-texts.md, the "Shown" line of the block TX9 gains, at its END, exactly these words after a semicolon and a space: "also on the disclaimer, above its text, in Spanish, German and Polish, with no button (decision D122 (e) of the main session)". NOTHING ELSE of that block changes (its Text, its origins, its "History:" line and its "Arnaud:" line stay character for character), and nothing else of TX1 to TX19. The reading copy docs/step-7/views/app-texts.view.md is regenerated in the same commit.
NOT IN THIS ROUND: the review's S5 and S6 (the main session keeps them); any other text or block.`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), to CONTINUE ONE ROUND in the worktree where it was built, after its review said "do not merge yet" for one point.

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.tip} (tools/check.sh passed there on that commit: its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.tip}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. New commits on that branch only (never amend, merge or push). main has moved on with documents: do not merge it.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}texts-corr-b (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX): an existing test corrected in its wrong lines only, never an assertion weakened; the wall tests never loosened; no wording of a text a diver reads changes in this continuation; tools/check.sh at exit 0 on your last commit with a clean tree before you report. Nothing about Android or diving from memory. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF THE REVIEW ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST. If a test hangs (the first implementer saw test/ui/run/sub_steps_test.dart time out once in a whole check, and not again): run the whole check once more, and report both runs.

YOUR FILES: lib/ui/run_closing/abort_dialog.dart and what it calls for letter (a); the tests of the round; lib/ui/common/timer_alerts.dart (one comment); the description of one key in lib/l10n/*.arb; docs/content/app-texts.md (the one line of letter (d)) and its reading copy.

${SPEC}
Plant three faults (the decision taken again from a read before the drain; the alerts taken off only when the pre-read saw a timer; TX607 said after a timer was stopped) and report which test fails for each.

Final report (the field "report", plain text): a sentence of this brief or of the review that the code proved false, FIRST; tools/check.sh on your last commit (last lines, exit code; any hang); your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.tip} HEAD" whole; each letter: done (commit, tests, faults and what they printed) or not done and why; for (a): what the dialog does, step by step, in each case of the letter; for (d): "GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} HEAD -- docs/content/app-texts.md" whole; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read the CONTINUATION of one round: the commits ${args.tip}..${fix.end_commit} of the branch ${args.branch} (the whole round is ${args.base}..${fix.end_commit}; its first part was reviewed: "git show main:${DIR}corrections-review.md", "do not merge yet" for M1).

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${args.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-texts-corr-b (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (your probe tests inside that copy, written with the file tools); delete it at the end. Nothing about Android or diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE CONTINUATION WAS ASKED:
${SPEC}

If you say "merge", the whole round goes to main, into the next package, and onto the sheet that Arnaud reads. Say "do not merge yet" for: any path of the abort confirmation where an alert of a stopped timer is left pending, an end of a timer is lost or rings twice, or the diver is told something false after a failed abort (the first review's probes A and B again, then: a timer start in the queue whose save then FAILS; a timer stopped by the diver while the dialog is open; the abort retried twice; the dialog closed with "Back to the checklist" after a failure: what the run screen shows and what the phone will do); a block of the sheet changed other than the one line of TX9; an "Arnaud:" or "History:" line changed; a text a diver reads reworded in this continuation; the generated app-texts.json not byte for byte what it was at ${args.base}; a test weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) the probes above; (2) "GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} ${fix.end_commit}" hunk by hunk: every hunk belongs to a letter; the diff of docs/content/app-texts.md is the one line; (3) four faults of your own: which test fails for each, or none; (4) what a device can show of this, and what it cannot.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes; your faults and what caught each; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Correct')
const fix = await agent(FIX, { label: 'corr2:implementer', phase: 'Correct', agentType: 'implementer', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`texts corrections 2: ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'corr2:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }