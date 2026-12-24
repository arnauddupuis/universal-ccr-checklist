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
  name: 'm4-wave-3-hi',
  description: 'Milestone M4, third wave, tasks H and I at the same time, each in its own worktree, on Opus 5.5: H, the settings and the editor of the levels (one implementer); I, the units and the cells (two implementers one after the other)',
  phases: [
    { title: 'H', detail: 'the settings screen and the editor of the levels of the cell types' },
    { title: 'I', detail: 'round 1: create and correct a unit, the screen of a unit, the archived units; round 2: the screen of a cell, its forms, change, remove, delete' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'

const COMMON = (letter, what, scratch, map, letters, other) => `You are called as the implementer of this project, for ${what} of the third wave of milestone M4, "Units, cells, settings" (docs/step-5/plan.md, "Milestones", row M4; docs/step-7/gates.md, row M4). Task G, the frame of the screens and the home screen, is merged on main: you build on it. ${other}

A new worktree has no packages and no generated code: tools/check.sh makes them. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree: every path you write starts with your worktree or with your scratch folder. /tmp is a memory disk with a quota: keep at most ONE copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

READ FIRST, in your worktree:
- REQUIREMENTS.md, whole;
- THE MAP OF YOUR TASK, whole: ${M4}${map}. A planning agent wrote it on 2026-12-06: what exists, the requirements with their sentences (its section 2 fixes WHICH REQUIREMENTS YOUR TESTS NAME, each beside its sentence, word for word), each screen with its route, its states, its fields and its texts (each text with its kind and its source), the view models and the tests with the faults to try, the shared files. It is your working plan. It is not a requirement, and it was written BEFORE the layer and the frame were corrected: where the code shows that the map is wrong, follow the code and say so in your report;
- DECISION D44 of docs/step-7/decisions.md, letters ${letters} (and (a) for the cut): it answers the open points of the map (its section 8) and wins over it. Then D45 to D54, for what changed since;
- THE FRAME AS IT IS: ${M4}wave-3-for-h-and-i.md (the routes and their arguments, the providers and what each gives, the base of a view model and of a view model of one row, the shared widgets and texts with an example of a call, the fakes of test/support, the seam of the deletions, the shared bar, the anchors of the .arb files, the screen cases). The code wins over it; where the two differ, say so in your report;
- THE API OF THE REPOSITORIES AS IT IS: the end of ${M4}wave-2-correction-report-e1-units-and-cells.md, of wave-2-correction-report-e2-level-editor.md and of wave-2-last-round-report-e-repositories.md (what each call gives and throws);
- ${M4}README.md, "The second wave", its list "Kept, by wave": the lines for wave 3.

RULES THAT HOLD. You commit on the branch of your worktree only (new commits; never amend, never a merge, never a push, and no git command that rewrites a file: to undo an edit of yours, edit the file back); commit as soon as a part stands. NOTHING FROM MEMORY: no limit, level, duration, unit or sentence about rebreathers or cells comes from you; every domain value that a screen shows is read from the repositories (which read the generated files), and every text that states something about cells or limits quotes its source (REQUIREMENTS.md with its line, or a content sheet) in its description. A test that proves a requirement names it beside the sentence of REQUIREMENTS.md that it quotes, word for word ("python3 -I tools/gate.py M4"); never name a requirement that the test does not prove; where a sentence has several parts and your screen proves one, the name says which (decision D45 (q)). Where what you build rests on a question that Arnaud has not answered (R2, R8, R9, R10, R11, F14, Q2, Q4 of docs/step-7/questions-for-arnaud.md and of the sheets), build what the code does today, name the test "present behaviour, not decided", and quote no sentence that does not say it (D40 (p)). Arnaud has asked for fewer questions (decision D20): a point of engineering or of presentation is a decision that you take and list under "Decisions taken", never a question for him; only a diving question that no file answers goes under "Questions for Arnaud".
THE WALL. test/data/repositories/screens_reach_the_repositories_test.dart reads every file of lib/ that is not the layer as a screen: no screen imports lib/data/db, lib/data/seeding, lib/reminders or lib/startup (but application_data.dart); none holds or names the database, the shipped content or an implementation of a repository; no call on a dynamic value (type the parameters of an onError: (Object e, StackTrace s)); a unit or a cell is deleted ONLY through the seam of the frame (DiverDeletions), never by a call of the repository. Your screens pass it as it is: you never loosen it, and if it refuses honest code, stop on that point and report.
THE TEXTS. Every text that a diver reads is a draft, added to the FIVE files of lib/l10n under the prefixes of your task and after your anchor, with the mark of a draft that the other texts carry; the English is yours, and the four translations are drafts of yours that no diver has checked. A refusal is shown through the shared texts of the frame; a level through the shared widget, never by a colour alone. Your report holds the table of every new key: the English, its kind, its source.
THE SCREENS. Each screen is in its cases file, so that test/ui/screens_test.dart runs it in the four themes, the five languages and at 200% with no text cut; each gives the shared bar of the frame (ScreenBar), NEVER an AppBar (the maps were written before it and still say AppBar), with a SHORT title (the bar is as tall as its title, and at 200% on a narrow phone a long title takes the screen); each view model of ONE row (a unit, a cell, a level) extends RowReadingViewModel, in which saying when the row is gone is required, never the plain ReadingViewModel (which compiles, and is wrong for a row), and has a test: after "gone", a signal and a new row that takes the same number show nothing new (D48 (d), D53 (h)); a screen never waits on a choice of the shell settings to draw it (D45 (b)); a form with input that is not saved asks before it is left (D44 (z)).
An existing test that no task owns and that your change breaks is yours to correct: only the lines that your change makes wrong, never an assertion weakened, each listed in your report with its reason. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report. For each thing you build, a test that fails without it: make the faults that your map lists (and at least eight) in the copy in your scratch folder and say what each test printed.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; your worktree path, your branch, the commit you started from and each commit you made; git status --short; what you built, screen by screen, with the commit and the tests; where you left the map, and why; the requirements that your tests now prove, each with its test; the faults and what each printed; the table of the new texts; "Decisions taken"; the changes you need in files that are not yours; what wave 4 (the scheduler wired, the permission, the reminders) finds and must do; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const H = COMMON('H', 'TASK H (the settings screen and the editor of the levels of the cell types)', SP + 'm4w3-h', 'wave-3-map-h-settings-and-level-editor.md', '(l) to (t), (j), (k), (ae)',
  'Task I (the units and the cells) is written at the same time by another implementer in another worktree: it owns lib/ui/units/**, lib/ui/cells/**, its route file, its cases file and its keys; you never touch them, and where you need one of its routes you use the helper of the frame for it.') + `
YOUR FILES: lib/ui/settings/**, lib/ui/levels/**, lib/navigation/routes/settings_routes.dart (and route_arguments.dart only for an argument of your own, at its end), test/ui/settings/**, test/ui/levels/**, test/ui/screen_cases/settings_cases.dart, your keys in the five files of lib/l10n (after your anchor), and the lines of test/navigation and test/ui/screens_test.dart that a new screen of yours needs (say each). Not lib/data, lib/rules, lib/reminders, lib/startup, lib/app.dart, lib/ui/common, lib/ui/home, lib/widgets (if the frame lacks something, describe it; add a private helper in your own folder meanwhile).

TWO SMALL TESTS OF THE FRAME ARE YOURS TOO (the review of the last round of the frame, ${M4}wave-3-last-round-review-g-frame.md, "Should be corrected", 1 and 2): in test/ui/common/screen_bar_test.dart, the title of the shared bar is a header that names the route for a screen reader (its fault X4, the two flags removed, must fail it); in test/ui/screens_test.dart, no case of any screen holds an AppBar. Task I does not touch these two tests.

WHAT CHANGED SINCE THE MAP (the code wins):
- The editor of the levels is the interface LevelEditor (DiverData.levelEditor()); a refusal is a DiverRefusedException with DiverRefusal.levelNotDecided, levelNotShipped, notWholeCount or numberNotStorable, and a level that is gone is the typed DiverRowGoneException: the names of section 4.2 of the map (RefusalException, StateError) no longer exist (decision D48 (i)). The editor gives its own changes(), the levels in the order of the shipped file, and partLimitsOf(levelId) for the bound of the linearity, which is shown and never edited (D44 (s)). A level whose cell type the sheet left undecided is not editable, and an edit made there is shown as set aside (D44 (l), D45 (h)). A number of months or years that is not whole is refused by the editor itself (D44 (m)).
- level_editor.dart and lib/data/format both declare a WarningLevel and a LimitSide: import with "show" or a prefix.
- R11 (which numbers a diver may type for a level) is open: the editor refuses only what the application cannot store or count; test it as "present behaviour, not decided (R11)".
- PLAT-30 and PLAT-31 (D44 (ae)): the settings screen says the sentence of REQUIREMENTS.md line 37 under the Metric or Imperial setting, and a test of the source holds that nothing but the settings reads that setting; you name neither requirement: the review of the gate decides.
- The archived units are reached from the settings, beside the units of the diver (D44 (j)): the row opens the route of task I. The section on the reminders holds a sentence only (D44 (r)): the link to the settings of Android and the permission are wave 4.
- The home screen shows "CCR Checklist" in the shared bar (decision D53 (g)); your screens give the shared bar their own title.
`

const I_COMMON = `Task H (the settings and the editor of the levels) is written at the same time by another implementer in another worktree: it owns lib/ui/settings/**, lib/ui/levels/**, its route file, its cases file and its keys; you never touch them.`

const I_FILES = `YOUR FILES: lib/ui/units/**, lib/ui/cells/**, lib/widgets/manufacture_date_field/** (a new widget of yours) and a helper beside lib/widgets/date_field only as the map says, lib/navigation/routes/units_routes.dart (and route_arguments.dart for your arguments), test/ui/units/**, test/ui/cells/**, test/widgets/manufacture_date_field/**, test/support/units_fixtures.dart, test/ui/screen_cases/units_cases.dart, your keys in the five files of lib/l10n (after your anchor), and the lines of test/navigation and test/ui/screens_test.dart that a new screen or argument of yours needs (say each). Not lib/data, lib/rules, lib/reminders, lib/startup, lib/app.dart, lib/ui/common, lib/ui/home, lib/widgets/cell_age (if the frame lacks something, describe it; add a private helper in your own folder meanwhile).

WHAT CHANGED SINCE THE MAP (the code wins):
- A refusal is a DiverRefusedException with a DiverRefusal (18 values); a row that is gone is the typed DiverRowGoneException; the shared texts of the frame give the sentence of each refusal and of "gone". The number of a deleted unit or cell can be given again to a new one: a screen reads again on the change signal and keeps no number across a deletion (D48 (d)).
- THE DELETIONS go through the seam of the frame (DiverDeletions; D45 (o), D51 (d), D53 (c)): deleting a unit, and deleting a cell entered by mistake (D44 (ac): refused while a recorded value points to it or while a checklist is in progress on its unit). The map's "UnitWrites" with hooks before and after a deletion (its section 7) is REPLACED by that seam: write no hook; a call of the seam returns normally once the deletion is kept (D51 (k)).
- The screen of a unit draws its positions with the shared widget that the home card uses (UnitPositions; D44 (x), D51 (f)); "not decided yet" is on the screen of a cell only (the mode of the shared warnings widget); a removed cell has no age and no dates: tell "removed" by cell.installed, never by a null.
- The date field offers no day after today (D43 (s)); a manufacture date after the installation date is refused by the form (D44 (aa)); a cell whose installation date is in the future can still exist in a file: the screen shows what the repository gives (decision D51, "Kept").
- An archived unit: its name and the dates of its cells can be corrected; no cell is entered, changed, removed or deleted on it by a screen (D44 (w), D42 (e)).
- Before a corrected installation date is saved, the number of recorded checklists dated before the new date is said only when it is not zero (D44 (y)).
- R8, R9 and R10 are open (the day of a change; which cell types a unit may take; a unit whose cells are not entered): the screens show what the code does today, under tests named "present behaviour, not decided".
`

const I1 = COMMON('I', 'the FIRST of two rounds of TASK I (the units: create a unit, the screen of a unit, correct a unit, the archived units)', SP + 'm4w3-i', 'wave-3-map-i-units-and-cells.md', '(u) to (ad), (j), (x)', I_COMMON) + `
${I_FILES}
YOUR ROUND: the part I-1 of the cut of section 7 of the map: create a unit (/units/new), the screen of a unit (/unit), correct a unit (/unit/edit), the archived units (/units/archived), with their view models, their fake, their cases and their tests, and the deletion and the archiving of a unit. A second implementer comes after you in this worktree for the cells (the screen of a cell, the form of a new and of a corrected cell, change, remove, delete, the manufacture date field): leave its routes as stubs that the screen of a unit can already open, and say in your report exactly what you leave it (the arguments of its routes, the helpers of yours that it reuses, the fake).
`

const I2 = (first) => COMMON('I', 'the SECOND of two rounds of TASK I (the cells: the screen of a cell, the form of a new and of a corrected cell, change a cell, remove a cell, delete a cell)', SP + 'm4w3-i', 'wave-3-map-i-units-and-cells.md', '(u) to (ad), (x)', I_COMMON) + `
WHERE YOU WORK. You are NOT given a new worktree: work in the worktree of the first round, ${first.worktree_path} (branch ${first.branch}; the first round ended at ${first.end_commit}; a clean tree). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change.

${I_FILES}
YOUR ROUND: the part I-2 of the cut of section 7 of the map: the screen of a cell (/cell), the form of a new cell and of a corrected one (/cell/new, /cell/edit; one form: D44 (ad)), change a cell (/cell/change), remove a cell or correct its removal date (/cell/remove), delete a cell entered by mistake (D44 (ac)), the manufacture date field (a month with or without a day: REQUIREMENTS.md line 135), with their view models, their cases and their tests. The first round wrote the units; its report is at the end of this brief: reuse its helpers and its fake, replace its stubs of your routes, and do not redo its screens (correct in them only what your screens need, and say each change).

THE REPORT OF THE FIRST ROUND:
${first.report}
`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree_path: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    advisor_called: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session; false when the task was done, or parts were reported as not done with their reason' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}

const [h, i] = await parallel([
  () => agent(H, { label: 'implementer H: the settings and the editor of the levels', phase: 'H', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA }),
  async () => {
    const first = await agent(I1, { label: 'implementer I, round 1: the units', phase: 'I', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
    if (!first || first.check_exit_code !== 0 || first.stopped) {
      log('I, round 1, did not end clean: round 2 (the cells) is NOT started')
      return { first, second: null }
    }
    const second = await agent(I2(first), { label: 'implementer I, round 2: the cells', phase: 'I', agentType: 'implementer', schema: SCHEMA })
    return { first, second }
  },
])
return { h, i }
