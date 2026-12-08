
# Task X, wave 4 of the trip build: the integration test of the outcomes (report of the continuation)

A first implementer was cut by the usage limit. I continued its work in its worktree and I answer for all of it.

## tools/check.sh
I ran it on the last commit, 46ce887, with a clean tree. It exited 0 after 1031 s. These are the last lines, from scratch `check1.log`:
```
02:57 +10: .../integration_test/outcomes_test.dart: (tearDownAll)
02:57 +10: All tests passed!
PASS
EXIT 0 secs=1031
```
- **Unit tests:** `09:25 +5243 ~1: All tests passed!`
- **Integration tests on Linux:** `flutter test integration_test -d linux`, run by check.sh. All 10 passed in 2:57, well under the 900 s timeout. `outcomes_test.dart` took about 80 s of that (it loaded at 01:37 and ended at 02:57).
- **This file alone:** run with the check's own command, it exited 0 in 122 s. Its log is `it4.log`.
- **First check, before any change (`check0.log`, first implementer, 2758760):** it exited 1 on two tests of `test/history/no_change_test.dart`, both with `TimeoutException after 0:03:00`. Nobody changed that file since. They pass in the run above, so they are probably timing under the load of five parallel worktrees. That is not shown.
- **Branch as I found it (b):** I did not run check.sh on 025a0f8 plus the uncommitted edit as it stood. My first full check is the one above, on my last commit.

## Gate lines (`python3 -I tools/gate.py`)
- **M5:** 27 requirements, 3 not proven: FIELD-16, CELL-05c, CHK-32.
- **M6:** 11 requirements, 1 not proven: FIELD-43.
- **M7:** 35 requirements, 11 not proven: FIELD-21, FIELD-51, FIELD-52, FIELD-53, FIELD-54, CHK-28, CHK-29, CHK-30, CHK-47, PRE-22b, PRE-23.
- **What this file adds:** it is now listed for CHK-36, CHK-39 and CHK-16. None of the requirements still not proven is in this task's list.

## Worktree, branch, commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e00a8304-235-5
- **Branch:** worktree-wf_e00a8304-235-5, cut from 2758760. 2758760 is an ancestor of HEAD.
- **Commits:**
  - `025a0f8`: the first implementer, items 1 to 7. It creates `integration_test/outcomes_test.dart`.
  - `8ef5f33`: mine, item 6. This is the edit the first implementer left uncommitted, finished and committed (described under item 6).
  - `46ce887`: mine, item 2. The label of the location field is now read from the view.
- **git status --short:** empty.
- The other `git merge-base --is-ancestor main HEAD` exits 1 because `main` has moved since 2758760 by three handoff commits (3584f6b, 71d64b3, 5690012). That is expected.

## A SEAM THAT YOU CHANGED
None. The only file touched is `integration_test/outcomes_test.dart`. Nothing in lib/, test/, tools/ or the .arb files changed.

## Defect of the application (item 8)
None found. Each outcome is reached through the screens, each value is recorded as typed, and no run is left in progress.

## The items
How the faults were planted: the first implementer planted each fault in a copy at `trip-x/copy`, with `trip-x/tools/fault.py`, one fault at a time, in lib/ of the copy only. I took the results from its logs in the scratch folder and did not plant them again. The logs are dated after 025a0f8, and my two later commits do not change how a fault is caught. I then deleted the copy (662 MB).

1. **The application as it starts — corrected (025a0f8).**
   - It uses `startApplication` with the real start-up, the real runs repository and the shipped Sidewinder list, and accepts the disclaimer.
   - The test fixture unit "Outcomes fixture unit" (INVENTED) and one galvanic cell per position, installed today (D61 (a)), are made through the units repository.
   - Everything else goes through the screens, by keys I checked in lib/: `unit:<id>`, `unitStarts`/`startList:<definitionId>`, `startSystemDialog`/`startSystem:metric`, `runBox.<step>`, `closingComplete`, `closingCompleteConfirm`, `closingMenu`/`closingMenuAbort`/`closingMenuCancel`, `closingAbortReason`/`closingAbortConfirm`, `closingCancelConfirm`, `closingDone`, `pastChecklists`, `historyRow.<id>`/`historyOutcome`, `recordOutcome`/`recordAbortReason`/`recordLocation`/`recordRow.<step>`.
   - No key was missing. The keys of the "back" buttons and of the running-timer dialog exist but no outcome needs them.
   - The test that fails without it is the whole file: none of the three outcomes is reached without these screens.

2. **One run completed — corrected (025a0f8, then 46ce887).**
   - Every mandatory step is passed on its box, and every slot whose `blocksCompletion` is set in the view is typed. The readings are INVENTED constants keyed by value identifier (V8, V9, V17, V18, V19, and worksheet columns C1 and C3 for cells 1 to 3). After this, `view.blockers` is empty.
   - The two touches: TX4 on the big button, then the run is still in progress; TX4 on the confirmation, then completed. The test name says "present behaviour, not decided (W8)".
   - TX5 and TX6 are read from `assets/checklists/app-texts.json`, never typed.
   - The history lists the run as "Completed". Its record has no input field, and each of the 11 values typed is read back from the screen and compared with the invented constants.
   - The warnings of the confirmation are printed, not asserted. They were: 3 Info warnings, "Its manufacture date is missing" for cells 1 to 3.
   - **46ce887:** the test used to find the location field by typing the sheet text `'Dive Location:'`. It now reads that label with `rowText` from the view's `HeaderField.location` row (the rule that a row text is read from the view, never typed again). After it, the file alone passed (it4.log).
   - **Fault F1, a completion in one touch** (the confirmation completes on open): `Expected: RunState:<RunState.inProgress> Actual: RunState:<RunState.completed>`.
   - **Fault F4, the text saved otherwise** (`saveText(... text.toUpperCase())`): `OUTCOMES: waited 60 s in vain for RunValueTarget[sidewinder.R14, sidewinder.V9, AboutNothing[]]`, saved as typed.
   - **Fault F4b, a number saved otherwise:** `waited 60 s in vain for RunValueTarget[sidewinder.R11, sidewinder.C1, AboutCell[1]] saved`.
   - After F4 and F4b, the run left in progress also made the next two tests fail with "a checklist is already in progress".

3. **One run aborted with a reason — corrected (025a0f8).**
   - The run starts again on the same unit, with two mandatory steps passed and one invented number typed.
   - The abort goes from the bar: the menu item carries TX14. Nothing is aborted before the second confirmation. The reason is INVENTED: "Invented reason: the fixture loop leaks". After the confirmation, the screen of the unit shows, without TX5 or TX6.
   - The repository holds the run as aborted with its reason. The history row shows TX7, and the record shows TX7, `historyAbortReason(reason)`, the value typed, and no closing line.
   - **Fault F2a, the closing lines after an abort** (the abort goes to the completed screen): `OUTCOMES: waited 60 s in vain for the screen of the unit after the abort`.
   - **Fault F2b, the closing line drawn on an aborted record:** `Expected: no matching candidates Actual: Found 1 widget with text "Always perform a bubble check."`.
   - **Fault F5, the reason dropped:** `Expected: 'Invented reason: the fixture loop leaks' Actual: <null>`.
   - **Fault F5b, the reason not shown on the record:** `Expected: 'Reason given for the abort: Invented reason: ...' Actual: 'No reason was given for the abort.'`.

4. **One run cancelled — corrected (025a0f8).**
   - The run starts again and one step is answered. The cancel goes from the menu: the run is still open before the confirmation, and after it the home screen shows and `runs.run(id)` is `RunGone`.
   - A new run then starts from the home screen. It got identifier 3 again, as D65 (d) says. It is cancelled too.
   - The history lists the same runs as before, `[2, 1]`, and the repository summaries are unchanged. `inProgress()` returns null.
   - **Fault F3, a cancelled run listed** (cancel turned into abort): `Expected: RunGone:<RunGone[]> Actual: RunOpened:<RunOpened[RunView[RunHead[3, 1, Outcomes fixture unit, RunState.aborted, ...`.

5. **The requirements it proves — corrected (025a0f8).**
   - Each test name quotes the sentences of lines 168, 171, 172, 173 and 178 word for word, with CHK-10, CHK-11, CHK-16, CHK-12, CHK-33, CHK-34, CHK-35, CHK-36, CHK-39, CHK-22, CHK-23, CHK-24 and CHK-25. Each name says which part it proves.
   - A test on the Linux target checks that every quoted sentence is in REQUIREMENTS.md. It passes.

6. **The phases — corrected (025a0f8, then 8ef5f33).**
   - With no phase, the test uses temporary folders and settings in memory, so Metric or Imperial is asked at the first start and the test checks that it is.
   - `OUTCOMES_PHASE=installed` (a device only) uses the folders and settings of the installed app, so the device tester can look at the history on the phone afterwards. It fails at once if a run is already in progress.
   - The header gives the commands, and each phase prints one "OUTCOMES:" line per outcome, then `OUTCOMES: run left in progress: none`.
   - **8ef5f33:** the check of REQUIREMENTS.md now runs only when `Platform.isLinux`, because a device has no copy of the repository and a device run with no phase would have failed on `File('REQUIREMENTS.md')`. The header says so. This is the edit the first implementer left uncommitted; it was complete, and I took it.
   - The fault this guards against is a device run, which only a device shows. I did not plant it.

7. **The waits — corrected (025a0f8).**
   - There is no bare `pumpAndSettle`. The test uses real-time loops: `_waitFor`, `_quiet` (no frame scheduled and no spinner), and `_readUntil` (the repository until a condition holds). `_runScreenRead` is the condition of `runScreenRead`, in the manner of `settleOnData`. `_stop` pumps real time before closing the database.
   - No "This database has already been closed" was printed.
   - The file runs in about 80 s inside check.sh and 122 s alone.
   - The first implementer's it1.log shows an earlier version timing out in tearDownAll at 14:36; it2, it3, it4 and check1 pass.

8. **A defect of the application — no defect found** (see above).

## Existing tests corrected
None.

## Texts
None added or corrected. This task owns no keys.

## FOR THE DEVICE TESTER
- **With no phase:** `flutter test integration_test/outcomes_test.dart -d <serial>`. It leaves nothing on the device, and the REQUIREMENTS.md test is skipped there.
- **Installed:** `flutter test integration_test/outcomes_test.dart -d <serial> --dart-define=OUTCOMES_PHASE=installed --no-uninstall`. Then open "Outcomes fixture unit", then "Past checklists": there is one completed and one aborted run per device run.
- **Before the installed phase:** no run may be in progress on the phone.
- **What only a device shows:** the lazy lists are dragged to reveal rows on a small screen, the soft keyboard is closed with `receiveAction(done)`, and the phone's own settings are used (when Metric or Imperial is already chosen it is not asked again, and the test does not require it in that phase).

## FOR THE DOMAIN-CHECKER OF THE WHOLE RUN
Nothing changed in what a diver reads or what a run records. On the shipped list, the values that stop a completion are V8, V9, V17, V18 and V19, plus worksheet columns C1 and C3 for each cell. With galvanic cells and no manufacture date, the confirmation shows three Info warnings, "Its manufacture date is missing".

## FOR THE CONTENT-DRAFTER (after the trip)
No keys.

## Decisions taken
- I took the first implementer's uncommitted Linux-only guard (8ef5f33) rather than undoing it.
- The location label is read from the view with `rowText` (46ce887).
- I deleted the scratch copy of the project, because it might hold a half-made fault.
- On the device phase the Metric/Imperial question is not required, since it follows the phone's settings.

## Changes I need in files that are not mine
None.

## What I did not do
- I did not plant the faults again; their results come from the first implementer's logs.
- I started no device.
- The running-timer path of a completion (D66 (a)) and the abort from the confirmation (`closingAbortOpen`, TX7) are not in this file's list and are not tested here.

## Questions for Arnaud
none

Scratch folder: /tmp/claude-1000/s/999080772659/scratchpad/trip-x. It holds the logs check0, check1, it1 to it4 and F*.log, and tools/fault.py; the copy of the project is deleted.
