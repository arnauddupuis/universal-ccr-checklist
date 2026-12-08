## Task L, the D63 round: the completion rules after the domain check

All six points are done. `tools/check.sh` exits 0 on f011e83 and the tree is clean. All 13 earlier completion faults and all 15 layer faults fail a test.

**Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-1`, branch `worktree-wf_7a297838-bd1-1`.
- Started from 5c56752 (the merge of main d79eeea), clean tree.
- Commits:
  - **5fd09af**: points 1, 2, 3 and 5.
  - **294f06f**: point 4.
  - **f011e83**: CP.56, a row that a planted fault showed missing (see point 6).
- `git status --short` is empty after the last run.

### tools/check.sh
- **Before any change (5c56752, the merge of main, never checked before): exit 0.** Last lines: `test report: 151 suites, 1 skipped test(s), 1 allowed`, `coverage: 12620 of 12904 lines = 97.80%`, the Linux integration tests `00:38 +4: All tests passed!`, `PASS`. Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-l/r3-check0.log`.
- **Last run (f011e83): exit 0.** Last lines: `02:51 +4233 ~1: All tests passed!`, `test report: 151 suites, 1 skipped test(s), 1 allowed`, `coverage: 12629 of 12913 lines = 97.80% (minimum 85%)`, the Linux integration tests `00:30 +4: All tests passed!`, `PASS`. Log: `/tmp/claude-1000/s/999080772659/scratchpad/trip-l/r3-check1.log`.

### python3 -I tools/gate.py
- `M5: 27 requirements, 26 not proven`. FIELD-59 has 2 test files.
- `M6: 11 requirements, 6 not proven`.
- `M7: 35 requirements, 29 not proven`. FIELD-30, 31, 12 and 46 have 2 test files each; FIELD-36 has 3.

### The points

**1. A failed mandatory step still asks its mandatory values (D63 (a)). Done in 5fd09af.**
- `valuesAskedIn` now takes the tick: `valuesAskedIn(Decided<\Tick>? tick, AnswerState state)`.
  - Passed: the values are asked, whatever the tick.
  - Failed: asked when the tick is `mandatory` or not decided; not asked when it is `optional`.
  - Unanswered or skipped: not asked.
- **CP.12** now names FIELD-30, quotes L84 and expects `requiredValueMissing @R4.V4`.
- **CP.24** now quotes L84 instead of FIELD-59's sentence, and expects C1 of R7 and C3 of its sub-step R8 at p1, p2 and p3.
- **CP.16** (optional step failed) still completes; it keeps FIELD-59's sentence and now cites D63 (a).
- No other row said a failed mandatory step asks nothing: I checked every row with a failed step (CP.8, 12, 16 and 24).
- **On the shipped Sidewinder**, the steps and values are read from the sheet lines:
  - The FIELD-30 test has a new title. Each required value of a mandatory step, with its step failed and the value empty, gives the same refusal as when passed and empty. With the value typed, the failed step completes.
  - The millivolts test now runs passed and failed, at each position. It asserts that the sheet line of C1 and C3's rows says `mandatory`. Failed with every cell typed, it completes.
- **rules.md section 10:** rule 3 is rewritten, rule 2, decision 10.4 and the Sidewinder bullets are updated, and the header names D63.
- **Faults:**
  - N1 (`failed` asks nothing again) failed 6 tests: CP.12, CP.24, CP.47, CP.54, the `valuesAskedIn` test and the Sidewinder test. CP.12 printed `Expected: ['requiredValueMissing @R4.V4'] Actual: []`.
  - N2 (a failed optional step asks its values) failed 3: CP.16, the Sidewinder FIELD-59 test and `valuesAskedIn`.
  - N4 (an undecided tick that fails asks nothing) failed 3: CP.47, CP.54 and `valuesAskedIn`.

**2. A row whose kind is not decided and that has a tick (D63 (b)). Done in 5fd09af.**
- Such a row (a tick of `mandatory`, `optional` or not decided) is read as a tick that is not decided, with the question of its kind.
  - Left unanswered or skipped: `notDecided` with the kind's question, and it is not listed as skipped.
  - Passed: nothing for the tick, and its values are asked.
  - Failed: its values are asked, as under the answer `mandatory`.
- New rows:
  - CP.51: kind undecided, optional tick, not answered → `notDecided @R3 ?Q42`.
  - CP.52: skipped → `notDecided @R4 ?Q43`.
  - CP.53: passed with V4 missing → `requiredValueMissing @R4.V4`.
  - CP.54: failed with V4 missing → the same.
  - CP.55: passed with V4 typed → none.
- **Faults:**
  - N5 (the old silent pass) failed CP.51 to CP.54.
  - N6 (the row read with its own tick) failed CP.51 and CP.52. CP.51 printed `Expected: ['notDecided @R3 ?Q42'] Actual: ['skip @R3']`.
- **What `judgeRun` does today with such a row** (I did not change it):
  - `_judgeRow` → `judgeFailedStep` reads only `row.tick`, never `row.kind`. A failed answer is judged by its tick: GR9 for mandatory, GR8 for optional, and both levels with "not judged" when the tick is undecided.
  - Its values are judged like any row's, whatever the kind and the answer.
  - Its hardware goes through its private `_rowApplies` copy.

**3. The rows the reviewer's truth table found missing. Done in 5fd09af, plus f011e83.**
- CP.46: tick not decided, answered failed, no value → none.
- CP.47: tick not decided, failed, V4 missing → `requiredValueMissing @R4.V4`.
- CP.48: mandatory step unanswered with V4 missing → exactly `mandatoryStepUnanswered @R4` (FIELD-31).
- CP.49: optional step unanswered with V6 typed → `skip @R5`.
- CP.50: every cell of V7 missing → p1, p2, p3 (FIELD-30).
- CP.1: now "none", described as the baseline of the table.
- CP.56 (f011e83): the reruns of point 6 showed that fault F10 survived once CP.24 began to ask the columns of a failed step. CP.56 holds it again: R7 unanswered with C1 and C3 missing → `mandatoryStepUnanswered @R7` only.
- The table of rules.md was regenerated from the test rows. The sync test passes.
- Fault N3 (an unanswered mandatory step also lists its values) failed CP.48, CP.56 and `valuesAskedIn`.

**4. A unit whose cell was changed before the run. Done in 294f06f.**
- The new test in `run_closer_test.dart`:
  - changes cell 1 with `changeCell` on an invented date before the run;
  - asserts that `cellsOf(unit)` holds more cells than `unitCellCount`;
  - marks the steps passed, then asserts that the blockers ask exactly the positions 1 to `unitCellCount`;
  - answers them, completes the run, gets `['trial.R7']`, and the hash verifies.
- Fault M12 (`cellCount: run.cells.length`) failed it: `Expected: Set:[1, 2] Actual: Set:[1, 2, 3]`.

**5. The source of rule 3. Done.** Rule 3 and the doc comment of `valuesAskedIn` now quote docs/content/FORMAT.md line 550 ("`required` or `optional`"). Rule 3 adds that D46 (a) says the same in other words.

**6. Nothing that was right moved.**
- The closing transaction, `run_closer.dart` and `lib/data/db` are unchanged.
- The 13 completion faults of part 1 were rerun, adapted where the code moved (F1, F2, F5, F10). All fail now; F10 needed CP.56 first.
- The 15 layer faults of part 2 were rerun unchanged in the copy. All fail.
- Logs:
  - `/tmp/claude-1000/s/999080772659/scratchpad/trip-l/r3faults.log`
  - `/tmp/claude-1000/s/999080772659/scratchpad/trip-l/r3-layerfaults.log`
- Script: `/tmp/claude-1000/s/999080772659/scratchpad/trip-l/r3faults.py`.
- The copy's `build` and `.dart_tool` folders are deleted.

### FOR THE NEXT TASKS
- **The signature changed:** `valuesAskedIn(Decided<\Tick>? tick, AnswerState state)`. Pass the tick of the step that holds the tick.
  - A failed **mandatory** step asks its required values and columns: on the run screen, a failed R11 or R42 still needs its millivolts, and R13, R14, R24, R40 and R41 still need their values.
  - Only a failed **optional** step asks none.
- **A row whose kind is not decided:** the completion reads its tick as not decided, but the function that does it is private. A screen should show what is missing from `checkCompletion(...).blockers` rather than work it out itself. No shipped sheet has such a row (the domain check's grep found none).
- **The blocker kinds are unchanged:** `notDecided` also carries the question of a row's kind now. `CompletionBlocker`, `CompletionInput`, `rowApplies`, `valuePresent` and `partValuePresent` are unchanged.
- **Unchanged too:**
  - An unanswered mandatory step gives only `mandatoryStepUnanswered`; its values show once it is passed or failed.
  - An abort is never refused.

### Decisions taken
- A step whose tick is not decided asks its values when failed. One answer of the sheet (`mandatory`) would ask them, so this follows D61 (g) in the refusing direction. The reason is a plain `requiredValueMissing`, which the diver can fix by typing the value.
- A row of undecided kind refuses only where a step with a mandatory tick would (unanswered or skipped), as decision 10.4 does for an undecided tick. It is not refused once passed or failed. The reason is `notDecided` with the question of its kind, not a new kind, so the closed list of kinds stays as tomorrow's tasks know it. When the tick is undecided too, only the kind's question is given.
- A row of undecided kind with no tick, or the tick `none`, still asks nothing, as before.

### What I did not do
- I did not change `judge_run.dart`.
- I did not change docs/content/FORMAT.md, which is not mine. Its line 550 ("it is asked when the step is marked as passed") says nothing of a failed mandatory step. Suggested addition for the main session: "On a mandatory step that is marked failed, its required values are asked too (decision D63 (a))."
- The other "should" items of the reviews were not in this round: G21 (a sub-step with its own tick), the shared `rowApplies` in `judgeRun`, the `BigInt.one` workaround, and the closing review's items 2 to 4.

### Questions for Arnaud
None.
