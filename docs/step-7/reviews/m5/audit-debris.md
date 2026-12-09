AUDIT OF THE MERGED TREE: WHAT A CUT AGENT LEAVES BEHIND. Range 362aea4..e770c08.

Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_dd7b22ab-ce2-2. `git rev-parse --show-toplevel` gives that path, and `git rev-parse HEAD` gives e770c083e330cfc770dc1478320ed4ce52e02210. HEAD was already e770c08 on branch worktree-wf_dd7b22ab-ce2-2, so I did not run `git checkout --detach`, because my rules allow git only for reading. I used no advisor. Scratch: /tmp/claude-1000/s/999080772659/scratchpad/au-debris. I deleted my copy of the project; the folder now holds 1.1 MB of logs and scripts.

## tools/check.sh
- `bash tools/check.sh` exited 0.
- Last lines:
  - `12:20 +5390 ~1: All tests passed!`
  - `coverage: 17700 of 18243 lines = 97.02% (minimum 85%), 182 files under lib/, 8 excluded`
  - `test report: 210 suites, 1 skipped test(s), 1 allowed`
  - integration tests: `03:03 +10: All tests passed!`, `PASS`, `exit 0`
- `git status --short` was empty before and after the check.
- `python3 -I tools/gate.py`: M5 "27 requirements, 3 not proven", M6 "11, 1 not proven", M7 "35, 11 not proven". These are the same as the cut items listed in docs/HANDOFF.md.

## My lens, point by point

**(1) A planted fault in lib/** (67 files changed in the range).
- **Fault scripts.** I wrote tools/scan.py and tools/scan2.py. They parse every fault definition kept in the scratch folders of the agents (*.py with ast, *.json, and the old/new file pairs in trip-k4/f/). That is 1303 (old, new) pairs. For each pair they look for the faulty text in lib/, test/, integration_test/, tools/ and android/ of e770c08.
  - This covers every cut task: trip-g, trip-g2, trip-k1 (faults.json, c2/, cont/), trip-k2, trip-k3 (faults, faults2, faults3, gate_faults), trip-k4 (fault.py with f/*n and f/*o), trip-x/tools/fault.py. It also covers trip-a, trip-e, trip-h, trip-t and every rv-trip-* folder.
  - No faulty form is in the tree. Each hit was a false positive, read one by one:
    - `bool _onTop = true;` is the initial value of a field. The computed line is at run_screen.dart:367 and confirmation_screen.dart:141.
    - The ES translations of trip-s/add_texts.py and the M4 texts of m4w4-j/arb.py are texts, not faults.
    - The trip-a `if (!permitted)` block is present, re-indented, at lib/startup/timer_alerts_wiring.dart:320-323.
    - The trip-t `severalRoles` check is present in rewritten form at lib/rules/timer_model.dart:155-156.
- **Where the scripts write.** Every one of them plants in its own scratch `copy`, synced from the worktree towards the copy (rsync WT→copy, or cp WT→copy to restore). None writes back into a worktree.
  - trip-k4/arb.py does write the worktree's .arb files, but it is a tool for editing texts, not a fault.
  - rv-trip-h-record/mut.sh and rv-trip-l-closing/fault.sh take their sed expressions on the command line, so those faults are not saved (see "What I could not check").
- **Pattern search on the lines added to lib/ (22961 lines).**
  - No `if (false`, `false &&`, `|| true` and no constant condition.
  - Each of the 19 added bare `return;` lines is read in context: each follows its guard.
  - No commented-out code.
  - Every one-line replacement of an existing line (difflib ratio 0.8–1.0) was read. The `==`/`!=` swap in home_view_model.dart is only how the diff lines up; lines 30–31 are the same as at the base.
- **Wave 4.** I read the whole lib diff of c7c0502..e770c08 (930+/252−, 26 files) by hand. Nothing in it looks like a fault; each change matches the item its commit names.

**(2) Tests switched off or emptied.**
- There is one `skip:` in test/ and integration_test/: test/theme/theme_contrast_test.dart:303. tools/skipped-tests-allowed.txt did not change in the range, and the report says "1 skipped, 1 allowed".
- The range removes no `expect` line (`grep -cE "^-.*expect"` gives 0 on the test diff) and comments none out.
- Two tests were renamed, both still running: the route table "three"→"six route files", and the screens test "(home, settings, units)"→"(…, run)".
- One test title changed for a reason the commit states (c670846, LIN-11), and its body is unchanged.
- In home_screen_test.dart:440 the test now emits `DataArea.runContent` instead of `DataArea.runs`, because the home screen now reads the runs. The case of the runs moved to test/ui/home/home_run_test.dart.
- No test file has an empty body, and no file outside `*_test.dart` declares a test.
- **Count of tests.** I counted the static `test(`/`testWidgets(` declarations under test/ at each first-parent commit (tools/counts.py): 1713 at 362aea4, rising through 1767, 1868, 1952, 2008, 2053, 2104, 2170, 2196, 2228 and 2250 to 2283 at e770c08. The total never goes down, and no file ever loses a declaration.
- The runtime counts quoted are 5243 at 6957112 (HANDOFF), 5350 after K1–K3 (D69) and 5390 now, which I saw myself.

**(3) Debris.**
- No `print(`, `debugPrint(` or `developer.log(` in lib/.
- No TODO, FIXME, XXX or HACK in lib/, test/ or integration_test/. The hits of "temporary", "waiting for" and "wave 3" are all prose of their place.
- No conflict markers. No added .orig, .rej, .bak, zz_probe or *.log file.
- `git ls-files -ci --exclude-standard` is empty, and the generated l10n and drift files are not tracked.
- No debug flag: no `const bool` and no mutable static was added.
- No change under input_data/, docs/content/ or assets/.
- The manifest adds exactly one permission, SCHEDULE_EXACT_ALARM (commit 3cc9d9d, task A), with its reason. That matches D65 (p) and wave-2-report-a.md.
- MainActivity.kt adds only the screen_awake channel (keepOn and release, FLAG_KEEP_SCREEN_ON). Its channel name and method names match lib/platform/screen_awake/screen_awake.dart:37-44.

**(4) Edits left uncommitted and adopted.**
- **K4.** The first commit after 11:02 touching the three test files is 79ee8ff (15:32, item 11, +122 lines). The K4 report says it is the first implementer's uncommitted work. I planted the four faults of trip-k4/f into a copy of e770c08 and ran the tests (tools/plant.py):
  - F16 (home_screen.dart): exit 1. The home_run_test test "…default unit ONLY… (F16)" fails.
  - F10 (run_screen.dart): exit 1. The run_openings_test test "a touch for run B while run A is on top opens B" fails.
  - F12b (unit_screen.dart): exit 1. The unit_start_test test "…out of view before 'Show the cells'… (F12b)" fails.
  - F3 (home_screen.dart): exit 1. The home_run_test test "with two lists, a refusal is said under the list touched only (F3)" fails, and so does F12b.
  - Each file was put back as it was (checked).
- **X.** The first commit after 11:02 is 8ef5f33 (15:14, item 6), the Linux-only guard around the quote test, which the X report says was adopted. The quote test runs in tools/check.sh (it is in my log). I faulted `_chk10` in a copy ("done"→"finished") and ran `xvfb-run … flutter test integration_test/outcomes_test.dart -d linux`: exit 1, with `the sentences quoted by the names of the tests are in REQUIREMENTS.md, word for word [E]`. The next commit, 46ce887 (15:16, item 2), was read by the reviewer of X.

**(5) The check itself.**
- tools/gate.py, tools/coverage.py, tools/coverage-exclusions.txt, tools/test_report.py, analysis_options.yaml and test/data/immutability_test.dart did not change in the range.
- tools/check.sh (3cc9d9d): the permission count goes from 1 to 2, and the exact list pins RECEIVE_BOOT_COMPLETED then SCHEDULE_EXACT_ALARM, in order. Nothing else is loosened.
- test/data/repositories/wall.dart and screens_reach_the_repositories_test.dart add `DatabaseRunsRepository` to the walled implementations. This lets less through, not more.
- measurement_setting_readers_test.dart adds a comment only, and its list is back to folders.

## MUST BE CORRECTED BEFORE THE BUILD GOES ON HIS PHONE
None.

## Should be corrected
- After the trip, a comment of one test fixture: test/ui/run/run_fixtures.dart:684 says "(task R builds the real view; wave 3 joins them)". The join is done, so the words are stale; reword it in the past tense.
- Now, by the main session: the scratch keeps full project copies left by other agents, about 1.1 GB on a memory disk. They are rv-trip-k4/copy, trip-e/copy, rv-trip-e-start/copy, rv-trip-h-record/copy, trip-s/copy, rv-trip-s-a11y/copy, rv-trip-s-state/copy, trip-l/copy, rc-h/copy, rc-i/copy, trip-h/copy and trip-t/copy, all under /tmp/claude-1000/s/999080772659/scratchpad/. They are not mine, so I did not delete them.

## Checked and found right
- No fault form from any saved fault definition is in the tree.
- No constant condition, stray return or commented-out code was added to lib/.
- No skipped or emptied test. The one allowed skip is unchanged.
- The count of tests never drops between merges.
- No debug output, debris words, conflict markers, stray files or tracked generated files.
- Manifest, MainActivity, tools/check.sh and the walls change only as the reports say.
- The four adopted K4 tests and the adopted X guard can each fail.
- The hand-read of the whole wave-4 lib diff found nothing that looks like a fault.

## What I could not check
- Faults planted by hand without a saved definition. These include the sed expressions of rv-trip-h-record/mut.sh and rv-trip-l-closing/fault.sh, which take them on the command line. Both scripts work in their own copies and restore from the worktree. For new code, only pattern search and the hand-read of wave 4 cover this.
- A changed comparison (`<` for `<=`) inside the ~22k new lines of waves 2–3 that matches no saved fault. I read only the replaced lines and the wave-4 diff in full.
- The runtime test count at each merge of waves 2 and 3: I compared static declarations, not runs.
- Everything that needs a device. This includes the `Platform.isLinux` guard on a phone (outcomes_test.dart with no phase on a device) and the device phases of timer_background_test and outcomes_test; the device-tester has to run them.

## Questions for Arnaud
None.

clean
