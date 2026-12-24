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
  name: 'trip-round-k20',
  description: 'Round K20, the points that the reviews of K18, K19, the settings track and the corrections of the texts kept about the alerts of the timers: stale alerts still left, an adopted alert moved after a failed read, guards with no test, six dated tests. One implementer in a worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Round', detail: 'the kept points of the timers' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in your worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, runs the application on his phone (Android 16). THE ALERT AT THE END OF A TIMED TEST IS WHAT A DIVER RELIES ON (REQUIREMENTS.md line 92, FIELD-44): a notification set as an exact alarm, on the channel of his choice (sound and vibration, sound only, vibration only). The rounds K14 to K19, the settings track and the corrections of the texts made it ring once, at its moment, on the right channel, and each of their reviews KEPT points for a later round: this is that round. READ FIRST, whole: docs/step-7/cell-reminders.md (the sections on the timer alerts), and in docs/step-7/decisions.md the rows D116 (d), D118 (d), D119 (f), D124 (d); then the reviews they cite, each "Should be corrected (later)": docs/step-7/reviews/m5/round-k18-review.md (S1 to S7), docs/step-7/reviews/answers-2026-12-23/round-1c-settings-review.md (S1 to S3), docs/step-7/reviews/m5/round-k19-review.md (S1 to S7) and round-k19b-review.md (L1 to L5), docs/step-7/reviews/app-texts-1/corrections-review.md (S1 to S6) and corrections-2-review.md (S-a, S-b and what follows). Several of those points were corrected by a later round: FIRST establish, point by point, with file and line, WHICH STILL STAND on this commit; a point already corrected is reported as such and not touched.`

const SPEC = `WHAT IS BUILT (only what still stands):
(a) A STALE ALERT IS NOT LEFT (the K18 review, S6): a timer alert pending for a checklist that is NO LONGER IN PROGRESS (completed, aborted or cancelled, and its process killed before its alerts were taken off) is cancelled at the start of the application, by ONE pass that reads the pending timer alerts, the run each belongs to, and cancels those whose run is not in progress; never an alert of a run in progress (the rules of K17b and K19 for what the start touches: the margin, the adopted alerts, the channel they were kept on); never a notification already in the shade; never a cell reminder; an alert of no known run: say what you do with it and why it loses nothing a diver needs. And the case of the same review "a key that this process asked for and whose cancel threw": say what happens now and correct it if an alert can be left.
(b) AFTER A FAILED READ OF THE KEPT CHOICE, AN ADOPTED ALERT IS NOT MOVED BY SOMETHING ELSE (the K19 review, S2): asking for the notification permission, opening the exact-alarm settings, or a read that finds a permission refused, clears what the wiring holds; the next join then cancels the adopted alert and sets it again on the default channel: a diver who chose "vibration only" then hears a sound. The adopted channel is kept through those clears. And S4 of that review: after a failed read the settings screen shows the default while an adopted alert rings on its kept channel: the screen says only what the application knows (decide the smallest true thing; no new claim; if a text must change or be added, its block of docs/content/app-texts.md changes or is added in the same commit: read tools/content/tests/test_app_texts_tie.py and the header of docs/content/FORMAT.md, "The two parts"; a new key gets the next number after the last block of "## Interface texts", origin PROPOSED, an empty "Arnaud:" line; nothing else of the sheet changes).
(c) THE TESTS THE REVIEWS ASKED FOR, each one failing on the fault its review planted: the K18 review S1 (keptSlots, one case per phase), S2 (a cancel at the join while no timer runs), S3 (the dead branch: say it or give it a meaning), S4 (the route of the application gives the run screen the real alerts: a wiring test), S5 (StaleTimerAlerts beside the other seams of lib/ui/common, if moving it changes no behaviour), S7 (the six tests of test/startup/timer_alerts_wiring_test.dart that read the real clock against a fixture dated 2030: give the wiring the clock of the test); the K19b review L1 to L4 (no scroll on a rebuild that is not a write; "Put the cell back" refused twice; the button in view; the empty box); the corrections-2 review S-a (a "Run again" still in the queue at the abort) and S-b (the two conditions each tested alone).
(d) THE WORDS THAT ARE NO LONGER TRUE, with no change of any text a diver reads: the "Shown" lines of TX686 and TX662 on the sheet (the corrections-2 report says how each is incomplete), the two citations of the plugin's lines that the K19b report names, the comments that the reviews call stale.
(e) AFTER A FAILED ABORT, THE TIMER THAT THE ABORT STOPPED (the corrections review, S5): the run screen then shows "The test was stopped before its duration" for a timer that the diver did not stop. Do NOT change what is recorded nor any rule of docs/step-7/rules.md: report exactly what the diver sees and what the record of the checklist will hold if he completes it afterwards, with file and line, under "For the main session": it may be a question for Arnaud.
NOT IN THIS ROUND: the application posting an alert itself without an alarm, and the margin (D112 (c): they wait for a reading on his phone); the vibration-only channel (D119 (d)); an alert 3 s ahead at a restart; REQUIREMENTS.md; the content sheets but the lines letter (b) and (d) name.`

const RULES = `RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the seams not changed in meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree before you report). A new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write"). EVERYTHING K14 TO K19 HOLD STAYS: their tests unchanged, or each changed line listed with its reason. THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, cells, thresholds or procedures from your memory. NOTHING ABOUT ANDROID FROM MEMORY (docs/step-7/k14-research.md, docs/step-7/cell-reminders.md, the device reports docs/step-7/trip-release-package-13.md to -20.md, the plugin's source in ~/.pub-cache, with file and line; else "not sourced", and nothing is built on it). A point of engineering is a decision you take and list (decision D20).`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), for ONE ROUND, K20, in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch trip-k20 ("git checkout -b trip-k20") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0), and change no file while it runs.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k20 (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it (for the faults you plant); delete it at the end.

${SITUATION}

${RULES}

YOUR FILES: lib/startup/**, lib/platform/notifications/**, lib/ui/run/run_join.dart and lib/ui/common/** for the seam of letter (c) S5, lib/ui/settings/** and lib/data/settings/** for letter (b), the tests of the letters, docs/step-7/cell-reminders.md, docs/step-7/shell-settings.md, and of docs/content/app-texts.md ONLY the lines letters (b) and (d) name (with its reading copy regenerated).

${SPEC}

Plant at least six faults in a copy and report which test fails for each (the pass of (a) cancelling an alert of a run in progress; the pass taking a posted notification out of the shade; the pass removed; the adopted channel lost at a permission ask; and two of the faults the reviews planted, each now caught).

Final report (the field "report", plain text): FIRST, the list of the kept points, each "still stands" or "already corrected by <round>", with file and line; a sentence of this brief or of a review that the code proved false; the first tools/check.sh and the one on your last commit (last lines, exit codes); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; each letter: done (commit, tests, each fault and what it printed) or not done and why; for (a): what reaches the phone at the start, call by call, in each case; every text or block of the sheet changed or added, before and after; "For the main session" (letter (e)); "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (none is expected). "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' },
  texts_changed: { type: 'array', items: { type: 'string' } }, report: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'texts_changed', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE ROUND, K20, that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k20 (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (your probe tests inside that copy, written with the file tools); delete it at the end. You start no device. Nothing about Android or diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE IMPLEMENTER WAS ASKED TO BUILD:
${SPEC}

If you say "merge", this goes to main and into the next package that Arnaud installs. Say "do not merge yet" for: THE NEW PASS AT THE START cancelling, moving or setting again an alert that a checklist in progress still needs, or taking a rung alert out of the shade (your own probes with a controlled clock through the real wiring, the fake notifications restarted and force-stopped: a run in progress with a timer running far ahead, 12 s and 3 s ahead; the same run with a stale alert of a stopped timer; a second run closed whose alert was left; a closed run and a run in progress with timers on the same step; an alert of no known run; a cell reminder; a lookup of the runs that fails or is slow: the pass must then touch NOTHING); anything that could make an end of a timer NOT alert, alert twice, alert at a moment that is no longer the end, or alert on a channel other than the one in force; any input or output added on the path of an alert; a text a diver reads changed without its block, or a block of the sheet changed that the round does not name, or an "Arnaud:" or "History:" line changed; a test of an earlier round weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) the implementer's list of what still stood: verify three of the "already corrected" at random; (2) letter (a) by your probes; (3) letter (b): the adopted channel through each of the three clears, then the end: ONE alert on the kept channel; what the settings screen says; (4) letter (c): each new test fails on the fault its review planted (plant each); (5) "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit} -- test integration_test" hunk by hunk: no assertion weakened; every hunk of the whole diff belongs to a letter; (6) six faults of your own: which test fails for each, or none; (7) what a device must show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes, case by case; your faults and what caught each; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Round')
const fix = await agent(FIX, { label: 'k20:implementer', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`K20: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'k20:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, branch: fix.branch, worktree: fix.worktree, texts_changed: fix.texts_changed, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }