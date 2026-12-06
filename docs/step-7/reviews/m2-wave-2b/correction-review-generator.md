## Review of the M2 wave 2b correction round, generator branch (a8208a4)

I reviewed commit a8208a4 on branch worktree-wf_de724a02-3f9-2, in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2bc-gen. I read the whole diff 272f7b6..a8208a4: 4 files, +534 and -4.

All my probes, faulty copies and logs are in /tmp/claude-1000/rc-m2w2b-gen:
- `repo/` is a full copy used for the Dart runs. Its `assets/checklists` was restored afterwards and `diff -r` shows it is clean. My probe test `test/zz/` stays there.
- `repo2/` is a Python-only copy. Its `docs/content` was restored and `diff -r` against the checkout is empty.
- `probes/`, `faults/results.txt`, `faults2/results.txt`, `faults3/`, `dartfaults/`, `fc/`, `check.log` and `gate.log`.

**Verdict: correct first.**
1. Finding 1: the generator must refuse an identifier written with a zero in front, for every code and not only Q, with the sheet, the line and the reason. The new test and the new sentence that pin "Q01 is written" must change with it.
2. The real-sheet test must also compare `Cell type` and `Quantity` of each level, and the tests must catch a changed `defaultFor` themselves, not only through the decoder.

### Summary table
| Finding (review-generator-leftovers.md) | Label | Status | Evidence |
|---|---|---|---|
| 1. A question is named as the sheet writes it | Must, before the merge | Closed in the generator, with a defect not closed (blocks) | pq3 rerun: LV5 now gives `['cell-types.Q01']`. Fault f-q1 (the old `questions()` put back) fails 2 new tests. But the Q01 file is refused by the decoder (6 badIdentifier), and so are LV01, WP04 and R07. |
| 2. Check 35 compares the numbers of cells as written | Must, before the merge | Closed | p007 rerun: "007, 11"/"7" and "7, 11"/"007" are refused by check 35; "007, 011"/"007" gives 0 changes. Fault f-c35 (check 35 compares integers) fails `test_2_…` in both subtests. |
| 3. Nothing ties a number of a real sheet to its file | Should, before the gate | Closed for numbers, words and markers. Not closed for the level's `Cell type` and `Quantity` (blocks under the brief's rule) | 79 one-line faults in copies of the generator are all caught by `test_every_number_and_word…`. 4 faults on what a level judges pass every Python and Dart test. |
| D31 paragraph in checklist-format.md | Brief item | Done | It matches the D31 row of decisions.md. |

### Checks
- **`git status --short` of the review checkout:** empty before `tools/check.sh`, after it, after `mutation.py` and `gate.py`, and at the end.
- **`tools/check.sh` (run once, first):** exit 0. Last lines: `00:27 +959 ~1: All tests passed!`, `coverage: 4308 of 4322 lines = 99.68% (minimum 85%)`, `00:03 +2: All tests passed!`, `PASS`. Python step: `Ran 383 tests … OK`.
  - The real-sheet test printed: app-texts 0 lines read; cell-types 12; sidewinder 80.
  - A plain `grep -cE '^- (Limit|Duration|Formula|Rule)( V[0-9]+)?: '` gives the same counts: 0, 12 and 80.
- **`python3 -I tools/content/mutation.py`:** `200 places, 200 caught by a test, 0 not caught`. Its exit code was not captured: the `exit 0` I saw is that of `tail`.
- **`python3 -I tools/gate.py M2`:** exit 1, `M2 PLAT-07: NOT PROVEN`, `M2: 16 requirements, 1 not proven`. PLAT-07 belongs to the seeding branch, not this lens.
- **Real files unchanged:** I generated the three real sheets with d012ff8's `generate.py` and `sheet.py`, extracted with `git show` into my scratch folder. They are byte for byte (`cmp`) the files that check.sh wrote from a8208a4:
  - app-texts 1ffa7f86;
  - cell-types adfb4e9b;
  - sidewinder d5442bfd.
  - `git diff d012ff8 a8208a4 -- docs/content` is empty.
- **Device:** this part needs none.

### Finding 3 in detail

**(a) The reader is independent.**
- It imports only `copy, importlib.util, json, os, pathlib, re, sys, unittest`.
- It uses `gen` only through `gen.generate`, at lines 351, 365 and 458 of `tools/content/tests/test_real_sheet_numbers.py`. It never touches `sheet`.
- Its own tables match the sentences of `docs/step-7/checklist-format.md`:
  - `SIDES` matches line 670 ("`below` → `side: low, numberRaises: false`; …").
  - `ROLES` matches line 663.
  - `FILE_OF_SHEET` matches the table "Three files", lines 15 to 19.

**(b) One-line faults.** Each fault is in a copy of `generate.py`, run with `GENERATE_UNDER_TEST` and the whole Python step (`unittest discover -s tools/content/tests`). Every fault changed the output inside the copy, as an "applied" marker shows, except three: f00 is in `limit()` and f13 and f14 change the global `WORDS`. "EVERY" below means `test_every_number_and_word_of_each_real_sheet_is_in_its_file_at_its_place`.

| Fault | Caught | By |
|---|---|---|
| The first reviewer's fault: LV1 "12" written as "13" | yes | EVERY only |
| The number of LV1 to LV7, each one at a time; WP4 75 | yes, all 8 | EVERY |
| LV4 "below" read as "at or below"; WP4 the same; the global `WORDS` "below" | yes | EVERY (plus `test_cell_types` and `test_printed_table` for the global one) |
| The reverse: no real sheet writes "at or below", so I did it on "at or above", LV1 and the global one; LV3 side low → high | yes | EVERY |
| Level word: LV3 info→warning; LV6 critical→warning; LV1 warning→critical; WP4 critical→warning | yes | EVERY |
| Unit: LV1 months→years; LV3 mV→V; WP4 %→percent | yes | EVERY |
| LV9 part WP4→WP3 | yes | EVERY |
| `? (Q2)` of LV8 → a number; `? (Q2)` → `? (Q3)`; LV5 number → `? (Q2)` | yes | EVERY (plus `test_every_real_sheet` for 2 of them) |
| Formula: divisor 0.21→0.2; WP4 divisor WP2→WP1; dividend and divisor swapped; dividend WP1→WP3 | yes | EVERY |
| Shown: decimals 2→3; cut→rounded; `? (Q3)` → "1 decimals, cut"; Shown dropped | yes | EVERY |
| General rules: GR1 60→61, s→min, maximum→minimum; GR2 3→4, min→s, kind dropped; GR3 6→7, h→min, a kind added; GR4 1→2, months→years; GR5 info→warning; GR6 28→29, a unit added; GR7 info→critical; GR8 warning→info; GR9 critical→warning | yes | EVERY |
| Durations: R35 60→61, s→min, maximum→minimum, keep going no→yes, a role added, dropped, one added; R37 default keep going yes→no; R46 5→4, min→s, keep going `? (Q28)`→yes and →`? (Q22)`; R36 a duration added | yes | EVERY |
| Sidewinder battery limit V14: 1.25→1.3, V→mV, warning→critical, `? (Q17)` side → "below", 1.25 → `? (Q17)`, limit dropped, limit added | yes | EVERY |
| Limits without a value: R35 `? (Q22)` → a number; R40 Q34→Q22; R35 entry dropped; R40 entry added; Q22 and Q34 swapped on R35 | yes | EVERY |
| WP4 limit dropped; WP4 limit added; WP3 limit added (its sheet has none) | yes | EVERY |
| **LV1 quantity ageFromInstallation → ageFromManufacture** | **no** | no Python test, and Dart `flutter test test/` gives `+963 ~1: All tests passed!` |
| **LV3 quantity millivoltsInAir → millivoltsInOxygen** | **no** | same |
| **LV1 cellType CT1 → CT2; LV3 cellType CT1 → all** | **no** | same |
| CT1 kind galvanic → solidState | no | same |
| GR1 `defaultFor` negativeCheck → positiveCheck, or dropped | not by any Python test | Dart only, through the decoder (draft_sheets_test "decoded as shipped" fails) |

Under four faults, `test_a_fault_in_the_file_is_found` also fails: f09, f10, f12 and f15 in `faults/results.txt`, the LV4 "below" read as "at or below", the LV1 "at or above" read as "above", the WP4 "below" read as "at or below" and the LV3 info → warning faults. The faulty generator and the test's own change cancel out, as the author says. This is noise, not a hole.

**(c) The test follows the sheet.**
- In repo2 I changed the sheets without touching the generator:
  - cell types LV3 10→11;
  - LV4 "warning when below 9.5" → "critical when below 9.4";
  - WP4 Shown → "3 decimals, rounded";
  - sidewinder V14 1.25→1.3;
  - R35 "60 s, maximum" → "61 s, minimum".
- The whole Python step gives `Ran 383 … OK`, and the generated file holds "11" and "9.4".
- The test holds no number of a sheet. Its only digits are the suffixes `'1'` and `'0'` of its own self-tests, and "12"/"13" in a docstring.

**(d) The test fails closed.** I called `SheetNumbers` directly on modified copies (probes/failclosed.py):
- An unknown form of Limit, Shown or a general rule's Value stops it with "cannot read".
- A Limit in a CT block stops it with "does not know".
- A Limit before any identified heading gives read 12 against a plain count of 13, so the test fails.

Two lines pass silently, and both are refused by sheet.py, so the generator never reads them:
- A Shown line in a CT block: Shown is not in the plain count.
- "- Limit:x", with no space after the colon: sheet.py gives `check 2.line`.

### Blocks the merge
1. **The generator writes question numbers, and other identifiers, that the decoder refuses** (finding 1, closed with a defect). This breaks D29, "the generator never writes a file that the decoder refuses".
   - **Proof by running:** I generated the cell-types fixture with every Q1 renamed Q01. `sheet.py check` accepts it. `decodeCellTypesFileText` (probe `repo/test/zz/q01_probe_test.dart`) gives `file false, errors 6: $.cellTypes[1].name.undecided: "cell-types.Q01" is not a question of this file … $.levels[4].questions[0]: "cell-types.Q01" is not an identifier of this place`. The unchanged fixture gives 0 errors.
   - **The same holds for every other code:** LV01, WP04 and R07 (probes/z0.py, z0json.py) are accepted by sheet.py and written by the generator. The decoder refuses them: `"cell-types.LV01" is not an identifier of this place`, `"cell-types.WP04" …`.
   - **The cause:** `isBlockId` at lib/data/format/format_values.dart:335-344 accepts only `[1-9][0-9]*`, and the schema at line 52 does the same.
   - This is older than this round: markers wrote Q01 since 272f7b6 and before. But the correction extends it to lists, and the new test `test_1_a_question_is_named_as_the_sheet_writes_it` (test_generate.py, about line 1091) asserts that such a file is written.
   - **I recommend (a): the generator refuses every block identifier and every reference written with a zero in front** (Q, LV, WP, R, V, C and the others). Each refusal gives the sheet, the line and the reason, as it already refuses `{V7.02}`.
   - Why (a):
     - The format has one spelling per identifier, and the kept database file of schema version 1 already holds files in that grammar.
     - (b) would have to widen `isBlockId` and the schema for every code, not only Q.
     - Under (b), Q1 and Q01, or LV1 and LV01, would be two different blocks in a shipped file: two names for things that look alike, in a safety checklist.
     - (b) is allowed by D31 but buys nothing: no real sheet uses a zero in front.
   - What (a) costs:
     - one check in `generate.py`;
     - `test_1_a_question_is_named_as_the_sheet_writes_it` becomes a test of the refusal (Q01 and LV01, for example);
     - the new sentence in checklist-format.md ("the file names `<m>.Q1` and `<m>.Q01`") is replaced by a line in "What the generator refuses";
     - the ordering code of `questions()` can stay.
   - Better later, but outside this round's ownership because sheet.py is not the implementer's: make check 4 of sheet.py refuse such an identifier, so that the checker and the generator agree.
   - What (b) costs: the schema pattern, `isBlockId` and its tests for every code, and the name collisions above.
2. **A fault in what a level judges ships with every test green** (finding 3, part not closed).
   - FORMAT.md, "The cell types sheet", says: "`Limit` has the grammar of a limit of a unit sheet, without a value identifier: the quantity is what it judges", and "`Cell type` is the identifier of a cell type, or `all`".
   - A copy of the generator that writes:
     - LV3 `millivoltsInAir` as `millivoltsInOxygen`, or
     - LV1 `ageFromInstallation` as `ageFromManufacture`, or
     - LV1 `cellType` CT1 as CT2, or LV3 as `all`

     passes all 383 Python tests and all Dart tests. The "below 10 mV info" threshold would then judge the wrong reading, or the wrong cells.
   - The author lists these keys as "not compared". The brief named only Limit, Duration, Value, Formula and Shown. But the hand check this test makes permanent (docs/step-7/reviews/m2-wave-2a/check-generated-files.md:106) compared the whole cell types file ("diffs 0"). Under the rule of my task, this blocks.
   - **Correction:** add to `READ['LV']` the keys `Cell type` → `cellType` (`all` → `"all"`, CTn → `cell-types.CTn`, or a marker) and `Quantity` → `quantity`. The `Quantity` words come from checklist-format.md:699. Add self-test faults for both.
   - At the same cost: GR `Default for` → `defaultFor` (`ROLES`), and CT `Kind` → `kind` (checklist-format.md:696, `solid state` → `solidState`).
   - Today a changed `defaultFor` is caught only because the decoder refuses the file.

### Does not block the merge
3. Before the gate of M2: the CT1 kind fault (galvanic → solidState) is caught by no test. No document I read says that the kind changes which levels apply, so it does not block. Fold it into correction 2.
4. Nothing: `Shown` and the general rules' `Value` and `Kind` are not in the plain count of the fail-closed check. A Shown line in a block the reader does not know is skipped, but sheet.py refuses such lines. The author could add Shown to the plain count, for symmetry.
5. Nothing: the self-test `test_a_fault_in_the_file_is_found` also fails, with no clear message, under some generator faults (the changes cancel out). It is harmless.

### Decisions the author took alone
- **Python, not Dart, for the test of finding 3:** sound. It runs in check.sh before the files are written, it tests `generate()`'s output and not stale files, and it takes `GENERATE_UNDER_TEST`.
- **No requirement number in the new tests:** sound. It is gate 1 of the plan, and gate.py reads only `*_test.dart` files.
- **The test reads more than asked (Rule lines, the Kind of a general rule):** sound. It should also read the level's `Cell type` and `Quantity`: see finding 2 above.
- **Questions in a list ordered by number, then by text, with no `int()`:** sound, but it becomes moot once (a) refuses zeros in front.
- **Leaving the Q01 choice to the main session:** right, since `lib/data/format` was in scope only if a point needed it. My recommendation is (a), above.

### Within the lens, nothing else
- No test was removed or weakened: the diff of test_generate.py has only additions.
- No domain value appears in the code or in the tests.
- Nothing changed outside what the brief allowed: sheet.py and docs/content are untouched.
- The check-35 sentence and the D31 paragraph in checklist-format.md (lines 25-29 and 209) read correctly. The D31 paragraph matches the D31 row of decisions.md.

### Requirements and gaps of the trace
- No requirement of M2 is named by these tests, rightly. PLAT-07 is not proven, on the seeding branch.
- I did not read section 4 of requirements-trace.md.

### What I did not review
- The seeding branch.
- REQUIREMENTS.md, plan.md and requirements-coverage.md beyond what this lens needs.
- The domain values of the sheets, which are the domain-checker's work. The sheet checker does not tie a Limit's number to its quoted origin: the change from 10 to 11 passed `sheet.py check`.

### Questions for Arnaud
none
