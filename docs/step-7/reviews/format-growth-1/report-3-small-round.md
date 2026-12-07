## Round after the review of the format growth (D50 (a) to (e)): report

All eight corrections are done. `tools/check.sh` exits 0 on the last commit, the tree is clean, and the mutation script finds nothing that is not caught. Every correction has a test, and each test fails when its fault is made in a scratch copy. One fault (5d) first survived. I added row R9.34, and the fault then failed.

### tools/check.sh
Run on commit 9364bcf. `git status --short` was empty before and after. Last lines:
```
00:44 +4: All tests passed!
PASS
EXIT 0
```
- Python tests: "Ran 439 tests ... OK"; lint tests "Ran 18 tests ... OK".
- Flutter tests: "00:31 +2936 ~1: All tests passed!"
- Integration tests on the Linux target: run by check.sh, passed.
- Gates: `python3 -I tools/gate.py M2` gives "M2: 16 requirements, 0 not proven"; M3 gives "49 requirements, 0 not proven"; MC gives "77 requirements, 77 not proven", as before this round.
- Log: /tmp/claude-1000/s/825097398976/scratchpad/fg2/check.log

### Mutation script
`TMPDIR=<scratch> python3 -I tools/content/mutation.py`, last lines:
```
2263: killed
209 places, 209 caught by a test, 0 not caught
```
Log: /tmp/claude-1000/s/825097398976/scratchpad/fg2/mutation.log

### Git
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_0778341e-1b5-1
- Branch: worktree-wf_0778341e-1b5-1
- Started from: 2cff697
- Commits:
  - f6dc677: sheets, generator, FORMAT.md, checklist-format.md (D50 (a), (e))
  - 9364bcf: rules, rules.md, migration test (D50 (b) to (d))
- `git status --short`: empty.

### The corrections
The faults were made one at a time in scratch copies. Their scripts and logs are in /tmp/claude-1000/s/825097398976/scratchpad/fg2/ (`faults_py.py` and `faults_py.log`, `faults_dart.py` and `faults_dart.log`).

**1. Done (f6dc677).** `sheet.py` check 29 has a new part, `number-limit`.
- **What it refuses:** a limit that has a number, whose unit `limit-unit` did not refuse (the value's own unit, or `? (Qn)`).
- **Types it covers:** `NO_NUMBER_TYPES` = choice, text, date, hours and minutes, cell age from installation. It is now in `sheet.py`, and `generate.py` imports it.
- **Why those types:** the decoder refuses a number in a limit on every type that is not `isNumeric`. That is `model_decoder.dart:1062`, `numbers: t == null || t.isNumeric`, and `isNumeric` covers only number, the two millivolt types and battery.
- **Docs:** the item left the sub-list of checklist-format.md "What the generator refuses". It is now a top-level item: "check 29 refuses it first; the generator refuses it too".
- **The generator keeps its refusal as a second line.** `test_limit_with_a_number_on_a_value_without_number` now runs only checks 1 to 28 and checks the generator's own message. It also checks the whole check under a subtest.
- **Tests:** four cases `('D50', ...)` for `(29, 'number-limit')` in test_sheet.py.
- **Faults:**
  - 1a (generator refusal removed): 3 subtests of `test_limit_with_a_number_on_a_value_without_number` failed.
  - 1b (only the age counted): `test_case_259`, `test_case_260` and 2 subtests failed.
  - 1c (hours and minutes left out): `test_case_259` and 2 subtests failed.
  - 1d (`_number_limit` never called): 10 failures.

**2. Done (f6dc677).** Check 18 has a new part, `filled-by-application`: a placeholder of a value that is "filled by the application" is refused.
- FORMAT.md, "Blanks in a sentence" and check 18, say that the check holds it.
- Test: case `test_case_266_D50_18_filled_by_application` (R25 with `{V13.1}`).
- Fault 2 (the check made `if False`): only that case failed.

**3. Done (f6dc677).** Check 29 has a new part, `setting-limit`.
- **What it refuses:** on a value in `m or ft` or `kg or lb`, any limit with a number whose unit `limit-unit` did not refuse (that is, a `? (Qn)` unit). That covers the plain form, the `at ? (Qn) or above` form and the tolerance. `none` and `? (Qn)` pass (a case asserts it).
- FORMAT.md, "Values and their limits", says it.
- Fault 3 (`kg or lb` not covered): `test_case_263` failed.
- **What the decoder does with such a file today:** it accepts it. `model_decoder.dart:1065` compares the limit unit only when it is known, and an undecided unit is compared with nothing. The run then gives "not judged" with the question of the unit (rules.md R5.10).
- **What D25 asks:** nothing. D25 bounds the decoder's refusals by the checks' refusals, and here a check refuses more than the decoder, which is allowed. A version-1 file that holds one is still read (D31). This is written at the end of "Refused by the decoder and by no check of the sheets", together with the placeholder of correction 2, which the decoder also reads.
- lib/data/format is not touched.

**4. Done (f6dc677).** In `generate.py` `worksheet()`, when a column shows a part, has `Limit` lines and there is no cell-types.md beside the sheet, the generator refuses with that line.
- The test `test_the_limits_of_a_column_without_cell_types` used to assert that the limit was written. It now asserts the refusal, as the task orders.
- A new test, `test_a_column_that_shows_a_part_without_limits_is_written_without_cell_types`, shows that a column with no limits is still written.
- Fault 4 (refusal removed): `test_the_limits_of_a_column_without_cell_types` failed.

**5. Done (9364bcf).** A rule between two answers is now "not judged, unitsDiffer" when the two values measure different things.
- **Code:** `judgeAnswerRule` takes a new `measuresDiffer` argument and uses it for the comparison and for the tolerance. `_judgeRowRule` sets it through `_measuresDiffer`: the two `unitBySetting` differ, or either type is `hoursAndMinutes` or `cellAgeFromInstallation`.
- **Rows:** rules.md R9 rule 4 now says this, with new rows R9.28 to R9.34; the same rows are in r09_answer_rules_test.dart.
- **Nothing moved for two plain values:** R9.28 holds that two numbers without unit that follow no setting are still compared (a warning).
- **checklist-format.md:** the row of "Accepted today, to decide" is corrected.
- `Trial.value` takes a new `unitBySetting` argument.
- Faults:
  - 5a (never "measures differ"): R9.30 to R9.33 failed.
  - 5b (setting not compared): R9.30 and R9.31 failed.
  - 5c (types not looked at): R9.32 and R9.33 failed.
  - 5d (the tolerance ignores it): it first passed every test, so I added R9.34 (a tolerance in months between an age and a number in months). Then R9.34 failed.

**6. Done (9364bcf).** New R14 rows R14.18 to R14.24, and R14.15 changed, in rules.md and r14_column_limits_test.dart:
- **R14.18:** the column and WP21 both raise a warning on the same reading. The column's limit is recorded, with number 56.7 asserted. Fault F3 (column limits after the part's) made R14.18 fail.
- **R14.15:** now gives both C1 and C3 their limits and asserts the recorded number 61.3. Fault F8 (the first column's limits applied to every column) made R14.15 fail.
- **R14.19 and R14.20:** a cell type unknown (CT99) or missing gives the column's warning plus `nj -/cellTypeUnknown`.
- **R14.21 to R14.23:** the value exactly on 39.5 for cell 2, on 56.7 for cell 1, and on 39.5 for cell 1 (LV23 info). Rule 2 of R14 now says that the rows cover above, on and below each number for both kinds of cell.
- **R14.24 and the code:** a column limit on a part that the application fills now records `nj trial.C2#limits[0]/partNotFilledByDiver`.
  - The new reason `partNotFilledByDiver` is in `judgement.dart` and in rules.md 2.3.
  - `_judgeComputed` takes the limits of the columns that show a part whose `filled` is known.
  - R14 rule 5 says so.
  - Fault (column limits dropped): R14.24 failed.
- No numeric literal was added to lib/rules: gate 2 passed.

**7. Done (9364bcf).** `expectEveryClosedRunDecodes` now encodes the frozen copies of each closed run again: the checklist, the cell types and the application texts. It compares them with the stored texts, as UTF-8 bytes. Both kept databases go through it (migration_test and schema_version_2_test, 4 runs each).
- Fault 7 (the encoder writes `"unitBySetting": null`): 3 tests failed (both "CHK-37 the kept file of version N" tests and schema_version_2).
- With the same fault, the migration_test.dart of the start commit passed every test, so the new lines are what catches it.

**8. Done (f6dc677). Text only.**
- `hours and minutes` cites Q19 (a), in the type table and in the bullet.
- The column example now uses invented C90, WP90 and M90, `Label: none`, and the level `? (Q91)`. The view phrase and the example near "above …" use `? (Q91) … ? (Q90)`.
- "above 13" is now "above …".
- The History example uses the invented R90 and Q90, and says that no check holds the move.
- The placeholder example is now `"… {V1}"`.
- `kg or lb` names W9 (a), and says no sheet writes it before his yes.
- FORMAT.md and checklist-format.md now say the same units for each setting: m and kg for Metric, ft and lb for Imperial. The depth rests on the sentence of line 37; the weight on his answer Q9 (a), pending W9 (a).
- No fixture or test quoted the sentences I changed.

### Decisions taken
- **Value of an undecided type:** a rule involving it is still compared by its unit, as its own limits judge it (R5.17). rules.md R9 rule 4 says so. I did not make it wait for the type question.
- **Part names:**
  - `number-limit` and `setting-limit` fire only where `limit-unit` did not, so each refusal is reported by one part. The existing `limit-unit` cases are unchanged.
- **Reason name:** `partNotFilledByDiver`, a new value of the closed list. It is never recorded.
- **Format version:** FORMAT.md stays version 3. A paragraph records the three checks that D50 added.

### For the content-drafter
- **Q11 (R10, V5):**
  - the Text of R10 must hold no `{V5.n}` (check 18 `filled-by-application`);
  - `Limit V5` is `none` or `? (Qn)` only (check 29 `number-limit`);
  - the stale Why of R10 ("A colon before the blank") still needs updating, as review-sheets.md says.
- **Q19 (V15):** `Limit V15` is `none` or `? (Qn)` only.
- **Q6 and Q9 (V1, `m or ft`):** `Limit V1` is `none` or `? (Qn)` only. A limit like `warning when above … ? (Qn)` is now refused (`setting-limit`). `kg or lb` waits for W9 (a).
- **Q31 (C1, C3):** cell-types.md must be beside the sheet, which is always the case in docs/content. Do not copy any level from the FORMAT example: it now shows `? (Q91)`. The level is `? (Q45)` (D50 (f)).
- **Q4, Q25, Q26:** moving his words to a `History:` line is held by no check. It is done by hand.

### What I did not do
- I did not change lib/data/format, the kept folder, the content sheets, lib/ui, lib/navigation or lib/l10n.
- I did not change the invented 60.1 and 61.3 mV numbers of R14 (review-domain R4). It is a remark, and it is not among the items listed for correction 8.
- I did not apply the two wording remarks of review-format on checklist-format.md (a message id in a list of kinds, and an undecided `holds`). They are not among the items listed for correction 8.
- **Shared files:** none needed. The other task working in lib/ui (not touched here) should know that `NotJudgedReason` gained a value, `partNotFilledByDiver`. Any exhaustive `switch` on it will need a case. There is none on main today: `flutter analyze` passed.
- The scratch copies are deleted. /tmp/claude-1000/s/825097398976/scratchpad/fg2 keeps only the logs and the fault scripts (about 1 MB).

### Questions for Arnaud
None.
