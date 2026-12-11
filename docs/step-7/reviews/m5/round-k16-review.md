# Review of round K16 (tests only)

**Verdict: merge.** The round changes no file under `lib/`, weakens no test, and `tools/check.sh` exits 0. For each letter from (a) to (f), I planted the fault the letter names and the new test failed. Three points are left for later, under "Should be corrected".

## 1. What I reviewed
- **Commit:** a6d88db on branch `worktree-wf_94391b47-0ab-1`. The diff is `git diff 356923f a6d88db`: 7 files and 6 commits (849d9a6, a3f148b, ba5bb9d, a50e2b5, 6a74b9c, a6d88db).
- **Checkout:** my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_94391b47-0ab-2`, detached at a6d88db.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives `a6d88db1b5c4865348e90b959c79f9c0c1c6329e`.
- **Faults:** planted only in one copy at `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k16/copy`. The whole scratch folder is now deleted.
- **Advisor:** not called.

## 2. Checks
- **`tools/check.sh`** (run once, in my checkout): **exit 0**.
  - Unit tests: `06:43 +7936 ~1: All tests passed!`
  - Integration tests on Linux: `02:50 +10: All tests passed!`, then `PASS`.
  - The line "already been closed" appears 0 times in the log.
- **`git status --short`:** empty before the check and empty after it. The check changed no tracked file.
- **`python3 -I tools/gate.py`** (only reads): M4 has 0 requirements not proven; M5, M6 and M7 have 1 each. This round only adds tests and removes no requirement name, so it did not cause these.
- **Not run:** nothing needs a device in this round.

## 3. My lens, point by point

### (1) No file of lib/ changed
`git diff --stat 356923f a6d88db -- lib assets android pubspec.yaml pubspec.lock docs/content` prints **nothing**.

### (2) Each letter: the test exists and proves its point
Without any fault, the six test files pass together: `+282: All tests passed!`.

- **(a) The kind on the line of a run comes from the frozen cell types**
  - Fault planted: the kind read from today's content (`_content.cellTypes`, reached through a static) instead of `frozen.cellTypes`.
  - Result: the new CHK-19 test fails with `Expected: Known[CellKind.galvanic] Actual: Undecided[cell-types.Q92]`.
  - One more failure was caused by how I planted it: the wall test `screens_reach_the_repositories_test` failed on my public static.
  - The test is built honestly. The real `seedShippedContent` seeds a second content, and the test first asserts that the frozen file and today's file differ, in both directions.
- **(b) Only a full stop at the end is removed**
  - The helper `_withoutFinalStop` has its own test: `'Fixture a.b words.'` must give `'Fixture a.b words'`. The old `replaceAll('.', '')` would give `'Fixture ab words'` and fail it.
  - None of today's five texts has a full stop inside the words, so the main loop behaves as before.
- **(c) The summaries of the notification groups**
  - **F2** (the due branch returns `schedule: wantPending`): only the new pure case fails, with `Expected: SummaryPlan(cancel: false, show: false, schedule: null) Actual: ... schedule: GroupMoment(2030-01-01T12:00:01.000Z, exact: true)`.
  - **Margin of 10 s on the side before now:** 13 tests fail.
    - The 12 contract tests at "29 s after", on the fake and on the simulated Android side: `Actual: [2106495320]` / `[2106515377]`.
    - One older pure test also fails.
  - **The moment itself not due:** 13 tests fail. These are the 12 contract tests at "0 s after", plus the same older pure test.
- **(d) The memory of the timer alerts is forgotten**
  - Fault 7 (the memory not forgotten) was planted separately in `cancel`, in `showNow` and in `cancelAll`.
  - Each time exactly its two new tests fail (the "phone fails it" and the "returns without reaching the phone" variants), with `Actual: []`.
- **(e) "This database has already been closed":** see point 4.
- **(f), X S1 (the field of a value names the cell at its position)**
  - Fault planted: `worksheetCellName(position.position % 3 + 1)` in `_tableCell` of `lib/ui/run/parts/worksheet_part.dart`, with `integration_test/outcomes_test.dart` run on Linux.
  - Result: `+1 -3`, with the reason "the field of RunValueTarget[sidewinder.R11, sidewinder.C1, AboutCell[1]] names the cell at position …".
  - Only the first of the three is the check itself. The other two follow from it.
- **(f), K4 S3 (the corrected translations)**
  - I compared all 20 old wordings in `test/l10n/corrected_translations_test.dart` with the lines that commits 908cac0, 8bc5104 and 8ebbc42 removed from the `.arb` files (`git diff <c>^ <c> -- lib/l10n`).
  - All 20 are copied exactly.
- **(f), K1 S3 and K4 S4:** reported, not built, which is correct because both need `lib/`.
  - K1 S3: `_noRunInProgressOn` is still called at lines 605 and 2594 of `drift_local_database.dart`.
  - K4 S4: lines 279 and 289 of `abort_dialog.dart` both have `onPressed: _busy ? null : …`.

### (3) Letter (d): the doubles and the two present-behaviour tests
- **The double `_KeepsTheEntry`** (`test/startup/timer_alerts_wiring_test.dart`, about lines 1701 to 1725):
  - While `keeping` is set, its `cancel` and `show` record the call, then throw or return without calling the fake. So the fake phone still holds the pending entry.
  - The test checks this: `phone.scheduledExact.single` is still there, with the same key and the same moment.
  - With that entry present, `_stillHeld` would return true. Only a forgotten memory leads to `cancel` then `scheduleExact`, which is what the test expects. The failures under fault 7 confirm that the test can fail.
- **The two present-behaviour tests:**
  - Both names begin with "present behaviour, kept for a later round (decision D108 (c))".
  - They assert what the code does today without calling it right.
  - **Slow lookup (K15 review, point 2):** the alert is set again (`cancel`, then `scheduleExact`), now opens `timer/` with no run, and `runLookupFailed` is logged once.
  - **Join after the end has rung (K15 review, point 4):** the join still cancels the key and the shade becomes empty; `scheduleExact` is called, and the outcome is `notScheduled`.

### (4) Letter (e): what was looked at, and my count
- The implementer ran the whole check twice and the folders six times, and added a probe of transactions open at the close.
- The pattern that commit 538d0f6 corrected (a run screen read in a transaction while the teardown closes the database) does not occur in `test/ui/units` or `test/ui/cells`. Every teardown there pumps the screens away first, and `cell_age_words_on_data_test` was already corrected by 538d0f6.
- My count of "already been closed" lines:
  - `flutter test test/ui/units test/ui/cells`, three runs: 0, 0 and 0 lines (`+258: All tests passed!` each time).
  - My whole check: 0 lines.
- Reporting this as "not found" is justified.

### (5) Every changed line of an existing test
- **`run_warning_nearing_words_test.dart` line 52:** this is letter (b). The test is stricter, not weaker.
- **`notifications_test.dart`:** the two tests are now inside a loop over 0, 2 and 29 s.
  - The 2 s case is the same as before.
  - Only `add(const Duration(seconds: 2))` became `add(after)` and the titles changed. No assertion changed.
- **`outcomes_test.dart`:**
  - `_typeNumber` gained a required `position` and `inWorksheet`, and an added check.
  - The abort tuple now also carries the position.
  - No assertion was removed.
- **Nothing is weakened.**

### (6) Four faults of my own
| Fault | Result |
|---|---|
| O1: the frozen kind, but today's kind when the frozen one is `Undecided` | Caught: the new (a) test fails (`Actual: Known[galvanic]`) |
| O2: `showNow` forgets the memory only after a show that succeeded | Caught by the "phone fails it" show test (1 failure) |
| O3: `cancelAll` clears the memory only after its loop has succeeded | Caught by the "phone fails it" cancel-all test (1 failure) |
| O4: the due branch of `planSummary` counts a pending summary at the same instant as right, whatever its mode (exact or not) | **Survives**: `+513: All tests passed!` (test/platform/notifications, test/reminders, test/startup) |

### One more fault, for letter (f)
- Fault planted: `runCellValue((position % 3 + 1)…)` in `lib/ui/run/run_rows.dart`, line 1046.
- **The outcomes test passes with it** (`+4: All tests passed!`).
- The reason: the shipped Sidewinder has one per-cell row value, `sidewinder.V5`, the age of each cell. It is computed, never typed. So the branch of `_expectNamesCell` that checks `runCellValue` never runs on today's content. Only the worksheet branch proves X S1.

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **O4 survives.** No test covers the due branch of `planSummary` when the pending summary has the right instant but the wrong mode, for example an inexact summary while an exact child is due.
   - Recommended: one pure case in `test/platform/notifications/notification_groups_test.dart` that expects the plan to schedule the exact summary.
2. **The row-value half of the X S1 check never runs on the shipped content** (the fault above passes).
   - Recommended: say this in the comment of `_expectNamesCell` in `integration_test/outcomes_test.dart`, or prove the `runCellValue` label in a widget test on invented content with a typed per-cell row value.
3. **The K4 S3 test only catches an exact return to the old wording.** A partial return, such as the French "à sa date" put back inside an otherwise new sentence, passes.
   - This is acceptable while the texts are drafts. Once the content-drafter has fixed the words, pin them.

Two smaller points:
- In `timer_alerts_wiring_test.dart`, the group title "an alert already pending for the same moment is left alone" sits above test names that say "SET AGAIN, not left alone". This is only a wording oddity in the test titles.
- Still open, as the implementer reports, because they need `lib/`: K1 S3 (a removal date refused under any run in progress, decision D41 (a)) and K4 S4 (the two buttons of the abort dialog drawn in the disabled colours while a write runs).

## What I did not review
- The other "Should" points of the K12 review (1 to 4), which were not in this brief.
- Section 4 of the requirements trace: this round touches no requirement and no open point.

## Questions for Arnaud
None.
