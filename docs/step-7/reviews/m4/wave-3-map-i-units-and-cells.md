# Wave 3 of M4, part I: the units and the cells (map by a read-only planning agent)

I read the files the brief names, the wave-2 code in the three worktrees (E: `wf_44d224c3-b5c-2` at `d52f3a5`; D: `-1` at `95dcca7`; F: `-3` at `ce80116`), and the layer on `main` (`018d102`). I wrote no file and did not call the advisor. "REQ Lnn" means a line of REQUIREMENTS.md. "E:" means a path in E's worktree. `python3 -I tools/gate.py M4` on `main` prints "32 requirements, 13 not proven"; E's report says 12 once E is merged (CHK-01e proven).

---

## 1. What exists

### 1.1 The code my screens build on or change (on `main`)

- **Navigation.** `lib/navigation/app_navigation.dart` has one route, `AppRoutes.home = '/'` (L8-11). The table is `AppNavigation.screens` (L28-30), and `onGenerateRoute` builds a `MaterialPageRoute` with `settings` (L34-40), so a screen can read its arguments from `ModalRoute.of(context)!.settings.arguments`. The application always starts on home (L44-48). The `DisclaimerGate` sits above the navigator (D9).
- **Home.** `lib/ui/home/home_screen.dart`. The draft notice is the private `_DraftNotice` (L113-150): `Key('draftNotice')`, the `warning` style of `WarningLevelColours` (orange, D32) and the text `homeDraftNotice` (= TX8). The unit screen needs the same notice, so it must become a shared widget (section 7). `_inLanguage` (L64-70) picks a `LocalizedText` in the application's language, then in the file's default language. The unit and cell screens need the same function, also shared. `DataFailureView` is in `lib/ui/home/data_failure_view.dart`.
- **Date field.** `lib/widgets/date_field/date_field.dart`, `CalendarDateField` (L94-173):
  - It reads and writes **YYYY-MM-DD only** (`CalendarDate.parse`, L295). It refuses "2026-08" (`wrongShape`).
  - `allowEmpty` is required (D4).
  - `latest` (L146-152) is the latest date it accepts. A later date is refused with `DateFieldError.afterLatest` (L302), and the calendar's `lastDate` is `latest` (L340). So **D43 (s), "the date field offers no day after today", can be done by giving `latest: today`.**
  - `earliest` exists too.
  - The calendar falls back to `DateTime.now()` when the field holds no date (L335), clamped to `latest`. A widget test with a fixed "today" earlier than the machine's date still opens on `latest`.
  - **It cannot take a manufacture date without a day (CELL-22): part I needs a new field** (section 4.9).
- **`ManufactureDate`** (`lib/data/db/manufacture_date.dart`; E's `units_repository.dart` re-exports it): `.month(y, m)`, `.day(date)`, `tryParse` (YYYY-MM or YYYY-MM-DD; L43-56), `format()`, `day == null` for a month alone.
- **Theme.** `lib/theme/field_sizes.dart` (48 dp target, 8 dp gap, 24 dp between opposed actions; R1.1, R1.4, R1.5). `lib/theme/warning_level_colours.dart` (`info`, `warning`, `critical` styles with an icon each; R2.5).
- **Tests that must stay true or change:**
  - `test/navigation/app_navigation_test.dart` L12-14, "the home screen is the only screen of the shell", becomes false with the first new route. Its owner (G) rewrites it.
  - `test/ui/screens_test.dart`: `_screens` (L37-40) maps a name to a screen reached by `startApp`. Each screen runs in four themes with four guidelines and a 4.5:1 contrast check (L66-102). The 200% text loop (L104-128) covers only the disclaimer and home.
  - `test/support/app_fixtures.dart`: `FixedApplicationData` (L94-110) implements only `ApplicationData`. To reach my screens it must also implement `DiverData`.
  - `test/startup/draft_notice_test.dart` already starts the application on a real database with the shipped files (`startOnData`, `tester.runAsync`). That is the pattern for my end-to-end tests.
- **Texts.** Five `.arb` files. Every value is marked "Draft, not validated by Arnaud" in its `@description`; translations say "to be reviewed by independent agents" (`test/l10n/translation_drafts_test.dart` L35-50). `tools/check.sh` L134-141 fails when a key is missing in one language. The generated `app_localizations*.dart` files are not committed.

### 1.2 The wave-2 API that each of my screens calls (E, not merged)

Every write throws `DiverRefusedException(DiverRefusal)`, with a value and no text (E: `lib/data/repositories/diver_refusal.dart` L13-71, 14 values), a `StateError` when a row is gone, or a `LocalDatabaseException` on a failure of the database.

- **Access.** `DiverData.units()` (E: `lib/startup/application_data.dart` L80-92). The models offered at creation come from `ApplicationData.catalogue()` → `CatalogueRepository.shippedModels()` (E: `catalogue_repository.dart` L145-194). `CatalogueModel` has `modelId`, `cellsAllowed` (file order, empty when undecided), `cellsByDefault`, `hardwareOptions` (`List<NamedThing>`, each name a `Decided<LocalizedText>`) and `showsDraftNotice` (L39-102). Retired models are left out (L148), so `modelRetired` can only come from a race.
- **The interface `UnitsRepository`** (E: `units_repository.dart` L366-499):
  - `unit(unitId, today)` → `UnitDetail?` (L253-304):
    - `today: UnitToday`: a `UnitSummary` plus `positions`. Each `PositionToday(position, cells)` runs from 1 to `cellCount`, or further when a cell is installed beyond it. A position holds 0, 1, or 2+ cells (an old file).
    - `removedCells`, `checklistInProgress`, `hasRecordedChecklists`, `modelRetired`.
    - `cellCountsAllowed` (**sorted ascending**, L571) and `optionsAllowed` (`NamedOption`, name null when no file names it).
  - `cell(cellId, today)` → `CellDetail?` (L307-332):
    - `cell: CellView` (L119-182: `typeName` and `kind` are null when the type is no longer shipped; `installed` means no removal date);
    - `unit: UnitSummary` (`archived`, `showsDraftNotice`, `cellCount`);
    - `age: CellAgeToday?` and `dates: CellDatesToday?`, both **null for a removed cell**.
  - `cellTypesOffered()` → `List<CellTypeChoice>` (L335-359: `id`, `typeKey`, `name`, `kind`, all as the file decides). Every type is offered on every unit (R9, present behaviour).
  - Unit writes:
    - `addUnit(modelId, name, cellCount, hardwareOptions)` (L398);
    - `correctUnit(id, UnitCorrection(name?, cellCount?, hardwareOptions?))` (L408; layer L2037-2049: `runInProgress` only when the number of cells or the options change);
    - `deleteUnit` (L419);
    - `archiveUnit(id, date)` (L427);
    - `unarchiveUnit` (L430).
  - Cell writes:
    - `addCell(NewCell)` (L438);
    - `correctCell(id, cellTypeId:, position:, manufactureDate:, installationDate:)`, all four given whole (L449; layer L2203-2229);
    - `recordedChecklistsBefore(cellId, newDate)` (L460);
    - `setRemovalDate` and `clearRemovalDate` (L468, L474);
    - `changeCell(unitId, position, cellTypeId:, date:, manufactureDate?)` (L488).
  - `changes()`: a stream of `DataChange` with a `DataArea`: catalogue, units, cells, levels, settings, runs, cellNotifications.
- **The age of a cell** (E: `cell_age_today.dart`):
  - `CellAgeJudged` (L72-102) holds `warnings` (`ShownWarning`, with `atLeast` and `mayBeHigher`, L45-64), `notDecided` and `cannotJudge`.
  - `CellAgeNotJudged` (L107-113) means "could not be judged", never "no warning" (D43 (n)).
  - `CellDatesRead(CellAgeDates)` and `CellDatesNotRead` (L117-141).
  - `CellAgeDates.limits` is a list of `AgeLimitDates(levelKey, quantity, schedule)`, where the schedule is one of `AgeDated`, `AgeDatedLow`, `AgeNeverReached`, `AgeNoDate` or `AgeNotDated` (`lib/rules/cell_age.dart` L416-667).
  - An `AgeDated` gives `nearingFrom` and `reachedFrom`, each an `AgeDayGiven` or an `AgeDayNotDecided`; `nearingLevel` and `reachedLevel` (`AgeWarningLevel` with `mayBeHigher`, or `AgeLevelNotDecided`); and `editedByUser`.

### 1.3 Where the API seems to lack something (findings for the main session; E can still be corrected)

- **A1. A cell cannot be deleted.** Neither the layer nor the repository has `deleteCell` (grep: only `deleteUnit`, local_database.dart L2061). A cell entered by mistake, or a change of cell made by mistake, can only be "removed". The cell then stays in the history as a cell that never existed, and a mistaken change cannot be undone. My recommendation is in O13.
- **A2. Two orders for the numbers of cells.** `CatalogueModel.cellsAllowed` keeps the order of the file, while `UnitDetail.cellCountsAllowed` is sorted. Not a bug; the screens sort both ascending so that creation and correction look the same.
- **A3. No label for a level in its dates.** `AgeLimitDates` carries no displayable number or name. The cell screen labels a level by its `quantity` ("age from installation" or "from manufacture"). Two levels of one quantity on one type could not be told apart; no shipped file has that (CT1: LV1 and LV2; CT2: LV7 and LV8). It is acceptable for M4, and it keeps every domain number out of the screens.
- **A4. `CellDetail` has neither `checklistInProgress` nor "values point to this cell".** That fits D43 (r) ("the write is tried and the refusal shown"). The cell screen reads `unit(cell.unit.id, today)` as well when it wants the notice of a checklist in progress. No change is needed.
- **A5. The plausibility of a manufacture date.** No check refuses a manufacture date after the installation date (schema.drift L143-150 checks only the shape). See O11.
- **A6. One refusal for two situations.** `DiverRefusal.cellBeyondCount` covers both "a position beyond the count" (addCell, clearRemovalDate) and "a count below an installed position" (correctUnit). The screen picks the sentence from the call it made. No change is needed.

---

## 2. The requirements

The tests name each requirement beside its quoted sentence, as `test/data/db/units_cells_settings_test.dart` L141-148 does.

| ID | Sentence (REQ line) | Screen test that would prove it |
|---|---|---|
| PLAT-21 | L32: "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"." | Unit screen: `unit.showsDraftNotice` true → `Key('draftNotice')` with TX8; false → absent. Also on the shipped Sidewinder (a draft) through `startOnData`: create a unit, open it, find the notice. Also on the cell screen. |
| CHK-01b | L165: "Settings with the user's name, its owned CCR units and default one …" (quote "its owned CCR units") | Create a unit: `addUnit` is called with the model, name, number of cells and options chosen; the new unit's screen opens. H may also name it on the settings list. |
| CELL-04 | L137: "The number of cells is mostly defined by the model: the vast majority of CCR models have 3 O2 cells, but some models like the rEvo *can* have 5." | Create a unit: a model allowing only 3 shows "3 cells" and offers no choice; an invented model of 5 gives 5. |
| CELL-05a | L137: "The O2ptima CM exists with 3 or 4 cells: we support both, as both exist in the real world." | An invented model of 3 or 4 offers both (the README of M4 notes that the O2ptima sheet does not exist; an INVENTED fixture). |
| CELL-05b | L137: "The user chooses 3 or 4 cells when creating the unit," (first clause only; the fourth blank is CELL-05c, M5) | The diver taps "4 cells" → `addUnit(cellCount: 4)`; the unit screen shows positions 1 to 4. |
| CELL-06 | L138: "Some cells are galvanic, others are solid state sensors." | Cell form: both shipped types are listed with their kind. A second test, "present behaviour, not decided (R9)", checks that every type is offered on a unit of any model. |
| CELL-01 | L131: "Every cell has its own identity." | After a change, the unit screen shows the new cell at its position and the old one under "Removed cells"; each opens its own cell screen. |
| CELL-19 | L132: "Cells are changed one by one: we are not supposed to change all cells at the same time." | Change-cell screen: one position, one `changeCell` call; no screen action writes several positions. |
| CELL-20 | L133: "A cell does not change position and does not move to another unit, not in the first version …" | Cell form: no unit choice. A position correction on a cell that values point to shows the `valuesPointToCell` sentence and the cell is unchanged. |
| CELL-02 | L135: "A cell records its manufacture date as well as its installation date." | Cell form: both fields; `addCell` and `correctCell` receive both. |
| CELL-22 | L135: "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)." | Typing `2026-08` saves `ManufactureDate.month(2026, 8)` (not a day). The cell screen shows "2026-08". |
| CELL-24, CELL-25 | L135: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date," "and it stays as long as the date is empty." | Cell screen and unit screen of a cell with no manufacture date show the info. After a correction gives the date (change signal), the info is gone. D41 (m) asks for a screen test by name; G names them on home and I name them on these screens. |
| CELL-33 | L135: "A cell without an installation date gets a warning that says so." | Cell form saves with the installation date empty; the cell screen shows the info. |
| CHK-17 | L179: "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)." | Change-cell screen: the date field shows the fixed "today"; one tap → `changeCell(date: today)`. |
| CHK-18 | L179: "If no information are available, the user need to be able to input an approximate date for the last change date." | Cell form: a typed past installation date is saved, with no "approximate" mark (D40 (j)). The change screen takes a typed earlier date. |
| CELL-03 (optional) | L136: "A cell does not need to record which device reads it (controller or backup)." | The cell form has no such field. Already named by a layer test. |

Left to the others: CHK-19, CHK-44 and CHK-46 on home and in the scheduler (G, F); CELL-26 (the info colour) in G's widget; PLAT-11, PLAT-30, PLAT-31, CHK-01a, CHK-01c to f (H); CELL-07b and CELL-11c (H).

---

## 3. What the decisions already fix (quoted)

**D40 (decisions.md L48):**
- (a) "one installed cell per position of a unit"; "the number of cells of a unit compared with its INSTALLED cells only".
- (c) "With one unit, it is the default."
- (d) "A unit with no checklist recorded can be deleted. A unit with recorded checklists can only be archived: it leaves the home screen, its history stays."
- (e) "Changing a cell is one transaction: the cell in place gets its removal date and the new cell its installation date, the same day, today by default, and the diver can type another date."
- (f) "The dates of a cell can always be corrected. Its type and its position can be corrected only while no recorded value points to the cell; after that the cell is changed, not corrected. The name of a unit can always be corrected; its number of cells and its hardware options only within what its model allows. While a checklist is in progress on a unit, the type and the position of its cells, its number of cells and its options cannot be changed: the application says to complete or cancel the checklist first."
- (g) "The correction is allowed and changes no record; before it is saved, the application says how many recorded checklists hold values of that cell dated before the new date."
- (j) "No "approximate" mark on a date: the diver types an approximate date as a date."
- (k) "A warning that means "at least" its level is shown as such. A plain "not judged" … is not shown on the home screen: it is on the screen of the cell, as "not decided yet"."
- (l) "A touch on a notification opens the unit of the cell"; "The permission is asked when the first notification would be scheduled, after one sentence of explanation".
- (o) every new text is a draft, and a `content-drafter` puts it on the sheet.
- (p) present behaviour on open questions is tested as "present behaviour, not decided".

**D41 (L49):**
- (a) "While a checklist is in progress on a unit, no cell of that unit gets a removal date and no installed cell is added to it".
- (b) "Two cells of one position never overlap in time … with a refusal that a screen can explain".
- (m) the screen tests by name (listed above).
- (n) "A unit whose only checklist is in progress … deleting it is refused because a checklist is in progress".

**D42 (L50):**
- (a) delete with a checklist in progress → `runInProgress`.
- (b) a cell without an installation date is not compared for overlap (R2).
- (d) the edit of a level only through `LevelEditor`.
- (e) "Changing a cell of an archived unit is not offered by any screen of M4".

**D43 (L51):**
- (l) installed means "a cell with no removal date".
- (m) one typed exception.
- (n) never "no warning" when the file cannot be built.
- (o) the neutral "cannot be judged", "with no colour of a level: the home screen must not look clean".
- (p) the provider in `lib/app.dart` is added by wave 3.
- (q) "The name of a unit that is empty once its spaces are cut is refused".
- (r) "the write is tried and the refusal shown".
- (s) "the date field of wave 3 offers no day after today".
- (t) "A model whose body can no longer be read has no name and no option names, and shows the draft notice".
- (z) the cells of an archived unit are treated as removed by the scheduler.
- (ag) "The screens import the repositories, never the layer".
- Not decided: R9 and R10 ("warns nothing for a unit whose cells are not entered").

**Earlier rows:** D3 (8 dp gap); D4 (whether a date field may be empty is its parameter); D9 (the disclaimer above everything); D32 (the notice "with the colours of a warning (orange), red being kept for critical warnings"); D2 (a number shown back in a field has no thousands separator; not used here).

**Interface research (docs/step-5/research/uiux.md):**
- R1.1, 48×48 dp (L188); R1.4, 8 dp (L194).
- R1.5 (L196): "Two actions with opposite outcomes (… a tick and anything that discards data) are never side by side at the minimum spacing: they are on separate full-width rows, or at least 24 dp apart."
- R1.6 (L198): no function reached only by a gesture ("no swipe … to delete something").
- R1.7 (L201): every touch answers at once.
- R2.5 and R3.21: each level has its own icon, word and colour (G's widget).
- R3.5 (L488): "Labels are always visible". R3.7 (L490): "An optional value is marked "optional"". R3.18 (L501): checks when the field loses focus.
- R3.19 (L502): shown in place, never only in a toast or snackbar.
- R4.4 (L550): buttons named after their outcome, never "OK", "Yes" or "No". Findings F4.5 and F5.50 (L523, L708): a destructive action is announced and confirmed and is never the default button.
- R5.28 (L757): "the red of "critical" is not reused for decoration or for a neutral "delete"".
- R6.12 (L1028): ask the permission "from a user action that makes the reason obvious (for example the first time a cell's installation date is entered …)".
- R6.16 (L1032): "Tapping the cell end-of-life notification opens the screen of that unit's cells."
- R8.9 (the four guidelines); R8.13 (200%); R8.14 (`Scaffold` and `SafeArea`); R8.15 (`PopScope`).

**Where two decisions meet badly, or one cannot be done as written:**
1. D43 (s) can be done with `latest`, but **only for full dates**. No field exists for a manufacture date without a day; I add one (4.9).
2. D40 (f), "the dates of a cell can **always** be corrected", has three limits in the layer:
   - D41 (b) (an overlap refuses);
   - `removalBeforeInstallation`;
   - D42 (e) says nothing about corrections on an archived unit.

   I read "always" as "whatever values point to the cell". The screens offer date corrections on an archived unit too (O6).
3. D40 (g), "says how many … before it is saved", does not say whether "0" is said. See O8.

---

## 4. The screens

All screens are built with `Scaffold` and `SafeArea` (R8.14). They import `lib/data/repositories/*`, never `lib/data/db` (D43 (ag)). Every control is at least 48 dp, with 8 dp between two (R1.1, R1.4). There is no swipe, long press or hidden gesture (R1.6). Each screen has a view model created by its route, `ChangeNotifierProvider` scoped to the route (6).

The route names below are my proposal; G owns the table (7). Arguments are typed records passed in `RouteSettings.arguments`.

**Common states of a reading screen (4.2, 4.3, 4.8):**
- Loading: a progress indicator with `screenLoading`.
- Failure of the data (`ApplicationDataException`, or any error of a read, logged by type only, D7): `DataFailureView`.
- Gone (`null` from `unit()` or `cell()`, or a `StateError` on a write): `unitGone` / `cellGone` with a "Back" button.

**Common handling of a write (every form and action):**
- One write at a time: the button shows its busy state and ignores taps until the write returns (R1.7, P10).
- On `DiverRefusedException`, the refusal's sentence (5.6) appears in place under the button that caused it, in the normal text colour with a neutral icon, never a level colour (R5.28, R3.19), and is announced as a live region. Nothing changes on screen.
- On `StateError`: "no longer exists".
- On any other error: `writeFailed`, logged by type.
- The reading screens reload on the change signal, so a successful write needs no manual refresh.

### 4.1 Create a unit — `/units/new` (no argument)

- **Reads:** `ApplicationData.catalogue().shippedModels()` once, and `DiverData.units()`.
- **Empty:** no shipped model → `unitNoModel`.
- **Fields, top to bottom:**
  1. **Model** (mandatory): a radio list of the shipped models in catalogue order.
     - Each row shows the model name (`_inLanguage`; `homeNameNotDecided` when undecided).
     - Under a model with `showsDraftNotice`, the shared draft notice (TX8, D32; O3).
     - A model whose `cellsAllowed` is empty is shown disabled with `unitCellsNotDecided` and cannot be chosen.
     - With one choosable model, it is selected.
  2. **Name** (mandatory, R3.7): a text field, empty at start. It is passed **as typed** (D43 (q); the screen does not trim). A name empty once its spaces are cut shows `refusalEmptyName` in place when the field loses focus (R3.18), and the repository refuses it again.
  3. **Number of cells** (mandatory), shown once a model is chosen:
     - one allowed number → plain text "{n} cells", no control;
     - several → radio choices sorted ascending, with `cellsByDefault` selected when it is in the list (O4).
  4. **Hardware options**, shown only when the model has some: one row per option with its name (or `homeNameNotDecided`) and an explicit Yes/No answer, **unanswered at start** (O5).
- **Action:** `unitCreate`, "Create the unit" (R4.4).
  - An unfilled mandatory field shows its message in place, under that field.
  - Then `addUnit(...)`.
  - On success: `pushReplacementNamed('/unit', arguments: id)`.
- **Refusals:** `modelRetired`, `cellCountNotAllowed`, `optionNotOfModel`, `emptyName`, `textNotStorable`.
- **Back** with unsaved input: see O9.
- **After creation:** nothing asks for the cells. The unit screen shows its empty positions, each with "Enter the cell" (R10, present behaviour). The first unit becomes the default by the layer's rule (D40 (c)); the screen does nothing for it.
- **Never:** a model that is not offered by the catalogue, a number the model does not allow, a pre-ticked option.

### 4.2 The screen of a unit — `/unit` (argument: `int unitId`)

- **Reads:** `unit(unitId, today)`, again on `changes()` (areas units, cells, levels, catalogue, runs) and on G's change of day.
- **Title:** the unit's name. Body: one `ListView`, top to bottom:
  1. **Draft notice** (shared widget, `Key('draftNotice')`, TX8) when `unit.showsDraftNotice` (PLAT-21, D32, D43 (t)).
  2. **Archived notice** (neutral) when `unit.archived`: `unitArchivedNotice` with the date, and the button `unitUnarchive`.
  3. **Checklist in progress** (neutral) when `checklistInProgress`: `unitInProgressNotice`.
  4. **Model line:** the model name (`homeNameNotDecided`; `unitModelUnknown` when `modelName` is null), `unitCellCount` ("{n} cells"). Under it, `unitModelRetired` when `modelRetired`, and the options the unit has ("Hardware options: a, b", with `unitOptionNameUnknown` for a null name), or nothing when none.
  5. **Header "Cells"**, then one block per `PositionToday`, in order:
     - a header "Position {p}";
     - **empty** → `unitPositionEmpty` ("No cell entered"), with **no warning and no colour** (R10, present behaviour, not decided), and the button `unitEnterCell` → `/cell/new` (`unitId`, `position`). Not on an archived unit (O6).
     - **one cell** → a tappable row (→ `/cell`) with the type name, "Made {manufacture}" or `cellDateNone`, and "Installed {installation}" or `cellDateNone`. Under it, G's age widget in **unit mode**: warnings in their level colour with "at least", `cannotJudge` as the neutral "cannot be judged", `CellAgeNotJudged` neutral; `notDecided` not shown (O7). Then the button `cellChange` → `/cell/change` (`unitId`, `position`), not on an archived unit (D42 (e)).
     - **two or more cells** → each cell as above, then `unitPositionSeveralCells` (neutral). "Change the cell" writes `changeCell`, which removes every cell installed there (layer L2244-2246).
     - **position beyond `cellCount`** → the cell as above, then `unitPositionBeyondCount` (neutral).
  6. **Header "Removed cells"**, only when `removedCells` is not empty: one row per cell with "Position {p}", the type name and "Installed {date} – Removed {date}". Tap → `/cell`.
  7. **Actions**, each on its own full-width row (R1.5), at the end of the list (O10):
     - `unitCorrect` → `/unit/edit`;
     - `unitArchive` (not archived) or `unitUnarchive` (archived);
     - `unitDelete`, last, separated by 24 dp, offered only when `!hasRecordedChecklists`. When the unit has records, the line `unitDeleteNotOffered` stands in its place (D40 (d)).
- **Archive:** no confirmation, because bringing the unit back undoes it (F5.50 applies to actions that are not easily reversed). `archiveUnit(id, today)`. The screen stays, now showing the archived notice. Refusal: `runInProgress`.
- **Bring back:** `unarchiveUnit(id)`, with no refusal.
- **Delete:** a confirmation dialog:
  - question `unitDeleteQuestion` ("Delete the unit {name} and its cells?") and `unitDeleteIrreversible`;
  - buttons `unitDeleteConfirm` ("Delete the unit") and `unitDeleteKeep` ("Keep the unit");
  - **no default button, no red** (R4.4, R5.28, F4.5, F5.50); a tap outside or Back keeps the unit;
  - then the write goes through `UnitWrites.deleteUnit` (section 7, wave 4);
  - on success: `popUntil` home;
  - refusals: `runInProgress`, then `recordedRuns` (a race: the screen reloads).
- **Listens to:** `changes()` and the change of day. **Never:** a change of cell on an archived unit (D42 (e)); a swipe; a list of checklists (M5 and later).

### 4.3 The screen of a cell — `/cell` (argument: `int cellId`)

- **Reads:** `cell(cellId, today)`, reloaded like the unit screen.
- **Title:** `cellTitle` ("Cell at position {p}"); subtitle: the unit's name.
- **Body:**
  1. Draft notice when `unit.showsDraftNotice` (O3).
  2. When removed: `cellRemovedNotice` ("Removed on {date}."). The age and date sections are not shown, because a removed cell is not judged (E's report, "Where I left the map").
  3. **Type:** the type name (`cellTypeNotShipped` when `typeName` is null; `homeNameNotDecided` when undecided), and its kind (`cellKindGalvanic`, `cellKindSolidState`, `cellKindNotDecided`).
  4. **Dates:** manufacture (as `format()` gives it, `2026-08` or `2026-08-14`), installation, removal; `cellDateNone` for each one missing.
  5. **Age today** (installed only): G's widget in **cell mode**: the warnings as in unit mode, **plus** `notDecided` as "not decided yet" (D40 (k)); `cannotJudge` and `CellAgeNotJudged` neutral. With no entry at all: `cellNoAgeWarning`.
  6. **Dates of the age limits** (installed only), from `dates`:
     - `CellDatesNotRead` → `cellDatesNotRead`.
     - `notDated` → `cellDatesTypeUnknown`.
     - Else one block per `AgeLimitDates`, headed `cellAgeFromInstallation` or `cellAgeFromManufacture` (by `quantity`), with `levelEdited` ("Edited by you", H's key) when `editedByUser`.
     - **`AgeDated`:**
       - when `nearingFrom` is given, the line "{level word} from {day}" (`cellDatesFrom`);
       - the line "{level word} from {day}" for `reachedFrom`;
       - "at least {level word}" (`cellDatesAtLeast`) when `mayBeHigher` is not empty;
       - `AgeDayNotDecided` → "{level word}: day not decided yet" (`cellDatesDayNotDecided`);
       - `AgeLevelNotDecided` → `cellDatesLevelNotDecided`;
       - `AgeDayGiven(null)` → `cellDatesNoDay`.
     - `AgeDatedLow` → "{level word} until {day}" (`cellDatesUntil`; no shipped file reaches it).
     - `AgeNeverReached` → `cellDatesNoDay`.
     - `AgeNoDate` → `cellDatesNoStartInstallation` or `cellDatesNoStartManufacture`.
     - `AgeNotDated`: a question → G's "not decided yet"; a reason → G's "cannot be judged".
     - The level words, icons and colours come from G's widget. Each line carries the icon and word of its level (R2.5). The screen holds no number of months and no level.
  7. **Actions**, each on its own full-width row:
     - installed: `cellCorrect` → `/cell/edit`; `cellChange` → `/cell/change` (not on an archived unit); `cellRemove` → `/cell/remove` (not on an archived unit);
     - removed: `cellCorrect` (its dates and type); `cellCorrectRemoval` → `/cell/remove` in correction mode; `cellNotRemoved` → a confirmation dialog, then `clearRemovalDate`, with refusals `runInProgress`, `secondInstalledCell`, `cellBeyondCount`, `cellsOverlap`.
- **Never:** a unit choice (CELL-20); a removed cell with warnings.

### 4.4 A cell, new or corrected — `/cell/new` (`unitId`, `position`) and `/cell/edit` (`cellId`)

- **Reads:** once at opening: `cellTypesOffered()`, and `unit(unitId, today)` or `cell(cellId, today)`. **A change signal does not reset the fields** (it would erase the typing); a row gone at saving is "no longer exists".
- **Title:** `cellNewTitle` or `cellCorrectTitle` ("… at position {p}").
- **Fields:**
  1. **Position.** New: plain text (from the argument). Correction: a choice among 1 to `cellCount`, with the current position selected (D40 (f); correcting the position is tried and may be refused).
  2. **Type** (mandatory): a radio list of `cellTypesOffered()`, each with its name and kind (CELL-06).
     - **New: nothing selected** (O12).
     - Correction: the current type is selected. When it is not offered (retired), it appears as an extra selected row with `cellTypeNotShipped`, and choosing another type is allowed.
     - Nothing offered → `cellNoTypeOffered`, and saving is impossible.
  3. **Manufacture date** (marked "optional", R3.7): the new `ManufactureDateField` (4.9), empty allowed, not after the current month or today.
  4. **Installation date** (optional): `CalendarDateField(allowEmpty: true, latest: today)`, **empty at start** for a new cell (O14).
- **Action:** `cellSave` ("Save the cell").
  - Field errors are shown in place first, and the type must be chosen (`cellChooseType`).
  - New: `addCell(NewCell(...))`. Refusals: `cellTypeNotOffered`, `cellBeyondCount`, `runInProgress`, `secondInstalledCell`, `cellsOverlap`.
  - Correction: when the installation date changed to a non-empty date, first `n = recordedChecklistsBefore(cellId, newDate)`. When n > 0 (O8), a dialog:
    - `cellRecordedBefore` with n and the date, and `cellRecordsUnchanged`;
    - buttons `cellSaveNewDate` and `cellBackToForm`;
    - no default button.

    Then `correctCell` with all four fields (unchanged ones given as read). Refusals: `cellTypeNotOffered`, `valuesPointToCell`, `runInProgress`, `cellBeyondCount`, `secondInstalledCell`, `removalBeforeInstallation`, `cellsOverlap`.
  - On success: pop to the screen it came from.
- A manufacture date after the installation date: O11.

### 4.5 Change a cell — `/cell/change` (`unitId`, `position`)

- **Reads:** `unit(unitId, today)` once, for the cell(s) at the position.
- Shows the cell in place (type, installed date) and `cellChangeExplanation`.
- **Fields:**
  1. **Date of the change** (mandatory): `CalendarDateField(allowEmpty: false, value: today, latest: today, earliest: installation date of the cell in place when it has one)` (CHK-17, D40 (e), D43 (s)). The field limit is the immediate check, and the refusal stays as the backstop. Another past date is typed (CHK-18).
  2. **Type of the new cell** (mandatory): preselected with the type of the cell in place when it is offered, else nothing (O12).
  3. **Manufacture date of the new cell** (optional): `ManufactureDateField`.
- **Action:** `cellChangeConfirm` ("Change the cell"). The form itself is the confirmation: it says what will be written; no extra dialog.
  - `UnitWrites.changeCell(...)`. Refusals: `cellTypeNotOffered`, `cellBeyondCount`, `runInProgress` (D41 (a)), `removalBeforeInstallation`, `cellsOverlap`.
  - On success: pop back to the unit screen, which shows the new cell at its position and the old one under "Removed cells" (O15).
- **Never:** offered on an archived unit (D42 (e)) or on an empty position.

### 4.6 Remove a cell, or correct its removal date — `/cell/remove` (`cellId`, `mode`)

- One field, `CalendarDateField(allowEmpty: false, value: today` (or the current removal date in correction mode)`, latest: today, earliest: installation date)`, and one button: `cellRemoveConfirm` or `cellSaveRemovalDate`.
- `setRemovalDate`. Refusals: `runInProgress`, `removalBeforeInstallation`, `cellsOverlap`.
- This is how a unit goes from 4 cells back to 3 (remove the 4th, then correct the unit). Not offered on an archived unit.

### 4.7 Correct a unit — `/unit/edit` (`unitId`)

- **Name** (mandatory, prefilled as stored).
- **Number of cells:** a choice of `cellCountsAllowed`, shown only when there are several.
- **Options:** one Yes/No row per `optionsAllowed`, prefilled.
- **No model field** (no API; the model does not change).
- **Action:** `unitSave` → `correctUnit(UnitCorrection(...))` with **only the fields that changed** (null for the rest). Otherwise a name-only change is refused while a checklist is in progress (layer L2042-2043).
- Refusals: `emptyName`, `textNotStorable`, `cellCountNotAllowed`, `optionNotOfModel`, `runInProgress`, `cellBeyondCount` (sentence `refusalCountBelowCell`).

### 4.8 Archived units — `/units/archived` (no argument)

- `archivedUnits()`, reloaded on changes. Each row shows the name, the model and "Archived on {date}"; tap → `/unit`.
- Empty → `unitNoArchived`.
- Where its entry sits: section 7 (H's settings, O16).

### 4.9 `ManufactureDateField` (new widget, `lib/widgets/manufacture_date_field/`)

- It takes `YYYY-MM` or `YYYY-MM-DD` (`ManufactureDate.tryParse`), with a "YYYY-MM or YYYY-MM-DD" hint, and `allowEmpty`.
- `latest: CalendarDate`: a day after `latest` is refused, and a month after the month of `latest` is refused.
- Its calendar button picks a full day; the diver deletes "-DD" to keep the month only.
- It reports a sealed result like `CalendarDateField` (`Parsed(ManufactureDate?)` or `Refused(reason)`), with the same rules: errors shown when the field loses focus (R3.18), and the controlled-value contract of `date_field.dart` L59-75.
- Its own tests go in `test/widgets/manufacture_date_field/`.

---

## 5. The texts

Every text is a draft (D40 (o)). Keys are mine to propose. Kind (a) is a label or sentence that states no diving fact; the main session decides the words. Kind (b) states something about cells, limits or what to do, and carries its source.

**TX of the sheet used:** TX8 (`homeDraftNotice`, on the unit and cell screens and under a draft model at creation). TX13 appears automatically on a broken part. No other TX.

### 5.1 Shared or general

| Key | English | Where | Kind |
|---|---|---|---|
| screenLoading | "Loading…" | every reading screen | a |
| writeFailed | "The change could not be saved." | a write that failed | a |
| unitGone | "This unit no longer exists." | unit, forms | a |
| cellGone | "This cell no longer exists." | cell, forms | a |
| formLeaveQuestion | "Leave without saving?" | Back on a changed form (O9) | a |
| formLeave / formStay | "Leave without saving" / "Back to the form" | that dialog | a |
| optionalMark | "Optional" | beside optional fields (R3.7) | a |
| dateFieldCalendar | "Open the calendar" | date fields | a |
| dateErrorEmpty | "Write a date." | date fields | a |
| dateErrorShape | "Write the date as YYYY-MM-DD." | date fields | a |
| dateErrorYear | "This year cannot be written." | date fields | a |
| dateErrorMonth | "The month is from 01 to 12." | date fields | a |
| dateErrorDay | "This day does not exist in that month." | date fields | a |
| dateErrorBefore | "This date comes before {date}." | date fields with an `earliest` | a |
| dateErrorAfterToday | "This date is after today." | date fields (D43 (s)) | a |
| manufactureHint | "YYYY-MM or YYYY-MM-DD" | manufacture field | a |
| manufactureErrorShape | "Write the date as YYYY-MM or YYYY-MM-DD." | manufacture field | a |
| manufactureErrorAfter | "This date is after today." | manufacture field | a |

### 5.2 Creating and correcting a unit

| Key | English | Where | Kind |
|---|---|---|---|
| unitNewTitle | "New unit" | 4.1 title | a |
| unitNoModel | "No model is installed." | 4.1 empty | a |
| unitModelLabel | "Model" | 4.1 | a |
| unitCellsNotDecided | "Its number of cells is not decided yet: no unit of it can be created." | 4.1, model not choosable | a (source: catalogue_repository.dart L65-67) |
| unitNameLabel | "Name" | 4.1, 4.7 | a |
| unitCellCountLabel | "Number of cells" | 4.1, 4.7 | a |
| unitCellCount | "{count, plural, =1{1 cell} other{{count} cells}}" | 4.1, 4.2 | a |
| unitOptionsLabel | "Hardware options" | 4.1, 4.2, 4.7 | a |
| unitOptionYes / unitOptionNo | "Yes" / "No" | each option (an answer to a statement, not a button: R4.4 is kept) | a |
| unitOptionNameUnknown | "Option without a name ({key})" | an option whose name no file gives (D43 (t)) | a |
| unitAnswerOption | "Answer for each option." | 4.1, unanswered option (O5) | a |
| unitChooseModel / unitChooseCount | "Choose a model." / "Choose a number of cells." | 4.1 | a |
| unitCreate | "Create the unit" | 4.1 | a |
| unitEditTitle | "Correct the unit" | 4.7 | a |
| unitSave | "Save the unit" | 4.7 | a |

### 5.3 The screen of a unit

| Key | English | Where | Kind |
|---|---|---|---|
| unitModelUnknown | "Model not known" | 4.2, no body (D43 (t)) | a |
| unitModelRetired | "This model is no longer shipped by the application." | 4.2 | a |
| unitArchivedNotice | "Archived on {date}. It is not on the home screen; its history stays." | 4.2 | a (source D40 (d)) |
| unitInProgressNotice | "A checklist is in progress on this unit. Complete, abort or cancel it before you change its cells, its number of cells or its options." | 4.2 | a (source D40 (f), D41 (a); REQ L168 "completed, aborted or cancelled") |
| unitCellsHeader | "Cells" | 4.2 | a |
| unitPosition | "Position {position}" | 4.2 | a |
| unitPositionEmpty | "No cell entered" | 4.2, empty position (R10, present behaviour) | a |
| unitEnterCell | "Enter the cell" | 4.2 | a |
| unitPositionSeveralCells | "Several cells are installed at this position. Remove the ones that are no longer in the unit." | 4.2 | a (source D40 (a)) |
| unitPositionBeyondCount | "This position is beyond the number of cells of the unit." | 4.2 | a |
| cellInstalledOn / cellMadeOn | "Installed {date}" / "Made {date}" | rows | a |
| unitRemovedHeader | "Removed cells" | 4.2 | a |
| unitRemovedRow | "Position {position}: installed {installed}, removed {removed}" | 4.2 | a |
| unitCorrect | "Correct the unit" | 4.2 | a |
| unitArchive / unitUnarchive | "Archive the unit" / "Bring the unit back" | 4.2 | a |
| unitDelete | "Delete the unit" | 4.2 | a |
| unitDeleteNotOffered | "A checklist is recorded on this unit: it can be archived, not deleted." | 4.2 | a (source D40 (d)) |
| unitDeleteQuestion | "Delete the unit {name} and its cells?" | dialog | a |
| unitDeleteIrreversible | "This cannot be undone." | dialog (F5.50) | a |
| unitDeleteConfirm / unitDeleteKeep | "Delete the unit" / "Keep the unit" | dialog | a |
| unitArchivedTitle | "Archived units" | 4.8 | a |
| unitNoArchived | "No unit is archived." | 4.8 | a |

### 5.4 The screen of a cell and its forms

| Key | English | Where | Kind |
|---|---|---|---|
| cellTitle | "Cell at position {position}" | 4.3 | a |
| cellTypeLabel | "Type" | 4.3, 4.4, 4.5 | a |
| cellKindGalvanic / cellKindSolidState | "Galvanic" / "Solid state sensor" | type rows | b (source REQ L138, "Some cells are galvanic, others are solid state sensors.") |
| cellKindNotDecided | "Kind not decided yet" | type rows | a |
| cellTypeNotShipped | "Type no longer shipped by the application" | 4.3, 4.4 | a |
| cellNoTypeOffered | "No cell type is offered." | 4.4 | a |
| cellManufactureLabel / cellInstallationLabel / cellRemovalLabel | "Manufacture date" / "Installation date" / "Removal date" | 4.3 to 4.6 | a (REQ L135 words) |
| cellDateNone | "No date" | 4.2, 4.3 | a |
| cellRemovedNotice | "Removed on {date}." | 4.3 | a |
| cellAgeHeader | "Age today" | 4.3 | a |
| cellNoAgeWarning | "No age warning today." | 4.3, no entry at all | b (it states the judgement of the rules: source D40 (k), D43 (k); shown only for `CellAgeJudged` with three empty lists, never for `CellAgeNotJudged`, D43 (n)) |
| cellDatesHeader | "Dates of the age limits" | 4.3 | a |
| cellAgeFromInstallation / cellAgeFromManufacture | "Age from installation" / "Age from manufacture" | 4.3 | b (source REQ L179 "the three age limits (installation, manufacture, solid state)", L146-147) |
| cellDatesFrom | "{level} from {date}" | 4.3 | a (the level word is G's) |
| cellDatesAtLeast | "At least {level} from {date}" | 4.3 | b (source D37 (c), D40 (k); G's "at least" form should be the same words) |
| cellDatesUntil | "{level} until {date}" | 4.3 | a |
| cellDatesDayNotDecided | "{level}: day not decided yet" | 4.3 | a |
| cellDatesLevelNotDecided | "Level not decided yet" | 4.3 | a |
| cellDatesNoDay | "No day" | 4.3 | a |
| cellDatesNoStartInstallation / …Manufacture | "No installation date: nothing to count from." / "No manufacture date: nothing to count from." | 4.3 | a |
| cellDatesNotRead | "The dates cannot be read." | 4.3 | a |
| cellDatesTypeUnknown | "The type of this cell is no longer shipped: its age limits cannot be dated." | 4.3 | a |
| cellCorrect | "Correct the cell" | 4.3 | a |
| cellChange | "Change the cell" | 4.2, 4.3 | a (REQ L179 "changed the O2 cells") |
| cellRemove | "Remove the cell without a replacement" | 4.3 | a |
| cellCorrectRemoval | "Correct the removal date" | 4.3 | a |
| cellNotRemoved | "It was not removed" | 4.3 | a |
| cellNotRemovedQuestion / cellNotRemovedConfirm | "Put the cell back as installed?" / "Put it back" | dialog | a |
| cellNewTitle / cellCorrectTitle | "New cell at position {position}" / "Correct the cell at position {position}" | 4.4 | a |
| cellPositionLabel | "Position" | 4.4 | a |
| cellChooseType | "Choose a type." | 4.4, 4.5 | a |
| cellSave | "Save the cell" | 4.4 | a |
| cellRecordedBefore | "{count, plural, =1{1 recorded checklist holds values of this cell dated before {date}.} other{{count} recorded checklists hold values of this cell dated before {date}.}}" | 4.4 dialog | a (source D40 (g)) |
| cellRecordsUnchanged | "They are not changed." | 4.4 dialog | a (source D40 (g) "changes no record") |
| cellSaveNewDate / cellBackToForm | "Save the new date" / "Back to the cell" | 4.4 dialog | a |
| cellManufactureAfterInstallation | "The manufacture date comes after the installation date." | 4.4 (only if O11 is taken) | a |
| cellChangeTitle | "Change the cell at position {position}" | 4.5 | a |
| cellInPlace | "Cell in place" | 4.5 | a |
| cellChangeExplanation | "The cell in place is recorded as removed on this date, and the new cell as installed on the same date." | 4.5 | a (source D40 (e)) |
| cellChangeDateLabel | "Date of the change" | 4.5 | a |
| cellNewTypeLabel / cellNewManufactureLabel | "Type of the new cell" / "Manufacture date of the new cell" | 4.5 | a |
| cellChangeConfirm | "Change the cell" | 4.5 | a |
| cellRemoveTitle / cellRemoveConfirm / cellSaveRemovalDate | "Remove the cell" / "Remove the cell" / "Save the removal date" | 4.6 | a |

### 5.5 What the shared widgets of G and H give (not mine)

- G: the level words, the warning sentences, "at least", "not decided yet", "cannot be judged".
- H: `levelEdited` ("Edited by you") and the `archivedUnit` sentence of the default unit.

### 5.6 The sentences of the refusals (`DiverRefusal`, an exhaustive `switch` with no default)

| Value | Screens | English (key `refusal…`) | Kind |
|---|---|---|---|
| runInProgress | 4.2 (archive, delete), 4.4, 4.5, 4.6, 4.7, not removed | "A checklist is in progress on this unit. Complete, abort or cancel it first." | a (D40 (f), D41 (a), D42 (a); REQ L168) |
| valuesPointToCell | 4.4 correction | "Recorded checklists hold values of this cell: its type and its position cannot be corrected. If another cell was put in, change the cell instead." | a (D40 (f) "after that the cell is changed, not corrected") |
| recordedRuns | 4.2 delete | "A checklist is recorded on this unit: it cannot be deleted. Archive it instead." | a (D40 (d)) |
| archivedUnit | H's settings only | H writes it | a |
| secondInstalledCell | 4.4, not removed | "Another cell is installed at this position. Change the cell, or remove the other one first." | a (D40 (a)) |
| cellBeyondCount | 4.4, not removed (position) | "This position is beyond the number of cells of the unit." | a |
| cellBeyondCount | 4.7 (count) | "A cell is installed at a position beyond this number of cells. Remove it first." | a |
| removalBeforeInstallation | 4.4, 4.6 | "The removal date comes before the installation date of the cell." | a |
| removalBeforeInstallation | 4.5 | "The date of the change comes before the installation date of the cell in place." | a |
| cellsOverlap | 4.4, 4.5, 4.6, not removed | "Another cell of this position was installed on that date. Check the dates of the cells of this position." | a (D41 (b)) |
| emptyName | 4.1, 4.7 | "Write a name." | a (D43 (q)) |
| textNotStorable | 4.1, 4.7 | "This name holds a character that cannot be saved." | a |
| cellCountNotAllowed | 4.1, 4.7 | "The model does not allow this number of cells." | a |
| optionNotOfModel | 4.1, 4.7 | "This option is not one of the model." | a |
| modelRetired | 4.1 | "This model is no longer shipped by the application: no unit of it can be created." | a |
| cellTypeNotOffered | 4.4, 4.5 | "This cell type is no longer shipped by the application." | a |

**No sentence of mine states a value, a limit, a duration or an advice on diving.** The two kind-(b) labels quote REQ L138 and L179.

---

## 6. The view models and the tests

### 6.1 View models

All under `lib/ui/units/` and `lib/ui/cells/`. Each is a `ChangeNotifier`, and each takes:
- `Future<UnitsRepository>` (from `DiverData.units()`);
- G's `Today` (the current `CalendarDate` and its change of day);
- the `UnitWrites` seam (7);
- an `AppLog`.

| View model | What it holds |
|---|---|
| `CreateUnitViewModel` | models, selection, name, count, option answers, busy, refusal, `created` id |
| `UnitViewModel(unitId)` | status (loading, ready, gone, failed), `UnitDetail`, busy, refusal; `archive()`, `unarchive()`, `delete()` |
| `CellViewModel(cellId)` | status, `CellDetail` |
| `CellFormViewModel.newCell(unitId, position)` / `.correct(cellId)` | types, fields with their results, `save()`, which returns `NeedsConfirmation(count, date)` or a write outcome, then `confirmSave()` |
| `CellChangeViewModel(unitId, position)` | the cell in place, date (= today), type, manufacture date |
| `CellRemovalViewModel(cellId, mode)` | the removal date, and what it writes in each mode |
| `UnitCorrectionViewModel(unitId)` | the fields, and the diff to `UnitCorrection` |
| `ArchivedUnitsViewModel` | the archived units |

- A write returns `WriteOutcome = Saved(id?) | Refused(DiverRefusal) | Gone | Failed`.
- The reading view models subscribe to `changes()` (filtered to the areas listed in 4.2) and to `Today`, and cancel both in `dispose`.

**Tested without a device**, with plain `test()`:
- a `FakeUnitsRepository` (new, `test/support/units_fixtures.dart`): in memory, records each call, can be told to throw a given `DiverRefusal` or a `StateError`, and has a `StreamController<DataChange>`;
- a fixed `Today` that a test advances.

Its ages are built with the real `classifyCellAge(judgeCellAge(...))` on an INVENTED cell types file (as E's tests do with `trial.Trial().cellTypes()`), so that no age value is hand-made. The cases to cover:
- the diff of `UnitCorrection` (only the fields that changed);
- the count asked only when the installation date changed to a non-empty date;
- the refusal kept until the next edit;
- a reload on each relevant area and on a change of day;
- no reload of the fields of a form on a change;
- a double tap writes once;
- a `CellAgeNotJudged` never reads as "no warning".

### 6.2 Widget tests, by screen

The widget tests use `startApp` with the fake data. Files: `test/ui/units/*_test.dart` and `test/ui/cells/*_test.dart`. Each requirement is named beside its sentence.

- **Create (4.1):**
  - CELL-04, CELL-05a and CELL-05b (an invented 3-or-4 model, a 3-only model, an invented 5);
  - CHK-01b;
  - an undecided count makes the model unchoosable;
  - a draft model shows TX8;
  - each of the five refusals shows its sentence;
  - the name is passed as typed ("  A  ").
- **Unit (4.2):**
  - PLAT-21 (shown and not shown);
  - "present behaviour, not decided (R10)": empty positions, no warning;
  - two cells at one position; a position beyond the count;
  - removed cells listed;
  - archived: no "Change the cell", no "Enter the cell" (D42 (e)), "Bring the unit back" present;
  - delete offered only without records; the dialog has no default and a tap outside keeps the unit; `runInProgress` and `recordedRuns` sentences;
  - CELL-24 and CELL-25 on the unit screen (the info, then gone after a change signal);
  - `cannotJudge` shown neutrally, `notDecided` not shown (D43 (o), D40 (k));
  - reload at a change of day (a warning appears when the fixed day moves past the day it starts).
- **Cell (4.3):**
  - `notDecided` shown as "not decided yet" (a solid state cell: "present behaviour, not decided (Q2)");
  - CELL-33;
  - each schedule kind of the dates section, on the INVENTED file;
  - a removed cell shows no age;
  - `CellDatesNotRead`; `CellAgeNotJudged`.
- **Form (4.4):**
  - CELL-02, CELL-22 (`2026-08` saved as a month), CHK-18 (a past date, no "approximate" mark);
  - CELL-06 and "present behaviour, not decided (R9)";
  - CELL-20 (`valuesPointToCell`);
  - D43 (s) (a day after today is refused, and the calendar's last day is today);
  - the count dialog (n = 2 → dialog, Back → no write; Save → `correctCell`);
  - no type preselected for a new cell.
- **Change (4.5):** CHK-17 (today by default, one write) and CELL-19; another date; `runInProgress`; CELL-01 (two cells, two screens).
- **Remove (4.6) and correct unit (4.7):** a name-only correction sends only the name; the `cellBeyondCount` sentence of the count.
- **End to end on a real database** (`startOnData`, `runAsync`, the shipped Sidewinder): create a unit → enter a cell with no manufacture date → home and unit screen show the info → change the cell → the old cell is under "Removed cells".

### 6.3 What `test/ui/screens_test.dart` gains

- `_screens` reaches a screen by name; mine need data and a route. Add a helper `openRoute(tester, name, arguments)` on the fixture data, with a unit that has a cell with a warning of each level, an empty position, a removed cell and the draft notice.
- Each of the eight screens runs in the four themes with the four guidelines and the 4.5:1 check (R8.9, R8.10).
- At 200% on 360×640, in the five languages, each screen shows no overflow, and its last action can be scrolled to and lies fully on screen (R8.13). The longest texts are the dates lines, the refusal sentences and `unitInProgressNotice`.

### 6.4 The navigation test

- The exact list of routes.
- Each of my routes opened with its argument shows its screen; an unknown id shows "no longer exists".
- A route of mine is behind the one `DisclaimerGate`.
- Back from a changed form asks (O9).

### 6.5 Faults a reviewer should try

1. "Change the cell" or "Enter the cell" offered on an archived unit.
2. "Delete the unit" offered when `hasRecordedChecklists`.
3. The delete dialog with a default button, a red button, or dismissed by a tap outside that deletes.
4. `correctUnit` sent with unchanged count or options (a name change refused while a checklist is in progress).
5. `latest` dropped from a date field (a day after today accepted).
6. `2026-08` refused, or saved as `2026-08-01` or `2026-08-28`.
7. The count computed with the old date, shown after the save, shown for a new cell, or skipped.
8. A `default:` in the refusal switch, or two refusals sharing a sentence where 5.6 gives two.
9. No reload on `changes()` or on the change of day (CELL-25 stale).
10. `notDecided` on the unit screen, `cannotJudge` hidden, `CellAgeNotJudged` shown as "No age warning today."
11. A removed cell shown with warnings.
12. An import of `lib/data/db` under `lib/ui` (E's source test must fail).
13. A type preselected for a new cell.
14. `DateTime.now()` used in a view model instead of `Today`.
15. A double tap creating two units.
16. The draft notice taken from the catalogue instead of `unit.showsDraftNotice` (a sealed model over a draft cell types file).
17. A position beyond the count, or a second cell at a position, dropped.
18. A null option name crashing the screen.
19. The name trimmed before it is saved.
20. Overflow at 200% in Polish on the dates lines.

---

## 7. Shared files, the cut, and what I need from G and H

| Shared file | What part I changes |
|---|---|
| `lib/l10n/app_{en,fr,es,de,pl}.arb` | The keys of section 5, prefixed `unit`, `cell`, `refusal`, `date`, `manufacture`, `form`, `screenLoading`, `writeFailed`; drafts marked as the others are; French typography (`translation_drafts_test.dart`). The descriptions of `homeDraftNotice` and `homeNameNotDecided` are widened ("also on the screens of a unit and of a cell"). |
| `lib/navigation/app_navigation.dart` | Eight routes: `/units/new`, `/unit`, `/unit/edit`, `/units/archived`, `/cell`, `/cell/new`, `/cell/edit`, `/cell/change`, `/cell/remove` (one form serves new and edit). |
| `lib/app.dart` | Nothing of mine if G adds `Provider<DiverData>` (D43 (p)) and the `Today` provider. Wave 4 adds the provider of the reminder hooks (below). |
| `test/ui/screens_test.dart` | 6.3. |
| `test/navigation/app_navigation_test.dart` | 6.4. |
| `test/support/app_fixtures.dart` | `FixedApplicationData` gains `implements DiverData` with `units`, `diverSettings` and `levelEditor` from parameters. My fake lives in a new file, `test/support/units_fixtures.dart`. |
| `lib/widgets/` | New folder `manufacture_date_field/` (mine) and a helper `dateFieldErrorText` beside `date_field.dart`. |
| `tools/check.sh` | No change. |
| `docs/content/app-texts.md` | Not the implementers': the `content-drafter` puts my texts on the sheet (D40 (o)). |

**The cut I propose for part I:**
- I-1: create and correct a unit, the unit screen, archived units.
- I-2: the cell screen, the cell form, change, remove, `ManufactureDateField`.

The two share `UnitWrites` and the fake. They are best given to one implementer, or I-2 follows I-1, because the routes call each other.

**The `.arb` files:** each task appends its own block of keys, and the main session merges the five files (a textual conflict at the end of the file is mechanical). The alternative, one owner of the `.arb` with the others handing lists, serialises the wave.

**What I need from G:**
1. The route mechanism with typed arguments, and the registration of my routes.
2. `Today`: today as a `CalendarDate`, with a change-of-day signal (midnight and resume), and a fixed form for tests.
3. The shared age widget `CellAgeView(age, mode: home | unit | cell)` (cell mode shows `notDecided`), and the level word, icon and colour for a `WarningLevel`, used in my dates lines.
4. The shared `DraftNotice` (extracted from `_DraftNotice`, keeping `Key('draftNotice')`), and `_inLanguage` made public.
5. `Provider<DiverData>` in `app.dart`, and the fixture data implementing `DiverData`.
6. On home: tapping a unit opens `/unit` (argument: its id); an entry "Create a unit" opens `/units/new`, also in the empty state. The route a notification touch opens (wave 4, R6.16) is `/unit`.
7. `DataFailureView` reused as is.

**What I need from H:**
1. In the settings, the units section (CHK-01b): each unit opens `/unit`, "Create a unit" opens `/units/new`, "Archived units" opens `/units/archived` (O16).
2. The key `levelEdited` ("Edited by you") for `editedByUser`.

**What I leave:** home, the warning widget and its texts (G); settings, the default unit and its `archivedUnit` sentence, the editor of levels (H); the permission explanation and the scheduler wiring (wave 4).

**The one place for wave 4:** `lib/ui/units/unit_writes.dart`, class `UnitWrites`. Every write of my screens passes through it: `addUnit`, `correctUnit`, `deleteUnit`, `archiveUnit`, `unarchiveUnit`, `addCell`, `correctCell`, `recordedChecklistsBefore`, `setRemovalDate`, `clearRemovalDate`, `changeCell`. It maps errors to `WriteOutcome`, and holds an optional `UnitWriteHooks` read from a provider (absent in wave 3):
- `beforeDeleteUnit(unitId)`: wave 4 calls `scheduler.releaseUnit(unitId)` (cell-reminders.md §5).
- `afterDeleteRefused(unitId)`: wave 4 calls `scheduler.run()`, because the reminders were released and the unit stays.
- `afterCellWritten(cellId)`: wave 4 shows the one-sentence explanation and asks the permission when `report.wantsPermission` (D40 (l), R6.12). This is the first time an installation date is entered.

`changeCell` and `archiveUnit` need no hook: the scheduler follows the change signal (F, cell-reminders.md §5; D43 (z)). A test of `UnitWrites` checks that the hooks are called before and after, and that none is needed in wave 3.

---

## 8. Open points for the main session (presentation and engineering, D20)

| # | Point | Options | My recommendation and why |
|---|---|---|---|
| O1 | Route names and arguments | names as in 7 / nested paths | As in 7; typed records in `arguments`; G owns the table. |
| O2 | Who owns the `.arb` files in wave 3 | one owner / each appends and the main session merges | Each appends; the merge is mechanical and keeps the tasks parallel. |
| O3 | The draft notice beyond the unit screen | unit screen only (TX8's words) / also the cell screen and under a draft model at creation | Also both: the cell screen shows levels of the same draft files, and a diver choosing a model should see it (D32). |
| O4 | The number of cells preselected at creation | none / `cellsByDefault` | `cellsByDefault` when it is allowed: it is the sheet's sourced value, shown, and changeable (CELL-05b "chooses"). |
| O5 | Hardware options at creation | ticked off by default / explicit Yes/No, unanswered | Explicit answer: an option left off by mistake could later hide steps of the checklist (M5). Nothing is guessed, and no shipped model has options today. |
| O6 | What an archived unit allows | read-only except "Bring back" / also correct the unit and the dates of cells | Also corrections (D40 (f) "always" for dates; the name "always"). No enter, change or remove (D42 (e) for change; enter and remove follow it). |
| O7 | `notDecided` on the unit screen | as the cell screen / as home | As home: D40 (k) puts "not decided yet" on the cell screen. The unit screen is a list like home. |
| O8 | D40 (g) when the count is 0 | always a dialog / only when n > 0 | Only when n > 0: "0 checklists" is noise. It is a reading of D40 (g); say so in decisions.md. |
| O9 | Back on a form with unsaved input | discard silently / ask | Ask, with `PopScope` (R8.15): typed data would be lost (F5.50). No question when nothing changed. |
| O10 | Where the actions of a unit sit | an overflow menu in the app bar / full-width rows at the end | Full-width rows: always visible (R1.6), Delete apart (R1.5), easy to test. |
| O11 | A manufacture date after the installation date | accept / refuse in the form | Refuse in the form (month-level comparison when no day); refusing is the safe side (D14). It states no diving fact. |
| O12 | The type of a cell preselected | none / the type in place on a change | New cell: none, because the type sets the age limits. Change: the type in place, shown plainly, because cells are replaced in kind. The alternative is "none" everywhere. |
| O13 | A cell entered by mistake (A1) | accept "remove" for M4 / add `deleteCell` (code, no schema) for a cell with no value and no run in progress | Add it before wave 3 if E's correction round is still open (one method, cascade already deletes its notification rows, wave 4 releases first). Else accept for M4 and note it for M5. |
| O14 | The installation date of a new cell at an empty position | empty / prefilled with today | Empty: the cells of a new unit were installed before; a prefilled today would be a guess. Change keeps today (D40 (e)). |
| O15 | After a change of cell | back to the unit / to the new cell's screen | Back to the unit: the diver sees the new cell in place and the old one under "Removed cells". |
| O16 | The entry to archived units | settings (H) / home (G) | Settings, beside the units the diver owns (CHK-01b); home lists only current units (D40 (d)). |
| O17 | The colour of a refusal | `colorScheme.error` / neutral with an icon | Neutral: red is the critical level (R5.28, D32). |
| O18 | Four or six screens for cell writes | one form per action / one form with modes | One form for new and correct (same fields); change and remove separate (different fields and outcome). |

---

## 9. Questions for Arnaud

**No new question.** Where my screens meet the questions already filed, and what they show meanwhile (present behaviour, not decided):
- **R9:** the cell form lists every cell type on every unit, with no warning (`cellTypesOffered`). Test named "present behaviour, not decided (R9)".
- **R10:** the unit screen shows a position with no cell as "No cell entered", with no colour and no warning; nothing asks for the cells after creation. Test named "(R10)".
- **R2:** the cell form accepts an empty installation date. The cell then shows the info of CELL-33, and the overlap rule does not compare it (D42 (b)), so the unit screen may show two cells at one position.
- **R4:** not reached; past checklists are M5. The count of D40 (g) counts records and judges nothing.
- **R8:** the count says "dated before {date}"; a record dated on the new date itself is not counted (E's tests).
- **F14 and Q2:** a solid state cell shows its age from manufacture as "not decided yet" on the cell screen, and its dates section says "not decided yet" for that level.
- **Q4:** a solid state cell with no manufacture date shows what the rules give today (rules.md O2), through G's widget.

---

## 10. What I did not read or could not settle

- The maps of G and H, which run at the same time. My needs in section 7 are requests; the names of `Today`, `CellAgeView` and `DraftNotice` are mine to propose.
- D's `docs/step-7/shell-settings.md` and F's whole `cell-reminders.md`: I read only F's §5 and both reports.
- `docs/step-7/rules.md` 2.9, and the text table of the warnings, which are G's.
- I did not check whether the D or F worktrees change `test/support/app_fixtures.dart` (E's report says E did not).
- Whether `showDatePicker` with `lastDate = today` and an `initialDate` from `DateTime.now()` behaves in a widget test at a fixed today later than the machine's clock: the clamp in `date_field.dart` L327-328 suggests it does; not run.
- The exact plural form of ICU messages in Polish for `unitCellCount` and `cellRecordedBefore` (gen-l10n supports it; the translations are drafts).

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-2/lib/data/repositories/units_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-2/lib/data/repositories/cell_age_today.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-2/lib/data/repositories/diver_refusal.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/widgets/date_field/date_field.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/navigation/app_navigation.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/ui/home/home_screen.dart (the `_DraftNotice` to share)
- /home/arnaud/Code/universal-ccr-checklist/test/ui/screens_test.dart and /home/arnaud/Code/universal-ccr-checklist/test/support/app_fixtures.dart
