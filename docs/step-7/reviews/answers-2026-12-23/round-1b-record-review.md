# Answers of 2026-12-23, the record track continued: review

Saved by the main session on 2026-12-23 from the result of the run wf_c9e48611-396, whole. Verdict: merge.

---

FIRST: no claim in the brief, the review or the implementer's report turned out false in the code. I checked these claims myself:
- `ageWarnedAtRunDate` (lib/data/repositories/run_closer.dart, about line 345) calls `judgeCellAge` the same way the screen's `_cellAgeEntry` does (database_runs_repository.dart:1679). The arguments match: `runCellOf(cell)`, the type key of the database cell-type row, `frozen.cellTypes`, `run.date` and `hardwareOptions: run.unitHardwareOptions`.
- The quote from REQUIREMENTS.md is word for word main's line 179: "We need to display a warning when the cells are nearing their end of life. [...] an info (blue) during that month, then a warning (orange) at the limit." The branch still says "galvanic cells", so not citing a line number is right.
- The labels exist in docs/step-7/questions-for-arnaud.md: R16 at line 31, FU7 at line 79, R6 "An empty mandatory value" at line 340.
- The decisions it cites exist: D40 (f), D44 (ac), D45 (i) and D68 (c).
- `closedRunsWithValuesOfCellBefore` exists (drift_local_database.dart:2798).

One correction to the implementer's evidence: their planted faults did not prove that the choice is judged at the date of the run. My fault Fb shows that no shipped test pins it (see below).

VERDICT: merge.

REVIEWED: commits 5636f80..d9d966f of answers-t3-record (c4052a8 and d9d966f). The checkout was my own worktree, detached at d9d966f: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_c9e48611-396-2.

TOOLS/CHECK.SH
- I ran `timeout 3000 tools/check.sh` once, first. It went to the background because the Bash tool stops foreground commands at 10 minutes. I waited for it and changed nothing while it ran.
- Exit code: 0.
- Last lines: "02:48 +10: .../integration_test/outcomes_test.dart: (tearDownAll)", "02:48 +10: All tests passed!", "PASS".
- `git status --short`: empty before, empty after.
- `python3 -I tools/gate.py M7`: "35 requirements, 1 not proven". This is unchanged; the one left is CHK-47, as the first review found.

MUST BE CORRECTED BEFORE THE MERGE: none.

None of the "do not merge yet" conditions holds:
- A value row and a warning are stored only for a cell whose age warning (cellAge or cellAgeNearing) the screen showed, at the level the screen showed. Probes P1, P3, P5, P6 and P8 compare the two line by line, limit included.
- An abort after a reading records what it recorded before the round (the FU7 test; my fault Fd is caught).
- The completion path is unchanged.
- The hash of every probed run verifies.
- No schema or format version is opened, and no kept file is touched: the diff has 6 files, 2 docs, 2 lib, 2 tests.
- The cells of a clean unit, and of a unit with only missing-date warnings, can still be deleted and have their type and position corrected (both tests check it).

TEST DIFF, hunk by hunk:
- Every hunk belongs to a letter: (a), (b), (c), or (e) for the R6 comment.
- The only expectations that changed are in the main test, the retry test, the "rules cannot judge" test and the `cellAgesAtAbort` test. Each went from "one value per cell, 1 2 3" to "cells 1 and 2". Cell 3 of `_threeAges` is young and showed only cellManufactureDateMissing, so this change is what the must asks for. It does not weaken a test.
- No other assertion was removed or loosened, and no test of an earlier round was touched.

LETTERS (b) TO (e): done, and what they say is true.
- (b) The hardware guard and the two-cells guard tests exist. The two-cells test checks that the screen shows RunCellsAtPosition at position 1, and my fault Fc is caught by it.
- (c) The FU7 test names FU7 by its label. Rules.md 2.8 says that "before any reading" means no value about a cell, whether or not it holds a number.
- (d) The database.md bullet gives the abortRun emptyValues step, which cells are chosen, the side effect (deleteCell, D44 (ac) and D45 (i); correctCell, D40 (f); Refusal.valuesPointToCell), and the alternative, schema 3 (D68 (c)). The RunEntryCellAge doc comment is now true.
- (e) The R6 comment cites R6 by its label and words.

SHOULD BE CORRECTED (LATER)
1. No shipped test pins that the choice is judged at the DATE OF THE RUN.
   - With my fault Fb (`judgeCellAge` at `DateTime.now()` instead of `run.date`), every shipped test passes; only my probe P6 fails.
   - The fixtures' run day is 2026-12-06. No cell crosses a boundary between that day and today, so the tests cannot tell the two apart.
   - This one will bite: when today passes 2027-10-02, the young cell of the "clean unit" test (installed 2026-11-02, limit 12 months) would be judged "nearing" under the fault.
   - Correction: add a cell installed one day after `_installedFor(cellAgeNearing)`, which on the run date sits on the day before the month before the limit. Assert no value and no warning for it, and that it can be deleted.
2. No test pins that the unit's hardware options are passed to `ageWarnedAtRunDate`.
   - With my fault Fa (`hardwareOptions: const {}`), everything passes.
   - The shipped Sidewinder list marks its rows "hardware": "always" (assets/checklists/sidewinder.json), so nothing can show it there.
   - Correction: a test with an edited cell-types file whose age level depends on an option, as the hardware guard test edits the list.
3. The hardware guard test calls `cellAgesAtAbort` directly, not through the screen and an abort. That is acceptable, but it does not show that the screen hides the row.
4. Cosmetic: line 15 of test/data/repositories/r16_abort_age_test.dart is longer than 80 characters (in the header comment).
5. Not run (needs a device, so for the device-tester): a unit whose cells are all young; start a run, abort it before any reading, then delete a cell or correct its type on the phone.

MY PROBES (my scratch copy of d9d966f, run through the real repository with the Sidewinder files)
- P1, a non-cell value typed (R15 V10) then abort:
  - values at R10 for cells 1 and 2 only;
  - recorded = shown: "1 warning cellAge cell-types.LV1 high 12 months ..." and "2 info cellAgeNearing ...";
  - the hash verifies.
- P2, a reading typed then cleared: the shipped FU7 test, which my fault Fd fails. Nothing is stored at R10; only cellManufactureDateMissing is recorded, on the cleared row.
- P3, R10 ticked "passed" then abort: same values and warnings as shown. The answer stays passed and the hash verifies.
- P4, deleteCell and correctCell after the abort:
  - clean unit: both allowed (shipped tests);
  - one old cell and two young: the young cells are allowed and the old one is refused with valuesPointToCell (shipped test);
  - in P8 the young cell 3 is deleted after two aborts.
- P5, a reason that cannot be stored (a leading U+FEFF): RunAborted(reasonKept: false). The warnings are recorded once, [cellAge, cellAgeNearing], equal to the screen.
- P6, the days, with installation dates found from the shipped file (12 months):
  - installed 2026-01-06, the first day of the month before the limit: a value, info cellAgeNearing, as shown;
  - installed 2026-01-07, the day before that month starts: no warning on the screen, no value, and the cell can be deleted;
  - installed 2025-12-06, the day of the limit: a value, warning cellAge, as shown;
  - installed 2025-12-07, the day before the limit: info cellAgeNearing, as shown.
- P7, hardware that removes the age row: the Sidewinder has no option, so this was done only through the shipped guard test, which injects an invented option. It passes and is meaningful: with the option present the values come back.
- P8, two aborts of two runs of the same unit: the second also records cells 1 and 2 as shown, and its hash verifies.

MY FAULTS (in run_closer.dart in the copy, restored after each). I ran four test files each time: r16_abort_age_test, run_closer_test, closing_record_test and runs_repository_closing_test.
- Fa, the hardware options dropped: nothing caught it.
- Fb, judged at today instead of the run date: no shipped test caught it; only my probe P6 did.
- Fc, `case [final cell, ...]`, so a position with two cells gives a value: caught by "R16, a guard: a position that holds two cells".
- Fd, "before any reading" counts only values that hold a number: caught by "R16 and FU7".

WHAT I DID NOT REVIEW
- The device check.
- The first part of the round, 98d5492..5636f80, beyond what this continuation changes; it was reviewed already.

My scratch folder is deleted and my worktree is clean.

QUESTIONS FOR ARNAUD: none.
