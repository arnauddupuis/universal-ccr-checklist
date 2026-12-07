# Task A of M4, wave 1: the data layer and schema version 2 (continued after the crash)

Task A is finished. Schema version 2 is closed, with its kept file and its fingerprint. Every method that M4 needs is in the layer and tested, and `tools/check.sh` exits 0 on the last commit.

## tools/check.sh
I ran it on `ae4e118` with a clean tree. Last lines:
```
== coverage, with nothing hidden from it inside a source file
coverage: 7110 of 7287 lines = 97.57% (minimum 85%), 77 files under lib/, 8 excluded
== integration tests on the Linux target
...
00:28 +3: All tests passed!
PASS
exit=0
```
- Unit and widget tests: `+2362 ~1: All tests passed!`. The one skipped test was already there and is not mine.
- The Linux integration tests are run by `tools/check.sh` and pass.
- An earlier run, on `a0b7420`, exited 1 on `flutter analyze`: one `collection_methods_unrelated_type` in my new test. I fixed it in `ae4e118`.
- Logs: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-a/check1.log` (the failed run) and `.../m4-a/check2.log` (the passing run).

## Gate line
`python3 -I tools/gate.py M4` printed `M4: 32 requirements, 20 not proven`. It was 32 not proven at the start.

## Worktree, branch, commits
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e397a7dc-305-1`
- Branch: `worktree-wf_e397a7dc-305-1`
- Started from `3926c7d`, which is `main` merged into the branch, plus the uncommitted work of my predecessor.
- Ended on `ae4e118`.
- `git status --short` is empty.

Commits, all new (no amend, no merge, no push):
1. `1eb2bc7`: the predecessor's work as I found it, committed unchanged as a checkpoint.
2. `79963d3`: an identifier for each remembered notification; no change of cell while a run is in progress; the test of the migration from the kept file of version 1.
3. `0e86353`: tests of the units, cells, settings, notification memory and change signal.
4. `6e820bf`: tests of the level editor, of the catalogue for creating a unit, and of `DiverData`.
5. `a0b7420`: version 2 closed. `test/data/db/kept/closed_runs_v2.sqlite` written once, and the check that every later version keeps its rows.
6. `ae4e118`: `database.md` and `seeding.md`, plus the analysis fix.

## What the predecessor left, item by item, and what I did
I trusted the files on disk, not its notes. After `pub get`, regeneration, `analyze` (no issues) and the tests, the only failures were the three tests that need the kept file of version 2.

1. **Schema version 2.** Its parts and the migration step were done. Not done: the test of the migration from the kept v1 file, the kept file of v2, and the docs.
   - **Added:** an `id INTEGER PRIMARY KEY AUTOINCREMENT CHECK (id BETWEEN 1 AND 2147483647)` on `cell_notifications`, keeping `UNIQUE (cell_id, level_key, nearing_start)`. Task C numbers each Android notification from "a row that holds one notification, under a primary key" (its `lib/platform/notifications/notifications.dart`).
   - **New test file** `test/data/schema_version_2_test.dart`:
     - The kept v1 file, migrated, keeps every row of every v1 table and gets the new tables empty.
     - Its triggers, view and indexes equal those of a new v2 file. The four triggers that v2 changes carry their v2 text.
     - All 4 stored hashes match, and the file is accepted at its next opening (the fingerprint check).
     - A closed run is refused again.
     - A v1 file with two installed cells at one position migrates unchanged (more below).
     - Each new trigger holds on a raw connection with foreign keys and recursive triggers off.
   - **Kept file of v2:** the fixture of v1 (`makeFixture`) plus `addRowsOfVersion2`, which writes:
     - the settings: a name, Imperial, a default unit;
     - a 4-cell unit whose fourth cell was removed, brought back to 3 cells, with its first cell changed, then archived;
     - one notification scheduled and one shown.

     `migration_test.dart` checks those rows for every kept version from 2 on. A separate test runs the same writer on every run of the tests.
   - The v1 kept file and the v1 schema were checked unchanged against `3926c7d`.
2. **The methods of M4.** All were written; no test existed for any of them.
   - **Added:** `changeCell` and `clearCellRemovalDate` now refuse while a run is in progress on the unit (Decisions taken, 2).
   - **Added:** `rememberCellNotification` returns the entry's identifier, and `CellNotification.id` is read back.
   - **Tests:**
     - `test/data/db/units_cells_settings_test.dart`, 23 tests: units, the default unit, archive and delete, correcting a unit and a cell, clearing a removal date, changing a cell, cells installed at a date, counting closed runs before a date, the notification memory, the change signal.
     - `test/data/repositories/level_editor_test.dart`, 6 tests.
     - One catalogue test in `catalogue_repository_test.dart`.
     - One `DiverData` test in `test/startup/application_data_test.dart`.
3. **The checks that must keep holding.** The predecessor had already extended the pinned method list to match `Stream`. I left these unchanged and they pass:
   - "nothing outside lib/data/db imports drift";
   - "every run table has its triggers";
   - the vocabulary test.
4. **Docs.** Not started; I wrote them.
   - `database.md`: a new section "Version 2" (what it adds, what the app shows, the migration, the kept file, what M5 to M11 need), the table and index rows, the `RefusalException` row, the run copy now held by a trigger, and decisions 51 to 57.
   - `seeding.md`: the catalogue fields for creating a unit, a section on the level editor, and decisions 17 and 18.
5. **`tools/check.sh`.** The predecessor's line `drift_dev schema steps ... lib/data/db/schema_versions.g.dart` is the command that "Adding a schema version" asks for. I kept it.

## What version 2 holds (`lib/data/db/schema.drift`)
- **`diver_settings`**: at most one row, and a new file has none.
  - `diver_name`: never empty; no name is NULL.
  - `default_unit_id`: points to `units`, `ON DELETE SET NULL`. A trigger also empties it when that unit is deleted, for a connection without foreign keys.
  - `measurement_system`: `metric` or `imperial`, and **NULL until the diver chooses**. REQUIREMENTS.md, "Units: a setting, Metric or Imperial.", gives no default, so "not chosen" is a state of its own.
- **`unit_archives (unit_id, archived_on)`**: a separate table, so that `units`, which runs point to, is not rebuilt.
- **`cell_notifications`**: deleted with its cell. A cell that gets a removal date keeps its rows: the scheduler cancels what is still scheduled and then calls `forgetScheduledCellNotifications`; what was shown stays.
- **One installed cell per position**: triggers on insert and update, message `second installed cell`, not a unique index.
- **The number of cells of a unit** is compared with its installed cells only. Clearing a removal date beyond the number of cells is refused.
- **No run starts on an archived unit**: trigger, message `archived unit`.
- **A run in progress keeps its `cell_types_json`**: D40 (h).
- **Index `cells_of_a_unit`**.
- **The migration** writes the version and the application identifier inside its transaction. A migrated file holds the same SQL as a new one, so v2 has one fingerprint.

**What the app shows for a v1 file with two installed cells at one position (my decision, tested):** both cells, as stored, in `cellsOf` and `cellsInstalledAt`; nothing is hidden or chosen. A third cell at that position is refused. Each of the two can still be corrected or removed, and `changeCell` at that position removes both and installs one.

**What M5, M7, M8 and M11 need from the schema** (HANDOFF "Kept for later from M2", map 2.3):
- Added: the notification identifier above.
- M5: cells created on demand for a past checklist need `NewCell` with a removal date, which is code; their installation date waits for R2. The light read of runs is code too.
- M7: nothing.
- M8: the key rule for a user's model, the largest import length, and an import notice are code, or nothing to store yet.
- M11: the checks of an import are code.
- Left out: an editable 75%. F14 (a) is open, and relaxing the `CHECK` on `cell_type_levels` would rebuild that table.
- Left out: an "approximate" mark on a date. D40 (j) says there is none.

## Requirements my tests now name
All 12 are in `test/data/db/units_cells_settings_test.dart`, each quoting its sentence of REQUIREMENTS.md word for word:
- PLAT-11, CHK-01a: the name and the measurement system are stored, and a new file holds none.
- CHK-01b, CELL-04, CELL-05a: a unit takes each number of cells its invented model allows (3 or 4), never 5, at creation and when corrected.
- CHK-01c: the default-unit rule.
- CELL-01: identity.
- CELL-02, CELL-22: both dates, and a month without a day.
- CELL-03: the `cells` table has no column for the device that reads the cell.
- CELL-20: no move, and no change of type or position once a value points to the cell.
- CELL-19: one position per change, in one transaction.

CHK-01a, b and c are proven only as far as a data layer can. The settings screen (theme, language) and the unit screens are later waves.

`schema_version_2_test.dart` also names CHK-14 and CHK-37, which belong to M2, beside the migration that it really proves, as `migration_test.dart` already does. No other requirement of another milestone is named.

## Faults (12, in a copy in my scratch folder, each restored after its run)
Script and log: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-a/faults.py` and `.../faults.log`. Every fault made at least one test fail.

| Fault | Failing tests | What it printed |
|---|---|---|
| F1: insert trigger for one cell per position set to `WHEN 0 AND` | 5, including "one installed cell per position..." and the two-cells file test | `Expected: throws RefusalException ... secondInstalledCell / Actual: Future<int> / Which: emitted <4>` |
| F2: the cell count counts removed cells again | 5, including the layer test "the number of cells does not go below an installed cell" | `Expected: not 'CREATE TRIGGER units_cell_count_holds_its_cells ... WHERE unit_id = NEW.id)'` |
| F3: `cell_types_json` dropped from `runs_keep_their_unit_and_definition` | 3, including the D40 (h) level-editor test | `Expected: throws <Instance of 'SqliteException'>` |
| F4: `changeCell` leaves the old cell installed | 4, including CELL-19 | `Which: threw RefusalException(secondInstalledCell)` |
| F5: the default unit ignores the diver's choice | CHK-01c | `Expected: <2> Actual: <1>` |
| F6: `editLevel` accepts another warning level | the refusal test of the level editor | `Expected: throws ArgumentError / Actual: Future<void>` |
| F7: the signal is sent before the write | the change-signal test | `Expected: DataChange(cells, unit 1) Actual: DataChange(cells)` |
| F8: `correctCell` ignores the values that point to the cell | CELL-20 | `Expected: throws RefusalException ... valuesPointToCell` |
| F9: the migration does not recreate triggers and views | 4 migration tests | `Which: at location [23] is 'trigger cells_pointed_no_delete: ...'` |
| F10: a shown notification can be scheduled again | the notification test | `Expected: throws ... shownAlready / Actual: Future<int> / Which: emitted <1>` |
| F11: the catalogue gives no numbers of cells | the catalogue test | `Expected: [2, 4] Actual: []` |
| F12: the archived-unit trigger set to `WHEN 0` | 3 | `Expected: throws SqliteException ... 'archived unit' / Which: returned <null>` |

For the schema faults (F1, F2, F3, F12), some of the extra failures come from the changed schema no longer matching the kept fingerprint when a file is reopened. Each also failed its specific test.

## Decisions taken
1. Measurement system: NULL means "not chosen" in a new file. There is no settings row until the first write.
2. `changeCell` and `clearCellRemovalDate` are refused while a run is in progress on the unit (`Refusal.runInProgress`). This extends D40 (f) to a change of cell, so that two values of one run never belong to two cells at one position.
3. A notification identifier is `AUTOINCREMENT`, between 1 and 2147483647, and never given twice.
4. A file of version 1 with two installed cells at one position: both are shown, nothing is chosen (above).
5. `editLevel` refuses any change but the numbers, and refuses an undecided level. A level whose cell type is open but whose limit is decided can still have its number edited: the predecessor's test does this, and I kept it.
6. `LevelEditor.editNumber` edits bounds only, since no shipped level is a tolerance. `backToShipped` writes the shipped place, not edited and not retired, which also brings an edit left at an old place back to the new place.
7. The change signal is one broadcast `Stream<DataChange>`, sent after the transaction commits, for writes of this connection only, and closed with the database.
8. Archiving a unit twice keeps the first date. Archiving is refused while a run is in progress on the unit.
9. A unit with a run in progress counts as "recorded" for `deleteUnit` (`Refusal.recordedRuns`).
10. `defaultUnit` chooses only among units that are not archived. "Created first" means the smallest identifier.

## API for the next wave (one example call each)
How the screens reach it: `DiverData` (`lib/startup/application_data.dart`), implemented by `DatabaseApplicationData`, with `await data.database()` and `await data.levelEditor()`.

**Units**
- `await db.correctUnit(id, UnitCorrection(name: 'X', cellCount: 4, hardwareOptions: {'trial.O1'}));`
- `await db.deleteUnit(id);` throws `RefusalException(recordedRuns)` when a run points to the unit.
- `await db.archiveUnit(id, today);` and `await db.unarchiveUnit(id);`; `(await db.unit(id))!.archived`.
- `final u = await db.defaultUnit();` and `await db.chooseDefaultUnit(id);`

**Settings**
- `final s = await db.diverSettings();`
- `await db.setDiverName('Name');`
- `await db.setMeasurementSystem(MeasurementSystem.imperial);`

**Cells**
- `final c = await db.cell(id);`
- `await db.correctCell(id, cellTypeId: t, position: 2, manufactureDate: ManufactureDate.tryParse('2026-08'), installationDate: d);`
- `await db.clearCellRemovalDate(id);`
- `final newId = await db.changeCell(unitId, 1, cellTypeId: t, date: today, manufactureDate: m);`
- `final cells = await db.cellsInstalledAt(unitId, runDate);`
- `final n = await db.closedRunsWithValuesOfCellBefore(cellId, newInstallDate);`

**Levels**
- `await editor.editNumber(levelId, ExactDecimal.parse('12'));`
- `await editor.backToShipped(levelId);`

**Notifications**
- `final key = await db.rememberCellNotification(CellNotification(cellId: c, levelKey: 'cell-types.LV1', nearingStart: d, state: NotificationState.scheduled));`
- `await db.cellNotificationsOf(c);` and `await db.cellNotifications();`
- `await db.forgetScheduledCellNotifications(c);`

**Change signal**
- `db.changes().listen((DataChange ch) { if (ch.areas.contains(DataArea.cells)) reload(ch.unitId); });`

**Catalogue**
- `model.modelId`, `model.cellsAllowed`, `model.cellsByDefault`, `model.hardwareOptions` (each with `.id` and `.name`).

**Errors**
- `RefusalException.refusal` is one of: `runInProgress`, `valuesPointToCell`, `recordedRuns`, `archivedUnit`, `secondInstalledCell`, `cellBeyondCount`, `notShipped`, `shownAlready`.

## Changes I need in files that are not mine
`lib/data/seeding/frozen_copies.dart` and `seeding.dart` (mine only where a new column needs them). These are two points of D40 (i) that the seeding does not follow today, for the main session or a reviewer:
1. An edited level keeps its whole edit at the next seeding. If a later sheet changes the shipped warning level or side of that level, the edit keeps the old ones, against D40 (i): "the level word, the side and the edge stay those of the shipped level".
2. `seeding.md` keeps the user's number when the shipped value of an edited level becomes undecided (review R4 of part b). D40 (i) says "A level that the sheet has not decided cannot be edited".

None in shared files: the one line added to `tools/check.sh` is the schema-steps command that the task gives me.

## What I did not do
- The scheduler of the notifications, the screens and the settings of the shell: later waves.
- `NewCell` with a removal date, for cells created for a past checklist: M5, R2.
- The two seeding points above.
- `setCellRemovalDate` (from version 1) is still allowed while a run is in progress. Only `changeCell` and `clearCellRemovalDate` refuse.
- I did not call the advisor.

## Questions for Arnaud
none
