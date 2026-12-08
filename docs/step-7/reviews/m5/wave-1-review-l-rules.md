## Review of task L (the completion rules), lens: the rules against REQUIREMENTS.md and the sheets

**Verdict: merge.** I found nothing that would make a diver see or record something wrong, and nothing wrong that the next wave would build on. Five findings below should be corrected later; none blocks the merge.

### 1. What I reviewed
- **Commit:** 5c5e07effefb24fa93ea91636a7d53fdd89e1211, the branch worktree-wf_7a297838-bd1-1, compared with b1869aa.
- **Checkout:** a detached checkout at `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-13`. `git rev-parse HEAD` gives 5c5e07e.
- **What I read:**
  - `lib/rules/completion.dart`, whole;
  - `completionInputOf` and `skipsAtCompletion` in `lib/data/repositories/run_closer.dart`;
  - `test/completion/completion_check_test.dart`;
  - `docs/step-7/rules.md`, section 10;
  - the Sidewinder sheet and the cell types sheet, with their shipped JSON files;
  - decision D61 and O3 of map-m7.

### 2. Checks
- **`tools/check.sh` in my checkout:**
  - exit 0;
  - last lines: `test report: 147 suites, 1 skipped test(s), 1 allowed`, then `coverage: 12324 of 12587 lines = 97.91% (minimum 85%)`, then the Linux integration tests `00:47 +4: All tests passed!`, `PASS`, `EXIT 0`;
  - the lint of numbers in lib/rules ("gate 2") passed;
  - `test/rules/pure_rules_test.dart` (no forbidden import in lib/rules) passed.
- **`git status --short`:** empty before the run and empty after.
- **`python3 -I tools/gate.py`:**
  - **M7:** FIELD-30, FIELD-31, FIELD-12 and FIELD-46 each have 2 test files; FIELD-36 has 3. `M7: 35 requirements, 29 not proven`.
  - **M5:** FIELD-59 has 2 test files. `M5: 27 requirements, 26 not proven`.
  - Both match the implementer's report.
- **Not run:** nothing that needs a device; there is no device part in this lens.

### 3. Point by point

**(1) `completion.dart` against the sentences**

Each sentence and the case of the table that holds it:

| Sentence | Cases |
|---|---|
| L84 "cannot be completed while a mandatory value is missing" | CP.9, 10, 17–20, 22, 23, 25, 38, 41 |
| L84 "A mandatory value of an optional step is needed only when the step is ticked" | CP.13–16 |
| L85 "if and only if that step is marked optional" | CP.2–4, 8 |
| L86 "A step that is not optional cannot be skipped" | CP.6 |
| L86 "An optional step left unanswered when the checklist is completed is recorded as skipped" | CP.4, CP.5 |
| D61 (g): no value asked on a failed step | CP.12, 16, 24 |
| D61 (g) / O3: an item not decided refuses when one answer of the sheet would refuse | CP.29, 30, 32, 34–36, 42, 43 |

My own truth table was a probe run in a copy:
- **Axes:** the tick (mandatory, optional, not decided, none) x the state (no answer, notAnswered, passed, failed, skipped) x `required` (true, false, not decided) x a single value (missing, half typed, present) x a value per cell (all, one missing, none, one half typed). A sub-step without its own tick, holding a text value, was added under the step.
- **Result:** 720 combinations; the code differs from what the sentences and D61 (g) give in 0 of them.
- **Combinations no test holds:**
  - a step whose tick is not decided, answered failed;
  - a mandatory step left unanswered with its required value also missing: only the step is refused, the value is not listed;
  - an optional step left unanswered with a value typed: it completes and is listed as skipped, and the value stays stored;
  - every cell missing on a value per cell.
- **Answers I could not get from the sentences:**
  - **A row whose kind is not decided:** with a mandatory tick, left unanswered and with nothing typed, it completes. Only its sub-step's value is refused (`[requiredValueMissing @X2.VC]`). This goes against D61 (g) and O3 of map-m7 ("completion is refused when any answer would refuse it"), and rules.md 10, rule 2, writes it as a decision. No shipped file has such a row.
  - **A sub-step with its own tick:** no test holds it (fault G21 survived).

**(2) The shipped Sidewinder file, by my own probe**
- I parsed the sheet's "- Step:" and "- Value" lines myself. All 48 rows agree with `sidewinder.json`: the tick, the kind, the hardware, the values and their `required`, the fills.
- A run answered as a diver would (every step passed, every value typed) completes, with no blockers and no skips.
- **Each mandatory step left out, one at a time.** I tested all 29: unanswered gives exactly `mandatoryStepUnanswered@Rn`; skipped gives exactly `mandatoryStepSkipped@Rn`.
- **Each required value left out:**
  - V8, V9, V17, V18 and V19 (on mandatory steps) and V10 and V20 (on optional steps that are passed) each give exactly `requiredValueMissing@Rn.Vn`;
  - C1 at R11 and C3 at R42 give `requiredValueMissing` at p1, p2 and p3 when all are missing, and only p2 when one cell is missing.
- **The optional values** (V1, V2, V3, V11, V12, V14, V15, V16) and the computed or application-filled ones (V5, C2, C4) refuse nothing.
- **Optional steps:** with all of them unanswered and their values absent, the list of skips is exactly R15, R16, R17, R22, R23, R46. R46 is the pre-breathe, as the sheet's "Role:" line and the test say.
- No mandatory item of the sheet gets through.

**(3) Can the trip build be unable to complete a run?** No.
- The only open markers in the shipped files are the unit of V17 (`sidewinder.Q9`), the limit of LV8 (`cell-types.Q2`) and the display of WP2 (`cell-types.Q3`).
- The completion reads none of the three.
- No tick, `required`, list of values, part, definition or "filled" is open, so D61 (g) refuses nothing today.

**(4) Hardware options**
- `rowApplies` (public, in `completion.dart`) decides for the completion: a row follows its own hardware, otherwise its parent's. A row whose hardware is not decided is asked (CP.26, 27, 28).
- `judge_run.dart` keeps its own private `_rowApplies` (around lines 243–251) with the same logic. It is a copy, not one shared function.
- For a value there is no shared helper: the completion calls `hardwareApplies(value.hardware, …)` directly.

**(5) Purity**
- The file imports only core, format and rules files; it uses no clock, no database and no file.
- The lint and the purity test pass.
- Position one is written `static final int _firstPosition = BigInt.one.toInt()` to get round the numeric-literal lint. It is index arithmetic, not a domain number, but it is a workaround.

### Planted faults (in a copy; each run on test/completion, test/rules, run_closer_test, closing_record_test and run_closing_test)
21 faults planted, 20 valid. 18 failed at least one test; 2 survived (G10 and G21).

| Fault | What I changed | Failed |
|---|---|---|
| G1 | a failed step asks its values | 10 tests (CP.12, the Sidewinder FIELD-30 and FIELD-59 tests, `valuesAskedIn`) |
| G2 | an optional step that is skipped is listed again | CP.7, CP.15, FIELD-59 |
| G3 | a mandatory step that is skipped is accepted | CP.6, CP.30, Sidewinder FIELD-31 |
| G4 | the header values are not asked | CP.25 |
| G5 | a text of spaces counts as present | CP.17 and 2 more |
| G6 | any choice counts as present | CP.38 and 1 more |
| G7 | positions start at 0 | 66 tests |
| G8 | my first form did not compile (not counted); G8b, the parent of a row ignored, failed the `rowApplies` test | 1 test |
| G9 | the holder of the tick is the row itself only | CP.24 |
| G10 | of several answers, the last wins | **survived**: no failure. It cannot happen: `answers` has UNIQUE(run_id, step_key) in `schema.drift`, line 317 |
| G11 | who fills a part not decided asks nothing | CP.43 |
| G12 | no cell id on a half-typed value | CP.20 |
| G13 | a row whose hardware is not decided is not asked | CP.27 |
| G14 | values of a row not decided refuse nothing | CP.34 |
| G15 | the two kinds of a mandatory step swapped | 22 tests |
| G16 | a half-typed number counts as present | 5 tests |
| G17 | `required` not decided asks nothing | CP.32 |
| G18 | a value whose hardware does not apply is asked | CP.28 |
| G19 | `completionInputOf` gives the cell count minus one | 2 tests in run_closer_test |
| G20 | `skipsAtCompletion` returns no skips | 4 tests in run_closer_test |
| G21 | a sub-step can no longer hold a tick | **survived**: no failure |

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **A row whose kind is not decided asks nothing** (`completion.dart` `_hasTick`, line 318; rules.md 10, rule 2). It goes against D61 (g) and O3. Correction: such a row with a tick, or whose tick is not decided, is treated as a tick that is not decided (`notDecided`, not listed as skipped), and its values follow its own state. Do the same in `judgeRun`. When: the correction round of Thursday. No shipped file has such a row.
2. **No test of a sub-step with its own tick** (G21 survived). Add a table row: a sub-step with an optional or mandatory tick under a passed step, and the holder of the tick for its values. When: after the trip (sub-steps are cut by D61 (k)).
3. **Rows of the table missing for combinations of the truth table:**
   - a tick not decided, answered failed;
   - a mandatory step unanswered with its required value missing (exactly one blocker);
   - an optional step unanswered with a value typed;
   - every cell missing.
   When: Thursday.
4. **One function for which rows apply:** `judge_run.dart` should call `rowApplies` instead of its private copy. When: Thursday.
5. **`BigInt.one.toInt()` in place of 1:** prefer an allowed exception written in the lint with its reason, or `List.generate` with `index + 1` allowed there. When: after the trip.

### Remarks
- `CompletionBlocker.cellId` is set only when a half-typed value is stored at that position. A value that is simply missing carries only its `position`.
- The completion checks header values only for the field `other`; the diver, date, location and buddy fields are not checked.

### FOR THE NEXT WAVE
- **Values only on a passed step.** The completion asks for values only when the step that holds the tick is passed. On an unanswered mandatory step the run screen will see only `mandatoryStepUnanswered`; its missing values appear once the step is ticked. Compute the list of the final confirmation from a fresh snapshot after the last tick.
- **A value whose hardware does not apply** has no shared helper. Use `hardwareApplies(value.hardware, options) == false` (`lib/rules/limits.dart`, line 45), as the completion does, so that the screen and the closing agree.
- **Values typed on an optional step left unanswered or skipped** stay stored, and the step is recorded as skipped. What the run screen and the record show for those values is not decided by any rule here. Decide it in the presentation; it is not a domain question.
- **Rows that do not apply** to the unit's hardware are neither refused nor listed as skipped.
- **The skipped list:** `RunCloser.complete` returns the keys recorded as skipped. On the shipped Sidewinder file with every optional step left unanswered they are R15, R16, R17, R22, R23, R46, in list order.

### Not reviewed
The closing transaction, the snapshot, `runSummariesOf` and `DataArea` (the other reviewer); the wording of the `database.md` text the implementer proposed.

### Questions for Arnaud
None.

My scratch folder `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-l-rules` keeps the probes (`probe_table_test.dart`, `probe_sw_test.dart`, `part2.txt`, `part3.txt`), the fault list and the logs (`check.log`, `faults.out`, `out_G*.log`). The project copy, with its build and .dart_tool, is deleted.

verdict: merge
