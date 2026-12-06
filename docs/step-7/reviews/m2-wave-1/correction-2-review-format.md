## Review of the second correction round: the checklist file format (M2, first wave)

**Verdict: merge.** All five points of the brief are closed, and I found no new defect that blocks the merge.

### 1. What I reviewed
- **Commit:** 16739cf, on branch worktree-wf_99638254-8b2-2. I read the whole diff `12942cc..16739cf` (80a324c and 16739cf).
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1d-fmt (detached).
- **Scope of the diff:** it touches only lib/data/format, test/data/format and docs/step-7/checklist-format.md. Nothing changed under input_data/, tools/, assets/ or docs/content.
- **Probes:** in /tmp/claude-1000/review-m2w1d-fmt-probe/. They are copies of the last reviewer's probes pointed at this checkout, plus `su.dart` (`sampleUnitRulesJson` taken from real_cases_test.dart) and `edge.dart`. For mutations I used a copy of the checkout without .git, since deleted.

### 2. Checks
- **`git status --short`:** empty before and after check.sh.
- **`tools/check.sh`:** exit 0.
  - `coverage: 3089 of 3089 lines = 100.00% (minimum 85%), 44 files under lib/, 6 excluded`
  - `00:03 +2: All tests passed!`, then `PASS`
- **`python3 -I tools/gate.py M2`:** "M2: 16 requirements, 9 not proven". This is unchanged, and the 9 belong to the database task and the second wave.
- **`python3 -I -B tools/content/sheet.py check`:** exit 0 on tools/content/tests/fixtures/sample-unit.md and on docs/content/sidewinder.md.
- **Mutation fuzz** (fuzz2.dart run whole, with `sampleUnitRulesJson` added as a sixth base): `total 69269 accepted 2532 crashes 0 rtFail 0`. No CRASH, SLOW or ROUNDTRIP line.
- **Insertion fuzz** (insert.dart, also with the sample-unit base): `inserted 89214 accepted 130 roundtrip mismatches 0`.
- **jsonschema 4.23.0, Draft 2020-12:**
  - `check_schema: OK`.
  - Decoder accepts and schema refuses: 0 of the mutants, and 0 of the 130 accepted inserted files.
  - The 14 remaining `unitMismatch` cases where the schema accepts and the decoder refuses are limit refusals (`limitUnit*`, `partLimitUnit*`). They are kept on purpose.
- **Constructor throws through the decoder** (edge.dart). Every case below comes back as an error in the list, and nothing throws:
  - default language `fr`, `de` or `xx` on the model, sealed, user, sample-unit, cell types and texts files gives `textWithoutDefaultLanguage` or `badDefaultLanguage`;
  - a question named twice in model, list, section and row questions gives `questionTwice`;
  - a draft, user and sealed file under each of the three origins never throws.
- **Not run:** rt2.dart, attack.dart and deep*.dart (this diff does not touch the scanner or the depth code). Nothing needs a device.

### 3. Points of the brief

| Point | Status | Evidence |
|---|---|---|
| B1: rules between two answers | **closed** | mine.dart: the W2 rule of sample-unit.md:88 (mV against linearity %) gives `accepted=true`. po2.dart: unitless columns with a tolerance in bar give `accepted=true` (`"unit": null` stays `mustBeString`, as the grammar `more than <number> <unit> from` wants). I put the 12942cc `model_decoder.dart` and `format_error.dart` back in a copy: the new real case test fails with 8 `unitMismatch` errors (W2, W3, and R7 rules 0 to 3), and format_decoder_test gives `+59 -6`. The only rule refusals left are `ruleColumnMissing`, `ruleValueMissing` and `ruleFirstNotOnRow` (check 30: `columns`, `values`, `first-row`), `rulesNotPrintedTable` (check 3, `rule-printed-table`) and the structural `ruleNotObject`. No `unitMismatch` or `notAllowedHere` message fires on a rule (grep of every `unitMismatch` id: limit, part limit, type, level and default rule only). |
| 2: `LoadedModelFile` | **closed** | mine.dart: `LoadedModelFile(sealed, imported) refused: ... only a shipped file keeps its sheet`. The test is at format_decoder_test.dart, "only a file read as shipped keeps its sheet". |
| 3: classes refuse what the decoder refuses | **closed** | po2.dart: a text in `fr` only in an `en` file, `LocalizedText({})` and a question named twice each throw an ArgumentError in the class, where before they were encoded and then refused. The decoder still reports them as errors (edge.dart). |
| 4: the numbers test | **closed** | In a copy, adding `// 0.18` to format_values.dart fails it with "0.18 in lib/data/format/format_values.dart" (the sheet number is `.18`, sidewinder.md:680). Adding `- Rule: warning when V2 more than 4321 bar from V3` to the copy's sidewinder.md, with `// 4321` in lib, fails it. With `// 4321` alone it passes. docs/content has no `Rule:` line today, so the Rule branch is proven only by this mutation. |
| 5: the reason for the bound of 40 | **closed** | The sentence is corrected in format_values.dart:201-206 and in checklist-format.md "Numbers". A new test reads 40 characters and refuses 41 with `decimalTooLong`. |

### 4. Findings that are new or not closed

1. **`shown` on a part filled by the diver (`diverPartComputed`, format_parts.dart:723-728) is refused, and no check of the sheets backs it.** Does not block the merge.
   - FORMAT.md check 33 says "A part filled `by the application` has a `Formula`, and no other part has one (`formula`); it has `Shown` (`shown`)". There is no "only" on `Shown`.
   - No real sheet needs it:
     - docs/content/sidewinder.md has no part-level `Shown` line: its columns C1 to C4 use `Part`.
     - In tools/content/tests/fixtures/cell-types.md, `Shown` appears only on WP2, WP4 and WP5, which are filled by the application or undecided. The diver's part WP1 has none.
     - Only the invented fixture tools/content/tests/fixtures/sample-unit.md:98 (C3, filled by the diver) has it.
   - docs/content has no cell types sheet yet, so real parts could only be judged on the fixture.
   - Where it goes: the main session's list "The sheets and the format must agree on units before the generator exists". Either FORMAT.md check 33 gains "and only then" for `Shown`, or the decoder accepts it, and sample-unit.md:98 is corrected to match. The specification already lists it under "Refused by the decoder and by no check of the sheets".
2. **The comment of `sampleUnitRulesJson` (real_cases_test.dart, added in 16739cf) gives a wrong reason for leaving out `Limit V3: none`.** Does not block the merge.
   - The comment says a file writes it "only with printed words".
   - The specification (checklist-format.md:626) maps `Limit V<n>: none` to "no entry". The fixture already writes it that way: V3 has no `limits` key.
   - The test is right; only the reason is wrong. Fix it in the second wave, when this test file is touched next.
3. **The author's two "Questions for Arnaud" are engineering points under D20, not questions for Arnaud.**
   - Q1 is the `shown` refusal of finding 1.
   - Q2 (how a table of unitless columns writes its tolerance) is already in the README for the main session (FORMAT.md and sheet.py).
   - Neither goes to Arnaud.

### 5. Requirements without a test, and gaps of the trace
- Not proven (gate.py): PLAT-07, DATA-04, DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37. These are the second wave and the database task, as the README says. This round changed none of them.
- I did not read the trace again for this small diff.

### 6. What I did not review
- The database branch.
- The probes of the scanner, the depth and the encoder's immutability (rt2, attack, deep). This diff does not touch that code.

### Questions for Arnaud
None.
