## M2 wave 1, checklist file format: second correction round

All five points are done and committed, and `tools/check.sh` exits 0. One finding needs your decision: the fixture sample-unit.md still does not decode whole, because of a different refusal that no sheet check backs (Question 1 below).

### tools/check.sh
Run on the final tree (16739cf), **exit 0**. Its last lines:
```
test report: 30 suites, 1 skipped test(s), 1 allowed
coverage: 3089 of 3089 lines = 100.00% (minimum 85%), 44 files under lib/, 6 excluded
== integration tests on the Linux target
✓ Built build/linux/x64/debug/bundle/universal_ccr_checklist
00:03 +2: All tests passed!
PASS
```
- The first run, on 80a324c, also exited 0 with the same last lines. It includes the Linux integration tests.
- `flutter test test/data/format`: `+304: All tests passed!`
- `dart analyze lib test`: "No issues found!"
- `python3 -I tools/gate.py M2`: "M2: 16 requirements, 9 not proven". This is unchanged from the review: the 9 belong to the database task and the second wave.

### Commits
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_99638254-8b2-2
- Branch: worktree-wf_99638254-8b2-2. Started from 12942cc.
- 80a324c "M2, first wave: rules between two answers accepted as the sheets accept them; the classes refuse what the decoder refuses"
- 16739cf "M2, first wave: the real cases test cites why Limit V3: none is left out" (a comment only)
- `git status --short`: empty.

### The points
Each mutation was run in a copy of the worktree in my scratchpad, without `.git`. The copies are deleted.

**1. B1.**
- **Removed from the decoder:** the six refusals of a rule between two answers, with their message identifiers (`ruleOnPrintedColumn`, `ruleSameColumn`, `ruleColumnUnits`, `ruleColumnToleranceUnit`, `ruleUnits`, `ruleToleranceUnit`) and their six malformed cases. The unused `_columnUnit` went with them.
- **What stays refused for a rule:** only what FORMAT.md check 30 refuses (`ruleColumnMissing`, `ruleValueMissing`, `ruleFirstNotOnRow`). `rulesNotPrintedTable` also stays: FORMAT.md check 3 (`rule-printed-table`) backs it.
- **Tests:** the six cases are now in the test group "accepted today, to decide" (format_decoder_test.dart) and in the specification's table of that name. The rule paragraph of the specification now cites check 30. It also says that a tolerance always has a unit, quoting the FORMAT.md grammar `more than <number> <unit> from`.
- **"Refused by the decoder and by no check of the sheets"** keeps the limit in another unit than its value. It also gains one entry, see Decisions taken.
- **New test in real_cases_test.dart:** `sampleUnitRulesJson()` holds W2 and the line 88 rule (C3 in mV against C4 in %). It holds R7, with V2 in bar, V3 in V and the four rules of lines 227 to 233. It also holds an invented printed table, W3, with two unitless columns and a tolerance in an invented unit. The file decodes without error and encodes back to the same JSON.
- **Proof:** with the 12942cc `model_decoder.dart` and `format_error.dart` put back, `format_decoder_test.dart` gives `+59 -6` (all six "accepted today" cases fail). `real_cases_test.dart` gives `+3 -1`: the new test fails with `ruleColumnUnits`, `ruleColumnToleranceUnit` ("The tolerance is in bar, but the columns are in no unit."), `ruleUnits` and `ruleToleranceUnit`.

**2. `LoadedModelFile`.**
- The constructor now throws an `ArgumentError` when the origin is not `shipped` and the file holds a sheet. It is no longer `const`.
- Test: "only a file read as shipped keeps its sheet, so nothing else can say "sealed"".
- Proof: with the check disabled, the result is `+64 -1` and that test fails.

**3. The classes refuse what the decoder refuses.**
- `LocalizedText({})` throws.
- `FormatFile` (no longer `const`) throws for a default language outside `formatLanguages`. It also walks every text it holds, through `props` (it runs after the subclass fields are set), and throws for a text without the default language. So no text without it is left for the specification sentence to name.
- A question named twice throws, through one helper, `uniqueQuestions`, used by the four classes that hold questions.
- The specification's round-trip sentence lists these cases.
- Proof, each mutation giving `+64 -1` with its own test failing:
  - empty check off: "a text has at least one entry" fails;
  - language check off: "a file has a default language of the format…" fails;
  - text walk off: the same test fails;
  - duplicate check off: "a question is named once in each list of questions" fails.

**4. Numbers test (pure_dart_test.dart).**
- It now reads `Rule:` lines, removing the identifiers `V<n>` and `C<n>` first.
- A number written with a leading point, such as ".18", is also looked for as "0.18".
- Proof: "// 0.18" added to format_values.dart fails the new test ("0.18 in lib/data/format/format_values.dart") and passes the 12942cc test.
- Proof: a line "- Rule: warning when V2 more than 4321 bar from V3" added to the copy's sidewinder.md, with "4321" in lib, fails the new test and passes the old one. docs/content has no `Rule:` line today.

**5. The reason given for the bound of 40.**
- The sentence is corrected in format_values.dart and in the specification: the bound is not derived from the 64-bit integer, because `0.0…1` fits at its own scale whatever its length.
- Checked with `ExactDecimal.parse('0.'+'0'*n+'1').fitsScaledInt(n+1)`: true at 41, 103 and 1003 characters.
- The bound itself is unchanged. No mutation applies to a sentence.
- A new test pins the bound: 40 characters is read, 41 is refused with `decimalTooLong`. With the bound set to 41, that test fails, with two others (`+218 -3`).

### Decisions taken
1. The new test transcribes only W2 (C3, C4), R7 and the `Fills` of R12. The `Shown` line of C3 is left out, and so is `Limit V3: none`, because the specification's Limits table requires `printed` with `"none": true`.
2. **A refusal outside B1 was found and is left in place:** the decoder refuses `shown` on a part filled by the diver (`diverPartComputed`, format_parts.dart).
   - FORMAT.md "Part" gives `Shown` as required "when filled `by the application`", without "and only then" (which `Formula` has).
   - `python3 -I -B tools/content/sheet.py check tools/content/tests/fixtures/sample-unit.md` exits 0, and its C3 is filled by the diver with `Shown: 1 decimals, rounded`.
   - It is not in my list, so I did not remove it. I added it to "Refused by the decoder and by no check of the sheets", where the limit no longer stands alone.
3. A tolerance with no unit still cannot be written: `"unit": null` is refused, as before. The sheet grammar always writes a unit on a tolerance, so the unitless test uses an invented unit.
4. The text walk is put in the `FormatFile` constructor, so it covers all three files.
5. **For the database task and the second wave:** `LoadedModelFile`, `ModelFile`, `CellTypesFile` and `AppTextsFile` are no longer `const` and can now throw.

### Questions for Arnaud
1. `shown` on a part or column filled by the diver: should the sheet check refuse it, or should the decoder accept it? This is the same kind of conflict as B1: today sample-unit.md, which the sheet check accepts, cannot be written whole in the format.
2. How does a table whose columns hold no unit write its tolerance? The FX CCR "PO2" table prints "+/- 0.05" with no unit (docs/step-1/templates/fx-ccr.md, S1.5), but the sheet grammar requires a unit on a tolerance.
