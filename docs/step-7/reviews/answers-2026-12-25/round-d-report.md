# Round D (FU9, extra decimals): implementer's report

## A sentence that the code proved FALSE

- The map (`map-of-the-code.md`, FU9, item 2): "`runTooManyDecimals` leaves the five ARB files and its block". FALSE: two paths still show it, so it stays as it is, with its block TX505:
  1. a field of a run whose checklist file gives a number of decimals other than 2 (`maxDecimals` of the format, `lib/data/format/model_decoder.dart` L1061 and `format_parts.dart` L818; read at `lib/ui/run/run_fields.dart`, `_maxDecimals`): his words name "2 decimal" only, so such a field refuses as before, with this text (held by tests at 0, 1 and 3 decimals);
  2. a text stored with too many decimals BEFORE this round, in a run in progress or a closed run / History: it is stored with no number and judged missing, and the text says so truthfully (held by the corrected test of `run_fields_round_test.dart`, and by its closed-run test).
- The brief: "a number with a space, a unit, a sign or anything around it is still refused". True for a space, a unit and a `+`. A `-` is NOT "around" the number in a field that takes negatives (every field of a run except a millivolt field, decision D61 (c)): "-9.999" there is a correctly formatted number and is cut to "-9.99". In a millivolt field the `-` cannot be typed at all (formatter `deny('-')`, unchanged). Listed under "Decisions taken".
- Verified true in the map: the refusal at `typed_decimal_parser.dart` L183-186 (at 779d542); the run field at `run_fields.dart` L366-384; ARB L3439; `app-texts.md` L3948; "a field that takes fewer than 2 decimals ... none ships": `assets/checklists/sidewinder.json` has no `maxDecimals` (grep: no line), so every shipped run field takes 2 (decision D21, `runFieldDefaultDecimals`).
- Note: the sentence W27 ("A number typed with something around it ... is refused and a message is shown.") is NOT in REQUIREMENTS.md at 779d542 (grep "something around it": 0); round A writes it. My tests quote it from `docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md` L128, with his U3 words.

## tools/check.sh

- First, on 779d542 before any edit: exit 0. Unit tests `16:02 +8756 ~1: All tests passed!`; integration on Linux `03:06 +10: All tests passed!`, `PASS`, `exit 0`.
- Last, on b630782 with a clean tree: exit 0. Unit tests `10:26 +8774 ~1: All tests passed!` (+18: 6 parser tests, 12 widget tests); integration `02:08 +10: All tests passed!`, `PASS`, `exit 0`. No rerun was needed (the known hang of sub_steps_test did not happen).
- `python3 -I tools/gate.py M0`: last line `M0: 19 requirements, 0 not proven`, exit 0. The parser itself is not changed (a new function beside it), so `test/core/numbers/research_cases_test.dart` is untouched and passes in the check.

## Where

- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-3
- Branch: answers25-d-decimals (created from 779d542)
- Commits: b630782 "FU9: a field of a run that takes 2 decimals cuts the extra decimals of a correctly formatted number, with no message"
- `git status --short`: empty
- `GIT_OPTIONAL_LOCKS=0 git diff --stat 779d542 HEAD`:

```
 lib/core/numbers/typed_decimal_parser.dart       |  55 +++++-
 lib/ui/run/run_fields.dart                       |  65 ++++++-
 test/core/numbers/typed_decimal_parser_test.dart |  69 ++++++++
 test/ui/run/run_fields_cut_decimals_test.dart    | 208 +++++++++++++++++++++++
 test/ui/run/run_fields_round_test.dart           |  26 +--
 5 files changed, 404 insertions(+), 19 deletions(-)
```

## Letter D (FU9): done, b630782

What is built:
- `lib/core/numbers/typed_decimal_parser.dart`: new pure function `cutExtraDecimals(text, maxIntegerDigits, maxDecimals, allowNegative)`: returns the text cut to `maxDecimals` decimals only when `parseTypedDecimal` refuses it for `tooManyDecimals` alone and the cut text is accepted; else null. The characters are kept as typed (the comma stays a comma); digits are dropped, never rounded. `parseTypedDecimal` is unchanged; its comment "This is not decided ... until Arnaud answers question U3" is replaced by his answer.
- `lib/ui/run/run_fields.dart`: constant `runFieldDecimalsCutSilently = 2` (his words, U3 and FU9, quoted in its comment; kept apart from `runFieldDefaultDecimals`, an engineering rule of D21); a private `TextInputFormatter` `_CutExtraDecimals` added to `RunNumberField` only when the field takes exactly 2 decimals. The cut happens as the diver types or pastes, before `onChanged`: the field never holds the longer number, the save stores the cut number with no text, and the rules judge what is stored.
- The run's number fields: every decimal field of a run is `RunNumberField` (built at `lib/ui/run/run_rows.dart` L149, L1074, L1385); the duration field (`run_duration_field.dart`) takes whole numbers only (`FilteringTextInputFormatter.digitsOnly`, L329). The level editor (`lib/ui/levels/level_dialog.dart`) is not touched (held by `test/ui/levels/levels_screen_test.dart` L491: "9.123" still gives `levelsNumberTooManyDecimals`).

Tests:
- `test/core/numbers/typed_decimal_parser_test.dart`, group "cutExtraDecimals (U3, FU9)", 6 tests: his example 10.2399 -> 10.23; 9.999 -> 9.99 and 9,999 -> 9,99 (never rounded); texts already within, or not a number yet, give null; U3: " 10.2399", "10.2399 ", "10.2399mV", "10.2399 mV", "+10.2399", two marks, a letter: null; a refusal before the decimals (too many integer digits, a `-` not allowed): null; the number of decimals is the caller's (0, 1, 3).
- `test/ui/run/run_fields_cut_decimals_test.dart` (new, Apache header written), 12 tests: FU9 his example on a field of the default 2 decimals: shows 10.23, saves `10.23, null`, no message after leaving, "10.2399" never saved; 9.999 -> 9.99 and 9,999 -> 9,99; a third decimal typed after 10.23 is dropped and nothing new is saved; a millivolt worksheet field: 13.004 kept as 13.00, and the note of the check (FU9, item 4) stated: with an INVENTED limit "above 13", `boundRaises` (lib/rules/limits.dart) does not raise on the kept 13.00 and would on 13.004; a file that gives `maxDecimals: 2` cuts too; U3 and W27: " 10.2399", "10.2399 ", "10.2399 mV", "+10.2399" kept as typed, saved with no number, "not a number yet" shown; fields of 1, 3 and 0 decimals: refused as before with `runTooManyDecimals`.
- An existing test corrected in its wrong lines: `test/ui/run/run_fields_round_test.dart`, group "too many decimals", first test. It TYPED "9.111" in a field of 2 decimals and expected it kept as typed with "too many decimals": that is exactly what FU9 changes. It now starts from a run that holds the text "9.111" stored before the cut (the path that still shows the text), and keeps every one of its assertions (text kept, `runTooManyDecimals('2')` shown, `runNotANumber` not shown, then "9," says "not a number yet"); the assertion on the save call of the typed text left with the typing (the run is now given the text, nothing is typed). Its name says so.

Faults tried (each restored from HEAD, `git status --short` empty after):
1. The formatter not added (`if (false && _cutsExtraDecimals)`): the 5 FU9 widget tests fail.
2. The cut for every number of decimals (`_cutsExtraDecimals => true`): the 3 tests of fields of 0, 1, 3 decimals fail, and the old round test of one decimal.
3. `cutExtraDecimals` without its last check (returns the cut always): the parser test "a refusal that comes before the decimals is not cut" fails.
4. One digit too many kept (`mark + 2 + maxDecimals`): 3 parser tests and the 5 FU9 widget tests fail.
5. The formatter trims spaces before cutting: the U3/W27 tests " 10.2399" and "10.2399 " fail.

## Texts and blocks of the sheet

None touched. No ARB file, no block, no reading copy changed.
- `runTooManyDecimals` (TX505): still reachable (see the first section), so it stays as it is. Its Text stays true where it is shown. Its Shown line ("a number field whose typed text has more decimals than the field takes ...") stays literally true: in a field of 2 decimals the field's text never holds more than 2 decimals of a correct number now; it does in a field of another count and for a text stored before. Nothing false; left unchanged with his ok.
- TX195 (`levelsNumberTooManyDecimals`, "At most {count} decimals."): the editor of the levels, unchanged by this round: no sentence of it is false.

## What a diver sees, before and after

- Before: in a run field, typing 10.2399 kept "10.2399", showed "Too many decimals: this value takes at most 2 after the decimal mark. Kept as typed, and counted as missing." once the field was left, and the value counted as missing.
- After: the third and fourth decimals do not appear as they are typed (or a pasted 10.2399 becomes 10.23 at once); no message; 10.23 is saved and judged. " 10.2", "52 mV", "+10.2" are refused as before ("not a number yet" line). A run started before this build that holds "9.111" still shows it with the "Too many decimals" line until the diver edits it, then it is cut.

## FOR THE DEVICE TESTER

- Start a checklist on the Sidewinder; in a millivolt reading type 10.2399: the field shows 10.23, no message once left. Type 9,999 with a comma keyboard: 9,99.
- Type " 10.2" (space first) or "10.2 mV": still kept as typed with the "not a number yet" line.
- Paste 13.004 in a reading: 13.00 shown; the judgement under it is that of 13.00.
- Levels screen: typing 9.123 in a level still refuses with "At most 2 decimals." (unchanged).

## Decisions taken (D20)

1. The cut happens AS THE DIVER TYPES (an input formatter), not when the field is left: the diver never sees a number other than the one stored, also while the field has the focus.
2. "A field that takes 2 decimals" = the decimals of the field as the field already computes them (the file's `maxDecimals`, else D21's 2). A file that gives 2 cuts; a file that gives another count refuses as before.
3. A `-` in a field that takes negatives is part of a correctly formatted number (the parser already accepts "-9.99" there): "-9.999" is cut to "-9.99". A `+`, a space, a unit stay refused.
4. A text stored before this build with extra decimals is not rewritten on opening: it stays a text with no number, judged missing, with its message, until the diver edits it (no silent write the diver did not make).
5. The cut keeps the diver's characters (his decimal mark, his leading zeros); with 0 decimals allowed the mark goes too (the function is general; the field uses it only at 2).

## What I did not do

- No ARB, sheet, reading copy, schema or checklist format change; no REQUIREMENTS.md change (W27 is written by round A).
- The level editor and every non-run field: unchanged, as asked.
- No device run, no Android build.

## Shared files

None needed.

## Questions for Arnaud

None (diving content). Already asked and not asked again: none of FU12 to FU18 concerns this round; the cut for fields of 0, 1 or 3+ decimals (question 10 of the check) is moot today: no shipped field has one.
