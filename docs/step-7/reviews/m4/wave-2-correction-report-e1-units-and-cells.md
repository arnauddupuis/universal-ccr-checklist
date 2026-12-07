## Task E, correction round 1 (M4 wave 2, D45): units and cells

All 11 corrections are done. `tools/check.sh` exits 0 on `1ef1d38` and the tree is clean. Schema version 2, the kept files, the fingerprints and the form of the hash did not move.

### `tools/check.sh`
I ran it on `1ef1d38` with a clean tree and `TMPDIR` set to my scratch folder. Log: `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/check2.log`.
```
00:40 +2591 ~1: All tests passed!
test report: 93 suites, 1 skipped test(s), 1 allowed
coverage: 8011 of 8219 lines = 97.47% (minimum 85%), 84 files under lib/, 8 excluded
== integration tests on the Linux target
...
00:36 +4: All tests passed!
PASS
exit=0
```
- The Linux integration tests are part of `check.sh`, and they passed.
- `python3 -I tools/gate.py M4` prints `M4: 32 requirements, 12 not proven`. This is unchanged: no test of this round names a requirement.

### Commits and tree
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-2`, branch `worktree-wf_44d224c3-b5c-2`.
- Started from `a0d7fb8`. Ended on `1ef1d38` (`1ef1d3846b4befb94eba40411bd6905e45f8d62e`).
- Commits:
  - `edb9810`: the code and its tests (corrections 1, 2, 3, 4, 7, 8, 9 and most of 10).
  - `f35cb1a`: the test over the shipped files, the wall test, and `database.md` (corrections 5, 6, the rest of 10).
  - `1ef1d38`: one precision in `database.md`.
- `git status --short`: empty.

### The corrections
All faults ran on a copy of `f35cb1a` in my scratch folder. Only `database.md` changed after that.
- My faults script: `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/my_faults.py`. Output in `my_faults.out` and `my_faults_rerun.out`; logs in `mylogs/`. It runs `test/data` and `test/startup`.
- Each fault below exited 1, and the named tests failed.

**1. `deleteCell` (D45 (i)): done, `edb9810`.**

What references a cell in `schema.drift`, and what the deletion does with each:
- **`answer_values.cell_id`** (the values of runs of any status): the deletion is refused while one value points to the cell. The trigger `cells_pointed_no_delete` also refuses it behind the layer.
- **Copies of the cells in a run:** there are none outside the values (`cell_position`, `cell_type_key`, `cell_technology`). The hash holds only the value fields. Nothing to do.
- **`cell_notifications.cell_id`:** the rows are deleted in the same transaction, by the layer itself. The trigger `cells_deleted_leave_no_notification` and the `ON DELETE CASCADE` back this up.

What was built:
- `LocalDatabase.deleteCell(int cellId)` and `UnitsRepository.deleteCell(int cellId)`. No change of the schema.
- The refusals, in this order:
  1. `runInProgress` while a checklist is in progress on the unit.
  2. Then `valuesPointToCell` while a value points to the cell.
- Not refused on an archived unit.
- Announces `DataChange({cells, cellNotifications}, unitId)`.
- In the pinned list of `test/data/immutability_test.dart`, `deleteCell` is placed after `changeCell`, with a comment giving its reason (D45 (i)).

Tests:
- **Layer** (`units_cells_settings_test.dart`, "a cell entered by mistake is deleted…"):
  - Each refusal leaves every row of every table unchanged (raw dump of the file).
  - After a kept deletion, the run tables are unchanged and `verifyClosedRunHashes` gives the same report.
  - A raw `DELETE` of a cell that a value points to is still refused by the trigger.
  - The deletion is kept on an archived unit.
  - The signal map of the change-signal test has entries for a kept and a refused `deleteCell`.
- **Repository** (`units_repository_test.dart`, group "a cell deleted, entered by mistake"):
  - Refusals with the file unchanged: the snapshot now also holds the notifications and the runs with their values.
  - The signal, and an archived unit.
  - A separate test undoes a mistaken change: the new cell is deleted, then the old cell's removal date is cleared, and the snapshot and `unitsToday` are equal to before the change.

Faults (`my_faults.py`):

| Fault | What failed |
|---|---|
| no run check | layer test, signal test, repository test |
| no values check | layer test and repository test: `threw ConstraintViolationException(rule): row that a run points to: cells`. So the trigger holds. |
| values checked before the run | layer test |
| signal without the notifications | signal test |
| signal without the unit | signal test and repository test |
| refused on an archived unit | layer test and repository test |
| repository without `withDiverRefusals` | repository test |

**2. A row that is gone (D45 (f)): done, `edb9810`.**
- New in `diver_refusal.dart`, exported with `DiverRefusedException` by `units_repository.dart` and `diver_settings_repository.dart`:
  - `enum DiverRowKind { unit, cell, model, level }`;
  - `DiverRowGoneException(kind, id)`, which implements `Exception`;
  - `withRowOf`.
- It replaces the `StateError` everywhere a screen can meet one:
  - `correctUnit`, `deleteUnit`, `archiveUnit`, `unarchiveUnit`, `addCell`, `changeCell`: unit;
  - `correctCell`, `setRemovalDate`, `clearRemovalDate`, `deleteCell`: cell;
  - `recordedChecklistsBefore`: cell, in place of 0;
  - `addUnit`: model;
  - `chooseDefaultUnit`: unit.
- `unit()` and `cell()` still return null. Each interface method documents the exception.
- Tests:
  - `units_repository_test.dart`, "a row that is gone": all 12 writes, nothing written, reads give null;
  - `diver_refusal_test.dart`: `withRowOf` on its own;
  - the five old `throwsStateError` in the repository tests and the one in the settings test now expect the typed exception.

Faults:

| Fault | What failed |
|---|---|
| `withRowOf` never converts | 5 tests |
| `withRowOf` never converts the foreign key | `diver_refusal_test` |
| `withRowOf` ignores `exists` | `diver_refusal_test` |
| `recordedChecklistsBefore` without the check | gone test |
| settings without `withRowOf` | settings default-unit test |
| `addUnit` raises `StateError` | 2 tests |
| `addCell` raises `StateError` | 2 tests |
| `deleteUnit` without `_ofUnit` | 2 tests |
| wrong kind for a cell | 2 tests |

**3. `CellToday.dates` (D45 (j)): done, `edb9810`.**
- `final CellDatesToday? dates;`, from one private `_dates(...)` call that `cell()` also uses (same file as it applies now, same unit options).
- It is `CellDatesNotRead` when the file cannot be built, and null only where `CellDetail.dates` is null (never on the home screen).
- Tested in the edit test, the hardware test and the shipped test.
- Faults:
  - home dates taken from the shipped file: the shipped test, the hardware test and the edit test fail;
  - home dates null: the shipped test and the hardware test fail.

**4. The missing tests (READS 1, 2, 4, 5, 9, 17): done, `edb9810`.**
Faults A and B were adapted to the shared `_dates` call; D, E and F use the reviewer's patterns.
- **A** (no hardware options): fails "a level that applies only with a hardware option…". That test now compares `cell().dates` and the `unitsToday` dates with `ageLimitDates`, and checks that equipped and bare differ.
- **B** (`cell()` dates from `content.cellTypes`): fails 4 tests, including "an edit of a level applies at the next read…". That test now checks `cell().dates` and the `unitsToday` dates against `asTheyApplyNow()`, and that they are not the shipped dates.
- **D:** fails the new "the default unit that the diver chose is the default unit of the home screen…".
- **E:** fails the screen-of-a-unit test, which now has a unit whose only run is aborted.
- **F:** fails the new "a model with one retired and one current body…" and "an option that the current body … no longer names…".

**5. Probe 1 adopted: done, `f35cb1a`.**
- New file: `test/data/repositories/units_repository_shipped_test.dart`.
- It reads the real `assets/checklists`. It types no domain value:
  - cell types and levels come from the content;
  - the cell dates are fixtures placed around the days that `ageLimitDates` gives for an anchor cell;
  - the edit is the shipped number + 1, a fixture offset;
  - the set-aside file changes the edited level to another `WarningLevel` word.
- Three passes: as shipped, after the edit, after the reseed. Each pass compares age and dates on `unitsToday`, `unit()` and `cell()` with `judgeCellAge` and `ageLimitDates`, and checks that nothing is dropped.
- It fails on the home-dates and B faults.

**6. The wall test: done, `f35cb1a`.**
- `screens_reach_the_repositories_test.dart` now resolves `..` in `package:` paths and reads every `if (...) '<address>'` of an import or export.
- Its fixtures hold both forms, plus a conditional export with a double-quoted `./` address. Its negative cases hold a package path with `..` that leaves the layer, and a conditional import that stays out of the layer.
- Faults: no `..` normalisation fails it; no conditional address fails it.

**7. `correctCell` with position 0 and -1: done, `edb9810`.**
- Refused as `cellBeyondCount` before the layer.
- Tested in "a cell corrected, removed, put back and changed…".
- Fault (the check removed): that test fails.

**8. The R8-named test: done, `edb9810`.**
- Renamed "a recorded checklist dated on the new installation date itself is not counted: decision D40 (g) counts those "dated before the new date", strictly".
- In `database.md`, "The writes", R8 is dropped from that sentence.
- Fault E21 still fails it, and the layer test.

**9. The R9 test: done, `edb9810`.**
- The R9 test keeps only the open part: every shipped type is offered, with its name and kind, and a cell of each is added to a "trial" unit.
- New test in the writes group: "a cell type that a later version no longer ships…" (not offered; `addCell` and `changeCell` refused, nothing written; dates still corrected; no name or kind; cannot be judged).
- Faults: E25 now fails only that new test, not the R9 test. E12 also moved to it.

**10. Comments and `database.md`: done, `edb9810` and `f35cb1a`.**
- Interface comments:
  - `deleteUnit` and `deleteCell`: the caller deletes through the scheduler, which cancels only once the deletion is kept (D45 (o)); a refused deletion cancelled nothing.
  - `setRemovalDate`, `clearRemovalDate`, `changeCell`: what happens to the reminders (D40 (l), D43 (ab)); the scheduler acts on the change signal.
  - `CellDetail.age`, `CellDetail.dates`, `CellToday.dates`: a removed cell has no age and no dates; a screen tells "removed" by `cell.installed`, not by a null.
- `database.md`:
  - "no cell types file can hold a hardware condition on a level", with the decoder and checklist-format.md L397 as sources;
  - "A row that is gone";
  - the list of what the scheduler does around a deletion;
  - "Deleting a cell" and what references a cell;
  - the tests;
  - decision rows 66 to 68.

**11. Nothing that was right moved.**
- **Reviewer's writes faults** (copy at `faults_writes.py`, output in `writes_faults.out`):
  - Only E05, E06 and E07 needed new patterns, because the calls are now wrapped; their meaning is unchanged.
  - Every fault still fails a test except E09 and E10, which already passed alone at review and are kept by D45 (l).
  - R8 still fails only the R8 test.
  - E01 now also fails the aborted-only unit test.
- **Reviewer's reads faults G to N** (their `faults.py`, output in `reads_faults.out`): G, H, I, J, K, L and N each fail a test. M survives, kept by D45 (l). C was not run (D45 (l)).
- **Writes probe**, run before and after (`writes_probe_before.txt`, `writes_probe_after.txt`):
  - Unchanged except these lines:
    - `correctCell pos 0` and `pos -1` print `DiverRefusedException(cellBeyondCount)` instead of `ConstraintViolationException(check)`;
    - the nine "gone" lines (`changeCell`, `setRemovalDate`, `clearRemovalDate`, `archiveUnit`, `unarchiveUnit`, `deleteUnit`, `correctUnit`, `recordedChecklistsBefore`, `chooseDefaultUnit`) print `DiverRowGoneException(unit|cell 9999)` instead of `StateError` or `OK 0`.
- **Reads probes** 1 to 4: all pass (`reads_probe_after.txt`).
- **Wall probes:**
  - b (package path with `..`) and c (conditional import) now FAIL the wall test: "Actual: ['lib/ui/zzprobe/probe_b_package_dotdot.dart -> lib/data/db/local_database.dart']" and the same for probe c.
  - a and d (`LevelEditor.database`) still pass. They are left for the second implementer.

### Decisions taken
1. **`deleteCell` reuses `valuesPointToCell`:** I added no new `Refusal` or `DiverRefusal` value, and `runInProgress` is checked first (decision row 66). The screen chooses its sentence by the call it made, as already done for `cellBeyondCount`.
2. **`DiverRowKind` has `model` as well as unit, cell and level:** `addUnit` with a missing model also had a `StateError`.
3. **A `StateError` stays in three places:** `_Reading.model`, `typeKeyOf`, and the model of an existing unit in `correctUnit`. The schema guarantees these rows exist (foreign keys, and no model or cell type is ever deleted), so a missing one means a broken file, not a row deleted meanwhile. This is commented in the code and in `database.md`.
4. **`withRowOf` converts only two errors:** a `StateError` or a foreign-key `ConstraintViolationException`, and only when the row is then read as gone. It never converts a refusal.
5. **`CellToday.dates` is nullable:** it has the same type as `CellDetail.dates`, as the brief says, although it is never null on the home screen.
6. **The repository test snapshot is wider:** "the file unchanged" in `units_repository_test.dart` now also covers the notification memory and the runs with their values.

### The API that the next waves use
`lib/data/repositories/units_repository.dart` exports `CalendarDate`, `DataArea`, `DataChange`, `NewCell`, `UnitCorrection`, `ManufactureDate`, all of `cell_age_today.dart`, and `DiverRefusal`, `DiverRefusedException`, `DiverRowGoneException`, `DiverRowKind`.

`diver_settings_repository.dart` exports `DataArea`, `DataChange`, `MeasurementSystem`, the same four of `diver_refusal.dart`, and `NamedOption`, `UnitSummary`.

```dart
// diver_refusal.dart
enum DiverRefusal { runInProgress, valuesPointToCell, recordedRuns, archivedUnit, secondInstalledCell,
  cellBeyondCount, removalBeforeInstallation, cellsOverlap, emptyName, textNotStorable,
  cellCountNotAllowed, optionNotOfModel, modelRetired, cellTypeNotOffered }
final class DiverRefusedException implements Exception { const DiverRefusedException(this.refusal); final DiverRefusal refusal; }
enum DiverRowKind { unit, cell, model, level }
final class DiverRowGoneException implements Exception { const DiverRowGoneException(this.kind, this.id); final DiverRowKind kind; final int id; }
DiverRefusal? diverRefusalOf(Refusal refusal);
Future<T> withDiverRefusals<T>(Future<T> Function() write);
Future<T> withRowOf<T>(DiverRowKind kind, int id, Future<bool> Function() exists, Future<T> Function() write);

// units_repository.dart: value types
final class NamedOption extends FormatValue { const NamedOption(this.key, this.name); final String key; final Decided<LocalizedText>? name; }
final class UnitSummary extends FormatValue { UnitSummary({required this.id, required this.name, required this.modelId, required this.modelKey,
  required this.modelName, required this.cellCount, required List<NamedOption> options, required this.archivedOn, required this.showsDraftNotice});
  final int id; final String name; final int modelId; final String modelKey; final Decided<LocalizedText>? modelName; final int cellCount;
  final List<NamedOption> options; final CalendarDate? archivedOn; bool get archived; final bool showsDraftNotice; }
final class CellView extends FormatValue { const CellView({required this.id, required this.unitId, required this.position, required this.cellTypeId,
  required this.typeKey, required this.typeName, required this.kind, required this.manufactureDate, required this.installationDate, required this.removalDate});
  final int id; final int unitId; final int position; final int cellTypeId; final String typeKey; final Decided<LocalizedText>? typeName;
  final Decided<CellKind>? kind; final ManufactureDate? manufactureDate; final CalendarDate? installationDate; final CalendarDate? removalDate; bool get installed; }
final class CellToday extends FormatValue { const CellToday(this.cell, this.age, this.dates); final CellView cell; final CellAgeToday age; final CellDatesToday? dates; }
final class PositionToday extends FormatValue { PositionToday(this.position, List<CellToday> cells); final int position; final List<CellToday> cells; }
final class UnitToday extends FormatValue { UnitToday(this.unit, List<PositionToday> positions); final UnitSummary unit; final List<PositionToday> positions; }
final class HomeUnits extends FormatValue { HomeUnits(List<UnitToday> units, {required this.defaultUnitId}); final List<UnitToday> units; final int? defaultUnitId; }
final class UnitDetail extends FormatValue { UnitDetail({required this.today, required List<CellView> removedCells, required this.checklistInProgress,
  required this.hasRecordedChecklists, required this.modelRetired, required List<int> cellCountsAllowed, required List<NamedOption> optionsAllowed});
  final UnitToday today; final List<CellView> removedCells; final bool checklistInProgress; final bool hasRecordedChecklists; final bool modelRetired;
  final List<int> cellCountsAllowed; final List<NamedOption> optionsAllowed; }
final class CellDetail extends FormatValue { const CellDetail({required this.cell, required this.unit, required this.age, required this.dates});
  final CellView cell; final UnitSummary unit; final CellAgeToday? age; final CellDatesToday? dates; }
final class CellTypeChoice extends FormatValue { const CellTypeChoice({required this.id, required this.typeKey, required this.name, required this.kind});
  final int id; final String typeKey; final Decided<LocalizedText> name; final Decided<CellKind> kind; }
// cell_age_today.dart (unchanged): CellAgeToday = CellAgeJudged{warnings: List<ShownWarning>, notDecided, cannotJudge} | CellAgeNotJudged;
//   CellDatesToday = CellDatesRead(CellAgeDates dates) | CellDatesNotRead

abstract interface class UnitsRepository {
  Future<HomeUnits> unitsToday(CalendarDate today);
  Future<List<UnitSummary>> currentUnits();
  Future<List<UnitSummary>> archivedUnits();
  Future<UnitDetail?> unit(int unitId, CalendarDate today);
  Future<CellDetail?> cell(int cellId, CalendarDate today);
  Future<List<CellTypeChoice>> cellTypesOffered();
  Future<int> addUnit({required int modelId, required String name, required int cellCount, Set<String> hardwareOptions = const {}});
  Future<void> correctUnit(int unitId, db.UnitCorrection correction);
  Future<void> deleteUnit(int unitId);
  Future<void> archiveUnit(int unitId, CalendarDate date);
  Future<void> unarchiveUnit(int unitId);
  Future<int> addCell(db.NewCell cell);
  Future<void> correctCell(int cellId, {required int cellTypeId, required int position,
    required ManufactureDate? manufactureDate, required CalendarDate? installationDate});
  Future<int> recordedChecklistsBefore(int cellId, CalendarDate newInstallationDate);
  Future<void> setRemovalDate(int cellId, CalendarDate date);
  Future<void> clearRemovalDate(int cellId);
  Future<int> changeCell(int unitId, int position, {required int cellTypeId, required CalendarDate date, ManufactureDate? manufactureDate});
  Future<void> deleteCell(int cellId);                       // NEW
  Stream<db.DataChange> changes();
}
class DatabaseUnitsRepository implements UnitsRepository { const DatabaseUnitsRepository({required this.database, required this.content, required this.cellTypes}); }

// diver_settings_repository.dart
final class DiverSettingsView extends FormatValue { DiverSettingsView({required this.name, required this.measurementSystem,
  required this.chosenDefaultUnitId, required this.defaultUnit, required List<UnitSummary> choosableUnits});
  final String? name; final db.MeasurementSystem? measurementSystem; final int? chosenDefaultUnitId; final UnitSummary? defaultUnit; final List<UnitSummary> choosableUnits; }
abstract interface class DiverSettingsRepository {
  Future<DiverSettingsView> read();
  Future<void> setName(String? name);
  Future<void> setMeasurementSystem(db.MeasurementSystem system);
  Future<void> chooseDefaultUnit(int? unitId);
  Stream<db.DataChange> changes();
}

// lib/data/db/local_database.dart, LocalDatabase (for the scheduler of wave 4, not a screen):
Future<void> deleteCell(int cellId);                         // NEW
```

What each call throws:

| Call | `DiverRowGoneException` | Refusals (`DiverRefusedException`) |
|---|---|---|
| `addUnit` | model | `modelRetired`, `cellCountNotAllowed`, `optionNotOfModel`, `emptyName`, `textNotStorable` |
| `correctUnit` | unit | as `addUnit` for the fields given, `runInProgress`, `cellBeyondCount` |
| `deleteUnit` | unit | `runInProgress`, `recordedRuns` |
| `archiveUnit` | unit | `runInProgress` |
| `unarchiveUnit` | unit | none |
| `addCell` | unit | `cellTypeNotOffered`, `cellBeyondCount`, `runInProgress`, `secondInstalledCell`, `cellsOverlap` |
| `correctCell` | cell | `cellTypeNotOffered`, `valuesPointToCell`, `runInProgress`, `cellBeyondCount` (now also below 1), `secondInstalledCell`, `removalBeforeInstallation`, `cellsOverlap` |
| `recordedChecklistsBefore` | cell | none |
| `setRemovalDate` | cell | `runInProgress`, `removalBeforeInstallation`, `cellsOverlap` |
| `clearRemovalDate` | cell | `runInProgress`, `secondInstalledCell`, `cellBeyondCount`, `cellsOverlap` |
| `changeCell` | unit | `cellTypeNotOffered`, `cellBeyondCount`, `runInProgress`, `removalBeforeInstallation`, `cellsOverlap` |
| `deleteCell` | cell | `runInProgress`, then `valuesPointToCell` |
| `chooseDefaultUnit` | unit | `archivedUnit` |

`deleteCell` announces `DataChange({cells, cellNotifications}, unitId)`.

### For the second implementer (the level editor: D45 (d), (e), (g), (h))
- **What you can use:** `DiverRowGoneException` with `DiverRowKind.level` exists for the editor's level that is gone. `withRowOf(kind, id, exists, write)` and `withDiverRefusals` are in `diver_refusal.dart`.
- **`LevelEditor` is untouched:** it still throws `StateError('no level …')` and `RefusalException`.
- **Wall probes:** `probe_a_editor_database.dart` and `probe_d_diverdata.dart` in `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e/probes/wall/` still pass the wall test and `flutter analyze`. After your round they must not compile (no public `database`) or must fail the test.
- **Tests that build `LevelEditor(database: ..., content: ...)` directly** (to adapt with the editor's constructor):
  - `units_repository_test.dart` ("an edit of a level applies at the next read…");
  - the new `units_repository_shipped_test.dart` (twice);
  - `level_editor_test.dart`;
  - `local_database_test.dart`.
- **`database.md`, "The repositories of the screens":** it still says `level_editor.dart` exports `RefusalException` (D45 (e)).
- **Scratch tools:** `faults_writes.py` and `faults_reads.py` in my scratch folder are adapted to the current code.

### Changes needed in files that are not mine
None.
- `rules.md` 2.9 is for task G of wave 3 (D45 (l)): "no cell types file can hold a hardware condition on a level", and the narrower pairing.
- The scheduler method that deletes through itself is task F's (D45 (o)).

### What I did not do
- **The editor of the levels and its public `database`** (WRITES M1, READS 3 and 7): left to the second implementer.
- **D45 (l):** no light read of the runs of a unit, no single snapshot for the home screen, nothing for the redundant conditions (E09, E10, M, C), no change to `rules.md`.
- **No schema change:** `schema.drift`, `drift_schemas/` and the kept files are untouched.
- **No test for the foreign-key race:** a unit deleted between the repository's pre-check and the layer's insert in `addCell` is not tested on a real database. `withRowOf` is tested on its own for that error.
- **Scratch clean-up:** the scratch copy `proj/` has had its `build` and `.dart_tool` deleted. The scripts, logs and probe outputs stay in `/tmp/claude-1000/s/255942815893/scratchpad/m4w2-e`.

### Questions for Arnaud
None.
