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
  name: 'answers-2026-12-23-settings-correction-2',
  description: 'The settings track (R17, R18), second continuation after a second "do not merge yet": in a new process, an alert adopted at the start is left on its channel until the kept choice is known. One implementer in the existing worktree, then one reviewer. Two agents.',
  phases: [
    { title: 'Correct', detail: 'an adopted alert keeps its channel before the choice is known' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { worktree, branch, tip, base }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const RV = 'docs/step-7/reviews/answers-2026-12-23/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const SITUATION = `THE SITUATION. The round builds what Arnaud's answers R17 and R18 of 2026-12-23 settle (decision D117 (b), T1, of docs/step-7/decisions.md: "git show main:docs/step-7/decisions.md | grep '^| D117'"). R17, his words: "either the sound or the vibrations, both cannot be OFF at the same time (but they can be ON at the same time)." The application has one choice among three (sound and vibration, the default of REQUIREMENTS.md line 92; sound only; vibration only), one notification channel per choice. THE ALERT AT THE END OF A TIMER IS WHAT A DIVER RELIES ON (FIELD-44): it is a notification set as an exact alarm, and the rounds K14 to K18 made it ring once, at its moment (decisions D107 to D112 and D116; docs/step-7/cell-reminders.md). The branch has been built in two parts and reviewed twice; the four documents are on main: "git show main:${RV}round-1-settings-report.md", "round-1-settings-review.md" (do not merge yet: M1, M2, M3), "round-1b-settings-report.md", "round-1b-settings-review.md" (do not merge yet: ONE must, M1, and S1 to S3). The second part made the kept choice a field read once, never on the path of an alert; the second review found the case that this opened: in a NEW PROCESS (after a swipe from the recents or a force-stop) with a kept choice that is not the default, a join that comes before the one read has answered cancels the alert that the start had set again on its right channel and sets it on the default channel; if the read answers inside the margin of ten seconds, the alert rings on a channel other than the one in force (a sound the diver turned off).`

const SPEC = `WHAT IS CORRECTED (the second review, "git show main:${RV}round-1b-settings-review.md": READ IT WHOLE, its "WHAT THE CODE PROVED FALSE", its M1, its S1 to S3 and its probes R1 and R2):
(a) M1: in scheduleEnd, WHILE THE KEPT CHOICE IS NOT KNOWN YET, a held alert (one that this process set, or that its start set again and the wiring adopted) that differs from the alert asked ONLY BY ITS CHANNEL, among the channels of the timers' group (the same title, body, opens and moment; the same group), is THE SAME ALERT: it is left alone, nothing cancelled nor set again, with no condition on how far ahead it is (the review gives the correction: the test that exists for "near, on its channel", without the time test; verify it in the code and say what you built). When the read answers, the rule of a change of the choice applies as it stands (more than the margin ahead: set again on the chosen channel, no cancel; nearer, or rung: left as it is). ONCE THE CHOICE IS KNOWN nothing changes from the second part. An alert that is NOT held (nothing pending for it in this process) is set at once on the channel of the field, as today. TESTS through the real wiring, with the fake notifications restarted (a swipe) and force-stopped, a kept choice "vibration only" and a store read that the test holds back: an alert far ahead: no cancel reaches the phone at the join, it ends on the vibration-only channel and rings once; an alert 12 s ahead with the read answering 3 s later: it stays on the vibration-only channel and rings once; the same two on the simulated Android side; the same with a kept choice "sound only"; with the default kept: exactly the calls of K17b; a held alert that differs by its MOMENT or its text while the choice is not known: handled as before (set again by the rules of K15 to K18), so that a timer started again is never left on its old end.
(b) S1 of that review: the line "applied now, but it could not be kept" is shown ONLY when the alerts hold a choice that the screen gave in this process and that differs from the kept value; not when a read failed on either side (a test for each state the review names).
(c) S3: docs/step-7/cell-reminders.md, section 7, and the class comment of the wiring say what a new process does with an adopted alert before the read answers; the comment the review calls false is made true.
NOT IN THIS ROUND: anything else.`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), to CONTINUE ONE ROUND a second time in the worktree where it was built, after its second review said "do not merge yet" for one point.

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.tip} (tools/check.sh passed there on that commit: its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.tip}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. You commit on that branch only, new commits (never amend, never a merge, never a push, no git command that rewrites a file). COMMIT AS SOON AS A POINT STANDS. main has moved on: do not merge it; read main's files with "git show main:<path>".

LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background and wait for it, changing no file while it runs; never two at the same time in the worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}answers-t1-settings-c (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, cells, thresholds or procedures from your memory; NOTHING ABOUT ANDROID FROM MEMORY (docs/step-7/k14-research.md, docs/step-7/cell-reminders.md, the device reports, the plugins' source in ~/.pub-cache, with file and line; else "not sourced"). The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX): an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; the tests of K14 to K18 unchanged; tools/check.sh at exit 0 on your last commit with a clean tree before you report. No new ARB key is expected (if one is needed: the five files with the draft marks, AND tools/content/tests/app_texts_keys_without_block.txt). BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF THE REVIEW ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST.

YOUR FILES: lib/startup/timer_alerts_wiring.dart, lib/data/settings/**, lib/ui/settings/**, lib/platform/notifications/** only if the letter cannot be built without it (say why), the tests of the round and those that follow, docs/step-7/cell-reminders.md, docs/step-7/shell-settings.md.

${SPEC}
Plant three faults (the held alert cancelled again at the join while the choice is not known; an alert with another MOMENT left alone while the choice is not known; the not-kept line shown when the alerts' read failed) and report which test fails for each.

Final report (the field "report", plain text): a sentence of this brief or of the review that the code proved false, FIRST; tools/check.sh on your last commit (last lines, exit code); your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.tip} HEAD" whole; each letter: done (commit, tests, faults and what they printed) or not done and why; for (a): what reaches the phone, call by call, in each case of the letter; "NOT SOURCED"; "FOR THE DEVICE TESTER" (every case a device must show before a package carries the whole track, R17 and R18); "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read the SECOND CONTINUATION of one round: the commits ${args.tip}..${fix.end_commit} of the branch ${args.branch} (the whole track is ${args.base}..${fix.end_commit}).

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${args.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first: it takes more than the ten minutes one foreground call may last, so start it as "timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background and wait for it (look with "ps" that none of yours runs already: never two at the same time); report its last lines, its exit code, and "git status --short" before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-answers-t1-settings-c (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (write your probe tests inside that copy, with the file tools); delete it at the end. Nothing about Android or diving from memory: a file and a line, or "not sourced". A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THIS CONTINUATION WAS ASKED:
${SPEC}

If you say "merge", the WHOLE TRACK goes to main and into the next package that Arnaud installs. Say "do not merge yet" for: anything that could make an end of a timer NOT alert, alert twice, alert at a moment that is no longer the end (a timer started again left on its old end), alert on a channel other than the one in force, or take a rung alert out of the shade; any input or output on the path of an alert; a choice shown on the settings screen that is not the one in force; "both off" reachable; a delay above 24 hours accepted; an offer to redo the positive check where the general rule gives none; a test of an earlier round weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) the probes R1 and R2 of the second review run again on this commit, then, in a new process after a swipe and after a force-stop, with each kept choice, the read answering before the join, between the join and the end, inside the margin, after the end, never (it fails; it hangs): an alert far ahead; 12 s ahead; 3 s ahead; a timer STOPPED and STARTED AGAIN in the process before with another end (the held alert differs by its moment); two timers; a stale alert of a stopped timer (K18: it must still be cancelled at the join). For each: the calls that reach the phone, what is pending and on which channel, then the end: ONE alert, at its moment, on the channel in force (or, where the choice could not be read, on the channel it was set on: say which and why that is acceptable or not). (2) The whole track once more against its two earlier reviews: every "must" of both is corrected and none came back. (3) Letters (b) and (c): done, true. (4) "GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} ${fix.end_commit} -- test" hunk by hunk: no assertion weakened; the tests of K14 to K18 unchanged over the whole track ("git diff ${args.base} ${fix.end_commit} -- test" for the files of those rounds). (5) Five faults of your own planted in your copy: which test fails for each, or none. (6) What a device must show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes, case by case; your faults and what caught each; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Correct')
const fix = await agent(FIX, { label: 'correct:settings-2', phase: 'Correct', agentType: 'implementer', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`settings: second correction ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'review:settings-c', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }