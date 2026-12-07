## Review of task I, first round (the unit screens), M4 wave 3

**Verdict: merge.** Nothing has to be fixed before the merge.

### What I reviewed
- Commit 47e4ac9 (branch worktree-wf_783ee934-979-2), detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-i-units`. `rev-parse HEAD` = 47e4ac9005c2…
- My lens: `git diff 9a4f110...f1a601a` as it stands at 47e4ac9. That covers `lib/ui/units/**`, `lib/navigation/routes/units_routes.dart`, `test/ui/units/**`, `test/support/units_fixtures.dart`, `test/ui/screen_cases/units_cases.dart` and the navigation test.
- I read the map, D40–D55, `wave-3-for-h-and-i.md`, the brief and the reports i1 and i2.

### Checks
- **`tools/check.sh`** in the checkout: exit 0. Last lines: `00:51 +4: All tests passed!`, `PASS`. Coverage: `11034 of 11300 lines = 97.65% (minimum 85%)`. Log: `/tmp/claude-1000/s/825097398976/scratchpad/rv-i-units/check.log`.
- **`git status --short`**: empty before and after check.sh, and empty at the end.
- **`python3 -I tools/gate.py M4`**: `32 requirements, 6 not proven` (PLAT-30, PLAT-31, CELL-07b, CELL-11c, CHK-01d, CHK-01f). None of them belongs to this round.
- **Probes and faults** ran in a copy under my scratch folder. The copy is now deleted; its logs stay in `/tmp/claude-1000/s/825097398976/scratchpad/rv-i-units/` (`probe9-11.log`, `faults.log`).

### The seven points of my lens

**1. Writes and refusals on a real database.** My own widget probe used the real repositories and the real seam (`startOnData`, `DatabaseApplicationData`, `RunStarter` for the runs). Every case passed:
- **Creation, every model:** every model × every allowed count × every yes/no answer to its options, created through the screen.
  - Invented files: "mini" with 2 cells; "trial" with 2 or 4 cells and 2 options, 8 combinations. That is 9 units.
  - Shipped files: sidewinder, 3 cells, no option. 1 unit.
  - Each time the default count was selected first (D44 (v)), and the stored model, count and options equal what was chosen. One "position N" line is shown per cell.
- **Names:**
  - A name of spaces shows `refusalEmptyName` under the field, and nothing is written.
  - A name starting with a byte order mark shows "This text has a character that cannot be stored.", and nothing is written.
  - A lone surrogate gave the same sentence, then a Flutter painting error on the typed text itself. That is a test artifact: no keyboard produces such a string.
- **Correction:**
  - A count below an installed position is refused with `unitCountBelowCell`, and the count is unchanged.
  - With a checklist in progress, changing the count is refused with the `runInProgress` sentence, while the name alone is saved.
- **Checklist in progress:** archive and delete are both refused with "A checklist is in progress on this unit: complete or cancel it first." The unit is still there and not archived.
- **After the run is completed:**
  - "Delete" is replaced by `unitDeleteNotOffered`.
  - Archive stores today's date.
  - The archived unit offers no "Enter the cell" or "Change the cell"; its correction shows the name only and the rename is stored. "Bring back" works.
- **Delete without records:** "Keep the unit" keeps it. Confirming deletes it through the seam; the screen closes and home is shown.
- **Not probed on a real database:** a model retired while the app runs. The catalogue only changes at start-up seeding, so the fake-based test of the `modelRetired` sentence is the only proof.

**2. A unit that is gone, and its number given again.**
- On the real database: open the unit screen, open its edit form on top, type a name, then delete the unit and create a new one. The new unit got the same number (`old id 1 new id 1`).
- Both screens show `commonGoneUnit` and never the new unit, also after `retry()`.
- System back on the gone edit form leaves without the question: nothing can be saved any more.
- System back (`handlePopRoute`) on a new form and on an edit form with input asks first. "Leave" writes nothing.

**3. What the unit screen shows.**
- PLAT-21 is quoted word for word from REQUIREMENTS.md L32 (`unit_screen_test.dart` L35-41, and `units_on_data_test.dart` on the shipped files). The notice comes from `unit.showsDraftNotice`, with the warning style.
- The in-progress notice is there.
- Actions are full-width rows. "Delete" sits 24 dp lower, and a test measures it.
- An archived unit offers correct (name only) and bring back, and delete only when nothing is recorded. It never offers enter, change or remove.

**4. The frame.**
- `UnitViewModel` and `UnitEditViewModel` extend `RowReadingViewModel` with `isGone => d == null`, and each has the "gone, then a signal and a new row with the same number" test. The list screens use `ReadingViewModel`.
- Every screen uses `ScreenBar`.
- No `UnitWrites` is left. Deletion goes through `DiverDeletions` only.
- The wall test file is untouched and passes. Faults F9 and map 12 make it fail.
- The fakes never refuse on their own: tests inject `writeFailure`. My probes above show that the real repositories refuse with the same sentences the fake-based tests expect.

**5. Requirements the round's tests name.**
- CELL-04, CELL-05a and CELL-05b (first clause only) are quoted exactly from L137, using invented models.
- CHK-01b is quoted from L165.
- CELL-24 and CELL-25 on the unit screen are quoted from L135.
- R10 is named "present behaviour, not decided (question R10)" and quotes no sentence. R9 is not in this round (it is on the cell form).

**6. Faults.** 41 run, 38 make a test fail.
- My sample of the author's: F1, F2, F3, F4, F5, F8, F9, F10, F14, F19 — all caught.
- Map 6.5: 9 (F7), 12, 14, 16, 17, 18 — all caught.
- My own 25: M1–M8, M10–M15, W4, W6, W10, W15, W18, W20, W21 caught. Three survived:
  - **W7:** `countMissing` forced to false. No test fails.
  - **W17:** the outcome of one action shown under every action button. No test fails.
  - **W19:** an option defaulting to fitted in the edit form. No test fails, but this one is equivalent: every option key is pre-filled, so the default is never used.

**7. What the first round left to the second, and whether it was taken.** All of it was taken:
- the `cellEdit` and `removeCell` routes, with the navigation `_takes` table;
- `CellFormScreen` replacing the stub;
- `RecordingUnits` extended for the cell writes;
- the stub cases replaced;
- `ManufactureDateField` with its own tests;
- the "gone, then same number" test for the cell view model.

### Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later**
1. **The archived-units screen has no way in once H is merged** (wave 4, or when the main session merges). Task H lists archived units inside its settings screen (`a1a6dab:lib/ui/settings/settings_screen.dart` L290-294) and never calls `UnitsRoutes.openArchivedUnits`. After the merge, `/units/archived` has no entry point and archived units are listed in two places. Either H links to `/units/archived` (map O16, D44 (j)), or I's screen and route go.
2. **The real-database test of this round covers no refusal, archive or deletion** (wave 4 or the gate). `units_on_data_test.dart` covers only creation, PLAT-21 and CELL-24/25. Every refusal test uses a fake with `writeFailure` injected. My probes show the code is right; adding the in-progress, recorded-run and count-below-cell cases on a real database (pattern in my probe log) would keep it so.
3. **Two untested branches** (wave 4):
   - `countMissing` / `unitChooseCount` (fault W7): only reachable for a model with several counts and no default it allows. Add an invented model with that shape.
   - The outcome of an action is shown only under its own button (fault W17): add one assert that an archive refusal does not show under "Delete".

**Remarks**
- **Positions on the unit screen.** The screen draws its cell rows itself, plus `CellAgeWarnings` in home mode, instead of `UnitPositions` for every position as part 2 of the frame says. The reason is written down (report i1, "Where I left the map") and the result matches the home screen (fault M10 shows it is tested). The main session can record it as a decision.
- **Partial proof of CHK-01b.** I's tests prove only "the diver creates a unit of their own". The settings list itself is H's (`settings_screen_test.dart`, `settings_on_data_test.dart` also name CHK-01b). The gate review should read them together.
- **Typed input can vanish without the question:**
  - When a read fails mid-edit, the edit form is not dirty, so back leaves without asking; retry restores the input from the view model.
  - When the unit is deleted under an open form, the typed input is dropped without the question. That is harmless: nothing could be saved.
- **Map 6.5 item 18 (an option with no name).** It does not crash: `optionName` gives `unitOptionNameUnknown`. Fault map 18 shows that 23 tests depend on that path.

### What I did not review
- The cell screens (round 2), task H, accessibility, and the wording of the texts: those are the other reviewers'.
- `screens_test.dart` was run only inside check.sh. I ran no fault against it.
- No device, no Android build.

### Questions for Arnaud
None.
