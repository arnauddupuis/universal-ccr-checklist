# Review 2 of round H (answers of 2026-12-25): the six requirements named on their tests

Reviewed: branch answers25-h-named-requirements, commits 6aa78e1..6ec6ae6 (11 commits; the correction is 27ea7ea, 74a2d5e, 5d38b75, 6ec6ae6). Read in a detached checkout of 6ec6ae6 at /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd45e430-132-8 (`git rev-parse --show-toplevel` gives that path, `--short HEAD` gives 6ec6ae6). Probes and faults were run in a copy of main (9d9fe08, by `git archive`) with the 12 test files of round H laid over it, in my scratch folder (main and round H change no file in common). The copy is deleted.

## A sentence of the brief or of the implementer's report that the code proved false (first)

None found. I checked each claim of the correction report:
- Must 1, 2 and 3 of review 1 are corrected as the report says (read in the diff 49fa2bc..6ec6ae6, and run).
- Should 1: the report says the review's point was "partly false" because `numberIn` already calls `quoted`. TRUE: test/worksheet/confirmed_readings_test.dart line 124-125, `RegExp(pattern).firstMatch(quoted(sentence))`.
- 8812 tests, 1 skipped, exit 0: my own run gives the same count (below).
- The gates list as not proven only CHK-32, CHK-47 and CHK-52 on 6ec6ae6. True (below). On main + round H, CHK-47 is proven too (round B is on main), so only CHK-32 and CHK-52 stay.

One small point on the brief, not a fault of the round: the brief quotes FIELD-60 and CHK-50 by the "text" field of docs/step-7/requirements-reading.json ("The label of a field is internal...", "The delay of the offer to redo the positive check is a setting..."). REQUIREMENTS.md says "The label is internal, for us to identify the field: the diver never sees it." (line 76) and "The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility)." (line 169). Those are the "quotes" of the json. The tests quote the REQUIREMENTS.md words, which is right.

## Verdict

MERGE. Each of the six sentences is named on tests that prove it, and each of my faults that breaks a sentence on the path the diver uses was caught by a test that names it. One fault of mine (a unit "%" taken off before the parse) is caught by no test. The code refuses that case, as my probe shows. It is listed under "Should be corrected (later)" because the FIELD-67 tests already prove the sentence's two examples and two forms more on the code as it is. A test cannot list every unit.

## The six sentences (checked on 6ec6ae6)

Each id has status "new" in docs/step-7/requirements-reading.json. Each quote is on its line of REQUIREMENTS.md:
- FIELD-60, line 76: "The label is internal, for us to identify the field: the diver never sees it."
- FIELD-67, line 78: "A number typed with something around it (a space, as in " 10.2", or a unit, as in "52 mV") is refused and a message is shown."
- FIELD-61, line 84: "On the Sidewinder, while the millivolts in air are empty, the diver can tick the steps after them and fill the millivolts later."
- FIELD-63, line 92: "When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held."
- LIN-24, line 121: "The other values that the application computes, for example the "/ .21" column of the worksheet, are shown the same way: 2 decimals, cut."
- CHK-50, line 169: "The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility)."

No reading is wider than his words. None of the six touches the list "Readings that would be wider than his words" of docs/step-7/reviews/answers-2026-12-25/check-of-the-readings.md (lines 172 to 187). FIELD-67 is claimed only for the fields of a run (a field of a value and a millivolt field of the worksheet). LIN-24 is claimed only for the parts of the worksheets that the application computes. FIELD-61 is claimed only for the Sidewinder millivolts in air.

## tools/check.sh

- `git status --short` before: empty (clean worktree, then `git checkout --detach 6ec6ae6`). No other check ran in this worktree. The one running on the machine was in review-m4w2-d (`/proc/<pid>/cwd`).
- Command: `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh > <scratch>/check.log 2>&1; echo exit $? >> <scratch>/check.log`. It ran once, first, in the background. No file of the worktree was changed while it ran.
- Unit and widget tests: `08:00 +8812 ~1: All tests passed!` (8812 passed, 1 skipped).
- Integration tests on Linux: `03:00 +10: All tests passed!`, then `PASS`, then `exit 0`.
- No "TimeoutException" in the log: sub_steps_test.dart did not hang, so no rerun.
- `git status --short` after: empty.
- Gates on 6ec6ae6 (`python3 -I -B tools/gate.py <M>`):
  - M5 (exit 1): "M5 FIELD-60: 2 test file(s): test/history/history_real_test.dart, test/ui/run/run_no_field_label_test.dart"; "M5 FIELD-67: 1 test file(s): test/ui/run/run_fields_test.dart"; "M5 FIELD-61: 2 test file(s): test/data/repositories/r6_millivolts_in_air_later_test.dart, test/ui/run/millivolts_in_air_later_real_test.dart"; "M5 CHK-32: NOT PROVEN"; "M5: 30 requirements, 1 not proven".
  - M6 (exit 0): "M6 FIELD-63: 3 test file(s): test/timers/keep_going_test.dart, test/ui/run/parts/timed_step_part_test.dart, test/ui/run/run_join_test.dart"; "M6 LIN-24: 2 test file(s): test/ui/run/parts/worksheet_part_test.dart, test/worksheet/confirmed_readings_test.dart"; "M6: 13 requirements, 0 not proven".
  - M7 (exit 1): "M7 CHK-50: 2 test file(s): test/data/repositories/runs_repository_redo_setting_test.dart, test/ui/settings/settings_phone_sections_test.dart"; "M7 CHK-47: NOT PROVEN"; "M7 CHK-52: NOT PROVEN"; "M7: 37 requirements, 2 not proven".
- In the copy of main + round H: the 12 test files of the round pass (247 tests, `All tests passed!`). Gates: "M5: 30 requirements, 1 not proven" (CHK-32); "M6: 13 requirements, 0 not proven"; "M7: 37 requirements, 1 not proven" (CHK-52). The whole check was NOT run on the merged tree.

## Scope (checked)

- `git diff --stat 6aa78e1 6ec6ae6`: 12 files, all under test/. lib/, lib/l10n/, docs/content/, REQUIREMENTS.md, the ARB files and the views are not changed. No "Arnaud:" or "History:" line is touched, no block, no tie test and no draft-mark test.
- None of the forbidden files is touched: r16_abort_age_test.dart, closing_record_test.dart, test/ui/run_closing/**, test/completion/**, the tests of the date of a run, test/support/fake_runs_repository.dart.
- I read each hunk of the correction (49fa2bc..6ec6ae6). No assertion is removed or weakened:
  - The FIELD-61 filter is wider: optional steps are added, plus one new assertion.
  - The FIELD-67 loop has two more inputs.
  - FIELD-63 has six new tests.
  - LIN-24 gains `quoted(lin24)` twice.
  - The CHK-50 quote check reads the whole file instead of line 169. It needs the same words, at any line. That loosens where the sentence must be, not what it says, and review 1 asked for it.
- No file of main since 6aa78e1 is a file of round H (`git diff --name-only` of both, compared). Main changed test/ui/run/real_sidewinder_reads.dart and test/support/fake_runs_repository.dart, which the FIELD-60 and FIELD-61 tests use. The round's tests still pass on the copy of main + H.

## Must be corrected before the merge

None.

## Should be corrected (later)

1. FIELD-67, a unit that the tests do not type: test/ui/run/run_fields_test.dart lines 181 to 186 type " 10.2", "52 mV", "10.2 " and "52mV". My fault F5 takes a trailing "%" off before the parse in lib/ui/run/run_fields.dart `_parse`, so "21 %" is accepted in a percent field. No test of the suite catches it: test/ui/run passes 591 of 591, and no test of test/ or integration_test types a "%" (grep of `enterText(` with "%"). The code as it is refuses "21 %" and "21%" (probe 4). What to do: add ("21 %", the unit of a percent field) and ("21%") to that loop. The field fixture.V8 is the percent field.
2. FIELD-67, the field of hours and minutes (row R22, value V15): lib/ui/run/run_duration_field.dart line 329 has `FilteringTextInputFormatter.digitsOnly`. A space or a unit typed or pasted there is dropped with no message, and the rest is kept. The FIELD-67 tests claim only the field of a value and the millivolt field. I do not read line 78 as covering the hours and minutes field: the question U3 (docs/step-7/questions-for-arnaud.md line 179) named " 10.2" and "52 mV". This is for the main session to judge (decision D20): either say in the FIELD-67 test that the field of hours and minutes is outside it, or make that field refuse with a message.
3. FIELD-60, the sheet of the other answers of a row: this is Should 3 of review 1 and is still not taken. lib/ui/run/run_rows.dart `_otherAnswers` is not opened by run_no_field_label_test.dart.
4. Should 4 and Should 5 of review 1 still stand as written: the unit screens show "Option without a name (<key>)", and closing_texts.dart lines 173 and 194 fall back to a step key. Both are in lib/, outside this round.
5. The whole check was not run on main + round H. Run tools/check.sh once on the merge before the next package. I ran the 12 files of the round and the gates on that tree.

## My probes, case by case (each in the copy of main + round H, then deleted)

1. FIELD-63 on the REAL database (a new file next to runs_repository_test.dart, RunsFixture), for R35, R37 and R46:
   - Steps: start the timer at an INVENTED t0. Settle it at t0 + duration + 3 h, which writes the duration. Choose keep going on the record read back. Stop 2 minutes later and save.
   - The record read back holds held = the whole time since t0.
   - judgeRun on the snapshot gives no warning on that step.
   - After that, stopTimer and stepTimersAtClosing (5 h later, no choice held) change nothing.
   - R35 is not offered keep going (chooseKeepGoing is null), as the run screen tests expect.
   - PASSES, 3 of 3.
2. FIELD-63 on the screen, the part NEVER woke while away (a copy of timed_step_part_test.dart with tests added):
   - R37 is started, the application goes to the background, and the clock moves on by the duration + 30 h with no pump of that time, so no timer of the part fires.
   - Back in front, the end is written at the duration and "keep going" is offered.
   - Keep going, then a stop 2 minutes later: the time saved is the whole time since the start.
   - PASSES. The round's tests pump the absence, so the part wakes while away. This probe covers the phone that slept.
3. FIELD-63 after keep going, the application left again (R46): keep going is chosen after a 3 h absence. The application goes to the background again for 2 h, comes back, and a stop saves the whole time since the start. PASSES.
4. FIELD-67, more forms in the field of a value and the millivolt field (a copy of run_fields_test.dart): "mV 52", "13 mv", "21 %" and "21%". Each is refused, kept as typed, and the message is shown once the field is left. PASSES, 4 of 4.

## My faults and what caught each

Each fault went into a lib/ file of the copy. The file was saved first and copied back after the run. `cmp` against the saved copies shows all seven files restored. My worktree was never changed: `git status --short` was empty at the end.

- F1 (FIELD-63, the tap): lib/ui/run/parts/timed_step_part.dart `_keepGoing`. A touch on "keep going" is ignored when now is more than duration + 1 h after the start. CAUGHT by the 6 new FIELD-63 tests (4 in timed_step_part_test.dart, 2 in run_join_test.dart). keep_going_test.dart passes, as expected, since it is the model.
- F2 (FIELD-63, the closing): lib/ui/run/run_join.dart `beforeClosing`. A keep-going choice made on a start more than 1 h ago is dropped from `keptGoing:`. CAUGHT by the 2 FIELD-63 tests of run_join_test.dart only. test/timers, timed_step_part_test, run_join_on_data_test and test/ui/run_closing pass.
- F3 (FIELD-63, the model): lib/rules/timer_model.dart `stopTimer`, case TimerKeepingGoing. The time held is capped at duration + 1 h. CAUGHT by the FIELD-63 test of keep_going_test.dart and by the FIELD-63 tests of timed_step_part_test.dart.
- F4 (FIELD-61, the screen): lib/ui/run/run_rows.dart `_touchBox`. No tick on a step that comes after a row with a valueMissing blocker. CAUGHT by millivolts_in_air_later_real_test.dart in the state "R11 ticked" (`Expected: ['saveStepState(41, sidewinder.R13, passed)'] Actual: []`). The state "nothing ticked" passes, because there the blockers are stepNotAnswered and my fault does not act.
- F5 (FIELD-67): lib/ui/run/run_fields.dart `_parse`. A trailing "%" is cut off before the parse. NOT CAUGHT: test/ui/run passes 591 of 591. See Should 1.
- F6 (CHK-50): lib/ui/settings/settings_screen.dart. The largest whole hour is left out of the list of the delay. CAUGHT by the CHK-50 test of settings_phone_sections_test.dart and by its R18 list test. (A first form of the fault, `take(length - 1)`, threw on an empty list and failed 17 unrelated tests. It was replaced and not counted.)
- F7 (FIELD-60, the record): lib/ui/run/run_rows.dart. The row key is added to the label of the read-only box, which is what a screen reader says on a record. CAUGHT by the FIELD-60 test of history_real_test.dart, through the screen reader texts.
- F8 (LIN-24): lib/rules/worksheet_table.dart `_shown`. A computed value is rounded half up instead of cut. CAUGHT by the LIN-24 test of worksheet_part_test.dart and the LIN-24 table test of confirmed_readings_test.dart.

I also re-ran fault D of review 1 in the form of F1 and F2 above. Both are now caught. The implementer's faults for FIELD-61 (optional steps) and FIELD-67 ("10.2 ", "52mV") match what the new tests assert. I read them but did not run them again.

## FOR THE DEVICE TESTER

The application is unchanged by this round. If a device run passes by these points:
- FIELD-63:
  - Start the timer of R37 (or R46) on the Sidewinder.
  - Lock the phone or leave the application for well over an hour past the end.
  - Come back and choose "Keep going", then stop.
  - The time held must be the whole time since the start. Probe 2 covers the phone that slept in the widget tests, but only a device shows the real lifecycle.
- FIELD-67: on the phone's own keyboard, type "21 %" in a percent field, and "52mV" in a millivolt field. Each must stay as typed, and the message must show once the field is left. Then type a space in the hours field of R22: today it is dropped with no message (Should 2).
- FIELD-61: with the millivolts in air empty, tick the optional steps after R11 (R15, R16, R17, R22, R23, R46).

## What I did not review

- No device run, no Android build.
- tools/check.sh was not run on main + round H (only the 12 test files of the round and the gates).
- I ran no full suite with any fault planted. I ran the test files named above with each fault, and test/ui/run with F5.

## Questions for Arnaud

None.
