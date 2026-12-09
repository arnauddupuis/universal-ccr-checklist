## Review of K4, wave 4 of the trip build (the closing screens, the entry points and the history)

**What I reviewed:** commit 913b4e4 on branch worktree-wf_e00a8304-235-4, cut from main at 2758760. I read the whole diff of 29 files.

**The checkout is not the one the brief asked for.** I did not run `git checkout --detach` in my worktree, because my rules forbid any git command that writes. I used a shared clone in my scratch folder instead: /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k4/copy, with `rev-parse` at 913b4e4659ef40f3ecce9a8fe29d87023805e4db. My worktree is untouched and clean. In the copy, I deleted `build/` and `.dart_tool/` at the end.

### tools/check.sh (in the copy)
- **Result:** exit 0. Its last lines: `07:07 +5283 ~1: All tests passed!`, then the Linux integration tests `01:30 +6: All tests passed!`, `PASS`, `EXIT 0`.
- **`git status --short`:** empty before and empty after.
- **"This database has already been closed":** printed 3 times, as the implementer says.
- **`python3 -I tools/gate.py`:**
  - M5: "27 requirements, 3 not proven"
  - M6: "11 requirements, 1 not proven"
  - M7: "35 requirements, 11 not proven"
  - These are the same numbers as the report, and none of the requirements not proven is one that K4's items prove.

### Lens 1: the items one by one
All 22 items are marked corrected in the report. The code matches each item or the decision it cites.

1. **Corrected.** `_changed` clears `_refused` and `_notJudged` when a new `ScreenReady` arrives (lib/ui/run_closing/confirmation_screen.dart, about line 123). The implementer's fault fails in `confirmation_test`, and so does mine (only `_notJudged` kept).
2. **Corrected.**
   - `takenOff = !mounted || !(route?.isActive ?? false)`, then `showCompleted` through the navigator (about line 204). This follows D67 (d).
   - The fault "onTop only" fails.
   - The part `!route.isActive` alone is not proven by any test (see Remarks).
3. **Corrected.** A new heading, `closingNotJudgedHeading`, comes after the recorded warnings, and the not-judged boxes are neutral. The test checks the order and the style.
4. **Corrected.**
   - `forgetOn` is {runs, cells, units} in both view models, and `UnitRunsViewModel.areas` gains cells.
   - My probe on a real database (Sidewinder, a missing cell, then `addCell`) passes: the refusal goes and the next start opens the run screen. With the fault planted, the probe fails.
5. **Corrected.**
   - `startMoment(now(), day.today)` reads the clock once (lib/ui/home/home_view_model.dart, about line 248). The date stays the date of `AppDay`, except within `AppDay.afterMidnight` (1 s) after midnight.
   - The fault with two readings fails ("readings == 1"), and so does the fault "date always from `AppDay`".
6. **Corrected.** The French `historyOutcomeAborted` is now "Abandonnée / Ne pas plonger". Both descriptions say the word waits for Arnaud. A test checks that the two keys are equal in the five languages.
7. **Corrected.** `on Object catch` logs and returns `true`. Both faults fail: the implementer's `ArgumentError` and mine, `return false`.
8. **Corrected:** three new tests (G2, R12, R11), in confirmation_test and complete_button_test.
9. **Corrected.** outcomes_test compares the (row, warning) pairs, and each box against its warning. I did not plant a fault for this item; the implementer's log reports one.
10. **Corrected:** D3, D20b, D10, D15, D8 and D12 in closing_design_test; D25 and D14 in confirmation_test. I did not plant faults here; the implementer's logs report one for each.
11. **Corrected:** F16, F10, F3 in home_run_test and run_openings_test, and F12b in unit_start_test. I read them; I did not plant faults.
12. **Corrected:** the case of the unit no longer read, in history_list_test.
13. **Corrected.** lib/ui/settings/start_system_choice.dart holds the choice; the home files no longer name the setting; the readers test is back to folders and keeps its "the check can fail" assertion.
14. **Corrected.** The TX17 quote keeps the clause of Q23 and is compared whole with the "Shown" line of its own section of the sheet.
15. **Corrected.** The label is read, and the test reads it. My fault `textField: false` survives, because the `TextField` itself gives that flag. The name, which is what the item asked for, is proven by the implementer's fault.
16. **Corrected.** Each blocker has a hint and the test checks the reading order and 64 dp. D1 (`MergeSemantics`) is not tested by widget type; the implementer's reason is plausible.
17. **Corrected.** A busy button keeps its normal colours with a handler that does nothing. The fault "disabled colours" fails in 4 themes, and so does my fault "the busy button calls its action".
18. **Corrected.** `RecordHead.inRows` defaults to empty. My faults (the location forced into the head; the date dropped on a record that cannot be read) both fail.
19. **Corrected** in the five languages (but see "Should" 3).
20. **Corrected** in the five languages (but see "Should" 3).
21. **Corrected:** the English is word for word, and the German says "verworfen" for cancelled (but see "Should" 3).
22. **Corrected:** "bereits beendet", with a test.

### Lens 2: my probes of the first group
- **(a)** Holds: the test of item 1 checks that TX4 is back and that the blockers are the view's.
- **(b)** Holds: the test of item 2, with the write held, `openRun`, then the write let go: TX5 and TX6 are shown and no run screen is left under them.
- **(c)** Holds: the test of item 3.
- **(d)** Holds on a REAL database (my probe, described under item 4).
- **(e)** Holds: the test of item 5.
- **(f)** Holds: the test of item 6.
- **(g)** Holds: the test of item 7.

### Lens 3: faults
- **5 of the implementer's faults rerun, each fails as reported:** the refusal kept; "onTop only"; `forgetOn` with runs only; the French "Interrompue"; `on ArgumentError`. I also reran two more of its faults: the busy button disabled, and the hint removed.
- **My own faults that fail a test:**
  - `_notJudged` kept after a new read
  - `takenOff = true`: fails the D14 test
  - the units section without cells
  - home forgets on runs only
  - the date always from `AppDay`
  - two readings of the clock
  - the catch returns `false`
  - the busy button calls its action
  - the location forced into the head
  - the date dropped from the head of an unreadable record
- **My faults that SURVIVE:**
  - `takenOff = !mounted` alone
  - "None" not shown under the recorded warnings when only not-judged entries exist (`placed.isEmpty` in place of `recorded.isEmpty`)
  - the guard at noon of `startMoment` taken out
  - `textField: false` on the reason field
  - the French of item 20 put back to "à sa date"
  - the German of item 19 put back to its old cause
  - the French of item 21 without "abandonnée"

### Lens 4: nothing else changed
- Every file changed is in K4's list. None of K1's or K2's files is touched, nor lib/data, lib/ui/run, lib/startup, lib/app.dart, run_routes or integration_test.
- **The .arb files:** only these keys change: `closingNotJudgedHeading` and `closingBlockerHint` (new), `closingAlreadyClosed` (German only), `historyOutcomeAborted` (French only), `historyHashDiffers`, `runStartRefusedCells`, `unitInProgressNotice`, `refusalRunInProgress`. Each change is in all five files where the item asks for it. Descriptions are kept and extended. The anchor sits after `closingDone`.
- **One hunk that no item names:** the teardown of outcomes_test (`_settle` before closing the database). It is test-only and harmless.
- **`_placedBoxes`** is a small extraction that item 3 needs.

### Lens 5: no assertion weakened
- **The one expectation removed:** in closing_texts_test, `shown.substring(7, 60)`, replaced by a stronger whole comparison.
- **record_test:** the expected head lines become conditional on the header rows (item 18). The new test proves each field is shown once, in its row.
- **Other existing tests changed:** home_run_test (a type), the readers test (back to folders, as named), outcomes_test (the helper now builds pairs). No skips. The wall, the check of the setting and the gate lines are not loosened.

### Lens 6: the seams
- No seam file is changed.
- `RecordHead.inRows` is an addition with a default.
- `ClosingButton` keeps its constructor. It is also drawn, busy, by `CompleteButton`, which K2's run screen uses: the busy look changes there too.
- `startList(chooseSystem:)` changes its type; all its callers are K4's.

### Must be corrected before the merge
**A collision with X (integration_test/outcomes_test.dart on branch worktree-wf_e00a8304-235-5, line 1054).** X's test reads `find.byKey(const Key('recordLocation'))` on the record of a completed Sidewinder run. Item 18 removes that line from the head when a header row shows the location, and the shipped Sidewinder has one (row sidewinder.R3, `field: location`). Merged together, K4 and X will make the integration step of tools/check.sh fail.
- **This is not a defect of K4.** The main session corrects it at the trial merge: X reads the location from the header row (`recordRow.sidewinder.R3`) instead.
- **The .arb files of K2 and K3 also change**, so expect conflicts in them at the merge.

### Should be corrected
1. **After the trip:** a test of "None" under "Warnings that will be recorded" when only not-judged entries exist (my surviving fault M3).
2. **After the trip:** a test of the branch `!route.isActive` of item 2, or drop it.
3. **After the trip, for the content-drafter:** the translations of items 19, 20 and 21 have no test beyond "not empty / holds its placeholders", so old wording put back in French or German passes.
4. **After the trip:** TX7 and TX19 stay in the disabled colours, below 7:1, while a write runs. Item 17 named only the busy button.

### Remarks
- **Item 5:** the date still comes from `AppDay` outside the margin of 1 s. It relies on `AppDay` turning on time; `AppDay` checks the day again on return to the foreground. The guard at noon is not tested.
- **Wording:** the new French hint says "checklist", where the French file says "check-list" and "liste de contrôle". The Polish `refusalRunInProgress` also changed "zakończ" to "ukończ". These are drafts, for the content-drafter.

### FOR THE DEVICE TESTER
- Complete a checklist and touch the timer alert while "Saving…" shows: the screen with the two closing lines must come, and Back must not return to the run.
- With a refusal for a missing cell shown on the screen of a unit, enter the cell: the refusal must go, and Start must work.
- With TalkBack: the reason field of the abort is read "Reason (optional)", and each blocker is read as one button with "Opens this step in the checklist".
- Look at "Saving…" in a high-contrast theme.
- On a record, the diver, the date, the location and the buddy are now only in the header rows.

### FOR THE DOMAIN-CHECKER OF THE WHOLE RUN
- On the final confirmation, the not-judged entries are under "Not judged, not recorded", after the recorded warnings.
- If a run has only not-judged entries, check that "None" shows under "Warnings that will be recorded": no test holds it.
- The date and the time of a start come from one reading of the clock; no write of the layer changed.
- The texts of items 19 to 22 are drafts.

### What I did not review
- I did not plant faults for items 8 to 11; I read their tests only, and relied on the implementer's logs.
- I did not check the translations against any source; they are drafts.
- No device.

### Questions for Arnaud
none

**Verdict: merge.** At the merge, adapt X's integration test (line 1054, `recordLocation`) to item 18.
