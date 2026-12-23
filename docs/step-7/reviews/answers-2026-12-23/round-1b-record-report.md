# Answers of 2026-12-23, the record track continued: report of the implementer

Saved by the main session on 2026-12-23 from the result of the run wf_c9e48611-396, whole. Branch answers-t3-record, 5636f80..d9d966f, check exit 0.

---

All five points of the review are done, plus its one "must", in two commits on answers-t3-record. tools/check.sh exits 0 on the last commit, d9d966f, and the tree is clean.

SENTENCES OF THE BRIEF OR THE REVIEW THAT THE CODE PROVED FALSE: none. I checked these in the code before building on them:
- The review's fix calls judgeCellAge with the cell, its type, the frozen cell types, the date of the run and the unit's hardware options. That is exactly what the screen does in _cellAgeEntry (database_runs_repository.dart, line 1679).
- The screen reads the type key from the database cell type row (types[cell.cellTypeId].typeKey). The closing uses the same key, copied into the stored value.
- The empty values were stored for every cell, whether or not the screen warned (cellAgesAtAbort at 5636f80 had no age test).
- correctCell refuses a change of type or position with valuesPointToCell; deleteCell refuses with the same.

Two notes on how the checks ran:
- `git merge-base --is-ancestor main HEAD` exits 1. That is expected: main has moved past the branch's base, 98d5492. I did not merge it.
- The first "timeout 3000 tools/check.sh" in the foreground was killed by the Bash tool's 10-minute ceiling (exit 143, in the Linux integration tests; no files had changed). So I ran it as a background command and waited with a foreground loop, changing nothing while it ran. It was the only check running in the worktree.

tools/check.sh ON d9d966f (clean tree): exit 0. It runs the integration tests on the Linux target itself. Last lines:
- "02:08 +10: .../integration_test/timer_background_test.dart: (tearDownAll)"
- "02:08 +10: All tests passed!"
- "PASS"
- Coverage: 19758 of 20334 lines, 97.17%.
- python3 -I tools/gate.py M7: "35 requirements, 1 not proven". This is unchanged; the one left is CHK-47, as in the review.

Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-3. Branch: answers-t3-record. Started from 5636f80.
Commits:
- c4052a8: code and tests.
- d9d966f: rules.md, database.md, the RunEntryCellAge doc comment, the R6 test comment.

git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 5636f80 HEAD:
 docs/step-7/database.md                            |   1 +
 docs/step-7/rules.md                               |   6 +-
 lib/data/repositories/run_closer.dart              |  52 ++-
 lib/data/repositories/run_view.dart                |  17 +-
 test/data/repositories/r16_abort_age_test.dart     | 471 ++++++++++++++++++++-
 .../r6_millivolts_in_air_later_test.dart           |  12 +-
 6 files changed, 521 insertions(+), 38 deletions(-)

(a) THE MUST: DONE (c4052a8).
- Code, in lib/data/repositories/run_closer.dart:
  - cellAgesAtAbort now gives a value only to a cell for which the new function ageWarnedAtRunDate returns true.
  - ageWarnedAtRunDate(cell, typeKey, frozen.cellTypes, run.run) calls judgeCellAge(runCellOf(cell), typeKey, cellTypes, run.date, hardwareOptions: run.unitHardwareOptions). It is true when that gives a warning of cause cellAge or cellAgeNearing (the ageCauses set), at any level.
  - A cell with no age warning, or with only a missing installation or manufacture date warning, gets no value and no warning.
- New tests, in test/data/repositories/r16_abort_age_test.dart, on the real Sidewinder files:
  1. A clean unit: all cells young, both dates entered (an invented manufacture date), and the screen shows nothing at R10. After the abort there is no value about a cell, no warning about a value, and no R10 answer. Its record is identical, line by line, to a twin unit aborted the way it was before the round (abortRun with warningsAtAbort and no empty values, as RunCloser.abort at 98d5492). Cell 1 is then deleted, cell 2 gets its type and position corrected, and cell 3 its type: all allowed.
  2. A unit whose cells show only missing-date warnings (cell 1 has no installation date; the others have no manufacture date; the screen shows exactly those two causes). Same checks: equal to the pre-round abort, no more, and its cells can be deleted and corrected.
  3. One old cell and two young (one with both dates, one showing only the missing manufacture date warning). One value, at R10 for position 1. One warning about a value, equal to what the screen showed. The two young cells can be deleted and corrected. The old cell is refused for both, with valuesPointToCell: this pins the side effect that remains.
- Existing tests corrected, in their wrong lines only (each pinned "one value per cell", which is the fault the review found):
  - the main test, the retry test and the "rules cannot judge" test: the expected values become cells 1 and 2, not 1, 2 and 3. Cell 3 is young.
  - the cellAgesAtAbort test: the expected list becomes cells 1 and 2, and with position 1 left out, cell 2 only. Its name was changed to match.
  - No other assertion changed, none was removed or weakened, and no wall test was touched.
- I also added an optional `manufactured` parameter to the fixture helper _open, and corrected the file's header comment.
- Planted faults (in lib/data/repositories/run_closer.dart, file restored afterwards). I ran r16_abort_age_test, run_closer_test, closing_record_test and runs_repository_closing_test each time:
  - F1, a value for every cell again (ageWarnedAtRunDate always true). It failed:
    - the main test, the retry test, the "rules cannot judge" test and the cellAgesAtAbort test;
    - the clean unit test, the missing-dates test and the one-old-two-young test;
    - both guard tests (hardware and two cells).
  - F2, a value for a cell with only a missing-date warning (any warning counts). The same tests failed as for F1, except the clean unit test: that unit shows no warning at all, so it still passed.
  - F3, no value for a cell in its month before the limit (cellAge only). It failed:
    - the main test, the level test, the retry test, the "rules cannot judge" test and the cellAgesAtAbort test;
    - the hardware guard test.

(b) SHOULD 2: DONE (c4052a8).
- "R16, a guard: the row of the ages, or its value, does not apply to the hardware of the unit". It uses an invented option "sidewinder.O1" put into a copy of the run's frozen list, once on row R10 and once on its value V5. Without the option: no values. With it in the unit's hardware options: the values for cells 1 and 2. That second half also proves the edited list decodes, so the "nothing" is not a decoding failure.
- "R16, a guard: a position that holds two cells at the date of the run". An undated cell is written behind the layer at position 1, removed on an invented day after the run date, as runs_repository_at_least_test does. The screen shows two cells at that position and no age there. The abort stores only the value of position 2 and records only its warning.

(c) SHOULD 3: DONE.
- Test (c4052a8): "R16 and FU7: 'before any reading' means NO VALUE OF THE RUN ABOUT A CELL...". It names FU7 ("An abort after some readings") of docs/step-7/questions-for-arnaud.md. A reading of cell 3 at R11 is typed, then cleared, which leaves "R11 C1 3 null null". The screen still shows the age warnings of cells 1 and 2. After the abort:
  - no value and no warning at R10;
  - the cleared row is still there;
  - the only warning about a value is cellManufactureDateMissing, on that cleared row. This is the pre-round behaviour the review saw in its PROBE2.
- The sentence in rules.md 2.8 (d9d966f).

(d) SHOULD 4: DONE (d9d966f).
- docs/step-7/database.md, "Closing a run with its warnings", has a new bullet. It covers:
  - the emptyValues step of abortRun: its order in the transaction, its refusals, and the reading of the run again;
  - which cells cellAgesAtAbort chooses;
  - the side effect: a cell that carries a recorded age warning from such an abort can no longer be deleted (D44 (ac), D45 (i)) nor have its type or position corrected (D40 (f)), and it counts in closedRunsWithValuesOfCellBefore;
  - the alternative, schema version 3 (D68 (c)).
- rules.md 2.4.1, 2.8 and R7 now say that only cells the screen warned about get a value, with the same side effect. The quotes of R16 now cite its label, not lines 31 and 33.
- The doc comment of RunEntryCellAge (run_view.dart) now says that no number or text is ever stored there, except the one case: an abort before any value about a cell stores an empty value for each cell the screen warned about.

(e) SHOULD 5: DONE (d9d966f). The comment of test/data/repositories/r6_millivolts_in_air_later_test.dart cites R6 by its label, "An empty mandatory value", and by its words, with no line number. The quote of check-of-the-readings.md drops its "(line 300)" with "[...]".

DECISIONS TAKEN
1. The month before a limit counts as part of "that warning". I followed the brief's decision of the main session:
   - rules.md 2.8 says it is the main session's decision, not Arnaud's words, and that he can overrule it.
   - Both rules.md and the comment of ageWarnedAtRunDate quote the sentence as it stands on main: "We need to display a warning when the cells are nearing their end of life. [...] an info (blue) during that month, then a warning (orange) at the limit."
   - The branch's REQUIREMENTS.md still says "the galvanic cells" (W1 is not merged), so I cite no line number.
2. The values are chosen with judgeCellAge, the screen's own judgement, not with the judge passed to RunCloser. So an abort the rules cannot judge still stores the values of the cells the screen warned about, and records only notJudgedAtClosing.
3. The clean and missing-dates tests compare against the pre-round abort as it is reproduced through the layer. I did not write down a list of expected warnings.

WHAT I DID NOT DO
- I did not merge main, and touched no ARB file, screen, settings, notifications, cell screen or REQUIREMENTS.md.
- FU7, the missing-date warnings, R4, R2 and R14 are not built.
- The device check the review proposes (a unit whose cells are all young: start, abort, then delete a cell or correct its type) was not run: I started no device.
- The scratch folder is deleted (nothing was copied into it but logs and the planting script).

QUESTIONS FOR ARNAUD: none.
