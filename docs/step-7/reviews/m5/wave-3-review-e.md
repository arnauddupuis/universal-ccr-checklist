## Review of task E, wave 3 of the trip build (the entry points), start lens

**Verdict: merge.** Nothing I found makes a diver see or record something wrong or lose what he typed, and nothing leaves wave 4 building on something wrong. One opening is still to check at the merge (H's history route) and one after G merges (see "For wave 4").

### What I reviewed
- Commit `069cd5b` (branch `worktree-wf_95838e07-72c-2`), diff against `07d0e69`.
- Checkout: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_4f9c6366-466-2`, detached. `git rev-parse HEAD` gives `069cd5baa452de2a4395bf17dfaa670128a3fffc`.

### Checks
- **`tools/check.sh`:** exit 0. Last lines: `01:28 +6: All tests passed!` / `PASS` / `exit=0`. The log is `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-e-start/check.log`.
- **`git status --short`:** empty before and after.
- **Gate lines (`python3 -I tools/gate.py`):** the M5 and M7 totals match the implementer's: M5 "27 requirements, 3 not proven" (CHK-32 among them), M7 "35 requirements, 20 not proven". M6 not re-run.
- **Probes and faults** ran in a copy under my scratch folder. Its `.dart_tool` and `build` folders are now deleted; 105M is left.
- **Not run:** anything on a device.

### Seams and shared files
- **Seams:** no seam file changed (runs_repository, run_view, run_row_parts, timer_alerts, route_arguments, run_closing).
- **`lib/app.dart`:** two lines changed, not one: an import, plus the placement `RunAlertTouchesRunner` between `CellRemindersRunner` and `DisclaimerGate`. This is acceptable.
- **The five l10n files:** pure additions in one hunk each (`@@ -82,2 +82,…`), right after `@homeAddUnit`, under the anchor `@runStartHeader`. No line was removed. Nothing was added after `@settingsRemindersText`.
- **`app_navigation.dart` and `screens_test.dart`:** untouched.
- **A file outside the task's list:** `test/ui/settings/measurement_setting_readers_test.dart` was widened to allow two exact files, `lib/ui/home/home_view_model.dart` and `home_screen.dart`. It is justified by D65 (f), and its "the check can fail" assertion is unchanged. But it is a check that was widened, and the main session should confirm it (see "Should be corrected", item 1).

### My lens, point by point

**(1) Start from home: holds.**
- The starts appear under the default unit only. One touch starts and opens the run.
- The date follows `AppDay`, not the system clock. The real test runs with an application day of 2026-12-07 while the system day was 2026-12-08, and the run is dated 2026-12-07.
- The diver's name is pre-filled from the settings (real repository).
- A double touch starts once. This rests on two guards (the disabled buttons and the view model), and both are tested.
- Small caveat: the time comes from `systemNow()` and the date from `AppDay`. `AppDay` turns over at midnight plus 1 s, so a start in that first second is dated the day before at 00:00.

**(2) Start from the screen of a unit: holds.**
- Each startable list has its row. An archived unit or a retired list gets "No checklist can be started on this unit."
- "Continue" appears on the unit of the run in progress. On another unit, "Open the checklist in progress" opens THAT run (tested; my faults F4 and F5 are caught).

**(3) Every refusal, on the real repository: holds, with one case I could not reach.** Probes on a file database seeded from the shipped Sidewinder files:

| Case | What the screen said | Runs written |
|---|---|---|
| A cell installed after today | "…position 1 has no cell installed…" | none |
| A cell removed before today | "…position 2 has no cell installed…" | none |
| No cell at all | positions 1, 2 and 3 all named | none |

- **Following "Show the cells" on a 360×640 phone:** before the touch, "Enter the cell" for position 2 is not even built. After the touch, it is in view (512–568 in a 56–640 view). I then entered the cell, and the next start succeeds, dated today.
- **Two cells at one position:** not reached on the real database. `changeCell` dated today leaves one cell, and the overlap refusals block the other routes. On the fake, both screens name "N cells installed".
- **RunGone, archived, retired:** one sentence each (fake).
- **A second run on the real repository:** refused, and nothing is written (tested).

**(4) The reads: hold.**
- In the real layer, a field save announces `{runContent}` only. Start, closing, cancel and a date change announce `runs`.
- Both screens filter on these areas, and the tests count the reads over 5 saves. The implementer's F12c and F20c and my own F18 are caught.

**(5) Opening the run in progress at start: holds.**
- It opens once per process, after the disclaimer and the shell settings are loaded.
- It does not open again on later reads.
- When the application was launched by a touch, only one run screen opens, whatever the order (tested). F18 is caught.

**(6) "Past checklists": holds on this branch.** The row pushes `/unit/history` with `UnitRoute(this unit)` (the implementer's F14 and F14b are caught). It still has to be checked against H's route at the merge.

**(7) Task K comes after: clean.**
- The edit of the unit screen is one line, `UnitChecklists(...)`, plus imports and a widget of its own at the end of the file, with its own view model.
- Nothing about the notification permission was added, and K's anchors are untouched.
- What K will meet: the "Checklists" section sits between the notices of the unit and the "Cells" heading. A new import, `runs_repository.dart` show `RunHead`, sits after the l10n import. The unit screen is now longer, so `units_refusals_on_data_test` `_said` searches offstage too.

**(8) The cases at 200% and the screen reader: hold.**
- New cases for home and the unit screen run in `screens_test` (in `check.sh`) at 200% in the five languages.
- The Metric or Imperial dialog is tried alone in four themes at 7:1 and at 200% in five languages.
- I printed the full semantics tree:
  - With a refusal: the card (one node, tap) → "Start … on Fixture unit two" → the refusal sentence → "Open the unit".
  - With a run in progress: the run line → "Continue the checklist" → "Your units" → the card.
- The buttons are 64 dp, and the card stays one target (tested).

**(9) Metric or Imperial before the first start (D65 (f)): holds.**
- The two choices are asked, then the one touched is saved, then the run starts.
- Leaving the dialog writes nothing and starts nothing.
- With the setting already chosen, nothing is asked.
- On the real repository, after Metric, every depth and weight value is in metric.
- My faults F6, F7 and F8 are caught.

**(10) Touches of the timer alerts (D65 (e)): holds.**
- Only one place in `lib` listens to `runsTouched`: `RunAlertTouchesRunner.initState`.
- A touch that comes before the disclaimer is accepted opens once, after it.
- A touch for the run already on top opens nothing.
- `cell_reminders.dart` and its tests are untouched. F9 is caught.

### Faults planted (mine, besides the implementer's 22)

| Fault | What it does | Caught by |
|---|---|---|
| F1 | Start time an hour off | 3 tests (the time checks of CHK-04 and CHK-05) |
| F2 | Date of the refusal sentence taken from the phone's clock | 5 tests |
| F4 | "Here" and "elsewhere" swapped on the unit screen | 6 tests |
| F5 | "Elsewhere" opens the wrong run | 2 tests |
| F6 | The Metric choice saves Imperial | 2 tests |
| F7 | The choice is not saved, but the run starts | 3 tests |
| F8 | Leaving the choice still starts | 1 test |
| F9 | Touch opened under the disclaimer | 1 test |
| F11 | Wrong count of cells in the sentence | 1 test |
| F13 | Start target 48 dp | 2 tests |
| F14 | Screen reader no longer says which unit | 3 tests |
| F15 | The refusal is not forgotten when a run starts, closes or is cancelled | 1 test |
| F17 | "Continue" opens with a row asked | 1 test |
| F18 | Run in progress opened again at a later read | 3 tests |
| **F3** | Refusal box shown under every list | **survived** |
| **F10** | Top-route check ignores the run id | **survived** |
| **F12b** | "Show the cells" on the unit screen scrolls nothing | **survived**: the test's assertion holds without the scroll; my probe shows the code is right |
| **F16** | Start rows under every unit card | **survived**: the other card is built lazily, off view, so the test never sees it |
| **F19** | Several touches opened in reverse order | **survived** |

Logs are `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-e-start/fault_*.log`.

### Must be corrected before the merge
None.

### Should be corrected, can come later (Thursday's correction round)
1. **The widened setting check.** The check that only the settings read Metric or Imperial now allows two home files. Cleaner: move `chooseMeasurementSystem`, and a small "is the setting chosen / save it" helper, into `lib/ui/settings/`. Then the home files never name `MeasurementSystem` and the check returns to folders only.
2. **A refusal outlives the fix.** The cells refusal stays on screen after the diver enters the missing cell: my probe printed "position 2 has no cell installed" with the cell now listed below. Forget the refusal also on `DataArea.cells` and `DataArea.units` (both view models' `concerns`).
3. **Tests for the four survivors that matter:**
   - **F16:** scroll to the card that is not the default and assert it has no starts.
   - **F10:** a touch for run B while run A is on top opens B.
   - **F12b:** on a small view, assert "Enter the cell" is not built before the touch and is in view after it.
   - **F3:** with two lists, the refusal is only under the one touched.
4. **One clock for date and time.** Take both from one instant, or give the app clock (`Now`) as a provider. This closes the 1-second window after midnight where a start is dated the day before at 00:00.
5. **After G merges, `openRunUnlessOnTop` should just call `openRun`.** Today a touch carrying a row, for the run already on top, is dropped, so that row is not brought into view. Also, on E's branch, a touch while a dialog is above the run screen pushes a second screen of the run. G's `openRun` must cover that case.
6. **Texts:** "installed on its date" in `runStartRefusedCells` is ambiguous ("on the date of the checklist"). Also the M4 texts `unitInProgressNotice` and `refusalRunInProgress`, already in D65 (n).

### Remarks
- The test change in `test/ui/units/units_refusals_on_data_test.dart` (`skipOffstage: false`) means the archive outcome box may now sit just below the view after the touch. No assertion was weakened, but the device tester should look at it.
- The time of a start in the tests is checked against the real clock (between `before` and `after`), not a test clock.

### For wave 4
- **At the merge with H:** run `unit_start_test` "Past checklists" against H's registered `/unit/history`. On this branch the navigator falls back to home.
- **After G merges:**
  - Check that a timer touch arriving while a date picker or dialog is above the run screen gives one run screen.
  - Make `openRunUnlessOnTop` defer to `openRun` (item 5 above).
  - G's `save_and_kill_test` read phase will now see home open the run in progress by itself.
- **Device tester:**
  - On a fresh install, the dialog `startSystemDialog` comes before the first start.
  - After a kill with a run in progress, the app reopens that run once, after the disclaimer.
  - At 200% on the Pixel, check the refusal box on the unit screen and the archive outcome box.
- **Domain-checker of the whole run:**
  - The refusal sentences only show what the repository gives.
  - A position with two cells could not be produced on a real database through the units repository, so on a device that wording will likely only be seen on legacy data.

### Questions for Arnaud
None.

**Verdict: merge.**
