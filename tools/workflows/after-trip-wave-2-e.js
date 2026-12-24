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
  name: 'after-trip-wave-2-e',
  description: 'Milestone M7, what the trip build left out, wave 2, task E (decision D90): the reminder lists (FIELD-21, FIELD-51 to FIELD-54): a list of kind reminder is shown as text, with no tick and nothing recorded; after the completion of the checklist it follows, and at any time from the unit; a free timer on the reminder screen. No shipped list is a reminder list: tests on invented content. One implementer and one reviewer, on Opus 5.5.',
  phases: [
    { title: 'E', detail: 'the reminder lists: the screen, its two entries, the free timer' },
    { title: 'Review', detail: 'one reviewer on the branch' },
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

const SITUATION = `THE SITUATION. REQUIREMENTS.md is the source of truth. Milestones M5 (running a checklist), M6 (timers, the linearity worksheet) and M7 (completion, abort, history) were built as a "trip build", cut to what a dive trip of Arnaud, the domain expert, needed (decisions D60 to D85 of docs/step-7/decisions.md; D61 (k) lists what was cut). He tests that build on his phone now (a Pixel 8a, Android 16, about 412 dp wide; the Sidewinder checklist). ${MAP} is the map of what those milestones still owe before their gates: 15 requirements that no test proves, each with its sentence and what it takes. Its first wave is on main (decisions D86 to D89: sub-steps that can be ticked, the offer to redo the positive check, the About screen of a list). Decision D90 cuts the first task of its second wave: task E, the reminder lists. THE MAP IS ANOTHER AGENT'S READING: before you build on a statement of it, verify it in the code or in the file it names; if a premise of your task is false, STOP and say so first.`

const RULES = (scratch) => `You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}${scratch} (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A PART STANDS: a usage limit of the account may cut you, and only what is committed is kept; NOTHING FROM MEMORY: no limit, level, duration or sentence about rebreathers or cells comes from you; a sentence of yours that a diver reads says only what REQUIREMENTS.md or a decision says, quoted in its description; test data that is not from a source is INVENTED and named so; a point of presentation is a decision you take and list under "Decisions taken" (decision D20); "Questions for Arnaud" is "none" unless a diving question that no file answers comes up; the wall tests and the checks of the repository are never loosened; a text that a diver reads is a draft in the FIVE files of lib/l10n: a new key after the last key of its prefix, with the draft mark and, in de, es and pl, the note that the translation is to be reviewed, as test/l10n asks; an existing test that your change makes wrong is corrected in its wrong lines only, never an assertion weakened, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass on what you add; every new screen or new state of a screen has its case in test/ui/screen_cases (the five languages, 100% and 200%); a test that proves a requirement names it as the other tests do, so that "python3 -I tools/gate.py <milestone>" counts it: say the line of the gate before and after; tools/check.sh must exit 0 on your last commit, with a clean tree, before you report). THE SEAMS of the trip build (lib/data/repositories/runs_repository.dart, run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/common/timer_alerts.dart, the route arguments, the constructors of CompleteButton and RunClosingMenu) are not changed in signature or meaning, except where your task says so below. The database schema is closed at version 2 and the checklist file format may only grow: your task needs neither; if you find that it does, STOP and say so.

THEN LOOK AT YOUR OWN WORK (a test in your scratch folder that pumps your screens on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: docs/step-7/reviews/m5/round-k5-report.md says how): at 100% and 200%, in English and in the longest of the five languages; LOOK at each with your Read tool (no text cut or squeezed, the touch targets whole and apart) and commit the four best into docs/step-7/trip-device-run/ under the names your task gives.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; THE PREMISES of the map that you verified, each with the code line, and any that is false, FIRST; a seam that you changed, FIRST; each part of your task: done (commit, tests, the fault and what it printed) or not done and why; the line of tools/gate.py for your requirements before and after; the pictures and what you saw in them; existing tests you corrected, each with its reason; the new or changed texts in the five languages, each with the sentence of REQUIREMENTS.md or of a decision that it follows; "FOR THE DEVICE TESTER": what to do on a device to see each part, step by step; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`


const E = `You are called as the implementer of this project, for TASK E of wave 2 (decision D90): THE REMINDER LISTS. Requirements FIELD-21, FIELD-51, FIELD-52, FIELD-53 and FIELD-54 of milestone M7 (${MAP}, "FIELD-21" to "FIELD-54" and, in "A proposed cut", task E: read them).

${RULES('wave2-e')}

THE SOURCE, quoted (read it yourself in REQUIREMENTS.md, line 100, whole): "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version. A reminder list is text only in the first version: it has no ticks and nothing is recorded for it. It is shown after the checklist is completed, and it can be shown at any time from the unit. A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded. A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick. The reason is practical: at that point of the pre-dive routine divers are fully equipped and may not have their phone with them, and gloves can prevent the use of a touch screen." NONE of the four lists it names exists in the application yet (the only shipped model is the Sidewinder, which has no list of kind reminder): you write NO content; every list of your tests is INVENTED and named so.

YOUR FILES: new lib/ui/reminder_lists/** (NOT lib/ui/reminders nor lib/reminders: those names are the cell age reminders); a new lib/navigation/routes/reminder_list_routes.dart; ONE line in lib/navigation/app_navigation.dart and one route class in the route arguments (an ADDITION); lib/data/repositories/catalogue_repository.dart and its implementation (the reminder lists of a stored definition, with their rows and what they follow), or a new repository exposed by lib/startup/application_data.dart if that is the honest place (say which and why); lib/ui/units/unit_screen.dart (the rows that open a reminder list: nothing else of it); lib/ui/run_closing/completed_screen.dart (what is shown after a completion: nothing else of it); the five files of lib/l10n, prefix "reminderList" (NOT "reminder", which the cell reminders use); new tests test/reminder_lists/**, a new test/ui/screen_cases/reminder_list_cases.dart with its one line in all_cases.dart; docs/step-7/gates.md, the row M7 only: its folder of the reminder-list tests becomes test/reminder_lists/ (the folder test/reminders/ holds the cell reminders: read what gates.md says about changing a row, its line near 53, and do as it says). NOT yours: lib/ui/run/** (if the rows of a reminder list are best drawn by a widget of the run screen in its read-only mode, USE it without changing it; if it cannot be used unchanged, draw the rows in your own folder and say why), lib/ui/common/timer_alerts.dart and everything of the notifications (the free timer below needs none), the settings, the database schema, the file format.

WHAT YOU BUILD (decision D90).
(1) THE DATA (verify what the map says: the format has lists of kind reminder, which carry no tick, no value and no duration, and "shownAfter": the lists a reminder list follows; the seeding stores them; a run is never of a reminder; the home screen shows the word of the kind and the row of a list opens its About screen since wave 1). The catalogue gives, for a unit's model as it is stored: its reminder lists, each with its title, its rows in the order of the file (their kind, their text, their parent), and the lists it follows; each as decided or not decided (never a guess). Nothing is written: there is no table, no row and no record for a reminder list (line 100: "nothing is recorded for it"); a test holds that opening and leaving one writes nothing (the change signal of the database stays silent, or the files do not change: say how you prove it).
(2) THE SCREEN OF A REMINDER LIST (FIELD-51): its title; every row as TEXT, in the order of the file, a sub-row under its row; NO tick, no field, no button on a row (line 100: "text only", "it has no ticks"); the draft notice if the list is not validated, as the other screens show it; the frame of the screens of M4 (the bar, the way back). It must be readable without a touch once it is open: no part of the list is folded.
(3) FROM THE UNIT, AT ANY TIME (FIELD-53): on the screen of a unit, under its checklists, one row per reminder list of its model, by its title, which opens the screen of (2); nothing when the model has none (the Sidewinder: the screen of a Sidewinder unit is unchanged: a test compares). Also for an archived unit and while a checklist is in progress on the unit (reading a reminder changes nothing).
(4) AFTER THE CHECKLIST IS COMPLETED (FIELD-52): on the screen that follows a completion (lib/ui/run_closing/completed_screen.dart), after its closing lines, each reminder list whose "shownAfter" names the list just completed is SHOWN IN PLACE: its title as a heading and its rows as text, with no touch needed to see them (line 100 gives the reason: gloves, the phone put away: a button to touch would defeat it); nothing is shown after an abort or a cancel, and nothing when no reminder list follows the list (the Sidewinder: the completed screen is unchanged: a test compares). In the record of a past checklist: not shown (the record shows what was recorded, and nothing of a reminder list is).
(5) THE FREE TIMER (FIELD-54; "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."): on the screen of (2), and under a reminder list shown after a completion, ONE timer that counts UP from zero (a stopwatch: "Start", then the time elapsed in minutes and seconds with "Stop", then "Reset"): a decision of presentation of the main session (D90): the sentence gives no duration and ties the timer to no step, so nothing can say when it would end; it therefore needs no alert and touches no notification. It lives in memory only (it is gone when the screen is left; say what happens when the application goes to the background and comes back: the time shown is the time really elapsed since "Start", from the clock the screens use, not a count of ticks), writes nothing, and is never tied to a row. Its buttons at the size of the touch targets of the run screen (gloves). A screen reader hears the time when it is asked, not every second.
(6) TESTS, on INVENTED content (a model with a checklist and two reminder lists, one that follows the checklist and one that follows nothing, with rows, a sub-row and a text in two languages; named INVENTED) built through the real seeding and the real repositories where the other screen tests do so: each of FIELD-21 (a list of kind reminder is never offered to start: nowhere a "Start" for it; quote where the application already refuses to start one), FIELD-51, FIELD-52, FIELD-53, FIELD-54, each test naming its requirement so that "python3 -I tools/gate.py M7" counts it (say its line before and after: 6 not proven before; CHK-47 stays); the Sidewinder unit and its completed screen unchanged; nothing written; the semantics tree of each screen; the room at 200% in the five languages (the screen cases); the timer with a controlled clock (started, a minute later, the application left and brought back two minutes later, stopped, reset). FAULTS, each seen to fail: a tick drawn on a row of a reminder list; a reminder list offered to start; the list shown after an abort; the list that follows nothing shown after the completion; the row of the unit opening another list; the timer counting ticks instead of the clock; something written when a reminder list is opened.
PICTURES: wave2-e-reminder-list-100.png, wave2-e-reminder-list-200.png, wave2-e-completed-with-reminder.png, wave2-e-unit-rows.png.`

const REVIEW = (impl) => `You are called as the reviewer of this project.

You read TASK E of wave 2: the reminder lists (FIELD-21, FIELD-51 to FIELD-54). ${SITUATION}

The branch you read will be merged into main by the main session. It changes nothing that Arnaud sees today (no shipped list is a reminder list), but it is how the pre-entry lists of the other units will be shown. Say "do not merge yet" only for what would make a diver see something wrong, be unable to use a screen, or for a requirement that the task claims and does not prove, or a write where none may be; everything else goes under "Should be corrected" (later).

Commit to read: ${impl.end_commit} (branch ${impl.branch}, cut from main at ${args.main}); the task is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${impl.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${impl.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-wave2-e (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

READ: REQUIREMENTS.md line 100, whole; decision D90 of docs/step-7/decisions.md; ${MAP}, the requirements of this task; the brief of the implementer (tools/workflows/after-trip-wave-2-e.js, the constant E); its report, at the end of this brief (trust none of its claims); its pictures docs/step-7/trip-device-run/wave2-e-*.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: (1) EACH REQUIREMENT, sentence by sentence of line 100: quote it and say which test proves which part (remove the feature in your copy: the test fails); "python3 -I tools/gate.py M7" before and after. (2) NOTHING IS RECORDED AND NOTHING IS TICKED: search the diff for any write, any table, any save; open and leave a reminder list on a real database of your own and compare the file before and after (or the change signal); no tick, field or button on a row, in the code and in the semantics tree. (3) THE TWO ENTRIES, on INVENTED content of your own (another model than the implementer's: two checklists and three reminder lists, one following each checklist and one following nothing; one with its title not decided): from the unit: every reminder list of the model and only those; after a completion: exactly those that follow the completed list, in place, with no touch; not after an abort, a cancel, nor in a record. (4) WHAT ARNAUD HAS TODAY IS UNCHANGED: the screen of a Sidewinder unit and the completed screen of a Sidewinder run draw the same before and after (compare the screen cases or the trees at both commits). (5) THE TIMER: it reads the clock (advance a controlled clock without pumping frames, send the application to the background and back); it writes nothing, schedules nothing, asks no permission (search the diff for the notification interface and TimerAlerts: none); it is gone when the screen is left; its touch targets; what a screen reader hears. (6) EVERY TEXT that a diver reads (the keys "reminderList*" of the five files): each says no more than line 100 (quote both); none names a list, a unit or a procedure; the five languages, with their marks. (7) NOTHING ELSE CHANGED: every hunk belongs to the task and to its files; the routes: an addition; the row M7 of docs/step-7/gates.md changed as gates.md itself allows (quote its rule); no assertion weakened (every changed line of an existing test, with its reason); the wall tests unchanged. (8) Eight faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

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


const i = await agent(E, { label: 'implementer E: the reminder lists', phase: 'E', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!i || i.stopped || i.check_exit_code !== 0) return { impl: i, review: null }
const r = await agent(REVIEW(i), { label: 'reviewer: task E, the reminder lists', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { impl: i, review: r }
