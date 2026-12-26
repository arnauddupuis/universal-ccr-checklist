# Round K of his answers of 2026-12-25: the fields of a run (implementer)

## A sentence that the code proved false or incomplete (first)

- The brief, (a): the field "shows the line it already shows for a text that is not a number it can take". For "-13.004" (a minus AND extra decimals) the line the code already gave was NOT that line: the parser checks the decimals before the sign (lib/core/numbers/typed_decimal_parser.dart, the order of the refusals: `tooManyDecimals` comes before `negativeNotAllowed`), so the field would have said "Too many decimals: ...", and cutting the decimals would still not have made it a number. I made the field say runNotANumber for any text with a minus in a field that takes no minus sign (decision 3 below). The parser is unchanged.
- Wider than the brief, found in the code: the old `FilteringTextInputFormatter.deny('-')` also turned a minus INSIDE a pasted text into a different positive number ("13-5" pasted became 135, saved, with nothing said). The new formatter refuses it too (a test holds it).
- Everything else I checked held: the map's run_fields.dart description, round-d-review S1 to S3 (I reproduced S1's two orders, S2 and S3 before changing the code: the old test "-9" in a millivolt field saved 9), round-h2-review point 1 (no test typed a "%"), `run_duration_field.dart` line 329 `FilteringTextInputFormatter.digitsOnly` (not touched).

## tools/check.sh

First run, on ef391df before any edit: the known hang of `test/ui/run/sub_steps_test.dart` ("TimeoutException after 0:10:00.000000: Test timed out after 10 minutes", one FIELD-16 test). I stopped that run (killed its processes in my worktree, nothing else) and ran it again, with no file changed:
- `07:12 +8865 ~1: All tests passed!`
- integration on Linux: `03:16 +10: All tests passed!`, `PASS`, `exit 0`.

On my last commit 3006e59, tree clean (`git status --short` empty before and after):
- `09:28 +8885 ~1: All tests passed!` (8885 passed, 1 skipped: 20 more than at ef391df)
- integration on Linux: `02:15 +10: All tests passed!`, `PASS`, `exit 0`.
- No TimeoutException in that run.

Gates on 3006e59:
- `python3 -I tools/gate.py M0`: `M0: 22 requirements, 0 not proven`, exit 0 (as before).
- `python3 -I tools/gate.py M5`: exit 1, `M5 CHK-32: NOT PROVEN`, `M5: 30 requirements, 1 not proven` (as before: CHK-32 waits for FU13). FIELD-67 is now `2 test file(s): test/ui/run/run_fields_test.dart, test/ui/run/run_fields_units_real_test.dart`.

## Where

- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7f56b40c-9bb-2
- Branch: answers25-k-fields (created from ef391df)
- Commits:
  - 2af002d: (a), (b), (c), and the "%" lines of (d)
  - 3006e59: (d), the units of the shipped run
- `git status --short`: empty.
- `GIT_OPTIONAL_LOCKS=0 git diff --stat ef391df HEAD`:

```
 lib/ui/run/run_fields.dart                  | 117 +++++++++--
 test/ui/run/run_fields_minus_test.dart      | 311 ++++++++++++++++++++++++++++
 test/ui/run/run_fields_test.dart            |  18 +-
 test/ui/run/run_fields_units_real_test.dart | 186 +++++++++++++++++
 4 files changed, 611 insertions(+), 21 deletions(-)
```

No ARB file, no content sheet, no reading copy, no schema, no checklist format, no REQUIREMENTS.md change.

## Each letter

### (a) A text pasted with a minus in a field with no negative number: DONE (2af002d)

What I built (lib/ui/run/run_fields.dart, `_RunNumberInput`):
- In a field that takes no minus sign (`refusesMinus`: a millivolt field, decision D61 (c)), the formatter finds what the edit put in. That is what replaced the selection of the old value when the new text reads so; else the part between the start and the end the two texts share.
- An edit that puts in minus signs ONLY (a minus key typed) is undone, and nothing else is done to it: the key saves nothing.
- Any other edit that brings a minus goes on as it is. That covers a paste of "-13.00", a paste over a selection, and a minus inside a pasted text. The parser refuses the text. It is saved as a text with no number, so it counts as missing. Once the field is left, the field shows runNotANumber (TX457, existing, with his ok, not changed).
- `_notANumberText`: a text with a minus in such a field says runNotANumber also when it has extra decimals (see "false" above). The same function serves the read-only field of a closed checklist.

A minus TYPED key by key: what happened before, and what is kept.
- Before: `FilteringTextInputFormatter.deny('-')` dropped every minus of every edit, so a typed minus never showed and saved nothing.
- KEPT: the minus key is dropped as it is typed, and that key saves nothing.
- The one change: a typed minus no longer removes a minus that the text already holds. Example: in front of a refused "-13.00", the typed minus is dropped and "-13.00" stays refused. With deny-all, it would have become 13.00, a number nobody typed.
- What D61 (c) protects is kept: no negative number is ever stored in a millivolt field. A refused text stores no number at all.
- Typing "-", then "1", "3" gives 13: the minus never shows, and the field shows 13, digit by digit, as typed. I read that as "a number the diver typed and sees", so it is kept (decision 2).

A field that takes negative numbers is unchanged: there is no minus step, only the cut.

Tests, all in test/ui/run/run_fields_minus_test.dart (new), groups "S2", "a minus TYPED" and "a field that takes negative numbers":
- Pasted in the millivolt field of the fixture: "-13.00", "-13.004", "-9", "13-5" and "-0.009". For each: kept as pasted, only text saves (no save with a number), runNotANumber once left, not "Too many decimals".
- "-13.00" pasted over a whole saved 13.00.
- A stored text "-13.004": runNotANumber.
- A minus typed into an empty field: nothing saved. Then a 9: 9 saved.
- A minus typed in front of a saved 13.00: nothing saved.
- A minus typed in front of a refused "-13.00": stays "-13.00". Then a 5: "-13.005" saved as text.
- Percent field: "-13.00" saved as -13.00; "-9.999" cut to -9.99; a minus typed before "-9.99" stays as typed.

The existing test I corrected:
- test/ui/run/run_fields_test.dart, "a millivolt field takes no minus sign (decision D61 (c))". It typed "-9" in ONE edit (`enterText`), which is a paste and is now refused by design.
- It now types "-" and then "9". Every assertion is unchanged: the field shows "9", the keyboard has no sign key, one save of 9, and the percent field takes -9.
- Its title says so.

### (b) The order of the two formatters: DONE, made not to matter, and held by a test (2af002d)

- The two formatters (the deny of the minus, then `_CutExtraDecimals`) are now ONE formatter, `_RunNumberInput`. There is no list order left to swap.
- Inside it, the two steps never act on the same text. In a field that refuses the minus, the cut never takes a text with a minus: `cutExtraDecimals` with `allowNegative: false` gives null for one.
- The test the review asked for: "S1: ... '-13.004' pasted stays '-13.004', refused; '13.004' pasted is cut to 13.00 (FU9), with no message".

### (c) A negative zero cut, in a field that takes negatives: DONE (2af002d)

- When the cut leaves a negative zero (every digit 0: "-0.009" gives "-0.00"), the minus goes too. The field shows "0.00", the number stored, at once and after the field is left.
- The cursor moves back by one.

Tests, run_fields_minus_test.dart, group "S3":
- "-0.009" gives "0.00"; "-0,009" gives "0,00". Both save 0.00, and the text is the same after leaving.
- Typed key by key, "-0.009" ends as "0.00" with the cursor at 4.
- "-0.019" gives "-0.01": a negative number that stays negative keeps its minus.

### (d) FIELD-67, a "%" and one unit per kind of field: DONE (2af002d, 3006e59)

- run_fields_test.dart: the FIELD-67 loop gets two more inputs, ("21 %") and ("21%"). They are typed in the field of a percentage of the fixture (fixture.V8) and in its millivolt field. No line of the loop is changed, only two entries added.
- test/ui/run/run_fields_units_real_test.dart (new): FIELD-67 quoted with `expectQuoted`.
  - It uses the SHIPPED Sidewinder run read from the REAL repository, on a database seeded from assets/checklists, under the Metric and then the Imperial setting (`store.setMeasurementSystem`). The view goes to the run screen through the fake.
  - For one field of each unit that the number fields show, it types "21 <unit>" and "21<unit>". The unit is the one the field shows beside it (`unitText`), never typed from memory.
  - Each is kept, only text is saved, and runNotANumber shows once left.
  - The test checks that the units found on the screen are exactly the units of the view's number, battery and diver-filled worksheet fields, and that "%" is one of them.
  - Found by a probe print (not committed): Metric gives m (R4 V1), bar (R5 V2), mV (R11 C1), % (R13 V8), h (R18 V12), V (R20 V14, battery), kg (R24 V17). Imperial gives ft, bar, mV, %, h, V, lb.

### Faults tried

Each was planted in lib/ui/run/run_fields.dart, then the five run-field test files were run. The file was restored from a copy, `cmp` equal.

| Fault | Result |
|---|---|
| F1: the formatters of round D back (deny every minus, then the cut) | 8 tests fail: the five pastes, the paste over a selection, the minus typed before a refused text, the S1 test |
| F2: a typed minus not dropped | 4 fail: the 3 typed-minus tests and the corrected D61 (c) test |
| F3: the negative zero keeps its minus | the 3 S3 tests fail |
| F4: the minus rule taken out of `_notANumberText` | 3 fail: "-13.004", "-0.009" and the stored "-13.004" now say "Too many decimals" |
| F5: the cut run first, then the minus step | the minus tests all PASS, as designed: the steps commute in a millivolt field. The 3 S3 tests fail only because my planting also bypassed the negative zero |
| F6: a trailing unit, "%" or spaces taken off before the parse (review H2's F5, wider) | 7 fail: "52 mV", "52mV", "21 %", "21%", both runs of the real-units test, and the U3 "10.2399 mV" test |
| F7: the selection of the edit not read (diff only) | 1 fails: the "-13.00" pasted over a selected 13.00, which would become a typed minus and leave 13.00 |

## Texts and blocks of the sheet

- None touched. No key added, changed or removed. No block, "Arnaud:" or "History:" line, no reading copy.
- runNotANumber (TX457) is the line shown for a refused pasted minus. Its Text and its Shown line ("a number field ... whose typed text is not a number, once the field has lost the focus") stay true.
- runTooManyDecimals (TX505) is still reachable: a field of another number of decimals, or a text stored before round D. Its Shown line stays as it is (decision 3).

## What a diver sees, before and after

- He pastes "-13.00" into a millivolt reading. Before: the field showed 13.00, a reading of 13.00 was saved and judged, and nothing was said. After: the field shows "-13.00". Once he leaves it, the line under it says "Not a number yet: kept as typed, and counted as missing." The value is missing and blocks the completion as any missing value does.
- He pastes "-13.004". Before (round D): 13.00 was saved, with no line. After: as above.
- He pastes "13-5". Before: 135 was saved. After: refused, with the line.
- He types a minus key in a millivolt field (the keyboard shows no sign key, `signed: false`). Before and after: nothing appears and nothing is saved.
- He types "-0.009" in a field that takes negatives (a percentage). Before: "-0.00" was shown and 0.00 stored. After: "0.00" is shown.
- A unit typed after a number ("21 %", "21%", "21 bar", "21 kg", and so on): refused, with the line, as before. Only tests are added.

## FOR THE DEVICE TESTER

- R11, a millivolt cell (column MV), on a real Android keyboard:
  - Copy "-13.00" from a notes application and paste it into the field. The field must show "-13.00". Leave it: "Not a number yet: kept as typed, and counted as missing." under it. The step must count it as missing.
  - Select all of a saved "13.00" and paste "-13.00" over it: the same result.
  - Paste "13-5": kept as typed, with the same line.
  - With a keyboard that has a minus key (a hardware keyboard, or a full keyboard if one can be chosen): type "-" into the empty field. Nothing appears and nothing is saved. Then type 9: 9 shows.
- R13 (the percentage): type "-0.009". The field must show "0.00" with a usable cursor. Leave it: still "0.00".
- R13: type "21 %" and "21%". Both are kept as typed, with the line once the field is left.
- With Imperial chosen in the settings: type "21 ft" in the planned depth of the header (R4) and "21 lb" in R24. Both are refused, with the line.

## Decisions taken (D20, engineering or presentation)

1. One formatter in place of two. It makes the order not matter (S1), and the same test the review asked for pins the result.
2. A minus typed key by key stays dropped as it is typed, as D61 (c) decided. The key stores nothing, and what the field then shows is what is saved. A typed minus removes only itself: it never removes a minus already in a refused text. A paste is told from a key by what the edit put in. It is a key only when the edit put in minus signs only; that also covers a paste of a lone "-", which stores nothing either way.
3. A text with a minus in a field that takes no minus sign says runNotANumber, even with extra decimals. "Too many decimals" would lead the diver to cut decimals, which would not make it a number. TX505's Shown line is left as it is: it describes the number with too many decimals, which "-13.004" in such a field is not. No text or block is changed.
4. The negative zero is dropped only where the CUT makes it, as the brief asks: "-0.009" becomes "0.00". A "-0.00" typed digit by digit, with no cut, is still shown as typed. Stripping it while typing would also break typing "-0.5".
5. A minus inside a pasted text ("13-5") is refused like a leading one. Dropping it would also save a number the diver's source did not hold.
6. FIELD-67 per unit is tested on the shipped run, both settings. The units are read from its view, and the test fails if a field of a unit is not found on the screen.

## What I did not do

- The field of hours and minutes (digits only; review H2 point 2): not in this round.
- A "-0.00" typed with no cut: still shows its minus while stored as 0.00 (decision 4). It is the same number.
- The parser (lib/core/numbers): unchanged. The order of its refusals is unchanged, so the level editor is unchanged.
- The number field of the shipped run that has no unit (a header value with no unit in sidewinder.json) has no unit to type. The space forms of FIELD-67 stay tested on the fixture.
- Review D's S4 to S6: not in the brief.
- No device run, no Android build.

## Questions for Arnaud

None.
