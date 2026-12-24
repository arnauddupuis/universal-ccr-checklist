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
  name: 'answers-2026-12-23-settings-correction',
  description: 'The settings track of Arnaud\'s answers (R17, R18) continued in its worktree after "do not merge yet": the choice of the end of a timer is never read from the store on the path of an alert. One implementer in the existing worktree, then one reviewer. Two agents.',
  phases: [
    { title: 'Correct', detail: 'no store read on the path of an alert; the undecided general rule' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { worktree, branch, tip, base }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const RV = 'docs/step-7/reviews/answers-2026-12-23/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const SITUATION = `THE SITUATION. The round builds what Arnaud's answers R17 and R18 of 2026-12-23 settle (decision D117 (b), T1, of docs/step-7/decisions.md: read it with "git show main:docs/step-7/decisions.md | grep '^| D117'"). R17, his words: "either the sound or the vibrations, both cannot be OFF at the same time (but they can be ON at the same time)." R18, his words: "a) Yes (up to 24h). b) Yes (it's his/her responsibility)". THE RULE: an answer covers exactly its question and nothing wider. THE ALERT AT THE END OF A TIMER IS WHAT A DIVER RELIES ON (REQUIREMENTS.md line 92, FIELD-44): it is a notification set as an exact alarm, and the rounds K14 to K18 made it ring once, at its moment (decisions D107 to D112 and D116; docs/step-7/cell-reminders.md). The report of the first implementer and its review are on main: "git show main:${RV}round-1-settings-report.md" and "git show main:${RV}round-1-settings-review.md". The review's verdict was "do not merge yet" for three points (M1, M2, M3) and it lists five to correct later (S1 to S5).`

const SPEC = `WHAT IS CORRECTED:
(a) M1 AND M2 OF THE REVIEW: THE STORE IS NEVER READ ON THE PATH OF AN ALERT. The kept choice (sound and vibration, sound only, vibration only) is read ONCE, at the start of the wiring, into a field; the follower of the choice (the settings screen changing it) updates that field; scheduleEnd and showNow use the field and do NO input or output for the choice; a read that fails or is slow at the start leaves the default of REQUIREMENTS.md line 92 (sound and vibration) and is logged once, and it never delays, cancels or moves an alert: decide and state what happens to an alert asked BEFORE the first read has answered (it must be set at once, on the default channel, and set again on the chosen channel when the read answers only if the rules of K15 to K18 let an alert be set again: more than the margin ahead; otherwise it stays where it is: say what you built and why). NOTHING of K14 to K18 changes in what reaches the phone when the choice is the default: their tests unchanged, or each changed line listed with its reason. TESTS, with a controlled clock, through the real wiring on the fake notifications and on the simulated Android side: the review's probe P1 (an end 1 s ahead, a store read of 1.5 s: the alert is SET and rings once, at its moment); its probe P2 (the choice vibration only, then a store that hangs: the alert stays on the vibration-only channel at the next join); a store that fails at the start; a choice changed while an alert is pending far ahead and while one is pending inside the margin; an alert that has rung is never taken out of the shade by any of it (D108 (c), D110 (b)).
(b) M3: in the rule of the offer to redo the positive check, the diver's delay is used ONLY when the general rule of the shipped content is usable (the review names the function and the lines); with a general rule that is undecided, absent or with decimals, the rows are given back unchanged and there is NO offer, as before the round, whatever the diver set; the assertion of the test the review names becomes "no offer", and the comment says why (an undecided rule still waits for a question to Arnaud).
(c) S1: the settings screen shows THE CHOICE IN FORCE: when a write of the choice failed, the screen opened again does not show one choice while another is in force (the review gives two corrections: choose, state why, test the review's probe P3).
(d) S4: the comment the review names says what the rows carry with a diver's setting and with "off".
(e) THE SENTENCE OF docs/step-7/cell-reminders.md that the review calls false ("never loses an alert" on a path that could lose one) is made true for what is built now.
NOT IN THIS ROUND: S2 (it waits for a device run), S3 (the header of tools/content/tests/app_texts_keys_without_block.txt: the main session rewrites it; do not touch that header), anything else.`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), to CONTINUE ONE ROUND in the worktree where it was built, after its review said "do not merge yet".

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.tip} (by another implementer, which has finished: tools/check.sh passed there on that commit, so its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.tip}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. You commit on that branch only, new commits (never amend, never a merge, never a push, no git command that rewrites a file). COMMIT AS SOON AS A POINT STANDS. main has moved on: do not merge it; read main's files with "git show main:<path>".

EVERY LONG COMMAND IN THE FOREGROUND WITH A TIME LIMIT ("timeout 3000 tools/check.sh"; "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>"), never as a background command that you wait on. NEVER two tools/check.sh at the same time in the worktree (look with "ps" before you start one), and change no file while one runs. Other agents run checks on this machine: a check may take twenty minutes. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}answers-t1-settings-b (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION} READ THE REPORT AND THE REVIEW WHOLE FIRST.

THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, O2 cells, thresholds or procedures comes from your memory; NOTHING ABOUT ANDROID FROM MEMORY (docs/step-7/k14-research.md, docs/step-7/cell-reminders.md, the device reports, the plugins' source in ~/.pub-cache, with file and line; else "not sourced"). The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX): an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; the wall tests never loosened; tools/check.sh at exit 0 on your last commit with a clean tree before you report. A new ARB key, if one is needed (none is expected), goes in the five files with its draft marks AND in tools/content/tests/app_texts_keys_without_block.txt. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF THE REVIEW ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST.

YOUR FILES: those of the first round (lib/data/settings/**, lib/ui/settings/**, lib/platform/notifications/**, lib/startup/timer_alerts_wiring.dart, start_up.dart and application_data.dart for the wiring only, lib/rules/redo_offer.dart, the part of lib/data/repositories that carries the delay of the offer, run_view.dart for the one comment, the tests of the round and those that follow, docs/step-7/cell-reminders.md, docs/step-7/shell-settings.md). Nothing of the cells screens, of lib/rules/judge_run.dart, of the closing of a run, of REQUIREMENTS.md.

${SPEC}
Plant four faults (the store read again inside scheduleEnd; the field not updated when the diver changes the choice; an alert inside the margin set again on a change of choice; the diver's delay used with an undecided general rule) and report which test fails for each.

Final report (the field "report", plain text): a sentence of this brief or of the review that the code proved false, FIRST; tools/check.sh on your last commit (last lines, exit code); the worktree, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.tip} HEAD" whole; each letter: done (commit, tests, faults and what they printed) or not done and why; for (a): what reaches the phone, call by call, in each case of the letter; "NOT SOURCED"; "FOR THE DEVICE TESTER" (the cases a device must show before a package carries the whole round, R17 and R18: each channel does what its name says; a change of choice; the silenced state on the settings screen; the offer at a chosen delay and off); "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read the CONTINUATION of one round: the commits ${args.tip}..${fix.end_commit} of the branch ${args.branch} (the whole round is ${args.base}..${fix.end_commit}; its first part was reviewed: "git show main:${RV}round-1-settings-review.md", verdict "do not merge yet" for M1, M2 and M3).

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${args.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run "timeout 3000 tools/check.sh" in it ONCE, first (look with "ps" that none of yours runs already: never two at the same time); report its last lines, its exit code, and "git status --short" before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-answers-t1-settings-b (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (write your probe tests inside that copy, with the file tools); delete it at the end. Nothing about Android or diving from memory: a file and a line, or "not sourced". A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE CONTINUATION WAS ASKED:
${SPEC}

If you say "merge", this goes to main and into the next package that Arnaud installs. Say "do not merge yet" for: anything that could make an end of a timer NOT alert, alert twice, alert at a moment that is no longer the end, alert on a channel other than the one in force, or take a rung alert out of the shade; any input or output left on the path of an alert; a choice shown on the settings screen that is not the one in force; an offer to redo the positive check where the general rule gives none; "both off" reachable; a delay above 24 hours accepted; anything built wider than his words; a test of an earlier round weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) the first review's probes P1, P2 and P3 run again on this commit, then: the first read slower than the first alert; the first read failing; the first read answering "vibration only" while an alert asked before it is pending far ahead, inside the margin, and already rung; a change of choice in each of those three states; two timers; a new process after a swipe and after a force-stop with a kept choice that is not the default (the start sets the alarms again: on which channel?). For each: the calls that reach the phone, what is pending, then the end: ONE alert, at its moment, on the channel in force. (2) Is there any await between the check that the end has not passed and the setting of the alarm that K17b did not already have? (3) Letters (b) to (e): done, true. (4) "GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} ${fix.end_commit} -- test" hunk by hunk: no assertion weakened but the one of M3, which the brief asks; the tests of K14 to K18 unchanged. (5) Five faults of your own planted in your copy: which test fails for each, or none. (6) What a device must show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes, case by case; your faults and what caught each; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Correct')
const fix = await agent(FIX, { label: 'correct:settings', phase: 'Correct', agentType: 'implementer', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`settings: correction ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'review:settings-b', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }