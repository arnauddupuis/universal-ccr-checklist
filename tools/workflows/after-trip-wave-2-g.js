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
  name: 'after-trip-wave-2-g',
  description: 'What the reviews of the rounds and waves of 2026-12-09 left (decision D93), in two parts that touch no file in common: G1, the run screen and what it stores (tests that were missing, the hours and minutes read back strictly, the button of a timer that keeps its place, the names of a sub-step); G2, the reminder lists, the About screen and older tests (a retired reminder list, the Reset of the free timer away from its Stop, the guard of the version, the procedure of a device test). Two implementers and two reviewers, on Opus 5.5.',
  phases: [
    { title: 'G1', detail: 'the run screen and what it stores' },
    { title: 'G2', detail: 'the reminder lists, the About screen, older tests' },
    { title: 'Review', detail: 'one reviewer per part' },
  ],
}

// args: { main }   the commit of main the task is cut from

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const MAP = 'docs/step-7/reviews/m5/after-trip-map.md'

const SITUATION = `THE SITUATION. REQUIREMENTS.md is the source of truth. Milestones M5 (running a checklist), M6 (timers, the linearity worksheet) and M7 (completion, abort, history) were built as a "trip build", cut to what a dive trip of Arnaud, the domain expert, needed (decisions D60 to D85 of docs/step-7/decisions.md; D61 (k) lists what was cut). He tests that build on his phone now (a Pixel 8a, Android 16, about 412 dp wide; the Sidewinder checklist). ${MAP} is the map of what those milestones still owe before their gates: 15 requirements that no test proves, each with its sentence and what it takes. Its two waves are on main (decisions D86 to D92: sub-steps that can be ticked, the offer to redo the positive check, the About screen of a list, the reminder lists, the hours and minutes of a value). Each review left points "Should be corrected (later)". Decision D93 cuts task G: those points, in two parts that touch no file in common, G1 (the run screen and what it stores) and G2 (the reminder lists, the About screen, the tests of the start-up and of the device). THE MAP IS ANOTHER AGENT'S READING: before you build on a statement of it, verify it in the code or in the file it names; if a premise of your task is false, STOP and say so first.`

const RULES = (scratch) => `You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}${scratch} (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A PART STANDS: a usage limit of the account may cut you, and only what is committed is kept; NOTHING FROM MEMORY: no limit, level, duration or sentence about rebreathers or cells comes from you; a sentence of yours that a diver reads says only what REQUIREMENTS.md or a decision says, quoted in its description; test data that is not from a source is INVENTED and named so; a point of presentation is a decision you take and list under "Decisions taken" (decision D20); "Questions for Arnaud" is "none" unless a diving question that no file answers comes up; the wall tests and the checks of the repository are never loosened; a text that a diver reads is a draft in the FIVE files of lib/l10n: a new key after the last key of its prefix, with the draft mark and, in de, es and pl, the note that the translation is to be reviewed, as test/l10n asks; an existing test that your change makes wrong is corrected in its wrong lines only, never an assertion weakened, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass on what you add; every new screen or new state of a screen has its case in test/ui/screen_cases (the five languages, 100% and 200%); a test that proves a requirement names it as the other tests do, so that "python3 -I tools/gate.py <milestone>" counts it: say the line of the gate before and after; tools/check.sh must exit 0 on your last commit, with a clean tree, before you report). THE SEAMS of the trip build (lib/data/repositories/runs_repository.dart, run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/common/timer_alerts.dart, the route arguments, the constructors of CompleteButton and RunClosingMenu) are not changed in signature or meaning, except where your task says so below. The database schema is closed at version 2 and the checklist file format may only grow: your task needs neither; if you find that it does, STOP and say so.

THEN LOOK AT YOUR OWN WORK (a test in your scratch folder that pumps your screens on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: docs/step-7/reviews/m5/round-k5-report.md says how): at 100% and 200%, in English and in the longest of the five languages; LOOK at each with your Read tool (no text cut or squeezed, the touch targets whole and apart) and commit the four best into docs/step-7/trip-device-run/ under the names your task gives.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; THE PREMISES of the map that you verified, each with the code line, and any that is false, FIRST; a seam that you changed, FIRST; each part of your task: done (commit, tests, the fault and what it printed) or not done and why; the line of tools/gate.py for your requirements before and after; the pictures and what you saw in them; existing tests you corrected, each with its reason; the new or changed texts in the five languages, each with the sentence of REQUIREMENTS.md or of a decision that it follows; "FOR THE DEVICE TESTER": what to do on a device to see each part, step by step; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`



const HOW = `HOW THIS TASK WORKS. It is a list of points that reviewers found and that nobody has corrected. FIRST make your own table of them: for each source below, read its section and copy each point (its number, one line). THEN, point by point: VERIFY it in the code as it is on your commit (some were corrected since: say "already done" with the commit or the test that shows it; some may be wrong: say why); if it is a MISSING TEST: write the test, and prove it by the fault that the reviewer planted (plant it in a copy: the test fails; say what it printed); if it is a CORRECTION OF THE CODE: it is yours only if it is in the list "CORRECTIONS DECIDED" below, where the main session says what to build; any other point that would change what a diver sees, hears or records is NOT done: it goes under "Points that need a decision", with what you would recommend. Commit point by point (the limit of the account may cut you). You change no rule of lib/rules, no content sheet, no schema, no file format, no seam of the trip build (lib/data/repositories/runs_repository.dart and run_view.dart: the signatures and the meanings stay), no text that a diver reads except where a correction below says so.`

const G1 = `You are called as the implementer of this project, for PART G1 of task G (decision D93): THE RUN SCREEN AND WHAT IT STORES.

${RULES('wave2-g1')}

${HOW}

YOUR FILES: lib/ui/run/** and lib/ui/run_closing/** ; lib/data/repositories/database_runs_repository.dart and test/support/fake_runs_repository.dart for correction (2) only; the five files of lib/l10n only where correction (5) needs a text; docs/step-7/database.md for correction (3); the tests of test/ui/run/**, test/ui/run_closing/**, test/completion/**, test/history/**, test/data/repositories/** and test/ui/screen_cases/run_cases.dart that follow. NOT yours (part G2 has them): lib/ui/reminder_lists/**, lib/ui/about/**, lib/ui/units/**, lib/ui/settings/**, lib/startup/**, lib/reminders/**, test/reminder_lists/**, test/ui/about/**, test/startup/**, test/reminders/**, integration_test/**, lib/navigation/**.

THE SOURCES OF YOUR POINTS (read each section "Should be corrected"): docs/step-7/reviews/m5/wave-2-review-f.md (7 points, and its two notes for the main session); round-k10-review.md (S1 to S4); round-k9-review.md (1 to 5); wave-1b-correction-review-b.md (1 to 6: several were done by the round K10: say which); wave-1b-review-b.md (1 to 6: the same); wave-1b-review-a.md (its points on the run screen: the sheet of the other answers of a sub-step, the spoken name of the value of a sub-step, the fourth cell test that asserts the four entries, the place of the child notes of the Sidewinder); decisions D87 (d), D88 (d), D89 (d) of docs/step-7/decisions.md.

CORRECTIONS DECIDED (decision D93):
(1) THE HOURS AND MINUTES READ BACK STRICTLY (decision D91 (d); wave-2-review-f.md, "Should" 1): a stored text of the form "<digits>:<digits>" with NO number whose minutes are 59 or less (for example "1:30": the field never writes it) is "anything else": it reads as CANNOT BE READ (the fields empty in a run in progress, the one neutral line; the line in a record), never as two fields that look like a duration while the run counts the value as missing. Only a text whose minutes are 60 or more is "not a duration yet".
(2) THE SAVE REFUSES WHAT THE FIELD NEVER PRODUCES ("Should" 2): saveHoursAndMinutes with a text whose minutes are not a whole number of 60 or more (":", "1:", "1:30", "000:5") is a programming error, refused as its negative number is (nothing written), in the real repository and in the fake, with a test of each such text.
(3) THE CITATION: the comment of the duration field and docs/step-7/database.md cite line 169 of REQUIREMENTS.md for "every time a field is changed, we need to save the current state": read REQUIREMENTS.md and write the line where that sentence is (the reviewers say 167).
(4) THE BUTTON OF A TIMER KEEPS ITS PLACE (decision D88 (d): on the device "Run again" becomes "Stop" 39 px lower, with and without the box of the offer, because the countdown is taller than the line "Time reached" that it replaces: a second touch at the same place lands on the edge of "Stop"): in the part of a timed step (lib/ui/run/parts/timed_step_part.dart) the button "Start timer" / "Stop" / "Run again" stays at the same place when a timer starts, stops or ends: the room of what is shown above it is kept (say how: the button above the lines that change, or a room of the height of the taller state), at 100% and 200%; nothing of what the timer records or of its alert changes (lib/ui/common/timer_alerts.dart and the wiring are not touched). Tests on the real shipped Sidewinder list for each timed step: the bounds of the button before the start, while it runs, after its end and after a stop: the same top. LOOK at a picture of each state.
(5) THE NAMES OF A SUB-STEP (wave-1b-review-a.md, "Should" 2 and 3): the sheet of the other answers of a sub-step and the spoken name of its value name the sub-step (the number of its step AND its own text, the way the box of a sub-step is already spoken: read how), not only "step 1"; no new sentence if the existing patterns of lib/l10n can say it; else one new text under the prefix runSubStep, a draft in the five languages.
NOT IN THIS TASK (reported, not built): the alert of the phone at the end of the timer of a timed SUB-step (D87 (d): it touches the path of the timer alerts; after the trip); the sentence of the offer that scrolls inside its box; the band left after typing at the top of the run (D89 (c): accepted); a decimal delay of the general rule; anything of lib/rules (wave-2-review-f.md, "Should" 7: for a later rules task).

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; YOUR TABLE: every point of every source: already done (the proof) / test added (the fault and what it printed) / correction (1) to (5) (commit, tests) / not done (why); "Points that need a decision"; a seam you changed, FIRST (none is expected); existing tests you corrected, each with its reason; the pictures of correction (4) and what you saw; "FOR THE DEVICE TESTER"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const G2 = `You are called as the implementer of this project, for PART G2 of task G (decision D93): THE REMINDER LISTS, THE ABOUT SCREEN, AND OLDER TESTS.

${RULES('wave2-g2')}

${HOW}

YOUR FILES: lib/ui/reminder_lists/**; lib/data/repositories/catalogue_repository.dart and its implementation for correction (1) only; lib/ui/about/** ; the five files of lib/l10n only where a correction needs a text (prefix reminderList); the tests of test/reminder_lists/**, test/ui/about/**, test/startup/**, test/reminders/**, test/ui/screen_cases/reminder_list_cases.dart and about_cases.dart; integration_test/timer_background_test.dart for point (5) only. NOT yours (part G1 has them): lib/ui/run/**, lib/ui/run_closing/**, lib/data/repositories/database_runs_repository.dart, test/ui/run/**, test/completion/**, test/history/**, test/ui/screen_cases/run_cases.dart. Not anyone's in this task: lib/startup/** and lib/reminders/** (tests of them only), lib/ui/units/**, lib/ui/settings/**, lib/navigation/**, the notifications.

THE SOURCES OF YOUR POINTS: docs/step-7/reviews/m5/wave-2-review-e.md ("Should be corrected" 1 to 8); wave-1b-correction-review-d.md (1 to 6) and wave-1b-review-d.md (1 to 5); decision D62 (g) of docs/step-7/decisions.md (three tests of the cell reminders wiring: "a test that stop() waits for a pass in progress; a failed launch of the gate test stops what it started; on the Linux target the gate test cannot see an alarm that is not set again: say it in its header or clear the fake between two starts"); decision D71 (b) (the phase "observe" of integration_test/timer_background_test.dart failed by its own procedure: "installing the next build over the application makes Android 16 remove the notifications": read docs/step-7/trip-device-run.md, what failed, and correct the PROCEDURE that the test's header and its phases describe so that a device-tester can pass it; you run it on no device: say what you changed and why it can pass); decision D69 (d) (read it; ${MAP} marks most of its items "not verified": verify each in the code: done, open, or overtaken; write the tests that are yours by the files above; list the others).

CORRECTIONS DECIDED (decision D93):
(1) A RETIRED REMINDER LIST IS KEPT OUT (wave-2-review-e.md, "Should" 1): when a newer version of a reminder list is seeded, or its model is retired, the unit and the screen after a completion show only the current one: FIRST the test (a catalogue with a retired version beside the current one, built through the real seeding: read how the seeding marks what is no longer shipped); if the test shows that the retired one is listed, correct the catalogue (the home screen and the checklists already choose the current definition: read how and do the same).
(2) THE RESET OF THE FREE TIMER IS NOT WHERE ITS STOP WAS ("Should" 5: with gloves a double touch stops it and at once sets it back to 0:00, and the time is lost): "Reset" is drawn at ANOTHER PLACE than "Stop" (read what the timer does today and keep it: only the place changes): after "Stop" the time stays shown, the place where "Stop" was holds nothing that a second touch can use to lose that time (say what is drawn there), and "Reset" needs a touch elsewhere. Tests: two touches at the place of "Stop" never bring the time back to zero. LOOK at a picture of each state at 100% and 200%.
(3) THE FIRST LIST AFTER A COMPLETION DOES NOT READ LIKE A THIRD CLOSING LINE ("Should" 6): more room and a divider above the reminder lists on the screen after a completion (the two closing lines of REQUIREMENTS.md stay as they are and stay first; nothing changes when no reminder list follows: the test that compares the Sidewinder completed screen still passes unchanged). A picture.
(4) THE GUARD "THE VERSION IS SHOWN ONLY ON THE ABOUT SCREEN" (wave-1b-correction-review-d.md, "Should" 1 to 3): it also sees extension members and top-level functions of lib/data, a name written in camel case, and it does not take "conversion" for "version".
(5) The procedure of the device test of D71 (b), above.
NOT IN THIS TASK (reported): a reminder list opened from the home screen with no unit chosen (wave-2-review-e.md, "Should" 8); anything that needs a file that is not yours.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; YOUR TABLE: every point of every source: already done (the proof) / test added (the fault and what it printed) / correction (1) to (5) (commit, tests) / not done (why); "Points that need a decision"; existing tests you corrected, each with its reason; the pictures and what you saw; "FOR THE DEVICE TESTER" (the procedure of point (5), step by step); "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (name, what, impl, lens) => `You are called as the reviewer of this project.

You read PART ${name} of task G: ${what}. ${SITUATION}

The branch will be merged into main by the main session and will be in the next package that Arnaud installs. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen, for a seam or a stored form changed, or for a whole check that does not pass; everything else goes under "Should be corrected" (later).

Commit to read: ${impl.end_commit} (branch ${impl.branch}, cut from main at ${args.main}); the part is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${impl.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${impl.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-wave2-${name.toLowerCase()} (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

READ: decision D93 of docs/step-7/decisions.md; the brief of the implementer (tools/workflows/after-trip-wave-2-g.js, the constants HOW and ${name}); its report, at the end of this brief (trust none of its claims).

YOUR LENS: (1) THE TABLE: take ten points of it at random, among them every one marked "already done": verify each yourself. (2) EACH NEW TEST PROVES ITS POINT: plant the fault its point names: it fails. (3) ${lens} (4) NOTHING ELSE CHANGED: every hunk belongs to a point of the table or to a correction decided; no seam, no stored form (docs/step-7/decisions.md, D91), no rule, no text beyond what a correction allows; no assertion weakened (every changed line of an existing test, with its reason); the files of the other part untouched. (5) Six faults of your own in what the corrections changed; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${impl.report}`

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



const impl = (prompt, label, phaseName) => agent(prompt, { label, phase: phaseName, agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
const review = (prompt, label) => agent(prompt, { label, phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
const ok = (r) => r && !r.stopped && r.check_exit_code === 0

const [g1, g2] = await parallel([
  async () => {
    const i = await impl(G1, 'implementer G1: the run screen and what it stores', 'G1')
    if (!ok(i)) return { impl: i, review: null }
    const r = await review(REVIEW('G1', 'the run screen and what it stores', i,
      'THE CORRECTIONS DECIDED, by your own probes on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915, 100% and 200%) and on a real database: (1) each text that D91 (d) calls unreadable, among them "1:30" and "0:59", put by hand in a database: the screen and the record say that it cannot be read and show no duration; "1:60" and ":99" still show the fields as typed and the line of the minutes; a duration typed on the screen is stored exactly as before this part (the three columns, for five durations). (2) the save refuses each text the field never produces and writes nothing. (4) the button of each timed step keeps its top through a start, a stop, an end and a run again, at 100% and 200%; what the timer writes (read the saves on the fake) and its alert (the calls on the fake of the timer alerts) are the same as before this part, call for call. (5) what a screen reader hears for a sub-step, by the semantics tree.'), 'reviewer: part G1')
    return { impl: i, review: r }
  },
  async () => {
    const i = await impl(G2, 'implementer G2: the reminder lists, the About screen, older tests', 'G2')
    if (!ok(i)) return { impl: i, review: null }
    const r = await review(REVIEW('G2', 'the reminder lists, the About screen and older tests', i,
      'THE CORRECTIONS DECIDED: (1) on a real database of your own seeded twice (a first version of an INVENTED model with a reminder list, then a second version of it): the unit and the screen after a completion show the current list only; a run completed under the first version shows what that run froze, or the current one: say which and whether it is right by REQUIREMENTS.md line 100 and the documents of the seeding. (2) the free timer: no sequence of two touches at one place loses a time; the time it shows still follows the clock. (3) the completed screen of the Sidewinder is unchanged, text and place (its test passes unchanged); with a reminder list the two closing lines stay first. (4) the guard of the version: plant each case its point names. (5) the procedure of the device test: read it as a device-tester would: can each phase be run in the order written without the fault that D71 (b) describes; no device is started.'), 'reviewer: part G2')
    return { impl: i, review: r }
  },
])
return { g1, g2 }
