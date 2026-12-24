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
  name: 'after-trip-wave-1-corrections',
  description: 'Wave 1 of what M4 to M7 still owe, its one correction round (decision D87): task D (the About screen): the two source tests that make the whole check fail under load get a timeout, and two small points of its review; task B (the offer to redo the positive check): the list keeps its place when the box goes, "Go to the positive check" brings the whole row into view, the tests no longer depend on the clock of the machine. A second implementer in the worktree of each task, then a reviewer on each correction. Four agents on Opus 5.5.',
  phases: [
    { title: 'B', detail: 'the corrections of the offer to redo the positive check' },
    { title: 'D', detail: 'the corrections of the About screen' },
    { title: 'Review', detail: 'one reviewer per correction' },
  ],
}

// args: { main, b: {worktree, branch, commit}, d: {worktree, branch, commit} }   main: the commit the wave was cut from; the worktree, the branch and the last commit of each task

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const MAP = 'docs/step-7/reviews/m5/after-trip-map.md'

const SITUATION = `THE SITUATION. REQUIREMENTS.md is the source of truth. Milestones M5 (running a checklist), M6 (timers, the linearity worksheet) and M7 (completion, abort, history) were built as a "trip build", cut to what a dive trip of Arnaud, the domain expert, needed (decisions D60 to D85 of docs/step-7/decisions.md; D61 (k) lists what was cut). He tests that build on his phone now (a Pixel 8a, Android 16, about 412 dp wide; the Sidewinder checklist). ${MAP} is the map of what those milestones still owe before their gates: 15 requirements that no test proves, each with its sentence and what it takes. Decision D86 cuts its first wave: three tasks, A, B and D, each in its own worktree, written so that they touch no file in common but the five files of lib/l10n (each task has its own prefix of keys) and, for A and D, one added line of test/ui/screen_cases/all_cases.dart. THE MAP IS ANOTHER AGENT'S READING: before you build on a statement of it, verify it in the code or in the file it names; if a premise of your task is false, STOP and say so first.`

const RULES = (scratch) => `You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}${scratch} (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A PART STANDS: a usage limit of the account may cut you, and only what is committed is kept; NOTHING FROM MEMORY: no limit, level, duration or sentence about rebreathers or cells comes from you; a sentence of yours that a diver reads says only what REQUIREMENTS.md or a decision says, quoted in its description; test data that is not from a source is INVENTED and named so; a point of presentation is a decision you take and list under "Decisions taken" (decision D20); "Questions for Arnaud" is "none" unless a diving question that no file answers comes up; the wall tests and the checks of the repository are never loosened; a text that a diver reads is a draft in the FIVE files of lib/l10n: a new key after the last key of its prefix, with the draft mark and, in de, es and pl, the note that the translation is to be reviewed, as test/l10n asks; an existing test that your change makes wrong is corrected in its wrong lines only, never an assertion weakened, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass on what you add; every new screen or new state of a screen has its case in test/ui/screen_cases (the five languages, 100% and 200%); a test that proves a requirement names it as the other tests do, so that "python3 -I tools/gate.py <milestone>" counts it: say the line of the gate before and after; tools/check.sh must exit 0 on your last commit, with a clean tree, before you report). THE SEAMS of the trip build (lib/data/repositories/runs_repository.dart, run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/common/timer_alerts.dart, the route arguments, the constructors of CompleteButton and RunClosingMenu) are not changed in signature or meaning, except where your task says so below. The database schema is closed at version 2 and the checklist file format may only grow: your task needs neither; if you find that it does, STOP and say so.

THEN LOOK AT YOUR OWN WORK (a test in your scratch folder that pumps your screens on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: docs/step-7/reviews/m5/round-k5-report.md says how): at 100% and 200%, in English and in the longest of the five languages; LOOK at each with your Read tool (no text cut or squeezed, the touch targets whole and apart) and commit the four best into docs/step-7/trip-device-run/ under the names your task gives.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; THE PREMISES of the map that you verified, each with the code line, and any that is false, FIRST; a seam that you changed, FIRST; each part of your task: done (commit, tests, the fault and what it printed) or not done and why; the line of tools/gate.py for your requirements before and after; the pictures and what you saw in them; existing tests you corrected, each with its reason; the new or changed texts in the five languages, each with the sentence of REQUIREMENTS.md or of a decision that it follows; "FOR THE DEVICE TESTER": what to do on a device to see each part, step by step; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`


const CONT = (name, t, scratch, report, review) => `You are called as the implementer of this project, to make THE ONE CORRECTION ROUND of task ${name} of wave 1 (decision D87 of docs/step-7/decisions.md, which is on main and NOT in the worktree: what it asks of you is written below, whole). The first implementer of the task has ended (tools/check.sh at exit 0 on ${t.commit}); its reviewer has read it. Their reports are files of the main checkout: ${ROOT}/${report} and ${ROOT}/${review}: READ BOTH THERE, whole, first (you write nothing there).

WHERE YOU WORK. You are NOT given a new worktree: you work in the worktree of the task, ${t.worktree} (branch ${t.branch}, at ${t.commit}, cut from main at ${args.main}). Start every Bash call with "cd ${t.worktree} &&"; check first "git rev-parse --show-toplevel", "git branch --show-current", "git rev-parse --short HEAD" (${t.commit}) and "git status --short" (empty): if one differs, STOP and report. The packages and the generated code are there. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). Never run two tools/check.sh at the same time, and change no file while one runs.

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}${scratch} (the first implementer's: its logs and its tools; make a new copy of the project when you need one, at most one). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. Delete the build and .dart_tool folders of your copy at the end.

${SITUATION}

RULES THAT HOLD: those of the task (tools/workflows/after-trip-wave-1.js in the worktree, the constant RULES, "RULES THAT HOLD"): commits on this branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A POINT STANDS; nothing from memory; no seam changed beyond what the task changed; the texts in the FIVE files of lib/l10n with their marks; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree. You touch only the files of the task (the constant ${name} of that script, "YOUR FILES") and the tests it names.`

const END = `Final report (short): tools/check.sh (last lines, exit code; how long the two slowest tests of your files took in it); your commits; git status --short; each point: done (commit, the test, the fault planted in a copy and what it printed) or not done and why; existing tests you corrected, each with its reason; the pictures you made again and what you saw in them (LOOK with your Read tool); "FOR THE DEVICE TESTER"; "Questions for Arnaud": none expected. In the structured answer, worktree and branch are those above, end_commit is your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const B = `${CONT('B', args.b, 'wave1-b', 'docs/step-7/reviews/m5/wave-1b-report-b.md', 'docs/step-7/reviews/m5/wave-1b-review-b.md')}

WHAT DECISION D87 ASKS OF TASK B (the offer to redo the positive check; the points of its review, "Should be corrected" 1 to 4; a diver meets the first three each time he opens a checklist again after the delay):
(1) THE LIST KEEPS ITS PLACE WHEN THE BOX GOES, IN EVERY BRANCH. The box goes by "Not now", by "Go to the positive check", and at the first change made in the checklist. Today (read lib/ui/run/run_screen.dart: _keepPlaceWithoutTheOffer and every place where the offer is set to nothing): a timer that is started drops the box WITHOUT keeping the place: the row whose "Stop" the diver may want to touch moves by the height of the box; and near the top of the list the place cannot be kept by scrolling: a header field that the diver types in jumps (about 444 px at 200%: the review, probe P5). THE RULE NOW: (i) every branch that drops the box keeps the place of what is on the screen, measured before the frame (one function, called by all); (ii) WHILE A FIELD OF THE RUN HAS THE FOCUS, the box does not go at a change: it goes when that field loses the focus (then with the place kept), so that nothing moves under the fingers of a diver who types; a change made by a touch that is not typing (a tick, a timer) drops it at once, with the place kept; (iii) where the place cannot be kept by scrolling (the list is at its top), nothing that the diver is touching may move: say what you do there and why it holds (for example the list starts lower by the height of the box until the next scroll of the diver), with a test at 100% and at 200%. Tests on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915): the box shown; a timer of a timed step started: the row of that step is at the same place before and after, to the pixel; a tick: the same; typing in the first header field at the top of the list, at 100% and 200%: the field does not move while it has the focus, the box is still there, and it goes when the focus leaves, the field at the same place; "Not now" and "Go": as before. FAULTS: the timer branch without the place kept; the box dropped while a field has the focus.
(2) "GO TO THE POSITIVE CHECK" BRINGS THE WHOLE ROW INTO VIEW: its text, its box AND its timer part with its button, at 100% and at 200%; when the row is taller than what the list shows, its top is at the top of the list. The test asserts on the bounds of the whole row (and of its timer button), not on the 64 x 64 box of its tick; its name says what it proves. FAULT: only the tick box brought into view.
(3) THE TESTS NO LONGER DEPEND ON THE CLOCK OF THE MACHINE. test/ui/run/focus_release_real_test.dart and worksheet_focus_real_test.dart now touch "Not now" because the wall clock is past the last change of their fixture plus the delay: give each test of the run screen on the real list a controlled clock (or a last change) UNDER the delay, so that no box shows unless the test is about the box, and take those touches out again. The screen cases of the real Sidewinder (test/ui/screen_cases/run_cases.dart) go back to NO box (their clock under the delay: they look again at what they looked at before this task); ONE explicit case shows the box, in the five languages at 100% and 200%. Say every test and case you changed, with its reason.
(4) The re-export of four types from lib/data/repositories/run_view.dart: the main session accepts it (D87): say in the comment of that export why it is there (which rule keeps lib/ui from importing lib/rules directly, if one does: quote the test; if none does, import them where they are used and drop the export).
PICTURES made again if they changed: docs/step-7/trip-device-run/wave1-b-*.png.

${END}`

const D = `${CONT('D', args.d, 'wave1-d', 'docs/step-7/reviews/m5/wave-1b-report-d.md', 'docs/step-7/reviews/m5/wave-1b-review-d.md')}

WHAT DECISION D87 ASKS OF TASK D (the About screen of a list; its review: "Must be corrected" 1, "Should be corrected" 1 and 2):
(1) THE MUST: test/ui/about/version_only_on_about_test.dart: its two analyzer source tests have no timeout of their own; under tools/check.sh, with the machine loaded, they pass 30 s and the whole check exits 1 (the reviewer's run). Give both the timeout that test/history/no_change_test.dart gives the same kind of test (read its lines: "timeout: const Timeout(Duration(minutes: 3))"), and say how long each takes alone and inside tools/check.sh.
(2) THE HOLE IN "ONLY THERE": a version of a list carried by CatalogueList or CatalogueModel (or any class of lib/data/repositories that the screens read, other than the one made for the About screen) and shown outside lib/ui/about fails no test today (the reviewer's fault 10). Close it: a source or structural test that fails on it (plant the fault in a copy: a "version" on CatalogueList shown on the home screen: which test fails and what it prints).
(3) THE EMPTY NODES: the spacers between the lines of the About screen are children of the list and become nodes with no label for a screen reader: space by padding on the lines; the semantics test lists the nodes of the screen in order and finds no empty one.
PICTURES made again if they changed: docs/step-7/trip-device-run/wave1-d-*.png.

${END}`

const REVIEW = (name, t, cont, what, lens) => `You are called as the reviewer of this project.

You read THE CORRECTION ROUND of task ${name} of a wave of three: ${what}. ${SITUATION}

The task was reviewed once (its review is the file ${ROOT}/docs/step-7/reviews/m5/wave-1b-review-${name.toLowerCase()}.md of the main checkout: read it there; you write nothing there). You read ONLY what the correction changed: "GIT_OPTIONAL_LOCKS=0 git diff ${t.commit} ${cont.end_commit}" (branch ${t.branch}), and you run the whole check on its last commit. The branch will then be merged with the two other tasks of the wave by the main session, checked together, looked at on a device, and may become a package that Arnaud installs during his trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen, or for a whole check that does not pass; everything else goes under "Should be corrected" (later).

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${cont.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time; change nothing while it runs); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv2-wave1-${name.toLowerCase()} (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

WHAT THE CORRECTION WAS ASKED (decision D87; the brief of its implementer is the constant ${name} of tools/workflows/after-trip-wave-1-corrections.js, which is NOT in your checkout: the points are in the report below and in the review named above, "Must be corrected" and "Should be corrected").

YOUR LENS: ${lens} AND: every hunk of the correction belongs to a point; no seam changed; no assertion weakened (every changed line of an existing test, with its reason); nothing a run records or judges changed; four faults of your own in what the correction changed, and for each which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE CORRECTION:
${cont.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' }, seam_changed: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}
const REVIEW_SCHEMA = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}


const impl = (prompt, label, phaseName) => agent(prompt, { label, phase: phaseName, agentType: 'implementer', schema: IMPL_SCHEMA })
const review = (prompt, label) => agent(prompt, { label, phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
const ok = (r) => r && !r.stopped && r.check_exit_code === 0

const [b, d] = await parallel([
  async () => {
    const c = await impl(B, 'implementer B, corrections: the list keeps its place when the offer goes', 'B')
    if (!ok(c)) return { impl: c, review: null }
    const r = await review(REVIEW('B', args.b, c, 'the offer to redo the positive check: the list keeps its place when its box goes; the whole row of the positive check brought into view; tests on a controlled clock',
      '(1) NOTHING MOVES UNDER THE FINGERS, by your own probes on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915, at 100% and 200%) with a controlled clock past the delay: the box shown, then each way it can go (a timer started; a tick; a value typed in a header field at the top of the list and in a field far down; "Not now"; "Go to the positive check"; the application left and brought back): the bounds of the row or of the field that the diver touches, before and after, to the pixel; while a field has the focus the box stays and what was typed is saved at each change as before (read the saves on the fake). (2) THE OFFER STILL CHANGES NOTHING: no write from the opening of the screen to each button. (3) "GO": the whole row and its timer button in view at 100% and 200%. (4) THE CLOCK OF THE TESTS: no test of test/ui/run and no screen case depends on the wall clock any more (search for DateTime.now and for an unconditional touch of "Not now"; run the changed tests with the clock of the machine set in the past by faketime if it is installed, else say how you checked); the real-Sidewinder screen cases show no box and ONE case shows it.'), 'reviewer: the corrections of task B')
    return { impl: c, review: r }
  },
  async () => {
    const c = await impl(D, 'implementer D, corrections: the timeouts of the source tests, the guard of "only there", the empty nodes', 'D')
    if (!ok(c)) return { impl: c, review: null }
    const r = await review(REVIEW('D', args.d, c, 'the About screen of a list: the two source tests that made the whole check fail under load; the guard that the version is shown only there; no empty node for a screen reader',
      '(1) THE WHOLE CHECK PASSES in your checkout, loaded as it is (say how long the two source tests took in it, from its log); run those two tests three times more while another test suite runs. (2) THE GUARD: plant a version on CatalogueList shown on the home screen: which test fails; plant it on another class of lib/data/repositories read by lib/ui/units: the same. (3) THE SCREEN READER: print the semantics tree of the About screen on the shipped Sidewinder: every node has a label, in the order a diver reads; the screen draws the same lines as before the correction (compare the pictures or the texts).'), 'reviewer: the corrections of task D')
    return { impl: c, review: r }
  },
])
return { b, d }
