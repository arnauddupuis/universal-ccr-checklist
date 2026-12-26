# Round H, correction after review 1: implementer's report

Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd45e430-132-3
Branch: answers25-h-named-requirements. Started from 49fa2bc. Ended on 6ec6ae6.

## Checks at the start

- `git rev-parse --show-toplevel`: the worktree path above. `git branch --show-current`: answers25-h-named-requirements. `git rev-parse --short HEAD`: 49fa2bc. `git status --short`: empty. `ps`: no tools/check.sh running in this worktree.
- `git merge-base --is-ancestor main HEAD` exited 1. main has moved past the base of this branch. The brief expects this ("main has moved on or will: do NOT merge it"). I merged nothing.

## Each point of the review

### Must 1 (FIELD-63: no screen-level test): CORRECTED, commit 5d38b75

I checked it in the code first. The run screen makes its own choice to offer "keep going" (lib/ui/run/parts/timed_step_part.dart, case `TimerReached`, `final choice = recorded && !_writing ? chooseKeepGoing(...) : null;`). Before this commit, no screen test ran the case of the sentence.

New tests:
- test/ui/run/parts/timed_step_part_test.dart, group "FIELD-63, keep going after a long absence". Two tests for each shipped row that offers keep going (R37 and R46, read from the file):
  1. The timer is started. The application goes to the background. The clock moves on by the duration plus a 3 h INVENTED absence. The part wakes and writes the end at the duration. Back in front, "keep going" (Key('timerKeepGoing')) is offered and touched, and the status reads keeping going. A stop a little later saves held = clock - start, which is greater than duration + absence.
  2. The same, but the run screen is gone (pumped away) and opened again after the long absence. The end is written on the way back, then keep going, then the stop saves the whole time since the start.
- test/ui/run/run_join_test.dart, in "before a closing (beforeClosing)": one test for each row that offers keep going. The joined run screen runs a timer. The application goes away (goAway), the clock moves past the end plus 3 h, and the application comes back (comeBack). The join settles and writes the end at the duration. "Keep going" is offered and touched. Then beforeClosing runs with no stop and saves held = the whole time since the start.
- Each test names FIELD-63 and quotes line 92 of REQUIREMENTS.md through `quoteOf`, which checks the line: "When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held." The test also cites R15 of docs/step-7/questions-for-arnaud.md (line 27) and his "Yes it is". The header comment of timed_step_part_test.dart now lists FIELD-63.
- Engineering choice (D20): I put the closing case in run_join_test.dart, not in timed_step_part_test.dart, because the closing is the join's beforeClosing and that file already holds the joined screen and its helpers.

Faults tried, each restored from HEAD (`git show HEAD:<file> > <file>`), with `git status` clean of lib/ after each:
- Fault D, the review's: in timed_step_part.dart, "keep going" offered only while now is before start + duration + 1 h. All 6 new tests fail (4 in timed_step_part_test, 2 in run_join_test). The other 81 tests of those two files pass.
- Fault C': `_stop` with `keptGoing: false`, together with beforeClosing called with `keptGoing: const {}` in run_join.dart. All 6 new FIELD-63 tests fail.

### Must 2 (FIELD-61: only mandatory steps ticked): CORRECTED, commit 27ea7ea

Verified: both tests filtered on `Tick.mandatory`. In test/data/repositories/r6_millivolts_in_air_later_test.dart and test/ui/run/millivolts_in_air_later_real_test.dart, the list "after" now holds every step after R11 that takes a tick, mandatory or optional. A new assertion checks that this list holds at least one optional step. Sub-steps with `Tick.none` ("A sub-step without a tick of its own", lib/data/format/format_model.dart) have no box and are left out. The test names now say "(mandatory and optional)". Both tests pass on the code as it is (3 of 3).

Faults:
- Fault A' (screen), in lib/ui/run/run_rows.dart `_touchBox`: a step that is not mandatory cannot be ticked while the view has a blocker. Both screen tests fail on sidewinder.R15 (`Expected: ['saveStepState(41, sidewinder.R15, passed)'] Actual: []`).
- Repository fault, in lib/data/repositories/database_runs_repository.dart `saveStepState`: passed is stored as notAnswered for sidewinder.R15, an optional step. The repository test fails (`Expected: AnswerState.passed, Actual: AnswerState.notAnswered, sidewinder.R15`). The test as it stood at 49fa2bc never ticked R15.

### Must 3 (FIELD-67: only the two examples typed): CORRECTED, commit 74a2d5e

In test/ui/run/run_fields_test.dart, the FIELD-67 loop now also types "10.2 " (a space after the number) and "52mV" (a unit with no space). The two examples of the sentence stay. Each case is refused, the text is kept as typed, and the message is shown once the field is left. 4 of 4 pass.

Faults:
- Fault B (`parseTypedDecimal(text.trimRight(), ...)` in lib/ui/run/run_fields.dart `_parse`): the "10.2 " test fails.
- `text.replaceAll('mV', '')` in the same place: the "52mV" test fails.

### Should 1 (LIN-24 constant not checked): TAKEN (one line each), commit 6ec6ae6

Partly false as written. The second test (now line 960 or so) reads its numbers through `numberIn(lin24, ...)`, and `numberIn` calls `quoted(sentence)` (test/worksheet/confirmed_readings_test.dart, the `numberIn` function just after `quoted`). So that test already checked lin24 against REQUIREMENTS.md. The F19 test did not. I added `quoted(lin24);` at the start of both tests, as the review asked. It is redundant in the second test but makes the check explicit.

### Should 2 (CHK-50 reads a fixed line number): TAKEN, commit 6ec6ae6

`_chk50Quoted` in test/ui/settings/settings_phone_sections_test.dart now checks `File('REQUIREMENTS.md').readAsStringSync()` contains `_chk50`, instead of reading `readAsLinesSync()[168]`. The two lines of the body became one, and the doc comment is updated. I did not import `expectQuoted`, because that would have meant more than one line.

### Should 3, 4, 5: NOT TAKEN

They are not one line. Should 3 means opening the other-answers sheet of each row in run_no_field_label_test.dart. Should 4 is for the main session to judge, and is outside the sentence. Should 5 is in lib/, which this round may not change.

## tools/check.sh on 6ec6ae6

Command: `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh > <scratch>/check.log 2>&1; echo exit $? >> <scratch>/check.log`, run once, in the background. No file was changed while it ran.

- Unit and widget tests: `06:52 +8812 ~1: All tests passed!` (8812 passed, 1 skipped. That is 8804 at 49fa2bc plus the 8 new tests: 4 in timed_step_part_test, 2 in run_join_test, 2 in run_fields_test.)
- Integration tests on Linux: `01:57 +10: All tests passed!`, then `PASS`, then `exit 0`.
- sub_steps_test.dart did not hang (no TimeoutException in the log), so no rerun was needed.
- `git status --short` after: empty.

Other commands:
- `flutter analyze` on the 7 changed test files: "No issues found!"
- Gates on 6ec6ae6 (`python3 -I -B tools/gate.py <M>`):
  - M5: FIELD-60 has 2 test files, FIELD-67 has 1, FIELD-61 has 2. "M5 CHK-32: NOT PROVEN". "M5: 30 requirements, 1 not proven". Exit 1.
  - M6: "M6 FIELD-63: 3 test file(s): test/timers/keep_going_test.dart, test/ui/run/parts/timed_step_part_test.dart, test/ui/run/run_join_test.dart". LIN-24 has 2 test files. "M6: 13 requirements, 0 not proven". Exit 0.
  - M7: CHK-50 has 2 test files. "M7 CHK-47: NOT PROVEN", "M7 CHK-52: NOT PROVEN". "M7: 37 requirements, 2 not proven". Exit 1.
  - So the only requirements not proven are CHK-32, CHK-47 and CHK-52, which are not mine.

## Commits (new, on answers25-h-named-requirements)

- 27ea7ea Must 2, FIELD-61
- 74a2d5e Must 3, FIELD-67
- 5d38b75 Must 1, FIELD-63
- 6ec6ae6 Should 1 and 2

`git status --short`: empty.

`GIT_OPTIONAL_LOCKS=0 git diff --stat 49fa2bc HEAD`:
```
 .../r6_millivolts_in_air_later_test.dart           |  18 ++-
 test/ui/run/millivolts_in_air_later_real_test.dart |  19 +++-
 test/ui/run/parts/timed_step_part_test.dart        | 122 ++++++++++++++++++++-
 test/ui/run/run_fields_test.dart                   |  12 +-
 test/ui/run/run_join_test.dart                     |  81 ++++++++++++++
 test/ui/settings/settings_phone_sections_test.dart |   9 +-
 test/worksheet/confirmed_readings_test.dart        |   2 +
 7 files changed, 247 insertions(+), 16 deletions(-)
```

## Existing tests changed, and why

No assertion was removed or weakened.
- r6_millivolts_in_air_later_test.dart and millivolts_in_air_later_real_test.dart: the filter of the steps after R11 is wider (optional steps added). There is one new assertion (at least one optional step), and the test name is changed to match.
- run_fields_test.dart: two more inputs in the FIELD-67 loop, and the test name now gives the case.
- confirmed_readings_test.dart: one quote check added to each of two tests.
- settings_phone_sections_test.dart: the quote check reads the whole file instead of a fixed line. The same sentence is required word for word.

## What I did not do

- No change to lib/, lib/l10n/, docs/content/, REQUIREMENTS.md, the schema or the kept database files. No text and no ARB key was touched.
- Should 3, 4 and 5 (see above).
- I did not touch the forbidden files (r16_abort_age_test.dart, closing_record_test.dart, test/ui/run_closing/**, test/completion/**, the tests of the date of a run, test/support/fake_runs_repository.dart).
- No device, no Android build.
- One stray command: while restoring after fault A', I ran `git checkout-index` with no arguments, which does nothing (it writes no file without a path or -a). It is not in the allowed list. The file was restored with `git show HEAD:lib/ui/run/run_rows.dart > lib/ui/run/run_rows.dart`, and `git status` showed lib/ clean.
- No change needed in shared files.

## Questions for Arnaud

None.
