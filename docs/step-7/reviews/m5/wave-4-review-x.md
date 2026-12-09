# Review of task X, wave 4: integration_test/outcomes_test.dart

The file holds up. It is the only file changed, `tools/check.sh` exits 0 on it, and all 18 faults I planted were caught, apart from one that the unit tests catch. Nothing must be corrected before the merge.

**What I reviewed:**
- Commit 46ce887, branch worktree-wf_e00a8304-235-5, cut from 2758760.
- Read in my own checkout, detached at 46ce887: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_f13d01c8-e00-3`. `git rev-parse --show-toplevel` and `git rev-parse HEAD` both match.

## tools/check.sh
- Run in my checkout, on a clean tree. **Exit 0**, after 20 min 11 s.
- Last lines:
  ```
  OUTCOMES: run left in progress: none
  03:13 +10: .../integration_test/outcomes_test.dart: (tearDownAll)
  03:13 +10: All tests passed!
  PASS
  ```
- Unit tests: `11:16 +5243 ~1: All tests passed!`.
- The whole Linux integration step took 3:13, against the 900 s timeout. outcomes_test.dart took about 97 s of it (01:36 to 03:13).
- This file alone in my copy, run with the check's own command: exit 0 in 159 s, build included.
- `git status --short` was empty before and after.
- `python3 -I tools/gate.py`:
  - M5: 27 requirements, 3 not proven.
  - M6: 11 requirements, 1 not proven.
  - M7: 35 requirements, 11 not proven.
  - This matches the implementer's report. This file is now listed for CHK-16 and the other requirements its names quote.

What the file printed, on its own lines:
```
OUTCOMES: run 1 completed in two touches (the final confirmation listed 3 warning(s): [Cell 1/2/3: Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.]); the history of the unit lists it as "Completed"; its record shows the 11 values typed: [Cell 1, column MV: 10.3 mV, ..., Value: 98.7 %, Value: Invented diluent 19/41, Value: 6.5 kg, Value: 207 bar, Value: 193 bar, Cell 1, column Actual: 47.2 mV, ...]
OUTCOMES: run 2 aborted from the bar with a reason; ... "Aborted / Do not dive"; its record says "Reason given for the abort: Invented reason: the fixture loop leaks" and shows the value typed: [Value: 98.7 %]; no closing line
OUTCOMES: run 3 cancelled after one step; run 3 started after it from the home screen and cancelled; the history of the unit lists neither (2 run(s), as before: [2, 1])
OUTCOMES: run left in progress: none
```

## Lens 1: the items, one by one
1. **The application as it starts.** Corrected.
   - It starts with `startApplication`, real folders or temporary ones, and accepts the disclaimer.
   - The unit and its cells are made through the units repository: an INVENTED fixture name and galvanic cells installed today (D61 (a)).
   - I checked in lib/ every key the file uses. All exist: `unit:`, `unitStarts`, `startList:`, `startSystemDialog`, `startSystem:metric`, `runBox.`, every `closing*` key used, `pastChecklists`, `historyRow.`, `historyOutcome`, `historyList`, and the `record*` keys.
   - The runs repository is only read (startableLists, inProgress, run, summaries), for setup and for assertions. Nothing is written to it except through the screens.
2. **One run completed.** Corrected.
   - The values to type come from `blocksCompletion` in the view, after the mandatory steps are passed. Then `view.blockers` must be empty and `closingBlockersSentence` absent.
   - The two touches are made, the test name says "present behaviour, not decided (W8)", and TX4, TX5 and TX6 are read from app-texts.json.
   - The history row and the record are checked value by value against the INVENTED constants.
   - The warnings are printed, not asserted.
   - 46ce887 (the location label read through `rowText`) holds: the test passes, and fault O6 fails it.
3. **One run aborted with a reason.** Corrected: the abort goes from the bar (TX14), nothing is aborted before the second confirmation, there is no TX5 or TX6, and the history row and the record show TX7 and the reason.
4. **One run cancelled.** Corrected.
   - The run is cancelled; it is RunGone, the history and the summaries are unchanged, a new run starts from home and is cancelled too, and `inProgress()` is null.
5. **The requirements it proves.** Corrected.
   - The names quote lines 168, 171, 172, 173 and 178 word for word. I checked those line numbers with grep.
   - A Linux-only test checks that each quote is in REQUIREMENTS.md.
   - The identifiers match docs/step-7/requirements-reading.md.
   - Where a test proves only part of a sentence, its name says which part: CHK-23 "the part that the screens show", CHK-25 "after a step is answered".
6. **The phases.** Corrected.
   - With no phase, the tests use temporary folders and settings in memory, and check that Metric or Imperial is asked.
   - `OUTCOMES_PHASE=installed` uses the folders and settings of the installed application, and fails at once if a run is in progress.
   - The guard `Platform.isLinux` (8ef5f33) is right: a device has no copy of REQUIREMENTS.md. A device run is needed to prove it, so it is not run here.
7. **The waits.** Corrected.
   - There is no `pumpAndSettle`; the one match of the word is in a comment.
   - The waits are loops of real time (`_waitFor`, `_quiet`, `_readUntil`), and `_runScreenRead` is in the manner of `runScreenRead`.
   - The time is within the limit (see above).
8. **A defect of the application.** None. I reproduced the passing run and found no defect.

## Lens 2 and 3: faults planted in my copy, in lib/ only
Each fault was planted alone, the file was run alone, then the copy was restored; I checked that lib/ was identical to the checkout afterwards.

The six faults of the task's list, including five reruns of the implementer's faults:

| Fault | Planted as | Result |
|---|---|---|
| G1, completion in one touch (rerun of F1) | the confirmation completes when it opens | FAIL: "waited 60 s in vain for the final confirmation" |
| G2a, closing lines after an abort (rerun of F2a) | the abort goes to /run/completed | FAIL: "waited ... for the screen of the unit after the abort" |
| G2b, closing line on the record (my variant) | TX6 drawn on an aborted record | FAIL: `Expected: no matching candidates ... "Always know your PO2!"` |
| G3, cancelled run listed (rerun of F3) | cancel turned into abort | FAIL: `Expected RunGone, Actual RunOpened[... aborted` |
| G4a, typed value recorded otherwise (rerun of F4) | saveText stores upper case | FAIL: "waited ... sidewinder.V9" |
| G4b, typed value recorded otherwise (mine) | the read-only number shows 98.1 for 98.7 | FAIL: "the record draws ... as [Value: 98.7 %]; it draws [Value: 98.1 %]" |
| G5a, reason altered (mine) | the dialog cuts the last letter of the reason | FAIL on the reason |
| G5b, reason dropped (rerun of F5) | the repository drops the reason | FAIL: `Actual: <null>` |
| G6, run left in progress (mine) | the cancel confirmation does not cancel | FAIL: `Expected RunGone, Actual ... RunState.inProgress` |

My own faults, on the items it corrected:

| Fault | Result |
|---|---|
| O1, abort on opening the dialog | FAIL: `Expected inProgress, Actual aborted` |
| O2, cancel on opening the dialog | FAIL: `Expected RunOpened, Actual RunGone` |
| O3, the big button not TX4 | FAIL |
| O4, TX6 missing on the completed screen | FAIL |
| O5, the history word for a completed run wrong | FAIL: `'Completed'` vs `'In progress'` |
| O6, the record location wrong | FAIL |
| O7, the record not read-only | FAIL: `_recordTakesInput` |
| O9, the abort goes home | FAIL |
| O11, aborted runs left out of the history | FAIL: `Expected 'Aborted / Do not dive', Actual <null>` |
| O8, cells 1 and 2 swapped in the labels of the run screen and the record | **PASSES this file**. Three unit tests fail on it: test/ui/run/run_screen_test.dart ("drawn one per cell, in the order of the positions") and test/ui/run/run_semantics_test.dart. So the repository catches it. |

## Lens 4, 5 and 6
- **4, nothing else changed:** the diff 2758760..46ce887 is one file, integration_test/outcomes_test.dart, new, 1341 lines. There is no hunk outside the task, no .arb file, and nothing in lib/, test/ or tools/.
- **5, no assertion weakened:** no existing test was changed, removed or skipped, and no check of the repository was touched.
- **6, the seams:** none changed.

## Must be corrected before the merge
None.

## Should be corrected
1. **After the trip.** The record check compares each value against the label read from the field the test typed into. A consistent mislabelling of cells (fault O8) therefore passes this file. The unit tests do catch it. A later version could compare the cell number of the label with `slot.position`.
2. **The main session, in the brief of the device tester (the header could also say it after the trip).**
   - The installed phase must never be run on Arnaud's own phone. It installs a debug build with the same application id, keeps it (`--no-uninstall`), and writes a fixture unit and runs into that application's history.
   - If a run fails midway in that phase, the run stays in progress and blocks the next run. The phase says so ("cancel it first"), but nothing cancels it.
3. **Remark.** The header says that only the unit and the cells are made through repositories. It does not say that the runs repository is also read for assertions, which it is (it is never written).

## FOR THE DEVICE TESTER
- **No phase:** `flutter test integration_test/outcomes_test.dart -d <serial>`. It uses temporary folders, so nothing is left behind, and the REQUIREMENTS.md test is not registered on a device.
- **Installed:** `flutter test integration_test/outcomes_test.dart -d <serial> --dart-define=OUTCOMES_PHASE=installed --no-uninstall`. Then look at "Outcomes fixture unit", then "Past checklists": each run adds one completed and one aborted run.
- **Before the installed phase:** no run may be in progress on the device, and it must be a Genymotion device only.
- **What only a device shows:** the guard `Platform.isLinux`, the drags that reveal rows of the lazy lists on a small screen, and Metric or Imperial following the device's own settings.
- **Unit tests make a timeout less likely on the device:** the file took about 100 s on Linux, and its waits give up after 60 s each.

## FOR THE DOMAIN-CHECKER OF THE WHOLE RUN
- The file reads the domain texts (TX4 to TX7, TX14) from app-texts.json and types no limit.
- The values that stop a completion on the shipped Sidewinder list are V8, V9, V17, V18 and V19, plus worksheet columns C1 and C3 for each cell. This comes from the view, as printed above.
- The labels are "Value" for V8, V9 and V17 to V19, and "Cell n, column MV/Actual" for the worksheet.
- With galvanic cells and no manufacture date, the final confirmation shows three Info warnings, "Its manufacture date is missing". Whether that is right is for the domain-checker to judge.

## Not reviewed
- The device runs (not run: they need a device). The abort from the confirmation (`closingAbortOpen`) and the running-timer path of a completion are not in this file's list.

**Logs:** `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-x/` holds `check-tail.log`, `base.log`, one `<fault>.log` per fault, and `O8-unit.log`. The copy of the project is deleted.

## Questions for Arnaud
none

**Verdict: merge**
