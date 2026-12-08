## Task W: the worksheet table, pure (M6, work item W-E)

The task is done. `tools/check.sh` exits 0 on my last commit, with a clean tree. I did not call the advisor.

### tools/check.sh
- **Final run, on 630f805, tree clean before and after.** Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-w/check3.log`. Its last lines:
  - `01:58 +4040 ~1: All tests passed!`
  - `test report: 146 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12161 of 12445 lines = 97.72% (minimum 85%), 134 files under lib/, 8 excluded`
  - The Linux integration tests: `00:42 +4: All tests passed!`, then `PASS`, then `exit=0`. The script runs these itself.
- **Coverage of my file** (from `coverage/lcov.info`): `lib/rules/worksheet_table.dart` LF 174, LH 156.
- **The first run (check0) does not count as a baseline.** It started before any change, but I created the test file while it was running. It exited 1 with `not run: test/worksheet/confirmed_readings_test.dart is not a suite of the report`, which is a race with my own new file, not a fault of `main`.
- **Two other runs:**
  - check1, on 7598757: exit 0.
  - check2: exit 0. It started on 97c0a4e, and I committed 630f805, a change of comments only, before its test step. So check3 was run again on 630f805.

### tools/gate.py
- `python3 -I tools/gate.py M5` → `M5: 27 requirements, 27 not proven` (exit 1)
- `python3 -I tools/gate.py M6` → `M6 LIN-07: 1 test file(s): test/worksheet/confirmed_readings_test.dart`, then `M6: 11 requirements, 10 not proven` (exit 1)
- `python3 -I tools/gate.py M7` → `M7: 35 requirements, 34 not proven` (exit 1). Its only proven line, CHK-14, comes from tests that already existed.

### Worktree and commits
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-3`
- **Branch:** `worktree-wf_7a297838-bd1-3`
- **Started from:** b1869aa. `git merge-base --is-ancestor b1869aa HEAD` and `git merge-base --is-ancestor main HEAD` both exited 0.
- **Commits** (all mine, none amended, no merge, no push):
  - `7598757`: the table and its gate test.
  - `432cf2c`: a value saved at a row that does not fill its column is not shown.
  - `97c0a4e`: invented variants of the files, each said as not shown.
  - `630f805`: the quotes kept only for the oracle and for the order of the rows no longer name LIN-03 and LIN-09, which this test does not prove.
- `git status --short`: empty.

### What I built
1. **`lib/rules/worksheet_table.dart`**, one pure function `worksheetTable` (commit 7598757).
   - It imports only lib/rules, core/numbers and data/format. The numeric-literal lint exits 0, and `pure_rules_test` and the wall test pass.
   - Every computed entry comes from `computePart`, and for the linearity from `shownForLimits`. These are the two functions with which `judgeRun` judges the worksheet. So the number shown is the number the 75 % limit judges: one exact fraction, cut once.
   - The values it reads are picked as `judgeRun` picks them:
     - only at rows that apply and whose `fills` name the column;
     - for one cell and one part, the later row wins;
     - the table rows are the unit positions in increasing order, each with the cell the run holds there;
     - values are paired by the cell they are about (`AboutCell`), never by the order of typing or by cell identifier.
   - What is shown when nothing can be computed:
     - A missing or half-typed reading gives `EntryEmpty`, never 0.
     - A reading of zero in air gives `EntryNotShown(zeroDivisor)`.
     - A display the sheet left open gives `EntryNotShown(WaitsFor(question))`. This covers C2 while Q3 is open (decision D61 (i)).
     - Above 100 % the value is shown as it is.
2. **`test/worksheet/confirmed_readings_test.dart`** (commits 7598757, 432cf2c, 97c0a4e, 630f805): 29 tests, on the real generated `assets/checklists/` files.
   - **The oracle is written apart.** It is a `Q` class of BigInt fractions with its own parser, and never uses ExactDecimal, `computePart` or the table.
     - Its divisor 0.21 is read from the quoted sentence of line 114, and its 2 decimals from line 121. The test also checks that the shipped file writes the same numbers.
     - It is checked against the example of line 124 (74.996 → 74.99) and against Arnaud's handwritten "/ .21" column.
   - **The gate rows:**
     - Every worksheet row of `docs/step-2/scans-reference-readings.json`: 6 sheets × 3 = 18 rows, as the plan's verdict 7 counted. The readings come from their `value` fields. The computed column of that file is never read.
     - Per cell: C4 equals the oracle, has exactly 2 decimals, and C1 and C3 show the typed numbers. `judgeRun` gives a critical warning if and only if the shown value is below the 75 of line 124.
     - His handwritten linearity (coefficient or percentage) matches the exact value within a cut or a rounding of his last digit.
     - At least one real row differs between cut and rounded.
   - **The invented edge rows:**
     - exactly on the limit (75.00, no warning);
     - one digit under it (74.99, critical);
     - the 74.996 example;
     - 200 % shown and nothing raised;
     - readings missing, not typed or half typed (empty, never 0);
     - zero in air (not shown, `zeroDivisor`) and zero in oxygen (0.00 shown);
     - positions apart from cell ids and from the order of typing;
     - a position with two cells or none, and a cell at no position (`unplacedCells`);
     - a stray value at a row that does not fill the column;
     - the columns: who fills them, `filledAt`, unit %, `showsLinearity`, `shows` each once;
     - C2 under Q3, named "present behaviour, not decided".
   - **The variants of the files** (invented, in memory): a definition left open or missing; a column part left open or missing; the filling, the holding, the type held, the decimals or the rounding left open; "rounded"; a non-linearity value with decided decimals; a printed table.
   - **One test shows the table computes with the rule:** its fraction equals `computePart`'s and its shown value equals `shownForLimits`'s.

### Where I left the plan or the map, and why
- **The signature differs from map-m6's** `worksheetTable(model, cellTypes, worksheetId, values, cellsByPosition)`. I take `RunJudgementInput`, which is the exact input of `judgeRun`, plus `positions` and `cells`. A pure function cannot loop 1..n without a literal, which the lint forbids, so the positions are given by the caller.
- **"Use computePart and shownForLimits only" has one exception.** A computed value that is not the linearity, with decimals decided by its sheet, is cut with `ExactDecimal.divideCut` on `computePart`'s fraction. `shownForLimits` refuses non-linearity values, and no shipped sheet has such a case: today WP2 waits for Q3.
- **"Paired by cell id" (map) and "paired by position" (task) both hold.** Rows are positions, and values are matched to the cell at that position by their subject.
- **The hardware filter is a private copy of `judgeRun`'s `_rowApplies`.** Task L owns the shared "rows that apply" function. Once L lands, the table should call it.
- **Only the 18 rows of the plan are used.** The post-flood table (`other_handwriting`) and the N1/N2 sheets, which the M3 check used, are left out.

### Requirements my tests now name, each beside its sentence of REQUIREMENTS.md
- **LIN-07** (L121, "The coefficient is shown as a percentage with 2 decimals (more is useless)."): the 6 per-sheet gate tests and the columns test.
- **LIN-19** (L124, "That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."): the per-sheet tests, the 74.996 test and the oracle test.
- **PRE-35** (L209, "Where both readings exist, the linearity is computed."): the per-sheet tests and the missing-reading test.
- **LIN-18** (L124, "The 75% is judged on the value shown with 2 decimals."): the per-sheet tests and the on-limit test.
- **LIN-10** (L124, "I wouldn't dive with a number below 75%: it is a critical warning."): the on-limit test.
- **LIN-11** (L124, "There is no warning level above 75% and no rule for a result above 100%"): the 200 % test.
- Of these, the gate tool counts only LIN-07 for M6. The others belong to the sections of M3 or MC.
- **LIN-06 is not named.** The worksheet shown at its rows is a screen matter, task P.

### The faults
Each fault was planted in a copy in `/tmp/claude-1000/s/999080772659/scratchpad/trip-w/`, run against the test file of 432cf2c, then removed. The logs are `fault-*.log` there.
- **F1, rounded instead of cut:** failed the 6 sheet tests (`Expected: '90.82' Actual: '90.83'`, `'90.88'/'90.89'`), the handwriting test, the 74.996 test and the pairing test.
- **F2, a missing computed value shown as 0:** failed the missing-reading test and the Q3 test (`Expected: EntryEmpty Actual: EntryComputed[0.00…]`).
- **F2b, a missing typed value shown as 0:** failed the missing-reading test.
- **F3a, paired by the order of typing:** failed the pairing test (`'89.65'/'88.12'`) and the missing-reading test.
- **F3b, paired by cell identifier:** failed the pairing test (`'89.65'/'88.12'`).
- **F3c, the cells of positions 1 and 2 swapped:** failed the 6 sheet tests (`'90.82'/'90.59'`), the on-limit test, the pairing test and others.
- **F4, capped at 100:** failed the above-100 test (`Expected: '200.00' Actual: '100.00'`).
- **F5a, the oracle replaced by the code under test, the code correct:** exit 0, all pass.
- **F5b, the oracle replaced and the rounding fault planted:** the 6 per-sheet gate tests PASS, so they prove nothing then. Only the 74.996 sentence test (`'74.99'/'75.00'`) and the cut-versus-rounded counter (`Expected: a value greater than <0> Actual: <0>`) fail. My oracle differs from the code because it is BigInt fractions with its own parser, its divisor and decimals read from the sentences.
- **F6, dividing by the theoretical value cut first:** failed the 6 sheet tests (`'90.82'/'90.83'`), the pairing test, the stray-value test and the "computes with the rule" test.
- **F7, a value read at any row:** failed the stray-value test (`Expected: 10.4 Actual: 20.1`).
- **F8, the texts shown not deduplicated:** failed the columns test (`[TX10, TX11, TX10, TX11]`).
- **F9, C2 shown although Q3 is open:** failed the Q3 test (`Actual: EntryComputed[49.52…]`).
- **F10, zero in air shown as 0.00:** failed the zero test.
- **F11, positions not sorted:** failed the position test (`Expected: [1, 2, 3] Actual: [3, 1, 2]`).
- **F12, a position with two cells takes the first:** failed the position test (`Expected: empty`).

### FOR THE NEXT TASKS: the API as built (`package:universal_ccr_checklist/rules/worksheet_table.dart`)
- **`WorksheetTable worksheetTable(RunJudgementInput input, String worksheetId, {required Iterable<int> positions, required Iterable<RunCell> cells})`**
  - `input` is the same input as `judgeRun` (frozen list, model, cell types, values, hardware options).
  - `positions` are the unit positions, for example 1..unitCellCount, deduplicated and sorted.
  - `cells` are the cells of the unit at the run date, each with its position.
  - It throws `ArgumentError` for a worksheet id that the model does not have.
- **`WorksheetTable`** holds:
  - `worksheet`;
  - `notDone` (a `Why?`): the definition is undecided (`WaitsFor`) or missing (`notInDefinition`);
  - `shows`: the worksheet's texts, then the definition's, each once;
  - `columns`;
  - `rows`, one per position;
  - `unplacedCells`: cells with values in this worksheet that are at no position. The screen must say so.
- **`WorksheetTableColumn`** holds:
  - `column` (id, label, limits), `id`;
  - `bodyId`, `body`;
  - `notDone`: the part is undecided or not in the definition;
  - `filledAt`: the ids of the rows that fill it, in list order. This tells the parts which column takes input at which row;
  - `filled`, `unit` (a `Decided<FormatUnit?>?`), `showsLinearity`.
- **`WorksheetTableRow`** holds `position`, `cellIds`, `cellId` (non-null only when exactly one cell) and `entries`.
  - `entries` is keyed by column id, one per column, and is EMPTY when the position does not hold exactly one cell.
- **`WorksheetEntry`** is sealed:
  - `EntryEmpty`: show nothing, never 0.
  - `EntryTyped(RunValue value)`: `number` is never null. The screen's own field still shows the typed text.
  - `EntryComputed(ExactDecimal shown, Computed computed)`: `shown` is cut at the sheet's decimals, for example `93.00`. `computed.inputs` holds the RunValues where `judgeRun` places its warnings (C4's warning sits on the C3 value).
  - `EntryNotShown(Why why)`: `zeroDivisor`, `roundingNotDefined`, `notInDefinition`, or `WaitsFor(question)`. For C2 today this is `cell-types.Q3`, read from the file.
  - `EntryPrinted(Decided<LocalizedText>? content)`.
- **The table does not give warnings.** Take them from `judgeRun`, by value.

### Decisions taken
1. **What the table takes as input.** It takes `RunJudgementInput`, so it reads exactly what the judge reads, plus the positions and cells.
2. **A position without exactly one cell has no entries.** The row still carries its `cellIds`. Values of cells at no position are listed in `unplacedCells`, never shown under another position.
3. **A typed number that is not a number gives `EntryEmpty`.** The table holds no text (D61 (b)).
4. **A computed value that is not the linearity is shown only when its sheet decides cut decimals.** Rounded, absent or open gives `EntryNotShown` with the reason or the question.
5. **`shows` lists the worksheet's texts, then the definition's, without duplicates.**

### Changes needed in files that are not mine
- **`docs/step-7/database.md`:** nothing. No schema, layer or seam was touched.
- **`docs/step-7/rules.md`, section 2.6:** I propose this row, word for word:
  `| worksheetTable(input, worksheetId, {positions, cells}) (lib/rules/worksheet_table.dart) | the table of one worksheet of a run as the screen shows it: one row per position, each column the number typed, the value computed by computePart and, for the linearity, shownForLimits (the value the limit judges, cut), or why nothing is shown (missing: nothing, never 0; zeroDivisor; the question of a display left open) | the worksheet part of M6 |`
- **When task L's shared "rows that apply" function lands,** `worksheet_table.dart` should call it instead of its private copy.

### What I did not do
- I did not touch the linearity rule, any shared file, the schema or the wall.
- No existing test changed.
- I did not include the post-flood table or the N1/N2 readings.
- I did not name LIN-06.
- I did not test the hardware filter on a row with hardware (no shipped row has one); about 18 lines of my file are not covered.
- I started no device and no Android build.
- I deleted my scratch copy. Only the logs and the fault script remain, in `/tmp/claude-1000/s/999080772659/scratchpad/trip-w/`.

### Questions for Arnaud
None.
