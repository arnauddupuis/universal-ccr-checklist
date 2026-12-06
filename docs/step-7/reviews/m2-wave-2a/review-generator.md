## Review of M2, second wave, part a: the generator (lens: the generator as a program)

### 1. What I reviewed
- **Commit:** b5ffa93 (branch worktree-wf_4e663f6c-1bd-2, on top of 240d131), diff `240d131..b5ffa93`.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w2a-gen
- **Files:** tools/content/generate.py, tools/content/tests/test_generate.py, test/data/format/draft_sheets_test.dart, the new step of tools/check.sh, .gitignore, and the new section of docs/step-7/checklist-format.md.
- **Where I ran my trials:** copies under /tmp/claude-1000/rev-gen/. `repo` is a copy of the checkout. `repo2` is a copy with `.dart_tool` and the cell-types.md draft of the main checkout (sha256 50d24573f13b011a1a2ac9b89e65ce327b03093fc203c2d30fa679326686fe12). The throwaway Dart test is `repo2/test/zz_review/decode_review_test.dart`, and my scripts are in /tmp/claude-1000/rev-gen/scripts/.

### 2. Checks
- **`tools/check.sh` in the review checkout:** exit 0. Last lines: `coverage: 3923 of 3936 lines = 99.67%` … `00:03 +2: All tests passed!` / `PASS`.
  - The new step printed `assets/checklists/app-texts.json: written from docs/content/app-texts.md` and the same line for sidewinder.json.
  - `test report: 36 suites, 1 skipped test(s), 1 allowed`. The skip is the one listed in tools/skipped-tests-allowed.txt before this commit.
- **`git status --short`:** empty before, empty after.
- **`python3 -I tools/gate.py M2`:** exit 1. DATA-04 is now listed as proven by draft_sheets_test.dart; PLAT-07 is NOT PROVEN (not this task).
- **The other path (cell-types.md present), in repo2:**
  - `generate.py folder docs/content assets/checklists` exit 0, and it writes three files.
  - `flutter test test/data/format/draft_sheets_test.dart`: `+10: All tests passed!`.
  - The Sidewinder file is decoded through the one entry point with the real cell types draft, with no error.
- **Not run:** tools/content/mutation.py, and anything that needs a device (none is in this part).

### 3. Findings

#### Must be corrected before the merge

**M1. The sheet check accepts a placeholder with a leading zero; the generator writes it and the decoder refuses the file** (proven by running).
- Where: generate.py:77 `PLACEHOLDER_RE = r'\{([VC]\d+)(?:\.(\d+))?\}'`, and line 274, which writes the cell string as it is.
- Trial: in the workable sample, `{V5.2}` was changed to `{V5.02}`. `sheet.py check` passes (the generator runs it first). The file holds `{sample-unit.V5.02}`.
- The Dart decoder: `$.lists[0].sections[0].rows[2].text.en: {sample-unit.V5.02} is not a placeholder of a value or a column of this file … (badPlaceholder)`.
- Correction: refuse a cell number with a leading zero, with the line and the reason, and add a test case. Better: take the placeholder grammar from sheet.py (see M4).

**M2. `Limit V<n>: none` after a `Printed limit`, with a `Hardware` sub-line, gives a file the decoder refuses** (proven by running).
- Where: generate.py:289–292. `extra` holds the hardware and is put on `{"none": true, …}`.
- Trial: in R7, `- Limit V2: warning when above 7 bar` was replaced by `- Limit V2: none` / `  - Hardware: not O1` / `  - Origin: PROPOSED`. Sheet check and generator both pass.
- The decoder: `…limits[0].hardware: Unknown key "hardware". The keys allowed here are: none, printed, sources. (unknownKey)`.
- The specification (checklist-format.md, "Limits") says that "a limit of a value may have `hardware`", so the decoder and the specification disagree.
- Correction: under D25, either the decoder and the schema accept `hardware` on a `none` limit, or the generator refuses it and it is added to the list "Refused by the decoder and by no check of the sheets". A test case either way.
- Related: a plain `Limit V3: none` (not after a printed limit) with a Hardware sub-line gives no entry, so its condition is dropped without a word. That follows "`none` → no entry", but say it in the specification.

**M3. The generator crashes, instead of refusing, on a whole number of more than 4300 digits** (proven by running).
- Where: generate.py:200, `int(text)` in `whole()`, with no bound on the length.
- Trial: `- Version: 1` followed by 5000 zeros in the cell types sheet. `sheet.py check` exits 0. The generator raises `ValueError: Exceeds the limit (4300 digits) for integer string conversion`. The same happens for `Cells allowed` with 5000 digits in a unit sheet.
- The step `folder` in repo2: exit 1 with a traceback, no `sheet:line: refused` message, and sidewinder.md not tried (only app-texts.json was left in the folder). The spec's "Every sheet is tried" is therefore false on a crash.
- Correction:
  - Bound the length before `int()`, as `decimal_problem` does.
  - Catch any exception per sheet in `generate_folder` and report it, so that every sheet is still tried.
  - Add a test case for each.

**M4. The claim "never with a grammar of its own" is false.**
- Where: checklist-format.md, "The generator" ("It reads a sheet with the parser of `tools/content/sheet.py`, never with a grammar of its own"), and the module docstring. The brief asked for exactly this.
- generate.py:51–78 rebuilds its own patterns: `LIMIT_RE`, `rule_re`, `DURATION_RE`, `VALUE_RE`, `HOLDS_RE`, `SHOWN_RE`, `GRULE_RE` and `PLACEHOLDER_RE`.
  - The first seven use sheet.py's atoms, and by reading I found them equivalent to sheet.LIMIT, rule_re, DURATION, VALUE, HOLDS, the Shown pattern (sheet.py:1016) and the grule pattern (sheet.py:1007) today.
  - `PLACEHOLDER_RE` already disagrees with check 18 (M1).
  - The splits on `' divided by '` and `', '` (Cells allowed, Fills, Made from, Shown after) match the sheet grammar.
- If sheet.py changes, `m.group` on None raises AttributeError, which is the crash path of M3.
- Correction: either move the named-group forms into sheet.py and import them, or add a test that the language of each pattern is the language of sheet.py's. Then correct the sentence of the specification.

#### Should be corrected, can come later

**S1. One question of two is dropped silently** (proven by running; can come in part b).
- `Formula: ? (Q1) divided by ? (Q2)` gives `{"undecided": "cell-types.Q1"}`: Q2 is named nowhere for WP4 (generate.py:396, `QM_ANY.search` keeps the first).
- A tolerance `more than 7 ? (Q2) from 9 ? (Q5)` gives `unit` with Q2 only (generate.py:310).
- For unit sheets, RealSheets.test_every_real_sheet would catch it. The cell types file has no `questions` and no test looks at it, so it goes unseen there.
- The specification covers only "one identifier is `? (Qn)`".
- Correction: refuse two different questions in one formula or tolerance, or say in the specification which one is kept.

**S2. DATA-04 is named by a test that proves only part of it** (part b, once cell-types.md is merged).
- The quote is exact: it matches REQUIREMENTS.md line 56 word for word, including the backticks.
- What is proven: the battery value (V14) in V; values in bar (V18, V19) of type number; and exactly one limit number read exactly. The run printed "1 numbers of limits read exactly", and the thresholds are only `> 0`.
- "milliVolts … are floats" is proven in neither path. With cell-types.md present (repo2), the worksheet loop asserts nothing on the parts. The generated cell types file does type WP1 and WP3 as cellMillivolts…/mV, and WP2 as number/mV.
- The test name "each value … carries its type and its unit" claims more than it checks: V3 is `number` with unit `null`, and that is not asserted either way.
- My judgment: what the author prints as open is honest. But gate.py now lists DATA-04 as proven.
- Correction: when the cell types file exists, assert the type and unit of each part that a worksheet column cites. Until then, mark DATA-04 as partly proven in gates.md.

**S3. Refusals listed in the specification that no test covers** (now).
- `Shown` on a printed column: the generator refuses it (my trial: `sample-unit.md:126: refused: "Shown" on a part that the form prints`), but no test holds it.
- A number of cells that does not fit a 64-bit integer: refused in my trial, no test.
- `Id: app-texts`: refused in my trial, but only `cell-types` is tested.
- A column limit in another unit: refused in my trial, no test.
- The string refusals on printed limit or duration words, and on origin references: not tested.
- `Formula` on a printed column is listed as refused by no check of the sheets, but check 33.formula refuses it (my trial). Take it out of the list.

**S4. The filter of the path without the cell types file is an allow-list** (now, small).
- draft_sheets_test.dart:73–78 keeps only `textMissingAcross`. Today it hides only the four errors that need the cell types (definitionMissingAcross, partMissingAcross, defaultMissingAcross, defaultKeepsGoingAcross, read in cross_file_check.dart). A future cross-file check that does not need the cell types would be hidden.
- Correction: drop those four by name instead.

**S5. A real sheet that the generator refuses stops check.sh before the new step** (remark on the step order).
- I tried this in repo2 with `Value V14: battery B1, %, optional`, which `sheet.py check` accepts. `RealSheets.test_every_real_sheet` fails first, in the unittest line of the "content sheets" step (`ERROR: … sidewinder.md:475: refused: a limit in V of something in %`).
- So the per-sheet loop and the new step never run, and "every sheet is tried" is not what the user sees. The order itself is right: after the sheet checks, before the analysis.
- Correction: keep it, but say so in the specification, or make RealSheets report rather than stop.

**S6. Things for later milestones.**
- M12 / device test (part b): the build must run the generator first. The specification says so for a fresh checkout; the build scripts and the device-tester recipe must too.
- `generate_folder` removes only stale `*.json` files. Another file left in `assets/checklists/` would be shipped as an asset; draft_sheets_test catches it ("no other file").

#### Remarks
- `Shown: 01 decimals` gives `1` and `{V…}` in a Label or an Option is written as literal text. Both decode. Neither changes the meaning, but the second shows braces to the diver. It belongs with the brace case already in "Accepted today, to decide".
- The seal is sound, but its proof lies in sheet.py.
  - Every tamper I tried was refused by checks 38 and 39 of sheet.py, never by `check_seal` or `check_versions`, whose own tests have to bypass those checks: one character of the body, of the Fingerprint, of the date, of His words, of VALIDATIONS.md, of an `L1=` version, of a list Version; VALIDATIONS.md empty or deleted; a renamed line.
  - A validation part removed by hand gives `"state": "draft"`, and `--sealed-only` refuses it.
  - I found no way for a draft to give "sealed".
- The check.sh diff is the one allowed step (6 lines). .gitignore has 3 lines instead of the one the brief named; this is harmless.
- Gate 2: no number, unit list or text of a real sheet in generate.py beyond the vocabulary of the format. The bounds of 40 characters and 2^63−1 are engineering bounds of checklist-format.md. The test values are invented, or are quotes of REQUIREMENTS.md lines 37 and 205.
- Point 1 sweep (Python diff of the generated JSON):
  - Each single change landed exactly where it should, and nowhere else: every limit word, level, unit, required/optional, mandatory/optional tick, duration number, unit, kind and keep going, role, hardware condition, the order of rows, options, limits, Made from, Fills and Shows, and a `? (Qn)` in place of each part of a limit, value, duration, rule or role.
  - Quotes, a backslash, non-ASCII letters, a no-break space, a zero-width space inside a text, and trailing spaces inside quotes are all carried exactly.
  - A trailing space at the end of a line is refused by check 1. Right-to-left override and "shows nothing" are refused with the line.
  - On the real Sidewinder draft (repo2): V14 number and level, the word decided, a duration's kind, number and unit, and the keep going of the `default` duration: each gave exactly one change. V14 in % with a limit in V was refused at line 475.
  - The Dart decoder accepted every generated variant except M1 and M2.

### 4. Requirements without a test; gaps of the trace
- DATA-04 is named, but only partly proven (S2).
- Section 4 of requirements-trace.md, gaps that touch this work, as far as I scanned them:
  - **G33** (decimals entered): D21 answers it, and the generator never writes `maxDecimals` (spec item 12).
  - **G34** (the import/export format): not this task.
  - **G17** (where the number and type of cells live): the format carries it through cellsAllowed and the parts.
- None is newly opened by this commit.

### 5. What I did not review
- The value-by-value comparison of the real sheets with their files (the domain-checker's).
- lib/data/format itself, beyond the probes above.
- tools/content/mutation.py.
- I did not read in full: the plan sections, D20 to D27, and FORMAT.md beyond the parts cited.
- The author's 78 fault runs (the scripts are outside the repository).
- The draft cell-types.md I copied may change in the main checkout; my run used the sha given in section 1.

### 6. Questions for Arnaud
none
