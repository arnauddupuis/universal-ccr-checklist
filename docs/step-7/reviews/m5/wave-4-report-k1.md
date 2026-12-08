
# K1, the runs repository and the layer: wave 4 of the trip build (the one correction round)

A first implementer was cut by the usage limit after 13 commits. A second agent, run from `trip-k1/cont`, was also cut, while its first `tools/check.sh` was still running and before it committed anything. I continued from e456b15. I found every item of the list already done or committed, so **I made no new commit**. The branch ends at e456b15 with a clean tree, and `tools/check.sh` exits 0 on that commit. I answer for the whole branch. Nobody has reviewed these 13 commits yet.

## Summary
- **Done:** of the 21 items that are in this round, 18 are corrected on this branch and 3 (19, the CP.1 half of 28, and the `run()` half of 26) were already on main.
- **Out of this round:** items 3, 4, 18, 20, 21, 24 and 25 (decision D68 (b)). None of the work touches them.
- **Stopped:** nothing.
- **Fault plants:** I planted 7 faults again and all were caught. The other plants I took from the first implementer's logs (`trip-k1/faults-1.log` to `faults-7.log`).

## tools/check.sh
- Run on e456b15, as the branch stood, with no change of mine. **Exit 0.**
- It ran the integration tests on the Linux target. Last lines:
```
00:46 +6: .../integration_test/timer_background_test.dart: (tearDownAll)
00:46 +6: All tests passed!
PASS
EXIT 0
```
- The full log was trimmed to its last 200 lines: `/tmp/claude-1000/s/999080772659/scratchpad/trip-k1/c2/check1.tail`.

## The gate (`python3 -I tools/gate.py M5`, `M6`, `M7`)
| Milestone | Requirements | Not proven |
|---|---|---|
| M5 | 27 | 3: FIELD-16, CELL-05c, CHK-32 |
| M6 | 11 | 1: FIELD-43 |
| M7 | 35 | 11: FIELD-21, FIELD-51, FIELD-52, FIELD-53, FIELD-54, CHK-28, CHK-29, CHK-30, CHK-47, PRE-22b, PRE-23 |

- None of these 15 is in K1's list.
- LIN-22, PRE-44 and PRE-45 are now named by `test/rules/lin22_printed_limits_test.dart` and `test/rules/sidewinder_places_test.dart`. Their sentences are REQUIREMENTS.md lines 127, 207 and 208, quoted word for word.

## Worktree, branch, commits, status
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e00a8304-235-1`
- Branch: `worktree-wf_e00a8304-235-1`
- The task started from 2758760; my continuation started at e456b15.
- Commits of the first implementer (none of mine):
  - 345cf09: items 1, 5, 6, 7, 8, 9, 13, 14
  - 2323452: item 10
  - 2ce6ed9: items 2 and 26
  - 940900f: item 11
  - 61c1d88: item 12
  - f66a744: item 17
  - e196788: items 15 and 9
  - 945c575: item 16
  - fe7f5ba: item 22
  - a41f478: item 23
  - 3406411: item 27
  - c670846: item 28
  - e456b15: dart format of the tests
- `git status --short`: empty.

## A seam that changed (first)
None of these changes adds, removes or changes the signature or the meaning of a member.

- **`lib/data/repositories/run_view.dart`, doc comments only (items 2 and 26):**
  - `RunRecord` and `RunEntryCellAge`, following decision D68 (c).
  - `RunPosition`.
  - `RunValueSlot.target` now names the age of a cell (row R10) and a closed run.
  - `RunEntryNumber` is no longer read as "a whole number".
  - `RunWorksheetTyped.atThisRow` is said to be `filledHere` given again.
  - `RunHashCheck.differs` now says only what the check finds: "the record no longer matches the fingerprint stored when it was closed".
  - Tasks touched: K2 (the line under R10) and K4 (the text `historyHashDiffers`).
- **`lib/data/repositories/runs_repository.dart`:**
  - The doc of `RunUnreadable` now says "with the cancel and never a completion", as decision D65 (b) says (item 11).
  - `CompletionRefused` and `RefusedCellsAtDate` assert in their constructors that they are never empty (item 12). Their doc already said "never empty".
  - Every caller builds them non-empty:
    - `database_runs_repository.dart:269` and `:337` call it only under `if (refused.isNotEmpty)`.
    - `:481` builds from `CompletionRefusedException`, which `run_closer.dart:146` throws only when `!check.canComplete`.
- **The layer, not a seam:** `DriftLocalDatabase.correctCell` gains a refusal (item 1). The doc of `LocalDatabase.correctCell` says so.

## Each item
1. **Corrected (345cf09).** `_sameCellAtTheRunInProgress` in `lib/data/db/drift_local_database.dart` refuses with `Refusal.runInProgress` a new installation date that changes whether the cell is installed at the date of the run in progress.
   - A removal date was already refused under any run in progress: `setCellRemovalDate` and `clearCellRemovalDate` call `_noRunInProgressOn` (decision D41 (a)). A second test holds this.
   - Test: `runs_repository_round_test.dart`, "decision D68 (d) … while a run is in progress …".
   - Fault K1-1 (check removed, from the log): `Expected: throws RefusalException with refusal runInProgress / Actual: emitted <null>`.
   - Fault I planted (every installation change refused while a run is in progress): 2 tests fail, among them this test, on the part "a correction that changes nothing at that date … accepted".
2. **Corrected (2ce6ed9)**, doc comments only. The contract test quotes the new sentence of decision D68 (c). The test "decision D68 (c), present behaviour that the seam now says" checks two things on a file database after a correction of the installation date:
   - the typed values, the recorded warnings and the fingerprint of the record do not move;
   - the installation date and the age at R10 follow the cell as it is recorded today.

   Fault I planted (the doc also says the age is stored): the contract test fails, `does not contain 'Every typed value and every recorded warning of a record is what the run stored. What the closing does not store …'`.
3. Not in this round (D68 (b)).
4. Not in this round (D68 (b)). Item 1 does not touch `RunStarter`.
5. **Corrected (345cf09).** Test: "PLAT-31 … (the part on weights; the repository part)". It reads the factor from the row of D65 (a) in `docs/step-7/decisions.md`: "0.453 592 37".
   - Fault "one digit" (from the log): `Expected: 4.53592370 / Actual: 4.53592380`.
   - Fault G7 (the foot used for the pound): `Actual: 3.0480`.
6. **Corrected (345cf09).** Test: "an emptied text clears its value". Fault G9 (from the log): `Expected: RunEntryEmpty / Actual: RunEntryText`.
7. **Corrected (345cf09).** Test: "a blocker marks only its own position". Faults G17 and F15 (from the log): `Expected: <false> / Actual: <true>`.
8. **Corrected (345cf09).** Test: "the count of the judgements …". It compares lists, not sets. Fault F2 (from the log): `has too many elements (24 > 12)`.
9. **Corrected (345cf09, e196788).** The tests are in `round_test` and `at_least_test`.
   - Fault F23-column (from the log): `Expected: null / Actual: RunValueTarget[sidewinder.R11, sidewinder.C1, AboutCell[1]]`.
   - Fault F23: `Actual: RunValueTarget[trial.R1, trial.V1, AboutCell[1]]`.
10. **Corrected (2323452).** Tests in `test/data/repositories/fake_runs_repository_test.dart`. Faults from the log:
    - F5 fails with `Expected: empty`.
    - F8 fails with `Expected: StartRefusedRunInProgress / Actual: RunGone`.
11. **Corrected (940900f).** Faults from the log:
    - R4 (the extra export): `Expected: empty / Actual: [RegExpMatch]`.
    - R5 (the extra sentence): the list of the abort sentences differs.

    A behaviour test was added: "an unreadable run in progress takes an abort and a cancel, never a completion …".
12. **Corrected (61c1d88).** Faults Z5, Z6, Z7, Z8 and "never empty" (from the log): each fails in `runs_repository_seams_test.dart`. For example, Z8 gives `Expected: throws AssertionError / Actual: returned CompletionRefused[[]]`.
13. **Corrected (345cf09)** for the completion and the abort at once, and the tie order. Two parts were already on main:
    - "two completions at once": `runs_repository_closing_test.dart:285`;
    - the snapshot judgement equals what the closing records, with the skips: "THE JUDGEMENT OF THE SCREEN IS WHAT THE CLOSING RECORDS", line 200.

    All of these run on a file database. Fault plants:
    - fault "tie" (from the log): `Expected: [1, 3, 2] / Actual: [1, 2, 3]`;
    - I planted the abort catch with no `_closedOr` mapping: 2 tests fail, among them "a completion and an abort at once";
    - I planted the complete catch with no mapping: 3 tests fail, among them "two completions at once".
14. **Corrected (345cf09).** Test: "the record of a run aborted while the rules could not judge it …". Fault F3 (from the log): `Expected: length 1 / Actual: length 0`.
15. **Corrected (e196788).** Faults from the log:
    - F1 fails;
    - F22 fails with `Expected: non-empty / Actual: []`.
16. **Corrected (945c575).** The FIELD-19 test now also asserts the blockers of C3 at R42 at every position. Fault (from the log): `does not contain RunBlocker[valueMissing, sidewinder.R42, sidewinder.C3, 1]`.
17. **Corrected (f66a744).** Change in `lib/rules/completion.dart`. Rows CP.57 and CP.58 were added. Rule 2 of `rules.md` section 10 was corrected to follow decision D63 (b). Fault X1 (from the log): CP.57 and CP.58 fail, `Expected: ['notDecided @R3 ?Q44'] / Actual: []`.
18. Not in this round (D68 (b)).
19. **Already done on main:** CP.47 to CP.50 of `docs/step-7/rules.md` and `test/completion/completion_check_test.dart`. I planted a fault for each row; each test fails:
    - CP.47 (an undecided tick that fails asks nothing): CP.47 fails, `Expected: ['requiredValueMissing @R4.V4'] / Actual: []`.
    - CP.48: from the log, CP.48 fails.
    - CP.49 (a value typed makes an optional step count as answered): CP.49 fails, `Expected: ['skip @R5'] / Actual: []`.
    - CP.50 (a value missing at every cell passes): CP.50 fails.
20. Not in this round (D68 (b)).
21. Not in this round (D68 (b)).
22. **Corrected (fe7f5ba).** New test `test/rules/lin22_printed_limits_test.dart`, on the shipped files and the trial file, quoting line 127. Fault LIN22-edge (from the log): `Expected: <true> / Actual: <false>`.
23. **Corrected (a41f478).** New test `test/rules/sidewinder_places_test.dart`, quoting lines 207 and 208. Faults planted on a copy of the sheet, from the log:
    - PRE44-positive: `Expected: <13> / Actual: <14>`;
    - PRE44-valve: `Expected: <10> / Actual: <7>`;
    - PRE45-field: an added value is caught.
24. Not in this round (D68 (b)).
25. Not in this round (D68 (b)).
26. **Corrected (2ce6ed9)**, doc comments only. One part was already on main: the doc of `run()` already says that a closed run reads "with the judgement its closing RECORDED", which agrees with `RunView`.
27. **Corrected (3406411)**, comments only:
    - `digitMissing` now cites decision D61 (b);
    - `UnitBySetting.depth` and `.weight` quote the whole sentence of REQUIREMENTS.md line 37.
28. **Corrected (c670846)** for the LIN-11 test title, which now says "no linearity warning … invented readings". The CP.1 half was already done on main: CP.1's requirement is 'none' and it reads as "the baseline of the table".

## Existing tests that were corrected
- `test/completion/completion_check_test.dart`: `r3Tick` became nullable so that rows CP.57 and CP.58 can be added. Nothing was weakened.
- `runs_repository_closing_test.dart` (the FIELD-19 test): assertions were added.
- `test/worksheet/confirmed_readings_test.dart`: one title changed.
- `run_seams_contracts_test.dart`: the quotes now follow the corrected docs (M3), and a D68 (c) contract was added.

## Texts
No key was added or changed.

## For the device tester
- Item 1: during a run, correcting the installation date of a cell so that it no longer matches the cell installed at the run's date is refused with `runInProgress`. The M4 screens say this with their existing refusal text, which K4 corrects. What a device can check: enter a run, then try that correction in the cell editor and see that the refusal is readable.
- Nothing else of K1 shows on screen.

## For the domain-checker of the whole run
- A record's row R10 (installation date and age) and the name of a position with no stored value follow the cells as they are recorded today; they are not part of the fingerprint. This is decision D68 (c). The typed values, the recorded warnings and the fingerprint do not move.
- A row whose kind is not decided and that has no tick (or the tick `none`) now stops a completion with its question. No shipped sheet has such a row.
- In the middle of a run, a correction of the dates of a cell that would change which cell is installed at the run's date is refused. Tell Arnaud, as D68 (d) says: enter the cells with their right dates before the first checklist.

## For the content-drafter (after the trip)
No key.

## Decisions taken
- I made no new commit: every item stands and is held by a test that fails on its fault.
- For item 1, the check covers the installation date only. The removal date is already refused under any run in progress by decision D41 (a), and a test of this round holds that.

## Changes I need in files that are not mine
None.

## What I did not do
- Items 3, 4, 18, 20, 21, 24 and 25 are out of this round (D68 (b)).
- I did not plant faults again for the items whose results are already in the first implementer's logs (listed per item above).

## Scratch
- My scratch folder is `/tmp/claude-1000/s/999080772659/scratchpad/trip-k1`, 280K.
- I deleted the copy of the project.
- I trimmed the two large check logs (mine and the second agent's) to their last 200 lines.

## Questions for Arnaud
None.
