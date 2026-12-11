The round is finished. Every letter from (a) to (f) is done, except (e), which I looked for and did not find, and two points of (f) that need lib/. The last commit is a6d88db, and `tools/check.sh` exits 0 on it with a clean tree. Only tests and test comments changed; no file of lib/ was touched.

## Said first
- **A sentence of the brief that the code proved false:** none. Each "what the code does" was checked in the code first:
  - the kind is read from `frozen.cellTypes` (database_runs_repository.dart about line 1707);
  - `planSummary` and its due branch;
  - the `_held` memory of `StartedTimerAlerts`, with `_held.remove`/`clear` in cancel, showNow and cancelAll;
  - the teardown pattern of commit 538d0f6.
- **A test that fails on today's code:** none.

## Checks
- **`tools/check.sh` before any change** (on 356923f): `06:37 +7881 ~1: All tests passed!`, integration tests on Linux `02:51 +10: All tests passed!`, `PASS`, exit 0. No line "already been closed".
- **`tools/check.sh` on a6d88db, clean tree:** `06:34 +7936 ~1: All tests passed!`, `01:55 +10: All tests passed!`, `PASS`, exit 0. No line "already been closed".

## Worktree, branch and commits
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_94391b47-0ab-1`, branch `worktree-wf_94391b47-0ab-1`, started from 356923f. 356923f is an ancestor of HEAD.
- Commits:
  - 849d9a6 (b)
  - a3f148b (c)
  - ba5bb9d (d)
  - a50e2b5 (a)
  - 6a74b9c (f, X S1)
  - a6d88db (f, K4 S3)
- `git status --short`: empty.
- `git diff --stat 356923f HEAD -- lib assets android pubspec.yaml pubspec.lock docs/content`: **empty**.
- Files changed: integration_test/outcomes_test.dart, test/data/repositories/runs_repository_cell_kind_test.dart, test/l10n/corrected_translations_test.dart (new), test/platform/notifications/notification_groups_test.dart, test/platform/notifications/notifications_test.dart, test/startup/timer_alerts_wiring_test.dart, test/ui/run/run_warning_nearing_words_test.dart.

All faults below were planted in a copy in my scratch folder, never in the worktree. The copy is deleted.

## (a) The kind on the line of a run comes from the FROZEN cell types — done (a50e2b5)
- **The new test** is in `runs_repository_cell_kind_test.dart`.
  - A run is started under the invented files "F"/"trial". There, CT23 is left open (question cell-types.Q91) and CT21 is galvanic.
  - Then a later content is seeded through the real `seedShippedContent`. It decides CT23 (galvanic) and leaves CT21 open (cell-types.Q92).
  - A new `DatabaseRunsRepository` is built on that later content.
  - The test first asserts that the frozen file and today's file really differ. Then it checks that each line of age carries the frozen kind: position 1 galvanic, 2 solid state, 3 Undecided(Q91), 4 galvanic.
- **Fault: the kind read from today's shipped cell types file.** Only the new test fails: `Expected: Known<CellKind>[CellKind.galvanic] Actual: Undecided<CellKind>[cell-types.Q92]`, "position 1, cell-types.CT21".
- **Fault: the kind read from today's stored cell type row** (its technology). The new test fails, and so does the first test of the file: `Expected Undecided[cell-types.Q91] Actual Undecided[fault]`.

## (b) Only a final full stop is removed — done (849d9a6)
- `replaceAll('.', '')` is replaced by a helper, `_withoutFinalStop`, that removes only a full stop at the end.
- The helper has a test of its own on invented words: 'Fixture a.b words.' gives 'Fixture a.b words'. The old `replaceAll` fails that test.

## (c) Summaries of the notification groups — done (a3f148b)
- **S-3:** a pure case of `planSummary`. No child is shown; a child is due 1 s, 2 s, 29 s or 30 s after now, exact or not; the summary is already pending at that moment. The plan is `SummaryPlan.none`.
  - Fault F2 (the due branch schedules the right summary again) fails only this test: `Expected: SummaryPlan(cancel: false, show: false, schedule: null) Actual: ... schedule: GroupMoment(2030-01-01T12:00:01.000Z, exact: true)`.
- **S-4:** the contract tests "a summary is not cancelled while a child of its group is due" now run at 0 s, 2 s and 29 s after the moment, on the fake and on the simulated Android side. That is 36 tests in place of 12.
  - Fault "margin of 10 s": the 12 tests at 29 s fail, `Expected: empty Actual: [2106515377]`.
  - Fault "the moment itself is not due": the 12 tests at 0 s fail, with the same message.
  - The 2 s cases passed with both faults.

## (d) The memory of the timer alerts is forgotten — done (ba5bb9d)
- **The test double** `_KeepsTheEntry` keeps the phone's pending entry. Its cancel and its show either throw, or return without reaching the phone.
- **Six tests:** after a cancel of the slot, a show now, or a cancel of every alert, each done in both ways, the entry is still pending on the phone. The same alert asked again is then set again: `cancel`, then `scheduleExact`.
- **Fault 7** (the memory not forgotten) was planted three times: in `cancel`, in `showNow`, in `cancelAll`. Each time, exactly its two tests fail: `Expected: ['cancel 2000100003', 'scheduleExact 2000100003'] Actual: []`.
- **Two tests that record present behaviour**, each named "present behaviour, kept for a later round (decision D108 (c))":
  - **Review 2:** the join's lookup of the run takes longer than its limit. The wiring sets the alert again (`cancel`, then `scheduleExact`). The new alert opens `timer/` (no run), and the lookup is logged once (`runLookupFailed`).
  - **Review 4:** a join runs after the end has rung (the alert is in the shade, no longer pending). It still cancels the key, which takes the posted alert out of the shade. Then `scheduleExact` gives momentPassed, the outcome is notScheduled, and the shade is empty.

## (e) "This database has already been closed" — NOT FOUND, nothing changed
- **What I ran:**
  - the whole check twice (before and after my changes): 0 such lines each time;
  - `flutter test test/ui/units test/ui/cells` six times: 0 lines, 258 tests passed each time.
- **A probe in the copy.** I counted in `DriftLocalDatabase` the reads, the reads in one transaction (`_readConsistently`) and the writes still in flight when `close()` is called. The printed error comes from rolling back an abandoned transaction, so only a transaction or a write open at the close can cause it.
  - units+cells, three runs: 13 closes with plain reads in flight, never a transaction read nor a write.
  - all of test/ui (`04:57 +4073`): 47 such closes, again never a transaction read nor a write, and 0 lines.
- **What I checked in the files:** no test of test/ui/units or test/ui/cells opens a run screen with a real database. `unit_start_test` uses fakes; `cell_age_words_on_data_test` was already corrected by 538d0f6. So I found no test that closes its database while a transaction of a screen is running.
- A probe that slowed each transaction read broke the fake-async tests (pumpAndSettle timed out), so it proves nothing.

## (f) What the review of K12 left (D69 (d))
- **X S1 — done (6a74b9c).** `integration_test/outcomes_test.dart` now checks that the field of each value of one cell names the cell at the position the view gives it. The expected words come from the translation file: `worksheetFieldLabel(worksheetCellName(n))` for a worksheet cell, `runCellValue` for a value of a row.
  - The worksheet cell named after another position (`worksheetCellName(position % 3 + 1)` in worksheet_part.dart) now fails the completed run: `Expected: true Actual: <false>`, "the field of RunValueTarget[sidewinder.R11, sidewinder.C1, AboutCell[1]] names the cell at position 1".
  - The file before this commit passed with that fault; its record showed "Cell 2, column MV: 10.3 mV" for position 1.
- **K4 S3 — done as a test (a6d88db).** A new test, `test/l10n/corrected_translations_test.dart`: the four keys (`historyHashDiffers`, `runStartRefusedCells`, `refusalRunInProgress`, `unitInProgressNotice`), in each of the five languages, are not back to the wording that commits 908cac0, 8bc5104 and 8ebbc42 removed.
  - The old wordings are test fixtures copied from git. Today's drafts are not pinned.
  - The French of item 20 put back to "à sa date" fails: `Expected: not '... installée à sa date ...'`.
- **K1 S3 — reported, not built.** A removal date is still refused under any run in progress: `setCellRemovalDate` and `clearCellRemovalDate` call `_noRunInProgressOn` (drift_local_database.dart lines 605 and 2594), as D41 (a) says. Changing it needs lib/ or a decision.
- **K4 S4 — reported, not built.** In `lib/ui/run_closing/abort_dialog.dart`, line 289 gives a button `onPressed: _busy ? null : …`, so it is drawn in the disabled colours while a write runs, and line 279 does the same for the abort button. Changing it needs lib/.

## Existing test lines changed, each with its reason
- **`run_warning_nearing_words_test.dart` line 52:** `replaceAll('.', '')` became `_withoutFinalStop(...)`. This is letter (b).
- **`notifications_test.dart`, the two tests of the group "a summary is not cancelled while a child of its group is due":** they are wrapped in a loop over 0 s, 2 s and 29 s. `add(const Duration(seconds: 2))` became `add(after)`, and the titles name the offset. This is S-4. The 2 s case is unchanged, and no assertion changed.
- **`outcomes_test.dart`:**
  - `_typeNumber` gained `required int? position` and `inWorksheet`;
  - its three callers pass the position of the slot;
  - in the abort test, the tuple of the chosen value also carries `slot.position?.position`.

  This is X S1. No assertion was removed.

## Decisions taken
- (a) is built on invented files with a second content seeded through the real seeding, not on the shipped files.
- For S-4, the existing tests are run at three offsets rather than duplicated.
- (d) is proven with two kinds of double (one that fails, one that leaves the entry), so the memory is shown forgotten whatever the phone does.
- K4 S3 is built as a "not back to the old wording" test, so the drafts stay free for the content-drafter.

## What I did not do
- No file of lib/, no content sheet, no .arb file, no manifest.
- No device, no package, and no advisor call.
- K1 S3 and K4 S4 (they need lib/).
- The other "Should be corrected" points of the K12 review (1 to 4) were not in this brief.

## Questions for Arnaud
None.
