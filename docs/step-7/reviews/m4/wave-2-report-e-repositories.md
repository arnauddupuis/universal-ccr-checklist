## Task E (M4, wave 2): the repositories that the screens read and write

All seven points of the task are built. `tools/check.sh` exits 0 on my last commit and the tree is clean. My tests now name CHK-01e. Each of the 22 faults I tried was caught by at least one test.

### `tools/check.sh` result
I ran it on `d52f3a5` with `TMPDIR` set to my scratch folder. Last lines of `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/check1.log`:
```
test report: 92 suites, 1 skipped test(s), 1 allowed
coverage: 7929 of 8157 lines = 97.20% (minimum 85%), 84 files under lib/, 8 excluded
...
00:50 +4: .../integration_test/durable_saving_test.dart: (tearDownAll)
00:50 +4: All tests passed!
PASS
exit=0
```
- The Linux integration tests are part of `check.sh` and passed.
- `python3 -I tools/gate.py M4` prints **"M4: 32 requirements, 12 not proven"** (13 before). CHK-01e is now proven. Still not proven: PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01f, CHK-17, CHK-18, CHK-19.

### Worktree and commits
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-2`
- Branch: `worktree-wf_44d224c3-b5c-2`
- Started from `018d102`; ended on `d52f3a5` (`d52f3a51c7c5b841575f4ebbdf2509aa55ccd0ae`).
- `git status --short`: empty.

| Commit | What |
|---|---|
| `a91ad99` | The repositories; `DiverData` hands them out instead of the layer; the draft-notice rule made public |
| `10e5343` | Their tests, and the source test that keeps the screens off the layer |
| `37de5aa` | D43 (u): the three test calls in `local_database_test.dart` |
| `d52f3a5` | `database.md` |

### What I built
1. **Typed refusals** (`lib/data/repositories/diver_refusal.dart`, `a91ad99`).
   - `enum DiverRefusal` has 14 values:
     - eight from the layer: `runInProgress`, `valuesPointToCell`, `recordedRuns`, `archivedUnit`, `secondInstalledCell`, `cellBeyondCount`, `removalBeforeInstallation`, `cellsOverlap`;
     - six checked by the repository before a write: `emptyName`, `textNotStorable`, `cellCountNotAllowed`, `optionNotOfModel`, `modelRetired`, `cellTypeNotOffered`.
   - `DiverRefusedException(refusal)` carries the value and no text.
   - `diverRefusalOf(Refusal)` is a `switch` with no default: a new value of `Refusal` will not compile until it is placed. `notShipped`, `shownAlready` and `levelNotDecided` map to null and are rethrown as they are.
   - `withDiverRefusals(write)` does the mapping around a write.
   - Tests: `test/data/repositories/diver_refusal_test.dart`.
2. **The age of a cell as a screen shows it** (`cell_age_today.dart`).
   - `classifyCellAge(RunJudgement)` sorts the rules' result into:
     - the warnings (`ShownWarning` with `mayBeHigher` and `atLeast`);
     - `notDecided` (entries that wait for a question, "not decided yet");
     - `cannotJudge` (entries not judged for another reason, D43 (o)).
   - Pairing follows rules.md 2.9: `wouldRaise`, same cell, `what == limit.key`. Nothing is dropped and the order of the rules is kept.
   - `CellAgeNotJudged` and `CellDatesNotRead` stand for "the cell types file cannot be built".
   - The file holds no domain value. It re-exports the types of the rules that a screen needs.
   - Tests: `cell_age_today_test.dart`.
3. **The repository of units and cells** (`units_repository.dart`: `UnitsRepository`, `DatabaseUnitsRepository`).
   - Reads: `unitsToday`, `currentUnits`, `archivedUnits`, `unit`, `cell`, `cellTypesOffered`.
   - Writes: every write of D40 (c) to (g), plus `recordedChecklistsBefore` and `changes()`.
   - It judges each cell itself: `judgeCellAge` / `ageLimitDates` with `runCellOf`, the cell's own type key, `asTheyApplyNow()` read again at each read, the unit's `hardwareOptions`, and the caller's `today`. It has no clock.
   - "Installed" means no removal date (D43 (l)).
   - The documentation of `deleteUnit`, `archiveUnit` and `changeCell` says that they cancel no notification and write nothing of the notification memory.
   - Tests: `units_repository_test.dart`, 22 tests on a real temporary database.
4. **The diver's settings** (`diver_settings_repository.dart`).
   - `read()` gives name, `measurementSystem` (null means "not chosen"), `chosenDefaultUnitId`, `defaultUnit` and `choosableUnits`.
   - Also `setName`, `setMeasurementSystem`, `chooseDefaultUnit`, `changes()`.
   - Tests: `diver_settings_repository_test.dart`; the CHK-01e test quotes REQUIREMENTS.md L165 word for word.
5. **`DiverData` and `OpenedData`** (`lib/startup/application_data.dart`).
   - `DiverData` now has `units()`, `diverSettings()` and `levelEditor()`. `database()` is gone.
   - `OpenedData` adds `units` and `diverSettings`, and keeps `database` and `currentCellTypes` for wave 4.
   - The repository files export the layer value types a screen needs: `DataChange`, `DataArea`, `NewCell`, `UnitCorrection`, `MeasurementSystem`, `ManufactureDate`, `CalendarDate`.
   - `screens_reach_the_repositories_test.dart` holds two things:
     - no file under `lib/ui`, `lib/navigation` or `lib/widgets` imports or exports `lib/data/db`;
     - outside `lib/data/db`, only `level_editor.dart` calls or tears off `editLevel` / `resetLevel`, with comments stripped.
   - `runCellOf` has not moved.
   - The test in `test/startup/application_data_test.dart` was rewritten.
6. **D43 (u)**.
   - In `test/data/db/local_database_test.dart`, the shipped row is now taken once, before the edit, and used in the four `editLevel` calls (the edit itself and the three after it).
   - **The `ccr_db_test_*` folders:** I did not fix this, and I don't think it can be fixed in `testFolder()`.
     - Two complete runs left nothing: `test/data` plus `test/startup`, and the whole of `check.sh`, both with `TMPDIR` set to my scratch folder.
     - A run of `flutter test test/data/db` killed after 12 s left exactly three `ccr_db_test_*` folders, and one `flutter_tools.*` folder of Flutter itself.
     - So the folders come from interrupted runs (for example the VS Code crash in wave 1). Teardowns cannot run after a SIGKILL.
     - Deleting old folders at the start of a run could delete the live folders of another agent's run, so I left `testFolder()` unchanged.
7. **Documentation**: in `docs/step-7/database.md`, four rows in "Where things are", a new section "The repositories of the screens", and a paragraph under "Errors".

### Where I left the map, and why
- `UnitToday` and `UnitDetail` contain a `UnitSummary` instead of extending it. I added `currentUnits()`, which the settings repository needs.
- A cell's kind (`CellView.kind`, `CellTypeChoice.kind`) is `Decided<CellKind>` from the shipped file, not the layer's `CellTechnology?`. A kind the sheet left open keeps its question, and names and kinds come from one source.
- `CellDetail.age` and `dates` are null for a removed cell: a removed cell is not judged.
- `UnitDetail.modelRetired` is added.
- Positions run from 1 to the unit's number of cells, or further if a cell is installed beyond it, so nothing is dropped.
- **Hardware options:** a shipped cell types file cannot hold a hardware condition on a level. The decoder refuses it (`limitHardwareNotAllowed`). The hardware test therefore judges with a file given by the test (`trial.Trial().cellTypes()`), not with a seeded file. With today's shipped files, the options of a unit change nothing.
- `addCell` checks the position against the unit before the call. Without this, the layer would raise a raw `ConstraintViolationException`.
- **`level_editor.dart`:** one export line added, no behaviour change. It exports the layer's level types and `RefusalException`, so an editor screen never needs to import the layer. `LevelEditor` itself is unchanged.
- The draft-notice rule is now the public function `showsDraftNoticeOf` in `catalogue_repository.dart`. The catalogue's behaviour is unchanged and its tests pass.
- **Order of refusals in the layer:** when a value of the run in progress points to the cell, `correctCell` gets `valuesPointToCell` before `runInProgress`. The test tries the `runInProgress` case before saving the value.

### Requirements my tests now prove
- **CHK-01e**, in `diver_settings_repository_test.dart`:
  - a new file reads "not chosen";
  - Metric, Imperial, then Metric again are each read back after the file is opened again.
- Prepared without naming them (D43 (af)): CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-17, CHK-18, PLAT-21. No other requirement number appears in my tests.
- Present behaviour, not decided:
  - R9: every cell type is offered on every unit;
  - R10: a unit with no cells entered has empty positions and no warning;
  - R8: a run dated on the new installation date itself is not counted.

### Faults (`/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/faults.py`, log in `faults.log`)
Each fault was applied to a copy of the project, its tests were run, and the fault was undone. Every one exited 1; the failing test is given. With no fault: exit 0, "+89: All tests passed!".

| Fault | What failed |
|---|---|
| F1 `runInProgress` mapped to `recordedRuns` | "every refusal of the layer is placed…" |
| F2 a `_ => null` default in place of `cellsOverlap` | the same |
| F3 pairing without the key check | "an entry of another key, of another cell…", "two warnings of one cell, one paired…" |
| F4 pairing without the cell check | "an entry of another key, of another cell…" |
| F5 entries of `cannotJudge` dropped | "nothing is dropped…" |
| F6 `judgeCellAge` without `hardwareOptions` | "a level that applies only with a hardware option…" |
| F7 judged with the shipped file | "an edit of a level applies at the next read…" (and the hardware test) |
| F8 the file read once and kept | the edit test, the unbuildable-file test, the hardware test, the R9 test |
| F9 the first cell's type key used for every cell | "the age of each installed cell is what the rules give for it…" |
| F10 archived units on the home screen | "every unit that is not archived…" |
| F11 removed cells judged | the home test, "a cell changed on a day after today…", "a removal date cleared…" |
| F12 `cellsInstalledAt(today)` used for "installed" | "a cell changed on a day after today…" |
| F13 `FrozenCopiesException` read as "no warning" | "a cell types file that cannot be built…" |
| F14 no cell-count check before `addUnit` | "a unit: created…", "a unit corrected…" |
| F15 no draft notice when no body can be read | "a unit of a model whose body can no longer be read…" |
| F16 measurement system always written as Imperial | the CHK-01e test |
| F17 `archivedUnit` mapped to null | "the default unit…" |
| F18 a name of spaces stored as typed | "the diver's name…" |
| F19 a new repository at each `DiverData.units()` | the application_data test |
| F20 no offered-type check before `addCell` | "a cell added…", the R9 test |
| F21 a file in `lib/ui` that tears off `e.database.resetLevel` | "the edit of a level and its reset are called by LevelEditor alone" |
| F22 a file in `lib/widgets` that imports `local_database.dart` | "no file of lib/ui, lib/navigation or lib/widgets imports…" |

### Decisions taken
1. A unit's name is stored as typed, including leading or trailing spaces; only a name that is empty once its spaces are cut is refused (D43 (q)). A diver's name that is blank once its spaces are cut, or null, is stored as none; any other name is stored as typed.
2. A cell type is "offered" when it is not retired and is in the shipped file of this start. A type change to a type that is not offered is refused; correcting only the dates of a cell of a retired type is allowed.
3. A model's body is read from its newest non-retired definition, else its newest retired one: the first that decodes with this start's shipped files. The decoded bodies are cached for one read only.
4. Only `FrozenCopiesException` becomes `CellAgeNotJudged`. Any other error of `asTheyApplyNow` is thrown.
5. One exception style (`DiverRefusedException`), as `LevelEditor` and the layer do. A row that is gone gives a `StateError`, including for a nonexistent model in `addUnit` and a nonexistent unit in `addCell`.
6. Names and kinds of cell types come from `content.cellTypes`. Edits change levels only, never names or kinds.
7. Models that are not shipped follow the same draft-notice rule, so they show the notice (their sheet state is `none`).

### API for the next waves (one call each)
```dart
final units = await context.read<DiverData>().units();          // provider: wave 3 adds it in app.dart
final home = await units.unitsToday(today);                     // HomeUnits: units, defaultUnitId
// each u in home.units: u.unit (UnitSummary), u.positions -> PositionToday(position, cells)
// each c in cells: c.cell (CellView), c.age: CellAgeJudged(warnings[ShownWarning.atLeast], notDecided, cannotJudge) | CellAgeNotJudged
final detail = await units.unit(unitId, today);                 // UnitDetail? (checklistInProgress, hasRecordedChecklists, removedCells, cellCountsAllowed, optionsAllowed, modelRetired)
final cell = await units.cell(cellId, today);                   // CellDetail? (age, dates: CellDatesRead(CellAgeDates) | CellDatesNotRead; null when removed)
final types = await units.cellTypesOffered();                   // List<CellTypeChoice>
final id = await units.addUnit(modelId: m, name: 'A', cellCount: 3, hardwareOptions: {'x'});
await units.correctUnit(id, UnitCorrection(name: 'B'));
await units.deleteUnit(id);                                     // wave 4: scheduler.releaseUnit(id) BEFORE this
await units.archiveUnit(id, today);  await units.unarchiveUnit(id);
final c = await units.addCell(NewCell(unitId: id, cellTypeId: t, position: 1, installationDate: d));
final n = await units.recordedChecklistsBefore(c, newDate);     // before saving a corrected installation date
await units.correctCell(c, cellTypeId: t, position: 1, manufactureDate: ManufactureDate.month(2024, 1), installationDate: d);
await units.setRemovalDate(c, d);  await units.clearRemovalDate(c);
final fresh = await units.changeCell(id, 1, cellTypeId: t, date: today); // wave 4: forget the old cell's pending notifications after
units.changes().listen((change) => reload());
final settings = await context.read<DiverData>().diverSettings();
final view = await settings.read();                             // name, measurementSystem (null = not chosen), defaultUnit, choosableUnits
await settings.setName('x'); await settings.setMeasurementSystem(MeasurementSystem.metric); await settings.chooseDefaultUnit(id);
try { ... } on DiverRefusedException catch (e) { switch (e.refusal) { ... } }
// Wave 4 (not a screen): OpenedData.database and OpenedData.currentCellTypes for the scheduler; runCellOf from lib/data/repositories/run_closer.dart.
```

### Changes needed in files that are not mine
- **`lib/app.dart`** (wave 3, D43 (p)): `if (data case final DiverData diver) Provider<DiverData>.value(value: diver)`.
- **`docs/step-7/rules.md` 2.9**: the main session corrects it together with the home screen (D43 (o)). I did not edit it.
- **Task F:** nothing is needed. `runCellOf` has not moved, and the import test allows `lib/reminders`.
- **Task D:** nothing is needed.
- `test/support/app_fixtures.dart`: no change was needed.
- I corrected no existing test outside my own files except the three calls of D43 (u). The application_data test I rewrote is mine.

### What I did not do
- No screen, provider or text was added.
- Nothing of the notification memory.
- Nothing of `cellsInstalledAt` or past checklists (M5).
- No refusal for the cells of an archived unit.
- No change under `lib/data/db`, and no new layer method. A read saying whether values point to a cell, before the write, would need one; D43 (r) says to try the write instead.
- No fix of `testFolder()` for interrupted runs, for the reason given above.
- The scratch copy of the project has been deleted. The scratch folder keeps only the logs, `faults.py` and an empty `tmp` folder.

### Questions for Arnaud
None. R9 and R10 are already filed.
