## Task I, second round (I-2): the screens of the cells

The cell screens are built and tested, along with the manufacture date field. `tools/check.sh` exits 0 on the last commit, and the tree is clean.

## Checks

**`tools/check.sh` on `e69051a`:** exit 0. Log: `/tmp/claude-1000/s/825097398976/scratchpad/m4w3-i/check5.log`. Last lines:
```
00:23 +4: .../integration_test/durable_saving_test.dart: (tearDownAll)
00:23 +4: All tests passed!
PASS
exit 0
```
- Coverage: `11033 of 11300 lines = 97.64% (minimum 85%)`.
- The Linux integration tests ran inside it.
- Earlier runs on `e6ea84e` (`check3.log`) and during `05e68ee` (`check4.log`) also ended `PASS`, exit 0.

**`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 6 not proven`. It said 9 before this round. The 6 left are PLAT-30, PLAT-31, CELL-07b, CELL-11c, CHK-01d and CHK-01f: none belongs to task I.

**Worktree and commits.**
- Path: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_783ee934-979-2`
- Branch: `worktree-wf_783ee934-979-2`. Started from `f1a601a`.
- `git status --short` prints nothing.
- Commits:
  - `f93f103`: the screens, the field, the routes, the cases and the texts.
  - `de6af7e`: the tests on fakes.
  - `e6ea84e`: the tests on a real database seeded from the shipped files.
  - `05e68ee`: a cell type's kind is not repeated under a name that already says it.
  - `e69051a`: the tests of what an archived unit offers now build the whole screen. Fault G15 had passed them.

## What I built, screen by screen

All screens are in `lib/ui/cells/`.

**The screen of a cell (`/cell`, `CellRoute`)**
- Files: `cell_screen.dart`, and `cell_view_model.dart` on `RowReadingViewModel`, with `isGone(d) => d == null`.
- What it shows:
  - The cell's position and type, the kind of the type, and its unit.
  - The draft notice (`unit.showsDraftNotice`).
  - Neutral lines for an archived unit and for a removed cell.
  - Its dates, as entered (`2026-08` for a month alone).
  - For an installed cell only (told by `cell.installed`):
    - its warnings with `CellAgeWarnings` in `CellAgeMode.cell`, which also shows "not decided yet" (D44 (x));
    - "Age limits": for each limit of `dates`, which date it counts from and the first day of each warning, with the word of its level. A day or level the rules leave open is said not decided, never guessed.
- What it offers:
  - "Correct the cell", always.
  - Change and remove: installed cells, not on an archived unit.
  - Correct the removal date: removed cells, also on an archived unit.
  - Put back, after a question: removed cells, not archived.
  - Delete a cell entered by mistake: 24 dp lower, after a question, only through `DiverDeletions.deleteCell`, never on an archived unit (D44 (ac), D45 (i)). The refusal uses `deletingACell: true`. Once the deletion is kept, the screen closes.
- It reads again on changes to cells, units, levels and catalogue, and on a new day.

**One form for a new cell and a corrected one (D44 (ad))**
- Routes: `/cell/new` (`PositionRoute`) and `/cell/edit` (`CellRoute`).
- Files: `cell_form_screen.dart`, and `cell_form_view_model.dart` on `RowReadingViewModel`. The row is the unit of a new cell, or the cell being corrected.
- Fields:
  - Position: plain text for a new cell; a choice for a correction.
  - Type: a list with each type's kind. A new cell starts with no type selected (D44 (ab)). A type no longer offered stays as its own choice.
  - Manufacture date: the new field.
  - Installation date: `CalendarDateField`, `allowEmpty`, latest today (D43 (s)), empty for a new cell.
- A later read never resets the fields.
- What the form refuses itself: a missing type, a refused text, and a manufacture date after the installation date (D44 (aa)).
- A corrected installation date asks `recordedChecklistsBefore` with the new date. The number is said in a question only when it is not zero (D44 (y)).
- A correction with nothing changed writes nothing.
- On an archived unit:
  - correction: the dates only; type and position are sent as read (D44 (w));
  - new cell: nothing is offered.
- Leaving with unsaved input asks first (D44 (z)).

**Change a cell (`/cell/change`)**
- Files: `change_cell_screen.dart`, `change_cell_view_model.dart`.
- It shows the cell in place and what the change records (D40 (e)).
- Date: today by default; it can be typed. No day after today, none before the installation of the cell in place.
- The type in place is proposed (D44 (ab)). The new cell's manufacture date may not be after the change date.
- One `changeCell` call, for one position.
- Once kept, it goes back to the unit's screen, even when opened from the cell's screen (`popUntil`).
- On an archived unit, or at a position with no cell, it says so and offers nothing.

**Remove a cell, or correct its removal date (`/cell/remove`, `CellRoute`)**
- Files: `remove_cell_screen.dart`, `remove_cell_view_model.dart`.
- The mode follows the cell as read: an installed cell is removed (today by default), a removed one has its removal date corrected.
- Its date field allows no day after today and none before the installation.
- An installed cell of an archived unit is not removed.

**The manufacture date field**
- File: `lib/widgets/manufacture_date_field/manufacture_date_field.dart`.
- It accepts `YYYY-MM` or `YYYY-MM-DD` (REQUIREMENTS.md line 135). A day after `latest` is refused, and so is a month after the month of `latest`.
- It follows the controlled contract of `CalendarDateField`: errors are shown when the field is left. Its calendar picks a whole day.

**Shared parts:** `lib/ui/cells/cell_parts.dart`: the kind text, the date error texts, `madeAfter`, the date fields with their headings, `askBefore`, `CellLine`.

**Routes:** `UnitsRoutes.cellEdit` and `UnitsRoutes.removeCell`, with `openCellEdit` and `openRemoveCell`. The stub `new_cell_screen.dart` is deleted.

**Tests:** all in `test/ui/cells/`, plus one widget test file.
- `cell_view_models_test.dart`: the "after gone, a signal and a new row with the same number show nothing new" test for all five row view models; the seam; double taps; the count; archived corrections.
- `cell_screen_test.dart`, `cell_form_test.dart`, `change_and_remove_test.dart`: widget tests on fakes.
- `cells_on_data_test.dart`: a real database seeded from the shipped files.
- `test/widgets/manufacture_date_field/manufacture_date_field_test.dart`.
- 17 cases in `units_cellsCases` (`test/ui/screen_cases/units_cases.dart`), all passing in the 4 themes and the 5 languages at 200%.
- Fixtures added to `test/support/units_fixtures.dart`:
  - `RecordingUnits` now also records `addCell`, `correctCell`, `changeCell` and the counts asked;
  - `fixtureCellTypes`, `fixtureEveryDates`, `fixtureCellDetail`, `fixtureFullCellDetail`, `fixtureRemovedCellDetail`, `fixtureCellUnits`.

## Requirements my tests now prove

- **CELL-02:** `cell_form_test.dart`, `cells_on_data_test.dart`.
- **CELL-22:** `cell_form_test.dart`, `cells_on_data_test.dart` (stored as a month, day null), and the field's own test.
- **CHK-18:**
  - `cell_form_test.dart`: a past installation date, with no "approximate" mark;
  - `change_and_remove_test.dart`: a typed change date;
  - `cells_on_data_test.dart`.
- **CHK-17:** `change_and_remove_test.dart` and `cells_on_data_test.dart`: the date is today, and one touch records it.
- **CELL-19:** `change_and_remove_test.dart` (one write for one position) and `cells_on_data_test.dart` (the other position is untouched).
- **CELL-01:** `cells_on_data_test.dart`: the new cell has its own number; the old one is under "Removed cells"; each opens its own screen.
- **CELL-06, first sentence only:** `cell_form_test.dart`, `cell_screen_test.dart`, and `cells_on_data_test.dart` (every shipped type is shown with its kind).
- **CELL-20, the part "does not move to another unit":** `cell_form_test.dart` (the form offers no unit).
- **PLAT-21 on the cell screen:** `cell_screen_test.dart`.
- **CELL-24 and CELL-25 on the cell screen, shipped files:** `cells_on_data_test.dart`. The info shows, stays through a correction that leaves the date empty, and goes once the date is given through the form.
- **Present behaviour, not decided (R9):** every offered type is listed on any unit (`cell_form_test.dart`). That test quotes no sentence.

## Faults

25 faults, made in the copy in my scratch folder. Each made at least one test fail, after one fix (G15). The output is in `faults2.log` and `faults2b.log` in my scratch folder.

1. **G1, `latest` dropped from the installation field:** fails the D43 (s) test.
2. **G2, `2026-08` stored as the first day of the month:** 8 tests fail, among them CELL-22 in the field, the form and on data.
3. **G3, the count never asked:** 3 tests fail.
4. **G4, the count said also when it is 0:** 2 tests fail.
5. **G5, the count asked with the old date:** 2 tests fail.
6. **G6, the cell screen in home mode:** fails the "not decided yet" test.
7. **G7, change and remove offered on a removed cell:** fails the removed-cell test.
8. **G8, a type preselected for a new cell:** 4 tests fail.
9. **G9, the cell deleted through the repository:** fails the wall test and 2 view model tests.
10. **G10, `isGone` always false:** fails the gone test and "no longer exists".
11. **G11, a double tap writes twice:** fails one view model test.
12. **G12, the change date empty instead of today:** 6 tests fail, among them CHK-17.
13. **G13, a change written for every position:** fails CELL-19 and 3 others.
14. **G14, a manufacture date after the installation date accepted:** 3 tests fail.
15. **G15, change offered on an archived unit:** passed every test at first, because the button lay off-screen in a list that is not built. I fixed the test in `e69051a`; it now fails.
16. **G16, after a change, back to the cell instead of the unit:** fails the back-on-unit test.
17. **G17, an open day shown as a date:** fails the dates test.
18. **G18, an archived correction sends the chosen type:** fails one view model test.
19. **G19, a deletion refused with the correction's sentence:** fails the refusal test.
20. **G20, put back with no question:** fails the put-back test.
21. **G21, a form with unsaved input leaves with no question:** fails the leave test.
22. **G22, a month after today's month accepted:** 4 tests fail.
23. **G23, delete offered on an archived unit:** fails the archived-cell test.
24. **G24, an installed cell of an archived unit removed:** fails the archived-removal test.
25. **G25, a cell entered on an archived unit:** fails the archived new-cell test.

## New texts

68 keys, added after `@cellNewTitle` in the five files. All are drafts; the four translations are my drafts, checked by no diver. French uses the no-break space before ":". Each source is in its `@description` in `app_en.arb`. Only the two kinds are kind (b).

| Key | English | Kind | Source |
|---|---|---|---|
| cellReadFailed | This cell could not be read. | a | – |
| cellOfUnit | Unit: {name} | a | – |
| cellKindGalvanic | Galvanic cell | b | REQ L138 |
| cellKindSolidState | Solid state sensor | b | REQ L138 |
| cellKindNotDecided | Kind not decided yet | a | – |
| cellArchivedUnitNotice | Its unit is archived: no cell is entered, changed, removed or deleted on it. The dates of its cells can be corrected. | a | D44 (w), D45 (i) |
| cellRemovedNotice | This cell was removed on {date}: it is no longer in the unit. | a | REQ L39 |
| cellAgeHeader | Today | a | D44 (f) |
| cellDatesHeader | Age limits | a | D45 (j) |
| cellDatesFromInstallation / cellDatesFromManufacture | Counted from the installation date / … manufacture date | a | REQ L179 |
| cellDatesFrom | {level} from {date} | a | – |
| cellDatesAtLeastFrom | {level}, or higher: not decided yet, from {date} | a | D37 (c), D40 (k) |
| cellDatesDayNotDecided | {level}: the day is not decided yet. | a | – |
| cellDatesLevelNotDecided | From {date}: the level is not decided yet. | a | – |
| cellDatesNoDay | No date that the application can write reaches this limit. | a | – |
| cellDatesUntil / cellDatesEveryDay | {level} until {date} / {level} on every day | a | – |
| cellDatesNoInstallation / cellDatesNoManufacture | No installation date: nothing to count from. / No manufacture date: … | a | – |
| cellDatesNotRead | The dates of the age limits cannot be read. | a | D43 (n) |
| cellCorrect | Correct the cell | a | D40 (f) |
| cellRemove | Remove the cell | a | D44 (w) |
| cellCorrectRemoval | Correct the removal date | a | D40 (f) |
| cellNotRemoved / …Question / …Text / …Keep | Put the cell back as installed / Put this cell back as installed? / Its removal date is cleared. / Keep it removed | a | F5.50 |
| cellDelete / cellDeleteOnlyMistake / cellDeleteQuestion / cellDeleteIrreversible / cellDeleteKeep | Delete the cell / Only for a cell entered by mistake. A cell that was in the unit is removed, not deleted. / Delete this cell? / The cell and its dates are deleted. This cannot be undone. / Keep the cell | a | D44 (ac), F4.5, F5.50, R5.28 |
| cellPositionLine / cellPositionLabel | Position {position} / Position | a | REQ L123, D40 (f) |
| cellTypeLabel / cellNoTypeOffered / cellChooseType | Cell type / No cell type is offered. / Choose a cell type. | a | REQ L139, D44 (ab) |
| cellManufactureLabel / cellManufactureHint | Manufacture date, optional / YYYY-MM or YYYY-MM-DD | a | REQ L135, R3.7 |
| cellInstallationLabel | Installation date, optional | a | REQ L179, R3.7 |
| cellDateHint / cellDateFieldLabel / cellDateCalendar | YYYY-MM-DD / Date / Open the calendar | a | REQ L39 |
| cellDateErrorEmpty / Shape / Year / Month / Day / Before / AfterToday | Write a date. / Write the date as YYYY-MM-DD. / This year cannot be written. / The month is from 01 to 12. / This day does not exist in that month. / This date is before {date}. / This date is after today. | a | D43 (s) |
| cellManufactureErrorShape | Write the date as YYYY-MM or YYYY-MM-DD. | a | REQ L135 |
| cellManufactureAfterInstallation / cellManufactureAfterChange | The manufacture date is after the installation date. / … after the date of the change. | a | D44 (aa) |
| cellSave | Save the cell | a | R4.4 |
| cellRecordedBefore / cellRecordsUnchanged / cellSaveNewDate | {count} recorded checklist(s) hold(s) values of this cell dated before {date}. / They are not changed. / Save the new date | a | D40 (g), D44 (y) |
| cellInPlace / cellChangeExplanation / cellChangeDateLabel / cellNewTypeLabel / cellNewManufactureLabel / cellChangeNoCell | Cell in place / The cell in place is recorded as removed on this date, and the new cell as installed on the same date. / Date of the change / Type of the new cell / Manufacture date of the new cell, optional / No cell is entered at this position: enter it from the screen of the unit. | a | D40 (e), REQ L132, L179 |
| cellRemovalLabel / cellRemoveExplanation / cellSaveRemovalDate | Removal date / The cell is recorded as removed on this date, and no cell takes its place. To put a new cell in, change the cell instead. / Save the removal date | a | map I 4.6 |

## Where I left the map, and why

- **Titles:** `ScreenBar` with short titles ("Cell", "New cell", "Correct the cell", "Change the cell", "Remove the cell" or "Correct the removal date"). The map's "Cell at position {p}" would make the bar tall at 200%; the position is in the body.
- **Writes:** no `UnitWrites` and no hooks. Writes go through `runWrite`; deletions through `DiverDeletions` (D45 (o), D51 (k)).
- **The remove screen takes `CellRoute`:** its mode follows the cell as read, so no new argument class is needed and `_sampleArguments` is unchanged.
- **The stub `NewCellScreen` became `CellFormScreen`** with two constructors (D44 (ad)).
- **No "No age warning today":** D44 (f) says no sentence that all is well, so a cell with nothing to show draws nothing.
- **Dates of the limits:** plain lines with the level word, not coloured boxes. A coloured box for a future day would read like a warning of today.
- **The map's `dateFieldErrorText` helper** is `cellDateError` in `lib/ui/cells/cell_parts.dart`, not beside `date_field`.
- **Refusals** use the frame's `refusal*` texts, not section 5.6 of the map.
- **The map lacked `deleteCell` (its A1):** the code now has it (D45 (i)).
- **Code against the frame document:** I found no line of `wave-3-for-h-and-i.md` that differs from the code.

## Decisions taken (engineering and presentation)

1. **Labels of the date fields.** In the test font, a label or hint of `CalendarDateField` longer than about 7 characters is cut at 200%, and an empty label fails the contrast check. So each date field gets:
   - a heading above it that says which date;
   - a line with the shape "YYYY-MM-DD";
   - the short label "Date" inside the field.

   The manufacture field (mine) has no inner label and a hint that wraps.
2. "Put the cell back" asks first: the removal date typed would be lost.
3. The removal date of a removed cell can be corrected on an archived unit: it is a date of the cell (D44 (w)). Putting a cell back is not offered there.
4. A cell type's kind is not repeated when its name already says it in the same words. The shipped types are named "Galvanic cell" and "Solid state sensor".
5. The form field messages appear after a touch on Save. The button first takes the focus from the fields, so their own errors show (R3.18).
6. The earliest day of a change is the latest installation date among the cells in place. The repository refusal stays as the backstop.
7. A level that the rules do not give for a nearing day is said "not decided", never taken from the reached level.

## Lines changed in tests that are not mine

- `test/navigation/app_navigation_test.dart`, `_takes`: added `UnitsRoutes.cellEdit: CellRoute` and `UnitsRoutes.removeCell: CellRoute`. Without them, the test that the route table equals `_takes` fails. No assertion was weakened.
- `test/ui/screens_test.dart`: no change needed.
- In my own `test/ui/units/unit_screen_test.dart`, the "Enter the cell" test now expects `CellFormScreen` instead of `NewCellScreen`.

## Changes I need in files that are not mine

- **`lib/widgets/date_field/date_field.dart` (task G):** a label and hint longer than a short word are cut at 200%, and so are its error messages, which are one line (`errorMaxLines` is not set).
  - Asked: a nullable label, plus `hintMaxLines` and `errorMaxLines`.
  - Until then, a date error shown at 200% is cut on a real phone. No screen case shows one.
- **`docs/content/app-texts.md`:** a content-drafter puts the 68 new keys on the sheet (D40 (o)).
- **Optional:** move the cell recording of `RecordingUnits` into the shared `FakeUnitsRepository`.

## What wave 4 finds and must do

- Cells are deleted only through `context.read<DiverDeletions>().deleteCell`, in `CellViewModel.delete`. A deletion that is kept closes the cell screen.
- The first installation date is entered in `CellFormScreen._save` (after `CellSaved`) or `ChangeCellScreen._change` (after `true`). That is where the explanation and the permission request belong, through a frame interface (D55 (a), R6.12).
- `setRemovalDate`, `clearRemovalDate`, `changeCell` and `correctCell` schedule nothing themselves: the scheduler follows the change signal.
- Kept from round 1: `openUnitFromNotification` with `pushNamedAndRemoveUntil` passes over a form's `PopScope`.

## What I did not do

- The entries in H's settings, and the content sheet of the texts.
- No change to `date_field.dart`.
- No device, no Android build, no advisor.
- The scratch copy remains without its `.dart_tool` and `build` folders.

## Questions for Arnaud

None.
