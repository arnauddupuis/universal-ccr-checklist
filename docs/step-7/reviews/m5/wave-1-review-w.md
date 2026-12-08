## Review of task W: the worksheet table, pure (M6 W-E)

**Verdict: merge.** No fault makes the table show or record a wrong value. Four points should be corrected later; none blocks the next wave.

### 1. What I reviewed
- **Commit:** 630f8052e86550f76ef327207c1b4627c20898a3 (branch worktree-wf_7a297838-bd1-3, cut from b1869aa).
- **Checkout:** a detached checkout in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-9. `git rev-parse --show-toplevel` and `git rev-parse HEAD` confirm it.
- **Diff:** two new files, `lib/rules/worksheet_table.dart` (485 lines) and `test/worksheet/confirmed_readings_test.dart` (1176 lines). No existing file changed, nothing under `input_data/`, no schema change.

### 2. Checks
- **`tools/check.sh`, run in my checkout: exit 0.** Its last lines:
  - `03:31 +4040 ~1: All tests passed!`
  - `test report: 146 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12161 of 12445 lines = 97.72% (minimum 85%)`
  - the Linux integration tests: `01:19 +4: All tests passed!`, `PASS`
  - The log is `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-w/check.log`.
- **`git status --short`:** empty before and after. The author's tree was clean.
- **`python3 -I tools/gate.py M6`:** exit 1, `M6: 11 requirements, 10 not proven`. Only LIN-07 is proven, by this test file. The other ten belong to the parts of later waves.
- **Not run:** nothing of this task needs a device.

### 3. My lens: arithmetic and pairing

**(1) One computation: holds.**
- The only division in the file is `divideCut` (line 482). It cuts the fraction that `computePart` gives, for a computed value that is not the linearity and whose sheet decides cut decimals. No shipped sheet has such a value.
- The linearity goes through `computePart` and then `shownForLimits` only, the two functions `judgeRun` uses (judge_run.dart:949-954 and 996-1000). I found no second implementation of the division or of the cut.
- Not the arithmetic, but the table copies about 80 lines of `judgeRun._judgeWorksheet` (judge_run.dart:621-689 and 236-251): the choice of the rows that fill a column, the hardware filter, how a definition and its parts are resolved, and which value wins. I read the two copies side by side and they agree today. Faults R2 and R3 below show that no test holds them together.

**(2) My oracle: 0 mismatches.**
- I wrote it in Python with exact fractions (`fractions.Fraction`), sharing no code with the application. It computes o2 / (air / 0.21) × 100, cut at 2 decimals (REQUIREMENTS.md, Linearity worksheet, steps 2 and 4, L121 and L124).
- It covered 2044 pairs:
  - the 18 worksheet rows of `docs/step-2/scans-reference-readings.json`;
  - 2000 invented pairs with 1 or 2 decimals;
  - 26 edge pairs: 75 and 75.00 give 75.00 with nothing raised; 74.99, 74.996, 74.999 and 7.499/2.1 give 74.99 critical; 75.001 gives 75.00 with nothing raised; 45.0/12.6, 30/8.4 and 25/7 give exactly 75.00; 44.99/12.6 gives 74.98 critical; air 0, 0.0 or 0.00 is not shown (`zeroDivisor`); oxygen 0 gives 0.00 critical; 210 % and 209979.00 are shown as they are, not capped.
- The table matched the oracle digit for digit on all 2044 pairs (`compared 2044, mismatches 0`).
- `judgeRun` raised a critical warning exactly when the oracle's shown value is below 75, with the limit of 75, low side, the number itself not raising, as `assets/checklists/cell-types.json` WP4 gives it.
- The oracle's own values for the 18 real rows: 90.82, 90.59, 90.65, 90.88, 90.07, 90.88, 89.88, 91.00, 88.26, 89.71, 90.76, 87.83, 94.07, 93.00, 92.92, 90.36, 88.98, 89.29.
- A missing or half-typed reading gives `EntryEmpty`: never 0 and never a division.
- A comma as typed never reaches the table: `RunValue` holds only a number, and `ExactDecimal.parse("12,3")` throws `FormatException: not a canonical decimal`. Reading the comma belongs to M5's number field (D21), not to this table.

**(3) Pairing: holds.**
- Three cells whose ids do not follow their positions, typed in a shuffled order with oxygen before air: `[1:17:90.59, 2:88:71.18, 3:41:90.82]`, as expected.
- A cell replaced between the two readings (cell 5 in air, cell 9 in oxygen, both at position 1):
  - with 9 placed at position 1: C1 empty, C3 typed, C4 empty, and `unplacedCells` is [5];
  - with both at position 1: no entries for that row;
  - in both cases `judgeRun` raises no linearity, so nothing is paired across two cells.
- A seam risk: the table takes its positions from its `cells` argument, while `judgeRun` takes them from `input.cells`. When I gave input.cells 10@1 and cells 10@2, the table put cell 10 at position 2, with no error.

**(4) The implementer's oracle is apart from the code: holds.**
- It is BigInt fractions with its own parser. Its divisor and its decimals are read from the sentences quoted from REQUIREMENTS.md.
- R13 (rounding planted in the shared `shownForLimits`) fails 9 tests.
- R14 (the same rounding, with the test's oracle made to round as well) still fails 3 tests: the LIN-19 sentence check, the 74.996 test and the cut-versus-rounded counter. This confirms the implementer's F5b: the six per-sheet tests then pass, but the oracle is held to the sentence of L124.

**(5) Is the table enough to draw W1 at R11 and R42 without computing?**
- Yes. It gives:
  - the label and unit of each column;
  - who fills it (`filled`) and the rows that fill it (`filledAt`: C1 and C2 at R11, C3 and C4 at R42), so a column takes input where it is filled at the current row and filled by the diver;
  - one entry per cell and column;
  - the texts shown (`shows`, TX10 and TX11, each once).
- C2: `EntryNotShown(WaitsFor('cell-types.Q3'))` when the air reading is typed, `EntryEmpty` when it is not. D61 (i) wants "a dash per cell and one line that its display is not decided", so the part must draw the dash for both. When nothing is typed yet, Q3 is carried only by `column.body.shown` (an `Undecided<Shown>`), not by the column's `notDone`.
- Not in the table: the name of each sensor (W-F asks for it; the table has only the cell id) and the warnings, which come from `judgeRun`.

### 4. Faults planted (16, in a scratch copy, each run against `test/worksheet/confirmed_readings_test.dart`)

| Fault | Result |
|---|---|
| R1 linearity shown with 3 decimals | 13 tests fail (the 6 per-sheet tests among them) |
| R2 the first row wins, not the later | **survives**, exit 0 |
| R3 the hardware filter dropped | **survives**, exit 0 |
| R4 a zero divisor shown as empty | the zero test fails |
| R5 positions not deduplicated | the position test fails |
| R6 the unplaced cells never named | the position test fails |
| R7 Q3 hidden behind `roundingNotDefined` | the Q3 test fails |
| R8 a typed entry taken from the wrong part | 7 tests fail |
| R9 the coefficient shown instead of the percentage | 13 tests fail |
| R10 a missing definition not said | its variant test fails |
| R11 a non-linearity value cut at one decimal more | its variant test fails |
| R12 `shownForLimits` (shared) at one decimal more | 13 tests fail |
| R13 `shownForLimits` (shared) rounded half up | 9 tests fail |
| R14 R13, plus the oracle made to round | 3 tests fail (as in 3 (4)) |
| R15 a printed column shown as empty | the printed-table test fails |
| R16 the first of two cells at a position takes the entries | the position test fails |

The logs are `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-w/fault-R*.log`. R2 and R3 cannot change anything on the shipped Sidewinder: each W1 column is filled at one row only, and no row with fills carries hardware.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **The copy of `judgeRun`'s value selection and row filter is held by no test** (R2, R3 survive). Where: when task L lands its shared "rows that apply" function. Call it from both, and add one invented-model test where a column is filled at two rows and one where the row has hardware, comparing the table with `judgeRun`. Better still, extract the selection of the worksheet values (judge_run.dart:621-689) into one function that both call.
2. **Two sources for the cell positions** (`cells` argument against `input.cells`). Where: the next wave (the view model of M5 or P). Build both from the same `runCellOf` rows, or have the table assert that each cell present in both has the same position.
3. **The schema keeps `cell_position` on each value as written** (schema.drift:322-325), but `RunValue` does not carry it and the table uses the cell's position as it is now. A cell corrected after a run (M4) would move in the history table. Where: M7 history, after the trip.
4. **Unreachable fallbacks** at worksheet_table.dart:437 (`ShownNumber() => const EntryEmpty()`) and 458-460 would hide a broken invariant behind an empty or "not shown" cell. Where: the Thursday correction round. Throw a `StateError` instead.

### Remarks
- The signature differs from map-m6 (`RunJudgementInput` plus `positions` and `cells`). That is justified: the table reads exactly what the judge reads.
- LIN-06 is left to task P, which is right.
- Of the requirements the test names, LIN-19, PRE-35, LIN-18, LIN-10 and LIN-11 are counted by `gate.py` for M3 or MC, not M6. The per-sheet, 74.996, on-limit and above-100 tests prove what each claims.
- Gap G23 of the requirements trace: there is no linearity rule for solid state cells. The table shows a linearity for any cell type, and `judgeRun` decides by type. It does not touch the Sidewinder trip (galvanic).

### FOR THE NEXT WAVE
- **Where C4's warning sits.** `judgeRun` places C4's warning on the C3 RunValue: `place.valueKey` is the C3 id, the cause is `computedLimit`, and the limit key is `cell-types.WP4#limits[0]`. The C3 value also carries its own `valueLimit` warning (above 60 mV). The worksheet part must route each warning by its cause and limit key, never by the value alone. `EntryComputed.computed.inputs` gives the values.
- **C2 while Q3 is open.** Draw the dash for both `EntryNotShown(WaitsFor(Q3))` and `EntryEmpty`. Take the question for the one line from `column.body!.shown`: it is there even when nothing is typed.
- **Rows without entries.** `entries` is empty when a position does not hold exactly one cell. `unplacedCells` must be said on the screen.
- **The sensor name** is not in the table: take it from the cell by `row.cellId`.
- **Text-only values.** `EntryTyped` has no text. A value saved as text only (D61 (b)) shows `EntryEmpty` at R42, where C1 is read-only. That is consistent with "judged as missing".

### Questions for Arnaud
None.

Verdict: merge
