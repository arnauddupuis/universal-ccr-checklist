## Review of b8d8550 (branch worktree-agent-ad45c2f22487bd4ee): the shipped-file tests changed to follow the Sidewinder sheet after Arnaud's answers

**Verdict: do not merge yet.** One of the seven tests is weaker than before, and the fix is small (finding 1).

I reviewed b8d8550 against 8f7e36e (base a339bbb), milestone MC with the M3 rules, in the detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-sw-tests`. `git rev-parse` gave that toplevel and HEAD b8d8550dbc984d63874e5fe38816381734757d94.

### Checks
- **`tools/check.sh` in the review checkout:** exit 0. Last lines: `01:09 +4: All tests passed!`, `PASS`. It also printed `test report: 87 suites, 1 skipped test(s), 1 allowed` and `coverage: 7596 of 7777 lines = 97.67%`. `git status --short` was empty before and after.
- **`python3 -I tools/gate.py M3`:** `M3: 49 requirements, 0 not proven`, exit 0.
- **`python3 -I tools/gate.py MC`:** `77 requirements, 77 not proven`, exit 1. That is the state of the content milestone and does not come from this branch.
- **Test count:** the old test file on the old generated files ran 423 tests; the new file on the new files runs 440. No test name was lost: four were renamed, nine are new, and twelve whole runs of the new one-word variant were added. `tools/skipped-tests-allowed.txt` names no test of this file, and test_report.py checks suites, not names.
- **What the branch touches:** lib/, input_data/ and tools/ are not touched. `docs/content/sidewinder.md` and `docs/step-7/views/sidewinder.view.md` are byte for byte those of 8f7e36e.
- **Device steps:** none in this scope.

### The seven tests
1. **FIELD-35, an open tick: proof kept.** The same assertions (one failedStep, the lower level, one not-judged entry with the tick's question, `met > 0`) now run on the shipped files plus copies whose ticks are all open. The copy's tick `{"undecided": Q99}` is the form the draft generated for R15 (Q14). F1 and my own fault M5 fail it.
2. **FIELD-39, an open side: proof kept.** Same assertions at half and twice the number, on copies with the side open alone or with the edge. The second form is exactly the old V14 (`side` and `numberRaises` both `{"undecided": Q17}`). The first form (side alone, edge decided) is one a sheet cannot write, since one word holds both parts. It is harmless but an extra case. F4 fails it, with 54 others.
3. **"Keep going" open: proof weakened (finding 1).** The assertions are kept and a check `openRole > 0` was added. But the "roles too" copy uses the same Q99 for the role and for "keep going", where the draft R46 had role Q27 and "keep going" Q28.
   - My fault M1 in `lib/rules/durations.dart` (line 161, the open-role path returns the role's question as `keepGoingQuestion`) passes this file and the whole suite (`TESTS=test`: 2564 passed).
   - The old test on the old files catches it: `Expected … KeepGoing.notDecided, sidewinder.Q28 | Actual … sidewinder.Q27`.
4. **FIELD-57, R46 with its role open: proof kept.** It now runs on a copy with roles `[{"undecided": Q99}]` (draft form). The levels are read from GR10 and GR11, and GR10 < GR11 is asserted. The full list is asserted (`all = true`), which is stronger than before. F8, F7b and my M3 fail it.
5. and 6. **Whole runs on 2000-02-29: guard moved, kept.** The non-empty guard now lives in the one-word variant (`meets`), on every date and on "on the number" too. F9 fails exactly those four runs. But the whole runs lost some reach that nothing in this file replaces (finding 2).
7. **"The variants decode": kept and stronger.** It also requires the one-word variant. F10 fails it.

### The new tests on the real file: all hold
Each quotes its sheet line, checks that the line is in the row's block of the sheet, says "draft sheet", and reads its expected values from the line or from the cell types file. The REQUIREMENTS.md quotes L86, L88, L92, L93 and L100 match the lines (`expectQuoted`). FIELD-12 (L93) and FIELD-55 (L100) are quoted but not named, which is right.

I changed one thing at a time in a copy of the generated `sidewinder.json`; each change made the matching test fail:
- V14 level made critical, side made high, edge made false, number made 1.3
- R15 tick made mandatory; R17 tick made mandatory
- R46 role made negativeCheck, duration made 6, "keep going" made false
- R47 kind made step, R46 kind made maximum, R46 tick made mandatory: each of these makes the file fail to load, so the run fails.

### Faults and what each printed
Run on `test/rules/shipped_files_run_test.dart` unless said otherwise.

| Fault | Result |
|---|---|
| F1: an open tick answered mandatory only | FIELD-35 copy test fails: `Expected warning, Actual critical, sidewinder.R8` |
| F4: an open side answered low only | 55 fail (FIELD-39 copy, the one-word variant, the LV3 to LV6 side variants) |
| F6: an open "keep going" becomes not offered | the keep-going test fails |
| F8: an open role answered pre-breathe only | FIELD-57 copy test fails (the `nj GR11/Q99 raise` entry is missing) |
| F7b: the pre-breathe takes the checks' level | both FIELD-57 tests fail |
| F9: the whole run types no battery value | 4 fail: the one-word variant on 2000-02-29 |
| F10: variants only where the side is open | "the variants decode" fails |
| M1: the role's question given as the "keep going" question | **nothing fails**, in this file or in the whole suite (old test: fails) |
| M2: the edge ignored on the low side | the new V14 test and 6 variant runs fail |
| M3: a time held equal to the duration counts as short | FIELD-57 real, FIELD-57 copy and FIELD-58 fail |
| M4: the positive check removed from the checks | FIELD-58 fails (R37 becomes GR10) |
| M5: an optional failed step takes the mandatory rule | both FIELD-35 tests fail |
| M7: the "keep going" question set to null | the keep-going test fails |
| M8: an open edge answered true only | 12 variant runs fail |
| M10: an open role asked for another role gives no duration | the keep-going test and the FIELD-57 copy fail |
| M11: a row with no tick judged as mandatory | the R47 test fails |
| M12: positiveCheck removed from the answers of an open role | **nothing fails**, old and new tests alike, whole suite too. This gap was already there before the branch. |
| M13: an open limit without value gives nothing | this file: **nothing fails**. Old file on old data: 414 fail. Whole suite: `r05_undecided_test` R5.15 fails. |

### Must be corrected before the merge
1. **The keep-going copy uses one question for two open parts.** In `test/rules/shipped_files_run_test.dart` lines 517-535 the "roles too" copy gives the role and "keep going" the same Q99, so a "keep going" question taken from the role (M1) can no longer be seen. **Fix:** give the roles a second invented question (for example `<model>.Q98`, also held absent from the shipped files by the guard test), and add the same distinct-question case to the FIELD-57 copy if it is meant to hold it.

### Should be corrected, can come later (in the same file)
2. **The whole runs no longer meet several open parts of the draft.** The shipped whole runs used to compare the oracle on every date with open `limitsWithoutValue` (R35, R37, R40: Q22, Q34), an open `values` list (Q22), open ticks, an open role plus a failed step held short, an open "keep going" and an open row kind (R47). Today, on any whole run, only the cell-types levels (LV8, and the invented variants) and the battery variants are compared; the oracle's `limitsWithoutValue` branch never sees an open limit (M13 passes this file). R5.15 is still proven on invented data by `r05_undecided_test`. **Fix:** add one invented copy in the draft's shape (all the parts above made open, with distinct questions) and run it through `wholeRuns(..., meets: true)`.
3. **M12 survives every test** (this gap was already there before the branch): an open role's answers losing `positiveCheck` is never noticed. **Fix:** add a row to the R11 table (`r11_durations_test`) where only `positiveCheck` would raise.

### Remarks
- `docs/step-7/rules.md` line 628 changes one cell of a table: the D38 (C) table of open parts, not a decision table that `table_sync_test` checks. Every other change in rules.md is prose. Each changed sentence is true of the code and of the sheet; I checked the generated file: open markers are only Q9, Q10, Q19, Q41, Q43, none on a value with a limit, and Q22/Q34 are `none` on R35 and R37.
- The new tests also type the sheet lines themselves (`'- Limit V14: warning when at or below 1.25 V'` and the like) and `[true, true, false]`. They pin the draft, and the values are parsed from the lines, so this is acceptable.
- The FIELD-39 copy with the side open alone and the edge decided is a form a sheet cannot write.
- The guard test for the invented question covers the model files only. `cell-types.Q99` is not in `cell-types.json` (I checked with grep), but no test holds it.

### Requirements without a test, and trace gaps
M3 has none. For MC, all 77 requirements are unproven; that is not in this branch's scope. Section 4 of the requirements trace: G1, G6, G7 and G8 touch these rows; REQUIREMENTS.md L86, L88 and L100 have answered them since.

### What I did not review
The sheet's domain content (the drafter and the two domain-checkers did that), the rest of the test suite beyond the fault runs, and the device steps.

### Questions for Arnaud
None.

Scratch evidence is in `/tmp/claude-1000/s/825097398976/scratchpad/rv-sw-tests`: `check.log`, `faults.log`, `faults.py`, `jfaults.py`, and `oldgen`/`newgen` (the generated files of a339bbb and of 8f7e36e). The project copy, with its build and .dart_tool, is deleted.

**Verdict: do not merge yet.**
