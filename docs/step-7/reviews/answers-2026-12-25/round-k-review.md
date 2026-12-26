# Review 1 of round K (answers of 2026-12-25): the fields of a run

Reviewed: branch answers25-k-fields, commits ef391df..3006e59 (2af002d, 3006e59), read in my own worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7f56b40c-9bb-4, detached at 3006e59 (git rev-parse --show-toplevel and --short HEAD checked). Diff: lib/ui/run/run_fields.dart, test/ui/run/run_fields_minus_test.dart (new), test/ui/run/run_fields_test.dart, test/ui/run/run_fields_units_real_test.dart (new). No ARB file, no content sheet, no reading copy, nothing under input_data/, docs/ or lib/l10n/ (git diff --stat ef391df..3006e59 on those paths: empty).

## A sentence of the implementer's report that the code proved false (first)

1. Report, decision 2 and section (a): a minus typed in a millivolt field "is undone, and nothing else is done to it: the key saves nothing". FALSE when the minus is typed over a selection. Probe P4: the field holds a saved 13.00, the diver selects the "3" and types a minus: the field shows "1.00" and saves the number 1.00 (fake call: saveNumber with number 1.00, text null, unit mV). The key deleted the selected digit and stored a reading nobody typed. This is NOT new: the deny formatter of decision D61 (c) did exactly the same before the round, so it is not a regression, and D132 (e) changes D61 (c) "for a paste only". But the brief said to keep the typed behaviour "unless it also stores a number the diver did not type", and this path does. See "Should be corrected", S1.

Every other claim I checked held: the five pastes, the paste over a selection, "-13.004" says "Not a number yet" not "Too many decimals", the negative zero of a cut, the units of the shipped run (m, bar, mV, %, h, V, kg in Metric; ft, bar, mV, %, h, V, lb in Imperial, plus one number field with no unit), the gates, the check counts, the order of the steps not mattering in a millivolt field.

## Verdict

merge.

Nothing of the "do not merge yet" list is hit: no pasted text with a minus is stored as a positive number in any field of a run (every unit of the shipped run probed, Metric and Imperial, pasted and typed, with and without extra decimals); no number accepted before is refused; the cut of round D is unchanged (10.2399 to 10.23, 9.999 to 9.99, 13.004 to 13.00, in the millivolt field, the percentage field and every unit of the shipped run, pasted and typed key by key); a negative zero MADE BY THE CUT is shown as 0.00; the editor of the levels, the field of hours and minutes and every field outside a run are not in the diff; no text, block, Arnaud: or History: line is touched; the tie test and the draft-mark test are untouched and green; the one earlier test edited (run_fields_test.dart, D61 (c)) keeps every assertion and only types the minus and the 9 as two keys, because one edit of "-9" is now a paste, refused by design (held by the new file).

One point the main session may read otherwise: the list says "a negative zero shown while zero is stored". A "-0.00" (or "-0", "-0.0") typed or pasted EXACTLY, with no cut, is still shown with its minus while 0.00 is stored, also after the field is left (probes P6, P7). The brief's (c) asks only for "a number cut to a negative zero", the implementer says so (his decision 4 and "What I did not do"), and round D's review S3 noted that typing "-0.00" did this before round D. I read the list item as the item (c) and did not block on it; it is S2 below.

## tools/check.sh

Run once, first, in my worktree at 3006e59 (TMPDIR in my scratch folder), in the background, no file changed while it ran.
- git status --short before: empty. After: empty.
- Unit and widget tests: "07:42 +8885 ~1: All tests passed!" (8885 passed, 1 skipped). No TimeoutException (the known hang of sub_steps_test.dart did not happen).
- Integration on Linux: "02:49 +10: All tests passed!", then "PASS".
- Exit code: 0.
- python3 -I tools/gate.py M0: "M0: 22 requirements, 0 not proven", exit 0.
- python3 -I tools/gate.py M5: "M5 CHK-32: NOT PROVEN", "M5: 30 requirements, 1 not proven", exit 1, as before (CHK-32 waits for FU13). "M5 FIELD-67: 2 test file(s): test/ui/run/run_fields_test.dart, test/ui/run/run_fields_units_real_test.dart".

## Must be corrected before the merge

None.

## Should be corrected (later)

S1. A minus typed over a selection in a millivolt field deletes the selection and saves what is left (probe P4: 13.00, "3" selected, minus typed: 1.00 saved). Pre-existing (the deny formatter did it), but it contradicts the doc comment of _RunNumberInput ("so the key saves nothing", lib/ui/run/run_fields.dart, the comment above the class, about line 625) and the report. Correction: in _RunNumberInput.formatEditUpdate (lib/ui/run/run_fields.dart lines 654 to 662), when the edit puts in minus signs only, return oldValue (the text and the selection as they were before the key) instead of newValue with the minus cut out; a typed minus then never changes the field. One widget test: "13.00", the "3" selected, a minus typed: the field still shows 13.00, nothing saved.

S2. A negative zero typed or pasted exactly ("-0.00", "-0", "-0.0", no extra decimal) in a field that takes negative numbers stays shown with its minus while 0.00 (0, 0.0) is stored, also after the field loses the focus (probes P6 and P7). It reads "0.00" only when the run is opened again. Correction (round D review S3, its second option): in _showStored, when the field loses the focus and its text parses to a zero written with a minus, show the stored number; that acts only on leaving, so typing "-0.5" still works. One test per form.

S3. A minus typed key by key before the digits in a millivolt field ("-", "1", "3") still gives 13, saved as the number 13 (probe P5: "-13" gives 13, "-13.004" gives 13.00; probe U on the millivolt field of the shipped run, Metric and Imperial: "-13.004" typed gives 13.00 saved). This is what D61 (c) did and what D132 (e) keeps ("for a paste only"); the implementer reads it as "a number the diver typed and sees" (his decision 2). It is still a path where a source holding -13 becomes a stored 13, by keys instead of a paste. The keyboard asked for has no sign key (signed: false), so it needs a hardware keyboard or a keyboard that ignores that flag. Engineering recommendation for the main session (not a question for Arnaud, D20): treat a typed minus like a pasted one in a field that takes no minus sign (kept as typed, "Not a number yet", counted as missing); that closes the last path, and the formatter no longer has to tell a key from a paste. The device tester should say whether the shipped keyboard can type a minus at all.

S4. The helper _numbersSaved of test/ui/run/run_fields_minus_test.dart (lines 110 to 114) never returns anything: it keeps the saves that do NOT contain ", null, ", but a save of a number also contains ", null, ", its typed text being null (the fake writes "saveNumber(41, fixture.R11, fixture.C1, AboutCell[101], 13.00, null, RunUnitOfFile[FormatUnit.millivolts])"). Probe P0: on a real save of 13.00 it returns an empty list. So its uses (lines 136 and 230) assert nothing. The tests still hold through their other line (runs.calls.last or runs.calls.single contains ", null, " followed by the text), and my faults F1 and F3 were caught by those. Correction: test the number part of the call, for example split the call on ", " and keep the calls whose fifth part (index 4) is not "null"; check the helper once on a planted number save.

S5. The cursor after a dropped negative-zero minus is held only at the end of the text: my fault F7 (the cursor no longer moved back by one) passes every test, the clamp to the length hides it when the cursor is at the end. Harmless today. Correction (optional): one test that cuts a negative zero with the cursor inside the text.

S6. Edge, noted only: a whole-text replacement "-13.00" over "13.00" that arrives with a COLLAPSED old selection is read as a typed minus and dropped: the field keeps 13.00 and saves nothing (probe P2). A real paste over a selected text carries the selection and is refused as it should be. Only a keyboard that replaces the whole text without a selection reaches P2; it never stores a new number, it leaves the earlier one. For the device tester.

## My probes, case by case

Written in my worktree (two files under test/ui/run/), run with flutter test, then deleted. A real-database probe I prepared (the text "-13.00" saved through the real repository and read back) was NOT run: writing its file was refused by the permission system of this session. The round does not touch the database: the field hands the repository the same pair (no number, the text) as for any refused text (decision D61 (b)), which the existing repository tests hold; the shipped run itself was read from a real database in probe U.

Fixture (fake repository, run_fixtures.dart): millivolt field fixture.C1 position 1; percentage field fixture.V8.
- P0: _numbersSaved on a real number save: empty (S4).
- P1, millivolt field, PASTED; each kept exactly as pasted, saved as a text with no number, "Not a number yet" once left, never "Too many decimals": a U+2212 minus then 13.00; an en dash then 13; "- 13"; "13.00-"; "--13"; "-.5"; "-13,004"; "-13.0049999"; " -13"; "-0"; "-0.00"; "1-3.00"; "-13.00 mV"; "-1-3"; "-13.00" followed by a zero-width space; "-10.2399"; "-9.999". A lone "-" pasted: field empty, nothing saved.
- P2: "13.00", then the whole text "-13.00" with a collapsed old selection: stays 13.00, nothing saved (S6).
- P3: a refused "-13.00", its minus selected, a minus typed over it: the text is the same, nothing happens, nothing saved.
- P4: "13.00", the "3" selected, a minus typed: "1.00", saved 1.00 (S1).
- P5, millivolt field, typed key by key: "13-" gives 13; "-13" gives 13; "13.004" gives 13.00; "-13.004" gives 13.00; "10.2399" gives 10.23; "9.999" gives 9.99; "--13" gives 13. No save of a number the field did not show.
- P6, percentage field, PASTED: 10.2399 to 10.23; 9.999 to 9.99; 13.004 to 13.00; -10.2399 to -10.23; -9.999 to -9.99; -13.004 to -13.00; -0.009 to 0.00 (saved 0.00); -00.009 to 00.00 (saved 0.00); -0.000 to 0.00; 0.009 to 0.00; -0,009 to 0,00; -.009 refused with "Not a number yet". Not cut, so shown with a minus while zero is stored: -0.00, -0, -0.0 (S2).
- P7, percentage field, typed key by key: "-0.009" ends "0.00" (saved 0.00); "-0.00" stays "-0.00" while 0.00 is saved, also after leaving (S2); "13-" kept, refused; "-13.004" ends "-13.00", saved -13.00.
- P8: percentage "-0.00", then a 9 typed after the mark: cut to "-0.90", saved -0.90, cursor at 4.
- U, the SHIPPED Sidewinder run read from a real database seeded from assets/checklists (RunsFixture), its view on the run screen through the fake, under Metric and Imperial; one field of each unit on the screen (Metric: m, bar, a number with no unit, mV, %, h, V, kg; Imperial: ft, bar, no unit, mV, %, h, V, lb). Pasted "-13.00", "-13.004", "13.004", "10.2399", "9.999", "-0.009", "-9.999", "13-5"; typed key by key "-13.004" and "-0.009". Only the millivolt field refuses the minus: there every pasted text with a minus is kept and saved with no number (asserted), 13.004 to 13.00, 10.2399 to 10.23, 9.999 to 9.99; typed "-13.004" gives 13.00 (S3). Every other unit stores a pasted negative as the NEGATIVE number (-13.00; -13.004 cut to -13.00; -9.999 to -9.99), "-0.009" shown 0.00 and saved 0.00, "13-5" refused. Nowhere did a pasted minus become a positive number.

## My faults and what caught each

Each planted in lib/ui/run/run_fields.dart, the field test files run (run_fields_minus_test, run_fields_test, run_fields_cut_decimals_test, run_fields_round_test, plus run_fields_units_real_test and four_cells_test for F1 to F5), the file restored from a copy (cmp equal; git status empty at the end).
- F1, the field's parser takes a minus in a millivolt field (line 388, allowNegative true): caught by 3 tests of run_fields_minus_test.dart (S2 "-13.00", "-9", and "-13.00" pasted over 13.00).
- F2, every negative number cut loses its minus (line 670 made true, so "-9.999" is shown and saved as 9.99): caught by 2 tests (the percentage "-9.999" test and "-0.019" of S3).
- F3, a typed minus strips every minus of the text (line 659): caught by 1 test (a minus typed in front of a refused "-13.00").
- F4, the percentage field refuses the minus too (line 287): caught by 5 tests (the percentage group, three of S3, the D61 (c) test of run_fields_test.dart).
- F5, the field's parse takes a number followed by "bar" (line 385): caught ONLY by the two runs of the new run_fields_units_real_test.dart; the fixture loop of FIELD-67 has no bar. The new test earns its place.
- F6, the negative-zero test forgets the comma (line 670): caught by 1 test ("-0,009").
- F7, the cursor not moved back after a dropped negative-zero minus (line 673): NOT caught (S5).

## FOR THE DEVICE TESTER

On a phone with the package of this round, Sidewinder run, R11 (a millivolt cell, millivolts in air):
- Look at the keyboard the field opens: does it have a minus key? (The field asks for no sign key.) If it has one, type "-", "1", "3": today the field shows 13 and saves it (S3); say what you see.
- Copy "-13.00" from a notes application and paste it into the empty field: the field must show "-13.00"; once left, "Not a number yet: kept as typed, and counted as missing." under it.
- Type 13.00, select all, paste "-13.00": the same result. Then, with the cursor at the end of a saved 13.00 and no selection, paste "-13.00" from the keyboard's clipboard suggestion (Gboard): say what the field shows (S6).
- With a saved 13.00, select only the "3" and type a minus (if the keyboard has one): today it gives 1.00 (S1).
- R13 (a percentage): type "-0.009": "0.00" with a usable cursor. Type "-0.00" exactly and leave the field: today it stays "-0.00" (S2).
- R13: "21 %" and "21%"; with Imperial chosen, "21 ft" at R4 and "21 lb" at R24: each kept as typed, with the line once left.

## What I did not review

The real-database probe (not run, see above). A device run. The Android keyboard behaviour (composing ranges, clipboard suggestions). Round D's S4 to S6 and the field of hours and minutes (not in the brief).

## Questions for Arnaud

None.
