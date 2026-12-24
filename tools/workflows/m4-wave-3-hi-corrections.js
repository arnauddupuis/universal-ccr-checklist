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
  name: 'm4-wave-3-hi-corrections',
  description: 'Milestone M4, third wave, tasks H and I, corrections after their five reviews (decision D56): two implementers on Opus 5.5 at the same time, each back in the worktree of its branch',
  phases: [
    { title: 'Correct', detail: 'H: the settings and the editor of the levels; I: the units, the cells and the two date fields' },
  ],
}

// args: { h, i }: the head of each branch at the launch (main merged into both; I merged into H).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'

const COMMON = (letter, worktree, branch, start, scratch, reviews, probes, other) => `You are called as the implementer of this project, for the CORRECTION ROUND of task ${letter} of the third wave of milestone M4, "Units, cells, settings". The task was written by other implementers and read by five reviewers; you correct what they found, as the main session decided it (decision D56), and nothing else. ${other}

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${worktree} (branch ${branch}, at ${start}, a clean tree; main is an ancestor of it). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change. New commits only: never amend, never a merge, never a push, and no git command that rewrites a file (to undo an edit of yours, edit the file back). Commit as soon as a correction stands.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (it may hold the logs and fault scripts of the authors; you may use them). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

READ FIRST, in your worktree: DECISION D56 of docs/step-7/decisions.md (the last row of its table: your specification, letter by letter), with D44 and D51 to D55 above it; the reviews: ${reviews} (each finding has its evidence and the correction its reviewer recommends); the brief of the task, tools/workflows/m4-wave-3-hi.js, whose rules hold: nothing about rebreathers from memory; a test names a requirement only beside its sentence, word for word, and says which part it proves; "present behaviour, not decided" for what rests on an open question; every text a diver reads is a draft, in the FIVE files of lib/l10n, under the prefixes of your task; Arnaud is asked nothing about engineering or presentation (decision D20); the wall test is never loosened; an existing test that your change breaks is corrected in the lines that your change makes wrong only, never weakened.
The probes and fault scripts of the reviewers may still be on this machine, read only: ${probes}. Copy the ones that proved a finding into your scratch folder, run them again on your last commit, and say what each gives now; if a file is gone, rebuild it from the text of its review.

FOR EACH CORRECTION: a test that fails without it (the fault or the probe of the reviewer, in a copy in your scratch folder, and what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and each commit you made; git status --short; each numbered correction below: done (commit, test, what the fault or the probe printed) or not done and why; the table of every text that changed or is new, in the five languages, before and after; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const H = COMMON('H (the settings and the editor of the levels)', WT + 'wf_783ee934-979-1', 'worktree-wf_783ee934-979-1', args.h, SP + 'm4w3-h',
  M4 + 'wave-3-review-h.md (called H below), ' + M4 + 'wave-3-review-hi-a11y.md (called A11Y: its findings marked H) and ' + M4 + 'wave-3-review-hi-domain.md (called DOMAIN)',
  SP + 'rv-h and ' + SP + 'rv-hi-a11y (probes/, h-probe.log, h-faults.out)',
  'THE BRANCH OF TASK I (the units and the cells) WAS MERGED INTO YOURS by the main session, so that the settings can open its screens: its files are in your worktree and are NOT yours (lib/ui/units/**, lib/ui/cells/**, lib/widgets/manufacture_date_field/**, lib/widgets/date_field/**, their tests, test/support/units_fixtures.dart, test/ui/screen_cases/units_cases.dart); another implementer corrects them in its own worktree at the same time: change no line of them. THE MERGE OF THE TWO TASKS HAS NOT BEEN RUN YET: run tools/check.sh FIRST, before any change. Whatever fails only because the two tasks meet (a key written twice in a file of lib/l10n, the lists of routes in the tests of the navigation, the sample arguments or the guard against an AppBar in test/ui/screens_test.dart) is yours to correct, in your own files and in those shared lists only, each said in your report; if a file of task I itself is wrong (a screen of its own that holds an AppBar, for instance), do not correct it: stop on that point and report.') + `
YOUR FILES: lib/ui/settings/**, lib/ui/levels/**, lib/navigation/routes/settings_routes.dart, test/ui/settings/**, test/ui/levels/**, test/ui/screen_cases/settings_cases.dart, your keys in the five files of lib/l10n; and, for correction 9 only, lib/ui/common (one new file for the decimal mark, with its test).

THE CORRECTIONS.
1. (D56 (a); A11Y H1) The settings are read by a screen reader in the order drawn: each heading before its field (the name), the sentence "None chosen ..." after the choices of the default unit, "Not chosen yet" and the sentence on the pressures after the heading "Metric or Imperial" and its choices. A test reads the order of the semantics nodes of the whole screen.
2. (D56 (d); A11Y H2) The two dialogs of the editor of a level (the number; the question before leaving): at 200%, when their two buttons stack, 24 dp stand between them (or two rows of full width 24 dp apart, as the forms of task I do). A test measures the gap at 200% in the five languages (the reviewer's fault FH3 must fail it).
3. (D56 (e); H S1; A11Y, "the done key") While a save of the dialog runs: "Save" and the done key of the keyboard do nothing more (no second write), "Cancel" is disabled, and the way back waits without a question, so that the diver sees how the save ended; a save that fails is said in the dialog. Tests with a held write: the four sequences (A) to (D) of H S1 (the fault M5 of the reviewer must fail one).
4. (D56 (f); H S2) The settings open the list of the archived units of task I: ONE row "Archived units" with their number, shown only when there is one or more, whose touch calls UnitsRoutes.openArchivedUnits(context); the settings no longer list the archived units themselves. The test of the units of the settings taps that row and finds the screen of the archived units (ArchivedUnitsScreen, of task I). The screen case of the settings with an archived unit follows.
5. (D56 (g); A11Y, "Labels with their context", "Errors tied to their field") "Change the number" and "Back to the shipped value" are read with the name of what their level judges; each group of choices (the default unit, the theme, the language, Metric or Imperial) is read with its heading as the label of the group; the error of the dialog is read with its field (the decoration's error, or a live region), and the label of the field carries the unit. Tests of the semantics for each (the faults FH1 and FH4 of A11Y must each fail one).
6. (D56 (h); DOMAIN S1, R2 to R4) Texts, in the five files: the introduction of the editor says that a change "applies at once to the warnings of the cells and to the next checklist; a checklist in progress keeps the levels it started with" (decision D40 (h)), and no longer speaks of "its side" (say it in plain words: the limit keeps its level and its direction; only the number changes); the German, the Polish and the Spanish of "at or above {n} months" and of the years are corrected, and the words "months" and "years" beside a number take the plural form of each language (ICU plurals; the Polish has three forms), also for the fixed suffix of the field of the dialog.
7. (D56 (i); H S3) The test of CELL-07b says beside the name which part of the sentence it proves: the number of a decided level; the linearity, the third limiting factor, is not editable while question F14 (a) is open (present behaviour, not decided).
8. (D56 (j); H S4) The field of the diver's name no longer shows the old name for a moment after a slow save: it is not replaced by a kept value older than the last name written until the read that follows that write has come back. A test with a held write and a held read (the reviewer's probe).
9. (D56 (j); the report of H, "Changes I need", 1) The helper that gives the decimal mark of the phone's region moves from lib/ui/levels to lib/ui/common, as the one shared helper (decision D44 (o)), with its test; the editor uses it from there.
10. Nothing that was right may move: the tests of the editor on the shipped files; the reviewer's table of what each typed text gives (H, point 1) holds line for line; the faults of the reviewers that failed still fail.
`

const I = COMMON('I (the units and the cells)', WT + 'wf_783ee934-979-2', 'worktree-wf_783ee934-979-2', args.i, SP + 'm4w3-i',
  M4 + 'wave-3-review-i-units.md (called UNITS below), ' + M4 + 'wave-3-review-i-cells.md (called CELLS), ' + M4 + 'wave-3-review-hi-a11y.md (called A11Y: its findings marked I) and ' + M4 + 'wave-3-review-hi-domain.md (called DOMAIN)',
  SP + 'rv-i-units, ' + SP + 'rv-i-cells and ' + SP + 'rv-hi-a11y (probes/, i-probe.log, i-faults.out), ' + SP + 'rv-hi-domain',
  'Another implementer corrects task H (the settings and the editor of the levels) in its own worktree at the same time, and your branch as it stands now was merged into its own: you never touch lib/ui/settings, lib/ui/levels or their tests, and you do not rename what the settings call (AppNavigation.openUnit, openNewUnit, UnitsRoutes.openArchivedUnits, ArchivedUnitsScreen).') + `
YOUR FILES: lib/ui/units/**, lib/ui/cells/**, lib/widgets/manufacture_date_field/**, lib/navigation/routes/units_routes.dart, test/ui/units/**, test/ui/cells/**, test/widgets/**, test/support/units_fixtures.dart, test/ui/screen_cases/units_cases.dart, your keys in the five files of lib/l10n; and, for corrections 2 and 3, lib/widgets/date_field/** (the shared date field of the frame) with its tests.

THE CORRECTIONS.
1. (D56 (a); A11Y I1, I3) What a screen reader reads: a date field is read by its NAME and what it takes ("Installation date", optional or not, the form of the date), never by its form alone or as "Date"; each calendar button names its field; the head of the screen of a unit is read name first, then the model, the number of cells and the options, each line a node of its own in the order drawn; the same for the head of the screen of a cell. Tests read the order and the labels of the semantics nodes (the faults of A11Y that concern them must fail).
2. (D56 (b); A11Y I2; CELLS S1) No error of a date is cut at 200%: the shared date field (lib/widgets/date_field) and the manufacture date field show their error on as many lines as it needs, and a long label or hint is not cut either. Two screen cases show a refused date, one in each kind of field, so that test/ui/screens_test.dart checks them at 200% in the five languages (the reviewer's fault FI11 must fail).
3. (D56 (c); A11Y, "The red of the date errors"; CELLS S2) An error under a date field is drawn in the neutral style with an icon, as the field messages of your forms are, never in the red of the critical level (decision D44 (ad)), in both date fields; and the manufacture date field says WHICH part is wrong (the month, the day, the year), as the installation date field does, in place of the sentence on the form of the date when the form is right (2026-13; a 29 February of a year that has none; a 31 April). Tests for each, and the contrast of the neutral error in the four themes.
4. (D56 (e); A11Y, "Wave 4: show that a save runs") On every form of a unit and of a cell (create and correct a unit; a new and a corrected cell; change; remove; the confirmations that write): while a save runs, the button that saves is disabled and shows that it runs, a second touch and the done key of the keyboard write nothing more, and the way back waits. Tests with a held write for each form: one write, never two (creating a unit twice must be impossible).
5. (D56 (g); A11Y, "Labels with their context", "Errors tied to their field") "Change the cell" and "Enter the cell" are read with their position; "Fitted" and "Not fitted" with the name of their option; each group of choices with its heading; a field message is read with its field. Tests of the semantics (the faults FI1, FI3, FI9, FI10, FI12 and FI13 of A11Y: each fails a test, or you say why it cannot).
6. (D56 (h); CELLS R5, R3) A sentence is ONE text with its placeholders, never two texts joined in the code (the edited level beside a date on the screen of a cell): the five languages each get their own order of words; the French of a manufacture date with a day; the screen that removes a cell shows the draft notice as the form and the change screen do.
7. (D56 (i); UNITS 2 and 3; CELLS S3, S4; DOMAIN S3) Tests that the reviews showed missing:
 - on a REAL database (the pattern of test/ui/units/units_on_data_test.dart): deleting a unit refused while a checklist is in progress, and refused with recorded checklists; a number of cells below an installed cell refused; archive and bring back; each with the sentence that the diver reads and nothing written;
 - the two untested branches of UNITS 3 (a model with several numbers of cells and no default that it allows: an invented model; the outcome of an action shown only under its own button);
 - a corrected installation date moved EARLIER with recorded checklists before the new date: the number is said before the save (decision D40 (g); the reviewer's fault O14 must fail);
 - a removed cell is told by "installed", never by a null age: a fixture of a removed cell that carries an age holds the guard (fault M8 must fail);
 - the screen of a cell ON THE SHIPPED FILES: for a galvanic cell with a manufacture month WITHOUT a day, the dates of the limits that the screen shows are those of the rules, counted from the 28 (name the sentence of REQUIREMENTS.md line 135 beside it, word for word, with its requirement number if the reading has one: docs/step-7/requirements-reading.md); and a solid state sensor with and without a manufacture date, as "present behaviour, not decided (Q2, Q4)". Every expected day is read from the repository or computed by the rules, never typed.
8. Nothing that was right may move: the reviewers' probes of the dates (CELLS, point 1: a typed date is the date stored and the date counted from) give what they gave; the faults that failed still fail.
`

const SCHEMA = {
  type: 'object',
  properties: {
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    advisor_called: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}

phase('Correct')
const [h, i] = await parallel([
  () => agent(H, { label: 'implementer H (corrections): the settings and the editor of the levels', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
  () => agent(I, { label: 'implementer I (corrections): the units, the cells, the two date fields', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
])
return { h, i }
