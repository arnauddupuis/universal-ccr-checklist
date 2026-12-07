## Review: format growth for D47, rules lens (R14 column limits)

**What I reviewed:** commit 591f7d1 (branch worktree-wf_1e27f877-d80-1, with main 615206d merged in), checked out detached at /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-fg1-rules. I checked `git rev-parse --show-toplevel` and HEAD before starting. I read the diff `615206d...591f7d1` for lib/rules, test/rules, rules.md, cross_file_check.dart, the column part of model_decoder.dart, the encoder and the model. I ran the faults in one scratch copy, which I deleted afterwards. The scratch outputs are in /tmp/claude-1000/s/825097398976/scratchpad/rv-fg1-rules/.

### tools/check.sh
This was the first run of the whole check on the branch together with the second wave of M4.
- **Command:** `bash tools/check.sh` in the review checkout.
- **Result:** it passes (exit 0). The last lines: "01:00 +4: All tests passed!", "PASS", "EXIT 0". Gate 2 (no numeric literal) printed "Ran 18 tests ... OK". The checklist files regenerated from the sheets left the tree clean.
- **git status --short:** empty before the run and empty after it.
- **gate.py:** `python3 -I tools/gate.py M2` gives "16 requirements, 0 not proven". M3 gives "49 requirements, 0 not proven"; CELL-31 is proven by r04 and r14. MC gives "77 requirements, 77 not proven"; MC's gate is not reached, and this branch does not claim it.

### The points of the lens

**1. What must happen, compared with R14 and the code.** The code adds the column's limits in front of the part's limits in the one `_judgeTyped` call (judge_run.dart lines 693-695, 738 and 802-805). `_emit` keeps the highest level, and the first check wins at equal levels. This matches what R3, D36 and D37 lead to. The probes, run on the trial fixture with the column C1 limits of R14 (unless stated), printed:
- **No type, or a type the file no longer has, 56.71:** `warning trial.C1#limits[0]` plus `nj -/cellTypeUnknown`. The column limit is still judged. Right.
- **Missing reading:** nothing. Right.
- **Solid state sensor reading 0:** `warning C1#limits[1]` plus `solidStateReadsZero`, two things judged. Right.
- **Galvanic cell reading 0:** only `critical LV25`. The column's low-end warning is not recorded. That follows D36 (one warning per thing judged), so it is not a defect.
- **Low end with an open edge:** exactly 39.5 gives `nj C1#limits[1]/Q41`, without a warning. Right under D37.
- **Column critical against LV24 warning:** the critical with the column key is recorded. Right.
- **Column limit with an undecided level:** `warning LV24` plus `nj C1#limits[0]/Q41 raise`. Right.
- **UndecidedLimit, hardware undecided, unit undecided:** each gives `nj` with its question. Right.
- **NoLimit:** nothing. Right.
- **Part's holds undecided:** the column limits are not judged, with Q37. Right.
- **Undecided definition:** `nj -/Q41`. Right.
- **Part filled by the application, with column limits:** nothing at all, silent (see Remarks).

**2. Does the branch warn less than main?** It cannot, by construction: adding checks can only raise the maximum in `_emit`. I also proved it by running.
- I swapped judge_run.dart for the 615206d version and ran the same probe against the real Sidewinder, cell-types and app-texts files under both versions.
- The probe covered list L1, 20 number rotations including 0, 8.99, 9, 13, 13.01, 34.99, 35, 60, 60.01 and -1, two dates, and failed and passed answers. The cells were a galvanic cell, a solid state sensor and a cell whose type the file does not have (CT99).
- Result: 80 lines, 2424 entries each; `cmp` reports them IDENTICAL.
- The shipped assets are byte-identical between the two commits (only the schema JSON changed), and no shipped column carries `limits` (W1 C1-C4 checked).
- The one limit that a file can carry and that is silently not judged is the application-filled case above. The decoder refuses that file (`columnLimitNotDiverAcross`), and every model goes through the cross-file check (decodeModelFile).

**3. The key of the recorded warning.**
- R14.1 asserts the key `trial.C1#limits[0]`, the full spec with source `manual`, and the place.
- The test-support helper `resolveKey` now resolves the column limits. whole_run_test exercises it through fixtures.dart, which has column limits: fault F13 makes it fail.
- The kept-database tests pass inside check.sh, so the hash form did not move.
- No test closes a run that carries a column-limit warning and then resolves its key in the frozen copy. Indirectly, the frozen copy is the model text, and the key resolves in the decoded model.

**4. The new value types.**
- `quantityOfValue` gives null for both new types. A cellAgeFromInstallation value of 30 is not judged by LV21 (fault F11 fails both tests).
- Making hoursAndMinutes `isNumeric` true (F12) fails no test of test/rules. Three format tests catch it.
- Nothing in lib outside lib/data/format reads `RowValue.required`, so "required" at the closing of a run is not decided in M3. The decoder refuses a cell age that is required (`computedValueRequired`). Closing is M7.

**5. The faults** (each made in the copy, test/rules run, then restored):
- **F1** (map: drop the rules change; the column limits are passed as null): 16 or more R14 rows and table_sync fail.
- **F2** (map: column limit keyed with the part's key): R14 rows and whole_run_test fail.
- **F3** (column limits placed after the part limits): **no test fails**. "Column first at equal levels against the part" is untested.
- **F4** (map keyed by the part, not the column): R14 fails.
- **F5** (index +1): R14 fails.
- **F6** (only the first column limit): R14.3, R14.7 and R14.8 fail.
- **F7** (only columns with 2 or more limits): R14.15 and R14.16 fail.
- **F8** (the limits of the first column applied to every column): **no R14 row fails**. Only whole_run_test fails, through key resolution.
- **F9** (only the high-side column limits): R14.3, R14.7 and R14.8 fail.
- **F10** (the part limits dropped): R14.13 fails.
- **F11** (cell age mapped to an age quantity): value_types_d47 fails twice.
- **F12** (hoursAndMinutes made numeric): all of test/rules passes. format_decoder_test and malformed_files_test fail.
- **F13** (resolveKey ignores the column limits): whole_run_test fails.
- **F14** (the part's limits stripped from the body): R14.13 fails.
- **table_sync, document alone** (R14.4's expected result changed in rules.md): table_sync fails.
- **table_sync, test alone** (the same change in the test only): R14.4 and table_sync fail twice.

**6. Numbers and requirement sentences.**
- No numeric literal was added to lib/rules: gate 2 passes, and `tools/lint` is unchanged in the diff.
- The sentences quoted for CELL-31 (L151), CELL-08 (L143) and FIELD-04 (L87) match REQUIREMENTS.md word for word. CELL-31's rows use the solid state sensor CT22; CELL-08's rows show the level of the cell type inside the column range and the most conservative of the two outside it.

### Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later** (in test/rules/r14_column_limits_test.dart and rules.md R14, on the branch or in the next rules task):
1. **R14 rule 2 says the column's limit comes first against the part's at equal levels; no row proves it (F3 survives).** Add a row where the column and WP21 each raise a warning on the same reading, expecting `trial.C1#limits[i]`.
2. **R14.15 claims "each column is judged by its own limits only" but does not prove it (F8 survives the table).** C1 has no limits in that row. Give C1 its limits as well, and assert in `check:` that the recorded limit's number is C3's 61.3. The summary string alone cannot tell the two apart: under F8 it is the same text.
3. **No R14 row covers a column limit on a cell whose type is unknown or missing.** The probe shows the right behaviour: column warning plus `nj cellTypeUnknown`. This is the case where the column range is the only millivolt check, so it deserves a row.
4. **The author's claim "above, on and below each number for a galvanic cell and a solid state sensor" (report-1-dart.md line 85) is wider than the table.** Exactly 39.5 is never tested, and 56.7 is tested only on cell 2. Either narrow the claim or add the rows.

**Remarks:**
- **judge_run.dart line 738 drops column limits silently when the part is known to be filled by the application.** The rules defend R14.16 (a file the decoder refuses) with `unitsDiffer`, but not this case. The decoder refuses both, so nothing reaches it today. For consistency it could record `nj` with a reason.
- **The hoursAndMinutes test in value_types_d47_test.dart is vacuous:** the value has no limit, so it passes whatever the type does. The format tests carry the real proof.
- **When a column limit and a cell-type level are raised by the same reading, only one is recorded.** The galvanic cell reading 0 shows it: the column's warning is not kept. This is D36 as written, not a departure from it.

### What I did not review
- The file format, the decoder and encoder in general, the JSON schema, the grammar, FORMAT.md and the Python generator; those belong to the other two reviewers.
- The domain values and sentences of R14 against REQUIREMENTS.md; that belongs to the domain-checker.
- The kept folder and the D31 byte equality (beyond check.sh passing).
- No device test was run or needed.

### Questions for Arnaud
None new. The edges of the KISS ranges, and the level a solid state sensor gets below their low end, are already filed (map section 11, D47, R12).

Verdict: merge
