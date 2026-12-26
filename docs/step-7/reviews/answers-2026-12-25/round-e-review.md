# Round E of his answers of 2026-12-25 (FU7, FU11): review 1

Reviewed: branch `answers25-e-abort-record`, commits `6aa78e1..01ba8dc` (5176682, 584fb93, 01ba8dc), in a detached checkout of `01ba8dc` in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd45e430-132-6` (its top level and its HEAD, 01ba8dc, checked).

## Sentences that the code proved false

1. **Implementer report, (b) Tests:** "`test/ui/run_closing/abort_stopped_timers_screens_test.dart` ... Through the routes ... on the real repository: the first five rows of the table above." False. The five tests on the real repository cover rows 1, 2, 3, 4 and **6** (the big button). Row 5 (a partial save failure, then a later touch of the same dialog) is held only on the FAKE runs repository (the third test of the group "what the dialog asks of the repository"). The behaviour is right (my fault F2 and the fake test hold it). Only the sentence is wrong.
2. **The brief, (b):** "lib/ui/run/run_join.dart, beforeClosing" is what the dialog calls. The implementer already said why this is not workable as written: the dialog gets a `Future<void>` closure from `RunClosingMenu`. So `lib/ui/run/run_screen.dart`, which is outside "YOUR FILES", gained one argument (`beforeAbort: _join.beforeClosing`, line 826). I checked that `_beforeClosing` (line 856) is exactly `_join.beforeClosing()`. Calling `beforeAbort` in its place therefore skips nothing.
3. **The map, FU11, "Build":** "`abort` takes them". The implementer proved it false: two K21 test classes override `abort(int, {String? reason})`, `test/completion/outcomes_test.dart` L186 and `test/ui/run_closing/closing_partial_save_test.dart` L96. I confirmed both are untouched. The new method `abortWithStoppedTimers` goes through `abort` in a zone, so those overrides are still called.

No other sentence of the brief, the check of the readings or the implementer report was found false.

## Verdict: merge

Nothing of the "do not merge yet" list was found. The age warnings for cells with no reading are right in every case I probed (one, two and three readings, each limit, a cleared reading of an old cell). The infos of a missing date are not added. A cell with a reading is judged once and exactly as before. The hash verifies after reopening. A timer the diver stopped himself keeps its warning, also when he touches Stop just before he aborts. A completion is unchanged, and so is the big button. No test of K20, K21 or K21b was edited. No text or block of the sheet changed.

## tools/check.sh

- Run once, first, in my worktree on 01ba8dc (`TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh`), in the background, with no file changed while it ran. **exit 0.**
- Unit and widget tests: `08:35 +8792 ~1: All tests passed!` (8792 tests, the same count as the implementer gives). Integration on Linux: `02:55 +10: All tests passed!`, then `PASS`.
- The last lines of the log: `02:55 +10: .../integration_test/timer_background_test.dart: (tearDownAll)`, `02:55 +10: All tests passed!`, `PASS`, `exit 0`.
- The known hang of `sub_steps_test.dart` did not occur, and no rerun was needed.
- The short status of the tree (`status --short`) before: empty. After the check: empty. At the end, with my probes deleted and every fault reverted: empty.
- Other checks I ran:
  - `python3 -I tools/gate.py M7`: `M7 CHK-52: 1 test file(s): test/data/repositories/r16_abort_age_test.dart`; `M7: 37 requirements, 2 not proven` (CHK-47, which is round B, and CHK-50, which is round H: neither belongs to this round).
  - CHK-52 quotes REQUIREMENTS.md line 173 character for character, and the first R16 test proves it: aborted before any reading, the screen age warnings are recorded at R10, field by field, with the hash checked after reopening.
  - `python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`: infos only.
  - `docs/content`, `lib/l10n` and `input_data` are untouched by the round (an empty diff stat against 6aa78e1).

## Must be corrected before the merge

None.

## Should be corrected (later)

- **S1. No repository-level test of a cleared reading of a WARNED cell.**
  - The test of a reading typed then cleared (`r16_abort_age_test.dart`, the last test) clears the reading of the YOUNG cell 3. Cell 3 has no age warning, so it would get no R10 value even if a cleared reading stopped counting as a reading.
  - My fault F3 counted only the values that hold a number as readings. Only the unit test of `cellAgesAtAbort` caught it, not one test on the real database.
  - Under F3, a cleared reading of the OLD cell 1 would move its age warning to R10. The info of its missing manufacture date would then be dropped by the age-only filter.
  - To do: add my probe T7 (below) to `r16_abort_age_test.dart`. Type a reading of cell 1, clear it, abort. Expect the cell values `R11 C1 1 null null` and `R10 V5 2 null null`, and everything but R10 equal to `_abortAsBeforeR16`.
- **S2. The run key of the zone value has no test** (`database_runs_repository.dart` L664-669, `when run == runId`). The implementer says so himself; my F6 confirms that no test fails without it. It is a guard: no path today gives the zone of one run to the abort of another. To do: a test whose subclass of `DatabaseRunsRepository` aborts a second run from inside `abort` of the first, called through `abortWithStoppedTimers`; the second run keeps its warning.
- **S3. `docs/step-7/database.md` line 163 is no longer exact.** It says of an abort: "its warnings are recorded as for a completion". Since R16 that was already not exact, and since FU11 it is less so (a timer the abort stopped has no warning). To do: one sentence that points to rules.md 2.8 ("An abort before any reading", "A timer that the abort stopped"). The implementer did not read database.md (his "What I did not do").
- **S4. rules.md 2.8, "The limit", names only one way out of the dialog.** It says "once the diver leaves that dialog ("Back to the checklist")". The same holds when the dialog is gone for any other reason, for example when the application is killed. To do: "once that dialog is gone (Back to the checklist, or the application closed)". The code is right: the set lives in the state of the dialog.
- **S5. Merge with round B.** Both branches change `test/support/fake_runs_repository.dart`. Round E adds one method after `abort` (L508-525) and changes nothing else. `run_screen.dart` (one argument) is not in the list of round B. Merge B first, then E, as D131 (d) says, and rerun the whole check on the merged tree.
- **S6. The implementer report** (sentence 1 above): the five real screen tests are rows 1 to 4 and 6. Row 5 is on the fake only.

## The readings (D117 (a)) checked against the list "Readings that would be wider than his words"

- **FU7: "adding the missing-date infos".** Not done. `warningsAtAbort` keeps only `ageCauses` about the R10 values. My probe T6 covers a cell with no installation date and no reading: no R10 value, and no `cellInstallationDateMissing` anywhere in the record. My probe T1 shows the infos of a missing manufacture date of cells 1 and 2 absent at R10.
- **FU7: "deciding the month-before info as his".** Not done. rules.md 2.8 and R7 say it is the main session's reading of D118 (c), carried to FU7, which he can overrule.
- **FU11: "extending no warning to timers stopped by the big button".** Not done. The real screen test "FU11 was asked of the abort only" holds it, and so does my fault F4.
- **FU11: "or by a failed abort".**
  - The check (FU11, 4, second bullet) defines this case as "an abort whose save FAILED, after which the checklist goes on". As built, once the diver leaves the dialog and the checklist goes on, a later abort records the warning (real screen test "THE LIMIT"). This matches the check.
  - The one case with no warning after a failed attempt is the same dialog touched again. The checklist never goes back to being in progress for the diver, and the confirmation that stopped the timer is the one that aborts. The brief asked for exactly this ("the dialog can remember the stopped steps across its own touches only").
  - I read it as within "a timer that the abort stopped", not wider. The main session may want to name this case to Arnaud when FU11 becomes a sentence for REQUIREMENTS.md.
- No sentence was written into REQUIREMENTS.md for FU7 or FU11. Nothing is named for them. Right: they wait for his yes.

## My probes, case by case (all on the real database, shipped Sidewinder files; deleted at the end)

FU7, through `DatabaseRunsRepository.abort`, with the fixtures of `r16_abort_age_test.dart` (`_threeAges`: cell 1 installed in 2000, cell 2 in its month before a limit, cell 3 young, no manufacture dates). Each probe compares with what the run screen shows at R10:

- **T1, all but one** (readings of cells 2 and 3): only `R10 V5 1`. Recorded `1 warning cellAge cell-types.LV1 ... 12 months`, equal to the screen. Everything but R10 equals the abort as before the round. Cell 2 (with a reading) has its `cellAgeNearing` exactly once. The hash matches before and after reopening. **Passed.**
- **T2, all three read:** no R10 value. The whole record equals `_abortAsBeforeR16`. The hash matches. **Passed.**
- **T3, the limit from the manufacture date** (cell 1 installed young, manufactured in 2000; cells 2 and 3 young with young manufacture dates; reading of cell 3): only `R10 V5 1`, recorded `1 warning cellAge cell-types.LV2 high 18 months`, equal to the screen, after reopening, with the hash matching. **Passed.**
- **T4, exactly on the first day of `cellAge`, and in the month before** (`_installedFor` on both causes; reading of cell 3): recorded `1 warning cellAge LV1` and `2 info cellAgeNearing LV1`, equal to the screen. The hash matches. **Passed.**
- **T5, a reading of cell 1 in ANOTHER column of the worksheet** (C3 only, no C1): cell 1 counts as read and gets no R10 value; cell 2 gets one. Exactly one `cellAge` in the record (cell 1, through its C3 value). The hash matches. **Passed.**
- **T6, cell 1 with no installation date, cell 2 old, reading of cell 3:** the screen shows the missing-date info at R10; the record has only `R10 V5 2` with the age of cell 2, and no `cellInstallationDateMissing` at all. The hash matches. **Passed.**
- **T7, a reading of the OLD cell 1 typed then cleared:** the values are `R11 C1 1 null null` and `R10 V5 2 null null`. About cell 1, at R11: `warning cellAge LV1` and `info cellManufactureDateMissing GR7`, once each, equal to the abort as before the round; cell 2 at R10 has `info cellAgeNearing`. The hash matches. **Passed** (see S1: no test of the round holds this case).

FU11, through the screens (`RunRoutes.openRun`, the menu, the dialog) on the real repository, built on the helpers of `abort_stopped_timers_screens_test.dart`:

- **U1, the race of decision D3:** R35 runs. The diver touches "Stop" (`timerStop`), and with ONE frame only, opens the menu, "Abort" and confirms. The record holds the time held of R35 AND its warning: the diver stopped it, not the abort. `beforeClosing` drains the queue of writes first, so the Stop lands before the read. **Passed.**
- **U2:** R37 running and R46 stopped by the diver, then the abort from the menu: only R46 has `timedTestStopped`. The hash matches. **Passed.**

## My faults, and what caught each (each reverted; the tree empty at the end)

- **F1.** `run_closer.dart` `warningsAtAbort`: the warning of the time dropped for EVERY step as soon as one step is given (`stoppedAnswers.isNotEmpty` in place of `stoppedAnswers.contains(w.answerId)`).
  - Caught by `abort_stopped_timers_test.dart` "A timer that THE DIVER stopped himself ... keeps its warning".
  - And by `abort_stopped_timers_screens_test.dart` "A timer that THE DIVER stopped himself before the abort (R46) keeps its warning". **Caught (2).**
- **F2.** `run_join.dart` `beforeClosing`: returns every timer of the view (`view.stepTimers`), not only those it saved: a timer the diver stopped would count as stopped by the abort.
  - Caught by the screen tests "THE DIVER stopped himself" and "THE LIMIT", and by my U1 and U2. **Caught (4).**
- **F3.** `run_closer.dart` `cellAgesAtAbort` L357: only a value WITH a number makes a cell read (a cleared reading no longer counts).
  - Caught only by the unit test "cellAgesAtAbort gives nothing about a cell that a value of the run is about", and by my T7.
  - NOT caught by the cleared-reading test of the round (see S1). **Caught (1 + probe).**
- **F4.** `abort_dialog.dart`: from the final confirmation (no `beforeClosing`), every step with a timer was given as stopped by the abort (the big button read as an abort).
  - Caught by the screen test "FU11 was asked of the abort only: the BIG BUTTON ...". `abort_cancel_test.dart` and `test/completion/outcomes_test.dart` stayed green. **Caught (1).**
- **F5.** `run_closer.dart` L118, the COMPLETION: its warnings taken through `warningsAtAbort` with every step given (the warning of the time dropped at a completion).
  - Caught by `abort_stopped_timers_test.dart` "a COMPLETION keeps every warning", `closing_record_test.dart` (FIELD-04, every recorded row) and `run_closer_test.dart`. **Caught (3).**
- **F6.** `database_runs_repository.dart` `_stoppedByAbortOf`: the run key ignored (`when true`). The two files of FU11 stay green. **Not caught**, as the implementer said (S2).

## FOR THE DEVICE TESTER

The implementer's six points are right; keep them. Add:

1. **The race of U1 on a real phone:** start the negative check (R35), touch "Stop" after a few seconds, then AT ONCE open the menu of the bar, "Abort" and confirm. In History, R35 shows its time held AND "Critical warning: The test was stopped before its duration." (the diver stopped it).
2. **The history list and the head of the record** of an abort whose only warnings were timers that the abort stopped: no critical mark is left (there is no warning row any more). Look that it reads naturally: "aborted", and no "critical warning" marker.
3. **The record of an abort after ONE reading** (the implementer's point 1): also look at the row of the readings (R11). The cell with the reading shows its age once, where it showed it before this round, and nothing is drawn twice.

## What I did not review

- No device run (not in my brief). The French and the other translations: no text changed.
- `docs/step-7/database.md` was read only around line 163.
- The invented sub-step test (`abort_stopped_timers_test.dart` L372) was read but not probed; no shipped list has a timed sub-step. On the real path, `RunView.stepTimers` (run_view.dart L334) takes every row with a timer, sub-steps included, keyed by `row.key`, the same key as its answer.

## Questions for Arnaud

None. FU17 (the missing-date infos in the record of an abort) is already asked.
