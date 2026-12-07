# M4, wave 2, task E: a repository of units, cells and the diver's settings for the screens

I read the files the brief names (paths below are relative to `/home/arnaud/Code/universal-ccr-checklist`). I wrote no file. `python3 -I tools/gate.py M4` prints "32 requirements, 13 not proven". The 13 are PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01e, CHK-01f, CHK-17, CHK-18 and CHK-19.

---

## 1. What exists

### 1.1 `lib/data/db/local_database.dart`: the interface (not E's file; E only calls it)

**Values and refusals**
- `enum Refusal` (L256-308) has eleven values: `runInProgress`, `valuesPointToCell`, `recordedRuns`, `archivedUnit`, `secondInstalledCell`, `cellBeyondCount`, `notShipped`, `shownAlready`, `removalBeforeInstallation`, `cellsOverlap`, `levelNotDecided`.
  - `final class RefusalException extends LocalDatabaseException` (L312): `const RefusalException(this.refusal, super.message)`.
  - Other errors: `ConstraintViolationException(kind, message)` (L242), `ConstraintKind` (L214: `foreignKey, check, unique, notNull, rule, retired, other`) and `DatabaseFailureException` (L367).
  - The layer's own errors: a `StateError` for a row that does not exist, and an `ArgumentError` before any write. For a text that cannot be stored, the error is named after its field. The unit name and the diver's name use `'name'` (`drift_local_database.dart` L223, L2053, L2242, `_storable` L2804).
- `UnitRow extends NewUnit` (L521-544): `id, modelId, name, cellCount, hardwareOptions, archivedOn`, `bool get archived`.
- `UnitCorrection({String? name, int? cellCount, Set<String>? hardwareOptions})` (L550).
- `enum MeasurementSystem { metric, imperial }` (L572).
- `DiverSettings({diverName, chosenDefaultUnitId, measurementSystem})` (L589-615). Every field is null in a new file.
- `CellTypeRow` (L816): `id, typeKey, technology (CellTechnology?), retired, levels`.
- `NewCell({unitId, cellTypeId, position, manufactureDate, installationDate})` (L848).
- `CellRow` (L885): the fields of `NewCell` plus `id` and `removalDate`.
- `enum DataArea { catalogue, units, cells, levels, settings, runs, cellNotifications }` (L965).
- `DataChange(Set<DataArea> areas, {int? unitId})` (L991).

**Methods of `abstract interface class LocalDatabase` (L2009) that the screens of M4 need**

| Method | Line |
|---|---|
| `Future<ModelRow?> model(int id)` (its `cellCounts`, `hardwareOptions`, `retired`) | 2018 |
| `Future<int> addUnit(NewUnit unit)` | 2029 |
| `Future<UnitRow?> unit(int id)` | 2032 |
| `Future<List<UnitRow>> units()` | 2035 |
| `Future<void> correctUnit(int unitId, UnitCorrection correction)` | 2049 |
| `Future<void> deleteUnit(int unitId)` (refuses `runInProgress` first, then `recordedRuns`: D41 (n), D42 (a)) | 2061 |
| `Future<void> archiveUnit(int unitId, CalendarDate date)` | 2068 |
| `Future<void> unarchiveUnit(int unitId)` | 2072 |
| `Future<UnitRow?> defaultUnit()` (the rule of D40 (c)) | 2081 |
| `Future<void> chooseDefaultUnit(int? unitId)` | 2086 |
| `Future<DiverSettings> diverSettings()` | 2089 |
| `Future<void> setDiverName(String? name)` | 2093 |
| `Future<void> setMeasurementSystem(MeasurementSystem system)` | 2096 |
| `Future<List<CellTypeRow>> cellTypes()` | 2114 |
| `Future<List<CellTypeLevel>> currentLevels()` | 2131 |
| `Future<void> editLevel(int levelId, LevelLimit limit, {required ShippedLevelRow shipped})`: trusts `shipped`, D42 (d) | 2162 |
| `Future<void> resetLevel(int levelId, ShippedLevelRow shipped)`: trusts `shipped` too | 2173 |
| `Future<int> addCell(NewCell cell)` | 2185 |
| `Future<void> setCellRemovalDate(int cellId, CalendarDate date)` | 2195 |
| `Future<List<CellRow>> cellsOf(int unitId)` (by position, oldest first, removed cells included) | 2198 |
| `Future<CellRow?> cell(int cellId)` | 2201 |
| `Future<void> correctCell(int cellId, {required int cellTypeId, required int position, required ManufactureDate? manufactureDate, required CalendarDate? installationDate})` | 2223 |
| `Future<void> clearCellRemovalDate(int cellId)` | 2239 |
| `Future<int> changeCell(int unitId, int position, {required int cellTypeId, required CalendarDate date, ManufactureDate? manufactureDate})` | 2267 |
| `Future<List<CellRow>> cellsInstalledAt(int unitId, CalendarDate date)` (present behaviour R8 and R2; doc L2283-2293) | 2294 |
| `Future<int> closedRunsWithValuesOfCellBefore(int cellId, CalendarDate date)` (D40 (g)) | 2299 |
| `Future<List<DefinitionRow>> definitionsOf(int modelId)` | 2313 |
| `Future<List<RunRow>> runsOf(int unitId)` (heavy: each run comes with its frozen copies) | 2343 |
| `Future<RunRow?> runInProgress()` | 2346 |
| `Stream<DataChange> changes()` ("Only the writes of this connection are announced") | 2475 |

**What the layer does not have, and what E does not add (lib/data/db is no task's in this wave):**
- no read that says whether a value points to a cell before a correction is tried;
- no light read of the runs of a unit.

### 1.2 `lib/startup/application_data.dart` (E's file)
- `abstract interface class ApplicationData { Future<CatalogueRepository> catalogue(); }` (L55-59).
- `abstract interface class CellRulesData { Future<CurrentCellTypes> currentCellTypes(); }` (L65-69).
- `abstract interface class DiverData` (L75-83):
  ```dart
  Future<LocalDatabase> database();
  Future<LevelEditor> levelEditor();
  ```
- `class OpenedData` (L86-114): `database, content, catalogue, seeding, currentCellTypes, levelEditor`.
- `class DatabaseApplicationData implements ApplicationData, CellRulesData, DiverData` (L126-254). `open()` (L153) runs once. `_open()` builds `OpenedData` at L208-222. `now` is the clock of the database (L148).
- **Test today:** `test/startup/application_data_test.dart` L105-129, "the diver's data for the screens of milestone M4". It holds `identical(await diver.database(), opened.database)` and `levelEditor()`, and checks that both throw `ApplicationDataException` when the folders cannot be found. Nothing else in `lib/`, `test/` or `integration_test/` uses `DiverData`.
- `lib/app.dart` (D's file) provides `ApplicationData` and, when the data gives one, `CellRulesData` (L107-112). **It provides no `DiverData`.**

### 1.3 `lib/data/repositories/` (E's folder)

**`level_editor.dart`**
- `enum LevelEdit { notEdited, applies, setAside }` (L22).
- `class EditableLevel { stored, shipped, edit; diversNumber; editable }` (L41-74).
- `class LevelEditor { const LevelEditor({required this.database, required this.content}); }` (L78-197):
  - `editNumber(int levelId, ExactDecimal number)` (L102);
  - `backToShipped(int levelId)` (L137);
  - `shippedOf(int levelId)` (L145);
  - `level(int levelId)` (L150);
  - `levels({int? including})` (L156).
- **`database` is a public field** (L83): handing a screen the `LevelEditor` also hands it the layer.
- Tests: `test/data/repositories/level_editor_test.dart`.
- **E does not change this file.** The faults F10, F12 (`diversNumber`) and F5, which the first reviewer runs again, are about it.

**`current_cell_types.dart`**
- `abstract interface class CurrentCellTypes { Future<CellTypesFile> asTheyApplyNow(); }` (L18-23). It throws `FrozenCopiesException` when the file cannot be built.
- `DatabaseCurrentCellTypes({database, content})` (L27-55).

**`catalogue_repository.dart`**
- `CatalogueModel` (L39-102): `modelId, cellsAllowed, cellsByDefault, hardwareOptions (List<NamedThing>), name, defaultLanguage, sheet, showsDraftNotice, lists`.
- `CatalogueRepository.shippedModels()` (L117-122).
- `DatabaseCatalogueRepository` (L127): it leaves out retired models and definitions (L148, L155).
- The rule of the draft notice (D32) is private: `_allSealed(ModelFile)` (L199-203).

**`run_closer.dart`**
- `RunCell runCellOf(db.CellRow cell)` (L199-207): the one mapping from a cell row to the cell of the rules. **Task F needs it where it is: E must not move or rename it.**
- `test/data/repositories/run_closer_test.dart` (about L700-740) reads the sources: only `run_closer.dart` names `completeRun`, `abortRun` or `recordWarning` in `lib/`.

**`run_starter.dart`**
- `test/data/seeding/run_starter_test.dart` L872-884: only `run_starter.dart` calls `.startRun(`.

### 1.4 The rules (`lib/rules/cell_age.dart`, B's, closed)
- `RunJudgement judgeCellAge(RunCell cell, String typeKey, CellTypesFile cellTypes, CalendarDate date, {Set<String> hardwareOptions = const {}})` (L33-39).
- `CellAgeDates ageLimitDates(RunCell cell, String typeKey, CellTypesFile cellTypes, {Set<String> hardwareOptions = const {}})` (L690-695).
  - `CellAgeDates(limits, notDated)` (L416); `AgeLimitDates(levelKey, quantity, schedule)` (L438).
  - `AgeSchedule` is one of `AgeDated`, `AgeDatedLow`, `AgeNeverReached`, `AgeNoDate`, `AgeNotDated`.
  - `AgeWarningLevel(level, mayBeHigher)`, `AgeLevelNotDecided`, `AgeDayGiven`, `AgeDayNotDecided`.
- Both default `hardwareOptions` to the empty set, so a caller that forgets the options judges a level with a hardware condition as if the unit had none (rules.md 2.9).
- `JudgedWarning { level, cause, place, limit }` (judgement.dart L184). `NotJudged { place, what, why, wouldRaise }`. `Why` is one of `WaitsFor(question)` and `Because(reason)` (rules.md 2.3).

### 1.5 The home screen today
- `lib/ui/home/home_view_model.dart` (L25-72) reads `data.catalogue()` once and lists the shipped models.
- `lib/ui/home/home_screen.dart` shows each model, its draft notice (`showsDraftNotice`, L104) and its lists.
- It reads no unit, no cell and no `changes()`. Wave 3 rewrites it; E does not touch it.

### 1.6 Tests that pin lists or read the sources
- `test/data/immutability_test.dart` L893-985 pins the methods of `LocalDatabase` (E adds none).
- `test/data/immutability_test.dart` L1033-1070: outside lib/data/db, only `local_database.dart`, `open_local_database.dart` and `manufacture_date.dart` may be imported. E imports `local_database.dart` only.
- `run_closer_test.dart` and `run_starter_test.dart`: the source scans above. E names neither set of methods.

---

## 2. The requirements

Sentences are quoted from REQUIREMENTS.md, by its line.

| ID | Sentence (REQUIREMENTS.md) | Named by a test today | What E does |
|---|---|---|---|
| CHK-01e | L165: "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language." | no | **E can prove it.** The settings repository writes Metric, then Imperial, reads each back after the file is reopened, and reads "not chosen" on a new file. The README asks for this test ("The kept file of version 2 holds `imperial` only, never `metric`: a test of the setting covers both"). |
| CHK-01a, CHK-01b, CHK-01c, PLAT-11 | L165 as above; L37: "**Units:** a setting, Metric or Imperial." | yes, at the layer (units_cells_settings_test.dart L43, L92, L141) | E prepares them: name, units, default unit and choice. D41 (m) asks a screen test by name for PLAT-11 and CHK-01a to CHK-01c (wave 3). E may test them again but adds no proof. |
| CHK-17 | L179: "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)." | no | E prepares it: `changeCell` in one transaction, the removal of the old cell and the installation of the new one on the date given. "Now" is the date field's default, so it is proven by the screen of wave 3. |
| CHK-18 | L179: "If no information are available, the user need to be able to input an approximate date for the last change date." | no | E prepares it: `changeCell`, `addCell` and `correctCell` accept a past date typed by the diver. The entry is a screen (wave 3). There is no "approximate" mark (D40 (j)). |
| CELL-05b | L137: "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank." | no | E prepares it: `addUnit` with the numbers the model allows, and a typed refusal for another number. The choice is the creation screen (wave 3); the fourth blank is M5. **No test of E names it**: half of the sentence is the run screen. |
| CELL-06 | L138: "Some cells are galvanic, others are solid state sensors." (and the two sentences about the Symbios and the rEvo) | no | E prepares it: the cell types offered for a cell, each with its kind. The choice per cell is the screen of a cell (wave 3), which names it. The Symbios and rEvo sentences are question C8 (section 8). |
| CELL-07b, CELL-11c | L139: "They are a configuration option that the user can edit, with 3 limiting factors:"; L146: "The limit is 12 months from the date of installation by default, and it is a configurable setting." | no | Not E's: `LevelEditor` exists and E does not change it. The editor screen of wave 3 names them. |
| PLAT-21 | L32: "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"." | no | E prepares it: `showsDraftNotice` per unit, a retired model included, by the one rule of D32. Only the screen of a unit proves it (wave 3; HANDOFF L65: "The draft notice on the screen of a unit names PLAT-21"). |
| CHK-19 | L179: "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification." | no | **Must not be named by E** (D41 (m)). E prepares it: the warnings of each installed cell today, for the home screen. |
| CELL-24, CELL-25, CELL-26, CHK-43 to CHK-46 | L135, L179 | yes (warning_dates_test.dart) | E prepares the display: its judgement carries GR7, GR12, `cellAgeNearing` and `cellAge`. D41 (m) asks a screen test for CELL-24, CELL-25, CHK-44 and CHK-46 (waves 3 and 4). |
| CELL-01, CELL-19, CELL-20, CELL-02, CELL-22, CELL-03, CELL-04, CELL-05a | L131-L137 | yes, at the layer | Nothing new; the repository passes the writes through. |
| CHK-01d, CHK-01f, PLAT-30, PLAT-31 | L165, L37 | no | Task D (theme, language) or no code yet. Not E's. |

---

## 3. What the decisions already fix

### D40
- **(b)** "The diver's name, the default unit and Metric or Imperial are in the database." So E's settings repository covers these three and no other setting.
- **(c)** "With one unit, it is the default. With several, it is the one the diver chose; when none is chosen, or the chosen one is archived or deleted, the unit created first." `LocalDatabase.defaultUnit()` implements it. E passes it through, and passes on the refusal `archivedUnit` of `chooseDefaultUnit`.
- **(d)** "A unit with no checklist recorded can be deleted. A unit with recorded checklists can only be archived: it leaves the home screen, its history stays." E gives the screen two flags before it offers either action (`checklistInProgress`, `hasRecordedChecklists`), and passes on `runInProgress` and `recordedRuns` as typed refusals.
- **(e)** "Changing a cell is one transaction: ... the same day, today by default, and the diver can type another date." E's `changeCell` takes the date explicitly; the default to today is the screen's.
- **(f)** "The dates of a cell can always be corrected. Its type and its position can be corrected only while no recorded value points to the cell ... While a checklist is in progress on a unit, the type and the position of its cells, its number of cells and its options cannot be changed: the application says to complete or cancel the checklist first." E passes on `valuesPointToCell` and `runInProgress`. It checks the number of cells and the options of a unit against its model before the call.
- **(g)** "before it is saved, the application says how many recorded checklists hold values of that cell dated before the new date." E gives `recordedChecklistsBefore(cellId, date)` over `closedRunsWithValuesOfCellBefore`.
- **(k)** "The home screen shows, for each unit that is not archived, the warnings of its installed cells with the colour of their level, and listens to the database. A warning that means "at least" its level is shown as such. A plain "not judged" (a level that a draft sheet left open) is not shown on the home screen: it is on the screen of the cell, as "not decided yet"." This fixes E's home read:
  - units that are not archived;
  - installed cells only;
  - each warning marked "at least" or not;
  - the entries not judged kept apart;
  - `changes()` given to the screen.
- **(p)** What rests on R2, R4, F14, Q2, Q4, U5, U6 or U8 is tested as "present behaviour, not decided".

### D41
- **(a)** `addCell` and `setCellRemovalDate` refuse `runInProgress` as well: E passes it on.
- **(b)** `cellsOverlap` is a refusal "that a screen can explain": E passes it on.
- **(c)** The R8 and R2 behaviour of `cellsInstalledAt`: E's home read does not rest on it (section 4, decision 2).
- **(n)** A unit whose only checklist is in progress is refused as `runInProgress`: E passes it on.
- **(o)** "A solid state sensor without a manufacture date: ... "not decided" for its age from manufacture": it reaches the screen of a cell through `ageLimitDates`, unchanged.
- **(g)** "It cancels a number before its row or its cell is deleted": this binds wave 4 around E's `deleteUnit` (section 6).

### D42
- **(a)** As D41 (n).
- **(b)** Present behaviour (R2): E's home read counts a cell without an installation date and without a removal date as installed, which is the schema's sense. No new test name is needed.
- **(d)** "The screens reach the edit of a level only through `LevelEditor` ... wave 2 holds this with a test of the imports or by no longer handing the whole layer to the screens."
  - **Both**: `DiverData` no longer hands out `LocalDatabase`, **and** a source test holds the names, because `LevelEditor.database` is a public field (level_editor.dart L83) and would hand the layer out anyway.
- **(e)** "Changing a cell of an archived unit is not offered by any screen of M4; the layer accepts it and no test fixes that either way." E adds **no** refusal for it and **no** test of it. It gives `archived` so that the screen hides the action.

### D20, D38 A, D7
- D20: presentation is the main session's, so E adds no text; refusals are enum values.
- D38 A: "the date is passed in", so E's reads take `today` as a parameter.
- D7: never put what the diver typed in an error.

### "Kept for the next waves of M4", wave 2 (README L73-81)
- **S2, the repository:** E's task.
- **D42 (d) and `shippedAsStored`:** E (section 7, point 5).
- **`imperial` and `metric`:** E.
- **The faults of the last small round:** the reviewer's work. E moves no code they touch: lib/data/db, level_editor.dart, frozen_copies.dart, `runCellOf`.
- **`/tmp/ccr_db_test_*`:** proposed for E (section 7, point 6).
- **The settings of later milestones in `shared_preferences`:** D.
- **The import test of the notification packages:** F.

### Rules for wave 3 that E's API must make possible
- "The home screen calls `judgeCellAge(runCellOf(cell), typeKey, file, today, hardwareOptions: unit.hardwareOptions)`" (README L85). E makes this call itself, so a screen cannot leave out an argument.

### Two decisions that do not fit together as written
1. **D40 (k) against rules.md 2.9.**
   - D40 (k) keeps off the home screen only "a plain "not judged" (a level that a draft sheet left open)".
   - rules.md 2.9 also keeps off "one with `what` null (`cellTypeUnknown`, `manufactureDateNotADate`)".
   - Neither of these is a level left open by a sheet. With 2.9, a cell whose type a later version no longer ships (`cellTypeUnknown`) never shows its age on the home screen, every day.
   - E keeps the two kinds apart (`notDecided`: `WaitsFor`; `cannotJudge`: `Because`), so the main session can choose. Open point 1.
2. **D42 (d), "by no longer handing the whole layer to the screens", cannot be done alone** while `LevelEditor` keeps `database` public. Hence the source test.

---

## 4. What to build

### Decisions of design (each is also an open point in section 7)
1. **The repository gives the judgement, not the inputs.**
   - It builds `runCellOf(cell)`, the type key from `cellTypes()`, the file from `CurrentCellTypes.asTheyApplyNow()` (read again at each call) and `unit.hardwareOptions` itself, then calls `judgeCellAge` and `ageLimitDates`.
   - So no screen imports `run_closer.dart` (S2, point 4), maps `cellTypeId` to a key (S2, point 2), forgets `hardwareOptions`, or judges with the shipped file.
   - `today` is a parameter: the rules take the date as input (D38 A), and the view model of wave 3 owns the clock and the change at midnight.
2. **"Installed" means a cell whose `removalDate` is null** (the schema's sense: one installed cell per position, D40 (a)), read with `cellsOf`. It does not use `cellsInstalledAt(today)`, which carries the present behaviour of R8 and R2 meant for checklists dated in the past (M5).
   - Two installed cells at one position (a file of version 1) are both given, grouped under their position.
3. **Refusals are one typed exception** of E, `DiverRefusedException(DiverRefusal)`, as `LevelEditor` and the layer already throw. Failures of the database stay `LocalDatabaseException`; a failure at opening stays `ApplicationDataException`.
4. **A cell types file that cannot be built is never "no warning"**: the age of each cell is a sealed type with a case "could not be judged".
5. **`DiverData` hands out repositories, not the layer**, and a source test holds `editLevel` and `resetLevel` to `LevelEditor`.

### Files to create (all in E's folder)

**1. `lib/data/repositories/diver_refusal.dart`**
```dart
enum DiverRefusal {
  // from Refusal of the layer
  runInProgress, valuesPointToCell, recordedRuns, archivedUnit,
  secondInstalledCell, cellBeyondCount, removalBeforeInstallation, cellsOverlap,
  // checked by the repository before the call
  emptyName,           // a unit name that is '' (the CHECK of the schema)
  textNotStorable,     // ArgumentError named 'name' of the layer (half a character, leading U+FEFF)
  cellCountNotAllowed, // not in ModelRow.cellCounts
  optionNotOfModel,    // not in ModelRow.hardwareOptions
  modelRetired,        // ModelRow.retired, for addUnit
  cellTypeNotOffered,  // a retired or unknown cell type given to a new cell, or as a changed type
}
final class DiverRefusedException implements Exception {
  const DiverRefusedException(this.refusal);
  final DiverRefusal refusal;
}
/// null for notShipped, shownAlready, levelNotDecided: no method of these
/// repositories can meet them; the RefusalException is then rethrown as it is.
DiverRefusal? diverRefusalOf(Refusal r) => switch (r) { ... }; // exhaustive, no default
```
The exhaustive `switch` fails to compile when a later wave adds a value to `Refusal`. Carry no message: the screen has the enum.

**2. `lib/data/repositories/cell_age_today.dart`** (pure, no I/O): the classification of rules.md 2.9.
```dart
final class ShownWarning { final JudgedWarning warning; final List<Why> mayBeHigher; bool get atLeast => mayBeHigher.isNotEmpty; }
sealed class CellAgeToday {}
final class CellAgeJudged extends CellAgeToday {
  final List<ShownWarning> warnings;   // the home screen and the screen of a cell
  final List<NotJudged> notDecided;    // why is WaitsFor: the screen of a cell, "not decided yet"
  final List<NotJudged> cannotJudge;   // why is Because (cellTypeUnknown, manufactureDateNotADate, generalRule*): open point 1
}
final class CellAgeNotJudged extends CellAgeToday {}  // the cell types file could not be built
CellAgeJudged classifyCellAge(RunJudgement judgement);
```
- **The pairing rule, from rules.md 2.9:** an entry pairs with a warning when `wouldRaise` is true, `place.cellId` is the same and `what == warning.limit.key`.
- A paired entry becomes a `Why` of `mayBeHigher` of that warning, and is not listed again.
- Every other entry, a `wouldRaise` without its warning included, goes to `notDecided` or `cannotJudge` by the type of its `why`. **Nothing is dropped.**

**3. `lib/data/repositories/units_repository.dart`**
```dart
abstract interface class UnitsRepository {
  /// The home screen: every unit that is not archived, by identifier, with its
  /// installed cells judged on [today]; the default unit's identifier.
  Future<HomeUnits> unitsToday(CalendarDate today);
  /// Archived units, for a screen that brings one back.
  Future<List<UnitSummary>> archivedUnits();
  /// The screen of a unit; null when it no longer exists.
  Future<UnitDetail?> unit(int unitId, CalendarDate today);
  /// The screen of a cell; null when it no longer exists.
  Future<CellDetail?> cell(int cellId, CalendarDate today);
  /// The cell types a new cell may take: not retired and in the file now, with name and kind.
  Future<List<CellTypeChoice>> cellTypesOffered();

  Future<int> addUnit({required int modelId, required String name, required int cellCount, Set<String> hardwareOptions});
  Future<void> correctUnit(int unitId, UnitCorrection correction);
  Future<void> deleteUnit(int unitId);
  Future<void> archiveUnit(int unitId, CalendarDate date);
  Future<void> unarchiveUnit(int unitId);
  Future<int> addCell(NewCell cell);
  Future<void> correctCell(int cellId, {required int cellTypeId, required int position, required ManufactureDate? manufactureDate, required CalendarDate? installationDate});
  /// D40 (g): said before a corrected installation date is saved.
  Future<int> recordedChecklistsBefore(int cellId, CalendarDate newInstallationDate);
  Future<void> setRemovalDate(int cellId, CalendarDate date);
  Future<void> clearRemovalDate(int cellId);
  Future<int> changeCell(int unitId, int position, {required int cellTypeId, required CalendarDate date, ManufactureDate? manufactureDate});
  /// The change signal of the layer, as it is.
  Stream<DataChange> changes();
}
```

The value types (immutable, compared by value; lists unmodifiable):
- **`UnitSummary`**:
  - `id, name, modelId, modelKey`;
  - `modelName` (`Decided<LocalizedText>?`, null when no body of the model can be read);
  - `cellCount`;
  - `options`: a `List<NamedOption>` with `key` and `name` (`Decided<LocalizedText>?`). An option that the model file no longer names keeps its key with a null name;
  - `archivedOn`;
  - `showsDraftNotice`: true when no body can be read.
- **`UnitToday`** = `UnitSummary` plus `positions`: one `PositionToday(position, List<CellToday> cells)` for each position 1..cellCount. An empty list means no cell is installed there; two cells mean the anomaly of a version 1 file.
- **`CellToday`**:
  - `cell` (`CellView`);
  - `age` (`CellAgeToday`).
- **`CellView`**:
  - `id, position, cellTypeId, typeKey`;
  - `typeName` (`Decided<LocalizedText>?`, null when the type is not in the file now);
  - `kind` (`CellTechnology?`);
  - `manufactureDate, installationDate, removalDate`.
- **`HomeUnits`**:
  - `units` (`List<UnitToday>`);
  - `defaultUnitId` (`int?`, from `defaultUnit()`).
- **`UnitDetail`** = `UnitToday` plus:
  - `removedCells` (`List<CellView>`, oldest first);
  - `checklistInProgress` (`runInProgress()?.unitId == id`);
  - `hasRecordedChecklists` (`runsOf(id)` has a completed or aborted run);
  - `cellCountsAllowed` (sorted, from `ModelRow.cellCounts`);
  - `optionsAllowed` (`List<NamedOption>` of `ModelRow.hardwareOptions`, named from the body).
- **`CellDetail`**:
  - `cell` (`CellView`);
  - `unit` (`UnitSummary`);
  - `age` (`CellAgeToday`);
  - `dates`: `CellAgeDates` from `ageLimitDates`, given as the rules give it. A sealed `CellDatesNotRead` when the file cannot be built.
- **`CellTypeChoice`**: `id, typeKey, name (Decided<LocalizedText>), kind (CellTechnology?)`. A kind left open is given, never hidden.

What stays private:
- the input of the rules for one cell;
- the decoding of a model body: the newest definition that is not retired, else the newest retired, decoded with `decodeModelFileText` under the model's origin and the shipped files, cached by body text within one read;
- the checks before each write;
- the mapping of refusals.

How each write refuses:
- **`addUnit`**:
  - reads `model(modelId)`: `modelRetired`, `cellCountNotAllowed`, `optionNotOfModel`;
  - an empty name gives `emptyName`;
  - then `addUnit`; an `ArgumentError` named `'name'` gives `textNotStorable`;
  - a `ConstraintViolationException` left over passes as it is (a bug or a race).
- **`correctUnit`**: the same checks for the fields given, then the layer's `RefusalException` mapped.
- **`addCell` and `changeCell`**:
  - give `cellTypeNotOffered` for a type that is not offered;
  - `correctCell` gives it only when the type changes, so that the dates of a cell of a retired type can still be corrected.
- **Every method**: a `RefusalException` mapped by `diverRefusalOf`; `notShipped`, `shownAlready` and `levelNotDecided` are rethrown as they are. A `StateError` for a row that is gone passes as it is.

**4. `lib/data/repositories/diver_settings_repository.dart`**
```dart
abstract interface class DiverSettingsRepository {
  /// name, measurementSystem (null: not chosen), chosenDefaultUnitId,
  /// defaultUnit (UnitSummary?), the units that may be chosen (not archived).
  Future<DiverSettingsView> read();
  Future<void> setName(String? name);                       // textNotStorable
  Future<void> setMeasurementSystem(MeasurementSystem system);
  Future<void> chooseDefaultUnit(int? unitId);              // archivedUnit
  Stream<DataChange> changes();
}
```

### Files to change

**5. `lib/data/repositories/catalogue_repository.dart`**
- Make the rule of D32 one public function, `bool showsDraftNotice(ModelFile model, CellTypesFile cellTypes, AppTextsFile appTexts)`, used by the catalogue and by `UnitsRepository`.
- Behaviour of the catalogue unchanged; its test stays as it is.

**6. `lib/startup/application_data.dart`**
```dart
abstract interface class DiverData {
  Future<UnitsRepository> units();
  Future<DiverSettingsRepository> diverSettings();
  Future<LevelEditor> levelEditor();
}
```
- `database()` goes.
- `OpenedData` gets `units` and `diverSettings`. Its `database` field stays: `RunStarter`, `RunCloser` and wave 4 are wired from it, not from `DiverData`.
- `_open()` builds the two repositories over `database`, `currentCellTypes` and `content`.
- The comment of `DiverData` says that the screens reach the levels through `LevelEditor` only (D42 (d)).

### Left out, and why
- **The notification memory**: F and wave 4.
- **`cellsInstalledAt` and the cells of a past checklist**: M5, with R2 and R8.
- **The light read of the runs**: M5. `runsOf` is called only by `unit(id)`.
- **Any refusal for an archived unit's cells**: D42 (e).
- **A clock in the repository**: decision 1 above.
- **A provider in `app.dart`**: D's file (section 6).
- **A "can this cell's type be corrected?" read before the write**: needs a method of lib/data/db (open point 4).
- **Moving `runCellOf`**: F needs it where it is.
- **Any change to `LevelEditor`**.

### Order of work
1. `diver_refusal.dart` and its test.
2. Make the draft notice rule public (catalogue tests green).
3. `cell_age_today.dart` and its table test.
4. `units_repository.dart` and its tests.
5. `diver_settings_repository.dart` and its test.
6. `DiverData` and `OpenedData`, and the test of application_data.
7. The source test of D42 (d).
8. Point 5 of section 7 (`shippedAsStored`), if the main session gives it.
9. Documentation: a row in database.md, "Where things are" (section 6).
10. `tools/check.sh` exit 0.

---

## 5. The tests

All of them run on invented files: `trialFiles()` of test/data/repositories/support.dart and the invented file "F" of rules.md, section 3. A test names a requirement only beside its exact sentence. **D42 (c):** no test asserts the installed cells of a position on the day of a change, except a test named for R8. E's tests date a change "yesterday" and read "today".

**`test/data/repositories/diver_refusal_test.dart`**
- Every `Refusal` value maps to exactly one `DiverRefusal`, or to null for the three that no method of these repositories can meet (a table of all eleven).
- Faults to try:
  - map `runInProgress` to `recordedRuns`;
  - add a `default` branch.

**`test/data/repositories/cell_age_today_test.dart`** (built by hand from `RunJudgement`s)
- A warning with an entry `wouldRaise` of the same cell and key is "at least", with that `Why`.
- An entry of another key, or of another cell, leaves the warning decided and is listed apart.
- `WaitsFor` goes to `notDecided`, `Because` to `cannotJudge`.
- A `wouldRaise` without its warning is kept.
- Two warnings of one cell, one paired: only that one is "at least".
- Faults to try:
  - drop the check of the key;
  - drop the check of the cell;
  - drop entries that were not paired;
  - sort by the wrong field.

**`test/data/repositories/units_repository_test.dart`**
- Archived units are not on the home screen; the default unit's identifier is given.
- Removed cells are not judged.
- Each position 1..cellCount is listed, an empty position as empty.
- Two installed cells at one position (from a file of version 1, as schema_version_2_test.dart builds one) are both given.
- **The judgement equals `judgeCellAge(runCellOf(c), typeKey, asTheyApplyNow, today, hardwareOptions: unit.hardwareOptions)`**, compared field by field, for:
  - two cells of two types (galvanic and solid state);
  - a unit with and without a hardware option against a level with a hardware condition (R6 and R13.14 to R13.16 of the invented file);
  - after an edit through `LevelEditor.editNumber`, read again: the edit applies at once.
- `CellDetail.dates` equals `ageLimitDates(...)` with the same inputs.
- A `CurrentCellTypes` that throws gives `CellAgeNotJudged`, never an empty list.
- `cellTypesOffered` leaves out a retired type and gives the kind.
- **The draft notice:** draft for the invented draft sheets (all invented sheets are drafts; if no invented file can be sealed, test the public function on decoded files with their sheet state set).
- **A unit of a model that a second seeding retired** still has its model name and its option names.
- **Every typed refusal reachable through the repository**, each with nothing written:
  - `addUnit`: retired model, count not allowed, option not of the model, empty name, half a character;
  - `correctUnit`: count below an installed cell;
  - `deleteUnit`: a checklist in progress (`runInProgress`), recorded runs (`recordedRuns`);
  - `addCell`: a second installed cell, overlap, a type not offered;
  - `correctCell`: type changed with a value pointing to the cell, installation after removal;
  - `changeCell`: date before the installation of the cell in place, a checklist in progress.
- `recordedChecklistsBefore` counts a closed run with a value of the cell. **Present behaviour, not decided (R8):** a run dated on the new date itself is not counted ("before"). Name the test so, or give it no run on that day.
- `UnitDetail` flags: `checklistInProgress` and `hasRecordedChecklists` on the four combinations.
- `changes()` gives the layer's events: one write, one event, with its unit.
- Faults to try:
  - call `judgeCellAge` without `hardwareOptions`;
  - judge with `content.cellTypes` (the shipped file) in place of `asTheyApplyNow()`;
  - read the file once at construction;
  - take the type key of the unit's first cell for all cells;
  - include archived units;
  - include removed cells;
  - use `cellsInstalledAt(today)` and change a cell "tomorrow": the home screen must show the new cell, whose removal date is null;
  - swallow `FrozenCopiesException` as "no warning";
  - remove a check before `addUnit` (the test expects `DiverRefusedException`, not `ConstraintViolationException`);
  - return `showsDraftNotice = false` when no body can be read.

**`test/data/repositories/diver_settings_repository_test.dart`**
- **`CHK-01e` beside the sentence of L165**:
  - a new file reads "not chosen";
  - Metric is set, the file reopened, Metric is read;
  - Imperial the same;
  - Metric again.
- The name: `''` is stored as none, half a character is refused as `textNotStorable` with nothing written, `'   '` is stored as typed (present behaviour of the layer, open point 3).
- The default unit:
  - one unit is the default;
  - with two units, the one chosen;
  - an archived unit cannot be chosen (`archivedUnit`);
  - a chosen unit that is archived gives the unit created first.
- Faults to try:
  - write the measurement system twice as Imperial;
  - map `archivedUnit` to `null`.

**`test/data/repositories/levels_reached_only_through_the_editor_test.dart`** (D42 (d))
- In `lib/`, the files that name `\.(editLevel|resetLevel)\b` (a call or a tear-off through a receiver), outside the two declaring files, are exactly `['lib/data/repositories/level_editor.dart']`.
- The scanning function is also tried on files given as strings: a call from `lib/ui/x.dart`, a tear-off, and `editor.database.editLevel(` are found.
- The bare backticked mentions in comments of `frozen_copies.dart` (L120, L165) are not callers.
- Fault to try: a fake caller file in `lib/ui`.

**`test/startup/application_data_test.dart`** (L105-129, rewritten)
- `units()`, `diverSettings()` and `levelEditor()` are built over the opened database.
- They throw `ApplicationDataException` when the folders cannot be found.
- `DiverData` no longer has `database()`, which the compiler holds.

**Present behaviour, not decided:**
- the R8 count above;
- every other test avoids the day of a change (D42 (c)).
- Q2 and Q4 reach E only as the rules give them; E does not test them again.

---

## 6. Shared files and the other two tasks

**Files that are not E's and that E needs: none of code.**
- `tools/check.sh`, `pubspec.*`: no change. No new package.
- `tools/coverage-exclusions.txt`: no change. Every new file is loaded by its tests.
- Tests that pin lists: E passes the import test of immutability_test.dart L1033 (`local_database.dart` only), and names none of `completeRun`, `abortRun`, `recordWarning` or `.startRun(`.
- `docs/step-7/database.md`: one row in "Where things are" (L9-23) for the three repositories, and a short paragraph under "Errors" (L272-286) on `DiverRefusal`. **E should be the only task of the wave to edit database.md** (see open point 7).
- `docs/step-7/decisions.md` and `HANDOFF.md`: the main session's.

**What E needs from D:**
- Nothing in code.
- D must not edit `lib/startup/application_data.dart` or `test/startup/application_data_test.dart`.
- D owns `lib/app.dart`. If the main session wants the repository provided in wave 2, D adds `if (data case final DiverData diver) Provider<DiverData>.value(value: diver)`, beside the `CellRulesData` line (app.dart L111-112). `DiverData` exists on `main` under that name, so D needs nothing of E. Otherwise wave 3 adds it (open point 2).

**What E leaves to D:** the theme, the language and the settings of later milestones in `shared_preferences` (D41 (e)).

**What E needs from F:**
- Nothing.
- F must not edit `lib/data/repositories/**` or `lib/startup/application_data.dart`.
- F must **not rely on `DiverData.database()`**, which E removes. F's scheduler takes a `LocalDatabase` and a `CurrentCellTypes` (or `CellRulesData`) in its constructor; wave 4 wires them from `OpenedData` through an interface of its own.
- F imports `runCellOf` from `lib/data/repositories/run_closer.dart`, which E keeps in place.

**What E leaves to F and to wave 4:**
- **The notification memory**: E exposes none of `rememberCellNotification`, `cellNotifications` or `forgetScheduledCellNotifications`.
- **What wraps E's writes** (D40 (l); D41 (g); database.md L355-359):
  - E's `changeCell` does not forget the pending notifications of the old cell, and E's `deleteUnit` cancels nothing.
  - Wave 4 cancels before `deleteUnit` and forgets after `changeCell`, by wrapping these two methods of the interface or by a view model.
  - Wave 4 schedules again after `correctCell` or `correctUnit` and after an edit of a level.
- **The cells to notify**: F computes for itself which installed cells of which units it notifies, and their inputs to `ageLimitDates`. This repeats a few lines of E's private input; wave 4 may make the scheduler read E's repository. Whether the cells of an archived unit are notified is F's open point, not E's.

---

## 7. Open points for the main session

1. **What the home screen does with an entry not judged whose `why` is `Because`** (`cellTypeUnknown`, `manufactureDateNotADate`, a general rule missing).
   - The problem: D40 (k) keeps off the home screen only a level left open by a draft sheet; rules.md 2.9 keeps these off too. With 2.9, a cell whose type a later version no longer ships never shows its age on the home screen.
   - Options:
     - (a) follow 2.9;
     - (b) show them on the home screen as a neutral "cannot be judged", without a level colour.
   - **I would take (b).** The home screen must not look clean when a cell's age is not judged at all. E only separates the two kinds; the screen decides.
2. **Who provides `DiverData` in `app.dart`.**
   - Options:
     - (a) D in wave 2, one line;
     - (b) wave 3 with its view models.
   - **I would take (b):** nothing reads it before wave 3, and D's tests stay about the theme and the language.
3. **A name of a unit or of the diver made of spaces only.**
   - The layer stores `'   '` as typed.
   - Options:
     - (a) the repository refuses a name that is empty after a trim (`emptyName`);
     - (b) the screen disables "Save" for a blank name and the repository passes it through.
   - **I would take (a) for the name of a unit,** which must never be empty, and (b) for the diver's name, which may be none.
4. **The type and the position of a cell that values point to: refused after the write, or known before it.** No method of the layer gives it.
   - Options:
     - (a) the screen tries the write and shows `valuesPointToCell`;
     - (b) a later task gives lib/data/db a method `valuesPointToCell(cellId)`;
     - (c) derive it from `closedRunsWithValuesOfCellBefore(cellId, CalendarDate.maximum)` and the run in progress (wrong for a run dated 9999-12-31).
   - **I would take (a) in wave 2, then (b)** if wave 3 wants the fields disabled first.
5. **`shippedAsStored` (README, wave 2; correction-review-a-edits-and-overlap.md, S1).** In `test/data/db/local_database_test.dart`, L563, L573 and L581 pass the stored row as "shipped" after the edit at L548, which is the misuse D41 (d) forbids. The other uses are before any edit (L548, L630, L640, L663; units_cells_settings_test.dart L1258; stored_texts_test.dart L252).
   - Options:
     - (a) E captures the shipped row once, before the edit, in those three calls (test only; no task owns test/data/db in this wave);
     - (b) leave it.
   - **I would take (a)** and say it to the first reviewer, who runs faults in that folder.
6. **The folders `/tmp/ccr_db_test_*`.** They come from `testFolder()` (test/data/db/support.dart L18-25), used 133 times. I did not find which run leaves them; it may be a test killed by its time limit, or `testFolder()` called outside a test.
   - Options:
     - (a) E looks for it, with this file in its brief;
     - (b) leave it to the gate review.
   - **I would take (a)**, time-boxed, since E's tests use the same helper.
7. **Where the documentation of each task of the wave lives.**
   - **I would take:** E adds rows to database.md; F writes a new `docs/step-7/reminders.md`; D writes in its own section or file. No two tasks write one document.
8. **A date in the future for `changeCell`, `addCell` or `correctCell`.** The layer accepts it.
   - Options:
     - (a) the repository refuses a date after `today`;
     - (b) the date field of wave 3 offers no day after today.
   - **I would take (b):** CHK-18 is about past dates, and a refusal of the repository would need `today` in every write. A future date already typed is still read rightly by E: the home screen shows the cell whose removal date is null.
9. **A body of a model that cannot be read** (a retired model whose body no longer decodes with the current cell types file).
   - **I would take:** its name and option names null, and `showsDraftNotice` true. A model that cannot be read is not validated (D32).
10. **One exception type, or a sealed result per write.**
    - Options:
      - (a) `DiverRefusedException`, as `LevelEditor` and the layer do;
      - (b) a sealed `Done` / `Refused` per write, which a screen cannot forget to handle.
    - **I would take (a)**, so that wave 3 handles one style beside `LevelEditor`.
11. **The cost of `runsOf` in `unit(id)`.** Each run comes with its frozen copies (about 50 KB, HANDOFF L71). With few runs in M4 it is acceptable; the light read is M5's.

---

## 8. Questions for Arnaud

Diving content only. Neither question blocks wave 2: the code does what it says today and its test is named "present behaviour, not decided".

1. **(C8 of the map, which no question asks yet.)** When a diver enters a cell, the application offers every cell type it knows (galvanic and solid state) on every unit. REQUIREMENTS.md says that only the Halcyon Symbios officially supports solid state sensors, and that mixing them on a rEvo is an unsupported modification.
   - Should a solid state sensor be offered on a unit of another model at all?
   - If yes, should the application warn when one is entered, and at which level: info, warning or critical?
2. **A unit with no cell entered.** A diver creates a unit and enters none of its cells: the home screen then has no age warning to show for it, and the unit looks like a unit whose cells are fine.
   - Should the application warn that the cells of the unit are not entered?
   - If yes, at which level, and does the same apply to a unit with only some of its positions entered?

---

## 9. What I did not read or could not settle

- I did not read docs/step-5/research/uiux.md or the defaults P1 to P27 of the plan in full: only the row "Architecture" (plan L56) and "One owner for each shared file" (L199).
- I did not read the invented cell types file "F" to confirm that it holds a level with a hardware condition and two kinds of cell. rules.md cites R13.14 to R13.16 for the first; the test of E needs both.
- I did not read whether an invented file can be sealed, for the test of the draft notice.
- I did not find which test leaves the `/tmp/ccr_db_test_*` folders.
- I did not check what `decodeModelFileText` does with the body of a retired model whose cell types are no longer in the shipped file. Open point 9 sets the safe side either way.
- I ran no build and no test. The line numbers are those of `main` at `38af50e`.

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/data/db/local_database.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/startup/application_data.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/catalogue_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/rules/cell_age.dart
- /home/arnaud/Code/universal-ccr-checklist/docs/step-7/rules.md (section 2.9)
