## Domain check of task W: the worksheet table and its test on the confirmed readings

**What I checked.** Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-3`, HEAD `630f805` (checked with `git rev-parse --short HEAD`), `git status --short` empty. The change against b1869aa touches 2 files: `lib/rules/worksheet_table.dart` (+485) and `test/worksheet/confirmed_readings_test.dart` (+1176).

I also read:
- `REQUIREMENTS.md`, lines 107-127, 150, 194, 207 and 209
- `docs/content/cell-types.md` (WD1, WP1 to WP4, LV9, Q3)
- `docs/content/sidewinder.md` (W1, C1 to C4, R11, R42)
- the generated `assets/checklists/cell-types.json` and `sidewinder.json`. They are present in the worktree and not committed.
- `docs/step-2/scans-reference-readings.json` and `docs/step-2/scanned-checklists-analysis.md`
- `docs/step-7/m1-new-sheets-readings.md`
- `docs/step-7/requirements-reading.md`
- `docs/step-7/reviews/m3/check-on-real-values.md`
- D61 in `docs/step-7/decisions.md`
- `lib/rules/computed.dart` (`computePart`, `shownForLimits`, `_perCent`)

**Items: 18 readings rows, 14 handwritten linearities, 5 formula parts, 2 limit items, 9 quoted sentences = 48 items. All 48 checked, none sampled.**

**Totals:**
- 48 confirmed, 0 differ, 0 not sourced.
- Every domain status rests on REQUIREMENTS.md or on Arnaud's confirmed readings. None rests on a validated sheet: `cell-types.md` and `sidewinder.md` have no `## Validation` part, `docs/content/VALIDATIONS.md` does not exist, and both generated files say `"state": "draft"`.

### (1) Readings taken by the test (18 rows)

`confirmedRows()` reads `scans[].worksheet[]` and takes `mv_air.value` and `mv_o2.value`. It never reads `computed_linearity_pct`: the word appears nowhere in the test. The file's status is "CONFIRMED by Arnaud on 2026-12-01", and every field has `"arnaud": "confirmed on 2026-12-01"`.

All 18 rows are equal to the table of `scanned-checklists-analysis.md`, lines 40-57 ("confirmed by Arnaud against his paper sheets", line 36). The check is by script dump plus a comparison by eye with that table.

`m1-new-sheets-readings.md` holds only the N1/N2 sheets, not these rows, so it gives nothing to compare.

| Sheet | Row | Air (mV) | O2 (mV) | Status |
|---|---|---|---|---|
| 2026-01-24 | 1 | 12.3 | 53.2 | confirmed (line 40) |
| 2026-01-24 | 2 | 12.1 | 52.2 | confirmed (line 41) |
| 2026-01-24 | 3 | 12.0 | 51.8 | confirmed (line 42) |
| 2026-01-31 | 1 | 12.2 | 52.8 | confirmed (line 43) |
| 2026-01-31 | 2 | 12.1 | 51.9 | confirmed (line 44) |
| 2026-01-31 | 3 | 11.9 | 51.5 | confirmed (line 45) |
| 2026-02-14 | 1 | 12.5 | 53.5 | confirmed (line 46) |
| 2026-02-14 | 2 | 12.0 | 52.0 | confirmed (line 47) |
| 2026-02-14 | 3 | 12.3 | 51.7 | confirmed (line 48) |
| 2026-02-27 | 1 | 12.5 | 53.4 | confirmed (line 49) |
| 2026-02-27 | 2 | 12.1 | 52.3 | confirmed (line 50) |
| 2026-02-27 | 3 | 12.6 | 52.7 | confirmed (line 51) |
| 2026-09-12 | 1 | 12.3 | 55.1 | confirmed (line 52) |
| 2026-09-12 | 2 | 11.9 | 52.7 | confirmed (line 53) |
| 2026-09-12 | 3 | 12.0 | 53.1 | confirmed (line 54) |
| 2026-10-24 | 1 | 12.2 | 52.5 | confirmed (line 55) |
| 2026-10-24 | 2 | 11.8 | 50.0 | confirmed (line 56) |
| 2026-10-24 | 3 | 11.9 | 50.6 | confirmed (line 57) |

The post-flood table (`other_handwriting`) and N1/N2 are not used, as the plan says.

### (2) Linearity shown against Arnaud's hand

I recomputed each row independently with Python `fractions`: O2 / (air / 0.21) × 100, cut at 2 decimals. I then compared his written value at his last digit, cut or rounded, with a coefficient read ×100.

| Sheet / row | Exact | Cut (shown) | Written | Status |
|---|---|---|---|---|
| 01-24 r1 | 90.829 | 90.82 | 91 | confirmed |
| 01-24 r2 | 90.595 | 90.59 | 90.6 | confirmed |
| 01-24 r3 | 90.650 | 90.65 | 90.6 | confirmed |
| 01-31 r1 | 90.885 | 90.88 | 0.91 | confirmed |
| 01-31 r2 | 90.074 | 90.07 | 0.9 | confirmed |
| 01-31 r3 | 90.882 | 90.88 | 0.91 | confirmed |
| 02-14 r1 | 89.880 | 89.88 | 0.9 | confirmed |
| 02-14 r2 | 91.000 | 91.00 | 0.91 | confirmed |
| 02-14 r3 | 88.268 | 88.26 | 0.88 | confirmed (reader A's ".0.88" does not parse; reader B's "0.88" fits) |
| 02-27 r1 | 89.712 | 89.71 | 90 | confirmed |
| 02-27 r2 | 90.769 | 90.76 | 90.7 | confirmed |
| 02-27 r3 | 87.833 | 87.83 | blank | not compared |
| 09-12 r1 | 94.073 | 94.07 | blank | not compared |
| 09-12 r2 | 93.000 | 93.00 | blank | not compared |
| 09-12 r3 | 92.925 | 92.92 | blank | not compared |
| 10-24 r1 | 90.369 | 90.36 | 90 | confirmed |
| 10-24 r2 | 88.983 | 88.98 | 89 | confirmed |
| 10-24 r3 | 89.294 | 89.29 | 89 | confirmed |

- **No row differs by more than a cut or a rounding of his last digit.** This agrees with `check-on-real-values.md`, line 127.
- **Cut and rounded differ in 6 rows:** 01-24 r1 and r2, 01-31 r1, 02-14 r3, 02-27 r2, 10-24 r1. So the test's counter "cut differs from rounded > 0" holds.
- **The file's `computed_linearity_pct` differs from the cut value in 7 rows.** These are the 6 above plus 09-12 r3: the file gives 92.92, rounding gives 92.93. This is one reason the column must not be read, and it is not read.

### (3) The formula

Each part is confirmed against REQUIREMENTS.md, the WD1 sheet lines, the generated file and the code:

- **Theoretical value = reading in air / 0.21.**
  - REQUIREMENTS.md L114: "Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)", with L113 "Note the millivolts of the O2 sensor in the air."
  - `cell-types.md` WP2 line 119: "Formula: WP1 divided by 0.21". The generated `cell-types.json` WP2 has `"dividend": "cell-types.WP1", "divisor": {"number": "0.21"}`.
  - Code: `computePart` divides by `f.divisorNumber` read from the file (`computed.dart`, around line 115). No 0.21 is typed in `lib/`.
  - The test's oracle reads 0.21 from the quoted sentence of L114 (regex `by (\d+\.\d+)\.`) and checks that the file writes the same number.
- **Linearity = reading in oxygen / theoretical value.**
  - L116: "Divide the actual millivolts by the theoretical value. This gives a coefficient..."
  - WP4 line 135: "Formula: WP3 divided by WP2". The generated file has dividend WP3 and divisor WP2.
  - Code: `computePart` divides fraction by fraction. A zero divisor gives `zeroDivisor`.
- **As a percentage.**
  - L121: "The coefficient is shown as a percentage with 2 decimals (more is useless)."
  - WP4 line 134: "Holds: linearity, %".
  - Code: `_perCent = 100` in `computed.dart` line 20. That file is not in this diff and the code calls the 100 the arithmetic of the unit `%`.
  - The oracle's 100 is `perCent`, the meaning of "%".
- **2 decimals, cut, cut once on the exact fraction.**
  - L124: "The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."
  - WP4 line 137: "Shown: 2 decimals, cut". The generated file has `"decimals": 2, "rounding": "cut"`.
  - Code: `shownForLimits` does `(numerator*100).divideCut(denominator, places)`, and the table calls it (`worksheet_table.dart`, `_shown`).
- **The theoretical value's display is left open (Q3).**
  - WP2 line 121: "Shown: ? (Q3)". The generated file has `"shown": {"undecided": "cell-types.Q3"}`.
  - The table gives `EntryNotShown(WaitsFor(Q3))`, as D61 (i) says.

The columns are confirmed too:
- **Labels and parts.** W1 C1 "MV" is WP1, C2 "/ .21" is WP2, C3 "Actual" is WP3, C4 "%" is WP4. The sheet (lines 116-158) and `sidewinder.json` agree.
- **Who fills them.** R11 fills C1 and C2, R42 fills C3 and C4 (sheet lines 348 and 852, and the JSON).
- **Order of the rows.** L123: "The cells are entered in the order of the dive computer." The JSON status says the rows are the cells in that order.

### (4) Level and limit of the linearity

- **Critical below 75 %, with exactly 75.00 raising nothing: confirmed.**
  - REQUIREMENTS.md L124: "I wouldn't dive with a number below 75%: it is a critical warning." and "There is no warning level above 75% and no rule for a result above 100%".
  - REQUIREMENTS.md L150: "Linearity: below 75% is a critical warning."
  - Sheet WP4 line 141: "Limit: critical when below 75 %".
  - Generated file: `"level": "critical", "side": "low", "numberRaises": false, "number": "75"`.
  - The test reads 75 from the sentence of L124 (`below (\d+)%`) and expects `WarningLevel.critical` from `judgeRun`.
- **Edge rows: confirmed against L124.** 75.00 gives no warning, 74.99 is critical, 74.996 is shown 74.99 and is critical, 200.00 is shown uncapped with no linearity warning.

### (5) Requirements named, each found by script (string containment) at its line

| Id | REQUIREMENTS.md line | Quote | Same in requirements-reading.md | Status |
|---|---|---|---|---|
| LIN-07 | L121 | "The coefficient is shown as a percentage with 2 decimals (more is useless)." | L198, REQ L121 | confirmed |
| LIN-10 | L124 | "I wouldn't dive with a number below 75%: it is a critical warning." | L201 | confirmed |
| LIN-11 | L124 | "There is no warning level above 75% and no rule for a result above 100%" | L202 | confirmed |
| LIN-18 | L124 | "The 75% is judged on the value shown with 2 decimals." | L203 | confirmed |
| LIN-19 | L124 | "That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning." | L204 | confirmed |
| PRE-35 | L209 | "Where both readings exist, the linearity is computed." | L383 | confirmed |

- LIN-03 (L114) and LIN-09 (L123) are quoted but rightly not named as proven.
- `writtenTwoWays` is found at L194. It is quoted only to read his hand.

### Must be corrected
None.

### Should be corrected
1. **Test "a result above 100 % is shown as it is, never capped, and raises nothing (LIN-11)", around line 719.** It only looks at warnings with cause `computedLimit`. Its invented fixtures are outside the KISS ranges of REQUIREMENTS.md L207 ("9 to 13 mV in air, 35 to 60 mV in oxygen"):
   - air 21.00 mV, above 13: that line says it is a critical warning, and sidewinder.json gives C1 "critical, high, 13";
   - oxygen 200 mV, above 60: that line says it is a warning, and the JSON gives C3 "warning, high, 60".

   So the run is not warning-free. The title should say "no linearity warning". The same 21.00 mV air value is used in the 75.00, 74.99 and 74.996 edge tests.

### Remarks
- **The "/ .21" handwriting test silently skips rows written as a map of two readers.** Its line `if (written is! String …) continue` drops 2026-10-24, rows 1 to 3. It compares 12 of the 15 written values, not 15.
- **A coefficient written "0.9" is checked at a step of 10 %.** That is very loose, as the analysis says at line 133. It is evidence that the readings are read right, not an expected output, as the test says.
- **No real row is below 75** (the lowest cut value is 87.83). So the critical path is proven only by the invented rows, and they do prove it.
- **D61 (i) asks for a dash per cell in C2.** The table gives `EntryNotShown(WaitsFor(Q3))`, or `EntryEmpty` when the reading in air is missing. The screen (task P) must draw both as D61 (i) says.
- **Neither sheet is sealed.** So nothing here is "validated sheet". Every value rests on REQUIREMENTS.md directly or on Arnaud's confirmed readings.

### Scripts
- `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`: no output, exit 0.
- `python3 -I -B tools/gate.py M6`: "M6 LIN-07: 1 test file(s): test/worksheet/confirmed_readings_test.dart … M6: 11 requirements, 10 not proven", exit 1. This is expected before the other M6 tasks.
- Inline Python (`fractions`) for the dump of the readings file, the exact, cut and rounded linearity, and the handwriting check: exit 0, results in the tables above. No output file was written; the scratch folder `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-w` was created and is empty.
- Inline Python to locate each quoted sentence in REQUIREMENTS.md: found at 114, 121, 124 (×4), 209, 123 and 194.

### Not checked
- **I did not run `flutter test`.** It writes `.dart_tool` and `build/` in the worktree. Its expected values are checked against my own Fraction computation, not by running the test.
- I did not check the implementer's fault runs, the coverage, or the private copy of `_rowApplies` (no shipped row has hardware).
- I did not check the code outside what decides a shown value.

### Questions for Arnaud
None.

**Verdict: merge.** The one "Should be corrected" item is the title of a test, not a value.
