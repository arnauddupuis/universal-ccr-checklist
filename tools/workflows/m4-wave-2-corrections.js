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
  name: 'm4-wave-2-corrections',
  description: 'Milestone M4, second wave, corrections after the reviews (decision D45): four implementers on Opus 5.5, each back in the worktree of its branch; D and F at the same time, E in two rounds one after the other',
  phases: [
    { title: 'Correct', detail: 'D (shell settings), E in two rounds (units and cells, then the editor of the levels), F (the scheduler); each runs tools/check.sh' },
  ],
}

// args: { d, e, f }: the commit at the head of each branch at the launch (main merged into it).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REP = ROOT + '/docs/step-7/reviews/m4/'
const SP = '/tmp/claude-1000/s/255942815893/scratchpad/'

const COMMON = (letter, constName, worktree, branch, start, scratch, reviews, probes) => `You are called as the implementer of this project, for the CORRECTION ROUND of task ${letter} of the second wave of milestone M4, "Units, cells, settings". The task was written by another implementer and then read by reviewers that did not write it. You correct what they found, as the main session decided it (decision D45), and nothing else.

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${worktree} (branch ${branch}, at ${start}, a clean tree; main is an ancestor of it, so your first check passes there). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change; run every command from that folder. New commits only: never amend, never a merge, never a push. Commit as soon as a correction stands.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (it holds the logs and the fault scripts of the author; you may use and change what is there). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} (two of its files hold an edit of Arnaud in progress). /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished. A new copy has no packages and no generated code: run the generation steps of tools/check.sh in it first.

READ FIRST (your worktree holds them all, since main was merged into it):
- the brief of the task: tools/workflows/m4-wave-2.js, the constant COMMON (its rules hold for you: nothing from memory, a test names a requirement only beside its sentence, "present behaviour, not decided" for what rests on an open question, a draft mark on every text a diver reads, Arnaud is asked nothing about engineering or presentation) and the constant ${constName};
- the report of the author and the reviews: ${reviews};
- DECISIONS D40 TO D45 of docs/step-7/decisions.md (the last rows of its table). D45 is what the main session decided on the findings of the reviews: it is your specification for this round, letter by letter. They are choices of the main session, not requirements, and not for you to reopen; if one cannot be done as written, stop on that point and report.
The probes of the reviewers are on this machine, read only: ${probes}. Copy the ones that proved a finding into your scratch folder, run them again on your last commit, and say what each prints now.

FOR EACH CORRECTION: a test that fails without it (make the fault in a copy in your scratch folder and say what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and the commit you ended on; git status --short; then EACH NUMBERED CORRECTION below, one by one: done (commit, test, what the fault printed, what the reviewer's probe prints now), or not done and why; "Decisions taken"; "The API that the next waves use", written whole and exact (signatures as they are in the code: the screens of wave 3 are cut from it); the changes you need in files that are not yours; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const D = COMMON('D, the settings of the shell and their wiring', 'D', WT + 'wf_44d224c3-b5c-1', 'worktree-wf_44d224c3-b5c-1', args.d, SP + 'm4w2-d',
  REP + 'wave-2-report-d-shell-settings.md and ' + REP + 'wave-2-review-d-shell-settings.md (called REVIEW below)',
  SP + 'rv-m4w2-d (faults/run_faults.py with its 18 faults, probes/hung_write_probe_test.dart)') + `
YOUR FILES: those of task D (lib/data/settings/**, lib/app.dart, lib/ui/disclaimer/disclaimer_gate.dart, their tests, docs/step-7/shell-settings.md). Nothing under lib/l10n, lib/navigation, lib/data/db, lib/data/repositories, lib/reminders; no .arb file.

THE CORRECTIONS.
1. (D45 (a); REVIEW M1) test/ui/disclaimer/disclaimer_test.dart, "a setting that cannot be read shows the disclaimer": the count of the log entries is asserted again (four), and the three new entries are asserted by their setting (themeMode, language, translationNoticeDismissed). The reviewer's fault R28 (a duplicate warning at start) must fail this test.
2. (D45 (b); REVIEW S1) A write that never answers: no change of behaviour. The comments of chooseTheme, chooseLanguage and dismissTranslationNotice, and shell-settings.md, "A choice", say what happens (the choice is applied, it is not kept, the call never ends, and a later choice of any key waits behind it) and the rule for a screen: it draws a choice from the listenable and never waits on the call to draw it. Adopt the reviewer's probe as a test of the repository, named for what it holds.
3. (D45 (c); REVIEW S2) shell-settings.md, the paragraph on what wave 4 gets: ShellSettings does not notify when the phone changes its own language while the setting is "the phone"; it also notifies on a change of theme and on a dismissal; at start the language is the phone's until "loaded" is true, so nothing is scheduled "in the language of that moment" before that; ShellSettings is created inside the widget tree and code wired into the start cannot reach it. The recommendation for wave 4: run the scheduler from a widget below MaterialApp that reacts when Localizations.localeOf(context) changes, after ShellSettings.load(), which is safe to call more than once (check that it is, by a test if none holds it).
4. (REVIEW, remark on fault R7) One test where the stored values equal the defaults and the reads answer late, so that the gate reading with "read" instead of "select" fails a test of its own.
5. The 18 faults of the reviewer (run_faults.py), again on your last commit: each still fails a test.
`

const E_FILES = `lib/data/repositories/**, test/data/repositories/**, lib/startup/application_data.dart and its test, docs/step-7/database.md, and FOR THIS ROUND ALSO lib/data/db/** and test/data/** (the layer, which the first brief closed to E), lib/data/seeding/** with its tests and docs/step-7/seeding.md where a correction below names them. Not yours: lib/ui/**, lib/navigation/**, lib/widgets/**, lib/l10n/**, lib/app.dart, lib/reminders/**, lib/platform/**, pubspec.*, android/**.

WHAT MUST NOT MOVE. Schema version 2 is closed: lib/data/db/schema.drift, the kept schemas under drift_schemas/, the two fingerprints, the two kept files test/data/db/kept/closed_runs_v1.sqlite and closed_runs_v2.sqlite (never written again), the form of the hash of a closed run and its pinned bytes. tools/check.sh fails on a schema that changes without a version 3: if a correction seems to need a column or a trigger, stop on that point and report. The pinned list of the methods of the interface (test/data/immutability_test.dart) changes only by the methods that a correction below adds, each placed by hand with its reason.`

const E1 = COMMON('E, the repositories that the screens read and write (FIRST of two rounds: the units and the cells)', 'E', WT + 'wf_44d224c3-b5c-2', 'worktree-wf_44d224c3-b5c-2', args.e, SP + 'm4w2-e',
  REP + 'wave-2-report-e-repositories.md, ' + REP + 'wave-2-review-e-writes-and-wave-1-faults.md (called WRITES below) and ' + REP + 'wave-2-review-e-reads-and-cell-age.md (called READS below); and sections 1.3 of ' + REP + 'wave-3-map-g-frame-and-home.md and ' + REP + 'wave-3-map-i-units-and-cells.md (what the screens of wave 3 found missing)',
  SP + 'rv-m4w2-e-writes (faults.py with the faults R8 to E25, probes/zz_writes_probe_test.dart, probes/wall/probe_*.dart) and ' + SP + 'rv-m4w2-e-reads (probes/reads_probe_test.dart, probes/cost_probe_test.dart, faults.py with the faults A to N)') + `
YOUR FILES: ${E_FILES}

A SECOND IMPLEMENTER COMES AFTER YOU in this worktree, for the editor of the levels (lib/data/repositories/level_editor.dart, the edit of a level in the layer and in the seeding: D45 (d), (e), (g), (h)). Do NOT correct the editor: leave the finding on its public field "database" (WRITES M1, READS 3 and 7) to it. It reads your report: say exactly what you leave for it (the typed exception of correction 2, which it uses; the probes of the wall that must fail after its round).

THE CORRECTIONS.
1. (D45 (i); D44 (ac); map I, A1) deleteCell: a method of the layer (the interface LocalDatabase and its implementation) and of UnitsRepository, with NO change of the schema. It deletes a cell entered by mistake. Refused, with a refusal that a screen can explain and before any write, while a recorded value points to the cell (of any run, whatever its state) and while a checklist is in progress on the unit of the cell. First read what references a cell in schema.drift (the values of a run, the copies of the cells of a run if a table holds them, the memory of the notifications) and say for each what the deletion does with it: the rows of the notification memory go with the cell, in the same transaction; no row of a completed or aborted run may change (the triggers must still hold: try it). The deletion announces the change of the cells with the unit. Like the change of a cell (D42 (e)) it is not refused on an archived unit. Tests: each refusal with the file unchanged after it; a mistaken change of cell undone (the new cell deleted, then the removal date of the old one cleared: the unit is as before the change); the signal; the pinned list of the interface. database.md: a decision row, and the list of what the scheduler does around a deletion (the caller deletes through the scheduler, which cancels the numbers only once the deletion is kept: D45 (o); the method of the scheduler is written by task F, name none of its code).
2. (D45 (f); WRITES S5; map G, G4) A row that is gone: one typed exception of the repositories (not an Error; it says which kind of row: a unit, a cell, a level), exported with DiverRefusedException, in place of every StateError "no ... <id>" that a write or a read of UnitsRepository and DiverSettingsRepository lets out (the reviewer lists eight methods: find them all, and chooseDefaultUnit). recordedChecklistsBefore of a cell that is gone raises it, in place of 0. The reads unit() and cell() keep returning null. The interface documents it on each method.
3. (D45 (j); map G, G1) CellToday carries the dates of the age limits of its cell (the same type as CellDetail.dates, from the same ageLimitDates call, with the cell types as they apply now and the options of the unit), so that the home screen can pair a warning with its limit (warning.limit.key with the levelKey of a date) and say which of the three limits raised it. Null where CellDetail.dates would be null.
4. (D45 (k); READS 1, 2, 4, 5, 9, 17) The tests that the reviewer's faults showed missing, each failing on its fault (A, B, D, E, F of READS/faults.py): the dates of cell() AND of unitsToday() against ageLimitDates with asTheyApplyNow() after an edit of a level (they differ from the dates of the shipped file); the same dates with and without a hardware option of the unit (the two differ); the default unit through unitsToday when the second unit is chosen; hasRecordedChecklists for a unit whose only checklist is aborted; a model with one retired and one current body that name it differently; an option that a READABLE body no longer names.
5. (D45 (k); READS 8) Adopt PROBE 1 of reads_probe_test.dart as a test of the repository over the SHIPPED files (assets/checklists, generated by tools/check.sh): it types no domain value, it compares what the repository gives with judgeCellAge and ageLimitDates called directly. Keep its three passes (as shipped, after an edit, after a reseed that sets the edit aside) and add the dates of correction 3.
6. (D45 (k); WRITES S1) test/data/repositories/screens_reach_the_repositories_test.dart: the ".." segments of a "package:" path are normalised, and every quoted address of an import or export with "if (...)" clauses is read. The two wall probes that passed (the package path with "..", the conditional import) must now fail the test: the fixtures of the test itself hold both forms.
7. (D45 (k); WRITES S2) correctCell with a position below 1 is refused as DiverRefusal.cellBeyondCount before the layer is called, with a test (0 and -1).
8. (D45 (k); WRITES S3) The test "present behaviour, not decided (R8)" at units_repository_test.dart about line 1175 holds D40 (g) ("dated before the new date", strictly), not R8: rename it as a test of D40 (g), and drop R8 from that sentence of database.md, "The writes". Fault E21 must still fail it.
9. (D45 (k); WRITES S4) The refusals of a type that is no longer shipped (addCell, changeCell) and the correction of the dates of a cell of such a type (D40 (f)) get tests of their own in the group of the writes; the R9 test keeps only what R9 leaves open. Fault E25 must then fail a test that is not the R9 test.
10. (WRITES S6; READS 10, 15) The comments of the interface, for the wave that wires the scheduler: deleteUnit and deleteCell (the caller deletes through the scheduler, D45 (o); a deletion can be refused, and then nothing was cancelled); setRemovalDate, clearRemovalDate and changeCell (what happens to the reminders of the cell: D40 (l), D43 (ab)); CellDetail and CellToday (a removed cell has no age and no dates: a screen tells "removed" by cell.installed, not by a null). database.md: "no cell types file can hold a hardware condition on a level" (the decoder refuses it), in place of the sentence that says only that no shipped file has one.
11. Nothing that was right may move: the faults of the two reviewers (WRITES/faults.py, all its names; READS/faults.py, G to N), again on your last commit: each still fails a test; the writes probe prints what it printed, except where a correction above changes it (say which lines).
NOT IN THIS ROUND (do not do them; D45 (l)): a light read of the runs of a unit; one snapshot for the reads of the home screen; the two redundant conditions (faults E09, E10, M, C); rules.md (task G of wave 3 rewrites its section 2.9).
`

const E2 = (first) => COMMON('E, the repositories that the screens read and write (SECOND of two rounds: the editor of the levels)', 'E', WT + 'wf_44d224c3-b5c-2', 'worktree-wf_44d224c3-b5c-2', first.end_commit + ' (the end of the first round of corrections, by another implementer; its report is at the end of this brief)', SP + 'm4w2-e',
  REP + 'wave-2-report-e-repositories.md, ' + REP + 'wave-2-review-e-writes-and-wave-1-faults.md (called WRITES below) and ' + REP + 'wave-2-review-e-reads-and-cell-age.md (called READS below); section 1.3 of ' + REP + 'wave-3-map-h-settings-and-level-editor.md (H1 to H8, what the editor screen of wave 3 found missing) and its section 4.2 (what that screen shows and does: your API serves it)',
  SP + 'rv-m4w2-e-writes (probes/wall/probe_*.dart: after your round the test of the wall, or the analysis, must refuse probes a, b, c and d; faults.py with F10, F12, F5) and ' + SP + 'rv-m4w2-e-reads (probes/reads_probe_test.dart, which edits a level through the editor)') + `
YOUR FILES: ${E_FILES}
And lib/rules/cell_age.dart ONLY to make public, with no change of behaviour, the test by which the rules say "notWholeCalendarCount" (correction 4), with one sentence in docs/step-7/rules.md if it must name the function; the lint of the rules is not yours to weaken.

The first round touched the units and the cells; do not redo it. Read its report below first, then the editor as it stands: lib/data/repositories/level_editor.dart, editLevel and resetLevel of the layer, editApplies of lib/data/seeding/frozen_copies.dart, docs/step-7/seeding.md, and decision 55 of database.md.

THE CORRECTIONS.
1. (D45 (d); WRITES M1; READS 3 and 7) The editor of the levels is an INTERFACE that holds no layer. DiverData.levelEditor() returns it; nothing reachable from it gives a LocalDatabase or the ShippedContent; its implementation keeps both private. A test of a screen can implement the interface as a fake with constructible values (say in your report how a fake builds an EditableLevel). The source test of the wall also holds this (no file under lib/ui, lib/navigation or lib/widgets can reach the layer through the editor): put the reviewers' probes a to d among its fixtures or make the analysis refuse them, and say which. application_data_test.dart and every test that read levelEditor.database follow. OpenedData keeps its database for the code that is not a screen.
2. (D45 (e)) One refusal type for the screens: every refusal of the editor that the diver's input or the state of the data can cause is a DiverRefusedException with a DiverRefusal value (new values where none fits: the level is no longer shipped; the level is not decided by its sheet; the number is not a whole count, correction 4; the number cannot be stored), and level_editor.dart no longer exports Refusal and RefusalException. The mapping from the refusal of the layer stays an exhaustive switch with no default. An ArgumentError stays only for a call on a level that the editor itself gives as not editable. A level that is gone raises the typed exception that the first round added.
3. (D45 (g); maps G3, H1, H5, H6) The editor gives: a change signal, Stream of the changes that concern the levels (the stream of the layer, filtered); the exports WarningLevel, LimitSide and ShippedLevelRow beside the value types it already exports; the levels in the order of the shipped cell types file (by cell type, then by level, as the file lists them), not by identifier, with a test on a file whose identifiers are in another order.
4. (D45 (g); D44 (m); map H2) A number of months or years that is not whole is refused by the editor, by the SAME test as the rules use to say "notWholeCalendarCount" (lib/rules/cell_age.dart, about lines 309 and 789): one public function of the rules that both call, so that the editor and the rules cannot differ. No unit and no number is written in the editor. Tests: 12.5 for a level counted in months is refused and nothing is written; 12 and 12.0 are accepted (say what the rules do with 12.0, and make the editor agree); a level in millivolts takes 9.5.
5. (D45 (g); D44 (s); map H3) The decided bound of the limit of a part: a pure read of the editor that gives, for a level that is the limit of a part (the linearity, LV9 of the draft), the bound that the shipped file decides for that part (level word, side, number, unit, as the file holds them), or "not decided" with what it waits for. The screen shows it and cannot edit it (F14 (a) is open). No number in the code; the test reads the expected number from the generated file.
6. (D45 (h); D44 (l); map H4) A level whose CELL TYPE the sheet left undecided (LevelScope.undecided) is not edited: EditableLevel.editable is false; the editor and the layer's editLevel refuse a new edit (the refusal of an undecided level); editApplies of frozen_copies.dart gives false for an edit at such a place, so that the edit is set aside, the shipped level applies, and no new run freezes the diver's number; the editor shows it as set aside. Decision 55 of database.md is rewritten (its last sentence said the opposite), and seeding.md follows. THIS CHANGES WHAT A NEW RUN FREEZES: tests that seed a file whose sheet leaves the cell type of an edited level undecided, start a run and decode its frozen copy (the shipped level, not the edit); a run that was in progress before keeps its copy byte for byte; the two kept files still verify every hash; the sheet back to a decided cell type: say what happens to the edit that was set aside, as seeding.md already says for the other cases of D41 (d).
7. Nothing that was right may move: the faults F10, F12 and F5 of the last round of wave 1 and the editor's own tests; PROBE 1 of READS (now a test of the repository, by the first round) still passes through the new interface.
NOT IN THIS ROUND: R11 (which numbers a diver may type for a level) is open: the editor refuses only what the application cannot store or count (D44 (m)); the general rules are not edited or shown; no text a diver reads.

THE REPORT OF THE FIRST ROUND:
${first.report}
`

const F = COMMON('F, the logic of the scheduler of the cell reminders', 'F', WT + 'wf_44d224c3-b5c-3', 'worktree-wf_44d224c3-b5c-3', args.f, SP + 'm4w2-f',
  REP + 'wave-2-report-f-reminder-scheduler.md, ' + REP + 'wave-2-review-f-scheduler.md (called REVIEW below) and ' + REP + 'wave-2-check-f-reminder-days.md (called DAYS below)',
  SP + 'rv-m4w2-f-code (probes/zz_review_product_test.dart with its 1680 cases and five modes, probes/zz_review_faults_test.dart with F1 to F3, mutate.py with 28 faults) and ' + SP + 'rv-m4w2-f-days (probes/expected_days.py, days_probe_test.dart, cells.json, compare.py, faults.sh)') + `
YOUR FILES: lib/reminders/**, test/reminders/**, docs/step-7/cell-reminders.md, and test/platform/notifications/notifications_test.dart for correction 6 only. Nothing under lib/platform, lib/data, lib/ui, lib/l10n; no word that a diver reads.

THE CORRECTIONS.
1. (D45 (m); REVIEW M1, S4) D40 (l) stands as written: a reminder whose moment has passed, whose limit is not reached and for which nothing was shown is SHOWN AT ONCE, also when the phone still lists its alarm ("Tc, M1, still listed"), under the same number: the adapter's show() cancels the stored entry and its alarm first (lib/platform/notifications/plugin_notifications.dart, show), so the phone cannot show it a second time. Nothing is "left to the phone": look at every place that counts leftToThePhone (the plan, and the case where the clock passes the time during a pass) and apply the same rule; if you find a case where leaving it to the phone is the only right thing, keep it, prove it and say so. The decision table of cell-reminders.md, its sections 2, 4 and 6.1, and the row that cited "taken here" follow: the row is fixed by D40 (l). The mode deadAlarm of the reviewer's product probe (4 cases "lost") must give 0 failures; mode plain stays at 0.
2. (D45 (n); REVIEW M2) An error of schedule() or of show() after the reminder was remembered: the row is forgotten (forgetScheduledCellNotifications for that cell and level) and the error goes on, so that the next pass does not read the row as a reminder that fired. Probes F1 and F2 must pass. Section 3 of the document is corrected (its sentence holds only while the moment is still to come), and says what a true crash in that window still leaves.
3. (D45 (o); REVIEW M3) Deleting a unit or a cell goes through the scheduler: deleteUnit(unitId, Future<void> Function() delete) and deleteCell(cellId, Future<void> Function() delete), under the lock of the passes: read the numbers of the rows concerned, run the deletion given, and cancel those numbers (pending or in the shade, D43 (ab)) only once the deletion is kept; when the deletion throws (a refusal: a checklist in progress, recorded checklists, a recorded value), nothing is cancelled, no row changes, and the exception goes on as it is. releaseUnit goes. Probe F3, adapted to the new method, must pass; a test for each of the two methods, refused and kept. The document, section 5, says it, and says what a crash between the deletion kept and the cancelling leaves (the next pass cancels the pending numbers that the table no longer holds, D41 (g); say what happens to one already in the shade). The repository of task E is not yours and is not in your branch: you take the deletion as the function given.
4. (D45 (p); REVIEW S1) D43 (x) restated, in the document only (section 6.5) unless a line of code states it wrongly: it holds while the permission stayed on from the scheduling to the moment. Write both known sequences where it is wrong, with what the diver gets in each (shown, withdrawn, granted: shown a second time; the alarm rings while withdrawn, then granted before the application runs again: recorded as shown, never shown), and the third of the reviewer (grantLater) as what it is; in each the home screen shows the warning. Say that the device test of wave 4 looks at whether the notifications in the shade can settle them. Change no behaviour for them.
5. (D45 (r); REVIEW S3, R2, R3; DAYS R1) A planner test of "before the day" with two scheduled rows of one level, for the day and for another day (the reviewer's fault M2 must fail it); "the texts are asked once per pass" is tested (fault M23 must fail) or the sentence leaves section 3.4; the second crash window (between the cancel of a key and the forgetting of its row, REVIEW R2) is written in section 3 beside the first; the shipped test of the three limits (cell_reminders_shipped_test.dart about lines 159 to 167) compares the three named levels, or says "(LV8 open, Q2)" beside its count.
6. (REVIEW S2) The test that only the adapter imports the three notification packages (test/platform/notifications/notifications_test.dart about line 1102) also sees a package named in the "if (...)" clause of a conditional import or export: the reviewer's line (import 'dart:core' if (dart.library.io) 'package:timezone/timezone.dart';) must fail it.
7. (D45 (q); DAYS S1) The tests on the invented file that name CHK-46 (cell_reminders_test.dart about lines 45 to 132) say beside the name which part of the sentence they prove ("once per cell and per limit"; the month is proven by the shipped test). CHK-19 and CELL-24 keep their names and their honest titles: change nothing there.
8. Nothing that was right may move, run by you on your last commit: the 28 faults of mutate.py (26 failed a test; M2 and M23 must now fail one too); the comparison of the domain check (expected_days.py, days_probe_test.dart, compare.py: 953 comparisons, 0 differences; if correction 1 changes what a walk expects, say exactly which lines and why, and change the expectation only where D40 (l) says so); the 13 faults of faults.sh.
In "The API that the next waves use": the exact signatures of the scheduler as wave 4 wires it (the example of the first report was wrong: followChanges takes a Stream and a named onError, "changes" is a method, and a pass logs the type of an error only, decision D7), and the points of D45 (s).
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
    advisor_called: { type: 'boolean', description: 'true if you called the advisor tool at any moment' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'report'],
}

phase('Correct')
const [d, e, f] = await parallel([
  () => agent(D, { label: 'implementer D (corrections): the settings of the shell', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
  async () => {
    const first = await agent(E1, { label: 'implementer E, round 1 (corrections): the units and the cells, deleteCell', phase: 'Correct', agentType: 'implementer', schema: SCHEMA })
    if (!first || first.check_exit_code !== 0 || (first.stopped_on && first.stopped_on.trim() !== '')) {
      log('E, round 1, did not end clean: round 2 (the editor of the levels) is NOT started')
      return { first, second: null }
    }
    const second = await agent(E2(first), { label: 'implementer E, round 2 (corrections): the editor of the levels', phase: 'Correct', agentType: 'implementer', schema: SCHEMA })
    return { first, second }
  },
  () => agent(F, { label: 'implementer F (corrections): the scheduler of the cell reminders', phase: 'Correct', agentType: 'implementer', schema: SCHEMA }),
])
return { d, e, f }
