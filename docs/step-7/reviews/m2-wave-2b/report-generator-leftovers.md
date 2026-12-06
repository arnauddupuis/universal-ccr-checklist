## Report: leftovers of the review of the generator (M2, second wave, part b)

All four points are corrected and committed. `tools/check.sh` exits 0 in the worktree.

**Worktree, branch, commits**
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2
- Branch: worktree-wf_de724a02-3f9-2
- Started from: d012ff8, which is equal to `main` (`git rev-parse main HEAD` printed the same hash twice).
- Ended on: 272f7b6. It is one new commit: no amend, no merge, no push.
- `git status --short`: empty.

**Pre-checks**
- `git branch --show-current` printed `worktree-wf_de724a02-3f9-2`.
- `git merge-base --is-ancestor main HEAD` exited 0.

**Files changed (6)**
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/tools/content/generate.py
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/tools/content/tests/test_generate.py
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/test/data/format/draft_sheets_test.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/test/data/format/format_decoder_test.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/test/data/format/malformed_files_test.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2/docs/step-7/checklist-format.md

Nothing was changed in `lib/`, `assets/` or any sheet.

## One line per point

**1. Leading zeros on a whole number.**
- **Fix:** `Generator.whole()` now returns `int(text.lstrip('0') or '0')`, as the review proposed. A sentence under "Choices of the generator" in checklist-format.md says so.
- **New tests:** class `CorrectionReviewLeftovers` in test_generate.py, with one test per key:
  - The decimals of `Shown` on a part: the sheet with 5000 zeros in front gives the same file as without them.
  - The decimals of `Shown` on a column: same check.
  - `Cells allowed` and `Cells by default`: same file, read as `[7, 11]` and 7. Zeros in front of a duplicate, or of 0, are still refused ("given twice", "below 1").
  - Zeros in front of a number too large: refused with the line and the reason, for `Cells allowed` and for `Shown`.
  - `Version` with zeros in front (unit, cell types and texts sheets): `sheet.py check` refuses it with its line, because its grammar is `[1-9]\d*`.
- **Fault proof:** a copy of generate.py with `return int(text)` put back, run through GENERATE_UNDER_TEST. Three of the five new tests fail with `ValueError: Exceeds the limit (4300 digits) for integer string conversion: value has 5001 digits`: the part, the column, and the cells.
- **Two tests pass with or without the fix.** The too-large test pins `fits_whole`, and the Version test pins the grammar of sheet.py.

**2. No test of the guard against a question named twice on a worksheet part.**
- **Fix:** I added `'part': () => WorksheetPart(...questions: twice)` to the `makers` map of format_decoder_test.dart.
- **Fault proof:** in a scratch copy, `uniqueQuestions` was replaced by `List.unmodifiable` at format_model.dart:1518. The test "a question is named once in each list of questions" then fails: `Expected: throws <Instance of 'ArgumentError'> Actual: <Closure: () => WorksheetPart>`.

**3. The DATA-04 test claimed more than it read. I extended the test rather than narrowing the title.**
- **What it reads now:** every limit object of sidewinder.json, cell-types.json and app-texts.json, wherever it sits:
  - a value's `limits`
  - a row's `limitsWithoutValue`
  - a column's or a part's `limits`
  - a level's `limit`
- **What it checks:**
  - Every number it finds (`number`, `centre`, `distance`) equals `ExactDecimal.parse` of the written text, and its `canonicalDecimal` equals that text.
  - The set of decoded limits that hold a number equals the set found in the files, so neither walk can miss one.
  - app-texts.json is walked too and must add no limit.
- **New title:** "…; every number of a limit in the three generated files is read exactly".
- **What it printed:** 9 numbers read exactly: sidewinder.V14 limits[0], cell-types.LV1 to LV7 limit, and cell-types.WP4 limits[0].
- **What the real files cannot test.** They hold no tolerance, no column limit and no number in `limitsWithoutValue`. Those branches of the walk are therefore never exercised on the real files, though the code handles them.
- **Two fault proofs**, each in a scratch copy with a paired change to the decoder and encoder, so that the round trip still passes:
  - Levels: the decoder puts "1" in front of a level's number and the encoder removes it. The new test fails with `Expected: ExactDecimal:<12> Actual: ExactDecimal:<112>  cell-types.LV1 limit number`.
  - Parts: the same fault on the limits of parts. The new test fails with `Expected: ExactDecimal:<75> Actual: ExactDecimal:<175>  cell-types.WP4 limits[0] number`.
  - In both cases the DATA-04 test as it was on main (saved from `git show HEAD:`) prints "All tests passed!".

**4. `questionsOutsideDraft` had malformed cases on only two of its six places.**
- **Fix:** I added four cases to malformed_files_test.dart, each on a sealed cell types file:
  - `$.cellTypes[1].questions`
  - `$.worksheetDefinitions[0].questions`
  - `$.worksheetDefinitions[0].parts[0].questions`
  - `$.generalRules[2].questions`
- **Fault proofs:** in a scratch copy, one at a time, `readQuestions(r, o)` was replaced by a plain read of the list with no draft check, at shared_decoders.dart lines 216 (cell type), 297 (definition), 339 (part) and 403 (general rule). Each time, the new case of that place fails ("open questions on a … of a sealed cell types file [E]"). At line 297 it is the only test that fails.

## Commands and results
- **`tools/check.sh`, final run:** exit 0. Last lines:
  - `00:03 +2: All tests passed!`
  - `PASS`
  - It also printed `Ran 376 tests in 7.358s` and `coverage: 4308 of 4322 lines = 99.68% (minimum 85%), 52 files under lib/, 7 excluded`.
  - It builds the Linux bundle and runs the integration tests there (2 passed).
- **An earlier run exited 1**, on the `dart format` step for draft_sheets_test.dart. I ran `dart format` on my three test files and ran check.sh again (exit 0 above).
- **Format tests:** `flutter test` on draft_sheets_test.dart, format_decoder_test.dart and malformed_files_test.dart: "00:01 +306: All tests passed!".
- **`python3 -I tools/gate.py M2`:** DATA-04 is proven by test/data/format/draft_sheets_test.dart. The only line not proven is `M2 PLAT-07: NOT PROVEN`, which belongs to the other part b task. Summary line: "M2: 16 requirements, 1 not proven".
- **`tools/content/mutation.py`:** not run. It changes only sheet.py ("Shows that every part of every check of tools/content/sheet.py has a test"), which I did not touch.
- **Old DATA-04 title:** `grep -rn "every number of a limit"` finds no file outside this worktree's tests and the workflow script that quotes it, so no doc needs changing.
- **Scratch folder:** every log, copy and fault is in /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-generator-leftovers:
  - check0.log, check1.log, check2.log
  - fault1/ (the generator fault)
  - repo/ (the copy used for the Dart faults, restored afterwards)
  - draft_sheets_test.old.dart

## Decisions taken
- **Point 1: read the zeros, do not refuse them.** This is the review's own correction, and it loses nothing. Refusing would have added a refusal that only the generator makes and no check of the sheets does.
- **Point 3: extend the test, do not narrow the title.** The task preferred it. The test looks up limits by identifier, key and position, and compares the sets in both directions, so it holds whatever limits a later sheet adds.
- **Point 3, a small widening:** the old loop compared a limit's unit to its value's unit only for bounds with a known number. It now does so for every bound and tolerance limit of a value whose unit is decided.
- **Point 4: case paths.** The cases reuse the fixture's existing `questions` and seal the file through `$.sheet`, as the two cases already there do.

## Not done
- Nothing outside points 1 to 4.
- I did not touch lib/data/db, the seeding, the start-up or lib/l10n.
- No changes are needed in shared files.

## Questions for Arnaud
none
