AUDIT: the parts of the merged tree that no reviewer read (362aea4..e770c08)

The tree is clean. Nothing must change before the build goes on his phone. I found five small points to correct after the trip, four of them in code comments, test names or a dead test branch.

Checkout: my own worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd7b22ab-ce2-1, detached. `git rev-parse --show-toplevel` gives that path; `git rev-parse HEAD` gives e770c083e330cfc770dc1478320ed4ce52e02210.

## tools/check.sh
- `git status --short` was empty before the run and empty after it.
- Exit 0. Last lines:
  - Unit and widget tests: "12:21 +5390 ~1: All tests passed!", then "test report: 210 suites, 1 skipped test(s), 1 allowed". The one skip is the allowed one, in test/theme/theme_contrast_test.dart; tools/skipped-tests-allowed.txt was not changed in the range.
  - Integration tests on Linux: "03:03 +10: All tests passed!", which includes the four tests of outcomes_test.dart.
  - Then "PASS" and "exit 0".

## My lens, point by point

### (1) The merges
I merged the two parents of each of the 19 merge commits again, with `git merge-tree --write-tree`, in a shared bare clone in my scratch folder (since deleted). I then compared that tree with the tree of the merge.
- **14 merges give the same tree:** 6e41a33, 0ce5664, 5d226d8, 0237c81, 0bc2603, d5ee00f, 2737bcb, 90c618c, 6d72d92, 6a0634e, 643fb06, e28370b, 9632c1c, dbbaf1b, b062d9e. Nothing was changed by hand in them.
- **5fe164a** (conflict in test/ui/screens_test.dart): resolved as the union of both sides. Both imports, both `...runCases` and `...runPartsCases`, both `isNotEmpty` lines.
- **6957112** (conflicts in lib/navigation/app_navigation.dart, test/navigation/app_navigation_test.dart and test/ui/screens_test.dart): resolved as the union of both sides.
  - HistoryRoutes and RunClosingRoutes are both in the table.
  - `_takes` holds all 17 route names.
  - The test title now says "six route files", and there are exactly six: home, settings, units, run, history, run_closing.
  - The test asserts that the table equals the union of the files and the keys of `_takes`.
- **9215330** (merge of E): the only lines that are on neither side are the two history tests, described under (2).
- **f6c707e** (merge of X): integration_test/outcomes_test.dart, lines 1053-1075, were edited at the merge. The test now reads the location in the header row of the location (decision D69 (a)). The fault I planted shows it can fail, under (2).
- **The five .arb files:**
  - Each has 593 keys and 593 anchors.
  - No key is written twice at the top level: each file has 1187 top-level lines, which is 2×593 plus `@@locale`.
  - The five files hold the same set of keys. No anchor lacks its key and no key lacks its anchor.
  - Every one of the 631 top-level entries at 362aea4 is still there in all five files.
  - Every key is used by the code in lib/.
  - `flutter gen-l10n` passed inside the check.

### (2) The commits of the main session
- **7ea7905:** two doc comments in run_view.dart and one in run_row_parts.dart (decision D64 (b)). The line of the contract test in test/data/repositories/run_seams_contracts_test.dart was changed to the same words as the comment of run_view.dart. Nothing else changed and nothing got weaker.
- **bb5b4a4:** RunCaseData no longer declares its own `runs_` field. It passes the fake to `FixedApplicationData(runs:)`, whose `runs()` returns it (test/support/app_fixtures.dart:122-181). The fixtures give the same data as before.
- **The two history tests changed in 9215330** (test/history/history_list_test.dart:354, test/history/record_test.dart:536): `holdReads` is now set after `startApp`. I planted six faults in a copy, one at a time, and each made its test fail (exit 1):
  - the loading text swapped for another (H1, R1);
  - the read-failure text swapped for another (H2, R2);
  - "Try again" made to do nothing (H3, R3).
  Both tests passed on the unchanged copy first.
- **The edit made in the merge f6c707e:** I planted a fault that makes the record head always show `recordLocation`. The Linux run of outcomes_test.dart "CHK-10" failed at line 1067, "Expected: no matching candidates / Actual: Found 1 widget with key recordLocation". The edit can fail.

### (3) Where one agent took over from another
I listed the commits and their hours for each merged branch (G, the round of E, C, H, K1 to K4, X), and read each pair of commits on either side of a hand-over:
- G: a6c50ff, then be364fe and b4e19c7.
- K3: 37d4da4, then 38e9ebd. It adds a test on a real database to c152bba and duplicates nothing.
- K4: e4bd302, then 79ee8ff and b7b6c3b. The choice of Metric or Imperial is now only in lib/ui/settings/start_system_choice.dart, and the screen of a unit uses it through the start rows of the home screen.
- X: 025a0f8, then 8ef5f33. The guard `Platform.isLinux` is right.
- K1 and K2: the continuations made no commit.
I found no edit left half done and no test written for a behaviour that a later commit changed. Nothing is left of the removed RunsData, run_access, runsSourceOf or RunsNotReachable. `RunRoutes.openRun` keeps one screen per run, with the asked row carried by the second opening. Part 1 of the round of E and item 2 of K2 fit together there, without two ways of doing it.

The one thing done twice is a leftover of the parallel tasks E and H (Should 1).

### (4) The whole tree
- All 176 non-review files of `git diff --stat 362aea4 e770c08` belong to a task, to the main session (tools/workflows/*.js, docs) or to the reports. I found no stray probe, log or copy.
- Every file of lib/ is imported by another file of lib/, except lib/main.dart.
- Every *_test.dart file has a `main()` with tests.
- Every helper file under test/ that is not a test is imported somewhere, and none holds a `main()`.
- The changes to shared fixtures only add things: test/support/app_fixtures.dart gets an empty FakeRunsRepository by default; home_fixtures.dart and reminders/support.dart get new members.

## MUST BE CORRECTED BEFORE THE BUILD GOES ON HIS PHONE
None.

## Should be corrected (after the trip)
1. **The route of the history is written twice.** The leftover of E running in parallel with H:
   - lib/navigation/run_openings.dart:34-45 (`EntryRoutes`) declares its own `unitHistory = '/unit/history'` and `openUnitHistory`. Its comment still says "Until it is there, the navigator gives the home screen in its place". It is there.
   - The screen of a unit uses that one (lib/ui/units/unit_screen.dart:623).
   - `HistoryRoutes.openHistory` (lib/navigation/routes/history_routes.dart:36) is used by no code in lib/, only by test/history/history_fixtures.dart:390. So the widget tests of the history open it by another way than the application does.
   - It is guarded today: I renamed the route of EntryRoutes in a copy, and test/ui/units/unit_start_test.dart ("the row "Past checklists" opens the history of THIS unit") failed.
   - Correction: delete `EntryRoutes`, call `HistoryRoutes.openHistory` from unit_screen.dart, and use `HistoryRoutes.unitHistory` in unit_start_test.dart:297.
2. **A branch of the merge edit of f6c707e can never run.** In outcomes_test.dart:1056-1065, the case "no location row" cannot happen: the same test types the location with `opened.rows.firstWhere((r) => r.field == HeaderField.location)` (line 937), which throws when the list has no such row. Keep only the assertion on the header row.
3. **Comments that the merges left stale:**
   - lib/navigation/app_navigation.dart:35-36 names three route files with the old task letters; there are six.
   - The title in test/ui/screens_test.dart:228 lists "(home, settings, units, run)" and leaves out history and closing.
4. **Two `isNotEmpty` checks are missing:** test/ui/screens_test.dart:219-224 has none for `historyCases` and `runClosingCases`. Not a hole today: the test of the route table fails if a screen has no case.
5. **The test files' formatting:** none. The format step passed.

## Checked and found right
- The 19 merges: 14 unchanged by hand, 3 resolved as the union of both sides, 2 edited and the edits can fail.
- The .arb files: counts, the same keys in the five files, no duplicate, no lost key, no anchor without its key, no unused key.
- The route table, its test and its title.
- The two main-session commits 7ea7905 and bb5b4a4.
- The two history tests changed in the merge of E: 6 of 6 planted faults were caught.
- The merge edit of X: the planted fault was caught.
- The hand-overs of G, K3, K4 and X.
- No file of lib/ is unimported. No test file is never run. No stray file.
- No public declaration of the 41 new lib files is left unused, except `HistoryRoutes.openHistory` (Should 1) and `ScreenAwake.isOn`, which the tests read and is reasonable.

## What I could not check
- No device run. The device phases are for the device-tester; decision D69 (c) already says that the installed phase of outcomes_test.dart must never be run on Arnaud's phone.
- I did not plant faults against the code that the reviewers of each branch already covered: rules, repository, timers. That is not my lens.
- The search for unused members was done with a regular expression over the source, not with the analyzer. A member declared in an unusual form could have been missed.
- I read the hand-overs at their edges, not every line of every commit of wave 4.

## Questions for Arnaud
None.

clean

The scratch folder is /tmp/claude-1000/s/999080772659/scratchpad/au-unreviewed. I deleted the copy, the clone and the large logs; 552K of scripts and small logs remain.
