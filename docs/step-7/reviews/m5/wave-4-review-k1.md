# Review of K1, wave 4 (the one correction round): commit e456b15

Verdict: **merge**. All 21 items in this round hold, and a test of the repository fails when each named fault is planted. Two faults of my own survived. Both are edge cases of item 1 that my probes show are not met on a single-unit trip. They are listed under "Should be corrected".

## 1. What I reviewed
- **Commit:** e456b15 on branch `worktree-wf_e00a8304-235-1`, cut from 2758760. I read the change with `git diff 2758760 e456b15`: 18 files.
- **Checkout:** my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_2551a0d8-d37-4`, detached at e456b15 as the task said. `git rev-parse --show-toplevel` gives that path, and `HEAD` is `e456b15eaf5cbc1e8c83f299955348f66190c886`.
- **Probes and faults:** run in one copy under `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k1/`. The copy is deleted. What remains:
  - the probe file `probes/zz_probe_k1_test.dart`;
  - the script `fault.sh` and the logs `f-*.log`;
  - `check.tail`, the last 200 lines of the check log.

## 2. Checks
- **`tools/check.sh`** in my worktree: **EXIT 0**.
  - Unit tests: `15:13 +5272 ~1: All tests passed!`
  - Integration tests, last lines: `01:40 +6: All tests passed!`, `PASS`, `EXIT 0`.
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M5`, `M6`, `M7`:** 27/3, 11/1 and 35/11 not proven. This matches the report. None of those is a K1 item.
- **Device:** not run. Nothing of K1 needs one, except that the refusal text should be readable on the cell form (see "For the device tester").

## 3. Lens point by point

### (1) Each item
| Item | What I found |
|---|---|
| 1 | Corrected. `_sameCellAtTheRunInProgress` (drift_local_database.dart:2096) follows the reading of `cellsInstalledAt`. A removal date was already refused under any run in progress (`setCellRemovalDate` and `clearCellRemovalDate` call `_noRunInProgressOn`, D41 (a)). |
| 2 | Corrected: doc comments only. RunRecord, RunEntryCellAge and RunPosition now say what the code does. The contract test quotes the new sentence. |
| 3, 4, 18, 20, 21, 24, 25 | Not touched. RunStarter is unchanged. |
| 5, 6, 7, 8, 9, 13, 14 | Each has a test, and each test fails on its fault (table below). |
| 10 | Holds. F5 was not planted again. |
| 11 | R4 and R5 hold. |
| 12 | Z5 to Z8 hold. The asserts break no caller: I checked the three in lib and every test on all five wave-4 branches with `git grep`; none builds an empty refusal. |
| 15 | The F1 test and an F22-shaped test exist. R4.27 itself cannot be reached on a database, and the test says why. |
| 16 | The FIELD-19 test now also ticks R42 and asserts C3 at every position. |
| 17 | `completion.dart:385`, with CP.57 and CP.58. rules.md section 10, rule 2, was corrected to match. |
| 19 | Already on main: CP.47 to CP.50. |
| 22, 23 | New tests (remarks below). |
| 26, 27, 28 | Comments and titles only. The `run()` half of 26 and the CP.1 half of 28 were already on main. |

### (2) My probes, on a file database seeded with the shipped files
**(a) Correcting the dates of a cell, through `DatabaseUnitsRepository`.** A run is in progress on 2026-12-06, with 10.5 mV saved at R11/C1, position 1.
- Installation date set to 2026-12-07: refused with `DiverRefusedException(runInProgress)`. The cell row is unchanged.
- Installation date set to 2026-10-01, to none, then to the run day: all accepted.
- Removal date set to 2026-12-01: refused, and the row is unchanged.
- Removal date set to 2027-01-01: also refused. This blanket refusal comes from D41 (a), not from item 1.
- After every one of these, the reading is still at `RunCellAtPosition(1, cellId)` with `RunEntryNumber(10.5)` and the same target.
- After the run is cancelled, the installation date 2026-12-07 and the removal date 2026-12-01 are accepted.
- A run in progress on another unit does not block a correction on this unit.

**(b) What the diver is told.**
- `Refusal.runInProgress` becomes `DiverRefusal.runInProgress` (diver_refusal.dart:188).
- `correctCell` of the cell form is saved through `runWrite`, and its error is shown with `outcomeText` and then `refusalText` (`units_parts.dart:334`).
- The diver therefore reads `refusalRunInProgress`: "A checklist is in progress on this unit: complete or cancel it first." K4 corrects this text in this round.

**(c) A weight in pounds at R24/V17.**
- Under Imperial the unit is `RunUnitBySetting[weight, imperial]`.
- 176.5 lb is stored as 80.059053305, which is exactly 176.5 × 0.45359237, the factor read from the D65 (a) quote.
- It reads back as `RunEntryNumber[176.5]` under Imperial, and as 80.059053305 in kilograms under Metric.

**(d) An invented trial list whose R7 has an undecided kind and no tick.**
- The view and `complete()` both give exactly `RunBlocker[notDecided, trial.R7, WaitsFor[trial.Q901]]`, and the outcome is `CompletionRefused`.
- With the tick `none`, the format reader refuses the file (`rows[6].tick keyNotForKind`). So CP.58 is a case of the rules that no file can produce.

### (3) Faults, each planted in the copy and then restored
I ran again 9 of the implementer's faults:
| Fault | Test that failed, and what it printed |
|---|---|
| Pound, one digit | PLAT-31: `Expected 4.53592370 / Actual 4.53592380` |
| G9 | `Expected RunEntryEmpty / Actual RunEntryText` |
| Z5, Z8 | Seams tests |
| X1 | CP.57 and CP.58 |
| K1-1 (the call removed) | Item 1 test |
| F8 (in the fake) | `Actual: RunGone` |
| R5 | Contracts test |
| Tie order | `Expected [1, 3, 2] / Actual [1, 2, 3]` |

I planted 15 of my own:
| Fault | Result |
|---|---|
| Z6, Z7 | Caught by the seams test |
| `RefusedCellsAtDate` assert removed | Caught |
| X1 on the tick `none` only | Caught by CP.58 |
| Installed on the run day computed with `<` instead of `<=` | Caught by the item 1 test |
| G17 (`_blocks` ignores the position) | Caught by item 7 |
| A judgement held twice in a worksheet column | Caught by the item 8 count test |
| A judgement held twice in a per-cell value slot | Caught by the at_least tests. The count test does not catch it on the Sidewinder |
| F23 (a target at a position with two cells) | Caught by the at_least test |
| `boundRaises` that ignores `numberRaises` | Caught by the LIN-22 trial test |
| Shipped `(>1.25V)` with `numberRaises` false | Caught by the LIN-22 shipped test |
| **Removal edge `>= 0` instead of `> 0` in the new check** | **Survived** (test/data/db, units_repository_test and round_test: 275 passed) |
| **Any run in progress (the unit filter dropped)** | **Survived** the repository tests. Only my probe a9 catches it |

### (4) Nothing else changed
Every hunk belongs to an item:
- `local_database.dart` doc: item 1.
- `RunPosition` doc: item 2.
- `docs/step-7/rules.md`: item 17, the CP table. It is not on the YOUR FILES list, but item 17 names that table.

No file of another task is touched. No .arb file, `test/support/fake_runs_repository.dart`, `schema.drift`, `input_data` or anything under tools is touched.

### (5) No assertion weakened
- `completion_check_test.dart`: `r3Tick` became nullable so that CP.57 can exist.
- The FIELD-19 test: it now ticks R42 and adds assertions. This is stronger.
- The M3 quote in the contracts test follows the corrected doc, which is narrowed to "the judgement of the age", as D68 (c) asks.
- `confirmed_readings_test.dart`: one title changed.
- No test was removed or skipped. The wall, the setting check and the gate lines are unchanged.

### (6) The seams
- `run_view.dart`: doc comments only.
- `runs_repository.dart`: doc comments, plus an assert in the constructors of `CompletionRefused` and `RefusedCellsAtDate`. The meaning was already "never empty".
- K2 and K4 rely on the docs of items 2 and 26 (R10, `historyHashDiffers`).
- No other seam is changed.

## Must be corrected before the merge
None.

## Should be corrected
1. **Item 1 has two holes in its tests (after the trip, K1's files).**
   - No test holds the unit filter: a run on another unit would block a correction. My probe a9 is the test to add.
   - No test holds the edge where the removal date equals the run date. The test to add: a removed cell whose removal date equals the run date, then a correction of its installation date.
2. **LIN-22, first test (main session before the merge, or after the trip; a title only).**
   - On the shipped files it reads exactly one bound, `(>1.25V)`. The half "between / min / max / x to y keep it inside" is proven only on the invented trial file.
   - Yet its title says that every shipped bound printed that way keeps its number inside, which is vacuous today.
   - The brief's rule is that a title names the part it proves.
3. **Item 1 refuses more than it asks (after the trip, or leave as decided).**
   - A removal date that changes nothing at the run date is still refused under any run in progress. This comes from D41 (a).
   - Item 1 says such a correction "is not refused". It is harmless with D68 (d)'s steps (cancel, correct, start again).

## Remarks
- CP.58 (an undecided kind with the tick `none`) cannot come from a file: the format reader refuses it.
- The trial fixture V3 `(>6.35V)` keeps its number inside, against LIN-22. The test excludes it and says so.
- The test "a completion and an abort at once" accepts either winner.
- The tie order reads "a run with a time first, then those without". This is the behaviour of `desc(runTime)` with nulls last, written into a test.

## For the device tester
- During a run, open the cell form of a cell of that unit and change its installation date to after the run date. Save.
  - What should happen: the refusal text appears under the form, and the form keeps what was typed.
- Then back on the run: the reading at that position is still there.

## For the domain-checker of the whole run
- During a run, a correction of an installation date that keeps the cell installed at the run date is accepted. It changes the age shown at R10 in the run.
  - In a record, R10 follows the cell as it is recorded today (D68 (c)).
  - The typed values, the recorded warnings and the fingerprint do not move.
- A weight typed in pounds is stored in kilograms by the D65 (a) factor, with no rounding.

## Questions for Arnaud
None.

**Verdict: merge**
