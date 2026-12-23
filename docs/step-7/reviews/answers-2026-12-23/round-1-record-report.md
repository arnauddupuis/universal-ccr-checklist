# Answers of 2026-12-23, round 1: build:record

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. branch: answers-t3-record. end_commit: 5636f80. final_check_exit: 0. stopped: False. arb_keys_added: [].

---

All three letters are built and committed. tools/check.sh exits 0 on the last commit and the tree is clean. Point 4 of "Decisions taken" is a reading the main session must confirm: I included the month before a limit in "the age warning".

SENTENCES OF THE BRIEF OR A MAP THAT THE CODE PROVED FALSE: none. Every line number I checked was right: rules.md lines 215 and 718; judge_run.dart `_judgeCells` at line 1198; run_view.dart lines 921-928 ("nothing is stored for" V5); runs_repository.dart lines 172-174; timer_model.dart `timerPhase` 308, `chooseKeepGoing` about 374, `stopTimer` about 424. One open point of the map is answered by the code. Map item 8 of R16 asked whether an abort before R10 is answered has an answer row to point to. It has none: answers are created only when a step is first written (`_answerId`, drift_local_database.dart, line 946). So the closing now creates that answer row, not answered.

FIRST tools/check.sh (98d5492, before any edit): exit 0. Last lines: "03:04 +10: .../integration_test/timer_background_test.dart: (tearDownAll)", "03:04 +10: All tests passed!", "PASS".

tools/check.sh ON THE LAST COMMIT (5636f80, clean tree): exit 0. Last lines: "02:06 +10: .../integration_test/timer_background_test.dart: (tearDownAll)", "02:06 +10: All tests passed!", "PASS". It runs the integration tests on the Linux target itself.

Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-3. Branch: answers-t3-record. Started from 98d5492.
Commits:
- 3c38344 R15 test
- 8914c44 R6 test
- b30b31a R16 code and tests
- 64e8d84 rules.md
- 5636f80 R16 test: limits compared field by field
git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 98d5492 HEAD:
 docs/step-7/rules.md | 5 +-
 lib/data/db/drift_local_database.dart | 90 ++-
 lib/data/db/local_database.dart | 15 +
 lib/data/db/run_reads.dart | 30 +
 lib/data/repositories/run_closer.dart | 122 +++-
 test/data/repositories/r16_abort_age_test.dart | 714 +++++++++++++++++++++
 .../r6_millivolts_in_air_later_test.dart | 178 +++++
 test/timers/keep_going_test.dart | 59 ++
 8 files changed, 1200 insertions(+), 13 deletions(-)

LETTER (a), R16: DONE (b30b31a, 64e8d84, 5636f80). No schema version is opened and the canonical form of the hash does not change.

What I found first:
- How a warning is recorded: a closed run's warning is a row of `recorded_warnings` (schema.drift, lines 361-391). It has no column for a cell; it points to `answer_value_id`, a value about a cell. rules.md 2.4.1, line 215: "A warning about a cell always has a value: the rules judge only the cells that a value of the run points to (decision A)". R7, line 718: "For each cell that a value of the run is about".
- What it can point to: before any reading no value is about a cell, so the warning needs a value. The abort now stores, in the closing transaction, one value with no number and no text per cell at the age value. That is the first value of the list whose type is `cellAgeFromInstallation` (Sidewinder R10, V5), in a row and with a hardware that apply to the unit.
- Which cells: one per position holding exactly one cell at the date of the run, the cell the screen judged there (`cellsInstalledAt`, the same read as the screen; `_cellAgeEntry`, database_runs_repository.dart, line 1678). The cell's type must have a kind, because the database refuses a value about any other cell.
- Why no schema version or form change: these are ordinary rows of `answer_values`, and the form lists rows, not columns (database.md, "The hash of a closed run": a value is identified by "its step key, value key, cell and battery").
- The run is then judged as any run, so each cell's age comes from `judgeCellAge` at the date of the run with the run's frozen cell types, as the screen does at R10. About those values only the causes `cellAge` and `cellAgeNearing` are kept (R7 rules 3-5). `cellInstallationDateMissing` and `cellManufactureDateMissing` are not kept; they are separate causes, so the code can tell them apart.
- Only when no value of the run is about a cell. An abort after a reading and a completion are unchanged.
- Completion verified: R11 is "Step: mandatory" and fills W1 C1, C2 (sidewinder.md). The existing test FIELD-30/FIELD-19 in runs_repository_closing_test.dart, lines 162-198, refuses C1 missing at every position. My test "a completed checklist stores no value of its own for the age" also holds this.

Methods changed in the layer:
- `LocalDatabase.abortRun` (interface) and `DriftLocalDatabase.abortRun` gain an optional `ClosingEmptyValues? emptyValues`.
- `DriftLocalDatabase._closeWith` gains a step before the warnings.
- New: `DriftLocalDatabase._recordEmptyValues`.
- `completeRun` passes null.
- run_reads.dart gains the record typedef `EmptyCellValue` and the typedef `ClosingEmptyValues`.

In run_closer.dart:
- `RunCloser.abort` changes.
- `warningsAtAbort` gains an optional `emptyValues`.
- New: `cellAgesAtAbort`, `ageCauses`, typedef `AgeValueAtAbort`.

database_runs_repository.dart is not changed. The record is a record type so that lib/data/repositories does not import run_reads.dart: test/data/immutability_test.dart forbids that import. I first tried a class there and that wall test failed, so I changed my code, not the test.

Tests: test/data/repositories/r16_abort_age_test.dart, 9 tests on the real Sidewinder files:
- The main one compares what the run screen shows at R10 with the rows recorded and with the record view at R10, limit field by field; the hash is checked, also after reopening.
- The level shown is the level recorded (on the limit day; in the month before).
- A cell with no installation date.
- FU7: an abort after a reading of one cell.
- A completion.
- An abort retried after a fault inside the transaction.
- An abort the rules cannot judge.
- The layer's refusals and rollback.
- `cellAgesAtAbort` edge cases.

Planted faults (in one copy in my scratch folder, now deleted):
1. No warning recorded (`cellAgesAtAbort` returns nothing): 6 tests failed — the main test, the level test, the no-installation-date test, the retry test, the rules-cannot-judge test, the `cellAgesAtAbort` test.
2. Recorded after a reading of another cell (the "no value about a cell" check removed): the FU7 test failed ("Expected: empty, Actual: ['1 warning cellAge ...', '2 info cellAgeNearing ...']"), and so did the `cellAgesAtAbort` test.
3. Recorded at another level than the screen showed (critical): the main, level, no-installation-date and retry tests failed ("Expected '2 warning cellAge cell-types.LV1 ...' Actual '2 critical cellAge ...'").
4. Recorded twice when retried (warnings of a failed attempt carried to the next): the retry test failed with each line twice, and so did four others.

LETTER (b), R15: DONE (3c38344), in test/timers/keep_going_test.dart. The test is "R15, FIELD-45 L92: "The time a test was really held is recorded."". On the shipped rows that offer "keep going", the end is written while away (`settleTimer`), "keep going" is chosen on the way back, and a stop and the closing both record the whole time since the start. The 3-hour absence is an invented fixture. The application already behaves this way (lib/rules/timer_model.dart); no code changed.

LETTER (c), R6: DONE (8914c44), test/data/repositories/r6_millivolts_in_air_later_test.dart, on the real Sidewinder list through the repository:
- While C1 at R11 is empty, every mandatory step after R11 is ticked and kept.
- The completion is refused with exactly the C1 blockers, one per position, and writes nothing.
- C1 is filled later, and the checklist completes.
- It quotes REQUIREMENTS.md line 84 (FIELD-30) and claims nothing beyond the Sidewinder millivolts in air.

ARB KEYS ADDED: none. No text is needed: the record and the history show these warnings as they show any recorded warning.

NOT SOURCED: nothing about rebreathers, levels or Android is stated from memory. Every level and date limit in the tests comes from the shipped files through the rules.

FOR THE DEVICE TESTER (before a package carries this round):
1. On a Sidewinder unit with one cell past its installation limit and one in the month before (no manufacture dates), start a checklist, type no reading and abort. The history entry counts the recorded warnings. The record shows at R10, under each of those cells, the same warning the run screen showed there, at its colour. It does not show the "missing manufacture date" line the screen showed.
2. The same after typing one reading: the cells without a reading show no age warning in the record (as before).
3. A completed checklist shows its age warnings as before.

DECISIONS TAKEN:
1. Pointing to a value with no number at V5 (the map's way without a schema version), stored only at an abort with no value about a cell.
2. Only the first age value of the list gets these values; the Sidewinder has one.
3. A cell whose type has no kind gets nothing, as a run with a reading could not record it either.
4. The main session should confirm this reading: "the age warning" includes the month-before info (`cellAgeNearing`) as well as the warning at the limit (`cellAge`).
   - For it: REQUIREMENTS.md line 179 calls the whole of it "a warning when the galvanic cells are nearing their end of life ... an info (blue) during that month, then a warning (orange) at the limit"; the brief says "by the same rule and the same levels".
   - Against it: map-run-timers-record.md line 62 lists "the info of the month before a limit" as not covered. The check of the readings and D117 name only the missing-date infos.
   - To exclude it is one line: the `ageCauses` set in run_closer.dart.
5. An abort the rules cannot judge still stores the empty values and records only "notJudgedAtClosing".

WHAT I DID NOT DO, AND CHANGES NEEDED IN FILES THAT ARE NOT MINE:
- I did not edit docs/step-7/database.md. It should document the new `emptyValues` step of the abort in "Closing a run with its warnings".
- I did not edit the doc comment of `RunEntryCellAge` in run_view.dart (a seam). Its "nothing is stored for it" is now true except in an abort before any reading, where an empty value is stored as the anchor of the warnings. Its meaning and signature are unchanged.
- A side effect to know: a cell that such an abort points to can no longer be deleted (`deleteCell` refuses with `Refusal.valuesPointToCell`), as for any record with a reading of it. It also counts in `closedRunsWithValuesOfCellBefore`.
- Not built: FU7 (an abort after some readings), the missing-date infos, R4, R2, R14, settings, timers' alerts.
- Scratch: the project copy and the copy of run_closer.dart are deleted. Logs and plant.py remain in /home/arnaud/.claude/jobs/1e84495a/tmp/answers-t3-record.

QUESTIONS FOR ARNAUD: none. FU7 is already with him; point 4 of "Decisions taken" is for the main session.
