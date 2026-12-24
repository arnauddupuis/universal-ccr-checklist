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
  name: 'trip-wave-3-e-on-g',
  description: 'The trip build, wave 3: the entry points (E) merged with the join (G) fail two tests that each branch passed alone; one implementer in the worktree of E finds the cause and corrects it, then one reviewer. On Opus 5.5.',
  phases: [
    { title: 'E on G', detail: 'the cause of the two failures of the merged pair, proven; the correction' },
    { title: 'Review', detail: 'one reviewer on the cause and the correction' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/wf_95838e07-72c-2'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, leaves on a dive trip on Sunday 2026-12-13 and will test the application there by running the Sidewinder checklist on his phone (decision D60 of docs/step-7/decisions.md). Milestones M5, M6 and M7 are built this week in waves (the plan: ${M5}trip-build-plan.md; decisions D61 to D66). Wave 3 has four tasks: G, the join of the timer and worksheet parts into the run screen, MERGED on main (${M5}wave-3-report-g.md, wave-3-report-g-part-2.md, wave-3-review-g.md); E, the entry points (a checklist started from the home screen and from the screen of a unit, the run in progress found again and opened once at the start of the process, Metric or Imperial asked before the first start, the touch of a timer alert that opens its run: ${M5}wave-3-report-e.md, wave-3-review-e.md, wave-3-review-e-domain.md: both reviews say "merge"); H, the history; C, the closing screens, which another implementer writes now in another worktree. Each branch passed tools/check.sh alone. THE MAIN SESSION MERGED main (with G) INTO THE BRANCH OF E: the analysis passes, and TWO TESTS FAIL, each with "pumpAndSettle timed out" at the last line of the helper settleOnData (test/startup/start_up_data_test.dart, line 79), at the moment where, with G merged, the REAL run screen opens on a REAL database:
1. test/startup/timer_alerts_wiring_test.dart (a test of task A, of wave 2), "the touch on a timer alert that launched the application is given once, to the timer alerts, never to the cell reminders, ..." (it times out at its line 933; its log also shows a rollback of drift after the time-out and "This database has already been closed").
2. test/completion/one_at_a_time_test.dart (a test of task E), "CHK-05, and the setting asked before the first start (decision D65 (f)) ..." (it times out at its line 255).
Before G was merged, the route of a run gave a screen that could not reach the repository and said so at once; now it gives the run screen on the real runs repository, with the parts of the timers and of the worksheet, the timers settled on open, the place where the run was left, and E's own opening of the run in progress at the start of the process and at the touch of an alert.`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND on task E of the third wave of the trip build, after its merge with task G.

WHERE YOU WORK. You are NOT given a new worktree. Work in the worktree of task E: ${WT} (branch worktree-wf_95838e07-72c-2, at ${args.e}: the six commits of task E and a merge of main at ${args.main}, a clean tree). Start every Bash call with "cd ${WT} &&"; check first "git rev-parse --show-toplevel", "git branch --show-current", "git status --short" (empty) and "git rev-parse --short HEAD" (${args.e}). The generated code of the checkout is older than the merge: run tools/check.sh once first (it generates; it will fail on the two tests: report its last lines and its exit code). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-e2 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most one copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD. You commit on this branch only (new commits; never amend, never a merge, never a push, and no git command that rewrites a file: to undo an edit of yours, edit the file back). NOTHING FROM MEMORY about rebreathers, cells, limits or durations: this round needs none; if you meet a diving question that no file answers, it goes under "Questions for Arnaud" and you pick no default. A point of engineering is a decision you take and list (decision D20). The seams are not changed (lib/data/repositories/runs_repository.dart, run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/common/timer_alerts.dart, RunRoute, the constructors of CompleteButton and RunClosingMenu); schema version 2 is closed. An existing test is corrected only in the lines that are wrong, never an assertion weakened, each listed with its reason. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

WHAT YOU DO.
1. THE CAUSE, PROVEN, for each of the two tests. Two kinds of cause are possible and they call for opposite corrections; do not assume either: (a) THE APPLICATION never comes to rest: with the run screen open on real data something schedules a frame for ever when nothing should move (a loop of reads and change signals, a write that announces a change that brings the same write again, an animation or a ticker that runs with no timer running, a progress indicator that stays for ever): that is a DEFECT that a diver would pay for with his battery or see as a flicker, whatever the tests say; (b) THE TEST waits wrongly: the screen is honestly still busy when settleOnData reaches its pumpAndSettle (a read of the real database that needs real time, which pumpAndSettle cannot give, so that an indicator of loading turns for ever in the fake time of the test), or the test now meets a screen that legitimately animates. Find out with evidence, not by reading alone: in a probe test of your scratch folder (run it from the worktree, copy nothing into the worktree that you do not mean to commit), open the same screens on a real database as the two tests do, give the database real time with tester.runAsync until the run screen is ready, and then observe: does a frame stay scheduled (tester.binding.hasScheduledFrame, the count of transient callbacks, debugPrintScheduleFrameStacks or a print in the build of the screen); how many times does the screen read its run and how many writes does it send once it is ready and nobody touches it (count them on the repository over two seconds of real time: the right number is zero); which widget holds a ticker. Say what you saw, with the output.
2. THE CORRECTION, where the cause is. If (a): correct the application, in the file where the defect is; for THIS round you may edit lib/ui/run/** (but not lib/ui/run/parts/** nor the seam run_row_parts.dart), lib/navigation/**, lib/ui/home/** and lib/ui/units/**; a test that fails without the correction (the count of reads and of writes at rest is the natural one); say FIRST in your report which file of another task you changed and why. If (b): correct how the tests wait (a condition given to settleOnData, or a helper that waits for the run screen to be ready), in the two tests and wherever the same wait is used on a screen that now opens the run; no assertion weakened; and say why the screen is busy at that moment and for how long. If both: both.
3. NOW THAT openRun OF TASK G BRINGS THE EXISTING SCREEN OF A RUN BACK ON TOP (${M5}wave-3-report-g-part-2.md, "FOR TASK C"; decision D65 (d)): E's own guard "openRunUnlessOnTop" (lib/navigation/run_openings.dart) drops a touch that asks for a row of the run already on top, and was written because openRun pushed (${M5}wave-3-review-e.md, "Should" 5 and "For wave 4"). Make it give way to RunRoutes.openRun, keep its tests true (the touch that launched the application and the opening at the start of the process still give ONE screen of the run: prove it on the merged code, with a dialog and with a date picker above the run screen too), and remove what is then dead.
4. Run the whole of test/ui/home, test/ui/units, test/navigation, test/completion, test/startup and test/ui/run once more, then tools/check.sh.
Do nothing else of the reviews' "Should" lists: they belong to the correction round of Thursday.

Final report (short): tools/check.sh before (last lines, exit code) and on your last commit (last lines, exit code); your commits; git status --short; point 1: the cause of each failure, (a) or (b), with the evidence (the numbers you counted, the output); point 2: what you corrected, file by file, with the test that fails without it; point 3: done or not, with its tests; the existing test lines you changed, each with its reason; "FOR TASK C AND FOR WAVE 4": what whoever writes a test that opens the run screen on a real database must do to wait for it; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none expected. In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND on task E of the third wave of the trip build, after its merge with task G. ${SITUATION}

One implementer was asked to prove the cause of each failure (a defect of the application that never comes to rest, or a test that waits wrongly), to correct it where it is, and to make E's guard of the openings give way to the openRun of task G. Its report is at the end of this brief: trust none of its claims.

Commit to read: ${fix.end_commit} (branch worktree-wf_95838e07-72c-2); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.e} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-e2 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. Nothing from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

WHAT TO LOOK AT, and nothing wider:
1. THE CAUSE. By a probe of your own on a real database (not the implementer's): open the run screen as the two tests do, give the database real time until the screen is ready, then, with nobody touching it: is any frame scheduled; how many reads of the run and how many writes reach the repository over three seconds of real time (the right number is zero); the same with a timer running (then the time left moves: say what is scheduled and that nothing is read or written until its end), after its end, and after the application went to the background and came back. If the application does not come to rest where it should, that is a "must", whatever the tests say.
2. THE CORRECTION: is it where the cause is; if tests were changed, is any assertion weaker than before (diff every changed test line), and would each changed test still fail on the defect it was written for (plant the fault it guards: the touch given twice; the setting not asked before the start); if the application was changed in a file of another task (lib/ui/run, lib/navigation), what it changes for the join (run the tests of test/ui/run and test/startup) and for the closing screens that are written now on the join.
3. ONE SCREEN PER RUN on the merged code: the opening at the start of the process, the touch of a timer alert that launched the application, a touch while the run is on top, under a dialog, under a date picker, under an invented page: one screen of the run each time, the same State; a touch that asks for a row brings it into view.
4. Six faults of your own in what the round changed; for each, which test fails, or none.

Your report: tools/check.sh; point by point; "Must be corrected before the merge" (only what makes a diver see or record something wrong, lose what he typed, drains the phone, or makes the next tasks build on something wrong), "Should be corrected, can come later"; "FOR TASK C AND FOR WAVE 4"; "Questions for Arnaud" (or "none"); one line: your verdict, "merge" or "do not merge yet". Keep it short.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    cause: { type: 'string', description: 'one line: (a) the application, (b) the tests, or both, and what' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'cause', 'stopped', 'report'],
}

phase('E on G')
const fix = await agent(FIX, { label: 'implementer: E merged with G, the two failing tests', phase: 'E on G', agentType: 'implementer', schema: SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'reviewer: E merged with G, the cause and the correction', phase: 'Review', agentType: 'reviewer', isolation: 'worktree' })
return { fix, review }
