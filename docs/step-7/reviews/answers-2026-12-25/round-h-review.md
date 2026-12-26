# Review 1 of round H (answers of 2026-12-25): the six requirements named on their tests

Reviewed: branch answers25-h-named-requirements, commits 6aa78e1..49fa2bc (7 commits), read in a detached checkout of 49fa2bc at /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd45e430-132-5 (git rev-parse --show-toplevel gives that path; --short HEAD gives 49fa2bc).

## A sentence of the implementer's report that the code proved false (first)

1. Report, "A sentence of the brief...": "each fails when the behaviour is broken in lib/ (the faults below)". FALSE for FIELD-63. The only test that names FIELD-63 (test/timers/keep_going_test.dart, the R15 test, line 248) calls the pure functions of lib/rules/timer_model.dart. My fault D (below) makes the RUN SCREEN stop offering "keep going" when the diver comes back more than one hour after the end. That breaks the sentence of line 92 on the screen the diver uses. NO test fails: not the FIELD-63 test, not one of test/timers, test/ui/run, test/ui/run_closing, test/history, test/rules, test/ui/screen_cases, nor the "keep going" cases of test/ui/screens_test.dart.
2. Report, FIELD-61: the screen test proves that "each mandatory step after them can be ticked". The sentence of line 84 says "the diver can tick the steps after them", with no "mandatory". The shipped Sidewinder has optional steps after R11: sidewinder.R15, R16, R17, R22, R23 and R46 (assets/checklists/sidewinder.json). Neither test that names FIELD-61 ticks one of them. My fault A (below) blocks them and both FIELD-61 tests still pass.

The code itself does what the six sentences say in every case I probed. Nothing here is a defect of lib/. The two points above are tests that prove less than the sentence they name.

## Verdict

DO NOT MERGE YET. Two requirements (FIELD-63 and FIELD-61) are named on tests that do not prove the whole of their sentence: the brief lists that as a reason not to merge. A third one (FIELD-67) is a smaller case of the same kind. Each correction only adds to tests. No lib/ change is needed.

## The six sentences, checked

Each id is in docs/step-7/requirements-reading.json with status "new"; its quote is on its line of REQUIREMENTS.md (read on 49fa2bc):

- FIELD-60, line 76: "- a **label** to identify it, The label is internal, for us to identify the field: the diver never sees it."
- FIELD-67, line 78: "A number typed with something around it (a space, as in " 10.2", or a unit, as in "52 mV") is refused and a message is shown."
- FIELD-61, line 84: "On the Sidewinder, while the millivolts in air are empty, the diver can tick the steps after them and fill the millivolts later."
- FIELD-63, line 92: "When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held."
- LIN-24, line 121: "The other values that the application computes, for example the "/ .21" column of the worksheet, are shown the same way: 2 decimals, cut."
- CHK-50, line 169: "The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility)."

The readings are not wider than his words. FIELD-60 is read as "the identifier of a field in the checklist file", which is the narrowest reading of F6 in docs/step-7/reviews/answers-2026-12-23/map-sheets-and-requirements-sentences.md ("The internal name already exists: the permanent identifier"). FIELD-61 stays on the Sidewinder millivolts in air (check-of-the-readings of 2026-12-23, R6). FIELD-67 claims only the fields of a run. LIN-24 claims only the computed parts of the worksheets. None of these touches the list "Readings that would be wider than his words" of docs/step-7/reviews/answers-2026-12-25/check-of-the-readings.md (lines 172 to 187).

## tools/check.sh

- `git status --short` before: empty (the worktree was clean, then `git checkout --detach 49fa2bc`).
- Command: `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh > <scratch>/check.log 2>&1; echo exit $? >> <scratch>/check.log`, run once, first, with no other check running in this worktree.
- Unit and widget tests: `10:29 +8804 ~1: All tests passed!` (8804 passed, 1 skipped, the same count as the implementer's last run).
- Integration tests on Linux: `02:53 +10: All tests passed!`, then `PASS`, then `exit 0`.
- sub_steps_test.dart did not hang. No rerun.
- `git status --short` after: empty.
- Gates on 49fa2bc (`python3 -I tools/gate.py M5`, `M6`, `M7`, lines of the six and the totals):
  - M5 FIELD-60: 2 test file(s): test/history/history_real_test.dart, test/ui/run/run_no_field_label_test.dart
  - M5 FIELD-67: 1 test file(s): test/ui/run/run_fields_test.dart
  - M5 FIELD-61: 2 test file(s): test/data/repositories/r6_millivolts_in_air_later_test.dart, test/ui/run/millivolts_in_air_later_real_test.dart
  - M5 CHK-32: NOT PROVEN. "M5: 30 requirements, 1 not proven"
  - M6 FIELD-63: 1 test file(s): test/timers/keep_going_test.dart
  - M6 LIN-24: 2 test file(s): test/ui/run/parts/worksheet_part_test.dart, test/worksheet/confirmed_readings_test.dart
  - "M6: 13 requirements, 0 not proven"
  - M7 CHK-50: 2 test file(s): test/data/repositories/runs_repository_redo_setting_test.dart, test/ui/settings/settings_phone_sections_test.dart
  - M7 CHK-47: NOT PROVEN; M7 CHK-52: NOT PROVEN. "M7: 37 requirements, 2 not proven"
  - So the gates list as not proven only CHK-32, CHK-47 and CHK-52, which are not this round's. The gate script only counts names. The findings below are about what the named tests prove.

## Scope of the diff (checked)

- `git diff --stat 6aa78e1..49fa2bc`: 10 files, all under test/. Nothing changed in lib/, lib/l10n/, docs/content/, REQUIREMENTS.md, the ARB files, the views or the kept database files.
- None of the forbidden files is touched: test/data/repositories/r16_abort_age_test.dart, closing_record_test.dart, test/ui/run_closing/**, test/completion/**, the tests of the run date, test/support/fake_runs_repository.dart.
- No "Arnaud:" or "History:" line is touched, and no block of app-texts.md. The tie test and the draft-mark test are untouched.
- Existing tests: five are renamed so that they name the requirement, and they gain a quote check (keep_going_test, worksheet_part_test, confirmed_readings_test, runs_repository_redo_setting_test, r6_millivolts_in_air_later_test). worksheet_part_test also gains one assertion. No assertion is removed or weakened: I read each hunk.

## Must be corrected before the merge

1. FIELD-63: no test at the level of the screen proves the sentence. The test is test/timers/keep_going_test.dart line 248, "FIELD-63 ...; R15, FIELD-45". It calls startTimer, settleTimer, chooseKeepGoing, stopTimer and stepTimersAtClosing only, with no screen and no repository. The run screen has its own decision whether to offer "keep going" (lib/ui/run/parts/timed_step_part.dart lines 766 to 771: `final choice = recorded && !_writing ? chooseKeepGoing(...) : null;`). A fault there that hides "keep going" after a long absence is caught by no test (fault D).
   What to do: in test/ui/run/parts/timed_step_part_test.dart, add a test of a shipped row that offers keep going (R37 and R46, the same `offered` set). Start the timer, then bring the screen back at start + duration + a long INVENTED absence (the 3 h fixture of keep_going_test), so that the end is written while away. The test checks that "keep going" (Key('timerKeepGoing')) is shown and can be touched. It then stops the timer a little later and checks that the time held that is saved (the saveTimer call of the fake) is the whole time since the start. A second case closes the run without a stop: the closing records the same time (run_join, `beforeClosing`). Name FIELD-63 on that test and quote line 92. Fault D must make it fail.
2. FIELD-61: both named tests tick only the MANDATORY steps after R11. The sentence says "the steps after them". The repository test is test/data/repositories/r6_millivolts_in_air_later_test.dart lines 108 to 112 (`if (r.step?.tick == const Known(Tick.mandatory)) r.key`). The screen test is test/ui/run/millivolts_in_air_later_real_test.dart lines 113 to 117, the same filter. The shipped list has six optional steps after R11 (R15, R16, R17, R22, R23, R46).
   What to do: in both files, take every step after R11 (`r.step != null`), the optional ones included. My probes (below) show that both tests then pass on the code as it is: the repository keeps the optional ticks, the completion still ends once their values are filled, and the screen sends each tick. Fault A must make the screen test fail.
3. FIELD-67 (small): test/ui/run/run_fields_test.dart lines 178 to 205 types only the two examples, " 10.2" and "52 mV". "Something around it" also covers a space AFTER the number and a unit with no space. Fault B (a space after the number accepted) is not caught by the FIELD-67 test. It is caught by run_fields_cut_decimals_test.dart ("10.2399 "), which cites W27 but does not name FIELD-67.
   What to do: add "10.2 " and "52mV" to the list of that loop (the probe shows they pass), or name FIELD-67 on the cut-decimals test with the quote. Keep the two examples of the sentence.

## Should be corrected (later)

1. LIN-24, test/worksheet/confirmed_readings_test.dart: the constant `lin24` (line 93) is never checked against REQUIREMENTS.md. The renamed F19 test (line 923) and the new test (line 958) do not call `quoted(lin24)`, while `quoted(lin19)` is called at line 928. The new test reads its decimals and its rounding from that unchecked text (`numberIn(lin24, ...)`), so a later change of line 121 would not be seen there. worksheet_part_test.dart does check it (`quoteOf`). Add `quoted(lin24);` at the start of both tests.
2. CHK-50, test/ui/settings/settings_phone_sections_test.dart line 84: `_chk50Quoted` reads `readAsLinesSync()[168]`, a fixed line number. Any line added above line 169 breaks the test loudly, but for a reason that has nothing to do with CHK-50. Use the project's helper (`expectQuoted`, as runs_repository_redo_setting_test.dart does).
3. FIELD-60: the named tests cover the run list in its four states and five languages, the final confirmation, and the completed and aborted records. They do not open the sheet of the other answers of a row (lib/ui/run/run_rows.dart, `_otherAnswers`). Fault G (a row key in the title of that sheet) is caught only by accident, by test/ui/run/sub_steps_test.dart, which compares the title. Open that sheet for each row in run_no_field_label_test.dart. My probe over every case of test/ui/screen_cases/all_cases.dart found no identifier of a FIELD on any screen, so the check is cheap to make general.
4. FIELD-60, outside the sentence, for the main session to judge: on the unit screens, a hardware option with no name is shown as "Option without a name (fixture.O3)" (lib/ui/units/units_parts.dart line 483, `texts.unitOptionNameUnknown(key)`). A hardware option of a model is not a field, so this is not a breach of line 76. My probe saw it on 8 screen cases (fixtures only). It is listed here because it is the one place where an internal identifier reaches the screen.
5. FIELD-60, the implementer's own note, confirmed by reading: lib/ui/run_closing/closing_texts.dart line 194 (`row == null ? blocker.stepKey : ...`) and line 173 (`WaitsFor(blocker.stepKey)`) would show a step key if a blocker named a row that is not in the view. That cannot happen while the view keeps its contract. It belongs to lib/, which this round may not change.

## My probes, case by case

Each probe was written in my worktree, run with `timeout 600 flutter test <file>`, and then deleted. None was kept.

1. FIELD-61, repository (a copy of r6_millivolts_in_air_later_test.dart, the "after" list widened to every step after R11, with no `mandatory` filter). The real Sidewinder list on a real database. While C1 at R11 is empty, every step after R11, the six optional ones included, is ticked: each save is Saved and each is kept as passed. The completion is refused for the millivolts in air alone, they are filled, and the run completes. PASSES.
2. FIELD-61, screen (a copy of millivolts_in_air_later_real_test.dart, only the optional steps after R11), in both states (nothing ticked, R11 ticked). A touch on the box of each optional step after R11 sends `saveStepState(41, <key>, passed)`. PASSES. So the code does what the whole sentence says, and the named tests only lack these cases.
3. FIELD-67 (a copy of run_fields_test.dart, the loop of the two examples replaced). In a percent field of a value and in a millivolt field of the worksheet, I typed "10.2 ", "52mV", " 10.234" (a space plus more decimals than the field takes: the silent cut of FU9 must not apply), "10.234 mV", "1 0.2", a tab before "10.2", "mV 52", and "10.2" followed by a no-break space. Each is refused: the text is kept as typed, no number is saved, and the message is shown once the field is left. PASSES (8 of 8).
4. FIELD-60 over every screen (a new probe). I opened each case of allScreenCases (126) with semantics on, then looked at every drawn text and every label, value, hint and tooltip of the semantics for the form of an identifier (`identifierForm` of the round). 118 cases pass. The 8 that fail show only "Option without a name (fixture.O3)", a hardware option of an INVENTED fixture unit, not a field (Should 4).

## My faults and what caught each

Before each fault I copied the lib/ file to my scratch folder. I put the copy back after the tests, and `git status --short` was empty after each fault.

- Fault A (FIELD-61), lib/ui/run/run_rows.dart `_touchBox`: an optional step cannot be ticked while the view has any blocker. Not caught by either test that names FIELD-61 (millivolts_in_air_later_real_test.dart: 2 of 2 pass). Caught by my probe 2, and by accident by test/ui/run/sub_steps_test.dart (FIELD-16, on a fixture). Must 2.
- Fault B (FIELD-67), lib/ui/run/run_fields.dart `_parse`: the text is trimmed on the right before the parse, so "10.2 " is accepted. Not caught by the FIELD-67 tests of run_fields_test.dart. Caught by test/ui/run/run_fields_cut_decimals_test.dart ("10.2399 ") and by my probe 3. Must 3.
- Fault C (FIELD-63, wide), lib/ui/run/parts/timed_step_part.dart `_stop`: `keptGoing: false`. Not caught by the FIELD-63 test. Caught by 13 FIELD-45 and "keep going" tests of timed_step_part_test.dart, timer_no_press_test.dart and run_join_on_data_test.dart. Those tests do not run the case of the sentence (a long absence with the end written while away).
- Fault D (FIELD-63, the case of the sentence), lib/ui/run/parts/timed_step_part.dart line 769: "keep going" is offered only while now is earlier than start + duration + 1 h. CAUGHT BY NO TEST: test/timers, test/ui/run, test/ui/run_closing, test/history, test/rules and test/ui/screen_cases all pass (872, and 1496, tests), and so do the "keep going" cases of test/ui/screens_test.dart. Must 1.
- Fault E (LIN-24), lib/rules/worksheet_table.dart `_shown`: a computed value is cut at 3 decimals instead of 2. Caught by the LIN-24 screen test (worksheet_part_test.dart), by the LIN-24 table test (confirmed_readings_test.dart), and by one INVENTED-variant test.
- Fault F (CHK-50), lib/data/repositories/database_runs_repository.dart `_positiveChecks`: a delay above 12 h acts as 12 h. Caught by the CHK-50 "the diver set 24 h" test of runs_repository_redo_setting_test.dart.
- Fault G (FIELD-60), lib/ui/run/run_rows.dart `_otherAnswers`: the row key is appended to the title of the other-answers sheet. Not caught by the FIELD-60 tests. Caught only by sub_steps_test.dart, which compares the title. Should 3.

I also re-read the implementer's faults: for LIN-24, CHK-50 and FIELD-60 my results agree with theirs.

## FOR THE DEVICE TESTER

The application is unchanged by this round, so there is nothing new to see. If a device run passes by these points:
- FIELD-63: start the timer of R37 (or R46) on the Sidewinder, leave the application well past the end (more than an hour), come back, choose "Keep going", then stop. The time held shown and recorded must be the whole time since the start. This is the case that no automatic test covers today (Must 1).
- FIELD-61: with the millivolts in air empty, tick the OPTIONAL steps after R11 (R15, R16, R17, R22, R23, R46) as well as the mandatory ones.
- FIELD-67: type "10.2 " (a space after the number) and "52mV" in a millivolt field. Each stays as typed, and the message appears once the field is left.

## What I did not review

- I did not run the device suite. No device was started.
- Integration tests: only as part of tools/check.sh (Linux).
- With fault D planted, I did not run the whole suite. I ran test/timers, test/ui/run, test/ui/run_closing, test/history, test/rules, test/ui/screen_cases and the "keep going" cases of test/ui/screens_test.dart. integration_test has no "keep going" test (grep).

## Questions for Arnaud

None.
