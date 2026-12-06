## Review of M3: the engine `lib/rules`, read as code against `docs/step-7/rules.md`

The code agrees with its specification on every number I recomputed: 0 differences in 15,900 independent cases. The defects sit elsewhere:
- **Decision C:** an undecided computed part (the linearity) is dropped without a word.
- **The table sync:** it ties the row IDs only, not the expected outputs.
- **Silent skips:** a few paths skip a cell's age and say nothing.
- **R11:** two places where the code departs from the specification.
- **Missing tests:** four branches with no test row.

### 1. What I reviewed
- **Commit:** 18aaf0f, branch worktree-wf_ae789bdb-c8d-1, 15 commits on main d5a2d78.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m3-engine`, detached.
- **Files read whole:** `docs/step-7/rules.md`, `lib/rules/**`, `test/rules/table_sync_test.dart`, `pure_rules_test.dart`, `r01_bound_test.dart`, `support/trial.dart`, `shipped_files_run_test.dart`.
- **Also read:**
  - decisions A to F in `tools/workflows/m3-rules.js`;
  - D35 in the main checkout. It settles neither O12 nor O15.
- **Probes:** all in `/tmp/claude-1000/rv-m3-engine/` (copy/, tools/, cases.json, out.json, check.log).

### 2. Checks
- **`tools/check.sh` in the review checkout:**
  - Ends with "All tests passed! / PASS", exit 0.
  - Its log has the step "gate 2: no numeric literal in the folder that holds the rules".
  - `git status --short` was empty before and empty after.
- **`python3 -I tools/gate.py M3`:** "M3: 45 requirements, 0 not proven", exit 0.
- **`flutter test test/rules/` in my copy:** +252, all passed.
- **Not run:** nothing of the M3 gate needs a device.

### 3. Findings

**Must be corrected before the merge**

1. **An undecided linearity part is dropped without a word, against decision C.** Proved by a probe on the invented file F, readings C1 = 20.66 and C3 = 34.34:
   - **WP24 `filled` undecided:** the result is `[]`. The cause is `judge_run.dart:599`, `if (body.filled.valueOrNull != FilledBy.application) continue;`.
   - **WP24 `formula` undecided:** the result is `[]`. `_inputsOf` (`judge_run.dart:643-644`) returns no input, so `attached == null` returns at line 713.
   - **WP24 `holds` or `holds.type` undecided:** the result names reason `computedJudgementNotDecided` instead of the question (Q82, Q83). The cause is `holdsLinearity` (`computed.dart:131-132`, used at 140).
   - **Effect:** the linearity limit is not judged, and the question is never named.
   - **Reach today:** no shipped file reaches it. WP4's `filled`, `formula` and `holds` are decided in `assets/checklists/cell-types.json` (read).
   - **Correction:**
     - In `_judgeWorksheet`, a part whose `filled` is undecided gives "not judged" with its question, for each cell that has a reading.
     - When the formula is undecided, attach the "not judged" to the cell's last typed reading of the worksheet.
     - In `shownForLimits`, an undecided `holds` or `type` gives its question.
     - Add a row to R8 for each case.

**Should be corrected, can come later**

2. **The table sync ties only the row IDs and the requirement column. Correct before the gate of M3.** Proved in my copy (`test/rules/table_sync_test.dart:15-45`):
   - Changing the expected output of R1.4 in `rules.md` from "warning" to "critical" still passes.
   - Changing the input of R1.4 (30.549 into 30.551) still passes.
   - Deleting, adding or renaming a row, or changing its requirement, does fail.
   - The rows of the tests are found by a regex over source text. Commenting out `RuleRow('R1.2'…)`, or moving it into a list that is never run, drops the test count from 17 to 16 and the sync still passes.
   - **Today the two sides agree** on the warnings. A script cross-check of every row that has a `level / cause / key` in the document found no mismatch. I did not cross-check "none" or the "not judged" entries.
   - **Correction:**
     - `runTable` records at run time the IDs it actually runs, and the sync compares that list.
     - The Expected column holds the summary strings, which the sync compares with `row.expected`.

3. **A cell's age is skipped and nothing says why. Correct before the gate of M3.** Proved by probes:
   - **Cell missing from `input.cells`** (`judge_run.dart:959-960`): the millivolt level is judged, the age is not.
   - **Frozen type unknown or null, and no level of the value's quantity in the file** (`judge_run.dart:430, 975-976`): a cell installed 2000-01-01 with only a per-cell `number` value gives `[]`. A V2 reading in a file with no oxygen level also gives `[]`.
   - **Manufacture date that is not a date** (2023-02-31, day 0, month 13): the age from manufacture is dropped silently (`cell_age.dart:118-121, 126-127`).
   - The adapter keeps only cells of the unit (`run_closer.dart:138-141`). I read that, I did not prove whether the first case can be reached.
   - **Correction:** `_judgeCells` gives a "not judged" entry: `cellTypeUnknown`, once per cell, or a new reason for a missing cell or an impossible date.

4. **R11: two places where the code departs from the specification. Correct before the gate of M3, M6 at the latest. This changes what the timer shows.** Proved with `resolveDuration`:
   - **No general rule:** a negative-check row with no duration, in a file without the rule for that role, returns `NoDuration`. R11 rule 4 says `generalRuleMissing` (`durations.dart:152-158`).
   - **A role the row lacks:** R10 (negative check, `default`) asked for `positiveCheck` returns GR22. R11 rule 3 says "the role of the row" (`durations.dart:141`, `chosen.forRole ?? role ?? …`).

5. **Four branches have no test row: these mutants survived all 252 tests.** I ran 22 mutants in all; the other 18 each failed some rows. This contradicts `rules.md` L11, "every branch of the code has a row that fails without it". Before the gate of M3. Add a row for each:
   - A high bound ignoring `numberRaises` (`limits.dart:24`): no typed or computed value is "at or above" its number.
   - The source order with `printed` before `user` (`limits.dart:64-71`). That word is recorded in `limit_source`.
   - At equal levels, nearing preferred over `cellAge` (`cell_age.dart:153-157`).
   - A low age bound ignoring `numberRaises` (`cell_age.dart:232-235`).

**Remarks**

6. **`NotJudged` can throw** an `ArgumentError` (`judgement.dart:252-255`), while `judgeRun` must never throw. I found no path that trips it (read only). `LimitUnjudged`, `RuleNotUsable` and `ComputationNotDone` can all be built with neither a question nor a reason. Make "a question or a reason" a type rather than a check.
7. **`bodies[bodyId]!` would throw** on a worksheet column that names a part outside its definition (`judge_run.dart:759, 856`). Only the decoder refuses such a file (`cross_file_check.dart:61`). Read, not proved.
8. **Duplicate values:** two values for the same cell, step and value give two warnings, and in a worksheet the later one overwrites the earlier (`judge_run.dart:572`). Proved. Whether the database allows such a pair: not checked.
9. **Undecided units in a column rule:** an undecided `holds` of a column is read as "no unit", so the rule gives `unitsDiffer` instead of the question (`judge_run.dart:855-858`).
10. **No installation date:** levels whose cell type is undecided are skipped without a word (`cell_age.dart:63-66`).
11. **`shipped_files_run_test`** compares only entries that have a question and a limit key, and its oracle walks the files the way the engine does.
    - My own dump of `sidewinder.L1` (every step failed, then passed) surfaces every marker that a rule meets: Q14, Q27, Q17, Q19, Q22, Q34, and LV8/Q2.
    - The markers it does not surface are only units of values without a limit (Q7, Q9, Q19 on V16), the empty `values` (Q22), and the duration markers (Q28, Q29), which only `resolveDuration` reads.
    - Every warning names a decided limit. Nothing threw.

**Requested items**

- **Arithmetic** (my own Python, `fractions` and `datetime`; the numbers read from the generated JSON). 0 differences in every family:
  - **Bounds:** 596 cases. Exact, ±1 unit of the last decimal, more and fewer decimals, 30-decimal values, zero, −0.0, negatives, both sides, "the number itself raises" true and false. These went to `boundRaises` directly.
  - **Tolerances:** 172 cases, through `toleranceRaises`.
  - **Linearity:** 7,076 cases through `computePart`, `shownForLimits` and `judgeLimit` on the shipped WP4.
    - 404 of them are pairs where a float crosses the limit, for example air 5.11 / O2 18.25: the float gives 74.99999999999999, the code gives 75.00, not raised.
    - The L124 example (21 / 74.996) gives 74.99, raised.
    - A zero in air gives `zeroDivisor`; a zero in oxygen gives 0.00, raised.
  - **Ages:** 7,056 cases through `judgeCellAge`.
    - Every month of 2023 and 2024, installed on the 28th to the 31st, both cell types, 76 cases installed on 29 February.
    - Manufacture dates with a day, without a day, and missing.
    - The day of a month without day (GR6) as shipped and changed to 29, 30 and 31.
- **Purity:**
  - No `DateTime.now`, clock, `Stopwatch`, file or database access, and no `double`, `toDouble` or `num`.
  - The one Flutter import is transitive, `core/dates/calendar_date.dart` → `flutter/foundation.dart`, and `rules.md` 2.1 says so.
  - **Numeric literals:**
    - `computed.dart:20` `100`: per cent, arithmetic of the unit %.
    - `judge_run.dart:53, 54, 67, 69` `0`, `-1`, `1`: results of a comparison.
    - `judge_run.dart:89` `0`: the start of a counter.
    - All are arithmetic. Names standing for numbers (`monthsPerYear`, `january`, `CalendarDate.minimum.day`, `BigInt.one`, `microsecondsPer*`) are arithmetic too.
  - **Strings:** the identifiers `cell-types.GR4` to `GR9` and the record words of the warning causes. No text that a diver reads.
- **Robustness:** I fed `judgeRun` a run with no answer, an unknown step or value key, two values about one cell, a cell without dates, a run dated before the installation, 9 cells against 2 or 4 allowed, a cell installed 9999-12-31, and impossible manufacture dates. Nothing threw. The silent cases are findings 3 and 8.
- **Decisions of section 9:** sound, except 9.16 as the code applies it (finding 4).
  - **They change what a diver is told; the main session confirms them:**
    - **9.2:** "not judged" is never recorded.
    - **9.3:** decision C.
    - **9.4:** only the highest warning is recorded. A value outside the printed range and below a critical level of the cell type records only the cell type's level: the printed range is not recorded.
    - **9.12:** ages in whole months or years only.
    - **9.15:** O15, still open.
    - **9.16, 9.17, 9.18, 9.19:** the default durations, judging parts no column shows, rules with a value that does not apply, and "keep going" not given.
    - **The tie-breaks at equal levels:** the checklist's limit first; at the limit date, "past the limit" before "nearing".
  - **Engineering only:** 9.1, 9.5 to 9.11, 9.13, 9.14, 9.20. Sections 9.21 to 9.24 belong to the other reviewer.

### 4. Requirements without a test, and gaps of the trace
- **Requirements:** none. The gate script finds all 45 named. The rows behind finding 5 name requirements but do not prove their branches.
- **Gaps of section 4 of the requirements trace:**
  - G5, G12, G16, G21, G22, G23, G29 and G33 appear answered by the lines that `rules.md` quotes (L88, L91, L167, L135, L179, L151, L121). Read, not checked one by one.
  - G25 (past records keep their warnings) is met by the frozen copies.
  - G26, G28, G30 and G36 are content or M6, not the engine.

### 5. What I did not review
- `shipped_levels_test.dart`, `data_drives_warning_test.dart`, the closing (`run_closer.dart`, `drift_local_database.dart`), the lint and `database.md`: the other reviewer's.
- The domain values: the domain-checker's.
- `r02`–`r12`: read only through `runRow` and the mutants.
- `statements_test.dart` and `whole_run_test.dart`: not read.
- The implementers' reports in `docs/step-7/reviews/m3/`: not read.

### 6. Questions for Arnaud
None. The open points O1 to O15 stay as `rules.md` lists them.
