## Review of the Sidewinder tests, second round (milestone MC with the rules of M3)

**Verdict: merge.** Nothing must be corrected before the merge. Every fault I made was caught by at least one test.

**What I reviewed:** commit e4d8b3e (branch worktree-agent-a915b4be002ae424f) in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-sw2-tests. `git rev-parse --show-toplevel` and `HEAD` gave that path and e4d8b3ef0830cbdc73183ee7ddac27ce7109ac42. The work under review is commits eb73c93 and 2dd9fbe, compared with d508329 and main.

### tools/check.sh
- It ran in the review checkout and exited 0.
- Last lines: "01:12 +4: All tests passed!", "PASS", "EXIT 0".
- On the way: Python 441 OK, lint 18 OK, unit tests "00:40 +2960 ~1: All tests passed!", "test report: 104 suites, 1 skipped test(s), 1 allowed", coverage "8675 of 8881 lines = 97.68%".
- `git status --short` was empty before and after.
- `python3 -I tools/gate.py M3`: "M3: 49 requirements, 0 not proven", exit 0. CELL-31 is now also proven in shipped_files_run_test.dart.
- Log: /tmp/claude-1000/s/825097398976/scratchpad/rv-sw2-tests/check.log

### 1. The oracle
- **Independent of lib/rules.** The new part of `undecidedMet` (test lines 2167–2186) loops over the columns and uses the oracle's own `_outcomes`, which goes through every answer of level × side × edge × gate. `judge_run.dart` works another way: it loops over the values (`_judgeTypedColumn`, lines 693–707 and 810–832), uses OpenPart and `_emit`, and gives the column's limits to `_judgeTyped`. The two share only the rule from rules.md R14 rule 1: the limits of a column judge each reading of it, in the unit of its part, and only when the diver fills that part. They also share the key `<column>#limits[i]` of rule 3.
- **Right against R14 and D37:**
  - With an open level, every answer above the number raises something, so the oracle expects "not judged" (D37 (c)).
  - On the number with an open edge, it expects "not judged" and marks that some answer gives nothing (D37 (d)).
  - Under the number, it expects nothing.
- **T1** (the oracle without column limits): 12 whole runs fail, all of them new. Message: "Expected: Set:['cell-types.LV8'] Actual: Set:['sidewinder.C1#limits[0]', 'cell-types.LV8', 'sidewinder.C3#limits[0]']".
- **L8** (lib never judges a column limit): 14 tests fail, the C1 and C3 tests and the new whole runs.
- **Faults that the oracle and lib could share:**
  - S1, lib skips the column limits for a solid state cell: 9 tests fail (the C1 and C3 tests on the real file, R14.1, R14.3, R14.10, R14.11, R14.14, R14.16, R14.18). No whole run fails.
  - S2, lib keys a column limit with its part (`WP21#limits[0]`): 27 tests fail.
  - S3, at equal levels the cell type's level is recorded before the column's: only R14.8 fails ("Actual ['warning/valueLimit/cell-types.LV24 …']"). On the real file the columns limit the high side and the levels the low side, so no reading raises both.
  - S4, lib drops the warning of case (c) and keeps the "not judged": only the C1 test on the real file fails. No whole run fails.
  - S5, the column limits judged after the levels: 27 tests fail.

### 2. The new tests on the real file
I derived from rules.md R5, R14 rule 4, D37 and decision 9.34 what C1 must give, with its level and its edge both open:
- strictly above 13: info, the lowest level, plus "not judged" Q45 with `wouldRaise` true;
- on 13: "not judged" Q46, with nothing recorded;
- under 13: nothing.

The test expects exactly this. It computes the lowest level from `WarningLevel.values` and does not type "info". It and rules.md section 8 call the record "at least" its level, never a decided level.

C3 gives:
- strictly above 60: a warning keyed `sidewinder.C3#limits[0]`;
- on 60: "not judged" Q46;
- under 60: nothing.

Both tests read the number, side, level and edge from the sheet line through a regular expression and compare them with the generated file, for cell 1 (galvanic) and cell 2 (solid state). Each test says "draft sheet, not validated" and quotes its sheet line.

I changed one thing at a time in a copy of the generated Sidewinder file. Each change fails its test, except J10, J11 and J14, which the decoder refuses first:

| Fault | What failed |
|---|---|
| J1 C3 number 61 | C3 test |
| J2 C3 side low | 2 tests |
| J3 C3 edge false | C3 test |
| J4 C3 level info | C3 test |
| J5 C1 level made a decided info | 3 tests |
| J6 C1 edge true | C1 test |
| J7 C1 shows WP3 | 3 tests ("critical, cell-types.LV6") |
| J8 R22 tick optional | R22/R23 test |
| J15 R23 tick mandatory | R22/R23 test |
| J9 V5 type number | V5 test |
| J12 V15 type number | V15/V1 test |
| J13 V1 setting weight | V15/V1 test |
| J10 V5 required true | the file fails to load (the decoder refuses it) |
| J11 V5 per cell false | the file fails to load |
| J14 R50 kind reminder | the file fails to load |

- CELL-31: L151 holds the quoted fragment word for word, and the C3 test proves it for a solid state sensor.
- FIELD-35: the quote of L86 is exact.

### 3. Nothing weakened
- Against d508329, no line with `expect` was removed. Only the header comment and one test title were rewritten, and `sheetLine` was refactored into `sheetBlockLine` with the same behaviour.
- The proofs on invented copies are all still there.
- The open tick on the real file is counted by `expect(metShipped, isPositive)`, and the new test names R22 and R23 one by one, so it cannot become empty in silence.

### 4. The five gaps
- R9.35 and R9.36: rule 4 of R9 ("one by the setting and the other not"; "of type `hoursAndMinutes` … on either side") gives `unitsDiffer` for both, which is what the rows expect. Without it, 4 < 5 would raise the warning.
- A1 fails R9.36 only and A2 fails R9.35 only, each with "Actual ['warning/answersRule/trial.R12#rules[0] @R12.V12']".
- A9 fails R14.
- P3 fails `test_case_266`; P5 fails `test_case_267`.
- table_sync passes inside check.sh.

### 5. lib/data/format (2dd9fbe)
- Only a comment ("13" became "thirteen") and three example strings ("13.25" became "123.456") changed. No code, no key, no refusal.
- The kept files, schema and migration tests pass inside check.sh.
- `pure_dart_test` checks the same thing as before; only its failure message gained a sentence. It still finds "13" in the C1 line. It failed before the change ("13" in `"13.25"`) and passes now because lib no longer holds those digits, which is the right reason.

### 6. and 7. rules.md and the sheet
- The open markers that section 8 lists match the sheet: lines 123, 143, 209, 367, 371, 470, 564, 584 and 606. None of those values has a limit.
- The sheet and its reading copy are byte for byte those of d9286e7: `git diff` is empty. They are also identical to the uncommitted copies in the main checkout.
- In lib/, only the four places changed.

### Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later** (in test/rules/shipped_files_run_test.dart, in the next round on these tests):
1. **The whole runs compare only the keys of "not judged", never the place and never that a required warning is recorded.** S1 (a solid state cell skipped) and S4 (the warning of D37 (c) dropped) pass all of them. Only the tests on the real file and the R14 rows catch them. This is how the oracle was designed before this branch, and its header says so.
   - Recommendation: compare `found` and `expected` by key and place (`key@v<id>`).
   - Also assert that wherever no answer gives nothing, a warning with that key is recorded.
2. **The CELL-31 quote is a fragment.** `'L151: "a millivolt range printed by the model\'s checklist or manual does"'` does not say that it applies to a solid state sensor. Quote the whole L151 sentence, as rules.md R14 does.

**Remarks:**
- Some expected decoded values are typed rather than read from the line words: `ValueType.cellAgeFromInstallation`, `ValueType.hoursAndMinutes`, `UnitBySetting.depth`, `perCell` true, `required` `Known(false)`. Each sits beside an assertion of the whole sheet line, so a change of the sheet still fails the test (J9, J12 and J13 prove it). Parsing them from the words, as the C1 and C3 tests do, would be more uniform.
- **For the main session, safety relevant, not a defect of this branch.** For a reading above 13 mV in air, D37 ("So an open level beyond its number records an info") makes the rules record info. Q45 offers only "a) orange" or "b) red", and Arnaud's answer to Q31 was orange, so the record is below every answer Q45 allows. The format cannot write "warning or critical" as the answers of an open level. Worth looking at with D52 (a) before a screen shows this as blue.
- `docs/step-7/checklist-format.md` lines 40 and 45 still write "13 levels" and "13.25". `pure_dart_test` does not read that file, so nothing fails.
- The author reports a `git checkout` in their own worktree, which only undid their own uncommitted edit.

### What I did not review
- The sheet's content (d9286e7), as the brief says.
- Every test outside the diff. Nothing in this round needs a device.

Scratch: /tmp/claude-1000/s/825097398976/scratchpad/rv-sw2-tests holds the two fault scripts (faults.py, faults2.py), their logs (faults.log, faults2.log) and check.log. The copy of the project, with its build and .dart_tool folders, is deleted.

### Questions for Arnaud
None.

Verdict: merge.
