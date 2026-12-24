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
  name: 'm4-wave-2-last-round',
  description: 'Milestone M4, second wave, the last small round after the review of the corrections (decision D48): two implementers on Opus 5.5, E and F, each back in the worktree of its branch',
  phases: [
    { title: 'Correct', detail: 'E (the wall for every repository, three tests, two sentences) and F (a cancel before the forget, one test, one paragraph)' },
  ],
}

// args: { e, f }: the commit at the head of each branch at the launch (main merged into it).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REP = 'docs/step-7/reviews/m4/'
const OLD = '/tmp/claude-1000/s/255942815893/scratchpad/'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'

const COMMON = (letter, worktree, branch, start, scratch, reviews, probes) => `You are called as the implementer of this project, for the LAST SMALL ROUND of task ${letter} of the second wave of milestone M4, "Units, cells, settings". The task was written, reviewed, corrected and reviewed again; you correct what the last review found, as the main session decided it (decision D48), and nothing else. Keep it small.

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${worktree} (branch ${branch}, at ${start}, a clean tree; main is an ancestor of it; main now holds task D of the wave, merged). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change. New commits only: never amend, never a merge, never a push.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (you may use and change what is there). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT}. /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

READ FIRST, in your worktree: DECISION D48 of docs/step-7/decisions.md (the last row of its table: your specification, letter by letter; D40 to D47 above it still hold); the last reviews: ${reviews}; the briefs before this one, tools/workflows/m4-wave-2.js and m4-wave-2-corrections.js, whose rules hold (nothing from memory; a test names a requirement only beside its sentence; no word that a diver reads; Arnaud is asked nothing about engineering).
The probes and the fault scripts of the last reviewers are on this machine, read only: ${probes}. Run again the ones that proved a finding, and say what each prints now.

FOR EACH CORRECTION: a test that fails without it (the fault of the reviewer, made in a copy in your scratch folder, and what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and the commit you ended on; git status --short; then each numbered correction below: done (commit, test, what the fault printed, what the reviewer's probe prints now), or not done and why; what changed in "The API that the next waves use"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const E = COMMON('E, the repositories that the screens read and write', WT + 'wf_44d224c3-b5c-2', 'worktree-wf_44d224c3-b5c-2', args.e, OLD + 'm4w2-e',
  REP + 'wave-2-correction-review-e-units-and-cells.md (called UNITS below) and ' + REP + 'wave-2-correction-review-e-level-editor.md (called EDITOR below)',
  SP + 'rc-m4w2-e-units (faults.py with the faults n1 to n15, probes/wall/probe_e_units_cast.dart, probe_f_open.dart, probe_g_others.dart and h to m, probes/zz_rc_delete_probe_test.dart) and ' + SP + 'rc-m4w2-e-editor (faults.py with G1 to G18, proj/lib/ui/zzprobe/probe_e_cast.dart, proj/test/zzprobe)') + `
YOUR FILES: lib/data/repositories/**, lib/startup/application_data.dart, their tests under test/data/repositories and test/startup, test/data/db only for the layer test of correction 2, docs/step-7/database.md. NOT lib/data/db (no change of the layer is asked), NOT the schema, the kept files or the pinned list of the interface, NOT lib/rules.

THE CORRECTIONS.
1. (D48 (a); UNITS M1, EDITOR S1) The wall for every repository. The fields that hold a LocalDatabase, a ShippedContent or another repository become private in DatabaseUnitsRepository, DatabaseDiverSettingsRepository, DatabaseCatalogueRepository, DatabaseCurrentCellTypes, RunStarter and RunCloser (the named parameters of the constructors may stay; the code of lib/ that is not a screen and the tests follow). The source test test/data/repositories/screens_reach_the_repositories_test.dart: what it holds for level_editor.dart (no public name typed by the layer or the shipped content, no export of the layer's refusals or of LocalDatabase) holds for EVERY file of lib/data/repositories, a new file included; and under lib/ui, lib/navigation and lib/widgets no file may name DatabaseUnitsRepository, DatabaseDiverSettingsRepository, DatabaseCatalogueRepository, DatabaseCurrentCellTypes, DatabaseLevelEditor, DatabaseApplicationData or OpenedData (RunStarter and RunCloser are NOT refused there: milestone M5 decides). The probes e, f and g of UNITS and probe_e_cast of EDITOR are among the fixtures of the test, and each is refused by the test or by the analysis: say which. If a class of lib/ that is not a screen reads one of the fields that become private, give it what it needs without opening the layer to a screen, and say how.
2. (D48 (b); UNITS M2) A checklist in progress on ANOTHER unit does not stop the deletion of a cell: one case at the layer and one in the repository. The fault n2 (the check made "any run in progress, on any unit") must fail both.
3. (D48 (b); UNITS M3) In the test "a row that is gone", the unit that is gone and the cell that is gone have different numbers. The fault n14 must fail it.
4. (D48 (c); EDITOR M1) A test that calls judgeCellAge and ageLimitDates with a level of 12.0 months and of 1.0 year (as a run freezes it after the editor took 12.0), and asserts the same judgement and the same dates as with 12 and 1, with no notWholeCalendarCount. Put it in test/data/repositories/level_editor_test.dart beside the 12.0 run that is there (no table of rules.md changes). The faults G6b and G6d of EDITOR (the rules use a test of their own in the judgement, and in the dates) must each fail it. And in editNumber, a quantity or a unit word that the editor does not know throws (an error of the program, not a refusal) in place of skipping the whole-count test, with a test.
5. (D48 (d); UNITS S1) database.md, "A row that is gone", and the comment of the interface UnitsRepository: the number of a deleted cell or unit can be given again to the next one created; a screen reads again on the change signal and keeps no number across a deletion; the next schema version gives cells and units numbers that are never given twice (add it to the notes of database.md on the next version, where they are). No code.
NOT IN THIS ROUND: the other ways around the text of the wall test (D48 (e): task G of wave 3); the order of the checks of changeCell; a light read of the runs of a unit.
`

const F = COMMON('F, the logic of the scheduler of the cell reminders', WT + 'wf_44d224c3-b5c-3', 'worktree-wf_44d224c3-b5c-3', args.f, OLD + 'm4w2-f',
  REP + 'wave-2-correction-review-f-reminder-scheduler.md (called REVIEW below)',
  SP + 'rc-m4w2-f (zz_rc_probe_test.dart, zz_rc_moved_test.dart, mutate2.py with its fault N7, product.out)') + `
YOUR FILES: lib/reminders/**, test/reminders/**, docs/step-7/cell-reminders.md. Nothing else.

THE CORRECTIONS.
1. (D48 (f); REVIEW S2) When schedule() or show() throws after a reminder was remembered: first try to cancel its number on the phone, ignoring an error of that cancel (it must not hide the first error, which is the one that goes on), then forget the row, then let the first error go on. Tests: the three branches that the reviewer's probe names (ScheduleAgain with schedule() failing, ScheduleAgain whose moment has passed with show() failing, ScheduleNew), each then followed by the old alarm ringing and by a pass: the reminder is displayed once, not twice; and a cancel that itself throws still forgets the row and lets the FIRST error out. The document (section 3 and its point on the double display) says what is left: a second display now needs two failures.
2. (D48 (f); REVIEW R1) A test with two levels of one cell: an error on one level forgets the row of THAT level only. The reviewer's fault N7 (forget every level of the cell) must fail it.
3. (D48 (g); REVIEW S1) cell-reminders.md, section 3: the sentence "The next pass then finds nothing remembered and schedules the reminder, or shows it at once, as for a cell never seen" is true only when nothing was ever shown for that cell and limit. Write the other case beside the two crash windows, as accepted for M4 (decision D48 (g)): a day that a correction had moved, a reminder already shown for that limit on its first day, the phone fails, the row is forgotten: the reminder of the moved day is not sent, and the home screen shows the warning. The reviewer's probe zz_rc_moved_test.dart shows it: adopt it as a test named "present behaviour, accepted for M4 (decision D48 (g))", so that the day this changes a test says so. Change no behaviour for it.
4. (REVIEW R2) Section 4: the race that is left is the time from the reading of the pending list to the cancel inside show() of the same pass, while an alarm already overdue can ring at any moment: say that, in place of "of milliseconds".
5. Nothing that was right may move: the reviewer's product probe in mode plain and deadAlarm (0 failures) and the comparison of the days (953 comparisons, 0 differences), run by you on your last commit.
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
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'report'],
}

phase('Correct')
const [e, f] = await parallel([
  () => agent(E, { label: 'implementer E (last round): the wall for every repository, three tests', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
  () => agent(F, { label: 'implementer F (last round): a cancel before the forget, two tests', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
])
return { e, f }
