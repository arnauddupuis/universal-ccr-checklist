## M4 wave 1, task A: the last small round

All seven points are done, one commit each. `tools/check.sh` exits 0 on the last commit with a clean tree. Schema version 2 was not touched: no change to schema.drift, the fingerprint, the generated steps or either kept file. The only change of behaviour under lib/ is point 2. I did not call the advisor tool.

### Checks
- **`tools/check.sh`** on 313698a: **exit 0**. Last lines:
  - `00:25 +2380 ~1: All tests passed!`
  - `test report: 84 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 7209 of 7385 lines = 97.62% (minimum 85%), 77 files under lib/, 8 excluded`
  - the integration tests on Linux: `00:22 +3: All tests passed!`, then `PASS`
  - The whole log is `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-a/check-last.log`.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 20 not proven` (unchanged; this round names no new requirement).
- **Commits:** started from 5bed87e, ended on 313698a. `git status --short` is empty.
- **`git diff --stat 5bed87e..HEAD`:**
```
 docs/step-7/database.md                       |  10 +-
 lib/data/db/app_database.dart                 |  12 +-
 lib/data/db/drift_local_database.dart         |  11 +-
 lib/data/db/local_database.dart               |  25 ++--
 test/data/db/units_cells_settings_test.dart   | 166 ++++++++++++++++++++++----
 test/data/migration_test.dart                 | 127 ++++++++++++--------
 test/data/repositories/level_editor_test.dart |  87 ++++++++++++++
 test/data/schema_version_2_test.dart          |  19 ++-
 8 files changed, 356 insertions(+), 101 deletions(-)
```
Most of the size of `migration_test.dart` is `dart format` re-indenting the test I extended, because its title changed.

### How the faults were run
- The copy of the project and the fault script are in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m4-a/`: the copy is `proj/`, the script is `faults3/faults.py`, and there is one log per fault in `faults3/`.
- The script applies one fault, runs `flutter test test/data` (or `test`), lists the failing tests, then restores the file.
- At the end, `lib/` of the copy is the same as the worktree (`diff -r` printed nothing). I deleted its `build` and `.dart_tool`.

### The points
**1. Done, 0582881 (D41 (c), D42 (c)).**
- **The five assertions** now check the day before and the day after the change:
  - In `test/data/db/units_cells_settings_test.dart`, the CELL-19 test now checks 3-3 and 3-5 instead of 3-4.
  - The probe P2 test of the D41 (b) group checks 2025-12-02 instead of 12-01 (11-30 was already checked).
  - The probe P1 test checks 3-2 instead of 3-1 (2-28 was already checked).
  - The "changed twice on one day" test checks 3-3 → [s.cellId] and 3-5 → [second] instead of 3-4.
  - In `test/data/schema_version_2_test.dart`, 2026-01-31 gives [first, second] and 2026-02-02 gives [newCell], instead of 2026-02-01.
- **How I searched:**
  - `grep -rn cellsInstalledAt lib test`: no file of `lib/` outside the layer calls it, so the tests are the only places that rely on it.
  - The other tests that read it (the R8 and R2 tests, the P2/P1 helper, the migration test at 2026-01-02) query no day of a change.
- **Proof by fault:**
  - Fault "R8": in the copy, `cellsInstalledAt` gives the OLD cell on the day of a change, and only when a removal and an installation fall on the same day at one position.
  - With the tests of 5bed87e, 6 tests fail: the R8 test, CELL-19, the three D41 (b) tests, and the schema_version_2 test.
  - On the final commit, I ran it over the whole `test/` folder: `+2379 ~1 -1`. The only failure is "cells present behaviour, not decided (R8): …".

**2. Done, bf927f5 (D42 (a)).**
- **The change:** `deleteUnit` now refuses with `Refusal.runInProgress` when any run of the unit is in progress (`runs.any(...)`), before the `recordedRuns` check.
- **The texts:** the comment of `deleteUnit` (local_database.dart and the code), database.md (the row of `RefusalException`, decision 62 marked "changed by decision 64", and a new decision 64) say it.
- **New test:** "a unit with a recorded checklist AND a checklist in progress is refused as a checklist in progress…".
  - It checks that `deleteUnit` and `archiveUnit` both give `runInProgress`.
  - After the run is cancelled, `deleteUnit` gives `recordedRuns`.
- **Fault F7** (the code of 5bed87e, `runs.isNotEmpty && runs.every(...)`): only this test fails, `+677 -1`. It printed `Expected: throws … Refusal.runInProgress … Which: threw RefusalException:<RefusalException(recordedRuns): a checklist was recorded on the unit: it is archived, not deleted>`.

**3. Done, e6d3dbd (D42 (b)). No behaviour changed.**
- **The texts:**
  - The comment of `cellsInstalledAt` now says it for files of any version, as present behaviour tied to R2. It gives the sequence of probe O2 and says that M5 settles it before it maps the positions of a past checklist to cells.
  - database.md says it in the "Version 2" paragraph on overlap and in a new decision 65.
- **New test:** "present behaviour, not decided (R2): a cell without an installation date is not compared by the overlap rule…".
  - It holds the sequence of probe O2: an undated cell removed on 2026-01-01, then `addCell` installed on 2025-01-01 is accepted, and on 2025-06-01 both are given.
  - It also holds the other order: a dated cell removed, then an undated cell added.
- **Moved part:** the "changed twice on one day" test had the same undated sequence under a D41 (b) name. I moved that part into the R2 test.
- **Faults:**
  - The reviewer's O9 (the written cell, when undated, compared from the start) fails only the new R2 test.
  - My O9b (the OTHER undated cells compared from the start) fails only the new R2 test.
  - Both printed `RefusalException(cellsOverlap): another cell of that position was installed on one of these days`.

**4. Done, bcb2df6.**
- The listener test now also covers `saveRunDateTime`, `saveStepState`, `saveStepTimer` and `recordWarning`. Each must give `DataChange(runs, unit 1)`, and the listener reads what the write kept.
- Faults S2, S3, S4 and S6 each fail only that test, `+678 -1`. Each printed `Expected: (DataChange(runs, unit 1), …) Actual: (DataChange(runs), …)`:
  - S2: `2026-01-03 null`
  - S3: `StepState.passed null`
  - S4: `StepState.passed 0:00:07.000000`
  - S6: `1`

**5. Done, 0232cc3, in `test/data/repositories/level_editor_test.dart`.**
- **F10:** new test "a new edit of a level that the sheet moved to another cell type is written at the shipped place, and applies".
  - It edits LV1, re-seeds with LV1 moved to CT2, and makes a new edit.
  - It checks that the row is now at CT2, that the edit applies, and that a new run would freeze the diver's 6.5.
  - The fault fails it: `Expected: <2> Actual: <1>`, the cell type of the row.
- **F12:** `diversNumber` of a level never edited is **null**. The editor-list test now holds this for LV1, a decided bound that was never edited, and also holds LV5 edited to 4.
  - The fault fails it: `Expected: null Actual: ExactDecimal:<7.5>`.
- **F5:** new test of `sameButTheNumbers` on two tolerances built in the test, marked as a test fixture.
  - Other numbers give true. An edge, a warning level or a unit that differs gives false.
  - The fault fails it: `Expected: false Actual: <true>`.

**6. Done, e026030.**
- The test "a row that pointed to nothing before the migration…" now first creates a unit with a cell. It does this before the unit that the tool deletes, so that SQLite does not hand the deleted identifier to the new unit; that would quietly repair the old orphan.
- A step that deletes that unit leaves a second orphan in `cells` → `units`: the same table, pointing to the same table, as the old orphan. The test expects a `StateError` with "point to nothing" and "cells", and an unchanged file.
- Fault F6 (the "already broken" set keyed by table only) fails only this test. It printed `Expected: throws <StateError> with message (contains 'point to nothing' and contains 'cells') Actual: … emitted <null>`.

**7. Done, 313698a.** Source read in `~/.pub-cache/hosted/pub.dev/drift-2.35.4` (pubspec.lock pins drift 2.35.4):
- `lib/src/runtime/query_builder/migration.dart`, lines 619–630: `Migrator.runMigrationSteps` calls `VersionedSchema.runMigrationSteps`.
- `lib/internal/versioned_schema.dart`, lines 90–126 (the write is at lines 109–122): after each step, when the dialect is SQLite, it runs `database.customStatement('pragma user_version = $newVersion')` and ignores an error. `persistentSchemaVersion` is not there; it appears only under `lib/src/drift3_preview/`.
- `lib/src/runtime/executor/helpers/engines.dart`, lines 557–563: `_runMigrations` writes the version again after `beforeOpen`, where `onUpgrade` runs. This applies because `lib/src/sqlite3/database.dart` line 204 makes the SQLite delegate a `DynamicVersionDelegate`.

What changed in the two texts:
- Point 3 of "Adding a schema version" in database.md now cites the first two files with their lines.
- The doc comment of `migration` in `lib/data/db/app_database.dart` now says that drift writes the version twice: inside the transaction (`runMigrationSteps`) and once more after `onUpgrade`, outside it (`_runMigrations`). Our own write does not rest on the first.

### Decisions taken
- The R8 fault checks the same-day case only (a removal and an installation on one day at one position), so that it does not also break the tests of a plain installation or removal day.
- The undated part of the "changed twice on one day" D41 (b) test moved into the new R2 test, because it held R2 behaviour under a D41 (b) name. The R2 test also holds the other order of the probe, so that O9 fails it as well as O9b.
- The R2 test sits beside the existing R2 test, outside the D41 (b) group, whose name states a rule this behaviour does not keep.
- `deleteUnit` checks the run in progress first. `recordedRuns` is given only when no run is in progress.
- In database.md, decision 62 is marked "changed by decision 64" rather than rewritten, as seeding.md does for its changed rows.

### What changed for the next wave
- `deleteUnit`: a screen that deletes a unit gets `runInProgress` whenever a checklist is in progress on that unit, even when the unit also has closed checklists. Only then does it get `recordedRuns` (the advice to archive).
- Before M5 maps the positions of a past checklist to cells, it must settle R2: `cellsInstalledAt` can give two cells at one position (database.md, decision 65).
- No API changed.

### What I did not do
- Who may call `editLevel` (D42 (d)): not done; this is for wave 2.
- `changeCell` on an archived unit (D42 (e)): not done.
- No repository of units and cells, and no new method of the interface.
- No change to the schema, the fingerprint, the generated steps, the kept files, `tools/**`, `lib/rules`, `lib/platform`, `lib/ui`, `pubspec`, or `android`.
- No changes needed in files that are not mine.

### Questions for Arnaud
none
