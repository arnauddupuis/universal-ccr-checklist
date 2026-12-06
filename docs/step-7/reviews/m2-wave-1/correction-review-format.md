## Review of the correction round: the checklist file format (M2, first wave)

**Verdict: correct first.** One finding blocks the merge: the new refusals of worksheet rules, the author's decision 1. A content sheet that `sheet.py check` accepts today produces a file the corrected decoder refuses. Every other finding sent to this round is closed.

### Closure table

| Finding | Status | Evidence |
|---|---|---|
| says M1: three sheet states; a shipped file must have `sheet` | closed | probe P1 and mine.dart: `sheetMissing`. Sealed and shipped gives `sealed`; imported or created gives `none` with `dropped=sealed`. Test group "the state of the sheet…" |
| says M2: source kind `user`; a created file keeps its sources | closed (see non-blocking 2 and 3) | P6: `user` accepted. P4: a created file keeps its `printed` source. P3: an imported file gives `sources []`. The specification has the table |
| says M3: the hard rows test | closed | real_cases_test.dart:459-461: R40 has no rule and questions Q9 and Q38, as sidewinder.md writes them. R37 is added; WP5 is filled by the application |
| says M4: "1.25" in lib/ | closed (see non-blocking 5) | grep finds no number of a sheet or of REQUIREMENTS.md in the strings of lib/data/format. The examples "0.3", "7" and "12.75" are the invented ones of FORMAT.md:85 |
| says M5, S2, S5, S7: sentences | closed | checklist-format.md, "cannot yet" items 10 to 14, and "What version 1 leaves open" |
| says M6: MOD-03 | closed | format_decoder_test.dart:280 asserts `['trial.L1','trial.L4']`; the quote is REQUIREMENTS.md:68 |
| says M7: MOD-05 | closed | the title says "as far as the format carries it"; the quote is REQUIREMENTS.md:70 |
| says S1: `questions` | closed | questions in a sealed or created file give `questionsOutsideDraft`; a question named twice gives `questionTwice` |
| says S3: the notice names the dropped state | closed | the notice holds `"sealed"` or `"draft"`; `droppedSheet` keeps it |
| says S4, S6: sentences | closed | the specification names the three checks of check.sh as not built, and M8 |
| decoder M1: StackOverflow; a whole value in a message | closed | attack.dart: depth 1,000 to 1,000,000 by formatVersion, kind and an unknown key all give `tooDeep` in 0 ms. A 5 MB `kind` is cut to 40 characters and "…" |
| decoder M2: the quadratic scanner | closed | deep.dart 100000: scanner 14 ms, jsonDecode 19 ms. Test "200 KB of brackets" |
| decoder M3: decimals without a bound | closed | a million digits is refused in 11 ms; the int64 edge and 40/41 characters are exact (targeted.dart) |
| decoder M4: paths after a bad element | closed | paths.dart: `limits[0] wrongType`, `limits[1].unit unitMismatch`, `durations[1].for`. Test group "after a bad element…" |
| decoder M5: worksheet rules | **closed with a new defect, blocks** | see B1 |
| decoder M6: one case per message | closed | the test compares `FormatMessage.values` with the messages the cases produce; check.sh coverage 3103/3103 |
| decoder M7: the encoder fails on models the classes allow | closed for the four cases named (see non-blocking 4) | rt2.dart: no divisor, two divisors, and a draft with a fingerprint each give ArgumentError. A negative number gives ArgumentError (rt.dart) |
| decoder S1: canonical bytes | closed | rt.dart: `encoded texts equal: true`. Test of placeholder order |
| decoder S2: immutability | closed | rt2.dart: decoded `cellsAllowed`, `Formula.sources` and `madeFrom` cannot be changed. Test "a list given to a constructor is copied" |
| decoder S8: one entry point | closed | `decodeModelFile` requires `cellTypes:` and `appTexts:`. holes.dart: TX999, WD9 and WP99 are refused |
| decoder S10: the test's validator | closed | `isInteger(1000.0)`, structural walk. Real jsonschema 4.23 below |
| decoder R1, R4, R6 | closed | the BOM is named; the placeholder message reads "...not those of "en": {trial.V2}."; the scanner returns `[]` on text that is not JSON; the specification names the parser |
| decoder R9: formula sources in a shipped file | closed | check 17 `needed` backs it (sheet.py:139 Column `Formula` "yes"; FORMAT.md:1179). Old-accepted mutants now refused for a missing source: 328, all `…formula` paths |
| decoder S3: characters | closed | refused: `\u0000`, ESC, U+202E, a lone `\ud800`, a text of a zero-width space only, a tab, CR, U+0085. Kept: ZWJ, RLM and ZWSP inside a text, astral characters |
| decoder S4, S5, S6, S9, S13, R3 | closed by THE RULE (left accepted) | holes.dart: each case is accepted; test group "accepted today, to decide" |
| decoder S7: limits on a header value | closed | `limitsOnHeaderValue`; FORMAT.md check 29 and sheet.py:1715 back it. Hardware on a header value stays accepted |
| decoder S11, S12: sentences | closed | present in the specification |

### 1. What I reviewed
- **Commit:** 12942cc (branch worktree-wf_99638254-8b2-2), the correction diff `06729ca..12942cc` (3d1109e, d4f3a87, 12942cc).
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1c-fmt.
- **Diff:** 19 files, all under lib/data/format, test/data/format, the schema and checklist-format.md. No shared file, no `input_data/`, no check changed.
- **Probes:** all in /tmp/claude-1000/review-m2w1c-fmt-probe/. They are adapted copies of the first reviewers' probes, plus mine.dart, po2.dart, targeted.dart, newref.dart, ms.dart, schema_ins.py, and fx/, a copy of the sheet fixtures. Nothing was written in the checkout or in the first reviewers' folders.

### 2. Checks
- **`git status --short`:** empty before and after check.sh.
- **`bash tools/check.sh`:** exit 0.
  - `test report: 30 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 3103 of 3103 lines = 100.00% (minimum 85%), 44 files under lib/, 6 excluded`
  - `00:03 +2: All tests passed!`, `PASS`
- **`python3 -I tools/gate.py M2`:** "M2: 16 requirements, 9 not proven".
- **Mutation fuzz** (fuzz2.dart, run whole), through the one entry point with the cell types and texts files: `total 59521 accepted 2058 crashes 0 rtFail 0`. No file took over 500 ms.
- **Insertion fuzz** (insert.dart): `inserted 66291 accepted 114 roundtrip mismatches 0`.
- **Python jsonschema 4.23, Draft 2020-12:**
  - `check_schema: OK`;
  - decoder accepts and schema refuses: 0 of the 59,521 mutants, 0 of the 114 inserted files, and 0 of the targeted cases (decimals at 40/41 characters and at the int64 edge, characters, depth 64/65, a 5 MB key, kind `user`).
- **Deep files:** depth 5,000, 100,000 and 1,000,000 give `tooDeep` in 0 ms. A decimal of a million digits is refused in 11 ms. A 5 MB key is refused in 57 ms, and in 121 ms when written twice.
- **Files accepted at 06729ca and refused now** (newref.dart): 505 of 2,320.
  - All are the new refusals the author lists: characters, a formula without sources, `sheet` missing, limits on a header value.
  - No refusal outside the author's table showed up.
- **Not run:** nothing of this task needs a device.

### 3. Findings

#### Blocks the merge

**B1. The worksheet-rule refusals (decision 1, decoder M5) break THE RULE.** model_decoder.dart:1314-1374.

- **`ruleColumnUnits` refuses a sheet that sheet.py accepts.**
  - tools/content/tests/fixtures/sample-unit.md:88: `- Rule: warning when C3 at or above C4`. C3 is `Holds: number, mV, required` (line 99); C4 is `Holds: linearity, %` (line 109).
  - `python3 -I -B tools/content/sheet.py check tools/content/tests/fixtures/sample-unit.md` exits 0.
  - The same rule in the format (mine.dart) gives `$.worksheets[1].rules[0] ruleColumnUnits: The rule compares two columns of different units.`
- **`ruleColumnToleranceUnit` refuses every tolerance rule of a printed table whose columns hold a number with no unit.**
  - The sheet grammar requires a unit on a tolerance: FORMAT.md "Rule between two answers", `more than <number> <unit> from`, and `UNIT` at FORMAT.md:958 has no `none`. `Holds: number, none` is allowed (FORMAT.md:508).
  - A copy of the fixture with C3 and C4 `Holds: number, none` and `Rule: warning when C3 more than 7 bar from C4` passes `sheet.py check` (exit 0), in /tmp/claude-1000/review-m2w1c-fmt-probe/fx/sample-unit.md.
  - The decoder (po2.dart) gives `ruleColumnToleranceUnit: The tolerance is in bar, but the columns are in no unit.` With `"unit": null` it gives `mustBeString`.
  - This is a real case: the FX CCR "PO2" table prints no unit and prints "+/- 0.05" (docs/step-1/templates/fx-ccr.md:82 and 112-118).
- **`ruleSameColumn` and `ruleOnPrintedColumn`:** no sheet, fixture or FX table produces them today, but no check of the sheets backs them either.
- **Correction (engineering, not a question), one of:**
  - (a) The main session adds these checks to FORMAT.md check 30 and to sheet.py `check_30`, corrects sample-unit.md:88, and makes the sheet grammar and the format agree on how a table of unitless columns writes a tolerance. The decoder then cites the check beside each refusal.
  - (b) Remove the three refusals and move them, with their cases, to "Accepted today, to decide".
- The brief listed M5 without condition, so the author followed the brief against THE RULE. The merge waits until the two agree.

#### Does not block the merge

1. **`LoadedModelFile(sealedFile, ChecklistOrigin.imported).sheetStatus` is `sealed`** (mine.dart). The decoder never builds this, but the constructor is public.
   - Correction: the constructor throws an ArgumentError when `origin != shipped` and `file.sheet != null`.
   - Where: fold it into this round, since the branch goes back anyway; otherwise the second wave, before the repositories build it from the database.
2. **A file read as shipped with a sealed sheet accepts a `user` source and stays `sealed`** (targeted.dart).
   - The specification's table row "shipped / sealed … `user` … validated by Arnaud" then lets a limit the user changed be recorded as validated.
   - No sheet can write `user`: FORMAT.md origins have no such kind.
   - Correction: the table says a `user` source is never "validated by Arnaud", and that the altered mark (A20, database) decides.
   - Where: the second wave ("what a closed run freezes": the origin and altered mark) and M4.
3. **A created file keeps `arnaud`, `printed` and `manual` sources** (targeted.dart and P4). plan.md:99 says a restore "brings back … the user's own checklists" from a file, so a crafted backup can make a limit of a user's checklist name Arnaud.
   - Where: M8 (restore and import), next to format review S6.
4. **Residual M7 cases:** `LocalizedText({})`, a text without the default language, `defaultLanguage: 'xx'` and a question named twice are allowed by the classes and written by the encoder, then refused by the decoder (po2.dart, rt2.dart). The specification sentence "The decoder reads it back… when its identifiers, references and placeholders follow this specification" does not name them.
   - Correction: refuse them in the constructors, or name them in that sentence.
   - Where: the second wave (the generator builds models).
5. **The numbers test (pure_dart_test.dart:91-143) has gaps.**
   - The sheet number `.18` gives the token `(?<![0-9.])\.18`, which does not match "0.18", the spelling of REQUIREMENTS.md:243.
   - It never reads `Rule:` lines, nor the numbers of REQUIREMENTS.md.
   - lib/data/format holds none of these numbers today (grep).
   - Where: the second wave; read "0." in front of a leading point, and read `Rule` lines.
6. **The reason given for 40 is wrong** (format_values.dart:198-201, specification "Numbers"). "0." with 37 zeros and a 1 has 40 characters, fits, and is accepted. A 41-character `0.0…1` also fits at its own scale and is refused by the length alone. The bound itself is sound.
   - Where: correct the sentence in this round.
7. **Older refusals contradict the same fixture.** sample-unit.md:227-233 has rules from V2 (bar) to V3 (V), and a tolerance in V on V2. The decoder refuses both (holes.dart: `unitMismatch`). The author listed this in "Refused by the decoder and by no check of the sheets". It was there before this round, so it does not block, but it should be settled with B1.
   - Where: the main session, before the generator (second wave).
8. **Vocabulary:** the eight word groups are exactly the asked words, in order, and a test pins them (specification_example_test.dart). The table adds a `SheetStatus` row (`sealed`, `draft`, `none`) that the list asked for does not have; the main session's test of the database should pin only the asked groups.
   - Where: nothing in this round.

### Decisions taken by the author
1. Worksheet rules refused where row rules are not: **to change** (B1).
2. Lists keep their order, and only the unordered texts are made canonical: **sound**. List equality is ordered, so equal models already give equal bytes, and decode(encode(x)) == x holds on the whole fuzz.
3. The constructors refuse more than the four named cases: **sound but incomplete** (non-blocking 4).
4. The bounds 64 and 40: **sound as engineering numbers**. The reason given for 40 is wrong (non-blocking 6).
5. Where the generator puts the questions that are not in a value, including the N blocks on the model: **sound**. It follows the brief ("Source, Place and Kept"), and the loss of the block is listed as item 15.
6. One message id per message: **sound**.
7. The vocabulary tested against the code: **sound**.
- The `int.tryParse` fix for a placeholder cell: sound.

### 4. Requirements without a test, and gaps of the trace
- **Not proven:** PLAT-07, DATA-04, DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37. They belong to the database task and the second wave; DATA-04 has no owner (README).
- **Proven:** MOD-03 now proves two checklists. MOD-05 claims only what it proves.
- **Gaps of the trace:** G18, G19, G30, G31, G33, G34 and G38 stay open as the first reviews gave them. This round adds only sentences on them. I did not read the trace again.

### 5. What I did not review
- I read the diffs of format_reader.dart, format_parts.dart, shared_decoders.dart and format_error.dart in part only. I tested the schema diff with the validator but did not read it line by line.
- I did not read every malformed case.
- I did not check the claim of "13 levels" in decision 4. The fixture structure decodes at depth 64.
- The database task.

### 6. Questions for Arnaud
None.
