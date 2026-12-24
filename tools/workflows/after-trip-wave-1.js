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
  name: 'after-trip-wave-1',
  description: 'Milestones M5 and M7, what the trip build left out, wave 1 (decision D86): three tasks in three worktrees, each with its reviewer: A, the rows of the run (a sub-step that has a tick can be ticked; the fourth cell of a unit); B, the offer to redo the positive check when a checklist is opened again after a long pause; D, the "About" screen of a list (its version, the documents it was made from). Three implementers, three reviewers and one domain-checker, on Opus 5.5.',
  phases: [
    { title: 'A', detail: 'the rows of the run: sub-steps, the fourth cell' },
    { title: 'B', detail: 'the offer to redo the positive check' },
    { title: 'D', detail: 'the About screen of a list' },
    { title: 'Review', detail: 'one reviewer per task, one domain-checker on B' },
  ],
}

// args: { main }   the commit of main the wave is cut from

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

const A = `You are called as the implementer of this project, for TASK A of the wave (decision D86 (a)): THE ROWS OF THE RUN: sub-steps, and the fourth cell. Requirements FIELD-16 and CELL-05c of milestone M5 (${MAP}, "FIELD-16" and "CELL-05c": read both).

${RULES('wave1-a')}

YOUR FILES: lib/ui/run/run_rows.dart; the five files of lib/l10n for the key runSubStepNotSupported only (and a new key only if a sub-step needs a sentence: prefix runSubStep); new tests test/ui/run/sub_steps_test.dart, test/ui/run/four_cells_test.dart, test/data/repositories/runs_repository_four_cells_test.dart; a new file of screen cases test/ui/screen_cases/sub_step_cases.dart with its one line in all_cases.dart. NOT yours: run_view.dart, the repositories, test/support/fake_runs_repository.dart, test/ui/screen_cases/run_cases.dart, lib/ui/run/run_screen.dart (task B has them).

WHAT YOU BUILD.
(1) FIELD-16 (REQUIREMENTS.md line 96: "Sub-steps: some checklists print sub-steps under a step (the FX CCR does). They are shown under their step."). TODAY (verify each): a row with a parent is indented by one fixed level; EVERY sub-step is drawn as text with the note runSubStepNotSupported ("This version of the application cannot tick a sub-step: it is shown as text."); yet a sub-step that has its own tick has a step view in the run view and the completion check counts its tick (lib/rules/completion.dart): a sub-step whose tick is mandatory would stop the completion with no way to answer it. No shipped list has a sub-step. BUILD: a sub-step that HAS a tick is drawn as a step is drawn (its box, its state, its other answers, its values, its timer if it has one: the same widgets, nothing new), under its step; a sub-step that has NO tick is drawn as text, as today, WITHOUT the note; each level of nesting is indented one step more than its parent (say how deep you go and what happens beyond: the room at 200% decides); a screen reader hears that the row is a sub-step of its step only if the application already says such things of a row (do not invent a sentence: if none exists, say so under "What I did not do"). The key runSubStepNotSupported goes from the five files if nothing uses it any more. TESTS on an INVENTED list (named so) with a step, an unticked sub-step, a ticked mandatory sub-step and a sub-step of a sub-step, built with the real run view on the real repository where the other tests of the run screen do so: shown under their step in the order of the file; the ticked one can be passed and failed by a touch and its state is saved; the completion is stopped while it is not answered and passes once it is; the text one takes no touch; nothing of it at 412 x 915 and at 200% is squeezed. FAULTS: every sub-step drawn as text again; a sub-step drawn before its step; the tick of a sub-step not saved; the note still shown.
(2) CELL-05c (line 137: "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."). The map says it is BUILT and has no test that names it (verify: one slot per position, 1 to the number of cells of the unit; the completion counts the same positions). TESTS ONLY, on an INVENTED model that allows 3 and 4 cells with a value per cell (named so; no shipped model has 4 cells: do not write one): a unit of 4 cells: the run view has 4 slots, the run screen draws a fourth millivolt field, a value typed in it is saved for position 4, the completion asks for position 4; the same list on a unit of 3 cells: 3 slots, no fourth field. If a test shows that something is NOT built, say it FIRST and correct it only inside lib/ui/run/run_rows.dart; anything else is reported, not changed. FAULT, in a copy: the slots limited to 3: which test fails.
PICTURES: wave1-a-sub-steps-100.png, wave1-a-sub-steps-200.png, wave1-a-four-cells-100.png, wave1-a-four-cells-200.png.`

const B = `You are called as the implementer of this project, for TASK B of the wave (decision D86 (b)): THE OFFER TO REDO THE POSITIVE CHECK. Requirements CHK-28, CHK-29 and CHK-30 of milestone M7 (${MAP}, "CHK-28" to "CHK-30": read them).

${RULES('wave1-b')}

THE SOURCES, quoted (read them yourself, do not take them from this brief): REQUIREMENTS.md line 169: "When a checklist is reopened after a long pause, the earlier ticks stay as they are, and it reopens where it was left. We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check." The plan, docs/step-5/plan.md, default P29: "The 6 hours of the offer to redo the positive check count from the last change made in the checklist."; P27: "The delay before the offer to redo the positive check (6 hours) is a setting." (the SETTING is not in this task: wave 2). The value: general rule GR3 of docs/content/cell-types.md ("delay after which a checklist reopened after a long pause offers to redo the positive check, counted from the last change made in the checklist", "Value: 6 h"), which the generated file assets/checklists/cell-types.json carries and lib/rules/general_rules.dart reads: THE NUMBER IS READ FROM THERE, never written in the code (the tests of lib/rules refuse a shipped number in the code: docs/step-7/rules.md says how).

YOUR FILES: a new lib/rules/redo_offer.dart; lib/data/repositories/run_view.dart, database_runs_repository.dart and test/support/fake_runs_repository.dart FOR ONE ADDITION ONLY (below); lib/ui/run/run_screen.dart and lib/ui/run/run_places.dart (and a new file of lib/ui/run for the line of the offer); test/ui/screen_cases/run_cases.dart; the five files of lib/l10n, prefix "redo"; new tests test/rules/redo_offer_test.dart, test/ui/run/redo_offer_test.dart, and the tests of the repository that follow the addition. NOT yours: lib/ui/run/run_rows.dart (task A), the settings, the timers.

WHAT YOU BUILD (decision D86 (b)).
(1) THE RULE, pure (no clock of its own, no file: it is given the instant of now): the offer is made when the run is in progress, at least one row of its list that applies to this unit has the role of the positive check (StepRole.positiveCheck: read how lib/rules finds the rows of a role and whether a row applies), and the time from the last change made in the checklist (RunHead.lastChangedAt) to now is the delay of GR3 or more. At the delay exactly: offered (a decision of presentation of the main session: "after 6 hours" is read as "6 hours or more"; say it in the comment with D86). When the general rule is not decided or its form is not one the rules know: no offer, and nothing is guessed (say what the rules do today with such a rule). Tests with a controlled instant: one second under the delay: no; at the delay: yes; a list with no positive check: never; a positive check on a row that does not apply to this unit: no; a run that is closed: no; the number taken from the shipped cell types file AND from an INVENTED file with another delay (so that a 6 written in the code fails).
(2) THE ONE ADDITION TO A SEAM: the run view says which rows carry the positive check: ONE new field on RunView (run_view.dart), OPTIONAL WITH A DEFAULT (an empty list) so that every existing construction of a RunView, in lib and in test, compiles unchanged (task A writes new tests on the view at the same time as you); filled by the real repository and by the fake; equal views stay equal (props). Nothing else of run_view.dart, runs_repository.dart or the other seams changes. If the view already lets the screen find those rows (a role on the row), USE THAT and add nothing: say which.
(3) THE SCREEN (lib/ui/run): WHEN the run screen opens on a run in progress, and when the application comes back to the foreground with that screen shown, the rule is asked with the clock the screen already uses for its timers (find it; no DateTime.now() of your own in a widget); it is NOT asked while the screen simply stays open (no line appears by itself under the diver's eyes). When the offer is made: ONE box in the information style (NoticeBox) at the top of the list of the run, under its header, with one sentence and two buttons. The sentence says only what line 169 says: that the checklist was last changed 6 hours ago or more (the number shown is the delay of the rule, with its unit, never a literal), that the earlier ticks stay as they are, and that the positive check can be done again; it gives NO reason of its own and says nothing about the negative check beyond what line 169 says (if you quote its parenthesis, quote it exactly in the description and keep the sentence to "the negative check is not offered"; simpler: do not mention the negative check on the screen). Button 1, "Go to the positive check": the list brings the row of the positive check into view (the way the final confirmation brings a row into view: lib/ui/run/run_places.dart, RunRoutes.openRun with focusStepKey: read how it is done and reuse it); with several such rows, the first in the order of the list. Button 2, "Not now": the box goes until the screen of this run is opened again. NOTHING is changed by the offer or by its buttons: no tick, no state, no value, no time held (line 169: "the earlier ticks stay as they are"): the diver redoes the check himself with the row as it is (running its timer again overwrites its time held: decision D61 (h): say what the row offers today when its step is already passed and its timer has run, and whether a diver CAN run it again; if he cannot, say it FIRST: it is the heart of the offer, and do not change the timer part: report). As soon as a change is made in the checklist the box goes (the last change is now). In a record (read only): never. A screen reader hears the sentence once when the box appears, then its two buttons.
(4) TESTS (test/ui/run/redo_offer_test.dart) on the REAL shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart; it has a positive check: say which row and quote its line of docs/content/sidewinder.md) with a controlled clock: opened under the delay: no box; opened at the delay: the box, its sentence with the delay of the file, its two buttons; "Go to the positive check": that row is in view and nothing was saved (read the saves on the fake); "Not now": gone, and back when the screen is opened again; a change of any row: gone; the application left and brought back after the delay with the screen open: the box; the screen left open across the delay with no return to the foreground: no box; on an INVENTED list with no positive check: never; in a record: never; what a screen reader hears, by the semantics tree; the room at 200% in the five languages (the screen case). FAULTS: the delay written as a number in the code; the offer made under the delay; the offer on a list with no positive check; "Not now" forgotten at once; "Go to the positive check" changes a tick; the box shown in a record; the box still shown after a change.
PICTURES, on the real list: wave1-b-offer-100.png, wave1-b-offer-200.png, wave1-b-after-go.png (the row of the positive check in view), wave1-b-offer-longest-language.png.
FOR THE DEVICE TESTER, in your report: how to pass the delay on a device without waiting (the clock of the device set forward: say what the application reads, the wall clock or another, so that the tester knows whether setting the clock of Android forward by seven hours and coming back to the application is enough).`

const D = `You are called as the implementer of this project, for TASK D of the wave (decision D86 (c)): THE "ABOUT" SCREEN OF A LIST. Requirements PRE-22b and PRE-23 of milestone M7 (${MAP}, "PRE-22b" and "PRE-23": read them).

${RULES('wave1-d')}

THE SOURCE, quoted (read it yourself): REQUIREMENTS.md line 223: "Versions are our own for every checklist: we do not use the manufacturer's versioning. The version is only shown in an "About" or "Info" tab of the checklist. That tab also names the manufacturer's document and revision the checklist was made from."

YOUR FILES: new lib/ui/about/** (the screen and its view model), a new lib/navigation/routes/about_routes.dart; ONE line in lib/navigation/app_navigation.dart and one route class in the route arguments (an ADDITION: the existing routes and their arguments do not change); lib/data/repositories/catalogue_repository.dart (and its implementation) to give, for a list, its version and the documents it was made from; lib/ui/home/home_screen.dart for the touch of the row of a list only; a new test/ui/screen_cases/about_cases.dart with its one line in all_cases.dart; the five files of lib/l10n, prefix "about"; new tests test/ui/about/** and the tests of the catalogue that follow. NOT yours: lib/ui/run/**, lib/ui/units/**, the settings.

WHAT YOU BUILD (decision D86 (c)).
(1) THE DATA. Verify what the map says the checklist file already carries (lib/data/format/format_model.dart: the version of a list, "madeFrom", a source document with its document name and its revision; the shipped Sidewinder: which documents, which revisions, one of them with no revision printed: quote the lines of assets/checklists/sidewinder.json or of its sheet docs/content/sidewinder.md). The catalogue gives them for one list of a stored definition, each as decided or not decided (a sheet may leave one open: the screen then says "not decided" with the words the application already uses for that, never a guess). The home screen keeps reading what it read.
(2) THE SCREEN "About this checklist": reached by a touch on the row of a list on the home screen (the row "opens nothing" today: lib/ui/home/home_screen.dart, _ListRow: verify): the title of the list; what kind of list it is (the words the home screen uses); "Version" with the application's own version of that list (line 223: "Versions are our own for every checklist"); under a heading, EACH document the list was made from, by its name as the file gives it, with its revision, or, for a document whose revision is "none printed" in the file, a line that says that the document prints no revision (the words say only that; read how the file marks it); the draft notice, if the list is not validated, as the other screens show it (DraftNotice: read when the screens show it). Nothing can be changed on this screen. A screen reader hears the heading, then each line once. The frame of the screens (the bar with its title and its way back) as the other screens of M4 use it.
(3) THE VERSION IS SHOWN ONLY THERE: a test searches every other screen case of the application (test/ui/screen_cases: all the cases, the five languages) for the version of a list and finds it on the About cases only; and a source test that no file of lib/ui outside lib/ui/about reads the version of a list.
(4) TESTS: on the shipped Sidewinder: the screen shows its version and its documents as the generated file holds them (the expectation read from the file, with a reader of its own, not from the screen's code); on an INVENTED file (named so): two documents, one with a revision and one with none printed, a list whose version is not decided; the touch on the row of the home screen opens the screen of THAT list; the way back; the semantics tree; the room at 200% in the five languages. FAULTS: the revision of another document shown; "none printed" shown as an empty line; the version shown on the home screen; the row of the home screen opening the wrong list; a document left out.
PICTURES: wave1-d-about-sidewinder-100.png, wave1-d-about-sidewinder-200.png, wave1-d-about-longest-language.png, wave1-d-home-row.png.`

const REVIEW = (name, what, impl, lens) => `You are called as the reviewer of this project.

You read TASK ${name} of a wave of three: ${what}. ${SITUATION}

The branch you read will be merged with the two other tasks of the wave by the main session, checked together, looked at on a device, and may then become a package that Arnaud installs during his trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen, or for a requirement that the task claims and does not prove; everything else goes under "Should be corrected" (later).

Commit to read: ${impl.end_commit} (branch ${impl.branch}, cut from main at ${args.main}); the task is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${impl.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${impl.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-wave1-${name.toLowerCase()} (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

READ: decision D86 of docs/step-7/decisions.md; ${MAP}, the requirements of this task; the brief of the implementer (tools/workflows/after-trip-wave-1.js, the constant ${name}); its report, at the end of this brief (trust none of its claims); its pictures docs/step-7/trip-device-run/wave1-${name.toLowerCase()}-*.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: ${lens} AND FOR EVERY TASK: each requirement that the task claims: quote its sentence from REQUIREMENTS.md and say which test proves which part of it (a test that would pass with the feature removed proves nothing: remove the feature in your copy and see); "python3 -I tools/gate.py" for its milestone before and after; every hunk belongs to the task and to its files; the seams: only what the brief allows; no assertion weakened (every changed line of an existing test, with its reason); the texts: each new sentence says no more than the source its description quotes (quote both), the five languages hold it with their marks; what a screen reader hears (print the semantics tree); the room at 200%; eight faults of your own, and for each which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${impl.report}`

const DOMAIN = (impl) => `You are called as the domain-checker of this project.

${SITUATION}

YOU CHECK TASK B of the wave: the offer to redo the positive check (requirements CHK-28, CHK-29, CHK-30). Commit ${impl.end_commit} (branch ${impl.branch}, cut from main at ${args.main}). Read it WITHOUT a checkout of your own: "GIT_OPTIONAL_LOCKS=0 git -C ${ROOT} show ${impl.end_commit}:<path>" and "git -C ${ROOT} diff ${args.main} ${impl.end_commit}"; you change nothing anywhere and run no test suite. ${NO_ADVISOR}

ONE BY ONE, each with its status (agrees, differs, not sourced) and its source quoted: (1) THE DELAY: where the code takes it from (the general rule GR3 through the generated cell types file: follow it from docs/content/cell-types.md, "General rule GR3", to the file, to lib/rules, to the screen); that no 6 and no 21600 is written in lib/ for it; what "6 h" becomes on the screen in each of the five languages (the number and its unit). (2) FROM WHEN IT COUNTS: REQUIREMENTS.md line 169 and the plan's default P29 ("count from the last change made in the checklist"), against what the rule reads. (3) ON WHICH CHECKLISTS: "on every checklist that has a positive check": which row of the shipped Sidewinder carries the role, quoted from docs/content/sidewinder.md and from the generated file; that a list without it gets no offer. (4) EVERY SENTENCE THAT A DIVER READS in this task (the keys "redo*" of the five files of lib/l10n at that commit): word by word against line 169: nothing added about why, about the negative check, about oxygen, about what the diver should do, that line 169 does not say; "the earlier ticks stay as they are": true of what the code does (does any button change a tick, a state, a time held: read the diff); the four translations say the same and no more (as remarks where you cannot judge a language). (5) WHAT THE OFFER LEADS TO: the row it brings into view is the positive check and not the negative one (the roles in the code and on the sheet). (6) Anything the task states about rebreathers, cells or checks that no source gives.

Your report: each point with its status and its sources; "Differences" (what the code or a text says that a source does not, or the reverse); "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, verdict is "merge" when nothing differs and "do not merge yet" otherwise, and report is your whole report.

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
const domain = (prompt, label) => agent(prompt, { label, phase: 'Review', agentType: 'domain-checker', schema: REVIEW_SCHEMA })
const ok = (r) => r && !r.stopped && r.check_exit_code === 0

const [a, b, d] = await parallel([
  async () => {
    const i = await impl(A, 'implementer A: sub-steps that can be ticked, the fourth cell', 'A')
    if (!ok(i)) return { impl: i, reviews: null }
    const reviews = [await review(REVIEW('A', 'the rows of the run: a sub-step that has a tick can be ticked (FIELD-16); the fourth cell of a unit (CELL-05c)', i,
      '(1) THE DEFECT THAT THE MAP FOUND: on a list of your own (INVENTED) with a mandatory ticked sub-step: before this task the completion was stopped with no way to answer; now it can be answered and the completion passes; the state of the sub-step is saved by the same write as a step (read the saves on the fake and on the real repository). (2) NOTHING OF A STEP CHANGED: the rows of the shipped Sidewinder list draw the same before and after (compare the screen cases, or pump both commits and compare the trees). (3) THE ORDER AND THE NESTING: a sub-step under its step, in the order of the file; a sub-step of a sub-step; what happens at the deepest level the code allows, at 200%. (4) CELL-05c: the tests are on an INVENTED model and say so; with the slots limited to 3 in your copy, which test fails; the fourth field saves for position 4 and nothing else.'), 'reviewer: task A')]
    return { impl: i, reviews }
  },
  async () => {
    const i = await impl(B, 'implementer B: the offer to redo the positive check', 'B')
    if (!ok(i)) return { impl: i, reviews: null }
    const reviews = await parallel([
      () => review(REVIEW('B', 'the offer to redo the positive check when a checklist is opened again after a long pause (CHK-28, CHK-29, CHK-30)', i,
        '(1) NOTHING IS CHANGED BY THE OFFER: by your own probe on the real shipped Sidewinder list with a controlled clock, read every write that the fake receives from the opening of the screen to each button: none. (2) WHEN IT IS ASKED: at the opening and at a return to the foreground only; under the delay, at the delay, far over it; the clock is the one the screen already uses (no DateTime.now() in a widget: search the diff); the delay comes from the general rule (search lib/ for a 6 or a 21600 that stands for it; put another delay in an INVENTED cell types file and see the screen follow). (3) THE SEAM: at most ONE new field on RunView, optional with a default, in props; build the tests of the whole project against it: every existing construction compiles; the fake and the real repository fill it the same way for the Sidewinder. (4) "GO TO THE POSITIVE CHECK": the row brought into view is the one with the role, on the real list at 412 x 915 and at 200%; what the diver can do there when the step is already passed and its timer has run (can he run it again: try it); "Not now" and a change of a row. (5) A RECORD, a closed run, a list with no positive check: never.'), 'reviewer: task B'),
      () => domain(DOMAIN(i), 'domain-checker: the delay, the words and the row of the offer of task B'),
    ])
    return { impl: i, reviews }
  },
  async () => {
    const i = await impl(D, 'implementer D: the About screen of a list', 'D')
    if (!ok(i)) return { impl: i, reviews: null }
    const reviews = [await review(REVIEW('D', 'the "About" screen of a list: its own version, the documents it was made from and their revision (PRE-22b, PRE-23)', i,
      '(1) WHAT THE SCREEN SHOWS IS WHAT THE FILE HOLDS: for the shipped Sidewinder, read the generated file with a reader of your own and compare every line of the screen (the version, each document, each revision, the one with none printed); for an INVENTED file of your own with three documents. (2) "ONLY SHOWN" THERE (line 223): search lib/ui outside lib/ui/about for any read of the version of a list; run the test that the task wrote and plant the version on the home screen: it fails. (3) THE CATALOGUE: what it reads and when (no new read at each build of the home screen; the home screen draws the same before and after); a definition that is retired or of another version: which one the row opens. (4) THE ROUTE: an addition only; the way back; a touch on a notification while the screen is shown (the unit is put on top: decision D59 (e)); the wall tests unchanged. (5) Nothing can be changed on the screen, and nothing is written.'), 'reviewer: task D')]
    return { impl: i, reviews }
  },
])
return { a, b, d }
