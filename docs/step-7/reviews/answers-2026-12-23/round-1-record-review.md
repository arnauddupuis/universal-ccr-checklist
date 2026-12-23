# Answers of 2026-12-23, round 1: review:record

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. verdict: do not merge yet.

---

REVIEW OF answers-t3-record, commits 98d5492..5636f80 (R16, R15, R6). I read it in a detached checkout at /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-5, HEAD 5636f80. The advisor tool was not called.

SENTENCES OF THE REPORT OR THE CODE THAT ARE FALSE OR INCOMPLETE
1. The implementer's "side effect to know" is incomplete. It says only that a cell pointed to by such an abort "can no longer be deleted".
   - My probes show the empty R10 values are stored on EVERY abort before any cell reading. That includes an abort where the screen showed no age warning, which records no warning at all (PROBE5).
   - After such an abort, deleteCell is refused. correctCell of the cell's type or position is refused as well (PROBE7: "RefusalException(valuesPointToCell): ... its type and its position are not corrected").
   - Before this round no value pointed to the cell in that case, so both were allowed.
2. The comment of test/data/repositories/r6_millivolts_in_air_later_test.dart (lines 1, 4, 13) gives the wrong lines. It cites questions-for-arnaud.md "line 300" and "line 302"; R6 is at line 340 and his "yes" at line 342 today.
3. The doc comment of RunEntryCellAge (lib/data/repositories/run_view.dart, about line 921) says "nothing is stored for it". That is now false in an abort before any reading. The implementer reported this one himself.

VERDICT: do not merge yet. There is one "must" (below). Everything else passed.

tools/check.sh
- Command: "timeout 3000 tools/check.sh", run in the foreground. The tool's 10-minute limit moved it to the background on its own, and I waited for it before going on.
- Exit 0. Last lines:
  - "02:56 +10: .../integration_test/timer_background_test.dart: (tearDownAll)"
  - "02:56 +10: All tests passed!"
  - "PASS"
- Coverage: 19746 of 20322 lines, 97.17%.
- git status --short: empty before and empty after.
- python3 -I tools/gate.py M7: 35 requirements, 1 not proven (CHK-47). That one belongs to the question after Q15, not to this round. CHK-33 now also lists r16_abort_age_test.dart.

MUST BE CORRECTED BEFORE THE MERGE
1. lib/data/repositories/run_closer.dart, cellAgesAtAbort (about lines 278-312), with DriftLocalDatabase._recordEmptyValues (lib/data/db/drift_local_database.dart, about lines 1282-1332).
   - The case: an anchor value with no number is stored at R10 V5 for every cell of every abort before any cell reading, whether or not the screen showed an age warning for it.
   - PROBE5: a unit whose 3 cells are all young. The screen shows only the missing-manufacture-date info. After the abort, the stored values are "sidewinder.R10 sidewinder.V5 1/2/3 null null" and no warnings are recorded.
   - The question (R16, line 31) and his words (line 33) cover only the record carrying the age warning the screen showed. A row stored in a case with no such warning is outside the question.
   - It also changes behaviour that the question never touched: after any abort before any reading, the cell can no longer be deleted (D44 (ac), D45 (i): the undo of a cell entered or changed by mistake) and its type or position can no longer be corrected (D40 (f)).
   - Correction: in cellAgesAtAbort, give an anchor only to a cell whose age, judged at the run date, gives a warning of cause cellAge or cellAgeNearing. Judge it as the screen does: judgeCellAge(runCellOf(cell), typeKey of the cell's type, frozen.cellTypes, run.run.date, hardwareOptions: run.run.unitHardwareOptions). Cells with no age warning, and cells with only a missing-date info, get no row.
   - Add a test that a clean unit, and a unit with only missing-date infos, store no R10 value and that their cells can still be deleted and corrected after the abort.
   - Report to the main session the remaining side effect: a cell that does carry a recorded age warning can no longer be deleted, or have its type or position corrected. This is inherent to the way without a schema version (the alternative is D68 (c), schema version 3).

SHOULD BE CORRECTED (LATER)
1. Point 4 of the implementer's "Decisions taken" (the month-before info, cellAgeNearing, counted as "the age warning") needs the main session's explicit confirmation.
   - For: REQUIREMENTS.md line 179 calls the whole thing one warning: "We need to display a warning when the galvanic cells are nearing their end of life ... an info (blue) during that month, then a warning (orange) at the limit". The brief says "by the same rule and the same levels". So I do not count it as wider than his words.
   - Against: map-run-timers-record.md line 62 lists "the info of the month before a limit" as not covered. check-of-the-readings.md does not contradict that.
   - If the main session reads it narrowly, the fix is one line: the ageCauses set in run_closer.dart.
2. Two faults survived, so two guards of cellAgesAtAbort are untested (faults F1 and F2 below):
   - the rowApplies check;
   - the "exactly one cell at the position" check.
   Add a test for each: a list where the age row does not apply to the unit's hardware, and a position holding two cells at the run date.
3. "Before any reading" is decided by "no value row about a cell", not by "no number typed".
   - PROBE2: a reading typed and then cleared leaves an empty row about that cell. The screen shows no reading, yet the abort records no age warning for cells 1 and 2 and records cell 3's missing-manufacture-date info.
   - This is how the code behaved before the round, and it is the conservative choice, but no test pins it. Add one, and say it in rules.md 2.8.
4. docs/step-7/database.md, "Closing a run with its warnings", does not describe the new emptyValues step of abortRun. Correct the RunEntryCellAge comment too (point 3 at the top).
5. Correct the line numbers in the comment of the R6 test (point 2 at the top).

MY PROBES (all in the scratch copy, on the real Sidewinder files)
- PROBE1: a non-cell value (R5 V2, the planned set point header) typed, no cell reading, then abort. The age warnings are recorded and equal to what the screen showed. This matches the brief ("NO reading of a cell").
- PROBE2: a reading typed then cleared. See "Should" 3.
- PROBE3: R10 ticked "passed", then abort. The answer stays passed, 2 warnings are recorded, and the record's hash matches.
- PROBE4: deleteCell after such an abort is refused (valuesPointToCell).
- PROBE5: a clean unit. Empty values are stored with no warning (the "must").
- PROBE6: a reason that cannot be stored, then the abort without it. RunAborted(reasonKept: false), and the same age warnings as the screen, once.
- PROBE7: on a clean unit, correcting the cell's type and deleting the cell are both refused.
- I also read the code:
  - The hash form is unchanged: values with a null number already existed for cleared readings, and the canonical form lists rows (database.md lines 194-215).
  - No schema change, no kept file touched.
  - The screen's age (database_runs_repository.dart, _cellAgeEntry, line 1679) and the closing's age (judge_run.dart, _judgeCells, line 1198) use the same cell, the same type, the frozen cell types and the run date.

LENS (2), THE NARROW READING, LETTER BY LETTER
(a) R16
- The case he was asked about is built, except for the "must": anchors are also stored where nothing is recorded.
- Abort after a reading of a cell (FU7): same as before (the FU7 test, and PROBE2).
- Completion: unchanged. It is refused without the R11 readings: FIELD-30 test in r16_abort_age_test.dart, and runs_repository_closing_test.dart.
- Missing-date infos: not recorded (tests).
- Past checklist (FU2 open): the age is judged at the run date, as the screen shows it and as before.
- Abort the rules cannot judge: only notJudgedAtClosing, as before, plus the anchors.
(b) R15
- The test is in test/timers/keep_going_test.dart (around line 226), with REQUIREMENTS.md line 92 quoted.
- It covers only the case of the question, with the end written while away. No code changed.
(c) R6
- One test on the real Sidewinder list, only C1 at R11. It claims no general rule.
- Its quote of line 84 is checked by expectQuoted.

LENS (3), TEXTS: no ARB key was added and no file under lib/l10n changed. Nothing to check.

LENS (4), THE DIFF
- Test diff: 3 files, additions only (714, 178 and 59 lines, 0 deletions). No integration_test change, no assertion weakened, no test removed.
- Every hunk of lib and docs belongs to R16. The 8 files are the implementer's list.

MY SIX FAULTS
Each was planted in the scratch copy, then four files were run: r16_abort_age_test, run_closer_test, closing_record_test and runs_repository_closing_test.
- F1, the rowApplies skip removed: NONE caught it.
- F2, the first of two cells at a position used as the anchor: NONE caught it.
- F3, the age-only filter removed (missing-date infos recorded): 4 R16 tests and runs_repository_closing_test (CHK-12) failed.
- F4, the cell type not copied into the empty value: 6 R16 tests and 2 runs_repository_closing tests (CHK-12, CHK-16) failed. The abort itself then fails.
- F5, the run not read again after the anchors: 4 R16 tests failed (main, level, no-installation-date, retry).
- F6, the "value already held" refusal removed: the R16 "layer" test failed.
The copy was deleted at the end. Only my check log remains in my scratch folder.

NOT SOURCED: none. Every level in the tests comes from the shipped files through the rules, and no diving value was judged from memory.

FOR THE DEVICE TESTER (before a package carries this round, after the fix)
1. Sidewinder unit with no manufacture dates: one cell past its installation limit, one in the month before it, one young. Start a checklist, type nothing, abort. The history counts the warnings. The record at R10 shows the orange warning and the blue info under the right cells, and no missing-date line.
2. The same unit, after typing one millivolt: the record shows no age warning for the cells with no reading.
3. A unit whose cells are all young: start, abort, then delete a cell or correct its type. Both must still be allowed (the "must").
4. A completed checklist shows its age warnings as before.

QUESTIONS FOR ARNAUD: none. Point 4 of the implementer's decisions ("Should" 1) is for the main session.
