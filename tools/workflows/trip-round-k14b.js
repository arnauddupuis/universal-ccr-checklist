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
  name: 'trip-round-k14b',
  description: 'The correction round of K14 in its worktree (decision D104): the layer of the notifications must never cancel the summary of a group while a child of that group is in the shade (Android then removes every child and stops its sound); the reminders scheduled by the package before; then a reviewer. The device run and the package follow in the main session. Two agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'no cancel of a summary while a child is shown; the fakes model the cascade' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main, k14, worktree, branch }   main: the commit of main K14 was cut from; k14: the last commit of K14; worktree, branch: those of K14, where this round continues

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and uses the application on his phone (Android 16) before his dives. The alert at the end of a timed test is a NOTIFICATION, and nothing else sounds or vibrates (REQUIREMENTS.md line 92). On Android 16 the SECOND notification of the application left in the shade is silenced (decisions D102 (c), D103 and D104 (d) of docs/step-7/decisions.md; docs/step-7/k14-research.md: the source of Android 16, with files and lines: READ IT). The round K14 (its brief: the constant SPEC of tools/workflows/trip-round-k14.js; its report ${M5}round-k14-report.md) put every notification of the application in a group of its own kind with the summary of that group, in lib/platform/notifications; it is on the branch ${args.branch} (commits ${args.main}..${args.k14}), NOT on main. ITS REVIEW (${M5}round-k14-review.md: READ IT WHOLE) says "do not merge yet" for ONE thing, M1: the layer moves a pending summary by CANCELLING its key and posting it again, and on Android a cancel of a group summary by its application removes EVERY child of the group from the shade and stops the sound and the vibration of the one that is alerting: a diver who stops a second timer or presses "Run again" would lose the notification of the first timer, and its sound if it had just begun. Decision D104 (READ IT WHOLE) decides the correction: this round, K14b, in the same worktree.`

const SPEC = `WHAT IS BUILT (decision D104, letters (a) to (c); the review of K14, M1, its "Recommended correction" 1 to 6, and S1, S3):
(a) NEVER A CANCEL OF A SUMMARY KEY WHILE A CHILD OF ITS GROUP IS IN THE SHADE. (1) The layer never calls the plugin's cancel on a summary key while it counts a shown child of that group. (2) A pending summary is MOVED by scheduling it again under the same key (the plugin replaces the stored entry by its id and the alarm keeps its request code: FlutterLocalNotificationsPlugin.java lines 748 to 754 and 898 to 910, as the review says: VERIFY both in the source of the plugin on this machine and quote the lines). (3) A pending summary that is no longer needed while a child of its group is shown is LEFT ALONE: when it rings it posts the summary again, muted by its alert behaviour "children"; the next tidy (a start, a cancel when no child is shown) removes a lone summary. (4) A summary, shown or pending, is cancelled ONLY when no child of its group is shown. (5) cancelAll is unchanged (it is meant to remove everything). (6) THE FAKES MODEL THE CASCADE: in the fake of the Android side of test/platform/notifications/notifications_test.dart and in lib/platform/notifications/fake_notifications.dart, a cancel of a summary key removes the shown children of its group (as Android does: k14-research.md and the review, M1, with the lines of NotificationManagerService.java): so a test FAILS on today's code of K14 before you correct it: show that first (quote what it printed), then correct. TESTS, through the interface, for the timers AND for the cell reminders: a child shown and another child pending, the pending one cancelled (a second timer stopped; a cell changed): the shown child is still in the shade, the summary is still shown, nothing was cancelled under the summary key; "Run again" on a second timer while the notification of a first is shown: the same; a child shown, the EARLIEST pending child cancelled, a later one stays pending: the pending summary is now for the later moment and the shown child is untouched; start with a shown child, its summary shown and no pending child: nothing cancelled; start with a lone summary (no child shown, none pending): it is removed; a pending summary left alone rings while a child is shown: the summary is posted again and no child is lost. FAULTS (each must fail a test; quote what it printed): the cancel of the summary key back in the move; the cancel of a shown summary while a child is shown; the cascade taken out of the fake of the Android side (then the tests of this letter must NOT be able to pass for the wrong reason: say what happens).
(b) THE REMINDERS THAT THE PACKAGE BEFORE SCHEDULED (the review, S1): they are in the store of the plugin with the details of before (no group). VERIFY IN THE CODE (lib/reminders/**, lib/startup/cell_reminders_wiring.dart or where the pass of the scheduler runs) whether a pass at the start of the application SCHEDULES AGAIN what is already pending under the same key (the device test of the gate of M4 prints "scheduled: 1" at the start that follows a restart: docs/step-7/m4-device-run-2.md): if it does, every pending reminder takes its group and its marked payload at the first start of the new package: write the test that holds it (a pending entry of the old form, with a plain payload and no group, then one pass of the scheduler: it is replaced by an entry of the new form, and its summary is pending), in the files of the layer and of test/reminders if the test belongs there; if it does NOT, change nothing outside lib/platform/notifications and say it FIRST in your report, with what a pass would have to do.
(c) THE DOCUMENTS: docs/step-7/cell-reminders.md, section 8, says what the code does after this round (when a summary is cancelled, moved, left), and one line on the alarms that each alert now takes (the review, S3, with its lines of the source); the header procedure of integration_test/timer_background_test.dart gains the cascade as a thing for the device to read (the notification of a first timer left in the shade; a second timer stopped, then "Run again": the first notification is still there with its group; the same within two seconds of the first end: its alarm vibration is not cut).
NOT IN THIS ROUND: anything else: the groups, their keys, the details of a child and of a summary do not change; no manifest; no permission; no text.`

const FIX = `You are called as the implementer of this project, to CONTINUE ONE ROUND in the worktree where it was built: K14b (decision D104 of docs/step-7/decisions.md: read D103 and D104 whole).

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.k14} (the round K14, by another implementer, which has finished: tools/check.sh passed there on that commit, so its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under ${args.worktree}. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.k14}) and "git status --short" (empty): if one differs, STOP and report. main has moved on since ${args.main} with documents only: read the decisions and the review with "git show main:<path>". You commit on that branch only, new commits. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k14b (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it (for the faults); delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree: never two at the same time, and change no file while one runs). NOTHING ABOUT ANDROID FROM MEMORY: a sentence about what Android or the plugin does is taken from docs/step-7/k14-research.md, from the review of K14 (which quotes its lines of the source) or from the source of the plugin on this machine (~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/), with the file and line; where none says, write "not sourced" and build the side that the device can check. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/platform/notifications/** ; test/platform/notifications/** and the tests that follow (each changed line listed with its reason); test/reminders/** for letter (b) if its test belongs there; docs/step-7/cell-reminders.md; the header of integration_test/timer_background_test.dart.

${SPEC}

Final report: tools/check.sh on your last commit (last lines, exit code); your commits; git status --short; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.k14} HEAD" whole; a sentence of the brief or of the review that the code or the source proved false, FIRST; each letter (a) to (c): done (commit, tests, each fault and what it printed) or not done and why; for (a): the test that failed on the code of K14 and what it printed; every place of the layer that can still call the plugin's cancel, with the condition under which it does; for (b): what you found, with the file and line; "NOT SOURCED" (every sentence about Android or the plugin that you could not source, and what the device must check for it); "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read the round K14 WITH ITS CORRECTION K14b. ${SITUATION}

If you say "merge", the commit ${fix.end_commit} goes to a device run and then becomes the next package that Arnaud installs during his trip. THE ALERT OF A TIMER IS WHAT A DIVER RELIES ON: say "do not merge yet" for anything that could make an end of a timer or a cell reminder NOT be posted, be posted twice, be posted without its sound and vibration where it had them, be taken out of the shade by the application before the diver has seen it, or leave the scheduler of the reminders or the timer alerts counting a notification that is not theirs; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${args.branch}); K14b is "GIT_OPTIONAL_LOCKS=0 git diff ${args.k14} ${fix.end_commit}"; the whole round is "git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k14b (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING ABOUT ANDROID FROM MEMORY: a claim about Android or the plugin is checked against docs/step-7/k14-research.md, the lines of the source that the review of K14 quotes, or the source of the plugin in ~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/ ; you may fetch the same files of the Android Open Source Project (android.googlesource.com, the branch android16-release) to check a line; what no source says is "not sourced" and goes to the device tester. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

YOUR LENS: (1) M1 IS CLOSED: every call of the plugin's cancel and cancelAll in lib/platform/notifications, with the condition under which it runs: none can run on a summary key while a child of its group is shown; the probes P1, P2, P3 and P6 of the review of K14 (${M5}round-k14-review.md), run again: what they give now. The fake of the Android side models the cascade: plant the cancel back and see the tests fail. (2) EVERY PATH AGAIN, by your own probes through the interface on that fake, for the timers and for the reminders: a timer ended in front (show) while another is pending; a timer stopped, "Run again", two timers ending one after the other, a third started; the closing of a run (cancelAll): what a diver loses from the shade and whether that is what it was before K14; a cell changed with reminders shown and pending; a reminder that rings months later while its pending summary was moved or left; the start of the application in each of these states; the summary that rings alone later (posted again, muted): can it ever make a sound, be the only thing in the shade for long, or take a child with it? For each: posted, scheduled, cancelled. (3) THE MOVE BY SCHEDULING AGAIN: by the source of the plugin, does a second zonedSchedule under a pending key replace the entry and the alarm (the lines), in exact and in inexact mode, and when the mode changes between the two? (4) LETTER (b): what the scheduler does at a start with entries of the old form; the test proves it; if the implementer reports that the scheduler does not schedule again, say what a diver gets (reminders of the package before, posted with no group: which of them could be silenced, and is a timer touched: by the source, no: check). (5) THE CHILD IS STILL THE NOTIFICATION OF BEFORE PLUS ITS GROUP (the pin test of K14 unchanged); the summary cannot sound. (6) NOTHING ELSE CHANGED in K14b: every hunk belongs to a letter; every changed line of an existing test with its reason; none weakened. (7) Six faults of your own in what K14b changed; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER" (every claim that only a device can settle, as a state, an action and a sign to read: keep the list of the review of K14 and correct it); "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER OF K14b (trust none of its claims):
${fix.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of your last commit' },
    check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}
const REVIEW_SCHEMA = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}

phase('Round')
const fix = await agent(FIX, { label: 'implementer K14b: never a cancel of a summary while a child is shown', phase: 'Round', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the rounds K14 and K14b', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { fix, review: rv }
