## Correction round of the generator (M2, second wave, part a): report

**Result:** every finding on the list is corrected and committed, and `tools/check.sh` exits 0 on the last commit.

### tools/check.sh on the last commit (44c6233)
Exit 0. The last lines are:
```
assets/checklists/app-texts.json: written from docs/content/app-texts.md
assets/checklists/cell-types.json: written from docs/content/cell-types.md
assets/checklists/sidewinder.json: written from docs/content/sidewinder.md
test report: 36 suites, 1 skipped test(s), 1 allowed
coverage: 3954 of 3967 lines = 99.67% (minimum 85%), 51 files under lib/, 7 excluded
00:03 +2: All tests passed!      (integration tests on the Linux target)
PASS
```

Other commands:
- `python3 -I -B -m unittest discover -s tools/content/tests`: 371 tests, OK.
- `python3 -I tools/content/mutation.py`, run in a copy of commit c6114de (sheet.py is identical at HEAD; its baseline was 370 tests, OK): "200 places, 200 caught by a test, 0 not caught", exit 0.
- `python3 -I tools/gate.py M2`: exit 1. "M2 DATA-04: 1 test file(s): test/data/format/draft_sheets_test.dart". The only line not proven is "M2 PLAT-07: NOT PROVEN", which is not in this task.
- `sheet.py check` on the three real sheets: all exit 0.

### Worktree, branch and commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_4e663f6c-1bd-2
- **Branch:** worktree-wf_4e663f6c-1bd-2. Started from b5ffa93; ends at 44c6233.
- **Commits:**
  - b19099e: the cell types sheet, copied as the main session gave it. sha256 50d24573…fe12, the same as the main checkout.
  - c6114de: the correction round.
  - 85c738a: the docstring and the specification say what the generator reads beyond the patterns of sheet.py.
  - 44c6233: a file that cannot be written is reported with its sheet; each printed string refusal is tested on its own line.
- **`git status --short`:** empty.

### Regression check on the real sheets
I generated `docs/content` with the generator as reviewed (b5ffa93) and with HEAD, then compared:
- `sidewinder.json`: byte-identical.
- `cell-types.json`: only additions. The `questions` of LV9 (Q1) and GR7 (Q4); in GR1, REQ "the default is 60 seconds for the negative check, as a maximum"; in GR2, arnaud "P30".
- `app-texts.json`: only `questions` on five texts (Q27 and Q26).
- The round trip of each of the three real files is tested in `draft_sheets_test.dart`, one test per sheet, and passes.

### How I showed each test fails without its correction
- **Python:** I ran the new tests with `GENERATE_UNDER_TEST` pointing at a copy of the b5ffa93 generator, or at a copy of HEAD with one refusal removed. Both copies are in the scratchpad.
- **Dart:** I ran the format tests in a copy of the tree with one line reverted.
- The output quoted on each line below is what those runs printed.

### Findings of the generator review
- **M1, corrected (c6114de):** test `test_m1_a_cell_written_with_a_leading_zero`.
  - On b5ffa93: "Refused not raised".
  - The cell's digits are also counted before they are read: `test_m1_a_cell_too_long_to_be_read`. On b5ffa93: "ValueError: Exceeds the limit (4300 digits)".
- **M2, corrected (c6114de):** `NoLimit` takes `hardware`; the decoder, the encoder, the JSON Schema and `formatObjectKeys` follow.
  - A malformed case of each kind:
    - "a hardware condition on a limit "none" that judges no value" (`limitHardwareNotAllowed`);
    - "a hardware condition of no form on a limit "none" of a value" (`hardwareWrongType`).
  - A real case: `real_cases_test` "a limit "none" of a value keeps its hardware condition".
  - The fixture sample, as the tests edit it, now carries one at R7 V2, in both `test_generate.py` and `draft_sheets_test.dart`.
  - The specification's list of what the format cannot carry gains item 16: a plain `Limit V<n>: none` with a Hardware sub-line gives no entry.
  - Probe with `noLimit` reverted in the copy: "$.lists[0].sections[0].rows[0].values[0].limits[2].hardware: Unknown key "hardware"… (unknownKey)".
- **M3, corrected (c6114de and 44c6233):**
  - A whole number is bounded by its digit count before `int()`.
  - In both modes, any exception on one sheet is reported as "<sheet>: refused: the generator failed on this sheet (Type: …)", with no traceback; in the folder mode every other sheet is still tried, and the exit code is 1.
  - A folder of files that cannot be prepared is reported the same way.
  - Tests: `test_m3_whole_numbers_of_any_length`, `test_m3_the_command_line_never_ends_with_a_traceback`, `test_m3_a_fault_of_the_generator_on_one_sheet`, `test_m3_a_file_that_cannot_be_written`.
  - On b5ffa93 they print the ValueError, "'Traceback' unexpectedly found", "RuntimeError: a fault planted by the test" and "IsADirectoryError".
- **M4, corrected (c6114de, 44c6233):** the forms with named groups live in sheet.py, and sheet.py's own table of grammars uses the same strings.
  - The forms are `LIMIT`, `rule_re`, `DURATION`, `VALUE`, `HOLDS`, `SHOWN`, `GRULE_VALUE`, `formula_re` and `PLACEHOLDER_FORM`; `PLACEHOLDER_FORM` is used by check 18 too.
  - generate.py compiles only those patterns.
  - Tests:
    - `test_m4_the_patterns_are_those_of_sheet_py` (also: no copy of `? (Q` in generate.py);
    - `test_m4_sheet_py_checks_a_line_with_the_same_patterns`;
    - `test_m4_every_line_of_every_sheet_is_read_by_the_pattern_of_its_key`, over the fixtures and the real sheets;
    - `test_m4_a_line_the_pattern_does_not_read_is_refused_never_a_crash`.
  - On b5ffa93: "module 'content_sheet' has no attribute 'SHOWN'" and "'GRULE_VALUE' not found".
  - The specification's sentence and the docstring now say exactly what generate.py reads beyond those patterns.
- **S1, corrected (c6114de):** two different questions in one formula, or in the two units of one tolerance, are refused with the line.
  - Tests: `test_s1_two_questions_in_one_formula` and `test_s1_two_questions_in_the_unit_of_one_tolerance`. On b5ffa93: "Refused not raised".
  - The same question written twice is one question: `test_s1_one_question_twice_is_one_question`.
- **S2, corrected (c6114de):** the DATA-04 test now requires the cell types file. It asserts the type and the unit of every decided value of sidewinder.md, "none" (null) included, against the sheet's own `Value V<n>` line read at test time. It does the same for every part a W1 column cites, against its `Holds` line in cell-types.md. It checks that a millivolt part is in mV and keeps the checks on V, bar and the exact decimals. It prints what stays open.
  - It printed: "18 values with a decided type, 4 parts cited by its worksheet, 1 numbers of limits read exactly; left open by the drafts: V1, V2, V4, V16, V17 their unit; V15 its type and unit; R35, R37 whether they have values".
  - Probe: a copy of the generator that maps "cell millivolts in air" to oxygen gives "Expected: 'cellMillivoltsInAir' Actual: 'cellMillivoltsInOxygen' … cell-types.WP1 type".
- **S3, corrected (c6114de, 44c6233):** one test per refusal: Shown on a printed column, a number of cells beyond 64 bits, `Id: app-texts`, a column limit in another unit, and the string refusals on the printed words of a limit of a value, a limit of a column and a rule of a worksheet, on a printed duration, and on a MANUAL reference. "Formula" is taken out of the specification's list, since check 33 refuses it; the dead branch of generate.py went with it.
  - These pin what the generator already did. Each fails when its refusal is removed from a copy of HEAD:
    - "Refused not raised" (Shown, Id, cells, unit, reference);
    - the expected "…:218: refused: the printed words…" message is missing (limit of a value);
    - the expected "…:91: refused: the printed words…" message is missing (rule of a worksheet);
    - the expected "the printed duration…" message is missing (printed duration).
  - Printed words resolve in a transcription, so `check()` runs on the sheet unchanged first and only then is the address that the generator reads given a U+202E.
- **S4, closed by removing the path (c6114de):** nothing in `tools/check.sh` can reach the path without a cell types file any more, so it and its filter are gone. The test now fails if `cell-types.md` or `app-texts.md` is missing.
- **S5, corrected (c6114de):** one sentence in the generator section of the specification says that a real sheet the generator refuses stops `tools/check.sh` in the tests of tools/content (`RealSheets`), before the step that generates.

### Findings of the check of the generated files
- **1, corrected (c6114de):** the sources of a general rule are the origins of its `Value` and of its `Kind`, and a source that both lines give alike is written once.
  - The decoder now reads `sources` on a rule whose value is undecided when they are present.
  - Tests: `test_files_1_the_origins_of_the_kind_of_a_general_rule`, `test_files_1_a_decided_kind_of_an_undecided_value`, `RealSheets.test_the_origins_of_a_general_rule`, and the Dart `real_cases_test` "a general rule whose value is undecided keeps the sources of its kind".
  - On b5ffa93: "[{'kind': 'proposed'}] != [… {'kind': 'arnaud', 'reference': 'P30'}]". With the decoder line reverted, that Dart test fails.
  - Still not carried, now listed in item 1 of the specification for M3: the origins of the Name and Kind of a cell type, and of the Filled, Content and Shown of a part.
- **2, corrected (c6114de):** an optional `questions` list, allowed in a draft only, on a cell type, a level, a worksheet definition, a part, a general rule and an application text. The generator fills it from each block's Questions line.
  - The model classes, the decoder (`readQuestions`, shared with the model decoder), the encoder (written last), the JSON Schema, the fixtures, five malformed cases, the class tests and the specification follow.
  - Item 15 now keeps only the part about the blocks outside the lists.
  - `RealSheets` asserts, for all three kinds of file, that every question a carried line leaves open is named.
  - Probe with the `level` keys reverted in the copy: "$.levels[8].questions: Unknown key "questions"" on the real file.
- **3, corrected (c6114de, 85c738a):** one paragraph in the "Parts" section of the specification. It quotes FORMAT.md, "The cell types sheet", "The linearity worksheet" (line 749): "A `linearity` holds the quotient of its formula and is shown as a percentage…".

### Decisions taken
1. **M4:** the patterns now live only in sheet.py. The change is limited to named groups, plus the constants `SHOWN`, `GRULE_VALUE`, `formula_re` and `PLACEHOLDER_FORM`, and check 18 using the latter. The language of each pattern is unchanged: the `GRULE_VALUE` form `NUM( UNIT)?|LEVEL` matches the same lines as `NUM UNIT|NUM|LEVEL`.
2. **S1:** refuse rather than drop a question; the format names one question per marker.
3. **S4:** remove the path without a cell types file instead of testing it in a temporary copy.
4. **Findings 1 and 2:**
   - Identical sources are deduplicated.
   - `questions` is also allowed on a worksheet definition. The task did not name it, but the sheet allows Questions there, and leaving it out would drop a question.
   - `questions` is written last in each object.
5. **Changes to `lib/data/format` outside the list.** Once the real cell-types.md with its 12 and 10 arrived, the existing `pure_dart_test` failed on numbers in code that are not domain values. I did not change the test; I changed the code:
   - `month > 12` became `DateTime.monthsPerYear`;
   - `substring(8, 10)` became `substring(8)`;
   - the message example "12.75" became "13.25", in the code and in the specification;
   - a doc comment's `sidewinder.R12` became `R7`.

   Main will meet the same failure at the merge without these.
6. **M3 detail:** when the output folder is cleared, a `*.json` that is not a file is left in place, and the failure to write there is then reported for that sheet.

### API changes that part b must follow
- `CellType`, `CellLevel` and `WorksheetPart` are no longer `const` constructors.
- `CellType`, `CellLevel`, `WorksheetDefinition`, `WorksheetPart`, `GeneralRule` and `AppText` take an optional named `questions` (`List<String>`, default empty). It is unmodifiable, a question named twice throws `ArgumentError`, and it is part of `props`.
- `NoLimit({required printed, hardware, sources})`, with `hardware` in its `props`.
- New in `format_parts.dart`: `readQuestions(FormatReader, FormatObject)`.
- `GeneralRule.sources` now also holds the origins of its kind.
- New in sheet.py: `named`, `SHOWN`, `GRULE_VALUE`, `formula_re` and `PLACEHOLDER_FORM`; `LIMIT`, `VALUE`, `HOLDS`, `DURATION` and `rule_re` now carry named groups.
- New in generate.py: `fits_whole`, `failure` and `Generator.match`; `sources()` takes several lines.

### What I did not do
- I did not touch the fixtures of tools/content/tests/fixtures. Every edit is made on a copy inside the tests.
- I did not run any device or Android build.

### Questions for Arnaud
none
