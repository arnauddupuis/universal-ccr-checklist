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
  name: 'trip-round-k21',
  description: 'Round K21, the last points kept about the alerts of the timers (decision D126 (b)): a closing whose saves partly fail leaves no alert for a stopped timer; the settings screen keeps saying that Android silenced the channel of the new alerts; two guards get their test; a refusal box no longer jumps into view when it is built again. One implementer in a worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Round', detail: 'four letters' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in your worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, runs the application on his phone (Android 16). THE ALERT AT THE END OF A TIMED TEST IS WHAT A DIVER RELIES ON (REQUIREMENTS.md line 92, FIELD-44): a notification set as an exact alarm, on the channel of his choice. The rounds K14 to K20 made it ring once, at its moment, on the right channel, and never for a timer that is stopped or a checklist that is closed. Decision D126 (b) of docs/step-7/decisions.md (READ THE ROW WHOLE, with D119, D124) lists what the last review kept: READ docs/step-7/reviews/m5/round-k20-review.md ("Should be corrected", S1 to S3 and what follows) and round-k20-report.md ("FOR THE MAIN SESSION" and the sentence the code proved false), and docs/step-7/reviews/app-texts-1/corrections-review.md, S6. FIRST verify each point in the code, with file and line; a point that no longer stands is reported and not touched.`

const SPEC = `WHAT IS BUILT:
(a) A CLOSING WHOSE SAVES PARTLY FAIL LEAVES NO ALERT FOR A STOPPED TIMER (the corrections review, S6; the K20 report, "FOR THE MAIN SESSION"): when the closing of a checklist (the abort confirmation; the complete button and the cancel if they share the path: check each) stops several running timers and ONE save fails after others succeeded, the timers whose stop was saved are stopped, and their alerts must be taken off: today nothing takes them off and the join leaves them (this process asked for them): the phone can alert for a timer that the screen shows stopped. Build the smallest change that holds: after such a failure, the alerts of the timers that ARE stopped are taken off (those still running keep theirs), and what the dialog says is true (the texts TX607 and TX686 of docs/content/app-texts.md exist: say which one is shown in that case and why it is true; NO text changes and none is added: if neither is true, STOP on that point and report). Tests on the real database: two timers running, the save of the second failing: the first is stopped with its time held saved once and NO alert pending for it; the second still runs and keeps its alert, and rings once at its end; the same with the abort retried and succeeding.
(b) THE SETTINGS SCREEN AFTER A FAILED READ OF THE KEPT CHOICE (the K20 review, S3): the screen shows no choice as chosen (K20), but it must STILL read and say the state of the channel that every NEW alert goes to (the default channel): when Android has turned off its sound or its vibration or lowered its importance, the existing lines say so (the texts of K19: no new text); and the comment and the sentence of docs/step-7/cell-reminders.md that the review calls false are made true.
(c) TWO GUARDS GET THEIR TEST (the K20 review, S1 and S2): the fourth way of forgetting (a read of the phone's permissions that THROWS): the adopted alert keeps its channel; the shade guard of the pass at the start: a key both pending and in the shade is left (and say in the test's comment what the review notes: in that one case an alarm of a closed checklist stays; the rule of D108 (c), never the shade, chose it). Each test fails on the fault the review planted.
(d) A REFUSAL BOX IS NOT BROUGHT INTO VIEW AGAIN WHEN IT IS ONLY BUILT AGAIN (the K20 report: on the screens of a cell, a box that leaves the built part of the list and is built again by a scroll jumps into view): the box is brought into view at the end of a write, as K19 built it, and never because the list rebuilt it. A test on a window of the size of a phone at the largest text size: refusal, scroll to the top, scroll back down slowly: no jump.
NOT IN THIS ROUND: anything a diver reads; the margin and an alert posted by the application itself (D112 (c)); the vibration-only channel (D119 (d)); what the record of an aborted checklist says of a timer the abort stopped (asked of Arnaud: FU11); REQUIREMENTS.md; the content sheets.`

const RULES = `RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the seams not changed in meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree before you report). A new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write"). EVERYTHING K14 TO K20 HOLD STAYS: their tests unchanged, or each changed line listed with its reason. Nothing about rebreathers, cells or procedures from your memory; NOTHING ABOUT ANDROID FROM MEMORY (docs/step-7/k14-research.md, docs/step-7/cell-reminders.md, the device reports, the plugin's source in ~/.pub-cache, with file and line; else "not sourced"). A point of engineering is a decision you take and list (decision D20).`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), for ONE ROUND, K21, in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch trip-k21 ("git checkout -b trip-k21") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0), and change no file while it runs.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k21 (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it (for the faults you plant); delete it at the end.

${SITUATION}

${RULES}

YOUR FILES: lib/ui/run_closing/**, lib/ui/run/run_join.dart and lib/ui/common/** for letter (a); lib/ui/settings/**, lib/data/settings/**, lib/startup/timer_alerts_wiring.dart for letter (b); lib/ui/cells/cell_parts.dart for letter (d); the tests of the letters; docs/step-7/cell-reminders.md, docs/step-7/shell-settings.md. No ARB file, no block of docs/content.

${SPEC}

Plant at least five faults in a copy and report which test fails for each (the alerts of the stopped timers left after a partial failure; the alert of the timer still running taken off; the state of the default channel not read after a failed read; the box brought into view at every build; one of the review's two faults for letter (c)).

Final report (the field "report", plain text): a point or a sentence of this brief or of a review that the code proved false, FIRST; the first tools/check.sh and the one on your last commit (last lines, exit codes); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; each letter: done (commit, tests, each fault and what it printed) or not done and why; for (a): what the dialog does, step by step, and what reaches the phone, in each case; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (none is expected). "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE ROUND, K21, that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k21 (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (your probe tests inside that copy, written with the file tools); delete it at the end. You start no device. Nothing about Android or diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE IMPLEMENTER WAS ASKED TO BUILD:
${SPEC}

If you say "merge", this goes to main and into the next package that Arnaud installs. Say "do not merge yet" for: any path of a closing (abort, complete, cancel) where an alert is left for a timer that is stopped, or taken off for a timer that still runs, or where an end of a timer is lost or rings twice (your own probes on the real database with a controlled clock: two and three timers; the first save failing, the middle one, the last; the closing retried; the dialog left with "Back to the checklist": what the run screen shows and what the phone will do); the dialog telling something false; a text a diver reads changed, or a block of the sheet changed; a K19 line of the settings screen lost or shown in a state where the application did not read it; a scroll that hides the button the diver touched, or a box that is NOT brought into view at the end of a write (the tests of K19 and K20: unchanged); a test of an earlier round weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) each point the implementer says no longer stood: verify it; (2) letter (a) by your probes; (3) letter (b): each state of the default channel after a failed read; (4) letters (c) and (d): each test fails on its fault; (5) "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit} -- test integration_test" hunk by hunk; every hunk of the whole diff belongs to a letter; (6) five faults of your own: which test fails for each, or none; (7) what a device must show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes, case by case; your faults and what caught each; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Round')
const fix = await agent(FIX, { label: 'k21:implementer', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`K21: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'k21:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, branch: fix.branch, worktree: fix.worktree, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }