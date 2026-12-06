## Correction round, M2 wave 2b: the generator branch

I corrected all four points of the list in one commit, a8208a4. `tools/check.sh` exits 0. One point is left for the main session: the file format's decoder refuses a question numbered with a zero in front ("Q01"). The item 1 fix now writes such numbers into the file as the sheet writes them (see "Decisions for the main session").

### tools/check.sh
- **Run:** with TMPDIR pointing into my scratch folder, before the commit. `git diff HEAD --stat` after the commit is empty, so the run covers a8208a4.
- **Exit code:** 0. Last lines:
```
00:11 +959 ~1: All tests passed!
coverage: 4308 of 4322 lines = 99.68% (minimum 85%), 52 files under lib/, 7 excluded
...
00:03 +2: All tests passed!
PASS
exit 0
```
- **Step "content sheets":** `Ran 383 tests ... OK`. That is the 376 there were before, plus 3 new tests in test_generate.py and 4 in test_real_sheet_numbers.py.
- **Linux integration tests:** they run inside check.sh and pass (`+2: All tests passed!`).
- **Generated files unchanged:** I generated the three real files into scratch before any edit, then compared them with assets/checklists/ after check.sh:
  - `app-texts same`
  - `cell-types same`
  - `sidewinder same`
  - The hashes before were 1ffa7f86…, adfb4e9b… and d5442bfd…, the same as the review.

### Commits and status
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_de724a02-3f9-2, branch worktree-wf_de724a02-3f9-2.
- **Commits:** started from 272f7b6, ended on a8208a4 (one new commit: no amend, no merge, no push).
- **`git status --short` of the worktree:** empty.
- **`git status --short` of the main checkout:** the start snapshot showed:
  ```
   M docs/HANDOFF.md
   M docs/step-7/decisions.md
  ?? docs/step-7/reviews/m2-wave-2b/
  ?? tools/workflows/m2-data-layer-wave-2b-review.js
  ?? tools/workflows/m2-data-layer-wave-2b.js
  ```
  It now also lists `?? tools/workflows/m2-data-layer-wave-2b-corrections.js`. I did not write it: `ls -l --time-style=full-iso` gives `-rw-------. 1 arnaud arnaud 14737 2026-12-06 02:18:21`, a file of the main session, and I wrote only in the worktree and in my scratch folder.

### Each finding
Scratch folder: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/wave2b-generator-corrections. Each faulty copy is a folder there holding generate.py and sheet.py, run through GENERATE_UNDER_TEST. The output is in the `<fault>.log` file of the same name.

- **1. A question is named as the sheet writes it: corrected in a8208a4.**
  - **Fix:** `Generator.questions()` keeps each question identifier as written. Repeats are removed by text, and the order is by number, then by text, without `int()` (a question number can have more digits than `int()` reads).
  - **Tests** (test_generate.py, class GeneratorLeftoversReview):
    - `test_1_a_question_is_named_as_the_sheet_writes_it` adds `### Q01` to a test-made copy of the cell types fixture, a `Limit: ? (Q01)` and `Questions: Q01, Q1, Q01`. It asserts that sheet.py check accepts the copy, that the marker is `cell-types.Q01`, that `Q1` stays `cell-types.Q1`, and that the list is `['cell-types.Q01', 'cell-types.Q1']`.
    - `test_1_the_order_of_questions_is_by_number_then_text_without_int`.
  - **Fault f-q1** (the `questions()` of 272f7b6 put back):
    - `AssertionError: Lists differ: ['cell-types.Q1'] != ['cell-types.Q01', 'cell-types.Q1']`
    - `ValueError: Exceeds the limit (4300 digits)` in the order test.
- **2. Check 35 compares the numbers of cells as written: corrected in a8208a4.** sheet.py is not changed.
  - **Doc:** one sentence in checklist-format.md beside "`007` is the number 7".
  - **Test:** `test_2_check_35_compares_the_numbers_of_cells_as_written`. It covers the review's two cases (allowed "007, 11" with default "7", and allowed "7, 11" with default "007"). Each is refused with `check 35.cells-default` at the line of "Cells by default", and the generator refuses the sheet with "sheet.py check" refuses the sheet.
  - **Fault f-c35:** a sheet.py copy whose check 35 compares numbers. Both subtests fail (`':48: check 35.cells-default ' not found in ...`).
- **3. Every number of a real sheet is tied to its file: corrected in a8208a4.**
  - **Test file:** new, tools/content/tests/test_real_sheet_numbers.py. It has its own line reader and imports no pattern or table from generate.py or sheet.py. Its grammar is taken from FORMAT.md, and its words from checklist-format.md, "Sheet key, where it goes".
  - **What it reads:** the Limit lines (of a value, a row, a level, a part and a column), Rule, Duration, Formula and Shown, and the Value and Kind of a general rule.
  - **What it compares:** each line is compared for equality with `generate()`'s output at the place of its identifier. The compared parts are the number, level, side and numberRaises, unit, kind, keepGoing and role, and the undecided markers. Origins, printed words and hardware are left out.
  - **Both directions:**
    - the file holds what each line writes;
    - no file object holds such an entry without its line;
    - a walk of the whole file finds every `number`, `centre`, `distance` and `decimals` that is not at a place of a line.
  - **Fails closed:** the number of lines read must equal a plain count of the Limit, Duration, Formula and Rule lines, and a form the reader does not know stops the test.
  - **Self-tests:** two tests change one value of the real files (number, numberRaises, level, unit, duration, marker, an extra entry) and assert that each change is reported.
  - **What it read on the real sheets:**
    - cell-types: 8 bounds, 1 part, 1 undecided limit, 2 formulas, 2 Shown, 11 general rule lines;
    - sidewinder: 1 bound, 7 undecided limits, 3 durations;
    - app-texts: none.
  - **Faulty copies of generate.py,** each run with only the new test:
    - **f-number, the review's fault** (LV1 "12" written as "13"): `cell-types.LV1 limit: the sheet writes {... 'number': '12' ...}, the file holds {... 'number': '13' ...}`. With the same copy, test_generate.py gives `Ran 85 tests ... OK` and test_sheet.py `Ran 283 ... OK` (f-number-others.log): only the new test catches it.
    - **f-side** ("below" read as "at or below"): `cell-types.LV3 limit: ... 'numberRaises': False ... the file holds ... 'numberRaises': True`.
    - **f-level** (info written as warning): `cell-types.LV3 limit: ... 'level': 'info' ... the file holds ... 'level': 'warning'`.
    - **f-unit** (months written as h): LV1 and LV2 `'unit': 'months'` against `'unit': 'h'`.
    - **f-duration** (60 written as 61): `sidewinder.R35 durations: the sheet writes [{'number': '60', 'unit': 's', 'kind': 'maximum', 'keepGoing': False}], the file holds [{'number': '61', ...}]`.
    - **f-duration-unit** (s written as min): `'unit': 's'` against `'unit': 'min'` on R35.
    - **f-marker** (an undecided limit written as a number): `cell-types.LV8 limit: the sheet writes {'undecided': 'cell-types.Q2'}, the file holds {... 'number': '1' ...}`, and the same on sidewinder R35.
    - **f-extra** (one more limit on a part): `cell-types.WP4 limits: the sheet writes [one entry], the file holds [two]`.
  - **Two lines of these logs look odd:**
    - Under f-level, the self-test also fails once (`[] == []`): the faulty generator and the test's own change cancel out at that place.
    - Under f-marker, a third failure is the final "no number compared" check: a sheet whose comparison failed is not counted.
- **D31: done in a8208a4.** A new part "### Versions of the format" under "Rules for every file" in checklist-format.md. It says:
  - within version 1 the decoder may come to accept more, never less;
  - anything else is format version 2, and the reader of version 1 is kept, because every run of the database freezes text in the format of its day (D30);
  - "Version 1 is not frozen" at the top of the document now means it may still grow.
  - This is a change of the document only, with no test.

### Decisions taken
- **Python, not Dart, for the test of item 3.**
  - It is run by the step "content sheets" of check.sh, before the step that writes assets/checklists.
  - It can test a faulty copy of the generator through GENERATE_UNDER_TEST without touching the worktree.
  - It compares `generate()`'s output and not the files on disk, which may be stale from an earlier run. The next step of check.sh writes exactly that output.
- **No requirement number in the new tests.** The test proves gate 1 of the plan ("generated from the validated sheet by a script"), not a requirement of M2. Limits belong to M3, and gate.py reads only *_test.dart files.
- **The test reads more than the list named:** also Rule lines and the Kind of a general rule. No real sheet has a Rule line today.
- **Order of questions in a list:** by number, then by text.

### What I did not do
- **Not compared by the new test:** the Cell type and Quantity of a level, Default for, Holds, Value V<n>, Cells allowed, Cells by default and the versions.
- **Branches of the reader that no real sheet uses yet:** tolerances, rules, an undecided duration, an undecided formula. They are written but not proven on a real sheet.
- **Not changed:** sheet.py, docs/content, lib/data/format and assets/format. I did not run mutation.py or gate.py.

### Decisions for the main session
- **The decoder refuses "Q01" (read in the code, not run).**
  - The schema accepts only `^[a-z][a-z0-9-]*\.Q[1-9][0-9]*$` (assets/format/universal-ccr-checklist-1.schema.json line 52).
  - The decoder's identifier check (`isBlockId`, lib/data/format/format_values.dart:340, called at format_reader.dart:237 and format_parts.dart:317) does the same.
  - So a sheet that sheet.py check accepts with "Q01" now gives a file the decoder would refuse. The marker already wrote "Q01" at 272f7b6.
  - I followed the list and changed neither side. Two options:
    - (a) the generator refuses a question number with a zero in front, as it refuses `{V7.02}`, and checklist-format.md lists it among the refusals;
    - (b) the decoder and the schema accept it, which D31 allows.
  - No real sheet has such a question today.

### Questions for Arnaud
none
