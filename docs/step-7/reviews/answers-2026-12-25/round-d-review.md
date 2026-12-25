# Round D (FU9, extra decimals): review 1

Reviewer, 2026-12-25. Commit reviewed: b630782 (branch answers25-d-decimals), range 779d542..b630782, one commit, five files (lib/core/numbers/typed_decimal_parser.dart, lib/ui/run/run_fields.dart, test/core/numbers/typed_decimal_parser_test.dart, test/ui/run/run_fields_cut_decimals_test.dart new, test/ui/run/run_fields_round_test.dart). No ARB file, no content sheet, no reading copy, no REQUIREMENTS.md change.

Checkout: my rules forbid running git checkout, so I did not detach my own worktree (/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-4, left untouched at 8420146, status empty). I read the round there with read-only git show and diff, and made one copy of the project in my scratch folder: a shared clone detached at b630782, /home/arnaud/.claude/jobs/1e84495a/tmp/r25-d-review-1/proj (rev-parse --show-toplevel gives that path, rev-parse --short HEAD gives b630782). tools/check.sh, the probes and the faults ran there. The scratch folder is deleted at the end.

## 1. A sentence of the brief or of the implementer's report that the code proved false

- The brief, "UNCHANGED ... a number with a space, a unit, a sign or anything around it is still refused": true for a space, a unit, a plus, a second mark, a letter (held by tests, and by my probes). NOT true for a minus in a field that takes negatives: "-9.999" is cut to "-9.99" and accepted (probe P1). The implementer says so himself (his "Decisions taken", 3). I do not count it as a blocking "sign accepted": "-9.99" was already a correctly formatted number in those fields before this round (decision D61 (c): only a millivolt field refuses the minus; the parser accepts "-9.99" there), so the minus is not "around" the number; the cut only drops decimals. The main session should know the letter of the brief is not followed here.
- The map (map-of-the-code.md, FU9, item 2), "runTooManyDecimals leaves the five ARB files and its block": false, as the implementer says. Two paths still show the text: a run field whose checklist file gives a number of decimals other than 2 (run_fields.dart, _maxDecimals, spec.maxDecimals), and a text stored with extra decimals before this build (my probe P4: a stored "9.1111" still shows "Too many decimals" until edited). So TX505 rightly stays.
- Every other claim of the implementer's report that I checked held: check.sh green; gate M0 green; level editor untouched; no shipped checklist file gives maxDecimals (grep: 0 in assets/checklists/cell-types.json, sidewinder.json, app-texts.json), so every shipped run field takes 2 (decision D21, runFieldDefaultDecimals).

## 2. Verdict

merge.

## 3. tools/check.sh

- Run once, first, in the scratch clone at b630782, with TMPDIR in the scratch folder, timeout 3000, output to a log, the exit code appended.
- Status (porcelain short) before: empty. After: empty.
- Unit and widget tests: "11:52 +8774 ~1: All tests passed!" (the same count as the implementer's last run: 8774, one skip allowed).
- Integration tests on Linux: "03:47 +10: All tests passed!", then "PASS", then "exit 0".
- Exit code: 0. No timeout; the known hang of sub_steps_test did not happen.
- python3 -I tools/gate.py M0: last line "M0: 19 requirements, 0 not proven", exit 0.

## 4. Must be corrected before the merge

None.

## 5. Should be corrected (later)

S1. The order of the two input formatters of RunNumberField is held by no test (lib/ui/run/run_fields.dart, the inputFormatters list, about line 566: the deny of the minus, then _CutExtraDecimals). My fault 3 put the cut BEFORE the deny: no test of the project failed (the four files of the round, run_fields_test.dart, four_cells_test.dart, test/core/numbers all green). With that order, "-13.004" pasted in a millivolt field ends as "13.004", refused with "Too many decimals", while "13.004" typed is cut to 13.00: two behaviours for one number. Correction: a widget test that pastes "-13.004" (enterText of the whole text) in a millivolt field of a run and expects what the code does today, or what S2 decides.

S2. A negative number PASTED in a millivolt field becomes a positive accepted reading with no message (probe P3: "-13.004" gives "13.00", saved as the number 13.00). The silent drop of the minus is older than this round (the deny formatter of the minus, decision D61 (c)); "-13.00" pasted was already accepted as 13.00. What the round adds: "-13.004" pasted used to stay visible with the "Too many decimals" line; now it becomes 13.00 with no line. Only a paste can do it (a typed minus is removed as it is typed). Engineering, not a question: consider refusing a pasted text that starts with a minus in a millivolt field (keep it as typed with the "not a number yet" line) rather than dropping the sign; then S1's test pins it.

S3. "-0.009" in a field that takes negatives is cut to "-0.00": the field keeps showing "-0.00" after the focus leaves while the number stored is 0.00 (probe P1b; _showStored leaves the text because the two numbers compare equal). Same number, but the field shows a minus the stored value does not have. Typing "-0.00" directly already did this before the round. Correction: when the cut leaves a negative zero, drop the minus as well, or show the stored number on leaving when the text is a negative zero; one test.

S4. The note of the check (FU9, item 4: the kept value is the one judged) is stated in run_fields_cut_decimals_test.dart by calling boundRaises on hand-built numbers with an invented limit; no test of the round goes through the view and the real judgement. My probe R1 did it on the real database and the real Sidewinder (see 6), and it holds. Correction (optional): turn R1 into a test, citing docs/step-7/views/sidewinder.view.md line 43, "critical when above 13 mV" for R11 C1.

S5. The formatter drops the composing range of the keyboard when it cuts (it returns a TextEditingValue with no composing). Probe P5 shows no harm on the test keyboard. Worth a look by the device tester on a real Android keyboard (see FOR THE DEVICE TESTER).

S6. An edit inside the decimals drops the LAST digit silently: "10.23" with a 5 typed after the mark gives "10.523", kept as "10.52" (probe P2). What is shown is what is stored, and his words say to drop the extra decimal, so this is consistent; noted for the device tester only.

## 6. My probes, case by case

Parser (pure function cutExtraDecimals, maxIntegerDigits 9, maxDecimals 2, negatives allowed unless said), 33 cases, all as expected:
- 9.999 gives 9.99; 10.2399 gives 10.23; 0.005 gives 0.00; 0.009 gives 0.00 (never rounded).
- -9.999 gives -9.99; -10.2399 gives -10.23; -0.009 gives -0.00 (value 0.00); -9,999 gives -9,99; with negatives refused, -9.999 gives null.
- "1." followed by 300 nines gives 1.99; 123456789.999 gives 123456789.99; 1234567890.999 (10 integer digits) gives null; 00009.999 gives 00009.99.
- null (left as typed, so refused with its message): .999, 9., 9..999, "9.9 99", "9.999 ", " 9.999", +9.999, 9.999E, full-width digits, 9.999 followed by a zero-width space, 9.999 followed by a newline, --9.999, a lone minus, -.999, 9.999-, and the texts already accepted (9.99, 9.9, 9, empty).
- Every non-null result is accepted by parseTypedDecimal.

Widget, fake runs repository, the fixture view of run_fixtures.dart:
- P1: percent field (takes negatives): "-9.999" shows "-9.99", saves -9.99 with no text. "-0.009" shows "-0.00", saves 0.00; after leaving, still "-0.00" (S3).
- P2: "10.23" then "10.523" shows "10.52", saves 10.52 (S6). A pasted "1." with 300 nines shows "1.99", saves 1.99. "0.005" shows "0.00", saves 0.00; no save ever holds "0.005".
- P3: millivolt field: "-13.004" shows "13.00", saves 13.00 (S2). "13.004 mV" stays as typed, saved with no number, "not a number yet" shown after leaving (U3 holds).
- P4: a stored "9.1111" (RunEntryTyping): focus in and out without typing: still "9.1111", "Too many decimals" shown, nothing saved. Then "9.111" typed: shows "9.11", saves 9.11, the line goes.
- P5: a keyboard update "10.2399" with a composing range: "10.23" shown and saved, no exception; a reversed selection past the cut is brought within the text (offset 5).

Real database (RunsFixture of test/data/repositories/runs_repository_support.dart: the shipped files seeded, a Sidewinder unit; the real DatabaseRunsRepository under the run screen with the parts of M6), R11, column C1, cell 1, typed then the focus left, then the view read from the database:
- R1 "13.004": shown 13.00, stored RunEntryNumber 13.00, judgements: info only (no critical).
- R1 "13.019": shown 13.01, stored 13.01, judgements: critical and info.
- R1 "12.999": shown 12.99, stored 12.99, info only.
The shipped limit of that column is "critical when above 13 mV" (docs/step-7/views/sidewinder.view.md, line 43). So the number kept is the number stored and the number judged, on the real database. The info is the one already on every cell of that fixture (its cells have no manufacture date, as runs_repository_support.dart says).

All probe files were deleted; the status of the clone is empty.

## 7. My faults and what caught each

Each planted in the scratch clone, the relevant tests run, then the file restored from a copy (status empty after each).
1. Rounding in place of cutting (cutExtraDecimals returns the double of the text with toStringAsFixed of 2): caught by 3 parser tests and 4 widget tests of run_fields_cut_decimals_test.dart (his example, 9.999, the third digit, the file of 2 decimals).
2. The field shows what was typed but saves the cut number (formatter removed, the cut applied in _changed only): caught by 5 widget tests of run_fields_cut_decimals_test.dart (they read the field's text).
3. The cut formatter placed before the deny of the minus: NOT caught (S1).
4. The cut applied to fields of 0 and 1 decimals (_maxDecimals at most 2): caught by the 0 and 1 decimal tests of run_fields_cut_decimals_test.dart and by "the decimals of the file count" of run_fields_round_test.dart.
5. A leading plus stripped before the cut: caught by the U3 parser test and the widget test "+10.2399".
6. The selection not brought within the cut text: caught by 5 widget tests (exception in the field).
7. The cut added to the editor of the levels (lib/ui/levels/level_dialog.dart, _parse): caught by levels_screen_test.dart (the "9.123" refusal and two more) and by 9 tests of level_dialog_layout_test.dart.

## 8. Points checked with no finding

- Every decimal field of a run is RunNumberField (lib/ui/run/run_rows.dart lines 149, 1074, 1385); the duration field takes digits only (run_duration_field.dart); the other TextFields of lib/ui (abort reason, header texts, notes, settings, units, dates) are not decimal fields. No field of another number of decimals ships; the file may give one, and such a field refuses as before (tests at 0, 1, 3).
- The editor of the levels and every field outside a run: no line changed (the diff touches only the five files above).
- Texts: no ARB key, block, Shown line, "Arnaud:" or "History:" line touched. runTooManyDecimals (TX505) is still reachable (see 1), its Text and Shown line stay true: the Shown line says "a number field whose typed text has more decimals than the field takes", which still happens for a field of another count and for a text stored before. TX195 (levelsNumberTooManyDecimals, the editor of the levels) is unchanged and true. No sentence of either is now false.
- The earlier test changed (run_fields_round_test.dart, "too many decimals", first test): it typed "9.111" in a field of 2 and expected the refusal, exactly what FU9 changes. It now starts from a stored "9.111" and keeps every assertion except the save of the typed text (nothing is typed any more). Not a weakening: the behaviour it pinned is the one his yes replaces, and the new file pins the new one.
- Readings: the cut is built only for a field of 2 decimals, never for 0 or 1 (the check's list of wider readings, FU9). REQUIREMENTS.md has no FU9 sentence and no W27 sentence at b630782 (grep "something around it": 0); the tests quote W27 from docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md line 128 and U3 from docs/step-7/questions-for-arnaud.md (line 181 today; the comments cite the line that starts with "U3.", not a number). FU9 is at line 87, his "yes" at line 89.
- The test of the note (13.004, an invented limit "above 13") exists, as the brief asks; the limit is marked INVENTED.
- The tie test and the draft-mark test: untouched, and green in the check.

## 9. FOR THE DEVICE TESTER

- On the Sidewinder checklist, a millivolt reading (R11, column MV): type 10.2399: the third and fourth decimals do not appear; the field shows 10.23; leave it: no line under it. With a comma keyboard, 9,999 gives 9,99.
- Type 13.004 in R11 MV of a cell: 13.00 kept, and NO red box under it once the field is left (the shipped limit is "critical when above 13 mV"); type 13.019: 13.01 and the red box.
- Type " 10.2" (space first) and "10.2 mV": kept as typed, "not a number yet" line once left.
- Paste "-13.004" in a millivolt field (S2): today it becomes 13.00 with no message; report what you see.
- On a real Android keyboard (Gboard, and a Samsung keyboard if one is at hand), type 10.2399 fast, then move the cursor inside the decimals and type a digit (S5, S6): the field must never show more than 2 decimals, the cursor must stay usable, no double digits or lost characters.
- Levels screen: 9.123 in a level is still refused with "At most 2 decimals."

## 10. What I did not review

- No device run, no Android build.
- The other rounds of the workflow (A, B, E) and their files.

## 11. Questions for Arnaud

None.
