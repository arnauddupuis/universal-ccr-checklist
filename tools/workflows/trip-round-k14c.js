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
  name: 'trip-round-k14c',
  description: 'A last small correction of K14 in its worktree (decision D105): the layer of the notifications must not cancel a shown summary while a child of its group is due (its alarm may be posting it at that instant: Android would remove the child that is being posted and its sound); two tests that the review of K14b asked. One implementer, one reviewer. Two agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'no cancel of a shown summary while a child is due; two tests' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main, k14, worktree, branch }   main: the commit of main K14 was cut from; k14: the last commit of K14b; worktree, branch: those of K14, where this round continues

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and uses the application on his phone (Android 16) before his dives. The alert at the end of a timed test is a NOTIFICATION, and nothing else sounds or vibrates (REQUIREMENTS.md line 92). On Android 16 the SECOND notification of the application left in the shade is silenced (decisions D102 (c), D103, D104 of docs/step-7/decisions.md; docs/step-7/k14-research.md: the source of Android 16, with files and lines). The rounds K14 and K14b (their briefs: the constants SPEC of tools/workflows/trip-round-k14.js and trip-round-k14b.js; their reports ${M5}round-k14-report.md and ${M5}round-k14b-report.md) put every notification of the application in a group of its own kind with the summary of that group, in lib/platform/notifications, and made the layer never cancel a summary while a child of its group is in the shade; they are on the branch ${args.branch} (commits ${args.main}..${args.k14}), NOT on main. THE REVIEW OF K14b (${M5}round-k14b-review.md: READ IT WHOLE) says "merge" and leaves, under "Should be corrected", ONE WAY STILL OPEN for the application to take the end of a timer out of the shade, S-A: with no child counted in the shade, planSummary cancels a shown summary; if the alarm of the summary has just posted it and the alarm of the child posts the child at that instant (the two ring together), Android cancels the child that is being posted, and its sound. An operation of the layer runs whenever the application comes to the front or a button of a timer is pressed: a diver who picks up his phone as a timer ends would lose its alert. Decision D105 (READ IT) takes that correction before the device run: this round, K14c, in the same worktree.`

const SPEC = `WHAT IS BUILT (decision D105; the review of K14b, "Should be corrected" S-A, S-B, S-C, S-D):
(a) NO CANCEL OF A SHOWN SUMMARY WHILE A CHILD OF ITS GROUP IS DUE. In planSummary (lib/platform/notifications/notification_groups.dart): with no child counted in the shade, a shown summary is NOT cancelled while a pending child of its group has a moment that is not after "now" plus a margin (that child is due: its alarm is ringing or about to; the plugin's list of pending entries still holds it until its receiver has run): the summary is left; the next tidy (a start, a later operation) removes it once no child is pending at or before now and none is shown. THE MARGIN: a named constant with its comment (the two alarms of one instant are delivered one after the other, and an exact alarm may be delivered a little late: choose a margin of some seconds on both sides of "now" and say why; nothing about Android from memory: what the source or the research does not say is "not sourced" and goes to the device tester). The clock is the one the layer is given (a test controls it). TESTS, through the interface, on the fake and on the simulated Android side of test/platform/notifications/notifications_test.dart: the summary of a timer is shown (its alarm rang), the child is still pending at the moment "now" (its alarm has not run yet), and an operation of the layer runs (a start; the cancel of another key; a schedule of another timer): the summary is NOT cancelled (summaryCancels empty); then the child is posted: it is in the shade with its summary; later, the child swiped away and nothing pending: the next operation removes the lone summary. The same for a cell reminder. And the pure test of planSummary: the states (no child shown; summary shown; a pending child before now by more than the margin, inside the margin on each side, after it) against cancel or not. FAULTS (each must fail a test; quote what it printed): the condition removed (the summary cancelled while a child is due); the margin on one side only.
(b) THE FAKE'S GUARD (S-B): a test of lib/platform/notifications/fake_notifications.dart that fails when its cancel() no longer refuses a key of the summary range; or make the fake's cancel of a summary key cascade as the simulated Android does and say which you chose.
(c) "A PENDING SUMMARY LEFT ALONE RINGS WHILE A CHILD IS SHOWN" (S-C; probe P2 of that review) as a test of the contract: a first child shown, a second pending and then stopped, the left summary fires: the child and the summary are still shown, summaryCancels is empty.
(d) docs/step-7/cell-reminders.md, section 8: what the code does after this round; and the sentence on two alarms set with the same PendingIntent now cites the lines that the review gives (S-D), after you have checked them or marked them "as the review of K14b quotes them".
NOT IN THIS ROUND: anything else: the groups, their keys, the details of a child and of a summary, when a pending summary is moved or left; no manifest; no permission; no text.`

const FIX = `You are called as the implementer of this project, to CONTINUE ONE ROUND in the worktree where it was built: K14c (decision D105 of docs/step-7/decisions.md: read D103, D104 and D105 whole).

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.k14} (the rounds K14 and K14b, by other implementers, which have finished: tools/check.sh passed there on that commit, so its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under ${args.worktree}. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.k14}) and "git status --short" (empty): if one differs, STOP and report. main has moved on since ${args.main} with documents only: read the decisions and the review with "git show main:<path>". You commit on that branch only, new commits. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k14c (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it (for the faults); delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree: never two at the same time, and change no file while one runs). NOTHING ABOUT ANDROID FROM MEMORY: a sentence about what Android or the plugin does is taken from docs/step-7/k14-research.md, from the review of K14 (which quotes its lines of the source) or from the source of the plugin on this machine (~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/), with the file and line; where none says, write "not sourced" and build the side that the device can check. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/platform/notifications/** ; test/platform/notifications/** and the tests that follow (each changed line listed with its reason); docs/step-7/cell-reminders.md.

${SPEC}

Final report: tools/check.sh on your last commit (last lines, exit code); your commits; git status --short; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.k14} HEAD" whole; a sentence of the brief or of the review that the code or the source proved false, FIRST; each letter (a) to (d): done (commit, tests, each fault and what it printed) or not done and why; for (a): the margin and why; every place of the layer that can still call the plugin's cancel on a summary key, with the condition under which it does; "NOT SOURCED" (every sentence about Android or the plugin that you could not source, and what the device must check for it); "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K14c, on top of K14 and K14b (already reviewed: ${M5}round-k14b-review.md, "merge"). ${SITUATION}

If you say "merge", the commit ${fix.end_commit} goes to a device run and then becomes the next package that Arnaud installs during his trip. Say "do not merge yet" for anything that could make an end of a timer or a cell reminder NOT be posted, be posted twice, lose its sound, or be taken out of the shade by the application before the diver has seen it; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${args.branch}); K14c is "GIT_OPTIONAL_LOCKS=0 git diff ${args.k14} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k14c (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING ABOUT ANDROID FROM MEMORY: a claim is checked against docs/step-7/k14-research.md, the lines that the reviews of K14 and K14b quote, or the source of the plugin on this machine; what no source says is "not sourced" and goes to the device tester.

${SPEC}

YOUR LENS: (1) S-A IS CLOSED: by your own probes on the simulated Android side: the summary posted by its alarm, the child still pending and due, and each operation of the layer in turn (start, the resume pass, the cancel of another key, a schedule, a show of another child): no cancel of the summary; then the child arrives and stays. The two faults of letter (a) planted. (2) THE MARGIN DOES NO HARM: a summary is still removed when it is truly alone (no child shown, none due): after how long, by which operation; can a lone summary stay for ever (no later operation)? A child scheduled far ahead does not keep a lone summary. (3) NOTHING OF K14b MOVED: its tests pass unchanged; the layer still never cancels a summary while a child is shown. (4) Letters (b), (c), (d): done; the fault of each fails. (5) NOTHING ELSE CHANGED: every hunk belongs to a letter; every changed line of an existing test with its reason. (6) Four faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER" (what only a device can settle, as a state, an action and a sign to read); "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER OF K14c (trust none of its claims):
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
const fix = await agent(FIX, { label: 'implementer K14c: no cancel of a shown summary while a child is due', phase: 'Round', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K14c', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { fix, review: rv }
