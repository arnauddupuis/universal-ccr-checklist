## Task I, first round (I-1): the screens of the units

The four unit screens and their tests are done. `tools/check.sh` exits 0 on the last commit, and the tree is clean.

## Checks

**`tools/check.sh` on `f1a601a`.** Exit code 0. Its log is `/tmp/claude-1000/s/825097398976/scratchpad/m4w3-i/check2.log`. The last lines:
```
00:23 +4: .../integration_test/durable_saving_test.dart: (tearDownAll)
00:23 +4: All tests passed!
PASS
exit 0
```
- Coverage: `10041 of 10277 lines = 97.70% (minimum 85%)`.
- The Linux integration tests ran inside it.
- The earlier run on `0bb1145` also exited 0 (`check1.log`).

**`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 9 not proven`. It said 10 before this round: CELL-05b is now proven.

**Worktree and commits.**
- Path: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_783ee934-979-2`
- Branch: `worktree-wf_783ee934-979-2`
- Started from `2fa1fda89f6bd5a1830f9bf289e79f492f13a1a4`.
- `git status --short` prints nothing.
- Commits:
  - `5adb2d5`: the screens of the units, the stubs of the cells, their cases and texts.
  - `0bb1145`: the tests of the unit screens (fakes, view models, a real database).
  - `f1a601a`: the archive test runs on an invented day (2030-03-15), not on the day the test runs. Fault F13 showed why: the machine's date was the date of the fixture.

## What I built, screen by screen

**Create a unit (`/units/new`)**
- Files: `lib/ui/units/new_unit_screen.dart`, `new_unit_view_model.dart` (a list view model on `ReadingViewModel`).
- Models:
  - It lists the shipped models.
  - A model whose number of cells is not decided is shown without a choice, with `unitCellsNotDecided`.
  - The draft notice stands under each model the catalogue marks (D44 (u)).
  - When only one model can be chosen, it is chosen.
- Number of cells:
  - Ordered from the smallest.
  - The sheet's default is selected when the model allows it (D44 (v)).
  - A model with one number shows it as plain text.
- Each hardware option needs an explicit answer, "Fitted" or "Not fitted", unanswered at the start.
- The name is sent exactly as typed (D43 (q)).
- A missing field is said under that field, in neutral colours. A refusal is said under the button.
- A second tap creates nothing.
- Leaving with unsaved input asks first (D44 (z)).
- Once the unit is created, its screen replaces this one (`UnitsRoutes.replaceWithUnit`).

**The screen of a unit (`/unit`)**
- Files: `unit_screen.dart`, `unit_view_model.dart`. The view model extends `RowReadingViewModel`, `isGone(d) => d == null`.
- At the top: the name, the model, the number of cells and the options. Then:
  - the draft notice, from `unit.showsDraftNotice`;
  - neutral lines for a model no longer shipped, for an archived unit (with its date), and for a checklist in progress.
- Cells, by position:
  - **Empty position:** the home screen's neutral line (`UnitPositions`), with "Enter the cell".
  - **A cell:** a row (type and dates) that opens the cell's screen, then its warnings (`CellAgeWarnings` in home mode, D44 (x)), then "Change the cell".
  - Neutral lines for several cells at one position and for a cell beyond the unit's number of cells.
- Removed cells are listed under their own heading; each opens its screen.
- Actions, each a full-width row:
  - correct;
  - archive (on the screen's day, no question) or bring back;
  - delete, 24 dp lower, offered only when no checklist is recorded (D40 (d)).
- Deletion:
  - The question has two outlined buttons on two rows: no default, no red. A tap outside or back keeps the unit.
  - The deletion goes ONLY through `DiverDeletions` (D45 (o)). Once it is kept, the screen closes.
- An archived unit offers neither "Enter the cell" nor "Change the cell" (D42 (e), D44 (w)).
- The screen reads again on changes to units, cells, levels, catalogue and checklists, and on a new day.

**Correct a unit (`/unit/edit`)**
- Files: `unit_edit_screen.dart`, `unit_edit_view_model.dart`, also on `RowReadingViewModel`.
- The fields take the first read and a change signal never resets them.
- It sends only what changed (`UnitCorrection`). If nothing changed, nothing is written and the screen closes.
- An archived unit: its name only, said in a neutral line (D44 (w)).
- The refusal `cellBeyondCount` is said with its own sentence, `unitCountBelowCell`.
- Leaving with unsaved input asks first.

**Archived units (`/units/archived`)**
- File: `archived_units_screen.dart`, with `ArchivedUnitsViewModel`, a list.
- Each row shows the name, the model and "Archived on {date}", and opens the unit.

**Shared parts and stubs**
- `lib/ui/units/units_parts.dart`: `UnitsHeader`, `FieldMessage`, `WideButton`, `outcomeText` (can override a refusal's sentence), `OutcomeNotice`, `UnsavedFormGuard` (with `askToLeave`), `unitModelName`, `cellTypeName`, `optionName`.
- Cell stubs: `lib/ui/cells/cell_screen.dart`, `new_cell_screen.dart`, `change_cell_screen.dart`.
- Routes and helpers in `lib/navigation/routes/units_routes.dart`.

**Tests**
- `test/ui/units/new_unit_screen_test.dart`
- `unit_screen_test.dart`
- `unit_edit_and_archived_test.dart`
- `unit_view_models_test.dart`: plain tests, including "after gone, a signal and a new unit with the same number show nothing new" for both row view models.
- `units_on_data_test.dart`: a real database, on the invented files and on the shipped files.
- 17 screen cases in `test/ui/screen_cases/units_cases.dart`: 4 themes, 5 languages at 200%.
- Fixtures in `test/support/units_fixtures.dart`.

## Requirements my tests now prove
- **PLAT-21:** `unit_screen_test.dart` (shown and not shown). `units_on_data_test.dart`: on the shipped files, the notice equals what the repository says for every model that can be chosen.
- **CELL-04:** `new_unit_screen_test.dart`, with invented models of 3 and 5 cells.
- **CELL-05a, CELL-05b (first clause only):** `new_unit_screen_test.dart` with an invented 3-or-4 model. CELL-05b also in `units_on_data_test.dart` on the real database: the larger number of "trial" is chosen and stored, and that many positions are shown.
- **CHK-01b, the part "its owned CCR units":** `new_unit_screen_test.dart`, `units_on_data_test.dart`.
- **CELL-24 and CELL-25 on the screen of a unit:** `units_on_data_test.dart`, shipped files. The info shows, stays through a rename, and goes once the manufacture date is given, without reopening the screen.
- **Present behaviour, not decided (R10):** an empty position is neutral and carries no warning. That test quotes no sentence.

## Faults (19, in the scratch copy; each made at least one test fail)
1. **F1**, change and enter offered on an archived unit: fails the archived test.
2. **F2**, delete offered despite records: fails "Delete the unit is not offered".
3. **F3**, a dismissed question deletes: fails the keep/tap-outside test.
4. **F4**, the correction sends an unchanged number of cells: 4 tests fail (name only, nothing changed, the leave guard, the view model).
5. **F5**, the name trimmed: fails "sent as typed".
6. **F6**, the draft notice inverted: fails both PLAT-21 widget tests and the shipped one.
7. **F7**, no read again on a change: fails the reload tests and CELL-24/25 on data.
8. **F8**, `isGone` always false: fails the gone test and the same-number test.
9. **F9**, deleting through the repository: fails the wall test and both seam tests.
10. **F10**, a double tap writes twice: fails the view model test.
11. **F11**, counts not sorted: fails CELL-05a/05b.
12. **F12**, no default count: 3 tests fail.
13. **F13**, archiving on `DateTime.now()`: fails the archive test (after the fix in `f1a601a`).
14. **F14**, back never asks: fails both leave tests.
15. **F15**, options pre-answered: fails CELL-05a/05b.
16. **F16**, a refusal in critical red: fails the refusal tests (8 fail).
17. **F17**, a change signal resets the name: fails the "never resets" test.
18. **F18**, the position sentence used for a count refusal: fails the `cellBeyondCount` test.
19. **F19**, an undecided model can be chosen: 2 tests fail.

The full output is in `/tmp/claude-1000/s/825097398976/scratchpad/m4w3-i/faults.log`.

## New texts
53 keys after `@unitTitle` in the five files. All are kind (a): none states a diving value. All are drafts, and the four translations are my own drafts, checked by no diver. Each source is in its `@description` in `lib/l10n/app_en.arb`.

| Key | English | Source |
|---|---|---|
| unitLoading | Loading… | – |
| unitFormLeaveQuestion / unitFormLeave / unitFormStay | Leave without saving? / Leave without saving / Back to the form | D44 (z) |
| unitModelLabel | Model | REQ L66 |
| unitNoModel | No model is installed. | – |
| unitModelsReadFailed | The models could not be read. | – |
| unitCellsNotDecided | Its number of cells is not decided yet: no unit of it can be created. | catalogue_repository.dart, `cellsAllowed` |
| unitNameLabel | Name | – |
| unitCellCountLabel | Number of cells | REQ L137 |
| unitCellCount | {count} cells (plural) | – |
| unitOptionsLabel | Hardware options | REQ L90 |
| unitOptionFitted / unitOptionNotFitted | Fitted / Not fitted | D44 (v) |
| unitOptionNameUnknown | Option without a name ({key}) | D43 (t) |
| unitChooseModel / unitChooseCount / unitChooseOption | Choose a model. / Choose a number of cells. / Choose fitted or not fitted. | D44 (v) |
| unitCreate | Create the unit | R4.4 |
| unitReadFailed | This unit could not be read. | D44 (e) |
| unitModelRetired | This model is no longer shipped by the application. | – |
| unitArchivedNotice | Archived on {date}: it is not on the home screen, and its history stays. | D40 (d) |
| unitInProgressNotice | A checklist is in progress on this unit. Until it is completed or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted. | D40 (f), D41 (a), D42 (a) |
| unitOptionsLine | Hardware options: {names} | – |
| unitCellsHeader | Cells | – |
| unitEnterCell | Enter the cell | D44 (w) |
| cellChange | Change the cell | REQ L179, D42 (e) |
| cellMadeOn / cellMadeUnknown | Made {date} / Manufacture date not entered | REQ L135 |
| cellInstalledOn / cellInstalledUnknown | Installed {date} / Installation date not entered | REQ L39 |
| cellRemovedOn | Removed {date} | REQ L39 |
| unitOpenCell | Open the cell | – |
| unitPositionSeveralCells | Several cells are installed at this position. Remove the ones that are no longer in the unit. | D40 (a) |
| unitPositionBeyondCount | This position is beyond the number of cells of the unit. | – |
| unitRemovedHeader | Removed cells | REQ L131 |
| unitCorrect | Correct the unit | D40 (f) |
| unitArchive / unitUnarchive | Archive the unit / Bring the unit back | D40 (d) |
| unitDelete | Delete the unit | D40 (d), R5.28 |
| unitDeleteNotOffered | A checklist is recorded on this unit: it can be archived, not deleted. | D40 (d) |
| unitDeleteQuestion / unitDeleteIrreversible / unitDeleteKeep | Delete this unit? / {name} and its cells are deleted. This cannot be undone. / Keep the unit | F4.5, F5.50 |
| unitArchivedTitle / unitNoArchived / unitArchivedOn / unitArchivedReadFailed | Archived units / No unit is archived. / Archived on {date} / The archived units could not be read. | D44 (j) |
| unitSave | Save the unit | R4.4 |
| unitEditArchivedNotice | This unit is archived: only its name can be corrected. | D44 (w) |
| unitCountBelowCell | A cell is installed at a position beyond this number of cells: remove it first. | map I, A6 |
| cellTitle / cellNewTitle | Cell / New cell | – |

## Where I left the map, and why
- **The bar:** `ScreenBar`, never `AppBar`.
  - The unit screen's title is "Unit", with the name in the body. A long name would make the bar too tall at 200%.
  - The creation screen keeps the stub's title "Add a unit" (`homeAddUnit`), which `test/ui/common/screen_bar_test.dart` asserts.
- **Writes and deletions:** `UnitWrites` and its hooks are replaced by `runWrite` and the `DiverDeletions` seam.
- **The cells on the unit screen:** I did not use one `UnitPositions` for the whole list, because it draws nothing for a cell without warnings and offers no target to open a cell. An empty position uses `UnitPositions([position])`. A cell gets its own row, then `CellAgeWarnings` in home mode, which is what `UnitPositions` draws under each cell. The reading order is the one D51 (f) asks for: position, then that cell's warnings.
- **Texts:**
  - "Yes"/"No" became "Fitted"/"Not fitted" (R4.4).
  - Refusals use the frame's `refusal*` texts instead of the map's section 5.6.
  - `unitModelUnknown` uses `homeModelNotReadable`.
  - `screenLoading` became `unitLoading`, and `formLeave*` became `unitFormLeave*` (my prefixes).
- **Map vs code:** the map said `FixedApplicationData` implements only `ApplicationData`. In the code it also implements `DiverData`. I found no line of `wave-3-for-h-and-i.md` that differs from the code.

## Decisions taken (engineering and presentation)
1. A name that is only spaces is stopped by the form, with the shared `refusalEmptyName` sentence. The repository still checks it.
2. Messages under a field are neutral (icon plus the normal text colour), never red.
3. The name field wraps (`maxLines: null`). On one line, a long name scrolled out of sight, and `screens_test` failed on it.
4. The keys of the model rows are `newUnitModel:<key>`, because the home screen already uses `model:<key>`.
5. The correction offers the unit's own number of cells even when the model no longer lists it.
6. After a deletion the unit screen closes. Archiving keeps the screen open.
7. A model with no `modelId` cannot be chosen. Only a test can build one.

## What I changed in tests that are not mine
- `test/navigation/app_navigation_test.dart`, `_takes`: added my five routes (`unitEdit`, `archivedUnits`, `cell`, `newCell`, `changeCell`) with their argument types. Without them, the test that the table equals `_takes` fails. No assertion was weakened.
- `test/ui/screens_test.dart`: no change needed; `_sampleArguments` already holds `CellRoute` and `PositionRoute`.

## Changes I need in files that are not mine
- **Task H (settings):**
  - "Archived units" calls `UnitsRoutes.openArchivedUnits(context)`.
  - The units list opens `AppNavigation.openUnit`.
  - "Create a unit" calls `AppNavigation.openNewUnit`.
- **`docs/content/app-texts.md`:** a content-drafter puts the 53 keys on the sheet (D40 (o)).
- **Optional:** the shared `FakeUnitsRepository` records only the names of `addUnit` and `correctUnit`. I extended it as `RecordingUnits` in `test/support/units_fixtures.dart`; that could later move into the shared fake.

## What I leave to the second implementer (I-2)
- **Routes:**
  - `UnitsRoutes.cell` (`CellRoute`) opens the stub `CellScreen(cellId)`.
  - `newCell` (`PositionRoute`) opens `NewCellScreen(unitId, position)`.
  - `changeCell` (`PositionRoute`) opens `ChangeCellScreen(unitId, position)`.
  - There are no `/cell/edit` or `/cell/remove` routes yet. A new argument class for the remove mode must go into `_sampleArguments` (`screens_test.dart`) and into `_arguments`/`_takes` (`app_navigation_test.dart`).
  - The unit screen opens them from the cell rows (`cell:<id>`, `removedCell:<id>`), from `enterCell:<p>` and from `changeCell:<p>`.
- **Helpers to reuse:**
  - `units_parts.dart`. For deleting a cell, pass `refusal:` to `outcomeText` to get `refusalText(..., deletingACell: true)`.
  - The pattern of `confirmUnitDeletion` in `unit_screen.dart`.
- **Texts already there:** `cellChange`, `cellMadeOn`, `cellMadeUnknown`, `cellInstalledOn`, `cellInstalledUnknown`, `cellRemovedOn`, `cellTitle`, `cellNewTitle`, `unitFormLeave*`, `unitLoading`.
- **Fixtures (`test/support/units_fixtures.dart`):**
  - `RecordingUnits`: extend it for `addCell`, `correctCell`, `changeCell`, whose arguments the shared fake does not keep.
  - `fixtureUnitWith`, `fixtureCellWith`, `fixtureUnitDetail`.
  - `fixtureFullUnitDetail`: unit 7, cells 71 to 78.
  - `fixtureArchivedUnitDetail`: unit 8, cell 81.
  - `fixtureUnitsData`, `FailingCatalogue`, `scrollTo`, `tapScrolled`, `typeScrolled`.
- **Cases:** the three stub cases in `units_cases.dart`, to replace.
- **The row test pattern:** in `unit_view_models_test.dart`, for `CellViewModel`.
- **Not started:** the `ManufactureDateField` widget.

## What wave 4 finds and must do
- The screens delete only through `context.read<DiverDeletions>()` (`UnitViewModel.delete`). Wave 4 swaps the implementation and no screen changes.
- A notification for a unit deleted meanwhile opens `/unit`, which says "This unit no longer exists."
- `openUnitFromNotification` uses `pushNamedAndRemoveUntil`. It removes a form without passing through its `PopScope`, so typed input would be lost without asking. This was kept for wave 4 (D51).
- The permission request comes with the first installation date entered, which is I-2's cell form.

## What I did not do
- The cell screens (I-2).
- The entries in H's settings.
- The content sheet of the texts.
- No device, no Android build.
- No advisor call.
- The scratch copy remains without its `.dart_tool` and `build` folders.

## Questions for Arnaud
None.
