# Round H of his answers of 2026-12-25: the six requirements named on their tests (implementer)

## A sentence of the brief, the check or the map that the code proved false

None. Each of the six sentences is done by the code as it stands at 6aa78e1: each test written or named in this round passes on the code unchanged, and each fails when the behaviour is broken in lib/ (the faults below). No lib/ file is changed in this round.

What I learned on the way, which nobody claimed otherwise but which a reader could get wrong: a required value stops the completion only once its step is ticked (lib/data/repositories/run_view.dart, `RunValueSlot.blocksCompletion`: "a value required now (its step is passed ...)"). So on a run where nothing is ticked, the millivolts in air are empty but are NOT yet among the blockers. The FIELD-61 screen test therefore runs both states: nothing ticked, and R11 ticked with its millivolts in air missing (then they are blockers).

## The sentences, checked against REQUIREMENTS.md and the reading

Each row of docs/step-7/requirements-reading.json has status "new"; its quote is found on its line of REQUIREMENTS.md (read with sed on 2026-12-25):

- FIELD-60, line 76: "- a **label** to identify it, The label is internal, for us to identify the field: the diver never sees it." (The reading's text starts "The label of a field is internal"; its quote is the words of line 76. The tests quote line 76.)
- FIELD-67, line 78: "A number typed with something around it (a space, as in " 10.2", or a unit, as in "52 mV") is refused and a message is shown."
- FIELD-61, line 84: "On the Sidewinder, while the millivolts in air are empty, the diver can tick the steps after them and fill the millivolts later."
- FIELD-63, line 92: "When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held."
- LIN-24, line 121: "The other values that the application computes, for example the "/ .21" column of the worksheet, are shown the same way: 2 decimals, cut."
- CHK-50, line 169: "The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility)." (The reading's text starts "The delay of the offer to redo the positive check is a setting"; the tests quote line 169.)

## tools/check.sh

- First run, on 6aa78e1 before any edit (branch just created, tree clean): exit 0. Unit and widget tests: `10:37 +8774 ~1: All tests passed!`; integration tests on Linux: `02:55 +10: All tests passed!`, then `PASS`, `exit 0`.
- On my last commit 49fa2bc, clean tree: exit 0. Unit and widget tests: `12:22 +8804 ~1: All tests passed!` (30 more: the new tests below); integration tests: `01:59 +10: All tests passed!`, then `PASS`, `exit 0`.
- No rerun was needed; test/ui/run/sub_steps_test.dart did not hang.
- The "~1" (one skipped test) is in both runs; it comes from before this round.
- Seen in the log, not a fault: the tap warnings ("A call to tap() ... would not hit test on the specified widget") of the helper `_pick` of test/ui/settings/settings_phone_sections_test.dart come from earlier tests too. My new CHK-50 test uses that helper and adds one warning (10921 against 10920 lines "The finder corresponds to this RenderBox" in the two logs). The pick still lands: the test checks the stored value and the words shown after each pick.

## Worktree, branch, commits

- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd45e430-132-3
- Branch: answers25-h-named-requirements (cut from 6aa78e1)
- Commits, oldest first:
  - 98c61b0 FIELD-63 named on the test of the model
  - 77184cf LIN-24 named on the screen test and the table test; a new test of every computed value of the shipped files
  - d8a8b39 CHK-50 named on the repository tests; a new test of the settings screen
  - c845844 FIELD-67, a new test of its two examples
  - 853b04b FIELD-61 named on the repository test (R6); a new test of the run screen
  - 4b3f970 the quote of FIELD-63 written without the escapes the analyzer calls unnecessary
  - 49fa2bc FIELD-60, new tests (run screen, final confirmation, records)
- `git status --short`: empty.

`GIT_OPTIONAL_LOCKS=0 git diff --stat 6aa78e1 HEAD`:

```
 .../r6_millivolts_in_air_later_test.dart           |  14 +-
 .../runs_repository_redo_setting_test.dart         |  19 +-
 test/history/history_real_test.dart                |  22 +++
 test/timers/keep_going_test.dart                   |  17 +-
 test/ui/run/millivolts_in_air_later_real_test.dart | 133 +++++++++++++
 test/ui/run/parts/worksheet_part_test.dart         |  23 ++-
 test/ui/run/run_fields_test.dart                   |  39 ++++
 test/ui/run/run_no_field_label_test.dart           | 220 +++++++++++++++++++++
 test/ui/settings/settings_phone_sections_test.dart |  52 +++++
 test/worksheet/confirmed_readings_test.dart        |  55 +++++-
 10 files changed, 579 insertions(+), 15 deletions(-)
```

Only test files. No lib/, no ARB file, no content sheet, no schema, no kept database file.

## The gates at the end (`python3 -I tools/gate.py M5`, `M6`, `M7` on 49fa2bc)

```
M5 FIELD-60: 2 test file(s): test/history/history_real_test.dart, test/ui/run/run_no_field_label_test.dart
M5 FIELD-67: 1 test file(s): test/ui/run/run_fields_test.dart
M5 FIELD-61: 2 test file(s): test/data/repositories/r6_millivolts_in_air_later_test.dart, test/ui/run/millivolts_in_air_later_real_test.dart
M5 CHK-32: NOT PROVEN
M5: 30 requirements, 1 not proven
M6 FIELD-63: 1 test file(s): test/timers/keep_going_test.dart
M6 LIN-24: 2 test file(s): test/ui/run/parts/worksheet_part_test.dart, test/worksheet/confirmed_readings_test.dart
M6: 13 requirements, 0 not proven
M7 CHK-50: 2 test file(s): test/data/repositories/runs_repository_redo_setting_test.dart, test/ui/settings/settings_phone_sections_test.dart
M7 CHK-47: NOT PROVEN
M7 CHK-52: NOT PROVEN
M7: 37 requirements, 2 not proven
```

Only CHK-32, CHK-47 and CHK-52, which are not mine, are still not proven.

## Each letter

How I planted the faults: each fault was an edit of the one lib/ file, made by a script in my scratch folder. The script copied the file first, ran the tests and copied the file back, and `cmp` confirmed it was restored. No git command was used to restore. `git status --short` was clean after each fault.

### FIELD-63: done (98c61b0, 4b3f970)

- The proof: test/timers/keep_going_test.dart, the test of R15 (built by an earlier round). It runs on the real shipped Sidewinder and cell types files, on every timed row that offers "keep going" (R37 and R46). A timer is started and the application is left for its duration plus three hours (an invented fixture); the end is written while away. "Keep going" is chosen on the way back. Then a stop, and the closing, each record as the time held the whole time since the start.
- The change: the test now names FIELD-63 and quotes line 92 through `quoteOf`, which checks the line. Nothing else changed in the test.
- Fault 1 (lib/rules/timer_model.dart, `stopTimer`): the time held while keeping going becomes the duration of the timer. The FIELD-63 test fails, along with five other keep-going tests.
- Fault 2, the case of this sentence only (lib/rules/timer_model.dart, `chooseKeepGoing`): "keep going" is offered only before the end is written (`recorded: false`). Only the FIELD-63 test fails.

### LIN-24: done (77184cf)

- The screen: test/ui/run/parts/worksheet_part_test.dart, the test of answer F19. On the shipped files, the "/ .21" column is shown at 2 decimals, cut and not rounded; its fixtures hold a reading where cutting and rounding differ. The test now names LIN-24 and quotes line 121 (`quoteOf`). It also checks that the 2 it already used ("The 2 of his words") is the number of the sentence.
- The table: test/worksheet/confirmed_readings_test.dart, the test of F19 on the table. It is now named "LIN-24 (the "/ .21" column of its sentence)".
- New test in the same file: every part of the shipped worksheet definitions that the application fills (FilledBy.application), the linearity aside, has `shown` equal to the decimals and the rounding read from the sentence ("(\d+) decimals, cut"). On the table of the shipped Sidewinder, the only such column is the theoretical value, which the F19 test checks entry by entry. So a computed value added later is held to the sentence too.
- Fault (lib/rules/worksheet_table.dart): a computed entry is rounded half up in place of cut. It fails the LIN-24 screen test and the F19 table test.
- My reading of "the other values that the application computes": in the shipped files, these are the computed parts of the worksheets (FORMAT.md: "A worksheet is a table in which the application computes or compares"). The age of a cell is not counted as such a value; the sentence does not name it.

### CHK-50: done (d8a8b39)

- test/data/repositories/runs_repository_redo_setting_test.dart, on the real repository with the shipped files: the three "the diver set N h" tests (1 h, 6 h, the largest) and the "off" test now name CHK-50 and quote the sentence (`expectQuoted`). Off means the offer never appears, even 400 days after the last change.
- New test in test/ui/settings/settings_phone_sections_test.dart, in the settings screen. It reads the number of hours from line 169 ("up to (\d+) hours") and checks that this number is the largest delay of the shipped content (GR14). The whole hours of the list end at that number, with nothing above it, and "off" is offered. That number, then off, are each picked, kept and shown.
- Fault 1 (lib/data/settings/redo_offer_setting.dart, `upTo`): the list stops one hour short. The CHK-50 settings test and the R18 test fail.
- Fault 2 (lib/data/repositories/database_runs_repository.dart): "off" keeps the offer. The CHK-50 "off" test fails, with two others.
- Fault 3 (lib/ui/settings/settings_screen.dart): "off" is taken out of the list. The CHK-50 settings test fails, with five others.

### FIELD-67: done (c845844)

- New test in test/ui/run/run_fields_test.dart (group "a number typed"). It types the two examples of the sentence, " 10.2" and "52 mV", in a field of a value (percent) and in a millivolt field of the worksheet.
- Each is refused: no number is saved, only the text as typed, and the field keeps it. Once the field is left, the message "Not a number yet: kept as typed, and counted as missing." is shown (runNotANumber, its block already validated).
- These are invented fixture views (run_fixtures.dart). The test claims only the field of a run (line 78 is the answer of a field). The editor of the levels is not in it.
- Fault 1 (lib/core/numbers/typed_decimal_parser.dart): the parser trims spaces and cuts a trailing "mV". Both FIELD-67 tests fail.
- Fault 2 (lib/ui/run/run_fields.dart): the message is not said. Both FIELD-67 tests fail, along with the older "not a number yet" test.

### FIELD-61: done (853b04b)

- The repository: test/data/repositories/r6_millivolts_in_air_later_test.dart (built by an earlier round, R6) now names FIELD-61 and quotes it. On the real Sidewinder list and a real database, while C1 at R11 is empty, every mandatory step after R11 is ticked and kept. The completion is refused for the millivolts in air alone; they are filled later, and the checklist completes.
- New test test/ui/run/millivolts_in_air_later_real_test.dart, for the screen half. It runs on the run screen of the real shipped Sidewinder list, in two states: nothing ticked (real_sidewinder_reads.dart, "ready"), and R11 ticked through the real repository with its millivolts in air empty. The test checks that they are blockers in the second state and not in the first. A touch on the box of each mandatory step after R11 sends its tick (`saveStepState(41, <key>, passed)`).
- Fault 1 (lib/ui/run/run_rows.dart, `_touchBox`): no tick while any blocker exists. The test fails.
- Fault 2, narrower: no tick while a missing value is among the blockers. It fails the test for "R11 ticked". It passes the "nothing ticked" state, because nothing blocks there yet: that is why both states are tested.
- No repository fault was tried: the R6 test was already in place, and the main repository fault was not planted.

### FIELD-60: done (49fa2bc)

- My reading: the label of line 76 is the internal name of a field, its permanent identifier in the checklist file. FORMAT.md, "Identifiers": "In the shipped file, the identifier of a step or of a value is the identifier of the model, a point, and the R or V". It is not the `Label` key of a sheet, which FORMAT.md defines as "the text the diver reads beside the field" (and map-sheets-and-requirements-sentences.md, F6, says the same).
- New test test/ui/run/run_no_field_label_test.dart, on the real shipped Sidewinder list as the real repository gives it, on a 412 x 915 phone:
  - The run screen, in its four states and five languages: no drawn text holds an identifier of the view (sections, rows, values, options, worksheets, columns), nor anything of the form of an identifier ("sidewinder.R12", "cell-types.WP24"; a question id "x.Q18" is not a field's name and is left out). The same holds for what a screen reader is given (label, value, hint and tooltip of every semantics node).
  - The final confirmation, for a run with nothing ticked (each step not answered) and for one with every mandatory step ticked and nothing typed (each value missing, built on the real repository).
  - A test that the form matches the shipped identifiers.
- New test in test/history/history_real_test.dart: the completed and the aborted records of the real repository. It reuses the helpers of the file above, imported with `show`, as that file already imports no_change_test.dart.
- Fault 1 (lib/ui/run/run_rows.dart, `rowText`): a placeholder is left as the file writes it ("{sidewinder.V1}"). All 20 run-screen tests fail, and so does the record test.
- Fault 2 (lib/ui/run_closing/closing_texts.dart, `blockerPlace`): the step key is added to the place of a blocker. The confirmation tests fail.
- Fault 3, for a screen reader only (lib/ui/run/run_rows.dart): the row key is added to the semantics label of a box. All 20 run-screen tests fail.

## Existing tests changed, each with its reason

No assertion was removed or weakened. Each change adds the number of a requirement, its quote and the check of that quote.

- test/timers/keep_going_test.dart: the R15 test is renamed to name FIELD-63, and `quoteOf(field63)` is added.
- test/ui/run/parts/worksheet_part_test.dart: the F19 test is renamed to name LIN-24, and one assertion is added (the sentence's number equals the 2 used).
- test/worksheet/confirmed_readings_test.dart: the F19 table test is renamed to name LIN-24.
- test/data/repositories/runs_repository_redo_setting_test.dart: the "diver set N h" and "off" tests are renamed to name CHK-50, and `expectQuoted` is added.
- test/data/repositories/r6_millivolts_in_air_later_test.dart: the R6 test is renamed to name FIELD-61, and `expectQuoted` is added.

## Texts and blocks of the sheet

None touched: no ARB key, no block of docs/content/app-texts.md, no view written again.

## What a diver sees, before and after

Nothing changes: this round adds and names tests only.

## FOR THE DEVICE TESTER

Nothing new to see: the application is unchanged. If a device run passes by these points anyway:

- FIELD-67: type " 10.2" (with a space first) and "52 mV" in a millivolt field and in a percent field. Each stays as typed, and once the field is left it says "Not a number yet: kept as typed, and counted as missing."
- FIELD-61: on the Sidewinder, leave the millivolts in air empty, tick the steps after them (also with R11 ticked), fill the millivolts later, then complete.
- CHK-50: in the settings, the list of the delay ends at 24 h and holds "Off"; with Off, a checklist reopened hours later shows no offer to redo the positive check.

## Decisions taken (engineering, decision D20)

- FIELD-60 is read as "the identifier of a field in the checklist file is never shown", by the words of line 76 and FORMAT.md. The check covers drawn text and what a screen reader is given. It is run on the run screen, the final confirmation and the records, which are the screens that draw the fields of a checklist.
- The helpers of run_no_field_label_test.dart are imported by history_real_test.dart, following the earlier import of no_change_test.dart.
- FIELD-61 is proven at two levels: the repository test (already there, R6) and a new screen test in two states.
- CHK-50 is tied to REQUIREMENTS.md: the largest delay of the shipped content must equal the number of hours that line 169 now writes. The earlier test ties it to his answer R18, and is kept.
- LIN-24 gets a data test over every computed part of the shipped definitions, so that a computed value added later is held to the sentence too.

## What I did not do

- No change to lib/, docs/content/, lib/l10n/, REQUIREMENTS.md or the other files the brief forbids. No file of the other agents was touched (test/completion/**, test/ui/run_closing/**, the tests of the run date, the fake runs repository, the abort test files).
- CHK-32, CHK-47 and CHK-52 are not named: they are not mine.
- No repository fault was planted for FIELD-61 (see its letter).
- FIELD-67 is not tested on number inputs that are not fields of a checklist, such as the editor of the levels: line 78 is about the answer of a field.
- A risk for FIELD-60, not reachable today and not changed (no lib/ change in this round): lib/ui/run_closing/closing_texts.dart has two fallbacks that would show an internal name. `blockerPlace` returns `blocker.stepKey` when the row of a blocker is not in the view. A notDecided blocker with no question is named `WaitsFor(blocker.stepKey)`. Both happen only if the view breaks its own contract (a blocker always names a row of the view). This is for the main session to judge.

## Questions for Arnaud

None.
