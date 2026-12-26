# Round E of his answers of 2026-12-25 (FU7, FU11): the implementer's report

## Sentences of the brief, the check or the map that the code proved false (or not workable as written)

1. **Map, FU11, "Build": "`beforeClosing` returns the steps it stopped; `abort` takes them (`runs_repository.dart`, `database_runs_repository.dart` L618, `run_closer.dart`, the fake)".** Not workable without breaking another line of the brief. Two test classes of the K21 rounds extend `DatabaseRunsRepository` and override `abort(int runId, {String? reason})`: `test/completion/outcomes_test.dart` L214 (`_Counting`, which records the alerts at each abort and fails aborts) and `test/ui/run_closing/closing_partial_save_test.dart` L147 (`_Failing`). A new named parameter on `RunsRepository.abort` makes both invalid overrides: a compile error in tests that the brief says must "pass UNTOUCHED". So `abort` keeps its signature, and a NEW method `abortWithStoppedTimers` carries the steps (see "Decisions taken", D1).
2. **Map, FU11, "1.": "It calls `beforeClosing` (`lib/ui/run/run_join.dart` L201-232) ... then `abort`".** The dialog does not call the join. It calls the `BeforeClosing` closure (`Future<void> Function()`) that `RunClosingMenu` hands it, and the run screen builds that closure (`lib/ui/run/run_screen.dart` L821 and L850, `_beforeClosing`). A `Future<void>` closure cannot carry the steps, so **`lib/ui/run/run_screen.dart` had to change** (one argument). That file is not in "YOUR FILES" of the brief. The change is listed below; round B does not write that file.
3. **Map, FU7, "2.": "the two tests are rewritten".** Three places held the old behaviour: the tests at L561 and L1105 of `r16_abort_age_test.dart`, and the last part of the `cellAgesAtAbort` test (old L836-848, "A value about a cell: nothing").

No sentence of the check of the readings was found false.

## tools/check.sh

- **First run** (before any edit, on `6aa78e1`, clean tree): `exit 0`. Unit and widget tests: `10:35 +8774 ~1: All tests passed!`. Integration on Linux: `02:56 +10: All tests passed!`, `PASS`.
- **Last run** (on `01ba8dc`, my last commit, clean tree): `exit 0`. Unit and widget tests: `10:43 +8792 ~1: All tests passed!` (+18: 2 in `r16_abort_age_test.dart`, 8 in each new file). Integration: `02:07 +10: All tests passed!`, `PASS`.
- No rerun was needed. The known hang of `sub_steps_test.dart` did not occur.
- `python3 -I tools/gate.py M7`: `M7 CHK-52: 1 test file(s): test/data/repositories/r16_abort_age_test.dart`; `M7: 37 requirements, 2 not proven`. The two left are CHK-47 (round B) and CHK-50, neither of them mine.

## Where

- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd45e430-132-2`
- Branch: `answers25-e-abort-record`, cut from `6aa78e1`
- Commits:
  - `5176682` Round E (a), FU7
  - `584fb93` Round E (b), FU11, part 1 (closing, repository, join, dialog, menu, run screen, fake, repository tests)
  - `01ba8dc` Round E (b), FU11, part 2 (screen tests, rules.md)
- `git status --short`: empty.

`GIT_OPTIONAL_LOCKS=0 git diff --stat 6aa78e1 HEAD`:
```
 docs/step-7/rules.md                               |   9 +-
 .../repositories/database_runs_repository.dart     |  36 +-
 lib/data/repositories/run_closer.dart              |  88 +++-
 lib/data/repositories/runs_repository.dart         |  16 +
 lib/ui/run/run_join.dart                           |  15 +-
 lib/ui/run/run_screen.dart                         |   8 +-
 lib/ui/run_closing/abort_dialog.dart               |  60 ++-
 lib/ui/run_closing/run_closing_menu.dart           |   6 +
 .../repositories/abort_stopped_timers_test.dart    | 452 ++++++++++++++++++
 test/data/repositories/r16_abort_age_test.dart     | 287 +++++++++---
 test/support/fake_runs_repository.dart             |  16 +
 .../abort_stopped_timers_screens_test.dart         | 510 +++++++++++++++++++++
 12 files changed, 1409 insertions(+), 94 deletions(-)
```

## (a) FU7: done, commit `5176682`

- **Source.** `docs/step-7/questions-for-arnaud.md`, line 79: "For a checklist aborted after some readings are typed: does its record also carry the age warning of the cells that have no reading yet? Yes or no." His words, line 81: "yes".
- **Code** (`lib/data/repositories/run_closer.dart`, `cellAgesAtAbort`):
  - The guard "nothing as soon as one value of the run is about a cell" is replaced by a set of the cells that some value of the run is about.
  - A position gets its value with no number at R10 only when its single cell at the date of the run is NOT in that set.
  - Everything else is as the R16 round built it: age causes only (`ageCauses`); the info of the month before a limit counted, as D118 (c) decided; a position with two cells left out; a type with no kind left out.
  - `warningsAtAbort` keeps its filter: about those values, only `cellAge` and `cellAgeNearing`. So the infos of a missing installation date or manufacture date are not added (FU17).
  - A cell with a reading, including one typed then cleared, gets no value. It is judged through its own values, as before, once.
  - No change of the layer, the schema or the hash form.
- **Tests** (`test/data/repositories/r16_abort_age_test.dart`, on the real Sidewinder files):
  - NEW "FU7 (... line 79 ...; his words, line 81: "yes")". After a reading of the young cell 3, the record holds the age warnings that the screen showed for cells 1 and 2, field by field, at R10, and only age causes. The stored values are `R11 C1 3 10.5`, `R10 V5 1`, `R10 V5 2`. Compared with the same run aborted as before the round, the warnings about the reading are equal, and so is everything outside R10. The record view shows them at R10. The hash matches, also after the file is reopened.
  - NEW "a cell with a reading is judged once": the reading is of the OLD cell 1. It gets no R10 value; only cell 2 gets one. About cell 1, the record is what the abort recorded before the round, with exactly one `cellAge`.
  - NEW "the guard of R16 holds after a reading too": a position with two cells at the date gets nothing; neither does the cell with a reading.
  - CORRECTED (wrong lines only, each because his answer changed the behaviour they held):
    - The test at old L561, "FU7 (not answered, nothing built) ... the cells with no reading get no warning of their age and no value at R10", asserted the opposite of his "yes". It is replaced by the new FU7 test above, which is strictly more precise.
    - The test at old L1105, the reading typed then cleared. Its name now says FU7 is answered. Two of its assertions are corrected. `cellValues` now also expects `R10 V5 1` and `R10 V5 2`. `recordedAtR10` now expects the age lines that the screen showed, where it used to expect them empty. The list of warnings about the cleared row keeps its exact expectation (`<cleared id> cellManufactureDateMissing`); it now leaves out only the new R10 warnings, which are asserted exactly by `recordedAtR10`.
    - The `cellAgesAtAbort` test: its name follows. The part "A value about a cell: nothing" becomes two cases: a value about cell 1 gives cell 2 only; a value about cell 2 too gives nothing.
  - Three names that said "FU7 asks" for the missing-date infos now say FU17. No assertion changed in them.
  - **CHK-52.** `// CHK-52` with the sentence of REQUIREMENTS.md line 173 ("A checklist aborted before any reading is typed still records the warning for the age of a cell that the screen showed."), and `expectQuoted(chk52)` in the first R16 test, which proves it. `gate.py M7` no longer lists CHK-52. Nothing is named for FU7 itself: its sentence is not in REQUIREMENTS.md yet.
- **Faults tried** (each restored from the kept copy; the tree checked clean afterwards):
  - F1, the new guard `!read.contains(cell.id)` removed: "a cell with a reading is judged once" and the `cellAgesAtAbort` test fail.
  - F2, the old guard put back: the FU7 test, the old-cell test, the two-cells-after-a-reading test, the `cellAgesAtAbort` test and the cleared-reading test fail (5).
  - F3, the age-only filter of `warningsAtAbort` removed: 10 tests fail, the FU7 test and the CHK-52 test among them.
- **rules.md:** 2.4.1 (line 215), 2.8 (the R16 bullet: FU7 answered, what is built, what waits for FU17, the tests), R7 "The rule".

## (b) FU11: done, commits `584fb93` and `01ba8dc`

- **Source.** `docs/step-7/questions-for-arnaud.md`, line 95: "Is that what the record of an aborted checklist should say: a) yes, as today; b) the time held is recorded, with no warning for a timer that the abort stopped." His words, line 97: "b (the checklist was aborted, so we don't know if the timed check would have completed. The fact that the diver abort the checklist is a strong indication that he knows that his CCR is not safe to dive)."
- **Code:**
  - `RunTimersJoin.beforeClosing` (`lib/ui/run/run_join.dart`): it now completes with the set of steps whose running timer it saved (`Future<Set<String>>`). It returns an empty set when the run is not read or not in progress. Not one other line of it changed: the order, the saves, the cancels and `RunTimersNotSaved` are as they were.
  - `AbortDialog` and `showAbortDialog` (`lib/ui/run_closing/abort_dialog.dart`):
    - New optional `beforeAbort` (typedef `BeforeAbort = Future<Set<String>> Function()`). When given, it is called in place of `beforeClosing`.
    - The dialog keeps `_stoppedByThisDialog`: the steps that `beforeAbort` returned and the `savedStepKeys` of each `RunTimersNotSaved` it met, at any of its touches.
    - The abort is asked as `abortWithStoppedTimers(..., stoppedByAbort: those steps)` when there are some, and as the plain `abort` otherwise.
    - Every text and every alert decision of the dialog is unchanged.
  - `RunClosingMenu` (`lib/ui/run_closing/run_closing_menu.dart`): new optional `beforeAbort`, passed through.
  - `lib/ui/run/run_screen.dart`: the menu is given `beforeAbort: _join.beforeClosing`. This file is outside "YOUR FILES" (see the false sentence 2 above).
  - `RunsRepository.abortWithStoppedTimers` (new, `lib/data/repositories/runs_repository.dart`). In `DatabaseRunsRepository` it runs `abort(runId, reason:)` inside a zone that carries `(runId, steps)`; `abort` reads that zone value when it starts and passes the steps to `RunCloser.abort(stoppedByAbort:)`, on both of its paths (the reason kept, and the reason refused). The subclasses of the K21 tests that stand in place of `abort` are therefore still called.
  - The fake: `abortWithStoppedTimers` records the steps in `abortStops`, then calls `abort`. Its `calls` strings are unchanged.
  - `RunCloser.abort(..., stoppedByAbort:)` and `warningsAtAbort(..., stoppedByAbort:)` (`lib/data/repositories/run_closer.dart`): about the answers of those steps only, the warning `timedTestStopped` is dropped, at any level. Every other warning stays: a failed step, for example.
  - No schema change, no change of the hash form. A new aborted run simply has one warning row fewer.
- **What the record carries in each case** (each case is held by a test):

  | Case | Time held | Warning "stopped before its duration" |
  |---|---|---|
  | Abort confirmed from the bar while timers run (the abort stops them) | recorded | none |
  | A timer the diver stopped himself before the abort | recorded | recorded (line 92) |
  | Abort fails after the timers were stopped, then a touch again in the SAME dialog | recorded | none |
  | Abort fails after the timers were stopped, then "Back to the checklist", then a NEW dialog (THE LIMIT: nothing stored) | recorded | recorded |
  | Partial save failure (some timers saved, one not), then a later touch of the same dialog that saves the rest and aborts | recorded | none, for every step this dialog stopped |
  | Big button, "A timer is running", "Stop the timer and continue", then "Aborted / Do not dive" on the final confirmation (FU11 was not asked of the big button: the check, "Readings that would be wider than his words") | recorded | recorded |
  | A completion | recorded | recorded, as before |
  | A run in progress, also after a failed abort | as today: the run screen shows the warning (D124 (d)) | as today |

- **Tests.**
  - `test/data/repositories/abort_stopped_timers_test.dart` (new, 8 tests). On the shipped Sidewinder list:
    - R35, R37 and R46 stopped by the abort: their times held are recorded with no warning; the record view shows the times and no judgement; the hash matches before and after reopening.
    - R37 and R46 stopped by the diver and R35 by the abort: the record equals the same run aborted as before the round, minus the one R35 line. Through REQUIREMENTS.md line 92, the checks are critical and the pre-breathe a warning (FIELD-57, FIELD-58, quoted).
    - Only the warning of the time goes: R35 failed AND stopped by the abort keeps its `failedStep`.
    - No step given equals the plain abort.
    - A refused reason (half of a character) still drops the warning.
    - An abort that fails carries nothing to a later plain abort, and a retry with the steps records none.
    - A completion keeps all three warnings.
    - On the invented files of rules.md section 3: a TIMED SUB-STEP (kind `subStep` under R11, with an invented duration) records the warning when no step is given and none when it is given.
  - `test/ui/run_closing/abort_stopped_timers_screens_test.dart` (new, 8 tests).
    - Through the routes, the run screen, the menu, the dialog, the big button and the final confirmation, on the real repository: the first five rows of the table above.
    - On the fake runs repository: `beforeAbort` is called in place of `beforeClosing` and the abort is asked with its steps; with no step, the plain abort is asked; the steps are remembered across the touches of ONE dialog (a partial save failure, a failed abort, then a touch that stops nothing).
  - Not one existing test was changed for (b). The tests of K20, K21 and K21b passed untouched: `outcomes_test.dart`, `closing_partial_save_test.dart`, `run_join*_test.dart`, `complete_button_test.dart`, `abort_cancel_test.dart`, `run_seams_test.dart` (run alone, then in the whole check).
- **Faults tried** (each restored):
  - F4, the drop of `timedTestStopped` removed: 6 repository tests fail.
  - F5, every warning of a stopped step dropped (not only the time): "drops ONLY the warning of the time" fails.
  - F6, the zone value not set: 5 repository tests fail.
  - F7, the reason-refused path without the steps: the reason test fails.
  - F8, the dialog always asks the plain abort: 5 screen tests fail.
  - F9, the dialog forgets the steps between its touches: the same-dialog retry test (real) and the fake remembering test fail.
  - F10, the run screen does not pass `beforeAbort`: 3 real screen tests fail.
  - F11, the steps of `RunTimersNotSaved` not kept: the fake remembering test fails.
  - F12, `beforeClosing` returns an empty set: 3 real screen tests fail.
  - Not caught by any test: the run key of the zone value (`_stoppedByAbortOf` with `when run == runId`). It is a guard; no path gives one run's zone to another run's abort.
- **rules.md:** 2.8, a new bullet "A timer that the abort stopped" (his question and words, what is built, what is unchanged, the limit, the tests); R11 rule 6, one sentence.

## Texts and blocks of the sheet

None touched. No new text. The `Shown` lines of TX440 (`runWarningTimedTestStopped`) and TX537 (`timerStoppedEarly`) say where the text appears when that warning exists, "on History, in the record of a past checklist". That is still true; they do not claim that every stopped timer of an aborted record carries it. TX686 ("Could not be saved: the checklist is not aborted. The timers that were running are stopped, and their time is saved.") stays true.

## What a diver sees, before and after

- **FU7.** Before: a checklist aborted after typing one reading had a record with no age warning for the other cells, though the run screen showed one at "the age of the cells" row. After: the record shows, at that row, the age warning (orange at a limit, blue in the month before) for each cell with no reading, as the screen showed it; nothing for a cell he typed a reading of, beyond what that reading already gave. No "missing date" info is added there.
- **FU11.** Before: aborting from the menu while a timer ran gave a record with that step's time held and "Critical warning: The test was stopped before its duration." (or "Warning" for the pre-breathe). After: the time held is shown and that warning is not. A timer he stopped himself, or that he stopped through the big button before choosing "Aborted / Do not dive", still shows it. The run screen and the dialogs look exactly as before.

## FOR THE DEVICE TESTER

1. On a Sidewinder unit with an old cell (past its age level) and a young one: start a checklist, type the reading in air of the young cell only, abort from the menu. In History, the record shows the age warning of the old cell at the row of the ages of the cells, and nothing new for the young cell. A cell whose installation or manufacture date is missing shows no blue "date missing" info there.
2. Start the negative check timer (step R35) and the pre-breathe timer (R46), then abort from the menu while both run. In History: both rows show their time held and NO "The test was stopped before its duration".
3. Start R35, stop it yourself after a few seconds, start R46, abort from the menu while R46 runs. In History: R35 shows "Critical warning: The test was stopped before its duration."; R46 shows its time and no warning.
4. Start R35, touch the big button, choose "Stop the timer and continue", then "Aborted / Do not dive" on the final confirmation, then confirm. In History, R35 shows the critical warning (unchanged on purpose: his answer named the abort only).
5. A failed abort cannot be made on a device without a fault; the tests cover it.
6. Look at the history row and the record of each such abort: no layout change is expected.

## Decisions taken (engineering; D20)

- **D1.** A new repository method, `abortWithStoppedTimers`, rather than a new parameter on `abort`, so that the K21 tests stay untouched (see the false sentence 1). The steps reach the closing in a value of the zone of that one call, keyed by the run. `abort` reads it, so a subclass standing in place of `abort` is still called, and nothing outlives the call.
- **D2.** The dialog gets the steps from a separate optional callback, `beforeAbort`, given by the run screen through the menu, rather than from a cast of the `Future<void>` of `BeforeClosing`. The constructors of `RunClosingMenu` and `AbortDialog` gain one OPTIONAL parameter; every existing caller compiles unchanged.
- **D3.** "Stopped by the abort" means exactly the steps that `beforeClosing` saved at a touch of the same dialog, plus the `savedStepKeys` of a `RunTimersNotSaved` met by that dialog. It is NOT derived by comparing two reads: a Stop of the diver still in the write queue would otherwise be counted as the abort's and lose a warning that line 92 requires.
- **D4.** A step whose timer `beforeClosing` wrote at its full duration (it ended unseen), or above it (kept going), is in the set too. It has no such warning anyway, so nothing changes for it.
- **D5.** FU7 by cell identifier: a cell gets an R10 value only if no value of the run names that cell. The main session's choice of D118 (c) (the info of the month before a limit counts) is carried to FU7 as the brief asked.

## What I did not do

- No `REQUIREMENTS.md` sentence for FU7 or FU11 (they need his yes); nothing named for them.
- `docs/step-7/database.md` was not read for a sentence on abort warnings that may need to follow (not in my files): to check.
- The run key of the zone value has no test (see F-list).
- No device run, no build.

**Changes in files outside "YOUR FILES":** `lib/ui/run/run_screen.dart`, one argument (`beforeAbort: _join.beforeClosing`) with a two-line comment; needed by the false sentence 2. Round B does not write that file.

## Questions for Arnaud

None (FU17 already asks about the missing-date infos; nothing else of diving content came up).
