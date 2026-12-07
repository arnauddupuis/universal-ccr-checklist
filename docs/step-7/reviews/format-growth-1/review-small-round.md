## Review of the small round after the format-growth review (D50 (a) to (e))

**Verdict: merge.** Nothing has to be corrected before the merge. All eight corrections are closed. Five of my own faults survive the tests; the code they break is right today, so they go under "Should be corrected".

**What I reviewed:** commit dea8f16 (branch worktree-wf_0778341e-1b5-1, with main 5a228b2 merged in), in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-fg2. `git rev-parse --show-toplevel` gives that path and `git rev-parse HEAD` gives dea8f16. The work is f6dc677 and 9364bcf: 14 files.

### Checks
- **`tools/check.sh`, run once in the checkout:**
  - Exit code 0. Last lines: `00:49 +4: All tests passed!`, `PASS`.
  - Python tests: 439 OK; lint tests: 18 OK; Flutter tests: `+2936 ~1: All tests passed!`; the Linux integration tests passed.
  - `git status --short` was empty before and after.
- **`python3 -I tools/content/mutation.py`:** `209 places, 209 caught by a test, 0 not caught`, exit 0.
- **`tools/gate.py`:** M2 gives 16 requirements, 0 not proven; M3 gives 49, 0 not proven; MC gives 77, 77 not proven (as on main).
- **Device:** no part of this gate needs one.

### The eight corrections
1. **Closed: a limit with a number on a type that holds no number** (check 29, `number-limit`).
   - Probes on the Sidewinder copy, each refused at the line with a message a drafter can act on ("V5 is a "cell age from installation" … its limit is "none" or "? (Qn)""): `Limit V5: warning when above 12 months`, the same with a `? (Qn)` unit or a `? (Qn)` number, the form `at ? (Qn) or above`, a tolerance in months, and `warning when above 2 ? (Qn)` on V15 (hours and minutes).
   - Faults: P2 (date left out) and P9 (the generator's own refusal removed) fail tests.
2. **Closed: a placeholder of a value filled by the application** (check 18, `filled-by-application`). `{V5.1}` and `{V5}` in the text of R10 are refused at sidewinder.md:299. Fault P1 fails case 266.
3. **Closed: a limit with a number on a value whose unit follows the setting** (check 29, `setting-limit`).
   - Refused on `m or ft` and `kg or lb`: the plain form, a `? (Qn)` number, the side-alone form, a tolerance. `? (Qn)` alone still passes.
   - Fault P4 fails cases 262 to 264.
   - The decoder accepts such a file: I checked it with a hand-made JSON (no errors). Here the check refuses more than the decoder, which D25 allows.
4. **Closed: a column limit with no cell-types.md beside the sheet.** `generate.py` now refuses it: "refused: a limit of the column C1 on WP1 … no cell-types.md beside the sheet", exit 1. Fault P8 fails `test_the_limits_of_a_column_without_cell_types`.
5. **Closed, with two gaps in its tests: a rule between two answers that measure different things.**
   - My faults A3 to A7 each fail R9.30 to R9.34.
   - **A1** (the type of the second value never looked at) and **A2** (the setting compared only when the first value follows one) pass every test. Every new row puts the depth, the duration or the age on the first side.
6. **Closed: the rows of the column limits (R14).**
   - F3 fails R14.18 and F8 fails R14.15.
   - My faults A8, A10, A11, A12 and A13 each fail R14.24 or R14.17.
   - **A9** (every column limit keyed `[0]`) passes every test: R14.24 gives C2 only one limit.
   - The claim "above, on and below each number for both kinds of cell" now holds against R14.1 to R14.9 and R14.21 to R14.23.
7. **Closed: the frozen copies of the kept databases are encoded again.**
   - M1 (the model encoder writes one more key `probe`) and M2 (the same in the app texts encoder) each fail the two "CHK-37 the kept file of version 1/2" tests and `schema_version_2_test`.
   - With the migration_test.dart of main, the same faults pass: the new lines are what catches them.
8. **Closed: the text of FORMAT.md and checklist-format.md.**
   - Q19 (a) is cited.
   - The examples use invented identifiers (C90, WP90, M90, R90, Q90, Q91), `…` for numbers and `? (Q91)` for the level.
   - No example shows Q45, Q42, R12, 13 mV or 60 mV.
   - `kg or lb` names W9 (a) and says no sheet writes it before his yes.
   - Both documents say m and kg for Metric, ft and lb for Imperial. The depth sentence quotes REQUIREMENTS.md line 37 exactly.
   - One sentence is wrong: see Should 3.

### My other runs
- **The three real sheets:** they pass check and are unchanged by the two commits.
- **The drafter's answers on a copy of the Sidewinder sheet:** I wrote Q6, Q9 (depth only), Q11, Q19 and Q31 (with Q4, Q25, Q26) in the forms of the report, using the earlier reviewer's apply.py.
  - V1 is `number, m or ft`; V5 is `cell age from installation, months, filled by the application, per cell`; V15 is `hours and minutes, none, optional`.
  - C1 and C3 get `Limit: ? (Q45) when at ? (Q46) or above 13|60 mV`.
  - `sheet.py check` exits 0 and `generate.py folder` writes the three files.
  - The Dart decoder reads all three with no error, and each encodes back to the same bytes.
  - **Every one of those answers can be written.**
- **What a diver is warned of did not change.** I judged invented runs (11 number sets × every cell type and none × passed/failed) on two sets of files, first with the lib/rules of this branch, then with the lib/rules of main swapped in:
  - the shipped assets: 2043 lines, byte-identical between the two;
  - the files of my answered sheet: 2199 lines, identical.
  - Neither the shipped files nor the kept files hold a `rules` key.
  - The only rule of the fixtures, V2 (bar) against V3 (V), already gave `unitsDiffer`.
  - Two plain numbers (R9.28), two depths (R9.29) and two values in the same real unit (the older R9 rows, all still passing) are still compared. The FX CCR "any drop is a warning" rule (REQUIREMENTS.md line 216) compares two pressures in bar, with no setting unit, so it is still compared.
  - I found no pair that was compared before this round and that should still be compared but is now "not judged".
- **`partNotFilledByDiver` is never recorded:**
  - A closed run records only `judgement.warnings` (`warningsAtClosing`, lib/data/repositories/run_closer.dart), never the "not judged" entries. So the frozen record and its hash cannot change.
  - The decoder refuses the only file that could produce this reason (`columnLimitNotDiverAcross`), so no shipped or imported file reaches it.
  - No exhaustive switch on the reasons exists in lib/ on this branch.
  - The unmerged branch worktree-wf_725792d9-b37-1 (lib/widgets/cell_age/cell_age_warnings.dart:218) has `_ => texts.cannotJudgeOther`. It compiles and would show "cannot name the reason", which a cell age never produces.
- **No numeric literal entered lib/rules:** gate 2 passed.
- **Nothing that must not move moved:** `git diff --stat 2cff697 9364bcf` is empty for lib/data (the format and the database), lib/ui, lib/navigation, lib/l10n, assets (the schema), test/data/format/kept, the three content sheets, drift_schemas, test/data/db, input_data and REQUIREMENTS.md.
- **D25 and D29:**
  - I found no sheet that passes check whose generated file the decoder refuses.
  - The checks refuse more than the decoder in exactly the two places the author names, and nowhere else I probed. A numbered limit on a `? (Qn)` type is accepted by both, which is consistent.
- **Python faults in sheet.py and generate.py:** P1, P2, P4, P6, P7, P8 and P9 are caught. P3 and P5 survive (Should 2).

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **The rows of R9 hold only one direction of rule 4** (faults A1 and A2 survive). Add two rows to rules.md R9 and test/rules/r09_answer_rules_test.dart:
   - the first value a plain number and the second a depth, giving `unitsDiffer`;
   - the first a number and the second `hoursAndMinutes` or `cellAgeFromInstallation`, giving `unitsDiffer`.
   
   Do it in the next rules task, before any sheet writes a Rule on these values.
2. **Small gaps in the tests of the checks:**
   - R14.24 should give C2 two limits, so that the index of each key is held (A9).
   - test_sheet.py needs a `number-limit` case on `choice` or `text` (P3: choice left out of `NO_NUMBER_TYPES` passes).
   - test_sheet.py needs a case showing that a `number` value with a `? (Qn)`-unit limit is not refused (P5: refusing it passes).
3. **One sentence of FORMAT.md is wrong.** Under the table "Unit by the setting" it says "the shipped file carries the word of the first column, never a unit". The first column is `m or ft`, but the file carries `"unitBySetting": "depth"` or `"weight"` (generate.py `UNIT_BY_SETTING`; checklist-format.md says so). Write "`depth` or `weight`".
4. **checklist-format.md line 834 contradicts line 212.** It says the number-limit item "left the list 'What the generator refuses'", but the item is still a top-level entry of that list. It left only the sub-list "which the decoder refuses and no check refuses". FORMAT.md check 29 also names a section "The generator" that does not exist under that title.

### Remarks
- R9.28 to R9.34 all name the requirement L37 ("the Imperial setting only changes depths to feet"). R9.28 and R9.32 to R9.34 are about plain numbers, durations and ages, so they name a sentence they do not prove.
- FORMAT.md line 5, and checklist-format.md lines 372 and 793, describe the weight's `kg or lb` as part of the format without the W9 (a) caveat. These lines did not change in this round, and the table row itself carries the caveat.
- The message of `number-limit` reads `a "hours and minutes"`.
- A column limit on a part that is `printed` is still dropped in silence. D50 (c) named only the parts that the application fills, and the decoder refuses both.
- From the brief, for the drafter: the stale `Why` of R10 ("A colon before the blank"), the About of Q45 gaining C1 and C3, and a new question number for the edge.

### What I did not review
- The device gate (none is needed).
- review-domain R4, the invented 60.1 and 61.3 mV, which the author left as a remark.
- The author's own fault scripts: I made my own faults instead.

### Questions for Arnaud
None.

My scratch folder /tmp/claude-1000/s/825097398976/scratchpad/rv-fg2 keeps only the logs and scripts (2.9 MB). The project copy and its build and .dart_tool folders are deleted.

**Verdict: merge**
